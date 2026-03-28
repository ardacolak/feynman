// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get back => 'Voltar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get restore => 'Restaurar';

  @override
  String get undo => 'Desfazer';

  @override
  String get save => 'Salvar';

  @override
  String get start => 'Iniciar';

  @override
  String get pause => 'Pausar';

  @override
  String get review => 'Revisar';

  @override
  String get today => 'Hoje';

  @override
  String get overdue => 'Atrasado';

  @override
  String get free => 'Grátis';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Conectado';

  @override
  String get englishOnlyNotice =>
      'Este texto legal está disponível apenas em inglês no momento.';

  @override
  String get openInBrowser => 'Abrir no navegador';

  @override
  String hiName(Object name) {
    return 'Olá, $name!';
  }

  @override
  String get guestUser => 'Usuário convidado';

  @override
  String get backToSchool => 'Volta às aulas';

  @override
  String get sale50Off => 'Promoção 50% de desconto';

  @override
  String get getNow => 'Obter agora';

  @override
  String get startLearning => 'Começar\na aprender';

  @override
  String get createNotes => 'Criar notas';

  @override
  String get createNotesDescription =>
      'Crie notas, questionários, flashcards e muito mais para aprender mais rápido.';

  @override
  String get createQuiz => 'Criar questionário';

  @override
  String get createQuizStarted => 'Criação do questionário iniciada';

  @override
  String get backToHome => 'Voltar à tela inicial';

  @override
  String get myLibrary => 'Minha biblioteca';

  @override
  String get allNotes => 'Todas as notas';

  @override
  String get settings => 'Configurações';

  @override
  String get changeLanguage => 'Alterar idioma';

  @override
  String get changeLanguageHelper => 'Altere o idioma usado no app';

  @override
  String get homeTab => 'Início';

  @override
  String get libraryTab => 'Biblioteca';

  @override
  String get progressTab => 'Progresso';

  @override
  String get profileTab => 'Perfil';

  @override
  String get welcomeTo => 'Bem-vindo ao';

  @override
  String get appTaglineTitle => '\"A Técnica de Feynman\"';

  @override
  String get appTaglineSubtitle =>
      '\"Explique qualquer coisa como se eu tivesse 5 anos\"';

  @override
  String get signInWithGoogle => 'Entrar com Google';

  @override
  String get skipForNow => 'Pular por agora';

  @override
  String get accountSecure => 'Sua conta está segura';

  @override
  String get byContinuingAgree => 'Ao continuar, você concorda com nossa';

  @override
  String get andWord => 'e';

  @override
  String get googleSignInCancelled => 'O login com Google foi cancelado.';

  @override
  String googleSignInFailed(Object error) {
    return 'Falha no login com Google: $error';
  }

  @override
  String get googleSignOutFailed => 'Falha ao sair. Tente novamente.';

  @override
  String get connecting => 'Conectando...';

  @override
  String get syncYourProfileHint =>
      'Entre com Google para sincronizar seu perfil';

  @override
  String get logoutQuestion => 'Sair?';

  @override
  String get logoutPrompt => 'Será necessário entrar novamente.';

  @override
  String get logout => 'Sair';

  @override
  String get joinDateUnavailable => 'Data de entrada indisponível';

  @override
  String joinedOn(Object date) {
    return 'Entrou em $date';
  }

  @override
  String get firebaseConfigHint =>
      'O Firebase ainda não está configurado. Adicione google-services.json a android/app.';

  @override
  String get accountStatus => 'Status da conta';

  @override
  String get version => 'Versão';

  @override
  String get goalsAndStreak => 'Metas e sequência';

  @override
  String get rateFeynmanAi => 'Avalie o Feynman AI com 5 estrelas';

  @override
  String get shareFeynmanAi => 'Compartilhe o Feynman AI';

  @override
  String get getHelp => 'Obter ajuda';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get termsOfService => 'Termos de serviço';

  @override
  String get superDangerZone => 'Zona de super perigo';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get searchNotesHint => 'Pesquise notas, resumos ou fontes...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" excluída';
  }

  @override
  String get noMatchesFound => 'Nenhum resultado encontrado';

  @override
  String get noNotesYet => 'Ainda não há notas';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Tente outra palavra-chave para \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Crie notas pelo botão + para vê-las aqui.';

  @override
  String get note => 'Nota';

  @override
  String get backToLibrary => 'Voltar para a biblioteca';

  @override
  String get notePreviewPlaceholder =>
      'Esta é a área de pré-visualização da sua nota. Você pode conectar esta tela ao seu modelo de conteúdo gerado a seguir.';

  @override
  String get progressTitle => 'Progresso';

  @override
  String get last7Days => 'Últimos 7 dias';

  @override
  String get streakLabel => 'Sequência';

  @override
  String get studyTimeLabel => 'Tempo de estudo';

  @override
  String get notesCreatedLabel => 'Notas criadas';

  @override
  String get avgQuizScoreLabel => 'Média no questionário';

  @override
  String get metricTime => 'Tempo';

  @override
  String get metricNotes => 'Notas';

  @override
  String get metricQuizzes => 'Questionários';

  @override
  String get metricFlashcards => 'Flashcards';

  @override
  String get metricStudyTimeLegend => 'Tempo de estudo';

  @override
  String get metricNotesLegend => 'Notas criadas';

  @override
  String get metricQuizzesLegend => 'Questionários concluídos';

  @override
  String get metricFlashcardsLegend => 'Flashcards revisados';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Total: $total $unit';
  }

  @override
  String get weeklyActivity => 'Atividade semanal';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Mais';

  @override
  String get topics => 'Tópicos';

  @override
  String get topicsEmpty =>
      'Os principais tópicos aparecerão depois que você criar notas e concluir algumas revisões.';

  @override
  String get todaysReview => 'Revisão de hoje';

  @override
  String get allCaughtUpToday => 'Tudo em dia por hoje. Ótimo trabalho!';

  @override
  String get insights => 'Insights';

  @override
  String get insightsEmpty =>
      'Os insights serão atualizados quando você criar notas, fizer questionários e revisar cartões.';

  @override
  String get dayStreak => 'dias seguidos';

  @override
  String get openStreakDetails => 'Abrir detalhes da sequência';

  @override
  String get quickAddMinutes => 'Adição rápida de minutos';

  @override
  String get todaySection => 'Hoje';

  @override
  String get weeklyGoal => 'Meta semanal';

  @override
  String get activeDays => 'Dias ativos';

  @override
  String get weeklyTarget => 'Alvo semanal';

  @override
  String get weeklyGoalCompletedMessage =>
      'Meta semanal concluída. Continue acumulando dias ativos.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# dias nesta semana para atingir sua meta.',
      one: '# dia nesta semana para atingir sua meta.',
    );
    return 'Estude mais $_temp0';
  }

  @override
  String get goalSettings => 'Configurações de metas';

  @override
  String get dailyGoal => 'Meta diária';

  @override
  String get weeklyGoalSetting => 'Meta semanal';

  @override
  String get saveGoals => 'Salvar metas';

  @override
  String get badges => 'Insígnias';

  @override
  String get reminder => 'Lembrete';

  @override
  String reminderTime(Object time) {
    return 'Horário do lembrete: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Complete a meta de hoje para manter sua sequência viva.';

  @override
  String get startStudySession => 'Iniciar sessão de estudo';

  @override
  String get addMinutes => 'Adicionar minutos';

  @override
  String get bestStreak => 'Melhor sequência';

  @override
  String get focusSession => 'Sessão de foco';

  @override
  String get stopAndSave => 'Parar e salvar';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# horas',
      one: '# hora',
    );
    return 'Você estendeu sua sequência com $_temp0 restantes no dia. Bom trabalho!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# horas',
      one: '# hora',
    );
    return 'Restam $_temp0 hoje.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Estude mais $count min hoje para manter sua sequência viva.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return 'Mais $count min para continuar.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# dias',
      one: '# dia',
    );
    return 'Comece hoje para proteger sua sequência de $_temp0.';
  }

  @override
  String get streakStartNewMessage =>
      'Complete sua meta hoje para iniciar uma nova sequência.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal min hoje';
  }

  @override
  String get restoringPurchases => 'Restaurando compras';

  @override
  String get processingPurchase => 'Processando compra';

  @override
  String get loadingOffers => 'Carregando ofertas';

  @override
  String get premiumActiveLabel => 'Premium ativo';

  @override
  String get previewPremium => 'Visualizar Premium';

  @override
  String get startPremium => 'Iniciar Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'Preferência de oferta selecionada: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Integração de cobrança: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Status da assinatura';

  @override
  String activeProductLabel(Object id) {
    return 'Produto ativo: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Problema no paywall: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'O modo de pré-visualização do Adapty está ativo. Adicione ADAPTY_PUBLIC_SDK_KEY para trocar esta tela para compras reais da loja.';

  @override
  String get billingLoadingMessage =>
      'O Adapty está conectado. Os produtos da loja estão sendo carregados para este placement.';

  @override
  String get billingErrorMessage =>
      'O Adapty está conectado, mas o placement do paywall não pôde ser carregado. Mantenha esta tela em pré-visualização até que a configuração do painel seja corrigida.';

  @override
  String get billingReadyMessage =>
      'O Adapty está conectado. Preços, fluxo de compra e restauração agora usam os produtos da loja do placement atual.';

  @override
  String get weeklyPlanTitle => 'Semanal';

  @override
  String get weeklyPlanSubtitle =>
      'Acesso flexível para períodos de prova mais intensos';

  @override
  String get yearlyPlanTitle => 'Anual';

  @override
  String get yearlyPlanSubtitle =>
      'Melhor custo-benefício para estudo diário consistente';

  @override
  String get monthlyPlanTitle => 'Mensal';

  @override
  String get monthlyPlanSubtitle =>
      'Opção equilibrada para ciclos de estudo mais curtos';

  @override
  String get previewOnly => 'Apenas visualização';

  @override
  String get bestOffer => 'MELHOR OFERTA';

  @override
  String get popular => 'POPULAR';

  @override
  String get purchasesRestored => 'Compras restauradas com sucesso.';

  @override
  String get noActivePurchasesToRestore =>
      'Nenhuma compra ativa foi encontrada para restaurar.';

  @override
  String get purchaseCancelled => 'A compra foi cancelada.';

  @override
  String get purchasePending => 'A compra está aguardando confirmação.';

  @override
  String get premiumAccessUpdated => 'Acesso Premium atualizado com sucesso.';

  @override
  String purchaseFailed(Object error) {
    return 'Falha na compra: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Falha na restauração: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty não configurado';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty conectado, paywall indisponível';

  @override
  String get syncingStoreProducts => 'Sincronizando produtos da loja';

  @override
  String get adaptyConnected => 'Adapty conectado';

  @override
  String get adaptyConnectedNoProducts =>
      'Adapty conectado, nenhum produto carregado';

  @override
  String get pricingNotOpenedYet => 'Os preços ainda não foram abertos';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Última visita ao checkout: $value';
  }

  @override
  String get noRestoreRequestYet =>
      'Nenhuma solicitação de restauração enviada ainda';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Última solicitação de restauração: $value';
  }

  @override
  String get noPremiumEntitlement => 'Nenhum direito Premium ativo';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium ativo até $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium ativo. Todos os modos de geração estão desbloqueados.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'O plano gratuito inclui $limit gerações de notas por texto/imagem por dia. A geração por áudio, YouTube e PDF requer Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'A geração ilimitada de notas está disponível para esta conta.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label é Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label está disponível no Premium. Faça o upgrade para desbloquear a geração de notas por PDF, YouTube e áudio.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'Limite diário gratuito atingido';

  @override
  String get dailyFreeLimitReachedMessage =>
      'O plano gratuito inclui 2 gerações de notas por texto/imagem por dia. Faça upgrade para continuar sem limites.';

  @override
  String get generationAvailableTitle => 'Geração disponível';

  @override
  String generationAvailableMessage(int count) {
    return 'O plano gratuito tem $count gerações por texto/imagem restantes hoje.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Plano gratuito: restam $remaining de $limit gerações por texto/imagem hoje.';
  }

  @override
  String get createSheetTitle => 'Criar nota/jogo/aprendizado';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Gravar áudio';

  @override
  String get recordAudioSubtitle =>
      'Gere uma nota a partir de qualquer gravação de áudio';

  @override
  String get uploadAudio => 'Enviar áudio';

  @override
  String get uploadAudioSubtitle =>
      'Envie um arquivo de áudio para gerar um tópico';

  @override
  String get captureTextOrImage => 'Capturar texto ou imagem';

  @override
  String get captureTextOrImageSubtitle =>
      'Capture qualquer conteúdo para gerar um tópico';

  @override
  String get youtubeVideo => 'Vídeo do YouTube';

  @override
  String get youtubeSubtitle =>
      'Insira um link de vídeo do YouTube para gerar um tópico';

  @override
  String get pdfBookOrDocument => 'Livro ou documento PDF';

  @override
  String get pdfSubtitle => 'Envie um documento PDF para gerar um tópico';

  @override
  String get customText => 'Texto personalizado';

  @override
  String get customTextSubtitle =>
      'Insira texto personalizado para gerar um tópico';

  @override
  String get topicGenerateLanguage => 'Idioma de geração do tópico';

  @override
  String get autoDetectLanguage => 'Detectar automaticamente';

  @override
  String get generateTopic => 'Gerar tópico';

  @override
  String get generating => 'Gerando...';

  @override
  String get generatingNotes => 'Gerando notas...';

  @override
  String get generatedTopic => 'Tópico gerado';

  @override
  String get keyPoints => 'Pontos-chave';

  @override
  String get sourceMetadata => 'Metadados da fonte';

  @override
  String get sourceReferences => 'Referências da fonte';

  @override
  String get clipboardEmpty => 'A área de transferência está vazia';

  @override
  String get pasteText => 'Colar texto';

  @override
  String get enterYourText => 'Digite seu texto';

  @override
  String get typeOrPasteTextHere => 'Digite ou cole seu texto aqui...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Digite pelo menos $min caracteres ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Toque para enviar PDF';

  @override
  String get supportedPdfFormats =>
      '(Formatos suportados: pdf tamanho máximo de 30 MB)';

  @override
  String get changeFile => 'Alterar arquivo';

  @override
  String get validPdfFileError => 'Selecione um arquivo PDF válido';

  @override
  String get pdfTooLargeError => 'O PDF deve ter 30 MB ou menos';

  @override
  String get pressToUploadAudio => 'Toque para enviar áudio';

  @override
  String get uploading => 'Enviando...';

  @override
  String get supportedAudioFormats =>
      '(Formatos suportados: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Áudio enviado';

  @override
  String get preview => 'Pré-visualização';

  @override
  String durationLabel(Object value) {
    return 'Duração: $value';
  }

  @override
  String get transcriptionTitle => 'Transcrição';

  @override
  String get uploadAudioStatusIdle =>
      'Envie um arquivo de áudio para transcrevê-lo em notas.';

  @override
  String get audioSelectedReady =>
      'Arquivo de áudio selecionado. Pronto para transcrição.';

  @override
  String get widgetTestAudioSelected => 'Áudio de teste do widget selecionado.';

  @override
  String get audioUploadFailed => 'Falha no envio do áudio. Tente novamente.';

  @override
  String get downloadingSpeechModel =>
      'Baixando modelo de fala no dispositivo...';

  @override
  String get transcribingAudioOnDevice =>
      'Transcrevendo o áudio neste dispositivo...';

  @override
  String get transcriptionReady => 'Transcrição pronta.';

  @override
  String get transcribingAudio => 'Transcrevendo áudio...';

  @override
  String get generateFromYoutube => 'Gerar a partir do YouTube';

  @override
  String get youtubeDescription =>
      'Cole o URL de uma aula, tutorial ou vídeo curto e gere um resumo pronto para nota.';

  @override
  String get enterYoutubeUrl => 'Insira o URL do YouTube';

  @override
  String get pasteLink => 'Colar link';

  @override
  String get openYoutubeApp => 'Abrir app do YouTube';

  @override
  String get validYoutubeUrlError => 'Insira um URL válido do YouTube';

  @override
  String get transcriptUnavailableForVideo =>
      'Transcrição indisponível para este vídeo.';

  @override
  String get videoAnalysisFailed =>
      'Falha na análise do vídeo. Tente novamente.';

  @override
  String get analyzingVideo => 'Analisando vídeo...';

  @override
  String get relativeJustNow => 'agora mesmo';

  @override
  String relativeMinutesAgo(int count) {
    return '$count min atrás';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count h atrás';
  }

  @override
  String get relativeOneDayAgo => '1 dia atrás';

  @override
  String relativeDaysAgo(int count) {
    return '$count dias atrás';
  }

  @override
  String lastUpdated(Object date) {
    return 'Última atualização: $date';
  }

  @override
  String get daysShortUnit => 'd';

  @override
  String get minutesShortUnit => 'min';

  @override
  String get notesUnit => 'notas';

  @override
  String get quizzesUnit => 'questionários';

  @override
  String get cardsUnit => 'cartões';

  @override
  String dayCountLabel(int count) {
    return '$count dias';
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
  String get notNow => 'Agora não';

  @override
  String get viewPremium => 'Ver Premium';

  @override
  String get recordTapMicToStart =>
      'Toque no microfone para iniciar a gravação';

  @override
  String get speechRecognitionUnavailableDevice =>
      'O reconhecimento de voz não está disponível neste dispositivo.';

  @override
  String get microphoneAccessInitFailed =>
      'Não foi possível inicializar o acesso ao microfone.';

  @override
  String get speechRecognitionUnavailable =>
      'O reconhecimento de voz não está disponível.';

  @override
  String get listening => 'Ouvindo...';

  @override
  String get transcriptReadyToGenerate => 'Transcrição pronta para gerar.';

  @override
  String get couldNotStartSpeechRecognition =>
      'Não foi possível iniciar o reconhecimento de voz.';

  @override
  String get recording => 'Gravando...';

  @override
  String get recordingStoppedNoSpeech =>
      'Gravação interrompida. Nenhuma fala detectada ainda.';

  @override
  String get recordSpeechFirst =>
      'Grave primeiro um pouco de fala para que possamos transcrevê-la.';

  @override
  String get noteGenerationFailed =>
      'Falha na geração da nota. Tente novamente.';

  @override
  String get liveTranscriptPlaceholder =>
      'A transcrição ao vivo aparecerá aqui enquanto você fala.';

  @override
  String get generateNote => 'Gerar nota';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Imagem fallback de teste do widget capturada.';

  @override
  String get widgetTestImageCaptured => 'Imagem de teste do widget capturada';

  @override
  String get imageCapturedNoOcr =>
      'Imagem capturada. O OCR ainda não conseguiu detectar texto.';

  @override
  String get imageCapturedExtracted =>
      'Imagem capturada e texto extraído com sucesso.';

  @override
  String get noTextDetectedManualEntry =>
      'Nenhum texto detectado. Você pode digitar ou colar o texto manualmente.';

  @override
  String get textExtractedFromImage => 'Texto extraído da imagem.';

  @override
  String get imageCaptureFailed =>
      'Falha na captura da imagem ou no OCR. Tente novamente.';

  @override
  String get sampleTextPasted => 'Texto de exemplo colado';

  @override
  String get captureOrEnterTextFirst =>
      'Capture uma imagem ou digite texto primeiro';

  @override
  String get scanning => 'Escaneando...';

  @override
  String get captureImage => 'Capturar imagem';

  @override
  String get capturedImage => 'Imagem capturada';

  @override
  String get pasteOrTypeTextHere => 'Cole ou digite texto aqui...';

  @override
  String get pdfSelected => 'PDF selecionado';

  @override
  String get choosePdfFirst => 'Escolha um PDF primeiro';

  @override
  String get choosePdf => 'Escolher PDF';

  @override
  String get noPdfSelected => 'Nenhum PDF selecionado';

  @override
  String estimatedPages(int count) {
    return 'Páginas estimadas: $count';
  }

  @override
  String get masteryLockedIn => 'Consolidado';

  @override
  String get masteryOnTrack => 'No caminho certo';

  @override
  String get masteryInProgress => 'Em progresso';

  @override
  String get masteryNeedsFocus => 'Precisa de foco';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartões atrasados estão',
      one: 'cartão atrasado está',
    );
    return '$count $_temp0 prejudicando a retenção.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'O ritmo subiu $points pts na última semana.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'O domínio caiu $points pts nesta semana.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartões vencem',
      one: 'cartão vence',
    );
    return '$count $_temp0 hoje. Mantenha a sequência.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Média de questionários $quiz% e recordação $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Média de questionários $score% nas tentativas recentes.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Taxa de recordação de $recall% com $mastery% de domínio.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Novo tópico. Construa o primeiro ciclo de revisão.';

  @override
  String get insightStartHere => 'Comece aqui';

  @override
  String get insightCreateFirstNote => 'Crie sua primeira nota';

  @override
  String get insightUnlockAfterFirstSession =>
      'Os insights são liberados após a primeira sessão de estudo.';

  @override
  String get insightBestDay => 'Melhor dia';

  @override
  String get insightPeakTime => 'Melhor horário';

  @override
  String get insightStrongestTopic => 'Tópico mais forte';

  @override
  String get insightFocusNext => 'Próximo foco';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'Média de $minutes min quando você estuda em $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'Você aparece com mais consistência em $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '$minutes min registrados na sua faixa mais forte.';
  }

  @override
  String get insightPeakTimeActions =>
      'A maior parte das suas ações de estudo acontece nessa faixa.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% de domínio sem cartões atrasados.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartões atrasados',
      one: 'cartão atrasado',
    );
    return '$mastery% de domínio, mas ainda restam $count $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Mantenha a consistência';

  @override
  String get insightNoUrgentReviewPressure =>
      'Não há pressão urgente de revisão neste momento.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartões atrasados estão',
      one: 'cartão atrasado está',
    );
    return '$count $_temp0 bloqueando a retenção.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartões vencem',
      one: 'cartão vence',
    );
    return '$count $_temp0 e o domínio está em $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Manhã';

  @override
  String get timeWindowAfternoon => 'Tarde';

  @override
  String get timeWindowEvening => 'Noite';

  @override
  String get timeWindowLateNight => 'Madrugada';

  @override
  String get badgeUnlocked => 'Desbloqueado';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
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
  String get badgeTitleStreak3 => 'Chama de 3 dias';

  @override
  String get badgeRuleStreak3 => 'Alcance uma sequência de 3 dias';

  @override
  String get badgeTitleStreak7 => 'Chama de 7 dias';

  @override
  String get badgeRuleStreak7 => 'Alcance uma sequência de 7 dias';

  @override
  String get badgeTitleStreak14 => 'Chama de 14 dias';

  @override
  String get badgeRuleStreak14 => 'Alcance uma sequência de 14 dias';

  @override
  String get badgeTitleStreak30 => 'Chama de 30 dias';

  @override
  String get badgeRuleStreak30 => 'Alcance uma sequência de 30 dias';

  @override
  String get badgeTitleStreak60 => 'Chama de 60 dias';

  @override
  String get badgeRuleStreak60 => 'Alcance uma sequência de 60 dias';

  @override
  String get badgeTitleStreak100 => 'Chama de 100 dias';

  @override
  String get badgeRuleStreak100 => 'Alcance uma sequência de 100 dias';

  @override
  String get badgeTitleWeekly1 => 'Vencedor semanal';

  @override
  String get badgeRuleWeekly1 => 'Atinja sua meta semanal uma vez';

  @override
  String get badgeTitleWeekly4 => 'Impulso mensal';

  @override
  String get badgeRuleWeekly4 => 'Atinja sua meta semanal por 4 semanas';

  @override
  String get badgeTitleDaily7 => 'Diário 7';

  @override
  String get badgeRuleDaily7 => 'Atinja a meta diária 7 vezes';

  @override
  String get badgeTitleDaily30 => 'Diário 30';

  @override
  String get badgeRuleDaily30 => 'Atinja a meta diária 30 vezes';

  @override
  String get storeProductManagedByAdapty =>
      'Produto da loja gerenciado pelo placement do Adapty';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'O Adapty não está configurado. Passe ADAPTY_PUBLIC_SDK_KEY para habilitar compras.';

  @override
  String get offerUnavailableMessage =>
      'Esta oferta não está disponível no Adapty para o app atual.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'O Adapty não está configurado. Passe ADAPTY_PUBLIC_SDK_KEY para habilitar a restauração.';

  @override
  String get oneTimePurchase => 'Compra única';

  @override
  String renewsEvery(Object period) {
    return 'Renova a cada $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Teste grátis: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Teste grátis disponível';

  @override
  String introOfferFrom(Object price) {
    return 'Oferta inicial a partir de $price';
  }

  @override
  String get introOfferAvailable => 'Oferta inicial disponível';

  @override
  String get specialOfferAvailable => 'Oferta especial disponível';

  @override
  String get periodDay => 'dia';

  @override
  String get periodWeek => 'semana';

  @override
  String get periodMonth => 'mês';

  @override
  String get periodYear => 'ano';

  @override
  String get periodOther => 'período';

  @override
  String get currentPlan => 'Plano atual';

  @override
  String get billingStatus => 'Status de cobrança';

  @override
  String get selectedOffer => 'Oferta selecionada';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'Sincronização da loja';

  @override
  String get product => 'Produto';

  @override
  String get profileId => 'ID do perfil';

  @override
  String get customerId => 'ID do cliente';

  @override
  String get currentProductValue => 'Valor atual do produto';

  @override
  String get accountBenefitGeneration =>
      'Gere notas a partir de texto, PDF, imagem, áudio e fontes do YouTube';

  @override
  String get accountBenefitReview =>
      'Revise com flashcards, questionários e uma fila de repetição espaçada';

  @override
  String get accountBenefitProgress =>
      'Acompanhe atividade de estudo, sequências e progresso por tópico';

  @override
  String get accountBenefitOrganize =>
      'Organize notas em pastas e edite-as depois';

  @override
  String get openPremiumPlans => 'Abrir planos Premium';

  @override
  String get restorePurchasesCta => 'Restaurar compras';

  @override
  String get faqCreateNoteQuestion => 'Como crio uma nova nota?';

  @override
  String get faqCreateNoteAnswer =>
      'Use o botão + na barra inferior e escolha Criar notas.';

  @override
  String get faqRestoreQuestion => 'Como posso restaurar compras?';

  @override
  String get faqRestoreAnswer =>
      'Abra Status da conta e toque em Restaurar compras para sincronizar seu plano.';

  @override
  String get faqChangeLanguageQuestion => 'Posso mudar o idioma do app?';

  @override
  String get faqChangeLanguageAnswer =>
      'Sim. Vá em Perfil > Configurações > Alterar idioma e salve.';

  @override
  String get faqContactSupportQuestion =>
      'Como entro em contato com o suporte?';

  @override
  String get faqContactSupportAnswer =>
      'Use o cartão Contatar suporte abaixo para nos enviar um e-mail.';

  @override
  String get contactSupport => 'Contatar suporte';

  @override
  String get sendEmail => 'Enviar e-mail';

  @override
  String get reportBug => 'Reportar um bug';

  @override
  String get bugDescriptionHint => 'Descreva o que aconteceu...';

  @override
  String get bugReportDraftOpened => 'Rascunho de relatório de bug aberto';

  @override
  String get submit => 'Enviar';

  @override
  String get shareAppDescription =>
      'Aprenda mais rápido com notas, questionários e ferramentas de aprendizado com IA.';

  @override
  String get linkCopied => 'Link copiado';

  @override
  String get copyLink => 'Copiar link';

  @override
  String get share => 'Compartilhar';

  @override
  String get rateExperienceQuestion => 'Como foi sua experiência?';

  @override
  String get rateExperienceHelper =>
      'Sua avaliação nos ajuda a melhorar e alcançar mais estudantes.';

  @override
  String get tapToRate => 'Toque para avaliar';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 selecionado';
  }

  @override
  String get rateOnStore => 'Avaliar na loja';

  @override
  String get sendFeedback => 'Enviar feedback';

  @override
  String feedbackSubject(Object rating) {
    return 'Feedback do Feynman AI ($rating)';
  }

  @override
  String get feedbackBody =>
      'Gostaria de compartilhar um feedback sobre o Feynman AI.';

  @override
  String get cannotBeUndone => 'Isto não pode ser desfeito';

  @override
  String get deleteAccountWarning =>
      'Suas notas, seu progresso e os dados da conta serão removidos permanentemente.';

  @override
  String get delete => 'Excluir';

  @override
  String get deletionRequestDraftOpened =>
      'Rascunho do e-mail de exclusão aberto';

  @override
  String get dangerZone => 'Zona de perigo';

  @override
  String get deletingRemovesTitle =>
      'Excluir sua conta removerá permanentemente:';

  @override
  String get dangerItemNotes => 'Todas as notas e o conteúdo criado';

  @override
  String get dangerItemProgress => 'Histórico e progresso de aprendizado';

  @override
  String get dangerItemSubscription => 'Assinatura e preferências do perfil';

  @override
  String get typeDeleteToContinue => 'Digite DELETE para continuar';

  @override
  String get appVersion => 'Versão do app';

  @override
  String get buildNumber => 'Número da build';

  @override
  String get releaseChannel => 'Canal de lançamento';

  @override
  String get stable => 'Estável';

  @override
  String get changelogPreview => 'Prévia das mudanças';

  @override
  String get changelogLineOne => 'Nova experiência de configurações do perfil';

  @override
  String get changelogLineTwo => 'Transições do paywall melhoradas';

  @override
  String get changelogLineThree =>
      'Correções de desempenho e refinamento visual';

  @override
  String get noUpdatesAvailable => 'Nenhuma atualização disponível';

  @override
  String get checkForUpdates => 'Verificar atualizações';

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
      'Deslize para a esquerda ou para a direita para mudar. Use mostrar para conferir a resposta.';

  @override
  String get studyPrevious => 'Anterior';

  @override
  String get studyNext => 'Pr?xima';

  @override
  String get studyShowAnswer => 'Mostrar resposta';

  @override
  String get studyHideAnswer => 'Ocultar resposta';

  @override
  String get studyPromptLabel => 'Pergunta';

  @override
  String get studyAnswerLabel => 'Resposta';

  @override
  String get studyHintLabel => 'Dica';

  @override
  String get studySourceSnippetLabel => 'Trecho da fonte';

  @override
  String get studyThinkFirst => 'Pense primeiro';

  @override
  String get studyRecallComplete => 'Recorda??o conclu?da';

  @override
  String get flashcardsLoadErrorTitle =>
      'N?o foi poss?vel carregar os flashcards';

  @override
  String get flashcardsEmptyTitle => 'Ainda n?o h? flashcards';

  @override
  String get flashcardsEmptyMessage =>
      'Crie ou enrique?a uma nota primeiro e depois volte para revis?-la como flashcards.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Cart?o $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# perguntas',
      one: '# pergunta',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count corretas';
  }

  @override
  String get quizLoadErrorTitle => 'N?o foi poss?vel carregar o quiz';

  @override
  String get quizEmptyTitle => 'Ainda n?o h? perguntas de quiz';

  @override
  String get quizEmptyMessage =>
      'Crie ou enrique?a uma nota primeiro e depois volte para revis?-la como quiz.';

  @override
  String get studyCurrentStatus => 'Atual';

  @override
  String get studyCompletedStatus => 'Conclu?do';

  @override
  String get studyUpNextStatus => 'A seguir';

  @override
  String get studyCorrectStatus => 'Correta';

  @override
  String get studyReviewStatus => 'Revisar';

  @override
  String get studyContinue => 'Continuar';

  @override
  String get studyFinish => 'Finalizar';

  @override
  String studyQuestionNumber(int number) {
    return 'Pergunta $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return 'Pergunta $current de $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total perguntas prontas, $correct corretas at? agora.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$percentage% de acerto em $title';
  }

  @override
  String get quizCompletionFootnote =>
      'Esta pontua??o se baseia em perguntas de quiz geradas localmente a partir da sua nota salva.';
}
