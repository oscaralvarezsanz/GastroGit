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
  String get errorMediaQuotaExceeded =>
      'Se ha alcanzado el límite de almacenamiento multimedia. Elimina una foto existente para subir una nueva.';

  @override
  String get errorInvalidMedia =>
      'Este archivo de imagen no es compatible o no se pudo procesar.';

  @override
  String get errorMediaUnavailable =>
      'La subida de fotos no está disponible temporalmente. Inténtalo de nuevo más tarde.';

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

  @override
  String get authWelcomeTitle => 'GastroGit';

  @override
  String get authWelcomePitch =>
      'Control de versiones para tus recetas, como en código.';

  @override
  String get authCreateAccount => 'Crear cuenta';

  @override
  String get authSignInCTA => 'Iniciar sesión';

  @override
  String get authBrowseAsGuest => 'Explorar como invitado';

  @override
  String get authPrivacyPolicy => 'Política de privacidad';

  @override
  String get authTermsOfService => 'Términos del servicio';

  @override
  String get authSignInTitle => 'Iniciar sesión';

  @override
  String get authSignInSubtitle => 'Bienvenido de nuevo, chef.';

  @override
  String get authNoAccount => '¿No tienes cuenta?';

  @override
  String get authSignUpLink => 'Crea una';

  @override
  String get errorInvalidCredentials => 'Handle o contraseña incorrectos.';

  @override
  String errorRateLimitedCountdown(int seconds) {
    return 'Demasiados intentos. Espera ${seconds}s.';
  }

  @override
  String get authSignUpTitle => 'Crear cuenta';

  @override
  String get authSignUpSubtitle => 'Únete a la red culinaria descentralizada.';

  @override
  String get authHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get authSignInLink => 'Inicia sesión';

  @override
  String get authHandleLabel => 'Handle';

  @override
  String get authHandleHint => 'chef-handle';

  @override
  String get authHandleHelper => '3–30 letras minúsculas, números o guiones';

  @override
  String get authDisplayNameLabel => 'Nombre visible';

  @override
  String get authDisplayNameHint => 'Chef Mario';

  @override
  String get authDisplayNameHelper => 'Cómo te verán otros chefs (opcional)';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordHelper => 'Al menos 8 caracteres';

  @override
  String get errorHandleTaken => 'Ese handle ya está en uso';

  @override
  String get requireAuthTitle => 'Cuenta requerida';

  @override
  String get requireAuthPitch =>
      'Inicia sesión o crea una cuenta para desbloquear forks, ramas y recetas versionadas.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsThemeSystem => 'Predeterminado del sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLangSystem => 'Predeterminado del sistema';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsLangEs => 'Español';

  @override
  String get settingsAboutLegal => 'Acerca de y Legal';

  @override
  String get settingsLicenses => 'Licencias de código abierto';

  @override
  String get settingsAppVersion => 'Versión';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsSignOutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get settingsSignOutConfirmMessage =>
      '¿Seguro que quieres cerrar sesión en GastroGit?';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsGuestNotSignedIn => 'No has iniciado sesión';

  @override
  String get settingsGuestSignInPrompt =>
      'Inicia sesión para gestionar tu perfil y tus recetas.';

  @override
  String get settingsDeleteAccountTitle => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountWarning =>
      'Esta acción es permanente y no se puede deshacer.';

  @override
  String get settingsDeleteAccountConsequence1 =>
      'Tu perfil y tus credenciales serán borrados permanentemente.';

  @override
  String get settingsDeleteAccountConsequence2 =>
      'Todas las recetas, ramas y commits que creaste serán eliminados.';

  @override
  String get settingsDeleteAccountConsequence3 =>
      'Los commits con los que contribuiste a recetas de otros chefs se anonimizarán como \'Chef eliminado\'.';

  @override
  String get settingsDeleteAccountConsequence4 =>
      'Todas las sesiones activas se cerrarán de inmediato.';

  @override
  String settingsDeleteAccountTypeInstruction(String handle) {
    return 'Escribe @$handle para confirmar';
  }

  @override
  String get settingsDeleteAccountConfirmButton =>
      'Eliminar cuenta permanentemente';

  @override
  String get settingsAccountDeletedSuccess => 'Tu cuenta ha sido eliminada.';

  @override
  String unitGramSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gramos',
      one: '$count gramo',
    );
    return '$_temp0';
  }

  @override
  String unitKilogramSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kilogramos',
      one: '$count kilogramo',
    );
    return '$_temp0';
  }

  @override
  String unitMilligramSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miligramos',
      one: '$count miligramo',
    );
    return '$_temp0';
  }

  @override
  String unitMilliliterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mililitros',
      one: '$count mililitro',
    );
    return '$_temp0';
  }

  @override
  String unitCentiliterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centilitros',
      one: '$count centilitro',
    );
    return '$_temp0';
  }

  @override
  String unitDeciliterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decilitros',
      one: '$count decilitro',
    );
    return '$_temp0';
  }

  @override
  String unitLiterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count litros',
      one: '$count litro',
    );
    return '$_temp0';
  }

  @override
  String unitTeaspoonSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cucharaditas',
      one: '$count cucharadita',
    );
    return '$_temp0';
  }

  @override
  String unitTablespoonSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cucharadas',
      one: '$count cucharada',
    );
    return '$_temp0';
  }

  @override
  String unitPieceSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piezas',
      one: '$count pieza',
    );
    return '$_temp0';
  }

  @override
  String semanticsStepNumber(int number) {
    return 'Paso $number';
  }

  @override
  String get exploreSearchHint => 'Buscar recetas, platos o @chefs…';

  @override
  String get emptySearchTitle => 'Sin platos coincidentes';

  @override
  String get exploreEmptyTitle => 'No se encontraron recetas';

  @override
  String get exploreEmptyMessage => 'Vuelve más tarde o ajusta tu búsqueda.';

  @override
  String get emptyMyRecipesTitle => 'Aún no tienes recetas';

  @override
  String get actionNewRecipe => 'Nueva receta';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterPublic => 'Públicas';

  @override
  String get filterPrivate => 'Privadas';

  @override
  String get loadMoreError => 'Error al cargar más recetas';

  @override
  String get loadMoreRetry => 'Pulsa para reintentar';

  @override
  String get actionEditDish => 'Editar plato';

  @override
  String get actionTimelineHistory => 'Historial';

  @override
  String get actionStartVariant => 'Crear variante';

  @override
  String get actionMakePublic => 'Hacer pública';

  @override
  String get actionMakePrivate => 'Hacer privada';

  @override
  String get actionDeleteRecipe => 'Eliminar receta';

  @override
  String get deleteRecipeDialogTitle => '¿Eliminar esta receta?';

  @override
  String get deleteRecipeDialogMessage =>
      'Esta acción no se puede deshacer. Se eliminarán todas las variantes y confirmaciones permanentemente.';

  @override
  String get recipeDeletedMessage => 'Receta eliminada';

  @override
  String get recipeVisibilityUpdated => 'Visibilidad de la receta actualizada';

  @override
  String scaledPreviewBadge(String multiplier) {
    return 'Vista escalada ($multiplier×)';
  }

  @override
  String get actionResetScaling => 'Restablecer a 1×';

  @override
  String get labelBakersPercentage => '% Panadero';

  @override
  String get labelBakersAnchor => 'Base (100%)';

  @override
  String labelServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porciones',
      one: '1 porción',
    );
    return '$_temp0';
  }

  @override
  String labelPrepTime(int minutes) {
    return 'Prep: ${minutes}m';
  }

  @override
  String labelCookTime(int minutes) {
    return 'Cocción: ${minutes}m';
  }

  @override
  String labelTotalTime(int minutes) {
    return 'Total: ${minutes}m';
  }

  @override
  String labelDifficulty(String difficulty) {
    return 'Dificultad: $difficulty';
  }

  @override
  String get labelChefHeadnote => 'Notas del chef';

  @override
  String get labelTastingNoteTitle => 'Nota de cata del chef';

  @override
  String get labelWhatChangedTitle => '¿Qué cambió?';

  @override
  String get sectionIngredients => 'Ingredientes';

  @override
  String get sectionMethod => 'Preparación';

  @override
  String get sectionIngredientShifts => 'Cambios de ingredientes';

  @override
  String get sectionTechniqueDeltas => 'Cambios de técnica';

  @override
  String get sectionMetadataDeltas => 'Detalles de la receta';

  @override
  String get labelOriginalVariant => 'Original';

  @override
  String get recipeVariantsTitle => 'Variantes de la receta';

  @override
  String get recipeVariantsSubtitle =>
      'Cada variante es una versión independiente del plato (una rama en Git) donde puedes ajustar ingredientes o pasos sin alterar las demás.';

  @override
  String variantSelectorPrefix(String name) {
    return 'Variante: $name';
  }

  @override
  String get labelBaseRecipeDescription =>
      'Versión base principal de esta receta';

  @override
  String createVariantBranchingExplanation(
    String variantName,
    String branch,
    String hash,
  ) {
    return 'Partiendo de $variantName ($branch · #$hash). Podrás probar cambios en ingredientes o pasos sin alterar la receta original.';
  }

  @override
  String get createVariantGitPreviewLabel => 'Rama Git que se creará:';

  @override
  String recipeEditorEditingVariantBanner(String name) {
    return 'Editando variante: $name';
  }

  @override
  String get labelExperimentalVariant => 'Variante experimental';

  @override
  String get actionStartNewVariant => 'Crear nueva variante';

  @override
  String deleteVariantLabel(String name) {
    return 'Eliminar variante $name';
  }

  @override
  String get deleteVariantDialogTitle => '¿Eliminar variante?';

  @override
  String deleteVariantDialogMessage(String name) {
    return '¿Seguro que deseas eliminar la variante \"$name\"? Esta acción no se puede deshacer.';
  }

  @override
  String get deleteVariantConfirmButton => 'Eliminar variante';

  @override
  String get createVariantTitle => 'Crear nueva variante';

  @override
  String createVariantBranchingFrom(String hash, String branch) {
    return 'Derivando de la iteración $hash ($branch)';
  }

  @override
  String get createVariantExperimentPrompt => '¿Con qué estás experimentando?';

  @override
  String get createVariantExperimentHint => 'ej. Más pimienta negra';

  @override
  String get createVariantBranchIdLabel => 'ID de la rama';

  @override
  String get createVariantEditId => 'Editar ID de rama';

  @override
  String get createVariantSubmitButton => 'Crear variante';

  @override
  String createVariantSuccessMessage(String name) {
    return 'Variante \"$name\" creada';
  }

  @override
  String get createVariantConflictError =>
      'Ya existe una variante con este nombre';

  @override
  String deleteVariantSuccessMessage(String name) {
    return 'Variante \"$name\" eliminada';
  }

  @override
  String get presetSpicier => '🌶 Más picante';

  @override
  String get presetPlantBased => '🌱 Basada en plantas';

  @override
  String get presetQuickWeeknight => '⚡ Rápida entre semana';

  @override
  String get presetExtraRich => '🧀 Extra cremosa';

  @override
  String get presetMilder => '🧂 Menos sal / suave';

  @override
  String get validationBranchEmpty =>
      'El nombre de la rama no puede estar vacío';

  @override
  String get validationBranchTooLong =>
      'El nombre de la rama no puede superar 50 caracteres';

  @override
  String get validationBranchReservedHead =>
      'El nombre de la rama no puede ser \'HEAD\'';

  @override
  String get validationBranchInvalidFormat =>
      'Formato de rama inválido. Usa letras minúsculas, números y guiones.';

  @override
  String get recipeEditorNewTitle => 'Nueva receta';

  @override
  String get recipeEditorEditTitle => 'Editar receta';

  @override
  String get recipeEditorNameLabel => 'Nombre de la receta';

  @override
  String get recipeEditorNameHint => 'ej. Carbonara tradicional';

  @override
  String get recipeEditorDescLabel => 'Descripción (opcional)';

  @override
  String get recipeEditorDescHint =>
      'Una breve historia o contexto culinario...';

  @override
  String get recipeEditorVisibilityLabel => 'Visibilidad';

  @override
  String get recipeEditorVisibilityPublic => 'Pública — Visible para todos';

  @override
  String get recipeEditorVisibilityPrivate => 'Privada — Solo tú puedes verla';

  @override
  String get recipeEditorServingsLabel => 'Porciones';

  @override
  String get recipeEditorPrepMinutesLabel => 'Prep (min)';

  @override
  String get recipeEditorCookMinutesLabel => 'Cocción (min)';

  @override
  String get recipeEditorDifficultyLabel => 'Dificultad';

  @override
  String get recipeEditorIngredientsSection => 'Ingredientes';

  @override
  String get recipeEditorAddIngredient => 'Añadir ingrediente';

  @override
  String get recipeEditorStepsSection => 'Pasos de cocina';

  @override
  String get recipeEditorAddStep => 'Añadir paso';

  @override
  String get recipeEditorIngredientNameHint => 'Nombre del ingrediente';

  @override
  String get recipeEditorAmountHint => 'Cantidad';

  @override
  String get recipeEditorPrepNoteHint => 'Preparación (ej. picado)';

  @override
  String get recipeEditorUnitMass => 'Masa';

  @override
  String get recipeEditorUnitVolume => 'Volumen';

  @override
  String get recipeEditorUnitCount => 'Unidades';

  @override
  String get recipeEditorUnitUnmeasured => 'Sin medir';

  @override
  String get recipeEditorAnchorChip => '⚖️ Ancla';

  @override
  String get recipeEditorOptionalChip => 'Opcional';

  @override
  String recipeEditorStepNumber(int number) {
    return 'Paso $number';
  }

  @override
  String get recipeEditorStepInstructionHint =>
      'Describe qué hacer... Usa @ingrediente para mencionarlos';

  @override
  String get recipeEditorMoveUp => 'Mover hacia arriba';

  @override
  String get recipeEditorMoveDown => 'Mover hacia abajo';

  @override
  String get recipeEditorDeleteStep => 'Eliminar paso';

  @override
  String get recipeEditorDeleteIngredient => 'Eliminar ingrediente';

  @override
  String get recipeEditorQuickInsertTimer => '+ ⏱ Temporizador';

  @override
  String get recipeEditorQuickInsertTemp => '+ 🌡 Temp';

  @override
  String get recipeEditorCoverageAllUsed =>
      'Todos los ingredientes mencionados en los pasos';

  @override
  String recipeEditorCoverageMissing(String ingredients) {
    return '⚠️ Aún no mencionados en ningún paso: $ingredients';
  }

  @override
  String get recipeEditorStagingSection => 'Revisar y registrar';

  @override
  String get recipeEditorWhatChangedLabel => '¿Qué cambió?';

  @override
  String get recipeEditorWhatChangedHint =>
      'ej. Menos pimienta negra, más agua de cocción';

  @override
  String get recipeEditorTastingNoteLabel =>
      '¿Por qué? / Nota de cata (opcional)';

  @override
  String get recipeEditorTastingNoteHint =>
      'ej. La pimienta dominó la emulsión la última vez. El resultado fue mucho más cremoso.';

  @override
  String recipeEditorCharsRemaining(int count) {
    return '$count caracteres restantes';
  }

  @override
  String get recipeEditorRecordIteration => 'Registrar iteración';

  @override
  String get recipeEditorCreateRecipe => 'Crear receta';

  @override
  String get recipeEditorNoChangesHelper =>
      'Haz al menos un cambio en los ingredientes, pasos o metadatos para registrar una nueva iteración.';

  @override
  String get recipeEditorConflictTitle => 'Conflicto de iteración';

  @override
  String get recipeEditorConflictSubtitle =>
      'Alguien publicó cambios en esta rama mientras editabas. Tu borrador está completamente a salvo.';

  @override
  String get recipeEditorConflictSaveVariant =>
      'Guardar como nueva variante (Recomendado)';

  @override
  String recipeEditorConflictSaveVariantDesc(String branch) {
    return 'Crea la rama \'$branch\' con tus cambios sin sobrescribir los últimos commits.';
  }

  @override
  String get recipeEditorConflictReviewLatest =>
      'Revisar contra la última versión';

  @override
  String get recipeEditorConflictReviewLatestDesc =>
      'Actualizar comparación a la última versión y revisar cambios antes de registrar.';

  @override
  String get recipeEditorValidationNoIngredients =>
      'Se requiere al menos un ingrediente';

  @override
  String get recipeEditorValidationNoSteps => 'Se requiere al menos un paso';

  @override
  String recipeEditorValidationDuplicateIngredient(String name) {
    return 'Nombre de ingrediente duplicado: $name';
  }

  @override
  String get recipeEditorValidationInvalidQuantity =>
      'La cantidad debe ser mayor que cero';

  @override
  String get recipeEditorValidationInvalidTime =>
      'El tiempo total (prep + cocción) debe ser mayor que cero';

  @override
  String get recipeEditorValidationInvalidServings =>
      'Las porciones deben estar entre 1 y 100';

  @override
  String get recipeEditorValidationPipeForbidden =>
      'El carácter \'|\' no está permitido en instrucciones ni notas';

  @override
  String get historyTitle => 'Evolución de la receta';

  @override
  String get filterAllVariants => 'Todas las variantes';

  @override
  String get filterMainLineOnly => 'Solo línea principal';

  @override
  String get actionBranchFromHere => 'Crear variante desde aquí';

  @override
  String get historyEmptyTitle => 'Aún no hay iteraciones';

  @override
  String get historyEmptyMessage =>
      'Los commits de esta receta aparecerán a lo largo de la línea temporal.';

  @override
  String tastingNotePrefix(String note) {
    return 'Por qué: $note';
  }

  @override
  String timelineCommitSemantics(String headline, String author, String time) {
    return 'Iteración $headline, por $author, $time';
  }

  @override
  String timelineMergeCommitSemantics(
    String headline,
    String author,
    String time,
  ) {
    return 'Iteración de fusión $headline, por $author, $time';
  }

  @override
  String get timelineSelectCommitPrompt =>
      'Selecciona una iteración para inspeccionar sus cambios culinarios y snapshot.';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profilePublicTitle => 'Perfil de chef';

  @override
  String profileCookingSince(String date) {
    return 'Cocinando en GastroGit desde $date';
  }

  @override
  String profileCopyHandleSuccess(String handle) {
    return '@$handle copiado al portapapeles';
  }

  @override
  String get profileCopyHandleTooltip => 'Copiar identificador del chef';

  @override
  String profileFilterAll(int count) {
    return 'Todas ($count)';
  }

  @override
  String profileFilterPublic(int count) {
    return 'Públicas ($count)';
  }

  @override
  String profileFilterPrivate(int count) {
    return 'Privadas ($count)';
  }

  @override
  String get profileEmptyRecipesTitle => 'Aún no hay recetas públicas';

  @override
  String get profileEmptyRecipesMessage =>
      'Este chef aún no ha publicado ninguna receta.';

  @override
  String get profileMyRecipesEmptyTitle => 'Aún no tienes recetas';

  @override
  String get profileMyRecipesEmptyMessage =>
      'Comienza tu viaje culinario creando tu primera receta.';

  @override
  String get profileGuestTitle => 'Tu perfil culinario';

  @override
  String get profileGuestDescription =>
      'Inicia sesión para ver tus repositorios de recetas, platos destacados y contribuciones culinarias.';

  @override
  String get profileNotFoundTitle => 'Chef no encontrado';

  @override
  String profileNotFoundMessage(String handle) {
    return 'El chef @$handle no existe o puede haber sido eliminado.';
  }

  @override
  String get profileRecipesSection => 'Recetas';

  @override
  String get profileEditAvatarSemantics => 'Cambiar foto de perfil';

  @override
  String get profileAvatarUpdatedSuccess => 'Foto de perfil actualizada';

  @override
  String get profileAvatarRemovedSuccess => 'Foto de perfil eliminada';

  @override
  String get forceUpdateTitle => 'Es hora de actualizar tus utensilios';

  @override
  String forceUpdateMessage(
    String currentVersion,
    String minVersion,
    String latestVersion,
  ) {
    return 'Tu versión de la app (v$currentVersion) ya no es compatible. Actualiza al menos a la v$minVersion (última: v$latestVersion) para continuar.';
  }

  @override
  String get forceUpdateRetry => 'Volver a comprobar';

  @override
  String get actionReportRecipe => 'Reportar receta';

  @override
  String get reportRecipeTitle => 'Reportar receta';

  @override
  String get reportRecipeSubtitle =>
      'Ayuda a mantener la cocina de GastroGit segura y respetuosa. Revisamos los reportes en un plazo de 24 horas.';

  @override
  String get reportReasonSpam => 'Spam o engañoso';

  @override
  String get reportReasonInappropriate => 'Contenido inapropiado u ofensivo';

  @override
  String get reportReasonCopyright =>
      'Derechos de autor o copia sin atribución';

  @override
  String get reportReasonOther => 'Otro motivo';

  @override
  String get reportDetailsLabel => 'Detalles';

  @override
  String get reportDetailsHint => 'Describe qué problema tiene esta receta...';

  @override
  String get reportDetailsRequiredHelper =>
      'Obligatorio al seleccionar \"Otro motivo\"';

  @override
  String get reportSubmit => 'Enviar reporte';

  @override
  String get reportSuccess =>
      'Reporte enviado. Gracias por ayudar a mantener GastroGit seguro.';

  @override
  String get requireAuthReportTitle => 'Inicia sesión para reportar recetas';

  @override
  String get requireAuthReportPitch =>
      'Crea una cuenta o inicia sesión para enviar reportes de moderación.';

  @override
  String get actionReportChef => 'Reportar chef';

  @override
  String get reportChefTitle => 'Reportar chef';

  @override
  String get reportChefSubtitle =>
      'Ayuda a mantener la cocina de GastroGit segura y respetuosa. Revisamos los reportes en un plazo de 24 horas.';

  @override
  String get reportChefDetailsHint =>
      'Describe qué problema tiene este perfil...';

  @override
  String get requireAuthReportChefTitle => 'Inicia sesión para reportar chefs';

  @override
  String actionBlockChef(String handle) {
    return 'Bloquear a @$handle';
  }

  @override
  String get actionUnblock => 'Desbloquear';

  @override
  String blockChefDialogTitle(String handle) {
    return '¿Bloquear a @$handle?';
  }

  @override
  String blockChefDialogMessage(String handle) {
    return 'Dejarás de ver las recetas de @$handle en Explorar. Puedes desbloquearlo en cualquier momento desde Ajustes.';
  }

  @override
  String blockChefSuccess(String handle) {
    return 'Has bloqueado a @$handle';
  }

  @override
  String unblockChefSuccess(String handle) {
    return 'Has desbloqueado a @$handle';
  }

  @override
  String get requireAuthBlockTitle => 'Inicia sesión para bloquear chefs';

  @override
  String get requireAuthBlockPitch =>
      'Crea una cuenta o inicia sesión para gestionar chefs bloqueados.';

  @override
  String get settingsBlockedChefs => 'Chefs bloqueados';

  @override
  String get blockedChefsTitle => 'Chefs bloqueados';

  @override
  String get blockedChefsEmptyTitle => 'No hay chefs bloqueados';

  @override
  String get blockedChefsEmptyMessage => 'No has bloqueado a ningún chef.';

  @override
  String chefBlockedNotice(String handle) {
    return 'Has bloqueado a @$handle. Sus recetas están ocultas en tu feed de Explorar.';
  }

  @override
  String get settingsExportData => 'Exportar mis datos (JSON)';

  @override
  String get dataExportTitle => 'Exportación de tus datos de GastroGit';

  @override
  String dataExportSummary(String date, int recipeCount, int commitCount) {
    return 'Exportado el $date • $recipeCount recetas • $commitCount commits';
  }

  @override
  String get dataExportCopyJson => 'Copiar JSON';

  @override
  String get dataExportCopied =>
      'JSON de datos personales copiado al portapapeles';

  @override
  String get settingsAccountDeletionInfo => 'Política de eliminación de cuenta';

  @override
  String get legalPrivacyTitle => 'Política de privacidad';

  @override
  String get legalPrivacyUpdated =>
      'Vigente para GastroGit MVP • Cero rastreo de terceros';

  @override
  String get legalPrivacySection1Title => '1. Datos que recopilamos';

  @override
  String get legalPrivacySection1Body =>
      'Solo almacenamos la información necesaria para operar tu repositorio de recetas: tu @handle único, nombre visible opcional, correo electrónico para recuperación, las recetas, variantes y commits que creas, y las fotos opcionales que subas (fotos de portada o pasos de receta y tu foto de perfil). A las fotos subidas se les eliminan los metadatos EXIF en tu dispositivo antes de subirlas, se cifran en tránsito y se eliminan cuando borras tu cuenta.';

  @override
  String get legalPrivacySection2Title => '2. Autenticación y cookies';

  @override
  String get legalPrivacySection2Body =>
      'Los tokens de acceso se mantienen estrictamente en memoria. Los refresh tokens rotativos se guardan en el Keychain/Keystore cifrado en móvil, o en una cookie HttpOnly SameSite=Strict en web.';

  @override
  String get legalPrivacySection3Title =>
      '3. Cero rastreo o redes publicitarias';

  @override
  String get legalPrivacySection3Body =>
      'GastroGit no incluye SDKs de publicidad, analítica de comportamiento ni seguimiento entre aplicaciones. Los diagnósticos de errores redactan automáticamente tokens e identificadores personales.';

  @override
  String get legalPrivacySection4Title =>
      '4. Tus derechos: exportación y eliminación';

  @override
  String get legalPrivacySection4Body =>
      'Puedes exportar todos tus datos personales en formato JSON portable desde Ajustes, o eliminar permanentemente tu cuenta y tus recetas en cualquier momento.';

  @override
  String get legalPrivacyExportCta => 'Ir a Ajustes para exportar datos';

  @override
  String get legalPrivacyDeletionCta =>
      'Información sobre eliminación de cuenta';

  @override
  String get legalTermsTitle => 'Términos de servicio';

  @override
  String get legalTermsUpdated =>
      'Normas de la comunidad culinaria y atribución de recetas';

  @override
  String get legalTermsSection1Title =>
      '1. Normas de la comunidad y tolerancia cero';

  @override
  String get legalTermsSection1Body =>
      'Trata a los demás chefs con respeto. Se prohíbe estrictamente el spam, acoso, discurso de odio, material ilegal y la copia no atribuida de obras protegidas.';

  @override
  String get legalTermsSection2Title =>
      '2. Reporte de contenido y bloqueo (Política UGC)';

  @override
  String get legalTermsSection2Body =>
      'Puedes reportar cualquier receta pública desde su menú o bloquear a cualquier chef desde su perfil. Todos los reportes se revisan en un plazo de 24 horas y el contenido abusivo se elimina con prontitud.';

  @override
  String get legalTermsSection3Title => '3. Versionado y atribución de recetas';

  @override
  String get legalTermsSection3Body =>
      'Las recetas públicas pueden inspeccionarse y adaptarse conservando el linaje culinario. Conservas la titularidad de tus recetas originales y notas de cata.';

  @override
  String get legalDeletionTitle => 'Eliminación de cuenta';

  @override
  String get legalDeletionIntro =>
      'Puedes eliminar tu cuenta de GastroGit en cualquier momento desde la app (Perfil → Ajustes → Eliminar cuenta) o directamente desde esta página.';

  @override
  String get legalDeletionErasedTitle =>
      'Qué se elimina permanentemente de inmediato';

  @override
  String get legalDeletionErasedBody =>
      '• Tu perfil de chef (@handle, nombre visible y correo)\n• Todas las sesiones activas y refresh tokens rotativos\n• Todas tus recetas (públicas y privadas), variantes y commits exclusivos de tus recetas';

  @override
  String get legalDeletionAnonymisedTitle =>
      'Qué se anonimiza para preservar el linaje';

  @override
  String get legalDeletionAnonymisedBody =>
      'Si otro chef creó un fork de tu receta pública, los commits que ya forman parte del DAG de Merkle de su fork permanecen intactos con el autor en null (\"deleted-chef\") para no corromper su historial.';

  @override
  String get legalDeletionCtaAuthenticated =>
      'Continuar para eliminar la cuenta';

  @override
  String get legalDeletionCtaGuest => 'Inicia sesión para eliminar tu cuenta';

  @override
  String get mediaUnavailable => 'Foto no disponible';

  @override
  String get mediaLightboxClose => 'Cerrar foto';

  @override
  String get mediaPickerAddPhoto => 'Añadir foto';

  @override
  String get mediaPickerReplacePhoto => 'Cambiar foto';

  @override
  String get mediaPickerRemovePhoto => 'Eliminar foto';

  @override
  String get mediaPickerUploading => 'Subiendo foto…';

  @override
  String mediaPickerUploadingProgress(int percent) {
    return 'Subiendo… $percent%';
  }

  @override
  String get mediaPickerAltTextLabel => 'Descripción (opcional)';

  @override
  String get mediaPickerAltTextHint => 'Describe esta foto para accesibilidad';

  @override
  String get mediaPickerAltTextTooLong =>
      'La descripción debe tener 200 caracteres o menos';

  @override
  String get mediaPickerAltTextPipeForbidden =>
      'El carácter \'|\' no está permitido en la descripción';

  @override
  String get mediaSourceSheetTitle => 'Opciones de foto';

  @override
  String get mediaSourceCamera => 'Hacer foto';

  @override
  String get mediaSourceGallery => 'Elegir de la galería';

  @override
  String get mediaSourceChooseFile => 'Elegir foto';

  @override
  String get mediaSourceRemove => 'Eliminar foto';

  @override
  String get recipeEditorCoverPhotoLabel => 'Foto de portada (opcional)';

  @override
  String get recipeEditorAddCoverPhoto => 'Añadir foto de portada';

  @override
  String get recipeEditorAddStepPhoto => 'Añadir foto del paso';

  @override
  String get recipeEditorCameraPermissionDenied =>
      'Permiso de cámara denegado. Actívalo en Ajustes o elige una foto de la galería.';

  @override
  String get recipeEditorPhotoLibraryPermissionDenied =>
      'Permiso de galería denegado. Actívalo en Ajustes para elegir una foto.';

  @override
  String get recipeEditorPhotoPickFailed =>
      'No se pudo abrir la foto seleccionada.';

  @override
  String recipeEditorPhotoCountLimit(int max) {
    return 'Puedes adjuntar hasta $max fotos por receta.';
  }

  @override
  String get recipeEditorWaitForUploads =>
      'Espera a que terminen las subidas de fotos antes de guardar.';

  @override
  String get recipeDiffCoverPhotoChanged => 'Foto de portada actualizada';

  @override
  String get mediaViewPhoto => 'Ver foto';
}
