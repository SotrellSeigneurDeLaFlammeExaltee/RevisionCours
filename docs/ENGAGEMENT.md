# Leviers d'engagement

Objectif : donner envie d'ouvrir l'app tous les jours, et que chaque session fasse vraiment retenir.
Chaque levier est relié à une fonctionnalité concrète.

## 1. Habitude (modèle Hook : déclencheur → action → récompense → investissement)
| Levier | Biais / mécanisme | Dans l'app |
|---|---|---|
| Déclencheur externe | Indice contextuel | Notification à heure fixe choisie par l'utilisateur + widget toujours visible |
| Action minimale | Loi du moindre effort | Session du jour = 1 tap, ~3 min, 8-10 questions |
| Récompense variable | Renforcement à ratio variable | Coffres aléatoires, bonus XP surprise, « question en or » |
| Investissement | Effet IKEA, coûts irrécupérables | Mascotte qui évolue, collection de badges, série qui grandit |

## 2. Série et perte
- **Série (streak)** : aversion à la perte. Le compteur grossit visuellement (flamme qui change de couleur à 7, 30, 100 jours).
- **Gel de série** : achetable avec la monnaie de l'app → rend la série « possédée » (effet de dotation) sans décourager après un oubli.
- **Notification du soir** si la série est en danger : « Ta flamme de 12 jours s'éteint dans 3 h ».
- **Réparation de série** sous 24 h en faisant une double session : évite l'abandon après une rupture (effet « ce qui est perdu est perdu »).

## 3. Progression
- **Progression déjà entamée** (endowed progress) : la première barre de niveau démarre à 20 %.
- **Gradient d'objectif** : l'objectif quotidien se remplit visiblement ; plus on approche, plus on accélère.
- **Effet Zeigarnik** : un module commencé et non fini reste affiché « 3/5 » sur l'accueil et le widget.
- **Niveaux de maîtrise par chapitre** (couleurs bronze → diamant) : collection et complétion.

## 4. Récompense immédiate (dopamine)
- Retour instantané à chaque réponse : couleur, vibration, son court, particules.
- Combo de bonnes réponses : multiplicateur XP et animation qui s'intensifie.
- Écran de fin de session spectaculaire : XP gagnés, série +1, coffre.
- Pics de fin (peak-end rule) : la dernière question d'une session est choisie parmi les plus maîtrisées pour finir sur une réussite.

## 5. Défi et ligue en solo (sans serveur)
- **Ligue contre des fantômes** : adversaires simulés dont l'XP hebdo est calibrée sur ton propre rythme. Comparaison sociale sans serveur.
- **Défi de la semaine** lié aux nouveaux cours du mardi : effet de nouveauté et rareté (« disponible 7 jours »).

## 6. Apprentissage efficace (ce qui fait vraiment retenir)
- **Effet de test** : on révise en répondant, jamais en relisant.
- **Répétition espacée (FSRS)** : chaque notion revient juste avant d'être oubliée.
- **Entrelacement** : la révision globale mélange les matières.
- **Difficulté désirable** : objectif ~85 % de bonnes réponses ; l'algorithme ajuste.
- **Correction expliquée** : une phrase d'explication après chaque erreur, et la notion revient dans la même session.

## 7. Visuel
- Couleurs saturées sur fond clair, une couleur par matière (repérage rapide).
- Micro-animations partout (< 300 ms), aucune attente.
- Mascotte expressive qui réagit (contente, déçue, endormie si la série casse).
- Textes très courts, tutoiement, ton complice.

## État (v0.8.0)
Faits : déclencheurs (notification, widget), session en 1 tap, coffre, série + gels gagnés tous les 7 jours, flamme qui change de couleur, notification du soir, réparation de série, barre de niveau entamée, objectif du jour à anneau, maîtrise par notion et matière, retour immédiat (couleur, vibration, son, secousse), combo, fin de session (étoiles, XP, coffre), célébration, badges, mascotte qui réagit, FSRS, entrelacement, correction expliquée, pic de fin, défi de la semaine, course contre sa propre semaine passée (à la place d'adversaires inventés), session à reprendre sur l'accueil (Zeigarnik).

## Garde-fous
- Aucune donnée personnelle ne quitte le téléphone.
- Les notifications restent réglables (heure, nombre) — un utilisateur agacé désinstalle.
- Les sons se coupent dans Réglages.
- Pas de culpabilisation : on montre ce qu'on peut gagner ou sauver, jamais de reproche.
