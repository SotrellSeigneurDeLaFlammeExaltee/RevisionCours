"""R3.01 Développement web : fiches et exercices, écrits pour Revizz.

Contenu reformulé (programme PHP serveur classique : HTTP, formulaires,
sessions, cookies, sécurité, PDO, MVC). Lancer depuis la racine du repo :
    python3 tool/content/r301_web.py
"""
import json
import unicodedata

SUBJECT = {"id": "R3.01", "name": "Développement web", "color": "#10B981"}
lessons, exercises = [], []
_count = {}


def lesson(lid, title, sections):
    notion = f"R3.01 · {title}"
    lessons.append({"id": lid, "subject": "R3.01", "title": title,
                    "notion": notion, "sections": sections})
    return notion


def sec(heading, text="", code=None, diagram=None):
    s = {"heading": heading, "text": text}
    if code:
        s["code"] = code
    if diagram:
        s["diagram"] = diagram
    return s


def _base(notion, kind, explanation, code, diagram):
    key = notion.split("· ")[1]
    _count[key] = _count.get(key, 0) + 1
    ascii_key = unicodedata.normalize("NFKD", key).encode("ascii", "ignore").decode()
    slug = "".join(c for c in ascii_key.lower() if c.isalnum())[:12]
    e = {"id": f"r301-{slug}-{_count[key]}", "type": kind, "subject": "R3.01",
         "notion": notion, "explanation": explanation}
    if code:
        e["code"] = code
    if diagram:
        e["diagram"] = diagram
    return e


def mcq(n, question, choices, answer, explanation, code=None, diagram=None):
    e = _base(n, "mcq", explanation, code, diagram)
    e.update(question=question, choices=choices, answer=answer)
    exercises.append(e)


def tf(n, statement, answer, explanation, code=None, diagram=None):
    e = _base(n, "true_false", explanation, code, diagram)
    e.update(statement=statement, answer=answer)
    exercises.append(e)


def order(n, prompt, lines, explanation, diagram=None):
    e = _base(n, "order", explanation, None, diagram)
    e.update(prompt=prompt, lines=lines)
    exercises.append(e)


# 1 ─────────────────────────────────────────────────────────────── HTTP
n = lesson("web-http", "Client, serveur et HTTP", [
    sec("Qui fait quoi ?",
        "Le **navigateur** (client) envoie une **requête HTTP**. Le **serveur** "
        "web exécute le script PHP, qui peut interroger la base, et renvoie une "
        "**réponse** : le plus souvent du HTML.\n\n"
        "PHP s'exécute **uniquement sur le serveur** : le navigateur ne voit jamais "
        "le code PHP, seulement ce qu'il a produit (le HTML).",
        diagram="http_request"),
    sec("Une requête, une réponse",
        "Une requête a une **méthode** (`GET` pour lire, `POST` pour envoyer des "
        "données qui modifient quelque chose), une URL, des en-têtes et "
        "éventuellement un corps.\n\n"
        "La réponse a un **code de statut** : `200` OK, `302` redirection, "
        "`404` page introuvable, `500` erreur du serveur (souvent une erreur PHP)."),
    sec("HTTP est sans état",
        "Le serveur **oublie tout** entre deux requêtes : la page 2 ne sait pas ce "
        "qui s'est passé sur la page 1. Pour garder une mémoire (utilisateur "
        "connecté, panier), on utilise les **sessions** (côté serveur) et les "
        "**cookies** (côté client)."),
])
mcq(n, "Où s'exécute le code PHP ?", ["Dans le navigateur", "Sur le serveur",
    "Dans la base de données", "Moitié client, moitié serveur"], 1,
    "Le navigateur ne reçoit que le HTML produit par le script.")
tf(n, "Avec « Afficher le code source » du navigateur, on peut lire le code PHP d'une page.", False,
   "On ne voit que le HTML généré : le PHP reste sur le serveur.")
mcq(n, "HTTP est un protocole…", ["avec état", "sans état", "chiffré par défaut",
    "réservé aux formulaires"], 1,
    "Le serveur oublie tout entre deux requêtes, d'où les sessions et les cookies.")
mcq(n, "Le code de statut d'une redirection faite avec `header('Location: …')` est…",
    ["200", "302", "404", "500"], 1, "PHP envoie un 302 par défaut avec l'en-tête Location.")
mcq(n, "Une page blanche avec un code 500 indique le plus souvent…",
    ["une page introuvable", "une erreur dans le script PHP", "une redirection",
     "un cookie expiré"], 1,
    "500 = erreur côté serveur. En TP : active l'affichage des erreurs ou lis le journal.")
mcq(n, "Quelle méthode utiliser pour **modifier** des données (ajout, suppression) ?",
    ["GET", "POST"], 1, "GET sert à lire ; tout ce qui modifie passe par POST.")

# 2 ─────────────────────────────────────────────────────────── bases PHP
n = lesson("web-php", "Bases de PHP", [
    sec("Variables et types",
        "Une variable commence par `$`. Le type est déduit de la valeur : entier, "
        "flottant, chaîne, booléen, tableau, `null`.\n\n"
        "`==` compare les valeurs après conversion, `===` compare valeur **et** "
        "type. Prends le réflexe `===`.",
        code="$age = 20;          // int\n$nom = \"Léo\";      // string\n"
             "var_dump(\"5\" == 5);   // bool(true)\nvar_dump(\"5\" === 5);  // bool(false)"),
    sec("Chaînes",
        "Entre **guillemets doubles**, les variables sont remplacées ; entre "
        "**apostrophes**, rien n'est interprété. On concatène avec le **point**.\n\n"
        "Fonctions utiles : `strlen`, `trim`, `strtolower`, `explode` (chaîne → "
        "tableau), `implode` (tableau → chaîne), `str_contains`.",
        code="$nom = 'Léo';\necho \"Bonjour $nom\";   // Bonjour Léo\n"
             "echo 'Bonjour $nom';   // Bonjour $nom\necho 'Bonjour ' . $nom; // Bonjour Léo"),
    sec("Tableaux",
        "Tableau **indexé** (`[0 => …]`) ou **associatif** (clés texte). "
        "`count($t)` donne la taille, `$t[] = x` ajoute à la fin, "
        "`isset($t['cle'])` teste une clé.",
        code="$notes = [12, 15, 9];\n$notes[] = 18;              // ajoute 18\n"
             "$user = ['nom' => 'Léo', 'age' => 20];\n"
             "foreach ($user as $cle => $valeur) {\n    echo \"$cle : $valeur<br>\";\n}"),
    sec("Fonctions, inclusion, affichage",
        "`function total(array $t): int { … }` déclare une fonction typée.\n\n"
        "`require 'connexion.php';` inclut un fichier : **erreur fatale** s'il "
        "manque. `include` ne donne qu'un avertissement. Les versions `_once` "
        "n'incluent qu'une seule fois.\n\n"
        "`<?= $x ?>` est le raccourci de `<?php echo $x; ?>`, pratique dans le HTML."),
])
mcq(n, "Qu'affiche ce code ?", ["Bonjour Léo", "Bonjour $nom", "Une erreur", "Bonjour"], 1,
    "Entre apostrophes, les variables ne sont pas interprétées.",
    code="$nom = 'Léo';\necho 'Bonjour $nom';")
mcq(n, "Qu'affiche ce code ?", ["bool(true)", "bool(false)", "int(5)", "Une erreur"], 1,
    "=== compare aussi le type : une chaîne n'est pas un entier.",
    code="var_dump(\"5\" === 5);")
mcq(n, "Opérateur de concaténation en PHP :", ["+", ".", "&", "concat()"], 1,
    "'Bonjour ' . $nom. Le + fait une addition.")
mcq(n, "Qu'affiche ce code ?", ["3", "4", "5", "Une erreur"], 1,
    "$t[] = … ajoute un élément à la fin : 4 éléments.",
    code="$t = [10, 20, 30];\n$t[] = 40;\necho count($t);")
mcq(n, "Qu'affiche ce code ?", ["nom=Léo;age=20;", "Léo20", "nomage", "0=Léo;1=20;"], 0,
    "foreach ($t as $k => $v) parcourt clés et valeurs.",
    code="$u = ['nom' => 'Léo', 'age' => 20];\nforeach ($u as $k => $v) {\n    echo \"$k=$v;\";\n}")
mcq(n, "`explode(',', 'a,b,c')` renvoie…", ["la chaîne 'abc'", "le tableau ['a', 'b', 'c']",
    "3", "la chaîne 'a b c'"], 1, "explode découpe une chaîne en tableau ; implode fait l'inverse.")
mcq(n, "Qu'affiche ce code ?", ["5", "6", "56", "Une erreur"], 0,
    "$i++ renvoie la valeur AVANT l'incrémentation ; ++$i renverrait 6.",
    code="$i = 5;\necho $i++;")
mcq(n, "Le fichier `connexion.php` n'existe pas. Quelle instruction arrête le script ?",
    ["include 'connexion.php';", "require 'connexion.php';"], 1,
    "require produit une erreur fatale, include un simple avertissement.")
mcq(n, "`<?= $titre ?>` équivaut à…", ["<?php $titre; ?>", "<?php echo $titre; ?>",
    "<?php return $titre; ?>", "<!-- $titre -->"], 1, "Balise courte d'affichage.")
mcq(n, "Qu'affiche ce code (PHP 8) ?", ["Total : 5", "Total : 23", "5", "Une erreur"], 0,
    "Depuis PHP 8, + et - passent avant le point : c'est 'Total : ' . (2 + 3). "
    "Mets des parenthèses pour être clair.",
    code="echo 'Total : ' . 2 + 3;")

# 3 ─────────────────────────────────────────────────────────── formulaires
n = lesson("web-forms", "Formulaires GET et POST", [
    sec("Le formulaire",
        "`action` = script qui reçoit les données (sans `action`, la page elle-même). "
        "`method` = `get` ou `post`. Chaque champ envoyé doit avoir un **`name`** : "
        "c'est la clé dans `$_GET` ou `$_POST`, jamais l'`id`.",
        code="<form action=\"ajout.php\" method=\"post\">\n"
             "  <label for=\"nom\">Nom</label>\n"
             "  <input type=\"text\" id=\"nom\" name=\"nom\">\n"
             "  <select name=\"ville\">\n    <option value=\"rodez\">Rodez</option>\n  </select>\n"
             "  <input type=\"hidden\" name=\"id\" value=\"12\">\n"
             "  <button type=\"submit\">Ajouter</button>\n</form>"),
    sec("GET ou POST ?",
        "**GET** : les données sont dans l'URL (`liste.php?ville=rodez`). On peut "
        "mettre la page en favori, la partager, la recharger. Pour **lire** : "
        "recherche, filtre, numéro de page.\n\n"
        "**POST** : les données sont dans le corps de la requête. Pour **modifier** : "
        "connexion, ajout, suppression, mot de passe."),
    sec("Les pièges",
        "Une case à cocher **non cochée** n'envoie **rien** : la clé est absente. "
        "Pour plusieurs cases d'un même groupe, `name=\"options[]\"` donne un tableau.\n\n"
        "Un `<select>` envoie l'attribut `value` de l'option choisie, pas son texte.\n\n"
        "Pour savoir si le formulaire a été envoyé : "
        "`$_SERVER['REQUEST_METHOD'] === 'POST'`.",
        code="$options = $_POST['options'] ?? [];   // tableau, vide si rien coché\n"
             "$cgu = isset($_POST['cgu']);          // true si cochée"),
])
mcq(n, "`<input name=\"pseudo\" id=\"p\">` envoyé en POST : comment lire la valeur ?",
    ["$_POST['p']", "$_POST['pseudo']", "$_GET['pseudo']", "$_POST['#p']"], 1,
    "La clé est l'attribut name.")
mcq(n, "Pour un formulaire de connexion, on choisit…", ["GET", "POST"], 1,
    "En GET, le mot de passe apparaîtrait dans l'URL et l'historique.")
mcq(n, "Une recherche qu'on veut pouvoir partager par lien utilise…", ["GET", "POST"], 0,
    "Les paramètres sont dans l'URL.")
mcq(n, "Une case à cocher non cochée…", ["envoie \"off\"", "envoie une chaîne vide",
    "n'apparaît pas du tout dans $_POST", "envoie false"], 2,
    "D'où isset($_POST['case']).")
mcq(n, "Pour récupérer toutes les cases cochées d'un groupe, le name s'écrit…",
    ["name=\"choix\"", "name=\"choix[]\"", "name=\"choix{}\"", "name=\"[choix]\""], 1,
    "$_POST['choix'] devient un tableau.")
mcq(n, "Que vaut `$_POST['ville']` si l'utilisateur choisit « Rodez » ?",
    ["'Rodez'", "'12'", "'ville'", "0"], 1, "C'est l'attribut value de l'option qui est envoyé.",
    code="<select name=\"ville\">\n  <option value=\"12\">Rodez</option>\n  <option value=\"31\">Toulouse</option>\n</select>")
mcq(n, "Pour savoir si la page reçoit un formulaire envoyé en POST :",
    ["if ($_POST)", "if ($_SERVER['REQUEST_METHOD'] === 'POST')",
     "if (isset($_GET))", "if (POST)"], 1,
    "C'est le test le plus clair : il dit exactement « le formulaire a été envoyé ».")
mcq(n, "Un formulaire sans attribut action est envoyé…", ["nulle part", "à index.php",
    "à la page elle-même", "au serveur de la base"], 2,
    "Pratique pour afficher et traiter le formulaire dans un même script.")
mcq(n, "URL `fiche.php?id=7&mode=edit` : comment lire le mode ?",
    ["$_POST['mode']", "$_GET['mode']", "$_GET['edit']", "$_URL['mode']"], 1,
    "Les paramètres d'URL arrivent dans $_GET.")
tf(n, "Un champ `<input type=\"hidden\">` est invisible pour l'utilisateur, donc on peut faire confiance à sa valeur.", False,
   "Il est modifiable dans les outils du navigateur : on revérifie côté serveur.")

# 4 ───────────────────────────────────────────────────────── validation
n = lesson("web-valid", "Valider et afficher sans risque", [
    sec("Tester l'existence",
        "`isset($x)` : la variable ou la clé existe et ne vaut pas `null`.\n\n"
        "`empty($x)` : absente **ou** « vide » : `\"\"`, `\"0\"`, `0`, `[]`, `false`, "
        "`null`. Piège : `empty(\"0\")` est vrai.\n\n"
        "`$x ?? 'défaut'` donne une valeur par défaut sans avertissement."),
    sec("Valider",
        "On collecte les erreurs dans un tableau, et on n'enregistre que s'il est vide. "
        "La validation HTML (`required`, `type=\"email\"`) se contourne : on "
        "**revalide toujours en PHP**.",
        code="$erreurs = [];\n$nom = trim($_POST['nom'] ?? '');\n"
             "if ($nom === '') {\n    $erreurs['nom'] = 'Nom obligatoire';\n}\n"
             "$email = filter_var($_POST['email'] ?? '', FILTER_VALIDATE_EMAIL);\n"
             "if ($email === false) {\n    $erreurs['email'] = 'E-mail invalide';\n}\n"
             "if (count($erreurs) === 0) {\n    // enregistrer, puis rediriger\n}"),
    sec("Afficher sans risque",
        "Tout ce qui vient de l'utilisateur ou de la base passe par "
        "`htmlspecialchars` **au moment de l'affichage**. On re-remplit le "
        "formulaire en cas d'erreur pour ne pas tout faire retaper.",
        code="<input name=\"nom\" value=\"<?= htmlspecialchars($nom) ?>\">\n"
             "<?php if (isset($erreurs['nom'])): ?>\n"
             "  <p class=\"erreur\"><?= $erreurs['nom'] ?></p>\n<?php endif; ?>"),
])
mcq(n, "`empty(\"0\")` renvoie…", ["true", "false", "null", "une erreur"], 0,
    "\"0\" est considéré comme vide : piège classique sur les champs numériques.")
mcq(n, "`isset($x)` est vrai si…", ["$x existe et n'est pas null", "$x n'est pas vide",
    "$x est une chaîne", "$x vaut true"], 0, "isset ne regarde pas le contenu : \"\" est « set ».")
mcq(n, "La clé 'age' n'existe pas. Que vaut `$age` ?", ["null", "0", "18", "Une erreur"], 2,
    "?? fournit la valeur par défaut sans avertissement.",
    code="$age = $_POST['age'] ?? 18;")
tf(n, "`required` dans le HTML suffit pour garantir que le champ est rempli.", False,
   "Il se contourne facilement : on revalide toujours en PHP.")
mcq(n, "`filter_var('abc', FILTER_VALIDATE_INT)` renvoie…", ["0", "false", "'abc'", "null"], 1,
    "false signale une valeur invalide : teste avec === false.")
mcq(n, "Pourquoi appeler `trim()` sur une saisie ?", ["Pour la mettre en minuscules",
    "Pour retirer les espaces au début et à la fin", "Pour l'échapper", "Pour la hacher"], 1,
    "Sinon « » (que des espaces) passerait le test « non vide ».")
mcq(n, "Ce code affiche « Nom obligatoire » alors que l'utilisateur a tapé « 0 ». Pourquoi ?",
    ["Le formulaire est en GET", "empty('0') est vrai", "Il manque trim", "isset renvoie false"], 1,
    "Préfère trim($x) === '' pour tester un champ vide.",
    code="if (empty($_POST['nom'])) {\n    echo 'Nom obligatoire';\n}")
mcq(n, "Que faut-il mettre pour réafficher la saisie dans le champ, sans risque ?",
    ["value=\"<?= $nom ?>\"", "value=\"<?= htmlspecialchars($nom) ?>\"",
     "value=\"$nom\"", "value=\"<?php $nom ?>\""], 1,
    "Toujours échapper à l'affichage, même dans un attribut.")

# 5 ─────────────────────────────────────────────────────────── sessions
n = lesson("web-session", "Sessions", [
    sec("Le principe",
        "La session garde des données **côté serveur** entre les pages. Le navigateur "
        "ne reçoit qu'un **identifiant** dans un cookie (`PHPSESSID`). À chaque "
        "requête, PHP retrouve les données grâce à cet identifiant.",
        diagram="php_session"),
    sec("Démarrer et utiliser",
        "`session_start()` en **haut de chaque page** qui utilise `$_SESSION`, "
        "**avant tout affichage** (il envoie un en-tête HTTP). Sinon : « headers "
        "already sent ». Un espace ou une ligne vide avant `<?php` suffit à le provoquer. "
        "Le tampon de sortie de PHP masque parfois l'erreur : ne compte pas dessus.",
        code="<?php\nsession_start();\n$_SESSION['user_id'] = 42;       // écrire\n"
             "$id = $_SESSION['user_id'] ?? null; // lire\nunset($_SESSION['panier']);      // retirer une clé"),
    sec("Protéger une page",
        "On vérifie la session **sur chaque page protégée**, côté serveur. Cacher un "
        "lien ne protège rien.",
        code="<?php\nsession_start();\nif (!isset($_SESSION['user_id'])) {\n"
             "    header('Location: connexion.php');\n    exit;\n}"),
    sec("Connexion et déconnexion",
        "À la connexion réussie, `session_regenerate_id(true)` change l'identifiant "
        "(contre la **fixation de session**), puis on range l'utilisateur en session.\n\n"
        "À la déconnexion : `session_start()`, vider `$_SESSION`, `session_destroy()`, "
        "rediriger.",
        code="// deconnexion.php\nsession_start();\n$_SESSION = [];\nsession_destroy();\n"
             "header('Location: index.php');\nexit;"),
    sec("Message flash",
        "Un message affiché **une seule fois** après une redirection : on l'écrit en "
        "session, puis la page suivante l'affiche et le supprime.",
        code="$_SESSION['flash'] = 'Produit ajouté';  // avant la redirection\n\n"
             "// sur la page suivante\nif (isset($_SESSION['flash'])) {\n"
             "    echo htmlspecialchars($_SESSION['flash']);\n    unset($_SESSION['flash']);\n}"),
])
mcq(n, "Où sont stockées les données de `$_SESSION` ?", ["Dans un cookie chez le client",
    "Sur le serveur", "Dans l'URL", "Dans la base automatiquement"], 1,
    "Le client ne garde que l'identifiant de session.", diagram="php_session")
mcq(n, "Quand appeler `session_start()` ?", ["À la fin du script",
    "Avant tout affichage, sur chaque page qui utilise la session",
    "Une seule fois, sur la page de connexion", "Seulement pour écrire en session"], 1,
    "Il envoie un en-tête HTTP, impossible après un affichage.")
mcq(n, "Ce code peut provoquer « headers already sent ». Pourquoi ?",
    ["session_start est mal orthographié", "Du HTML est envoyé avant session_start()",
     "Il manque exit", "La session est pleine"], 1,
    "Le moindre caractère affiché avant session_start ou header bloque les en-têtes "
    "(sauf si le tampon de sortie le masque : ne compte pas dessus).",
    code="<!DOCTYPE html>\n<?php\nsession_start();\n?>")
mcq(n, "Que manque-t-il pour que `$_SESSION['user']` soit lisible sur cette page ?",
    ["exit", "session_start(); en haut", "session_destroy();", "Rien"], 1,
    "Sans session_start, $_SESSION n'est pas chargé.",
    code="<?php\necho 'Bonjour ' . $_SESSION['user'];")
mcq(n, "Pourquoi `session_regenerate_id(true)` à la connexion ?", ["Pour accélérer",
    "Contre la fixation de session", "Pour vider le panier", "Pour créer le cookie"], 1,
    "Un identifiant connu avant la connexion ne doit plus servir après.")
mcq(n, "Pour déconnecter proprement :", ["unset($_COOKIE);",
    "session_start(); $_SESSION = []; session_destroy();",
    "session_destroy(); sans session_start()", "Fermer l'onglet"], 1,
    "Il faut ouvrir la session pour pouvoir la détruire.")
tf(n, "Masquer le lien « Admin » dans le menu suffit à protéger la page admin.", False,
   "L'URL reste accessible : on vérifie la session sur la page elle-même.")
mcq(n, "Un message flash ne s'affiche qu'une fois parce qu'on…",
    ["le met dans un cookie d'une seconde", "le supprime avec unset() après affichage",
     "le passe en GET", "recharge la page"], 1, "Lire, afficher, unset.")
mcq(n, "Nom par défaut du cookie de session de PHP :", ["SESSION", "PHPSESSID", "SID", "phpcookie"], 1,
    "Il ne contient qu'un identifiant aléatoire.")
order(n, "Protège une page réservée aux utilisateurs connectés.",
      ["<?php", "session_start();", "if (!isset($_SESSION['user_id'])) {",
       "    header('Location: connexion.php');", "    exit;", "}"],
      "session_start d'abord, puis le test, puis redirection immédiatement suivie de exit.")
order(n, "Écris la page de déconnexion.",
      ["session_start();", "$_SESSION = [];", "session_destroy();",
       "header('Location: index.php');", "exit;"],
      "Ouvrir, vider, détruire, rediriger, arrêter.")

# 6 ─────────────────────────────────────────────────────────── cookies
n = lesson("web-cookie", "Cookies", [
    sec("Poser, lire, supprimer",
        "Un cookie est une petite donnée **stockée chez le client** et renvoyée à "
        "chaque requête. `setcookie` envoie un en-tête : **avant tout affichage**.",
        code="setcookie('theme', 'sombre', time() + 30 * 24 * 3600); // 30 jours\n"
             "$theme = $_COOKIE['theme'] ?? 'clair';\n"
             "setcookie('theme', '', time() - 3600);               // supprimer"),
    sec("À savoir",
        "`$_COOKIE` ne contient **pas encore** un cookie qu'on vient de poser : il "
        "arrive avec la **requête suivante**.\n\n"
        "L'utilisateur peut lire et **modifier** ses cookies : jamais de mot de passe, "
        "de rôle ou de prix dedans.\n\n"
        "Options de sécurité : `httponly` (illisible en JavaScript), `secure` (HTTPS "
        "seulement), `samesite`."),
    sec("Session ou cookie ?",
        "**Session** : données sur le serveur, fiables, durée courte (utilisateur "
        "connecté, panier). **Cookie** : petite préférence chez le client, durée "
        "choisie (thème, langue, « se souvenir de moi » avec un jeton)."),
])
mcq(n, "Juste après `setcookie('theme', 'sombre', …)`, `$_COOKIE['theme']`…",
    ["vaut 'sombre'", "n'existe pas encore (requête suivante)", "vaut true", "vaut null forcément"], 1,
    "Le navigateur renvoie le cookie à la prochaine requête.")
mcq(n, "Comment supprimer un cookie ?", ["unset($_COOKIE['x'])",
    "setcookie('x', '', time() - 3600)", "session_destroy()", "delete_cookie('x')"], 1,
    "Une date passée demande au navigateur de le supprimer.")
tf(n, "Stocker le rôle « admin » dans un cookie est sûr.", False,
   "Le client peut modifier ses cookies : le rôle se garde en session.")
mcq(n, "Différence session / cookie :", ["Session côté serveur, cookie côté client",
    "Les deux côté serveur", "Session côté client, cookie côté serveur", "Aucune"], 0,
    "La session s'appuie sur un cookie qui ne contient que l'identifiant.")
mcq(n, "L'option `httponly` d'un cookie…", ["le chiffre", "le rend illisible par JavaScript",
    "le limite à HTTP sans S", "le supprime à la fermeture"], 1,
    "Ça limite le vol de cookie par une faille XSS.")
mcq(n, "Pour mémoriser la langue choisie pendant un an, on utilise plutôt…",
    ["une session", "un cookie", "un champ caché", "une constante PHP"], 1,
    "Préférence non sensible et durable : cookie.")

# 7 ──────────────────────────────────────────────────────── redirections
n = lesson("web-redirect", "Redirections et PRG", [
    sec("Rediriger",
        "`header('Location: …')` envoie un en-tête (donc **avant tout affichage**) "
        "et le code 302. `header` **n'arrête pas** le script : on écrit toujours "
        "`exit;` juste après.",
        code="header('Location: liste.php');\nexit;"),
    sec("Post / Redirect / Get",
        "Après un POST **réussi**, on redirige vers une page en GET. Si l'utilisateur "
        "recharge, il recharge la page GET : le formulaire n'est pas renvoyé une "
        "deuxième fois (pas de double insertion).\n\n"
        "Si la validation **échoue**, on ne redirige pas : on réaffiche le formulaire "
        "avec les erreurs et la saisie.",
        diagram="prg"),
])
mcq(n, "Pourquoi `exit;` après `header('Location: …')` ?", ["C'est décoratif",
    "Sinon la suite du script s'exécute quand même", "Pour fermer la session",
    "Pour envoyer le cookie"], 1, "header n'arrête pas le script.")
mcq(n, "Le motif Post/Redirect/Get évite…", ["les injections SQL",
    "le renvoi du formulaire quand on recharge la page", "les failles XSS", "les cookies"], 1,
    "Après le POST réussi, on redirige vers une page en GET.", diagram="prg")
mcq(n, "La validation du formulaire échoue. Que fait-on ?",
    ["On redirige vers l'accueil", "On réaffiche le formulaire avec les erreurs et la saisie",
     "On enregistre quand même", "On affiche une page blanche"], 1,
    "On ne redirige qu'en cas de succès.")
tf(n, "On peut appeler `header('Location: …')` après avoir affiché du HTML.", False,
   "Les en-têtes partent avant le contenu : « headers already sent ».")
order(n, "Traite un formulaire d'ajout selon le motif PRG.",
      ["if ($_SERVER['REQUEST_METHOD'] === 'POST') {", "    // valider les champs",
       "    // INSERT avec une requête préparée", "    header('Location: liste.php');",
       "    exit;", "}"],
      "Valider, enregistrer, rediriger en GET, arrêter.", diagram="prg")

# 8 ─────────────────────────────────────────────────────────── sécurité
n = lesson("web-secu", "Sécurité", [
    sec("XSS : échapper l'affichage",
        "Si on affiche tel quel un texte saisi, un visiteur peut y glisser du "
        "JavaScript exécuté chez les autres. Parade : `htmlspecialchars()` sur "
        "**tout** affichage de donnée externe (`<` devient `&lt;`).",
        code="echo htmlspecialchars($commentaire);"),
    sec("Injection SQL : requêtes préparées",
        "Concaténer une saisie dans du SQL permet de modifier la requête "
        "(`' OR 1=1 --`). Parade : **requête préparée**, les valeurs passent à part.",
        code="// DANGEREUX\n$sql = \"SELECT * FROM users WHERE login = '$login'\";\n\n"
             "// CORRECT\n$stmt = $pdo->prepare('SELECT * FROM users WHERE login = ?');\n"
             "$stmt->execute([$login]);"),
    sec("Mots de passe",
        "Jamais en clair, jamais `md5`/`sha1`. À l'inscription `password_hash`, à la "
        "connexion `password_verify`. Colonne `VARCHAR(255)`.",
        code="$hash = password_hash($mdp, PASSWORD_DEFAULT);\n"
             "if (password_verify($saisi, $user['mdp_hash'])) { /* ok */ }"),
    sec("CSRF",
        "Un autre site peut faire envoyer un formulaire à ton site par un utilisateur "
        "connecté. Parade : un **jeton aléatoire** en session, recopié en champ caché, "
        "comparé à la soumission.",
        code="$_SESSION['csrf'] ??= bin2hex(random_bytes(32));\n"
             "// dans le formulaire :\n// <input type=\"hidden\" name=\"csrf\" value=\"<?= $_SESSION['csrf'] ?>\">\n"
             "if (!hash_equals($_SESSION['csrf'], $_POST['csrf'] ?? '')) {\n    exit('Requête refusée');\n}"),
])
mcq(n, "Pour afficher un commentaire saisi par un utilisateur :", ["echo $c;",
    "echo htmlspecialchars($c);", "echo addslashes($c);", "echo md5($c);"], 1,
    "Protège contre les XSS.")
mcq(n, "La faille XSS consiste à…", ["injecter du SQL", "injecter du JavaScript affiché à d'autres visiteurs",
    "deviner un mot de passe", "saturer le serveur"], 1, "Parade : htmlspecialchars à l'affichage.")
mcq(n, "Que risque ce code ?", ["Rien", "Une injection SQL", "Une faille XSS seulement", "Une erreur de syntaxe"], 1,
    "Avec login = ' OR 1=1 -- on contourne le test. Parade : requête préparée.",
    code="$sql = \"SELECT * FROM users WHERE login = '\" . $_POST['login'] . \"'\";\n$res = $pdo->query($sql);")
mcq(n, "Pour stocker un mot de passe :", ["en clair", "md5($mdp)",
    "password_hash($mdp, PASSWORD_DEFAULT)", "base64_encode($mdp)"], 2,
    "Et password_verify à la connexion.")
mcq(n, "Pourquoi ce test de connexion échoue-t-il toujours ?",
    ["password_hash est trop lent", "Chaque appel à password_hash produit un hash différent (sel aléatoire)",
     "Il faut ===", "Le hash est trop long"], 1,
    "On ne compare pas deux hash : on utilise password_verify($saisi, $hash).",
    code="if (password_hash($saisi, PASSWORD_DEFAULT) === $user['hash']) {\n    // connecté\n}")
mcq(n, "Taille de colonne conseillée pour un hash de mot de passe :", ["CHAR(32)", "VARCHAR(60) exactement",
    "VARCHAR(255)", "INT"], 2, "L'algorithme par défaut peut évoluer et produire des hash plus longs.")
mcq(n, "Un jeton CSRF sert à…", ["chiffrer la page", "vérifier que le formulaire vient bien de ton site",
    "remplacer la session", "accélérer le POST"], 1, "Jeton aléatoire en session, comparé à la soumission.")
tf(n, "`htmlspecialchars` protège contre l'injection SQL.", False,
   "Elle protège l'affichage HTML (XSS). Pour le SQL : requêtes préparées.")
mcq(n, "À quel moment échapper avec `htmlspecialchars` ?", ["Avant d'enregistrer en base",
    "Au moment d'afficher", "Jamais si on utilise PDO", "Seulement pour les mots de passe"], 1,
    "On stocke la donnée brute et on l'échappe à la sortie, selon le contexte (HTML).")

# 9 ──────────────────────────────────────────────────────────────── PDO
n = lesson("web-pdo", "PDO et base de données", [
    sec("Se connecter",
        "Une seule connexion, dans un fichier inclus partout avec `require_once`. Mode "
        "exceptions pour que chaque erreur SQL soit visible.",
        code="try {\n    $pdo = new PDO(\n        'mysql:host=localhost;dbname=boutique;charset=utf8mb4',\n"
             "        'root', '',\n        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,\n"
             "         PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]\n    );\n"
             "} catch (PDOException $e) {\n    exit('Connexion impossible');\n}"),
    sec("Lire",
        "`prepare` puis `execute` avec les valeurs. `fetch()` renvoie **une** ligne "
        "(ou `false` s'il n'y en a plus), `fetchAll()` **toutes** les lignes.",
        code="$stmt = $pdo->prepare('SELECT id, nom, prix FROM produits WHERE prix < :max');\n"
             "$stmt->execute(['max' => $max]);\nforeach ($stmt->fetchAll() as $p) {\n"
             "    echo htmlspecialchars($p['nom']) . ' : ' . $p['prix'] . ' €<br>';\n}"),
    sec("Écrire",
        "`rowCount()` donne le nombre de lignes touchées par INSERT, UPDATE, DELETE. "
        "`lastInsertId()` l'identifiant auto-incrémenté qui vient d'être créé.",
        code="$stmt = $pdo->prepare('INSERT INTO produits (nom, prix) VALUES (?, ?)');\n"
             "$stmt->execute([$nom, $prix]);\n$id = $pdo->lastInsertId();\n\n"
             "$stmt = $pdo->prepare('DELETE FROM produits WHERE id = ?');\n"
             "$stmt->execute([$id]);\necho $stmt->rowCount(); // 1 si supprimé"),
    sec("Pièges",
        "Les marqueurs (`?` ou `:nom`) remplacent des **valeurs**, jamais un nom de "
        "table ou de colonne (pour un tri, on choisit dans une liste autorisée).\n\n"
        "Pour un `LIKE`, les `%` vont dans la valeur : `execute(['%' . $q . '%'])`."),
])
mcq(n, "Lire **une seule** ligne après `execute()` :", ["$stmt->fetchAll()", "$stmt->fetch()",
    "$stmt->rowCount()", "$stmt->query()"], 1, "fetch() renvoie false s'il n'y a plus de ligne.")
mcq(n, "Le login n'existe pas. Que vaut `$user` ?", ["null", "false", "[]", "Une exception"], 1,
    "fetch() renvoie false quand il n'y a aucune ligne : teste if (!$user) ou $user === false.",
    code="$stmt = $pdo->prepare('SELECT * FROM users WHERE login = ?');\n$stmt->execute([$login]);\n$user = $stmt->fetch();")
mcq(n, "Récupérer l'id auto-incrémenté qui vient d'être inséré :", ["$stmt->rowCount()",
    "$pdo->lastInsertId()", "$stmt->fetch()['id']", "mysql_insert_id()"], 1,
    "Utile pour rediriger vers la fiche créée.")
mcq(n, "Pourquoi `PDO::ERRMODE_EXCEPTION` ?", ["Pour masquer les erreurs",
    "Pour que chaque erreur SQL lève une PDOException", "Pour accélérer", "Pour les transactions"], 1,
    "Sinon une requête fausse échoue en silence.")
mcq(n, "Que manque-t-il à ce code ?", ["Rien", "$stmt->execute([...]) avant fetchAll()",
    "Un exit", "Un session_start()"], 1, "prepare ne lance pas la requête : il faut execute.",
    code="$stmt = $pdo->prepare('SELECT * FROM produits WHERE prix < ?');\n$produits = $stmt->fetchAll();")
mcq(n, "Recherche « contient » sur le nom, quelle écriture est correcte ?",
    ["prepare(\"... LIKE '%?%'\")", "prepare('... LIKE ?') puis execute(['%' . $q . '%'])",
     "prepare('... LIKE %?%')", "query(\"... LIKE '%$q%'\")"], 1,
    "Les % font partie de la valeur passée à execute.")
tf(n, "On peut écrire `prepare('SELECT * FROM produits ORDER BY ?')` pour trier selon une colonne choisie par l'utilisateur.", False,
   "Les marqueurs remplacent des valeurs, pas des noms de colonnes : on valide la colonne dans une liste autorisée.")
mcq(n, "Après un DELETE, `rowCount()` vaut 0. Cela signifie…", ["La requête a planté",
    "Aucune ligne ne correspondait", "La table est vide", "Il faut fetch()"], 1,
    "Pratique pour afficher « élément introuvable ».")
order(n, "Écris l'insertion d'un produit puis la redirection.",
      ["$stmt = $pdo->prepare('INSERT INTO produits (nom, prix) VALUES (?, ?)');",
       "$stmt->execute([$nom, $prix]);", "$id = $pdo->lastInsertId();",
       "header('Location: produit.php?id=' . $id);", "exit;"],
      "Préparer, exécuter, récupérer l'id, rediriger, arrêter.")
order(n, "Écris le traitement d'une connexion.",
      ["$stmt = $pdo->prepare('SELECT id, mdp_hash FROM users WHERE login = ?');",
       "$stmt->execute([$login]);", "$user = $stmt->fetch();",
       "if ($user && password_verify($mdp, $user['mdp_hash'])) {",
       "    session_regenerate_id(true);", "    $_SESSION['user_id'] = $user['id'];", "}"],
      "Chercher l'utilisateur, vérifier le hash, régénérer l'id puis ranger en session.")

# 10 ──────────────────────────────────────────────────────────── upload
n = lesson("web-upload", "Envoi de fichiers", [
    sec("Le formulaire",
        "Obligatoire : `method=\"post\"` **et** `enctype=\"multipart/form-data\"`. "
        "Sans l'enctype, le fichier n'est pas transmis.",
        code="<form method=\"post\" enctype=\"multipart/form-data\">\n"
             "  <input type=\"file\" name=\"photo\">\n  <button>Envoyer</button>\n</form>"),
    sec("Le traitement",
        "Le fichier arrive dans `$_FILES['photo']` : `name`, `tmp_name`, `size`, "
        "`error`. On vérifie l'erreur, la taille et le type réel, on génère un nom "
        "sûr, puis on déplace avec `move_uploaded_file`.",
        code="$f = $_FILES['photo'];\nif ($f['error'] === UPLOAD_ERR_OK && $f['size'] < 2_000_000) {\n"
             "    $type = mime_content_type($f['tmp_name']);\n"
             "    if (in_array($type, ['image/jpeg', 'image/png'], true)) {\n"
             "        $nom = bin2hex(random_bytes(8)) . ($type === 'image/png' ? '.png' : '.jpg');\n"
             "        move_uploaded_file($f['tmp_name'], __DIR__ . '/uploads/' . $nom);\n    }\n}"),
])
mcq(n, "Le fichier n'arrive jamais dans `$_FILES`. Que manque-t-il ?", ["action",
    "enctype=\"multipart/form-data\"", "name sur le bouton", "Rien"], 1,
    "Sans cet enctype, seul le nom du fichier est (mal) transmis.",
    code="<form method=\"post\">\n  <input type=\"file\" name=\"photo\">\n</form>")
mcq(n, "Quelle fonction range le fichier envoyé dans son dossier final ?", ["copy()",
    "move_uploaded_file()", "rename()", "file_put_contents()"], 1,
    "Elle vérifie aussi que le fichier vient bien d'un envoi HTTP.")
tf(n, "On peut garder le nom d'origine du fichier envoyé tel quel.", False,
   "Il peut contenir ../ ou une extension .php : on génère un nom sûr.")
mcq(n, "Où PHP place-t-il le fichier pendant le traitement ?", ["$_FILES['photo']['name']",
    "$_FILES['photo']['tmp_name']", "$_POST['photo']", "uploads/"], 1,
    "C'est un fichier temporaire, supprimé à la fin du script si on ne le déplace pas.")

# 11 ──────────────────────────────────────────────────────────────── MVC
n = lesson("web-mvc", "Architecture MVC", [
    sec("Trois rôles",
        "**Modèle** : les données et les règles (requêtes PDO, calculs). **Vue** : "
        "l'affichage HTML, sans requête SQL. **Contrôleur** : reçoit la requête, "
        "appelle le modèle, choisit la vue et lui passe les données.",
        diagram="mvc"),
    sec("Contrôleur frontal",
        "Toutes les requêtes passent par **un seul point d'entrée** (`index.php`), qui "
        "lit par exemple `controller` et `action` dans l'URL et appelle la bonne "
        "méthode. Avantages : un seul endroit pour la session, la connexion, la "
        "sécurité.",
        code="// index.php?controller=produits&action=liste\n"
             "$action = $_GET['action'] ?? 'liste';\n$ctrl = new ProduitsController($pdo);\n"
             "$vue = $ctrl->$action();   // en vrai : vérifier que l'action est autorisée"),
    sec("Pourquoi ?",
        "Séparer les responsabilités : on change le HTML sans toucher au SQL, on teste "
        "le modèle sans navigateur, plusieurs personnes travaillent en parallèle. "
        "Les spécificités du framework vu en cours (YASMF) sont dans tes supports."),
])
mcq(n, "Dans MVC, qui exécute les requêtes SQL ?", ["La vue", "Le modèle", "Le contrôleur frontal",
    "Le navigateur"], 1, "La vue ne fait qu'afficher ce qu'on lui donne.", diagram="mvc")
mcq(n, "Le rôle du contrôleur :", ["Afficher le HTML", "Stocker les données",
    "Recevoir la requête, appeler le modèle, choisir la vue", "Hacher les mots de passe"], 2,
    "C'est le chef d'orchestre.")
tf(n, "Une vue peut contenir des requêtes SQL si c'est plus pratique.", False,
   "Ça casse la séparation des rôles : le SQL reste dans le modèle.")
mcq(n, "Un contrôleur frontal, c'est…", ["un contrôleur par page",
    "un point d'entrée unique qui aiguille toutes les requêtes", "un pare-feu", "une vue spéciale"], 1,
    "Souvent index.php, avec controller et action dans l'URL.")
mcq(n, "Avantage principal de MVC :", ["Le site est plus rapide", "Séparer données, logique et affichage",
    "Plus besoin de base", "Plus besoin de sessions"], 1,
    "On modifie une couche sans casser les autres.")
order(n, "Remets dans l'ordre le traitement d'une requête en MVC.",
      ["Le contrôleur frontal reçoit la requête", "Il appelle l'action du bon contrôleur",
       "Le contrôleur demande les données au modèle", "Le modèle interroge la base avec PDO",
       "Le contrôleur passe les données à la vue", "La vue produit le HTML"],
      "Requête → contrôleur → modèle → contrôleur → vue.", diagram="mvc")

# 12 ──────────────────────────────────────────────────────── méthode TP
n = lesson("web-tp", "Méthode TP noté", [
    sec("Avant de coder (5 min)",
        "Lis tout le sujet. Liste les pages et pour chacune : GET ou POST, ce qu'elle "
        "lit, ce qu'elle écrit, où elle redirige. Vérifie la structure de la base "
        "(noms exacts des colonnes)."),
    sec("La recette d'une page avec formulaire",
        "1. `require_once` de la connexion PDO (et `session_start()` si besoin).\n\n"
        "2. Si POST : récupérer avec `??`, `trim`, valider dans `$erreurs`.\n\n"
        "3. Si pas d'erreur : requête **préparée**, puis `header('Location: …'); exit;`.\n\n"
        "4. Sinon (ou en GET) : afficher le formulaire, re-rempli et **échappé**, avec "
        "les erreurs.",
        diagram="prg"),
    sec("Déboguer vite",
        "Active les erreurs en début de fichier pendant le TP. `var_dump($x)` pour voir "
        "une valeur et son type, `print_r($_POST)` pour voir ce que le formulaire "
        "envoie. Une page blanche = erreur PHP : regarde le message ou le journal.",
        code="ini_set('display_errors', '1');\nerror_reporting(E_ALL);\n\n"
             "echo '<pre>';\nprint_r($_POST);\necho '</pre>';"),
    sec("Checklist avant de rendre",
        "Chaque page protégée vérifie la session. Chaque saisie est validée en PHP. "
        "Chaque requête avec une donnée externe est préparée. Chaque affichage de donnée "
        "est échappé. Chaque `header('Location')` est suivi de `exit`. Les mots de passe "
        "sont hachés. Retire les `var_dump` de débogage."),
])
mcq(n, "Ta page est blanche après l'envoi du formulaire. Premier réflexe ?",
    ["Tout réécrire", "Afficher les erreurs PHP (display_errors) et relire le message",
     "Vider le cache", "Changer de navigateur"], 1, "Une page blanche cache presque toujours une erreur PHP.")
mcq(n, "Pour voir tout ce que le formulaire envoie :", ["echo $_POST;", "print_r($_POST);",
    "echo POST;", "var_dump(POST)"], 1,
    "echo d'un tableau affiche seulement « Array ». print_r ou var_dump montrent le contenu.")
mcq(n, "Qu'affiche ce code ?", ["Le contenu du tableau", "Array (avec un avertissement)",
    "Rien", "Une erreur fatale"], 1, "Utilise print_r ou var_dump pour un tableau.",
    code="$t = ['a', 'b'];\necho $t;")
mcq(n, "Quel bug contient ce traitement ?", ["Aucun", "Il manque exit après header",
    "Il faut GET", "Il faut fetch()"], 1,
    "Sans exit, le script continue et peut afficher ou exécuter du code non voulu.",
    code="if ($ok) {\n    header('Location: liste.php');\n}\necho '<h1>Formulaire</h1>';")
order(n, "Remets dans l'ordre la structure d'une page « ajout ».",
      ["require_once 'connexion.php';", "if ($_SERVER['REQUEST_METHOD'] === 'POST') {",
       "    $nom = trim($_POST['nom'] ?? '');", "    // valider, INSERT préparé, header + exit",
       "}", "// afficher le formulaire (échappé) et les erreurs"],
      "Connexion, traitement du POST (valider, enregistrer, rediriger), sinon affichage.")
mcq(n, "Quelle ligne contient une faille ?", ["Ligne 1", "Ligne 2", "Ligne 3", "Aucune"], 2,
    "Ligne 3 : nom affiché sans htmlspecialchars, faille XSS.",
    code="$stmt = $pdo->prepare('SELECT nom FROM users WHERE id = ?');  // 1\n"
         "$stmt->execute([$_GET['id']]);                              // 2\n"
         "echo 'Bonjour ' . $stmt->fetch()['nom'];                     // 3")

# ─────────────────────────────────────────────────────────────── écriture
pack = json.load(open("content/pack.json"))
pack["subjects"] = [s for s in pack["subjects"] if s["id"] != "R3.01"] + [SUBJECT]
pack["exercises"] = [e for e in pack["exercises"] if e["subject"] != "R3.01"] + exercises
pack["lessons"] = [l for l in pack.get("lessons", []) if l["subject"] != "R3.01"] + lessons
pack["version"] = "2026-12-15"
json.dump(pack, open("content/pack.json", "w"), ensure_ascii=False, indent=1)
print(len(lessons), "fiches,", len(exercises), "exercices R3.01")
