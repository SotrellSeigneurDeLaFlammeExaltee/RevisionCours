"""Droit du numérique : exercices d'association."""


def add(K):
    N = lambda title: f"Droit · {title}"  # noqa: E731
    match = K.match

    match(N("RGPD : acteurs et principes"), "Associe chaque acteur RGPD à son rôle.",
          [("Responsable de traitement", "décide des finalités et des moyens"),
           ("Sous-traitant", "traite pour le compte du responsable"),
           ("DPO", "conseille et contrôle la conformité"), ("CNIL", "autorité de contrôle française")],
          "Le sous-traitant n'agit que sur instruction du responsable.")
