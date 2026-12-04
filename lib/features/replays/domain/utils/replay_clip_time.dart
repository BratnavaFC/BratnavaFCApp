import '../entities/replay_clip.dart';

/// O arquivo é nomeado no momento do lance, no formato HHmmss_tipo_FULL.mp4.
/// Uploads antigos podem ter uma data de registro diferente do horário do lance.
String? replayClipFilenameTime(ReplayClip clip) {
  for (final source in [clip.objectKey, clip.videoUrl]) {
    if (source == null || source.isEmpty) continue;
    var path = source.split('?').first.split('#').first;
    try {
      path = Uri.decodeComponent(path);
    } on FormatException {
      // Mantém o caminho original quando há um escape inválido.
    }
    final filename = path.split(RegExp(r'[/\\]')).last;
    final match = RegExp(r'^(\d{2})(\d{2})(\d{2})[_-]').firstMatch(filename);
    if (match == null) continue;
    final hours = int.parse(match[1]!);
    final minutes = int.parse(match[2]!);
    final seconds = int.parse(match[3]!);
    if (hours > 23 || minutes > 59 || seconds > 59) continue;
    return '${match[1]}:${match[2]}:${match[3]}';
  }
  return null;
}
