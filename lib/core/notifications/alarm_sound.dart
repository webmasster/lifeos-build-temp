/// Alarm sound choice — Phase 2 (F-00), signed Phase 1 decision #4.
///
/// Calm chime by default, with a ringing-alarm option in Settings.
/// The choice is tone only: both sounds go through the alarm
/// notification channel + `fullScreenIntent` + the ringing page, so
/// either one fires on a silent phone. The audible difference is
/// which sound the native ringing service loops on the ALARM audio
/// stream (see `alarm_ringing.dart`).
enum AlarmSound {
  /// Gentle bundled chime (`android/.../res/raw/alarm_chime.ogg`,
  /// same resource name as the old .wav; 30 s loop).
  chime,

  /// The device's own alarm tone (system default alarm sound).
  ringing;

  String get storageValue => name;

  static AlarmSound fromStorage(String? value) {
    return AlarmSound.values.firstWhere(
      (s) => s.name == value,
      orElse: () => AlarmSound.chime,
    );
  }
}
