import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';

/// Opt-in BYOK parser for OpenAI-compatible chat-completions APIs
/// (OpenAI, DeepSeek, and Groq).
///
/// Shares the exact same privacy-sanitized payload and local [Money] validation
/// rules as [GeminiQuickAddParser].
class OpenAiCompatibleQuickAddParser implements AiQuickAddParser {
  static const Duration defaultTimeout = Duration(seconds: 6);

  final AiQuickAddProvider provider;
  final Uri endpoint;
  final String model;
  final Future<String?> Function() apiKeyProvider;
  final http.Client client;
  final Duration timeout;

  OpenAiCompatibleQuickAddParser({
    required this.provider,
    required this.endpoint,
    required this.model,
    required this.apiKeyProvider,
    http.Client? client,
    this.timeout = defaultTimeout,
  }) : client = client ?? http.Client();

  factory OpenAiCompatibleQuickAddParser.openai({
    required Future<String?> Function() apiKeyProvider,
    http.Client? client,
    Duration timeout = defaultTimeout,
  }) =>
      OpenAiCompatibleQuickAddParser(
        provider: AiQuickAddProvider.openai,
        endpoint: Uri.https('api.openai.com', '/v1/chat/completions'),
        model: AiQuickAddProvider.openai.defaultModel,
        apiKeyProvider: apiKeyProvider,
        client: client,
        timeout: timeout,
      );

  factory OpenAiCompatibleQuickAddParser.deepseek({
    required Future<String?> Function() apiKeyProvider,
    http.Client? client,
    Duration timeout = defaultTimeout,
  }) =>
      OpenAiCompatibleQuickAddParser(
        provider: AiQuickAddProvider.deepseek,
        endpoint: Uri.https('api.deepseek.com', '/chat/completions'),
        model: AiQuickAddProvider.deepseek.defaultModel,
        apiKeyProvider: apiKeyProvider,
        client: client,
        timeout: timeout,
      );

  factory OpenAiCompatibleQuickAddParser.groq({
    required Future<String?> Function() apiKeyProvider,
    http.Client? client,
    Duration timeout = defaultTimeout,
  }) =>
      OpenAiCompatibleQuickAddParser(
        provider: AiQuickAddProvider.groq,
        endpoint: Uri.https('api.groq.com', '/openai/v1/chat/completions'),
        model: AiQuickAddProvider.groq.defaultModel,
        apiKeyProvider: apiKeyProvider,
        client: client,
        timeout: timeout,
      );

  /// Builds the exact minimal, privacy-sanitized chat-completions body.
  Map<String, dynamic> buildRequestBody(QuickAddParseContext context) {
    return {
      'model': model,
      'temperature': 0,
      'response_format': {'type': 'json_object'},
      'messages': [
        {'role': 'system', 'content': quickAddAiSystemInstruction},
        {'role': 'user', 'content': buildSanitizedQuickAddPayload(context)},
      ],
    };
  }

  @override
  Future<bool> testApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return false;
    final body = jsonEncode({
      'model': model,
      'temperature': 0,
      'max_tokens': 4,
      'messages': [
        {'role': 'user', 'content': 'Reply with OK'},
      ],
    });
    try {
      final response = await client
          .post(
            endpoint,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $trimmed',
            },
            body: body,
          )
          .timeout(timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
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
            endpoint,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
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
      throw AiQuickAddException(
        'auth',
        'Invalid ${provider.displayName} API key',
      );
    }
    if (response.statusCode == 429) {
      throw const AiQuickAddException('rate_limit', 'API rate limit reached');
    }
    if (response.statusCode != 200) {
      throw AiQuickAddException(
        'http_${response.statusCode}',
        '${provider.displayName} returned HTTP ${response.statusCode}',
      );
    }

    final responseText = utf8.decode(response.bodyBytes, allowMalformed: true);
    final parsedJson = _extractChoiceJson(responseText);
    return validateQuickAddAiJson(parsedJson, context);
  }

  Map<String, dynamic> _extractChoiceJson(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Root JSON is not an object');
      }
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) {
        throw const FormatException('Missing choices');
      }
      final message = (choices.first as Map<String, dynamic>)['message'];
      final rawText = (message as Map<String, dynamic>)['content'] as String;
      return decodeQuickAddJsonObject(rawText);
    } catch (e) {
      throw AiQuickAddException('invalid_json', 'Malformed AI response: $e');
    }
  }
}
