import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'assistant_knowledge.dart';
import 'character_model.dart';

/// The character's brain («مغز شخصیت»).
///
/// Architecture (FREE-AI-RESEARCH.md has the evidence):
/// 1. A rich OFFLINE Persian engine (assistant_knowledge.dart)
///    that is complete alone — zero setup, zero keys, works
///    with no network and no account. Known app answers and
///    real-data status always come from here, instantly.
/// 2. An optional ONLINE enhancement for open-ended chat:
///    Groq primary, Cloudflare Workers AI fallback. Both are
///    free tiers with hard caps shared per organisation/
///    account, so online is spent only where offline is
///    generic — and ANY failure (no key, timeout, 429, Iran
///    reachability, bad payload) falls back to the offline
///    reply. Online success is never faked: [AssistantReply]
///    carries its true [ReplySource].
///
/// Keys are Jarvis's job, never the owner's: injected at
/// build time via --dart-define (see [AssistantAiConfig]) or
/// provisioned into secure storage by Jarvis. No secret is
/// committed to the repo, and a key baked into a public APK
/// is extractable — public release should go through a
/// proxy (documented in FREE-AI-RESEARCH.md).
enum ReplySource { offline, groq, cloudflare }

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

/// Online provider configuration. Defaults come from
/// --dart-define at build time (Jarvis injects them; the
/// owner does nothing). Empty = provider disabled, which is
/// a fully supported state: the offline brain carries on.
class AssistantAiConfig {
  const AssistantAiConfig({
    this.groqApiKey = const String.fromEnvironment('GROQ_API_KEY'),
    this.groqModel = const String.fromEnvironment(
      'GROQ_MODEL',
      defaultValue: 'qwen/qwen3.8-27b',
    ),
    this.cfAccountId = const String.fromEnvironment('CF_ACCOUNT_ID'),
    this.cfApiToken = const String.fromEnvironment('CF_API_TOKEN'),
    this.cfModel = const String.fromEnvironment(
      'CF_MODEL',
      defaultValue: '@cf/google/gemma-4-26b-a4b-it',
    ),
  });

  final String groqApiKey;
  final String groqModel;
  final String cfAccountId;
  final String cfApiToken;
  final String cfModel;

  bool get groqConfigured => groqApiKey.trim().isNotEmpty;
  bool get cloudflareConfigured =>
      cfAccountId.trim().isNotEmpty && cfApiToken.trim().isNotEmpty;
  bool get onlineConfigured => groqConfigured || cloudflareConfigured;

  AssistantAiConfig merge(AssistantAiConfig other) => AssistantAiConfig(
    groqApiKey: groqConfigured ? groqApiKey : other.groqApiKey,
    groqModel: groqModel,
    cfAccountId: cloudflareConfigured ? cfAccountId : other.cfAccountId,
    cfApiToken: cloudflareConfigured ? cfApiToken : other.cfApiToken,
    cfModel: cfModel,
  );

  /// Secure-storage provisioning path (Jarvis writes these;
  /// there is deliberately no owner-facing key UI).
  static const secureKeys = (
    groq: 'assistant_groq_api_key',
    cfAccount: 'assistant_cf_account_id',
    cfToken: 'assistant_cf_api_token',
  );

  static Future<AssistantAiConfig> fromSecureStorage([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) async {
    try {
      return AssistantAiConfig(
        groqApiKey: await storage.read(key: secureKeys.groq) ?? '',
        cfAccountId: await storage.read(key: secureKeys.cfAccount) ?? '',
        cfApiToken: await storage.read(key: secureKeys.cfToken) ?? '',
      );
    } catch (_) {
      return const AssistantAiConfig(
        groqApiKey: '',
        cfAccountId: '',
        cfApiToken: '',
      );
    }
  }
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

  AssistantAiConfig _config;
  final http.Client _client;
  final Duration timeout;
  final ConversationMemory memory;

  bool get onlineConfigured => _config.onlineConfigured;

  /// Merges secure-storage provisioning in (build-time
  /// defines win). Safe to call repeatedly; never throws.
  Future<void> loadProvisionedKeys() async {
    _config = _config.merge(await AssistantAiConfig.fromSecureStorage());
  }

  /// Answers one user message. [snapshot] is real app state
  /// (counts only). Routing: known/offline intents answer
  /// offline instantly; open-ended intents try Groq, then
  /// Cloudflare, then the offline reply — in that order,
  /// on any error. [forceOnline] exists for tests and for a
  /// future explicit «هوشمندتر جواب بده» affordance.
  Future<AssistantReply> reply(
    String input, {
    required String characterName,
    AssistantAppSnapshot snapshot = AssistantAppSnapshot.empty,
    bool forceOnline = false,
  }) async {
    final ctx = AssistantContext(
      characterName: characterName,
      snapshot: snapshot,
      userName: memory.userName,
      now: DateTime.now(),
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
        text: 'یه چیزی بگو${ctx.callName}؛ گوشم با توئه.',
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
          text:
              'خوشبختم $name! از این به بعد با اسمت صدات می‌کنم. امروز چی توی باغ بکاریم؟',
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
    final summary = ctx.snapshot.promptSummary;
    return 'تو «${ctx.characterName}» هستی؛ شخصیت دستیار برنامهٔ «باغ زندگی» '
        '(برنامه‌ریزی، عادت، تمرکز، سلامت، هدف و یادگیری). '
        'همیشه فارسیِ روان و خودمونی با «تو» جواب بده، کوتاه و گرم و عملی؛ '
        'حداکثر چند جمله، مگر کاربر بیشتر بخواد. '
        'استعارهٔ باغ رو کم و به‌جا به کار ببر. '
        '${ctx.userName != null ? 'اسم کاربر ${ctx.userName} است. ' : ''}'
        '${summary.isNotEmpty ? 'وضعیت واقعی امروز کاربر: $summary. ' : ''}'
        'داده‌ای که نداری از خودت درنیار. تشخیص پزشکی نده؛ برای علامت جدی '
        'به پزشک ارجاع بده. دربارهٔ امکانات برنامه اگر مطمئن نیستی، '
        'صادقانه بگو نمی‌دونی.';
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
    if (_config.groqConfigured) {
      final text = await _tryGroq(input, ctx);
      if (text != null) {
        return AssistantReply(
          text: text,
          intent: intent,
          source: ReplySource.groq,
        );
      }
    }
    if (_config.cloudflareConfigured) {
      final text = await _tryCloudflare(input, ctx);
      if (text != null) {
        return AssistantReply(
          text: text,
          intent: intent,
          source: ReplySource.cloudflare,
        );
      }
    }
    return null;
  }

  /// Groq chat completions (OpenAI-compatible). Returns null
  /// on ANY failure — rate limit, timeout, network, payload —
  /// so the caller falls through honestly.
  Future<String?> _tryGroq(String input, AssistantContext ctx) async {
    try {
      final res = await _client
          .post(
            Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
            headers: {
              'Authorization': 'Bearer ${_config.groqApiKey}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': _config.groqModel,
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

  /// Cloudflare Workers AI REST run endpoint. Same contract:
  /// null on any failure.
  Future<String?> _tryCloudflare(String input, AssistantContext ctx) async {
    try {
      final res = await _client
          .post(
            Uri.parse(
              'https://api.cloudflare.com/client/v4/accounts/'
              '${_config.cfAccountId}/ai/run/${_config.cfModel}',
            ),
            headers: {
              'Authorization': 'Bearer ${_config.cfApiToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'messages': _messages(input, ctx),
              'max_tokens': 400,
              'temperature': 0.7,
            }),
          )
          .timeout(timeout);
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
      if (decoded['success'] == false) return null;
      final result = decoded['result'];
      if (result is Map) {
        final direct = '${result['response'] ?? ''}'.trim();
        if (direct.isNotEmpty) return direct;
        final choices = result['choices'];
        if (choices is List && choices.isNotEmpty) {
          final message = (choices.first as Map)['message'];
          if (message is Map) {
            final text = '${message['content'] ?? ''}'.trim();
            if (text.isNotEmpty) return text;
          }
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

/// Session-lived brain: conversation memory survives the
/// sheet opening/closing. Keys load lazily on first use.
final assistantBrainProvider = Provider<AssistantBrain>((ref) {
  final brain = AssistantBrain();
  unawaited(brain.loadProvisionedKeys());
  return brain;
});

/// Convenience: character name for the brain, from the
/// user's own character config.
extension AssistantBrainCharacter on AssistantBrain {
  Future<AssistantReply> replyAs(
    String input,
    CharacterConfig config, {
    AssistantAppSnapshot snapshot = AssistantAppSnapshot.empty,
  }) => reply(input, characterName: config.displayName, snapshot: snapshot);
}
