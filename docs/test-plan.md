# Plan de tests — ScoolFree (avant 1re mise en ligne)

> Créé le 2026-07-04 (audit complet). Objectif : lister **tous** les tests à réaliser
> avant de publier la v1. Cochez au fur et à mesure. Sources liées :
> `PROJECT_STATE.md` (avancement), `docs/manual-tasks.md` (comptes/consoles).
>
> Légende : ⬜ à faire · ✅ passé · ❌ échoué (noter le détail) · ⏸️ bloqué (raison).

---

## 0. État vérifié le 2026-07-04 (déjà OK)

- [x] `flutter analyze` → **0 issue**.
- [x] `flutter test` → **94 tests unitaires verts** (21 fichiers) — màj 2026-07-04 (+25 : 7 formats, Premium, HeartsService, ProgressService).
- ℹ️ Ces tests couvrent la **logique pure** (validators, cœurs, streak, rangs, badges,
  répétition espacée, ligues, défis, parrainage, packs hors-ligne, modèles de quiz,
  catalogue métiers, glossaire) + un smoke test de démarrage. Ils ne couvrent **pas**
  l'intégration réelle avec Supabase ni le rendu sur appareil (voir sections 3 et 4).

---

## 1. Tests automatisés — ✅ COMPLET (code, sur ce PC)

Trous de couverture repérés à l'audit, tous traités le 2026-07-04 :

- [x] **Parsing/classification des 7 formats** (`quiz_models_test.dart` étendu :
      QCM, Vrai/Faux, Fill the Blank, Spot the Output, Bug Hunting = à choix ; Drag & Drop ;
      Match the Pairs ; code_snippet). *(Rendu widget de chaque format = test appareil §4.)*
- [x] **Premium / gating** (`premium_controller_test.dart` : flag permanent,
      essai temporaire, expiration, cumul). *(Achat réel RevenueCat = test sandbox §4.)*
- [x] **Cœurs — recharge horodatée + persistance** (`hearts_service_test.dart` : load/spend/
      refill, descente à 0, régénération après « app fermée » via ré-instanciation, Premium illimité).
- [x] **Progression** (`progress_service_test.dart` : cumul XP/hebdo, quiz complétés, quiz
      parfait à 100 %, précision correct/answered, historique, persistance, révision non comptée module).
- [x] **Cohérence catalogue** — couverte par `professions_catalog_test.dart` (8 slugs uniques,
      slugs disponibles présents) **+ vérification REST du 2026-07-04** (table `professions` =
      `developpeur-backend`, aligné avec le catalogue). L'écart `developpeur-back-end` du seed
      était hors slug (chemins/commentaires), sans impact.
- [N/A] **Notifications `_nextInstance`** — **non testable en unitaire** : méthode privée +
      dépendante de la plateforme/timezone. Couvert par le **test appareil §4** (réception réelle).

> Commande : `flutter test` (tout) → **94 tests, 0 échec** (état 2026-07-04). À garder à 0 échec avant publication.

---

## 2. Tests d'intégration — build & démarrage ✅ (2026-07-04)

- [x] **Build Gradle (debug)** ✅ `flutter build apk --debug` génère l'APK (~91 s).
- [x] **Build release** ✅ `flutter build apk --release` réussit (signé debug en repli, pas de
      keystore d'upload). Le vrai build prod (`appbundle --release --dart-define-from-file=env/prod.json`
      + keystore) reste à faire **une fois `env/prod.json` et le keystore créés** (`manual-tasks.md`).
- [x] **Taille de l'app < 60 Mo** ✅ **cible atteinte** : APK **split-per-ABI** = arm64-v8a **29,9 Mo**,
      armeabi-v7a **28,0 Mo**, x86_64 **31,3 Mo** (= taille d'install réelle via Play Store/appbundle).
      L'APK **universel** fait 69 Mo mais n'est jamais installé tel quel. → **valide aussi Inc-28 (Phase 6.3)**.
- [N/A ici] **Démarrage in-app** (splash → onboarding/accueil) : **aucun appareil/émulateur Android
      connecté à ce PC** (seulement Windows desktop + Chrome). Le smoke test `widget_test.dart`
      couvre le démarrage logique ; le rendu réel se valide au §4 (sur téléphone).

---

## 3. Tests d'intégration serveur (Supabase) ✅ (2026-07-04, via RPC anon)

> Prérequis : seed chargé (parts 01→07) + migrations 0001→0009 + Edge Function déployée. **Tous OK.**
> RPC testées en direct par appels REST avec la clé `anon` (elles sont `security definer`,
> `grant execute ... to anon`).

- [x] **Contenu chargé + lisible** ✅ : 1040 questions, 70 leçons, 2 professions
      (front-end 3 niveaux, backend 2 niveaux), lecture `anon` OK.
- [x] **Quiz corrigé côté serveur (anti-triche)** ✅ : `get_module_quiz` renvoie les options
      **sans aucune solution** (`key`+`content` seulement, pas de `is_correct`/`correct_answer`) ;
      `check_answer` renvoie `correct:false` sur mauvaise clé et `correct:true` + `correct_answer`
      **seulement après** la réponse. La bonne réponse ne quitte jamais le serveur avant validation.
- [x] **Révisions** (RPC 0007 `get_questions`) ✅ : renvoie les questions demandées, sans solution.
- [x] **Défis hebdo** (RPC 0008 `get_challenge_questions`) ✅ : 20 questions, **déterministe**
      (même `p_seed` → même 1re question), sans solution.
- [x] **Packs hors-ligne** (RPC 0009 `get_offline_pack`) ✅ : renvoie `{profession, levels[...]}`.
- [x] **RLS — lecture données privées** ✅ : `anon` lit **0 ligne** de la table `users`
      (`Content-Range: */0`). *(Isolation complète 2 comptes en écriture = à confirmer au §4 avec 2 sessions.)*
- [x] **Écart slug backend** — ✅ résolu : table `professions` et catalogue utilisent tous deux
      `developpeur-backend` ; le métier backend a ses 2 niveaux liés. Reste rendu in-app (§4).

---

## 4. Tests manuels sur appareil (par fonctionnalité)

### Authentification — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] Inscription email + mot de passe → session créée (selon réglage « Confirm email »).
- [x] Connexion email, mauvais mot de passe → message d'erreur clair (non énumérant).
- [x] Persistance : fermer/rouvrir l'app → toujours connecté.
- [x] **Connexion Google** ✅ 2026-07-04 — login réussi sur l'app installée depuis le Play Store
      (les 3 SHA-1 debug/upload/Play App Signing déclarées dans les clients OAuth Android Google Cloud).
- [ ] Mot de passe oublié → email de reset reçu (modèle FR) — à confirmer.
- [ ] Session serveur invalidée (compte supprimé) → purge locale au démarrage — à confirmer.

### Onboarding — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] Quiz d'orientation (5-7 questions) → recommandation de métier cohérente.
- [x] Choix objectif quotidien (5/10/15 min) + niveau de départ → sauvegardés.
- [x] Ces choix **modifiables** dans Paramètres.

### Parcours & quiz — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] Navigation parcours → niveau → module → leçon → quiz (modules complétés, module suivant débloqué).
- [x] Bonne/mauvaise réponse : feedback + correction ; XP crédités en fin de quiz.
- [x] « Continuer mon parcours » renvoie au bon module (correctif `resumeModuleId`, 2026-07-04).
- [ ] Vérifier explicitement que **les 7 formats** de question s'affichent/se jouent tous.

### Cœurs (vies) — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] 5 cœurs/jour gratuit, -1 par erreur.
- [x] Écran « Plus de vies » affiché à 0 cœur (compte à rebours « prochaine vie »).
- [ ] Recharge auto après 2 h (y compris app fermée) — à confirmer par attente réelle.
- [ ] Pub récompensée → +1 vie / Premium → vies infinies — à confirmer.

### Gamification — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] XP crédités, rangs, ligue affichés ; défi hebdomadaire accessible.
- [x] Badges débloqués + affichés au profil (célébration en fin de quiz).
- [ ] Effets **multi-jours** (streak +1/jour, remise à zéro, Streak Freeze, promo/relégation
      hebdo de ligue) → à confirmer sur plusieurs jours.

### Notifications — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] Rappel quotidien reçu → **correctif manifest confirmé** (receivers `ScheduledNotification*`).
- [x] Autorisation Android 13+ accordée ; notif à l'heure choisie.
- [ ] Fabricants agressifs (Xiaomi/Huawei/Oppo) : vérifier non-bridage batterie sur la durée.

### Monétisation
- [x] Paywall : **prix réels des 2 forfaits affichés** ✅ 2026-07-04 (RevenueCat branché, testé sur appareil via test interne).
- [ ] Achat **sandbox** RevenueCat → Premium activé, entitlement `premium`.
- [ ] Parrainage : code filleul → 3 j Premium accordés.
- [ ] **Pub interstitielle** entre quiz (gratuit) — **jamais** pendant un quiz/leçon.
- [ ] Pub récompensée depuis « Plus de vies ».
- [ ] Simulation Premium (toggle debug) **absente** en build release.

### Hors-ligne
- [ ] Quiz déjà chargé terminable en **mode avion** ; résultats synchronisés au retour réseau.
- [ ] Pack Premium téléchargé → parcours/leçons/quiz jouables 100 % hors-ligne.

### Glossaire, profil, paramètres — ✅ validé sur appareil (utilisateur, 2026-07-04)
- [x] Termes techniques cliquables → définition + exemple ; section glossaire consultable.
- [x] Profil : stats (progression %, quiz complétés, score moyen, temps, rang, historique).
- [x] Paramètres accessibles (objectif, niveau, langue, notifications, légal).
- [ ] Changement de **langue** fr/en réellement appliqué — à confirmer.
- [ ] **Suppression de compte (RGPD)** : Edge Function appelée + données locales effacées + signOut
      — à confirmer (fonction déployée, non testée de bout en bout).

---

## 5. Tests de sécurité & conformité (avant publication)

- [ ] **Aucun secret** dans le binaire/dépôt (seule la clé `anon` publique côté client) ;
      `service_role` uniquement côté Edge Functions.
- [ ] Tokens de session en **stockage sécurisé** (Keystore), pas en clair.
- [ ] **RLS activée** sur toutes les tables (vérif isolation multi-comptes — cf. §3).
- [ ] Validation des entrées **client ET serveur**.
- [ ] Correction quiz **côté serveur** (pas la bonne réponse envoyée au client).
- [ ] RGPD : consentement, suppression de compte fonctionnelle, politique + CGU réelles en ligne.
- [ ] Permissions Android **minimales et justifiées** (notifications, boot, réseau).

---

## 6. Tests pré-store (Google Play)

- [ ] Fiche store FR complète (titre, description, captures, icône) ; ASO.
- [ ] **Data Safety** rempli (données collectées, finalités).
- [ ] Classification du contenu.
- [ ] URL politique de confidentialité en ligne et accessible.
- [ ] Test en **piste interne** Play Console avant production.
- [ ] Parcours nouvel utilisateur complet sur build release signé (dogfooding).

---

## Résumé « prêt à publier ? »

La v1 est publiable quand : §2 build release OK + §3 backend OK + §4 tests appareil verts
sur le chemin critique (auth, quiz, cœurs, paiement sandbox, RGPD) + §5 sécurité OK + §6 store prêt.
Le reste (6 métiers, social backend, microtransactions, push) peut suivre en mises à jour.
