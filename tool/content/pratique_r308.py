"""R3.08 : exercices pratiques (paires). Les calculs sont générés par l'appli."""


def add(K):
    N = lambda title: f"R3.08 · {title}"  # noqa: E731
    short, match = K.short, K.match

    n = N("Lois discrètes usuelles")
    match(n, "Associe chaque situation à sa loi.",
          [("Nombre de piles sur 10 lancers", "binomiale"), ("Rang du premier six", "géométrique"),
           ("Pannes rares par mois", "Poisson"), ("Un seul lancer : pile ou non", "Bernoulli")],
          "Compter des succès, attendre le premier, événements rares, un seul essai.")
    match(n, "Associe chaque loi à son espérance.",
          [("B(n, p)", "np"), ("G(p)", "1/p"), ("P(λ)", "λ"), ("b(p)", "p")],
          "À connaître par cœur, avec les variances npq, q/p², λ, pq.")

    n = N("Lois continues")
    match(n, "Associe chaque loi continue à son usage.",
          [("Uniforme", "toutes les valeurs d'un intervalle également probables"),
           ("Exponentielle", "durée de vie sans vieillissement"), ("Normale", "somme de nombreux petits effets")],
          "La densité intègre à 1, P(X = a) = 0 pour une loi continue.")
    short(n, "X suit une loi exponentielle de paramètre λ = 0,5. Que vaut E(X) ?", ["2"], "E(X) = 1/λ = 2.")

    n = N("Loi normale")
    short(n, "Pour Z ~ N(0 ; 1), que vaut P(Z ≤ 0) ?", ["0.5"], "La loi est symétrique autour de 0.")
    short(n, "Environ quel pourcentage des valeurs d'une loi normale est à moins de 2σ de la moyenne ?",
          ["95", "95 %", "95%"], "≈ 68 % à 1σ, 95 % à 2σ, 99,7 % à 3σ.")
