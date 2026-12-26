import 'app_locale.dart';

/// Voice-or-type field strings: the unified dictation affordance
/// (`VoiceOrTypeField`) that sits beside typing in journal,
/// tasks, planning, nutrition, exercise and every other
/// management surface. Display copy only — recognition locale
/// follows the app language (see `voiceSpeechServiceProvider`),
/// and every failure message names the typed fallback, because
/// typing is always available and never blocked by the mic.
extension VoiceTypeStrings on AppStrings {
  /// Mic button tooltip / semantics label (idle).
  String get vtSpeak => _vt(language, 'vtSpeak');

  /// Mic button tooltip / semantics label while listening.
  String get vtStop => _vt(language, 'vtStop');

  /// Listening status (tooltip while starting, live semantics).
  String get vtListening => _vt(language, 'vtListening');

  /// Default hint when the caller supplies no decoration.
  String get vtHint => _vt(language, 'vtHint');

  /// Microphone permission denied — typing still works.
  String get vtPermissionDenied => _vt(language, 'vtPermissionDenied');

  /// No speech recognizer on this device — typing still works.
  String get vtUnavailable => _vt(language, 'vtUnavailable');

  /// Recognition kept failing — retry or type.
  String get vtError => _vt(language, 'vtError');
}

String _vt(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'vtSpeak': {
    AppLanguage.fa: 'با صدا بنویس',
    AppLanguage.en: 'Dictate by voice',
    AppLanguage.ar: 'الإملاء بالصوت',
    AppLanguage.es: 'Dictar por voz',
    AppLanguage.de: 'Mit Stimme diktieren',
    AppLanguage.fr: 'Dicter à la voix',
  },
  'vtStop': {
    AppLanguage.fa: 'توقف ضبط صدا',
    AppLanguage.en: 'Stop dictation',
    AppLanguage.ar: 'إيقاف الإملاء',
    AppLanguage.es: 'Detener el dictado',
    AppLanguage.de: 'Diktat stoppen',
    AppLanguage.fr: 'Arrêter la dictée',
  },
  'vtListening': {
    AppLanguage.fa: 'دارم گوش می‌دم…',
    AppLanguage.en: 'Listening…',
    AppLanguage.ar: 'أستمع…',
    AppLanguage.es: 'Escuchando…',
    AppLanguage.de: 'Ich höre zu…',
    AppLanguage.fr: 'Écoute en cours…',
  },
  'vtHint': {
    AppLanguage.fa: 'بنویس یا میکروفون رو بزن و بگو…',
    AppLanguage.en: 'Type, or tap the mic and speak…',
    AppLanguage.ar: 'اكتب، أو اضغط الميكروفون وتحدّث…',
    AppLanguage.es: 'Escribe o toca el micrófono y habla…',
    AppLanguage.de: 'Tippen oder Mikrofon antippen und sprechen…',
    AppLanguage.fr: 'Écris, ou touche le micro et parle…',
  },
  'vtPermissionDenied': {
    AppLanguage.fa: 'اجازهٔ میکروفون داده نشد؛ می‌تونی تایپ کنی.',
    AppLanguage.en:
        'Microphone permission was not given; you can type instead.',
    AppLanguage.ar: 'لم يُمنح إذن الميكروفون؛ يمكنك الكتابة بدلًا من ذلك.',
    AppLanguage.es:
        'No se dio permiso al micrófono; puedes escribir en su lugar.',
    AppLanguage.de:
        'Keine Mikrofon-Erlaubnis erteilt; du kannst stattdessen tippen.',
    AppLanguage.fr:
        'Permission du micro non accordée ; tu peux écrire à la place.',
  },
  'vtUnavailable': {
    AppLanguage.fa:
        'تشخیص گفتار روی این دستگاه در دسترس نیست؛ می‌تونی تایپ کنی.',
    AppLanguage.en:
        'Speech recognition is not available on this device; you can type instead.',
    AppLanguage.ar:
        'التعرّف على الكلام غير متاح على هذا الجهاز؛ يمكنك الكتابة بدلًا من ذلك.',
    AppLanguage.es:
        'El reconocimiento de voz no está disponible en este dispositivo; puedes escribir en su lugar.',
    AppLanguage.de:
        'Spracherkennung ist auf diesem Gerät nicht verfügbar; du kannst stattdessen tippen.',
    AppLanguage.fr:
        'La reconnaissance vocale n’est pas disponible sur cet appareil ; tu peux écrire à la place.',
  },
  'vtError': {
    AppLanguage.fa: 'صدات رو نشنیدم؛ دوباره امتحان کن یا تایپ کن.',
    AppLanguage.en: 'I could not hear you; try again or type instead.',
    AppLanguage.ar: 'لم أستطع سماعك؛ حاول مرة أخرى أو اكتب بدلًا من ذلك.',
    AppLanguage.es:
        'No pude escucharte; inténtalo de nuevo o escribe en su lugar.',
    AppLanguage.de:
        'Ich konnte dich nicht hören; versuch es noch einmal oder tippe stattdessen.',
    AppLanguage.fr: 'Je n’ai pas pu t’entendre ; réessaie ou écris à la place.',
  },
};
