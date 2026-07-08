// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'ScoolFree';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonError => 'Une erreur est survenue.';

  @override
  String get commonEmpty => 'Rien à afficher pour le moment.';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get homeWelcome => 'Bienvenue sur ScoolFree';

  @override
  String get navHome => 'Accueil';

  @override
  String get navPath => 'Parcours';

  @override
  String get challengeTitle => 'Défi de la semaine';

  @override
  String challengeSubtitle(int count) {
    return '$count questions · XP bonus';
  }

  @override
  String get challengeStart => 'Relever le défi';

  @override
  String get challengeDoneTitle => 'Défi relevé cette semaine !';

  @override
  String get challengeDoneBody =>
      'Reviens la semaine prochaine pour un nouveau défi.';

  @override
  String get homeChallengeCta => 'Relever';

  @override
  String get homeChallengeDone => 'Relevé ✓';

  @override
  String get leagueTitle => 'Ligue';

  @override
  String get leagueWeeklyRanking => 'Classement de la semaine';

  @override
  String leagueYourRank(int rank, int total) {
    return 'Ta position : $rank / $total';
  }

  @override
  String get leaguePromotion => 'Promotion';

  @override
  String get leagueRelegation => 'Relégation';

  @override
  String leagueXp(int xp) {
    return '$xp XP';
  }

  @override
  String homeLeagueSubtitle(String name) {
    return 'Ligue $name';
  }

  @override
  String get authSignInTitle => 'Content de te revoir';

  @override
  String get authSignUpTitle => 'Crée ton compte';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authNameLabel => 'Ton prénom';

  @override
  String get authSignInCta => 'Se connecter';

  @override
  String get authSignUpCta => 'Créer mon compte';

  @override
  String get authForgotPassword => 'Mot de passe oublié ?';

  @override
  String get authContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authConfirmEmailPrompt =>
      'Compte créé ! Confirme ton email via le lien reçu, puis connecte-toi.';

  @override
  String get authOrSeparator => 'ou';

  @override
  String get authNoAccount => 'Pas encore de compte ? Inscris-toi';

  @override
  String get authHaveAccount => 'Déjà un compte ? Connecte-toi';

  @override
  String get authResetTitle => 'Réinitialiser le mot de passe';

  @override
  String get authResetCta => 'Envoyer le lien';

  @override
  String get authResetHint =>
      'Entre ton email : nous t\'enverrons un lien de réinitialisation.';

  @override
  String get authResetSent =>
      'Si un compte existe, un email vient de partir. Vérifie ta boîte.';

  @override
  String get authSignOut => 'Se déconnecter';

  @override
  String get authErrorEmailInvalid => 'Entre un email valide.';

  @override
  String get authErrorFieldRequired => 'Ce champ est requis.';

  @override
  String get authErrorPasswordShort => '6 caractères minimum.';

  @override
  String get authErrorNameShort => 'Entre au moins 2 caractères.';

  @override
  String get landingTagline =>
      'Apprends un métier de l\'informatique.\n5 minutes par jour.';

  @override
  String get landingSubline => 'Gratuit, ludique et efficace.';

  @override
  String get landingCta => 'C\'est parti !';

  @override
  String get landingHaveAccount => 'J\'ai déjà un compte';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue !';

  @override
  String get onboardingWelcomeBody =>
      'Réponds à quelques questions : on te proposera le parcours IT fait pour toi.';

  @override
  String get onboardingStart => 'C\'est parti';

  @override
  String get onboardingNext => 'Continuer';

  @override
  String get onboardingGoalTitle => 'Ton objectif quotidien ?';

  @override
  String get onboardingGoalSubtitle => 'Tu pourras le modifier à tout moment.';

  @override
  String onboardingGoalOption(int count) {
    return '$count min / jour';
  }

  @override
  String get onboardingLevelTitle => 'Ton niveau de départ ?';

  @override
  String get onboardingLevelTrue => 'Vrai débutant';

  @override
  String get onboardingLevelTrueDesc => 'Je pars de zéro.';

  @override
  String get onboardingLevelFalse => 'Faux débutant';

  @override
  String get onboardingLevelFalseDesc => 'J\'ai déjà quelques bases.';

  @override
  String get onboardingRecommendTitle => 'Ton parcours recommandé';

  @override
  String get onboardingRecommendBody => 'D\'après tes réponses, commence par :';

  @override
  String get onboardingFinish => 'Commencer mon parcours';

  @override
  String get professionDeveloppeurWebFrontEnd => 'Développeur Web Front-End';

  @override
  String get parcoursTitle => 'Mon parcours';

  @override
  String get levelDebutant => 'Débutant';

  @override
  String get levelIntermediaire => 'Intermédiaire';

  @override
  String get levelAvance => 'Avancé';

  @override
  String parcoursModuleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules',
      one: '1 module',
      zero: 'Aucun module',
    );
    return '$_temp0';
  }

  @override
  String get parcoursEmpty =>
      'Le contenu n\'est pas encore disponible. Réessaie bientôt.';

  @override
  String get homeOpenTrack => 'Continuer mon parcours';

  @override
  String get moduleLessonSoon =>
      'La leçon et le quiz de ce module arrivent très bientôt.';

  @override
  String get homeGreeting => 'Prêt à progresser ?';

  @override
  String get homeContinueTitle => 'Continue ton parcours';

  @override
  String get homeDailyGoalTitle => 'Objectif du jour';

  @override
  String homeGoalProgress(int done, int total) {
    return '$done / $total min';
  }

  @override
  String get homeReviewTitle => 'Révisions du jour';

  @override
  String get homeReviewEmpty =>
      'Rien à réviser pour l\'instant. Continue comme ça !';

  @override
  String homeReviewDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions à réviser',
      one: '1 question à réviser',
    );
    return '$_temp0';
  }

  @override
  String get homeStatHearts => 'Vies';

  @override
  String get homeStatStreak => 'Série';

  @override
  String get homeStatXp => 'XP';

  @override
  String get parcoursStart => 'Commencer';

  @override
  String get parcoursLevelLocked =>
      'Termine le niveau précédent pour débloquer';

  @override
  String get parcoursNodeLocked =>
      'Termine le module précédent pour débloquer celui-ci.';

  @override
  String get catalogueTitle => 'Métiers';

  @override
  String get catalogueSubtitle => 'Choisis le métier à apprendre';

  @override
  String get catalogueActive => 'En cours';

  @override
  String get catalogueSwitch => 'Changer de métier';

  @override
  String get offlineDownload => 'Télécharger pour le hors-ligne';

  @override
  String get offlineDownloaded => 'Disponible hors-ligne';

  @override
  String get offlineDownloading => 'Téléchargement…';

  @override
  String get offlineDelete => 'Supprimer le pack';

  @override
  String offlineDone(String size) {
    return 'Pack téléchargé ($size)';
  }

  @override
  String get offlinePremium =>
      'Le téléchargement hors-ligne est une fonctionnalité Premium.';

  @override
  String get offlineWifiHint => 'Téléchargement recommandé en Wi-Fi.';

  @override
  String get moduleStartQuiz => 'Commencer le quiz';

  @override
  String get lessonNext => 'Suivant';

  @override
  String get lessonAnalogy => 'Analogie';

  @override
  String get lessonIntro => 'Mini-leçon';

  @override
  String lessonDurationMin(int min) {
    return '$min min de lecture';
  }

  @override
  String get quizVerify => 'Vérifier';

  @override
  String get quizCorrect => 'Correct !';

  @override
  String get quizIncorrect => 'Pas tout à fait';

  @override
  String get quizEmpty => 'Ce module n\'a pas encore de questions.';

  @override
  String get quizResultTitle => 'Quiz terminé !';

  @override
  String get quizGreatJob => 'Beau travail, continue comme ça !';

  @override
  String quizScoreLabel(int correct, int total) {
    return '$correct / $total bonnes réponses';
  }

  @override
  String quizXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String get quizFinish => 'Terminer';

  @override
  String get quizShare => 'Partager mon score';

  @override
  String get shareCta => 'Partager';

  @override
  String shareQuizHeadline(int correct, int total) {
    return '$correct/$total au quiz !';
  }

  @override
  String shareStreakHeadline(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de série !',
      one: '1 jour de série !',
    );
    return '$_temp0';
  }

  @override
  String get shareSubline => 'J\'apprends les métiers IT sur ScoolFree';

  @override
  String get shareMessage =>
      'J\'apprends les métiers de l\'informatique sur ScoolFree, le Duolingo des métiers IT. Rejoins-moi !';

  @override
  String get profileShare => 'Partager ma progression';

  @override
  String get heartsOutTitle => 'Plus de vies !';

  @override
  String get heartsOutBody =>
      'Tu as perdu toutes tes vies. Attends qu\'une vie se recharge, ou passe en illimité.';

  @override
  String heartsNextRefillIn(String time) {
    return 'Prochaine vie dans $time';
  }

  @override
  String get heartsWatchAdSoon => 'Regarder une pub (bientôt)';

  @override
  String get heartsWatchAd => 'Regarder une pub';

  @override
  String get heartsGoUnlimited => 'Passer en illimité';

  @override
  String get commonQuit => 'Quitter';

  @override
  String get heartsUnlimited => 'Illimité';

  @override
  String get glossaryTitle => 'Glossaire';

  @override
  String get glossarySearchHint => 'Rechercher un terme…';

  @override
  String get glossaryEmpty => 'Aucun terme trouvé.';

  @override
  String get glossaryExample => 'Exemple';

  @override
  String glossaryTermCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count termes',
      one: '1 terme',
    );
    return '$_temp0';
  }

  @override
  String get glossaryPickLetter => 'Choisis une lettre';

  @override
  String get profileTitle => 'Profil';

  @override
  String profileMemberSince(String date) {
    return 'Membre depuis $date';
  }

  @override
  String get profileGlobalProgress => 'Progression globale';

  @override
  String profileModulesDone(int done, int total) {
    return '$done / $total modules';
  }

  @override
  String get profileCurrentLevel => 'Niveau actuel';

  @override
  String get profileStatXp => 'XP';

  @override
  String get profileStatStreak => 'Série';

  @override
  String get profileStatQuizzes => 'Quiz';

  @override
  String get profileStatAvgScore => 'Score moyen';

  @override
  String get profileStatTime => 'Temps total';

  @override
  String profileTimeMinutes(int min) {
    return '$min min';
  }

  @override
  String profilePercent(int pct) {
    return '$pct %';
  }

  @override
  String get profileHistoryTitle => 'Historique des quiz';

  @override
  String get profileHistoryEmpty => 'Aucun quiz terminé pour l\'instant.';

  @override
  String get profileRankTitle => 'Rang';

  @override
  String profileRankToNext(int xp, String rank) {
    return '$xp XP jusqu\'au rang $rank';
  }

  @override
  String get profileRankMax => 'Rang maximal atteint !';

  @override
  String get profileStreakFreezeTitle => 'Protection de série';

  @override
  String profileStreakFreezeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count protections',
      one: '1 protection',
      zero: 'Aucune protection',
    );
    return '$_temp0';
  }

  @override
  String get profileStreakFreezeBody =>
      'Protège ta série si tu manques un jour.';

  @override
  String get profileBadgesTitle => 'Succès';

  @override
  String profileBadgesProgress(int done, int total) {
    return '$done / $total débloqués';
  }

  @override
  String get badgeUnlocked => 'Nouveau succès débloqué !';

  @override
  String get moduleStartTitle => 'Prêt à commencer ?';

  @override
  String get moduleStartSubtitle => 'Mini-leçon puis quiz';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get premiumBadge => 'Premium';

  @override
  String get paywallTitle => 'Passe en Premium';

  @override
  String get paywallSubtitle => 'Apprends sans aucune limite';

  @override
  String get paywallBenefitHearts => 'Vies illimitées';

  @override
  String get paywallBenefitNoAds => 'Zéro publicité';

  @override
  String get paywallBenefitLevels => 'Niveaux Intermédiaire & Avancé débloqués';

  @override
  String get paywallBenefitExplanations =>
      'Explications pédagogiques détaillées';

  @override
  String get paywallBenefitOffline => 'Mode hors-ligne';

  @override
  String get paywallBenefitStats => 'Statistiques avancées';

  @override
  String get paywallMonthly => 'Mensuel';

  @override
  String get paywallAnnual => 'Annuel';

  @override
  String get paywallMonthlyPrice => 'Prix mensuel';

  @override
  String get paywallAnnualPrice => 'Prix annuel';

  @override
  String get paywallComingSoon =>
      'Les abonnements arrivent très bientôt. Merci de ta patience !';

  @override
  String get paywallAnnualHint => '2 mois offerts';

  @override
  String get paywallSubscribe => 'S\'abonner';

  @override
  String get paywallActive => 'Tu es Premium. Merci !';

  @override
  String get paywallManage => 'Gérer / annuler';

  @override
  String get paywallDevNote =>
      'Paiement réel via RevenueCat (à configurer). Ici, l\'abonnement est simulé pour tester les fonctionnalités Premium.';

  @override
  String get settingsPremium => 'Abonnement Premium';

  @override
  String get settingsPremiumActive => 'Actif';

  @override
  String get settingsPremiumInactive => 'Gratuit';

  @override
  String get settingsSimulatePremium => 'Simuler Premium (dev)';

  @override
  String get premiumLockedTitle => 'Contenu Premium';

  @override
  String get premiumLockedBody => 'Passe en Premium pour débloquer ce niveau.';

  @override
  String get premiumExplanationTeaser =>
      'Passe en Premium pour l\'explication détaillée.';

  @override
  String get settingsReferral => 'Parrainer un ami';

  @override
  String get referralTitle => 'Parrainage';

  @override
  String get referralReward =>
      '3 jours de Premium offerts, pour toi et ton ami.';

  @override
  String get referralYourCode => 'Ton code de parrainage';

  @override
  String get referralShare => 'Partager mon code';

  @override
  String get referralCopied => 'Code copié';

  @override
  String referralShareMessage(String code) {
    return 'Rejoins-moi sur ScoolFree, le Duolingo des métiers IT ! Utilise mon code $code pour 3 jours de Premium offerts.';
  }

  @override
  String get referralEnterTitle => 'Tu as reçu un code ?';

  @override
  String get referralEnterHint => 'Entre le code d\'un ami';

  @override
  String get referralRedeem => 'Valider le code';

  @override
  String referralCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes parrainées',
      one: '1 personne parrainée',
      zero: 'Aucun parrainage',
    );
    return '$_temp0';
  }

  @override
  String get referralSuccess => 'Bravo ! 3 jours de Premium débloqués.';

  @override
  String get referralErrorOwn => 'C\'est ton propre code.';

  @override
  String get referralErrorRedeemed =>
      'Tu as déjà utilisé un code de parrainage.';

  @override
  String get referralErrorEmpty => 'Entre un code.';

  @override
  String get referralServerNote =>
      'Le comptage des parrainages et la récompense du parrain s\'activeront avec ton compte en ligne.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsSectionLearning => 'Apprentissage';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionLanguage => 'Langue';

  @override
  String get settingsSectionLegal => 'Légal';

  @override
  String get settingsSectionDanger => 'Zone sensible';

  @override
  String get settingsName => 'Nom';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsNotConnected => 'Non connecté (mode dev)';

  @override
  String get settingsDailyGoal => 'Objectif quotidien';

  @override
  String settingsGoalMinutes(int min) {
    return '$min min / jour';
  }

  @override
  String get settingsLevel => 'Niveau de départ';

  @override
  String get settingsDailyReminder => 'Rappel quotidien';

  @override
  String get settingsReminderTime => 'Heure du rappel';

  @override
  String get notifReminderTitle => 'C\'est l\'heure d\'apprendre !';

  @override
  String get notifReminderBody => 'Fais ta leçon du jour et garde ta série.';

  @override
  String get settingsLanguage => 'Langue de l\'interface';

  @override
  String get settingsLangSystem => 'Automatique (système)';

  @override
  String get settingsLangFr => 'Français';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsDeleteAccount => 'Supprimer mon compte';

  @override
  String get settingsDeleteConfirmTitle => 'Supprimer le compte ?';

  @override
  String get settingsDeleteConfirmBody =>
      'Cette action est irréversible. Toutes tes données (progression, historique, réglages) seront effacées.';

  @override
  String get settingsEditName => 'Modifier le nom';

  @override
  String get commonOpen => 'Ouvrir';

  @override
  String get settingsSectionPublicProfile => 'Profil public';

  @override
  String get settingsPublicProfileToggle => 'Rendre mon profil public';

  @override
  String get settingsPublicProfileHint =>
      'Partageable via un code. Tu choisis ce qui est visible.';

  @override
  String get settingsPublicShowParcours => 'Afficher mes parcours';

  @override
  String get settingsPublicShowBadges => 'Afficher mes badges';

  @override
  String get settingsPublicShowRank => 'Afficher mon rang';

  @override
  String get settingsPublicShowStats => 'Afficher mes statistiques';

  @override
  String get settingsPublicCode => 'Mon code profil';

  @override
  String get settingsPublicView => 'Voir mon profil public';

  @override
  String get settingsPublicOpen => 'Ouvrir un profil';

  @override
  String get settingsPublicOpenHint => 'Saisis un code profil';

  @override
  String get publicProfileTitle => 'Profil public';

  @override
  String get publicProfileNotAvailable =>
      'Ce profil n\'est pas public ou n\'existe pas.';

  @override
  String get publicProfileParcoursTitle => 'Parcours';

  @override
  String publicProfileModulesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modules terminés',
      one: '1 module terminé',
      zero: 'Aucun module terminé',
    );
    return '$_temp0';
  }

  @override
  String publicProfileShareMessage(String code) {
    return 'Découvre mon profil ScoolFree ! Ouvre l\'app, Paramètres → Ouvrir un profil, et saisis mon code : $code';
  }

  @override
  String get legalPrivacyBody =>
      'Contenu de la politique de confidentialité à finaliser avant publication (traitement des données, base légale RGPD, droits d\'accès/rectification/suppression, contact du responsable de traitement).';

  @override
  String get legalTermsBody =>
      'Conditions générales d\'utilisation à finaliser avant publication (objet du service, compte, abonnement, responsabilités, droit applicable).';
}
