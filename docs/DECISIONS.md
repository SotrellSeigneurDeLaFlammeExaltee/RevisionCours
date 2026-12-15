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
