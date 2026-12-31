# RevisionCours — consignes pour Claude

App Flutter de révision (BUT Info S3). Lire `docs/DECISIONS.md` et `docs/ENGAGEMENT.md` avant toute évolution.

## Code
- Clean code, SOLID, DRY. Indentation et formatage : `dart format`.
- Couches par fonctionnalité : `lib/features/<nom>/{domain,data,presentation}`. `domain` ne dépend de rien d'autre.
- Ouvert/fermé : un nouveau type d'exercice ou une nouvelle source de contenu s'ajoute par une nouvelle classe enregistrée, sans modifier les existantes.
- Avant chaque commit : `flutter analyze` sans avertissement et `flutter test` vert.

## Sécurité
- Aucun secret dans le repo (jeton Moodle, clé de signature APK, clé Ed25519 de signature des packs).
- Toute donnée venant du réseau est validée (schéma + signature) avant usage.
- Pas de permission Android non indispensable.

## Contenu (`content/`)
- Mis à jour à la demande de Léo (pas de tâche planifiée) : lire Moodle, ses mails et le vault (`vaultObsidian`), puis compléter `content/pack.json`.
- Jamais de copie des cours : uniquement des exercices reformulés.
- Chaque question cite la notion et le chapitre d'origine.
- Régénérer avec `python3 tool/content/tout.py` (jamais le JSON à la main) ; un nouvel exercice s'ajoute après les autres de sa notion, pour garder les ids ; `kit.py` pose la version (date du jour). Sur `main`, le workflow « Signer le pack » signe le pack et l'appli le télécharge sans réinstallation.
