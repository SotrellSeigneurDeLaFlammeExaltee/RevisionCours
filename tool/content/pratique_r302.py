"""R3.02 : exercices pratiques (trous, ligne fautive, sortie, paires)."""


def add(K):
    N = lambda title: f"R3.02 · {title}"  # noqa: E731
    fill, bug, short, match = K.fill, K.bug, K.short, K.match

    n = N("Classe, constructeur et this")
    fill(n, "Complète la classe.",
         "public class Point {\n    ___ int x, y;\n\n    public ___(int x, int y) {\n"
         "        ___.x = x;\n        this.y = y;\n    }\n}",
         ["private", "Point", "this"], "Attributs privés, constructeur au nom de la classe, this désigne l'objet.",
         distractors=["public", "void", "super"])
    bug(n, "Après `new Compte(100)`, le solde vaut 0. Quelle ligne est fautive ?",
        ["public class Compte {", "    private int solde;", "    public Compte(int solde) {",
         "        solde = solde;", "    }", "}"], 3,
        "Le paramètre masque l'attribut : on s'affecte le paramètre à lui-même. Il faut this.solde = solde.")
    short(n, "Qu'affiche ce code ?", ["2"], "Un attribut static est partagé par toutes les instances.",
          code="class Compteur {\n    static int nb = 0;\n    Compteur() { nb++; }\n}\n"
               "new Compteur();\nnew Compteur();\nSystem.out.println(Compteur.nb);")
    short(n, "Qu'affiche ce code ?", ["false"], "== compare les références : deux objets distincts. equals comparerait le contenu.",
          code="String a = new String(\"ok\");\nString b = new String(\"ok\");\nSystem.out.println(a == b);")
    match(n, "Associe chaque mot-clé à son sens.",
          [("private", "visible dans la classe seulement"), ("public", "visible partout"),
           ("protected", "visible dans les sous-classes et le paquetage"), ("static", "partagé par la classe")],
          "Encapsulation : attributs privés, accès par méthodes.")

    n = N("Héritage")
    fill(n, "Complète la sous-classe.",
         "public class Chat ___ Animal {\n    public Chat(String nom) {\n        ___(nom);\n    }\n\n"
         "    ___\n    public String cri() {\n        return \"Miaou\";\n    }\n}",
         ["extends", "super", "@Override"], "extends hérite, super appelle le constructeur parent, @Override vérifie la redéfinition.",
         distractors=["implements", "this", "@Overload"])
    bug(n, "Cette classe ne compile pas. Quelle ligne est fautive ?",
        ["public class Chien extends Animal {", "    public Chien(String nom) {", "        System.out.println(\"Nouveau chien\");",
         "        super(nom);", "    }", "}"], 3,
        "L'appel à super(...) doit être la première instruction du constructeur.")
    short(n, "Qu'affiche ce code ?", ["AB"], "Le constructeur parent s'exécute d'abord, puis celui de l'enfant.",
          code="class A { A() { System.out.print(\"A\"); } }\nclass B extends A { B() { System.out.print(\"B\"); } }\nnew B();")

    n = N("Polymorphisme")
    short(n, "Qu'affiche ce code ?", ["Miaou"], "La méthode appelée dépend du type réel de l'objet (liaison dynamique), pas du type déclaré.",
          code="Animal a = new Chat(\"Félix\");\nSystem.out.println(a.cri());")
    bug(n, "Quelle ligne ne compile pas ?",
        ["Animal a = new Chat(\"Félix\");", "a.cri();", "a.ronronner();   // méthode propre à Chat",
         "((Chat) a).ronronner();"], 2,
        "Le compilateur ne connaît que le type déclaré Animal : il faut un transtypage (ligne 4).")
    match(n, "Associe chaque notion à sa définition.",
          [("Redéfinition", "même signature dans une sous-classe"), ("Surcharge", "même nom, paramètres différents"),
           ("Classe abstraite", "ne peut pas être instanciée"), ("Interface", "contrat de méthodes à implémenter")],
          "Redéfinir (override) n'est pas surcharger (overload).")

    n = N("Généricité et classes enveloppes")
    fill(n, "Une boîte générique.",
         "public class Boite<___> {\n    private T contenu;\n    public ___ get() { return contenu; }\n}\n\n"
         "Boite<___> b = new Boite<>();",
         ["T", "T", "Integer"], "On paramètre par T ; un type générique attend une classe, donc Integer et pas int.",
         distractors=["int", "Object"])
    short(n, "Qu'affiche ce code ?", ["false"],
          "Hors du cache −128..127, l'autoboxing crée deux Integer distincts : == compare les références.",
          code="Integer a = 1000;\nInteger b = 1000;\nSystem.out.println(a == b);")

    n = N("Collections et listes")
    short(n, "Qu'affiche ce code ?", ["[1, 3]"], "remove(1) sur une List<Integer> retire l'élément à l'indice 1 (le 2).",
          code="List<Integer> l = new ArrayList<>(List.of(1, 2, 3));\nl.remove(1);\nSystem.out.println(l);")
    bug(n, "Ce code lève une ConcurrentModificationException. Quelle ligne ?",
        ["List<String> l = new ArrayList<>(List.of(\"a\", \"b\", \"c\"));", "for (String s : l) {",
         "    if (s.equals(\"b\")) l.remove(s);", "}"], 2,
        "On ne modifie pas une liste pendant un for-each : utiliser un Iterator et it.remove(), ou removeIf.")
    match(n, "Quelle collection choisir ?",
          [("Accès par indice fréquent", "ArrayList"), ("Ajouts en tête fréquents", "LinkedList"),
           ("Pas de doublon", "HashSet"), ("Clé → valeur", "HashMap")],
          "Choisir selon l'opération la plus fréquente.")

    n = N("Piles et files")
    short(n, "Qu'affiche ce code ?", ["3"], "Pile LIFO : le dernier empilé sort en premier.",
          code="Deque<Integer> p = new ArrayDeque<>();\np.push(1);\np.push(2);\np.push(3);\nSystem.out.println(p.pop());")
    match(n, "Associe chaque méthode à son effet sur une file.",
          [("offer", "ajoute en queue"), ("poll", "retire la tête (null si vide)"),
           ("peek", "lit la tête sans la retirer"), ("remove", "retire la tête (exception si vide)")],
          "offer/poll/peek renvoient une valeur spéciale, add/remove/element lèvent une exception.")
    fill(n, "Vérifie qu'une expression est bien parenthésée.",
         "Deque<Character> p = new ArrayDeque<>();\nfor (char c : s.toCharArray()) {\n"
         "    if (c == '(') p.___(c);\n    else if (c == ')') {\n        if (p.___()) return false;\n        p.pop();\n    }\n}\n"
         "return p.isEmpty();",
         ["push", "isEmpty"], "On empile chaque ouvrante ; une fermante sans ouvrante en attente est une erreur.",
         distractors=["offer", "peek"])

    n = N("Ensembles et tables de hachage")
    short(n, "Qu'affiche ce code ?", ["2"], "Un Set ignore les doublons : {a, b}.",
          code="Set<String> s = new HashSet<>();\ns.add(\"a\");\ns.add(\"b\");\ns.add(\"a\");\nSystem.out.println(s.size());")
    short(n, "Qu'affiche ce code ?", ["7"], "put remplace la valeur d'une clé existante.",
          code="Map<String, Integer> m = new HashMap<>();\nm.put(\"x\", 3);\nm.put(\"x\", 7);\nSystem.out.println(m.get(\"x\"));")
    bug(n, "Deux Point(1, 2) égaux (equals) se retrouvent deux fois dans un HashSet. Quelle ligne de la classe Point explique le problème ?",
        ["@Override public boolean equals(Object o) { … }", "@Override public String toString() { … }",
         "// pas de hashCode"], 2,
        "equals redéfini sans hashCode : deux objets égaux tombent dans des cases différentes. Redéfinir hashCode.")
    fill(n, "Compter les occurrences de chaque mot.",
         "Map<String, Integer> nb = new HashMap<>();\nfor (String m : mots) {\n"
         "    nb.put(m, nb.___(m, 0) + 1);\n}",
         ["getOrDefault"], "getOrDefault renvoie 0 pour un mot pas encore vu.",
         distractors=["get", "containsKey"])

    n = N("Récursivité et arbres")
    short(n, "Que renvoie `f(4)` ?", ["24"], "f(4) = 4 × 3 × 2 × 1 : c'est la factorielle.",
          code="static int f(int n) {\n    if (n <= 1) return 1;\n    return n * f(n - 1);\n}")
    bug(n, "Cette méthode provoque un StackOverflowError. Quelle ligne ?",
        ["static int somme(int n) {", "    if (n == 0) return 0;", "    return n + somme(n + 1);", "}"], 2,
        "L'appel s'éloigne du cas de base : il faut somme(n - 1).")
    fill(n, "Hauteur d'un arbre binaire (arbre vide : 0).",
         "static int hauteur(Noeud a) {\n    if (a == ___) return 0;\n"
         "    return 1 + Math.___(hauteur(a.gauche), hauteur(a.droit));\n}",
         ["null", "max"], "Cas de base sur l'arbre vide, puis 1 + la plus grande des deux hauteurs.",
         distractors=["0", "min"])
    match(n, "Associe chaque parcours à son ordre.",
          [("Préfixe", "racine, gauche, droite"), ("Infixe", "gauche, racine, droite"),
           ("Postfixe", "gauche, droite, racine")],
          "Un parcours infixe d'un ABR donne les valeurs triées.")

    n = N("Matrice creuse")
    short(n, "Une matrice 1000 × 1000 a 50 valeurs non nulles. Combien de cases mémorise une matrice creuse (une par valeur non nulle) ?",
          ["50"], "On ne garde que les cases non nulles, au lieu d'un million.")
