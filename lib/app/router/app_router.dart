import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import 'route_names.dart';

final appRouter = GoRouter(
  initialLocation: RouteNames.welcome,
  routes: [
    GoRoute(
      path: RouteNames.welcome,
      builder: (_, _) => const WelcomeScreen(),
    ),
    GoRoute(
      path: RouteNames.login,
      builder: (_, _) => const LoginScreen(),
    ),
    GoRoute(
      path: RouteNames.register,
      builder: (_, _) => const RegisterScreen(),
    ),
    GoRoute(
      path: RouteNames.home,
      builder: (_, _) => const HomeScreen(),
    ),
  ],
);