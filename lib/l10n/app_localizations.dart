import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('en'),
    Locale('fr'),
  ];

  /// Nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'ScoolFree'**
  String get appName;

  /// Libellé du bouton principal de progression
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// Bouton de nouvelle tentative après une erreur
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// État de chargement générique
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// Message d'erreur générique
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get commonError;

  /// État vide générique
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher pour le moment.'**
  String get commonEmpty;

  /// Titre de l'écran d'accueil
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTitle;

  /// Message d'accueil du MVP
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur ScoolFree'**
  String get homeWelcome;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navPath.
  ///
  /// In fr, this message translates to:
  /// **'Parcours'**
  String get navPath;

  /// No description provided for @challengeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Défi de la semaine'**
  String get challengeTitle;

  /// No description provided for @challengeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count} questions · XP bonus'**
  String challengeSubtitle(int count);

  /// No description provided for @challengeStart.
  ///
  /// In fr, this message translates to:
  /// **'Relever le défi'**
  String get challengeStart;

  /// No description provided for @challengeDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Défi relevé cette semaine !'**
  String get challengeDoneTitle;

  /// No description provided for @challengeDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Reviens la semaine prochaine pour un nouveau défi.'**
  String get challengeDoneBody;

  /// No description provided for @homeChallengeCta.
  ///
  /// In fr, this message translates to:
  /// **'Relever'**
  String get homeChallengeCta;

  /// No description provided for @homeChallengeDone.
  ///
  /// In fr, this message translates to:
  /// **'Relevé ✓'**
  String get homeChallengeDone;

  /// No description provided for @leagueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ligue'**
  String get leagueTitle;

  /// No description provided for @leagueWeeklyRanking.
  ///
  /// In fr, this message translates to:
  /// **'Classement de la semaine'**
  String get leagueWeeklyRanking;

  /// No description provided for @leagueYourRank.
  ///
  /// In fr, this message translates to:
  /// **'Ta position : {rank} / {total}'**
  String leagueYourRank(int rank, int total);

  /// No description provided for @leaguePromotion.
  ///
  /// In fr, this message translates to:
  /// **'Promotion'**
  String get leaguePromotion;

  /// No description provided for @leagueRelegation.
  ///
  /// In fr, this message translates to:
  /// **'Relégation'**
  String get leagueRelegation;

  /// No description provided for @leagueXp.
  ///
  /// In fr, this message translates to:
  /// **'{xp} XP'**
  String leagueXp(int xp);

  /// No description provided for @homeLeagueSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ligue {name}'**
  String homeLeagueSubtitle(String name);

  /// No description provided for @authSignInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Content de te revoir'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton compte'**
  String get authSignUpTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPasswordLabel;

  /// No description provided for @authNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ton prénom'**
  String get authNameLabel;

  /// No description provided for @authSignInCta.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authSignInCta;

  /// No description provided for @authSignUpCta.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get authSignUpCta;

  /// No description provided for @authForgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authForgotPassword;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authConfirmEmailPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Compte créé ! Confirme ton email via le lien reçu, puis connecte-toi.'**
  String get authConfirmEmailPrompt;

  /// No description provided for @authOrSeparator.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get authOrSeparator;

  /// No description provided for @authNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? Inscris-toi'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Connecte-toi'**
  String get authHaveAccount;

  /// No description provided for @authResetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser le mot de passe'**
  String get authResetTitle;

  /// No description provided for @authResetCta.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get authResetCta;

  /// No description provided for @authResetHint.
  ///
  /// In fr, this message translates to:
  /// **'Entre ton email : nous t\'enverrons un lien de réinitialisation.'**
  String get authResetHint;

  /// No description provided for @authResetSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe, un email vient de partir. Vérifie ta boîte.'**
  String get authResetSent;

  /// No description provided for @authSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get authSignOut;

  /// No description provided for @authErrorEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entre un email valide.'**
  String get authErrorEmailInvalid;

  /// No description provided for @authErrorFieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est requis.'**
  String get authErrorFieldRequired;

  /// No description provided for @authErrorPasswordShort.
  ///
  /// In fr, this message translates to:
  /// **'6 caractères minimum.'**
  String get authErrorPasswordShort;

  /// No description provided for @authErrorNameShort.
  ///
  /// In fr, this message translates to:
  /// **'Entre au moins 2 caractères.'**
  String get authErrorNameShort;

  /// No description provided for @landingTagline.
  ///
  /// In fr, this message translates to:
  /// **'Apprends un métier de l\'informatique.\n5 minutes par jour.'**
  String get landingTagline;

  /// No description provided for @landingSubline.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit, ludique et efficace.'**
  String get landingSubline;

  /// No description provided for @landingCta.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti !'**
  String get landingCta;

  /// No description provided for @landingHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get landingHaveAccount;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In fr, this message translates to:
  /// **'Réponds à quelques questions : on te proposera le parcours IT fait pour toi.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti'**
  String get onboardingStart;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get onboardingNext;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton objectif quotidien ?'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tu pourras le modifier à tout moment.'**
  String get onboardingGoalSubtitle;

  /// No description provided for @onboardingGoalOption.
  ///
  /// In fr, this message translates to:
  /// **'{count} min / jour'**
  String onboardingGoalOption(int count);

  /// No description provided for @onboardingLevelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton niveau de départ ?'**
  String get onboardingLevelTitle;

  /// No description provided for @onboardingLevelTrue.
  ///
  /// In fr, this message translates to:
  /// **'Vrai débutant'**
  String get onboardingLevelTrue;

  /// No description provided for @onboardingLevelTrueDesc.
  ///
  /// In fr, this message translates to:
  /// **'Je pars de zéro.'**
  String get onboardingLevelTrueDesc;

  /// No description provided for @onboardingLevelFalse.
  ///
  /// In fr, this message translates to:
  /// **'Faux débutant'**
  String get onboardingLevelFalse;

  /// No description provided for @onboardingLevelFalseDesc.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà quelques bases.'**
  String get onboardingLevelFalseDesc;

  /// No description provided for @onboardingRecommendTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton parcours recommandé'**
  String get onboardingRecommendTitle;

  /// No description provided for @onboardingRecommendBody.
  ///
  /// In fr, this message translates to:
  /// **'D\'après tes réponses, commence par :'**
  String get onboardingRecommendBody;

  /// No description provided for @onboardingFinish.
  ///
  /// In fr, this message translates to:
  /// **'Commencer mon parcours'**
  String get onboardingFinish;

  /// No description provided for @professionDeveloppeurWebFrontEnd.
  ///
  /// In fr, this message translates to:
  /// **'Développeur Web Front-End'**
  String get professionDeveloppeurWebFrontEnd;

  /// No description provided for @parcoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon parcours'**
  String get parcoursTitle;

  /// No description provided for @levelDebutant.
  ///
  /// In fr, this message translates to:
  /// **'Débutant'**
  String get levelDebutant;

  /// No description provided for @levelIntermediaire.
  ///
  /// In fr, this message translates to:
  /// **'Intermédiaire'**
  String get levelIntermediaire;

  /// No description provided for @levelAvance.
  ///
  /// In fr, this message translates to:
  /// **'Avancé'**
  String get levelAvance;

  /// No description provided for @parcoursModuleCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun module} =1{1 module} other{{count} modules}}'**
  String parcoursModuleCount(int count);

  /// No description provided for @parcoursEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu n\'est pas encore disponible. Réessaie bientôt.'**
  String get parcoursEmpty;

  /// No description provided for @homeOpenTrack.
  ///
  /// In fr, this message translates to:
  /// **'Continuer mon parcours'**
  String get homeOpenTrack;

  /// No description provided for @moduleLessonSoon.
  ///
  /// In fr, this message translates to:
  /// **'La leçon et le quiz de ce module arrivent très bientôt.'**
  String get moduleLessonSoon;

  /// No description provided for @homeGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à progresser ?'**
  String get homeGreeting;

  /// No description provided for @homeContinueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Continue ton parcours'**
  String get homeContinueTitle;

  /// No description provided for @homeDailyGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Objectif du jour'**
  String get homeDailyGoalTitle;

  /// No description provided for @homeGoalProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} / {total} min'**
  String homeGoalProgress(int done, int total);

  /// No description provided for @homeReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Révisions du jour'**
  String get homeReviewTitle;

  /// No description provided for @homeReviewEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à réviser pour l\'instant. Continue comme ça !'**
  String get homeReviewEmpty;

  /// No description provided for @homeReviewDue.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 question à réviser} other{{count} questions à réviser}}'**
  String homeReviewDue(int count);

  /// No description provided for @homeStatHearts.
  ///
  /// In fr, this message translates to:
  /// **'Vies'**
  String get homeStatHearts;

  /// No description provided for @homeStatStreak.
  ///
  /// In fr, this message translates to:
  /// **'Série'**
  String get homeStatStreak;

  /// No description provided for @homeStatXp.
  ///
  /// In fr, this message translates to:
  /// **'XP'**
  String get homeStatXp;

  /// No description provided for @parcoursStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get parcoursStart;

  /// No description provided for @parcoursLevelLocked.
  ///
  /// In fr, this message translates to:
  /// **'Termine le niveau précédent pour débloquer'**
  String get parcoursLevelLocked;

  /// No description provided for @parcoursNodeLocked.
  ///
  /// In fr, this message translates to:
  /// **'Termine le module précédent pour débloquer celui-ci.'**
  String get parcoursNodeLocked;

  /// No description provided for @catalogueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Métiers'**
  String get catalogueTitle;

  /// No description provided for @catalogueSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisis le métier à apprendre'**
  String get catalogueSubtitle;

  /// No description provided for @catalogueActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get catalogueActive;

  /// No description provided for @catalogueSwitch.
  ///
  /// In fr, this message translates to:
  /// **'Changer de métier'**
  String get catalogueSwitch;

  /// No description provided for @offlineDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger pour le hors-ligne'**
  String get offlineDownload;

  /// No description provided for @offlineDownloaded.
  ///
  /// In fr, this message translates to:
  /// **'Disponible hors-ligne'**
  String get offlineDownloaded;

  /// No description provided for @offlineDownloading.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement…'**
  String get offlineDownloading;

  /// No description provided for @offlineDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le pack'**
  String get offlineDelete;

  /// No description provided for @offlineDone.
  ///
  /// In fr, this message translates to:
  /// **'Pack téléchargé ({size})'**
  String offlineDone(String size);

  /// No description provided for @offlinePremium.
  ///
  /// In fr, this message translates to:
  /// **'Le téléchargement hors-ligne est une fonctionnalité Premium.'**
  String get offlinePremium;

  /// No description provided for @offlineWifiHint.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement recommandé en Wi-Fi.'**
  String get offlineWifiHint;

  /// No description provided for @moduleStartQuiz.
  ///
  /// In fr, this message translates to:
  /// **'Commencer le quiz'**
  String get moduleStartQuiz;

  /// No description provided for @lessonNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get lessonNext;

  /// No description provided for @lessonAnalogy.
  ///
  /// In fr, this message translates to:
  /// **'Analogie'**
  String get lessonAnalogy;

  /// No description provided for @lessonIntro.
  ///
  /// In fr, this message translates to:
  /// **'Mini-leçon'**
  String get lessonIntro;

  /// No description provided for @lessonDurationMin.
  ///
  /// In fr, this message translates to:
  /// **'{min} min de lecture'**
  String lessonDurationMin(int min);

  /// No description provided for @quizVerify.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get quizVerify;

  /// No description provided for @quizCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Correct !'**
  String get quizCorrect;

  /// No description provided for @quizIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Pas tout à fait'**
  String get quizIncorrect;

  /// No description provided for @quizEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ce module n\'a pas encore de questions.'**
  String get quizEmpty;

  /// No description provided for @quizResultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quiz terminé !'**
  String get quizResultTitle;

  /// No description provided for @quizGreatJob.
  ///
  /// In fr, this message translates to:
  /// **'Beau travail, continue comme ça !'**
  String get quizGreatJob;

  /// No description provided for @quizScoreLabel.
  ///
  /// In fr, this message translates to:
  /// **'{correct} / {total} bonnes réponses'**
  String quizScoreLabel(int correct, int total);

  /// No description provided for @quizXpEarned.
  ///
  /// In fr, this message translates to:
  /// **'+{xp} XP'**
  String quizXpEarned(int xp);

  /// No description provided for @quizFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get quizFinish;

  /// No description provided for @quizShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager mon score'**
  String get quizShare;

  /// No description provided for @shareCta.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareCta;

  /// No description provided for @shareQuizHeadline.
  ///
  /// In fr, this message translates to:
  /// **'{correct}/{total} au quiz !'**
  String shareQuizHeadline(int correct, int total);

  /// No description provided for @shareStreakHeadline.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{1 jour de série !} other{{days} jours de série !}}'**
  String shareStreakHeadline(int days);

  /// No description provided for @shareSubline.
  ///
  /// In fr, this message translates to:
  /// **'J\'apprends les métiers IT sur ScoolFree'**
  String get shareSubline;

  /// No description provided for @shareMessage.
  ///
  /// In fr, this message translates to:
  /// **'J\'apprends les métiers de l\'informatique sur ScoolFree, le Duolingo des métiers IT. Rejoins-moi !'**
  String get shareMessage;

  /// No description provided for @profileShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager ma progression'**
  String get profileShare;

  /// No description provided for @heartsOutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plus de vies !'**
  String get heartsOutTitle;

  /// No description provided for @heartsOutBody.
  ///
  /// In fr, this message translates to:
  /// **'Tu as perdu toutes tes vies. Attends qu\'une vie se recharge, ou passe en illimité.'**
  String get heartsOutBody;

  /// No description provided for @heartsNextRefillIn.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine vie dans {time}'**
  String heartsNextRefillIn(String time);

  /// No description provided for @heartsWatchAdSoon.
  ///
  /// In fr, this message translates to:
  /// **'Regarder une pub (bientôt)'**
  String get heartsWatchAdSoon;

  /// No description provided for @heartsWatchAd.
  ///
  /// In fr, this message translates to:
  /// **'Regarder une pub'**
  String get heartsWatchAd;

  /// No description provided for @heartsGoUnlimited.
  ///
  /// In fr, this message translates to:
  /// **'Passer en illimité'**
  String get heartsGoUnlimited;

  /// No description provided for @commonQuit.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get commonQuit;

  /// No description provided for @heartsUnlimited.
  ///
  /// In fr, this message translates to:
  /// **'Illimité'**
  String get heartsUnlimited;

  /// No description provided for @glossaryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Glossaire'**
  String get glossaryTitle;

  /// No description provided for @glossarySearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un terme…'**
  String get glossarySearchHint;

  /// No description provided for @glossaryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun terme trouvé.'**
  String get glossaryEmpty;

  /// No description provided for @glossaryExample.
  ///
  /// In fr, this message translates to:
  /// **'Exemple'**
  String get glossaryExample;

  /// No description provided for @glossaryTermCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 terme} other{{count} termes}}'**
  String glossaryTermCount(int count);

  /// No description provided for @glossaryPickLetter.
  ///
  /// In fr, this message translates to:
  /// **'Choisis une lettre'**
  String get glossaryPickLetter;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileMemberSince.
  ///
  /// In fr, this message translates to:
  /// **'Membre depuis {date}'**
  String profileMemberSince(String date);

  /// No description provided for @profileGlobalProgress.
  ///
  /// In fr, this message translates to:
  /// **'Progression globale'**
  String get profileGlobalProgress;

  /// No description provided for @profileModulesDone.
  ///
  /// In fr, this message translates to:
  /// **'{done} / {total} modules'**
  String profileModulesDone(int done, int total);

  /// No description provided for @profileCurrentLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau actuel'**
  String get profileCurrentLevel;

  /// No description provided for @profileStatXp.
  ///
  /// In fr, this message translates to:
  /// **'XP'**
  String get profileStatXp;

  /// No description provided for @profileStatStreak.
  ///
  /// In fr, this message translates to:
  /// **'Série'**
  String get profileStatStreak;

  /// No description provided for @profileStatQuizzes.
  ///
  /// In fr, this message translates to:
  /// **'Quiz'**
  String get profileStatQuizzes;

  /// No description provided for @profileStatAvgScore.
  ///
  /// In fr, this message translates to:
  /// **'Score moyen'**
  String get profileStatAvgScore;

  /// No description provided for @profileStatTime.
  ///
  /// In fr, this message translates to:
  /// **'Temps total'**
  String get profileStatTime;

  /// No description provided for @profileTimeMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{min} min'**
  String profileTimeMinutes(int min);

  /// No description provided for @profilePercent.
  ///
  /// In fr, this message translates to:
  /// **'{pct} %'**
  String profilePercent(int pct);

  /// No description provided for @profileHistoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique des quiz'**
  String get profileHistoryTitle;

  /// No description provided for @profileHistoryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun quiz terminé pour l\'instant.'**
  String get profileHistoryEmpty;

  /// No description provided for @profileRankTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rang'**
  String get profileRankTitle;

  /// No description provided for @profileRankToNext.
  ///
  /// In fr, this message translates to:
  /// **'{xp} XP jusqu\'au rang {rank}'**
  String profileRankToNext(int xp, String rank);

  /// No description provided for @profileRankMax.
  ///
  /// In fr, this message translates to:
  /// **'Rang maximal atteint !'**
  String get profileRankMax;

  /// No description provided for @profileStreakFreezeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Protection de série'**
  String get profileStreakFreezeTitle;

  /// No description provided for @profileStreakFreezeCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune protection} =1{1 protection} other{{count} protections}}'**
  String profileStreakFreezeCount(int count);

  /// No description provided for @profileStreakFreezeBody.
  ///
  /// In fr, this message translates to:
  /// **'Protège ta série si tu manques un jour.'**
  String get profileStreakFreezeBody;

  /// No description provided for @profileBadgesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Succès'**
  String get profileBadgesTitle;

  /// No description provided for @profileBadgesProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} / {total} débloqués'**
  String profileBadgesProgress(int done, int total);

  /// No description provided for @badgeUnlocked.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau succès débloqué !'**
  String get badgeUnlocked;

  /// No description provided for @moduleStartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à commencer ?'**
  String get moduleStartTitle;

  /// No description provided for @moduleStartSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Mini-leçon puis quiz'**
  String get moduleStartSubtitle;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @premiumBadge.
  ///
  /// In fr, this message translates to:
  /// **'Premium'**
  String get premiumBadge;

  /// No description provided for @paywallTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passe en Premium'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Apprends sans aucune limite'**
  String get paywallSubtitle;

  /// No description provided for @paywallBenefitHearts.
  ///
  /// In fr, this message translates to:
  /// **'Vies illimitées'**
  String get paywallBenefitHearts;

  /// No description provided for @paywallBenefitNoAds.
  ///
  /// In fr, this message translates to:
  /// **'Zéro publicité'**
  String get paywallBenefitNoAds;

  /// No description provided for @paywallBenefitLevels.
  ///
  /// In fr, this message translates to:
  /// **'Niveaux Intermédiaire & Avancé débloqués'**
  String get paywallBenefitLevels;

  /// No description provided for @paywallBenefitExplanations.
  ///
  /// In fr, this message translates to:
  /// **'Explications pédagogiques détaillées'**
  String get paywallBenefitExplanations;

  /// No description provided for @paywallBenefitOffline.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors-ligne'**
  String get paywallBenefitOffline;

  /// No description provided for @paywallBenefitStats.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques avancées'**
  String get paywallBenefitStats;

  /// No description provided for @paywallMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Mensuel'**
  String get paywallMonthly;

  /// No description provided for @paywallAnnual.
  ///
  /// In fr, this message translates to:
  /// **'Annuel'**
  String get paywallAnnual;

  /// No description provided for @paywallMonthlyPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix mensuel'**
  String get paywallMonthlyPrice;

  /// No description provided for @paywallAnnualPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix annuel'**
  String get paywallAnnualPrice;

  /// No description provided for @paywallComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Les abonnements arrivent très bientôt. Merci de ta patience !'**
  String get paywallComingSoon;

  /// No description provided for @paywallAnnualHint.
  ///
  /// In fr, this message translates to:
  /// **'2 mois offerts'**
  String get paywallAnnualHint;

  /// No description provided for @paywallSubscribe.
  ///
  /// In fr, this message translates to:
  /// **'S\'abonner'**
  String get paywallSubscribe;

  /// No description provided for @paywallActive.
  ///
  /// In fr, this message translates to:
  /// **'Tu es Premium. Merci !'**
  String get paywallActive;

  /// No description provided for @paywallManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer / annuler'**
  String get paywallManage;

  /// No description provided for @paywallDevNote.
  ///
  /// In fr, this message translates to:
  /// **'Paiement réel via RevenueCat (à configurer). Ici, l\'abonnement est simulé pour tester les fonctionnalités Premium.'**
  String get paywallDevNote;

  /// No description provided for @settingsPremium.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement Premium'**
  String get settingsPremium;

  /// No description provided for @settingsPremiumActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get settingsPremiumActive;

  /// No description provided for @settingsPremiumInactive.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit'**
  String get settingsPremiumInactive;

  /// No description provided for @settingsSimulatePremium.
  ///
  /// In fr, this message translates to:
  /// **'Simuler Premium (dev)'**
  String get settingsSimulatePremium;

  /// No description provided for @premiumLockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contenu Premium'**
  String get premiumLockedTitle;

  /// No description provided for @premiumLockedBody.
  ///
  /// In fr, this message translates to:
  /// **'Passe en Premium pour débloquer ce niveau.'**
  String get premiumLockedBody;

  /// No description provided for @premiumExplanationTeaser.
  ///
  /// In fr, this message translates to:
  /// **'Passe en Premium pour l\'explication détaillée.'**
  String get premiumExplanationTeaser;

  /// No description provided for @settingsReferral.
  ///
  /// In fr, this message translates to:
  /// **'Parrainer un ami'**
  String get settingsReferral;

  /// No description provided for @referralTitle.
  ///
  /// In fr, this message translates to:
  /// **'Parrainage'**
  String get referralTitle;

  /// No description provided for @referralReward.
  ///
  /// In fr, this message translates to:
  /// **'3 jours de Premium offerts, pour toi et ton ami.'**
  String get referralReward;

  /// No description provided for @referralYourCode.
  ///
  /// In fr, this message translates to:
  /// **'Ton code de parrainage'**
  String get referralYourCode;

  /// No description provided for @referralShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager mon code'**
  String get referralShare;

  /// No description provided for @referralCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié'**
  String get referralCopied;

  /// No description provided for @referralShareMessage.
  ///
  /// In fr, this message translates to:
  /// **'Rejoins-moi sur ScoolFree, le Duolingo des métiers IT ! Utilise mon code {code} pour 3 jours de Premium offerts.'**
  String referralShareMessage(String code);

  /// No description provided for @referralEnterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tu as reçu un code ?'**
  String get referralEnterTitle;

  /// No description provided for @referralEnterHint.
  ///
  /// In fr, this message translates to:
  /// **'Entre le code d\'un ami'**
  String get referralEnterHint;

  /// No description provided for @referralRedeem.
  ///
  /// In fr, this message translates to:
  /// **'Valider le code'**
  String get referralRedeem;

  /// No description provided for @referralCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun parrainage} =1{1 personne parrainée} other{{count} personnes parrainées}}'**
  String referralCount(int count);

  /// No description provided for @referralSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Bravo ! 3 jours de Premium débloqués.'**
  String get referralSuccess;

  /// No description provided for @referralErrorOwn.
  ///
  /// In fr, this message translates to:
  /// **'C\'est ton propre code.'**
  String get referralErrorOwn;

  /// No description provided for @referralErrorRedeemed.
  ///
  /// In fr, this message translates to:
  /// **'Tu as déjà utilisé un code de parrainage.'**
  String get referralErrorRedeemed;

  /// No description provided for @referralErrorEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Entre un code.'**
  String get referralErrorEmpty;

  /// No description provided for @referralServerNote.
  ///
  /// In fr, this message translates to:
  /// **'Le comptage des parrainages et la récompense du parrain s\'activeront avec ton compte en ligne.'**
  String get referralServerNote;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsSectionAccount;

  /// No description provided for @settingsSectionLearning.
  ///
  /// In fr, this message translates to:
  /// **'Apprentissage'**
  String get settingsSectionLearning;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsSectionLegal.
  ///
  /// In fr, this message translates to:
  /// **'Légal'**
  String get settingsSectionLegal;

  /// No description provided for @settingsSectionDanger.
  ///
  /// In fr, this message translates to:
  /// **'Zone sensible'**
  String get settingsSectionDanger;

  /// No description provided for @settingsName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get settingsName;

  /// No description provided for @settingsEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get settingsEmail;

  /// No description provided for @settingsNotConnected.
  ///
  /// In fr, this message translates to:
  /// **'Non connecté (mode dev)'**
  String get settingsNotConnected;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In fr, this message translates to:
  /// **'Objectif quotidien'**
  String get settingsDailyGoal;

  /// No description provided for @settingsGoalMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{min} min / jour'**
  String settingsGoalMinutes(int min);

  /// No description provided for @settingsLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau de départ'**
  String get settingsLevel;

  /// No description provided for @settingsDailyReminder.
  ///
  /// In fr, this message translates to:
  /// **'Rappel quotidien'**
  String get settingsDailyReminder;

  /// No description provided for @settingsReminderTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure du rappel'**
  String get settingsReminderTime;

  /// No description provided for @notifReminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'C\'est l\'heure d\'apprendre !'**
  String get notifReminderTitle;

  /// No description provided for @notifReminderBody.
  ///
  /// In fr, this message translates to:
  /// **'Fais ta leçon du jour et garde ta série.'**
  String get notifReminderBody;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'interface'**
  String get settingsLanguage;

  /// No description provided for @settingsLangSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique (système)'**
  String get settingsLangSystem;

  /// No description provided for @settingsLangFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLangFr;

  /// No description provided for @settingsLangEn.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get settingsLangEn;

  /// No description provided for @settingsPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get settingsTerms;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le compte ?'**
  String get settingsDeleteConfirmTitle;

  /// No description provided for @settingsDeleteConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible. Toutes tes données (progression, historique, réglages) seront effacées.'**
  String get settingsDeleteConfirmBody;

  /// No description provided for @settingsEditName.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le nom'**
  String get settingsEditName;

  /// No description provided for @commonOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get commonOpen;

  /// No description provided for @settingsSectionPublicProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil public'**
  String get settingsSectionPublicProfile;

  /// No description provided for @settingsPublicProfileToggle.
  ///
  /// In fr, this message translates to:
  /// **'Rendre mon profil public'**
  String get settingsPublicProfileToggle;

  /// No description provided for @settingsPublicProfileHint.
  ///
  /// In fr, this message translates to:
  /// **'Partageable via un code. Tu choisis ce qui est visible.'**
  String get settingsPublicProfileHint;

  /// No description provided for @settingsPublicShowParcours.
  ///
  /// In fr, this message translates to:
  /// **'Afficher mes parcours'**
  String get settingsPublicShowParcours;

  /// No description provided for @settingsPublicShowBadges.
  ///
  /// In fr, this message translates to:
  /// **'Afficher mes badges'**
  String get settingsPublicShowBadges;

  /// No description provided for @settingsPublicShowRank.
  ///
  /// In fr, this message translates to:
  /// **'Afficher mon rang'**
  String get settingsPublicShowRank;

  /// No description provided for @settingsPublicShowStats.
  ///
  /// In fr, this message translates to:
  /// **'Afficher mes statistiques'**
  String get settingsPublicShowStats;

  /// No description provided for @settingsPublicCode.
  ///
  /// In fr, this message translates to:
  /// **'Mon code profil'**
  String get settingsPublicCode;

  /// No description provided for @settingsPublicView.
  ///
  /// In fr, this message translates to:
  /// **'Voir mon profil public'**
  String get settingsPublicView;

  /// No description provided for @settingsPublicOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir un profil'**
  String get settingsPublicOpen;

  /// No description provided for @settingsPublicOpenHint.
  ///
  /// In fr, this message translates to:
  /// **'Saisis un code profil'**
  String get settingsPublicOpenHint;

  /// No description provided for @publicProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil public'**
  String get publicProfileTitle;

  /// No description provided for @publicProfileNotAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce profil n\'est pas public ou n\'existe pas.'**
  String get publicProfileNotAvailable;

  /// No description provided for @publicProfileParcoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'Parcours'**
  String get publicProfileParcoursTitle;

  /// No description provided for @publicProfileModulesCompleted.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun module terminé} =1{1 module terminé} other{{count} modules terminés}}'**
  String publicProfileModulesCompleted(int count);

  /// No description provided for @publicProfileShareMessage.
  ///
  /// In fr, this message translates to:
  /// **'Découvre mon profil ScoolFree ! Ouvre l\'app, Paramètres → Ouvrir un profil, et saisis mon code : {code}'**
  String publicProfileShareMessage(String code);

  /// No description provided for @legalPrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Contenu de la politique de confidentialité à finaliser avant publication (traitement des données, base légale RGPD, droits d\'accès/rectification/suppression, contact du responsable de traitement).'**
  String get legalPrivacyBody;

  /// No description provided for @legalTermsBody.
  ///
  /// In fr, this message translates to:
  /// **'Conditions générales d\'utilisation à finaliser avant publication (objet du service, compte, abonnement, responsabilités, droit applicable).'**
  String get legalTermsBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
