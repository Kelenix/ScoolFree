# PROMPT — Application mobile d'apprentissage des métiers de l'informatique (style Duolingo)

## CONTEXTE GÉNÉRAL (à inclure dans CHAQUE phase)

Tu es un développeur full-stack mobile senior, spécialisé Flutter + Supabase. Tu vas m'aider à construire une application mobile éducative qui enseigne les métiers de l'informatique (et non des langages isolés) à travers des parcours par profession.

**Positionnement produit :** un "Duolingo des métiers IT", pensé pour le marché francophone africain en priorité, avec extension vers l'Europe. Gamification, répétition espacée, micro-leçons, quiz variés.

**Stack technique imposée :**
- **Frontend** : Flutter (une seule base de code iOS/Android)
- **Backend** : Supabase (PostgreSQL, Auth, Storage, Edge Functions)
- **Abonnements** : RevenueCat (gestion des achats in-app et abonnements multi-stores)
- **Publicités** : Google AdMob (uniquement en version gratuite, jamais pendant un quiz)
- **i18n** : système ARB/JSON natif Flutter pour l'UI statique + table `translations` dédiée dans Supabase pour le contenu pédagogique dynamique

**Direction artistique (à respecter strictement) :**
- Inspiration principale : **Duolingo** — palette vive et ludique, mascotte/personnage attachant, animations de feedback (succès/échec), cartes à swiper, barres de progression animées, micro-interactions partout.
- Avant de coder une interface, consulte des moodboards et patterns modernes sur :
  - https://uigoodies.com/free-design-resources (composants et ressources UI gratuites)
  - https://pageflows.com/post/ios/onboarding/grab/ (flows d'onboarding mobiles 
  primés, pour structurer le mini-quiz d'orientation et l'inscription)
  - https://icons8.com/app/macos?ref=uigoodies.com (Icon animé et moderne)
  - https://iconer.app/?ref=uigoodies.com (Icone pour application mobile)
- Typographie arrondie/friendly, gros boutons tactiles, feedback haptique suggéré sur les actions clés, dark mode dès le MVP si possible.
- Respecte les guidelines Material 3 (Android) et Human Interface Guidelines (iOS) adaptées par Flutter, mais avec une identité visuelle propre (pas un clone visuel de Duolingo, juste le même niveau d'énergie et de polish).

**Exigences de sécurité transversales (à appliquer à CHAQUE phase, pas seulement en fin de projet) :**
- Authentification via Supabase Auth avec hachage sécurisé natif, jamais de mot de passe en clair, ni stocké côté client.
- Row Level Security (RLS) activée sur **toutes** les tables Supabase dès leur création — un utilisateur ne doit jamais pouvoir lire/modifier les données d'un autre utilisateur.
- Validation des entrées côté client ET côté serveur (jamais de confiance aveugle au client).
- Stockage des tokens de session de façon sécurisée (flutter_secure_storage ou équivalent), jamais en SharedPreferences en clair.
- Variables sensibles (clés API, secrets RevenueCat, clés AdMob) jamais en dur dans le code, toujours via configuration d'environnement / Supabase Edge Functions côté serveur.
- Conformité RGPD (utilisateurs européens) et lois locales africaines sur la protection des données : consentement explicite, droit à l'oubli, export des données, bouton de suppression de compte fonctionnel dès le MVP.
- Limitation du taux de requêtes (rate limiting) sur les endpoints sensibles (login, reset password) pour éviter le brute force.
- Anti-triche minimal sur les quiz : ne jamais envoyer la bonne réponse au client avant validation (la correction doit être vérifiée côté Supabase, pas uniquement côté Flutter).

**Règle de méthode pour toi (l'IA) :** à chaque phase, livre du code complet, fonctionnel et commenté, propose la structure de fichiers Flutter, le schéma SQL Supabase correspondant (avec policies RLS), et signale explicitement les dépendances pub.dev nécessaires. Ne passe jamais à la phase suivante sans validation explicite de ma part.

---

## PHASE 0 — Setup du projet (avant tout développement)

Avant d'écrire la moindre ligne de fonctionnalité :
1. Initialise un projet Flutter propre (architecture recommandée : feature-first, avec séparation `data / domain / presentation`).
2. Configure la connexion Supabase (client Flutter `supabase_flutter`).
3. Crée le schéma de base de données initial avec les tables suivantes, RLS activée dès le départ :
   - `users` (profil étendu lié à `auth.users`)
   - `professions` (métiers : web front-end, data analyst, cybersécurité, etc.)
   - `levels` (débutant/intermédiaire/avancé, liés à une profession)
   - `modules` (liés à un niveau)
   - `lessons` + `lesson_translations`
   - `questions` + `translations` (structure "table de traductions séparée", voir section dédiée plus bas — **ne pas faire une colonne par langue**)
   - `glossary` + `glossary_translations`
4. Mets en place le système i18n Flutter (fichiers `fr.arb` en langue par défaut, `en.arb` préparé mais vide pour l'instant).
5. Définis la palette de couleurs, la typographie et les composants de base (boutons, cartes, barres de progression) dans un design system Flutter réutilisable (`ThemeData` custom), en t'inspirant des ressources UI mentionnées plus haut.

**Livrable attendu :** structure de projet + schéma SQL + thème de base, sans aucune fonctionnalité métier encore.

---

## PHASE 1 — MVP strict (un seul métier : Développeur Web Front-End)

Objectif : une expérience complète de bout en bout, avec un seul parcours métier, pour valider le concept.

### 1.1 Authentification
- Inscription / connexion par email + mot de passe via Supabase Auth.
- Connexion via Google (obligatoire, marché Android africain).
- Mot de passe oublié avec réinitialisation par email.
- Persistance de session (l'utilisateur ne se reconnecte pas à chaque ouverture).

### 1.2 Onboarding et personnalisation
- Mini-quiz d'orientation de 5 à 7 questions (centres d'intérêt) au premier lancement, qui débouche sur une recommandation de parcours métier.
- Choix de l'objectif quotidien (5 / 10 / 15 minutes).
- Choix du niveau de départ (vrai débutant / faux débutant).
- Ces choix doivent rester modifiables à tout moment dans les paramètres.
- Inspire-toi du flow Grab (lien pageflows ci-dessus) pour la fluidité de cet onboarding.

### 1.3 Structure du contenu — Développeur Web Front-End
- Niveau Débutant : HTML5 + CSS3 — minimum 5 modules, 50 questions.
- Niveau Intermédiaire : JavaScript moderne + bases Git/GitHub — minimum 3 modules, 30 questions.
- Niveau Avancé : frameworks (React/Vue/Angular) + perf web — minimum 2 modules, 20 questions.
- Chaque module commence par une micro-leçon (2-3 min, cartes à swiper, peu de texte, illustrations/analogies/schémas), suivie d'un quiz de 10 questions.

### 1.4 Formats de questions (implémente les 7 formats)
QCM classique · Vrai/Faux avec justification · Bug Hunting (taper sur la ligne fautive) · Drag and Drop (réordonner du code) · Fill the Blank · Match the Pairs · Spot the Output.

### 1.5 Système de vies (cœurs)
- 5 cœurs/jour en gratuit, -1 par mauvaise réponse, recharge auto toutes les 2h ou récupération via pub récompensée.
- Vies infinies en Premium (prépare le flag `is_premium`, même si la monétisation arrive en Phase 3).

### 1.6 Correction et explications
- Gratuit : bonne/mauvaise réponse + correction affichée.
- Premium : explication pédagogique détaillée (à conditionner par le flag premium dès maintenant).

### 1.7 Profil utilisateur
Nom, photo, date d'inscription, progression globale (%), nombre de quiz complétés, score moyen, temps total, niveau actuel avec barre visuelle, historique des quiz.

### 1.8 Écran d'accueil
Streak en cours, objectif du jour + progression, bouton "Continuer", section "Révisions du jour", résumé stats hebdo.

### 1.9 Répétition espacée (Spaced Repetition)
Algorithme basé sur la courbe d'Ebbinghaus : intervalles 1 jour → 3 jours → 7 jours → 30 jours. Échec = retour au début du cycle. Réussite à chaque intervalle = sortie définitive de la file. Nudge visuel (non bloquant) pour inciter à réviser avant les nouveaux quiz.

### 1.10 Glossaire interactif
Termes techniques cliquables dans les leçons/questions (ex : API, framework, DNS), définition courte + exemple. Section indépendante consultable depuis le menu, se remplit progressivement.

### 1.11 Paramètres
Profil (nom, photo, email, mot de passe), objectif quotidien, parcours recommandé, notifications (on/off + heure), langue de l'interface (fr par défaut, en/it/es préparés), politique de confidentialité, CGU, **suppression de compte fonctionnelle** (obligation RGPD).

**Livrable attendu :** app installable, un parcours complet jouable de bout en bout, authentification sécurisée, 100 questions minimum en base.

---

## PHASE 2 — Gamification et rétention

À ne démarrer qu'après validation complète de la Phase 1.

### 2.1 Streak (série)
Compteur visuel (flamme), +1/jour si quiz ou révision complétée, remise à zéro si jour manqué. Premium : "Streak Freeze" (1/semaine).

### 2.2 XP
XP par quiz (selon précision + rapidité), XP réduit pour les révisions, bonus combo, système de rangs basé sur le total XP.

### 2.3 Badges
Implémente au minimum : "Padawan du CSS", "Génie du SQL", "Machine de guerre" (streak 30j), "Perfectionniste" (100% à un quiz), "Explorateur" (2e parcours commencé), "Cerveau d'acier" (50 révisions d'affilée). Visuel + description + affichage sur profil.

### 2.4 Classement hebdomadaire (Leaderboard)
Ligues Bronze/Argent/Or/Diamant/Maître, groupes de 30, top 3 monte / 3 derniers descend chaque semaine, classement basé sur XP hebdo, vue classement amis en plus du global.

### 2.5 Défis hebdomadaires
Quiz thématique long (20 questions), mini-scénario professionnel, ou défi de vitesse (10 questions < 2 min). XP bonus + badges exclusifs possibles.

### 2.6 Notifications intelligentes
Rappel quotidien à l'heure choisie, alerte streak en danger, rappel de révisions en attente, notification nouveau contenu, notification de classement. Personnalisables/désactivables individuellement.

**Livrable attendu :** boucle de rétention complète et mesurable (streak + XP + classement + notifications fonctionnels).

---

## PHASE 3 — Monétisation et abonnement

### 3.1 Modèle Freemium — implémentation complète
Mets en place précisément la séparation gratuit/Premium déjà préparée en Phase 1 (niveaux Intermédiaire/Avancé verrouillés en gratuit, vies infinies, zéro pub, explications détaillées, mode hors-ligne, Streak Freeze, stats avancées en Premium).

### 3.2 Intégration RevenueCat
Configure les produits d'abonnement mensuel/annuel avec tarification différenciée par zone géographique :
- Europe : 5-10€/mois, 40-70€/an
- Afrique francophone : 1000-2500 FCFA/mois, 8000-20000 FCFA/an

### 3.3 Moyens de paiement
Carte bancaire + Google Pay (Google Play), Apple Pay (App Store), Mobile Money (Orange Money, MTN MoMo, Wave) via les options Google Play disponibles dans les pays cibles (Côte d'Ivoire, Sénégal, Cameroun, RDC, Mali, Burkina Faso, Guinée). Vérifie la disponibilité réelle pays par pays avant de finaliser l'UI de paiement.

### 3.4 Microtransactions
Pack de 5 vies, indice pour question difficile, Streak Freeze à l'unité — via RevenueCat (achats non-renouvelables).

### 3.5 Parrainage
Code unique par utilisateur, récompense des deux côtés (3 jours Premium offerts), suivi du nombre de parrainages dans le profil.

### 3.6 Publicités
AdMob, interstitiel uniquement entre les quiz (jamais pendant), publicité récompensée pour récupérer une vie ou un bonus XP, jamais de bannière pendant leçon/quiz.

**Livrable attendu :** modèle économique complet et testable (sandbox RevenueCat + AdMob test ads).

---

## PHASE 4 — Contenu élargi (7 métiers supplémentaires)

Ajoute, dans cet ordre de priorité suggéré, les parcours suivants (structure identique : Débutant/Intermédiaire/Avancé) :
1. **Data Analyst** : Excel avancé + logique des données → SQL → Python data (Pandas, NumPy, Matplotlib, Seaborn)
2. **Cybersécurité** : réseaux (HTTP/HTTPS/IP/DNS/TCP-UDP/OSI) → admin système Linux → sécurité web (OWASP Top 10, injections, XSS, CSRF, crypto de base)
3. **Développeur Mobile** : algorithmique de base → Dart/Flutter → architecture mobile avancée (Riverpod/Bloc, APIs, publication stores)
4. **Développeur Backend** : serveurs/API REST/BDD relationnelles → Node.js ou Python (Flask/Django) + SQL → JWT/OAuth, architecture REST avancée, déploiement cloud
5. **Designer UI/UX** : théorie des couleurs/typo/hiérarchie → wireframing/Figma → design systems, accessibilité WCAG, tests utilisateurs
6. **DevOps et Cloud** : cloud computing (AWS/GCP/Azure) → Docker + Bash → CI/CD, intro Kubernetes, monitoring
7. **Chef de Projet IT / Scrum Master** : Agile/Scrum de base → user stories/estimation/Jira/Trello → gestion des risques, parties prenantes, métriques projet

Pour chaque métier : minimum 500 questions à terme (objectif 12 mois : 4000+ questions au total sur 8 métiers). Utilise le pipeline de génération de contenu décrit en section "Stratégie de contenu multilingue" ci-dessous pour accélérer la création.

**Livrable attendu :** catalogue complet de 8 métiers, navigable depuis l'app, avec recommandation automatique via le quiz d'orientation de la Phase 1.

---

## PHASE 5 — Fonctionnalités sociales et communautaires

### 5.1 Partage social
Génération automatique d'une carte visuelle brandée (badge débloqué, parcours terminé, streak impressionnant) partageable en un tap vers WhatsApp (canal prioritaire Afrique), LinkedIn, Instagram, Facebook, Twitter.

### 5.2 Profils publics optionnels
Profil public affichant parcours complétés, badges, rang, stats — opt-in strict, contrôle granulaire de la visibilité par l'utilisateur.

### 5.3 Ajout d'amis
Ajout via code utilisateur / lien / recherche par nom. Voir la progression des amis, défis entre amis, classement dédié.

### 5.4 Forum communautaire par métier
Espace de discussion organisé par parcours, avec système de signalement et modération de contenu inapproprié. Non prioritaire — à ne livrer qu'en toute fin de Phase 5.

**Livrable attendu :** boucle virale fonctionnelle (partage + amis), modération de base opérationnelle avant ouverture du forum.

---

## PHASE 6 — Mode hors-ligne et optimisation (en parallèle de la Phase 5)

### 6.1 Mode hors-ligne de base (gratuit)
Un quiz déjà chargé doit pouvoir être terminé sans connexion, avec synchronisation automatique des résultats au retour du réseau.

### 6.2 Mode hors-ligne avancé (Premium)
Téléchargement de packs complets de quiz/leçons par métier ou niveau, jouables 100% hors-ligne, téléchargement recommandé en Wi-Fi, progression stockée localement puis synchronisée.

### 6.3 Optimisation de la taille de l'app
Cible : moins de 60 Mo à l'installation. Chargement progressif des assets lourds depuis le serveur + mise en cache locale. Affichage clair de la taille de chaque pack hors-ligne avant téléchargement.

**Livrable attendu :** app utilisable de façon fiable en connexion intermittente, taille d'installation optimisée pour le marché cible.

---

## STRATÉGIE DE CONTENU MULTILINGUE (à appliquer dès la Phase 0, à activer en Phase 4-5)

- **Langue maîtresse : français.** Tout le contenu pédagogique est rédigé et validé en français d'abord.
- **Structure base de données : Approche B uniquement** (table de traductions séparée, JAMAIS de colonnes dupliquées par langue). Table principale (`questions`, `lessons`, `glossary`, `badges`) + table de traduction associée (`translations`, `lesson_translations`, etc.) filtrée par code langue, avec fallback automatique vers le français si une traduction manque.
- **Le code ne se traduit jamais** (HTML/CSS/JS/SQL/Python restent identiques dans toutes les langues) — seuls le texte de la question, les choix de réponse et l'explication sont traduits.
- **Pipeline de traduction assisté par IA :**
  1. Rédaction du contenu en français (format JSON structuré).
  2. Validation manuelle du contenu français.
  3. Traduction du JSON validé via un prompt dédié à une IA (ne pas traduire les blocs de code, reformuler naturellement et non mot à mot, conserver la structure JSON).
  4. Relecture manuelle de la traduction avant import en base.
- **Roadmap linguistique :** français seul (Phases 1-3) → ajout anglais (Phases 4-5) → espagnol/portugais/arabe selon traction (plus tard).
- Détection automatique de la langue du téléphone au premier lancement (fallback français si langue non supportée), changement manuel possible dans les paramètres, préférence sauvegardée dans le profil Supabase.
- Points de vigilance : éviter le texte intégré dans les images (préférer SVG ou texte superposé dynamiquement), traduire aussi les notifications push, ne jamais traduire littéralement les formulations de question, prévoir une fiche store distincte par langue (ASO).

---

## RAPPEL FINAL POUR L'IA QUI EXÉCUTE CE PROMPT

1. Ne génère **jamais** plusieurs phases en une seule réponse, même si on te le demande explicitement par erreur — rappelle à l'utilisateur l'avancement séquentiel et propose de continuer phase par phase.
2. Applique les exigences de sécurité (RLS, validation serveur, secrets hors code, RGPD) à **chaque** phase, pas uniquement en fin de projet.
3. Respecte la direction artistique Duolingo-like et inspire-toi des ressources de design mentionnées avant de produire la moindre interface.
4. À la fin de chaque phase, fournis un récapitulatif clair de ce qui a été livré et de ce qui reste à faire dans la phase suivante.
