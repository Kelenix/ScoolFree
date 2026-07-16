# Journal de décisions (DECISION_LOG)

> ADR léger. Chaque décision structurante prise par Claude **en autonomie** y est consignée :
> contexte → décision → alternatives écartées → conséquences. Le plus récent en haut.

---

## ADR-012 — Améliorations visuelles « juice » sans nouvelle dépendance

- **Date** : 2026-07-16
- **Statut** : Accepté
- **Décideur** : Claude (rôle : mobile-ui-designer). Déclencheur : demande utilisateur
  d'améliorations visuelles, mode AUTONOME.
- **Contexte** : l'app avait une base visuelle solide (thème custom, mascotte, chemin zigzag)
  mais des spinners génériques, peu de célébration à la réussite et un parcours sans lien
  visuel entre les nœuds.
- **Décision** : 4 packs livrés **sans aucune dépendance ajoutée** (tout en Flutter natif :
  CustomPainter, AnimationController, ShaderMask) :
  1. **Juice gamification** — compteurs animés (`CountUp`/`CountUpText`), confettis maison
     (`ConfettiBurst`, CustomPainter balistique), haptique différenciée (léger/correct,
     fort/erreur, célébration fin de quiz), flamme de série pulsante (grisée si aucune
     activité du jour), badges du résultat en cascade (`_PopIn`).
  2. **Parcours carte de jeu** — tronçons de chemin entre nœuds (`_PathConnector`, plein si
     conquis / pointillé sinon), bulle « COMMENCER » flottante sur le nœud courant
     (réutilise la chaîne l10n `parcoursStart`), auto-scroll vers le module courant
     (`Scrollable.ensureVisible`, alignement 0.35), bannières de niveau en dégradé.
  3. **Chargements & transitions** — shimmer maison (`Shimmer`/`SkeletonBox`/`SkeletonCards`/
     `SkeletonPath`) remplaçant les `CircularProgressIndicator` de 7 écrans (parcours,
     catalogue, leçon, quiz, glossaire, défi, profil public) ; transition commune
     slide+fade (`_slideFadePage`) sur les 12 routes plein écran ; cartes de l'accueil en
     cascade (60 ms/carte).
  4. **Finitions** — couleur d'accent **par métier** (`ProfessionMeta.color` +
     `professionColor`) appliquée à l'en-tête d'accueil (`GradientHeader.color`) et aux
     cartes du catalogue ; mascotte contextuelle (encouragement après 2 erreurs consécutives
     dans le panneau de feedback, endormie sur l'état vide du parcours). Le splash était déjà
     animé (aucun changement).
- **Alternatives écartées** : packages `confetti`/`shimmer`/`countup` (3 dépendances de plus
  pour ~100 lignes de code maison chacune) ; ligne de chemin globale en un seul CustomPainter
  au-dessus de la liste (fragile : hauteurs de nœuds variables selon les titres) — les
  tronçons entre nœuds sont déterministes et robustes.
- **Conséquences** : `flutter analyze` 0 issue ; 104 tests verts ; aucun changement d'API
  publique hors ajouts optionnels (`StatPill.countUp/pulse/dimmed`, `FeedbackPanel.encourage`,
  `GradientHeader.color`, `ProfessionMeta.color` requis mais catalogue interne).

## ADR-011 — Isolation par compte du cache local + backup Android désactivé

- **Date** : 2026-07-08
- **Statut** : Accepté
- **Décideur** : Claude (rôle : mobile-architect). Déclencheur : bug remonté par les tests —
  après réinstallation + création d'un **nouveau** compte, les données de l'**ancien** compte
  réapparaissaient, et le code de parrainage était **identique** entre plusieurs comptes.
- **Contexte** : le stockage local (`SharedPreferences`) était traité comme source de vérité,
  était **partagé entre comptes** sur l'appareil, **restauré par l'auto-backup Android** à la
  réinstallation (`allowBackup` par défaut = true), et le code de parrainage était **généré
  localement** (donc dupliqué / restauré).
- **Décision** :
  1. **Base = source de vérité** ; le local n'est qu'un **cache lié à un compte**. Une clé
     `local.ownerUserId` marque le propriétaire du cache ; à la connexion, si le compte diffère,
     le cache local est **purgé** (`SessionSyncService`) puis rechargé depuis le serveur → aucune
     fuite d'un compte vers un autre.
  2. **Backup Android désactivé** : `allowBackup="false"` + `dataExtractionRules` (API 31+) +
     `backup_rules` (< 31) excluant `sharedpref`/`file`/`database` → une réinstallation repart
     propre, la restauration se fait par la **reconnexion** au compte.
  3. **Code de parrainage déterministe par compte** : `accountReferralCode(userId)` dérivé de
     l'UUID du compte (unique, stable), plus aucune génération/stockage local comme vérité.
- **Alternatives écartées** : purge du local au logout uniquement (fragile hors-ligne / si le
  process est tué) ; garder l'auto-backup en excluant seulement certaines clés (fragile, oublis).
- **Conséquences** : à la réinstallation sans reconnexion, les données locales-seules sont perdues
  (attendu : elles vivent en base). Impose que le build corrigé soit **redéployé** (le build en
  test fermé au 2026-07-08 ne contient pas ces correctifs → base montre encore onboarding=false).
- **Impact** : fonctionnel majeur (intégrité des comptes) / confiance utilisateur.

---

## ADR-010 — Profils publics : lecture inter-utilisateurs via RPC SECURITY DEFINER

- **Date** : 2026-07-08
- **Statut** : Accepté
- **Décideur** : Claude (rôle : mobile-architect / security-engineer).
- **Contexte** : Inc-24 (INTAKE 5.2) exige un profil public **opt-in strict** avec **contrôle
  granulaire** (parcours/badges/rang/stats). La RLS de `users` est own-row : un utilisateur ne peut
  pas lire la ligne d'un autre. Exposer ces données ne doit pas ouvrir la table.
- **Décision** : Garder la RLS `users` **inchangée** et exposer le profil public **uniquement** via
  une RPC `get_public_profile(p_code)` `security definer` (migration 0011), qui : (a) renvoie NULL si
  le profil n'est pas `is_public` ou si le code est inconnu ; (b) applique le **gating par section
  côté serveur** (une donnée n'est renvoyée que si sa section — ou les badges qui en dérivent — est
  visible). Code partageable stable `public_code` (dérivé de `md5(id)`, unique). Accès **par
  partage + code** (pas de recherche/deep-link : périmètre Inc-25). Réutilise `rankForXp` et
  `evaluateBadges` côté client via un `ProgressState` synthétique (pas de duplication de logique).
- **Alternatives écartées** : (a) policy RLS SELECT « public » sur `users` → exposerait toute la
  ligne et complexifierait le gating par colonne ; (b) table miroir `public_profiles` dénormalisée →
  synchronisation en plus, pas nécessaire au volume actuel ; (c) recherche par nom → c'est Inc-25.
- **Conséquences** : migration 0011 à appliquer en prod (comme 0010, écriture bloquée en mode auto →
  application manuelle utilisateur). Le contrôle de visibilité est réellement appliqué en base (pas
  seulement à l'affichage). Réglages hydratés à la connexion (serveur = autorité, ADR-009).
- **Impact** : légal (RGPD — exposition de données, opt-in strict + granularité) / fonctionnel majeur.

---

## ADR-009 — Persistance serveur : couche de synchro local ↔ Supabase à la connexion

- **Date** : 2026-07-07
- **Statut** : Accepté
- **Décideur** : Claude (rôle : mobile-architect / backend-engineer).
- **Contexte** : Les tests fermés ont révélé que **rien** ne remontait en base (onboarding,
  objectif, niveau, métier recommandé, premium, progression) et que la progression était perdue à
  la reconnexion. Causes : l'onboarding précède la création du compte (donc `saveOnboarding`
  s'exécutait sans session), et progression/premium n'étaient stockés que localement (aucune table
  serveur de progression).
- **Décision** : Le **stockage local reste le cache/offline** ; une **couche de synchro** pousse
  chaque mutation vers Supabase et **hydrate le local à chaque connexion** (`SessionSyncService`
  branché sur le listener d'auth). Nouvelle table `public.user_progress` (miroir de
  `ProgressState`, RLS own-row, créée par le trigger `handle_new_user`). Règles de réconciliation :
  progression = **« le plus haut XP gagne »** (fusion non destructive) ; premium = `local || serveur` ;
  onboarding = local prioritaire s'il est terminé, sinon restauré depuis le serveur.
- **Alternatives écartées** : (a) tout réécrire en « serveur source de vérité stricte » avec
  chargement bloquant à l'ouverture → onboarding avant compte impossible, UX hors-ligne cassée ;
  (b) déplacer l'onboarding après la création du compte → refonte du parcours + du routeur, plus
  risqué ; (c) sync uniquement à la déconnexion → perte de données si l'app est tuée.
- **Conséquences** : la migration `0010` doit être appliquée en prod pour activer la persistance de
  la progression (les correctifs onboarding/premium sur `users` fonctionnent sans elle). Écritures
  best-effort (échecs réseau avalés) : le local reste jouable hors-ligne, la base se resynchronise à
  la connexion suivante. Auto-réparation des comptes existants au 1er lancement de l'app corrigée.
- **Impact** : fonctionnel majeur / données (persistance) — pas d'impact financier direct (le
  premium réel reste piloté par RevenueCat, ADR non modifié).

---

## ADR-008 — Hors-ligne : assouplissement contrôlé de l'anti-triche via packs

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : security-engineer / mobile-architect).
- **Contexte** : La correction serveur (ADR-003) exige le réseau à chaque réponse — incompatible
  avec le mode hors-ligne (Phase 6), crucial pour le marché cible. L'ADR-003 prévoyait déjà cet
  assouplissement « de façon contrôlée ».
- **Décision** : Une RPC dédiée `get_offline_pack` (migration 0009) livre le contenu complet
  d'un métier **avec solutions** pour le téléchargement de packs (**Premium**, INTAKE 6.2). La
  correction devient **locale uniquement pour les questions couvertes par un pack**
  (`PackQuestion.check`, même contrat que `check_answer`) ; sinon la RPC serveur reste la règle.
  Décorateurs `OfflineAware(Quiz|Content)Repository` : pack d'abord, réseau sinon.
- **Alternatives écartées** : pas de hors-ligne (inacceptable pour la cible) ; solutions chiffrées
  avec clé embarquée (fausse sécurité : binaire décompilable) ; validation différée en file
  (pas de feedback immédiat → pédagogie cassée).
- **Conséquences** : Un abonné Premium pourrait techniquement extraire les solutions de SON pack
  téléchargé — risque accepté (auto-triche d'un payant, sans impact sur autrui ; les classements
  serveur réels pourront pondérer côté serveur plus tard).
- **Impact** : sécurité (accepté, borné) / fonctionnel majeur.

---

## ADR-007 — Ligues : concurrents simulés en attendant le backend multi-utilisateurs

- **Date** : 2026-07-02
- **Statut** : Accepté (provisoire)
- **Décideur** : Claude (rôle : mobile-architect), sur demande de progression de l'utilisateur.
- **Contexte** : L'INTAKE 2.4 prévoit des ligues hebdomadaires (groupes de 30, montées/descentes).
  Or la progression/XP est **locale et mono-utilisateur** en dev (auth différée), donc aucun
  vrai classement serveur n'est possible pour l'instant.
- **Décision** : Livrer une ligue **fonctionnelle avec des concurrents simulés déterministes**
  (graine = semaine + palier) : classement, zones promo/relégation, XP hebdo réelle du joueur,
  montées/descentes au changement de semaine. UX complète et testable immédiatement.
- **Alternatives écartées** : ne rien livrer (bloque 2.4) ; backend complet maintenant (inutile
  sans utilisateurs réels ni XP synchronisée serveur).
- **Conséquences** : À remplacer par un vrai classement serveur (table `user_weekly_xp`,
  cohortes de 30, fonction planifiée de reset hebdo) une fois l'auth multi-utilisateurs en place.
  La logique de classement/promotion (pure) sera réutilisable.
- **Impact** : fonctionnel (réversible).

---

## ADR-006 — Lecture du contenu par le rôle `anon`

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : security-engineer / database-architect).
- **Contexte** : Le MVP navigue dans le catalogue (parcours → niveaux → modules) alors que
  l'auth est mise de côté (souvent pas de session en dev). Le contenu doit être lisible.
- **Décision** : Migration `0005` — étendre au rôle `anon` la **même lecture** que
  `authenticated` sur les tables de contenu, en **conservant intégralement** les protections
  anti-triche (colonnes `is_correct`/`correct_order`/explications non accordées à anon ; tables
  `question_pairs*` toujours non lisibles). Le catalogue est de toute façon destiné à être
  consultable, y compris avant connexion (ASO/marketing).
- **Alternatives écartées** : exiger une session anonyme (dépend d'un toggle Supabase, friction) ;
  laisser le contenu illisible sans login (bloque le MVP en dev).
- **Conséquences** : L'app lit le contenu avec la seule clé `anon`, sans session. La correction
  des quiz reste vérifiée côté serveur (RPC `check_answer`, Inc-4). Aucun secret exposé.
- **Impact** : sécurité (maîtrisé) / fonctionnel.

---

## ADR-005 — Auth différée : session anonyme en développement

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : security-engineer / mobile-architect), à la demande de l'utilisateur.
- **Contexte** : L'utilisateur souhaite développer/tester l'app avec le vrai contenu sans passer
  par l'écran de connexion ; l'auth email/Google sera « branchée pour la production ».
- **Décision** : En dev (flag `DEV_SKIP_AUTH=true`), le **garde de navigation est court-circuité**
  (on entre dans l'app sans écran de connexion, sans aucune config Supabase). En complément
  best-effort, l'app tente une **session anonyme** pour lire le vrai contenu (RLS `to authenticated`) ;
  si le provider anonyme est désactivé, on entre quand même. Le trigger `handle_new_user` est
  rendu robuste aux comptes sans email. Rien n'affaiblit la sécurité prod.
- **Alternatives écartées** : relâcher la RLS pour autoriser `anon` (affaiblit la sécurité,
  divergence dev/prod) ; compte de test en dur (gestion de secrets, fragile) ; bypass du garde
  sans session (contenu illisible car RLS `to authenticated`).
- **Conséquences** : Nécessite d'activer « Anonymous sign-ins » côté Supabase (tâche manuelle).
  Pour la prod : flag à `false` + anonyme désactivé → l'auth email/Google (déjà codée) reprend.
- **Impact** : sécurité (maîtrisé) / fonctionnel (réversible).

---

## ADR-004 — Approvisionnement du contenu pédagogique : import depuis JSON fournis

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : database-architect / backend-engineer)
- **Contexte** : L'utilisateur fournit des dossiers `developpeur-web-front-end/` (54 fichiers) et
  `developpeur-back-end/` (16 fichiers) au format JSON structuré (leçon + cartes + questions
  7 formats + glossaire), langue maîtresse française.
- **Décision** : Ne pas ressaisir le contenu. Un **générateur Dart** (`tool/generate_seed.dart`)
  lit les JSON et émet un **seed SQL idempotent** (`supabase/seed/seed_content_generated.sql`)
  qui peuple toutes les tables (`professions/levels/modules/lessons/cards/questions/choices/
  pairs/glossary` + traductions). UUID **déterministes** (v5) → rejouable sans doublon. Le
  français est stocké avec `lang='fr'`.
- **Alternatives écartées** : saisie manuelle (coûteux, erreurs) ; stockage brut du JSON en base
  (perd le relationnel/RLS/requêtage) ; importeur réseau live (exigerait la clé `service_role`
  côté outil — le SQL généré s'applique sans secret).
- **Conséquences** : Génération vérifiable hors-ligne (exécutée sur les 70 fichiers réels →
  1040 questions, 456 termes) ; le format JSON devient le contrat d'entrée du pipeline
  multilingue (section « Stratégie de contenu »). Seed non testé en base tant que les migrations
  ne sont pas appliquées sur le projet Supabase (pas de Postgres local).
- **Impact** : technique / métier (réversible).

---

## ADR-003 — Correction des quiz vérifiée côté serveur (anti-triche)

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : security-engineer / backend-engineer)
- **Contexte** : L'INTAKE exige que la bonne réponse ne soit jamais envoyée au client avant
  validation (anti-triche minimal).
- **Décision** : Les réponses correctes (`is_correct`, `correct_order`, appariements) ne sont
  **pas exposées** via l'API publique lisible par le client. La validation d'une réponse passe
  par une **Edge Function / RPC Supabase** `check_answer` qui renvoie juste correct/incorrect +
  l'explication. Les policies RLS masquent les colonnes de solution.
- **Alternatives écartées** : correction 100% côté Flutter (triche triviale) ; envoi de toutes
  les réponses au client (idem).
- **Conséquences** : Un aller-retour réseau par réponse (mitigé par le mode hors-ligne des
  quiz déjà chargés en Phase 6, qui assouplira ce point de façon contrôlée).
- **Impact** : sécurité (fort) / fonctionnel.

---

## ADR-002 — Navigation : go_router

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : mobile-architect)
- **Contexte** : Navigation déclarative, deep links (partage social Phase 5, parrainage Phase 3),
  redirections liées à l'état d'authentification.
- **Décision** : Utiliser **go_router** (stack par défaut du skill).
- **Alternatives écartées** : Navigator 1.0 impératif (verbeux, deep links pénibles) ; auto_route
  (génération lourde, non nécessaire au MVP).
- **Conséquences** : Redirections auth centralisées, routes typées, bonne compatibilité Riverpod.
- **Impact** : technique (réversible avec effort).

---

## ADR-001 — Gestion d'état : Riverpod

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Décideur** : Claude (rôle : mobile-architect / state-management-engineer)
- **Contexte** : Besoin d'une gestion d'état Flutter testable, sûre et scalable pour le projet.
- **Décision** : Utiliser **Riverpod** par défaut (imposé par le skill/CLAUDE.md).
- **Alternatives écartées** : Bloc (plus verbeux pour un MVP), Provider seul (moins sûr à la
  compilation), setState (ne passe pas à l'échelle), GetX (couplage et magie implicite).
- **Conséquences** : État découplé de `BuildContext`, providers testables, bon support du code
  généré. Courbe d'apprentissage modérée acceptée.
- **Impact** : technique (réversible avec effort).

---

## ADR-000 — Modèle d'enregistrement

- **Date** : 2026-07-02
- **Statut** : Accepté
- **Contexte** : Établit le format des décisions. À copier pour chaque nouvelle entrée.
- **Décision** : Utiliser ce gabarit pour toute décision ayant un impact sur l'architecture,
  les dépendances, la sécurité, le coût ou le comportement produit.
- **Conséquences** : Traçabilité complète ; l'utilisateur peut revenir sur tout choix.

---

<!-- Copier ce bloc pour chaque nouvelle décision :

## ADR-NNN — <titre court>

- **Date** :
- **Statut** : Proposé / Accepté / Remplacé par ADR-XXX
- **Décideur** : Claude (rôle : <ex. mobile-architect>)
- **Contexte** :
- **Décision** :
- **Alternatives écartées** :
- **Conséquences** :
- **Impact** : technique / financier / métier / sécurité (et niveau)

-->
