import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';
import 'package:paydial/features/quick_add/domain/offline_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';

/// Orchestrates Option B (Offline-First + Opt-In BYOK AI):
///
/// 1. Runs [OfflineQuickAddParser] immediately (zero latency, zero network).
/// 2. If opt-in AI is enabled AND either [forceAi] is requested or the offline
///    draft has low confidence, calls the active [AiQuickAddParser] (Gemini,
///    OpenAI, DeepSeek, or Groq).
/// 3. On any network, timeout, auth, or malformed-JSON failure, falls back
///    cleanly to the offline draft with a non-blocking [fallbackReason].
class HybridQuickAddParser implements TransactionTextParser {
  final OfflineQuickAddParser offlineParser;
  final AiQuickAddParser aiParser;
  final Future<bool> Function() isAiEnabled;

  const HybridQuickAddParser({
    this.offlineParser = const OfflineQuickAddParser(),
    required this.aiParser,
    required this.isAiEnabled,
  });

  /// Instant synchronous offline parse (used for live preview while typing).
  QuickAddDraft parseOffline(QuickAddParseContext context) =>
      offlineParser.parseSync(context);

  @override
  Future<QuickAddDraft> parse(
    QuickAddParseContext context, {
    bool forceAi = false,
  }) async {
    final offlineDraft = offlineParser.parseSync(context);
    if (context.rawInput.trim().isEmpty) return offlineDraft;

    final aiAllowed = await isAiEnabled();
    if (!aiAllowed) return offlineDraft;

    if (!forceAi && !offlineDraft.hasLowConfidence) {
      return offlineDraft;
    }

    try {
      final aiDraft = await aiParser.parse(context);
      final explicitNoneAccount =
          offlineDraft.accountConfidence == FieldConfidence.high &&
          offlineDraft.accountId == null;
      return aiDraft.copyWith(
        amount: aiDraft.amount ?? offlineDraft.amount,
        amountConfidence: aiDraft.amount != null
            ? aiDraft.amountConfidence
            : offlineDraft.amountConfidence,
        categoryId: aiDraft.categoryId ?? offlineDraft.categoryId,
        categoryConfidence: aiDraft.categoryId != null
            ? aiDraft.categoryConfidence
            : offlineDraft.categoryConfidence,
        accountId: explicitNoneAccount
            ? null
            : (aiDraft.accountId ?? offlineDraft.accountId),
        clearAccount: explicitNoneAccount,
        note: aiDraft.note ?? offlineDraft.note,
      );
    } on AiQuickAddException catch (e) {
      return offlineDraft.copyWith(fallbackReason: e.code);
    } catch (_) {
      return offlineDraft.copyWith(fallbackReason: 'unknown');
    }
  }
}
