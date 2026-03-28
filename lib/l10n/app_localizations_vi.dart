// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get back => 'Quay lại';

  @override
  String get cancel => 'Hủy bỏ';

  @override
  String get close => 'Đóng';

  @override
  String get restore => 'Khôi phục';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get save => 'Cứu';

  @override
  String get start => 'Bắt đầu';

  @override
  String get pause => 'Tạm dừng';

  @override
  String get review => 'Ôn tập';

  @override
  String get today => 'Hôm nay';

  @override
  String get overdue => 'Quá hạn';

  @override
  String get free => 'Miễn phí';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Đã kết nối';

  @override
  String get englishOnlyNotice =>
      'Văn bản pháp lý này hiện chỉ có sẵn bằng tiếng Anh.';

  @override
  String get openInBrowser => 'Mở trong trình duyệt';

  @override
  String hiName(Object name) {
    return 'Xin chào, $name!';
  }

  @override
  String get guestUser => 'Người dùng khách';

  @override
  String get backToSchool => 'Trở lại trường học';

  @override
  String get sale50Off => 'Giảm giá 50%';

  @override
  String get getNow => 'Nhận ngay';

  @override
  String get startLearning => 'Bắt đầu\nHọc';

  @override
  String get createNotes => 'Tạo ghi chú';

  @override
  String get createNotesDescription =>
      'Tạo ghi chú, câu đố, thẻ ghi nhớ và nhiều thứ khác để giúp bạn học nhanh hơn.';

  @override
  String get createQuiz => 'Tạo câu đố';

  @override
  String get createQuizStarted => 'Đã bắt đầu tạo bài kiểm tra';

  @override
  String get backToHome => 'Quay lại trang chủ';

  @override
  String get myLibrary => 'Thư viện của tôi';

  @override
  String get allNotes => 'Tất cả ghi chú';

  @override
  String get settings => 'Cài đặt';

  @override
  String get changeLanguage => 'Thay đổi ngôn ngữ';

  @override
  String get changeLanguageHelper =>
      'Thay đổi ngôn ngữ được sử dụng trong ứng dụng';

  @override
  String get homeTab => 'Trang chủ';

  @override
  String get libraryTab => 'Thư viện';

  @override
  String get progressTab => 'Tiến triển';

  @override
  String get profileTab => 'Hồ sơ';

  @override
  String get welcomeTo => 'Chào mừng đến với';

  @override
  String get appTaglineTitle => '\"Kỹ thuật Feynman\"';

  @override
  String get appTaglineSubtitle => '\"Giải thích mọi thứ như thể tôi 5 tuổi\"';

  @override
  String get signInWithGoogle => 'Đăng nhập bằng Google';

  @override
  String get skipForNow => 'Bỏ qua bây giờ';

  @override
  String get accountSecure => 'Tài khoản của bạn được an toàn';

  @override
  String get byContinuingAgree =>
      'Bằng cách tiếp tục, bạn đồng ý với chúng tôi';

  @override
  String get andWord => 'Và';

  @override
  String get googleSignInCancelled => 'Đăng nhập bằng Google đã bị hủy.';

  @override
  String googleSignInFailed(Object error) {
    return 'Đăng nhập bằng Google không thành công: $error';
  }

  @override
  String get googleSignOutFailed =>
      'Đăng xuất không thành công. Vui lòng thử lại.';

  @override
  String get connecting => 'Đang kết nối...';

  @override
  String get syncYourProfileHint =>
      'Đăng nhập bằng Google để đồng bộ hóa hồ sơ của bạn';

  @override
  String get logoutQuestion => 'Đăng xuất?';

  @override
  String get logoutPrompt => 'Bạn sẽ cần phải đăng nhập lại.';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get joinDateUnavailable => 'Ngày tham gia không có sẵn';

  @override
  String joinedOn(Object date) {
    return 'Đã tham gia $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase chưa được định cấu hình. Thêm google-services.json vào android/app.';

  @override
  String get accountStatus => 'Trạng thái tài khoản';

  @override
  String get version => 'Phiên bản';

  @override
  String get goalsAndStreak => 'Bàn thắng & chuỗi trận';

  @override
  String get rateFeynmanAi => 'Đánh giá Feynman AI 5 sao';

  @override
  String get shareFeynmanAi => 'Chia sẻ Feynman AI';

  @override
  String get getHelp => 'Nhận trợ giúp';

  @override
  String get privacyPolicy => 'Chính sách bảo mật';

  @override
  String get termsOfService => 'Điều khoản dịch vụ';

  @override
  String get superDangerZone => 'Khu vực siêu nguy hiểm';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get searchNotesHint => 'Tìm kiếm ghi chú, tóm tắt hoặc nguồn...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" đã xóa';
  }

  @override
  String get noMatchesFound => 'Không tìm thấy kết quả phù hợp';

  @override
  String get noNotesYet => 'Chưa có ghi chú nào';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Hãy thử từ khóa khác cho \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Tạo ghi chú từ nút + để xem chúng ở đây.';

  @override
  String get note => 'Ghi chú';

  @override
  String get backToLibrary => 'Quay lại Thư viện';

  @override
  String get notePreviewPlaceholder =>
      'Đây là khu vực xem trước ghi chú của bạn. Tiếp theo, bạn có thể kết nối màn hình này với mô hình nội dung được tạo của mình.';

  @override
  String get progressTitle => 'Tiến triển';

  @override
  String get last7Days => '7 ngày qua';

  @override
  String get streakLabel => 'Vệt';

  @override
  String get studyTimeLabel => 'Thời gian học';

  @override
  String get notesCreatedLabel => 'Ghi chú đã tạo';

  @override
  String get avgQuizScoreLabel => 'Điểm kiểm tra trung bình';

  @override
  String get metricTime => 'Thời gian';

  @override
  String get metricNotes => 'Ghi chú';

  @override
  String get metricQuizzes => 'Câu đố';

  @override
  String get metricFlashcards => 'Thẻ ghi nhớ';

  @override
  String get metricStudyTimeLegend => 'Thời gian học';

  @override
  String get metricNotesLegend => 'Đã tạo ghi chú';

  @override
  String get metricQuizzesLegend => 'Câu đố đã hoàn thành';

  @override
  String get metricFlashcardsLegend => 'Flashcards đã được xem xét';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Tổng cộng: $total $unit';
  }

  @override
  String get weeklyActivity => 'Hoạt động hàng tuần';

  @override
  String get less => 'Ít hơn';

  @override
  String get more => 'Hơn';

  @override
  String get topics => 'chủ đề';

  @override
  String get topicsEmpty =>
      'Các chủ đề hàng đầu xuất hiện sau khi bạn tạo ghi chú và hoàn thành một số bài đánh giá.';

  @override
  String get todaysReview => 'Bài đánh giá hôm nay';

  @override
  String get allCaughtUpToday =>
      'Tất cả đã bắt kịp cho ngày hôm nay. Làm tốt lắm!';

  @override
  String get insights => 'Thông tin chi tiết';

  @override
  String get insightsEmpty =>
      'Thông tin chi tiết sẽ cập nhật sau khi bạn tạo ghi chú, làm bài kiểm tra và xem lại thẻ.';

  @override
  String get dayStreak => 'vệt ngày';

  @override
  String get openStreakDetails => 'Chi tiết vệt mở';

  @override
  String get quickAddMinutes => 'Thêm phút nhanh chóng';

  @override
  String get todaySection => 'Hôm nay';

  @override
  String get weeklyGoal => 'Mục tiêu hàng tuần';

  @override
  String get activeDays => 'Ngày hoạt động';

  @override
  String get weeklyTarget => 'Mục tiêu hàng tuần';

  @override
  String get weeklyGoalCompletedMessage =>
      'Mục tiêu hàng tuần đã hoàn thành. Tiếp tục xếp chồng ngày hoạt động.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    return 'Hãy học thêm $count ngày trong tuần này để đạt mục tiêu.';
  }

  @override
  String get goalSettings => 'Cài đặt mục tiêu';

  @override
  String get dailyGoal => 'Mục tiêu hàng ngày';

  @override
  String get weeklyGoalSetting => 'Mục tiêu hàng tuần';

  @override
  String get saveGoals => 'Lưu mục tiêu';

  @override
  String get badges => 'Huy hiệu';

  @override
  String get reminder => 'Lời nhắc nhở';

  @override
  String reminderTime(Object time) {
    return 'Thời gian nhắc nhở: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Hoàn thành mục tiêu ngày hôm nay để duy trì chuỗi thành tích của bạn.';

  @override
  String get startStudySession => 'Bắt đầu buổi học';

  @override
  String get addMinutes => 'Thêm phút';

  @override
  String get bestStreak => 'Chuỗi tốt nhất';

  @override
  String get focusSession => 'Phiên tập trung';

  @override
  String get stopAndSave => 'Dừng & Lưu';

  @override
  String streakExtendedHours(int count) {
    return 'Bạn đã nối dài chuỗi ngày với $count giờ còn lại trong hôm nay. Làm tốt lắm!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    return 'Hôm nay còn $count giờ.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Học thêm $count phút hôm nay để giữ chuỗi ngày của bạn.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return 'Thêm $count phút để tiếp tục.';
  }

  @override
  String streakProtectMessage(int count) {
    return 'Bắt đầu hôm nay để giữ chuỗi $count ngày của bạn.';
  }

  @override
  String get streakStartNewMessage =>
      'Hãy hoàn thành mục tiêu của bạn ngay hôm nay để bắt đầu một chuỗi mới.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal phút';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal phút hôm nay';
  }

  @override
  String get restoringPurchases => 'Khôi phục giao dịch mua';

  @override
  String get processingPurchase => 'Xử lý mua hàng';

  @override
  String get loadingOffers => 'Đang tải ưu đãi';

  @override
  String get premiumActiveLabel => 'Premium đang hoạt động';

  @override
  String get previewPremium => 'Xem trước Premium';

  @override
  String get startPremium => 'Bắt đầu Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'Tùy chọn ưu đãi đã chọn: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Tích hợp thanh toán: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Trạng thái đăng ký';

  @override
  String activeProductLabel(Object id) {
    return 'Sản phẩm đang hoạt động: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Sự cố về tường phí: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Chế độ xem trước thích ứng đang hoạt động. Thêm ADAPTY_PUBLIC_SDK_KEY để chuyển màn hình này sang mua hàng tại cửa hàng trực tiếp.';

  @override
  String get billingLoadingMessage =>
      'Thích ứng được kết nối. Sản phẩm của cửa hàng đang tải cho vị trí này.';

  @override
  String get billingErrorMessage =>
      'Adapty đã được kết nối nhưng vị trí tường phí không thể tải. Giữ màn hình này ở chế độ xem trước cho đến khi cấu hình trang tổng quan được sửa.';

  @override
  String get billingReadyMessage =>
      'Thích ứng được kết nối. Giá, quy trình mua hàng và khôi phục hiện sử dụng các sản phẩm của cửa hàng từ vị trí hiện tại.';

  @override
  String get weeklyPlanTitle => 'Hằng tuần';

  @override
  String get weeklyPlanSubtitle =>
      'Quyền truy cập linh hoạt cho giai đoạn ôn thi cao điểm';

  @override
  String get yearlyPlanTitle => 'Hằng năm';

  @override
  String get yearlyPlanSubtitle =>
      'Giá trị tốt nhất cho việc học đều đặn mỗi ngày';

  @override
  String get monthlyPlanTitle => 'Hằng tháng';

  @override
  String get monthlyPlanSubtitle =>
      'Lựa chọn cân bằng cho các chu kỳ học ngắn hơn';

  @override
  String get previewOnly => 'Chỉ xem trước';

  @override
  String get bestOffer => 'ƯU ĐÃI TỐT NHẤT';

  @override
  String get popular => 'PHỔ BIẾN';

  @override
  String get purchasesRestored => 'Đã khôi phục giao dịch mua thành công.';

  @override
  String get noActivePurchasesToRestore =>
      'Không tìm thấy hoạt động mua hàng nào để khôi phục.';

  @override
  String get purchaseCancelled => 'Giao dịch mua đã bị hủy.';

  @override
  String get purchasePending => 'Việc mua hàng đang chờ xác nhận.';

  @override
  String get premiumAccessUpdated =>
      'Đã cập nhật thành công quyền truy cập cao cấp.';

  @override
  String purchaseFailed(Object error) {
    return 'Mua hàng không thành công: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Khôi phục không thành công: $error';
  }

  @override
  String get adaptyNotConfigured => 'Tính thích ứng chưa được định cấu hình';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Đã kết nối thích ứng, không có tường phí';

  @override
  String get syncingStoreProducts => 'Đồng bộ hóa sản phẩm cửa hàng';

  @override
  String get adaptyConnected => 'Đã kết nối thích ứng';

  @override
  String get adaptyConnectedNoProducts =>
      'Đã kết nối thích ứng, không có sản phẩm nào được tải';

  @override
  String get pricingNotOpenedYet => 'Giá chưa được mở';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Lần thanh toán cuối cùng: $value';
  }

  @override
  String get noRestoreRequestYet => 'Chưa có yêu cầu khôi phục nào được gửi';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Yêu cầu khôi phục lần cuối: $value';
  }

  @override
  String get noPremiumEntitlement =>
      'Không có quyền hưởng phí bảo hiểm đang hoạt động';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium hoạt động đến $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium đang hoạt động. Tất cả chế độ tạo đã được mở khóa.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'Gói miễn phí bao gồm $limit lần tạo ghi chú từ văn bản/hình ảnh mỗi ngày. Tạo từ âm thanh, YouTube và PDF cần Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'Tài khoản này có thể tạo ghi chú không giới hạn.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label là tính năng Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label chỉ có trên Premium. Nâng cấp để mở khóa tạo ghi chú từ PDF, YouTube và âm thanh.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'Đã đạt giới hạn miễn phí hằng ngày';

  @override
  String get dailyFreeLimitReachedMessage =>
      'Gói miễn phí bao gồm 2 lần tạo ghi chú từ văn bản/hình ảnh mỗi ngày. Nâng cấp để tiếp tục không giới hạn.';

  @override
  String get generationAvailableTitle => 'Có thể tạo';

  @override
  String generationAvailableMessage(int count) {
    return 'Gói miễn phí còn $count lần tạo văn bản/hình ảnh hôm nay.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Gói miễn phí: còn $remaining/$limit lần tạo văn bản/hình ảnh hôm nay.';
  }

  @override
  String get createSheetTitle => 'Tạo ghi chú/Trò chơi/Học tập';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Ghi âm';

  @override
  String get recordAudioSubtitle => 'Tạo ghi chú từ bất kỳ bản ghi âm nào';

  @override
  String get uploadAudio => 'Tải lên âm thanh';

  @override
  String get uploadAudioSubtitle => 'Tải tệp âm thanh lên để tạo chủ đề';

  @override
  String get captureTextOrImage => 'Chụp văn bản hoặc hình ảnh';

  @override
  String get captureTextOrImageSubtitle =>
      'Chụp bất kỳ nội dung nào để tạo chủ đề';

  @override
  String get youtubeVideo => 'Video YouTube';

  @override
  String get youtubeSubtitle => 'Nhập liên kết video YouTube để tạo chủ đề';

  @override
  String get pdfBookOrDocument => 'Sách hoặc tài liệu PDF';

  @override
  String get pdfSubtitle => 'Tải tài liệu PDF lên để tạo chủ đề';

  @override
  String get customText => 'Văn bản tùy chỉnh';

  @override
  String get customTextSubtitle => 'Nhập văn bản tùy chỉnh để tạo chủ đề';

  @override
  String get topicGenerateLanguage => 'Ngôn ngữ tạo chủ đề';

  @override
  String get autoDetectLanguage => 'Tự động phát hiện';

  @override
  String get generateTopic => 'Tạo chủ đề';

  @override
  String get generating => 'Đang tạo...';

  @override
  String get generatingNotes => 'Đang tạo ghi chú...';

  @override
  String get generatedTopic => 'Chủ đề đã tạo';

  @override
  String get keyPoints => 'Điểm mấu chốt';

  @override
  String get sourceMetadata => 'Siêu dữ liệu nguồn';

  @override
  String get sourceReferences => 'Tài liệu tham chiếu nguồn';

  @override
  String get clipboardEmpty => 'Bảng tạm trống';

  @override
  String get pasteText => 'Dán văn bản';

  @override
  String get enterYourText => 'Nhập văn bản của bạn';

  @override
  String get typeOrPasteTextHere => 'Nhập hoặc dán văn bản của bạn vào đây...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Vui lòng nhập ít nhất $min ký tự ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Nhấn để tải PDF lên';

  @override
  String get supportedPdfFormats => '(Định dạng hỗ trợ: pdf, tối đa 30MB)';

  @override
  String get changeFile => 'Thay đổi tập tin';

  @override
  String get validPdfFileError => 'Vui lòng chọn một tệp PDF hợp lệ';

  @override
  String get pdfTooLargeError => 'PDF phải có dung lượng 30MB hoặc nhỏ hơn';

  @override
  String get pressToUploadAudio => 'Nhấn để tải âm thanh lên';

  @override
  String get uploading => 'Đang tải lên...';

  @override
  String get supportedAudioFormats =>
      '(Định dạng hỗ trợ: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Đã tải lên âm thanh';

  @override
  String get preview => 'Xem trước';

  @override
  String durationLabel(Object value) {
    return 'Thời lượng: $value';
  }

  @override
  String get transcriptionTitle => 'Phiên âm';

  @override
  String get uploadAudioStatusIdle =>
      'Tải tệp âm thanh lên để chuyển thành ghi chú.';

  @override
  String get audioSelectedReady => 'Đã chọn tệp âm thanh. Sẵn sàng chuyển lời.';

  @override
  String get widgetTestAudioSelected => 'Đã chọn âm thanh kiểm tra widget.';

  @override
  String get audioUploadFailed =>
      'Tải lên âm thanh không thành công. Vui lòng thử lại.';

  @override
  String get downloadingSpeechModel =>
      'Đang tải mô hình giọng nói trên thiết bị...';

  @override
  String get transcribingAudioOnDevice =>
      'Đang chuyển âm thanh thành văn bản trên thiết bị này...';

  @override
  String get transcriptionReady => 'Bản chép lời đã sẵn sàng.';

  @override
  String get transcribingAudio => 'Đang chuyển âm thanh thành văn bản...';

  @override
  String get generateFromYoutube => 'Tạo từ YouTube';

  @override
  String get youtubeDescription =>
      'Dán URL bài giảng, hướng dẫn hoặc video ngắn và tạo bản tóm tắt sẵn sàng thành ghi chú.';

  @override
  String get enterYoutubeUrl => 'Nhập URL YouTube';

  @override
  String get pasteLink => 'Dán liên kết';

  @override
  String get openYoutubeApp => 'Mở ứng dụng YouTube';

  @override
  String get validYoutubeUrlError => 'Vui lòng nhập URL YouTube hợp lệ';

  @override
  String get transcriptUnavailableForVideo => 'Video này chưa có bản chép lời.';

  @override
  String get videoAnalysisFailed =>
      'Phân tích video thất bại. Vui lòng thử lại.';

  @override
  String get analyzingVideo => 'Đang phân tích video...';

  @override
  String get relativeJustNow => 'ngay bây giờ';

  @override
  String relativeMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String get relativeOneDayAgo => '1 ngày trước';

  @override
  String relativeDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String lastUpdated(Object date) {
    return 'Cập nhật lần cuối: $date';
  }

  @override
  String get daysShortUnit => 'ng';

  @override
  String get minutesShortUnit => 'tôi';

  @override
  String get notesUnit => 'ghi chú';

  @override
  String get quizzesUnit => 'câu đố';

  @override
  String get cardsUnit => 'thẻ';

  @override
  String dayCountLabel(int count) {
    return '$count ngày';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count phút';
  }

  @override
  String characterCount(int count) {
    return '$count ký tự';
  }

  @override
  String get notNow => 'Không phải bây giờ';

  @override
  String get viewPremium => 'Xem cao cấp';

  @override
  String get recordTapMicToStart => 'Nhấn micro để bắt đầu ghi âm';

  @override
  String get speechRecognitionUnavailableDevice =>
      'Nhận dạng giọng nói không khả dụng trên thiết bị này.';

  @override
  String get microphoneAccessInitFailed =>
      'Không thể khởi tạo quyền truy cập micro.';

  @override
  String get speechRecognitionUnavailable =>
      'Nhận dạng giọng nói không khả dụng.';

  @override
  String get listening => 'Đang nghe...';

  @override
  String get transcriptReadyToGenerate => 'Bản chép lời đã sẵn sàng để tạo.';

  @override
  String get couldNotStartSpeechRecognition =>
      'Không thể bắt đầu nhận dạng giọng nói.';

  @override
  String get recording => 'Đang ghi...';

  @override
  String get recordingStoppedNoSpeech =>
      'Đã dừng ghi. Chưa phát hiện thấy giọng nói nào.';

  @override
  String get recordSpeechFirst =>
      'Hãy ghi âm giọng nói trước để chúng tôi có thể chép lời.';

  @override
  String get noteGenerationFailed => 'Tạo ghi chú thất bại. Vui lòng thử lại.';

  @override
  String get liveTranscriptPlaceholder =>
      'Bản ghi trực tiếp sẽ xuất hiện ở đây trong khi bạn nói.';

  @override
  String get generateNote => 'Tạo ghi chú';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Đã chụp được hình ảnh dự phòng kiểm tra tiện ích.';

  @override
  String get widgetTestImageCaptured => 'Đã chụp ảnh thử nghiệm widget';

  @override
  String get imageCapturedNoOcr =>
      'Đã chụp hình. OCR chưa phát hiện được văn bản.';

  @override
  String get imageCapturedExtracted =>
      'Đã chụp hình và trích xuất văn bản thành công.';

  @override
  String get noTextDetectedManualEntry =>
      'Không phát hiện văn bản. Bạn có thể nhập hoặc dán văn bản thủ công.';

  @override
  String get textExtractedFromImage => 'Đã trích xuất văn bản từ hình ảnh.';

  @override
  String get imageCaptureFailed =>
      'Chụp ảnh hoặc OCR thất bại. Vui lòng thử lại.';

  @override
  String get sampleTextPasted => 'Đã dán văn bản mẫu';

  @override
  String get captureOrEnterTextFirst => 'Hãy chụp hình hoặc nhập văn bản trước';

  @override
  String get scanning => 'Đang quét...';

  @override
  String get captureImage => 'Chụp ảnh';

  @override
  String get capturedImage => 'Ảnh đã chụp';

  @override
  String get pasteOrTypeTextHere => 'Dán hoặc nhập văn bản vào đây...';

  @override
  String get pdfSelected => 'Đã chọn PDF';

  @override
  String get choosePdfFirst => 'Vui lòng chọn PDF trước';

  @override
  String get choosePdf => 'Chọn PDF';

  @override
  String get noPdfSelected => 'Chưa chọn PDF';

  @override
  String estimatedPages(int count) {
    return 'Số trang ước tính: $count';
  }

  @override
  String get masteryLockedIn => 'Đã nắm vững';

  @override
  String get masteryOnTrack => 'Đúng tiến độ';

  @override
  String get masteryInProgress => 'Đang tiến triển';

  @override
  String get masteryNeedsFocus => 'Cần tập trung thêm';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    return '$count thẻ quá hạn đang làm chậm khả năng ghi nhớ.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'Động lực tăng $points điểm trong tuần qua.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'Mức độ thành thạo giảm $points điểm trong tuần này.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    return 'Hôm nay có $count thẻ đến hạn. Hãy giữ chuỗi ngày tiếp tục.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Điểm quiz trung bình $quiz% và mức nhớ lại $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Điểm quiz trung bình $score% trong các lần gần đây.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Tỷ lệ nhớ lại $recall% với mức độ thành thạo $mastery%.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Chủ đề mới. Hãy xây vòng ôn tập đầu tiên.';

  @override
  String get insightStartHere => 'Bắt đầu ở đây';

  @override
  String get insightCreateFirstNote => 'Tạo ghi chú đầu tiên của bạn';

  @override
  String get insightUnlockAfterFirstSession =>
      'Thông tin chi tiết sẽ mở khóa sau buổi học đầu tiên.';

  @override
  String get insightBestDay => 'Ngày tốt nhất';

  @override
  String get insightPeakTime => 'Giờ cao điểm';

  @override
  String get insightStrongestTopic => 'Chủ đề mạnh nhất';

  @override
  String get insightFocusNext => 'Tập trung tiếp theo';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'Trung bình $minutes phút khi bạn học vào $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'Bạn học đều đặn nhất vào $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return 'Bạn ghi nhận $minutes phút trong khung giờ hiệu quả nhất.';
  }

  @override
  String get insightPeakTimeActions =>
      'Phần lớn hoạt động học tập của bạn diễn ra trong khung giờ này.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return 'Mức độ thành thạo $mastery% và không có thẻ quá hạn.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    return 'Mức độ thành thạo $mastery%, nhưng vẫn còn $count thẻ quá hạn.';
  }

  @override
  String get insightStayConsistent => 'Duy trì đều đặn';

  @override
  String get insightNoUrgentReviewPressure =>
      'Hiện không có áp lực ôn tập khẩn cấp.';

  @override
  String insightFocusOverdueBlocking(int count) {
    return '$count thẻ quá hạn đang cản trở khả năng ghi nhớ.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    return '$count thẻ đến hạn và mức độ thành thạo là $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Buổi sáng';

  @override
  String get timeWindowAfternoon => 'Buổi chiều';

  @override
  String get timeWindowEvening => 'Buổi tối';

  @override
  String get timeWindowLateNight => 'Đêm muộn';

  @override
  String get badgeUnlocked => 'Đã mở khóa';

  @override
  String badgeDaysToUnlock(int count) {
    return 'Còn $count ngày để mở khóa';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    return 'Còn $count tuần để mở khóa';
  }

  @override
  String get badgeTitleStreak3 => 'Chuỗi 3 ngày';

  @override
  String get badgeRuleStreak3 => 'Đạt chuỗi 3 ngày';

  @override
  String get badgeTitleStreak7 => 'Chuỗi 7 ngày';

  @override
  String get badgeRuleStreak7 => 'Đạt chuỗi 7 ngày';

  @override
  String get badgeTitleStreak14 => 'Chuỗi 14 ngày';

  @override
  String get badgeRuleStreak14 => 'Đạt chuỗi 14 ngày';

  @override
  String get badgeTitleStreak30 => 'Chuỗi 30 ngày';

  @override
  String get badgeRuleStreak30 => 'Đạt chuỗi 30 ngày';

  @override
  String get badgeTitleStreak60 => 'Chuỗi 60 ngày';

  @override
  String get badgeRuleStreak60 => 'Đạt chuỗi 60 ngày';

  @override
  String get badgeTitleStreak100 => 'Chuỗi 100 ngày';

  @override
  String get badgeRuleStreak100 => 'Đạt chuỗi 100 ngày';

  @override
  String get badgeTitleWeekly1 => 'Người chiến thắng tuần';

  @override
  String get badgeRuleWeekly1 => 'Đạt mục tiêu tuần một lần';

  @override
  String get badgeTitleWeekly4 => 'Đà trong tháng';

  @override
  String get badgeRuleWeekly4 => 'Đạt mục tiêu tuần trong 4 tuần';

  @override
  String get badgeTitleDaily7 => 'Mỗi ngày 7';

  @override
  String get badgeRuleDaily7 => 'Đạt mục tiêu hằng ngày 7 lần';

  @override
  String get badgeTitleDaily30 => 'Mỗi ngày 30';

  @override
  String get badgeRuleDaily30 => 'Đạt mục tiêu hằng ngày 30 lần';

  @override
  String get storeProductManagedByAdapty =>
      'Lưu trữ sản phẩm được quản lý bởi vị trí Thích ứng';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Thích ứng không được cấu hình. Vượt qua ADAPTY_PUBLIC_SDK_KEY để cho phép mua hàng.';

  @override
  String get offerUnavailableMessage =>
      'Ưu đãi này không có sẵn trong Adapty cho ứng dụng hiện tại.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Thích ứng không được cấu hình. Vượt qua ADAPTY_PUBLIC_SDK_KEY để kích hoạt khôi phục.';

  @override
  String get oneTimePurchase => 'Mua một lần';

  @override
  String renewsEvery(Object period) {
    return 'Gia hạn mỗi $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Dùng thử miễn phí: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Có sẵn bản dùng thử miễn phí';

  @override
  String introOfferFrom(Object price) {
    return 'Ưu đãi giới thiệu từ $price';
  }

  @override
  String get introOfferAvailable => 'Ưu đãi giới thiệu có sẵn';

  @override
  String get specialOfferAvailable => 'Ưu đãi đặc biệt có sẵn';

  @override
  String get periodDay => 'ngày';

  @override
  String get periodWeek => 'tuần';

  @override
  String get periodMonth => 'tháng';

  @override
  String get periodYear => 'năm';

  @override
  String get periodOther => 'Giai đoạn';

  @override
  String get currentPlan => 'Gói hiện tại';

  @override
  String get billingStatus => 'Trạng thái thanh toán';

  @override
  String get selectedOffer => 'Ưu đãi đã chọn';

  @override
  String get checkout => 'Thanh toán';

  @override
  String get storeSync => 'Đồng bộ hóa cửa hàng';

  @override
  String get product => 'Sản phẩm';

  @override
  String get profileId => 'Mã hồ sơ';

  @override
  String get customerId => 'Mã khách hàng';

  @override
  String get currentProductValue => 'Giá trị sản phẩm hiện tại';

  @override
  String get accountBenefitGeneration =>
      'Tạo ghi chú từ các nguồn văn bản, PDF, hình ảnh, âm thanh và YouTube';

  @override
  String get accountBenefitReview =>
      'Ôn tập bằng thẻ ghi chú, câu đố và hàng lặp lại cách đều nhau';

  @override
  String get accountBenefitProgress =>
      'Theo dõi hoạt động học tập, chuỗi và tiến độ chủ đề';

  @override
  String get accountBenefitOrganize =>
      'Sắp xếp ghi chú vào các thư mục và chỉnh sửa chúng sau này';

  @override
  String get openPremiumPlans => 'Gói cao cấp mở';

  @override
  String get restorePurchasesCta => 'Khôi phục mua hàng';

  @override
  String get faqCreateNoteQuestion => 'Làm cách nào để tạo ghi chú mới?';

  @override
  String get faqCreateNoteAnswer =>
      'Sử dụng nút + ở thanh công cụ dưới cùng và chọn Tạo ghi chú.';

  @override
  String get faqRestoreQuestion =>
      'Làm cách nào tôi có thể khôi phục giao dịch mua hàng?';

  @override
  String get faqRestoreAnswer =>
      'Mở Trạng thái tài khoản và nhấn Khôi phục giao dịch mua để đồng bộ hóa gói của bạn.';

  @override
  String get faqChangeLanguageQuestion =>
      'Tôi có thể thay đổi ngôn ngữ ứng dụng không?';

  @override
  String get faqChangeLanguageAnswer =>
      'Đúng. Đi tới Hồ sơ > Cài đặt > Thay đổi ngôn ngữ và lưu.';

  @override
  String get faqContactSupportQuestion =>
      'Làm cách nào để liên hệ với bộ phận hỗ trợ?';

  @override
  String get faqContactSupportAnswer =>
      'Sử dụng thẻ Liên hệ Hỗ trợ bên dưới để gửi email cho chúng tôi.';

  @override
  String get contactSupport => 'Liên hệ hỗ trợ';

  @override
  String get sendEmail => 'Gửi email';

  @override
  String get reportBug => 'Báo cáo lỗi';

  @override
  String get bugDescriptionHint => 'Hãy mô tả những gì đã xảy ra...';

  @override
  String get bugReportDraftOpened => 'Đã mở bản nháp báo cáo lỗi';

  @override
  String get submit => 'Nộp';

  @override
  String get shareAppDescription =>
      'Học nhanh hơn với các ghi chú, câu đố và công cụ học tập được hỗ trợ bởi AI.';

  @override
  String get linkCopied => 'Đã sao chép liên kết';

  @override
  String get copyLink => 'Sao chép liên kết';

  @override
  String get share => 'Chia sẻ';

  @override
  String get rateExperienceQuestion => 'Trải nghiệm của bạn thế nào?';

  @override
  String get rateExperienceHelper =>
      'Đánh giá của bạn giúp chúng tôi cải thiện và tiếp cận nhiều sinh viên hơn.';

  @override
  String get tapToRate => 'Nhấn để xếp hạng';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 đã chọn';
  }

  @override
  String get rateOnStore => 'Đánh giá trên cửa hàng';

  @override
  String get sendFeedback => 'Gửi phản hồi';

  @override
  String feedbackSubject(Object rating) {
    return 'Phản hồi AI của Feynman ($rating)';
  }

  @override
  String get feedbackBody => 'Tôi muốn chia sẻ phản hồi về Feynman AI.';

  @override
  String get cannotBeUndone => 'Việc này không thể hoàn tác được';

  @override
  String get deleteAccountWarning =>
      'Ghi chú, tiến trình và dữ liệu tài khoản của bạn sẽ bị xóa vĩnh viễn.';

  @override
  String get delete => 'Xóa bỏ';

  @override
  String get deletionRequestDraftOpened => 'Đã mở bản nháp email yêu cầu xóa';

  @override
  String get dangerZone => 'Vùng nguy hiểm';

  @override
  String get deletingRemovesTitle => 'Xóa tài khoản của bạn sẽ xóa vĩnh viễn:';

  @override
  String get dangerItemNotes => 'Tất cả ghi chú và nội dung được tạo';

  @override
  String get dangerItemProgress => 'Lịch sử học tập và tiến bộ';

  @override
  String get dangerItemSubscription => 'Tùy chọn đăng ký và hồ sơ';

  @override
  String get typeDeleteToContinue => 'Gõ DELETE để tiếp tục';

  @override
  String get appVersion => 'Phiên bản ứng dụng';

  @override
  String get buildNumber => 'Số bản dựng';

  @override
  String get releaseChannel => 'Kênh phát hành';

  @override
  String get stable => 'Ổn định';

  @override
  String get changelogPreview => 'Xem trước nhật ký thay đổi';

  @override
  String get changelogLineOne => 'Trải nghiệm cài đặt hồ sơ mới';

  @override
  String get changelogLineTwo => 'Chuyển đổi tường phí được cải thiện';

  @override
  String get changelogLineThree => 'Sửa lỗi hiệu suất và đánh bóng hình ảnh';

  @override
  String get noUpdatesAvailable => 'Không có bản cập nhật nào';

  @override
  String get checkForUpdates => 'Kiểm tra các bản cập nhật';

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
      'Vu?t sang tr?i ho?c ph?i ?? chuy?n. D?ng hi?n ??p ?n ?? ki?m tra.';

  @override
  String get studyPrevious => 'Tr??c';

  @override
  String get studyNext => 'Ti?p theo';

  @override
  String get studyShowAnswer => 'Hi?n ??p ?n';

  @override
  String get studyHideAnswer => '?n ??p ?n';

  @override
  String get studyPromptLabel => 'C?u h?i';

  @override
  String get studyAnswerLabel => '??p ?n';

  @override
  String get studyHintLabel => 'G?i ?';

  @override
  String get studySourceSnippetLabel => 'Tr?ch ?o?n ngu?n';

  @override
  String get studyThinkFirst => 'H?y ngh? tr??c';

  @override
  String get studyRecallComplete => '?? nh? xong';

  @override
  String get flashcardsLoadErrorTitle => 'Kh?ng th? t?i flashcard';

  @override
  String get flashcardsEmptyTitle => 'Ch?a c? flashcard';

  @override
  String get flashcardsEmptyMessage =>
      'H?y t?o ho?c l?m gi?u ghi ch? tr??c, r?i quay l?i ?? ?n b?ng flashcard.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Th? $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    return '$count c?u h?i';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count c?u ??ng';
  }

  @override
  String get quizLoadErrorTitle => 'Kh?ng th? t?i b?i quiz';

  @override
  String get quizEmptyTitle => 'Ch?a c? c?u h?i quiz';

  @override
  String get quizEmptyMessage =>
      'H?y t?o ho?c l?m gi?u ghi ch? tr??c, r?i quay l?i ?? ?n b?ng quiz.';

  @override
  String get studyCurrentStatus => 'Hi?n t?i';

  @override
  String get studyCompletedStatus => 'Ho?n th?nh';

  @override
  String get studyUpNextStatus => 'Ti?p theo';

  @override
  String get studyCorrectStatus => '??ng';

  @override
  String get studyReviewStatus => '?n l?i';

  @override
  String get studyContinue => 'Ti?p t?c';

  @override
  String get studyFinish => 'K?t th?c';

  @override
  String studyQuestionNumber(int number) {
    return 'C?u $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return 'C?u $current / $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '?? s?n s?ng $total c?u h?i, hi?n ??ng $correct c?u.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '??ng $percentage% cho $title';
  }

  @override
  String get quizCompletionFootnote =>
      '?i?m s? n?y d?a tr?n c?c c?u h?i quiz ???c t?o c?c b? t? ghi ch? ?? l?u c?a b?n.';
}
