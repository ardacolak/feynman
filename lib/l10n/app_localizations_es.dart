// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get back => 'Atrás';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get restore => 'Restaurar';

  @override
  String get undo => 'Deshacer';

  @override
  String get save => 'Guardar';

  @override
  String get start => 'Iniciar';

  @override
  String get pause => 'Pausar';

  @override
  String get review => 'Repasar';

  @override
  String get today => 'Hoy';

  @override
  String get overdue => 'Atrasado';

  @override
  String get free => 'Gratis';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Conectado';

  @override
  String get englishOnlyNotice =>
      'Este texto legal actualmente solo está disponible en inglés.';

  @override
  String get openInBrowser => 'Abrir en el navegador';

  @override
  String hiName(Object name) {
    return '¡Hola, $name!';
  }

  @override
  String get guestUser => 'Invitado';

  @override
  String get backToSchool => 'Vuelta a clases';

  @override
  String get sale50Off => '50% de descuento';

  @override
  String get getNow => 'Obtener ahora';

  @override
  String get startLearning => 'Empezar\na aprender';

  @override
  String get createNotes => 'Crear notas';

  @override
  String get createNotesDescription =>
      'Crea notas, cuestionarios, tarjetas y más para ayudarte a aprender más rápido.';

  @override
  String get createQuiz => 'Crear cuestionario';

  @override
  String get createQuizStarted => 'Creación del cuestionario iniciada';

  @override
  String get backToHome => 'Volver al inicio';

  @override
  String get myLibrary => 'Mi biblioteca';

  @override
  String get allNotes => 'Todas las notas';

  @override
  String get settings => 'Configuración';

  @override
  String get changeLanguage => 'Cambiar idioma';

  @override
  String get changeLanguageHelper => 'Cambia el idioma utilizado en la app';

  @override
  String get homeTab => 'Inicio';

  @override
  String get libraryTab => 'Biblioteca';

  @override
  String get progressTab => 'Progreso';

  @override
  String get profileTab => 'Perfil';

  @override
  String get welcomeTo => 'Bienvenido a';

  @override
  String get appTaglineTitle => '\"La técnica Feynman\"';

  @override
  String get appTaglineSubtitle => '\"Explícalo como si tuviera 5 años\"';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get skipForNow => 'Omitir por ahora';

  @override
  String get accountSecure => 'Tu cuenta está segura';

  @override
  String get byContinuingAgree => 'Al continuar, aceptas nuestra';

  @override
  String get andWord => 'y';

  @override
  String get googleSignInCancelled =>
      'Se canceló el inicio de sesión con Google.';

  @override
  String googleSignInFailed(Object error) {
    return 'Error al iniciar sesión con Google: $error';
  }

  @override
  String get googleSignOutFailed =>
      'No se pudo cerrar sesión. Inténtalo de nuevo.';

  @override
  String get connecting => 'Conectando...';

  @override
  String get syncYourProfileHint =>
      'Inicia sesión con Google para sincronizar tu perfil';

  @override
  String get logoutQuestion => '¿Cerrar sesión?';

  @override
  String get logoutPrompt => 'Tendrás que iniciar sesión de nuevo.';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get joinDateUnavailable => 'Fecha de registro no disponible';

  @override
  String joinedOn(Object date) {
    return 'Se unió el $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase aún no está configurado. Agrega google-services.json a android/app.';

  @override
  String get accountStatus => 'Estado de la cuenta';

  @override
  String get version => 'Versión';

  @override
  String get goalsAndStreak => 'Objetivos y racha';

  @override
  String get rateFeynmanAi => 'Califica Feynman AI con 5 estrellas';

  @override
  String get shareFeynmanAi => 'Compartir Feynman AI';

  @override
  String get getHelp => 'Obtener ayuda';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get termsOfService => 'Términos del servicio';

  @override
  String get superDangerZone => 'Zona de súper peligro';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get searchNotesHint => 'Busca notas, resúmenes o fuentes...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" eliminada';
  }

  @override
  String get noMatchesFound => 'No se encontraron coincidencias';

  @override
  String get noNotesYet => 'Aún no hay notas';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Prueba con otra palabra clave para \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Crea notas con el botón + para verlas aquí.';

  @override
  String get note => 'Nota';

  @override
  String get backToLibrary => 'Volver a la biblioteca';

  @override
  String get notePreviewPlaceholder =>
      'Esta es el área de vista previa de tu nota. Puedes conectar esta pantalla a tu modelo de contenido generado a continuación.';

  @override
  String get progressTitle => 'Progreso';

  @override
  String get last7Days => 'Últimos 7 días';

  @override
  String get streakLabel => 'Racha';

  @override
  String get studyTimeLabel => 'Tiempo de estudio';

  @override
  String get notesCreatedLabel => 'Notas creadas';

  @override
  String get avgQuizScoreLabel => 'Promedio de cuestionarios';

  @override
  String get metricTime => 'Tiempo';

  @override
  String get metricNotes => 'Notas';

  @override
  String get metricQuizzes => 'Cuestionarios';

  @override
  String get metricFlashcards => 'Tarjetas';

  @override
  String get metricStudyTimeLegend => 'Tiempo de estudio';

  @override
  String get metricNotesLegend => 'Notas creadas';

  @override
  String get metricQuizzesLegend => 'Cuestionarios completados';

  @override
  String get metricFlashcardsLegend => 'Tarjetas repasadas';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Total: $total $unit';
  }

  @override
  String get weeklyActivity => 'Actividad semanal';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get topics => 'Temas';

  @override
  String get topicsEmpty =>
      'Los temas principales aparecerán después de crear notas y completar algunos repasos.';

  @override
  String get todaysReview => 'Repaso de hoy';

  @override
  String get allCaughtUpToday => 'Todo al día por hoy. ¡Buen trabajo!';

  @override
  String get insights => 'Ideas clave';

  @override
  String get insightsEmpty =>
      'Las ideas clave se actualizarán cuando crees notas, hagas cuestionarios y repases tarjetas.';

  @override
  String get dayStreak => 'días de racha';

  @override
  String get openStreakDetails => 'Abrir detalles de la racha';

  @override
  String get quickAddMinutes => 'Añadir minutos rápido';

  @override
  String get todaySection => 'Hoy';

  @override
  String get weeklyGoal => 'Objetivo semanal';

  @override
  String get activeDays => 'Días activos';

  @override
  String get weeklyTarget => 'Meta semanal';

  @override
  String get weeklyGoalCompletedMessage =>
      'Objetivo semanal completado. Sigue sumando días activos.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# días más esta semana para alcanzar tu objetivo.',
      one: '# día más esta semana para alcanzar tu objetivo.',
    );
    return 'Estudia $_temp0';
  }

  @override
  String get goalSettings => 'Configuración de objetivos';

  @override
  String get dailyGoal => 'Objetivo diario';

  @override
  String get weeklyGoalSetting => 'Objetivo semanal';

  @override
  String get saveGoals => 'Guardar objetivos';

  @override
  String get badges => 'Insignias';

  @override
  String get reminder => 'Recordatorio';

  @override
  String reminderTime(Object time) {
    return 'Hora del recordatorio: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Completa el objetivo de hoy para mantener tu racha.';

  @override
  String get startStudySession => 'Iniciar sesión de estudio';

  @override
  String get addMinutes => 'Añadir minutos';

  @override
  String get bestStreak => 'Mejor racha';

  @override
  String get focusSession => 'Sesión de enfoque';

  @override
  String get stopAndSave => 'Detener y guardar';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# horas',
      one: '# hora',
    );
    return 'Extendiste tu racha con $_temp0 restantes en el día. ¡Buen trabajo!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# horas',
      one: '# hora',
    );
    return '$_temp0 restantes hoy.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Estudia $count min más hoy para mantener tu racha.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return '$count min más para mantenerla.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# días',
      one: '# día',
    );
    return 'Empieza hoy para proteger tu racha de $_temp0.';
  }

  @override
  String get streakStartNewMessage =>
      'Completa tu objetivo de hoy para comenzar una nueva racha.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal min hoy';
  }

  @override
  String get restoringPurchases => 'Restaurando compras';

  @override
  String get processingPurchase => 'Procesando compra';

  @override
  String get loadingOffers => 'Cargando ofertas';

  @override
  String get premiumActiveLabel => 'Premium activo';

  @override
  String get previewPremium => 'Vista previa de Premium';

  @override
  String get startPremium => 'Activar Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'Preferencia de oferta seleccionada: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Integración de pagos: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Estado de la suscripción';

  @override
  String activeProductLabel(Object id) {
    return 'Producto activo: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Problema de paywall: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'El modo de vista previa de Adapty está activo. Añade ADAPTY_PUBLIC_SDK_KEY para cambiar esta pantalla a compras reales de la tienda.';

  @override
  String get billingLoadingMessage =>
      'Adapty está conectado. Los productos de la tienda se están cargando para esta ubicación.';

  @override
  String get billingErrorMessage =>
      'Adapty está conectado, pero no se pudo cargar la ubicación del paywall. Mantén esta pantalla en vista previa hasta corregir la configuración del panel.';

  @override
  String get billingReadyMessage =>
      'Adapty está conectado. Los precios, el flujo de compra y la restauración ahora usan los productos de la tienda de la ubicación actual.';

  @override
  String get weeklyPlanTitle => 'Semanal';

  @override
  String get weeklyPlanSubtitle =>
      'Acceso flexible para períodos activos de exámenes';

  @override
  String get yearlyPlanTitle => 'Anual';

  @override
  String get yearlyPlanSubtitle => 'Mejor valor para estudiar todos los días';

  @override
  String get monthlyPlanTitle => 'Mensual';

  @override
  String get monthlyPlanSubtitle =>
      'Opción equilibrada para ciclos de estudio más cortos';

  @override
  String get previewOnly => 'Solo vista previa';

  @override
  String get bestOffer => 'MEJOR OFERTA';

  @override
  String get popular => 'POPULAR';

  @override
  String get purchasesRestored => 'Compras restauradas correctamente.';

  @override
  String get noActivePurchasesToRestore =>
      'No se encontraron compras activas para restaurar.';

  @override
  String get purchaseCancelled => 'La compra fue cancelada.';

  @override
  String get purchasePending => 'La compra está pendiente de confirmación.';

  @override
  String get premiumAccessUpdated =>
      'El acceso Premium se actualizó correctamente.';

  @override
  String purchaseFailed(Object error) {
    return 'La compra falló: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'La restauración falló: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty no configurado';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty conectado, paywall no disponible';

  @override
  String get syncingStoreProducts => 'Sincronizando productos de la tienda';

  @override
  String get adaptyConnected => 'Adapty conectado';

  @override
  String get adaptyConnectedNoProducts =>
      'Adapty conectado, no se cargaron productos';

  @override
  String get pricingNotOpenedYet =>
      'La pantalla de precios aún no se ha abierto';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Última visita al checkout: $value';
  }

  @override
  String get noRestoreRequestYet =>
      'Aún no se ha enviado ninguna solicitud de restauración';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Última solicitud de restauración: $value';
  }

  @override
  String get noPremiumEntitlement => 'No hay acceso Premium activo';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium activo hasta $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium activo. Todos los modos de generación están desbloqueados.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'El plan gratis incluye $limit generaciones de texto/imagen por día. La generación por audio, YouTube y PDF requiere Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'La generación ilimitada de notas está disponible para esta cuenta.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label es Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label está disponible en Premium. Actualiza para desbloquear la generación de notas por PDF, YouTube y audio.';
  }

  @override
  String get dailyFreeLimitReachedTitle =>
      'Se alcanzó el límite diario gratuito';

  @override
  String get dailyFreeLimitReachedMessage =>
      'El plan gratis incluye 2 generaciones diarias de notas por texto/imagen. Actualiza para continuar sin límites.';

  @override
  String get generationAvailableTitle => 'Generación disponible';

  @override
  String generationAvailableMessage(int count) {
    return 'El plan gratis tiene $count generaciones de texto/imagen restantes hoy.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Plan gratis: quedan $remaining de $limit generaciones de texto/imagen hoy.';
  }

  @override
  String get createSheetTitle => 'Crear nota/juego/aprendizaje';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Grabar audio';

  @override
  String get recordAudioSubtitle =>
      'Genera una nota a partir de cualquier grabación de audio';

  @override
  String get uploadAudio => 'Subir audio';

  @override
  String get uploadAudioSubtitle =>
      'Sube un archivo de audio para generar un tema';

  @override
  String get captureTextOrImage => 'Capturar texto o imagen';

  @override
  String get captureTextOrImageSubtitle =>
      'Captura cualquier contenido para generar un tema';

  @override
  String get youtubeVideo => 'Video de YouTube';

  @override
  String get youtubeSubtitle =>
      'Introduce un enlace de YouTube para generar un tema';

  @override
  String get pdfBookOrDocument => 'Libro o documento PDF';

  @override
  String get pdfSubtitle => 'Sube un documento PDF para generar un tema';

  @override
  String get customText => 'Texto personalizado';

  @override
  String get customTextSubtitle =>
      'Introduce texto personalizado para generar un tema';

  @override
  String get topicGenerateLanguage => 'Idioma de generación del tema';

  @override
  String get autoDetectLanguage => 'Detección automática';

  @override
  String get generateTopic => 'Generar tema';

  @override
  String get generating => 'Generando...';

  @override
  String get generatingNotes => 'Generando notas...';

  @override
  String get generatedTopic => 'Tema generado';

  @override
  String get keyPoints => 'Puntos clave';

  @override
  String get sourceMetadata => 'Metadatos de la fuente';

  @override
  String get sourceReferences => 'Referencias de la fuente';

  @override
  String get clipboardEmpty => 'El portapapeles está vacío';

  @override
  String get pasteText => 'Pegar texto';

  @override
  String get enterYourText => 'Introduce tu texto';

  @override
  String get typeOrPasteTextHere => 'Escribe o pega tu texto aquí...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Introduce al menos $min caracteres ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Pulsa para subir un PDF';

  @override
  String get supportedPdfFormats =>
      '(Formatos compatibles: pdf, tamaño máximo 30 MB)';

  @override
  String get changeFile => 'Cambiar archivo';

  @override
  String get validPdfFileError => 'Selecciona un archivo PDF válido';

  @override
  String get pdfTooLargeError => 'El PDF debe tener 30 MB o menos';

  @override
  String get pressToUploadAudio => 'Pulsa para subir audio';

  @override
  String get uploading => 'Subiendo...';

  @override
  String get supportedAudioFormats =>
      '(Formatos compatibles: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Audio subido';

  @override
  String get preview => 'Vista previa';

  @override
  String durationLabel(Object value) {
    return 'Duración: $value';
  }

  @override
  String get transcriptionTitle => 'Transcripción';

  @override
  String get uploadAudioStatusIdle =>
      'Sube un archivo de audio para transcribirlo en notas.';

  @override
  String get audioSelectedReady =>
      'Archivo de audio seleccionado. Listo para transcribir.';

  @override
  String get widgetTestAudioSelected =>
      'Audio de prueba del widget seleccionado.';

  @override
  String get audioUploadFailed =>
      'La subida de audio falló. Inténtalo de nuevo.';

  @override
  String get downloadingSpeechModel =>
      'Descargando el modelo de voz en el dispositivo...';

  @override
  String get transcribingAudioOnDevice =>
      'Transcribiendo el audio en este dispositivo...';

  @override
  String get transcriptionReady => 'Transcripción lista.';

  @override
  String get transcribingAudio => 'Transcribiendo audio...';

  @override
  String get generateFromYoutube => 'Generar desde YouTube';

  @override
  String get youtubeDescription =>
      'Pega la URL de una clase, tutorial o video corto y genera un resumen listo para una nota.';

  @override
  String get enterYoutubeUrl => 'Introduce la URL de YouTube';

  @override
  String get pasteLink => 'Pegar enlace';

  @override
  String get openYoutubeApp => 'Abrir la app de YouTube';

  @override
  String get validYoutubeUrlError => 'Introduce una URL de YouTube válida';

  @override
  String get transcriptUnavailableForVideo =>
      'La transcripción no está disponible para este video.';

  @override
  String get videoAnalysisFailed =>
      'El análisis del video falló. Inténtalo de nuevo.';

  @override
  String get analyzingVideo => 'Analizando video...';

  @override
  String get relativeJustNow => 'justo ahora';

  @override
  String relativeMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get relativeOneDayAgo => 'hace 1 día';

  @override
  String relativeDaysAgo(int count) {
    return 'hace $count días';
  }

  @override
  String lastUpdated(Object date) {
    return 'Última actualización: $date';
  }

  @override
  String get daysShortUnit => 'd';

  @override
  String get minutesShortUnit => 'm';

  @override
  String get notesUnit => 'notas';

  @override
  String get quizzesUnit => 'cuestionarios';

  @override
  String get cardsUnit => 'tarjetas';

  @override
  String dayCountLabel(int count) {
    return '$count días';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count min';
  }

  @override
  String characterCount(int count) {
    return '$count caracteres';
  }

  @override
  String get notNow => 'Ahora no';

  @override
  String get viewPremium => 'Ver Premium';

  @override
  String get recordTapMicToStart => 'Toca el micrófono para empezar a grabar';

  @override
  String get speechRecognitionUnavailableDevice =>
      'El reconocimiento de voz no está disponible en este dispositivo.';

  @override
  String get microphoneAccessInitFailed =>
      'No se pudo inicializar el acceso al micrófono.';

  @override
  String get speechRecognitionUnavailable =>
      'El reconocimiento de voz no está disponible.';

  @override
  String get listening => 'Escuchando...';

  @override
  String get transcriptReadyToGenerate =>
      'La transcripción está lista para generar.';

  @override
  String get couldNotStartSpeechRecognition =>
      'No se pudo iniciar el reconocimiento de voz.';

  @override
  String get recording => 'Grabando...';

  @override
  String get recordingStoppedNoSpeech =>
      'Grabación detenida. Aún no se detectó voz.';

  @override
  String get recordSpeechFirst =>
      'Graba algo de voz primero para que podamos transcribirla.';

  @override
  String get noteGenerationFailed =>
      'La generación de la nota falló. Inténtalo de nuevo.';

  @override
  String get liveTranscriptPlaceholder =>
      'La transcripción en vivo aparecerá aquí mientras hablas.';

  @override
  String get generateNote => 'Generar nota';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Imagen de respaldo de prueba de widget capturada.';

  @override
  String get widgetTestImageCaptured => 'Imagen de prueba de widget capturada';

  @override
  String get imageCapturedNoOcr =>
      'Imagen capturada. El OCR aún no pudo detectar texto.';

  @override
  String get imageCapturedExtracted =>
      'Imagen capturada y texto extraído correctamente.';

  @override
  String get noTextDetectedManualEntry =>
      'No se detectó texto. Puedes escribir o pegar texto manualmente.';

  @override
  String get textExtractedFromImage => 'Texto extraído de la imagen.';

  @override
  String get imageCaptureFailed =>
      'La captura de imagen o el OCR fallaron. Inténtalo de nuevo.';

  @override
  String get sampleTextPasted => 'Texto de ejemplo pegado';

  @override
  String get captureOrEnterTextFirst =>
      'Primero captura una imagen o introduce texto';

  @override
  String get scanning => 'Escaneando...';

  @override
  String get captureImage => 'Capturar imagen';

  @override
  String get capturedImage => 'Imagen capturada';

  @override
  String get pasteOrTypeTextHere => 'Pega o escribe texto aquí...';

  @override
  String get pdfSelected => 'PDF seleccionado';

  @override
  String get choosePdfFirst => 'Primero elige un PDF';

  @override
  String get choosePdf => 'Elegir PDF';

  @override
  String get noPdfSelected => 'Ningún PDF seleccionado';

  @override
  String estimatedPages(int count) {
    return 'Páginas estimadas: $count';
  }

  @override
  String get masteryLockedIn => 'Consolidado';

  @override
  String get masteryOnTrack => 'En buen camino';

  @override
  String get masteryInProgress => 'En progreso';

  @override
  String get masteryNeedsFocus => 'Necesita atención';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarjetas atrasadas están',
      one: 'tarjeta atrasada está',
    );
    return '$count $_temp0 reduciendo la retención.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'El impulso subió $points pts en la última semana.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'El dominio bajó $points pts esta semana.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarjetas',
      one: 'tarjeta',
    );
    return 'Hoy vencen $count $_temp0. Mantén la racha.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Promedio del cuestionario $quiz% y recuerdo $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Promedio de cuestionarios de $score% en intentos recientes.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Tasa de recuerdo $recall% con $mastery% de dominio.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Tema nuevo. Construye el primer ciclo de repaso.';

  @override
  String get insightStartHere => 'Empieza aquí';

  @override
  String get insightCreateFirstNote => 'Crea tu primera nota';

  @override
  String get insightUnlockAfterFirstSession =>
      'Las ideas clave se desbloquean después de la primera sesión de estudio.';

  @override
  String get insightBestDay => 'Mejor día';

  @override
  String get insightPeakTime => 'Hora pico';

  @override
  String get insightStrongestTopic => 'Tema más fuerte';

  @override
  String get insightFocusNext => 'Enfócate después';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'Promedio de $minutes min cuando estudias el $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'Eres más constante los $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '$minutes min registrados en tu franja más fuerte.';
  }

  @override
  String get insightPeakTimeActions =>
      'La mayoría de tus acciones de estudio ocurren en esta franja.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% de dominio y sin tarjetas atrasadas.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarjetas atrasadas',
      one: 'tarjeta atrasada',
    );
    return '$mastery% de dominio, pero quedan $count $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Mantén la constancia';

  @override
  String get insightNoUrgentReviewPressure =>
      'No hay presión urgente de repaso ahora mismo.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarjetas atrasadas están',
      one: 'tarjeta atrasada está',
    );
    return '$count $_temp0 bloqueando la retención.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarjetas',
      one: 'tarjeta',
    );
    return 'Vencen $count $_temp0 y el dominio es de $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Mañana';

  @override
  String get timeWindowAfternoon => 'Tarde';

  @override
  String get timeWindowEvening => 'Noche';

  @override
  String get timeWindowLateNight => 'Madrugada';

  @override
  String get badgeUnlocked => 'Desbloqueado';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$count $_temp0 para desbloquear';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semanas',
      one: 'semana',
    );
    return '$count $_temp0 para desbloquear';
  }

  @override
  String get badgeTitleStreak3 => 'Llama de 3 días';

  @override
  String get badgeRuleStreak3 => 'Alcanza una racha de 3 días';

  @override
  String get badgeTitleStreak7 => 'Llama de 7 días';

  @override
  String get badgeRuleStreak7 => 'Alcanza una racha de 7 días';

  @override
  String get badgeTitleStreak14 => 'Llama de 14 días';

  @override
  String get badgeRuleStreak14 => 'Alcanza una racha de 14 días';

  @override
  String get badgeTitleStreak30 => 'Llama de 30 días';

  @override
  String get badgeRuleStreak30 => 'Alcanza una racha de 30 días';

  @override
  String get badgeTitleStreak60 => 'Llama de 60 días';

  @override
  String get badgeRuleStreak60 => 'Alcanza una racha de 60 días';

  @override
  String get badgeTitleStreak100 => 'Llama de 100 días';

  @override
  String get badgeRuleStreak100 => 'Alcanza una racha de 100 días';

  @override
  String get badgeTitleWeekly1 => 'Ganador semanal';

  @override
  String get badgeRuleWeekly1 => 'Cumple tu objetivo semanal una vez';

  @override
  String get badgeTitleWeekly4 => 'Impulso mensual';

  @override
  String get badgeRuleWeekly4 => 'Cumple tu objetivo semanal durante 4 semanas';

  @override
  String get badgeTitleDaily7 => 'Diario 7';

  @override
  String get badgeRuleDaily7 => 'Cumple el objetivo diario 7 veces';

  @override
  String get badgeTitleDaily30 => 'Diario 30';

  @override
  String get badgeRuleDaily30 => 'Cumple el objetivo diario 30 veces';

  @override
  String get storeProductManagedByAdapty =>
      'Producto de la tienda gestionado por la ubicación de Adapty';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty no está configurado. Pasa ADAPTY_PUBLIC_SDK_KEY para habilitar las compras.';

  @override
  String get offerUnavailableMessage =>
      'Esta oferta no está disponible en Adapty para la app actual.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty no está configurado. Pasa ADAPTY_PUBLIC_SDK_KEY para habilitar la restauración.';

  @override
  String get oneTimePurchase => 'Compra única';

  @override
  String renewsEvery(Object period) {
    return 'Se renueva cada $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Prueba gratis: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Prueba gratis disponible';

  @override
  String introOfferFrom(Object price) {
    return 'Oferta inicial desde $price';
  }

  @override
  String get introOfferAvailable => 'Oferta inicial disponible';

  @override
  String get specialOfferAvailable => 'Oferta especial disponible';

  @override
  String get periodDay => 'día';

  @override
  String get periodWeek => 'semana';

  @override
  String get periodMonth => 'mes';

  @override
  String get periodYear => 'año';

  @override
  String get periodOther => 'período';

  @override
  String get currentPlan => 'Plan actual';

  @override
  String get billingStatus => 'Estado de facturación';

  @override
  String get selectedOffer => 'Oferta seleccionada';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'Sincronización de tienda';

  @override
  String get product => 'Producto';

  @override
  String get profileId => 'ID de perfil';

  @override
  String get customerId => 'ID de cliente';

  @override
  String get currentProductValue => 'Valor actual del producto';

  @override
  String get accountBenefitGeneration =>
      'Genera notas desde texto, PDF, imagen, audio y fuentes de YouTube';

  @override
  String get accountBenefitReview =>
      'Repasa con tarjetas, cuestionarios y una cola de repetición espaciada';

  @override
  String get accountBenefitProgress =>
      'Sigue la actividad de estudio, las rachas y el progreso por tema';

  @override
  String get accountBenefitOrganize =>
      'Organiza notas en carpetas y edítalas más tarde';

  @override
  String get openPremiumPlans => 'Abrir planes Premium';

  @override
  String get restorePurchasesCta => 'Restaurar compras';

  @override
  String get faqCreateNoteQuestion => '¿Cómo creo una nueva nota?';

  @override
  String get faqCreateNoteAnswer =>
      'Usa el botón + en la barra inferior y elige Crear notas.';

  @override
  String get faqRestoreQuestion => '¿Cómo puedo restaurar compras?';

  @override
  String get faqRestoreAnswer =>
      'Abre Estado de la cuenta y toca Restaurar compras para sincronizar tu plan.';

  @override
  String get faqChangeLanguageQuestion => '¿Puedo cambiar el idioma de la app?';

  @override
  String get faqChangeLanguageAnswer =>
      'Sí. Ve a Perfil > Configuración > Cambiar idioma y guarda.';

  @override
  String get faqContactSupportQuestion => '¿Cómo contacto con soporte?';

  @override
  String get faqContactSupportAnswer =>
      'Usa la tarjeta Contactar con soporte abajo para enviarnos un correo.';

  @override
  String get contactSupport => 'Contactar con soporte';

  @override
  String get sendEmail => 'Enviar correo';

  @override
  String get reportBug => 'Reportar un error';

  @override
  String get bugDescriptionHint => 'Describe qué pasó...';

  @override
  String get bugReportDraftOpened => 'Borrador de reporte de error abierto';

  @override
  String get submit => 'Enviar';

  @override
  String get shareAppDescription =>
      'Aprende más rápido con notas, cuestionarios y herramientas de aprendizaje con IA.';

  @override
  String get linkCopied => 'Enlace copiado';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get share => 'Compartir';

  @override
  String get rateExperienceQuestion => '¿Cómo fue tu experiencia?';

  @override
  String get rateExperienceHelper =>
      'Tu valoración nos ayuda a mejorar y a llegar a más estudiantes.';

  @override
  String get tapToRate => 'Toca para valorar';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 seleccionado';
  }

  @override
  String get rateOnStore => 'Valorar en la tienda';

  @override
  String get sendFeedback => 'Enviar comentarios';

  @override
  String feedbackSubject(Object rating) {
    return 'Comentarios sobre Feynman AI ($rating)';
  }

  @override
  String get feedbackBody =>
      'Me gustaría compartir comentarios sobre Feynman AI.';

  @override
  String get cannotBeUndone => 'Esto no se puede deshacer';

  @override
  String get deleteAccountWarning =>
      'Tus notas, progreso y datos de cuenta se eliminarán permanentemente.';

  @override
  String get delete => 'Eliminar';

  @override
  String get deletionRequestDraftOpened =>
      'Borrador de correo para solicitud de eliminación abierto';

  @override
  String get dangerZone => 'Zona de peligro';

  @override
  String get deletingRemovesTitle =>
      'Eliminar tu cuenta quitará permanentemente:';

  @override
  String get dangerItemNotes => 'Todas las notas y el contenido creado';

  @override
  String get dangerItemProgress => 'Historial y progreso de aprendizaje';

  @override
  String get dangerItemSubscription => 'Suscripción y preferencias del perfil';

  @override
  String get typeDeleteToContinue => 'Escribe DELETE para continuar';

  @override
  String get appVersion => 'Versión de la app';

  @override
  String get buildNumber => 'Número de compilación';

  @override
  String get releaseChannel => 'Canal de lanzamiento';

  @override
  String get stable => 'Estable';

  @override
  String get changelogPreview => 'Vista previa de cambios';

  @override
  String get changelogLineOne =>
      'Nueva experiencia de configuración del perfil';

  @override
  String get changelogLineTwo => 'Mejora de las transiciones del paywall';

  @override
  String get changelogLineThree =>
      'Correcciones de rendimiento y mejoras visuales';

  @override
  String get noUpdatesAvailable => 'No hay actualizaciones disponibles';

  @override
  String get checkForUpdates => 'Buscar actualizaciones';

  @override
  String premiumFeatureTitle(Object feature) {
    return '$feature is Premium';
  }

  @override
  String premiumFeatureMessage(Object feature) {
    return '$feature is available on Premium. Upgrade to unlock it in your library workflow.';
  }

  @override
  String get askAiFeatureLabel => 'Ask AI';

  @override
  String get translateFeatureLabel => 'Translate';

  @override
  String folderCountTitle(int count) {
    return 'Folders ($count)';
  }

  @override
  String folderNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# notes',
      one: '# note',
    );
    return '$_temp0';
  }

  @override
  String get createFolderCta => 'Create Folder';

  @override
  String get folderNameLabel => 'Folder Name';

  @override
  String get enterFolderName => 'Enter folder name';

  @override
  String get folderNameRequired => 'Folder name is required';

  @override
  String get folderNameTooLong => 'Folder name must be 25 characters or less';

  @override
  String get folderNameReserved => 'All Notes is reserved';

  @override
  String get folderNameExists => 'Folder name already exists';

  @override
  String get renameFolderTitle => 'Rename Folder';

  @override
  String get deleteFolderTitle => 'Delete Folder';

  @override
  String deleteFolderMessage(Object name) {
    return 'Delete \"$name\" folder? Notes inside will move to All Notes.';
  }

  @override
  String get memoryPracticeSection => 'Memory Practice';

  @override
  String get flashcardsFeature => 'Flashcards';

  @override
  String get quizFeature => 'Quiz';

  @override
  String get visualSection => 'Visual';

  @override
  String get mindMapFeature => 'Mind Map';

  @override
  String get transcriptFeature => 'Transcript';

  @override
  String get actionsSection => 'Actions';

  @override
  String get editNotesAction => 'Edit notes';

  @override
  String get moveToFolderAction => 'Move to folder';

  @override
  String deleteNoteMessage(Object title) {
    return 'Delete \"$title\"?';
  }

  @override
  String addToFolderLabel(Object folder) {
    return 'Add to ($folder)';
  }

  @override
  String get smartNotesSectionTitle => 'Smart Notes';

  @override
  String get keyPointsSectionTitle => 'Key Points';

  @override
  String get noteKeyPointsEmptyState =>
      'Create a richer note or edit this one to highlight the main takeaways.';

  @override
  String get noteBodySectionTitle => 'Note Body';

  @override
  String get noteBodyEmptyState =>
      'This note does not have editable content yet.';

  @override
  String get sourceMetadataSectionTitle => 'Source Metadata';

  @override
  String get sourceReferencesSectionTitle => 'Source References';

  @override
  String get transcriptPreviewSectionTitle => 'Transcript Preview';

  @override
  String get feynmanModeLabel => 'Feynman';

  @override
  String get askAiPromptHint => 'Ask about this note...';

  @override
  String get sendPromptLabel => 'Send';

  @override
  String get noteSummaryEmptyState => 'No summary generated for this note yet.';

  @override
  String get translationLanguageLabel => 'Translation language';

  @override
  String get translationGeneratingLabel => 'Generating translation...';

  @override
  String get translationGeneratePreviewLabel => 'Generate Preview';

  @override
  String get translationPreviewTitle => 'Translation Preview';

  @override
  String get saveTranslatedCopyLabel => 'Save translated copy';

  @override
  String get savingTranslatedCopyLabel => 'Saving copy...';

  @override
  String get translatedCopySourceLabel => 'AI Translation';

  @override
  String get translationSourceNoteMetadataLabel => 'Translated from note';

  @override
  String get translationTargetLanguageMetadataLabel => 'Target language';

  @override
  String translationSavedSnackbar(Object title) {
    return '\"$title\" saved to your library';
  }

  @override
  String get flashcardsSwipeHint =>
      'Desliza a la izquierda o a la derecha para cambiar. Usa mostrar para comprobar la respuesta.';

  @override
  String get studyPrevious => 'Anterior';

  @override
  String get studyNext => 'Siguiente';

  @override
  String get studyShowAnswer => 'Mostrar respuesta';

  @override
  String get studyHideAnswer => 'Ocultar respuesta';

  @override
  String get studyPromptLabel => 'Pregunta';

  @override
  String get studyAnswerLabel => 'Respuesta';

  @override
  String get studyHintLabel => 'Pista';

  @override
  String get studySourceSnippetLabel => 'Fragmento de origen';

  @override
  String get studyThinkFirst => 'Piensa primero';

  @override
  String get studyRecallComplete => 'Recuerdo completado';

  @override
  String get flashcardsLoadErrorTitle => 'No se pudieron cargar las tarjetas';

  @override
  String get flashcardsEmptyTitle => 'A?n no hay tarjetas';

  @override
  String get flashcardsEmptyMessage =>
      'Crea o enriquece una nota primero y luego vuelve para repasarla como tarjetas.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Tarjeta $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# preguntas',
      one: '# pregunta',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count correctas';
  }

  @override
  String get quizLoadErrorTitle => 'No se pudo cargar el quiz';

  @override
  String get quizEmptyTitle => 'A?n no hay preguntas de quiz';

  @override
  String get quizEmptyMessage =>
      'Crea o enriquece una nota primero y luego vuelve para repasarla como quiz.';

  @override
  String get studyCurrentStatus => 'Actual';

  @override
  String get studyCompletedStatus => 'Completado';

  @override
  String get studyUpNextStatus => 'Siguiente';

  @override
  String get studyCorrectStatus => 'Correcto';

  @override
  String get studyReviewStatus => 'Repasar';

  @override
  String get studyContinue => 'Continuar';

  @override
  String get studyFinish => 'Finalizar';

  @override
  String studyQuestionNumber(int number) {
    return 'Pregunta $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return 'Pregunta $current de $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total preguntas listas, $correct correctas hasta ahora.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$percentage% de aciertos en $title';
  }

  @override
  String get quizCompletionFootnote =>
      'Esta puntuaci?n se basa en preguntas de quiz generadas localmente a partir de tu nota guardada.';
}
