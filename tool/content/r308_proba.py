"""R3.08 Probabilités : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault, reformulées. Lancer depuis la racine :
    python3 tool/content/r308_proba.py
"""

from kit import Kit, sec

K = Kit("R3.08", "Probabilités", "#14B8A6")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────── Lois discrètes
n = lesson("proba-discretes", "Lois discrètes usuelles", [
    sec("Reconnaître la loi",
        "**Bernoulli b(p)** : un seul essai, succès (1) ou échec (0). E = p, V = pq.\n\n"
        "**Binomiale B(n, p)** : **nombre de succès** sur n essais identiques et indépendants. "
        "P(X = k) = C(n, k)·pᵏ·qⁿ⁻ᵏ. E = np, V = npq. C'est une somme de n Bernoulli.\n\n"
        "**Géométrique G(p)** : **rang du premier succès** (k ≥ 1). P(X = k) = p·qᵏ⁻¹. "
        "E = 1/p, V = q/p².\n\n"
        "**Poisson P(λ)** : nombre d'événements **rares** sur une durée ou une surface. "
        "P(X = k) = e^(−λ)·λᵏ/k!. **E = V = λ**.\n\n"
        "**Uniforme discrète** : n issues équiprobables, P = 1/n."),
    sec("Exemple fil rouge",
        "Un trèfle sur 5 a quatre feuilles. Un trèfle : b(0,2). Sur 6 trèfles, le nombre à "
        "quatre feuilles : B(6 ; 0,2). Cueillir jusqu'au premier : G(0,2). En moyenne 4 par m², "
        "le nombre sur 1 m² : P(4)."),
    sec("Simuler avec U uniforme sur [0, 1]",
        "Bernoulli : 1 si U < p. Binomiale : somme de n Bernoulli. Géométrique : boucle tant "
        "qu'on n'a pas de succès. Uniforme discrète : découper [0, 1] en n morceaux."),
])
mcq(n, "On lance 10 fois une pièce et on compte les piles. Quelle loi ?", ["Bernoulli", "Binomiale B(10 ; 0,5)", "Géométrique", "Poisson"], 1,
    "Nombre de succès sur n essais indépendants.")
mcq(n, "On lance un dé jusqu'à obtenir un 6 et on compte les lancers. Quelle loi ?", ["B(n ; 1/6)", "G(1/6)", "P(6)", "Uniforme"], 1,
    "Rang du premier succès.")
mcq(n, "Nombre d'appels reçus en une minute (3 en moyenne) :", ["B(60 ; 3)", "P(3)", "G(1/3)", "Uniforme sur {0…3}"], 1,
    "Événements rares sur une durée : Poisson.")
mcq(n, "X ~ B(3 ; 0,5). P(X = 2) ?", ["0,25", "0,375", "0,5", "0,125"], 1, "C(3, 2) × 0,5³ = 3/8.")
mcq(n, "X ~ B(20 ; 0,1). E(X) ?", ["0,1", "2", "1,8", "20"], 1, "np.")
mcq(n, "X ~ B(20 ; 0,1). V(X) ?", ["2", "1,8", "0,09", "18"], 1, "npq = 20 × 0,1 × 0,9.")
mcq(n, "X ~ G(0,2). En moyenne, combien de cueillettes pour le premier trèfle à quatre feuilles ?", ["2", "5", "0,2", "4"], 1, "E = 1/p.")
mcq(n, "X ~ P(4). V(X) ?", ["2", "4", "16", "1/4"], 1, "Pour Poisson, E = V = λ.")
mcq(n, "X ~ G(0,5). P(X = 3) ?", ["0,125", "0,5", "0,25", "0,375"], 0, "p·q² = 0,5 × 0,25.")
tf(n, "Une binomiale B(n, p) est la somme de n variables de Bernoulli b(p) indépendantes.", True, "D'où E = np et V = npq.")


# 2 ─────────────────────────────────────────── Lois continues
n = lesson("proba-continues", "Lois continues", [
    sec("Densité",
        "Pour une variable continue, P(α ≤ X ≤ β) = intégrale de la densité f entre α et β. "
        "**La probabilité d'une valeur isolée est nulle** : P(X = 3) = 0."),
    sec("Uniforme U[a, b]",
        "f = 1/(b − a) sur [a, b]. P(α ≤ X ≤ β) = (β − α)/(b − a). **E = (a + b)/2**, "
        "**V = (b − a)²/12**.\n\n"
        "Simulation : un générateur congruentiel donne un entier de 0 à m − 1 ; divisé par m, "
        "c'est U sur [0, 1] ; **(b − a)·U + a** suit U[a, b]."),
    sec("Exponentielle E(λ)",
        "Durées de vie. f(x) = λe^(−λx) pour x ≥ 0. **E = 1/λ**, V = 1/λ². C'est la **seule loi "
        "continue sans mémoire** : P(X ≥ a + b | X ≥ a) = P(X ≥ b)."),
])
mcq(n, "X ~ U[0, 10]. P(2 ≤ X ≤ 5) ?", ["0,3", "0,5", "0,2", "3"], 0, "(5 − 2)/10.")
mcq(n, "X ~ U[0, 10]. E(X) ?", ["10", "5", "0", "8,33"], 1, "(a + b)/2.")
mcq(n, "X ~ U[2, 8]. V(X) ?", ["3", "36", "6", "0,5"], 0, "(8 − 2)²/12 = 36/12.")
mcq(n, "X continue. P(X = 3) ?", ["La densité en 3", "0", "1/3", "Ça dépend de la loi"], 1, "Une valeur isolée a une probabilité nulle.")
mcq(n, "Durée de vie exponentielle de paramètre λ = 0,5 (par an). Durée moyenne ?", ["0,5 an", "2 ans", "5 ans", "1 an"], 1, "E = 1/λ.")
mcq(n, "Une ampoule (loi exponentielle) a déjà tenu 3 ans. Probabilité de tenir encore 2 ans ?",
    ["P(X ≥ 5)", "P(X ≥ 2)", "P(X ≥ 3)", "1"], 1, "Absence de mémoire.")
mcq(n, "U suit U[0, 1]. Quelle expression suit U[5, 9] ?", ["9U + 5", "4U + 5", "5U + 4", "U + 4"], 1, "(b − a)·U + a.")
tf(n, "La loi exponentielle est la seule loi continue sans mémoire.", True, "Elle modélise une usure nulle.")


# 3 ─────────────────────────────────────────── Loi normale
n = lesson("proba-normale", "Loi normale", [
    sec("N(0, 1) et sa table",
        "Cloche symétrique autour de 0, E = 0, σ = 1. La table donne Π(t) = P(T ≤ t) pour t ≥ 0. "
        "Les réflexes (faire un petit dessin !) :\n\n"
        "**P(T ≥ t) = 1 − Π(t)**. **P(T ≤ −t) = 1 − Π(t)** (symétrie). "
        "**P(a ≤ T ≤ b) = Π(b) − Π(a)**. **P(−a ≤ T ≤ a) = 2Π(a) − 1**."),
    sec("Centrer-réduire",
        "Si X ~ N(m, σ), alors **T = (X − m)/σ** suit N(0, 1).\n\n"
        "Exemple : paquet X ~ N(250, 5). P(X > 255) = P(T > 1) = 1 − 0,8413 = **15,87 %**. "
        "P(242 < X < 258) = P(−1,6 < T < 1,6) = 2 × 0,9452 − 1 = **89,04 %**."),
    sec("Fractiles et repères",
        "Fractile u_p : P(T ≤ u_p) = p. Si p < 0,5, u_p = −u_(1−p).\n\n"
        "Environ **68 %** dans [m − σ ; m + σ], **95 %** dans [m − 2σ ; m + 2σ], **99,7 %** "
        "dans [m − 3σ ; m + 3σ]."),
    sec("Somme de normales indépendantes",
        "X1 + X2 ~ N(m1 + m2, √(σ1² + σ2²)) : **les variances s'additionnent**, pas les écarts-types."),
])
mcq(n, "Π(1) = 0,8413. P(T ≥ 1) ?", ["0,8413", "0,1587", "0,6826", "0,3413"], 1, "Complémentaire.")
mcq(n, "Π(1) = 0,8413. P(T ≤ −1) ?", ["0,1587", "−0,8413", "0,8413", "0,6826"], 0, "Symétrie : 1 − Π(1).")
mcq(n, "Π(1) = 0,8413. P(−1 ≤ T ≤ 1) ?", ["0,8413", "0,6826", "0,1587", "0,9544"], 1, "2 × 0,8413 − 1.")
mcq(n, "Π(1,96) = 0,975. P(−1,96 ≤ T ≤ 1,96) ?", ["0,975", "0,95", "0,05", "0,025"], 1, "2 × 0,975 − 1.")
mcq(n, "X ~ N(250, 5). Quelle valeur de T correspond à X = 260 ?", ["10", "2", "−2", "52"], 1, "(260 − 250)/5.")
mcq(n, "X ~ N(100, 15). Environ quelle proportion entre 70 et 130 ?", ["68 %", "95 %", "99,7 %", "50 %"], 1, "m ± 2σ.")
mcq(n, "X1 ~ N(10, 3) et X2 ~ N(20, 4), indépendantes. Écart-type de X1 + X2 ?", ["7", "5", "25", "12"], 1,
    "√(9 + 16) = 5.")
mcq(n, "Le fractile u_0,35 vaut −0,39. Que vaut u_0,65 ?", ["0,39", "−0,65", "0,35", "0,61"], 0, "u_p = −u_(1−p).")
mcq(n, "Plus σ est petit, la cloche est…", ["plus étalée", "plus resserrée autour de m", "décalée à droite", "inchangée"], 1,
    "Les valeurs se concentrent près de la moyenne.")
order(n, "Méthode pour calculer P(X > 255) avec X ~ N(250, 5).",
      ["Centrer-réduire : T = (X − 250)/5", "Traduire : P(X > 255) = P(T > 1)", "Passer au complémentaire : 1 − P(T ≤ 1)",
       "Lire la table : 1 − 0,8413", "Conclure : 15,87 %"],
      "Centrer-réduire, traduire, se ramener à la table, lire, conclure.")


# 4 ─────────────────────────────────── Théorèmes limites
n = lesson("proba-limites", "Loi des grands nombres et TCL", [
    sec("Inégalités",
        "**Markov** (X ≥ 0) : P(X ≥ a) ≤ E(X)/a.\n\n"
        "**Bienaymé-Tchebychev** : P(|X − E(X)| ≥ k) ≤ V(X)/k².\n\n"
        "Exemple : E = 50, V = 25 → P(|X − 50| ≥ 10) ≤ 0,25, donc P(40 < X < 60) ≥ 0,75."),
    sec("Loi des grands nombres",
        "La moyenne X̄ de n tirages **iid** d'espérance m se rapproche de m quand n grandit. "
        "C'est ce qui justifie les **simulations de Monte-Carlo** (estimer une probabilité par "
        "une fréquence observée)."),
    sec("Théorème central limite",
        "Somme ou moyenne de n variables iid (m, σ) ≈ **loi normale**, quelle que soit la loi de départ :\n\n"
        "S ≈ N(n·m, σ√n) ; **X̄ ≈ N(m, σ/√n)**."),
    sec("Approximations",
        "**B(n, p) ≈ P(np)** si n > 30, p < 0,1, np < 15.\n\n"
        "**B(n, p) ≈ N(np, √(npq))** si n ≥ 30, np ≥ 5, nq ≥ 5, avec **correction de continuité** : "
        "P(X = k) ≈ P(k − 0,5 ≤ Y ≤ k + 0,5)."),
])
mcq(n, "E(X) = 50, X ≥ 0. Que dit Markov sur P(X ≥ 200) ?", ["≤ 0,25", "≥ 0,25", "= 0,25", "≤ 4"], 0, "50/200.")
mcq(n, "E(X) = 50, V(X) = 25. Majorant de P(|X − 50| ≥ 5) par Tchebychev ?", ["1", "0,25", "5", "0,2"], 0,
    "25/5² = 1 : l'inégalité ne dit rien ici.")
mcq(n, "X̄ moyenne de 100 variables iid d'écart-type 2. σ(X̄) ?", ["2", "0,2", "20", "0,02"], 1, "σ/√n = 2/10.")
mcq(n, "Qu'est-ce qui justifie les simulations de Monte-Carlo ?", ["Le TCL", "La loi des grands nombres", "Markov", "La loi exponentielle"], 1,
    "La fréquence observée tend vers la probabilité.")
mcq(n, "200 dossiers, rejet p = 0,03. Quelle approximation ?", ["N(6 ; 2,41)", "P(6)", "B(6 ; 0,03)", "Aucune"], 1,
    "n > 30, p < 0,1, np = 6 < 15.")
mcq(n, "X ~ B(35 ; 0,6) approchée par Y ~ N(21 ; 2,90). P(X = 24) ≈ …", ["P(Y = 24)", "P(23,5 ≤ Y ≤ 24,5)", "P(Y ≤ 24)", "P(24 ≤ Y ≤ 25)"], 1,
    "Correction de continuité.")
mcq(n, "X ~ B(100 ; 0,5). Paramètres de la normale approchante ?", ["N(50, 25)", "N(50, 5)", "N(0,5 ; 100)", "N(100, 50)"], 1,
    "m = np = 50, σ = √(npq) = √25.")
tf(n, "Le TCL ne s'applique que si les variables de départ suivent déjà une loi normale.", False,
   "C'est justement sa force : n'importe quelle loi de départ (iid, variance finie).")


# 5 ─────────────────────────────────── Chaînes de Markov
n = lesson("proba-markov", "Chaînes de Markov", [
    sec("Principe",
        "L'état suivant **ne dépend que de l'état présent**. On la décrit par un **graphe "
        "probabiliste** (poids sortant d'un sommet : somme 1) et une **matrice de transition** "
        "P, avec Pᵢⱼ = P(aller de i à j) : **chaque ligne somme à 1**."),
    sec("Évolution",
        "Loi à l'étape n en **vecteur ligne** : **πₙ₊₁ = πₙ·P**, donc **πₙ = π₀·Pⁿ**.\n\n"
        "Exemple : P = [[0,9 ; 0,1], [0,5 ; 0,5]], π₀ = (1 ; 0). π₁ = (0,9 ; 0,1). "
        "π₂ = (0,86 ; 0,14)."),
    sec("Classes et loi invariante",
        "États qui communiquent = une **classe** ; **finale** (on n'en sort plus) ou **transitoire**. "
        "État **absorbant** : on n'en sort jamais.\n\n"
        "Chaîne **régulière** (une puissance de P strictement positive) : loi invariante unique "
        "**π = π·P**, vers laquelle πₙ converge quel que soit π₀. Exemple ci-dessus : π = (5/6 ; 1/6)."),
])
mcq(n, "Dans une matrice de transition, que vaut la somme de chaque ligne ?", ["0", "1", "Le nombre d'états", "Ça dépend"], 1,
    "On part forcément vers un état.")
mcq(n, "Comment calcule-t-on la loi à l'étape suivante ?", ["πₙ₊₁ = P·πₙ (vecteur colonne)", "πₙ₊₁ = πₙ·P (vecteur ligne)",
    "πₙ₊₁ = πₙ + P", "πₙ₊₁ = Pⁿ"], 1, "Convention du cours : vecteur ligne à gauche.")
mcq(n, "P = [[0,9 ; 0,1], [0,5 ; 0,5]], π₀ = (1 ; 0). π₁ ?", ["(0,9 ; 0,1)", "(0,5 ; 0,5)", "(1 ; 0)", "(0,7 ; 0,3)"], 0, "Première ligne de P.")
mcq(n, "Même chaîne : π₂ ?", ["(0,81 ; 0,19)", "(0,86 ; 0,14)", "(0,9 ; 0,1)", "(0,7 ; 0,3)"], 1,
    "0,9 × 0,9 + 0,1 × 0,5 = 0,86.")
mcq(n, "Même chaîne : loi invariante π = (x ; 1 − x) ?", ["(1/2 ; 1/2)", "(5/6 ; 1/6)", "(0,9 ; 0,1)", "(2/3 ; 1/3)"], 1,
    "x = 0,9x + 0,5(1 − x) → 0,6x = 0,5.")
mcq(n, "Un état absorbant est un état…", ["jamais atteint", "d'où l'on ne sort jamais", "de probabilité nulle", "transitoire"], 1,
    "Sa ligne vaut 1 sur la diagonale.")
mcq(n, "Propriété de Markov :", ["Le futur dépend de tout le passé", "Le futur ne dépend que du présent",
    "Les états sont équiprobables", "La chaîne est périodique"], 1, "Absence de mémoire au-delà de l'état courant.")
tf(n, "Pour une chaîne régulière, la limite de πₙ dépend de l'état de départ.", False, "Elle converge vers l'unique loi invariante, quel que soit π₀.")


import pratique_r308  # noqa: E402

pratique_r308.add(K)
import cas  # noqa: E402

cas.r308(K)
K.write()
