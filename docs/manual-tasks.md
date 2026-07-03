# Tâches manuelles utilisateur

> Actions qui ne peuvent pas être réalisées par l'IA (comptes, secrets, consoles
> externes). Cochez au fur et à mesure. Le reste du projet avance sans bloquer
> dessus tant que possible.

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

1. **Supabase** : seed parts 01→07 ; ré-exécuter `apply_all_migrations.sql` (0001→0009) ;
   déployer Edge Function `delete-account` ; activer Email/Password (+ Confirm email) ;
   Google Sign-In (OAuth Google Cloud + SHA-1) ; modèles d'email FR.
   *(⚠️ celui-ci est nécessaire dès MAINTENANT en dev pour avoir le contenu réel)*
2. **RevenueCat** : compte + clés publiques ; produits mensuel/annuel dans Play Console
   (tarifs par zone) ; entitlement **`premium`** ; test sandbox.
3. **AdMob** : compte + unités interstitiel/récompensée. *(→ puis volet 💻 n° 2)*
4. **Google Play** : compte (25 $) ; keystore d'upload ; fiche store FR ; Data Safety ;
   classification ; URL politique de confidentialité.
5. **Légal** : rédiger politique de confidentialité + CGU réelles ; héberger la politique en ligne.

### 📱 Tests sur appareil — juste avant publication

- Notifications, pubs réelles, achat sandbox, hors-ligne (mode avion),
  suppression de compte, parcours nouvel utilisateur ; taille < 60 Mo.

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
- [ ] **Charger le contenu** dans le SQL Editor Supabase (le seed complet dépasse la limite
      de taille de l'éditeur) : coller-exécuter **dans l'ordre** les 7 fichiers
      **`supabase/seed/parts/seed_part_01.sql`** → **`seed_part_07.sql`**
      (chacun ~0,7 Mo, une transaction chacun).
- [ ] **Rendre le contenu lisible + activer les quiz** : ré-exécuter
      **`supabase/apply_all_migrations.sql`** (idempotent — inclut `0005` lecture `anon` du
      contenu, `0006` RPC de quiz, `0007` RPC de révision, `0008` RPC des défis, `0009` RPC
      des packs hors-ligne). Sans `0005` « Mon parcours » est vide ; sans `0006` le quiz échoue ;
      sans `0007` les révisions ; sans `0008` le défi ; sans `0009` le téléchargement hors-ligne.
  > Alternative (connexion directe / psql) : un seul fichier `supabase/seed/seed_content_generated.sql`.
  > Voir `supabase/README.md`.
- [ ] **Me signaler** une fois appliqué (ou coller toute erreur SQL) pour que je vérifie
      la connexion réelle et démarre la Phase 1.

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

- [ ] **Déployer** : `supabase functions deploy delete-account`
      (les secrets `SUPABASE_URL` et `SUPABASE_SERVICE_ROLE_KEY` sont fournis
      automatiquement par Supabase — rien à configurer).
- [ ] Vérifier que la suppression de `auth.users` cascade bien sur `public.users`
      (contrainte `on delete cascade` déjà en place).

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

## 🔧 Environnement machine — build Android bloqué

Sur ce PC, tout build Gradle échoue avec
`java.io.IOException: Unable to establish loopback connection`
(reproduit en Bash **et** PowerShell, avec/sans IPv4 forcé). C'est un problème
**réseau local de la machine**, pas du code (l'app compile : `flutter analyze`
et les tests passent). Pistes de résolution :

- [ ] Vérifier que `C:\Windows\System32\drivers\etc\hosts` contient bien
      `127.0.0.1  localhost` (et n'est pas corrompu).
- [ ] Autoriser Java/Gradle dans le pare-feu / l'antivirus (blocage loopback fréquent).
- [ ] Tester `ping 127.0.0.1` et `curl http://127.0.0.1` ; réactiver l'interface loopback si besoin.
- [ ] Une fois résolu : `flutter run` (device déjà détecté) pour lancer l'app.

## 🔧 Notifications — à tester sur appareil

Le rappel quotidien local est implémenté (`flutter_local_notifications` + `timezone`),
mais son déclenchement ne peut se vérifier que sur un vrai téléphone :
- [ ] Activer « Rappel quotidien » dans Paramètres → accepter l'autorisation (Android 13+).
- [ ] Vérifier la réception à l'heure choisie (le lendemain si l'heure du jour est passée).
- ℹ️ Permissions Android déjà déclarées (`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`).
- ℹ️ Types push (nouveau contenu, classement) → nécessiteront FCM/APNs plus tard.

## 🟠 Abonnements RevenueCat (avant publication)

Le code est prêt ; sans clé, l'app utilise un **abonnement simulé** (dev). Pour activer les
vrais achats :
- [ ] ⚠️ **URGENT — Régénérer la clé secrète** : une clé `sk_...` a été partagée en clair
      (conversation IA, 2026-07-03). Dashboard RevenueCat → API Keys → régénérer la Secret Key.
      La clé `sk_` ne va **jamais** dans l'app : elle sert uniquement aux appels serveur.
- [ ] Fournir la clé **publique Android** (commence par **`goog_`**) : RevenueCat →
      Projet → API Keys → « Public app-specific API keys » → app Android.
      La mettre dans `env/dev.json` / `env/prod.json` sous `REVENUECAT_API_KEY`.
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
- [ ] Vérifier : `flutter build appbundle --release --dart-define-from-file=env/prod.json`
  (une fois le problème loopback Gradle de la machine résolu — voir section 🔧).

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
