import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/ime_keyboard/ime_keyboard_view.dart';
import 'presentation/ime_keyboard/keyboard_controller.dart';

@pragma('vm:entry-point')
void keyboardMain() {
  runApp(const _ImeRoot());
}

class _ImeRoot extends StatefulWidget {
  const _ImeRoot();

  @override
  State<_ImeRoot> createState() => _ImeRootState();
}

class _ImeRootState extends State<_ImeRoot> {
  final KeyboardController _controller = KeyboardController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _controller.isLightTheme ? AppTheme.light() : AppTheme.dark(),
        home: Material(
          color: Colors.transparent,
          child: ImeKeyboardView(controller: _controller),
        ),
      ),
    );
  }
}
