# État du projet — PROJECT_STATE

> Mis à jour par Claude à la fin de chaque phase / incrément. Permet de **reprendre** le
> travail à tout moment, même dans une nouvelle session. Toujours lire ce fichier avant d'agir.

## Snapshot

- **Nom projet** : ScoolFree — « Le Duolingo des métiers IT »
- **Phase courante** : **Pré-publication**. Audit complet réalisé le 2026-07-04 : code des Phases 0→3 livré **et vérifié** ; Phases 4-6 partielles (voir tableau). Prochaine grande étape : **campagne de tests** (`docs/test-plan.md`) puis **1re mise en ligne**.
- **Dernière mise à jour** : 2026-07-16

## Améliorations visuelles (2026-07-16)

4 packs UI livrés en mode AUTONOME, **zéro dépendance ajoutée** (détail : ADR-012) :
compteurs animés + confettis + haptique différenciée + flamme de série vivante (quiz/accueil) ;
parcours « carte de jeu » (tronçons de chemin entre nœuds, bulle COMMENCER flottante,
auto-scroll vers le module courant, bannières en dégradé) ; squelettes shimmer sur 7 écrans +
transitions de pages communes + cascade des cartes d'accueil ; couleur d'accent par métier
(en-tête accueil + catalogue) et mascotte contextuelle (encouragement/endormie).
Nouveaux widgets partagés : `count_up.dart`, `confetti_burst.dart`, `skeleton.dart`.
Vérifié : `flutter analyze` 0 issue, **104 tests verts**. À contrôler visuellement sur
appareil lors de la campagne de tests (`docs/test-plan.md`).
- **Santé** : 🟢 OK — **vérifié le 2026-07-04** : `flutter analyze` **0 issue** ; **69 tests unitaires verts** ; **build APK debug OK** (~91 s, loopback Gradle résolu) ; **contenu Supabase chargé & lisible** (REST : 1040 questions, 70 leçons, 2 professions) ; **Edge Function `delete-account` déployée** (ACTIVE v1). **Tests appareil §4 bien avancés** (2026-07-04, user) : auth email, onboarding, parcours/quiz, cœurs, gamification, glossaire/profil/paramètres OK. Restent AVANT mise en ligne : finir §4 (Google login en release, notifications, monétisation sandbox, hors-ligne, RGPD), §5 sécurité, §6 store + comptes/consoles (RevenueCat, AdMob, Play, légal).
- **Prochaine action** : dérouler `docs/test-plan.md` (tests avant publication). La mise en ligne elle-même sera pilotée avec l'utilisateur (comptes/consoles = `docs/manual-tasks.md`).

## Correctif persistance Supabase (2026-07-07)

**Problème (rapport tests fermés).** Aucune donnée applicative ne remontait en base :
`onboarding_completed=false`, `daily_goal_minutes=10` (défaut) au lieu du choix réel,
`starting_level_code`/`recommended_profession_id`=NULL, `is_premium=false`, et **toute la
progression (XP, modules, streak) perdue à la reconnexion**. Confirmé en prod (7 comptes, tous à
null).

**Causes racines.**
1. L'onboarding se fait **avant** la création du compte → `ProfileRepository.saveOnboarding`
   sortait immédiatement (`currentUser == null`) et rien ne repoussait après l'inscription.
2. Progression **100 % locale** (SharedPreferences) — **aucune table serveur** n'existait.
3. Premium **100 % local** — `users.is_premium` jamais écrit.

**Correctif livré (code + tests verts, `flutter analyze` 0 issue).**
- **DB** : nouvelle migration `supabase/migrations/0010_user_progress.sql` — table
  `public.user_progress` (miroir de `ProgressState`, RLS own-row), `handle_new_user` étendu
  (crée aussi la progression), backfill des comptes existants. ⚠️ **NON encore appliquée en
  prod** (refus sécurité mode auto) → voir `docs/manual-tasks.md` §URGENT.
- **App** : `ProfileRepository` (upsert + `setPremium` + `fetchProfile`), nouveau
  `ProgressRepository` (`user_progress`), `ProgressService.export/importSnapshot` (miroir sans
  perte), `ProgressController` pousse après chaque quiz, `PremiumController` écrit `is_premium`,
  nouveau `SessionSyncService` (branché sur le listener d'auth de `app.dart`) qui réconcilie
  onboarding/progression/premium à **chaque connexion** (règle progression : « le plus haut XP
  gagne » ; premium : `local || serveur` ; onboarding restauré depuis le serveur après
  réinstallation).
- **Auto-réparation** : les comptes existants ont encore leurs données en local ; la 1re
  ouverture de l'app corrigée (session ouverte) les repoussera en base.
- **Hors périmètre** (restent locaux, non signalés) : hearts, league (lit le `weekly_xp`
  désormais synchronisé), badges, challenge, spaced_repetition, referral.

**Reste à faire.** Appliquer la migration 0010 (bloquant pour la progression) puis test appareil
bout-en-bout (onboarding→compte→base ; quiz→XP en base ; reconnexion→restauration ; premium→base).

## Avancement par phase

> Colonne « Vérifié le 2026-07-04 » = ce que l'audit a réellement pu confirmer sur ce PC
> (code présent + `flutter analyze` + `flutter test`). ⚠️ « code vérifié » ne veut PAS dire
> « testé sur appareil avec le vrai backend » : ça, c'est la campagne `docs/test-plan.md`.

| Phase INTAKE | État vérifié | Preuve / ce qui reste |
|--------------|--------------|-----------------------|
| 0 — Setup (archi, design system, i18n, schéma SQL RLS) | ✅ **vérifié** | Feature-first (21 modules), thème custom, ARB fr/en, migrations 0001-0004, seed **1040 questions** généré. |
| 1 — MVP (1 métier de bout en bout) | ✅ **code vérifié** | Inc-1→10 présents (auth email + Google, onboarding, contenu, quiz 7 formats, cœurs, accueil, révision espacée, glossaire, profil, paramètres + suppression RGPD). ⚠️ Jouable de bout en bout **seulement une fois le seed chargé** en base + session lisible (RLS). |
| 2 — Gamification | ✅ **code vérifié** | Badges, XP/rangs, streak freeze, défis hebdo, ligues (**simulation locale**, ADR-007), notifications locales (**corrigées 2026-07-04**). Push FCM = plus tard. |
| 3 — Monétisation | ✅ **code vérifié** | Freemium + paywall, RevenueCat (**simulé** sans clé), parrainage (**côté filleul**), AdMob (**ID réels Android**). Restent : microtransactions au paywall ; récompense parrain (backend) ; comptes/produits (consoles). |
| 4 — Contenu 8 métiers | 🔄 **partiel** | **4 métiers avec contenu** (2026-07-07) : front-end, back-end (3 niveaux), **Mobile** (nouveau), **DevOps/Cloud** (nouveau). Seed régénéré : 153 modules, 2300 questions. ⚠️ **seed à ré-appliquer en base** (`docs/manual-tasks.md`). **4 métiers restants = JSON à fournir** (Data Analyst, Cybersécurité, Designer, Chef de projet). Slugs alignés app↔base (`devops-cloud`, `developpeur-mobile`, `developpeur-backend`). |
| 5 — Social & communauté | 🔄 **partiel** | Partage social fait. Profils publics / amis / forum = **backend multi-utilisateurs à faire**. |
| 6 — Hors-ligne & optimisation | ✅ **vérifié** | Packs hors-ligne (RPC 0009 testée). **Taille < 60 Mo atteinte** : APK split-per-ABI 28-31 Mo (audit 2026-07-04). Reste : test hors-ligne réel sur appareil (§4). |
| 7 — Publication (stores) | ⬜ **à faire** | Voir `docs/manual-tasks.md` (checklist prod) + `docs/test-plan.md` (tests avant mise en ligne). |

> États : ⬜ à faire · 🔄 en cours/partiel · ✅ fait/vérifié · ⏸️ en attente (raison)

### Reste à faire avant la 1re mise en ligne (vue synthèse)

**Bloquants techniques (ce PC / code)**
- [x] Build **Gradle** ✅ vérifié 2026-07-04 (APK debug généré, loopback résolu).
- [ ] **Campagne de tests** complète → `docs/test-plan.md` (aucun test appareil réalisé à ce jour).
- [x] Lien contenu backend (écart de slug) ✅ résolu 2026-07-04 (table `professions` = `developpeur-backend`, 2 niveaux liés). Reste : rendu in-app.
- [ ] `env/prod.json` + `flutter build appbundle --release`.

**Bloquants serveur / comptes (consoles — utilisateur)**
- [x] **Seed contenu** ✅ chargé & lisible 2026-07-04 (REST : 1040 questions, 70 leçons, 2 professions).
- [x] **Edge Function** `delete-account` ✅ déployée 2026-07-04 (ACTIVE v1).
- [ ] Activer Email/Password (+ Confirm email) et **Google Sign-In** (OAuth + SHA-1 Play App Signing).
- [ ] **RevenueCat** (clés + produits + entitlement `premium`), **AdMob** (unités réelles), **Google Play** (compte, fiche, keystore, Data Safety).
- [ ] **Légal** : rédiger + héberger politique de confidentialité + CGU réelles.

**Fonctionnel non bloquant (peut suivre après v1)**
- [ ] Contenu des 6 métiers restants (Phase 4).
- [ ] Microtransactions au paywall (Phase 3.4).
- [ ] Social backend : profils publics, amis, forum (Phase 5.2-5.4).
- [x] Optimisation taille app < 60 Mo (Phase 6.3) ✅ 2026-07-04 (split-per-ABI 28-31 Mo ; livrer en appbundle).
- [ ] Notifications push FCM + autres types (série en danger, révisions, nouveau contenu, classement).

## Périmètre en cours : PHASE 2 (Gamification & rétention) — Phase 1 (MVP) livrée

## Backlog incréments (incrément vertical = livrable)

### Phase 1 — MVP (livrée)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| Inc-0 | Scaffolding projet + design system + schéma SQL RLS + i18n | Phase 0 | P0 | ✅ fait |
| Inc-1 | Authentification (email/mdp + reset + session persistée sécurisée) | 1.1 | P0 | ✅ fait (Google reporté) |
| Inc-2 | Onboarding + quiz d'orientation + objectif quotidien | 1.2 | P0 | ✅ fait |
| Inc-3 | Import contenu Front-End + navigation parcours/niveaux/modules | 1.3 | P0 | ✅ fait (attend migration 0005 appliquée) |
| Inc-4 | Moteur de quiz — 7 formats + correction serveur | 1.4, 1.6 | P0 | ✅ fait (attend migration 0006 appliquée) |
| Inc-5 | Système de vies (cœurs) + flag premium | 1.5 | P0 | ✅ fait |
| Inc-6 | Écran d'accueil + streak + révisions du jour | 1.8 | P1 | ✅ fait |
| Inc-7 | Répétition espacée (Ebbinghaus) | 1.9 | P1 | ✅ fait (attend migration 0007) |
| Inc-8 | Glossaire interactif | 1.10 | P1 | ✅ fait |
| Inc-9 | Profil utilisateur + statistiques | 1.7 | P1 | ✅ fait |
| Inc-10 | Paramètres + suppression de compte RGPD | 1.11 | P0 (légal) | ✅ fait |

### Phase 2 — Gamification & rétention (en cours)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| Inc-11 | Badges / Succès | 2.3 | P1 | ✅ fait |
| Inc-12 | Rangs XP (Bronze → Maître) | 2.2 | P1 | ✅ fait |
| Inc-13 | Streak Freeze (protection de série) | 2.1 | P1 | ✅ fait |
| Inc-14 | Défis hebdomadaires | 2.5 | P1 | ✅ fait (attend migration 0008 appliquée) |
| Inc-15 | Ligues / classement hebdomadaire | 2.4 | P1 | ✅ fait (simulation locale, ADR-007 ; backend réel plus tard) |
| Inc-16 | Notifications — rappel quotidien local | 2.6 | P1 | ✅ fait (rappel local ; push FCM & autres types à venir) |

### Phase 3 — Monétisation & abonnement (en cours)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| Inc-17 | Modèle Freemium (gating premium/gratuit + paywall + simulation) | 3.1 | P0 | ✅ fait |
| Inc-18 | Intégration RevenueCat (SDK + achats réels) | 3.2, 3.3, 3.4 | P1 | ✅ fait (code prêt ; clé + produits = tâche manuelle. Microtransactions à ajouter au paywall) |
| Inc-19 | Parrainage (codes + récompenses) | 3.5 | P1 | ✅ fait (côté filleul + Premium 3j ; récompense parrain/comptage = backend) |
| Inc-20 | Publicités AdMob (interstitiel + récompensée) | 3.6 | P1 | ✅ fait (ID de test ; ID réels avant publication) |

### Phase 4 — Contenu élargi (en cours)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| Inc-21 | Multi-métiers : catalogue + bascule + Backend activé | Phase 4 | P1 | ✅ fait |
| Inc-22 | Contenu des 6 métiers restants (Data Analyst, Cybersécurité, Mobile, Designer, DevOps, Chef de projet) | Phase 4 | P1 | ⬜ à faire (JSON à fournir → seed) |

### Phase 5 — Social & communauté (en cours)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| Inc-23 | Partage social (carte brandée + partage natif) | 5.1 | P1 | ✅ fait |
| Inc-24 | Profils publics opt-in | 5.2 | P2 | ✅ **code fait** (2026-07-08) — opt-in + visibilité granulaire (parcours/badges/rang/stats), RPC `get_public_profile`, partage + consultation par code. ⚠️ **migration 0011 à appliquer** en base. |
| Inc-25 | Amis (ajout, progression, défis, classement) | 5.3 | P2 | ⬜ à faire (backend multi-utilisateurs) |
| Inc-26 | Forum communautaire + modération | 5.4 | P3 | ⬜ à faire (backend ; « toute fin de Phase 5 ») |

### Phase 6 — Hors-ligne & optimisation (en cours)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| Inc-27 | Packs hors-ligne (téléchargement Premium, correction locale, parcours/leçons/quiz sans réseau) | 6.1, 6.2 | P1 | ✅ fait (attend migration 0009) |
| Inc-28 | Optimisation taille app (< 60 Mo) | 6.3 | P2 | ✅ fait (audit 2026-07-04 : split-per-ABI 28-31 Mo < 60 Mo ; livrer en appbundle) |

### Améliorations transverses (UX / design)
| ID | Incrément | Exigence liée | Priorité | État |
|----|-----------|---------------|----------|------|
| UX-1 | Barre de navigation basse persistante + états des nœuds du parcours + bulle de démarrage | DA Duolingo | P1 | ✅ fait |
| UX-2 | Refonte accueil (dynamique), parcours (chemin), glossaire (moderne) | DA Duolingo | P1 | ✅ fait |

## Décisions ouvertes / questions à l'utilisateur

- [ ] Provisioning Supabase (qui crée le projet + fournit URL/clé anon) — voir questions groupées
- [ ] Connexion Google (Client IDs Google Cloud) — manuel utilisateur
- [ ] Cibles de vérification (Android émulateur/appareil dispo ?) pour valider les builds

## Blocages

- (aucun) — le scaffolding et le schéma SQL ne dépendent pas encore des secrets Supabase.

## Tâches manuelles utilisateur en attente

- voir `docs/manual-tasks.md` (projet Supabase, OAuth Google, comptes stores, signatures, clés API, push…)

## Journal de session (résumé court, le plus récent en haut)

- 2026-07-04 (ai) — **Paywall validé sur appareil + doc mise en ligne créée**. AAB `1.0.0+2` en test
  interne : le paywall affiche les **2 forfaits avec les vrais prix** (user confirmé). Créé
  **`docs/guide-mise-en-ligne.md`** : journal complet et ordonné de toute la publication (build signé,
  3 SHA-1 OAuth, Supabase/Edge, légal, création app Play, questionnaires, test interne, RevenueCat
  bout-en-bout, test fermé/production, pièges & solutions, checklist mises à jour, identifiants clés).
  Reste : test fermé 12 testeurs/14 j → production ; régénérer `sk_` ; captures store.

- 2026-07-04 (ah) — **RevenueCat branché**. Côté Play : abonnement `scoolfree_premium` (forfaits
  `monthly` + `annual` actifs, 174 pays). Côté RevenueCat : compte de service Google Play connecté,
  entitlement **`premium`** + offering **`default`** (current, 2 packages Play Store), package Lifetime
  superflu supprimé. Côté code : clé **publique `goog_`** ajoutée à `env/dev.json` + `env/prod.json`,
  **version bump `1.0.0+2`**, **AAB rebuild 56,8 Mo**. Reste : propagation Google du droit
  « validate purchases » (quelques min→h) puis **test d'achat sandbox** (testeur de licence). ⚠️ clé
  RevenueCat `sk_` exposée **toujours à régénérer** par le user.

- 2026-07-04 (ag) — **Google Sign-In RÉPARÉ sur la version du Store (validé user)**. Ajout du 3ᵉ client
  OAuth Android (Play App Signing, SHA-1 `16:4D:59:5A:C5:EA:35:3F:A4:E2:49:D8:C3:E9:44:9B:C8:9B:5A:1B`)
  dans Google Cloud → login Google OK sur l'app installée depuis le Play Store. AAB `1.0.0+1` en **test
  interne**. `docs/test-plan.md` §4 login Google coché. Prochaine étape : abonnements Play + RevenueCat.

- 2026-07-04 (af) — **Google Sign-In cassé en release après création du keystore (attendu, pas un bug code)**.
  Le build release est passé de la signature **debug** (SHA-1 `19:80:3A…`, déclarée) à la clé **d'upload**
  (SHA-1 `CE:7C:3B…`, non déclarée) → `DEVELOPER_ERROR`, « rien ne se passe ». Action **user** : ajouter les
  SHA-1 **debug + upload** au **client OAuth Android** (`com.scoolfree.scoolfree`) dans Google Cloud, puis, une
  fois Play App Signing actif, ajouter la **SHA-1 Play App Signing**. Aucune modif de code.

- 2026-07-04 (ae) — **Correctif écran « Défi de la semaine » (carré gris, bug user sur appareil)**.
  Cause : `challenge_screen.dart` chargeait `assets/lottie/Rocket Lunch.lottie` via `Lottie.asset`,
  mais le fichier est un **dotLottie (ZIP `PK…`)** non lisible par `Lottie.asset` (qui attend du JSON)
  → rendu en carré gris. Fix : extraction du JSON d'animation du dotLottie → `assets/lottie/rocket_lunch.json`,
  code pointé dessus. `flutter analyze` 0 issue. NB : les 3 `.lottie` (dotLottie) restants sont inutilisés
  → suppression possible plus tard (gain de taille). Fichier : `challenge_screen.dart`.

- 2026-07-04 (ad) — **AAB de production signé & prêt**. Keystore d'upload créé (user) + `key.properties`,
  `.gitignore` durci (`*.jks`, `key.properties`), signature vérifiée via `signingReport` (variant release,
  alias `upload`, SHA-1 `CE:7C:3B:…:8A:8B`, ≠ debug). **`app-release.aab` 56,7 Mo** dans
  `build/app/outputs/bundle/release/`. Reste : upload Play Console (piste interne) + fiche/Data Safety/
  classification + URL confidentialité ; puis SHA-1 Play App Signing → Google Cloud/Supabase pour le login Google.

- 2026-07-04 (ac) — **Légal hébergé** : politique de confidentialité + CGU publiées sur GitHub public
  (compte Kelenix/ScoolFree_privacy), accessibilité vérifiée par WebFetch. URLs enregistrées dans
  `docs/store-listing-fr.md` + `docs/manual-tasks.md`. Bloquant restant pour l'AAB : **keystore d'upload**.

- 2026-07-04 (ab) — **Préparation mise en ligne**. Créé `env/prod.json` (gitignoré, sans
  `DEV_SKIP_AUTH`). ⚠️ **Incident sécurité** : une **clé secrète RevenueCat `sk_...`** a été collée
  dans `env/prod.json` → retirée aussitôt (remise à `""`), user averti de la **régénérer** et de
  n'utiliser que la clé **publique `goog_`** (lancement en gratuit → clé vide pour l'instant, OK).
  Rédigé les brouillons : `docs/legal/politique-confidentialite.md`, `docs/legal/cgu.md`,
  `docs/store-listing-fr.md`. **Bloquants restants avant soumission** : (1) keystore d'upload (user
  lance `keytool` + `key.properties`) → ensuite build AAB signé ; (2) héberger politique/CGU (URL) ;
  (3) fiche store + captures + Data Safety dans Play Console. Compte Play : ✅ (user).

- 2026-07-04 (aa) — **Notifications validées sur appareil (user)** : le rappel quotidien est bien
  reçu → **correctif manifest du 2026-07-04 confirmé** (receivers `ScheduledNotificationReceiver` +
  `ScheduledNotificationBootReceiver`). `docs/test-plan.md` §4 Notifications coché. Restent §4 :
  monétisation sandbox, hors-ligne (+ nuances déjà listées).

- 2026-07-04 (z) — **Tests appareil §4 — 1re vague OK (user)**. Validés sur téléphone :
  **Authentification** (email), **Onboarding**, **Parcours & quiz** (modules complétés, reprise
  corrigée), **Cœurs** (−1/erreur, « Plus de vies »), **Gamification** (XP/rangs/ligue/badges/défi),
  **Glossaire/Profil/Paramètres**. `docs/test-plan.md` §4 coché pour ces sections (nuances gardées :
  login Google en release, email reset, RGPD, recharge 2 h, effets multi-jours, 7 formats, langue —
  à confirmer). Restent §4 : notifications, monétisation sandbox, hors-ligne ; puis §5 sécurité, §6 store.

- 2026-07-04 (y) — **Correctif « Continuer mon parcours » (bug remonté par user sur appareil)**.
  Le bouton d'accueil ouvrait toujours `lastModuleId` = **dernier module dont la leçon a été ouverte**,
  qui restait pointé sur un module **déjà terminé** → renvoyait rejouer ce module (et, à 0 cœur,
  tombait sur « Plus de vies »), sans tenir compte du module suivant débloqué. Fix : nouveau getter
  `ProgressState.resumeModuleId` (= `lastModuleId` **seulement s'il n'est pas dans `completedModuleIds`**) ;
  `hasResume` s'appuie dessus ; l'accueil reprend le module en cours si non terminé, **sinon bascule
  sur l'onglet Parcours** (module suivant en évidence) — comportement attendu par le user. Titre de la
  carte ajusté (module en cours sinon nom du métier). Test `resume_module_test.dart` (4 cas). **98 tests
  verts, analyze 0 issue.** Fichiers : `progress_state.dart`, `home_screen.dart`.

- 2026-07-04 (x) — **Tests d'intégration §2 (build) + §3 (serveur) exécutés (autonome)**.
  **§2** : build **release** OK ; **taille < 60 Mo confirmée** — APK split-per-ABI arm64 **29,9 Mo**,
  v7a 28,0, x86_64 31,3 (l'universel 69 Mo n'est jamais installé) → **Inc-28/Phase 6.3 validés**.
  Démarrage in-app = N/A ici (aucun appareil Android connecté à ce PC → §4). **§3** (RPC anon testées
  en REST) : **anti-triche prouvée** (`get_module_quiz` sans solution ; `check_answer` révèle la bonne
  réponse **après** coup), `get_questions` (révision) OK, `get_challenge_questions` **déterministe** (20 Q),
  `get_offline_pack` OK, **RLS** : `anon` voit 0 ligne de `users`. Slug backend confirmé. Isolation
  2 comptes en écriture → §4. `docs/test-plan.md` §2-3 cochés. Aucune modif de code.

- 2026-07-04 (w) — **Tests automatisés — §1 du plan COMPLET (autonome)**. Baseline 69 → **+25 tests**
  (aucune modif du code de prod) : **7 formats de quiz** (`quiz_models_test` étendu), **gating
  Premium** (`premium_controller_test`), **HeartsService** (`hearts_service_test` : spend/refill/
  persistance/régénération app fermée), **ProgressService** (`progress_service_test` : cumul XP/hebdo,
  quiz parfait, précision, historique, persistance). Cohérence catalogue = test existant + vérif REST ;
  `_nextInstance` notifications marqué **N/A unitaire** (privé + plateforme → test appareil). **94 tests
  verts, `flutter analyze` 0 issue.** `docs/test-plan.md` §0-1 entièrement cochés. Reste : tests appareil §2-6.

- 2026-07-04 (v) — **Vérifs backend + déploiement Edge Function**. Confirmé par REST que le
  **seed est chargé** (1040 questions, 70 leçons, 2 professions ; backend a bien 2 niveaux ;
  écart de slug `developpeur-backend` **non problématique** — table et catalogue alignés).
  **Build Gradle vérifié** (APK debug généré ~91 s, loopback résolu). **Edge Function
  `delete-account` déployée** via `supabase functions deploy` (projet rscinqmfefdzczwehgvz,
  **ACTIVE v1**, sans Docker — bundler natif). Fichiers de suivi mis à jour (manual-tasks,
  test-plan, ce fichier). Reste avant v1 : campagne de tests appareil + comptes/consoles. Aucune modif de code.

- 2026-07-04 (u) — **Audit complet pré-publication (demande user, sans toucher au code)**.
  Vérifié sur ce PC : `flutter analyze` **0 issue**, `flutter test` **69 verts** (18 fichiers).
  Inventaire confirmé : 21 modules de features, migrations 0001-0009, Edge Function
  `delete-account`, seed **1040 questions**, 2 métiers avec contenu (front-end 54 / backend 16 JSON).
  Snapshot + tableau des phases de PROJECT_STATE **réécrits** (phases INTAKE 0-7, statut « vérifié »
  vs « partiel » vs « à faire ») + section « reste à faire avant 1re mise en ligne ». **Créé
  `docs/test-plan.md`** (plan de tests exhaustif avant publication : auto, intégration serveur,
  appareil par fonctionnalité, sécurité/RGPD, pré-store). ⚠️ 2 points relevés à vérifier : seed
  contenu **pas encore chargé** côté Supabase ; **écart de slug backend** (`developpeur-backend`
  catalogue vs `developpeur-back-end` dans une partie du seed) — à confirmer sur appareil.
  Aucun test appareil réalisé à ce jour (build Gradle machine bloqué). **Aucune modif de code.**

- 2026-07-04 (t) — **Notifications réparées (user : « les notifications ne fonctionnent
  pas »)**. Cause racine : `flutter_local_notifications` v22 ne déclare plus ses `receiver`
  dans son propre manifest (depuis v16) → `zonedSchedule` programmait bien l'alarme, mais au
  déclenchement **aucun `ScheduledNotificationReceiver`** n'était enregistré pour afficher la
  notif → rien ne s'affichait. Ajout des `receiver` `ScheduledNotificationReceiver` +
  `ScheduledNotificationBootReceiver` (replanification après reboot) dans `AndroidManifest.xml`.
  Le câblage Paramètres→service (`_syncReminder`) et les permissions étaient déjà OK. Nécessite
  un **rebuild complet** (changement manifest) + test appareil. NB : mode `inexactAllowWhileIdle`
  → pas besoin de `SCHEDULE_EXACT_ALARM`. 69 tests verts (inchangés).

- 2026-07-03 (s) — **Lot UI (demande user)** : (1) écrans **sign-in/sign-up** — en-tête
  de marque partagé `AuthHeader` (logo+nom), titre centré, AppBar allégée, comble le vide.
  (2) **Tous les SnackBar → `showAppMessageDialog` centré** (8 sites : parcours, catalogue,
  quiz, referral ×2, out_of_hearts, share ; verrou parcours inclus). (3) **Simulation
  Premium gated `kDebugMode`** : toggle Paramètres masqué + démo paywall désactivée en
  release ; en release sans RevenueCat → dialogue « bientôt disponible ». (4) **Paywall
  refondu** : cartes mensuel/annuel **réellement sélectionnables** (radio, défaut annuel),
  prix **localisés RevenueCat** (`storeProduct.priceString`) quand configuré, sinon libellé
  neutre. **Prix FCFA codés en dur retirés** des ARB (RevenueCat gère la devise par région).
  ⚠️ User teste en release → premium non testable sans RevenueCat (ou build debug). 69 tests.

- 2026-07-03 (r) — **Symboles de code sur le splash + build release** (demande user) :
  extraction du nuage de symboles de l'atterrissage en widget partagé
  `FloatingCodeSymbols` (landing devient StatelessWidget, zéro duplication), posé sur
  le splash en fondu (opacité 0.16). **Premier build `--release` réussi** (69,1 Mo APK,
  signature debug en repli) et installé sur appareil — perfs réelles pour les tests
  visuels. ⚠️ APK 69 Mo > cible 60 Mo : à optimiser via appbundle/split ABI avant store.
  69 tests verts.

- 2026-07-03 (q) — **Phase visuelle** : icône de lanceur **plein cadre style Duolingo**
  (fond adaptatif = robot zoomé, premier plan transparent, legacy 150 % ; cache lanceur →
  désinstallation/réinstallation via adb, validé par user). **Splash natif** vert #58CC02
  + robot (flutter_native_splash, config android_12) remplace le fond noir. **Écran
  d'ouverture animé** `/splash` (logo easeOutBack → nom → entrée, 1,85 s, route initiale,
  garde inchangé via sortie `/home`). Smoke test adapté (traverse le splash). APK installé
  sur appareil. 69 tests verts.

- 2026-07-03 (p) — **Audit « email déjà utilisé » (user)** : prouvé par REST que le refus
  vient du serveur (signup doublon → HTTP 422 `user_already_exists` de Supabase) ; l'app
  n'a AUCUN cache local d'emails (signUp/signIn/reset = appels directs GoTrue). Schéma
  vérifié : `public.users → auth.users on delete cascade`, aucune FK bloquante. Conclusion :
  la suppression du user a été faite au mauvais endroit (Table Editor `public.users`) —
  la bonne suppression = Authentication → Users (ou SQL `delete from auth.users`).
  Comptes de test `diagnostic.scoolfree+test1/2/3` à purger. Aucun changement de code.

- 2026-07-03 (o) — **Validation serveur des sessions restaurées** (user : compte
  « supprimé » qui se connecte encore). Au démarrage, `auth.getUser()` (timeout 6 s)
  vérifie la session locale ; 401/403/404 → purge (`signOut local`). Hors-ligne :
  session conservée (packs hors-ligne). Rappel expliqué au user : la connexion se
  vérifie dans **auth.users** (Authentication → Users), supprimer la ligne
  `public.users` au Table Editor ne supprime pas le compte. 69 tests verts.

- 2026-07-03 (n) — **Nom de profil = compte, définitivement** (user : « toujours Lionel »).
  Cause : nom local (SharedPreferences) partagé entre comptes, l'ancienne synchro ne
  l'écrasait que s'il valait « Apprenant ». Désormais le nom du compte (metadata
  full_name/name, repli partie locale de l'email) **écrase toujours** le nom local à
  chaque session (comptes anonymes exclus) ; l'édition dans Paramètres est **propagée au
  compte** (`ProfileRepository.updateDisplayName` : auth metadata + `public.users`).
  Note : « Lionel » venait de la 1re inscription du user (compte djouakalionel4 créé
  avant désactivation de la confirmation email, pas un défaut codé en dur). 69 tests verts.

- 2026-07-03 (m) — **Audit auth (demande user)**. Backend vérifié SAIN par test REST :
  signup → session immédiate + profil `public.users` créé avec bon display_name (trigger
  + RLS OK ; users de test `diagnostic.scoolfree+test1/2@gmail.com` à supprimer).
  Google KO car **Client ID web invalide** (moitié copiée, sans préfixe numérique —
  vérifié contre l'endpoint OAuth Google). Correctifs app : **nom du compte synchronisé**
  vers le profil local à chaque session (app.dart, si nom local = défaut « Apprenant ») ;
  **dialogue centré** `showAppMessageDialog` remplace les SnackBar (sign-in/up, reset,
  onboarding) ; constante `ProgressState.defaultDisplayName`. 69 tests verts.

- 2026-07-03 (l) — **Build Gradle machine RÉSOLU** (l'app s'installe sur appareil CRT NX1).
  Correctif spinner infini fin d'onboarding (run sans dart-defines → client Supabase non
  initialisé plantait `finish()`) : `NoopProfileRepository` sans config + try/catch +
  snackbar dans `_finishAndGo`. **Icône de lanceur générée** (flutter_launcher_icons,
  `assets/logo.png`, adaptative fond #58CC02, foreground 62 % zone sûre). Commentaire
  parasite retiré de main.dart. ⚠️ Rappel user : toujours lancer avec
  `--dart-define-from-file=env/dev.json`. 69 tests verts.

- 2026-07-03 (k) — **Branchement config plateformes** (demande user) : ID **AdMob réels**
  Android (interstitiel + récompensé + App ID manifest), label Android « ScoolFree »,
  **Google Sign-In implémenté** (google_sign_in v7 natif → `signInWithIdToken`, bouton
  « Continuer avec Google » sur sign-in/sign-up, masqué sans `GOOGLE_WEB_CLIENT_ID`,
  annulation silencieuse, signOut Google au signOut), config signature Gradle release
  (key.properties, repli debug). `env/dev.json` : `DEV_SKIP_AUTH=false` + placeholder
  `GOOGLE_WEB_CLIENT_ID` (user doit coller le Client ID web). ⚠️ Clé RevenueCat reçue =
  **secrète (sk_)**, refusée : à régénérer + fournir la clé publique `goog_`. 69 tests verts.
- 2026-07-03 (j) — Correctifs écran « Plus de vies » (demande user) : pub récompensée ne quitte plus le quiz (refill → la question réapparaît via le watch des cœurs), « Continuer » remplacé par **« Passer en illimité »** (paywall) + « Quitter » discret, mascotte sad → variante `sad1.svg` (le fichier sad.svg contenait 2 robots). Rappel : recharge basée horodatage persistant (marche app fermée). 67 tests verts.
- 2026-07-03 (i) — Flux d'entrée (demande user) : « J'ai déjà un compte » retiré de l'atterrissage (CTA seul) et déplacé sur la **dernière page d'onboarding** (sous « Commencer mon parcours ») → enregistre l'onboarding puis `/sign-in`. En prod, l'accès complet exige la connexion après l'onboarding (garde déjà en place). 67 tests verts.
- 2026-07-03 (h) — Correctif navigation retour (app se fermait) : landing→onboarding et landing→connexion passent de `go()` à `push()` (historique conservé), flèche retour de l'onboarding active à l'étape 1 (pop vers landing), `PopScope` sur la coquille d'onglets (retour depuis un onglet ≠ Accueil → bascule Accueil au lieu de fermer). 67 tests verts.
- 2026-07-08 (b) — **Correctif définitif persistance & isolation comptes (ADR-011)** : cause racine
  = stockage local faisant autorité, partagé entre comptes, restauré par l'auto-backup Android, +
  code de parrainage généré localement. Fix : (1) cache local **lié à `local.ownerUserId`** →
  purge au changement de compte dans `SessionSyncService` (base = source de vérité) ; (2) **backup
  Android désactivé** (`allowBackup=false` + `data_extraction_rules`/`backup_rules`) ; (3) code de
  parrainage **déterministe par compte** (`accountReferralCode(userId)`). Build **1.0.1+4**. 104
  tests verts, analyze 0 issue. ⚠️ Requiert migration 0011 + redéploiement (l'ancien build n'a pas
  ces correctifs).
- 2026-07-08 — **Phase 5 — Inc-24 Profils publics opt-in (5.2)** : migration **0011** (colonnes
  `is_public`/`public_show_*`/`public_code` sur `users`, RPC `get_public_profile` SECURITY DEFINER
  avec gating par section côté serveur, RLS `users` inchangée — ADR-010). App : `PublicProfile`
  (domaine pur), `ProfileRepository` étendu (`updateVisibility`/`fetchPublicProfile`, +champs dans
  `RemoteProfile`), `VisibilityController` (opt-in + 4 sous-toggles, miroir local, hydraté à la
  connexion via `SessionSyncService`), `PublicProfileScreen` (route `/u/:code`, réutilise
  `rankForXp`/`evaluateBadges`/`StatPill`), section « Profil public » aux Paramètres (partage code
  + « ouvrir un profil »). i18n fr/en. 103 tests verts, analyze 0 issue. ⚠️ Migration 0011 à
  appliquer en base ; accès par code (recherche/amis = Inc-25).
- 2026-07-03 (g) — **Écran d'atterrissage** (demande user : 1re impression accrocheuse avant l'onboarding) : plein écran vert de marque, mascotte celebrate 220 flottante, « ScoolFree » + punchline, symboles de code animés en dérive, CTA blanc 3D « C'est parti ! », lien « J'ai déjà un compte » (auth autorisée pré-onboarding dans la garde). Route `/landing`, flux landing→onboarding→auth→app. Smoke test màj. 67 tests verts.
- 2026-07-03 (f) — Correctif bande du bas (quiz) : `SystemUiOverlayStyle.light` des en-têtes forçait la nav système en noir (persistant sur les autres écrans) → styles explicites (statut clair + nav transparente) dans GradientHeader/glossaire, et `systemNavigationBarContrastEnforced: false` partout (supprime le voile Android sur la zone de gestes). 67 tests verts.
- 2026-07-03 (e) — Correctifs (user bloqué) : **fin d'onboarding naviguait vers `/` supprimée** → `/home` + redirect de sécurité `/`→`/home` dans le routeur (« Page Not Found » résolu) ; **carte crème retirée** d'`AppIllustration` (illustrations unDraw à même le fond). 67 tests verts.
- 2026-07-03 (d) — Correctif mascotte (user insatisfait) : **fond blanc plein-canevas retiré des 14 SVG Recraft** (sed sur `<path fill=white 1024×1024>`) → mascotte détourée sur toute surface ; **animation de flottement** sinusoïdale ajoutée au widget `Mascot` (désactivée sur le chemin pour la perf) ; smoke test adapté (pump à durée fixe, animation infinie incompatible avec pumpAndSettle). 67 tests verts.
- 2026-07-03 (c) — **Intégration des assets graphiques** (mascotte Recraft 7 poses SVG, illustrations unDraw, Lottie) : packages `flutter_svg` + `lottie`, dossiers déclarés au pubspec, widgets `Mascot`/`AppIllustration` (carte crème). Intégrés : onboarding (welcome+reco), résultat de quiz (trophy/encourage selon score), plus-de-vies (sad), paywall (premium.svg), accueil (mascotte base), chemin du parcours (mascotte think en déco), états vide/erreur du parcours, défi (fusée Lottie animée). `docs/assets-licenses.md` créé (⚠️ Icons8 = attribution si utilisés). 67 tests verts.
- 2026-07-03 (b) — UX parcours (demande user) : **progression séquentielle** (module à venir verrouillé : étoile éteinte + snackbar « termine le précédent » ; seuls terminé/en cours jouables, en plus du verrou Premium) ; **décorations ludiques** sur le chemin (coffres + mascotte robot tous les 3 nœuds, trophée de fin de niveau qui s'illumine) ; mascotte robot sur l'en-tête d'accueil. 67 tests verts.
- 2026-07-03 — UX edge-to-edge (demande user : bandes système visibles) : `SystemUiMode.edgeToEdge` + barres statut/navigation transparentes (main.dart), `GradientHeader` intègre la hauteur de barre de statut + icônes blanches (`AnnotatedRegion`), accueil sans SafeArea haut, en-tête glossaire annoté aussi. 67 tests verts.
- 2026-07-02 (ai) — UX glossaire (demande user, 456 termes trop longs à scroller) : **index alphabétique par cartes-lettres** (grille 4/ligne, lettre + compte, couleurs) → tap = termes de la lettre seulement (bandeau retour) ; recherche reste globale. 67 tests verts, analyze 0 issue.
- 2026-07-02 (ah) — **Phase 6 — Inc-27 Packs hors-ligne (6.1/6.2)** : RPC **0009** `get_offline_pack` (contenu complet + solutions, ADR-008 assouplissement contrôlé), `OfflinePack`/`PackQuestion.check` (correction locale pure, testée), `OfflinePackService` (fichier JSON + cache mémoire), `DownloadedPacksController`, décorateurs `OfflineAware(Quiz|Content)Repository` (pack d'abord, réseau sinon), UI catalogue (téléchargement Premium, taille, suppression, badge « Disponible hors-ligne »). 67 tests verts. Reste Inc-28 : audit taille app.
- 2026-07-02 (ag) — **Phase 5 — Inc-23 Partage social (5.1)** : `ShareCard` (carte brandée 360×360, dégradé, logo, accomplissement), `showShareSheet` (aperçu + capture RepaintBoundary→PNG 3× → partage natif via share_plus + path_provider). Déclencheurs : fin de quiz (« Partager mon score », carte dorée) et profil (icône partage, carte flamme série). Backlog Phase 5 ajouté (Inc-23→26 ; 24-26 = backend). 62 tests verts.
- 2026-07-02 (af) — **Phase 4 — Inc-21 Multi-métiers** : `professions_catalog` (8 métiers, noms/icônes, `professionDisplayName`/`professionIcon`), `activeProfessionProvider` (bascule mémorisée, défaut = recommandé), `ContentRepository.fetchProfessions`, `CatalogueScreen` + route + action ↔ sur Parcours. Backend activé (déjà dans le seed) → 2 métiers jouables. Orientation `kAvailableProfessionSlugs` étendu. `professionDisplayName` migré (code, sans l10n) ; `shared/profession_label.dart` supprimé. 62 tests verts. Reste Inc-22 : JSON des 6 autres métiers.
- 2026-07-02 (ae) — **Inc-18 RevenueCat (3.2-3.4)** → **Phase 3 complète (code)**. `PurchaseService` (configure/offerings/purchase(PurchaseParams)/restore, entitlement `premium`, défensif), clé via `REVENUECAT_API_KEY` (--dart-define), init + écoute dans `ScoolFreeApp` → pilote le flag Premium, paywall branché (achat réel si configuré, sinon simulation). Manual-tasks RevenueCat ajoutées. 59 tests verts. Reste config comptes (RevenueCat/AdMob) côté user.
- 2026-07-02 (ad) — **Inc-19 Parrainage (3.5)** : `ReferralController` (code unique local, `redeem` avec RedeemResult), Premium **temporaire** ajouté au PremiumController (essai 3 jours cumulable), `ReferralScreen` (code + partage `share_plus` + saisie + compteur), entrée Paramètres. Côté filleul complet ; récompense parrain + comptage = backend (documenté). 59 tests verts. Phase 3 : reste Inc-18 RevenueCat (compte requis).
- 2026-07-02 (ac) — **Inc-20 AdMob (3.6)** : `AdService` (ID de test Google, défensif) — interstitiel en fin de quiz (gratuit uniquement, préchargé), pub récompensée pour recharger les vies (bouton « Regarder une pub » de l'écran plus-de-vies → `heartsController.refill`). App ID test dans AndroidManifest. Zéro pub en Premium. À faire avant publication : ID réels + config iOS. 54 tests verts.
- 2026-07-02 (ab) — **Phase 3 démarrée — Inc-17 Freemium (3.1)** : `premiumProvider` réel (flag local, RevenueCat le pilotera). Gating : niveaux Intermédiaire/Avancé verrouillés en gratuit (cadenas + paywall au tap), vies illimitées en Premium, explication détaillée réservée Premium (teaser en gratuit). `PaywallScreen` (avantages, plans, note dev), simulation Premium dans les Paramètres. Backlog Phase 3 ajouté (Inc-17→20). 54 tests verts.
- 2026-07-02 (aa) — **Inc-15 Ligues (2.4)** → **Phase 2 COMPLÈTE**. Suivi XP hebdo (reset weekly + lastWeekXp) dans ProgressService. `league` : 5 paliers, `weeklyStandings` déterministe (concurrents simulés), `tierDelta`/`applyTierDelta` purs testés. `LeagueController` (montées/descentes au changement de semaine), `LeagueScreen` (classement, zones promo/relégation), carte accueil. Simulation locale documentée (ADR-007) — backend réel plus tard. Correctif Gradle : core library desugaring activé (requis par flutter_local_notifications). 54 tests verts.
- 2026-07-02 (z) — **Inc-16 Notifications (2.6, partiel)** : `NotificationService` (rappel quotidien local via flutter_local_notifications + timezone, défensif), câblé aux Paramètres (toggle/heure → planifie/annule), permissions Android ajoutées. Non vérifiable sans appareil (build local bloqué). Autres types (série en danger, révisions, nouveau contenu, classement) → planif fine/FCM plus tard. 50 tests verts. **Phase 2 : reste uniquement les Ligues (2.4, backend multi-utilisateurs).**
- 2026-07-02 (y) — **Inc-14 Défis hebdomadaires (2.5)** : RPC **0008** `get_challenge_questions` (lot déterministe/semaine, sans solutions), défi 20 questions + XP bonus (15/correct), QuizScreen étendu (preloadedQuestions + challengeWeekKey), `ChallengeController` (semaines relevées), `ChallengeScreen`, carte sur l'accueil. `currentWeekIndex` pur testé. 50 tests verts. Reste Phase 2 : ligues (2.4, backend), notifications (2.6, natif).
- 2026-07-02 (x) — **Phase 2 — Streak Freeze (2.1)** : `updateStreak` étendu (protection couvre 1 jour manqué → série sauvée, −1 protection ; 4 cas testés), `streakFreezes` dans ProgressService (2 offertes au départ, décrément auto), carte « Protection de série » sur le profil. 47 tests verts. Reste Phase 2 : défis (2.5, RPC 0008), ligues (2.4, backend), notifications (2.6, natif).
- 2026-07-02 (w) — **Phase 2 — Rangs XP (2.2)** : `Rank`/`rankForXp` purs testés (Bronze→Maître, seuils 0/100/300/700/1500/3000), carte de rang sur le profil (icône, barre vers rang suivant, XP restant). 44 tests verts. Reste Phase 2 : streak freeze (2.1), défis (2.5), ligues (2.4, backend), notifications (2.6, natif).
- 2026-07-02 (v) — Refonte **écran Glossaire** (demande user) : en-tête bleu dégradé (titre + compteur + recherche intégrée), regroupement alphabétique (en-têtes de lettre), cartes à pastille colorée par initiale, états vide/chargement. Analyze 0 issue, 41 tests verts.
- 2026-07-02 (u) — **Bulle de démarrage** au tap d'un nœud (`module_start_sheet`, Duolingo). **Phase 2 démarrée — Badges (2.3)** : 8 succès (`ScoolBadge` + `evaluateBadges` purs testés), `BadgeController` réactif+persistant, célébration sur l'écran de résultat, section Succès sur le profil (obtenus/verrouillés, x/8). Ajout `perfectQuizzes` au ProgressService. 41 tests verts. Reste Phase 2 : streak freeze, rangs, ligues (backend), défis, notifications (FCM). Rappel : validation Supabase (migrations 0006/0007, deploy Edge Function) = tâches user.
- 2026-07-02 (t) — UX (référence Duolingo, demande user) : **barre de navigation basse** persistante (`ScaffoldWithNav` + `StatefulShellRoute` : Accueil/Parcours/Glossaire/Profil, état conservé) ; routes plein écran (quiz/leçon/paramètres) recouvrent la nav ; en-tête d'accueil nettoyé ; initialLocation `/home`. **États des nœuds du parcours** : terminé (coche), en cours (étoile+anneau), à venir (atténué) via `completedModuleIds`. `navigationBarTheme` (indicateur vert). Ligues/amis/gemmes/badges = Phases 2/3/5 (planifiés). 38 tests verts.
- 2026-07-02 (s) — **Inc-10 Paramètres + RGPD** livré → **MVP COMPLET**. `SettingsController` (langue → locale MaterialApp, rappels quotidiens on/off + heure), setters objectif/niveau (OnboardingStore), édition du nom. `SettingsScreen` (compte, apprentissage, notifications, langue, légal, zone sensible), `LegalScreen` (placeholder confidentialité/CGU). **Suppression de compte RGPD** : Edge Function `delete-account` (service_role, cascade) + effacement local + signOut. Entrée via icône engrenage dans le profil. Routes `/settings`, `/legal/:kind`. 38 tests verts. À faire user : déployer l'Edge Function.
- 2026-07-02 (r) — **Inc-9 Profil + stats** livré (sans migration). `ProgressService` étendu (quiz complétés, correct/total → score moyen, temps total, modules terminés, historique 30, date d'inscription, nom). `ProfileScreen` : identité, progression globale (modules terminés/total via parcours), niveau actuel, grille de stats, historique. Icône profil sur l'accueil, déconnexion déplacée dans le profil. Route `/profile`. 38 tests verts.
- 2026-07-02 (q) — **Inc-8 Glossaire interactif** livré (sans migration). `GlossaryRepository` + `glossaryProvider`, `GlossaryIndex.fromTerms` (regex unique, pure, testée), `GlossaryText` (termes cliquables dans les leçons → feuille de définition), `GlossaryScreen` (recherche + liste), `GlossaryTermSheet`. Entrée via icône livre sur l'accueil, route `/glossary`. Intégré aux cartes de leçon. 38 tests verts.
- 2026-07-02 (p) — **Inc-7 Répétition espacée** livré. `scheduleNext` pur (Ebbinghaus 1/3/7/30j, graduation, reset), `SpacedRepetitionService` local (file JSON), controller + `dueReviewCount/Ids`. Quiz alimente la file à chaque réponse. Accueil : « révisions du jour » réelles (nudge cliquable). Session de révision (XP réduit) via RPC **0007** `get_questions`. Route `/review`. 35 tests verts.
- 2026-07-02 (o) — **Inc-6 Accueil dynamique** livré (sans migration). `ProgressService` local (XP total, streak jours civils, minutes du jour, dernier module), `updateStreak` pur testé. Accueil : série 🔥 / XP ⚡ / objectif du jour réels, « Continuer » reprend le dernier module. Quiz alimente la progression (XP + temps). Révisions réelles → Inc-7. 31 tests verts.
- 2026-07-02 (n) — Correctif (signalé par user) : **micro-leçon manquante avant le quiz** (INTAKE 1.3). Ajout `LessonScreen` (cartes à swiper, texte/analogies stylées), `ContentRepository.fetchLesson` + `lessonProvider(moduleId)`, modèles `LessonContent`/`LessonCard`. Flux module = nœud → leçon → quiz. Cartes déjà en base (seed, lisibles via 0005, aucune migration). Ancien `module_screen.dart` placeholder supprimé. 26 tests verts, analyze 0 issue.
- 2026-07-02 (m) — **Inc-5 Système de vies** livré (sans migration). `HeartsService` local (max 5, −1/erreur, +1 toutes les 2 h, modèle Duolingo), logique `computeRegen` pure testée. `HeartsController` + `isPremiumProvider` (false MVP → vies illimitées si Premium). `HeartsIndicator` (accueil + quiz), `OutOfHeartsView` (compte à rebours live, pub Phase 3). Quiz : erreur = −1 cœur, blocage à 0. 26 tests verts.
- 2026-07-02 (l) — **Inc-4 Moteur de quiz** livré. Migration **0006** : RPC `get_module_quiz` (questions sans solutions, choix mélangés) + `check_answer` (validation serveur), `SECURITY DEFINER`, grant anon/authenticated. Flutter : `QuizRepository`, modèles, `QuizScreen` (flux complet), vues des 7 formats (choix avec révélation colorée, drag_drop réordonnable, match_pairs par couleurs), `CodeBlock` monospace, `FeedbackPanel` glissant, `QuizResultView` animé, retour haptique. Route `/module/:id/quiz`, module → quiz. Cœurs visuels (persistance Inc-5). 21 tests verts. **À faire user** : ré-exécuter `apply_all_migrations.sql` (0006) pour activer les quiz.
- 2026-07-02 (k) — Refonte UI (demande user) : **correctif ordre modules** (PostgREST Dart trie descendant par défaut → `ascending: true` sur niveaux + modules, désormais 1→18). **Accueil** redessiné (en-tête dégradé, pastilles stats, carte reprise animée, objectif du jour, révisions). **« Mon parcours »** transformé en **chemin d'apprentissage** façon Duolingo (bannières de niveau colorées, nœuds circulaires 3D en zigzag, tactiles). Composants `StatPill`, `GradientHeader`, `_PathNode`. Zéro emoji (icônes vectorielles Material uniquement). Helper `professionDisplayName` mutualisé. 17 tests verts, analyze 0 issue.
- 2026-07-02 (j) — Ajustement onboarding (demande user) : **7ᵉ question d'orientation** ajoutée (min 6 garanti + test de non-régression), et **réordonnancement du garde** → onboarding **avant** la connexion (mini-quiz sans compte ; auth branchée après, contournée en dev). Smoke test màj (1er lancement = onboarding). 17 tests verts, analyze 0 issue.
- 2026-07-02 (i) — **Inc-3 Navigation contenu** livré : `ContentRepository` (Supabase, résolution de traductions fr fallback), modèles, providers (parcours recommandé), `ParcoursScreen` (niveaux → modules, états loading/empty/error/retry), `ModuleScreen` placeholder, routes `/parcours` + `/module/:id`, bouton d'accueil câblé. Migration **0005** : lecture `anon` du contenu (colonnes solution toujours masquées, ADR-006). i18n fr/en (labels niveaux, pluriels). 16 tests verts. **À faire côté user** : ré-exécuter `apply_all_migrations.sql` (inclut 0005) pour rendre le contenu lisible.
- 2026-07-02 (h) — **Inc-2 Onboarding** livré : flux accueil → 6 questions d'orientation → objectif (5/10/15) → niveau (vrai/faux débutant) → recommandation de parcours. Scoring générique (restreint au front-end dispo au MVP). Persistance locale (`OnboardingStore` SharedPreferences, source de vérité du garde) + synchro best-effort `public.users` si session. Gate go_router (`/onboarding` à la 1re utilisation). Composant `SelectTile`. i18n fr/en (questions FR en dur, à migrer). 12 tests verts (scoring + contrôleur + store).
- 2026-07-02 (g) — L'utilisateur retombait sur l'écran de connexion (provider anonyme Supabase désactivé → `signInAnonymously` échouait). Passage à un **bypass côté app** : flag `DEV_SKIP_AUTH` → le garde go_router considère l'utilisateur connecté, entrée immédiate dans l'app **sans config Supabase** (session anonyme tentée en bonus). Ajout `.vscode/launch.json` (« ScoolFree (dev) ») pour lancer avec `env/dev.json`. Point clé : **lancer avec `--dart-define-from-file=env/dev.json`**. analyze vert, 7 tests OK.
- 2026-07-02 (f) — Décision utilisateur : **auth différée pour la prod**. Ajout d'un mode DEV (flag `DEV_AUTO_ANON_AUTH`) ouvrant une **session anonyme** au démarrage → app utilisable avec le vrai contenu sans écran de connexion, RLS/anti-triche intacts (ADR-005). Trigger `handle_new_user` rendu compatible comptes sans email. Probe live : « Anonymous sign-ins » actuellement **désactivé** côté Supabase (à activer). `flutter analyze` vert. Auth email/Google conservée pour la prod.
- 2026-07-02 (e) — Correctif seed : bug de découpage (les `code_snippet` multi-lignes cassaient les parties car le splitter filtrait par ligne `insert`). Générateur revu pour collecter **une instruction = un élément** et découper par élément entier. 7 parties régénérées, équilibrage guillemets vérifié (EVEN partout), 11365 inserts = single. En attente : ré-exécution des 7 parties par l'utilisateur.
- 2026-07-02 (d) — Application du schéma côté Supabase : migrations rendues **idempotentes** (drop trigger if exists) après une erreur de trigger existant ; **migrations appliquées et vérifiées** (table `professions` en ligne, RLS active). Seed trop volumineux pour le SQL Editor → générateur mis à jour pour émettre **7 fichiers `parts/seed_part_0X.sql`** (~0,7 Mo chacun, ordre FK préservé). En attente : exécution des 7 parties par l'utilisateur.
- 2026-07-02 (c) — Identifiants Supabase reçus, câblés (`env/dev.json` gitignoré) et vérifiés (auth/health 200). **Inc-1 Authentification** livré : stockage sécurisé des tokens (`SecureLocalStorage` Keychain/Keystore + PKCE), `AuthRepository` (interface + impl Supabase), `AuthController` (AsyncNotifier), écrans connexion/inscription/mot de passe oublié, gardes go_router (redirections session), déconnexion. Erreurs traduites (anti-énumération). 7 tests verts (validators + contrôleur isolé + fumée). Google reporté (choix utilisateur). Migrations à appliquer côté Supabase pour la vérif live.
- 2026-07-02 (b) — **Phase 0 livrée** : projet Flutter (feature-first), dépendances (Riverpod 3, go_router, supabase_flutter, freezed, google_fonts…), design system Duolingo-like (thème clair/sombre, tokens, `PrimaryButton`/`ScoolCard`/`ScoolProgressBar`), i18n ARB (fr/en), 4 migrations SQL (RLS sur toutes les tables + sécurité colonne anti-triche), générateur de seed (`tool/generate_seed.dart`) exécuté sur les 70 fichiers → seed SQL de 1040 questions. `flutter analyze` : 0 issue ; test de fumée vert. Build APK Android bloqué par un souci **machine** (loopback Gradle), pas par le code. Docs : architecture, data-model, manual-tasks, supabase/README.
- 2026-07-02 (a) — Lecture INTAKE + skill, inspection du contenu pédagogique (54 fichiers Front-End, 16 Back-End), vérification toolchain (Flutter 3.41.7 / Dart 3.11.5 / Git 2.54). Rédaction du plan de réalisation.
