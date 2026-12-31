# Décisions du projet

Journal court des choix structurants. Une ligne = une décision, avec le pourquoi.

## Produit
- **Cible** : BUT Informatique, S3, 2-3 utilisateurs de la même promo. Un seul pack de contenu.
- **Pas de serveur** : progression 100 % locale. Pas de classement entre amis (coût serveur trop élevé).
- **Engagement maximal** : l'app exploite volontairement les leviers d'habitude (série, récompenses variables, aversion à la perte…). Voir `ENGAGEMENT.md`.
- **Exercices** : QCM, vrai/faux, cartes, textes à trous, associations, remise en ordre. Du code peut apparaître à lire, jamais à écrire.
- **Plus tard** : dates de contrôles et mode « J-7 ».
- **Thème** : suit le système, clair par défaut.

## Contenu
- Les cours ne sont **jamais** stockés dans le repo. Seuls des exercices reformulés y sont publiés (`content/`).
- Génération : **à la demande**, dans la conversation Claude du projet (pas de tâche planifiée). Léo envoie un message, Claude lit Moodle / les mails / le vault et publie directement les nouveaux exercices.
- Packs JSON versionnés, signés Ed25519. L'app rejette un pack dont la signature est invalide.

## Technique
- Flutter, Android uniquement en distribution (iOS compatible dans le code, mais pas de licence Apple).
- Architecture « feature-first » en 3 couches : `domain` (règles pures) / `data` (stockage, réseau) / `presentation` (UI).
- Nom : **Revizz**, mascotte renard 🦊, ton complice. Identifiant Android `fr.revizz.revizz`.
- Gestion d'état : Riverpod. Stockage local : shared_preferences derrière `LocalStore` (passage à SQLite si le volume l'exige).
- Répétition espacée : FSRS.
- Nouveau type d'exercice = nouvelle classe enregistrée, sans modifier l'existant (principe ouvert/fermé).
- APK signé construit par GitHub Actions sur tag `v*` ; clé de signature dans les secrets GitHub.
- Assistant de dev : plugin ponytail activé au niveau du projet (`.claude/settings.json`).

## Repo
- Public pour la vitrine, licence « tous droits réservés » (`LICENSE`) : usage de l'APK autorisé, ni modification, ni redistribution, ni vente.
- Contributions externes refusées ; `main` protégée (réglage manuel : le proxy de Claude ne peut pas modifier les réglages du repo).

## Schémas de cours (10/12/2026)
- Un exercice peut porter un champ optionnel `diagram` (identifiant `[a-z0-9_]`). L'app dessine le schéma au-dessus de la question.
- Les schémas sont des widgets Flutter (`lib/features/diagrams`), pas des images : légers, nets, adaptés au thème clair/sombre, et aucun fichier externe à valider.
- Un nouveau schéma = une entrée de plus dans `DiagramRegistry`. Un identifiant inconnu (pack plus récent que l'app) n'affiche rien au lieu de planter.
- Schémas disponibles : `scrum_cycle`, `five_processes`, `planning_chain`, `qcd_triangle`, `project_paradox`, `s_curve`.

## Fiches de cours et nouveaux exercices (15/12/2026)
- Le pack peut contenir des `lessons` (fiches) : sections avec texte, code et schéma. Une fiche est reliée à ses exercices par le champ `notion`.
- Le texte des fiches accepte seulement `**gras**` et `` `code` `` : pas de Markdown complet, rien à interpréter de dangereux.
- Un exercice peut porter un champ `code` (affiché en bloc). Nouveau type `order` : lignes à remettre dans l'ordre (3 à 8).
- Le contenu d'une matière est généré par un script versionné (`tool/content/`) : on régénère au lieu d'éditer le JSON à la main.
- Le pack est décodé à partir des octets : `loadString` confie les gros fichiers à un isolate, ce qui bloque les tests de widgets.

## Toutes les matières du S3 (15/12/2026, v0.2.0)
- Un script par matière dans `tool/content/` (`kit.py` en commun). Chaque script remplace sa matière dans le pack et rien d'autre.
- Les exercices écrits avant les scripts (R3.03, R3.04, R3.10) sont gardés (`keep_legacy`) pour ne pas perdre leur historique de révision. Une fiche peut reprendre la notion exacte d'exercices existants (`notion=`).
- Les choix des QCM sont mélangés à l'affichage : la position de la bonne réponse dans le pack ne doit jamais servir d'indice.

## Pratique, suivi, rappels et packs à distance (16/12/2026, v0.4.0)
- Quatre types d'exercice : `fill_blank` (trous `___` remplis depuis une banque de mots), `find_bug` (ligne fautive), `short_answer` (réponse tapée ; casse, espaces et virgule décimale ignorés, `tolerance` pour les nombres), `match` (3 à 6 paires). Un fichier `pratique_<matière>.py` par matière les ajoute sans changer les ids existants.
- **Exercices générés** (`lib/features/generators`) : un générateur par compétence (crypto, probas, SQL, PHP, Java, jours·homme), id stable `gen-…` pour que FSRS suive la compétence, nouvelles valeurs à chaque session. Notion = celle d'une fiche.
- **Suivi** (`lib/features/insights`) : bilan par notion en fin de quiz ; carnet d'erreurs (une erreur y entre, une bonne réponse l'en sort) ; mini-contrôle de 20 questions, 1 min par question, noté /20, corrigé à la fin ; maîtrise d'une fiche = moyenne sur ses exercices de min(1, stabilité/21 j) × probabilité de rappel FSRS ; date de contrôle par matière : à 7 jours, 60 % de la session du jour porte dessus. Pas de niveaux progressifs : tout le monde doit tout savoir.
- **Rappels** : notifications locales, planifiées 14 jours d'avance et refaites au lancement, après chaque session et à chaque réglage (une notification ne peut pas vérifier à l'affichage si la session est faite). Planification inexacte : pas de permission d'alarme exacte.
- **Widget Android** natif (`RevizzWidgetProvider`) : il recalcule seul « fait aujourd'hui / à allumer / éteinte » à partir du jour de la dernière session, donc reste juste après minuit.
- **Packs à distance** : l'app lit `content/pack.json` et `content/pack.json.sig` sur la branche `main` du repo (HTTPS, 5 Mo max, 20 s), vérifie la signature Ed25519 (clé publique dans l'app), puis le schéma, et ne garde qu'un pack plus récent. Version = date du jour (`.N` pour une révision du même jour), posée par `kit.py`. Le workflow « Signer le pack » signe sur `main` avec le secret `REVIZZ_PACK_SIGNING_KEY`. Les types d'exercice inconnus d'un pack récent sont ignorés.
- Permissions Android : `INTERNET` (packs), `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` (replanifier après redémarrage). Rien d'autre.
- La CI compile aussi l'APK à chaque push, pour voir les erreurs natives avant la release.

## Cas pratiques et interface à onglets (16/12/2026, v0.5.0)
- Un cas pratique (`cases` dans le pack) = une situation + 3 à 12 étapes ; chaque étape a un récit et **renvoie à un exercice du pack** de la même matière. Ainsi ses réponses comptent pour la répétition espacée et le carnet d'erreurs, et l'exercice reste jouable seul en session. Une étape d'un type inconnu est ignorée, une référence inconnue fait refuser le pack.
- Correction après chaque étape (on apprend en avançant), puis note /20 avec le même écran de résultat que le mini-contrôle.
- Contenu écrit dans `tool/content/cas.py` (`K.case(...)`, les helpers de `kit.py` renvoient l'id de l'exercice créé).
- Navigation : barre du bas à 4 onglets (Aujourd'hui, Cours, Pratique, Moi) ; « retour » ramène au premier onglet avant de quitter. Champ `icon` (emoji) optionnel par matière, posé par `kit.py`.
- Icône de l'appli dessinée par `tool/branding/make_icon.py` (Pillow) : rien de binaire à la main, régénérable.


## Effets, sons et leviers d'engagement (18/12/2026, v0.6.0)
- Leviers choisis dans `docs/ENGAGEMENT.md`, côté motivation : objectif du jour choisi par l'utilisateur (engagement), anneau qui se remplit (gradient d'objectif), semaine de flammes, flamme qui change de couleur à 7/30/100 jours (dotation), réparation de série, 15 badges dont les verrouillés montrent leur progression, célébration après une session marquante. Pas de culpabilisation : le renard s'endort, il ne pleure pas sur l'utilisateur.
- **Réparation de série** : une série cassée par un seul jour manqué (gels compris) revient si l'on fait 2 sessions le jour du retour. L'état (`repairStreak`, `repairDay`) est dans `Progress`, les anciennes données restent lisibles.
- Historique des 28 derniers jours (`activeDays`), XP du jour, nombre de sessions et de sessions parfaites dans `Progress` ; préférences (objectif, sons) dans `AppPrefs` (`prefs.v1`). Tout reste sur le téléphone.
- Badges = `Achievement` (le nom `Badge` est pris par Material) ; un badge de plus = une entrée de `Achievements.all`.
- Sons : 7 WAV courts générés par `tool/branding/make_sounds.py` (numpy, rien de binaire à la main), joués par `audioplayers` derrière l'interface `SoundPlayer` ; désactivables dans Réglages, jamais bloquants. Aucune permission Android en plus.
- Mascotte dessinée en vectoriel (`FoxAvatar`, mêmes formes que l'icône) avec humeurs ; effets dans `lib/core/effects/` (confettis, secousse, anneau, compteur, flamme). Les animations en boucle sont coupées en test par `ambientMotionProvider`.

## Contenu plus exigeant (19/12/2026, v0.7.0)
- **Biais des QCM** : 58 % des bonnes réponses étaient le choix le plus long. Les distracteurs sont réécrits dans `tool/content/distracteurs.py` (appliqués par `kit.py`), et `kit.py` refuse d'écrire une matière où plus de 15 % des QCM ont une bonne réponse nettement plus longue (×1,3 et 12 caractères de plus). Le même seuil est vérifié en test sur le pack livré.
- **Bac à sable SQL** (`sql_query`) : la requête tapée est exécutée par SQLite (`package:sqlite3`, embarqué, sans permission) sur une base d'entraînement en mémoire, recréée à chaque essai, puis comparée au résultat de la correction (lignes en multiensemble, ou en séquence si l'ordre compte). Seul un `SELECT`/`WITH` unique passe (`SqlGuard`), la base est en `query_only`, 200 lignes maximum. SQLite et non MySQL : on garde le SQL standard du cours. Les bases sont dans `databases` du pack ; `kit.py` exécute chaque correction à la génération.
- **Exercices à rédiger** (`self_check`) : on écrit (user story, Gherkin, classe depuis un UML, trigger…), puis on compare au corrigé et on coche une grille de 2 à 6 critères ; juste seulement si tout est coché. L'appli ne prétend pas corriger un texte libre.
- **Veille d'examen** : 20 minutes par matière, depuis la bannière J-7 ou la page matière : les 3 fiches les moins maîtrisées, puis 10 questions (erreurs d'abord, puis ces fiches). Domaine `ExamEve` dans `insights`.
- **Revoir la fiche** : après une erreur, lien vers la fiche de la même notion, ouverte sans bouton d'entraînement pour ne pas empiler les sessions.
- 6 générateurs de plus (`practice_generators.dart`) : prochain saut d'une table de routage, `matches` d'une regex, chemin critique, case d'une table de hachage, Hill 2×2, loi invariante de Markov. Pas de CIDR : absent du cours de R3.06.
- 4 cas pratiques de plus (`tool/content/cas2.py`), dont un audit de sécurité transverse web + SQL. Un ancien appareil ignore les étapes d'un type qu'il ne connaît pas.

## Fiches illustrées, motivation et mises à jour (31/12/2026, v0.8.0)
- **Identifiants stables** : la mémoire FSRS et le carnet d'erreurs sont rangés par id. `kit.py` refuse qu'un id change de question : un nouvel exercice s'ajoute APRÈS les autres de sa notion. Tout se régénère avec `tool/content/tout.py`. Les exercices d'avant les scripts sont dans `anciens.json`.
- **Code coloré** : `CodeHighlighter`, un seul petit analyseur pour PHP, Java et SQL (les extraits les mélangent) ; il n'altère jamais le texte, et un test vérifie le contraste sur les deux thèmes.
- **Schémas** : briques communes dans `diagram_kit.dart` (étapes, graphe, tableau, courbes) ; `tool/content/schemas.py` dit dans quelle section chacun s'affiche.
- **Défi de la semaine** (`week.dart`) : choisi par le numéro de la semaine, sans serveur ni hasard ; bonus donné une fois. Le « fantôme » est sa propre semaine passée au même jour, pas de faux adversaires.
- **Session en pause** : enregistrée après chaque question ; la session du jour la solde avant d'en ouvrir une autre.
- **Sauvegarde** : un texte `REVIZZ1:` (JSON compressé) à copier, tout est validé avant d'écrire quoi que ce soit. Rien ne part sur Internet.
- **Signalements** : gardés sur le téléphone, à copier depuis les Réglages.
- **Nouvelle version de l'appli** (`app_update`) : lecture du numéro de la dernière release GitHub ; le lien est construit par l'appli, jamais lu dans la réponse, et s'ouvre dans le navigateur. Pas d'installation depuis l'appli : cela demanderait la permission `REQUEST_INSTALL_PACKAGES`. Android refuse un APK signé avec une autre clé. La version est donnée à la compilation par `--dart-define=REVIZZ_VERSION`.
