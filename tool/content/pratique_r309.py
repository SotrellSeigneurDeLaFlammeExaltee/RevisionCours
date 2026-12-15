"""R3.09 : exercices pratiques (paires, réponses tapées). Les calculs
répétitifs (César, affine, RSA…) sont générés par l'appli."""


def add(K):
    N = lambda title: f"R3.09 · {title}"  # noqa: E731
    short, match = K.short, K.match

    n = N("Vocabulaire et chiffrements historiques")
    match(n, "Associe chaque terme à sa définition.",
          [("Chiffrer", "rendre illisible avec une clé"), ("Déchiffrer", "retrouver le clair avec la clé"),
           ("Décrypter", "retrouver le clair sans la clé"), ("Cryptanalyse", "étude des attaques")],
          "« Crypter » n'existe pas : on chiffre.")
    short(n, "Combien de clés différentes (décalage non nul) offre le chiffre de César ?", ["25"],
          "26 décalages possibles dont 0 qui ne change rien : une force brute est immédiate.")

    n = N("Arithmétique modulaire")
    short(n, "Combien d'entiers de 1 à 25 sont inversibles modulo 26 ?", ["12"],
          "φ(26) = φ(2) × φ(13) = 1 × 12 : ceux qui sont impairs et différents de 13.")

    n = N("Chiffrement affine")
    short(n, "Combien de clés (a, b) valides pour le chiffrement affine sur 26 lettres ?", ["312"],
          "12 valeurs de a inversibles × 26 valeurs de b = 312.")

    n = N("Symétrique, asymétrique et Diffie-Hellman")
    match(n, "Associe chaque algorithme à sa famille.",
          [("AES", "symétrique"), ("RSA", "asymétrique"), ("SHA-256", "hachage"),
           ("Diffie-Hellman", "échange de clé")],
          "Symétrique : une clé partagée ; asymétrique : paire publique/privée.")
    short(n, "Combien de clés faut-il pour que 10 personnes échangent deux à deux en symétrique ?", ["45"],
          "Une par paire : 10 × 9 / 2 = 45. En asymétrique, 10 paires suffisent.")

    n = N("RSA")
    match(n, "Qui utilise quelle clé ?",
          [("Chiffrer pour Bob", "clé publique de Bob"), ("Déchiffrer chez Bob", "clé privée de Bob"),
           ("Signer (Alice)", "clé privée d'Alice"), ("Vérifier la signature", "clé publique d'Alice")],
          "On chiffre avec la clé publique du destinataire, on signe avec sa propre clé privée.")
    short(n, "p = 7, q = 11 : que vaut φ(n) ?", ["60"], "φ(n) = (p − 1)(q − 1) = 6 × 10 = 60.")

    n = N("Hachage et signature")
    match(n, "Associe chaque propriété d'un hachage à son sens.",
          [("Sens unique", "impossible de retrouver le message"), ("Résistance aux collisions", "dur de trouver deux messages de même haché"),
           ("Effet avalanche", "un bit changé change tout le haché")],
          "C'est ce qui permet de signer le haché plutôt que le message.")

    n = N("Codes détecteurs et correcteurs")
    short(n, "Bit de parité paire pour 1011001 ?", ["0"], "Quatre 1 : déjà pair, on ajoute 0.")
    short(n, "Hamming (7, 4) : combien de bits de contrôle ?", ["3"], "7 − 4 = 3 bits de contrôle, 4 de données.")
