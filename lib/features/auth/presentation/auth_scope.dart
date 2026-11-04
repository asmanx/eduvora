import 'package:flutter/widgets.dart';

import 'auth_controller.dart';

/// Menyediakan [AuthController] ke seluruh widget di bawahnya.
class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Ikut membangun ulang widget saat status login berubah.
  static AuthController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope tidak ditemukan di atas widget ini.');
    return scope!.notifier!;
  }

  /// Untuk memanggil aksi (signIn/signOut) tanpa membangun ulang widget.
  static AuthController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope tidak ditemukan di atas widget ini.');
    return scope!.notifier!;
  }
}
