// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Páramo';

  @override
  String get defaultMindfulMessage =>
      'Reserve um momento para respirar e estar presente.';

  @override
  String get defaultTimeExpiredMessage =>
      'Seu tempo consciente terminou. Quanto tempo mais você quer?';

  @override
  String get settings => 'Configurações';

  @override
  String get stats => 'Estatísticas';

  @override
  String get today => 'Hoje';

  @override
  String get add => 'Adicionar';

  @override
  String get edit => 'Editar';

  @override
  String get adjust => 'Ajustar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reset => 'Redefinir';

  @override
  String get save => 'Salvar';

  @override
  String get saving => 'Salvando...';

  @override
  String saveCount(int count) {
    return 'Salvar ($count)';
  }

  @override
  String get clear => 'Limpar';

  @override
  String get enable => 'Ativar';

  @override
  String get ready => 'Pronto';

  @override
  String get continueAction => 'Continuar';

  @override
  String get continueWithoutOptional => 'Continuar sem opcionais';

  @override
  String homeWatchingApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cuidando de $count apps em silêncio',
      one: 'Cuidando de 1 app em silêncio',
    );
    return '$_temp0';
  }

  @override
  String get homeChooseAppsSubtitle =>
      'Escolha apps para respirar antes de abrir';

  @override
  String homeReadyForApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pronto para $count apps',
      one: 'Pronto para 1 app',
    );
    return '$_temp0';
  }

  @override
  String get homeMonitoringActive => 'Monitoramento ativo';

  @override
  String get homeMonitoringOff => 'Monitoramento pausado';

  @override
  String get homeStopMonitoring => 'Parar monitoramento';

  @override
  String get homeStartMonitoring => 'Iniciar monitoramento';

  @override
  String get homeMonitoredApps => 'Apps monitorados';

  @override
  String get homeNoAppsSelected => 'Nenhum app selecionado ainda';

  @override
  String get homeNoAppsSelectedHint =>
      'Toque aqui para escolher os apps nos quais você quer fazer uma pausa antes de abrir.';

  @override
  String get homeBreathingScreen => 'Tela de respiração';

  @override
  String get homeNoLimits => 'Sem limites';

  @override
  String homeLimitsMinutes(String options) {
    return '$options min';
  }

  @override
  String homeBreathDuration(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Respiração de $seconds segundos',
      one: 'Respiração de 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get homeSelectAtLeastOneApp => 'Selecione pelo menos um app primeiro';

  @override
  String get homeDelayRangeError => 'A pausa deve ser entre 1 e 30 segundos';

  @override
  String get homeStartMonitoringError =>
      'Não foi possível iniciar o monitoramento. Verifique as permissões e tente novamente.';

  @override
  String get homeMindfulPauseActive => 'Pausa consciente ativa';

  @override
  String get homeMindfulPausePaused => 'Pausa consciente interrompida';

  @override
  String get homeNoAttemptsYet => 'Sem tentativas ainda';

  @override
  String homePercentOfTotal(int percent, int total) {
    return '$percent% de $total';
  }

  @override
  String get homeEntriesAvoided => 'Entradas evitadas';

  @override
  String get homeMindfulTime => 'Tempo consciente';

  @override
  String get homeInBreathTimeToday => 'Em respiração hoje';

  @override
  String get introEyebrow => 'COMO O PÁRAMO FUNCIONA';

  @override
  String get introTitle => 'Uma pausa tranquila antes de rolar a tela.';

  @override
  String get introSubtitle =>
      'Tudo funciona localmente no seu celular. Sem contas, sem rastreamento, sem bloqueios rígidos.';

  @override
  String get introStep1Title => 'Escolha os apps que te puxam';

  @override
  String get introStep1Desc =>
      'Selecione os apps sociais, de vídeo ou notícias que você quer abrir com intenção.';

  @override
  String get introStep2Title => 'Faça uma breve respiração';

  @override
  String get introStep2Desc =>
      'Uma tela curta de respiração aparece primeiro para interromper o piloto automático.';

  @override
  String get introStep3Title => 'Decida o seu tempo';

  @override
  String get introStep3Desc =>
      'Afaste-se ou defina um limite rápido de sessão com um lembrete suave quando acabar.';

  @override
  String get introChooseApps => 'Escolher apps para monitorar';

  @override
  String get introSkip => 'Pular por enquanto';

  @override
  String get permissionsTitle => 'Bem-vindo ao Páramo';

  @override
  String get permissionsSubtitle =>
      'Ative as duas permissões obrigatórias para começar a usar o Páramo. As duas opcionais são recomendadas para a melhor experiência e você pode pulá-las quando quiser.';

  @override
  String permissionsRequiredProgress(int count) {
    return '$count de 2 obrigatórias prontas';
  }

  @override
  String get permissionsRequired => 'Obrigatórias';

  @override
  String get permissionsRecommended => 'Recomendadas (opcionais)';

  @override
  String get permissionsUsageAccessTitle => 'Acesso de uso';

  @override
  String get permissionsUsageAccessDesc =>
      'Detecta quando você abre os apps selecionados para exibir a tela de respiração.';

  @override
  String get permissionsUsageAccessHint =>
      'Encontre o Páramo na lista e ative Permitir acesso de uso.';

  @override
  String get permissionsOverlayTitle => 'Sobrepor a outros apps';

  @override
  String get permissionsOverlayDesc =>
      'Mostra a tela de respiração antes que um app monitorado seja aberto.';

  @override
  String get permissionsOverlayRequiredError =>
      'A permissão para sobrepor a outros apps é necessária para exibir as pausas';

  @override
  String get permissionsNotificationsTitle => 'Notificações';

  @override
  String get permissionsNotificationsDesc =>
      'Mostra o tempo restante da sessão na barra de status.';

  @override
  String get permissionsNotificationsHint =>
      'Se pular, o monitoramento continua funcionando normalmente sem a notificação de contagem regressiva.';

  @override
  String get permissionsExactAlarmsTitle => 'Alarmes exatos';

  @override
  String get permissionsExactAlarmsDesc =>
      'Dispara o lembrete de limite de tempo no segundo exato em que sua sessão termina.';

  @override
  String get permissionsExactAlarmsHint =>
      'Se pular, os lembretes ainda funcionam, mas podem chegar um pouco tarde com o celular em repouso.';

  @override
  String permissionsUsageAccessError(String error) {
    return 'Erro ao abrir as configurações de acesso de uso: $error';
  }

  @override
  String get appSelectionTitle => 'Selecionar apps';

  @override
  String get appSelectionSearchHint => 'Buscar apps';

  @override
  String get appSelectionNoAppsFound => 'Nenhum app encontrado';

  @override
  String get appSelectionNoMatches => 'Nenhum app correspondente';

  @override
  String appSelectionLoadError(String error) {
    return 'Erro ao carregar apps: $error';
  }

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsBreathDuration => 'Duração da respiração';

  @override
  String get settingsBreathingDelay => 'Pausa de respiração';

  @override
  String settingsSecondsValue(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get settingsTimeLimitOptions => 'Opções de limite de tempo';

  @override
  String get settingsTimeLimitDesc =>
      'Escolha até 3 durações de sessão exibidas após a respiração.';

  @override
  String get settingsMaxOptionsError => 'Máximo de 3 opções permitidas';

  @override
  String settingsMinutesChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsScreenBackground => 'Fundo da tela';

  @override
  String get settingsMessages => 'Mensagens';

  @override
  String get settingsBreathingMessage => 'Mensagem de respiração';

  @override
  String get settingsTimeExpiredMessage => 'Mensagem de tempo esgotado';

  @override
  String get settingsMindfulMessageRequired =>
      'Digite uma mensagem de respiração';

  @override
  String get settingsTimeExpiredMessageRequired =>
      'Digite uma mensagem de tempo esgotado';

  @override
  String get settingsMinOneTimeLimit =>
      'Selecione pelo menos uma opção de limite de tempo';

  @override
  String get settingsAdvanced => 'Avançado';

  @override
  String get settingsPauseOnLeaveTitle => 'Pausar cronômetro ao sair do app';

  @override
  String get settingsPauseOnLeaveDesc =>
      'Congela a contagem regressiva ao trocar de app ou bloquear a tela';

  @override
  String get settingsData => 'Dados';

  @override
  String get settingsResetStatsTitle => 'Redefinir estatísticas';

  @override
  String get settingsResetStatsDesc =>
      'Apaga todas as respirações e estatísticas registradas';

  @override
  String get settingsResetDialogTitle => 'Redefinir estatísticas?';

  @override
  String get settingsResetDialogBody =>
      'Isso apagará permanentemente todas as respirações, aberturas evitadas e histórico de uso.';

  @override
  String get settingsStatsCleared => 'Estatísticas limpas';

  @override
  String get settingsStatsResetError =>
      'Não foi possível redefinir as estatísticas';

  @override
  String get settingsSaveChanges => 'Salvar alterações';

  @override
  String get settingsPreviewLabel => 'Antes de abrir o app';

  @override
  String get swatchDeepMoss => 'Musgo profundo';

  @override
  String get swatchPineDusk => 'Pinheiro ao anoitecer';

  @override
  String get swatchSlateMist => 'Névoa ardósia';

  @override
  String get swatchWarmStone => 'Pedra quente';

  @override
  String get swatchClayEarth => 'Terra argila';

  @override
  String get swatchNightIndigo => 'Índigo noturno';

  @override
  String get swatchSoftMoss => 'Musgo suave';

  @override
  String get swatchCharcoal => 'Carvão';

  @override
  String get statsRangeToday => 'Hoje';

  @override
  String get statsRangeWeek => '7 dias';

  @override
  String get statsRangeMonth => '30 dias';

  @override
  String get statsRangeAll => 'Tudo';

  @override
  String get statsSlotMorning => 'Manhã';

  @override
  String get statsSlotAfternoon => 'Tarde';

  @override
  String get statsSlotEvening => 'Noite';

  @override
  String get statsSlotNight => 'Madrugada';

  @override
  String get statsEmptyTitle => 'Sem atividade ainda';

  @override
  String get statsEmptyDesc =>
      'Seus momentos de respiração, aberturas evitadas e uso dos apps monitorados aparecerão aqui.';

  @override
  String get statsLimitRespect => 'Respeito aos limites';

  @override
  String get statsPeakHours => 'Horários de pico';

  @override
  String get statsByApp => 'Por app';

  @override
  String get statsNoOpensAttempted => 'Nenhuma tentativa de abertura';

  @override
  String statsPercentOfAttempts(int percent, int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$percent% de $attempts tentativas',
      one: '$percent% de 1 tentativa',
    );
    return '$_temp0';
  }

  @override
  String get statsNoLimitsReached => 'Nenhum limite atingido';

  @override
  String statsClosedOfTotal(int closed, int total) {
    return '$closed de $total fechados';
  }

  @override
  String get statsInBreathingMoments => 'Em momentos de respiração';

  @override
  String get statsMonitoredAppTime => 'Tempo em apps monitorados';

  @override
  String get statsActiveScreenTime => 'Tempo ativo de tela';

  @override
  String get statsLimitsRespected => 'Limites respeitados';

  @override
  String get statsClosedOnTime => 'Fechados no prazo';

  @override
  String get statsExtended => 'Estendidos';

  @override
  String statsMostAttemptsAround(String hour) {
    return 'Mais tentativas por volta das $hour';
  }

  @override
  String statsSlotDetail(int attempts, int avoided) {
    return '$attempts ($avoided evitadas)';
  }

  @override
  String statsPercentAvoided(int percent) {
    return '$percent% evitadas';
  }

  @override
  String statsAppSummary(int avoided, int total, String usage, String pause) {
    return '$avoided/$total evitadas  ·  $usage de uso  ·  $pause respirando';
  }
}
