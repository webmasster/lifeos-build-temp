import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personal_life_os/features/assistant/assistant_brain.dart';
import 'package:personal_life_os/features/assistant/assistant_knowledge.dart';

AssistantBrain offlineBrain() => AssistantBrain(
  config: const AssistantAiConfig(proxyUrl: ''),
  client: MockClient((_) async => http.Response('should not be called', 500)),
);

void main() {
  group('offline intents (complete alone, no key, no network)', () {
    test('greeting and identity use the assistant name', () async {
      final brain = offlineBrain();
      final hello = await brain.reply('سلام', assistantName: 'جوانه');
      expect(hello.intent, AssistantIntent.greeting);
      expect(hello.source, ReplySource.offline);
      expect(hello.text, contains('جوانه'));

      final who = await brain.reply('تو کی هستی؟', assistantName: 'سبزه');
      expect(who.intent, AssistantIntent.identity);
      expect(who.text, contains('سبزه'));
    });

    test('every app feature has a tutorial answer', () async {
      final brain = offlineBrain();
      final cases = <String, AssistantIntent>{
        'برنامه‌ریزی با صدا چطور کار می‌کنه؟': AssistantIntent.voicePlanning,
        'کار اضافه کردن چطوره؟': AssistantIntent.tasks,
        'عادت‌ها و باغ چطور کار می‌کنن؟': AssistantIntent.habitsGarden,
        'تمرکز چطور کار می‌کنه؟': AssistantIntent.focus,
        'بخش سلامت چیه؟': AssistantIntent.health,
        'هدف‌گذاری چطوره؟': AssistantIntent.goals,
        'یادگیری و فلش‌کارت چطوره؟': AssistantIntent.learning,
        'مربی چی کار می‌کنه؟': AssistantIntent.coach,
        'همگام‌سازی با گوگل چطوره؟': AssistantIntent.googleSync,
        'نسخهٔ ویژه چقدره؟': AssistantIntent.premium,
        'شخصیت رو عوض کنم؟': AssistantIntent.assistant,
      };
      for (final entry in cases.entries) {
        final reply = await brain.reply(entry.key, assistantName: 'جوانه');
        expect(reply.intent, entry.value, reason: entry.key);
        expect(reply.text.length, greaterThan(40), reason: entry.key);
        expect(reply.source, ReplySource.offline);
      }
    });

    test('guidance intents: planning, coaching, mood, small talk', () async {
      final brain = offlineBrain();
      expect(
        (await brain.reply(
          'برای کنکور برنامه بچین',
          assistantName: 'جوانه',
        )).intent,
        AssistantIntent.planning,
      );
      expect(
        (await brain.reply(
          'انگیزه ندارم و اهمال‌کاری می‌کنم',
          assistantName: 'جوانه',
        )).intent,
        AssistantIntent.coaching,
      );
      expect(
        (await brain.reply('خیلی خسته‌م', assistantName: 'جوانه')).intent,
        AssistantIntent.mood,
      );
      expect(
        (await brain.reply('مرسی', assistantName: 'جوانه')).intent,
        AssistantIntent.thanks,
      );
    });

    test('status uses real snapshot counts, Persian digits', () async {
      final brain = offlineBrain();
      final reply = await brain.reply(
        'امروز چیکار کنم؟',
        assistantName: 'جوانه',
        snapshot: const AssistantAppSnapshot(
          openTasks: 3,
          tasksDoneToday: 1,
          habitsTotal: 4,
          habitsDoneToday: 2,
          bestStreak: 9,
          goalsTotal: 2,
        ),
      );
      expect(reply.intent, AssistantIntent.status);
      expect(reply.text, contains('۳ کار باز'));
      expect(reply.text, contains('۹ روز'));
    });

    test('status with no data is honest, never invented', () async {
      final reply = await offlineBrain().reply(
        'وضعیتم چطوره؟',
        assistantName: 'جوانه',
      );
      expect(reply.text, contains('لود نشده'));
    });

    test('unknown question falls back honestly', () async {
      final reply = await offlineBrain().reply(
        'قیمت دلار فردا چنده؟',
        assistantName: 'جوانه',
      );
      expect(reply.intent, AssistantIntent.fallback);
      expect(reply.text, contains('نمی‌خوام از خودم دربیارم'));
    });

    test('Arabic-script input still matches', () async {
      final reply = await offlineBrain().reply(
        'برنامه ريزي با صدا چطوره',
        assistantName: 'جوانه',
      );
      expect(reply.intent, AssistantIntent.voicePlanning);
    });
  });

  group('conversation context', () {
    test('name capture is remembered and used', () async {
      final brain = offlineBrain();
      final intro = await brain.reply('اسمم محمدرضاست', assistantName: 'جوانه');
      expect(intro.intent, AssistantIntent.nameCapture);
      expect(brain.memory.userName, 'محمدرضا');
      final hello = await brain.reply('سلام', assistantName: 'جوانه');
      expect(hello.text, contains('محمدرضا'));
    });

    test('«بیشتر بگو» expands the last topic; «دوباره بگو» repeats', () async {
      final brain = offlineBrain();
      final first = await brain.reply(
        'برنامه‌ریزی با صدا چطور کار می‌کنه؟',
        assistantName: 'جوانه',
      );
      final more = await brain.reply('بیشتر بگو', assistantName: 'جوانه');
      expect(more.intent, AssistantIntent.followUp);
      expect(more.text, isNot(first.text));
      expect(more.text, contains('مکث'));
      final again = await brain.reply('دوباره بگو', assistantName: 'جوانه');
      expect(again.text, more.text);
      expect(brain.memory.topics, contains(AssistantIntent.voicePlanning));
    });
  });

  group('online enhancement via proxy only (mock http)', () {
    AssistantBrain brainWith(MockClient client) => AssistantBrain(
      config: const AssistantAiConfig(
        proxyUrl: 'https://proxy.example.com/v1/chat',
      ),
      client: client,
    );

    test('proxy success answers open-ended chat, source is honest, '
        'no key or Authorization leaves the phone', () async {
      var calls = 0;
      final brain = brainWith(
        MockClient((req) async {
          expect(req.url.host, 'proxy.example.com');
          expect(req.headers.containsKey('authorization'), isFalse);
          calls++;
          final body = jsonDecode(req.body) as Map;
          expect(body.containsKey('model'), isFalse);
          expect(body['messages'], isList);
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'یه برنامهٔ سبک بچینیم.'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final reply = await brain.reply(
        'برای کنکور برنامه بچین',
        assistantName: 'جوانه',
      );
      expect(calls, 1);
      expect(reply.source, ReplySource.online);
      expect(reply.text, contains('برنامهٔ سبک'));
    });

    test('known app answers stay offline even with proxy (quota)', () async {
      var calls = 0;
      final brain = brainWith(
        MockClient((_) async {
          calls++;
          return http.Response('{}', 500);
        }),
      );
      final reply = await brain.reply(
        'نسخهٔ ویژه چقدره؟',
        assistantName: 'جوانه',
      );
      expect(calls, 0);
      expect(reply.source, ReplySource.offline);
      expect(reply.text, contains('۱۴۹'));
    });

    test('proxy failure falls back to offline, never fakes', () async {
      final brain = brainWith(
        MockClient((_) async => http.Response('down', 503)),
      );
      final reply = await brain.reply(
        'برای امتحان برنامه بچین',
        assistantName: 'جوانه',
      );
      expect(reply.source, ReplySource.offline);
      expect(reply.intent, AssistantIntent.planning);
      expect(reply.text, contains('برنامه‌ریزی با صدا'));
    });

    test('network exception falls back to offline', () async {
      final brain = brainWith(
        MockClient((_) async => throw http.ClientException('no route')),
      );
      final reply = await brain.reply(
        'یه سؤال کاملاً تازه و ناشناختهٔ xyz',
        assistantName: 'جوانه',
      );
      expect(reply.source, ReplySource.offline);
      expect(reply.intent, AssistantIntent.fallback);
    });

    test('no proxy configured: online off, answered offline', () async {
      final brain = offlineBrain();
      expect(brain.onlineConfigured, isFalse);
      final reply = await brain.reply(
        'برای کنکور برنامه بچین',
        assistantName: 'جوانه',
      );
      expect(reply.source, ReplySource.offline);
      expect(reply.text, isNotEmpty);
    });

    test('non-HTTPS proxy URL is refused (online stays off)', () {
      const config = AssistantAiConfig(
        proxyUrl: 'http://proxy.example.com/v1/chat',
      );
      expect(config.onlineConfigured, isFalse);
      expect(config.proxyUri, isNull);
    });
  });
}
