enum Tipo {
  comprimido(
    'Comprimido',
    'comprimido',
    'comprimidos',
    'comp.',
    ['mg', 'g', 'mcg', 'UI'],
    [Embalagem.caixa, Embalagem.cartela, Embalagem.avulso],
  ),
  capsula(
    'Cápsula',
    'cápsula',
    'cápsulas',
    'cáps.',
    ['mg', 'g', 'mcg', 'UI'],
    [Embalagem.caixa, Embalagem.cartela, Embalagem.avulso],
  ),
  sache(
    'Sachê',
    'sachê',
    'sachês',
    'sachê',
    ['mg', 'g'],
    [Embalagem.caixa, Embalagem.avulso],
  ),
  liquido(
    'Líquido (ml)',
    'ml',
    'ml',
    'ml',
    ['mg/ml', 'mg/5ml'],
    [Embalagem.frasco],
  ),
  gotas(
    'Gotas',
    'gota',
    'gotas',
    'gotas',
    ['mg/ml', 'mg/gota'],
    [Embalagem.frasco],
  );

  const Tipo(
    this.rotulo,
    this.singular,
    this.plural,
    this.abreviado,
    this.unidadesDosagem,
    this.embalagens,
  );
  final String rotulo;
  final String singular;
  final String plural;
  final String abreviado;
  final List<String> unidadesDosagem;
  final List<Embalagem> embalagens;

  static Tipo de(String nome) =>
      values.firstWhere((t) => t.name == nome, orElse: () => comprimido);

  double passo({required bool podePartir}) => switch (this) {
    comprimido when podePartir => 0.25,
    liquido => 0.5,
    _ => 1,
  };

  List<double> dosesRapidas({required bool podePartir}) => switch (this) {
    comprimido when podePartir => const [0.25, 0.5, 1, 2],
    liquido => const [2.5, 5, 10],
    gotas => const [10, 20, 30],
    _ => const [1, 2, 3],
  };

  String descricao({required bool podePartir}) => switch (this) {
    comprimido when podePartir => 'comprimido que pode partir',
    liquido => 'líquido (ml)',
    gotas => plural,
    _ => singular,
  };
}

enum Embalagem {
  caixa('Caixa'),
  cartela('Cartela'),
  frasco('Frasco'),
  avulso('Avulso');

  const Embalagem(this.rotulo);
  final String rotulo;

  static Embalagem de(String nome) =>
      values.firstWhere((e) => e.name == nome, orElse: () => caixa);
}
