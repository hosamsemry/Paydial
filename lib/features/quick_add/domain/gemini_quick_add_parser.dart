import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';

/// Opt-in BYOK Gemini Flash parser for natural-language transaction utterances.
///
/// Privacy guarantees:
/// - Sends ONLY `{utterance, locale, today, defaultCurrency, expenseCategories, incomeCategories, accounts}`.
/// - Never sends balances, transaction history, or internal database IDs.
/// - Re-validates all numeric amounts through Paydial's exact [Money] parser.
class GeminiQuickAddParser implements AiQuickAddParser {
  static const String defaultModel = 'gemini-2.5-flash';
  static const Duration defaultTimeout = Duration(seconds: 6);

  final Future<String?> Function() apiKeyProvider;
  final http.Client client;
  final String model;
  final Duration timeout;

  GeminiQuickAddParser({
    required this.apiKeyProvider,
    http.Client? client,
    this.model = defaultModel,
    this.timeout = defaultTimeout,
  }) : client = client ?? http.Client();

  Uri _endpointUri() => Uri.https(
        'generativelanguage.googleapis.com',
        '/v1beta/models/$model:generateContent',
      );

  /// Verifies that [apiKey] can reach Gemini Flash with a minimal ping.
  @override
  Future<bool> testApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return false;
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': 'Reply with OK'},
          ],
        },
      ],
      'generationConfig': {
        'maxOutputTokens': 4,
        'temperature': 0,
      },
    });
    try {
      final response = await client
          .post(
            _endpointUri(),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': trimmed,
            },
            body: body,
          )
          .timeout(timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Builds the exact minimal, privacy-sanitized JSON request body sent to
  /// Gemini Flash. Exposed for unit testing privacy guarantees.
  Map<String, dynamic> buildRequestBody(QuickAddParseContext context) {
    final promptPayload = buildSanitizedQuickAddPayload(context);

    return {
      'systemInstruction': {
        'parts': [
          {'text': quickAddAiSystemInstruction},
        ],
      },
      'contents': [
        {
          'parts': [
            {'text': promptPayload},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'type': {
              'type': 'STRING',
              'enum': ['expense', 'income'],
            },
            'amount': {'type': 'STRING', 'nullable': true},
            'currencyCode': {
              'type': 'STRING',
              'enum': ['EGP', 'SAR', 'AED', 'USD', 'EUR', 'GBP', 'NONE'],
              'nullable': true,
            },
            'categoryName': {'type': 'STRING', 'nullable': true},
            'accountName': {'type': 'STRING', 'nullable': true},
            'dateIso': {'type': 'STRING', 'nullable': true},
            'note': {'type': 'STRING', 'nullable': true},
          },
          'required': ['type'],
        },
      },
    };
  }

  @override
  Future<QuickAddDraft> parse(QuickAddParseContext context) async {
    final apiKey = (await apiKeyProvider())?.trim();
    if (apiKey == null || apiKey.isEmpty) {
      throw const AiQuickAddException('missing_key', 'No API key configured');
    }

    final body = jsonEncode(buildRequestBody(context));

    http.Response response;
    try {
      response = await client
          .post(
            _endpointUri(),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: body,
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const AiQuickAddException('timeout', 'AI request timed out');
    } catch (e) {
      throw AiQuickAddException('network', 'Network error: $e');
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const AiQuickAddException('auth', 'Invalid Gemini API key');
    }
    if (response.statusCode == 429) {
      throw const AiQuickAddException('rate_limit', 'API rate limit reached');
    }
    if (response.statusCode != 200) {
      throw AiQuickAddException(
        'http_${response.statusCode}',
        'Gemini returned HTTP ${response.statusCode}',
      );
    }

    final responseText = utf8.decode(response.bodyBytes, allowMalformed: true);
    final parsedJson = _extractCandidateJson(responseText);
    return validateQuickAddAiJson(parsedJson, context);
  }

  Map<String, dynamic> _extractCandidateJson(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Root JSON is not an object');
      }
      final candidates = decoded['candidates'];
      if (candidates is! List || candidates.isEmpty) {
        throw const FormatException('Missing candidates');
      }
      final content = (candidates.first as Map<String, dynamic>)['content'];
      final parts = (content as Map<String, dynamic>)['parts'] as List;
      final rawText = (parts.first as Map<String, dynamic>)['text'] as String;
      return decodeQuickAddJsonObject(rawText);
    } catch (e) {
      throw AiQuickAddException('invalid_json', 'Malformed AI response: $e');
    }
  }
}
