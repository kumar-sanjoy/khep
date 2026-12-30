import 'package:flutter/material.dart';
import 'ledger_controller.dart';

class LedgerScope extends InheritedNotifier<LedgerController> {
  const LedgerScope({
    super.key,
    required LedgerController controller,
    required super.child,
  }) : super(notifier: controller);

  static LedgerController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LedgerScope>();
    assert(scope != null, 'No LedgerScope found in context');
    return scope!.notifier!;
  }
}
