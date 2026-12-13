/// Dia do jogo: vira à meia-noite de Brasília (UTC−3, sem horário de
/// verão), igual para todos os jogadores do mundo.
///
/// [gameClock] converte um instante real num `DateTime` UTC cujos campos
/// (ano, mês, dia, hora) são a hora de Brasília. Use-o só na entrada: as
/// funções de data (`dayKey`, `monthKey`, `mondayOf`, sementes do diário)
/// leem os campos UTC do valor recebido e não convertem de novo.
library;

/// Diferença de Brasília para o UTC.
const gameDayOffset = Duration(hours: -3);

/// Instante real → relógio do jogo (UTC com campos de Brasília).
DateTime gameClock(DateTime t) => t.toUtc().add(gameDayOffset);

/// Relógio do jogo agora.
DateTime gameNow() => gameClock(DateTime.now());

/// Relógio do jogo → instante real (inverso de [gameClock]).
DateTime realInstant(DateTime gameTime) => gameTime.subtract(gameDayOffset);
