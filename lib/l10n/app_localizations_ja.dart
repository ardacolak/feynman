// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get back => '戻る';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get restore => '復元';

  @override
  String get undo => '元に戻す';

  @override
  String get save => '保存';

  @override
  String get start => '開始';

  @override
  String get pause => '一時停止';

  @override
  String get review => '復習';

  @override
  String get today => '今日';

  @override
  String get overdue => '期限超過';

  @override
  String get free => '無料';

  @override
  String get premium => 'プレミアム';

  @override
  String get connected => '接続済み';

  @override
  String get englishOnlyNotice => 'この法的文書は現在英語版のみです。';

  @override
  String get openInBrowser => 'ブラウザで開く';

  @override
  String hiName(Object name) {
    return 'こんにちは、$nameさん！';
  }

  @override
  String get guestUser => 'ゲストユーザー';

  @override
  String get backToSchool => '新学期';

  @override
  String get sale50Off => '50%オフ';

  @override
  String get getNow => '今すぐ始める';

  @override
  String get startLearning => '学習を\n始める';

  @override
  String get createNotes => 'ノートを作成';

  @override
  String get createNotesDescription => 'ノート、クイズ、フラッシュカードなどを作成して、より速く学習できます。';

  @override
  String get createQuiz => 'クイズを作成';

  @override
  String get createQuizStarted => 'クイズ作成を開始しました';

  @override
  String get backToHome => 'ホームに戻る';

  @override
  String get myLibrary => 'マイライブラリ';

  @override
  String get allNotes => 'すべてのノート';

  @override
  String get settings => '設定';

  @override
  String get changeLanguage => '言語を変更';

  @override
  String get changeLanguageHelper => 'アプリで使用する言語を変更します';

  @override
  String get homeTab => 'ホーム';

  @override
  String get libraryTab => 'ライブラリ';

  @override
  String get progressTab => '進捗';

  @override
  String get profileTab => 'プロフィール';

  @override
  String get welcomeTo => 'ようこそ';

  @override
  String get appTaglineTitle => '\"ファインマン・テクニック\"';

  @override
  String get appTaglineSubtitle => '\"5歳の子にもわかるように説明しよう\"';

  @override
  String get signInWithGoogle => 'Googleでログイン';

  @override
  String get skipForNow => '今はスキップ';

  @override
  String get accountSecure => 'あなたのアカウントは安全です';

  @override
  String get byContinuingAgree => '続行すると、以下に同意したことになります';

  @override
  String get andWord => 'と';

  @override
  String get googleSignInCancelled => 'Googleログインはキャンセルされました。';

  @override
  String googleSignInFailed(Object error) {
    return 'Googleログインに失敗しました: $error';
  }

  @override
  String get googleSignOutFailed => 'ログアウトに失敗しました。もう一度お試しください。';

  @override
  String get connecting => '接続中...';

  @override
  String get syncYourProfileHint => 'Googleでログインしてプロフィールを同期します';

  @override
  String get logoutQuestion => 'ログアウトしますか？';

  @override
  String get logoutPrompt => '再度ログインが必要になります。';

  @override
  String get logout => 'ログアウト';

  @override
  String get joinDateUnavailable => '登録日を取得できません';

  @override
  String joinedOn(Object date) {
    return '登録日: $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase はまだ設定されていません。android/app に google-services.json を追加してください。';

  @override
  String get accountStatus => 'アカウント状態';

  @override
  String get version => 'バージョン';

  @override
  String get goalsAndStreak => '目標と連続記録';

  @override
  String get rateFeynmanAi => 'Feynman AI を5つ星で評価';

  @override
  String get shareFeynmanAi => 'Feynman AI を共有';

  @override
  String get getHelp => 'ヘルプ';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get termsOfService => '利用規約';

  @override
  String get superDangerZone => '超危険ゾーン';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get searchNotesHint => 'ノート、要約、ソースを検索...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" を削除しました';
  }

  @override
  String get noMatchesFound => '一致する結果がありません';

  @override
  String get noNotesYet => 'まだノートがありません';

  @override
  String differentKeywordForQuery(Object query) {
    return '\"$query\" には別のキーワードを試してください。';
  }

  @override
  String get createNotesFromPlusHint => '+ ボタンからノートを作成すると、ここに表示されます。';

  @override
  String get note => 'ノート';

  @override
  String get backToLibrary => 'ライブラリに戻る';

  @override
  String get notePreviewPlaceholder =>
      'ここはノートのプレビューエリアです。次にこの画面を生成コンテンツモデルに接続できます。';

  @override
  String get progressTitle => '進捗';

  @override
  String get last7Days => '過去7日';

  @override
  String get streakLabel => '連続記録';

  @override
  String get studyTimeLabel => '学習時間';

  @override
  String get notesCreatedLabel => '作成したノート';

  @override
  String get avgQuizScoreLabel => 'クイズ平均点';

  @override
  String get metricTime => '時間';

  @override
  String get metricNotes => 'ノート';

  @override
  String get metricQuizzes => 'クイズ';

  @override
  String get metricFlashcards => 'フラッシュカード';

  @override
  String get metricStudyTimeLegend => '学習時間';

  @override
  String get metricNotesLegend => '作成したノート';

  @override
  String get metricQuizzesLegend => '完了したクイズ';

  @override
  String get metricFlashcardsLegend => '復習したフラッシュカード';

  @override
  String totalMetric(Object total, Object unit) {
    return '合計: $total $unit';
  }

  @override
  String get weeklyActivity => '週間アクティビティ';

  @override
  String get less => '少ない';

  @override
  String get more => '多い';

  @override
  String get topics => 'トピック';

  @override
  String get topicsEmpty => 'トップトピックはノートを作成し、数回復習すると表示されます。';

  @override
  String get todaysReview => '今日の復習';

  @override
  String get allCaughtUpToday => '今日の分は完了です。よくできました！';

  @override
  String get insights => '分析';

  @override
  String get insightsEmpty => 'ノート作成、クイズ受験、カード復習を行うと分析が更新されます。';

  @override
  String get dayStreak => '日連続';

  @override
  String get openStreakDetails => '連続記録の詳細を開く';

  @override
  String get quickAddMinutes => 'すばやく分を追加';

  @override
  String get todaySection => '今日';

  @override
  String get weeklyGoal => '週間目標';

  @override
  String get activeDays => 'アクティブ日数';

  @override
  String get weeklyTarget => '週間ターゲット';

  @override
  String get weeklyGoalCompletedMessage => '週間目標を達成しました。この調子でアクティブ日を積み重ねましょう。';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    return '今週あと$count日学習すると目標を達成できます。';
  }

  @override
  String get goalSettings => '目標設定';

  @override
  String get dailyGoal => '1日の目標';

  @override
  String get weeklyGoalSetting => '週間目標';

  @override
  String get saveGoals => '目標を保存';

  @override
  String get badges => 'バッジ';

  @override
  String get reminder => 'リマインダー';

  @override
  String reminderTime(Object time) {
    return 'リマインダー時刻: $time';
  }

  @override
  String get keepYourStreakAlive => '今日の目標を達成して連続記録を維持しましょう。';

  @override
  String get startStudySession => '学習セッションを開始';

  @override
  String get addMinutes => '分を追加';

  @override
  String get bestStreak => '最長連続記録';

  @override
  String get focusSession => '集中セッション';

  @override
  String get stopAndSave => '停止して保存';

  @override
  String streakExtendedHours(int count) {
    return '今日が終わるまであと$count時間の時点で連続記録を延長しました。素晴らしいです！';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    return '今日残り$count時間。';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return '今日あと$count分学習して連続記録を維持しましょう。';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return '続けるにはあと$count分。';
  }

  @override
  String streakProtectMessage(int count) {
    return '今日始めて$count日連続の記録を守りましょう。';
  }

  @override
  String get streakStartNewMessage => '今日の目標を達成して新しい連続記録を始めましょう。';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '今日 $today / $goal 分';
  }

  @override
  String get restoringPurchases => '購入を復元中';

  @override
  String get processingPurchase => '購入を処理中';

  @override
  String get loadingOffers => 'オファーを読み込み中';

  @override
  String get premiumActiveLabel => 'Premium有効';

  @override
  String get previewPremium => 'Premiumをプレビュー';

  @override
  String get startPremium => 'Premiumを開始';

  @override
  String selectedOfferPreference(Object label) {
    return '選択中のオファー: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return '請求連携: $label';
  }

  @override
  String get subscriptionStatusTitle => 'サブスクリプション状態';

  @override
  String activeProductLabel(Object id) {
    return '有効な商品: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Paywallの問題: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Adapty のプレビューモードが有効です。ADAPTY_PUBLIC_SDK_KEY を追加すると、この画面を実際のストア購入に切り替えられます。';

  @override
  String get billingLoadingMessage =>
      'Adapty に接続済みです。この placement のストア商品を読み込んでいます。';

  @override
  String get billingErrorMessage =>
      'Adapty には接続されていますが、paywall placement を読み込めませんでした。ダッシュボード設定が修正されるまで、この画面はプレビューのままにしてください。';

  @override
  String get billingReadyMessage =>
      'Adapty に接続済みです。価格、購入フロー、復元は現在の placement のストア商品を使用します。';

  @override
  String get weeklyPlanTitle => '週間';

  @override
  String get weeklyPlanSubtitle => '試験期間に柔軟に使えるプラン';

  @override
  String get yearlyPlanTitle => '年間';

  @override
  String get yearlyPlanSubtitle => '毎日継続して学習する人向けの最もお得なプラン';

  @override
  String get monthlyPlanTitle => '月間';

  @override
  String get monthlyPlanSubtitle => '短めの学習サイクルに適したバランスの良いプラン';

  @override
  String get previewOnly => 'プレビューのみ';

  @override
  String get bestOffer => 'ベストオファー';

  @override
  String get popular => '人気';

  @override
  String get purchasesRestored => '購入を正常に復元しました。';

  @override
  String get noActivePurchasesToRestore => '復元できる有効な購入は見つかりませんでした。';

  @override
  String get purchaseCancelled => '購入はキャンセルされました。';

  @override
  String get purchasePending => '購入は確認待ちです。';

  @override
  String get premiumAccessUpdated => 'Premiumアクセスが更新されました。';

  @override
  String purchaseFailed(Object error) {
    return '購入に失敗しました: $error';
  }

  @override
  String restoreFailed(Object error) {
    return '復元に失敗しました: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty が未設定です';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty に接続済みですが、paywall は利用できません';

  @override
  String get syncingStoreProducts => 'ストア商品を同期中';

  @override
  String get adaptyConnected => 'Adapty に接続済み';

  @override
  String get adaptyConnectedNoProducts => 'Adapty に接続済みですが、商品が読み込まれていません';

  @override
  String get pricingNotOpenedYet => '料金画面はまだ開かれていません';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return '最後に checkout を開いた時刻: $value';
  }

  @override
  String get noRestoreRequestYet => 'まだ復元リクエストは送信されていません';

  @override
  String lastRestoreRequestLabel(Object value) {
    return '最後の復元リクエスト: $value';
  }

  @override
  String get noPremiumEntitlement => '有効なPremium権限がありません';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premiumは $date まで有効です';
  }

  @override
  String get premiumActiveSummary => 'Premiumが有効です。すべての生成モードが利用できます。';

  @override
  String freePlanGenerationSummary(int limit) {
    return '無料プランでは、1日あたり$limit回のテキスト/画像ノート生成が利用できます。音声、YouTube、PDFからの生成はPremiumが必要です。';
  }

  @override
  String get unlimitedGenerationAvailable => 'このアカウントでは無制限のノート生成が利用できます。';

  @override
  String generationPremiumTitle(Object label) {
    return '$label は Premium 機能です';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label は Premium で利用できます。PDF、YouTube、音声からのノート生成を使うにはアップグレードしてください。';
  }

  @override
  String get dailyFreeLimitReachedTitle => '無料プランの1日上限に達しました';

  @override
  String get dailyFreeLimitReachedMessage =>
      '無料プランでは、1日あたり2回のテキスト/画像ノート生成が利用できます。制限なく続けるにはアップグレードしてください。';

  @override
  String get generationAvailableTitle => '生成可能です';

  @override
  String generationAvailableMessage(int count) {
    return '今日の無料プランには、テキスト/画像生成があと$count回残っています。';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return '無料プラン: 今日残り $remaining / $limit 回のテキスト/画像生成が利用できます。';
  }

  @override
  String get createSheetTitle => 'ノート/ゲーム/学習を作成';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => '音声を録音';

  @override
  String get recordAudioSubtitle => '任意の音声録音からノートを生成します';

  @override
  String get uploadAudio => '音声をアップロード';

  @override
  String get uploadAudioSubtitle => '音声ファイルをアップロードしてトピックを生成します';

  @override
  String get captureTextOrImage => 'テキストまたは画像を取り込む';

  @override
  String get captureTextOrImageSubtitle => '何かを取り込んでトピックを生成します';

  @override
  String get youtubeVideo => 'YouTube動画';

  @override
  String get youtubeSubtitle => 'YouTube動画のリンクを入力してトピックを生成します';

  @override
  String get pdfBookOrDocument => 'PDFブックまたはドキュメント';

  @override
  String get pdfSubtitle => 'PDFドキュメントをアップロードしてトピックを生成します';

  @override
  String get customText => 'カスタムテキスト';

  @override
  String get customTextSubtitle => 'カスタムテキストを入力してトピックを生成します';

  @override
  String get topicGenerateLanguage => 'トピック生成言語';

  @override
  String get autoDetectLanguage => '自動検出';

  @override
  String get generateTopic => 'トピックを生成';

  @override
  String get generating => '生成中...';

  @override
  String get generatingNotes => 'ノートを生成中...';

  @override
  String get generatedTopic => '生成されたトピック';

  @override
  String get keyPoints => '要点';

  @override
  String get sourceMetadata => 'ソースメタデータ';

  @override
  String get sourceReferences => '参考ソース';

  @override
  String get clipboardEmpty => 'クリップボードは空です';

  @override
  String get pasteText => 'テキストを貼り付け';

  @override
  String get enterYourText => 'テキストを入力';

  @override
  String get typeOrPasteTextHere => 'ここに入力または貼り付け...';

  @override
  String atLeastCharactersError(int min, int current) {
    return '少なくとも$min文字入力してください（$current/$min）';
  }

  @override
  String get pressToUploadPdf => 'PDFをアップロード';

  @override
  String get supportedPdfFormats => '（対応形式: pdf、最大30MB）';

  @override
  String get changeFile => 'ファイルを変更';

  @override
  String get validPdfFileError => '有効なPDFファイルを選択してください';

  @override
  String get pdfTooLargeError => 'PDFは30MB以下である必要があります';

  @override
  String get pressToUploadAudio => '音声をアップロード';

  @override
  String get uploading => 'アップロード中...';

  @override
  String get supportedAudioFormats => '（対応形式: mp3, wav, m4a, ogg, flac）';

  @override
  String get audioUploaded => '音声をアップロードしました';

  @override
  String get preview => 'プレビュー';

  @override
  String durationLabel(Object value) {
    return '再生時間: $value';
  }

  @override
  String get transcriptionTitle => '文字起こし';

  @override
  String get uploadAudioStatusIdle => '音声ファイルをアップロードしてノートに文字起こしします。';

  @override
  String get audioSelectedReady => '音声ファイルが選択されました。文字起こしの準備完了です。';

  @override
  String get widgetTestAudioSelected => 'ウィジェットテスト用の音声が選択されました。';

  @override
  String get audioUploadFailed => '音声のアップロードに失敗しました。もう一度お試しください。';

  @override
  String get downloadingSpeechModel => '端末上の音声認識モデルをダウンロード中...';

  @override
  String get transcribingAudioOnDevice => 'この端末で音声を文字起こししています...';

  @override
  String get transcriptionReady => '文字起こしの準備ができました。';

  @override
  String get transcribingAudio => '音声を文字起こし中...';

  @override
  String get generateFromYoutube => 'YouTubeから生成';

  @override
  String get youtubeDescription =>
      '講義、チュートリアル、または短い動画のURLを貼り付けると、ノート向けの要約を生成します。';

  @override
  String get enterYoutubeUrl => 'YouTube URLを入力';

  @override
  String get pasteLink => 'リンクを貼り付け';

  @override
  String get openYoutubeApp => 'YouTubeアプリを開く';

  @override
  String get validYoutubeUrlError => '有効なYouTube URLを入力してください';

  @override
  String get transcriptUnavailableForVideo => 'この動画では字幕/文字起こしが利用できません。';

  @override
  String get videoAnalysisFailed => '動画の解析に失敗しました。もう一度お試しください。';

  @override
  String get analyzingVideo => '動画を解析中...';

  @override
  String get relativeJustNow => 'たった今';

  @override
  String relativeMinutesAgo(int count) {
    return '$count分前';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count時間前';
  }

  @override
  String get relativeOneDayAgo => '1日前';

  @override
  String relativeDaysAgo(int count) {
    return '$count日前';
  }

  @override
  String lastUpdated(Object date) {
    return '最終更新: $date';
  }

  @override
  String get daysShortUnit => '日';

  @override
  String get minutesShortUnit => '分';

  @override
  String get notesUnit => 'ノート';

  @override
  String get quizzesUnit => 'クイズ';

  @override
  String get cardsUnit => 'カード';

  @override
  String dayCountLabel(int count) {
    return '$count日';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count分';
  }

  @override
  String characterCount(int count) {
    return '$count文字';
  }

  @override
  String get notNow => '今はしない';

  @override
  String get viewPremium => 'Premiumを見る';

  @override
  String get recordTapMicToStart => 'マイクをタップして録音を開始';

  @override
  String get speechRecognitionUnavailableDevice => 'この端末では音声認識を利用できません。';

  @override
  String get microphoneAccessInitFailed => 'マイクへのアクセスを初期化できませんでした。';

  @override
  String get speechRecognitionUnavailable => '音声認識を利用できません。';

  @override
  String get listening => '聞き取り中...';

  @override
  String get transcriptReadyToGenerate => '文字起こしの準備ができました。';

  @override
  String get couldNotStartSpeechRecognition => '音声認識を開始できませんでした。';

  @override
  String get recording => '録音中...';

  @override
  String get recordingStoppedNoSpeech => '録音を停止しました。まだ音声は検出されていません。';

  @override
  String get recordSpeechFirst => '最初に音声を録音してください。文字起こしを行います。';

  @override
  String get noteGenerationFailed => 'ノートの生成に失敗しました。もう一度お試しください。';

  @override
  String get liveTranscriptPlaceholder => '話している間、ここにリアルタイム文字起こしが表示されます。';

  @override
  String get generateNote => 'ノートを生成';

  @override
  String get widgetTestFallbackImageCaptured => 'ウィジェットテスト用の代替画像を取得しました。';

  @override
  String get widgetTestImageCaptured => 'ウィジェットテスト用の画像を取得しました';

  @override
  String get imageCapturedNoOcr => '画像を取得しました。OCR ではまだ文字を検出できていません。';

  @override
  String get imageCapturedExtracted => '画像を取得し、文字を正常に抽出しました。';

  @override
  String get noTextDetectedManualEntry => '文字が検出されませんでした。手動で入力または貼り付けできます。';

  @override
  String get textExtractedFromImage => '画像から文字を抽出しました。';

  @override
  String get imageCaptureFailed => '画像取得または OCR に失敗しました。もう一度お試しください。';

  @override
  String get sampleTextPasted => 'サンプルテキストを貼り付けました';

  @override
  String get captureOrEnterTextFirst => '先に画像を取得するかテキストを入力してください';

  @override
  String get scanning => 'スキャン中...';

  @override
  String get captureImage => '画像を撮影';

  @override
  String get capturedImage => '取得した画像';

  @override
  String get pasteOrTypeTextHere => 'ここに貼り付けるか入力してください...';

  @override
  String get pdfSelected => 'PDFを選択しました';

  @override
  String get choosePdfFirst => '先にPDFを選択してください';

  @override
  String get choosePdf => 'PDFを選択';

  @override
  String get noPdfSelected => 'PDFが選択されていません';

  @override
  String estimatedPages(int count) {
    return '推定ページ数: $count';
  }

  @override
  String get masteryLockedIn => '定着';

  @override
  String get masteryOnTrack => '順調';

  @override
  String get masteryInProgress => '進行中';

  @override
  String get masteryNeedsFocus => '要重点';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    return '期限超過のカードが$count枚あり、定着を妨げています。';
  }

  @override
  String topicMomentumUp(int points) {
    return '直近1週間で勢いが$pointsポイント上がりました。';
  }

  @override
  String topicMasterySlipped(int points) {
    return '今週は習熟度が$pointsポイント下がりました。';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    return '今日復習期限のカードが$count枚あります。連続記録を続けましょう。';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'クイズ平均$quiz%、想起率$recall%。';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return '最近の試行におけるクイズ平均は$score%です。';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return '想起率$recall%、習熟度$mastery%。';
  }

  @override
  String get topicNewBuildFirstReview => '新しいトピックです。最初の復習サイクルを作りましょう。';

  @override
  String get insightStartHere => 'ここから始める';

  @override
  String get insightCreateFirstNote => '最初のノートを作成';

  @override
  String get insightUnlockAfterFirstSession => '最初の学習セッション後に分析が解放されます。';

  @override
  String get insightBestDay => '最も良い日';

  @override
  String get insightPeakTime => 'ピーク時間';

  @override
  String get insightStrongestTopic => '最も得意なトピック';

  @override
  String get insightFocusNext => '次に集中すべきこと';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return '$dayに学習すると平均$minutes分です。';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return '$dayに最も継続できています。';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '最も強い時間帯で$minutes分記録されています。';
  }

  @override
  String get insightPeakTimeActions => '学習アクションの多くはこの時間帯に行われています。';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '習熟度$mastery%、期限超過カードなし。';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    return '習熟度$mastery%ですが、期限超過カードが$count枚残っています。';
  }

  @override
  String get insightStayConsistent => '継続しましょう';

  @override
  String get insightNoUrgentReviewPressure => '現時点では緊急の復習圧力はありません。';

  @override
  String insightFocusOverdueBlocking(int count) {
    return '期限超過カード$count枚が定着を妨げています。';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    return '復習期限のカードが$count枚あり、習熟度は$mastery%です。';
  }

  @override
  String get timeWindowMorning => '朝';

  @override
  String get timeWindowAfternoon => '昼';

  @override
  String get timeWindowEvening => '夕方';

  @override
  String get timeWindowLateNight => '深夜';

  @override
  String get badgeUnlocked => '獲得済み';

  @override
  String badgeDaysToUnlock(int count) {
    return '獲得まであと$count日';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    return '獲得まであと$count週間';
  }

  @override
  String get badgeTitleStreak3 => '3日連続';

  @override
  String get badgeRuleStreak3 => '3日連続を達成';

  @override
  String get badgeTitleStreak7 => '7日連続';

  @override
  String get badgeRuleStreak7 => '7日連続を達成';

  @override
  String get badgeTitleStreak14 => '14日連続';

  @override
  String get badgeRuleStreak14 => '14日連続を達成';

  @override
  String get badgeTitleStreak30 => '30日連続';

  @override
  String get badgeRuleStreak30 => '30日連続を達成';

  @override
  String get badgeTitleStreak60 => '60日連続';

  @override
  String get badgeRuleStreak60 => '60日連続を達成';

  @override
  String get badgeTitleStreak100 => '100日連続';

  @override
  String get badgeRuleStreak100 => '100日連続を達成';

  @override
  String get badgeTitleWeekly1 => '週間達成者';

  @override
  String get badgeRuleWeekly1 => '週間目標を1回達成';

  @override
  String get badgeTitleWeekly4 => '月間勢い';

  @override
  String get badgeRuleWeekly4 => '4週間連続で週間目標を達成';

  @override
  String get badgeTitleDaily7 => 'デイリー7';

  @override
  String get badgeRuleDaily7 => '1日の目標を7回達成';

  @override
  String get badgeTitleDaily30 => 'デイリー30';

  @override
  String get badgeRuleDaily30 => '1日の目標を30回達成';

  @override
  String get storeProductManagedByAdapty =>
      'このストア商品は Adapty placement で管理されています';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty が設定されていません。購入を有効にするには ADAPTY_PUBLIC_SDK_KEY を指定してください。';

  @override
  String get offerUnavailableMessage => 'このオファーは現在のアプリでは Adapty で利用できません。';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty が設定されていません。復元を有効にするには ADAPTY_PUBLIC_SDK_KEY を指定してください。';

  @override
  String get oneTimePurchase => '買い切り';

  @override
  String renewsEvery(Object period) {
    return '$periodごとに更新';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return '無料トライアル: $periods$period';
  }

  @override
  String get freeTrialAvailable => '無料トライアルあり';

  @override
  String introOfferFrom(Object price) {
    return '導入オファー $price から';
  }

  @override
  String get introOfferAvailable => '導入オファーあり';

  @override
  String get specialOfferAvailable => '特別オファーあり';

  @override
  String get periodDay => '日';

  @override
  String get periodWeek => '週';

  @override
  String get periodMonth => 'か月';

  @override
  String get periodYear => '年';

  @override
  String get periodOther => '期間';

  @override
  String get currentPlan => '現在のプラン';

  @override
  String get billingStatus => '請求状態';

  @override
  String get selectedOffer => '選択中のオファー';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'ストア同期';

  @override
  String get product => '商品';

  @override
  String get profileId => 'プロフィールID';

  @override
  String get customerId => '顧客ID';

  @override
  String get currentProductValue => '現在の商品値';

  @override
  String get accountBenefitGeneration => 'テキスト、PDF、画像、音声、YouTubeソースからノートを生成';

  @override
  String get accountBenefitReview => 'フラッシュカード、クイズ、間隔反復キューで復習';

  @override
  String get accountBenefitProgress => '学習活動、連続記録、トピック進捗を追跡';

  @override
  String get accountBenefitOrganize => 'ノートをフォルダに整理し、後で編集';

  @override
  String get openPremiumPlans => 'Premiumプランを見る';

  @override
  String get restorePurchasesCta => '購入を復元';

  @override
  String get faqCreateNoteQuestion => '新しいノートはどうやって作りますか？';

  @override
  String get faqCreateNoteAnswer => '下部の + ボタンを使い、「ノートを作成」を選択してください。';

  @override
  String get faqRestoreQuestion => '購入はどうやって復元できますか？';

  @override
  String get faqRestoreAnswer => 'アカウント状態を開き、「購入を復元」をタップしてプランを同期してください。';

  @override
  String get faqChangeLanguageQuestion => 'アプリの言語は変更できますか？';

  @override
  String get faqChangeLanguageAnswer => 'はい。プロフィール > 設定 > 言語を変更 に進み、保存してください。';

  @override
  String get faqContactSupportQuestion => 'サポートにはどうやって連絡しますか？';

  @override
  String get faqContactSupportAnswer => '下の「サポートに連絡」カードからメールを送ってください。';

  @override
  String get contactSupport => 'サポートに連絡';

  @override
  String get sendEmail => 'メールを送る';

  @override
  String get reportBug => '不具合を報告';

  @override
  String get bugDescriptionHint => '起きたことを説明してください...';

  @override
  String get bugReportDraftOpened => '不具合報告の下書きを開きました';

  @override
  String get submit => '送信';

  @override
  String get shareAppDescription => 'ノート、クイズ、AI学習ツールで、より速く学べます。';

  @override
  String get linkCopied => 'リンクをコピーしました';

  @override
  String get copyLink => 'リンクをコピー';

  @override
  String get share => '共有';

  @override
  String get rateExperienceQuestion => '使い心地はいかがでしたか？';

  @override
  String get rateExperienceHelper => 'あなたの評価は、改善とより多くの学習者への提供に役立ちます。';

  @override
  String get tapToRate => 'タップして評価';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 を選択済み';
  }

  @override
  String get rateOnStore => 'ストアで評価';

  @override
  String get sendFeedback => 'フィードバックを送信';

  @override
  String feedbackSubject(Object rating) {
    return 'Feynman AI フィードバック ($rating)';
  }

  @override
  String get feedbackBody => 'Feynman AI についてフィードバックを共有したいです。';

  @override
  String get cannotBeUndone => 'この操作は元に戻せません';

  @override
  String get deleteAccountWarning => 'ノート、進捗、アカウントデータは完全に削除されます。';

  @override
  String get delete => '削除';

  @override
  String get deletionRequestDraftOpened => '削除依頼メールの下書きを開きました';

  @override
  String get dangerZone => '危険ゾーン';

  @override
  String get deletingRemovesTitle => 'アカウントを削除すると、次のデータが完全に削除されます:';

  @override
  String get dangerItemNotes => 'すべてのノートと作成コンテンツ';

  @override
  String get dangerItemProgress => '学習履歴と進捗';

  @override
  String get dangerItemSubscription => 'サブスクリプションとプロフィール設定';

  @override
  String get typeDeleteToContinue => '続行するには DELETE と入力してください';

  @override
  String get appVersion => 'アプリバージョン';

  @override
  String get buildNumber => 'ビルド番号';

  @override
  String get releaseChannel => 'リリースチャンネル';

  @override
  String get stable => '安定版';

  @override
  String get changelogPreview => '変更履歴プレビュー';

  @override
  String get changelogLineOne => '新しいプロフィール設定体験';

  @override
  String get changelogLineTwo => 'paywall遷移の改善';

  @override
  String get changelogLineThree => 'パフォーマンス修正とビジュアル改善';

  @override
  String get noUpdatesAvailable => '利用可能な更新はありません';

  @override
  String get checkForUpdates => '更新を確認';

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
  String get flashcardsSwipeHint => '????????????????????????????????????';

  @override
  String get studyPrevious => '??';

  @override
  String get studyNext => '??';

  @override
  String get studyShowAnswer => '?????';

  @override
  String get studyHideAnswer => '?????';

  @override
  String get studyPromptLabel => '??';

  @override
  String get studyAnswerLabel => '??';

  @override
  String get studyHintLabel => '???';

  @override
  String get studySourceSnippetLabel => '????';

  @override
  String get studyThinkFirst => '?????';

  @override
  String get studyRecallComplete => '????';

  @override
  String get flashcardsLoadErrorTitle => '???????????????????';

  @override
  String get flashcardsEmptyTitle => '????????????????';

  @override
  String get flashcardsEmptyMessage =>
      '???????????????????????????????????????';

  @override
  String studyCardProgress(int current, int total) {
    return '$total??$current??';
  }

  @override
  String studyQuestionsCount(int count) {
    return '$count?';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count???';
  }

  @override
  String get quizLoadErrorTitle => '??????????????';

  @override
  String get quizEmptyTitle => '?????????????';

  @override
  String get quizEmptyMessage => '???????????????????????????????????????';

  @override
  String get studyCurrentStatus => '??';

  @override
  String get studyCompletedStatus => '??';

  @override
  String get studyUpNextStatus => '?';

  @override
  String get studyCorrectStatus => '??';

  @override
  String get studyReviewStatus => '??';

  @override
  String get studyContinue => '???';

  @override
  String get studyFinish => '??';

  @override
  String studyQuestionNumber(int number) {
    return '?? $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return '$total??$current??';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total???????????$correct????';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$title???? $percentage%';
  }

  @override
  String get quizCompletionFootnote =>
      '???????????????????????????????????????';
}
