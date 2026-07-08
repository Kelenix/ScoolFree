// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ScoolFree';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonError => 'Something went wrong.';

  @override
  String get commonEmpty => 'Nothing to show yet.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeWelcome => 'Welcome to ScoolFree';

  @override
  String get navHome => 'Home';

  @override
  String get navPath => 'Path';

  @override
  String get challengeTitle => 'Weekly challenge';

  @override
  String challengeSubtitle(int count) {
    return '$count questions · bonus XP';
  }

  @override
  String get challengeStart => 'Take the challenge';

  @override
  String get challengeDoneTitle => 'Challenge completed this week!';

  @override
  String get challengeDoneBody => 'Come back next week for a new challenge.';

  @override
  String get homeChallengeCta => 'Take it';

  @override
  String get homeChallengeDone => 'Done ✓';

  @override
  String get leagueTitle => 'League';

  @override
  String get leagueWeeklyRanking => 'This week\'s ranking';

  @override
  String leagueYourRank(int rank, int total) {
    return 'Your position: $rank / $total';
  }

  @override
  String get leaguePromotion => 'Promotion';

  @override
  String get leagueRelegation => 'Relegation';

  @override
  String leagueXp(int xp) {
    return '$xp XP';
  }

  @override
  String homeLeagueSubtitle(String name) {
    return '$name league';
  }

  @override
  String get authSignInTitle => 'Welcome back';

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authNameLabel => 'Your first name';

  @override
  String get authSignInCta => 'Sign in';

  @override
  String get authSignUpCta => 'Create account';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authConfirmEmailPrompt =>
      'Account created! Confirm your email via the link we sent, then sign in.';

  @override
  String get authOrSeparator => 'or';

  @override
  String get authNoAccount => 'No account yet? Sign up';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetCta => 'Send link';

  @override
  String get authResetHint => 'Enter your email: we\'ll send you a reset link.';

  @override
  String get authResetSent =>
      'If an account exists, an email is on its way. Check your inbox.';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authErrorEmailInvalid => 'Enter a valid email.';

  @override
  String get authErrorFieldRequired => 'This field is required.';

  @override
  String get authErrorPasswordShort => 'At least 6 characters.';

  @override
  String get authErrorNameShort => 'Enter at least 2 characters.';

  @override
  String get landingTagline => 'Learn an IT career.\n5 minutes a day.';

  @override
  String get landingSubline => 'Free, fun and effective.';

  @override
  String get landingCta => 'Get started!';

  @override
  String get landingHaveAccount => 'I already have an account';

  @override
  String get onboardingWelcomeTitle => 'Welcome!';

  @override
  String get onboardingWelcomeBody =>
      'Answer a few questions and we\'ll suggest the IT track made for you.';

  @override
  String get onboardingStart => 'Let\'s go';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingGoalTitle => 'Your daily goal?';

  @override
  String get onboardingGoalSubtitle => 'You can change it anytime.';

  @override
  String onboardingGoalOption(int count) {
    return '$count min / day';
  }

  @override
  String get onboardingLevelTitle => 'Your starting level?';

  @override
  String get onboardingLevelTrue => 'True beginner';

  @override
  String get onboardingLevelTrueDesc => 'I\'m starting from scratch.';

  @override
  String get onboardingLevelFalse => 'Near beginner';

  @override
  String get onboardingLevelFalseDesc => 'I already know some basics.';

  @override
  String get onboardingRecommendTitle => 'Your recommended track';

  @override
  String get onboardingRecommendBody => 'Based on your answers, start with:';

  @override
  String get onboardingFinish => 'Start my track';

  @override
  String get professionDeveloppeurWebFrontEnd => 'Front-End Web Developer';

  @override
  String get parcoursTitle => 'My track';

  @override
  String get levelDebutant => 'Beginner';

  @override
  String get levelIntermediaire => 'Intermediate';

  @override
  String get levelAvance => 'Advanced';

  @override
  String parcoursModuleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules',
      one: '1 module',
      zero: 'No modules',
    );
    return '$_temp0';
  }

  @override
  String get parcoursEmpty => 'Content isn\'t available yet. Check back soon.';

  @override
  String get homeOpenTrack => 'Continue my track';

  @override
  String get moduleLessonSoon =>
      'This module\'s lesson and quiz are coming very soon.';

  @override
  String get homeGreeting => 'Ready to level up?';

  @override
  String get homeContinueTitle => 'Continue your track';

  @override
  String get homeDailyGoalTitle => 'Today\'s goal';

  @override
  String homeGoalProgress(int done, int total) {
    return '$done / $total min';
  }

  @override
  String get homeReviewTitle => 'Today\'s reviews';

  @override
  String get homeReviewEmpty => 'Nothing to review yet. Keep it up!';

  @override
  String homeReviewDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions to review',
      one: '1 question to review',
    );
    return '$_temp0';
  }

  @override
  String get homeStatHearts => 'Lives';

  @override
  String get homeStatStreak => 'Streak';

  @override
  String get homeStatXp => 'XP';

  @override
  String get parcoursStart => 'Start';

  @override
  String get parcoursLevelLocked => 'Finish the previous level to unlock';

  @override
  String get parcoursNodeLocked =>
      'Finish the previous module to unlock this one.';

  @override
  String get catalogueTitle => 'Careers';

  @override
  String get catalogueSubtitle => 'Choose the career to learn';

  @override
  String get catalogueActive => 'Active';

  @override
  String get catalogueSwitch => 'Switch career';

  @override
  String get offlineDownload => 'Download for offline';

  @override
  String get offlineDownloaded => 'Available offline';

  @override
  String get offlineDownloading => 'Downloading…';

  @override
  String get offlineDelete => 'Delete pack';

  @override
  String offlineDone(String size) {
    return 'Pack downloaded ($size)';
  }

  @override
  String get offlinePremium => 'Offline download is a Premium feature.';

  @override
  String get offlineWifiHint => 'Wi-Fi download recommended.';

  @override
  String get moduleStartQuiz => 'Start the quiz';

  @override
  String get lessonNext => 'Next';

  @override
  String get lessonAnalogy => 'Analogy';

  @override
  String get lessonIntro => 'Mini-lesson';

  @override
  String lessonDurationMin(int min) {
    return '$min min read';
  }

  @override
  String get quizVerify => 'Check';

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizIncorrect => 'Not quite';

  @override
  String get quizEmpty => 'This module has no questions yet.';

  @override
  String get quizResultTitle => 'Quiz complete!';

  @override
  String get quizGreatJob => 'Great job, keep it up!';

  @override
  String quizScoreLabel(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String quizXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String get quizFinish => 'Finish';

  @override
  String get quizShare => 'Share my score';

  @override
  String get shareCta => 'Share';

  @override
  String shareQuizHeadline(int correct, int total) {
    return '$correct/$total on the quiz!';
  }

  @override
  String shareStreakHeadline(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days day streak!',
      one: '1 day streak!',
    );
    return '$_temp0';
  }

  @override
  String get shareSubline => 'Learning IT careers on ScoolFree';

  @override
  String get shareMessage =>
      'I\'m learning IT careers on ScoolFree, the Duolingo of IT jobs. Join me!';

  @override
  String get profileShare => 'Share my progress';

  @override
  String get heartsOutTitle => 'Out of lives!';

  @override
  String get heartsOutBody =>
      'You\'ve run out of lives. Wait for one to refill, or go unlimited.';

  @override
  String heartsNextRefillIn(String time) {
    return 'Next life in $time';
  }

  @override
  String get heartsWatchAdSoon => 'Watch an ad (soon)';

  @override
  String get heartsWatchAd => 'Watch an ad';

  @override
  String get heartsGoUnlimited => 'Go unlimited';

  @override
  String get commonQuit => 'Quit';

  @override
  String get heartsUnlimited => 'Unlimited';

  @override
  String get glossaryTitle => 'Glossary';

  @override
  String get glossarySearchHint => 'Search a term…';

  @override
  String get glossaryEmpty => 'No term found.';

  @override
  String get glossaryExample => 'Example';

  @override
  String glossaryTermCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terms',
      one: '1 term',
    );
    return '$_temp0';
  }

  @override
  String get glossaryPickLetter => 'Pick a letter';

  @override
  String get profileTitle => 'Profile';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileGlobalProgress => 'Overall progress';

  @override
  String profileModulesDone(int done, int total) {
    return '$done / $total modules';
  }

  @override
  String get profileCurrentLevel => 'Current level';

  @override
  String get profileStatXp => 'XP';

  @override
  String get profileStatStreak => 'Streak';

  @override
  String get profileStatQuizzes => 'Quizzes';

  @override
  String get profileStatAvgScore => 'Avg. score';

  @override
  String get profileStatTime => 'Total time';

  @override
  String profileTimeMinutes(int min) {
    return '$min min';
  }

  @override
  String profilePercent(int pct) {
    return '$pct %';
  }

  @override
  String get profileHistoryTitle => 'Quiz history';

  @override
  String get profileHistoryEmpty => 'No quiz completed yet.';

  @override
  String get profileRankTitle => 'Rank';

  @override
  String profileRankToNext(int xp, String rank) {
    return '$xp XP to $rank rank';
  }

  @override
  String get profileRankMax => 'Top rank reached!';

  @override
  String get profileStreakFreezeTitle => 'Streak freeze';

  @override
  String profileStreakFreezeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count freezes',
      one: '1 freeze',
      zero: 'No freeze',
    );
    return '$_temp0';
  }

  @override
  String get profileStreakFreezeBody =>
      'Protects your streak if you miss a day.';

  @override
  String get profileBadgesTitle => 'Achievements';

  @override
  String profileBadgesProgress(int done, int total) {
    return '$done / $total unlocked';
  }

  @override
  String get badgeUnlocked => 'New achievement unlocked!';

  @override
  String get moduleStartTitle => 'Ready to start?';

  @override
  String get moduleStartSubtitle => 'Mini-lesson then quiz';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get premiumBadge => 'Premium';

  @override
  String get paywallTitle => 'Go Premium';

  @override
  String get paywallSubtitle => 'Learn with no limits';

  @override
  String get paywallBenefitHearts => 'Unlimited lives';

  @override
  String get paywallBenefitNoAds => 'No ads';

  @override
  String get paywallBenefitLevels => 'Intermediate & Advanced levels unlocked';

  @override
  String get paywallBenefitExplanations => 'Detailed teaching explanations';

  @override
  String get paywallBenefitOffline => 'Offline mode';

  @override
  String get paywallBenefitStats => 'Advanced statistics';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallAnnual => 'Annual';

  @override
  String get paywallMonthlyPrice => 'Monthly price';

  @override
  String get paywallAnnualPrice => 'Annual price';

  @override
  String get paywallComingSoon =>
      'Subscriptions are coming very soon. Thanks for your patience!';

  @override
  String get paywallAnnualHint => '2 months free';

  @override
  String get paywallSubscribe => 'Subscribe';

  @override
  String get paywallActive => 'You are Premium. Thank you!';

  @override
  String get paywallManage => 'Manage / cancel';

  @override
  String get paywallDevNote =>
      'Real payment via RevenueCat (to be configured). Here the subscription is simulated to test Premium features.';

  @override
  String get settingsPremium => 'Premium subscription';

  @override
  String get settingsPremiumActive => 'Active';

  @override
  String get settingsPremiumInactive => 'Free';

  @override
  String get settingsSimulatePremium => 'Simulate Premium (dev)';

  @override
  String get premiumLockedTitle => 'Premium content';

  @override
  String get premiumLockedBody => 'Go Premium to unlock this level.';

  @override
  String get premiumExplanationTeaser =>
      'Go Premium for the detailed explanation.';

  @override
  String get settingsReferral => 'Refer a friend';

  @override
  String get referralTitle => 'Referral';

  @override
  String get referralReward =>
      '3 free days of Premium, for you and your friend.';

  @override
  String get referralYourCode => 'Your referral code';

  @override
  String get referralShare => 'Share my code';

  @override
  String get referralCopied => 'Code copied';

  @override
  String referralShareMessage(String code) {
    return 'Join me on ScoolFree, the Duolingo of IT careers! Use my code $code for 3 free days of Premium.';
  }

  @override
  String get referralEnterTitle => 'Got a code?';

  @override
  String get referralEnterHint => 'Enter a friend\'s code';

  @override
  String get referralRedeem => 'Redeem code';

  @override
  String referralCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people referred',
      one: '1 person referred',
      zero: 'No referrals',
    );
    return '$_temp0';
  }

  @override
  String get referralSuccess => 'Great! 3 days of Premium unlocked.';

  @override
  String get referralErrorOwn => 'That\'s your own code.';

  @override
  String get referralErrorRedeemed => 'You\'ve already used a referral code.';

  @override
  String get referralErrorEmpty => 'Enter a code.';

  @override
  String get referralServerNote =>
      'Referral counting and the referrer reward will activate with your online account.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSectionLearning => 'Learning';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsSectionLegal => 'Legal';

  @override
  String get settingsSectionDanger => 'Danger zone';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsNotConnected => 'Not signed in (dev mode)';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String settingsGoalMinutes(int min) {
    return '$min min / day';
  }

  @override
  String get settingsLevel => 'Starting level';

  @override
  String get settingsDailyReminder => 'Daily reminder';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get notifReminderTitle => 'Time to learn!';

  @override
  String get notifReminderBody => 'Do today\'s lesson and keep your streak.';

  @override
  String get settingsLanguage => 'Interface language';

  @override
  String get settingsLangSystem => 'Automatic (system)';

  @override
  String get settingsLangFr => 'Français';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsDeleteAccount => 'Delete my account';

  @override
  String get settingsDeleteConfirmTitle => 'Delete account?';

  @override
  String get settingsDeleteConfirmBody =>
      'This action is irreversible. All your data (progress, history, settings) will be erased.';

  @override
  String get settingsEditName => 'Edit name';

  @override
  String get commonOpen => 'Open';

  @override
  String get settingsSectionPublicProfile => 'Public profile';

  @override
  String get settingsPublicProfileToggle => 'Make my profile public';

  @override
  String get settingsPublicProfileHint =>
      'Shareable via a code. You choose what\'s visible.';

  @override
  String get settingsPublicShowParcours => 'Show my paths';

  @override
  String get settingsPublicShowBadges => 'Show my badges';

  @override
  String get settingsPublicShowRank => 'Show my rank';

  @override
  String get settingsPublicShowStats => 'Show my stats';

  @override
  String get settingsPublicCode => 'My profile code';

  @override
  String get settingsPublicView => 'View my public profile';

  @override
  String get settingsPublicOpen => 'Open a profile';

  @override
  String get settingsPublicOpenHint => 'Enter a profile code';

  @override
  String get publicProfileTitle => 'Public profile';

  @override
  String get publicProfileNotAvailable =>
      'This profile is not public or does not exist.';

  @override
  String get publicProfileParcoursTitle => 'Learning paths';

  @override
  String publicProfileModulesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules completed',
      one: '1 module completed',
      zero: 'No module completed',
    );
    return '$_temp0';
  }

  @override
  String publicProfileShareMessage(String code) {
    return 'Check out my ScoolFree profile! Open the app, Settings → Open a profile, and enter my code: $code';
  }

  @override
  String get legalPrivacyBody =>
      'Privacy policy content to finalize before release (data processing, GDPR legal basis, access/rectification/erasure rights, data controller contact).';

  @override
  String get legalTermsBody =>
      'Terms of use to finalize before release (service scope, account, subscription, liability, governing law).';
}
