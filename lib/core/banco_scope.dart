import 'package:flutter/widgets.dart';

import 'banco.dart';

class BancoScope extends InheritedWidget {
  const BancoScope({super.key, required this.banco, required super.child});

  final Banco banco;

  static Banco of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BancoScope>()!.banco;

  @override
  bool updateShouldNotify(BancoScope old) => banco != old.banco;
}
