import 'package:clarity_flutter/clarity_flutter.dart';
import 'package:flutter/material.dart';

class ClarityRouteObserver extends NavigatorObserver {
  static const _screenNames = {
    '/splash': 'splash',
    '/login': 'login',
    '/login/email': 'login_email',
    '/register': 'registro',
    '/forgot-password': 'recuperar_senha',
    '/app': 'dashboard',
    '/app/matches': 'partidas',
    '/app/groups': 'patotas',
    '/app/search': 'busca',
    '/app/history': 'historico',
    '/app/calendar': 'calendario',
    '/app/team-colors': 'cores_times',
    '/app/visual-stats': 'estatisticas_visuais',
    '/app/payments': 'pagamentos',
    '/app/polls': 'enquetes',
    '/app/polls/events': 'enquetes_eventos',
    '/app/polls/votes': 'enquetes_votos',
    '/app/birthdays': 'aniversarios',
    '/app/settings': 'configuracoes_patota',
    '/app/spreadsheets': 'planilhas',
    '/app/theme': 'tema',
    '/app/absences': 'faltas',
    '/app/replays': 'replays',
    '/app/spotlight': 'destaque_jogador',
    '/app/retrospectiva': 'retrospectiva',
    '/app/player-history': 'historico_jogador',
    '/app/account': 'minha_conta',
    '/app/account/blocked': 'usuarios_bloqueados',
    '/app/team-builder': 'montador_times',
    '/app/plano': 'plano',
    '/app/conquistas': 'conquistas',
    '/app/seasons': 'temporadas',
    '/app/championships': 'campeonatos',
    '/app/championships/new': 'campeonato_novo',
  };

  void _track(Route<dynamic>? route) {
    if (route == null) return;
    final raw = route.settings.name;
    if (raw == null || raw.isEmpty) return;
    // GoRouter coloca a URI completa (com query params) em settings.name.
    final path = Uri.tryParse(raw)?.path ?? raw;
    final screen = _screenNames[path] ?? _resolveParam(path);
    if (screen != null) Clarity.setCurrentScreenName(screen);
  }

  String? _resolveParam(String path) {
    if (path.startsWith('/app/history/')) return 'detalhes_partida';
    if (path.startsWith('/app/discover/groups/')) return 'descoberta_patota';
    if (path.startsWith('/app/guest-match/')) return 'partida_convidado';
    if (path.startsWith('/app/seasons/')) return 'resumo_temporada';
    if (path.startsWith('/app/championships/')) return 'campeonato_detalhe';
    if (path.startsWith('/app/profile/')) return 'perfil_publico';
    if (path.startsWith('/patota/')) return 'link_patota';
    if (path.startsWith('/perfil/')) return 'perfil_publico';
    return null;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _track(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _track(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _track(previousRoute);
}
