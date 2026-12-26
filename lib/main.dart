import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'achievement_toast.dart';
import 'screens/home.dart';
import 'services/audio.dart';
import 'screens/splash.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = GameState();
  await state.load();
  // Never block first frame on audio: browsers may hold playback
  // until the first user gesture.
  SvAudio.instance.applySettings(
    track: state.musicTrack,
    volume: state.musicVolume,
    sfxOn: state.sfxOn,
  );
  runApp(SafarVazhehaApp(state: state));
}

class SafarVazhehaApp extends StatelessWidget {
  final GameState state;
  const SafarVazhehaApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'سفر واژه‌ها',
          debugShowCheckedModeBanner: false,
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: svTheme(largeFont: state.largeFont),
          builder: (context, child) => AchievementToastOverlay(
            state: state,
            child: child ?? const SizedBox.shrink(),
          ),
          home: _Root(state: state),
        );
      },
    );
  }
}

class _Root extends StatefulWidget {
  final GameState state;
  const _Root({required this.state});

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _splashDone = false;

  void _afterSplash() {
    if (!mounted) return;
    setState(() => _splashDone = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.state.seenTutorial) {
        showTutorial(context, widget.state);
      }
    });
  }

  @override
  Widget build(BuildContext context) => _splashDone
      ? HomeScreen(state: widget.state)
      : SplashScreen(onDone: _afterSplash);
}
