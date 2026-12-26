import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/profile/profile_repository.dart';

void main() {
  test('empty name is invalid', () {
    expect(
      validateProfile(
        '',
        const TimeOfDay(hour: 7, minute: 0),
        const TimeOfDay(hour: 23, minute: 0),
      ),
      isNotNull,
    );
    expect(
      validateProfile(
        '   ',
        const TimeOfDay(hour: 7, minute: 0),
        const TimeOfDay(hour: 23, minute: 0),
      ),
      isNotNull,
    );
  });

  test('equal wake and sleep times are invalid', () {
    expect(
      validateProfile(
        'محمدرضا',
        const TimeOfDay(hour: 7, minute: 0),
        const TimeOfDay(hour: 7, minute: 0),
      ),
      isNotNull,
    );
  });

  test('valid profile passes', () {
    expect(
      validateProfile(
        'محمدرضا',
        const TimeOfDay(hour: 6, minute: 30),
        const TimeOfDay(hour: 23, minute: 0),
      ),
      isNull,
    );
  });

  test('HH:mm format and parse round-trip', () {
    expect(formatHHmm(const TimeOfDay(hour: 6, minute: 5)), '06:05');
    expect(parseHHmm('23:45'), const TimeOfDay(hour: 23, minute: 45));
    expect(parseHHmm('bogus'), const TimeOfDay(hour: 7, minute: 0));
  });
}
