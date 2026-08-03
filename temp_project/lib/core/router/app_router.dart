import 'package:go_router/go_router.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/keyboard_preview/keyboard_preview_screen.dart';

/// Single declarative route tree, per Phase 1's Flutter architecture doc.
/// Route guards (auth redirect, plan-tier gating) get added here in later
/// phases as a `redirect:` callback — kept flat and ungated for Phase 3.
class AppRouter {
  AppRouter._();

  static const home = '/';
  static const keyboardPreview = '/keyboard-preview';

  static final router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: keyboardPreview,
        name: 'keyboardPreview',
        builder: (context, state) => const KeyboardPreviewScreen(),
      ),
    ],
  );
}
