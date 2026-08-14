import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'presentation/ime_keyboard/ime_keyboard_view.dart';
import 'presentation/ime_keyboard/keyboard_controller.dart';

/// Entry point used by the Android Input Method Service.
///
/// This is intentionally separate from the normal Flutter `main()` entry
/// point because the keyboard runs as its own Flutter UI.
@pragma('vm:entry-point')
void keyboardMain() {
  developer.log(
    'keyboardMain START',
    name: 'IME_DART',
  );

  runApp(const _ImeRoot());
  developer.log(
    'keyboardMain RUNAPP',
    name: 'IME_DART',
  );
}

class _ImeRoot extends StatefulWidget {
  const _ImeRoot();

  @override
  State<_ImeRoot> createState() => _ImeRootState();
}

class _ImeRootState extends State<_ImeRoot> {
  late final KeyboardController _controller;
  late final ThemeData _darkTheme;
  late final ThemeData _lightTheme;

  @override
  void initState() {
    super.initState();
    developer.log(
      '_ImeRootState.initState',
      name: 'IME_DART',
    );

    _controller = KeyboardController();
    _darkTheme = AppTheme.dark();
    _lightTheme = AppTheme.light();
    developer.log(
      'KeyboardController created',
      name: 'IME_DART',
    );
  }

  @override
  void dispose() {
    developer.log(
      '_ImeRootState.dispose',
      name: 'IME_DART',
    );

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller.themeListenable,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _controller.isLightTheme ? _lightTheme : _darkTheme,
          home: Material(
            color: Colors.transparent,
            child: SizedBox.expand(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ImeKeyboardView(
                  controller: _controller,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
