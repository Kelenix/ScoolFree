# Tâches manuelles utilisateur

> Actions qui ne peuvent pas être réalisées par l'IA (comptes, secrets, consoles
> externes). Cochez au fur et à mesure. Le reste du projet avance sans bloquer
> dessus tant que possible.

## ✅ Migration `0010_user_progress` — APPLIQUÉE (2026-07-07)

- [x] **`supabase/migrations/0010_user_progress.sql` appliquée manuellement** par l'utilisateur
      sur `rscinqmfefdzczwehgvz`. **Vérifié** : table `public.user_progress` présente (21 colonnes
      conformes à `exportSnapshot`), RLS active + 3 policies own-row, trigger `handle_new_user`
      étendu, backfill OK (7 users → 7 lignes de progression).
- [ ] **Reste** : rebuild + réinstaller l'app avec le code corrigé, puis test appareil
      bout-en-bout (onboarding→compte→base ; quiz→XP en base ; reconnexion→restauration ;
      premium→base).

## 🔴🔴 CORRECTIF DÉFINITIF persistance & isolation des comptes (2026-07-08)

> Cause racine des bugs « données de l'ancien compte après réinstallation », « code de parrainage
> dupliqué », « onboarding=false en base » : le **stockage local faisait autorité**, était partagé
> entre comptes, **restauré par l'auto-backup Android**, et le code de parrainage était généré
> localement. Corrigé (ADR-011) : base = source de vérité, cache local **lié à un compte** (purge
> au changement de compte), **backup Android désactivé**, code de parrainage **dérivé du compte**.
> Build **1.0.1+4** (`app-release.aab`, 56,8 Mo) prêt.

- [ ] **Appliquer la migration `0011_public_profiles.sql`** (⚠️ **pas encore faite** — `is_public`
      absent en base). Indispensable : sans elle, `fetchProfile` échoue et la restauration depuis le
      serveur ne marche pas. SQL Editor / `supabase db push`.
- [ ] **Redéployer le build 1.0.1+4** en test fermé (l'ancien build ne contient AUCUN de ces
      correctifs — la base montre encore onboarding=false pour les inscriptions du 08/07).
- [ ] **Recommander aux testeurs de désinstaller/réinstaller** après la MAJ : l'auto-backup a pu
      déjà semer des données locales de comptes précédents (le nouveau build ne les restaurera plus,
      et purge au changement de compte, mais un état propre lève tout doute).
- [ ] Vérifier après coup en base : nouvelle inscription → `onboarding_completed=true`,
      `daily_goal_minutes`/`starting_level_code`/`recommended_profession_id` renseignés ; deux
      comptes distincts → `public_code` différents.

## 🟠 Profils publics (Inc-24) — appliquer la migration `0011` (2026-07-08)

> Feature **profils publics opt-in** (INTAKE 5.2) : code app prêt (analyze 0 issue, 103 tests
> verts). Nécessite la migration en base (nouvelles colonnes de visibilité + RPC
> `get_public_profile`).

- [ ] **Appliquer `supabase/migrations/0011_public_profiles.sql`** sur `rscinqmfefdzczwehgvz`
      (SQL Editor / `supabase db push` / MCP hors mode auto). Idempotente.
- [ ] Vérifier : colonnes `is_public`, `public_show_*`, `public_code` sur `public.users` ;
      `select public.get_public_profile('<code>')` renvoie le profil (opt-in) ou NULL ;
      `get_advisors(security)` sans nouvelle alerte.
- ℹ️ La RLS de `users` reste own-row : la lecture inter-utilisateurs passe **uniquement** par la
      RPC `security definer`, qui applique le gating de visibilité par section.

## 🟠 Nouveaux métiers — appliquer le seed régénéré (2026-07-07)

> Contenu ajouté : **Développeur Mobile**, **DevOps / Cloud**, et le niveau **avancé** du
> **Développeur Back-End**. Le seed a été régénéré (`dart run tool/generate_seed.dart`) :
> **4 métiers, 12 niveaux, 153 modules, 2300 questions, 793 termes de glossaire**. Le code app
> est déjà à jour (slugs actifs dans la recommandation). **Reste à charger le contenu en base.**

- [ ] **Appliquer le seed régénéré** sur `rscinqmfefdzczwehgvz` (idempotent, rejouable) :
  - **SQL Editor** : exécuter `supabase/seed/parts/seed_part_01.sql` → `seed_part_16.sql`
    **dans l'ordre** (16 parties, ~0,7 Mo chacune — limite de l'éditeur) ; ou
  - **CLI / psql** : appliquer le fichier unique `supabase/seed/seed_content_generated.sql` (11 Mo).
- [ ] Vérifier ensuite : `select slug from public.professions` → 4 slugs
  (`developpeur-web-front-end`, `developpeur-backend`, `developpeur-mobile`, `devops-cloud`) ;
  `count(*)` modules ≈ 153, questions ≈ 2300.
- ℹ️ Slugs alignés app ↔ base : le dossier `developpeur-devops-cloud` est mappé sur le slug
  **`devops-cloud`** (catalogue + poids de recommandation), et `developpeur-back-end` sur
  **`developpeur-backend`**.

## ⭐ CHECKLIST PRODUCTION (résumé consolidé — 2026-07-03)

> ⚠️ **Important** : la quasi-totalité de ces tâches se fait **AVANT** la mise en ligne
> (impossible de publier sans elles). La vraie distinction n'est pas « avant / après
> publication », mais **OÙ** l'action se fait :
> - 💻 **DANS LE CODE** (sur ce PC, pendant le développement) → l'IA peut le faire, ou
>   vous guider. Résultat : committé dans le dépôt / le build.
> - 🌐 **SUR LES PLATEFORMES** (consoles web : Supabase, Google Cloud, RevenueCat, AdMob,
>   Play Console) → **vous seul** (comptes, paiements, secrets).
> La plupart des sujets ont les **deux volets** : on crée d'abord la ressource sur la
> plateforme (🌐), puis on rapporte son identifiant/clé dans le code (💻).

### 💻 Volet CODE — pendant le développement (l'IA fait / vous validez)

1. **Build prod** : créer `env/prod.json` (SUPABASE_URL, SUPABASE_ANON_KEY, REVENUECAT_API_KEY,
   **sans** DEV_SKIP_AUTH) ; `flutter build appbundle --release --dart-define-from-file=env/prod.json`.
2. **AdMob (code)** : ✅ ID réels Android branchés (`ad_service.dart` + AndroidManifest,
   2026-07-03). Reste iOS (plus tard) : app AdMob iOS + GADApplicationIdentifier + SKAdNetwork.
3. **Signature Android** : ✅ config Gradle release faite (lit `android/key.properties`,
   repli debug s'il est absent). Reste à vous : créer le keystore (`keytool`) +
   `android/key.properties` — voir procédure dans la section signature ci-dessous.
4. **Identité** : icône de lanceur (PNG 1024, mascotte) + splash natif ;
   nom affiché « ScoolFree » ; confirmer `applicationId` com.scoolfree.scoolfree (irréversible).
5. **Légal (code)** : intégrer dans l'app la politique de confidentialité + CGU réelles
   (remplace les placeholders). *(nécessite d'abord la rédaction, volet 🌐)*
6. **Assets** : supprimer les PNG Icons8 non utilisés (ou attribution) ; vérifier licences Lottie.

### 🌐 Volet PLATEFORMES — avant publication (vous seul, consoles en ligne)

1. **Supabase** : seed parts 01→**16** (4 métiers, 2026-07-07) ; ré-exécuter `apply_all_migrations.sql` (0001→**0010**) ;
   déployer Edge Function `delete-account` ; activer Email/Password (+ Confirm email) ;
   Google Sign-In (OAuth Google Cloud + SHA-1) ; modèles d'email FR.
   *(⚠️ celui-ci est nécessaire dès MAINTENANT en dev pour avoir le contenu réel)*
2. **RevenueCat** : compte + clés publiques ; produits mensuel/annuel dans Play Console
   (tarifs par zone) ; entitlement **`premium`** ; test sandbox.
3. **AdMob** : compte + unités interstitiel/récompensée. *(→ puis volet 💻 n° 2)*
4. **Google Play** : compte (25 $) ; keystore d'upload ; fiche store FR ; Data Safety ;
   classification ; URL politique de confidentialité.
5. **Légal** : ✅ politique + CGU rédigées (`docs/legal/`) et **hébergées** (GitHub public, vérifié 2026-07-04).
   - Politique : https://github.com/Kelenix/ScoolFree_privacy/blob/main/Politique%20de%20confidentialit%C3%A9%20%E2%80%94%20ScoolFree.md
   - CGU : https://github.com/Kelenix/ScoolFree_privacy/blob/main/Conditions%20G%C3%A9n%C3%A9rales%20d'Utilisation%20(CGU)%20%E2%80%94%20ScoolFree.md

### 📱 Tests sur appareil — juste avant publication

- Notifications, pubs réelles, achat sandbox, hors-ligne (mode avion),
  suppression de compte, parcours nouvel utilisateur ; taille < 60 Mo.
- 👉 **Plan de tests complet et détaillé** : voir **`docs/test-plan.md`** (audit 2026-07-04).

### 🚀 Après publication / plus tard

- **AdMob** : associer l'app à sa fiche Play Store (Paramètres de l'app → « Associer
  l'application au store ») → déclenche l'examen d'approbation ; la diffusion est limitée
  d'ici là (normal). *(à l'enregistrement, répondre « Non » à « disponible sur une
  plate-forme de téléchargement ? » tant que l'app n'est pas publiée)*
- Apple Developer (99 $/an, macOS), FCM/APNs, CI/CD, backend ligues/amis.

---

## 🔴 Requises pour activer le backend (Phase 0 → Phase 1)

- [x] **Identifiants Supabase fournis** (URL + clé anon) et câblés dans
      `env/dev.json` (fichier **gitignoré**). Vérifiés : `auth/health` → 200.
- [x] **Migrations appliquées** (`apply_all_migrations.sql`) — vérifié : table `professions`
      en ligne et RLS active (anon voit `[]`).
- [x] **Charger le contenu** — ✅ vérifié par REST le 2026-07-04 : **1040 questions**, **70 leçons**,
      **2 professions** (`developpeur-web-front-end` 3 niveaux, `developpeur-backend` 2 niveaux).
- [x] **Rendre le contenu lisible + activer les quiz** — ✅ lecture `anon` OK (migration `0005`
      appliquée : l'API REST renvoie bien le contenu). RPC 0006-0009 déployées avec
      `apply_all_migrations.sql`. *(Le bon fonctionnement in-app des quiz/révisions/défis/packs
      reste à confirmer sur appareil — voir `docs/test-plan.md` §3-4.)*

### Lancer l'app (une fois les migrations appliquées)
```
flutter run --dart-define-from-file=env/dev.json
```
> ⚠️ Ne mettez jamais la clé `service_role` dans l'app ni dans le dépôt. Seule la clé
> `anon` (publique, protégée par les RLS) est utilisée côté client.

## 🟢 Mode DEV — accéder à l'app sans écran de connexion (choix actuel)

L'auth est **mise de côté** (branchée pour la prod). En dev, le flag `DEV_SKIP_AUTH=true`
(dans `env/dev.json`) **contourne le garde de navigation** → on entre direct dans l'app,
**sans aucune configuration Supabase**.

- [ ] **Lancer l'app AVEC le fichier d'env** (indispensable pour transmettre le flag) :
  - VS Code / Cursor : Run and Debug → **« ScoolFree (dev) »** → F5.
  - CLI : `flutter run --dart-define-from-file=env/dev.json`.
  - Android Studio : Edit Configurations → « Additional run args » → `--dart-define-from-file=env/dev.json`.
- ℹ️ **Bonus contenu réel** (facultatif) : pour lire le contenu chargé (RLS `to authenticated`),
  active « Anonymous sign-ins » (Supabase → Authentication → Providers) **et** ré-exécute
  `supabase/apply_all_migrations.sql` (trigger profil compatible comptes sans email).
  Sans ça, on entre quand même dans l'app (écrans qui ne dépendent pas encore du contenu).
- ℹ️ **Production** : `DEV_SKIP_AUTH` à `false` (ou l'omettre) → l'auth email/Google reprend la main.

## 🟠 Suppression de compte RGPD (Edge Function)

La suppression de compte réelle (côté serveur) passe par une Edge Function fournie
(`supabase/functions/delete-account/index.ts`). En dev sans session, l'app efface
seulement les données locales ; avec une session, elle appelle cette fonction.

- [x] **Déployée** ✅ 2026-07-04 (`supabase functions deploy delete-account` →
      projet `rscinqmfefdzczwehgvz`, statut **ACTIVE v1**). Secrets `SUPABASE_URL` /
      `SUPABASE_SERVICE_ROLE_KEY` fournis automatiquement.
- [ ] Vérifier **sur appareil** que la suppression de compte fonctionne de bout en bout
      (session réelle → fonction appelée → `auth.users` supprimé, cascade `public.users`).

## 🟠 Requises pour l'authentification (production, plus tard)

- [ ] **Activer Email/Password** dans Supabase → Authentication → Providers.
- [ ] **Confirmation d'email** (Auth → Providers → Email → « Confirm email ») :
  - **Activée** (recommandé prod) : après inscription, l'utilisateur doit cliquer le
    lien reçu avant d'avoir une session. L'app le gère (message « confirme ton email »).
  - **Désactivée** (pratique pour tester le MVP) : session créée immédiatement à l'inscription.
  - 👉 Décision produit/sécurité à trancher ; par défaut je m'aligne sur votre réglage Supabase.
- [ ] **Configurer Google Sign-In** (obligatoire, marché Android africain) :
  - ⚠️ Utiliser un **projet Google Cloud dédié « ScoolFree »** (pas devionnyxBot) — le nom
    du projet apparaît sur l'écran de consentement Google.
  - Créer **2 clients OAuth** dans Google Cloud Console :
    1. **Android** : package `com.scoolfree.scoolfree` + SHA-1. Empreintes à déclarer :
       - debug (dev, ce PC) : `19:80:3A:E0:21:11:A6:C1:06:6F:FE:62:81:56:58:E1:6C:62:82:E5`
       - upload keystore (dès sa création) : `keytool -list -v -keystore android\upload-keystore.jks -alias upload`
       - **Play App Signing** (après déclaration dans Play Console → Signature de l'app) —
         sans elle, Google Sign-In échoue en prod.
    2. **Application Web** : son Client ID + Secret → Supabase → Auth → Providers → Google ;
       son Client ID servira aussi de `serverClientId` dans le code Flutter.
  - ✅ **Code Flutter câblé** (2026-07-03) : bouton « Continuer avec Google » sur les écrans
    de connexion/inscription (google_sign_in v7 natif → `signInWithIdToken`). Le bouton
    n'apparaît que si `GOOGLE_WEB_CLIENT_ID` est fourni au build.
  - [ ] **Coller le Client ID WEB** dans `env/dev.json` → clé `GOOGLE_WEB_CLIENT_ID`
    (remplacer le placeholder). Idem dans `env/prod.json` plus tard.
- [ ] **Modèles d'email** (réinitialisation de mot de passe) : personnaliser en FR.

## 🔧 Environnement machine — build Android ✅ RÉSOLU (2026-07-04)

Le build Gradle **fonctionne** : `flutter build apk --debug` produit
`build/app/outputs/flutter-apk/app-debug.apk` (~91 s), l'app tourne sur appareil réel.
L'ancienne erreur `Unable to establish loopback connection` ne se reproduit plus.

> Historique : sur ce PC, les builds Gradle échouaient avec
> `java.io.IOException: Unable to establish loopback connection` (problème réseau local,
> pas le code). Résolu — plus d'action nécessaire.

## 🔧 Notifications — à tester sur appareil

Le rappel quotidien local est implémenté (`flutter_local_notifications` + `timezone`),
mais son déclenchement ne peut se vérifier que sur un vrai téléphone :
- [ ] **Reconstruire l'app entièrement** (`flutter run` / réinstallation, pas de hot reload) :
      le correctif touche `AndroidManifest.xml`, il faut un nouveau build pour le prendre.
- [ ] Activer « Rappel quotidien » dans Paramètres → accepter l'autorisation (Android 13+).
- [ ] Vérifier la réception à l'heure choisie (le lendemain si l'heure du jour est passée).
- ℹ️ Permissions Android déjà déclarées (`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`).
- ℹ️ Correctif 2026-07-04 : `receiver` `ScheduledNotificationReceiver` +
      `ScheduledNotificationBootReceiver` ajoutés au manifest. Sans eux (flutter_local_notifications
      v16+ ne les déclare plus lui-même), l'alarme se programmait mais **aucune notif ne
      s'affichait** — cause du « les notifications ne fonctionnent pas ».
- ℹ️ Fabricants (Xiaomi/Huawei/Oppo…) : vérifier que l'app n'est pas bridée par
      l'optimisation batterie, sinon les rappels programmés peuvent être retardés/supprimés.
- ℹ️ Types push (nouveau contenu, classement) → nécessiteront FCM/APNs plus tard.

## 🟠 Abonnements RevenueCat (avant publication)

Le code est prêt ; sans clé, l'app utilise un **abonnement simulé** (dev). Pour activer les
vrais achats :
- [ ] ⚠️ **URGENT — Régénérer la clé secrète** : une clé `sk_...` a été partagée en clair
      (conversation IA, 2026-07-03). Dashboard RevenueCat → API Keys → régénérer la Secret Key.
      La clé `sk_` ne va **jamais** dans l'app : elle sert uniquement aux appels serveur.
- [x] Clé **publique Android `goog_`** intégrée dans `env/dev.json` + `env/prod.json` (2026-07-04) ;
      entitlement `premium` + offering `default` (current, 2 packages Play Store) créés ; abonnement
      Play `scoolfree_premium` (forfaits `monthly` + `annual` actifs) ; compte de service connecté.
      Reste : propagation Google du droit « validate purchases » + test d'achat sandbox.
- [ ] Compte **RevenueCat** + app : ✅ fait (2026-07-03).
- [ ] Configurer les **produits d'abonnement** (mensuel/annuel) dans Google Play Console et
      App Store Connect, avec la **tarification par zone** (Europe 5-10 €/mois, Afrique 1000-2500 FCFA/mois).
- [ ] Dans RevenueCat, créer un **entitlement nommé `premium`** et y attacher les produits.
- [ ] Lancer/builder avec `--dart-define=REVENUECAT_API_KEY=<clé publique de la plateforme>`.
- ℹ️ Microtransactions (pack de vies, indice, Streak Freeze à l'unité) = produits **non-renouvelables**
      RevenueCat, à ajouter ensuite au paywall.

## 🟠 Publicités AdMob (avant publication)

Le code utilise les **ID de test Google** (fonctionnels sans compte, marqués « Test Ad »).
Avant de publier :
- [ ] Créer un compte **AdMob**, une app, et des unités **interstitiel** + **récompensée**.
- [ ] Remplacer dans `lib/features/ads/ad_service.dart` les unités par tes ID réels.
- [ ] Remplacer l'**App ID** de test dans `android/app/src/main/AndroidManifest.xml`
      (`com.google.android.gms.ads.APPLICATION_ID`).
- [ ] iOS : ajouter `GADApplicationIdentifier` + les identifiants **SKAdNetwork** dans `Info.plist`.
- ℹ️ À tester sur appareil (interstitiel en fin de quiz en gratuit ; pub récompensée depuis « plus de vies »).

## 🟠 Signature Android (avant publication)

La config Gradle est **déjà faite** : `android/app/build.gradle.kts` lit
`android/key.properties` s'il existe, sinon repli sur la signature debug (le dev
n'est jamais bloqué). Reste à faire par vous, **une seule fois** :

- [ ] **Créer le keystore d'upload** (terminal, depuis la racine du projet) :
  ```
  keytool -genkey -v -keystore android\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  ```
  Choisir un mot de passe fort ; répondre aux questions d'identité (nom, organisation…).
  > Si `keytool` est introuvable : il est dans le JDK livré avec Android Studio, p.ex.
  > `& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" ...`
- [ ] **Créer `android/key.properties`** (gitignoré) avec ce contenu :
  ```
  storePassword=<mot de passe du keystore>
  keyPassword=<mot de passe de la clé (souvent identique)>
  keyAlias=upload
  storeFile=upload-keystore.jks
  ```
- [ ] **SAUVEGARDER le keystore + mots de passe** hors du PC (cloud privé, gestionnaire de
  mots de passe). ⚠️ Perdu = impossible de mettre à jour l'app (atténué si Play App Signing,
  mais la sauvegarde reste indispensable). Ne jamais le committer.
- [x] ✅ **Keystore créé + `key.properties` + AAB signé** (2026-07-04). Empreintes de la **clé d'upload** :
  - SHA-1 : `CE:7C:3B:2D:C5:D7:95:91:8A:96:2F:F6:8C:86:4D:48:88:19:8A:8B`
  - SHA-256 : `3F:5B:63:73:6E:48:32:74:BA:06:22:83:7B:C8:63:47:E3:39:5A:AF:C2:0D:BB:79:FC:78:BE:CF:B0:39:63:02`
  - AAB : `build/app/outputs/bundle/release/app-release.aab` (56,7 Mo).
- **SHA-1 Play App Signing** (clé Google Play, pour l'app installée depuis le Store) :
  `16:4D:59:5A:C5:EA:35:3F:A4:E2:49:D8:C3:E9:44:9B:C8:9B:5A:1B` (récupérée 2026-07-04).
- ⚠️ **Google Sign-In** : 3 clients OAuth Android (même package `com.scoolfree.scoolfree`), un par SHA-1 :
  debug `19:80:3A…`, upload `CE:7C:3B…`, **Play App Signing `16:4D:59…`**. Sans le client Play App Signing,
  le login Google échoue sur l'app installée depuis le Store.

## 🟡 Plus tard (phases ultérieures — pour mémoire)

- [ ] Phase 3 — Compte **RevenueCat** + produits d'abonnement (mensuel/annuel).
- [ ] Phase 3 — Compte **Google AdMob** (interstitiels + pub récompensée).
- [ ] Publication — Compte **Google Play Console** (25 $ une fois) + fiche store FR.
- [ ] Publication — Compte **Apple Developer** (99 $/an) + build/signature sur macOS/CI.
- [ ] Notifications push (FCM / APNs) : clés serveur.

## Notes de sécurité

- Les secrets ne sont **jamais** committés : l'app lit la config via `--dart-define`.
- Les RLS sont activées sur toutes les tables ; la clé anon est sans danger côté client.
- La correction des quiz sera vérifiée **côté serveur** (RPC `check_answer`, Phase 1)
  pour empêcher la triche.
