"""R3.02 Développement efficace (Java) : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault, reformulées. Lancer depuis la racine :
    python3 tool/content/r302_java.py
"""

from kit import Kit, sec

K = Kit("R3.02", "Développement efficace", "#0EA5E9")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ────────────────────────────────────────── Classe, constructeur, this
n = lesson("java-classe", "Classe, constructeur et this", [
    sec("Deux sortes de classes",
        "Une classe **« vraie »** (`String`, `Point`) définit un type : on crée des objets avec "
        "`new`. Une classe **utilitaire** (`Math`) ne s'instancie pas : elle regroupe des "
        "méthodes `static` qu'on appelle par `NomClasse.methode()`."),
    sec("Constructeur",
        "Même nom que la classe, **aucun type de retour** (même pas `void`). Il initialise les "
        "attributs au `new`. Une classe peut en avoir plusieurs (surdéfinition).\n\n"
        "**`this`** désigne l'objet courant. Il est **obligatoire** quand un paramètre a le même "
        "nom qu'un attribut.",
        code="public class Point {\n    private int x, y;\n\n    public Point(int x, int y) {\n"
             "        this.x = x;\n        this.y = y;\n    }\n\n"
             "    public static double distance(Point a, Point b) {\n"
             "        return Math.hypot(a.x - b.x, a.y - b.y);\n    }\n}"),
    sec("static et comparaison",
        "Une méthode `static` appartient à la classe, pas à un objet : pas de `this` dedans.\n\n"
        "Sur des objets, **`==` compare les références** (même objet en mémoire), "
        "**`equals` compare les valeurs**."),
])
mcq(n, "Quel est le type de retour d'un constructeur ?", ["void", "Le nom de la classe", "Aucun", "Object"], 2,
    "Écrire void en fait une méthode ordinaire, plus un constructeur.")
mcq(n, "Que fait `x = x;` dans ce constructeur ?", ["Initialise l'attribut x", "Rien d'utile : le paramètre est affecté à lui-même",
    "Erreur de compilation", "Appelle le constructeur parent"], 1, "Il faut this.x = x;",
    code="public Point(int x, int y) {\n    x = x;\n    this.y = y;\n}")
mcq(n, "`new Point(1, 2) == new Point(1, 2)` vaut…", ["true", "false", "Erreur", "Ça dépend de equals"], 1,
    "== compare les références : deux new font deux objets.")
mcq(n, "Comment appeler la méthode statique `distance` ?", ["new Point().distance(a, b)", "Point.distance(a, b)",
    "this.distance(a, b)", "distance.Point(a, b)"], 1, "Une méthode static s'appelle sur la classe.")
mcq(n, "Laquelle est une classe utilitaire ?", ["String", "ArrayList", "Math", "Point"], 2, "On ne crée jamais d'objet Math.")
tf(n, "On peut utiliser `this` dans une méthode `static`.", False, "Il n'y a pas d'objet courant dans une méthode static.")


# 2 ──────────────────────────────────────────── Héritage
n = lesson("java-heritage", "Héritage", [
    sec("extends",
        "`class B extends A` : B récupère attributs et méthodes de A. **Une seule classe mère** "
        "en Java (pas d'héritage multiple). B n'accède pas aux membres **`private`** de A : "
        "elle passe par les accesseurs (ou A les met en `protected`)."),
    sec("super",
        "`super(...)` appelle le constructeur parent : **première instruction** du constructeur. "
        "Si on ne l'écrit pas, Java insère `super()` tout seul (erreur si A n'a pas de "
        "constructeur sans paramètre).\n\n"
        "`super.methode()` appelle la version parente, n'importe où dans la méthode.",
        code="public class PointNom extends Point {\n    private char nom;\n\n"
             "    public PointNom(char nom, int x, int y) {\n        super(x, y);\n        this.nom = nom;\n    }\n\n"
             "    @Override\n    public void afficher() {\n        System.out.print(nom + \" \");\n"
             "        super.afficher();\n    }\n}"),
    sec("Surdéfinition ou redéfinition ?",
        "**Surdéfinition** (overloading) : même nom, **paramètres différents**.\n\n"
        "**Redéfinition** (overriding) : même signature dans la classe fille. Retour identique ou "
        "d'un sous-type (covariance), droit d'accès **jamais réduit**, pas de nouvelle exception "
        "vérifiée dans `throws`. Une méthode `static` ne se redéfinit pas."),
])
mcq(n, "Où doit se trouver `super(x, y)` ?", ["N'importe où dans le constructeur", "En première instruction du constructeur",
    "En dernière instruction", "Dans une méthode"], 1, "Le parent est construit avant l'enfant.")
mcq(n, "Combien de classes mères peut avoir une classe Java ?", ["0", "1 au plus", "2", "Autant qu'on veut"], 1,
    "Pas d'héritage multiple de classes (les interfaces, si).")
mcq(n, "Dans PointNom, peut-on lire directement l'attribut `private int x` de Point ?", ["Oui", "Non, il faut un accesseur (ou protected)",
    "Oui avec this.x", "Oui avec super.x"], 1, "private reste privé à la classe qui le déclare.")
mcq(n, "`afficher()` dans Point et `afficher(String prefixe)` dans PointNom, c'est…", ["une redéfinition", "une surdéfinition",
    "une erreur", "du polymorphisme"], 1, "Paramètres différents : surdéfinition.")
mcq(n, "Méthode `public void afficher()` dans Point. Laquelle est une redéfinition **refusée** ?",
    ["public void afficher() dans PointNom", "protected void afficher() dans PointNom", "public void afficher(int n)", "@Override public void afficher()"], 1,
    "On ne peut pas réduire le droit d'accès (public → protected).")
mcq(n, "Que se passe-t-il si on écrit `afficher()` au lieu de `super.afficher()` dans la redéfinition ?",
    ["Pareil", "Appel récursif infini", "Erreur de compilation", "Appelle Object.afficher()"], 1, "La méthode se rappelle elle-même.")
order(n, "Écris le constructeur de PointNom.",
      ["public PointNom(char nom, int x, int y) {", "    super(x, y);", "    this.nom = nom;", "}"],
      "super en premier, puis ses propres attributs.")
tf(n, "`@Override` fait vérifier au compilateur qu'on redéfinit bien une méthode existante.", True,
   "Une faute de frappe dans le nom devient une erreur au lieu d'une nouvelle méthode.")


# 3 ─────────────────────────────────────── Polymorphisme
n = lesson("java-poly", "Polymorphisme", [
    sec("Liaison dynamique",
        "Une variable d'un type de base peut référencer un objet d'une classe dérivée. La méthode "
        "exécutée est choisie **à l'exécution**, selon le type **réel** de l'objet.",
        code="Point p = new PointNom('A', 4, 10);\np.afficher();   // afficher() de PointNom\n\n"
             "Point[] tab = { new Point(1, 2), new PointNom('B', 3, 4) };\nfor (Point q : tab) q.afficher();"),
    sec("Le compilateur regarde le type déclaré",
        "`p.renommer('I')` ne compile pas si `renommer` n'existe que dans PointNom, même si p "
        "référence un PointNom. `PointNom pn = new Point(1, 2);` est interdit."),
    sec("Cast et instanceof",
        "`(PointNom) p` compile, mais lève **`ClassCastException`** si p n'est pas un PointNom. "
        "On teste avant avec **`instanceof`** (faux si p vaut null). Tester la classe la plus "
        "spécialisée en premier.",
        code="if (p instanceof PointNom) {\n    PointNom pn = (PointNom) p;\n    pn.renommer('I');\n}"),
])
mcq(n, "Quelle méthode est appelée ?", ["afficher() de Point", "afficher() de PointNom", "Erreur", "Les deux"], 1,
    "Liaison dynamique : c'est le type réel qui compte.", code="Point p = new PointNom('A', 4, 10);\np.afficher();")
mcq(n, "`renommer` n'existe que dans PointNom. Que donne ce code ?", ["Ça marche", "Erreur de compilation",
    "ClassCastException", "NullPointerException"], 1, "Le compilateur ne connaît que le type déclaré Point.",
    code="Point p = new PointNom('A', 4, 10);\np.renommer('I');")
mcq(n, "Que donne ce code à l'exécution ?", ["Rien de spécial", "ClassCastException", "Erreur de compilation", "pn vaut null"], 1,
    "Le cast compile mais l'objet réel n'est pas un PointNom.", code="Point p = new Point(1, 2);\nPointNom pn = (PointNom) p;")
mcq(n, "Que vaut `p instanceof PointNom` si p vaut null ?", ["true", "false", "NullPointerException", "Erreur de compilation"], 1,
    "instanceof ne plante jamais sur null.")
mcq(n, "`class C extends B`, `class B extends A`. Dans quel ordre tester les instanceof ?",
    ["A, B, C", "C, B, A", "B, A, C", "Peu importe"], 1, "Un C est aussi un B et un A : tester A d'abord capte tout.")
tf(n, "`PointNom pn = new Point(1, 2);` compile.", False, "Un Point n'est pas forcément un PointNom.")


# 4 ─────────────────────────────────── Généricité et enveloppes
n = lesson("java-generic", "Généricité et classes enveloppes", [
    sec("Classe générique",
        "Une classe paramétrée par un type `<T>` fonctionne pour tout type d'objet. Le "
        "compilateur vérifie les types : moins d'erreurs à l'exécution.",
        code="public class Paire<T> {\n    private T x, y;\n    public Paire(T x, T y) { this.x = x; this.y = y; }\n"
             "    public T getX() { return x; }\n}\n\nPaire<Integer> p = new Paire<>(5, 10);\n"
             "PaireBis<String, Integer> q = new PaireBis<>(\"âge\", 20);"),
    sec("Seulement des classes",
        "Le type effectif est **toujours une classe** : `Paire<int>` ne compile pas, on écrit "
        "`Paire<Integer>`. D'où les **classes enveloppes** : `Integer`, `Double`, `Character`, "
        "`Boolean`… (finales ; les numériques héritent de `Number`)."),
    sec("Autoboxing",
        "`Integer e = 12;` emballe, `int n = e;` déballe, automatiquement. Attention : "
        "**`e1 == e2` compare les adresses**, `e1.equals(e2)` compare les valeurs."),
    sec("Méthode générique et tableau générique",
        "Une méthode statique déclare son type avant le retour. On ne peut pas écrire "
        "`new T[n]` : on crée un tableau d'`Object` et on caste.",
        code="public static <T> boolean memeCapacite(PileGen<T> a, PileGen<T> b) { ... }\n\n"
             "element = (T[]) new Object[capacite];"),
])
mcq(n, "Laquelle compile ?", ["Paire<int> p;", "Paire<Integer> p;", "Paire<double> p;", "Paire<boolean> p;"], 1,
    "Le paramètre de type doit être une classe.")
mcq(n, "Pour comparer les valeurs de deux `Integer` :", ["a == b", "a.equals(b)", "a = b", "a.compare(b)"], 1,
    "== compare les références des objets.")
mcq(n, "`Integer e = 12;` s'appelle…", ["un cast", "l'autoboxing (emballage)", "une surdéfinition", "une erreur"], 1,
    "Java crée l'objet Integer tout seul.")
mcq(n, "Comment créer le tableau interne d'une pile générique ?", ["new T[capacite]", "(T[]) new Object[capacite]",
    "new Object<T>[capacite]", "T.newArray(capacite)"], 1, "new T[] est interdit en Java.")
mcq(n, "Où se place `<T>` dans une méthode statique générique ?", ["Après le nom", "Entre static et le type de retour",
    "Après les paramètres", "Nulle part"], 1, "public static <T> boolean memeCapacite(...)")
mcq(n, "Quel est l'intérêt principal de la généricité ?", ["Accélérer le code", "Un seul code pour tous les types, vérifié à la compilation",
    "Éviter les classes", "Remplacer l'héritage"], 1, "Pile, ensemble, tri… écrits une fois.")
tf(n, "On peut hériter de la classe `Integer`.", False, "Les classes enveloppes sont final.")


# 5 ─────────────────────────────────── Structures de données et listes
n = lesson("java-listes", "Collections et listes", [
    sec("Les grandes familles",
        "Structures **linéaires** (liste, pile, file, deque, ensemble), **arbres**, **graphes**, "
        "**tables associatives**. En Java : les **Collections**, qui implémentent presque toutes "
        "`Collection<E>` : `add`, `remove`, `size`, `isEmpty`, `contains`, `clear`, `addAll`."),
    sec("Collection ou Collections ?",
        "`Collection` est l'**interface**. `Collections` (avec un s) est la **classe utilitaire** "
        "des algorithmes : `sort`, `reverse`, `shuffle`, `max`, `min`, `swap`, `rotate`."),
    sec("ArrayList ou LinkedList ?",
        "**ArrayList** : contiguë comme un tableau ; **`get(i)` rapide**, mais insérer/supprimer "
        "au milieu oblige à décaler.\n\n"
        "**LinkedList** : doublement chaînée ; **insérer/supprimer rapide** à une position "
        "atteinte, mais accès par rang lent. Méthodes en plus : `addFirst`, `removeLast`, `getFirst`…"),
])
mcq(n, "Accès fréquent au i-ème élément : quelle liste ?", ["LinkedList", "ArrayList", "HashSet", "TreeSet"], 1,
    "ArrayList accède par rang en temps constant.")
mcq(n, "Beaucoup d'ajouts et suppressions en tête de liste : quelle liste ?", ["ArrayList", "LinkedList", "Un tableau", "HashMap"], 1,
    "LinkedList n'a rien à décaler.")
mcq(n, "Quelle ligne trie une liste ?", ["Collection.sort(liste)", "Collections.sort(liste)", "liste.sorted()", "Arrays.sort(liste)"], 1,
    "Les algorithmes sont dans la classe Collections.")
mcq(n, "Que fait `Collections.shuffle(liste)` ?", ["Trie", "Mélange aléatoirement", "Inverse", "Vide"], 1, "Utile pour un quiz.")
mcq(n, "Quelle méthode n'existe que dans LinkedList (pas dans List) ?", ["get(i)", "addFirst(e)", "remove(i)", "indexOf(e)"], 1,
    "LinkedList implémente aussi Deque.")
tf(n, "`new ArrayList<>(autreListe)` crée une liste initialisée avec les éléments de autreListe.", True,
   "Constructeur par copie, commun aux collections.")


# 6 ─────────────────────────────────── Piles et files
n = lesson("java-pile", "Piles et files", [
    sec("LIFO et FIFO",
        "**Pile** (LIFO) : le dernier entré sort le premier (pile d'assiettes, annuler). "
        "**File** (FIFO) : le premier entré sort le premier (file d'attente). Un **Deque** "
        "peut servir des deux façons."),
    sec("Queue : deux familles de méthodes",
        "`offer`, `peek`, `poll` renvoient une **valeur spéciale** (false, null). `add`, "
        "`element`, `remove` lèvent une **exception**. `peek` lit la tête sans la retirer, "
        "`poll` la retire."),
    sec("TP : PileGen<T>",
        "Tableau `T[] element` + entier `taille`. Sommet à `taille - 1`. Vide : `taille == 0`. "
        "Capacité ≤ 0 : `IllegalArgumentException`. Opération impossible (pile pleine ou vide) : "
        "`IllegalStateException`.",
        code="public PileGen<T> depiler() {\n    if (estVide()) throw new IllegalStateException(\"La pile est vide.\");\n"
             "    element[taille - 1] = null;   // libère l'objet\n    taille--;\n    return this;\n}"),
])
mcq(n, "On empile 1, 2, 3 puis on dépile une fois. Sommet ?", ["1", "2", "3", "Pile vide"], 1, "3 est sorti, 2 est au sommet.")
mcq(n, "On enfile 1, 2, 3 puis `poll()`. Que renvoie-t-il ?", ["1", "3", "2", "null"], 0, "FIFO : le premier entré sort.")
mcq(n, "`poll()` sur une file vide :", ["lève une exception", "renvoie null", "renvoie 0", "bloque"], 1,
    "remove() lèverait une exception.")
mcq(n, "Différence entre `peek()` et `poll()` ?", ["Aucune", "peek lit sans retirer, poll retire", "peek retire, poll lit", "peek est pour les piles"], 1,
    "peek = jeter un œil.")
mcq(n, "Dans PileGen, quelle exception pour `depiler()` sur une pile vide ?", ["IllegalArgumentException", "IllegalStateException",
    "NullPointerException", "ArrayIndexOutOfBoundsException"], 1, "L'état de l'objet rend l'opération impossible.")
mcq(n, "Et pour `new PileGen<>(0)` ?", ["IllegalArgumentException", "IllegalStateException", "Aucune", "ArithmeticException"], 0,
    "C'est le paramètre qui est invalide.")
mcq(n, "Pourquoi `element[taille - 1] = null;` en dépilant ?", ["Obligatoire pour compiler", "Pour que le ramasse-miettes libère l'objet",
    "Pour trier", "Pour vider la pile"], 1, "Sinon le tableau garde une référence inutile.")
mcq(n, "Pourquoi `empiler` renvoie `this` ?", ["Obligatoire", "Pour enchaîner : p.empiler(1).empiler(2)", "Pour copier la pile", "Pour l'affichage"], 1,
    "Style « fluent ».")
order(n, "Écris `empiler` de la pile générique.",
      ["public PileGen<T> empiler(T valeur) {", "    if (estPleine()) throw new IllegalStateException(\"La pile est pleine.\");",
       "    element[taille] = valeur;", "    taille++;", "    return this;", "}"],
      "Vérifier, ranger au sommet, augmenter la taille, renvoyer this.")


# 7 ─────────────────────────────────── Ensembles et tables de hachage
n = lesson("java-hash", "Ensembles et tables de hachage", [
    sec("Table de hachage",
        "L'indice est **calculé à partir de la clé** par une fonction de hachage. Recherche en "
        "**temps constant** (indépendant du nombre d'éléments), mais **aucun ordre**. Deux "
        "clés qui tombent au même endroit : **collision**.",
        code="int h = 0;\nfor (char c : s.toCharArray()) h = 31 * h + c;   // 31 est premier\n"
             "return Math.abs(h) % TAILLE;                   // abs : débordement possible"),
    sec("Bonne fonction, bonne taille",
        "Elle **répartit uniformément** et se calcule vite ; il n'en existe pas d'universelle. "
        "Taille un peu plus grande que le nombre d'éléments : le **taux de remplissage** n/m "
        "influe sur les collisions."),
    sec("HashSet ou TreeSet ?",
        "Pas de doublons dans les deux. **HashSet** : table de hachage, aucun ordre, la classe "
        "doit redéfinir **`equals` et `hashCode`** de façon cohérente. **TreeSet** : arbre, "
        "éléments **triés**, la classe implémente **`Comparable`** (`compareTo`)."),
    sec("HashMap",
        "Associe une clé unique à une valeur : `put` (ajoute ou remplace), `get` (null si "
        "absente), `containsKey`, `remove`. Parcours : `keySet()`, `values()`, `entrySet()`. "
        "Clés triées : `TreeMap`.",
        code="Map<String, List<Integer>> index = new HashMap<>();\n"
             "index.computeIfAbsent(mot, k -> new ArrayList<>()).add(numLigne);"),
])
mcq(n, "Tu ranges des objets `Pays` dans un HashSet, mais les doublons ne sont pas détectés. Cause ?",
    ["Pays n'implémente pas Comparable", "equals et hashCode ne sont pas redéfinis (ou incohérents)", "HashSet accepte les doublons", "Il faut un TreeSet"], 1,
    "HashSet s'appuie sur hashCode puis equals.")
mcq(n, "Pour un TreeSet<Pays>, Pays doit…", ["redéfinir hashCode", "implémenter Comparable", "être final", "avoir un constructeur vide"], 1,
    "L'arbre range selon compareTo.")
mcq(n, "Tu veux les éléments triés à l'affichage :", ["HashSet", "TreeSet", "HashMap", "LinkedList"], 1, "TreeSet garde l'ordre de compareTo.")
mcq(n, "Qu'est-ce qu'une collision ?", ["Deux clés identiques", "Deux clés différentes qui donnent la même place",
    "Une table pleine", "Un hashCode négatif"], 1, "Inévitable, il faut la gérer.")
mcq(n, "Pourquoi `Math.abs(h)` avant `% TAILLE` ?", ["Pour arrondir", "h peut devenir négatif par débordement", "Pour trier", "Pour éviter les collisions"], 1,
    "Un indice négatif ferait planter l'accès au tableau.")
mcq(n, "`map.get(\"absente\")` sur une HashMap :", ["lève une exception", "renvoie null", "renvoie 0", "ajoute la clé"], 1,
    "containsKey permet de distinguer « absente » de « valeur null ».")
mcq(n, "`put` avec une clé déjà présente :", ["lève une exception", "remplace l'ancienne valeur", "ajoute un doublon", "ne fait rien"], 1,
    "Une clé est unique.")
mcq(n, "Le coût d'une recherche dans une table de hachage bien dimensionnée :", ["proportionnel à n", "constant", "logarithmique", "quadratique"], 1,
    "On calcule directement la place.")
tf(n, "L'adressage direct (la clé sert d'indice) convient pour des numéros INSEE à 13 chiffres.", False,
   "Il faudrait un tableau de 10^13 cases : on hache.")


# 8 ─────────────────────────────────── Récursivité et arbres
n = lesson("java-arbres", "Récursivité et arbres", [
    sec("Récursivité",
        "Une fonction qui s'appelle elle-même. **Cas terminal obligatoire**, et les paramètres "
        "doivent s'en rapprocher à chaque appel. Chaque appel **empile** paramètres et "
        "variables locales : plus lent et plus gourmand qu'une boucle.",
        code="private static double facto(int n) {\n    if (n == 0) return 1;      // cas terminal\n"
             "    return n * facto(n - 1);   // cas général\n}"),
    sec("Méthode enveloppe",
        "Une méthode publique **non récursive** vérifie les paramètres **une fois**, puis appelle "
        "la méthode récursive `private`."),
    sec("Vocabulaire des arbres",
        "**Racine** : nœud unique sans parent. **Feuille** : nœud sans fils. **Niveau** : 1 pour "
        "la racine, +1 par génération. **Hauteur** : niveau le plus élevé. **Degré** : nombre "
        "de fils. **Arbre binaire** : au plus 2 fils, gauche et droit."),
    sec("ABR et parcours",
        "**Arbre binaire de recherche** : à gauche les plus petits, à droite les plus grands. "
        "Recherche en un coût proportionnel à la **hauteur**.\n\n"
        "Parcours **préfixe** (nœud, G, D), **infixe** (G, nœud, D : **trié** sur un ABR), "
        "**postfixe** (G, D, nœud). `TreeSet`/`TreeMap` reposent sur un ABR équilibré.",
        code="boolean estPresente(Noeud n, int v) {\n    if (n == null) return false;\n"
             "    if (v == n.valeur) return true;\n"
             "    return v < n.valeur ? estPresente(n.gauche, v) : estPresente(n.droit, v);\n}"),
])
mcq(n, "Que manque-t-il à cette fonction ?", ["Un return", "Un cas terminal : elle ne s'arrête jamais", "Un paramètre", "Rien"], 1,
    "Sans cas d'arrêt, la pile d'appels déborde (StackOverflowError).",
    code="int somme(int n) {\n    return n + somme(n - 1);\n}")
mcq(n, "Que vaut `facto(4)` ?", ["10", "24", "16", "4"], 1, "4 × 3 × 2 × 1.")
mcq(n, "Pourquoi une méthode enveloppe ?", ["Pour rendre la méthode récursive", "Pour vérifier les paramètres une seule fois",
    "Pour accélérer les boucles", "Pour la généricité"], 1, "Le test n'est pas refait à chaque appel récursif.")
mcq(n, "Parcours infixe d'un ABR contenant 8, 3, 10, 1, 6 :", ["8 3 1 6 10", "1 3 6 8 10", "1 6 3 10 8", "10 8 6 3 1"], 1,
    "L'infixe d'un ABR donne les valeurs triées.")
mcq(n, "Parcours préfixe de l'arbre racine 8, fils gauche 3, fils droit 10 :", ["3 8 10", "8 3 10", "3 10 8", "10 3 8"], 1,
    "Nœud, puis gauche, puis droite.")
mcq(n, "Un nœud sans fils s'appelle…", ["une racine", "une feuille", "un degré", "un niveau"], 1, "Les feuilles sont en bas.")
mcq(n, "Le coût d'une recherche dans un ABR dépend…", ["du nombre de feuilles", "de la hauteur de l'arbre", "de la racine", "du degré maximal"], 1,
    "D'où l'intérêt d'un arbre équilibré.")
mcq(n, "Dans un ABR, où insérer 5 si la racine vaut 8 et son fils gauche 3 (sans fils) ?",
    ["Fils gauche de 3", "Fils droit de 3", "Fils droit de 8", "Nouvelle racine"], 1, "5 < 8 → gauche ; 5 > 3 → droite.")
order(n, "Écris l'insertion récursive dans un ABR.",
      ["Noeud inserer(Noeud n, int v) {", "    if (n == null) return new Noeud(v);",
       "    if (v < n.valeur) n.gauche = inserer(n.gauche, v);", "    else n.droit = inserer(n.droit, v);",
       "    return n;", "}"],
      "Cas terminal (place vide), puis descente à gauche ou à droite.")


# 9 ─────────────────────────────────── Matrice creuse
n = lesson("java-matrice", "Matrice creuse", [
    sec("L'idée",
        "Une matrice qui contient surtout des 0 : on ne stocke que les **coefficients non nuls** "
        "(ligne, colonne, valeur) dans une `ArrayList<Coefficient>`. Liste vide = matrice nulle. "
        "Lignes et colonnes numérotées **à partir de 1**."),
    sec("getValeur",
        "Hors bornes : `IllegalArgumentException`. On cherche le coefficient dans la liste ; "
        "absent = **0.0**.",
        code="for (Coefficient c : listeCoefficient) {\n    if (c.estSitue(ligne, colonne)) return c.getValeur();\n}\nreturn 0.0;"),
    sec("setValeur : 4 cas",
        "Absent + 0 : rien. Absent + valeur : **ajouter**. Présent + 0 : **supprimer** de la "
        "liste. Présent + valeur : **modifier**. Oublier le 3e cas laisse des zéros stockés.\n\n"
        "Opérations : multiplier par un facteur (0 → vider la liste), additionner (même taille), "
        "produit (colonnes de A = lignes de B)."),
])
mcq(n, "On met à 0 un coefficient qui existe dans la liste. Que faire ?", ["Le laisser à 0", "Le supprimer de la liste",
    "Lever une exception", "Ajouter un nouveau coefficient"], 1, "Sinon la matrice stocke des zéros.")
mcq(n, "`getValeur(2, 3)` alors qu'aucun coefficient n'est en (2, 3) :", ["null", "0.0", "IllegalArgumentException", "-1"], 1,
    "Absent de la liste = coefficient nul.")
mcq(n, "`getValeur(0, 1)` :", ["0.0", "IllegalArgumentException", "La première valeur", "null"], 1, "Les indices commencent à 1.")
mcq(n, "Produit A × B possible si…", ["A et B ont la même taille", "colonnes de A = lignes de B", "lignes de A = lignes de B", "toujours"], 1,
    "Règle du produit matriciel.")
mcq(n, "Multiplier la matrice par 0 :", ["Mettre chaque valeur à 0", "Vider la liste", "Lever une exception", "Rien"], 1,
    "Plus aucun coefficient non nul.")
tf(n, "Une matrice 5 × 5 avec 3 valeurs non nulles occupe 3 éléments dans la liste.", True, "Au lieu de 25 cases.")


import pratique_r302  # noqa: E402

pratique_r302.add(K)
import production  # noqa: E402

production.r302(K)
import cas  # noqa: E402

cas.r302(K)
import cas2  # noqa: E402

cas2.r302(K)
K.write()
