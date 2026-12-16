"""R3.09 Cryptographie et sécurité : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault, reformulées. Lancer depuis la racine :
    python3 tool/content/r309_crypto.py
"""

from kit import Kit, sec

K = Kit("R3.09", "Cryptographie", "#8B5CF6")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────────── Vocabulaire
n = lesson("crypto-voc", "Vocabulaire et chiffrements historiques", [
    sec("Les mots justes",
        "**Cryptologie** = cryptographie (concevoir) + cryptanalyse (attaquer). **Chiffrer** : "
        "rendre illisible. **Déchiffrer** : retrouver le clair **avec** la clé. **Décrypter** : "
        "le retrouver **sans** la clé.\n\n"
        "Alice écrit à Bob ; Carole espionne. **Passive** : elle écoute. **Active** : elle "
        "fabrique ou modifie des messages."),
    sec("Substitution ou transposition",
        "**Substitution** : on remplace les symboles sans changer leur ordre (César). "
        "**Transposition** : on change l'ordre (scytale, dont la clé est le diamètre du cylindre)."),
    sec("César",
        "Décalage de 3 : a → d, …, x → a. C'est un chiffrement affine avec a = 1, b = 3."),
])
mcq(n, "Retrouver un message chiffré **sans** connaître la clé, c'est…", ["déchiffrer", "décrypter", "chiffrer", "coder"], 1,
    "Déchiffrer suppose la clé.")
mcq(n, "La scytale est un chiffrement par…", ["substitution", "transposition", "hachage", "clé publique"], 1,
    "Les lettres restent les mêmes, leur ordre change.")
mcq(n, "Avec César (décalage 3), « ABC » devient…", ["DEF", "XYZ", "BCD", "ABC"], 0, "Chaque lettre avance de 3.")
mcq(n, "Carole modifie un message en transit. C'est un attaquant…", ["passif", "actif", "légitime", "symétrique"], 1,
    "Écouter = passif ; modifier ou forger = actif.")
tf(n, "La cryptanalyse cherche les failles des systèmes de chiffrement.", True, "C'est l'autre moitié de la cryptologie.")


# 2 ─────────────────────────────────────────── Arithmétique modulaire
n = lesson("crypto-modulo", "Arithmétique modulaire", [
    sec("Calculer modulo n",
        "ℤ/nℤ = {0, …, n−1}, les restes de la division par n. a ≡ b (mod n) si n divise a − b."),
    sec("Inverse modulaire",
        "a est inversible modulo n **si et seulement si pgcd(a, n) = 1**. L'inverse u vérifie "
        "a·u ≡ 1 (mod n) ; on le trouve avec **Euclide étendu** (a·u + n·v = 1).\n\n"
        "Exemple : 5 × 21 = 105 = 4 × 26 + 1, donc l'inverse de 5 modulo 26 est 21."),
    sec("Euler",
        "φ(n) = nombre d'entiers de 1 à n premiers avec n. **φ(p) = p − 1** si p premier ; "
        "**φ(pq) = (p−1)(q−1)** si p, q premiers distincts.\n\n"
        "**Théorème d'Euler** : si pgcd(a, n) = 1, alors a^φ(n) ≡ 1 (mod n)."),
    sec("Sens unique",
        "Facile dans un sens, très dur dans l'autre : **factoriser** un grand n (RSA), "
        "**logarithme discret** (Diffie-Hellman, El Gamal)."),
])
mcq(n, "Que vaut 17 mod 5 ?", ["3", "2", "12", "1"], 1, "17 = 3 × 5 + 2.")
mcq(n, "Quelle condition pour que a soit inversible modulo n ?", ["a < n", "pgcd(a, n) = 1", "a premier", "n premier"], 1,
    "a et n premiers entre eux.")
mcq(n, "Lequel n'est **pas** inversible modulo 26 ?", ["3", "5", "13", "7"], 2, "pgcd(13, 26) = 13.")
mcq(n, "Inverse de 3 modulo 26 ?", ["9", "13", "3", "17"], 0, "3 × 9 = 27 ≡ 1 (mod 26).")
mcq(n, "Inverse de 7 modulo 26 ?", ["15", "11", "19", "4"], 0, "7 × 15 = 105 = 4 × 26 + 1.")
mcq(n, "φ(15) ?", ["14", "8", "15", "6"], 1, "15 = 3 × 5 : (3−1)(5−1) = 8.")
mcq(n, "φ(7) ?", ["7", "6", "1", "8"], 1, "7 est premier : 7 − 1.")
mcq(n, "Sur quelle difficulté repose RSA ?", ["Le logarithme discret", "La factorisation des grands entiers", "Le XOR", "Les fréquences"], 1,
    "Retrouver p et q à partir de n.")
tf(n, "Un générateur congruentiel x(n+1) = (a·x(n) + c) mod m a une période au plus égale à m.", True,
   "Il n'y a que m valeurs possibles.")


# 3 ─────────────────────────────────────────── Affine et fréquences
n = lesson("crypto-affine", "Chiffrement affine", [
    sec("Principe",
        "Substitution **mono-alphabétique** : chaque lettre x (A = 0 … Z = 25) devient "
        "**y = (a·x + b) mod 26**. Clé (a, b), avec **pgcd(a, 26) = 1**.\n\n"
        "Déchiffrement : **x = a⁻¹·(y − b) mod 26**."),
    sec("Exemple",
        "a = 5, b = 8. C (2) → 5 × 2 + 8 = 18 → **S**. Pour déchiffrer, a⁻¹ = 21 : "
        "x = 21 × (18 − 8) = 210 ≡ 2 (mod 26) → C."),
    sec("Cassage par les fréquences",
        "Une substitution mono-alphabétique **garde les fréquences**. En français, E est la plus "
        "fréquente (puis A, S, I, N, T…). On associe les lettres chiffrées les plus fréquentes à "
        "E et à une autre, et on résout un système de deux équations pour trouver a et b.\n\n"
        "Autre substitution mono-alphabétique : une permutation quelconque de l'alphabet (26! clés)."),
])
mcq(n, "a = 5, b = 8 : comment se chiffre C (= 2) ?", ["S", "K", "M", "C"], 0, "5 × 2 + 8 = 18 → S.")
mcq(n, "a = 5, b = 3 : comment se chiffre H (= 7) ?", ["M", "K", "L", "N"], 0, "5 × 7 + 3 = 38 ≡ 12 → M.")
mcq(n, "Pourquoi a = 4 est-il interdit ?", ["4 est pair et pgcd(4, 26) ≠ 1 : pas d'inverse", "4 est trop petit",
    "4 donne César", "Il est autorisé"], 0, "Deux lettres différentes donneraient la même lettre chiffrée.")
mcq(n, "César correspond à…", ["a = 3, b = 1", "a = 1, b = 3", "a = 0, b = 3", "a = 26, b = 3"], 1, "y = x + 3.")
mcq(n, "Pourquoi l'analyse des fréquences casse le chiffrement affine ?", ["La clé est trop courte",
    "Une même lettre claire donne toujours la même lettre chiffrée", "Il utilise le XOR", "Il est asymétrique"], 1,
    "Les fréquences du français se retrouvent dans le chiffré.")
mcq(n, "Formule de déchiffrement affine ?", ["x = a·y + b", "x = a⁻¹·(y − b) mod 26", "x = (y − a)·b", "x = y − b"], 1,
    "On inverse y = a·x + b.")


# 4 ─────────────────────────────────────────── Vigenère, Hill, Vernam
n = lesson("crypto-poly", "Vigenère, Hill et Vernam", [
    sec("Vigenère",
        "Substitution **poly-alphabétique** : on répète la clé sous le message et on ajoute "
        "les lettres modulo 26. Exemple, clé RODEZ : J + R (17) → A ; E + O (14) → S.\n\n"
        "Il résiste à l'analyse simple des fréquences. **Cassage** (Babbage, Kasiski) : trouver "
        "la **longueur de clé** grâce aux répétitions, puis traiter chaque sous-texte comme un César."),
    sec("Hill",
        "Par **blocs** de n lettres : **Y = K·X mod 26**. La matrice K doit être inversible "
        "modulo 26 : **déterminant premier avec 26**. Il masque les fréquences des lettres "
        "isolées, mais il est **linéaire** : vulnérable à une attaque à clair connu."),
    sec("Masque de Vernam",
        "chiffré = clair ⊕ clé. **Parfaitement sûr** (Shannon) si la clé est **vraiment "
        "aléatoire**, **aussi longue** que le message et **utilisée une seule fois**. "
        "Déchiffrer : refaire ⊕ clé. Limite : échanger des clés aussi longues que les messages. "
        "Un chiffrement **à flot** utilise une suite pseudo-aléatoire : pratique, mais plus "
        "parfaitement sûr."),
])
mcq(n, "Vigenère, clé RODEZ : J (9) + R (17) donne…", ["A", "Z", "J", "R"], 0, "26 mod 26 = 0 → A.")
mcq(n, "Première étape pour casser Vigenère ?", ["Trouver la longueur de la clé", "Factoriser n", "Calculer le déterminant", "Chercher E"], 0,
    "Ensuite, chaque sous-texte est un César.")
mcq(n, "Condition sur la matrice de Hill ?", ["Symétrique", "Déterminant premier avec 26", "Diagonale", "Coefficients < 10"], 1,
    "Sinon pas d'inverse modulo 26.")
mcq(n, "Point faible de Hill ?", ["Les fréquences des lettres seules", "Sa linéarité : attaque à clair connu", "Sa lenteur", "Il n'a pas de clé"], 1,
    "Quelques couples clair/chiffré suffisent à retrouver K.")
mcq(n, "Laquelle **n'est pas** une condition de sûreté du masque de Vernam ?", ["Clé vraiment aléatoire",
    "Clé aussi longue que le message", "Clé utilisée une seule fois", "Clé publique"], 3, "Vernam est symétrique.")
mcq(n, "Avec Vernam, que vaut 1011 ⊕ 0110 ?", ["1101", "1111", "0010", "1001"], 0, "XOR bit à bit.")
mcq(n, "Pourquoi Vigenère résiste à l'analyse simple des fréquences ?", ["Il est asymétrique",
    "Une même lettre claire peut être chiffrée différemment selon sa position", "Il utilise des matrices", "La clé change à chaque message"], 1,
    "Poly-alphabétique.")
tf(n, "Réutiliser deux fois la même clé de Vernam reste parfaitement sûr.", False,
   "c1 ⊕ c2 = m1 ⊕ m2 : la clé disparaît et les messages se trahissent.")


# 5 ─────────────────────────────────── Symétrique, asymétrique, DH
n = lesson("crypto-asym", "Symétrique, asymétrique et Diffie-Hellman", [
    sec("Deux familles",
        "**Symétrique** : une même clé secrète partagée (César, Vigenère, Hill, Vernam, DES, AES). "
        "Rapide, mais il faut **échanger la clé** sûrement, une par couple.\n\n"
        "**Asymétrique** : clé **publique** pour chiffrer, clé **privée** pour déchiffrer (RSA, "
        "El Gamal). Pas de secret à échanger, mais lent.\n\n"
        "**En pratique** (HTTPS) : l'asymétrique échange une clé de session, le symétrique chiffre les données."),
    sec("DES",
        "Symétrique par blocs de 64 bits, clé de **56 bits** : trop courte aujourd'hui, "
        "remplacé par **AES**."),
    sec("Diffie-Hellman",
        "Publics : p premier et g. Alice envoie A = gᵃ mod p, Bob envoie B = gᵇ mod p. Secret "
        "commun : Bᵃ = Aᵇ = g^(ab) mod p. Carole voit A et B mais ne retrouve pas a "
        "(logarithme discret). **Sans authentification : vulnérable à l'homme du milieu.**\n\n"
        "Exemple : p = 23, g = 5, a = 6, b = 15 → A = 8, B = 19, secret = 2."),
    sec("El Gamal",
        "Clé publique (p, g, h = gˣ). Chiffrer m : tirer k, envoyer (gᵏ, m·hᵏ) mod p. Le "
        "déchiffrement utilise le secret x."),
])
mcq(n, "Avec 10 personnes, combien de clés pour que chaque couple ait sa clé symétrique ?", ["10", "20", "45", "100"], 2,
    "10 × 9 / 2 = 45 : c'est la limite du symétrique.")
mcq(n, "Pour chiffrer un message à Bob en asymétrique, Alice utilise…", ["sa clé privée", "la clé publique de Bob",
    "la clé privée de Bob", "sa clé publique"], 1, "Seul Bob, avec sa clé privée, pourra lire.")
mcq(n, "Pourquoi HTTPS combine les deux familles ?", ["Par habitude", "Asymétrique pour échanger une clé, symétrique (rapide) pour les données",
    "Le symétrique est plus sûr", "L'asymétrique ne chiffre que des nombres"], 1, "On profite des avantages de chacun.")
mcq(n, "Diffie-Hellman, p = 23, g = 5, a = 6. Que vaut A = gᵃ mod p ?", ["8", "6", "15", "2"], 0, "5^6 = 15625 = 679 × 23 + 8.")
mcq(n, "Que permet Diffie-Hellman ?", ["Signer un document", "Construire une clé secrète commune sur un canal public",
    "Chiffrer avec une clé publique", "Détecter des erreurs"], 1, "La clé n'est jamais transmise.")
mcq(n, "Faiblesse de Diffie-Hellman sans authentification ?", ["Le logarithme discret", "L'attaque de l'homme du milieu",
    "Les fréquences", "Les collisions"], 1, "Carole active se fait passer pour chacun auprès de l'autre.")
mcq(n, "Pourquoi DES est-il abandonné ?", ["Il est asymétrique", "Sa clé de 56 bits se casse par force brute", "Il est trop lent", "Il n'a pas de clé"], 1,
    "Remplacé par AES.")
order(n, "Remets l'échange de Diffie-Hellman dans l'ordre.",
      ["Alice et Bob conviennent publiquement de p et g", "Alice choisit a secret, Bob choisit b secret",
       "Alice envoie A = gᵃ mod p, Bob envoie B = gᵇ mod p", "Alice calcule Bᵃ mod p, Bob calcule Aᵇ mod p",
       "Ils obtiennent le même secret g^(ab) mod p"],
      "Paramètres publics, secrets, échanges, calcul du secret commun.")


# 6 ─────────────────────────────────────────────────── RSA
n = lesson("crypto-rsa", "RSA", [
    sec("Création des clés (Bob)",
        "1. Deux grands premiers p, q ; **n = p·q**, **φ(n) = (p−1)(q−1)**.\n\n"
        "2. **e** premier avec φ(n).\n\n"
        "3. **d = e⁻¹ mod φ(n)** (e·d ≡ 1), par Euclide étendu.\n\n"
        "Clé **publique** (n, e) ; clé **privée** d (p et q restent secrets)."),
    sec("Chiffrer et déchiffrer",
        "Alice : **c = mᵉ mod n**. Bob : **m = cᵈ mod n**. Ça marche grâce au théorème d'Euler.\n\n"
        "Exemple : p = 5, q = 11 → n = 55, φ = 40 ; e = 3 → d = 27 (3 × 27 = 81 ≡ 1 mod 40)."),
    sec("Sécurité",
        "Qui factorise n trouve φ(n), donc d. On prend n de **2048 bits** ou plus."),
])
mcq(n, "p = 3, q = 11. Que vaut φ(n) ?", ["33", "20", "30", "22"], 1, "(3−1)(11−1) = 20.")
mcq(n, "φ(n) = 20, e = 3. Que vaut d ?", ["7", "3", "17", "9"], 0, "3 × 7 = 21 ≡ 1 (mod 20).")
mcq(n, "n = 33, e = 3. Chiffré de m = 4 ?", ["12", "31", "64", "4"], 1, "4³ = 64 = 33 + 31.")
mcq(n, "Quelle est la clé publique RSA ?", ["(p, q)", "(n, e)", "d", "(φ(n), d)"], 1, "d est privé, p et q secrets.")
mcq(n, "Pourquoi e doit être premier avec φ(n) ?", ["Pour que n soit premier", "Pour que d = e⁻¹ mod φ(n) existe", "Pour accélérer", "Ce n'est pas nécessaire"], 1,
    "Inverse modulaire ⇔ pgcd = 1.")
mcq(n, "Que permettrait de connaître p et q ?", ["Rien", "Calculer φ(n) puis d : tout déchiffrer", "Seulement signer", "Changer e"], 1,
    "D'où les très grands n.")
mcq(n, "Formule de déchiffrement ?", ["m = cᵉ mod n", "m = cᵈ mod n", "m = c·d mod n", "m = c mod φ(n)"], 1, "On utilise la clé privée d.")
order(n, "Remets dans l'ordre la mise en place de RSA.",
      ["Choisir deux grands premiers p et q", "Calculer n = p·q et φ(n) = (p−1)(q−1)", "Choisir e premier avec φ(n)",
       "Calculer d = e⁻¹ mod φ(n)", "Publier (n, e), garder d secret"],
      "Premiers, n et φ, e, d, publication.")


# 7 ─────────────────────────────────────────── Hachage et signature
n = lesson("crypto-hash", "Hachage et signature", [
    sec("Fonction de hachage cryptographique",
        "Donnée de taille quelconque → **empreinte de taille fixe**, **à sens unique**. "
        "Exigences : calcul rapide, **résistance à la préimage** (retrouver m), **aux collisions** "
        "(m ≠ m′ de même empreinte), et un petit changement de m change tout."),
    sec("Mots de passe",
        "Le serveur stocke h(mot de passe), pas le mot de passe, et compare les empreintes. Un "
        "**sel** aléatoire par utilisateur bloque les attaques par dictionnaire précalculé.\n\n"
        "À ne pas confondre avec le hachage des **tables de hachage** (R3.02), qui ne vise que la répartition."),
    sec("Signature numérique",
        "Prouve **l'authenticité**, **l'intégrité** et la **non-répudiation**. On signe avec sa "
        "**clé privée**, tout le monde vérifie avec la **clé publique**.\n\n"
        "RSA : s = h(m)^d mod n ; Bob vérifie que sᵉ mod n redonne h(m). On signe l'**empreinte**, "
        "plus courte que le document."),
])
mcq(n, "Alice signe un document. Elle utilise…", ["la clé publique de Bob", "sa clé privée", "sa clé publique", "une clé de session"], 1,
    "Tout le monde peut vérifier avec sa clé publique.")
mcq(n, "Que garantit une signature numérique ?", ["La confidentialité", "Authenticité, intégrité et non-répudiation", "La compression", "La disponibilité"], 1,
    "Elle ne cache pas le contenu.")
mcq(n, "Pourquoi signe-t-on l'empreinte plutôt que tout le document ?", ["C'est plus sûr", "C'est beaucoup plus court à calculer",
    "C'est obligatoire en RSA", "Pour le chiffrer"], 1, "Taille fixe et petite.")
mcq(n, "Trouver deux messages différents de même empreinte, c'est…", ["une préimage", "une collision", "une signature", "un sel"], 1,
    "Une bonne fonction de hachage doit l'empêcher.")
mcq(n, "À quoi sert le sel dans le stockage des mots de passe ?", ["À chiffrer", "À empêcher les attaques par tables précalculées / dictionnaire",
    "À compresser", "À signer"], 1, "Deux mêmes mots de passe ont des empreintes différentes.")
tf(n, "À partir d'une empreinte, on peut retrouver le message d'origine avec la bonne clé.", False,
   "Une fonction de hachage n'a pas de clé et est à sens unique.")


# 8 ─────────────────────────────────── Codes correcteurs
n = lesson("crypto-codes", "Codes détecteurs et correcteurs", [
    sec("Redondance",
        "On ajoute des bits de contrôle pour **détecter**, voire **corriger**, des erreurs de "
        "transmission. Addition binaire = **XOR**. **Poids** : nombre de 1. **Distance de "
        "Hamming** d(x, y) : nombre de positions différentes = poids de x ⊕ y."),
    sec("Distance minimale d",
        "Plus petite distance entre deux mots de code. On **détecte d − 1** erreurs et on "
        "**corrige ⌊(d − 1)/2⌋** erreurs, en remplaçant le mot reçu par le mot de code le plus "
        "proche. Bit de parité : d = 2 (détecte 1, ne corrige rien)."),
    sec("Codes linéaires et syndrome",
        "Linéaire : la somme de deux mots de code est un mot de code ; c = m·G (matrice "
        "génératrice). Alors **d = poids minimal** d'un mot non nul.\n\n"
        "Matrice de contrôle H : H·cᵀ = 0. **Syndrome** s = H·rᵀ : nul → pas d'erreur détectée ; "
        "pour une erreur unique, s = **la colonne de H** à la position du bit faux.\n\n"
        "**Hamming (7, 4)** : colonnes de H = nombres binaires 1 à 7, le syndrome donne le "
        "numéro du bit faux ; d = 3, corrige 1 erreur."),
])
mcq(n, "Distance de Hamming entre 1011 et 1101 ?", ["1", "2", "3", "4"], 1, "1011 ⊕ 1101 = 0110 : deux 1.")
mcq(n, "Poids de 1011001 ?", ["3", "4", "7", "2"], 1, "Quatre bits à 1.")
mcq(n, "Un code de distance minimale 3 détecte…", ["1 erreur", "2 erreurs", "3 erreurs", "aucune"], 1, "d − 1 = 2.")
mcq(n, "Un code de distance minimale 3 corrige…", ["0 erreur", "1 erreur", "2 erreurs", "3 erreurs"], 1, "⌊(3 − 1)/2⌋ = 1.")
mcq(n, "Pour corriger 2 erreurs, il faut une distance minimale d'au moins…", ["3", "4", "5", "2"], 2, "⌊(5 − 1)/2⌋ = 2.")
mcq(n, "Le bit de parité permet de…", ["corriger 1 erreur", "détecter 1 erreur sans la corriger", "détecter 2 erreurs", "chiffrer"], 1,
    "d = 2.")
mcq(n, "Syndrome nul :", ["une erreur certaine", "aucune erreur détectée", "deux erreurs", "le mot est perdu"], 1,
    "Le mot reçu est un mot de code.")
mcq(n, "Code de Hamming (7, 4), syndrome = 101 (5 en binaire). Que faire ?", ["Inverser le bit 5", "Inverser le bit 1",
    "Rejeter le mot", "Rien"], 0, "Le syndrome donne le numéro du bit erroné.")
mcq(n, "Pourquoi les codes linéaires sont pratiques ?", ["Ils chiffrent", "d = poids minimal, codage et décodage par matrices",
    "Ils n'ont pas de redondance", "Ils corrigent tout"], 1, "Plus besoin de comparer tous les couples de mots.")


import pratique_r309  # noqa: E402

pratique_r309.add(K)
import cas  # noqa: E402

cas.r309(K)
K.write()
