import 'package:flutter/material.dart';

import 'core/state.dart';
import 'screens/auth.dart';
import 'screens/discovery.dart';
import 'screens/messaging.dart';
import 'screens/profile.dart';
import 'screens/settings.dart';

class DatingApp extends StatefulWidget {
  const DatingApp({
    super.key,
    this.state,
    this.navigatorKey,
    this.holdSplash = false,
  });

  final DatingState? state;
  final GlobalKey<NavigatorState>? navigatorKey;
  final bool holdSplash;

  @override
  State<DatingApp> createState() => _DatingAppState();
}

class _DatingAppState extends State<DatingApp> {
  late final state = widget.state ?? DatingState();

  @override
  void dispose() {
    if (widget.state == null) state.dispose();
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final paper = dark ? const Color(0xff131313) : const Color(0xfffdfdfd);
    final color = ColorScheme.fromSeed(
      seedColor: const Color(0xfff43954),
      brightness: brightness,
      surface: paper,
      primary: const Color(0xfff43954),
      onPrimary: Colors.white,
      onSurface: dark ? Colors.white : const Color(0xff171717),
    );
    return ThemeData(
      colorScheme: color,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: paper,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 14)),
      sliderTheme: SliderThemeData(
        trackHeight: 2,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        inactiveTrackColor: dark
            ? const Color(0xff4a4a4a)
            : const Color(0xffededed),
      ),
    );
  }

  Widget _page(Screen screen) => switch (screen) {
    Screen.splash => SplashPage(hold: widget.holdSplash),
    Screen.welcome => const IntroPage(),
    Screen.login ||
    Screen.forgot ||
    Screen.reset ||
    Screen.signUp ||
    Screen.otp => AuthPage(screen),
    Screen.makeProfile => const IntroPage(makeProfile: true),
    Screen.fillProfile => const ProfileEditor(),
    Screen.passions => const ProfileEditor(showPassions: true),
    Screen.location => const LocationPage(),
    Screen.photos => const PhotosPage(),
    Screen.profile => const DiscoveryPage(profile: true),
    Screen.editProfile => const ProfileEditor(edit: true),
    Screen.discover => const DiscoveryPage(),
    Screen.discoverDetail => const DiscoverDetailPage(),
    Screen.match => const MatchPage(),
    Screen.community => const CommunityPage(),
    Screen.notifications => const NotificationsPage(),
    Screen.filter => const FilterPage(),
    Screen.settings => const SettingsPage(),
    Screen.basicInfo => const BasicInfoPage(),
    Screen.pushNotifications => const PushPage(),
    Screen.chats => const ChatsPage(),
    Screen.conversation => const ConversationPage(),
    Screen.chatPhotos => const ConversationPage(attachments: true),
    Screen.audioIncoming => const CallPage(video: false, active: false),
    Screen.audioActive => const CallPage(video: false, active: true),
    Screen.videoIncoming => const CallPage(video: true, active: false),
    Screen.videoActive => const CallPage(video: true, active: true),
    Screen.pro => const ProPage(),
  };

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: state,
    builder: (context, _) => DatingScope(
      state: state,
      child: MaterialApp(
        title: 'Dating',
        debugShowCheckedModeBanner: false,
        navigatorKey: widget.navigatorKey,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: state.theme,
        initialRoute: Screen.splash.name,
        onGenerateRoute: (settings) {
          final screen =
              Screen.values.asNameMap()[settings.name] ?? Screen.splash;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => _page(screen),
          );
        },
        builder: (context, child) => ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
}
