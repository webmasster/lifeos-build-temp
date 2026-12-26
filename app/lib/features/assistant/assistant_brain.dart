import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_voice_assistant.dart';
import 'assistant_knowledge.dart';

/// The text assistant's brain («مغز دستیار»).
///
/// Phase 2 (owner order): the 3D/visual character layer was
/// removed; this text-only logic stays, with no character
/// image, builder, poses or character voice.
///
/// Architecture (FREE-AI-RESEARCH.md has the evidence):
/// 1. A rich OFFLINE Persian engine (assistant_knowledge.dart)
///    that is complete alone — zero setup, zero keys, works
///    with no network and no account. Known app answers and
///    real-data status always come from here, instantly.
/// 2. An optional ONLINE enhancement for open-ended chat,
///    spent only where offline is generic. ANY failure (no
///    proxy configured, timeout, 429, Iran reachability, bad
///    payload) falls back to the offline reply. Online success
///    is never faked: [AssistantReply] carries its true
///    [ReplySource].
///
/// Phase 4 decision: NO provider API key ever ships in the app
/// — not via --dart-define, not via secure-storage
/// provisioning — because anything inside a public APK is
/// extractable. Online chat works only through a first-party
/// HTTPS proxy ([AssistantAiConfig.proxyUrl]) that holds the
/// provider keys server-side, enforces its own auth/rate
/// limits, and answers OpenAI-style chat completions. Without
/// a proxy URL the online path is simply off and the offline
/// brain carries on, which is a fully supported state.
enum ReplySource { offline, online }

class AssistantReply {
  const AssistantReply({
    required this.text,
    required this.intent,
    required this.source,
  });

  final String text;
  final AssistantIntent intent;
  final ReplySource source;

  bool get isOnline => source != ReplySource.offline;
}

/// Conversation memory for one session: who the user is,
/// what we talked about, what was last said. In-memory only;
/// nothing here is persisted or sent anywhere except the
/// short history window of an online request the user
/// triggered by chatting.
class ConversationMemory {
  String? userName;
  final List<AssistantIntent> topics = [];
  final List<({String role, String content})> history = [];
  AssistantIntent? lastIntent;
  String? lastReply;

  void remember(String userText, AssistantReply reply) {
    lastIntent = reply.intent;
    lastReply = reply.text;
    topics.add(reply.intent);
    if (topics.length > 12) topics.removeAt(0);
    history.add((role: 'user', content: userText));
    history.add((role: 'assistant', content: reply.text));
    if (history.length > 12) {
      history.removeRange(0, history.length - 12);
    }
  }
}

/// Normalises Persian/Arabic script for intent matching:
/// Arabic ي/ك/ة, ZWNJ, diacritics and punctuation all fold
/// to one form, so «می‌خوام» and «ميخوام» match alike.
String normalizeFa(String input) {
  var s = input
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('إ', 'ا')
      .replaceAll('أ', 'ا')
      .replaceAll('\u200c', ' ')
      .replaceAll('\u0640', '');
  // Diacritics + the ezafe hamza (نسخهٔ -> نسخه).
  s = s.replaceAll(RegExp(r'[\u064b-\u065f\u0674]'), '');
  s = s.replaceAll(RegExp(r'[؟?!.،,؛:«»"()\[\]…]'), ' ');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
}

/// Online proxy configuration. The only build-time value is
/// the proxy URL (not a secret): `--dart-define=
/// ASSISTANT_PROXY_URL=https://…`. Empty or non-HTTPS = online
/// disabled. There is deliberately no API-key field anywhere
/// in this class.
class AssistantAiConfig {
  const AssistantAiConfig({
    this.proxyUrl = const String.fromEnvironment('ASSISTANT_PROXY_URL'),
  });

  final String proxyUrl;

  Uri? get proxyUri {
    final uri = Uri.tryParse(proxyUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return null;
    }
    return uri;
  }

  bool get onlineConfigured => proxyUri != null;
}

class AssistantBrain {
  AssistantBrain({
    AssistantAiConfig config = const AssistantAiConfig(),
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
    ConversationMemory? memory,
  }) : _config = config,
       _client = client ?? http.Client(),
       memory = memory ?? ConversationMemory();

  final AssistantAiConfig _config;
  final http.Client _client;
  final Duration timeout;
  final ConversationMemory memory;

  bool get onlineConfigured => _config.onlineConfigured;

  /// Answers one user message. [snapshot] is real app state
  /// (counts only). Routing: known/offline intents answer
  /// offline instantly; open-ended intents try Groq, then
  /// Cloudflare, then the offline reply — in that order,
  /// on any error. [forceOnline] exists for tests and for a
  /// future explicit «هوشمندتر جواب بده» affordance.
  Future<AssistantReply> reply(
    String input, {
    String? assistantName,
    AssistantAppSnapshot snapshot = AssistantAppSnapshot.empty,
    bool forceOnline = false,
    AppLanguage language = AppLanguage.fa,
  }) async {
    final ctx = AssistantContext(
      assistantName: assistantName ?? AppStrings(language).vaAssistantName,
      snapshot: snapshot,
      userName: memory.userName,
      now: DateTime.now(),
      language: language,
    );
    final offline = _offlineReply(input, ctx);
    final wantsOnline =
        forceOnline ||
        offline.intent == AssistantIntent.fallback ||
        (assistantKnowledge
                .where((e) => e.intent == offline.intent)
                .firstOrNull
                ?.preferOnline ??
            false);
    var result = offline;
    if (wantsOnline && onlineConfigured) {
      result = await _onlineReply(input, ctx, offline.intent) ?? offline;
    }
    memory.remember(input, result);
    return result;
  }

  AssistantReply _offlineReply(String input, AssistantContext ctx) {
    final text = normalizeFa(input);
    if (text.isEmpty) {
      return AssistantReply(
        text: fillVa(ctx.strings.vaBrainEmpty, {'call': ctx.callName}),
        intent: AssistantIntent.fallback,
        source: ReplySource.offline,
      );
    }
    // Name capture: «اسمم محمدرضاست» / «اسم من سارا ست».
    final nameMatch = RegExp(
      r'^(?:سلام )?(?:اسمم|اسم من) (\S+)(?: (?:ست|است|ه))?$',
    ).firstMatch(text);
    if (nameMatch != null) {
      var name = nameMatch.group(1)!;
      // Attached copula: محمدرضاست -> محمدرضا, ساراست -> سارا.
      if (name.endsWith('ست') && name.length > 4) {
        name = name.substring(0, name.length - 2);
      }
      if (name.length >= 2 && name != 'چیه') {
        memory.userName = name;
        return AssistantReply(
          text: fillVa(ctx.strings.vaNameCaptured, {'name': name}),
          intent: AssistantIntent.nameCapture,
          source: ReplySource.offline,
        );
      }
    }
    // Follow-ups ride the conversation memory.
    if (_isFollowUp(text)) {
      final last = memory.lastIntent;
      final entry = assistantKnowledge
          .where((e) => e.intent == last)
          .firstOrNull;
      if (text.contains('دوباره') && memory.lastReply != null) {
        return AssistantReply(
          text: memory.lastReply!,
          intent: AssistantIntent.followUp,
          source: ReplySource.offline,
        );
      }
      return AssistantReply(
        text: entry?.more?.call(ctx) ?? assistantNoMore(ctx),
        intent: AssistantIntent.followUp,
        source: ReplySource.offline,
      );
    }
    // Scored intent match: longer phrases weigh more, so a
    // specific «برنامه‌ریزی با صدا» beats a bare «برنامه».
    KnowledgeEntry? best;
    var bestScore = 0;
    for (final entry in assistantKnowledge) {
      var score = 0;
      for (final trigger in entry.triggers) {
        final t = normalizeFa(trigger);
        if (t.isNotEmpty && text.contains(t)) {
          score += t.length;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        best = entry;
      }
    }
    if (best == null) {
      return AssistantReply(
        text: assistantFallback(ctx),
        intent: AssistantIntent.fallback,
        source: ReplySource.offline,
      );
    }
    return AssistantReply(
      text: best.answer(ctx),
      intent: best.intent,
      source: ReplySource.offline,
    );
  }

  bool _isFollowUp(String text) {
    const exact = {'چرا', 'چطور', 'مثال بزن', 'بعدش چی'};
    if (exact.contains(text)) return true;
    return const [
      'بیشتر بگو',
      'بیشتر توضیح بده',
      'ادامه بده',
      'دوباره بگو',
    ].any((p) => text == p || text.startsWith('$p '));
  }

  String _systemPrompt(AssistantContext ctx) {
    final t = ctx.strings;
    final summary = ctx.snapshot.promptSummaryFor(t);
    return '${fillVa(t.vaSystemPrompt, {'name': ctx.assistantName})} '
            '${ctx.userName != null ? fillVa(t.vaSystemPromptUser, {'user': ctx.userName}) : ''}'
            '${summary.isNotEmpty ? fillVa(t.vaSystemPromptSummary, {'summary': summary}) : ''}'
        .trim();
  }

  List<Map<String, String>> _messages(String input, AssistantContext ctx) => [
    {'role': 'system', 'content': _systemPrompt(ctx)},
    for (final turn in memory.history.take(8))
      {'role': turn.role, 'content': turn.content},
    {'role': 'user', 'content': input},
  ];

  Future<AssistantReply?> _onlineReply(
    String input,
    AssistantContext ctx,
    AssistantIntent intent,
  ) async {
    final text = await _tryProxy(input, ctx);
    if (text == null) return null;
    return AssistantReply(
      text: text,
      intent: intent,
      source: ReplySource.online,
    );
  }

  /// First-party proxy chat completions (OpenAI-compatible
  /// response shape). No Authorization header and no provider
  /// key leave the phone; the proxy owns provider credentials,
  /// model choice, auth and rate limiting. Returns null on ANY
  /// failure so the caller falls back offline honestly.
  Future<String?> _tryProxy(String input, AssistantContext ctx) async {
    final uri = _config.proxyUri;
    if (uri == null) return null;
    try {
      final res = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'messages': _messages(input, ctx),
              'max_tokens': 400,
              'temperature': 0.7,
            }),
          )
          .timeout(timeout);
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      final content =
          (((decoded as Map)['choices'] as List).first as Map)['message']
              as Map;
      final text = '${content['content'] ?? ''}'.trim();
      return text.isEmpty ? null : text;
    } catch (_) {
      return null;
    }
  }
}

/// Session-lived brain: conversation memory survives the
/// sheet opening/closing.
final assistantBrainProvider = Provider<AssistantBrain>(
  (ref) => AssistantBrain(),
);
