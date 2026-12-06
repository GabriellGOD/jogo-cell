/// Números da economia de diamantes (resumo e motivos em docs/economia.md).
///
/// Preços de itens, dicas e reviver ficam em `features/shop/items.dart`;
/// o prêmio do diário em `features/shop/daily_reward.dart`.
library;

/// A cada 10 fases da trilha concluídas pela primeira vez (fases 10, 20…).
const stageMilestoneEvery = 10;
const stageMilestoneDiamonds = 5;

/// Novo recorde pessoal (infinito ou jogo de pontuação): no máximo uma
/// vez por dia por jogo, para não valer a pena "subir de 1 em 1 ponto".
const recordDiamonds = 3;

/// Anúncios com prêmio na loja por dia.
const adsPerDay = 5;

/// Prêmio das conquistas por nível.
const tierDiamonds = [10, 25, 60, 150];

/// Conquistas secretas.
const secretDiamonds = 40;

String dayKey(DateTime d) {
  final u = d.toUtc();
  return '${u.year}-${u.month.toString().padLeft(2, '0')}-${u.day.toString().padLeft(2, '0')}';
}
