import 'package:flutter/widgets.dart';

import 'classes_controller.dart';

/// Menyediakan [ClassesController] ke seluruh widget di bawahnya.
class ClassesScope extends InheritedNotifier<ClassesController> {
  const ClassesScope({
    super.key,
    required ClassesController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Ikut membangun ulang widget saat data kelas berubah.
  static ClassesController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ClassesScope>();
    assert(scope != null, 'ClassesScope tidak ditemukan di atas widget ini.');
    return scope!.notifier!;
  }

  /// Untuk memanggil aksi tanpa membangun ulang widget.
  static ClassesController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ClassesScope>();
    assert(scope != null, 'ClassesScope tidak ditemukan di atas widget ini.');
    return scope!.notifier!;
  }
}
