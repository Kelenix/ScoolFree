# Guide de mise en ligne — ScoolFree (Google Play)

> Journal complet et ordonné de tout ce qui a été fait pour publier ScoolFree sur Google Play,
> du build signé jusqu'à la monétisation RevenueCat. Sert de référence pour ne pas avoir à
> tout redemander. Rédigé le 2026-07-04.
>
> Légende : 💻 = côté code/PC · 🌐 = console web (toi) · ✅ = fait · ⏳ = en cours/à faire.

---

## 0. Identifiants clés (à garder sous la main)

| Élément | Valeur |
|---|---|
| **Package / applicationId** | `com.scoolfree.scoolfree` (irréversible) |
| **Version actuelle** | `1.0.0+2` (pubspec `version:`) |
| **Projet Supabase (ref)** | `rscinqmfefdzczwehgvz` |
| **SHA-1 debug** (flutter run) | `19:80:3A:E0:21:11:A6:C1:06:6F:FE:62:81:56:58:E1:6C:62:82:E5` |
| **SHA-1 upload** (APK/AAB release local) | `CE:7C:3B:2D:C5:D7:95:91:8A:96:2F:F6:8C:86:4D:48:88:19:8A:8B` |
| **SHA-1 Play App Signing** (app du Store) | `16:4D:59:5A:C5:EA:35:3F:A4:E2:49:D8:C3:E9:44:9B:C8:9B:5A:1B` |
| **Google Web Client ID** (serverClientId) | `872870363933-8p00238g4qhpk06ff670tpidiufqrrmg.apps.googleusercontent.com` |
| **RevenueCat — entitlement** | `premium` |
| **RevenueCat — offering** | `default` (current) : packages `$rc_monthly` + `$rc_annual` |
| **RevenueCat — clé publique Android** | `goog_...` (dans `env/*.json` → `REVENUECAT_API_KEY`) |
| **Play — abonnement** | `scoolfree_premium` (forfaits `monthly` + `annual`) |
| **Compte de service RevenueCat** | `revenuecat@scoolfree.iam.gserviceaccount.com` |
| **Politique de confidentialité (URL)** | github.com/Kelenix/ScoolFree_privacy (page « Politique… ») |
| **CGU (URL)** | github.com/Kelenix/ScoolFree_privacy (page « CGU… ») |

---

## Étape A — Préparer le build signé 💻

1. **Keystore d'upload** (une seule fois, garde-le + les mots de passe hors du PC) :
   ```
   keytool -genkey -v -keystore android\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. **`android/key.properties`** (gitignoré) :
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. `.gitignore` protège déjà `*.jks`, `key.properties`, `env/*.json` → **ne jamais committer** ces fichiers.
4. **`env/prod.json`** (gitignoré, **sans** `DEV_SKIP_AUTH`) : `SUPABASE_URL`, `SUPABASE_ANON_KEY`,
   `GOOGLE_WEB_CLIENT_ID`, `REVENUECAT_API_KEY`.
5. **Construire l'AAB signé** :
   ```
   flutter build appbundle --release --dart-define-from-file=env/prod.json
   ```
   → `build/app/outputs/bundle/release/app-release.aab`
   - ⚠️ Un `.aab` **ne s'installe pas** directement. Pour tester un APK sur ton tél :
     `flutter build apk --release --dart-define-from-file=env/dev.json` puis `flutter install`.
   - Vérifier la signature : `cd android && ./gradlew :app:signingReport` (variant *release* = alias `upload`).

---

## Étape B — Google Cloud (connexion Google) 🌐

1. **3 clients OAuth Android** (Identifiants → Créer un ID client OAuth → Android), **même package**
   `com.scoolfree.scoolfree`, **un par SHA-1** (un client ne contient qu'UNE SHA-1) :
   - debug `19:80:3A…`, upload `CE:7C:3B…`, **Play App Signing `16:4D:59…`**.
2. **1 client OAuth « Application Web »** → son Client ID = `GOOGLE_WEB_CLIENT_ID` (déjà dans l'env).
3. Activer l'**API « Google Play Android Developer API »** (API et services → Bibliothèque) dans le projet.
4. **Supabase** → Authentication → Providers → **Google** activé + le **Web Client ID** dans les « Authorized Client IDs ».

> 🔑 Règle d'or : la connexion Google ne marche que si la **SHA-1 de la clé qui signe l'app** est
> déclarée. L'app du **Store** est signée par **Play App Signing** (`16:4D:59…`) → il FAUT ce client.

---

## Étape C — Supabase 🌐💻

- **Edge Function `delete-account`** déployée : `supabase functions deploy delete-account`
  (secrets fournis auto par Supabase). Statut ACTIVE.
- Contenu (seed) chargé + RLS + RPC (migrations 0001→0009).

---

## Étape D — Légal 🌐

1. Rédiger **Politique de confidentialité** + **CGU** (brouillons dans `docs/legal/`).
2. **Héberger** sur une URL publique (ici : dépôt GitHub public `Kelenix/ScoolFree_privacy`).
3. Fournir l'**URL de la politique** à Play Console (fiche + Data Safety + suppression de compte).

---

## Étape E — Créer l'app sur Play Console 🌐

`Créer une application` :
- Nom : **ScoolFree** · Nom du paquet : **`com.scoolfree.scoolfree`** (exact, irréversible) ·
  Langue par défaut : **Français (France)** · Type : **Application** · **Gratuit**.
- Cocher les 2 déclarations (conformité + lois export).

---

## Étape F — Contenu de l'app (questionnaires) 🌐

| Section | Réponse retenue |
|---|---|
| **Norme sulla privacy** | URL de la politique de confidentialité |
| **Dettagli di accesso** (App access) | **Sì** (connexion requise) → fournir un **compte de test** (email/mdp) |
| **Annunci** (Ads) | **Sì** (l'app contient des pubs AdMob) |
| **Sicurezza dei dati** (Data safety) | Email, Nom, ID utilisateur → *raccolti, non condivisi, obbligatori, Gestione account* ; **ID appareil** (AdMob) → *raccolti + condivisi, Pubblicità* ; chiffré en transit ; suppression dans l'app + URL |
| **Classificazione contenuti** | Catégorie « Tutti gli altri tipi di app » ; questionnaire = **No** partout sauf « produit éducatif » = **Sì** et « acquisto beni digitali » = **Sì** → classification Tout public |
| **Pubblico di destinazione** | **13 ans et +** (ne pas cocher « enfants ») |
| **App governative / Salute** | **No** |
| **Funzionalità finanziarie** | « Mon app ne fournit aucune fonctionnalité financière » |

> Suppression de compte (Data safety) : cocher **« suppression dans l'app »** + coller l'URL de la
> politique de confidentialité (section « Suppression du compte »). La 3ᵉ question « supprimer des
> données sans supprimer le compte » → **No** (pas d'auto-suppression 90 j).

---

## Étape G — Test interne (upload de l'AAB) 🌐

1. Menu **Test → Test interne → Créer une release**.
2. Accepter **Play App Signing** (recommandé).
3. Uploader `app-release.aab` + notes de version `<fr-FR>…</fr-FR>`.
4. Vérifier → Déployer.
5. **Testeurs** : ajouter son email → lien d'installation → l'app s'installe depuis le Store (accessible à toi).
6. Récupérer la **SHA-1 Play App Signing** : Play Console → **Protetto con Play** → carte
   « Protezione del Play Store » → **« Gestisci la firma dell'app di Google Play »** → SHA-1 du
   *certificat de la clé de signature de l'app* → à déclarer en Étape B.

---

## Étape H — Monétisation RevenueCat 🌐💻

### H.1 — Abonnement dans Play Console
- `Monetizza con Play → Prodotti → Abbonamenti → Crea` : ID **`scoolfree_premium`**, nom « ScoolFree Premium ».
- Ajouter les **avantages** (vies illimitées, sans pub, explications, contenu avancé…).
- **2 forfaits de base** (`Aggiungi un piano base`), tous **« Rinnovo automatico »** :
  - `monthly` — 1 mois — **Set prices** (prix de réf. auto-converti, ex. 5,99 €) → **Attiva**
  - `annual` — 1 an — prix de réf. (ex. 49,99 €) → **Attiva**
- ⚠️ Prérequis : **profil de paiement marchand** créé (Impostazioni) + **une version uploadée** (test interne)
  pour débloquer la section Abbonamenti.

### H.2 — Connecter RevenueCat à Google Play
1. Google Cloud → **Compte de service** `revenuecat@scoolfree.iam.gserviceaccount.com` → **clé JSON** téléchargée.
2. API **Google Play Android Developer** activée (Étape B.3).
3. **Play Console → Utilisateurs et autorisations** → inviter l'email du compte de service, cocher **3 droits** :
   *Voir infos app (report collettivi)* + *Voir données financières* + *Gérer commandes et abonnements* → **Applica**.
4. **RevenueCat → Apps → Google Play** → package `com.scoolfree.scoolfree` → **uploader le JSON**.
   - Le check « validate purchases » peut mettre **quelques min→h** à se propager (normal).

### H.3 — Catalogue RevenueCat
- **Entitlement** : `premium` (Display « Premium ») → **attacher les 2 produits Play Store**
  `scoolfree_premium:monthly` + `scoolfree_premium:annual` (⚠️ **pas** les produits « Test Store »).
- **Offering** : `default`, **Make current**, **2 packages** : `$rc_monthly` → monthly, `$rc_annual` → annual
  (supprimer le package « Lifetime » superflu ; Test Store = « No product »).

### H.4 — Clé publique dans le code 💻
- RevenueCat → **API Keys** → clé publique Android **`goog_...`** → dans `env/prod.json` **et** `env/dev.json`
  sous `REVENUECAT_API_KEY`.
- **Bump version** (`1.0.0+1` → `1.0.0+2`) + **rebuild AAB** + ré-uploader en test interne.

### H.5 — Tester l'achat
- Play Console → **Configuration → Test des licences** → ajouter son email → achats **sandbox** (non débités).
- Sur l'app à jour : le **paywall affiche les 2 forfaits avec les vrais prix** ✅ (validé 2026-07-04).

---

## Étape I — Test fermé + Production 🌐 ⏳

> Contrainte des **comptes développeurs récents** : avant la production, faire un **test fermé** avec
> **≥ 12 testeurs** pendant **≥ 14 jours**.

1. **Test → Test fermé** → créer le canal → créer une release (même AAB) → sélectionner pays + testeurs.
2. Recruter **12+ testeurs** (comptes Google réels, via liste d'emails / Google Groupe) qui **acceptent
   l'invitation et installent l'app**.
3. Laisser tourner **14 jours**.
4. **« Richiedi per la produzione »** se débloque → soumettre → examen Google → **production**. 🚀

---

## Pièges rencontrés (et solutions)

- **Bouton Google absent** → build sans `--dart-define-from-file` (clé vide) → toujours builder avec l'env.
- **`.aab` non installable** → pour tester sur tél, builder un **APK**, pas l'appbundle.
- **Google Sign-In « rien ne se passe »** → SHA-1 de signature non déclarée dans Google Cloud
  (débug ≠ upload ≠ Play App Signing) → déclarer la bonne SHA-1 selon la provenance de l'install.
- **« Inizia » monétisation renvoie au dashboard** → prérequis manquant (profil de paiement / version uploadée).
- **Abbonamenti verrouillé** → il faut au moins **une version en test interne** d'abord.
- **RevenueCat « credentials need attention »** → droits du compte de service manquants OU propagation.
- **Produits « Test Store » attachés** → attacher les **vrais produits Play Store**.
- **Nouvelle version refusée** (même versionCode) → **bump** `+N` avant chaque ré-upload.

---

## Checklist « mise à jour » (à chaque nouvelle version)

1. 💻 Modifier le code.
2. 💻 **Bump** `version:` dans `pubspec.yaml` (`1.0.0+2` → `1.0.0+3`…).
3. 💻 `flutter build appbundle --release --dart-define-from-file=env/prod.json`.
4. 🌐 Uploader l'AAB sur la piste voulue (test interne / fermé / production).
5. 🌐 Notes de version → déployer.
> Les **SHA-1 ne changent jamais** (liées aux clés) : rien à refaire côté Google/OAuth.

---

## Reste à faire

- ⏳ **Test fermé 12 testeurs / 14 jours** → accès production.
- ⏳ **Régénérer la clé secrète RevenueCat `sk_`** (exposée) — ne sert jamais dans l'app.
- ⏳ Captures d'écran + finaliser la fiche store (voir `docs/store-listing-fr.md`).
- ⏳ Enlever les crochets `[...]` restants dans les docs légaux.
- 🔮 Plus tard : iOS (compte Apple 99 $/an, SKAdNetwork), notifications push FCM, microtransactions.
