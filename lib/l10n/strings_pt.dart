import 'strings.dart';

/// Português europeu.
class SPt extends S {
  const SPt();

  @override
  String get code => 'pt';

  @override
  String get close => 'Fechar';
  @override
  String get cancel => 'Cancelar';
  @override
  String get save => 'Guardar';
  @override
  String get apply => 'Aplicar';
  @override
  String get now => 'Agora';
  @override
  String get share => 'Partilhar';
  @override
  String get remove => 'Remover';
  @override
  String get rename => 'Mudar o nome';
  @override
  String get clear => 'Limpar';
  @override
  String get origin => 'Origem';
  @override
  String get destination => 'Destino';
  @override
  String get stop => 'Paragem';
  @override
  String stopsCount(int n) => n == 1 ? '1 paragem' : '$n paragens';
  @override
  String line(String code) => 'Linha $code';
  @override
  String get walk => 'A pé';
  @override
  String get favorites => 'Favoritos';
  @override
  String get none => 'Nenhum';

  @override
  String get options => 'Opções';
  @override
  String get schedule => 'Horário';
  @override
  String get departAt => 'Partir às';
  @override
  String get arriveBy => 'Chegar às';
  @override
  String get transport => 'Transportes';
  @override
  String get walkRadius => 'Raio a pé';
  @override
  String get theme => 'Tema';
  @override
  String get themeSystem => 'Sistema';
  @override
  String get themeLight => 'Claro';
  @override
  String get themeDark => 'Escuro';
  @override
  String get language => 'Idioma';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get priority => 'Prioridade';
  @override
  String get optFastest => 'Mais rápido';
  @override
  String get optFewerTransfers => 'Menos transbordos';
  @override
  String get optLeastWalking => 'Menos a pé';
  @override
  String get optGreenways => 'Percursos verdes';
  @override
  String get modeTransit => 'Todos os transportes';
  @override
  String get modeBus => 'Autocarro';
  @override
  String get modeSubway => 'Metro';
  @override
  String get modeRail => 'Comboio';
  @override
  String get modeFerry => 'Barco';
  @override
  String favoritesManage(int n) =>
      n == 0 ? 'Nenhum · gerir' : '$n ${n == 1 ? 'local' : 'locais'} · gerir';
  @override
  String get pickAtLeastOne => 'Escolha pelo menos um';

  @override
  String get departure => 'Partida';
  @override
  String get arrival => 'Chegada';
  @override
  String nowAt(String time) => 'Agora · $time';
  @override
  String get backToNow => 'Voltar a agora';
  @override
  String get backToRoutes => 'Voltar às rotas';
  @override
  String get noRoutesRetry =>
      'Sem rotas para este percurso.\nArraste para baixo para tentar de novo.';
  @override
  String get searchHint =>
      'Pesquise ou toque no mapa para definir origem e destino.';
  @override
  String get reminderStarted =>
      'Lembrete ligado: o telemóvel toca quando faltarem 5 min.';
  @override
  String get reminderStopped => 'Lembrete desligado.';
  @override
  String get reminderDenied =>
      'Para o alarme tocar, permita as notificações da app nas Definições.';
  @override
  String get reminderUnavailable => 'Esta partida já não está disponível.';
  @override
  String get stopReminder => 'Desligar lembrete';
  @override
  String get remindMe => 'Lembrar 5 min antes da partida';
  @override
  String countdown(int minutes) {
    if (minutes <= 0) return 'A partir agora';
    if (minutes == 1) return 'Falta 1 min para';
    if (minutes < 60) return 'Faltam $minutes min para';
    final h = minutes ~/ 60, r = minutes % 60;
    return 'Faltam $h h${r > 0 ? ' ${r.toString().padLeft(2, '0')} min' : ''} para';
  }

  @override
  String get cantOpenMaps => 'Não foi possível abrir o Google Maps.';
  @override
  String get shareOptDest => 'Destino e hora de chegada';
  @override
  String get shareOptDestDesc =>
      'Localização do destino e a hora prevista de chegada';
  @override
  String get shareOptFull => 'Rota completa';
  @override
  String get shareOptFullDesc =>
      'Origem e destino, partida e chegada, linhas e passos, com imagem do mapa';
  @override
  String shareSubjectArrival(String dest) => 'Chegada a $dest';
  @override
  String shareSubjectRoute(String from, String to) => 'Rota: $from → $to';
  @override
  String shareFailed(Object e) => 'Não foi possível partilhar: $e';
  @override
  String get shareToday => 'hoje';
  @override
  String get shareTomorrow => 'amanhã';
  @override
  String shareOnDate(String ddmm) => 'a $ddmm';
  @override
  String onMyWayTo(String dest) => 'Vou a caminho de $dest';
  @override
  String expectedArrival(String day, String time) =>
      'Chegada prevista $day às $time';
  @override
  String transitRoute(String day) => 'Rota em transportes públicos ($day)';
  @override
  String get departureLabel => 'Partida';
  @override
  String get arrivalLabel => 'Chegada';
  @override
  String get noTransfers => 'sem transbordos';
  @override
  String transfers(int n) => '$n transbordo${n == 1 ? '' : 's'}';
  @override
  String get routeSteps => 'Percurso:';
  @override
  String toPlace(String name) => ' até $name';
  @override
  String direction(String headsign) => ' (direção $headsign)';
  @override
  String get viewOnMap => 'Ver o trajeto no mapa:';


  @override
  String get ongoingChannel => 'Lembrete em curso';
  @override
  String get ongoingChannelDesc =>
      'Contagem até à partida enquanto o lembrete está ativo';
  @override
  String get alarmChannel => 'Alarme de partida';
  @override
  String get alarmChannelDesc => 'Toca quando faltam 5 minutos para a partida';
  @override
  String get alarmBefore => 'alarme 5 min antes';
  @override
  String get alarmTitle => 'Faltam 5 min!';
  @override
  String get alarmTitleLess => 'Faltam menos de 5 min!';
  @override
  String departsAt(String time, String? stop) =>
      'Parte às $time${(stop ?? '').isNotEmpty ? ' de $stop' : ''}';

  @override
  String get date => 'Data';
  @override
  String get time => 'Hora';
  @override
  String get today => 'Hoje';
  @override
  String get tomorrow => 'Amanhã';
  @override
  List<String> get weekdays => const [
        'segunda',
        'terça',
        'quarta',
        'quinta',
        'sexta',
        'sábado',
        'domingo'
      ];
  @override
  List<String> get months => const [
        'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
        'jul', 'ago', 'set', 'out', 'nov', 'dez'
      ];

  @override
  String get noFavoritesLong =>
      'Ainda não tem favoritos.\nToque na ☆ de uma sugestão de pesquisa para a guardar aqui.';
  @override
  String get noFavoritesShort =>
      'Ainda não tem favoritos. Toque na ☆ de uma sugestão para guardar.';
  @override
  String get dragToReorder => 'Arraste ☰ para mudar a ordem.';
  @override
  String get addFavorite => 'Adicionar aos favoritos';
  @override
  String get savePoint => 'Guardar este ponto';
  @override
  String version(String version) => 'Versão $version';
  @override
  String get removeFavorite => 'Remover dos favoritos';
  @override
  String get useMyLocation => 'Usar a minha localização';
  @override
  String get myLocation => 'A minha localização';
  @override
  String mapPoint(String coords) => 'Ponto no mapa ($coords)';
  @override
  String get swapEnds => 'Inverter origem e destino';

  @override
  String get fitRoute => 'Ajustar rota';
  @override
  String get panelHeight => 'Altura do painel';
  @override
  String get demoBadge => 'Demo · dados fictícios';
  @override
  String fareZones(String codes) => 'Zonas: $codes';
  @override
  String get fareDayPass => 'Passe 24 h';
  @override
  String fareMonthly(int n) => 'Passe mensal: $n zonas';
  @override
  String get fareTitle => 'Título necessário';
  @override
  String get walkNavToStop => 'Navegar a pé até à paragem';
  @override
  String get walkNavToDest => 'Navegar a pé até ao destino';
  @override
  String get realtime => 'Tempo real';
  @override
  String get departureLower => 'partida';

  @override
  String get locationOff => 'Localização desligada no dispositivo.';
  @override
  String get locationDenied => 'Sem permissão de localização.';
  @override
  String get locationFailed => 'Não foi possível obter a sua localização.';
  @override
  String get emptyWalkOnly => 'Sem percursos só a pé para este trajeto.';
  @override
  String get emptyTransit =>
      'Sem rotas em transportes para este trajeto. Ative "A pé" nas Opções para ver o percurso a pé.';
  @override
  String get errNetwork => 'Sem ligação ao servidor de rotas.';
  @override
  String get errTimeout => 'O servidor de rotas demorou demasiado a responder.';
  @override
  String errServer(int? status) =>
      'O servidor de rotas respondeu com erro${status != null ? ' ($status)' : ''}.';
  @override
  String get errParse => 'Resposta inválida do servidor de rotas.';

}
