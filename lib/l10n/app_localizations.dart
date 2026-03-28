import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('it'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh')
  ];

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @englishOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'This legal text is currently available only in English.'**
  String get englishOnlyNotice;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @hiName.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}!'**
  String hiName(Object name);

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @backToSchool.
  ///
  /// In en, this message translates to:
  /// **'Back to school'**
  String get backToSchool;

  /// No description provided for @sale50Off.
  ///
  /// In en, this message translates to:
  /// **'Sale 50% off'**
  String get sale50Off;

  /// No description provided for @getNow.
  ///
  /// In en, this message translates to:
  /// **'Get Now'**
  String get getNow;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start\nLearning'**
  String get startLearning;

  /// No description provided for @createNotes.
  ///
  /// In en, this message translates to:
  /// **'Create Notes'**
  String get createNotes;

  /// No description provided for @createNotesDescription.
  ///
  /// In en, this message translates to:
  /// **'Create notes, quizzes, flashcards and more to help you learn faster.'**
  String get createNotesDescription;

  /// No description provided for @createQuiz.
  ///
  /// In en, this message translates to:
  /// **'Create Quiz'**
  String get createQuiz;

  /// No description provided for @createQuizStarted.
  ///
  /// In en, this message translates to:
  /// **'Create Quiz started'**
  String get createQuizStarted;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @myLibrary.
  ///
  /// In en, this message translates to:
  /// **'My Library'**
  String get myLibrary;

  /// No description provided for @allNotes.
  ///
  /// In en, this message translates to:
  /// **'All Notes'**
  String get allNotes;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @changeLanguageHelper.
  ///
  /// In en, this message translates to:
  /// **'Change the language used in the app'**
  String get changeLanguageHelper;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// No description provided for @libraryTab.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTab;

  /// No description provided for @progressTab.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTab;

  /// No description provided for @profileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTab;

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get welcomeTo;

  /// No description provided for @appTaglineTitle.
  ///
  /// In en, this message translates to:
  /// **'\"The Feynman Technique\"'**
  String get appTaglineTitle;

  /// No description provided for @appTaglineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'\"Explain anything like I\'\'m 5\"'**
  String get appTaglineSubtitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @accountSecure.
  ///
  /// In en, this message translates to:
  /// **'Your account is secure'**
  String get accountSecure;

  /// No description provided for @byContinuingAgree.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our'**
  String get byContinuingAgree;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andWord;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get googleSignInCancelled;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed: {error}'**
  String googleSignInFailed(Object error);

  /// No description provided for @googleSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign out failed. Please try again.'**
  String get googleSignOutFailed;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @syncYourProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to sync your profile'**
  String get syncYourProfileHint;

  /// No description provided for @logoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Logout?'**
  String get logoutQuestion;

  /// No description provided for @logoutPrompt.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again.'**
  String get logoutPrompt;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @joinDateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Join date unavailable'**
  String get joinDateUnavailable;

  /// No description provided for @joinedOn.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String joinedOn(Object date);

  /// No description provided for @firebaseConfigHint.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured yet. Add google-services.json to android/app.'**
  String get firebaseConfigHint;

  /// No description provided for @accountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account Status'**
  String get accountStatus;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @goalsAndStreak.
  ///
  /// In en, this message translates to:
  /// **'Goals & Streak'**
  String get goalsAndStreak;

  /// No description provided for @rateFeynmanAi.
  ///
  /// In en, this message translates to:
  /// **'Rate Feynman AI 5 stars'**
  String get rateFeynmanAi;

  /// No description provided for @shareFeynmanAi.
  ///
  /// In en, this message translates to:
  /// **'Share Feynman AI'**
  String get shareFeynmanAi;

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get Help'**
  String get getHelp;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @superDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Super Danger Zone'**
  String get superDangerZone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, summaries, or sources...'**
  String get searchNotesHint;

  /// No description provided for @deletedNoteSnackbar.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" deleted'**
  String deletedNoteSnackbar(Object title);

  /// No description provided for @noMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesFound;

  /// No description provided for @noNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotesYet;

  /// No description provided for @differentKeywordForQuery.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword for \"{query}\".'**
  String differentKeywordForQuery(Object query);

  /// No description provided for @createNotesFromPlusHint.
  ///
  /// In en, this message translates to:
  /// **'Create notes from the + button to see them here.'**
  String get createNotesFromPlusHint;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @backToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Back to Library'**
  String get backToLibrary;

  /// No description provided for @notePreviewPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'This is your note preview area. You can connect this screen to your generated content model next.'**
  String get notePreviewPlaceholder;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakLabel;

  /// No description provided for @studyTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Study Time'**
  String get studyTimeLabel;

  /// No description provided for @notesCreatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes Created'**
  String get notesCreatedLabel;

  /// No description provided for @avgQuizScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg Quiz Score'**
  String get avgQuizScoreLabel;

  /// No description provided for @metricTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get metricTime;

  /// No description provided for @metricNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get metricNotes;

  /// No description provided for @metricQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get metricQuizzes;

  /// No description provided for @metricFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get metricFlashcards;

  /// No description provided for @metricStudyTimeLegend.
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get metricStudyTimeLegend;

  /// No description provided for @metricNotesLegend.
  ///
  /// In en, this message translates to:
  /// **'Notes created'**
  String get metricNotesLegend;

  /// No description provided for @metricQuizzesLegend.
  ///
  /// In en, this message translates to:
  /// **'Quizzes completed'**
  String get metricQuizzesLegend;

  /// No description provided for @metricFlashcardsLegend.
  ///
  /// In en, this message translates to:
  /// **'Flashcards reviewed'**
  String get metricFlashcardsLegend;

  /// No description provided for @totalMetric.
  ///
  /// In en, this message translates to:
  /// **'Total: {total} {unit}'**
  String totalMetric(Object total, Object unit);

  /// No description provided for @weeklyActivity.
  ///
  /// In en, this message translates to:
  /// **'Weekly Activity'**
  String get weeklyActivity;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @topicsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Top topics appear after you create notes and complete a few reviews.'**
  String get topicsEmpty;

  /// No description provided for @todaysReview.
  ///
  /// In en, this message translates to:
  /// **'Today\'\'s review'**
  String get todaysReview;

  /// No description provided for @allCaughtUpToday.
  ///
  /// In en, this message translates to:
  /// **'All caught up for today. Great job!'**
  String get allCaughtUpToday;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @insightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Insights will update once you create notes, take quizzes, and review cards.'**
  String get insightsEmpty;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get dayStreak;

  /// No description provided for @openStreakDetails.
  ///
  /// In en, this message translates to:
  /// **'Open streak details'**
  String get openStreakDetails;

  /// No description provided for @quickAddMinutes.
  ///
  /// In en, this message translates to:
  /// **'Quick Add Minutes'**
  String get quickAddMinutes;

  /// No description provided for @todaySection.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySection;

  /// No description provided for @weeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly Goal'**
  String get weeklyGoal;

  /// No description provided for @activeDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get activeDays;

  /// No description provided for @weeklyTarget.
  ///
  /// In en, this message translates to:
  /// **'Weekly target'**
  String get weeklyTarget;

  /// No description provided for @weeklyGoalCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal completed. Keep stacking active days.'**
  String get weeklyGoalCompletedMessage;

  /// No description provided for @weeklyGoalRemainingDaysMessage.
  ///
  /// In en, this message translates to:
  /// **'Study {count, plural, one {# more day this week to hit your target.} other {# more days this week to hit your target.}}'**
  String weeklyGoalRemainingDaysMessage(int count);

  /// No description provided for @goalSettings.
  ///
  /// In en, this message translates to:
  /// **'Goals Settings'**
  String get goalSettings;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily Goal'**
  String get dailyGoal;

  /// No description provided for @weeklyGoalSetting.
  ///
  /// In en, this message translates to:
  /// **'Weekly Goal'**
  String get weeklyGoalSetting;

  /// No description provided for @saveGoals.
  ///
  /// In en, this message translates to:
  /// **'Save Goals'**
  String get saveGoals;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time: {time}'**
  String reminderTime(Object time);

  /// No description provided for @keepYourStreakAlive.
  ///
  /// In en, this message translates to:
  /// **'Complete today\'\'s goal to keep your streak alive.'**
  String get keepYourStreakAlive;

  /// No description provided for @startStudySession.
  ///
  /// In en, this message translates to:
  /// **'Start Study Session'**
  String get startStudySession;

  /// No description provided for @addMinutes.
  ///
  /// In en, this message translates to:
  /// **'Add Minutes'**
  String get addMinutes;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// No description provided for @focusSession.
  ///
  /// In en, this message translates to:
  /// **'Focus Session'**
  String get focusSession;

  /// No description provided for @stopAndSave.
  ///
  /// In en, this message translates to:
  /// **'Stop & Save'**
  String get stopAndSave;

  /// No description provided for @streakExtendedHours.
  ///
  /// In en, this message translates to:
  /// **'You extended your streak with {count, plural, one {# hour} other {# hours}} left in the day. Nice work!'**
  String streakExtendedHours(int count);

  /// No description provided for @streakExtendedHoursCompact.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {# hour} other {# hours}} left today.'**
  String streakExtendedHoursCompact(int count);

  /// No description provided for @streakStudyMoreMinutes.
  ///
  /// In en, this message translates to:
  /// **'Study {count} min more today to keep your streak alive.'**
  String streakStudyMoreMinutes(int count);

  /// No description provided for @streakStudyMoreMinutesCompact.
  ///
  /// In en, this message translates to:
  /// **'{count} min more to keep it going.'**
  String streakStudyMoreMinutesCompact(int count);

  /// No description provided for @streakProtectMessage.
  ///
  /// In en, this message translates to:
  /// **'Start today to protect your {count, plural, one {# day} other {# days}} streak.'**
  String streakProtectMessage(int count);

  /// No description provided for @streakStartNewMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete your goal today to start a new streak.'**
  String get streakStartNewMessage;

  /// No description provided for @todayMinutesGoal.
  ///
  /// In en, this message translates to:
  /// **'{today} / {goal} min'**
  String todayMinutesGoal(int today, int goal);

  /// No description provided for @dailyProgressToday.
  ///
  /// In en, this message translates to:
  /// **'{today} / {goal} min today'**
  String dailyProgressToday(int today, int goal);

  /// No description provided for @restoringPurchases.
  ///
  /// In en, this message translates to:
  /// **'Restoring Purchases'**
  String get restoringPurchases;

  /// No description provided for @processingPurchase.
  ///
  /// In en, this message translates to:
  /// **'Processing Purchase'**
  String get processingPurchase;

  /// No description provided for @loadingOffers.
  ///
  /// In en, this message translates to:
  /// **'Loading Offers'**
  String get loadingOffers;

  /// No description provided for @premiumActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium Active'**
  String get premiumActiveLabel;

  /// No description provided for @previewPremium.
  ///
  /// In en, this message translates to:
  /// **'Preview Premium'**
  String get previewPremium;

  /// No description provided for @startPremium.
  ///
  /// In en, this message translates to:
  /// **'Start Premium'**
  String get startPremium;

  /// No description provided for @selectedOfferPreference.
  ///
  /// In en, this message translates to:
  /// **'Selected offer preference: {label}'**
  String selectedOfferPreference(Object label);

  /// No description provided for @billingIntegrationStatus.
  ///
  /// In en, this message translates to:
  /// **'Billing integration: {label}'**
  String billingIntegrationStatus(Object label);

  /// No description provided for @subscriptionStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription status'**
  String get subscriptionStatusTitle;

  /// No description provided for @activeProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Active product: {id}'**
  String activeProductLabel(Object id);

  /// No description provided for @paywallIssueLabel.
  ///
  /// In en, this message translates to:
  /// **'Paywall issue: {issue}'**
  String paywallIssueLabel(Object issue);

  /// No description provided for @billingPreviewModeMessage.
  ///
  /// In en, this message translates to:
  /// **'Adapty preview mode is active. Add ADAPTY_PUBLIC_SDK_KEY to switch this screen to live store purchases.'**
  String get billingPreviewModeMessage;

  /// No description provided for @billingLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Adapty is connected. Store products are loading for this placement.'**
  String get billingLoadingMessage;

  /// No description provided for @billingErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Adapty is connected but the paywall placement could not load. Keep this screen in preview until the dashboard configuration is fixed.'**
  String get billingErrorMessage;

  /// No description provided for @billingReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Adapty is connected. Prices, purchase flow, and restore now use store products from the current placement.'**
  String get billingReadyMessage;

  /// No description provided for @weeklyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weeklyPlanTitle;

  /// No description provided for @weeklyPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Flexible access for active exam periods'**
  String get weeklyPlanSubtitle;

  /// No description provided for @yearlyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearlyPlanTitle;

  /// No description provided for @yearlyPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best value for consistent daily study'**
  String get yearlyPlanSubtitle;

  /// No description provided for @monthlyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthlyPlanTitle;

  /// No description provided for @monthlyPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Balanced option for shorter study cycles'**
  String get monthlyPlanSubtitle;

  /// No description provided for @previewOnly.
  ///
  /// In en, this message translates to:
  /// **'Preview only'**
  String get previewOnly;

  /// No description provided for @bestOffer.
  ///
  /// In en, this message translates to:
  /// **'BEST OFFER'**
  String get bestOffer;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'POPULAR'**
  String get popular;

  /// No description provided for @purchasesRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored successfully.'**
  String get purchasesRestored;

  /// No description provided for @noActivePurchasesToRestore.
  ///
  /// In en, this message translates to:
  /// **'No active purchases were found to restore.'**
  String get noActivePurchasesToRestore;

  /// No description provided for @purchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase was cancelled.'**
  String get purchaseCancelled;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Purchase is pending confirmation.'**
  String get purchasePending;

  /// No description provided for @premiumAccessUpdated.
  ///
  /// In en, this message translates to:
  /// **'Premium access updated successfully.'**
  String get premiumAccessUpdated;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed: {error}'**
  String purchaseFailed(Object error);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(Object error);

  /// No description provided for @adaptyNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Adapty not configured'**
  String get adaptyNotConfigured;

  /// No description provided for @adaptyConnectedPaywallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Adapty connected, paywall unavailable'**
  String get adaptyConnectedPaywallUnavailable;

  /// No description provided for @syncingStoreProducts.
  ///
  /// In en, this message translates to:
  /// **'Syncing store products'**
  String get syncingStoreProducts;

  /// No description provided for @adaptyConnected.
  ///
  /// In en, this message translates to:
  /// **'Adapty connected'**
  String get adaptyConnected;

  /// No description provided for @adaptyConnectedNoProducts.
  ///
  /// In en, this message translates to:
  /// **'Adapty connected, no products loaded'**
  String get adaptyConnectedNoProducts;

  /// No description provided for @pricingNotOpenedYet.
  ///
  /// In en, this message translates to:
  /// **'Pricing has not been opened yet'**
  String get pricingNotOpenedYet;

  /// No description provided for @lastCheckoutVisitLabel.
  ///
  /// In en, this message translates to:
  /// **'Last checkout visit: {value}'**
  String lastCheckoutVisitLabel(Object value);

  /// No description provided for @noRestoreRequestYet.
  ///
  /// In en, this message translates to:
  /// **'No restore request sent yet'**
  String get noRestoreRequestYet;

  /// No description provided for @lastRestoreRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Last restore request: {value}'**
  String lastRestoreRequestLabel(Object value);

  /// No description provided for @noPremiumEntitlement.
  ///
  /// In en, this message translates to:
  /// **'No active premium entitlement'**
  String get noPremiumEntitlement;

  /// No description provided for @premiumActiveUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium active until {date}'**
  String premiumActiveUntilLabel(Object date);

  /// No description provided for @premiumActiveSummary.
  ///
  /// In en, this message translates to:
  /// **'Premium active. All generation modes are unlocked.'**
  String get premiumActiveSummary;

  /// No description provided for @freePlanGenerationSummary.
  ///
  /// In en, this message translates to:
  /// **'Free plan includes {limit} text/image generations per day. Audio, YouTube, and PDF generation require Premium.'**
  String freePlanGenerationSummary(int limit);

  /// No description provided for @unlimitedGenerationAvailable.
  ///
  /// In en, this message translates to:
  /// **'Unlimited note generation is available for this account.'**
  String get unlimitedGenerationAvailable;

  /// No description provided for @generationPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'{label} is Premium'**
  String generationPremiumTitle(Object label);

  /// No description provided for @generationPremiumMessage.
  ///
  /// In en, this message translates to:
  /// **'{label} is available on Premium. Upgrade to unlock PDF, YouTube, and audio note generation.'**
  String generationPremiumMessage(Object label);

  /// No description provided for @dailyFreeLimitReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily free limit reached'**
  String get dailyFreeLimitReachedTitle;

  /// No description provided for @dailyFreeLimitReachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Free plan includes 2 text/image note generations per day. Upgrade to continue without limits.'**
  String get dailyFreeLimitReachedMessage;

  /// No description provided for @generationAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Generation available'**
  String get generationAvailableTitle;

  /// No description provided for @generationAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Free plan has {count} text/image generations remaining today.'**
  String generationAvailableMessage(int count);

  /// No description provided for @freePlanSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Free plan: {remaining} of {limit} text/image generations left today.'**
  String freePlanSummaryLabel(int remaining, int limit);

  /// No description provided for @createSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Note/Game/Learning'**
  String get createSheetTitle;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get premiumBadge;

  /// No description provided for @recordAudio.
  ///
  /// In en, this message translates to:
  /// **'Record Audio'**
  String get recordAudio;

  /// No description provided for @recordAudioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate a note from any audio recording'**
  String get recordAudioSubtitle;

  /// No description provided for @uploadAudio.
  ///
  /// In en, this message translates to:
  /// **'Upload Audio'**
  String get uploadAudio;

  /// No description provided for @uploadAudioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload an audio file to generate a topic'**
  String get uploadAudioSubtitle;

  /// No description provided for @captureTextOrImage.
  ///
  /// In en, this message translates to:
  /// **'Capture Text or Image'**
  String get captureTextOrImage;

  /// No description provided for @captureTextOrImageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture anything to generate a topic'**
  String get captureTextOrImageSubtitle;

  /// No description provided for @youtubeVideo.
  ///
  /// In en, this message translates to:
  /// **'YouTube Video'**
  String get youtubeVideo;

  /// No description provided for @youtubeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a YouTube video link to generate a topic'**
  String get youtubeSubtitle;

  /// No description provided for @pdfBookOrDocument.
  ///
  /// In en, this message translates to:
  /// **'PDF book or document'**
  String get pdfBookOrDocument;

  /// No description provided for @pdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF document to generate a topic'**
  String get pdfSubtitle;

  /// No description provided for @customText.
  ///
  /// In en, this message translates to:
  /// **'Custom text'**
  String get customText;

  /// No description provided for @customTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter custom text to generate a topic'**
  String get customTextSubtitle;

  /// No description provided for @topicGenerateLanguage.
  ///
  /// In en, this message translates to:
  /// **'Topic generate language'**
  String get topicGenerateLanguage;

  /// No description provided for @autoDetectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Auto detect'**
  String get autoDetectLanguage;

  /// No description provided for @generateTopic.
  ///
  /// In en, this message translates to:
  /// **'Generate Topic'**
  String get generateTopic;

  /// No description provided for @generating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generating;

  /// No description provided for @generatingNotes.
  ///
  /// In en, this message translates to:
  /// **'Generating notes...'**
  String get generatingNotes;

  /// No description provided for @generatedTopic.
  ///
  /// In en, this message translates to:
  /// **'Generated Topic'**
  String get generatedTopic;

  /// No description provided for @keyPoints.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get keyPoints;

  /// No description provided for @sourceMetadata.
  ///
  /// In en, this message translates to:
  /// **'Source metadata'**
  String get sourceMetadata;

  /// No description provided for @sourceReferences.
  ///
  /// In en, this message translates to:
  /// **'Source references'**
  String get sourceReferences;

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get clipboardEmpty;

  /// No description provided for @pasteText.
  ///
  /// In en, this message translates to:
  /// **'Paste text'**
  String get pasteText;

  /// No description provided for @enterYourText.
  ///
  /// In en, this message translates to:
  /// **'Enter your text'**
  String get enterYourText;

  /// No description provided for @typeOrPasteTextHere.
  ///
  /// In en, this message translates to:
  /// **'Type or paste your text here...'**
  String get typeOrPasteTextHere;

  /// No description provided for @atLeastCharactersError.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least {min} characters ({current}/{min})'**
  String atLeastCharactersError(int min, int current);

  /// No description provided for @pressToUploadPdf.
  ///
  /// In en, this message translates to:
  /// **'Press to upload PDF'**
  String get pressToUploadPdf;

  /// No description provided for @supportedPdfFormats.
  ///
  /// In en, this message translates to:
  /// **'(Supported formats: pdf max size 30MB)'**
  String get supportedPdfFormats;

  /// No description provided for @changeFile.
  ///
  /// In en, this message translates to:
  /// **'Change file'**
  String get changeFile;

  /// No description provided for @validPdfFileError.
  ///
  /// In en, this message translates to:
  /// **'Please select a valid PDF file'**
  String get validPdfFileError;

  /// No description provided for @pdfTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'PDF must be 30MB or smaller'**
  String get pdfTooLargeError;

  /// No description provided for @pressToUploadAudio.
  ///
  /// In en, this message translates to:
  /// **'Press to upload audio'**
  String get pressToUploadAudio;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @supportedAudioFormats.
  ///
  /// In en, this message translates to:
  /// **'(Supported formats: mp3, wav, m4a, ogg, flac)'**
  String get supportedAudioFormats;

  /// No description provided for @audioUploaded.
  ///
  /// In en, this message translates to:
  /// **'Audio uploaded'**
  String get audioUploaded;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration: {value}'**
  String durationLabel(Object value);

  /// No description provided for @transcriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transcription'**
  String get transcriptionTitle;

  /// No description provided for @uploadAudioStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Upload an audio file to transcribe it into notes.'**
  String get uploadAudioStatusIdle;

  /// No description provided for @audioSelectedReady.
  ///
  /// In en, this message translates to:
  /// **'Audio file selected. Ready for transcription.'**
  String get audioSelectedReady;

  /// No description provided for @widgetTestAudioSelected.
  ///
  /// In en, this message translates to:
  /// **'Widget test audio selected.'**
  String get widgetTestAudioSelected;

  /// No description provided for @audioUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio upload failed. Please try again.'**
  String get audioUploadFailed;

  /// No description provided for @downloadingSpeechModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading on-device speech model...'**
  String get downloadingSpeechModel;

  /// No description provided for @transcribingAudioOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Transcribing audio on this device...'**
  String get transcribingAudioOnDevice;

  /// No description provided for @transcriptionReady.
  ///
  /// In en, this message translates to:
  /// **'Transcription ready.'**
  String get transcriptionReady;

  /// No description provided for @transcribingAudio.
  ///
  /// In en, this message translates to:
  /// **'Transcribing audio...'**
  String get transcribingAudio;

  /// No description provided for @generateFromYoutube.
  ///
  /// In en, this message translates to:
  /// **'Generate from YouTube'**
  String get generateFromYoutube;

  /// No description provided for @youtubeDescription.
  ///
  /// In en, this message translates to:
  /// **'Paste a lecture, tutorial, or short video URL and generate a note-ready summary.'**
  String get youtubeDescription;

  /// No description provided for @enterYoutubeUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter YouTube URL'**
  String get enterYoutubeUrl;

  /// No description provided for @pasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get pasteLink;

  /// No description provided for @openYoutubeApp.
  ///
  /// In en, this message translates to:
  /// **'Open YouTube App'**
  String get openYoutubeApp;

  /// No description provided for @validYoutubeUrlError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid YouTube URL'**
  String get validYoutubeUrlError;

  /// No description provided for @transcriptUnavailableForVideo.
  ///
  /// In en, this message translates to:
  /// **'Transcript not available for this video.'**
  String get transcriptUnavailableForVideo;

  /// No description provided for @videoAnalysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Video analysis failed. Please try again.'**
  String get videoAnalysisFailed;

  /// No description provided for @analyzingVideo.
  ///
  /// In en, this message translates to:
  /// **'Analyzing video...'**
  String get analyzingVideo;

  /// No description provided for @relativeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get relativeJustNow;

  /// No description provided for @relativeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String relativeMinutesAgo(int count);

  /// No description provided for @relativeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String relativeHoursAgo(int count);

  /// No description provided for @relativeOneDayAgo.
  ///
  /// In en, this message translates to:
  /// **'1 day ago'**
  String get relativeOneDayAgo;

  /// No description provided for @relativeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String relativeDaysAgo(int count);

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String lastUpdated(Object date);

  /// No description provided for @daysShortUnit.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get daysShortUnit;

  /// No description provided for @minutesShortUnit.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minutesShortUnit;

  /// No description provided for @notesUnit.
  ///
  /// In en, this message translates to:
  /// **'notes'**
  String get notesUnit;

  /// No description provided for @quizzesUnit.
  ///
  /// In en, this message translates to:
  /// **'quizzes'**
  String get quizzesUnit;

  /// No description provided for @cardsUnit.
  ///
  /// In en, this message translates to:
  /// **'cards'**
  String get cardsUnit;

  /// No description provided for @dayCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String dayCountLabel(int count);

  /// No description provided for @minuteCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minuteCountLabel(int count);

  /// No description provided for @characterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} characters'**
  String characterCount(int count);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @viewPremium.
  ///
  /// In en, this message translates to:
  /// **'View Premium'**
  String get viewPremium;

  /// No description provided for @recordTapMicToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic to start recording'**
  String get recordTapMicToStart;

  /// No description provided for @speechRecognitionUnavailableDevice.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is unavailable on this device.'**
  String get speechRecognitionUnavailableDevice;

  /// No description provided for @microphoneAccessInitFailed.
  ///
  /// In en, this message translates to:
  /// **'Microphone access could not be initialized.'**
  String get microphoneAccessInitFailed;

  /// No description provided for @speechRecognitionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is unavailable.'**
  String get speechRecognitionUnavailable;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get listening;

  /// No description provided for @transcriptReadyToGenerate.
  ///
  /// In en, this message translates to:
  /// **'Transcript ready to generate.'**
  String get transcriptReadyToGenerate;

  /// No description provided for @couldNotStartSpeechRecognition.
  ///
  /// In en, this message translates to:
  /// **'Could not start speech recognition.'**
  String get couldNotStartSpeechRecognition;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get recording;

  /// No description provided for @recordingStoppedNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped. No speech detected yet.'**
  String get recordingStoppedNoSpeech;

  /// No description provided for @recordSpeechFirst.
  ///
  /// In en, this message translates to:
  /// **'Record some speech first so we can transcribe it.'**
  String get recordSpeechFirst;

  /// No description provided for @noteGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'Note generation failed. Please try again.'**
  String get noteGenerationFailed;

  /// No description provided for @liveTranscriptPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Live transcript will appear here while you speak.'**
  String get liveTranscriptPlaceholder;

  /// No description provided for @generateNote.
  ///
  /// In en, this message translates to:
  /// **'Generate Note'**
  String get generateNote;

  /// No description provided for @widgetTestFallbackImageCaptured.
  ///
  /// In en, this message translates to:
  /// **'Widget test fallback image captured.'**
  String get widgetTestFallbackImageCaptured;

  /// No description provided for @widgetTestImageCaptured.
  ///
  /// In en, this message translates to:
  /// **'Widget test image captured'**
  String get widgetTestImageCaptured;

  /// No description provided for @imageCapturedNoOcr.
  ///
  /// In en, this message translates to:
  /// **'Image captured. OCR could not detect text yet.'**
  String get imageCapturedNoOcr;

  /// No description provided for @imageCapturedExtracted.
  ///
  /// In en, this message translates to:
  /// **'Image captured and text extracted successfully.'**
  String get imageCapturedExtracted;

  /// No description provided for @noTextDetectedManualEntry.
  ///
  /// In en, this message translates to:
  /// **'No text detected. You can type or paste text manually.'**
  String get noTextDetectedManualEntry;

  /// No description provided for @textExtractedFromImage.
  ///
  /// In en, this message translates to:
  /// **'Text extracted from image.'**
  String get textExtractedFromImage;

  /// No description provided for @imageCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Image capture or OCR failed. Please try again.'**
  String get imageCaptureFailed;

  /// No description provided for @sampleTextPasted.
  ///
  /// In en, this message translates to:
  /// **'Sample text pasted'**
  String get sampleTextPasted;

  /// No description provided for @captureOrEnterTextFirst.
  ///
  /// In en, this message translates to:
  /// **'Capture an image or enter text first'**
  String get captureOrEnterTextFirst;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @captureImage.
  ///
  /// In en, this message translates to:
  /// **'Capture Image'**
  String get captureImage;

  /// No description provided for @capturedImage.
  ///
  /// In en, this message translates to:
  /// **'Captured image'**
  String get capturedImage;

  /// No description provided for @pasteOrTypeTextHere.
  ///
  /// In en, this message translates to:
  /// **'Paste or type text here...'**
  String get pasteOrTypeTextHere;

  /// No description provided for @pdfSelected.
  ///
  /// In en, this message translates to:
  /// **'PDF selected'**
  String get pdfSelected;

  /// No description provided for @choosePdfFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose a PDF first'**
  String get choosePdfFirst;

  /// No description provided for @choosePdf.
  ///
  /// In en, this message translates to:
  /// **'Choose PDF'**
  String get choosePdf;

  /// No description provided for @noPdfSelected.
  ///
  /// In en, this message translates to:
  /// **'No PDF selected'**
  String get noPdfSelected;

  /// No description provided for @estimatedPages.
  ///
  /// In en, this message translates to:
  /// **'Estimated pages: {count}'**
  String estimatedPages(int count);

  /// No description provided for @masteryLockedIn.
  ///
  /// In en, this message translates to:
  /// **'Locked in'**
  String get masteryLockedIn;

  /// No description provided for @masteryOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get masteryOnTrack;

  /// No description provided for @masteryInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get masteryInProgress;

  /// No description provided for @masteryNeedsFocus.
  ///
  /// In en, this message translates to:
  /// **'Needs focus'**
  String get masteryNeedsFocus;

  /// No description provided for @topicOverdueCardsSlowingRetention.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue {count, plural, one {card is} other {cards are}} slowing retention.'**
  String topicOverdueCardsSlowingRetention(int count);

  /// No description provided for @topicMomentumUp.
  ///
  /// In en, this message translates to:
  /// **'Momentum is up {points} pts over the last week.'**
  String topicMomentumUp(int points);

  /// No description provided for @topicMasterySlipped.
  ///
  /// In en, this message translates to:
  /// **'Mastery slipped {points} pts this week.'**
  String topicMasterySlipped(int points);

  /// No description provided for @topicCardsDueTodayKeepStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, one {card is} other {cards are}} due today. Keep the streak moving.'**
  String topicCardsDueTodayKeepStreak(int count);

  /// No description provided for @topicQuizAndRecall.
  ///
  /// In en, this message translates to:
  /// **'Quiz avg {quiz}% and recall {recall}%.'**
  String topicQuizAndRecall(int quiz, int recall);

  /// No description provided for @topicQuizAverageRecent.
  ///
  /// In en, this message translates to:
  /// **'Quiz avg {score}% across recent attempts.'**
  String topicQuizAverageRecent(int score);

  /// No description provided for @topicRecallRateMastery.
  ///
  /// In en, this message translates to:
  /// **'Recall rate {recall}% with {mastery}% mastery.'**
  String topicRecallRateMastery(int recall, int mastery);

  /// No description provided for @topicNewBuildFirstReview.
  ///
  /// In en, this message translates to:
  /// **'New topic. Build the first review cycle.'**
  String get topicNewBuildFirstReview;

  /// No description provided for @insightStartHere.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get insightStartHere;

  /// No description provided for @insightCreateFirstNote.
  ///
  /// In en, this message translates to:
  /// **'Create your first note'**
  String get insightCreateFirstNote;

  /// No description provided for @insightUnlockAfterFirstSession.
  ///
  /// In en, this message translates to:
  /// **'Insights unlock after the first study session.'**
  String get insightUnlockAfterFirstSession;

  /// No description provided for @insightBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get insightBestDay;

  /// No description provided for @insightPeakTime.
  ///
  /// In en, this message translates to:
  /// **'Peak time'**
  String get insightPeakTime;

  /// No description provided for @insightStrongestTopic.
  ///
  /// In en, this message translates to:
  /// **'Strongest topic'**
  String get insightStrongestTopic;

  /// No description provided for @insightFocusNext.
  ///
  /// In en, this message translates to:
  /// **'Focus next'**
  String get insightFocusNext;

  /// No description provided for @insightBestDayAverage.
  ///
  /// In en, this message translates to:
  /// **'Average {minutes} min when you study on {day}.'**
  String insightBestDayAverage(int minutes, Object day);

  /// No description provided for @insightBestDayConsistent.
  ///
  /// In en, this message translates to:
  /// **'You show up most consistently on {day}.'**
  String insightBestDayConsistent(Object day);

  /// No description provided for @insightPeakTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min logged in your strongest window.'**
  String insightPeakTimeMinutes(int minutes);

  /// No description provided for @insightPeakTimeActions.
  ///
  /// In en, this message translates to:
  /// **'Most of your study actions happen in this window.'**
  String get insightPeakTimeActions;

  /// No description provided for @insightStrongestTopicNoOverdue.
  ///
  /// In en, this message translates to:
  /// **'{mastery}% mastery with no overdue cards.'**
  String insightStrongestTopicNoOverdue(int mastery);

  /// No description provided for @insightStrongestTopicWithOverdue.
  ///
  /// In en, this message translates to:
  /// **'{mastery}% mastery, but {count} overdue {count, plural, one {card remains} other {cards remain}}.'**
  String insightStrongestTopicWithOverdue(int mastery, int count);

  /// No description provided for @insightStayConsistent.
  ///
  /// In en, this message translates to:
  /// **'Stay consistent'**
  String get insightStayConsistent;

  /// No description provided for @insightNoUrgentReviewPressure.
  ///
  /// In en, this message translates to:
  /// **'No urgent review pressure right now.'**
  String get insightNoUrgentReviewPressure;

  /// No description provided for @insightFocusOverdueBlocking.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue {count, plural, one {card is} other {cards are}} blocking retention.'**
  String insightFocusOverdueBlocking(int count);

  /// No description provided for @insightFocusDueAndMastery.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, one {card is} other {cards are}} due and mastery is {mastery}%.'**
  String insightFocusDueAndMastery(int count, int mastery);

  /// No description provided for @timeWindowMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get timeWindowMorning;

  /// No description provided for @timeWindowAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get timeWindowAfternoon;

  /// No description provided for @timeWindowEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get timeWindowEvening;

  /// No description provided for @timeWindowLateNight.
  ///
  /// In en, this message translates to:
  /// **'Late night'**
  String get timeWindowLateNight;

  /// No description provided for @badgeUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get badgeUnlocked;

  /// No description provided for @badgeDaysToUnlock.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, one {day} other {days}} to unlock'**
  String badgeDaysToUnlock(int count);

  /// No description provided for @badgeWeeksToUnlock.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, one {week} other {weeks}} to unlock'**
  String badgeWeeksToUnlock(int count);

  /// No description provided for @badgeTitleStreak3.
  ///
  /// In en, this message translates to:
  /// **'3-Day Flame'**
  String get badgeTitleStreak3;

  /// No description provided for @badgeRuleStreak3.
  ///
  /// In en, this message translates to:
  /// **'Reach a 3 day streak'**
  String get badgeRuleStreak3;

  /// No description provided for @badgeTitleStreak7.
  ///
  /// In en, this message translates to:
  /// **'7-Day Flame'**
  String get badgeTitleStreak7;

  /// No description provided for @badgeRuleStreak7.
  ///
  /// In en, this message translates to:
  /// **'Reach a 7 day streak'**
  String get badgeRuleStreak7;

  /// No description provided for @badgeTitleStreak14.
  ///
  /// In en, this message translates to:
  /// **'14-Day Flame'**
  String get badgeTitleStreak14;

  /// No description provided for @badgeRuleStreak14.
  ///
  /// In en, this message translates to:
  /// **'Reach a 14 day streak'**
  String get badgeRuleStreak14;

  /// No description provided for @badgeTitleStreak30.
  ///
  /// In en, this message translates to:
  /// **'30-Day Flame'**
  String get badgeTitleStreak30;

  /// No description provided for @badgeRuleStreak30.
  ///
  /// In en, this message translates to:
  /// **'Reach a 30 day streak'**
  String get badgeRuleStreak30;

  /// No description provided for @badgeTitleStreak60.
  ///
  /// In en, this message translates to:
  /// **'60-Day Flame'**
  String get badgeTitleStreak60;

  /// No description provided for @badgeRuleStreak60.
  ///
  /// In en, this message translates to:
  /// **'Reach a 60 day streak'**
  String get badgeRuleStreak60;

  /// No description provided for @badgeTitleStreak100.
  ///
  /// In en, this message translates to:
  /// **'100-Day Flame'**
  String get badgeTitleStreak100;

  /// No description provided for @badgeRuleStreak100.
  ///
  /// In en, this message translates to:
  /// **'Reach a 100 day streak'**
  String get badgeRuleStreak100;

  /// No description provided for @badgeTitleWeekly1.
  ///
  /// In en, this message translates to:
  /// **'Weekly Winner'**
  String get badgeTitleWeekly1;

  /// No description provided for @badgeRuleWeekly1.
  ///
  /// In en, this message translates to:
  /// **'Hit your weekly goal once'**
  String get badgeRuleWeekly1;

  /// No description provided for @badgeTitleWeekly4.
  ///
  /// In en, this message translates to:
  /// **'Month Momentum'**
  String get badgeTitleWeekly4;

  /// No description provided for @badgeRuleWeekly4.
  ///
  /// In en, this message translates to:
  /// **'Hit your weekly goal for 4 weeks'**
  String get badgeRuleWeekly4;

  /// No description provided for @badgeTitleDaily7.
  ///
  /// In en, this message translates to:
  /// **'Daily 7'**
  String get badgeTitleDaily7;

  /// No description provided for @badgeRuleDaily7.
  ///
  /// In en, this message translates to:
  /// **'Hit daily goal 7 times'**
  String get badgeRuleDaily7;

  /// No description provided for @badgeTitleDaily30.
  ///
  /// In en, this message translates to:
  /// **'Daily 30'**
  String get badgeTitleDaily30;

  /// No description provided for @badgeRuleDaily30.
  ///
  /// In en, this message translates to:
  /// **'Hit daily goal 30 times'**
  String get badgeRuleDaily30;

  /// No description provided for @storeProductManagedByAdapty.
  ///
  /// In en, this message translates to:
  /// **'Store product managed by Adapty placement'**
  String get storeProductManagedByAdapty;

  /// No description provided for @adaptyConfigurePurchasesMessage.
  ///
  /// In en, this message translates to:
  /// **'Adapty is not configured. Pass ADAPTY_PUBLIC_SDK_KEY to enable purchases.'**
  String get adaptyConfigurePurchasesMessage;

  /// No description provided for @offerUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This offer is not available in Adapty for the current app.'**
  String get offerUnavailableMessage;

  /// No description provided for @adaptyConfigureRestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Adapty is not configured. Pass ADAPTY_PUBLIC_SDK_KEY to enable restore.'**
  String get adaptyConfigureRestoreMessage;

  /// No description provided for @oneTimePurchase.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get oneTimePurchase;

  /// No description provided for @renewsEvery.
  ///
  /// In en, this message translates to:
  /// **'Renews every {period}'**
  String renewsEvery(Object period);

  /// No description provided for @freeTrialLabel.
  ///
  /// In en, this message translates to:
  /// **'Free trial: {periods} {period}'**
  String freeTrialLabel(Object periods, Object period);

  /// No description provided for @freeTrialAvailable.
  ///
  /// In en, this message translates to:
  /// **'Free trial available'**
  String get freeTrialAvailable;

  /// No description provided for @introOfferFrom.
  ///
  /// In en, this message translates to:
  /// **'Intro offer from {price}'**
  String introOfferFrom(Object price);

  /// No description provided for @introOfferAvailable.
  ///
  /// In en, this message translates to:
  /// **'Intro offer available'**
  String get introOfferAvailable;

  /// No description provided for @specialOfferAvailable.
  ///
  /// In en, this message translates to:
  /// **'Special offer available'**
  String get specialOfferAvailable;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get periodYear;

  /// No description provided for @periodOther.
  ///
  /// In en, this message translates to:
  /// **'period'**
  String get periodOther;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get currentPlan;

  /// No description provided for @billingStatus.
  ///
  /// In en, this message translates to:
  /// **'Billing Status'**
  String get billingStatus;

  /// No description provided for @selectedOffer.
  ///
  /// In en, this message translates to:
  /// **'Selected offer'**
  String get selectedOffer;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @storeSync.
  ///
  /// In en, this message translates to:
  /// **'Store sync'**
  String get storeSync;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @profileId.
  ///
  /// In en, this message translates to:
  /// **'Profile ID'**
  String get profileId;

  /// No description provided for @customerId.
  ///
  /// In en, this message translates to:
  /// **'Customer ID'**
  String get customerId;

  /// No description provided for @currentProductValue.
  ///
  /// In en, this message translates to:
  /// **'Current Product Value'**
  String get currentProductValue;

  /// No description provided for @accountBenefitGeneration.
  ///
  /// In en, this message translates to:
  /// **'Generate notes from text, PDF, image, audio, and YouTube sources'**
  String get accountBenefitGeneration;

  /// No description provided for @accountBenefitReview.
  ///
  /// In en, this message translates to:
  /// **'Review with flashcards, quizzes, and a spaced repetition queue'**
  String get accountBenefitReview;

  /// No description provided for @accountBenefitProgress.
  ///
  /// In en, this message translates to:
  /// **'Track study activity, streaks, and topic progress'**
  String get accountBenefitProgress;

  /// No description provided for @accountBenefitOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize notes into folders and edit them later'**
  String get accountBenefitOrganize;

  /// No description provided for @openPremiumPlans.
  ///
  /// In en, this message translates to:
  /// **'Open Premium Plans'**
  String get openPremiumPlans;

  /// No description provided for @restorePurchasesCta.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchasesCta;

  /// No description provided for @faqCreateNoteQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I create a new note?'**
  String get faqCreateNoteQuestion;

  /// No description provided for @faqCreateNoteAnswer.
  ///
  /// In en, this message translates to:
  /// **'Use the + button in the bottom dock and choose Create Notes.'**
  String get faqCreateNoteAnswer;

  /// No description provided for @faqRestoreQuestion.
  ///
  /// In en, this message translates to:
  /// **'How can I restore purchases?'**
  String get faqRestoreQuestion;

  /// No description provided for @faqRestoreAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open Account Status and tap Restore Purchases to sync your plan.'**
  String get faqRestoreAnswer;

  /// No description provided for @faqChangeLanguageQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can I change app language?'**
  String get faqChangeLanguageQuestion;

  /// No description provided for @faqChangeLanguageAnswer.
  ///
  /// In en, this message translates to:
  /// **'Yes. Go to Profile > Settings > Change Language and save.'**
  String get faqChangeLanguageAnswer;

  /// No description provided for @faqContactSupportQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I contact support?'**
  String get faqContactSupportQuestion;

  /// No description provided for @faqContactSupportAnswer.
  ///
  /// In en, this message translates to:
  /// **'Use the Contact Support card below to send us an email.'**
  String get faqContactSupportAnswer;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get reportBug;

  /// No description provided for @bugDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened...'**
  String get bugDescriptionHint;

  /// No description provided for @bugReportDraftOpened.
  ///
  /// In en, this message translates to:
  /// **'Bug report draft opened'**
  String get bugReportDraftOpened;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @shareAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Learn faster with notes, quizzes, and AI powered learning tools.'**
  String get shareAppDescription;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @rateExperienceQuestion.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get rateExperienceQuestion;

  /// No description provided for @rateExperienceHelper.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps us improve and reach more students.'**
  String get rateExperienceHelper;

  /// No description provided for @tapToRate.
  ///
  /// In en, this message translates to:
  /// **'Tap to rate'**
  String get tapToRate;

  /// No description provided for @ratingSelected.
  ///
  /// In en, this message translates to:
  /// **'{rating} / 5 selected'**
  String ratingSelected(int rating);

  /// No description provided for @rateOnStore.
  ///
  /// In en, this message translates to:
  /// **'Rate on Store'**
  String get rateOnStore;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Feynman AI Feedback ({rating})'**
  String feedbackSubject(Object rating);

  /// No description provided for @feedbackBody.
  ///
  /// In en, this message translates to:
  /// **'I would like to share feedback about Feynman AI.'**
  String get feedbackBody;

  /// No description provided for @cannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone'**
  String get cannotBeUndone;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'Your notes, progress, and account data will be permanently removed.'**
  String get deleteAccountWarning;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deletionRequestDraftOpened.
  ///
  /// In en, this message translates to:
  /// **'Deletion request email draft opened'**
  String get deletionRequestDraftOpened;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @deletingRemovesTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account will permanently remove:'**
  String get deletingRemovesTitle;

  /// No description provided for @dangerItemNotes.
  ///
  /// In en, this message translates to:
  /// **'All notes and created content'**
  String get dangerItemNotes;

  /// No description provided for @dangerItemProgress.
  ///
  /// In en, this message translates to:
  /// **'Learning history and progress'**
  String get dangerItemProgress;

  /// No description provided for @dangerItemSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription and profile preferences'**
  String get dangerItemSubscription;

  /// No description provided for @typeDeleteToContinue.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to continue'**
  String get typeDeleteToContinue;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @buildNumber.
  ///
  /// In en, this message translates to:
  /// **'Build Number'**
  String get buildNumber;

  /// No description provided for @releaseChannel.
  ///
  /// In en, this message translates to:
  /// **'Release Channel'**
  String get releaseChannel;

  /// No description provided for @stable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get stable;

  /// No description provided for @changelogPreview.
  ///
  /// In en, this message translates to:
  /// **'Changelog Preview'**
  String get changelogPreview;

  /// No description provided for @changelogLineOne.
  ///
  /// In en, this message translates to:
  /// **'New profile settings experience'**
  String get changelogLineOne;

  /// No description provided for @changelogLineTwo.
  ///
  /// In en, this message translates to:
  /// **'Improved paywall transitions'**
  String get changelogLineTwo;

  /// No description provided for @changelogLineThree.
  ///
  /// In en, this message translates to:
  /// **'Performance fixes and visual polish'**
  String get changelogLineThree;

  /// No description provided for @noUpdatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No updates available'**
  String get noUpdatesAvailable;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @premiumFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'{feature} is Premium'**
  String premiumFeatureTitle(Object feature);

  /// No description provided for @premiumFeatureMessage.
  ///
  /// In en, this message translates to:
  /// **'{feature} is available on Premium. Upgrade to unlock it in your library workflow.'**
  String premiumFeatureMessage(Object feature);

  /// No description provided for @askAiFeatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get askAiFeatureLabel;

  /// No description provided for @translateFeatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateFeatureLabel;

  /// No description provided for @folderCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Folders ({count})'**
  String folderCountTitle(int count);

  /// No description provided for @folderNotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {# note} other {# notes}}'**
  String folderNotesCount(int count);

  /// No description provided for @createFolderCta.
  ///
  /// In en, this message translates to:
  /// **'Create Folder'**
  String get createFolderCta;

  /// No description provided for @folderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder Name'**
  String get folderNameLabel;

  /// No description provided for @enterFolderName.
  ///
  /// In en, this message translates to:
  /// **'Enter folder name'**
  String get enterFolderName;

  /// No description provided for @folderNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Folder name is required'**
  String get folderNameRequired;

  /// No description provided for @folderNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Folder name must be 25 characters or less'**
  String get folderNameTooLong;

  /// No description provided for @folderNameReserved.
  ///
  /// In en, this message translates to:
  /// **'All Notes is reserved'**
  String get folderNameReserved;

  /// No description provided for @folderNameExists.
  ///
  /// In en, this message translates to:
  /// **'Folder name already exists'**
  String get folderNameExists;

  /// No description provided for @renameFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Folder'**
  String get renameFolderTitle;

  /// No description provided for @deleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Folder'**
  String get deleteFolderTitle;

  /// No description provided for @deleteFolderMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" folder? Notes inside will move to All Notes.'**
  String deleteFolderMessage(Object name);

  /// No description provided for @memoryPracticeSection.
  ///
  /// In en, this message translates to:
  /// **'Memory Practice'**
  String get memoryPracticeSection;

  /// No description provided for @flashcardsFeature.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcardsFeature;

  /// No description provided for @quizFeature.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quizFeature;

  /// No description provided for @visualSection.
  ///
  /// In en, this message translates to:
  /// **'Visual'**
  String get visualSection;

  /// No description provided for @mindMapFeature.
  ///
  /// In en, this message translates to:
  /// **'Mind Map'**
  String get mindMapFeature;

  /// No description provided for @transcriptFeature.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get transcriptFeature;

  /// No description provided for @actionsSection.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actionsSection;

  /// No description provided for @editNotesAction.
  ///
  /// In en, this message translates to:
  /// **'Edit notes'**
  String get editNotesAction;

  /// No description provided for @moveToFolderAction.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get moveToFolderAction;

  /// No description provided for @deleteNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String deleteNoteMessage(Object title);

  /// No description provided for @addToFolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to ({folder})'**
  String addToFolderLabel(Object folder);

  /// No description provided for @smartNotesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Notes'**
  String get smartNotesSectionTitle;

  /// No description provided for @keyPointsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Key Points'**
  String get keyPointsSectionTitle;

  /// No description provided for @noteKeyPointsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Create a richer note or edit this one to highlight the main takeaways.'**
  String get noteKeyPointsEmptyState;

  /// No description provided for @noteBodySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Note Body'**
  String get noteBodySectionTitle;

  /// No description provided for @noteBodyEmptyState.
  ///
  /// In en, this message translates to:
  /// **'This note does not have editable content yet.'**
  String get noteBodyEmptyState;

  /// No description provided for @sourceMetadataSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Source Metadata'**
  String get sourceMetadataSectionTitle;

  /// No description provided for @sourceReferencesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Source References'**
  String get sourceReferencesSectionTitle;

  /// No description provided for @transcriptPreviewSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transcript Preview'**
  String get transcriptPreviewSectionTitle;

  /// No description provided for @feynmanModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Feynman'**
  String get feynmanModeLabel;

  /// No description provided for @askAiPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about this note...'**
  String get askAiPromptHint;

  /// No description provided for @sendPromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendPromptLabel;

  /// No description provided for @noteSummaryEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No summary generated for this note yet.'**
  String get noteSummaryEmptyState;

  /// No description provided for @translationLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation language'**
  String get translationLanguageLabel;

  /// No description provided for @translationGeneratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Generating translation...'**
  String get translationGeneratingLabel;

  /// No description provided for @translationGeneratePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Generate Preview'**
  String get translationGeneratePreviewLabel;

  /// No description provided for @translationPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation Preview'**
  String get translationPreviewTitle;

  /// No description provided for @saveTranslatedCopyLabel.
  ///
  /// In en, this message translates to:
  /// **'Save translated copy'**
  String get saveTranslatedCopyLabel;

  /// No description provided for @savingTranslatedCopyLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving copy...'**
  String get savingTranslatedCopyLabel;

  /// No description provided for @translatedCopySourceLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Translation'**
  String get translatedCopySourceLabel;

  /// No description provided for @translationSourceNoteMetadataLabel.
  ///
  /// In en, this message translates to:
  /// **'Translated from note'**
  String get translationSourceNoteMetadataLabel;

  /// No description provided for @translationTargetLanguageMetadataLabel.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get translationTargetLanguageMetadataLabel;

  /// No description provided for @translationSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" saved to your library'**
  String translationSavedSnackbar(Object title);

  /// No description provided for @flashcardsSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left or right to move. Use reveal to check the answer.'**
  String get flashcardsSwipeHint;

  /// No description provided for @studyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get studyPrevious;

  /// No description provided for @studyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get studyNext;

  /// No description provided for @studyShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get studyShowAnswer;

  /// No description provided for @studyHideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Hide answer'**
  String get studyHideAnswer;

  /// No description provided for @studyPromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Prompt'**
  String get studyPromptLabel;

  /// No description provided for @studyAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get studyAnswerLabel;

  /// No description provided for @studyHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get studyHintLabel;

  /// No description provided for @studySourceSnippetLabel.
  ///
  /// In en, this message translates to:
  /// **'Source snippet'**
  String get studySourceSnippetLabel;

  /// No description provided for @studyThinkFirst.
  ///
  /// In en, this message translates to:
  /// **'Think first'**
  String get studyThinkFirst;

  /// No description provided for @studyRecallComplete.
  ///
  /// In en, this message translates to:
  /// **'Recall complete'**
  String get studyRecallComplete;

  /// No description provided for @flashcardsLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcards could not load'**
  String get flashcardsLoadErrorTitle;

  /// No description provided for @flashcardsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No flashcards yet'**
  String get flashcardsEmptyTitle;

  /// No description provided for @flashcardsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create or enrich a note first, then come back to review it as cards.'**
  String get flashcardsEmptyMessage;

  /// No description provided for @studyCardProgress.
  ///
  /// In en, this message translates to:
  /// **'Card {current} / {total}'**
  String studyCardProgress(int current, int total);

  /// No description provided for @studyQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {# Question} other {# Questions}}'**
  String studyQuestionsCount(int count);

  /// No description provided for @studyCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Correct'**
  String studyCorrectCount(int count);

  /// No description provided for @quizLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz could not load'**
  String get quizLoadErrorTitle;

  /// No description provided for @quizEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No quiz questions yet'**
  String get quizEmptyTitle;

  /// No description provided for @quizEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create or enrich a note first, then come back to review it as a quiz.'**
  String get quizEmptyMessage;

  /// No description provided for @studyCurrentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get studyCurrentStatus;

  /// No description provided for @studyCompletedStatus.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get studyCompletedStatus;

  /// No description provided for @studyUpNextStatus.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get studyUpNextStatus;

  /// No description provided for @studyCorrectStatus.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studyCorrectStatus;

  /// No description provided for @studyReviewStatus.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get studyReviewStatus;

  /// No description provided for @studyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studyContinue;

  /// No description provided for @studyFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get studyFinish;

  /// No description provided for @studyQuestionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String studyQuestionNumber(int number);

  /// No description provided for @studyQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String studyQuestionProgress(int current, int total);

  /// No description provided for @quizHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{total} questions ready, {correct} correct so far.'**
  String quizHeroSubtitle(int total, int correct);

  /// No description provided for @quizCompletionSummary.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% correct on {title}'**
  String quizCompletionSummary(int percentage, Object title);

  /// No description provided for @quizCompletionFootnote.
  ///
  /// In en, this message translates to:
  /// **'This score is based on locally generated quiz questions from your saved note.'**
  String get quizCompletionFootnote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'it',
        'ja',
        'pt',
        'ru',
        'tr',
        'vi',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
