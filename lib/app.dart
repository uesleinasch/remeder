import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/tema.dart';
import 'features/ajustes/ajustes_page.dart';
import 'features/compras/compras_page.dart';
import 'features/hoje/dose_detalhe_page.dart';
import 'features/remedios/remedio_detalhe_page.dart';
import 'features/hoje/hoje_page.dart';
import 'features/remedios/remedios_page.dart';
import 'features/viagem/mala_page.dart';
import 'features/viagem/viagens_page.dart';

final navegador = GlobalKey<NavigatorState>();

void abrirDose(int horarioId, DateTime previstaPara) =>
    navegador.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            DoseDetalhePage(horarioId: horarioId, previstaPara: previstaPara),
      ),
    );

void abrirRemedio(int remedioId) => navegador.currentState?.push(
  MaterialPageRoute<void>(
    builder: (_) => RemedioDetalhePage(remedioId: remedioId),
  ),
);

void abrirConferencia(int viagemId) => navegador.currentState?.push(
  MaterialPageRoute<void>(builder: (_) => ConferenciaPage(viagemId: viagemId)),
);

class RemederApp extends StatelessWidget {
  const RemederApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Remeder',
    navigatorKey: navegador,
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
    appBar: AppBar(
      title: const Text('Remeder'),
      actions: [
        IconButton(
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.luggage_outlined),
          tooltip: 'Viagens',
          onPressed: () => abrirViagens(context),
        ),
      ],
    ),
    body: _paginas[_i],
    bottomNavigationBar: BarraDeAbas(
      atual: _i,
      onTroca: (i) => setState(() => _i = i),
    ),
  );
}

class BarraDeAbas extends StatelessWidget {
  const BarraDeAbas({super.key, required this.atual, required this.onTroca});
  final int atual;
  final ValueChanged<int> onTroca;

  static const _abas = [
    (Icons.today_outlined, Icons.today, 'Hoje'),
    (Icons.medication_outlined, Icons.medication, 'Remédios'),
    (Icons.shopping_cart_outlined, Icons.shopping_cart, 'Compras'),
    (Icons.settings_outlined, Icons.settings, 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final c = tema.colorScheme;
    return Material(
      color: c.surfaceContainer,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (i, (vazio, cheio, rotulo)) in _abas.indexed)
                _aba(tema, i == atual, vazio, cheio, rotulo, () => onTroca(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aba(
    ThemeData tema,
    bool ativa,
    IconData vazio,
    IconData cheio,
    String rotulo,
    VoidCallback onTap,
  ) {
    final c = tema.colorScheme;
    final cor = ativa ? c.onPrimaryContainer : c.onSurface;
    final forma = BorderRadius.circular(16);
    return Semantics(
      selected: ativa,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: forma,
        child: Ink(
          width: 80,
          padding: EdgeInsets.fromLTRB(0, ativa ? 6 : 0, 0, ativa ? 8 : 0),
          decoration: ativa
              ? BoxDecoration(color: c.primaryContainer, borderRadius: forma)
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              SizedBox(
                width: 64,
                height: 32,
                child: Center(child: Icon(ativa ? cheio : vazio, color: cor)),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rotulo,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: cor,
                    fontWeight: ativa ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
