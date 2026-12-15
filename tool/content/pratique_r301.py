"""R3.01 : exercices pratiques (trous, ligne fautive, sortie, paires).

Appelé par r301_web.py avant l'écriture du pack. Reformulés à partir des TP.
"""


def add(K):
    N = lambda title: f"R3.01 · {title}"  # noqa: E731
    fill, bug, short, match = K.fill, K.bug, K.short, K.match

    # ── HTTP
    n = N("Client, serveur et HTTP")
    match(n, "Associe chaque code HTTP à son sens.",
          [("200", "OK"), ("302", "redirection"), ("404", "ressource introuvable"),
           ("500", "erreur du serveur"), ("403", "accès interdit")],
          "2xx succès, 3xx redirection, 4xx erreur du client, 5xx erreur du serveur.")
    match(n, "Où passent les données ?",
          [("GET", "dans l'URL"), ("POST", "dans le corps de la requête"),
           ("Cookie", "dans un en-tête, à chaque requête")],
          "GET pour lire (URL partageable), POST pour modifier.")

    # ── Bases de PHP
    n = N("Bases de PHP")
    short(n, "Qu'affiche ce code ?", ["Léo a 20 ans"], "Entre guillemets doubles, $nom et $age sont remplacés.",
          code="$nom = 'Léo';\n$age = 20;\necho \"$nom a $age ans\";")
    short(n, "Qu'affiche ce code ?", ["a-b-c"], "implode recolle les éléments avec le séparateur donné.",
          code="echo implode('-', ['a', 'b', 'c']);")
    short(n, "Qu'affiche ce code ?", ["3"], "explode découpe en 3 morceaux : 'lun', 'mar', 'mer'.",
          code="echo count(explode(';', 'lun;mar;mer'));")
    short(n, "Qu'affiche ce code ?", ["15"], "array_sum additionne les valeurs : 4 + 5 + 6.",
          code="$t = [4, 5, 6];\necho array_sum($t);")
    short(n, "Qu'affiche ce code ?", ["6"], "++$i incrémente puis renvoie : 6.",
          code="$i = 5;\necho ++$i;")
    short(n, "Qu'affiche ce code ?", ["bonjour"], "trim retire les espaces autour, strtolower met en minuscules.",
          code="echo strtolower(trim('  BonJour  '));")
    short(n, "Qu'affiche ce code ?", ["2"], "On compte les valeurs ≥ 10 : 12 et 15.",
          code="$notes = [12, 8, 15, 9];\n$n = 0;\nforeach ($notes as $v) {\n    if ($v >= 10) {\n        $n++;\n    }\n}\necho $n;")
    fill(n, "Affiche chaque clé et sa valeur.",
         "$user = ['nom' => 'Léo', 'ville' => 'Rodez'];\n___ ($user as $cle ___ $valeur) {\n"
         "    echo $cle ___ ' : ' . $valeur . '<br>';\n}",
         ["foreach", "=>", "."], "foreach ($t as $k => $v) ; le point concatène.",
         distractors=["for", "->", "+"])
    bug(n, "Cette fonction ne modifie pas la variable de l'appelant. Quelle ligne corriger ?",
        ["function ajouter($t, $x) {", "    $t[] = $x;", "}", "$liste = [1, 2];", "ajouter($liste, 3);",
         "echo count($liste);   // affiche 2"], 0,
        "Sans & le tableau est copié. Il faut function ajouter(&$t, $x).")
    match(n, "Associe chaque fonction à ce qu'elle fait.",
          [("strlen", "longueur d'une chaîne"), ("explode", "chaîne → tableau"),
           ("implode", "tableau → chaîne"), ("isset", "teste qu'une variable existe et n'est pas null"),
           ("count", "taille d'un tableau")],
          "Les fonctions de base des TP.")

    # ── Formulaires
    n = N("Formulaires GET et POST")
    fill(n, "Récupère le nom envoyé en POST, sans avertissement s'il manque.",
         "if ($_SERVER['REQUEST_METHOD'] === '___') {\n    $nom = trim($_POST['nom'] ___ '');\n}",
         ["POST", "??"], "On teste la méthode, puis ?? donne '' si la clé n'existe pas.",
         distractors=["GET", "?:", "||"])
    bug(n, "Le formulaire n'envoie jamais le champ `email`. Quelle ligne est fautive ?",
        ["<form action=\"inscription.php\" method=\"post\">", "  <input type=\"text\" name=\"nom\">",
         "  <input type=\"email\" id=\"email\">", "  <button type=\"submit\">Valider</button>", "</form>"], 2,
        "Seuls les champs avec un attribut name sont envoyés : name=\"email\".")
    short(n, "L'URL est `liste.php?page=3&tri=nom`. Que vaut `$_GET['tri']` ?", ["nom"],
          "Chaque paramètre après ? devient une clé de $_GET.")

    # ── Valider et afficher
    n = N("Valider et afficher sans risque")
    short(n, "Que produit `htmlspecialchars('<b>')` dans le code HTML ?", ["&lt;b&gt;"],
          "Les chevrons deviennent des entités : le navigateur affiche <b> au lieu de l'interpréter.")
    fill(n, "Valide l'âge saisi.",
         "$age = filter_input(INPUT_POST, 'age', ___);\nif ($age === ___ || $age < 0) {\n"
         "    $erreurs['age'] = 'Âge invalide';\n}",
         ["FILTER_VALIDATE_INT", "false"], "La validation renvoie false si ce n'est pas un entier.",
         distractors=["FILTER_SANITIZE_STRING", "0"])
    bug(n, "Quelle ligne permet une attaque XSS ?",
        ["$nom = trim($_POST['nom'] ?? '');", "if ($nom === '') {", "    $erreurs[] = 'Nom obligatoire';",
         "}", "echo \"<p>Bonjour $nom</p>\";"], 4,
        "La saisie est affichée sans htmlspecialchars : un <script> serait exécuté.")

    # ── Sessions
    n = N("Sessions")
    fill(n, "Protège la page.",
         "<?php\n___();\nif (!___($_SESSION['user_id'])) {\n    header('Location: connexion.php');\n    ___;\n}",
         ["session_start", "isset", "exit"], "Charger la session, tester la clé, rediriger et arrêter le script.",
         distractors=["session_destroy", "empty", "return"])
    bug(n, "Cette page renvoie les visiteurs connectés vers la connexion, et laisse entrer les autres. Quelle ligne est fautive ?",
        ["<?php", "session_start();", "if (isset($_SESSION['user_id'])) {", "    header('Location: connexion.php');",
         "    exit;", "}"], 2,
        "Le test est inversé : il faut if (!isset($_SESSION['user_id'])).")
    short(n, "Quelle fonction détruit la session côté serveur ?", ["session_destroy", "session_destroy()"],
          "Après $_SESSION = [] et avant la redirection.")

    # ── Cookies
    n = N("Cookies")
    fill(n, "Mémorise le thème choisi 30 jours.",
         "___('theme', 'sombre', time() + ___ * 24 * 3600);",
         ["setcookie", "30"], "setcookie(nom, valeur, expiration en secondes depuis 1970).",
         distractors=["$_COOKIE", "3600"])
    short(n, "On appelle `setcookie('vu', '1')` puis, dans le même script, `echo $_COOKIE['vu'] ?? 'non';`. Qu'affiche-t-il au premier passage ?",
          ["non"], "Le cookie part avec la réponse : il n'est dans $_COOKIE qu'à la requête suivante.")

    # ── Redirections
    n = N("Redirections et PRG")
    bug(n, "Le script continue après la redirection et écrit dans le journal. Quelle ligne aurait dû être suivie de `exit;` ?",
        ["$stmt->execute($donnees);", "header('Location: liste.php');", "insererJournal($pdo);"], 1,
        "header() n'arrête pas le script : il faut exit; juste après.")
    match(n, "Post/Redirect/Get : associe chaque étape.",
          [("Le formulaire", "envoie en POST"), ("Le script", "traite puis redirige"),
           ("Le navigateur", "recharge en GET")],
          "Rafraîchir la page ne renvoie plus le formulaire.")

    # ── Sécurité
    n = N("Sécurité")
    fill(n, "Inscription puis connexion.",
         "$hash = ___($mdp, PASSWORD_DEFAULT);\n// … plus tard\nif (___($saisie, $hash)) {\n    $_SESSION['user_id'] = $id;\n}",
         ["password_hash", "password_verify"], "On stocke le haché, on compare avec password_verify.",
         distractors=["md5", "sha1", "crypt"])
    match(n, "Associe chaque attaque à sa parade.",
          [("XSS", "htmlspecialchars à l'affichage"), ("Injection SQL", "requête préparée"),
           ("CSRF", "jeton caché vérifié en session"), ("Vol de mot de passe en base", "password_hash")],
          "Une parade par risque.")

    # ── PDO
    n = N("PDO et base de données")
    fill(n, "Affiche les clients d'une ville.",
         "$stmt = $pdo->prepare('SELECT nom FROM clients WHERE ville = ___');\n"
         "$stmt->execute(['ville' => $ville]);\nwhile ($l = $stmt->___()) {\n"
         "    echo ___($l['nom']);\n}",
         [":ville", "fetch", "htmlspecialchars"], "Marqueur nommé, lecture ligne par ligne, affichage échappé.",
         distractors=["$ville", "fetchColumn", "echo"])
    bug(n, "Quelle ligne provoque une erreur ?",
        ["$stmt = $pdo->prepare('SELECT * FROM articles WHERE id = :id');", "$stmt->execute(['code' => $id]);",
         "$a = $stmt->fetch();"], 1,
        "Le marqueur s'appelle :id, la clé du tableau doit être 'id'.")

    # ── Recherche multicritère
    n = N("Recherche multicritère")
    fill(n, "Ajoute un critère seulement s'il est rempli.",
         "$sql = 'SELECT * FROM articles WHERE 1 = 1';\n$params = [];\nif ($cat !== '') {\n"
         "    $sql .= ' ___ CATEGORIE = :cat';\n    $params['___'] = $cat;\n}",
         ["AND", "cat"], "WHERE 1 = 1 permet d'ajouter chaque critère avec AND, et le paramètre correspondant.",
         distractors=["OR", ":cat", "WHERE"])
    short(n, "Avec `WHERE 1 = 1` et aucun critère rempli, combien d'articles renvoie la recherche sur une table de 40 articles ?",
          ["40"], "1 = 1 est toujours vrai : sans critère, tout est renvoyé.")

    # ── Upload
    n = N("Envoi de fichiers")
    fill(n, "Formulaire d'envoi de fichier.",
         "<form method=\"post\" ___=\"multipart/form-data\">\n  <input type=\"___\" name=\"photo\">\n</form>",
         ["enctype", "file"], "Sans enctype multipart, le fichier n'est pas envoyé.",
         distractors=["action", "upload"])
    short(n, "Quelle fonction PHP déplace le fichier reçu hors du dossier temporaire ?",
          ["move_uploaded_file", "move_uploaded_file()"], "Elle vérifie aussi que le fichier vient bien d'un envoi HTTP.")

    # ── MVC / Yasmf
    n = N("MVC et Yasmf : vue d'ensemble")
    match(n, "Associe chaque couche à son rôle.",
          [("Modèle (service)", "accède aux données"), ("Vue", "produit le HTML"),
           ("Contrôleur", "coordonne : lit, appelle, choisit la vue"), ("Routeur", "choisit le contrôleur et l'action")],
          "Chacun son rôle : SQL dans le service, HTML dans la vue.")

    n = N("Yasmf : cycle d'une requête")
    short(n, "Quelle action est appelée par `index.php?controller=Articles&action=liste` ? (Classe::méthode)",
          ["ArticlesController::liste", "ArticlesController::liste()"],
          "Le nom du contrôleur reçoit le suffixe Controller.")
    short(n, "Que vaut `$n` si le paramètre `name` est absent ?", ["no name"],
          "getParam renvoie null et ?: prend la valeur de droite.",
          code="$n = HttpHelper::getParam('name') ?: 'no name';")
    fill(n, "Formulaire qui appelle `HelloWorldController::sayHello`.",
         "<form action=\"index.php\" method=\"post\">\n  <input hidden name=\"___\" value=\"HelloWorld\">\n"
         "  <input hidden name=\"___\" value=\"sayHello\">\n  <input name=\"name\">\n</form>",
         ["controller", "action"], "Le routeur lit ces deux paramètres.",
         distractors=["method", "route"])

    n = N("Yasmf : contrôleurs et services")
    fill(n, "Complète l'action du contrôleur.",
         "public function index(PDO $pdo): ___ {\n    $code = HttpHelper::getParam('code_categorie');\n"
         "    $stmt = $this->mezabiService->findArticlesByCategorie(___, $code);\n"
         "    $view = new View('views/all_articles');\n    $view->___('articles', $stmt);\n    ___ $view;\n}",
         ["View", "$pdo", "setVar", "return"],
         "Une action renvoie une View, passe le $pdo au service, remplit la vue et la renvoie.",
         distractors=["void", "echo", "render"])
    bug(n, "Ce service est mal écrit. Quelle ligne pose problème ?",
        ["public function findByCategorie(PDO $pdo, string $code): PDOStatement {",
         "    $sql = \"SELECT * FROM articles WHERE CATEGORIE = '$code'\";",
         "    $stmt = $pdo->query($sql);", "    return $stmt;", "}"], 1,
        "La saisie est concaténée dans le SQL : injection. Marqueur :code et prepare/execute.")
    bug(n, "Ce contrôleur viole le découpage MVC. Quelle ligne ?",
        ["public function index(PDO $pdo): View {", "    $stmt = $pdo->query('SELECT * FROM categories');",
         "    $view = new View('views/home');", "    $view->setVar('categories', $stmt);", "    return $view;", "}"], 1,
        "Le SQL appartient au service : le contrôleur appelle $this->service->findAllCategories($pdo).")

    n = N("Yasmf : vues")
    fill(n, "Affiche les articles dans la vue.",
         "<?php while ($a = $articles->___()) { ?>\n  <li><?= ___($a['DESIGNATION']) ?></li>\n<?php } ?>",
         ["fetch", "htmlspecialchars"], "La vue lit le PDOStatement fourni et échappe chaque valeur.",
         distractors=["execute", "echo"])

    n = N("Yasmf : la fabrique")
    fill(n, "Déclare le nouveau contrôleur dans la fabrique.",
         "public function buildControllerByName(string $name): mixed {\n    return ___ ($name) {\n"
         "        'Home' => new HomeController($this->buildServiceByName('Mezabi')),\n"
         "        'Categories' => new ___($this->buildServiceByName('Mezabi')),\n"
         "        default => throw new NoControllerAvailableForNameException($name)\n    };\n}",
         ["match", "CategoriesController"], "match associe le nom au contrôleur construit avec son service.",
         distractors=["switch", "Categories"])

    n = N("Méthode TP noté")
    match(n, "Associe chaque outil de débogage à son usage.",
          [("var_dump($x)", "valeur et type"), ("print_r($_POST)", "ce que le formulaire envoie"),
           ("display_errors à 1", "voir l'erreur au lieu d'une page blanche")],
          "À retirer avant de rendre.")
