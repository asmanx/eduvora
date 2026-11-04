import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/network/api_client.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/auth_scope.dart';
import '../features/classes/data/repositories/class_repository.dart';
import '../features/classes/presentation/classes_controller.dart';
import '../features/classes/presentation/classes_scope.dart';
import 'router/app_router.dart';

class EduvoraApp extends StatefulWidget {
  const EduvoraApp({super.key});

  @override
  State<EduvoraApp> createState() => _EduvoraAppState();
}

class _EduvoraAppState extends State<EduvoraApp> {
  late final AuthController _auth;
  late final ClassesController _classes;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final api = ApiClient();
    _auth = AuthController(repository: AuthRepository(api: api));
    _classes = ClassesController(
      repository: ClassRepository(api: api),
      auth: _auth,
    );
    _router = createAppRouter(_auth);
    _auth.restore();
  }

  @override
  void dispose() {
    _router.dispose();
    _classes.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      controller: _auth,
      child: ClassesScope(
        controller: _classes,
        child: MaterialApp.router(
          title: 'Eduvora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: _router,
        ),
      ),
    );
  }
}
