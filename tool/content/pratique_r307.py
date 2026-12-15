"""R3.07 : exercices pratiques (trous, ligne fautive, sortie, paires).

Appelé par r307_sql.py avant l'écriture du pack. Exercices reformulés à partir
des TP (pas de copie du cours) ; chaque exercice porte la notion de sa fiche.
"""


def add(K):
    N = lambda title: f"R3.07 · {title}"  # noqa: E731
    fill, bug, short, match = K.fill, K.bug, K.short, K.match

    # ── Créer les tables
    n = N("Créer les tables")
    fill(n, "Complète la table des articles.",
         "CREATE TABLE articles (\n  ID_ARTICLE INT ___ PRIMARY KEY,\n"
         "  CODE_ARTICLE VARCHAR(15) NOT NULL ___,\n  PRIX ___ NOT NULL,\n"
         "  CATEGORIE INT NOT NULL,\n  ___ (CATEGORIE) REFERENCES a_categories(ID_CATEGORIE)\n);",
         ["AUTO_INCREMENT", "UNIQUE", "DECIMAL(10,2)", "FOREIGN KEY"],
         "Identifiant technique auto-incrémenté, code métier unique, prix exact, clé étrangère.",
         distractors=["FLOAT", "INDEX", "PRIMARY"])
    bug(n, "Une ligne de cette table pose problème. Laquelle ?",
        ["CREATE TABLE clients (", "  ID_CLIENT INT AUTO_INCREMENT PRIMARY KEY,",
         "  NOM VARCHAR(40) NOT NULL,", "  CODE_POSTAL INT,", "  EMAIL VARCHAR(80) UNIQUE", ");"], 3,
        "Un code postal n'est pas un nombre : 01000 perdrait son zéro. On prend CHAR(5).")
    match(n, "Associe chaque donnée à son type.",
          [("Prix", "DECIMAL(10,2)"), ("Code-barres", "CHAR(13)"), ("Quantité", "INT"),
           ("Date de facture", "DATE"), ("Désignation", "VARCHAR(30)")],
          "Montant exact en DECIMAL, codes en texte, compteurs en INT.")
    short(n, "Quel jeu de caractères MySQL gère tous les caractères, emojis compris ?",
          ["utf8mb4"], "L'ancien utf8 de MySQL s'arrête à 3 octets par caractère ; utf8mb4 va jusqu'à 4.")

    # ── Requêtes et agrégats
    n = N("Requêtes et agrégats")
    fill(n, "Nombre d'articles par catégorie, seulement celles qui en ont plus de 5.",
         "SELECT CATEGORIE, COUNT(*) AS nb\nFROM articles\n___ CATEGORIE\n___ COUNT(*) > 5\n___ nb DESC;",
         ["GROUP BY", "HAVING", "ORDER BY"],
         "GROUP BY regroupe, HAVING filtre les groupes (après l'agrégat), ORDER BY trie.",
         distractors=["WHERE", "SORT BY"])
    bug(n, "Cette requête est refusée. Quelle ligne est fautive ?",
        ["SELECT CATEGORIE, COUNT(*) AS nb", "FROM articles", "WHERE COUNT(*) > 5", "GROUP BY CATEGORIE;"], 2,
        "WHERE filtre les lignes avant le regroupement : un agrégat n'y existe pas encore. On écrit HAVING COUNT(*) > 5 après GROUP BY.")
    short(n, "Combien de lignes renvoie `SELECT * FROM a CROSS JOIN b;` si `a` a 4 lignes et `b` 6 ?",
          ["24"], "Le produit cartésien associe chaque ligne de a à chaque ligne de b : 4 × 6.")
    match(n, "Associe chaque clause à son rôle.",
          [("WHERE", "filtre les lignes"), ("GROUP BY", "forme les groupes"),
           ("HAVING", "filtre les groupes"), ("ORDER BY", "trie le résultat")],
          "Ordre logique : FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY.")
    short(n, "Que renvoie `SELECT COUNT(TELEPHONE) FROM clients;` si 10 clients dont 3 sans téléphone (NULL) ?",
          ["7"], "COUNT(colonne) ignore les NULL ; COUNT(*) compterait 10.")
    fill(n, "Les clients qui n'ont jamais commandé.",
         "SELECT c.NOM\nFROM clients c\n___ JOIN factures_entetes f ON f.CLIENT = c.ID_CLIENT\nWHERE f.NO_FCT ___;",
         ["LEFT", "IS NULL"], "La jointure externe garde tous les clients ; ceux sans facture ont NULL côté facture.",
         distractors=["INNER", "= NULL"])

    # ── Fonctions SQL utiles
    n = N("Fonctions SQL utiles")
    short(n, "Que renvoie `SELECT CONCAT('FA', LPAD(42, 4, '0'));` ?", ["FA0042"],
          "LPAD complète 42 à 4 caractères (0042), CONCAT colle 'FA' devant.")
    short(n, "Que renvoie `SELECT DATE_FORMAT('2026-03-09', '%Y%m');` ?", ["202603"],
          "%Y : année sur 4 chiffres, %m : mois sur 2 chiffres. C'est le préfixe des numéros de facture.")
    short(n, "Que renvoie `SELECT LEFT('3000123', 3);` ?", ["300"], "Les 3 premiers caractères.")
    match(n, "Associe chaque fonction à ce qu'elle fait.",
          [("CURDATE()", "date du jour"), ("CURTIME()", "heure actuelle"),
           ("CURRENT_USER()", "compte connecté"), ("UPPER(ch)", "met en majuscules")],
          "Les trois premières remplissent le journal d'historisation (TP6).")

    # ── Procédures et fonctions stockées
    n = N("Procédures et fonctions stockées")
    fill(n, "Complète la procédure qui compte les clients d'une catégorie.",
         "DELIMITER //\nCREATE PROCEDURE compterClients(___ cat INT, ___ nb INT)\nBEGIN\n"
         "  SELECT COUNT(*) ___ nb FROM clients WHERE CATEGORIE = cat;\nEND //\nDELIMITER ;\n\n"
         "___ compterClients(2, @n);",
         ["IN", "OUT", "INTO", "CALL"],
         "cat entre (IN), nb sort (OUT) ; SELECT … INTO range le résultat ; une procédure s'appelle avec CALL.",
         distractors=["INOUT", "AS", "SELECT"])
    bug(n, "Cette fonction ne se crée pas. Quelle ligne est fautive ?",
        ["CREATE FUNCTION ttc(ht DECIMAL(10,2)) RETURNS DECIMAL(10,2)", "BEGIN",
         "  SET t = ht * 1.2;", "  DECLARE t DECIMAL(10,2);", "  RETURN t;", "END //"], 3,
        "Les DECLARE doivent être au tout début du bloc BEGIN, avant toute instruction.")
    short(n, "Que vaut `@r` après ce code ?", ["12"], "INOUT : v entre à 4, sort à 4 × 3 = 12.",
          code="CREATE PROCEDURE tripler(INOUT v INT)\nBEGIN\n  SET v = v * 3;\nEND //\n\nSET @r = 4;\nCALL tripler(@r);")
    match(n, "Associe chaque mode de paramètre à son sens.",
          [("IN", "entrée seulement"), ("OUT", "sortie seulement"), ("INOUT", "entrée et sortie")],
          "IN est le mode par défaut.")

    # ── Conditions, boucles et curseurs
    n = N("Conditions, boucles et curseurs")
    short(n, "Que vaut `s` à la fin ?", ["10"], "i vaut 1, 2, 3, 4 : s = 1 + 2 + 3 + 4 = 10, puis i = 5 arrête la boucle.",
          code="SET i = 1; SET s = 0;\nWHILE i <= 4 DO\n  SET s = s + i;\n  SET i = i + 1;\nEND WHILE;")
    short(n, "Combien de fois le corps s'exécute-t-il ?", ["1"],
          "REPEAT teste après : un passage, puis i = 11 rend la condition vraie et on sort.",
          code="SET i = 10;\nREPEAT\n  SET i = i + 1;\nUNTIL i > 5 END REPEAT;")
    fill(n, "Complète le parcours avec curseur.",
         "DECLARE fin INT DEFAULT 0;\nDECLARE p DECIMAL(10,2);\nDECLARE c ___ FOR SELECT PRIX FROM stockprix;\n"
         "DECLARE CONTINUE HANDLER FOR ___ SET fin = 1;\n___ c;\nFETCH c INTO p;\nWHILE fin = 0 DO\n"
         "  SET total = total + p;\n  ___ c INTO p;\nEND WHILE;\n___ c;",
         ["CURSOR", "NOT FOUND", "OPEN", "FETCH", "CLOSE"],
         "Déclarer le curseur et le handler, ouvrir, lire avant et en fin de boucle, fermer.",
         distractors=["SQLEXCEPTION", "READ"])
    bug(n, "Ce parcours additionne deux fois le dernier prix. Quelle ligne est en cause ?",
        ["OPEN c;", "WHILE fin = 0 DO", "  FETCH c INTO p;", "  SET total = total + p;", "END WHILE;", "CLOSE c;"], 2,
        "Le FETCH en début de boucle : après la dernière ligne, il lève fin = 1 mais p garde l'ancienne valeur, ajoutée une 2e fois. Lire avant la boucle puis en fin de boucle.")

    # ── Facture
    n = N("Fonction : numéro de facture")
    fill(n, "Complète la recherche du dernier numéro du mois.",
         "SET prefixe = ___(CURDATE(), '%Y%m');\nSELECT ___(NO_FCT) INTO maxi FROM factures_entetes\n"
         " WHERE NO_FCT LIKE ___(prefixe, '%');\nIF maxi IS NULL THEN\n  SET maxi = CONCAT(prefixe, '000');\nEND IF;",
         ["DATE_FORMAT", "MAX", "CONCAT"], "Préfixe AAAAMM, plus grand numéro qui commence par lui, sinon on part de 000.",
         distractors=["COUNT", "SUBSTRING", "NOW"])
    bug(n, "Le compteur ne repart pas à 001 en début de mois. Quelle ligne est fautive ?",
        ["SET prefixe = DATE_FORMAT(CURDATE(), '%Y%m');", "SELECT MAX(NO_FCT) INTO maxi FROM factures_entetes;",
         "IF maxi IS NULL THEN", "  SET maxi = CONCAT(prefixe, '000');", "END IF;", "RETURN maxi + 1;"], 1,
        "Sans WHERE NO_FCT LIKE CONCAT(prefixe, '%'), MAX prend le dernier numéro du mois précédent.")

    # ── EAN-13
    n = N("Code-barres EAN-13")
    short(n, "Un code-barres commence par 3. Pays et fabricant tiennent sur combien de chiffres ?", ["7"],
          "7 pour pays + fabricant, 5 pour le produit, 1 pour la clé : 13.")
    fill(n, "Complète la boucle du calcul de clé.",
         "WHILE i <= ___ DO\n  IF MOD(i, 2) = 1 THEN\n    SET s = s + SUBSTRING(code, i, 1);\n  ELSE\n"
         "    SET s = s + ___ * SUBSTRING(code, i, 1);\n  END IF;\n  SET i = i + 1;\nEND WHILE;\n"
         "SET cle = MOD(10 - MOD(s, ___), 10);",
         ["12", "3", "10"], "12 chiffres lus, rangs pairs × 3, clé = (10 − S mod 10) mod 10.",
         distractors=["13", "2", "11"])

    # ── Triggers
    n = N("Triggers")
    match(n, "Quelles lignes sont accessibles dans chaque trigger ?",
          [("INSERT", "NEW seulement"), ("UPDATE", "OLD et NEW"), ("DELETE", "OLD seulement")],
          "Une insertion n'a pas d'ancienne ligne, une suppression pas de nouvelle.")
    bug(n, "Ce trigger est refusé. Quelle ligne est fautive ?",
        ["CREATE TRIGGER trg_maj BEFORE INSERT ON clients", "FOR EACH ROW", "BEGIN",
         "  SET NEW.NOM = UPPER(OLD.NOM);", "END //"], 3,
        "Dans un INSERT il n'y a pas de OLD : on écrit SET NEW.NOM = UPPER(NEW.NOM).")
    fill(n, "Complète : mettre le nom en majuscules avant chaque insertion.",
         "CREATE TRIGGER trg_nom ___ INSERT ON clients\n___ EACH ROW\nBEGIN\n  SET ___.NOM = UPPER(NEW.NOM);\nEND //",
         ["BEFORE", "FOR", "NEW"], "BEFORE pour modifier la ligne avant écriture, FOR EACH ROW, et on modifie NEW.",
         distractors=["AFTER", "OLD"])

    # ── Historisation
    n = N("Trigger d'historisation")
    short(n, "Que vaut `NULL <=> NULL` ?", ["1", "vrai", "true"],
          "<=> compare aussi les NULL : deux NULL sont égaux (1). Avec = on obtiendrait NULL.")
    short(n, "Que vaut `'06' != NULL` ?", ["NULL"], "Toute comparaison classique avec NULL vaut NULL : le IF ne s'exécute pas.")
    match(n, "Associe chaque trigger à la lettre qu'il écrit dans MODE.",
          [("AFTER INSERT", "C"), ("AFTER UPDATE", "M"), ("AFTER DELETE", "S")],
          "Création, Modification, Suppression.")

    # ── PDO
    n = N("PDO : connexion et lecture")
    fill(n, "Complète la connexion.",
         "$dsn = 'mysql:host=localhost;dbname=mezabi3;___=utf8mb4';\n$options = [\n"
         "    PDO::ATTR_ERRMODE => PDO::___,\n    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC\n];\n"
         "$pdo = ___ PDO($dsn, $user, $pass, $options);",
         ["charset", "ERRMODE_EXCEPTION", "new"], "charset dans le DSN, erreurs en exceptions, puis new PDO.",
         distractors=["encoding", "ERRMODE_SILENT"])
    match(n, "Associe le mode de lecture à la façon de lire une colonne.",
          [("FETCH_ASSOC", "$l['NOM']"), ("FETCH_OBJ", "$l->NOM"), ("FETCH_NUM", "$l[0]")],
          "Le mode par défaut se règle avec ATTR_DEFAULT_FETCH_MODE.")
    bug(n, "Ce code affiche une erreur PHP. Quelle ligne est fautive ?",
        ["$pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_OBJ);",
         "$res = $pdo->query('SELECT NOM FROM clients');", "while ($l = $res->fetch()) {",
         "    echo $l['NOM'];", "}"], 3,
        "En FETCH_OBJ chaque ligne est un objet : on écrit $l->NOM.")

    # ── Requêtes préparées
    n = N("Requêtes préparées")
    fill(n, "Complète l'insertion préparée.",
         "$stmt = $pdo->___('INSERT INTO clients(NOM, VILLE) VALUES (:nom, :ville)');\n"
         "$stmt->___(['nom' => $nom, 'ville' => $ville]);\necho $pdo->___();",
         ["prepare", "execute", "lastInsertId"],
         "prepare envoie le modèle, execute les valeurs ; lastInsertId donne l'id auto-incrémenté créé.",
         distractors=["query", "exec", "rowCount"])
    bug(n, "Quelle ligne rend ce code vulnérable ?",
        ["$nom = $_GET['nom'];", "$sql = \"SELECT * FROM clients WHERE NOM = '$nom'\";",
         "$res = $pdo->query($sql);", "foreach ($res as $l) {", "    echo htmlspecialchars($l['NOM']);", "}"], 1,
        "La saisie est collée dans le SQL : injection possible. Il faut un marqueur :nom et prepare/execute.")
    short(n, "Combien de lignes renvoie `rowCount()` après un UPDATE qui touche 3 clients ?", ["3"],
          "rowCount donne le nombre de lignes touchées par la dernière requête.")

    # ── Injection
    n = N("Injection SQL")
    short(n, "On tape `' OR '1'='1` comme mot de passe dans une requête concaténée. Que devient la condition sur le mot de passe ?",
          ["toujours vraie", "vraie", "true"],
          "… WHERE MDP = '' OR '1'='1' : le OR rend la condition vraie pour toutes les lignes.")
    match(n, "Associe chaque risque à sa parade.",
          [("Injection SQL", "requête préparée"), ("XSS", "htmlspecialchars"),
           ("Mot de passe volé en base", "password_hash"), ("Erreur SQL silencieuse", "ERRMODE_EXCEPTION")],
          "Chaque attaque a sa protection, aucune ne remplace les autres.")

    # ── Transactions
    n = N("Transactions et appels de procédures")
    fill(n, "Complète la transaction (en-tête et lignes de facture).",
         "try {\n    $pdo->___();\n    $pdo->prepare($sqlEntete)->execute($entete);\n"
         "    $pdo->prepare($sqlLigne)->execute($ligne);\n    $pdo->___();\n} catch (PDOException $e) {\n"
         "    $pdo->___();\n    throw $e;\n}",
         ["beginTransaction", "commit", "rollBack"], "Tout ou rien : on valide si tout passe, on annule sinon.",
         distractors=["start", "save", "cancel"])
    short(n, "Quelle propriété d'une transaction garantit le « tout ou rien » ? (un mot)",
          ["atomicité", "atomicite", "atomicity"], "ACID : Atomicité, Cohérence, Isolation, Durabilité.")
    fill(n, "Appel d'une procédure avec paramètre de sortie.",
         "$pdo->prepare('CALL compterClients(:cat, @nb)')->execute(['cat' => 2]);\n"
         "$nb = $pdo->___('SELECT ___ AS nb')->fetch()['nb'];",
         ["query", "@nb"], "La sortie va dans une variable de session, qu'on relit avec un SELECT.",
         distractors=["prepare", "nb"])

    # ── Formulaire
    n = N("Valider un formulaire avant insertion")
    bug(n, "Quelle ligne laisse passer une valeur invalide ?",
        ["$erreurs = [];", "$qte = filter_input(INPUT_POST, 'qte', FILTER_VALIDATE_INT);",
         "if ($qte === false || $qte === null || $qte <= 0) {", "    $erreurs[] = 'Quantité invalide';", "}",
         "if (count($erreurs) >= 0) {", "    insererLigne($pdo, $qte);", "}"], 5,
        "count >= 0 est toujours vrai : on insère même avec des erreurs. Il faut count($erreurs) === 0.")
    short(n, "Que renvoie `filter_var('12abc', FILTER_VALIDATE_INT)` ?", ["false"],
          "La chaîne n'est pas un entier complet : la validation échoue et renvoie false.")
