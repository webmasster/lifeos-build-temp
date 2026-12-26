import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/coach_commands.dart';

/// Unit tests for the Head Coach command parser (v3).
///
/// The coach header input is NOT a chatbot: every recognised input
/// runs a real action. These tests pin the parser's contract so a
/// wording change cannot silently route a command to the wrong page.
void main() {
  group('parseCoachCommand', () {
    test('تمرکز starts a focus session', () {
      expect(parseCoachCommand('تمرکز'), CoachCommand.startFocus);
      expect(parseCoachCommand('شروع تمرکز'), CoachCommand.startFocus);
      expect(parseCoachCommand('  تمرکز ۲۵ دقیقه  '), CoachCommand.startFocus);
    });

    test('وظیفه جدید opens the editor, plain وظیفه opens tasks', () {
      expect(parseCoachCommand('وظیفه جدید'), CoachCommand.newTask);
      expect(parseCoachCommand('وظیفه بساز'), CoachCommand.newTask);
      expect(parseCoachCommand('وظیفه'), CoachCommand.openTasks);
      expect(parseCoachCommand('کارها'), CoachCommand.openTasks);
    });

    test('habits, fitness, nutrition, home, calendar, settings',
        () {
      expect(parseCoachCommand('عادت‌ها'), CoachCommand.openHabits);
      expect(parseCoachCommand('ورزش'), CoachCommand.openFitness);
      expect(parseCoachCommand('پیشنهاد حرکت امروز'), CoachCommand.openFitness);
      expect(parseCoachCommand('تغذیه'), CoachCommand.openNutrition);
      expect(parseCoachCommand('برنامه امروز'), CoachCommand.openHome);
      expect(parseCoachCommand('تقویم'), CoachCommand.openCalendar);
      expect(parseCoachCommand('تنظیمات'), CoachCommand.openSettings);
    });

    test('quit and learning', () {
      expect(parseCoachCommand('ترک'), CoachCommand.openQuit);
      expect(parseCoachCommand('یادگیری'), CoachCommand.openLearning);
    });

    test('Arabic ي/ك normalise to Persian ی/ک', () {
      expect(parseCoachCommand('تمركز'), CoachCommand.startFocus);
      expect(parseCoachCommand('وظيفه جديد'), CoachCommand.newTask);
    });

    test('empty and unknown input is unknown, never a guess', () {
      expect(parseCoachCommand(''), CoachCommand.unknown);
      expect(parseCoachCommand('   '), CoachCommand.unknown);
      expect(parseCoachCommand('سلام'), CoachCommand.unknown);
      expect(parseCoachCommand('هوا چطور است؟'), CoachCommand.unknown);
    });
  });
}
