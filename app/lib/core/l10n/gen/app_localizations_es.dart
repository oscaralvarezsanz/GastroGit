// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'GastroGit';

  @override
  String get appTagline => 'Versiona tus recetas como si fueran código.';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navMyRecipes => 'Mis recetas';

  @override
  String get navProfile => 'Perfil';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get actionCopied => 'Copiado';

  @override
  String get actionSignIn => 'Iniciar sesión';

  @override
  String get actionSignUp => 'Registrarse';

  @override
  String get actionSignOut => 'Cerrar sesión';

  @override
  String get actionBrowseAsGuest => 'Explorar como invitado';

  @override
  String get errorValidation => 'Por favor, revisa los valores introducidos.';

  @override
  String get errorUnauthenticated => 'Inicia sesión para continuar.';

  @override
  String get errorTokenCompromised =>
      'Tu sesión ha expirado o se ha utilizado en otro lugar. Inicia sesión de nuevo.';

  @override
  String get errorForbidden => 'No tienes permiso para acceder a este recurso.';

  @override
  String get errorNotFound => 'No se ha encontrado el recurso solicitado.';

  @override
  String get errorNonFastForward =>
      'No se puede actualizar la rama porque se han enviado cambios mientras tanto.';

  @override
  String get errorConflict => 'Se ha producido un conflicto con este recurso.';

  @override
  String errorRateLimited(int seconds) {
    return 'Límite de solicitudes superado. Espera $seconds segundos.';
  }

  @override
  String get errorNetwork =>
      'No es posible conectar. Comprueba tu conexión de red.';

  @override
  String get errorGeneric => 'Ha ocurrido un error inesperado.';

  @override
  String get emptyMyRecipes =>
      'Aún no tienes recetas. Crea tu primera receta para empezar.';

  @override
  String get emptySearch => 'Ninguna receta coincide con tu búsqueda.';

  @override
  String get offlineBanner => 'Estás sin conexión. Mostrando recetas en caché.';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMg => 'mg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitCl => 'cl';

  @override
  String get unitDl => 'dl';

  @override
  String get unitL => 'l';

  @override
  String unitTsp(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cdta',
      one: '1 cdta',
    );
    return '$_temp0';
  }

  @override
  String unitTbsp(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cda',
      one: '1 cda',
    );
    return '$_temp0';
  }

  @override
  String unitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tazas',
      one: '1 taza',
    );
    return '$_temp0';
  }

  @override
  String unitTimes(num count) {
    return '×$count';
  }

  @override
  String unitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uds',
      one: '1 ud',
    );
    return '$_temp0';
  }

  @override
  String unitClove(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dientes',
      one: '1 diente',
    );
    return '$_temp0';
  }

  @override
  String unitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lonchas',
      one: '1 loncha',
    );
    return '$_temp0';
  }

  @override
  String unitPinch(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pizcas',
      one: '1 pizca',
    );
    return '$_temp0';
  }

  @override
  String get unitToTaste => 'al gusto';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get actionClear => 'Limpiar';

  @override
  String get loading => 'Cargando';

  @override
  String get actionBack => 'Volver';

  @override
  String get labelAnchorIngredient => 'Ingrediente ancla';

  @override
  String get labelOptional => 'opcional';

  @override
  String get labelDefault => 'por defecto';

  @override
  String get deletedChef => 'Chef eliminado';

  @override
  String get visibilityPublic => 'Público';

  @override
  String get visibilityPrivate => 'Privado';

  @override
  String get relativeTimeJustNow => 'ahora mismo';

  @override
  String relativeTimeMinutesAgo(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String relativeTimeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'hace $hours h',
      one: 'hace 1 h',
    );
    return '$_temp0';
  }

  @override
  String get relativeTimeYesterday => 'ayer';

  @override
  String get unitSeconds => 's';

  @override
  String get unitMinutes => 'min';

  @override
  String get unitHours => 'h';

  @override
  String get semanticsDoubleTapToCopy => 'toca dos veces para copiar';

  @override
  String semanticsCommitHash(String spacedHash) {
    return 'commit $spacedHash';
  }
}
