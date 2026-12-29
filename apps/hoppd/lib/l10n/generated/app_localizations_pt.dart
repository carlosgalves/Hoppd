// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Hoppd';

  @override
  String get commonTryAgain => 'Tentar novamente';

  @override
  String get commonBack => 'Voltar';

  @override
  String get missingSettingsTitle => 'O Hoppd não consegue iniciar';

  @override
  String missingSettingsMessage(String name) {
    return 'Falta a definição $name.';
  }

  @override
  String get unexpectedErrorTitle => 'O Hoppd encontrou um problema';

  @override
  String get unexpectedErrorMessage =>
      'Tente novamente. Se continuar a acontecer, indique esta referência:';

  @override
  String get failureNoConnection => 'Sem ligação. Tente novamente.';

  @override
  String get failureSignedOut => 'Inicie sessão e volte ao sítio onde estava.';

  @override
  String get failureNotFound => 'Isto não está disponível.';

  @override
  String get failureChanged =>
      'Outra pessoa alterou isto. Veja a nova versão antes de escolher de novo.';

  @override
  String get failureBreaksRule => 'Isto não pode ser guardado.';

  @override
  String get failureUsernameTaken => 'Esse nome de utilizador já existe.';

  @override
  String get failureEmailTaken => 'Esse endereço de email já existe.';

  @override
  String get failureUsernameNotAllowed =>
      'Esse nome de utilizador não é permitido.';

  @override
  String get failurePasswordNotAllowed => 'Essa palavra-passe não é permitida.';

  @override
  String get failureNotAdult => 'Precisa de ter 18 anos ou mais.';

  @override
  String get failureCaptchaFailed =>
      'A verificação de que é uma pessoa falhou. Tente novamente.';

  @override
  String get failureInvalidBarcode => 'Esse código de barras não é válido.';

  @override
  String get failureScoreNotAllowed =>
      'Dê cada pontuação de 0,5 a 5, de meio em meio ponto.';

  @override
  String get failureTastedOnInFuture => 'Escolha hoje ou um dia anterior.';

  @override
  String get failureVesselNotFound =>
      'Esse recipiente já não está no Hoppd. Escolha outro, ou nenhum.';

  @override
  String get failureLimitReached => 'O limite foi atingido.';

  @override
  String get failureTooManyAttempts =>
      'Demasiadas tentativas. Tente novamente mais tarde.';

  @override
  String get failureAllowanceUsed => 'O limite disponível esgotou-se.';

  @override
  String get failureOutsideServiceFailed =>
      'Esta parte não está disponível. O resto do Hoppd continua a funcionar.';

  @override
  String get failureTemporarilyUnavailable =>
      'Isto está temporariamente indisponível.';

  @override
  String get failureUnexpected => 'O Hoppd encontrou um problema.';

  @override
  String get commonShowPassword => 'Mostrar palavra-passe';

  @override
  String get commonHidePassword => 'Ocultar palavra-passe';

  @override
  String get signInTitle => 'Iniciar sessão';

  @override
  String get signInEmailLabel => 'Endereço de email';

  @override
  String get signInPasswordLabel => 'Palavra-passe';

  @override
  String get signInSubmitButton => 'Iniciar sessão';

  @override
  String get signInNeedAccount => 'Novo no Hoppd? Criar uma conta';

  @override
  String get signInWrongCredentials =>
      'Esse endereço de email ou palavra-passe está errado.';

  @override
  String get signInAdminOnly => 'Esta conta só funciona no Backoffice.';

  @override
  String get signUpTitle => 'Criar a sua conta';

  @override
  String get signUpEmailLabel => 'Endereço de email';

  @override
  String get signUpPasswordLabel => 'Palavra-passe';

  @override
  String get signUpPasswordRule => '8 a 64 caracteres';

  @override
  String get signUpPasswordTooShort => 'Use pelo menos 8 caracteres.';

  @override
  String get signUpUsernameLabel => 'Nome de utilizador';

  @override
  String get signUpUsernameRule => '5 a 20 caracteres: letras, números, _ e .';

  @override
  String get signUpUsernameFree => 'Este nome de utilizador está disponível';

  @override
  String get signUpAdultLabel => 'Tenho 18 anos ou mais';

  @override
  String get signUpAdultNeeded =>
      'Confirme que tem 18 anos ou mais para criar uma conta.';

  @override
  String get signUpSubmitButton => 'Criar conta';

  @override
  String get signUpPrivacyLink =>
      'Veja como o Hoppd usa os seus dados na política de privacidade.';

  @override
  String get signUpHaveAccount => 'Já tem uma conta? Iniciar sessão';

  @override
  String get signUpEmailTaken =>
      'Este endereço já tem uma conta. Inicie sessão.';

  @override
  String get signUpCaptchaButton => 'Confirme que é uma pessoa';

  @override
  String get signUpCaptchaPassed => 'Verificação concluída';

  @override
  String get signOutTitle => 'Terminar sessão';

  @override
  String get signOutMessage =>
      'As suas classificações e coleções ficam na conta. Todos os dispositivos significa cada telemóvel e browser, no prazo de uma hora.';

  @override
  String get signOutThisDevice => 'Terminar sessão neste dispositivo';

  @override
  String get signOutAllDevices => 'Terminar sessão em todos os dispositivos';

  @override
  String get signOutStay => 'Manter sessão iniciada';

  @override
  String get signOutOthersStay =>
      'Este dispositivo terminou a sessão. Os outros continuam com sessão iniciada.';

  @override
  String get signOutStillSignedIn => 'A sessão continua iniciada.';

  @override
  String get privacyPlaceholder => 'A política de privacidade ficará aqui.';

  @override
  String get navigationHome => 'Início';

  @override
  String get navigationSearch => 'Pesquisar';

  @override
  String get navigationShelves => 'Prateleiras';

  @override
  String get navigationProfile => 'Perfil';

  @override
  String get navigationAdd => 'Adicionar';

  @override
  String get addMenuRateBeer => 'Classificar uma cerveja';

  @override
  String get addMenuAddBeer => 'Adicionar uma cerveja em falta';

  @override
  String get addMenuScanBeer => 'Ler um código de barras';

  @override
  String get beerTitle => 'Cerveja';

  @override
  String get beerLoading => 'A carregar a cerveja';

  @override
  String get beerFailedTitle => 'Não foi possível carregar a cerveja';

  @override
  String get beerFailedMessage => 'Verifique a ligação e tente novamente.';

  @override
  String get beerNotAvailableTitle => 'Esta cerveja não está disponível';

  @override
  String get beerNotAvailableMessage =>
      'A ligação pode estar errada, ou a cerveja pode já não estar no Hoppd.';

  @override
  String get beerSearchBeers => 'Pesquisar cervejas';

  @override
  String get beerClose => 'Fechar';

  @override
  String get beerRate => 'Classificar esta cerveja';

  @override
  String get beerRateAgain => 'Classificar novamente';

  @override
  String get beerAbv => 'Teor alcoólico';

  @override
  String get beerIbu => 'IBU';

  @override
  String get beerCountry => 'País';

  @override
  String get beerVessels => 'Recipientes';

  @override
  String get beerTags => 'Etiquetas';

  @override
  String beerBrewedWith(String brewery, String collaborators) {
    return '$brewery com $collaborators';
  }

  @override
  String get homeAllBeers => 'Todas as cervejas';

  @override
  String homeBeerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cervejas',
      one: '1 cerveja',
    );
    return '$_temp0';
  }

  @override
  String get homeShowAsGrid => 'Mostrar em grelha';

  @override
  String get homeShowAsList => 'Mostrar em lista';

  @override
  String get homeLoading => 'A carregar as cervejas';

  @override
  String get homeEmptyTitle => 'Ainda não há cervejas';

  @override
  String get homeEmptyMessage => 'Ainda não há cervejas no catálogo.';

  @override
  String get homeFailedTitle => 'Não foi possível carregar as cervejas';

  @override
  String get homeFailedMessage => 'Verifique a ligação e tente novamente.';

  @override
  String get homeLoadMoreFailed => 'Não foi possível carregar mais cervejas.';

  @override
  String get searchFieldLabel => 'Cerveja ou cervejeira';

  @override
  String get searchClear => 'Limpar a pesquisa';

  @override
  String get searchBeforeTitle => 'Encontrar uma cerveja ou uma cervejeira';

  @override
  String get searchBeforeMessage => 'Escreva qualquer parte do nome.';

  @override
  String searchNothingTitle(String query) {
    return 'Nada encontrado para \"$query\"';
  }

  @override
  String get searchNothingMessage => 'Verifique a ortografia.';

  @override
  String get searchAll => 'Tudo';

  @override
  String searchBeers(int count) {
    return 'Cervejas ($count)';
  }

  @override
  String searchBreweries(int count) {
    return 'Cervejeiras ($count)';
  }

  @override
  String get searchBreweriesHeading => 'Cervejeiras';

  @override
  String get searchBeersHeading => 'Cervejas';

  @override
  String searchSeeAllBreweries(int count) {
    return 'Ver as $count cervejeiras';
  }

  @override
  String searchBeerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cervejas',
      one: '1 cerveja',
    );
    return '$_temp0';
  }

  @override
  String get searchLoading => 'A pesquisar';

  @override
  String get searchFailedTitle => 'Não foi possível carregar os resultados';

  @override
  String get searchFailedMessage => 'Verifique a ligação e tente novamente.';

  @override
  String get searchLoadMoreFailed =>
      'Não foi possível carregar mais resultados.';

  @override
  String get breweryPlaceholderTitle => 'Cervejeira';

  @override
  String get ratingAroma => 'Aroma';

  @override
  String get ratingTaste => 'Sabor';

  @override
  String get ratingAftertaste => 'Final de boca';

  @override
  String get ratingOverall => 'Geral';

  @override
  String get ratingNoScore => 'Sem pontuação';

  @override
  String get ratingGiveAllThreeScores => 'Dê as três pontuações';

  @override
  String ratingMissingScore(String name) {
    return 'Escolha uma pontuação para $name';
  }

  @override
  String ratingOutOfFive(String name, String score) {
    return '$name, $score em 5';
  }

  @override
  String ratingCounts(int ratingCount, int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      ratingCount,
      locale: localeName,
      other: '$ratingCount classificações',
      one: '$ratingCount classificação',
    );
    String _temp1 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount pessoas',
      one: '$peopleCount pessoa',
    );
    return '$_temp0 de $_temp1';
  }

  @override
  String get ratingNoRatingsYet => 'Ainda sem classificações';

  @override
  String get ratingBeFirstToRate =>
      'Seja a primeira pessoa a classificar esta cerveja.';

  @override
  String get ratingEdit => 'Editar';

  @override
  String get ratingNotSpecified => 'Não especificado';

  @override
  String get beerRatings => 'Classificações';

  @override
  String get ratingHideVesselAverages => 'Ocultar médias por recipiente';

  @override
  String get ratingShowVesselAverages => 'Mostrar médias por recipiente';

  @override
  String get ratingEveryone => 'Todos';

  @override
  String get ratingYou => 'Tu';

  @override
  String get ratingAveragesLoading => 'A carregar as classificações';

  @override
  String get ratingAveragesFailedTitle =>
      'Não foi possível carregar as classificações';

  @override
  String get ratingAveragesFailedMessage =>
      'Verifique a ligação e tente novamente.';

  @override
  String ratingOverallAverage(String score) {
    return 'Geral, $score';
  }

  @override
  String ratingNamedAverage(String name, String score) {
    return '$name, $score';
  }

  @override
  String ratingCardEveryone(String score) {
    return 'Todos, $score';
  }

  @override
  String ratingCardYou(String score) {
    return 'Tu, $score';
  }

  @override
  String get rateBeerTitle => 'Classificar uma cerveja';

  @override
  String get rateBeerClose => 'Fechar';

  @override
  String get rateBeerTastedOn => 'Provada em';

  @override
  String rateBeerToday(String date) {
    return 'Hoje, $date';
  }

  @override
  String get rateBeerVessel => 'Recipiente';

  @override
  String get rateBeerOptional => 'Opcional';

  @override
  String get rateBeerNoVessel => 'Nenhum';

  @override
  String get rateBeerVesselsLoading => 'A carregar os recipientes';

  @override
  String get rateBeerVesselsFailed =>
      'Não foi possível carregar os recipientes.';

  @override
  String get rateBeerSubmitButton => 'Guardar classificação';

  @override
  String get rateBeerLeaveTitle => 'Sair sem guardar?';

  @override
  String get rateBeerLeaveMessage => 'As suas pontuações vão perder-se.';

  @override
  String get rateBeerKeep => 'Continuar a classificar';

  @override
  String get rateBeerLeave => 'Sair';

  @override
  String get rateBeerNotAvailableMessage =>
      'Pode já não estar no Hoppd. A sua classificação não foi guardada.';
}
