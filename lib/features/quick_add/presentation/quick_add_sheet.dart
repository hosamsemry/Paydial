import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/account_providers.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/quick_add_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/data/ai_quick_add_config_repository.dart';
import 'package:paydial/features/quick_add/domain/local_category_predictor.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';
import 'package:paydial/features/settings/presentation/pages/quick_add_settings_page.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

/// Simple, confirm-first bottom sheet for natural-language and voice
/// transaction entry.
class QuickAddSheet extends ConsumerStatefulWidget {
  /// When `true`, returns the parsed [QuickAddDraft] via `Navigator.pop`
  /// instead of saving directly (used when opened from inside
  /// [AddEditTransactionDialog]).
  final bool returnDraftOnly;

  const QuickAddSheet({
    super.key,
    this.returnDraftOnly = false,
  });

  /// Opens Quick Add as a standalone modal sheet (1-tap Save with Undo or
  /// hand off to [AddEditTransactionDialog]).
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const QuickAddSheet(),
    );
  }

  /// Opens Quick Add and returns the parsed [QuickAddDraft] to the caller.
  static Future<QuickAddDraft?> showForDraft(BuildContext context) {
    return showModalBottomSheet<QuickAddDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const QuickAddSheet(returnDraftOnly: true),
    );
  }

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet>
    with SingleTickerProviderStateMixin {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  late final AnimationController _pulseController;

  QuickAddDraft? _draft;
  bool _isListening = false;
  bool _isAiRefining = false;
  bool _isSaving = false;
  String? _speechNotice;
  String? _overrideSpeechLocaleId;
  String? _manualCategoryId;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    _pulseController.dispose();
    if (_isListening) {
      ref.read(speechCaptureServiceProvider).cancel();
    }
    super.dispose();
  }

  QuickAddParseContext _buildParseContext(String input) {
    final categories = ref.read(categoriesProvider).asData?.value ?? const [];
    final accounts = ref.read(activeAccountsProvider).asData?.value ?? const [];
    final currency = ref.read(primaryCurrencyProvider);
    final predictor = ref.read(localCategoryPredictorProvider).asData?.value ??
        LocalCategoryPredictor.empty();
    final langCode = Localizations.localeOf(context).languageCode;

    return QuickAddParseContext(
      rawInput: input,
      now: DateTime.now(),
      languageCode: langCode,
      categories: categories,
      accounts: accounts,
      defaultCurrency: currency,
      historyPredictor: predictor,
    );
  }

  void _onTextChanged() {
    final text = _textController.text;
    if (text.trim().isEmpty) {
      if (_draft != null || _manualCategoryId != null) {
        setState(() {
          _draft = null;
          _manualCategoryId = null;
        });
      }
      return;
    }

    final parser = ref.read(hybridQuickAddParserProvider);
    var parsed = parser.parseOffline(_buildParseContext(text));
    if (_manualCategoryId != null && parsed.categoryId == null) {
      parsed = parsed.copyWith(
        categoryId: _manualCategoryId,
        categoryConfidence: FieldConfidence.high,
      );
    }
    setState(() => _draft = parsed);
  }

  String _resolvedSpeechLocaleId() {
    if (_overrideSpeechLocaleId != null) return _overrideSpeechLocaleId!;
    final config =
        ref.read(quickAddConfigProvider).asData?.value ?? const QuickAddConfig();
    final appLang = Localizations.localeOf(context).languageCode;
    return config.speechLocale.resolveForAppLanguage(appLang);
  }

  void _toggleSpeechLanguage() {
    HapticFeedback.selectionClick();
    final current = _resolvedSpeechLocaleId();
    final isAr = current.toLowerCase().startsWith('ar');
    setState(() {
      _overrideSpeechLocaleId = isAr ? 'en_US' : 'ar_EG';
    });
  }

  String _mapSpeechErrorToNotice(BuildContext context, String err) {
    final lower = err.toLowerCase();
    final l10n = context.l10n;
    if (lower.contains('permission')) {
      return l10n.quickAddMicDenied;
    }
    if (lower.contains('no_match') || lower.contains('speech_timeout')) {
      return l10n.quickAddMicNoMatch;
    }
    if (lower.contains('language_not_supported') ||
        lower.contains('language_unavailable')) {
      return l10n.quickAddMicLanguageUnavailable;
    }
    if (lower.contains('network') || lower.contains('server')) {
      return l10n.quickAddMicNetworkError;
    }
    return l10n.quickAddMicUnavailable;
  }

  Future<void> _toggleMic() async {
    HapticFeedback.mediumImpact();
    final speech = ref.read(speechCaptureServiceProvider);

    if (_isListening) {
      await speech.stopListening();
      _setListening(false);
      await _maybeAutoRefineWithAi();
      return;
    }

    setState(() => _speechNotice = null);

    final available = await speech.initialize(
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'done' || status == 'notListening') {
          if (_isListening) {
            _setListening(false);
            _maybeAutoRefineWithAi();
          }
        }
      },
      onError: (err) {
        if (!mounted) return;
        _setListening(false);
        setState(() {
          _speechNotice = _mapSpeechErrorToNotice(context, err);
        });
      },
    );

    if (!mounted) return;
    if (!available) {
      if (_speechNotice == null) {
        setState(() => _speechNotice = context.l10n.quickAddMicUnavailable);
      }
      return;
    }

    var finishedDuringStart = false;
    final started = await speech.startListening(
      localeId: _resolvedSpeechLocaleId(),
      onResult: (event) {
        if (!mounted) return;
        if (event.text.isNotEmpty) {
          _textController.value = TextEditingValue(
            text: event.text,
            selection: TextSelection.collapsed(offset: event.text.length),
          );
        }
        if (event.isFinal) {
          finishedDuringStart = true;
          _setListening(false);
          _maybeAutoRefineWithAi();
        }
      },
    );

    if (!mounted) return;
    if (started && !finishedDuringStart) {
      _setListening(true);
    } else if (!started) {
      setState(() => _speechNotice = context.l10n.quickAddMicUnavailable);
    }
  }

  void _setListening(bool listening) {
    if (_isListening == listening) return;
    setState(() => _isListening = listening);
    if (listening && !context.reduceMotion) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  Future<void> _maybeAutoRefineWithAi() async {
    final config = ref.read(quickAddConfigProvider).asData?.value;
    if (config == null || !config.isAiReady) return;
    if (_textController.text.trim().isEmpty) return;
    await _refineWithAi(force: true);
  }

  Future<void> _refineWithAi({bool force = true}) async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isAiRefining) return;

    setState(() => _isAiRefining = true);
    try {
      final parser = ref.read(hybridQuickAddParserProvider);
      final refined = await parser.parse(
        _buildParseContext(text),
        forceAi: force,
      );
      if (!mounted) return;
      setState(() {
        _draft = (_manualCategoryId != null && refined.categoryId == null)
            ? refined.copyWith(
                categoryId: _manualCategoryId,
                categoryConfidence: FieldConfidence.high,
              )
            : refined;
      });
    } finally {
      if (mounted) {
        setState(() => _isAiRefining = false);
      }
    }
  }

  Future<void> _saveNow() async {
    final draft = _draft;
    if (draft == null || !draft.isReadyForOneTapSave || _isSaving) return;

    if (widget.returnDraftOnly) {
      Navigator.pop(context, draft);
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.lightImpact();

    try {
      final txService = ref.read(transactionServiceProvider);
      final refreshNotifier = ref.read(refreshTriggerProvider.notifier);
      final addedTx = await txService.add(
        type: draft.type,
        amount: draft.amount!,
        currencyCode: draft.currencyCode,
        accountId: draft.accountId,
        categoryId: draft.categoryId,
        date: draft.date,
        note: draft.note ?? '',
      );

      refreshNotifier.trigger();

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final savedText = context.l10n.quickAddSavedNotice(
        draft.amount!.toFormattedString(),
      );
      final undoLabel = context.l10n.undo;

      Navigator.pop(context);

      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          persist: false,
          duration: const Duration(seconds: 3),
          content: Text(savedText),
          action: SnackBarAction(
            label: undoLabel,
            onPressed: () async {
              HapticFeedback.lightImpact();
              await txService.delete(addedTx);
              refreshNotifier.trigger();
            },
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openEditDetails() {
    final draft = _draft;
    if (widget.returnDraftOnly) {
      Navigator.pop(context, draft);
      return;
    }
    final navigator = Navigator.of(context);
    final parentContext = navigator.context;
    navigator.pop();
    AddEditTransactionDialog.show(parentContext, draft: draft);
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuickAddSettingsPage()),
    );
    if (mounted) {
      ref.invalidate(quickAddConfigProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final config =
        ref.watch(quickAddConfigProvider).asData?.value ?? const QuickAddConfig();
    final categories = ref.watch(categoriesProvider).asData?.value ?? const [];
    final accounts = ref.watch(activeAccountsProvider).asData?.value ?? const [];
    // Warm up local history predictor in background.
    ref.watch(localCategoryPredictorProvider);

    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final resolvedSpeechLocale = _resolvedSpeechLocaleId();
    final isSpeechArabic = resolvedSpeechLocale.toLowerCase().startsWith('ar');
    final draft = _draft;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header row: Title, optional speech toggle (EN only), Offline/AI badge, Close
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.quickAddTitle,
                    style: (context.textTheme.titleLarge ?? const TextStyle())
                        .copyWith(color: context.textPrimary),
                  ),
                ),
                if (isEnglish) ...[
                  InkWell(
                    key: const ValueKey('quick_add_speech_lang_toggle'),
                    onTap: _toggleSpeechLanguage,
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Text(
                        isSpeechArabic
                            ? l10n.quickAddSpeechLangAr
                            : l10n.quickAddSpeechLangEn,
                        style: context
                            .captionStyle(color: context.textPrimary)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                InkWell(
                  key: const ValueKey('quick_add_mode_badge'),
                  onTap: _openSettings,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: config.isAiReady
                          ? context.primaryColor.withValues(alpha: 0.12)
                          : context.surfaceVariantColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      border: Border.all(
                        color: config.isAiReady
                            ? context.primaryColor.withValues(alpha: 0.35)
                            : context.borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          config.isAiReady
                              ? Icons.auto_awesome_rounded
                              : Icons.offline_bolt_outlined,
                          size: 14,
                          color: config.isAiReady
                              ? context.primaryColor
                              : context.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          config.isAiReady
                              ? l10n.quickAddModeAiReady
                              : l10n.quickAddModeOffline,
                          style: context
                              .captionStyle(
                                color: config.isAiReady
                                    ? context.primaryColor
                                    : context.textSecondary,
                              )
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.close,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Natural-language input + Mic button
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('quick_add_input'),
                    controller: _textController,
                    focusNode: _focusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    minLines: 1,
                    maxLines: 3,
                    onSubmitted: (_) {
                      if (draft != null && draft.isReadyForOneTapSave) {
                        _saveNow();
                      } else if (config.isAiReady) {
                        _refineWithAi(force: true);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: l10n.quickAddInputHint,
                      suffixIcon: _textController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _textController.clear();
                                setState(() {
                                  _draft = null;
                                  _manualCategoryId = null;
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                if (isEnglish) ...[
                  const SizedBox(width: 10),
                  _buildMicButton(context),
                ],
              ],
            ),

            // Helper / listening status line (voice only shown in English)
            if (isEnglish)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _isListening
                      ? l10n.quickAddListening
                      : (_speechNotice ?? l10n.quickAddTapMicToSpeak),
                  style: context
                      .captionStyle(
                        color: _isListening
                            ? context.primaryColor
                            : context.textSecondary,
                      )
                      .copyWith(
                        fontWeight:
                            _isListening ? FontWeight.w600 : FontWeight.w400,
                      ),
                ),
              ),

            // Live parsed preview card
            if (draft != null) ...[
              const SizedBox(height: 14),
              _buildPreviewCard(
                context: context,
                draft: draft,
                categories: categories,
                accounts: accounts,
                config: config,
              ),
            ],

            const SizedBox(height: 16),

            // Action bar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('quick_add_edit_details_btn'),
                    onPressed: _isSaving ? null : _openEditDetails,
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: Text(l10n.quickAddEditDetails),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('quick_add_save_btn'),
                    onPressed: (draft != null &&
                            draft.isReadyForOneTapSave &&
                            !_isSaving &&
                            !_isAiRefining)
                        ? _saveNow
                        : null,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: Text(l10n.quickAddSaveNow),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicButton(BuildContext context) {
    final bgColor =
        _isListening ? context.expenseColor : context.primaryColor;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final glow = _isListening ? (4 + 6 * _pulseController.value) : 0.0;
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: _isListening
                ? [
                    BoxShadow(
                      color: bgColor.withValues(alpha: 0.35),
                      blurRadius: glow * 2,
                      spreadRadius: glow * 0.4,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
      child: Material(
        color: bgColor,
        shape: const CircleBorder(),
        child: InkWell(
          key: const ValueKey('quick_add_mic_button'),
          customBorder: const CircleBorder(),
          onTap: _toggleMic,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              _isListening ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewCard({
    required BuildContext context,
    required QuickAddDraft draft,
    required List<Category> categories,
    required List<Account> accounts,
    required QuickAddConfig config,
  }) {
    final l10n = context.l10n;
    final isExpense = draft.type == TransactionType.expense;
    final typeColor = isExpense ? context.expenseColor : context.incomeColor;

    final matchedCategory = draft.categoryId == null
        ? null
        : categories.cast<Category?>().firstWhere(
              (c) => c?.id == draft.categoryId,
              orElse: () => null,
            );
    final matchedAccount = draft.accountId == null
        ? null
        : accounts.cast<Account?>().firstWhere(
              (a) => a?.id == draft.accountId,
              orElse: () => null,
            );

    final eligibleCategories = categories
        .where((c) =>
            c.isActive &&
            !isSavingsCategoryName(c.name) &&
            (isExpense ? c.type.isExpense : c.type.isIncome))
        .take(5)
        .toList(growable: false);

    return Container(
      key: const ValueKey('quick_add_preview_card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surfaceVariantColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.quickAddPreviewTitle,
                style: context
                    .captionStyle(color: context.textSecondary)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (draft.source == QuickAddParseSource.ai)
                Text(
                  l10n.quickAddModeAiBadge,
                  style: context
                      .captionStyle(color: context.primaryColor)
                      .copyWith(fontWeight: FontWeight.w600),
                )
              else if (config.isAiReady)
                TextButton.icon(
                  key: const ValueKey('quick_add_refine_ai_btn'),
                  onPressed: _isAiRefining ? null : () => _refineWithAi(),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: _isAiRefining
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 14),
                  label: Text(
                    _isAiRefining
                        ? l10n.quickAddAiParsing
                        : l10n.quickAddRefineWithAi,
                    style: context
                        .captionStyle(color: context.primaryColor)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Type chip
              _PreviewChip(
                icon: isExpense
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                label: isExpense ? l10n.expense : l10n.income,
                accentColor: typeColor,
              ),
              // Amount chip
              _PreviewChip(
                icon: Icons.payments_outlined,
                label: draft.amount != null
                    ? draft.amount!.toFormattedString(
                        currencySymbol: draft.currencyCode != null
                            ? AppCurrency.fromCode(draft.currencyCode!).symbol(
                                isArabic:
                                    Localizations.localeOf(context).languageCode ==
                                        'ar',
                              )
                            : null,
                      )
                    : l10n.quickAddMissingAmount,
                accentColor: draft.amount != null
                    ? context.textPrimary
                    : context.expenseColor,
                isMissing: draft.amount == null,
              ),
              // Category chip
              _PreviewChip(
                icon: Icons.category_outlined,
                label: matchedCategory?.name ?? l10n.quickAddMissingCategory,
                accentColor: matchedCategory != null
                    ? context.primaryColor
                    : context.expenseColor,
                isMissing: matchedCategory == null && isExpense,
              ),
              // Account chip (shows None when no account is selected)
              if (accounts.isNotEmpty)
                _PreviewChip(
                  icon: Icons.account_balance_wallet_outlined,
                  label: matchedAccount?.name ?? l10n.noneAccountOption,
                  accentColor: matchedAccount != null
                      ? context.textPrimary
                      : context.textSecondary,
                ),
              // Date chip
              _PreviewChip(
                icon: Icons.calendar_today_outlined,
                label: _formatDateLabel(context, draft.date),
                accentColor: context.textSecondary,
              ),
            ],
          ),

          // Note preview
          if (draft.note != null && draft.note!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              draft.note!,
              style: context.captionStyle(color: context.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          // Inline quick category picker when expense category is still missing
          if (isExpense &&
              matchedCategory == null &&
              eligibleCategories.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final cat in eligibleCategories)
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(cat.name, style: context.captionStyle()),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _manualCategoryId = cat.id;
                        _draft = draft.copyWith(
                          categoryId: cat.id,
                          categoryConfidence: FieldConfidence.high,
                        );
                      });
                    },
                  ),
              ],
            ),
          ],

          // Non-blocking AI fallback notice
          if (draft.fallbackReason != null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.quickAddAiFallbackNotice,
              style: context.captionStyle(color: context.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateLabel(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return context.l10n.today;
    if (d == yesterday) return context.l10n.yesterday;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.MMMd(locale).format(d);
  }
}

class _PreviewChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final bool isMissing;

  const _PreviewChip({
    required this.icon,
    required this.label,
    required this.accentColor,
    this.isMissing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isMissing
            ? accentColor.withValues(alpha: 0.10)
            : context.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(
          color: isMissing
              ? accentColor.withValues(alpha: 0.45)
              : context.borderColor,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: context
                .captionStyle(
                  color: isMissing ? accentColor : context.textPrimary,
                )
                .copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
