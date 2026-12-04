import 'dart:convert';
import 'dart:developer';

import 'package:dating/app.dart';
import 'package:dating/core/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final state = DatingState();
  final navigator = GlobalKey<NavigatorState>();
  runApp(DatingApp(state: state, navigatorKey: navigator, holdSplash: true));

  registerExtension('ext.dating.screens', (_, _) async {
    return ServiceExtensionResponse.result(
      jsonEncode({
        'screens': [
          for (final screen in Screen.values)
            {
              'name': screen.name,
              'height': switch (screen) {
                Screen.fillProfile || Screen.passions => 953,
                Screen.editProfile => 1071,
                Screen.discoverDetail => 971,
                _ => 760,
              },
            },
        ],
      }),
    );
  });

  registerExtension('ext.dating.capture', (_, values) async {
    final screen = Screen.values.asNameMap()[values['screen']];
    if (screen == null || navigator.currentState == null) {
      return ServiceExtensionResponse.error(
        ServiceExtensionResponse.invalidParams,
        'A valid screen and a mounted app are required.',
      );
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final theme = values['theme'] == 'dark' ? ThemeMode.dark : ThemeMode.light;
    final changingTheme = state.theme != theme;
    state.change(() {
      state.theme = theme;
      state.selected = screen == Screen.chatPhotos ? rickyPerson : kyara;
    });
    if (changingTheme) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await WidgetsBinding.instance.endOfFrame;
    }
    navigator.currentState!.pushNamedAndRemoveUntil(screen.name, (_) => false);
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 620));
    await WidgetsBinding.instance.endOfFrame;
    return ServiceExtensionResponse.result('{"ready":true}');
  });
}
