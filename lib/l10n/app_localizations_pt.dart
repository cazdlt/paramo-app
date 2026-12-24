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
      'Respire fundo. Você quer mesmo abrir este app agora?';

  @override
  String get defaultTimeExpiredMessage =>
      'O tempo acabou. Quer fechar ou adicionar mais alguns minutos?';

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
      other: 'Ativo em $count apps',
      one: 'Ativo em 1 app',
    );
    return '$_temp0';
  }

  @override
  String get homeChooseAppsSubtitle =>
      'Escolha os apps em que quer pausar antes de abrir';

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
  String get homeMonitoringActive => 'Pausas ativas';

  @override
  String get homeMonitoringOff => 'Pausas desativadas';

  @override
  String get homeStopMonitoring => 'Desativar';

  @override
  String get homeStartMonitoring => 'Ativar pausas';

  @override
  String get homeMonitoredApps => 'Apps escolhidos';

  @override
  String get homeNoAppsSelected => 'Nenhum app escolhido ainda';

  @override
  String get homeNoAppsSelectedHint =>
      'Toque aqui para escolher em quais apps pausar antes de abrir.';

  @override
  String get homeBreathingScreen => 'Tela de pausa';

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
      other: 'Pausa de $seconds segundos',
      one: 'Pausa de 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get homeSelectAtLeastOneApp => 'Escolha pelo menos um app primeiro';

  @override
  String get homeDelayRangeError => 'A pausa deve durar entre 1 e 30 segundos';

  @override
  String get homeStartMonitoringError =>
      'Não foi possível ativar as pausas. Verifique as permissões e tente novamente.';

  @override
  String get homeMindfulPauseActive => 'Pausas ativadas';

  @override
  String get homeMindfulPausePaused => 'Pausas desativadas';

  @override
  String get homeNoAttemptsYet => 'Nenhuma tentativa hoje';

  @override
  String homePercentOfTotal(int percent, int total) {
    return '$percent% de $total';
  }

  @override
  String get homeEntriesAvoided => 'Aberturas evitadas';

  @override
  String get homeMindfulTime => 'Tempo em pausa';

  @override
  String get homeInBreathTimeToday => 'Antes de abrir hoje';

  @override
  String get homeOptionalBannerTitle => 'Melhorias opcionais';

  @override
  String get homeOptionalBannerDismiss => 'Ocultar';

  @override
  String get homeOptionalNotificationsShort => 'Contador na barra de status';

  @override
  String get homeOptionalExactAlarmsShort => 'Aviso exato no segundo';

  @override
  String get introEyebrow => 'COMO FUNCIONA';

  @override
  String get introTitle => 'Um respiro antes de entrar.';

  @override
  String get introSubtitle =>
      'Sem bloqueios. Só uma pausa breve antes de abrir seus apps.';

  @override
  String get introBridgeTitle => 'Primeiro, 2 permissões rápidas.';

  @override
  String get introBridgeSubtitle =>
      'O Android precisa delas para perceber quando você abre um app e mostrar a pausa. Tudo fica no seu celular.';

  @override
  String get introBridgeStepPermissions => 'Permissões';

  @override
  String get introBridgeStepApps => 'Seus apps';

  @override
  String get introBridgeStepDone => 'Pronto';

  @override
  String get introStep1Title => 'Escolha os apps que mais te prendem';

  @override
  String get introStep1Desc =>
      'Redes, vídeo ou notícias: aqueles que você abre quase no automático.';

  @override
  String get introStep2Title => 'Pausa de alguns segundos';

  @override
  String get introStep2Desc =>
      'Antes de abrir, aparece uma pausa curta para quebrar o piloto automático.';

  @override
  String get introStep3Title => 'Decida quanto tempo ficar';

  @override
  String get introStep3Desc =>
      'Feche e siga o dia, ou defina um limite rápido com um lembrete suave no fim.';

  @override
  String get introChooseApps => 'Escolher apps';

  @override
  String get introGetStarted => 'Começar';

  @override
  String get introSkip => 'Agora não';

  @override
  String get permissionsTitle => 'Vamos configurar o Páramo';

  @override
  String get permissionsSubtitle =>
      'Ative as duas permissões obrigatórias para começar. As outras duas são opcionais: ajudam, mas você pode pular.';

  @override
  String permissionsRequiredProgress(int count) {
    return '$count de 2 prontas';
  }

  @override
  String get permissionsRequired => 'Obrigatórias';

  @override
  String get permissionsRecommended => 'Opcionais';

  @override
  String permissionsStepProgress(int current, int total) {
    return 'Passo $current de $total';
  }

  @override
  String get permissionsRequiredBadge => 'Obrigatório';

  @override
  String get permissionsOptionalBadge => 'Opcional';

  @override
  String get permissionsSkip => 'Pular';

  @override
  String get permissionsEnableAction => 'Abrir configurações';

  @override
  String get permissionsGrantAction => 'Permitir';

  @override
  String get permissionsUsageAccessTitle => 'Perceber quando você abre um app';

  @override
  String get permissionsUsageAccessDesc =>
      'O Android pede acesso de uso para saber quando mostrar a pausa.';

  @override
  String get permissionsUsageAccessHint =>
      'Na próxima tela, ative a chave e volte para o Páramo (tocando em voltar) para continuar.';

  @override
  String get permissionsUsageAccessStillOff =>
      'Ainda não está ativo. Ative a chave e volte para o Páramo (tocando em voltar) para continuar.';

  @override
  String get permissionsOverlayTitle => 'Mostrar a pausa por cima';

  @override
  String get permissionsOverlayDesc =>
      'Permite mostrar a pausa logo antes de o app abrir.';

  @override
  String get permissionsOverlayHint =>
      'Você verá todos os seus apps. Toque em Páramo na lista (não suas redes), ative a chave e volte para o Páramo (tocando em voltar) para continuar.';

  @override
  String get permissionsOverlayHintBefore =>
      'Você verá todos os seus apps. Toque em ';

  @override
  String get permissionsOverlayHintAfter =>
      ' na lista (não suas redes), ative a chave e volte para o Páramo (tocando em voltar) para continuar.';

  @override
  String get permissionsOverlayStillOff =>
      'Ainda não está ativo. Toque em Páramo na lista (não suas redes), ative a chave e volte para o Páramo (tocando em voltar).';

  @override
  String get permissionsStep1Done => 'Primeiro acesso pronto';

  @override
  String get permissionsUsageAccessStep1Label => '1. Ative a chave';

  @override
  String get permissionsUsageAccessStep2Label => '2. Volte para o Páramo';

  @override
  String get permissionsOverlayStep1Label => '1. Toque em Páramo na lista';

  @override
  String get permissionsOverlayStep2Label => '2. Ative a chave';

  @override
  String get permissionsOverlayStep3Label => '3. Volte para o Páramo';

  @override
  String get permissionsGoBackChip => 'Voltar';

  @override
  String get permissionsOverlayRequiredError =>
      'Necessário para mostrar a pausa sobre outros apps';

  @override
  String get permissionsNotificationsTitle => 'Notificações';

  @override
  String get permissionsNotificationsDesc =>
      'Mostra quanto tempo resta na barra de status.';

  @override
  String get permissionsNotificationsHint =>
      'Se pular, as pausas continuam funcionando, só sem o contador na notificação.';

  @override
  String get permissionsExactAlarmsTitle => 'Alarmes exatos';

  @override
  String get permissionsExactAlarmsDesc =>
      'Mostra o lembrete no segundo exato em que o tempo acaba.';

  @override
  String get permissionsExactAlarmsHint =>
      'Se pular, os lembretes continuam chegando, mas às vezes um pouco atrasados com o celular em repouso.';

  @override
  String permissionsUsageAccessError(String error) {
    return 'Não foi possível abrir as configurações de acesso de uso: $error';
  }

  @override
  String get appSelectionTitle => 'Escolher apps';

  @override
  String get appSelectionOnboardingTitle => 'Em quais apps quer pausar?';

  @override
  String get appSelectionOnboardingSubtitle =>
      'Comece com 1 ou 2 que você abre no piloto automático. Depois pode mudar.';

  @override
  String get appSelectionSuggested => 'Sugestões rápidas';

  @override
  String get appSelectionAllApps => 'Todos os apps';

  @override
  String appSelectionOnboardingCta(int count) {
    return 'Ativar ($count)';
  }

  @override
  String get appSelectionOnboardingEmptyCta => 'Escolha pelo menos 1 app';

  @override
  String get appSelectionSearchHint => 'Buscar apps';

  @override
  String get appSelectionNoAppsFound => 'Nenhum app encontrado';

  @override
  String get appSelectionNoMatches => 'Nenhum resultado';

  @override
  String appSelectionLoadError(String error) {
    return 'Não foi possível carregar os apps: $error';
  }

  @override
  String get doneTitle => 'Tudo pronto.';

  @override
  String doneSubtitleWithApp(String appName) {
    return 'Saia do Páramo e abra $appName para testar sua primeira pausa de 5 segundos.';
  }

  @override
  String get doneSubtitleGeneric =>
      'Saia do Páramo e abra um dos apps escolhidos para testar sua primeira pausa de 5 segundos.';

  @override
  String get doneGoHome => 'Ir para o início';

  @override
  String get settingsSelectedApps => 'Apps escolhidos';

  @override
  String get settingsSelectedAppsNone => 'Nenhum';

  @override
  String settingsSelectedAppsAndMore(String apps, int count) {
    return '$apps e mais $count';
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
  String get settingsBreathDuration => 'Duração da pausa';

  @override
  String get settingsBreathingDelay => 'Antes de abrir';

  @override
  String get settingsBreathingDelayHint =>
      'Quantos segundos você espera antes de perguntar se quer abrir o app.';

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
  String get settingsTimeLimitOptions => 'Opções ao entrar';

  @override
  String get settingsTimeLimitDesc =>
      'Depois de cada pausa, vamos perguntar por quanto tempo você quer ficar. Estes são os botões que vão aparecer (até 3).';

  @override
  String get settingsMaxOptionsError => 'Você pode escolher no máximo 3 opções';

  @override
  String settingsMinutesChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsScreenBackground => 'Cor da pausa';

  @override
  String get settingsMessages => 'Mensagens';

  @override
  String get settingsBreathingMessage => 'Mensagem de pausa';

  @override
  String get settingsTimeExpiredMessage => 'Mensagem ao acabar o tempo';

  @override
  String get settingsMindfulMessageRequired =>
      'Escreva uma mensagem para a tela de pausa';

  @override
  String get settingsTimeExpiredMessageRequired =>
      'Escreva uma mensagem para quando o tempo acabar';

  @override
  String get settingsMinOneTimeLimit =>
      'Mantenha pelo menos um limite de tempo';

  @override
  String get settingsCustomization => 'Personalização';

  @override
  String get settingsCustomizationDesc =>
      'Cor da tela de pausa, prévia e mensagens';

  @override
  String get settingsAdvanced => 'Avançado';

  @override
  String get settingsAdvancedDesc =>
      'Comportamento do contador, permissões opcionais e dados';

  @override
  String get settingsOptionalPermissions => 'Permissões opcionais';

  @override
  String get settingsDigitalWellbeingTitle =>
      'Uso junto com o Bem-Estar Digital';

  @override
  String get settingsDigitalWellbeingDesc =>
      'O Páramo não bloqueia apps nem substitui o Bem-Estar Digital. Se você já tem um limite do sistema lá, esse bloqueio continua valendo.';

  @override
  String get settingsPauseOnLeaveTitle => 'Congelar o tempo ao sair';

  @override
  String get settingsPauseOnLeaveDesc =>
      'Se você trocar de app ou bloquear a tela, o temporizador para e continua quando voltar.';

  @override
  String get settingsData => 'Dados';

  @override
  String get settingsResetStatsTitle => 'Limpar estatísticas';

  @override
  String get settingsResetStatsDesc =>
      'Apaga todas as pausas e o histórico de uso';

  @override
  String get settingsResetDialogTitle => 'Limpar todas as estatísticas?';

  @override
  String get settingsResetDialogBody =>
      'Isso apaga permanentemente suas pausas, aberturas evitadas e histórico de uso.';

  @override
  String get settingsStatsCleared => 'Estatísticas limpas';

  @override
  String get settingsStatsResetError =>
      'Não foi possível limpar as estatísticas';

  @override
  String get settingsSaveChanges => 'Salvar alterações';

  @override
  String get settingsPreviewLabel => 'Antes de abrir um app';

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
      'Assim que você fizer as primeiras pausas, seus números aparecem aqui.';

  @override
  String get statsLimitRespect => 'Limites cumpridos';

  @override
  String get statsPeakHours => 'Horários com mais tentativas';

  @override
  String get statsByApp => 'Por app';

  @override
  String get statsNoOpensAttempted => 'Nenhuma tentativa ainda';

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
  String get statsInBreathingMoments => 'Em pausas';

  @override
  String get statsMonitoredAppTime => 'Tempo nesses apps';

  @override
  String get statsActiveScreenTime => 'Uso ativo';

  @override
  String get statsLimitsRespected => 'Limites cumpridos';

  @override
  String get statsClosedOnTime => 'Fechados no prazo';

  @override
  String get statsExtended => 'Estendidos';

  @override
  String statsMostAttemptsAround(String hour) {
    return 'Pico por volta das $hour';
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
    return '$avoided/$total evitadas  ·  $usage de uso  ·  $pause em pausa';
  }
}
