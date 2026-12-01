String _stripTimezone(String raw) => raw
    .replaceFirst(RegExp(r'Z$', caseSensitive: false), '')
    .replaceFirst(RegExp(r'([+-]\d{2}:\d{2})$'), '');

DateTime _parseWallTime(String? raw, {DateTime? fallback}) {
  if (raw == null || raw.isEmpty) return fallback ?? DateTime.now();
  return DateTime.tryParse(_stripTimezone(raw)) ?? fallback ?? DateTime.now();
}

DateTime? _parseWallTimeOrNull(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(_stripTimezone(raw));
}

bool _hasExplicitTimezone(String raw) =>
    RegExp(r'(?:Z|[+-]\d{2}:?\d{2})$', caseSensitive: false)
        .hasMatch(raw.trim());

DateTime? _parseInstantOrNull(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final value = raw.trim();
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return null;

  // Alguns endpoints antigos serializam instantes UTC sem o sufixo Z. Nesses
  // casos, DateTime.parse assumiria o fuso do aparelho e exibiria três horas a
  // mais no Brasil. Datas sem fuso neste método são, por contrato, UTC.
  final utc = _hasExplicitTimezone(value)
      ? parsed.toUtc()
      : DateTime.utc(
          parsed.year,
          parsed.month,
          parsed.day,
          parsed.hour,
          parsed.minute,
          parsed.second,
          parsed.millisecond,
          parsed.microsecond,
        );
  return utc.toLocal();
}

/// Parseia data da API preservando o horario literal recebido.
///
/// Datas de partida no PatotasApp sao horarios do dominio: se o admin salva
/// 21:00, todos os clientes devem exibir 21:00, independente do fuso do
/// dispositivo.
DateTime parseApiDate(String? raw, {DateTime? fallback}) =>
    _parseWallTime(raw, fallback: fallback);

/// Parseia data da API. Retorna null se a string for invalida.
DateTime? parseApiDateOrNull(String? raw) => _parseWallTimeOrNull(raw);

/// Parseia um instante UTC da API e o converte para o horário local.
///
/// Use para auditoria, notificações e datas de ações. Para horários de domínio
/// (partida marcada para 21:00), use [parseApiDate].
DateTime parseApiInstant(String? raw, {DateTime? fallback}) =>
    _parseInstantOrNull(raw) ?? fallback ?? DateTime.now();

/// Versão anulável de [parseApiInstant].
DateTime? parseApiInstantOrNull(String? raw) => _parseInstantOrNull(raw);

class AppDateUtils {
  const AppDateUtils._();

  /// Parseia string ISO-8601 preservando o horario literal. Nunca retorna null.
  static DateTime parseOrNow(String? raw) => _parseWallTime(raw);

  /// Parseia string ISO-8601 preservando o horario literal.
  static DateTime? parse(String? raw) => _parseWallTimeOrNull(raw);
}
