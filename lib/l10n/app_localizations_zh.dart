// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get back => '返回';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get restore => '恢复';

  @override
  String get undo => '撤销';

  @override
  String get save => '保存';

  @override
  String get start => '开始';

  @override
  String get pause => '暂停';

  @override
  String get review => '复习';

  @override
  String get today => '今天';

  @override
  String get overdue => '已逾期';

  @override
  String get free => '免费';

  @override
  String get premium => 'Premium';

  @override
  String get connected => '已连接';

  @override
  String get englishOnlyNotice => '此法律文本目前仅提供英文版。';

  @override
  String get openInBrowser => '在浏览器中打开';

  @override
  String hiName(Object name) {
    return '你好，$name！';
  }

  @override
  String get guestUser => '游客用户';

  @override
  String get backToSchool => '开学季';

  @override
  String get sale50Off => '5折优惠';

  @override
  String get getNow => '立即获取';

  @override
  String get startLearning => '开始\n学习';

  @override
  String get createNotes => '创建笔记';

  @override
  String get createNotesDescription => '创建笔记、测验、抽认卡等内容，帮助你更快学习。';

  @override
  String get createQuiz => '创建测验';

  @override
  String get createQuizStarted => '已开始创建测验';

  @override
  String get backToHome => '返回首页';

  @override
  String get myLibrary => '我的资料库';

  @override
  String get allNotes => '全部笔记';

  @override
  String get settings => '设置';

  @override
  String get changeLanguage => '更改语言';

  @override
  String get changeLanguageHelper => '更改应用使用的语言';

  @override
  String get homeTab => '首页';

  @override
  String get libraryTab => '资料库';

  @override
  String get progressTab => '进度';

  @override
  String get profileTab => '个人资料';

  @override
  String get welcomeTo => '欢迎使用';

  @override
  String get appTaglineTitle => '\"费曼技巧\"';

  @override
  String get appTaglineSubtitle => '\"像对5岁小孩一样解释一切\"';

  @override
  String get signInWithGoogle => '使用 Google 登录';

  @override
  String get skipForNow => '暂时跳过';

  @override
  String get accountSecure => '你的账户是安全的';

  @override
  String get byContinuingAgree => '继续即表示你同意我们的';

  @override
  String get andWord => '和';

  @override
  String get googleSignInCancelled => 'Google 登录已取消。';

  @override
  String googleSignInFailed(Object error) {
    return 'Google 登录失败：$error';
  }

  @override
  String get googleSignOutFailed => '登出失败。请重试。';

  @override
  String get connecting => '连接中...';

  @override
  String get syncYourProfileHint => '使用 Google 登录以同步你的资料';

  @override
  String get logoutQuestion => '要登出吗？';

  @override
  String get logoutPrompt => '你需要重新登录。';

  @override
  String get logout => '登出';

  @override
  String get joinDateUnavailable => '无法获取注册日期';

  @override
  String joinedOn(Object date) {
    return '加入于 $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase 尚未配置。请将 google-services.json 添加到 android/app。';

  @override
  String get accountStatus => '账户状态';

  @override
  String get version => '版本';

  @override
  String get goalsAndStreak => '目标与连续记录';

  @override
  String get rateFeynmanAi => '为 Feynman AI 打 5 星';

  @override
  String get shareFeynmanAi => '分享 Feynman AI';

  @override
  String get getHelp => '获取帮助';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get termsOfService => '服务条款';

  @override
  String get superDangerZone => '超级危险区';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get searchNotesHint => '搜索笔记、摘要或来源...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '已删除“$title”';
  }

  @override
  String get noMatchesFound => '未找到结果';

  @override
  String get noNotesYet => '还没有笔记';

  @override
  String differentKeywordForQuery(Object query) {
    return '尝试为“$query”使用其他关键词。';
  }

  @override
  String get createNotesFromPlusHint => '通过 + 按钮创建笔记后会显示在这里。';

  @override
  String get note => '笔记';

  @override
  String get backToLibrary => '返回资料库';

  @override
  String get notePreviewPlaceholder => '这里是你的笔记预览区域。下一步你可以将此页面连接到生成内容模型。';

  @override
  String get progressTitle => '进度';

  @override
  String get last7Days => '过去 7 天';

  @override
  String get streakLabel => '连续记录';

  @override
  String get studyTimeLabel => '学习时间';

  @override
  String get notesCreatedLabel => '已创建笔记';

  @override
  String get avgQuizScoreLabel => '测验平均分';

  @override
  String get metricTime => '时间';

  @override
  String get metricNotes => '笔记';

  @override
  String get metricQuizzes => '测验';

  @override
  String get metricFlashcards => '抽认卡';

  @override
  String get metricStudyTimeLegend => '学习时间';

  @override
  String get metricNotesLegend => '已创建笔记';

  @override
  String get metricQuizzesLegend => '已完成测验';

  @override
  String get metricFlashcardsLegend => '已复习抽认卡';

  @override
  String totalMetric(Object total, Object unit) {
    return '总计：$total $unit';
  }

  @override
  String get weeklyActivity => '每周活动';

  @override
  String get less => '较少';

  @override
  String get more => '较多';

  @override
  String get topics => '主题';

  @override
  String get topicsEmpty => '创建笔记并完成几次复习后，热门主题会显示在这里。';

  @override
  String get todaysReview => '今天的复习';

  @override
  String get allCaughtUpToday => '今天已经全部完成。做得很好！';

  @override
  String get insights => '洞察';

  @override
  String get insightsEmpty => '创建笔记、参加测验并复习卡片后，这里的洞察会更新。';

  @override
  String get dayStreak => '天连续';

  @override
  String get openStreakDetails => '打开连续记录详情';

  @override
  String get quickAddMinutes => '快速添加分钟';

  @override
  String get todaySection => '今天';

  @override
  String get weeklyGoal => '每周目标';

  @override
  String get activeDays => '活跃天数';

  @override
  String get weeklyTarget => '每周目标';

  @override
  String get weeklyGoalCompletedMessage => '已完成本周目标。继续保持活跃学习。';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    return '本周再学习 $count 天即可达成目标。';
  }

  @override
  String get goalSettings => '目标设置';

  @override
  String get dailyGoal => '每日目标';

  @override
  String get weeklyGoalSetting => '每周目标';

  @override
  String get saveGoals => '保存目标';

  @override
  String get badges => '徽章';

  @override
  String get reminder => '提醒';

  @override
  String reminderTime(Object time) {
    return '提醒时间：$time';
  }

  @override
  String get keepYourStreakAlive => '完成今天的目标以保持连续记录。';

  @override
  String get startStudySession => '开始学习会话';

  @override
  String get addMinutes => '添加分钟';

  @override
  String get bestStreak => '最长连续记录';

  @override
  String get focusSession => '专注会话';

  @override
  String get stopAndSave => '停止并保存';

  @override
  String streakExtendedHours(int count) {
    return '你在当天还剩 $count 小时时延续了连续记录，做得好！';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    return '今天还剩 $count 小时。';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return '今天再学习 $count 分钟即可保持连续记录。';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return '再学 $count 分钟即可继续。';
  }

  @override
  String streakProtectMessage(int count) {
    return '今天开始学习，保持你已连续 $count 天的记录。';
  }

  @override
  String get streakStartNewMessage => '完成今天的目标以开启新的连续记录。';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal 分钟';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '今天 $today / $goal 分钟';
  }

  @override
  String get restoringPurchases => '正在恢复购买';

  @override
  String get processingPurchase => '正在处理购买';

  @override
  String get loadingOffers => '正在加载优惠';

  @override
  String get premiumActiveLabel => 'Premium 已启用';

  @override
  String get previewPremium => '预览 Premium';

  @override
  String get startPremium => '开通 Premium';

  @override
  String selectedOfferPreference(Object label) {
    return '已选优惠偏好：$label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return '计费集成：$label';
  }

  @override
  String get subscriptionStatusTitle => '订阅状态';

  @override
  String activeProductLabel(Object id) {
    return '当前商品：$id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Paywall 问题：$issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Adapty 预览模式已启用。添加 ADAPTY_PUBLIC_SDK_KEY 后即可将此页面切换为真实商店购买。';

  @override
  String get billingLoadingMessage => 'Adapty 已连接。正在为此 placement 加载商店商品。';

  @override
  String get billingErrorMessage =>
      'Adapty 已连接，但 paywall placement 无法加载。在修复控制台配置前，请保持此页面为预览模式。';

  @override
  String get billingReadyMessage =>
      'Adapty 已连接。价格、购买流程和恢复功能现在都使用当前 placement 的商店商品。';

  @override
  String get weeklyPlanTitle => '每周';

  @override
  String get weeklyPlanSubtitle => '适合考试高峰期的灵活访问';

  @override
  String get yearlyPlanTitle => '每年';

  @override
  String get yearlyPlanSubtitle => '最适合坚持每日学习的高性价比方案';

  @override
  String get monthlyPlanTitle => '每月';

  @override
  String get monthlyPlanSubtitle => '适合较短学习周期的均衡方案';

  @override
  String get previewOnly => '仅预览';

  @override
  String get bestOffer => '最佳优惠';

  @override
  String get popular => '热门';

  @override
  String get purchasesRestored => '已成功恢复购买。';

  @override
  String get noActivePurchasesToRestore => '未找到可恢复的有效购买。';

  @override
  String get purchaseCancelled => '购买已取消。';

  @override
  String get purchasePending => '购买正在等待确认。';

  @override
  String get premiumAccessUpdated => 'Premium 权限已成功更新。';

  @override
  String purchaseFailed(Object error) {
    return '购买失败：$error';
  }

  @override
  String restoreFailed(Object error) {
    return '恢复失败：$error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty 未配置';

  @override
  String get adaptyConnectedPaywallUnavailable => 'Adapty 已连接，但 paywall 不可用';

  @override
  String get syncingStoreProducts => '正在同步商店商品';

  @override
  String get adaptyConnected => 'Adapty 已连接';

  @override
  String get adaptyConnectedNoProducts => 'Adapty 已连接，但没有加载商品';

  @override
  String get pricingNotOpenedYet => '尚未打开过定价页面';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return '上次访问 checkout：$value';
  }

  @override
  String get noRestoreRequestYet => '尚未发送恢复请求';

  @override
  String lastRestoreRequestLabel(Object value) {
    return '上次恢复请求：$value';
  }

  @override
  String get noPremiumEntitlement => '当前没有有效的 Premium 权益';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium 有效期至 $date';
  }

  @override
  String get premiumActiveSummary => 'Premium 已启用。所有生成模式均已解锁。';

  @override
  String freePlanGenerationSummary(int limit) {
    return '免费方案每天包含 $limit 次文本/图片笔记生成。音频、YouTube 和 PDF 生成需要 Premium。';
  }

  @override
  String get unlimitedGenerationAvailable => '当前账户可使用无限制笔记生成。';

  @override
  String generationPremiumTitle(Object label) {
    return '$label 属于 Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label 仅在 Premium 中可用。升级后即可解锁 PDF、YouTube 和音频笔记生成。';
  }

  @override
  String get dailyFreeLimitReachedTitle => '已达到每日免费上限';

  @override
  String get dailyFreeLimitReachedMessage => '免费方案每天包含 2 次文本/图片笔记生成。升级后即可无限继续。';

  @override
  String get generationAvailableTitle => '可生成';

  @override
  String generationAvailableMessage(int count) {
    return '免费方案今天还剩 $count 次文本/图片生成。';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return '免费方案：今天还剩 $remaining/$limit 次文本/图片生成。';
  }

  @override
  String get createSheetTitle => '创建笔记/游戏/学习';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => '录制音频';

  @override
  String get recordAudioSubtitle => '从任意录音生成笔记';

  @override
  String get uploadAudio => '上传音频';

  @override
  String get uploadAudioSubtitle => '上传音频文件以生成主题';

  @override
  String get captureTextOrImage => '拍摄文字或图片';

  @override
  String get captureTextOrImageSubtitle => '拍摄任意内容以生成主题';

  @override
  String get youtubeVideo => 'YouTube 视频';

  @override
  String get youtubeSubtitle => '输入 YouTube 视频链接以生成主题';

  @override
  String get pdfBookOrDocument => 'PDF 书籍或文档';

  @override
  String get pdfSubtitle => '上传 PDF 文档以生成主题';

  @override
  String get customText => '自定义文本';

  @override
  String get customTextSubtitle => '输入自定义文本以生成主题';

  @override
  String get topicGenerateLanguage => '主题生成语言';

  @override
  String get autoDetectLanguage => '自动检测';

  @override
  String get generateTopic => '生成主题';

  @override
  String get generating => '生成中...';

  @override
  String get generatingNotes => '正在生成笔记...';

  @override
  String get generatedTopic => '已生成主题';

  @override
  String get keyPoints => '关键要点';

  @override
  String get sourceMetadata => '来源元数据';

  @override
  String get sourceReferences => '来源参考';

  @override
  String get clipboardEmpty => '剪贴板为空';

  @override
  String get pasteText => '粘贴文本';

  @override
  String get enterYourText => '输入你的文本';

  @override
  String get typeOrPasteTextHere => '在此输入或粘贴文本...';

  @override
  String atLeastCharactersError(int min, int current) {
    return '请输入至少 $min 个字符（$current/$min）';
  }

  @override
  String get pressToUploadPdf => '点击上传 PDF';

  @override
  String get supportedPdfFormats => '（支持格式：pdf，最大 30MB）';

  @override
  String get changeFile => '更换文件';

  @override
  String get validPdfFileError => '请选择有效的 PDF 文件';

  @override
  String get pdfTooLargeError => 'PDF 必须不超过 30MB';

  @override
  String get pressToUploadAudio => '点击上传音频';

  @override
  String get uploading => '上传中...';

  @override
  String get supportedAudioFormats => '（支持格式：mp3, wav, m4a, ogg, flac）';

  @override
  String get audioUploaded => '音频已上传';

  @override
  String get preview => '预览';

  @override
  String durationLabel(Object value) {
    return '时长：$value';
  }

  @override
  String get transcriptionTitle => '转录';

  @override
  String get uploadAudioStatusIdle => '上传音频文件以转录成笔记。';

  @override
  String get audioSelectedReady => '已选择音频文件，可开始转录。';

  @override
  String get widgetTestAudioSelected => '已选择小部件测试音频。';

  @override
  String get audioUploadFailed => '音频上传失败。请重试。';

  @override
  String get downloadingSpeechModel => '正在下载设备端语音模型...';

  @override
  String get transcribingAudioOnDevice => '正在本机转录音频...';

  @override
  String get transcriptionReady => '转录已就绪。';

  @override
  String get transcribingAudio => '正在转录音频...';

  @override
  String get generateFromYoutube => '从 YouTube 生成';

  @override
  String get youtubeDescription => '粘贴讲座、教程或短视频 URL，生成可直接做笔记的摘要。';

  @override
  String get enterYoutubeUrl => '输入 YouTube URL';

  @override
  String get pasteLink => '粘贴链接';

  @override
  String get openYoutubeApp => '打开 YouTube 应用';

  @override
  String get validYoutubeUrlError => '请输入有效的 YouTube URL';

  @override
  String get transcriptUnavailableForVideo => '此视频暂无可用转录。';

  @override
  String get videoAnalysisFailed => '视频分析失败。请重试。';

  @override
  String get analyzingVideo => '正在分析视频...';

  @override
  String get relativeJustNow => '刚刚';

  @override
  String relativeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String get relativeOneDayAgo => '1 天前';

  @override
  String relativeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String lastUpdated(Object date) {
    return '最后更新：$date';
  }

  @override
  String get daysShortUnit => '天';

  @override
  String get minutesShortUnit => '分';

  @override
  String get notesUnit => '笔记';

  @override
  String get quizzesUnit => '测验';

  @override
  String get cardsUnit => '卡片';

  @override
  String dayCountLabel(int count) {
    return '$count 天';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count 分';
  }

  @override
  String characterCount(int count) {
    return '$count 个字符';
  }

  @override
  String get notNow => '现在不用';

  @override
  String get viewPremium => '查看 Premium';

  @override
  String get recordTapMicToStart => '点击麦克风开始录音';

  @override
  String get speechRecognitionUnavailableDevice => '此设备不支持语音识别。';

  @override
  String get microphoneAccessInitFailed => '无法初始化麦克风访问权限。';

  @override
  String get speechRecognitionUnavailable => '语音识别不可用。';

  @override
  String get listening => '正在聆听...';

  @override
  String get transcriptReadyToGenerate => '转录已准备好生成。';

  @override
  String get couldNotStartSpeechRecognition => '无法启动语音识别。';

  @override
  String get recording => '正在录音...';

  @override
  String get recordingStoppedNoSpeech => '录音已停止。尚未检测到语音。';

  @override
  String get recordSpeechFirst => '请先录制一些语音，我们才能进行转录。';

  @override
  String get noteGenerationFailed => '笔记生成失败。请重试。';

  @override
  String get liveTranscriptPlaceholder => '你说话时，实时转录会显示在这里。';

  @override
  String get generateNote => '生成笔记';

  @override
  String get widgetTestFallbackImageCaptured => '已捕获小部件测试备用图像。';

  @override
  String get widgetTestImageCaptured => '已捕获小部件测试图像';

  @override
  String get imageCapturedNoOcr => '已捕获图像。OCR 目前尚未检测到文字。';

  @override
  String get imageCapturedExtracted => '已捕获图像并成功提取文字。';

  @override
  String get noTextDetectedManualEntry => '未检测到文字。你可以手动输入或粘贴文本。';

  @override
  String get textExtractedFromImage => '已从图像中提取文字。';

  @override
  String get imageCaptureFailed => '图像捕获或 OCR 失败。请重试。';

  @override
  String get sampleTextPasted => '已粘贴示例文本';

  @override
  String get captureOrEnterTextFirst => '请先拍摄图像或输入文本';

  @override
  String get scanning => '扫描中...';

  @override
  String get captureImage => '拍摄图像';

  @override
  String get capturedImage => '已捕获图像';

  @override
  String get pasteOrTypeTextHere => '在此粘贴或输入文本...';

  @override
  String get pdfSelected => '已选择 PDF';

  @override
  String get choosePdfFirst => '请先选择 PDF';

  @override
  String get choosePdf => '选择 PDF';

  @override
  String get noPdfSelected => '未选择 PDF';

  @override
  String estimatedPages(int count) {
    return '预计页数：$count';
  }

  @override
  String get masteryLockedIn => '已掌握';

  @override
  String get masteryOnTrack => '进展顺利';

  @override
  String get masteryInProgress => '进行中';

  @override
  String get masteryNeedsFocus => '需要加强';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    return '$count 张逾期卡片正在影响记忆保持。';
  }

  @override
  String topicMomentumUp(int points) {
    return '过去一周动能提升了 $points 分。';
  }

  @override
  String topicMasterySlipped(int points) {
    return '本周掌握度下降了 $points 分。';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    return '今天有 $count 张卡片需要复习，继续保持连续记录。';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return '测验平均 $quiz%，回忆率 $recall%。';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return '最近几次尝试的测验平均分为 $score%。';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return '回忆率 $recall%，掌握度 $mastery%。';
  }

  @override
  String get topicNewBuildFirstReview => '新主题。先建立第一轮复习节奏。';

  @override
  String get insightStartHere => '从这里开始';

  @override
  String get insightCreateFirstNote => '创建你的第一条笔记';

  @override
  String get insightUnlockAfterFirstSession => '完成第一次学习后将解锁洞察。';

  @override
  String get insightBestDay => '最佳日期';

  @override
  String get insightPeakTime => '高峰时段';

  @override
  String get insightStrongestTopic => '最强主题';

  @override
  String get insightFocusNext => '下一步重点';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return '你在 $day 学习时平均学习 $minutes 分钟。';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return '你在 $day 的学习最稳定。';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '你最强的时间段记录了 $minutes 分钟。';
  }

  @override
  String get insightPeakTimeActions => '你的大多数学习行为都发生在这个时间段。';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '掌握度 $mastery%，且没有逾期卡片。';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    return '掌握度 $mastery%，但仍有 $count 张逾期卡片。';
  }

  @override
  String get insightStayConsistent => '保持稳定';

  @override
  String get insightNoUrgentReviewPressure => '当前没有紧急的复习压力。';

  @override
  String insightFocusOverdueBlocking(int count) {
    return '$count 张逾期卡片正在阻碍记忆保持。';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    return '有 $count 张卡片到期，掌握度为 $mastery%。';
  }

  @override
  String get timeWindowMorning => '早晨';

  @override
  String get timeWindowAfternoon => '下午';

  @override
  String get timeWindowEvening => '晚上';

  @override
  String get timeWindowLateNight => '深夜';

  @override
  String get badgeUnlocked => '已解锁';

  @override
  String badgeDaysToUnlock(int count) {
    return '还需 $count 天解锁';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    return '还需 $count 周解锁';
  }

  @override
  String get badgeTitleStreak3 => '连续 3 天';

  @override
  String get badgeRuleStreak3 => '达成连续 3 天';

  @override
  String get badgeTitleStreak7 => '连续 7 天';

  @override
  String get badgeRuleStreak7 => '达成连续 7 天';

  @override
  String get badgeTitleStreak14 => '连续 14 天';

  @override
  String get badgeRuleStreak14 => '达成连续 14 天';

  @override
  String get badgeTitleStreak30 => '连续 30 天';

  @override
  String get badgeRuleStreak30 => '达成连续 30 天';

  @override
  String get badgeTitleStreak60 => '连续 60 天';

  @override
  String get badgeRuleStreak60 => '达成连续 60 天';

  @override
  String get badgeTitleStreak100 => '连续 100 天';

  @override
  String get badgeRuleStreak100 => '达成连续 100 天';

  @override
  String get badgeTitleWeekly1 => '每周赢家';

  @override
  String get badgeRuleWeekly1 => '达成一次每周目标';

  @override
  String get badgeTitleWeekly4 => '月度势头';

  @override
  String get badgeRuleWeekly4 => '连续 4 周达成每周目标';

  @override
  String get badgeTitleDaily7 => '每日 7';

  @override
  String get badgeRuleDaily7 => '达成每日目标 7 次';

  @override
  String get badgeTitleDaily30 => '每日 30';

  @override
  String get badgeRuleDaily30 => '达成每日目标 30 次';

  @override
  String get storeProductManagedByAdapty => '该商店商品由 Adapty placement 管理';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty 尚未配置。请传入 ADAPTY_PUBLIC_SDK_KEY 以启用购买。';

  @override
  String get offerUnavailableMessage => '此优惠在当前应用的 Adapty 中不可用。';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty 尚未配置。请传入 ADAPTY_PUBLIC_SDK_KEY 以启用恢复。';

  @override
  String get oneTimePurchase => '一次性购买';

  @override
  String renewsEvery(Object period) {
    return '每 $period 续订';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return '免费试用：$periods$period';
  }

  @override
  String get freeTrialAvailable => '提供免费试用';

  @override
  String introOfferFrom(Object price) {
    return '首发优惠价 $price 起';
  }

  @override
  String get introOfferAvailable => '提供首发优惠';

  @override
  String get specialOfferAvailable => '提供特别优惠';

  @override
  String get periodDay => '天';

  @override
  String get periodWeek => '周';

  @override
  String get periodMonth => '月';

  @override
  String get periodYear => '年';

  @override
  String get periodOther => '周期';

  @override
  String get currentPlan => '当前方案';

  @override
  String get billingStatus => '计费状态';

  @override
  String get selectedOffer => '已选优惠';

  @override
  String get checkout => '结算';

  @override
  String get storeSync => '商店同步';

  @override
  String get product => '商品';

  @override
  String get profileId => '个人资料 ID';

  @override
  String get customerId => '客户 ID';

  @override
  String get currentProductValue => '当前商品值';

  @override
  String get accountBenefitGeneration => '从文本、PDF、图片、音频和 YouTube 来源生成笔记';

  @override
  String get accountBenefitReview => '使用抽认卡、测验和间隔重复队列进行复习';

  @override
  String get accountBenefitProgress => '追踪学习活动、连续记录和主题进度';

  @override
  String get accountBenefitOrganize => '将笔记整理到文件夹中并可稍后编辑';

  @override
  String get openPremiumPlans => '查看 Premium 方案';

  @override
  String get restorePurchasesCta => '恢复购买';

  @override
  String get faqCreateNoteQuestion => '如何创建新笔记？';

  @override
  String get faqCreateNoteAnswer => '使用底部栏中的 + 按钮并选择“创建笔记”。';

  @override
  String get faqRestoreQuestion => '如何恢复购买？';

  @override
  String get faqRestoreAnswer => '打开账户状态并点击“恢复购买”以同步你的方案。';

  @override
  String get faqChangeLanguageQuestion => '可以更改应用语言吗？';

  @override
  String get faqChangeLanguageAnswer => '可以。前往 个人资料 > 设置 > 更改语言 并保存。';

  @override
  String get faqContactSupportQuestion => '如何联系支持？';

  @override
  String get faqContactSupportAnswer => '使用下方的“联系支持”卡片向我们发送邮件。';

  @override
  String get contactSupport => '联系支持';

  @override
  String get sendEmail => '发送邮件';

  @override
  String get reportBug => '举报 bug';

  @override
  String get bugDescriptionHint => '描述发生了什么...';

  @override
  String get bugReportDraftOpened => '已打开 bug 报告草稿';

  @override
  String get submit => '提交';

  @override
  String get shareAppDescription => '通过笔记、测验和 AI 学习工具更快学习。';

  @override
  String get linkCopied => '链接已复制';

  @override
  String get copyLink => '复制链接';

  @override
  String get share => '分享';

  @override
  String get rateExperienceQuestion => '你的体验如何？';

  @override
  String get rateExperienceHelper => '你的评分有助于我们改进并帮助更多学习者。';

  @override
  String get tapToRate => '点击评分';

  @override
  String ratingSelected(int rating) {
    return '已选择 $rating / 5';
  }

  @override
  String get rateOnStore => '在商店评分';

  @override
  String get sendFeedback => '发送反馈';

  @override
  String feedbackSubject(Object rating) {
    return 'Feynman AI 反馈 ($rating)';
  }

  @override
  String get feedbackBody => '我想分享关于 Feynman AI 的反馈。';

  @override
  String get cannotBeUndone => '此操作无法撤销';

  @override
  String get deleteAccountWarning => '你的笔记、进度和账户数据将被永久删除。';

  @override
  String get delete => '删除';

  @override
  String get deletionRequestDraftOpened => '已打开删除请求邮件草稿';

  @override
  String get dangerZone => '危险区域';

  @override
  String get deletingRemovesTitle => '删除账户将永久移除：';

  @override
  String get dangerItemNotes => '所有笔记和已创建内容';

  @override
  String get dangerItemProgress => '学习历史和进度';

  @override
  String get dangerItemSubscription => '订阅和个人资料偏好';

  @override
  String get typeDeleteToContinue => '输入 DELETE 以继续';

  @override
  String get appVersion => '应用版本';

  @override
  String get buildNumber => '构建编号';

  @override
  String get releaseChannel => '发布频道';

  @override
  String get stable => '稳定版';

  @override
  String get changelogPreview => '更新日志预览';

  @override
  String get changelogLineOne => '全新的个人资料设置体验';

  @override
  String get changelogLineTwo => '改进的 paywall 过渡';

  @override
  String get changelogLineThree => '性能修复与视觉优化';

  @override
  String get noUpdatesAvailable => '当前没有可用更新';

  @override
  String get checkForUpdates => '检查更新';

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
  String get flashcardsSwipeHint => '??????????????????????';

  @override
  String get studyPrevious => '???';

  @override
  String get studyNext => '???';

  @override
  String get studyShowAnswer => '????';

  @override
  String get studyHideAnswer => '????';

  @override
  String get studyPromptLabel => '??';

  @override
  String get studyAnswerLabel => '??';

  @override
  String get studyHintLabel => '??';

  @override
  String get studySourceSnippetLabel => '????';

  @override
  String get studyThinkFirst => '????';

  @override
  String get studyRecallComplete => '????';

  @override
  String get flashcardsLoadErrorTitle => '??????';

  @override
  String get flashcardsEmptyTitle => '?????';

  @override
  String get flashcardsEmptyMessage => '????????????????????????';

  @override
  String studyCardProgress(int current, int total) {
    return '?? $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    return '$count ??';
  }

  @override
  String studyCorrectCount(int count) {
    return '?? $count ?';
  }

  @override
  String get quizLoadErrorTitle => '??????';

  @override
  String get quizEmptyTitle => '???????';

  @override
  String get quizEmptyMessage => '????????????????????????';

  @override
  String get studyCurrentStatus => '??';

  @override
  String get studyCompletedStatus => '???';

  @override
  String get studyUpNextStatus => '???';

  @override
  String get studyCorrectStatus => '??';

  @override
  String get studyReviewStatus => '??';

  @override
  String get studyContinue => '??';

  @override
  String get studyFinish => '??';

  @override
  String studyQuestionNumber(int number) {
    return '? $number ?';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return '? $current / $total ?';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '??? $total ??????? $correct ??';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$title ??? $percentage%';
  }

  @override
  String get quizCompletionFootnote => '??????????????????????';
}
