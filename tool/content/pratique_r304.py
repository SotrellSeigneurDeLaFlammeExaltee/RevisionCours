"""R3.04 : exercices pratiques (trous, ligne fautive, paires)."""


def add(K):
    N = lambda title: f"R3.04 · {title}"  # noqa: E731
    fill, bug, short, match = K.fill, K.bug, K.short, K.match

    n = N("Qualité, couplage et dette technique")
    match(n, "Associe chaque défaut à sa description.",
          [("Rigidité", "un changement en impose d'autres en cascade"),
           ("Fragilité", "un changement casse autre chose ailleurs"),
           ("Immobilité", "impossible de réutiliser sans tout emporter")],
          "On vise l'inverse : flexible, fiable, réutilisable.")

    n = N("Principes SOLID")
    match(n, "Associe chaque défaut du TP au principe violé.",
          [("switch sur le parcours dans getNom()", "OCP"),
           ("getDiaporama() lève UnsupportedOperationException", "ISP"),
           ("Etudiant affiche son planning", "SRP"),
           ("save() enregistre une copie au lieu du fichier", "LSP"),
           ("Projet fait new ExportXML()", "DIP")],
          "Les cinq défauts du TP tp_solid, un par principe.")
    bug(n, "Quelle ligne viole le principe d'inversion des dépendances ?",
        ["public class Projet {", "    private final Export export = new ExportXML();",
         "    public void publier() {", "        export.exporter(this);", "    }", "}"], 1,
        "Projet crée lui-même une classe concrète. On reçoit un Export dans le constructeur (injection).")
    bug(n, "Quelle ligne empêche d'ajouter une forme sans modifier la classe (OCP) ?",
        ["double aire(Forme f) {", "    switch (f.type) {", "        case CERCLE: return Math.PI * f.r * f.r;",
         "        case CARRE: return f.c * f.c;", "    }", "    return 0;", "}"], 1,
        "Le switch sur le type : chaque nouvelle forme oblige à le modifier. Mettre aire() dans chaque sous-classe.")
    fill(n, "Applique DIP : Projet dépend d'une abstraction.",
         "public class Projet {\n    private final ___ export;\n\n    public Projet(Export ___) {\n"
         "        this.export = export;\n    }\n}",
         ["Export", "export"], "On dépend de l'interface Export, reçue en paramètre.",
         distractors=["ExportXML", "new ExportXML()"])

    n = N("Diagramme de classes UML")
    match(n, "Associe chaque symbole UML à son sens.",
          [("+", "public"), ("−", "private"), ("#", "protected"), ("~", "paquetage")],
          "Visibilités devant attributs et méthodes.")
    match(n, "Associe chaque relation à son tracé.",
          [("Héritage", "trait plein, triangle vide"), ("Réalisation", "pointillé, triangle vide"),
           ("Composition", "losange plein"), ("Agrégation", "losange vide"),
           ("Dépendance", "flèche pointillée simple")],
          "Plein = héritage, pointillé = réalisation d'interface.")
    short(n, "Multiplicité côté « tout » d'une composition : la valeur maximale ?", ["1"],
          "La partie appartient à un seul tout (1 ou 0..1).")

    n = N("Patrons de conception : création")
    fill(n, "Complète le singleton.",
         "public class Config {\n    private static Config ___;\n\n    ___ Config() { }\n\n"
         "    public static Config getInstance() {\n        if (instance == null) {\n"
         "            instance = new Config();\n        }\n        return instance;\n    }\n}",
         ["instance", "private"], "Attribut statique unique et constructeur privé : personne d'autre ne peut faire new.",
         distractors=["public", "this"])
    bug(n, "Ce singleton n'en est pas un. Quelle ligne est fautive ?",
        ["public class Journal {", "    private static Journal instance;", "    public Journal() { }",
         "    public static Journal getInstance() {", "        if (instance == null) instance = new Journal();",
         "        return instance;", "    }", "}"], 2,
        "Constructeur public : n'importe qui peut créer d'autres instances. Il doit être private.")

    n = N("Patrons de structure")
    match(n, "Associe chaque patron de structure à son but.",
          [("Adaptateur", "faire parler deux interfaces incompatibles"), ("Façade", "simplifier un sous-système"),
           ("Composite", "traiter pareil un élément et un groupe"), ("Décorateur", "ajouter un comportement en enveloppant"),
           ("Proxy", "contrôler l'accès à un objet")],
          "Ils organisent les classes entre elles.")
    fill(n, "Décorateur : un café avec du lait.",
         "public class AvecLait implements Boisson {\n    private final Boisson ___;\n\n"
         "    public AvecLait(Boisson b) { this.base = b; }\n\n"
         "    public double prix() {\n        return base.___() + 0.3;\n    }\n}",
         ["base", "prix"], "Le décorateur a le même type que ce qu'il enveloppe et délègue en ajoutant son comportement.",
         distractors=["Cafe", "super"])

    n = N("Patrons de comportement")
    match(n, "Associe chaque patron de comportement à son but.",
          [("Stratégie", "changer d'algorithme à l'exécution"), ("Observateur", "prévenir des abonnés d'un changement"),
           ("Itérateur", "parcourir sans connaître la structure")],
          "Ils répartissent les responsabilités entre objets.")
    fill(n, "Observateur : prévenir les abonnés.",
         "private final List<Abonne> abonnes = new ArrayList<>();\n\n"
         "public void abonner(Abonne a) { abonnes.___(a); }\n\n"
         "private void notifier() {\n    for (Abonne a : abonnes) a.___(this);\n}",
         ["add", "miseAJour"], "Le sujet garde une liste d'abonnés et appelle leur méthode de mise à jour.",
         distractors=["remove", "notify"])

    n = N("TP noté patrons : méthode")
    short(n, "Suite de Syracuse depuis 6 : combien d'étapes pour atteindre 1 ? (6 → 3 → …)", ["8"],
          "6, 3, 10, 5, 16, 8, 4, 2, 1 : 8 étapes (pair : n/2, impair : 3n + 1).")
