import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/classes/presentation/screens/class_detail_screen.dart';
import '../../features/classes/presentation/screens/class_list_screen.dart';
import '../../features/classes/presentation/screens/create_class_screen.dart';
import '../../features/classes/presentation/screens/join_class_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import 'route_names.dart';

const _publicPaths = {
  RouteNames.welcome,
  RouteNames.login,
  RouteNames.register,
};

/// Router aplikasi. Halaman diatur otomatis berdasarkan status login:
/// - memeriksa sesi  : tampil splash
/// - belum login     : hanya Welcome, Login, Register
/// - sudah login     : Welcome/Login/Register dialihkan ke Home
GoRouter createAppRouter(AuthController auth) {
  return GoRouter(
    initialLocation: RouteNames.welcome,
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;

      if (auth.status == AuthStatus.checking) {
        return path == RouteNames.splash ? null : RouteNames.splash;
      }

      if (auth.isAuthenticated) {
        final leaveAuthPages =
            _publicPaths.contains(path) || path == RouteNames.splash;
        return leaveAuthPages ? RouteNames.home : null;
      }

      // Belum login.
      final allowed = _publicPaths.contains(path);
      return allowed ? null : RouteNames.welcome;
    },
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: RouteNames.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(path: RouteNames.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: RouteNames.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(path: RouteNames.home, builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: RouteNames.classes,
        builder: (_, _) => const ClassListScreen(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const CreateClassScreen()),
          GoRoute(path: 'join', builder: (_, _) => const JoinClassScreen()),
          GoRoute(
            path: ':id',
            builder: (_, state) =>
                ClassDetailScreen(classId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
}
