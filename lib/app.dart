import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/tema.dart';
import 'features/ajustes/ajustes_page.dart';
import 'features/compras/compras_page.dart';
import 'features/hoje/hoje_page.dart';
import 'features/remedios/remedios_page.dart';

class RemederApp extends StatelessWidget {
  const RemederApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Remeder',
    debugShowCheckedModeBanner: false,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: temaRemeder(),
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      minScaleFactor: 1.0,
      maxScaleFactor: 2.0,
      child: child!,
    ),
    home: const Navegacao(),
  );
}

class Navegacao extends StatefulWidget {
  const Navegacao({super.key});

  @override
  State<Navegacao> createState() => _NavegacaoState();
}

class _NavegacaoState extends State<Navegacao> {
  int _i = 0;

  static const _paginas = <Widget>[
    HojePage(),
    RemediosPage(),
    ComprasPage(),
    AjustesPage(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Remeder')),
    body: _paginas[_i],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _i,
      onDestinationSelected: (i) => setState(() => _i = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.today_outlined),
          selectedIcon: Icon(Icons.today),
          label: 'Hoje',
        ),
        NavigationDestination(
          icon: Icon(Icons.medication_outlined),
          selectedIcon: Icon(Icons.medication),
          label: 'Remédios',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_cart_outlined),
          selectedIcon: Icon(Icons.shopping_cart),
          label: 'Compras',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Ajustes',
        ),
      ],
    ),
  );
}
