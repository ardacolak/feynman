// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get back => 'Назад';

  @override
  String get cancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get restore => 'Восстановить';

  @override
  String get undo => 'Отменить';

  @override
  String get save => 'Сохранить';

  @override
  String get start => 'Начать';

  @override
  String get pause => 'Пауза';

  @override
  String get review => 'Повторить';

  @override
  String get today => 'Сегодня';

  @override
  String get overdue => 'Просрочено';

  @override
  String get free => 'Бесплатно';

  @override
  String get premium => 'Премиум';

  @override
  String get connected => 'Подключено';

  @override
  String get englishOnlyNotice =>
      'Этот юридический текст пока доступен только на английском языке.';

  @override
  String get openInBrowser => 'Открыть в браузере';

  @override
  String hiName(Object name) {
    return 'Привет, $name!';
  }

  @override
  String get guestUser => 'Гостевой пользователь';

  @override
  String get backToSchool => 'Снова в школу';

  @override
  String get sale50Off => 'Скидка 50%';

  @override
  String get getNow => 'Получить';

  @override
  String get startLearning => 'Начать\nучиться';

  @override
  String get createNotes => 'Создать заметки';

  @override
  String get createNotesDescription =>
      'Создавайте заметки, тесты, флеш-карточки и другое, чтобы учиться быстрее.';

  @override
  String get createQuiz => 'Создать тест';

  @override
  String get createQuizStarted => 'Создание теста начато';

  @override
  String get backToHome => 'Назад на главный экран';

  @override
  String get myLibrary => 'Моя библиотека';

  @override
  String get allNotes => 'Все заметки';

  @override
  String get settings => 'Настройки';

  @override
  String get changeLanguage => 'Сменить язык';

  @override
  String get changeLanguageHelper => 'Изменить язык, используемый в приложении';

  @override
  String get homeTab => 'Главная';

  @override
  String get libraryTab => 'Библиотека';

  @override
  String get progressTab => 'Прогресс';

  @override
  String get profileTab => 'Профиль';

  @override
  String get welcomeTo => 'Добро пожаловать в';

  @override
  String get appTaglineTitle => '\"Метод Фейнмана\"';

  @override
  String get appTaglineSubtitle => '\"Объясняй всё так, будто мне 5\"';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get skipForNow => 'Пропустить';

  @override
  String get accountSecure => 'Ваш аккаунт защищён';

  @override
  String get byContinuingAgree => 'Продолжая, вы соглашаетесь с нашей';

  @override
  String get andWord => 'и';

  @override
  String get googleSignInCancelled => 'Вход через Google был отменён.';

  @override
  String googleSignInFailed(Object error) {
    return 'Не удалось войти через Google: $error';
  }

  @override
  String get googleSignOutFailed => 'Не удалось выйти. Повторите попытку.';

  @override
  String get connecting => 'Подключение...';

  @override
  String get syncYourProfileHint =>
      'Войдите через Google, чтобы синхронизировать профиль';

  @override
  String get logoutQuestion => 'Выйти?';

  @override
  String get logoutPrompt => 'Вам нужно будет войти снова.';

  @override
  String get logout => 'Выйти';

  @override
  String get joinDateUnavailable => 'Дата регистрации недоступна';

  @override
  String joinedOn(Object date) {
    return 'Регистрация: $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase ещё не настроен. Добавьте google-services.json в android/app.';

  @override
  String get accountStatus => 'Статус аккаунта';

  @override
  String get version => 'Версия';

  @override
  String get goalsAndStreak => 'Цели и серия';

  @override
  String get rateFeynmanAi => 'Оцените Feynman AI на 5 звёзд';

  @override
  String get shareFeynmanAi => 'Поделиться Feynman AI';

  @override
  String get getHelp => 'Получить помощь';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get termsOfService => 'Условия использования';

  @override
  String get superDangerZone => 'Суперопасная зона';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get searchNotesHint => 'Искать заметки, конспекты или источники...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" удалена';
  }

  @override
  String get noMatchesFound => 'Ничего не найдено';

  @override
  String get noNotesYet => 'Пока нет заметок';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Попробуйте другое ключевое слово для \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Создавайте заметки через кнопку +, чтобы увидеть их здесь.';

  @override
  String get note => 'Заметка';

  @override
  String get backToLibrary => 'Назад в библиотеку';

  @override
  String get notePreviewPlaceholder =>
      'Это область предварительного просмотра вашей заметки. Далее вы можете связать этот экран с вашей моделью сгенерированного контента.';

  @override
  String get progressTitle => 'Прогресс';

  @override
  String get last7Days => 'Последние 7 дней';

  @override
  String get streakLabel => 'Серия';

  @override
  String get studyTimeLabel => 'Время обучения';

  @override
  String get notesCreatedLabel => 'Создано заметок';

  @override
  String get avgQuizScoreLabel => 'Средний балл тестов';

  @override
  String get metricTime => 'Время';

  @override
  String get metricNotes => 'Заметки';

  @override
  String get metricQuizzes => 'Тесты';

  @override
  String get metricFlashcards => 'Карточки';

  @override
  String get metricStudyTimeLegend => 'Время обучения';

  @override
  String get metricNotesLegend => 'Создано заметок';

  @override
  String get metricQuizzesLegend => 'Пройдено тестов';

  @override
  String get metricFlashcardsLegend => 'Повторено карточек';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Всего: $total $unit';
  }

  @override
  String get weeklyActivity => 'Еженедельная активность';

  @override
  String get less => 'Меньше';

  @override
  String get more => 'Больше';

  @override
  String get topics => 'Темы';

  @override
  String get topicsEmpty =>
      'Основные темы появятся после того, как вы создадите заметки и выполните несколько повторений.';

  @override
  String get todaysReview => 'Сегодняшнее повторение';

  @override
  String get allCaughtUpToday => 'На сегодня всё выполнено. Отличная работа!';

  @override
  String get insights => 'Аналитика';

  @override
  String get insightsEmpty =>
      'Аналитика обновится после того, как вы создадите заметки, пройдёте тесты и повторите карточки.';

  @override
  String get dayStreak => 'дней подряд';

  @override
  String get openStreakDetails => 'Открыть детали серии';

  @override
  String get quickAddMinutes => 'Быстро добавить минуты';

  @override
  String get todaySection => 'Сегодня';

  @override
  String get weeklyGoal => 'Недельная цель';

  @override
  String get activeDays => 'Активные дни';

  @override
  String get weeklyTarget => 'Недельный план';

  @override
  String get weeklyGoalCompletedMessage =>
      'Недельная цель выполнена. Продолжайте накапливать активные дни.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# дня на этой неделе, чтобы достичь цели.',
      many: '# дней на этой неделе, чтобы достичь цели.',
      few: '# дня на этой неделе, чтобы достичь цели.',
      one: '# день на этой неделе, чтобы достичь цели.',
    );
    return 'Учитесь ещё $_temp0';
  }

  @override
  String get goalSettings => 'Настройки целей';

  @override
  String get dailyGoal => 'Ежедневная цель';

  @override
  String get weeklyGoalSetting => 'Недельная цель';

  @override
  String get saveGoals => 'Сохранить цели';

  @override
  String get badges => 'Значки';

  @override
  String get reminder => 'Напоминание';

  @override
  String reminderTime(Object time) {
    return 'Время напоминания: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Выполните цель на сегодня, чтобы сохранить серию.';

  @override
  String get startStudySession => 'Начать учебную сессию';

  @override
  String get addMinutes => 'Добавить минуты';

  @override
  String get bestStreak => 'Лучшая серия';

  @override
  String get focusSession => 'Сессия концентрации';

  @override
  String get stopAndSave => 'Остановить и сохранить';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# часа',
      many: '# часов',
      few: '# часа',
      one: '# час',
    );
    return 'Вы продлили свою серию, и в дне оставалось $_temp0. Отличная работа!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# часа',
      many: '# часов',
      few: '# часа',
      one: '# час',
    );
    return 'Сегодня осталось $_temp0.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Позанимайтесь ещё $count мин сегодня, чтобы сохранить серию.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return 'Ещё $count мин, чтобы продолжить.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# дня',
      many: '# дней',
      few: '# дня',
      one: '# день',
    );
    return 'Начните сегодня, чтобы защитить свою серию длиной $_temp0.';
  }

  @override
  String get streakStartNewMessage =>
      'Выполните цель на сегодня, чтобы начать новую серию.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal мин сегодня';
  }

  @override
  String get restoringPurchases => 'Восстановление покупок';

  @override
  String get processingPurchase => 'Обработка покупки';

  @override
  String get loadingOffers => 'Загрузка предложений';

  @override
  String get premiumActiveLabel => 'Премиум активен';

  @override
  String get previewPremium => 'Предпросмотр Premium';

  @override
  String get startPremium => 'Подключить Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'Выбранное предложение: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Интеграция биллинга: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Статус подписки';

  @override
  String activeProductLabel(Object id) {
    return 'Активный продукт: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Проблема paywall: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Режим предварительного просмотра Adapty активен. Добавьте ADAPTY_PUBLIC_SDK_KEY, чтобы переключить этот экран на реальные покупки в магазине.';

  @override
  String get billingLoadingMessage =>
      'Adapty подключён. Продукты магазина загружаются для этого placement.';

  @override
  String get billingErrorMessage =>
      'Adapty подключён, но загрузить placement paywall не удалось. Оставьте этот экран в режиме предварительного просмотра, пока конфигурация в панели управления не будет исправлена.';

  @override
  String get billingReadyMessage =>
      'Adapty подключён. Цены, поток покупки и восстановление теперь используют продукты магазина из текущего placement.';

  @override
  String get weeklyPlanTitle => 'Недельный';

  @override
  String get weeklyPlanSubtitle =>
      'Гибкий доступ для активных периодов экзаменов';

  @override
  String get yearlyPlanTitle => 'Годовой';

  @override
  String get yearlyPlanSubtitle =>
      'Лучшая выгода для стабильной ежедневной учёбы';

  @override
  String get monthlyPlanTitle => 'Месячный';

  @override
  String get monthlyPlanSubtitle =>
      'Сбалансированный вариант для более коротких учебных циклов';

  @override
  String get previewOnly => 'Только предпросмотр';

  @override
  String get bestOffer => 'ЛУЧШЕЕ ПРЕДЛОЖЕНИЕ';

  @override
  String get popular => 'ПОПУЛЯРНО';

  @override
  String get purchasesRestored => 'Покупки успешно восстановлены.';

  @override
  String get noActivePurchasesToRestore =>
      'Для восстановления не найдено активных покупок.';

  @override
  String get purchaseCancelled => 'Покупка была отменена.';

  @override
  String get purchasePending => 'Покупка ожидает подтверждения.';

  @override
  String get premiumAccessUpdated => 'Доступ Premium успешно обновлён.';

  @override
  String purchaseFailed(Object error) {
    return 'Не удалось совершить покупку: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Не удалось восстановить: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty не настроен';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty подключён, paywall недоступен';

  @override
  String get syncingStoreProducts => 'Синхронизация продуктов магазина';

  @override
  String get adaptyConnected => 'Adapty подключён';

  @override
  String get adaptyConnectedNoProducts =>
      'Adapty подключён, продукты не загружены';

  @override
  String get pricingNotOpenedYet => 'Цены ещё не открывались';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Последний визит в checkout: $value';
  }

  @override
  String get noRestoreRequestYet =>
      'Запрос на восстановление ещё не отправлялся';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Последний запрос на восстановление: $value';
  }

  @override
  String get noPremiumEntitlement => 'Нет активного права на Premium';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium активен до $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium активен. Все режимы генерации разблокированы.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'Бесплатный план включает $limit генераций заметок из текста/изображения в день. Генерация из аудио, YouTube и PDF доступна только в Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'Для этого аккаунта доступна неограниченная генерация заметок.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label - Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label доступно в Premium. Обновитесь, чтобы разблокировать генерацию заметок из PDF, YouTube и аудио.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'Дневной бесплатный лимит достигнут';

  @override
  String get dailyFreeLimitReachedMessage =>
      'Бесплатный план включает 2 генерации заметок из текста/изображения в день. Обновитесь, чтобы продолжить без ограничений.';

  @override
  String get generationAvailableTitle => 'Генерация доступна';

  @override
  String generationAvailableMessage(int count) {
    return 'Сегодня в бесплатном плане осталось $count генераций из текста/изображения.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Бесплатный план: сегодня осталось $remaining из $limit генераций из текста/изображения.';
  }

  @override
  String get createSheetTitle => 'Создать заметку/игру/обучение';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Записать аудио';

  @override
  String get recordAudioSubtitle => 'Сгенерируйте заметку из любой аудиозаписи';

  @override
  String get uploadAudio => 'Загрузить аудио';

  @override
  String get uploadAudioSubtitle =>
      'Загрузите аудиофайл, чтобы сгенерировать тему';

  @override
  String get captureTextOrImage => 'Захватить текст или изображение';

  @override
  String get captureTextOrImageSubtitle =>
      'Захватите любой контент, чтобы сгенерировать тему';

  @override
  String get youtubeVideo => 'Видео YouTube';

  @override
  String get youtubeSubtitle =>
      'Введите ссылку на видео YouTube, чтобы сгенерировать тему';

  @override
  String get pdfBookOrDocument => 'PDF-книга или документ';

  @override
  String get pdfSubtitle => 'Загрузите PDF-документ, чтобы сгенерировать тему';

  @override
  String get customText => 'Пользовательский текст';

  @override
  String get customTextSubtitle =>
      'Введите свой текст, чтобы сгенерировать тему';

  @override
  String get topicGenerateLanguage => 'Язык генерации темы';

  @override
  String get autoDetectLanguage => 'Автоопределение';

  @override
  String get generateTopic => 'Сгенерировать тему';

  @override
  String get generating => 'Генерация...';

  @override
  String get generatingNotes => 'Генерация заметок...';

  @override
  String get generatedTopic => 'Сгенерированная тема';

  @override
  String get keyPoints => 'Ключевые моменты';

  @override
  String get sourceMetadata => 'Метаданные источника';

  @override
  String get sourceReferences => 'Ссылки на источник';

  @override
  String get clipboardEmpty => 'Буфер обмена пуст';

  @override
  String get pasteText => 'Вставить текст';

  @override
  String get enterYourText => 'Введите текст';

  @override
  String get typeOrPasteTextHere => 'Введите или вставьте текст здесь...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Введите не менее $min символов ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Нажмите, чтобы загрузить PDF';

  @override
  String get supportedPdfFormats =>
      '(Поддерживаемые форматы: pdf, максимальный размер 30 МБ)';

  @override
  String get changeFile => 'Изменить файл';

  @override
  String get validPdfFileError => 'Выберите корректный PDF-файл';

  @override
  String get pdfTooLargeError => 'PDF должен быть не больше 30 МБ';

  @override
  String get pressToUploadAudio => 'Нажмите, чтобы загрузить аудио';

  @override
  String get uploading => 'Загрузка...';

  @override
  String get supportedAudioFormats =>
      '(Поддерживаемые форматы: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Аудио загружено';

  @override
  String get preview => 'Предпросмотр';

  @override
  String durationLabel(Object value) {
    return 'Длительность: $value';
  }

  @override
  String get transcriptionTitle => 'Транскрипция';

  @override
  String get uploadAudioStatusIdle =>
      'Загрузите аудиофайл, чтобы преобразовать его в заметки.';

  @override
  String get audioSelectedReady => 'Аудиофайл выбран. Готов к транскрипции.';

  @override
  String get widgetTestAudioSelected => 'Выбран тестовый аудиофайл виджета.';

  @override
  String get audioUploadFailed =>
      'Не удалось загрузить аудио. Повторите попытку.';

  @override
  String get downloadingSpeechModel =>
      'Загрузка модели распознавания речи на устройство...';

  @override
  String get transcribingAudioOnDevice =>
      'Транскрипция аудио на этом устройстве...';

  @override
  String get transcriptionReady => 'Транскрипция готова.';

  @override
  String get transcribingAudio => 'Выполняется транскрипция аудио...';

  @override
  String get generateFromYoutube => 'Сгенерировать из YouTube';

  @override
  String get youtubeDescription =>
      'Вставьте URL лекции, обучающего ролика или короткого видео и получите краткое содержание, готовое для заметки.';

  @override
  String get enterYoutubeUrl => 'Введите URL YouTube';

  @override
  String get pasteLink => 'Вставить ссылку';

  @override
  String get openYoutubeApp => 'Открыть приложение YouTube';

  @override
  String get validYoutubeUrlError => 'Введите корректный URL YouTube';

  @override
  String get transcriptUnavailableForVideo =>
      'Транскрипция для этого видео недоступна.';

  @override
  String get videoAnalysisFailed =>
      'Не удалось проанализировать видео. Повторите попытку.';

  @override
  String get analyzingVideo => 'Анализ видео...';

  @override
  String get relativeJustNow => 'только что';

  @override
  String relativeMinutesAgo(int count) {
    return '$count мин назад';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count ч назад';
  }

  @override
  String get relativeOneDayAgo => '1 день назад';

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# дня назад',
      many: '# дней назад',
      few: '# дня назад',
      one: '# день назад',
    );
    return '$_temp0';
  }

  @override
  String lastUpdated(Object date) {
    return 'Последнее обновление: $date';
  }

  @override
  String get daysShortUnit => 'д';

  @override
  String get minutesShortUnit => 'мин';

  @override
  String get notesUnit => 'зам.';

  @override
  String get quizzesUnit => 'тест.';

  @override
  String get cardsUnit => 'карт.';

  @override
  String dayCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# дня',
      many: '# дней',
      few: '# дня',
      one: '# день',
    );
    return '$_temp0';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count мин';
  }

  @override
  String characterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# символа',
      many: '# символов',
      few: '# символа',
      one: '# символ',
    );
    return '$_temp0';
  }

  @override
  String get notNow => 'Не сейчас';

  @override
  String get viewPremium => 'Посмотреть Premium';

  @override
  String get recordTapMicToStart => 'Нажмите на микрофон, чтобы начать запись';

  @override
  String get speechRecognitionUnavailableDevice =>
      'Распознавание речи недоступно на этом устройстве.';

  @override
  String get microphoneAccessInitFailed =>
      'Не удалось инициализировать доступ к микрофону.';

  @override
  String get speechRecognitionUnavailable => 'Распознавание речи недоступно.';

  @override
  String get listening => 'Слушаем...';

  @override
  String get transcriptReadyToGenerate => 'Транскрипция готова к генерации.';

  @override
  String get couldNotStartSpeechRecognition =>
      'Не удалось запустить распознавание речи.';

  @override
  String get recording => 'Идёт запись...';

  @override
  String get recordingStoppedNoSpeech =>
      'Запись остановлена. Речь пока не обнаружена.';

  @override
  String get recordSpeechFirst =>
      'Сначала запишите немного речи, чтобы мы могли её расшифровать.';

  @override
  String get noteGenerationFailed =>
      'Не удалось сгенерировать заметку. Повторите попытку.';

  @override
  String get liveTranscriptPlaceholder =>
      'Здесь появится живая транскрипция, пока вы говорите.';

  @override
  String get generateNote => 'Сгенерировать заметку';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Сделан снимок fallback-изображения для теста виджета.';

  @override
  String get widgetTestImageCaptured =>
      'Сделан снимок изображения для теста виджета';

  @override
  String get imageCapturedNoOcr =>
      'Изображение получено. OCR пока не смог распознать текст.';

  @override
  String get imageCapturedExtracted =>
      'Изображение получено, текст успешно извлечён.';

  @override
  String get noTextDetectedManualEntry =>
      'Текст не распознан. Вы можете ввести или вставить текст вручную.';

  @override
  String get textExtractedFromImage => 'Текст извлечён из изображения.';

  @override
  String get imageCaptureFailed =>
      'Не удалось захватить изображение или выполнить OCR. Повторите попытку.';

  @override
  String get sampleTextPasted => 'Пример текста вставлен';

  @override
  String get captureOrEnterTextFirst =>
      'Сначала захватите изображение или введите текст';

  @override
  String get scanning => 'Сканирование...';

  @override
  String get captureImage => 'Сделать снимок';

  @override
  String get capturedImage => 'Полученное изображение';

  @override
  String get pasteOrTypeTextHere => 'Вставьте или введите текст здесь...';

  @override
  String get pdfSelected => 'PDF выбран';

  @override
  String get choosePdfFirst => 'Сначала выберите PDF';

  @override
  String get choosePdf => 'Выбрать PDF';

  @override
  String get noPdfSelected => 'PDF не выбран';

  @override
  String estimatedPages(int count) {
    return 'Предполагаемое число страниц: $count';
  }

  @override
  String get masteryLockedIn => 'Закреплено';

  @override
  String get masteryOnTrack => 'По плану';

  @override
  String get masteryInProgress => 'В процессе';

  @override
  String get masteryNeedsFocus => 'Нужен фокус';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просроченные карточки замедляют',
      many: 'просроченных карточек замедляют',
      few: 'просроченные карточки замедляют',
      one: 'просроченная карточка замедляет',
    );
    return '$count $_temp0 запоминание.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'Прогресс вырос на $points пт за последнюю неделю.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'Уровень освоения снизился на $points пт на этой неделе.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'карточки ждут повторения',
      many: 'карточек ждут повторения',
      few: 'карточки ждут повторения',
      one: 'карточка ждёт повторения',
    );
    return '$count $_temp0 сегодня. Сохраняйте серию.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Средний результат тестов $quiz% и вспоминание $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Средний результат тестов $score% по последним попыткам.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Процент вспоминания $recall% при освоении $mastery%.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Новая тема. Сформируйте первый цикл повторения.';

  @override
  String get insightStartHere => 'Начните здесь';

  @override
  String get insightCreateFirstNote => 'Создайте первую заметку';

  @override
  String get insightUnlockAfterFirstSession =>
      'Аналитика откроется после первой учебной сессии.';

  @override
  String get insightBestDay => 'Лучший день';

  @override
  String get insightPeakTime => 'Лучшее время';

  @override
  String get insightStrongestTopic => 'Сильнейшая тема';

  @override
  String get insightFocusNext => 'Следующий фокус';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'В среднем $minutes мин, когда вы занимаетесь в $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'Вы наиболее стабильны в $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return 'В вашем самом сильном окне зафиксировано $minutes мин.';
  }

  @override
  String get insightPeakTimeActions =>
      'Большая часть ваших учебных действий происходит в этом окне.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% освоения и нет просроченных карточек.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просроченные карточки',
      many: 'просроченных карточек',
      few: 'просроченные карточки',
      one: 'просроченная карточка',
    );
    return '$mastery% освоения, но осталось $count $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Сохраняйте стабильность';

  @override
  String get insightNoUrgentReviewPressure =>
      'Сейчас нет срочного давления по повторению.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просроченные карточки мешают',
      many: 'просроченных карточек мешают',
      few: 'просроченные карточки мешают',
      one: 'просроченная карточка мешает',
    );
    return '$count $_temp0 запоминанию.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'карточки ждут повторения',
      many: 'карточек ждут повторения',
      few: 'карточки ждут повторения',
      one: 'карточка ждёт повторения',
    );
    return '$count $_temp0, уровень освоения $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Утро';

  @override
  String get timeWindowAfternoon => 'День';

  @override
  String get timeWindowEvening => 'Вечер';

  @override
  String get timeWindowLateNight => 'Поздняя ночь';

  @override
  String get badgeUnlocked => 'Открыто';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# дня',
      many: '# дней',
      few: '# дня',
      one: '# день',
    );
    return 'До открытия: $_temp0';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# недели',
      many: '# недель',
      few: '# недели',
      one: '# неделя',
    );
    return 'До открытия: $_temp0';
  }

  @override
  String get badgeTitleStreak3 => '3 дня подряд';

  @override
  String get badgeRuleStreak3 => 'Достигните серии в 3 дня';

  @override
  String get badgeTitleStreak7 => '7 дней подряд';

  @override
  String get badgeRuleStreak7 => 'Достигните серии в 7 дней';

  @override
  String get badgeTitleStreak14 => '14 дней подряд';

  @override
  String get badgeRuleStreak14 => 'Достигните серии в 14 дней';

  @override
  String get badgeTitleStreak30 => '30 дней подряд';

  @override
  String get badgeRuleStreak30 => 'Достигните серии в 30 дней';

  @override
  String get badgeTitleStreak60 => '60 дней подряд';

  @override
  String get badgeRuleStreak60 => 'Достигните серии в 60 дней';

  @override
  String get badgeTitleStreak100 => '100 дней подряд';

  @override
  String get badgeRuleStreak100 => 'Достигните серии в 100 дней';

  @override
  String get badgeTitleWeekly1 => 'Недельный победитель';

  @override
  String get badgeRuleWeekly1 => 'Один раз достигните недельной цели';

  @override
  String get badgeTitleWeekly4 => 'Месячный импульс';

  @override
  String get badgeRuleWeekly4 => 'Достигайте недельной цели 4 недели';

  @override
  String get badgeTitleDaily7 => 'Ежедневно 7';

  @override
  String get badgeRuleDaily7 => 'Достигните ежедневной цели 7 раз';

  @override
  String get badgeTitleDaily30 => 'Ежедневно 30';

  @override
  String get badgeRuleDaily30 => 'Достигните ежедневной цели 30 раз';

  @override
  String get storeProductManagedByAdapty =>
      'Продукт магазина управляется placement Adapty';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty не настроен. Передайте ADAPTY_PUBLIC_SDK_KEY, чтобы включить покупки.';

  @override
  String get offerUnavailableMessage =>
      'Это предложение недоступно в Adapty для текущего приложения.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty не настроен. Передайте ADAPTY_PUBLIC_SDK_KEY, чтобы включить восстановление.';

  @override
  String get oneTimePurchase => 'Разовая покупка';

  @override
  String renewsEvery(Object period) {
    return 'Продлевается каждые $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Бесплатный пробный период: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Бесплатный пробный период доступен';

  @override
  String introOfferFrom(Object price) {
    return 'Стартовое предложение от $price';
  }

  @override
  String get introOfferAvailable => 'Стартовое предложение доступно';

  @override
  String get specialOfferAvailable => 'Специальное предложение доступно';

  @override
  String get periodDay => 'день';

  @override
  String get periodWeek => 'неделя';

  @override
  String get periodMonth => 'месяц';

  @override
  String get periodYear => 'год';

  @override
  String get periodOther => 'период';

  @override
  String get currentPlan => 'Текущий план';

  @override
  String get billingStatus => 'Статус оплаты';

  @override
  String get selectedOffer => 'Выбранное предложение';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'Синхронизация магазина';

  @override
  String get product => 'Продукт';

  @override
  String get profileId => 'ID профиля';

  @override
  String get customerId => 'ID клиента';

  @override
  String get currentProductValue => 'Текущее значение продукта';

  @override
  String get accountBenefitGeneration =>
      'Генерируйте заметки из текста, PDF, изображений, аудио и источников YouTube';

  @override
  String get accountBenefitReview =>
      'Повторяйте с помощью карточек, тестов и очереди интервального повторения';

  @override
  String get accountBenefitProgress =>
      'Отслеживайте учебную активность, серии и прогресс по темам';

  @override
  String get accountBenefitOrganize =>
      'Организуйте заметки по папкам и редактируйте их позже';

  @override
  String get openPremiumPlans => 'Открыть планы Premium';

  @override
  String get restorePurchasesCta => 'Восстановить покупки';

  @override
  String get faqCreateNoteQuestion => 'Как создать новую заметку?';

  @override
  String get faqCreateNoteAnswer =>
      'Используйте кнопку + на нижней панели и выберите «Создать заметки».';

  @override
  String get faqRestoreQuestion => 'Как восстановить покупки?';

  @override
  String get faqRestoreAnswer =>
      'Откройте статус аккаунта и нажмите «Восстановить покупки», чтобы синхронизировать план.';

  @override
  String get faqChangeLanguageQuestion => 'Можно ли сменить язык приложения?';

  @override
  String get faqChangeLanguageAnswer =>
      'Да. Перейдите в Профиль > Настройки > Сменить язык и сохраните.';

  @override
  String get faqContactSupportQuestion => 'Как связаться с поддержкой?';

  @override
  String get faqContactSupportAnswer =>
      'Используйте карточку «Связаться с поддержкой» ниже, чтобы отправить нам письмо.';

  @override
  String get contactSupport => 'Связаться с поддержкой';

  @override
  String get sendEmail => 'Отправить письмо';

  @override
  String get reportBug => 'Сообщить об ошибке';

  @override
  String get bugDescriptionHint => 'Опишите, что произошло...';

  @override
  String get bugReportDraftOpened => 'Открыт черновик отчёта об ошибке';

  @override
  String get submit => 'Отправить';

  @override
  String get shareAppDescription =>
      'Учитесь быстрее с заметками, тестами и инструментами обучения на базе ИИ.';

  @override
  String get linkCopied => 'Ссылка скопирована';

  @override
  String get copyLink => 'Скопировать ссылку';

  @override
  String get share => 'Поделиться';

  @override
  String get rateExperienceQuestion => 'Каковы ваши впечатления?';

  @override
  String get rateExperienceHelper =>
      'Ваша оценка помогает нам становиться лучше и привлекать больше студентов.';

  @override
  String get tapToRate => 'Нажмите, чтобы оценить';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 выбрано';
  }

  @override
  String get rateOnStore => 'Оценить в магазине';

  @override
  String get sendFeedback => 'Отправить отзыв';

  @override
  String feedbackSubject(Object rating) {
    return 'Отзыв о Feynman AI ($rating)';
  }

  @override
  String get feedbackBody => 'Я хотел(а) бы оставить отзыв о Feynman AI.';

  @override
  String get cannotBeUndone => 'Это действие нельзя отменить';

  @override
  String get deleteAccountWarning =>
      'Ваши заметки, прогресс и данные аккаунта будут удалены навсегда.';

  @override
  String get delete => 'Удалить';

  @override
  String get deletionRequestDraftOpened => 'Открыт черновик письма на удаление';

  @override
  String get dangerZone => 'Опасная зона';

  @override
  String get deletingRemovesTitle => 'Удаление аккаунта навсегда удалит:';

  @override
  String get dangerItemNotes => 'Все заметки и созданный контент';

  @override
  String get dangerItemProgress => 'Историю обучения и прогресс';

  @override
  String get dangerItemSubscription => 'Подписку и настройки профиля';

  @override
  String get typeDeleteToContinue => 'Введите DELETE, чтобы продолжить';

  @override
  String get appVersion => 'Версия приложения';

  @override
  String get buildNumber => 'Номер сборки';

  @override
  String get releaseChannel => 'Канал релиза';

  @override
  String get stable => 'Стабильный';

  @override
  String get changelogPreview => 'Предпросмотр изменений';

  @override
  String get changelogLineOne => 'Новый опыт настроек профиля';

  @override
  String get changelogLineTwo => 'Улучшенные переходы paywall';

  @override
  String get changelogLineThree =>
      'Исправления производительности и визуальная полировка';

  @override
  String get noUpdatesAvailable => 'Обновлений нет';

  @override
  String get checkForUpdates => 'Проверить обновления';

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
      '???????? ????? ??? ??????, ????? ???????. ??????? ??????????, ????? ????????? ?????.';

  @override
  String get studyPrevious => '??????????';

  @override
  String get studyNext => '?????????';

  @override
  String get studyShowAnswer => '???????? ?????';

  @override
  String get studyHideAnswer => '?????? ?????';

  @override
  String get studyPromptLabel => '??????';

  @override
  String get studyAnswerLabel => '?????';

  @override
  String get studyHintLabel => '?????????';

  @override
  String get studySourceSnippetLabel => '???????? ?????????';

  @override
  String get studyThinkFirst => '??????? ?????????';

  @override
  String get studyRecallComplete => '??????????? ?????????';

  @override
  String get flashcardsLoadErrorTitle => '?? ??????? ????????? ????????';

  @override
  String get flashcardsEmptyTitle => '???????? ???? ???';

  @override
  String get flashcardsEmptyMessage =>
      '??????? ???????? ??? ????????? ???????, ????? ????????? ? ????????? ?? ??? ????????.';

  @override
  String studyCardProgress(int current, int total) {
    return '???????? $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ???????',
      many: '# ????????',
      few: '# ???????',
      one: '# ??????',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count ?????';
  }

  @override
  String get quizLoadErrorTitle => '?? ??????? ????????? ?????????';

  @override
  String get quizEmptyTitle => '???? ??? ???????? ?????????';

  @override
  String get quizEmptyMessage =>
      '??????? ???????? ??? ????????? ???????, ????? ????????? ? ????????? ?? ??? ?????????.';

  @override
  String get studyCurrentStatus => '???????';

  @override
  String get studyCompletedStatus => '?????????';

  @override
  String get studyUpNextStatus => '?????';

  @override
  String get studyCorrectStatus => '?????';

  @override
  String get studyReviewStatus => '?????????';

  @override
  String get studyContinue => '?????';

  @override
  String get studyFinish => '?????????';

  @override
  String studyQuestionNumber(int number) {
    return '?????? $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return '?????? $current ?? $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '?????? $total ????????, ???? ????? $correct.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$percentage% ????? ?? ???? $title';
  }

  @override
  String get quizCompletionFootnote =>
      '???? ????????? ??????? ?? ???????? ??????????????? ???????? ????????? ?? ??????????? ???????.';
}
