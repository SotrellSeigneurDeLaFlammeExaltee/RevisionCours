"""Exercices à produire soi-même : rédaction auto-corrigée et code à compléter.

Chaque fonction ajoute les exercices d'une matière ; elle est appelée par le
script de la matière, après ses exercices pratiques et avant ses cas.
"""


def r303(K):
    n = "R3.03 · User stories, backlog et tests d'acceptation"
    K.produce(
        n, "Une médiathèque veut que ses adhérents puissent **réserver un livre déjà emprunté**. "
           "Rédige la user story.",
        "En tant qu'adhérent,\nje veux réserver un livre actuellement emprunté\n"
        "afin de l'obtenir dès son retour.",
        ["Le rôle est un **utilisateur réel** (adhérent), pas « le système »",
         "L'action est **une seule** chose, formulée du point de vue de l'utilisateur",
         "Le **bénéfice** (« afin de… ») dit pourquoi c'est utile",
         "Aucun détail technique (base, écran, bouton)"],
        "Format En tant que / je veux / afin de : le bénéfice est la partie la plus souvent oubliée.")
    K.produce(
        n, "Pour cette US : « En tant qu'adhérent, je veux réserver un livre emprunté afin de "
           "l'obtenir à son retour », écris le scénario Gherkin **nominal**.",
        "Given l'adhérent « Lina » est connecté\nAnd le livre « Dune » est emprunté\n"
        "When Lina réserve « Dune »\nThen la réservation est enregistrée à son nom\n"
        "And elle est 1re dans la file d'attente du livre",
        ["**Given** pose un contexte concret (qui, quel livre, quel état)",
         "**When** contient une seule action de l'utilisateur",
         "**Then** décrit un résultat **observable**, vérifiable",
         "Des valeurs d'exemple précises plutôt que « un livre »"],
        "Given / When / Then, avec des exemples concrets : c'est ce qui rend le test exécutable.")
    K.produce(
        n, "Même US de réservation. Écris un scénario Gherkin de **cas d'erreur**.",
        "Given l'adhérent « Lina » a déjà 3 réservations en cours\nAnd la limite est de 3 réservations\n"
        "When Lina réserve « Dune »\nThen la réservation est refusée\n"
        "And le message « Limite de réservations atteinte » s'affiche",
        ["Le contexte rend l'erreur **inévitable** (limite atteinte, livre disponible…)",
         "Le **Then** dit que l'action est refusée",
         "Le résultat montre ce que voit l'utilisateur (message, état inchangé)"],
        "Une US a plusieurs scénarios : nominal, limites et erreurs.")
    K.produce(
        n, "Écris la **Définition de Fini** d'une équipe (au moins 3 conditions) pour un item du backlog.",
        "- Code relu par un autre membre\n- Tests d'acceptation Given/When/Then passés\n"
        "- Tests unitaires verts, pas de régression\n- Fusionné sur la branche principale",
        ["Les conditions valent pour **toutes** les US, pas pour une seule",
         "Chaque condition est **vérifiable** (oui/non)",
         "Pas de confusion avec les tests d'acceptation d'une US précise"],
        "La DoF est commune à tous les items ; les tests d'acceptation sont propres à une US.")


def r304(K):
    n = "R3.04 · Diagramme de classes UML"
    K.produce(
        n, "Traduis cette classe UML en Java (attributs et signatures, corps vides).",
        "public abstract class Vehicule {\n    private String immat;\n    protected int vitesse;\n\n"
        "    public Vehicule(String immat) { }\n    public abstract int autonomie();\n"
        "    public String getImmat() { return null; }\n}",
        ["Classe `abstract` (nom en italique)", "`-` → `private`, `#` → `protected`",
         "La méthode `autonomie` est `abstract`, sans corps", "Les types sont après les deux-points en UML, avant le nom en Java"],
        "Visibilités + − # ~, italique = abstrait.",
        code="{abstract} Vehicule\n- immat : String\n# vitesse : int\n+ Vehicule(immat : String)\n"
             "+ {abstract} autonomie() : int\n+ getImmat() : String")
    K.produce(
        n, "Traduis en Java : une `Commande` **compose** de 1..* `Ligne` (losange plein côté Commande).",
        "public class Commande {\n    private final List<Ligne> lignes = new ArrayList<>();\n\n"
        "    public void ajouter(String article, int qte) {\n        lignes.add(new Ligne(article, qte));\n    }\n}",
        ["Une **collection** de `Ligne` (multiplicité *)",
         "Les lignes sont **créées par** la commande (composition : elles meurent avec elle)",
         "Pas de `Ligne` reçue toute faite de l'extérieur et partagée"],
        "Composition : le tout crée et possède ses parties. Multiplicité * → collection.")
    K.produce(
        n, "Traduis : `Carre` **réalise** l'interface `Forme` (trait pointillé, triangle vide), "
           "qui déclare `double aire()`.",
        "public interface Forme {\n    double aire();\n}\n\n"
        "public class Carre implements Forme {\n    private final double cote;\n\n"
        "    public Carre(double cote) { this.cote = cote; }\n\n"
        "    @Override\n    public double aire() { return cote * cote; }\n}",
        ["`interface` pour Forme", "`implements` (et non `extends`) pour la réalisation",
         "`aire()` redéfinie avec `@Override`"],
        "Réalisation = implements ; généralisation (trait plein) = extends.")
    K.fill(
        n, "Complète la traduction : un `Joueur` est dans 0..* `Equipe` (agrégation), "
           "une `Equipe` connaît 0..1 `Entraineur`.",
        "public class Equipe {\n    private ___<Joueur> joueurs;\n    private ___ entraineur;\n\n"
        "    public void recruter(Joueur j) {\n        joueurs.___(j);\n    }\n}",
        ["List", "Entraineur", "add"],
        "0..* → collection ; 0..1 → attribut simple (éventuellement null).",
        distractors=["Entraineur[]", "List<Entraineur>", "new"])

    n = "R3.04 · Patrons de conception : création"
    K.fill(
        n, "Complète ce Singleton.",
        "public class Config {\n    private ___ Config instance;\n\n    ___ Config() { }\n\n"
        "    public static Config getInstance() {\n        if (instance == ___) {\n"
        "            instance = new Config();\n        }\n        return instance;\n    }\n}",
        ["static", "private", "null"],
        "Instance static, constructeur privé, création paresseuse au premier appel.",
        distractors=["final", "public", "this"])

    n = "R3.04 · Patrons de comportement"
    K.fill(
        n, "Complète ce patron Observateur.",
        "public class Station {\n    private final List<___> abonnes = new ArrayList<>();\n\n"
        "    public void abonner(Observateur o) { abonnes.add(o); }\n\n"
        "    public void mesurer(double t) {\n        for (Observateur o : ___) {\n"
        "            o.___(t);\n        }\n    }\n}",
        ["Observateur", "abonnes", "notifier"],
        "Le sujet garde la liste de ses observateurs et les notifie tous à chaque changement.",
        distractors=["Station", "this", "abonner"])


def r302(K):
    n = "R3.02 · Récursivité et arbres"
    K.produce(
        n, "Écris une méthode **récursive** `int taille(Noeud n)` qui compte les nœuds d'un arbre "
           "binaire (`n.gauche`, `n.droite`).",
        "int taille(Noeud n) {\n    if (n == null) {\n        return 0;\n    }\n"
        "    return 1 + taille(n.gauche) + taille(n.droite);\n}",
        ["Un **cas de base** (`null` → 0) qui arrête la récursion",
         "Le nœud courant compte pour **1**", "Deux appels récursifs, gauche et droite"],
        "Toute récursion : un cas de base, puis des appels sur des sous-problèmes plus petits.")
    K.fill(
        n, "Complète le parcours **infixe** (gauche, nœud, droite).",
        "void infixe(Noeud n) {\n    if (n == ___) return;\n    infixe(n.___);\n"
        "    System.out.print(n.valeur);\n    infixe(n.___);\n}",
        ["null", "gauche", "droite"],
        "Infixe : sous-arbre gauche, la racine, puis le sous-arbre droit. Sur un ABR, l'ordre croissant.",
        distractors=["0", "racine", "parent"])

    n = "R3.02 · Ensembles et tables de hachage"
    K.produce(
        n, "Deux `Etudiant` sont égaux s'ils ont le même `numero` (String). Écris `equals` et `hashCode`.",
        "@Override\npublic boolean equals(Object o) {\n    if (this == o) return true;\n"
        "    if (!(o instanceof Etudiant e)) return false;\n    return numero.equals(e.numero);\n}\n\n"
        "@Override\npublic int hashCode() {\n    return numero.hashCode();\n}",
        ["`equals(Object o)` : le paramètre est un **Object**", "Vérifie le type avant de comparer",
         "Compare les String avec `equals`, pas `==`",
         "`hashCode` utilise **les mêmes champs** que `equals`"],
        "Deux objets égaux doivent avoir le même hashCode, sinon un HashSet les garde en double.")


def r301(K):
    n = "R3.01 · PDO et base de données"
    K.produce(
        n, "Avec `$pdo`, écris le code PHP qui récupère les produits d'une catégorie `$cat` "
           "venue de l'URL, **sans risque d'injection**.",
        "$stmt = $pdo->prepare('SELECT nom, prix FROM produits WHERE categorie = :cat');\n"
        "$stmt->execute(['cat' => $cat]);\n$produits = $stmt->fetchAll(PDO::FETCH_ASSOC);",
        ["Une requête **préparée** (`prepare`) avec un paramètre nommé ou `?`",
         "La valeur est passée à `execute`, **jamais concaténée** dans le SQL",
         "Les lignes sont lues avec `fetch`/`fetchAll`"],
        "Requête préparée : le SQL et les données voyagent séparément, l'injection est impossible.")
    K.fill(
        n, "Complète la requête préparée.",
        "$stmt = $pdo->___('DELETE FROM paniers WHERE id = :id');\n$stmt->___(['id' => $id]);\n"
        "echo $stmt->___() . ' ligne(s) supprimée(s)';",
        ["prepare", "execute", "rowCount"],
        "prepare, puis execute avec les valeurs ; rowCount donne le nombre de lignes touchées.",
        distractors=["query", "fetch", "exec"])

    n = "R3.01 · Redirections et PRG"
    K.produce(
        n, "Un formulaire POST ajoute un commentaire. Écris la fin du traitement pour qu'un **F5** "
           "ne renvoie pas le formulaire.",
        "// après l'insertion réussie\nheader('Location: article.php?id=' . $id);\nexit();",
        ["Une redirection `header('Location: …')` après le traitement",
         "`exit()` juste après, pour ne rien exécuter de plus",
         "La page d'arrivée est chargée en **GET**"],
        "Post / Redirect / Get : le navigateur recharge la page GET, pas le POST.")

    n = "R3.01 · Valider et afficher sans risque"
    K.fill(
        n, "Complète l'affichage sûr d'un pseudo saisi par un visiteur.",
        "$pseudo = ___($_POST['pseudo'] ?? '');\nif ($pseudo === '') {\n    $erreur = 'Pseudo obligatoire';\n}\n"
        "echo 'Bonjour ' . ___($pseudo);",
        ["trim", "htmlspecialchars"],
        "trim retire les espaces autour ; htmlspecialchars neutralise le HTML à l'affichage (XSS).",
        distractors=["strip_tags", "addslashes", "md5"])


def r307(K):
    n = "R3.07 · Triggers"
    K.produce(
        n, "Écris un trigger MySQL qui **refuse** l'insertion d'une ligne de facture "
           "dont la quantité est ≤ 0.",
        "CREATE TRIGGER verif_quantite\nBEFORE INSERT ON factures_lignes\nFOR EACH ROW\nBEGIN\n"
        "    IF NEW.QUANTITE <= 0 THEN\n"
        "        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantité invalide';\n"
        "    END IF;\nEND",
        ["Déclenché **BEFORE INSERT** (avant, pour pouvoir refuser)", "`FOR EACH ROW`",
         "Teste `NEW.QUANTITE`", "Refuse avec `SIGNAL SQLSTATE '45000'`"],
        "BEFORE pour contrôler, NEW pour la ligne qui arrive, SIGNAL pour annuler l'opération.")


def sae(K):
    n = "SAE S3.01 · Commits conventionnels"
    K.produce(
        n, "Tu viens de corriger un plantage du chat quand le pseudo est vide, dans le module client. "
           "Écris le message de commit.",
        "fix(client): empêcher le plantage avec un pseudo vide",
        ["Type **fix** (correction de bug)", "Une portée entre parenthèses (facultative mais utile)",
         "Description courte, à l'impératif, sans point final"],
        "type(portée): description — feat, fix, docs, refactor, test, chore…")

    n = "SAE S3.01 · Expressions régulières en Java"
    K.fill(
        n, "Complète : un identifiant valide = une lettre puis 2 à 9 lettres ou chiffres.",
        "boolean ok = saisie.___(\"[A-Za-z][A-Za-z0-9]___\");",
        ["matches", "{2,9}"],
        "matches teste la chaîne entière ; {2,9} répète le groupe de 2 à 9 fois.",
        distractors=["contains", "{2-9}", "+"])


def r310(K):
    n = "Décomposition PBS WBS RBS CBS (Gestion de projets)"
    K.produce(
        n, "Projet : organiser la journée portes ouvertes du BUT. Propose un **WBS** sur 2 niveaux "
           "(3 lots, 2 tâches chacun).",
        "1 Communication\n  1.1 Créer l'affiche\n  1.2 Publier sur les réseaux\n"
        "2 Logistique\n  2.1 Réserver les salles\n  2.2 Préparer l'accueil\n"
        "3 Contenu\n  3.1 Préparer les démos\n  3.2 Planifier les présentations",
        ["Des **lots** de travail, puis des **tâches** (verbes d'action)",
         "Une numérotation hiérarchique", "Aucune tâche en double entre deux lots",
         "C'est du travail à faire (WBS), pas des livrables (PBS) ni des ressources (RBS)"],
        "WBS : décomposer le travail ; PBS : le produit ; RBS : les ressources ; CBS : les coûts.")
