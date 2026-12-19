"""R3.04 Qualité de développement : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault (P. Pomeret-Coquot), reformulées.
Les 17 exercices écrits avant ce script sont conservés (keep_legacy).
Lancer depuis la racine :
    python3 tool/content/r304_qualite.py
"""

from kit import Kit, sec

K = Kit("R3.04", "Qualité de développement", "#A855F7")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────── Qualité
n = lesson("qual-dette", "Qualité, couplage et dette technique", [
    sec("Mauvaise conception",
        "**Rigidité** : changer une classe en oblige à modifier d'autres en cascade. "
        "**Fragilité** : un changement casse quelque chose ailleurs. **Immobilité** : impossible "
        "de réutiliser une classe sans traîner toute l'application.\n\n"
        "On vise l'inverse : **flexible, fiable, réutilisable**."),
    sec("Couplage et cohésion",
        "**Couplage faible** : les modules dépendent peu les uns des autres. **Cohésion forte** : "
        "ce que fait un module est fonctionnellement lié. SOLID et les patrons visent les deux."),
    sec("Dette technique",
        "Coder vite et mal accumule une **dette** : chaque évolution coûte de plus en plus cher. "
        "On la limite avec du temps, les bonnes pratiques (SOLID, patrons), des outils et de la "
        "documentation. Le code est lu bien plus souvent qu'il n'est écrit."),
])
mcq(n, "Modifier la classe Facture oblige à modifier 6 autres classes. Défaut ?", ["Fragilité", "Rigidité", "Immobilité", "Cohésion"], 1,
    "Modifications en cascade = rigidité.")
mcq(n, "Corriger l'affichage casse le calcul des totaux. Défaut ?", ["Fragilité", "Rigidité", "Immobilité", "Couplage faible"], 0,
    "Rupture inattendue ailleurs = fragilité.")
mcq(n, "Impossible de réutiliser la classe Panier dans un autre projet sans tout copier. Défaut ?", ["Rigidité", "Immobilité", "Fragilité", "Dette nulle"], 1,
    "Immobilité.")
mcq(n, "Qu'est-ce qu'on cherche ?", ["Couplage fort, cohésion faible", "Couplage faible, cohésion forte", "Couplage fort, cohésion forte", "Peu importe"], 1,
    "Modules indépendants, chacun centré sur une tâche.")
tf(n, "La dette technique rend chaque évolution du code un peu plus coûteuse que la précédente.", True, "Elle s'accumule comme des intérêts.")


# 2 ─────────────────────────────────────────── SOLID
n = lesson("qual-solid", "Principes SOLID", [
    sec("Les cinq principes",
        "**S**RP : une classe, **une seule responsabilité** (une seule raison de changer).\n\n"
        "**O**CP : **ouvert à l'extension, fermé à la modification**. On ajoute une variante par "
        "une nouvelle classe, pas par un `if`/`switch` de plus.\n\n"
        "**L**SP : une sous-classe doit pouvoir **remplacer** sa mère sans surprise (même contrat).\n\n"
        "**I**SP : pas d'interface « fourre-tout » : plusieurs petites interfaces.\n\n"
        "**D**IP : dépendre d'**abstractions** (interfaces), pas de classes concrètes."),
    sec("Lignes directrices de refactoring",
        "SRP : découper en classes dédiées. OCP : héritage/polymorphisme au lieu de `switch`. "
        "LSP : composition quand les contrats diffèrent. ISP : découper l'interface. DIP : "
        "recevoir une interface (injection) au lieu de faire `new` d'une classe concrète."),
    sec("Les défauts du TP tp_solid",
        "`Formation.getNom()` avec un `switch` sur le parcours → **OCP**. "
        "`Rapport.getDiaporama()` qui lève `UnsupportedOperationException` → **ISP**. "
        "`Etudiant.afficherPlanning()` mêle données et affichage → **SRP**. "
        "`DocumentSysteme.save()` qui enregistre une copie au lieu du fichier → **LSP**. "
        "`Projet` qui fait `new ExportXML()` → **DIP**."),
])
mcq(n, "Une méthode fait un `switch` sur le type de parcours, à modifier pour chaque nouveau parcours. Principe violé ?",
    ["SRP", "OCP", "LSP", "ISP"], 1, "On devrait ajouter une classe, pas modifier le switch.")
mcq(n, "Une classe implémente une interface mais lève `UnsupportedOperationException` dans une des méthodes. Principe violé ?",
    ["ISP", "DIP", "SRP", "OCP"], 0, "L'interface est trop large pour elle.")
mcq(n, "`DocumentSysteme.save()` enregistre une copie au lieu du fichier attendu par `Document`. Principe violé ?",
    ["LSP", "OCP", "ISP", "SRP"], 0, "La sous-classe ne respecte pas le contrat de la mère.")
mcq(n, "La classe Projet contient `private ExportXML export = new ExportXML();`. Principe violé ?", ["SRP", "DIP", "LSP", "ISP"], 1,
    "Elle dépend d'une classe concrète au lieu d'une interface Export.")
mcq(n, "Une classe Etudiant calcule les notes ET génère l'affichage HTML du planning. Principe violé ?", ["SRP", "LSP", "DIP", "ISP"], 0,
    "Deux raisons de changer.")
mcq(n, "Que conseille le cours quand les contrats d'une mère et d'une fille diffèrent ?", ["Hériter quand même", "Utiliser la composition",
    "Ajouter un switch", "Rendre la méthode static"], 1, "Ne pas forcer un héritage qui casse LSP.")
mcq(n, "Ce code respecte quel principe ?", ["DIP", "Aucun", "ISP", "LSP"], 0, "Projet dépend de l'interface Export, fournie de l'extérieur.",
    code="public class Projet {\n    private final Export export;\n    public Projet(Export export) { this.export = export; }\n}")
tf(n, "Ajouter une nouvelle forme géométrique en écrivant une classe `Cercle extends Figure`, sans toucher au reste, respecte l'OCP.", True,
   "Extension sans modification.")


# 3 ─────────────────────────────────────────── UML
n = lesson("qual-uml", "Diagramme de classes UML", [
    sec("Une classe",
        "Nom, attributs `visibilité nom : Type`, méthodes `visibilité nom(p : Type) : Retour`. "
        "**+** public, **−** private, **#** protected, **~** package. Classe abstraite : nom en "
        "italique ou `{abstract}`. Stéréotypes : `<<interface>>`, `<<enum>>`, `<<utilitary>>`. "
        "Classe générique : paramètres en haut à droite (`Pair<L, R>`)."),
    sec("Les flèches",
        "**Généralisation** (héritage, `extends`) : trait **plein**, tête triangulaire vide vers la mère.\n\n"
        "**Réalisation** (`implements`) : trait **pointillé**, tête triangulaire vide vers l'interface.\n\n"
        "**Dépendance** : flèche pointillée simple (`<<use>>`, `<<import>>`), lien temporaire.\n\n"
        "**Association** : trait plein, avec rôles et multiplicités ; **orientée** (flèche) si "
        "seule la source connaît la cible."),
    sec("Agrégation et composition",
        "**Agrégation** (losange vide) : partie-tout simple, la partie peut exister ailleurs "
        "(un joueur dans plusieurs équipes). **Composition** (losange plein) : la partie **meurt "
        "avec le tout** (les roues d'une voiture) ; multiplicité côté tout : 1 ou 0..1."),
    sec("Multiplicités",
        "`1` (par défaut), `0..1`, `N`, `N..M`, `*` ou `0..*`, `1..*`. En Java : 0..1 → un "
        "attribut simple ; * → une collection ou un tableau."),
])
mcq(n, "Que signifie `#` devant un attribut ?", ["public", "private", "protected", "static"], 2, "+ public, − private, # protected, ~ package.")
mcq(n, "Flèche en trait pointillé avec tête triangulaire vide :", ["Héritage", "Réalisation d'interface", "Composition", "Dépendance"], 1,
    "implements. L'héritage est en trait plein.")
mcq(n, "Une maison et ses pièces (détruire la maison détruit les pièces) :", ["Agrégation", "Composition", "Dépendance", "Généralisation"], 1,
    "Même durée de vie : composition (losange plein).")
mcq(n, "Une équipe et ses joueurs (un joueur peut être dans plusieurs équipes) :", ["Composition", "Agrégation", "Réalisation", "Héritage"], 1,
    "Partie-tout sans durée de vie partagée.")
mcq(n, "Multiplicité « au moins un » :", ["0..1", "1..*", "*", "1"], 1, "1..* = un ou plus.")
mcq(n, "Côté Société, la multiplicité est `0..1`. Dans la classe Personne, on écrit…", ["List<Societe> employeurs", "Societe employeur",
    "Societe[] employeurs", "rien"], 1, "Zéro ou une société : un simple attribut (éventuellement null).")
mcq(n, "Association orientée de A vers B. En Java :", ["A et B se référencent", "Seule A a un attribut de type B", "Seule B référence A", "Ni l'un ni l'autre"], 1,
    "La flèche indique le sens de navigation.")
tf(n, "UML autorise l'héritage multiple, Java non.", True, "Java n'a qu'un seul extends.")


# 4 ─────────────────────────────────────────── Patrons : vue d'ensemble et création
n = lesson("qual-patrons", "Patrons de conception : création", [
    sec("Classement",
        "Un patron = une solution éprouvée à un problème de conception récurrent.\n\n"
        "**Création** : Singleton, Fabrique simple. **Structure** : Adaptateur, Façade, Composite, "
        "Proxy, Décorateur. **Comportement** : Stratégie, Itérateur, Observateur.\n\n"
        "Portée **classe** (héritage) : Fabrique simple et Adaptateur selon le cours ; les autres : **objet** (composition)."),
    sec("Singleton",
        "Une seule instance, accessible partout : **constructeur privé** + méthode `static "
        "getInstance()`. Exemples : connexion à la base, gestionnaire d'impression.",
        code="public final class Connexion {\n    private static final Connexion INSTANCE = new Connexion();\n"
             "    private Connexion() { }\n    public static Connexion getInstance() { return INSTANCE; }\n}"),
    sec("Fabrique simple (Factory Method)",
        "Une classe abstraite contient l'**algorithme fixe** ; seul le `new` change, déporté dans "
        "une méthode **abstraite protected** redéfinie par chaque sous-classe.",
        code="public abstract class PizzaFactory {\n    protected abstract Pizza factoryMethod();\n"
             "    public void preparer() {\n        Pizza p = factoryMethod();\n        cuire(p);\n        mettreEnBoite(p);\n    }\n}\n"
             "public final class CalzoneFactory extends PizzaFactory {\n"
             "    @Override protected Pizza factoryMethod() { return new Calzone(); }\n}"),
])
mcq(n, "Dans quelle famille est l'Observateur ?", ["Création", "Structure", "Comportement", "Architecture"], 2,
    "Il règle la communication entre objets.")
mcq(n, "Dans quelle famille est le Décorateur ?", ["Création", "Structure", "Comportement", "Idiome"], 1, "Il compose des objets.")
mcq(n, "Ce qui garantit l'unicité d'un Singleton :", ["Une méthode final", "Un constructeur privé", "Une interface", "Un attribut public"], 1,
    "Personne d'autre ne peut faire new.")
mcq(n, "Comment obtenir le Singleton ?", ["new Connexion()", "Connexion.getInstance()", "Connexion.INSTANCE.clone()", "super()"], 1,
    "Méthode statique d'accès.")
mcq(n, "Ce qui caractérise la Fabrique simple :", ["Une liste d'observateurs", "Un algorithme fixe dont seul le new est délégué aux sous-classes",
    "Un objet qui en enveloppe un autre", "Un parcours"], 1, "La sous-classe choisit le produit.")
mcq(n, "Dans PizzaFactory, pourquoi `factoryMethod` est-elle protected ?", ["Pour l'appeler de partout", "Elle ne sert qu'à l'algorithme et aux sous-classes",
    "C'est obligatoire en Java", "Pour la rendre statique"], 1, "Le client appelle preparer(), pas factoryMethod().")
mcq(n, "Quels principes la Fabrique simple aide-t-elle à respecter ?", ["SRP et ISP", "DIP et OCP", "LSP seul", "Aucun"], 1,
    "Le code commun ne dépend pas des produits concrets ; un produit en plus = une classe en plus.")


# 5 ─────────────────────────────────────────── Patrons de structure
n = lesson("qual-structure", "Patrons de structure", [
    sec("Adaptateur",
        "Fait correspondre **une classe existante** à une interface qu'elle n'implémente pas : "
        "l'adaptateur implémente la cible et **délègue**. (Prise française → anglaise.)"),
    sec("Façade",
        "Une interface **simple** devant un **sous-système complexe** de plusieurs classes. "
        "Réduit le couplage client ↔ sous-système. Adaptateur : *une* classe vers *une* "
        "interface ; Façade : simplifier l'accès à *plusieurs* classes."),
    sec("Composite",
        "Traiter **pareil une feuille et un groupe**, dans un arbre. Les composés délèguent "
        "**récursivement** à leurs enfants. Exemples : DOM, expressions, formules logiques.",
        code="public class Multiplication implements Expr {\n    private final Expr a, b;\n"
             "    public int calculer() { return a.calculer() * b.calculer(); }\n"
             "    public String notationInfixe() {\n        return \"(\" + a.notationInfixe() + \" x \" + b.notationInfixe() + \")\";\n    }\n}"),
    sec("Proxy",
        "Un **remplaçant** qui **contrôle l'accès** à l'objet réel : création différée, droits, "
        "verrous. Même interface que l'objet réel."),
    sec("Décorateur",
        "Ajoute **dynamiquement** des responsabilités en **empilant** des enveloppes. Le "
        "décorateur abstrait hérite du composant et **en contient un** ; par défaut il délègue.\n\n"
        "**Le plus extérieur s'exécute en premier** : `new B(new A(inter))` teste B, puis A, puis "
        "inter. Évite une sous-classe par combinaison (OCP). Java : `new BufferedReader(new InputStreamReader(...))`.",
        code="Pizza p = new AvecSuppPoivron(new AvecSuppFromage(new Margherita()));\n"
             "p.preparer();   // margherita, puis fromage, puis poivron"),
])
mcq(n, "Tu dois utiliser une classe de bibliothèque `AncienLogger` là où ton code attend l'interface `Journal`. Patron ?",
    ["Façade", "Adaptateur", "Composite", "Singleton"], 1, "Une classe existante vers une interface attendue.")
mcq(n, "Une classe `Commande` offre `passer()` qui appelle Stock, Paiement, Livraison et Mail. Patron ?",
    ["Façade", "Proxy", "Décorateur", "Itérateur"], 0, "Simplifie l'accès à un sous-système.")
mcq(n, "`new Neg(new Et(new Prop(true), new Prop(false))).valeur()` : patron et résultat ?",
    ["Décorateur, false", "Composite, true", "Composite, false", "Proxy, true"], 1, "Et donne false, Neg l'inverse.")
mcq(n, "Que renvoie `notationInfixe()` pour `new Multiplication(new Constante(2), new Addition(new Constante(3), new Constante(4)))` ?",
    ["2 x 3 + 4", "(2 x (3 + 4))", "((2 x 3) + 4)", "(2 x 3 + 4)"], 1, "Parenthèses autour de chaque opération, x pour multiplier.")
mcq(n, "Charger une image lourde seulement quand on l'affiche :", ["Proxy", "Façade", "Composite", "Fabrique"], 0, "Création différée par un remplaçant.")
mcq(n, "Ajouter fromage et poivron à n'importe quelle pizza, dans n'importe quel ordre :", ["Héritage AvecFromageEtPoivron", "Décorateur",
    "Singleton", "Adaptateur"], 1, "Empiler des suppléments à l'exécution.")
mcq(n, "`new B(new A(inter))` avec des décorateurs de blocage : lequel cherche en premier ?", ["A", "B", "inter", "Ça dépend du plateau"], 1,
    "Le décorateur le plus extérieur passe en premier.")
mcq(n, "Différence Proxy / Décorateur ?", ["Aucune", "Proxy contrôle l'accès, Décorateur ajoute des fonctionnalités et s'empile",
    "Proxy s'empile, Décorateur non", "Proxy est de création"], 1, "Structures proches, intentions différentes.")
tf(n, "Dans un Composite, une feuille et un composé implémentent la même interface.", True, "C'est ce qui permet au client de les traiter pareil.")


# 6 ─────────────────────────────────────────── Patrons de comportement
n = lesson("qual-comportement", "Patrons de comportement", [
    sec("Stratégie",
        "Une famille d'algorithmes **interchangeables** : interface `Strategie`, plusieurs "
        "implémentations, et un composant qui en garde une (changeable par `setStrategie`). "
        "Plus de `if`/`switch` pour choisir l'algorithme (OCP, DIP)."),
    sec("Observateur",
        "Dépendance **1-n** : les observateurs **s'abonnent**, l'observé les **notifie** à chaque "
        "changement. Exemple : un tableur qui met à jour graphiques et cellules.\n\n"
        "En Java, `Observer`/`Observable` sont dépréciés : `PropertyChangeSupport` + "
        "`PropertyChangeListener`, ou une version maison comme dans le TP Hex.",
        code="public void notifierObservateurs() {\n    for (ObservateurStrategieIA o : observateurs) o.notifier(this);\n}"),
    sec("Itérateur",
        "Parcourir une collection **sans révéler sa structure**. En Java : la classe implémente "
        "`Iterable<T>` (`iterator()`) et une **2ᵉ classe** (souvent interne) implémente "
        "`Iterator<T>` (`hasNext()`, `next()` qui renvoie l'élément courant **et avance**). On "
        "gagne la boucle foreach.",
        code="public class Grille implements Iterable<Coords> {\n    public Iterator<Coords> iterator() { return new IterateurGrille(taille); }\n}\n\n"
             "for (Coords c : new Grille(taille)) { ... }"),
])
mcq(n, "Changer à l'exécution la façon dont un bot choisit sa case, sans switch :", ["Stratégie", "Singleton", "Façade", "Composite"], 0,
    "Algorithmes interchangeables.")
mcq(n, "Prévenir l'IHM et le Gestionnaire chaque fois qu'une stratégie joue :", ["Observateur", "Itérateur", "Proxy", "Fabrique"], 0,
    "Dépendance 1-n avec notification.")
mcq(n, "Pour pouvoir écrire `for (Integer u : new Syracuse(41))`, Syracuse doit implémenter…", ["Iterator<Integer>", "Iterable<Integer>",
    "Comparable<Integer>", "Collection<Integer>"], 1, "Iterable fournit iterator(), utilisé par le foreach.")
mcq(n, "Que doit faire `next()` d'un itérateur ?", ["Renvoyer true s'il reste des éléments", "Renvoyer l'élément courant et avancer",
    "Revenir au début", "Supprimer l'élément"], 1, "hasNext() teste, next() renvoie et avance.")
mcq(n, "Que signifie « cela implique la création d'une autre classe » dans le sujet de l'Itérateur ?",
    ["Une sous-classe de Syracuse", "La classe de l'itérateur (Iterator)", "Une interface Syracuse", "Un test JUnit"], 1,
    "L'agrégat et son itérateur sont deux classes.")
mcq(n, "Quelle API Java remplace `Observer`/`Observable`, dépréciés ?", ["EventBus", "PropertyChangeSupport / PropertyChangeListener", "Thread", "Iterator"], 1,
    "firePropertyChange notifie les listeners.")
mcq(n, "Le Gestionnaire compte les activations de chaque stratégie. Quelle ligne ?", ["statistiques.put(nom, 1)",
    "statistiques.merge(source.getNom(), 1, Integer::sum)", "statistiques.add(nom)", "statistiques.get(nom)++"], 1,
    "merge ajoute 1 à la valeur existante, ou crée 1.")
tf(n, "Avec la Stratégie, le composant dépend de l'interface Strategie, pas des implémentations concrètes.", True, "Application du DIP.")


# 7 ─────────────────────────────────────────── TP noté : méthode
n = lesson("qual-tpnote", "TP noté patrons : méthode", [
    sec("Le format (annale 2025)",
        "1 h sur machine, 2 parties de 10 points. On importe un squelette, on code, on dépose "
        "`nom_prenom.zip`. Les questions (*) se répondent **en commentaire** : **nom du patron + "
        "une ligne de justification** (quelle classe joue quel rôle)."),
    sec("La démarche",
        "Lire la classe `DemoXxx` et la **sortie attendue** en commentaire, coder, lancer, "
        "comparer. Le sujet peut changer d'une année à l'autre : réviser **tous** les patrons."),
    sec("Annale : Syracuse et expressions",
        "**Syracuse** (Itérateur) : de u₀ jusqu'à 1 inclus ; u/2 si pair, 3u + 1 sinon.\n\n"
        "**Expressions** (Composite) : `Constante` feuille, `Addition` et `Multiplication` composés.\n\n"
        "**FExpr** (Adaptateur, voire Façade) : `ajouter(v)` fait "
        "`expression = new Addition(expression, new Constante(v))`, `auCarre()` fait "
        "`new Multiplication(expression, expression)`."),
])
mcq(n, "Suite de Syracuse depuis 6 :", ["6 3 10 5 16 8 4 2 1", "6 3 1", "6 12 6 3", "6 3 9 4 2 1"], 0, "6/2 = 3, 3×3+1 = 10, 10/2 = 5, 16, 8, 4, 2, 1.")
mcq(n, "Comment répondre à une question (*) « quel patron ? »", ["Juste le nom", "Le nom et une ligne : quelle classe joue quel rôle",
    "Un diagramme UML complet", "Rien, c'est facultatif"], 1, "Justifier en une ligne.")
mcq(n, "FExpr part de `new Constante(0)`, puis `ajouter(3)`, puis `auCarre()`. `valeur()` ?", ["3", "9", "6", "0"], 1,
    "0 + 3 = 3, puis 3 × 3.")
mcq(n, "Avant de coder, que lire en premier ?", ["La Javadoc de Java", "La classe Demo et la sortie attendue", "Le corrigé", "Le build.gradle"], 1,
    "Elle dit exactement ce qui doit s'afficher.")
order(n, "Écris l'itérateur de Syracuse (méthodes clés).",
      ["private class IterSyracuse implements Iterator<Integer> {", "    private int u = depart; private boolean fini = false;",
       "    public boolean hasNext() { return !fini; }", "    public Integer next() { int courant = u;",
       "        if (u == 1) fini = true; else u = (u % 2 == 0) ? u / 2 : 3 * u + 1;", "        return courant; }", "}"],
      "Mémoriser la valeur courante, calculer la suivante, s'arrêter après avoir renvoyé 1.")


import pratique_r304  # noqa: E402

pratique_r304.add(K)
import production  # noqa: E402

production.r304(K)
import cas  # noqa: E402

cas.r304(K)
K.write(keep_legacy=True)
