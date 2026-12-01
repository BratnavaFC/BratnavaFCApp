/// Converte o início da partida e o tempo transcorrido no horário de relógio
/// usado pelo registro de gols (HH:mm codificado nos dois componentes legados).
int calculateGoalClockValue(DateTime startedAt, int elapsedSeconds) {
  final safeElapsed = elapsedSeconds < 0 ? 0 : elapsedSeconds;
  final occurredAt = startedAt.add(Duration(seconds: safeElapsed));
  return occurredAt.hour * 60 + occurredAt.minute;
}
