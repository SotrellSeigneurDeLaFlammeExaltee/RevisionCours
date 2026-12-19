"""R3.07 SQL dans un langage de programmation : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault (M. Rous, TP1 à TP6, démos PDO),
reformulées : aucune copie du cours. Lancer depuis la racine du repo :
    python3 tool/content/r307_sql.py
"""

from kit import Kit, sec

K = Kit("R3.07", "SQL et programmation", "#F43F5E")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────────────────── LDD (TP1)
n = lesson("sql-ldd", "Créer les tables", [
    sec("Base et encodage",
        "On crée la base en **`utf8mb4`** : il gère tous les caractères, accents et emojis "
        "compris (l'ancien `utf8` de MySQL ne les gère pas tous).",
        code="CREATE DATABASE mezabi CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"),
    sec("Clés",
        "Une **clé primaire** identifie une ligne et ne doit jamais changer. Si un code métier "
        "peut être modifié (code article), on ajoute un **identifiant technique** "
        "`INT AUTO_INCREMENT PRIMARY KEY` et on garde le code en `UNIQUE`.\n\n"
        "Une **clé étrangère** (`FOREIGN KEY ... REFERENCES`) oblige la valeur à exister dans "
        "l'autre table.",
        code="CREATE TABLE articles (\n  ID_ARTICLE   INT AUTO_INCREMENT PRIMARY KEY,\n"
             "  CODE_ARTICLE VARCHAR(15) NOT NULL UNIQUE,\n  DESIGNATION  VARCHAR(30) NOT NULL,\n"
             "  CATEGORIE    INT NOT NULL,\n"
             "  FOREIGN KEY (CATEGORIE) REFERENCES a_categories(ID_CATEGORIE)\n);"),
    sec("Bien choisir les types",
        "**Prix** : `DECIMAL(10,2)`, jamais `FLOAT` (erreurs d'arrondi). **Code-barres, code "
        "postal, téléphone** : `CHAR`/`VARCHAR`, ce ne sont pas des nombres (zéros en tête, "
        "aucun calcul).\n\n"
        "Si une donnée dépend de plusieurs choses (le prix dépend de l'article, de la couleur "
        "**et** de la taille), on crée une table à **clé composée** sur ces trois colonnes.\n\n"
        "Devis et factures : une table **en-tête** (numéro, client, date) et une table "
        "**lignes** (article, quantité, prix)."),
])
mcq(n, "Quel type pour un prix ?", ["FLOAT", "DECIMAL(10,2)", "INT", "VARCHAR(10)"], 1,
    "DECIMAL est exact : pas d'erreur d'arrondi sur les montants.")
mcq(n, "Quel type pour un code postal comme 09100 ?", ["INT", "DECIMAL(5,0)", "CHAR(5)", "FLOAT"], 2,
    "Un INT perdrait le zéro en tête, et on ne calcule jamais avec un code postal.")
mcq(n, "Le code article peut être modifié par l'entreprise. Quelle clé primaire ?",
    ["CODE_ARTICLE", "Un ID technique AUTO_INCREMENT, le code en UNIQUE", "DESIGNATION", "Pas de clé primaire"], 1,
    "Une clé primaire ne doit jamais changer : sinon il faudrait mettre à jour toutes les clés étrangères.")
mcq(n, "Le prix d'un article dépend de sa couleur et de sa taille. Où le ranger ?",
    ["Dans articles", "Dans une table stocksPrix à clé (article, couleur, taille)", "Dans couleurs", "Dans tailles"], 1,
    "Une donnée va dans la table dont la clé détermine sa valeur.")
mcq(n, "Pourquoi `utf8mb4` plutôt que `utf8` dans MySQL ?", ["C'est plus rapide",
    "Il stocke tous les caractères Unicode, emojis compris", "Il interdit les accents", "Il compresse les données"], 1,
    "L'utf8 historique de MySQL s'arrête à 3 octets par caractère.")
mcq(n, "Une facture contient plusieurs articles. Quel schéma ?",
    ["Une table factures avec ARTICLE1, ARTICLE2…", "factures_entetes + factures_lignes",
     "Une table par facture", "Les articles dans une colonne texte séparée par des virgules"], 1,
    "En-tête (numéro, client, date) et une ligne par article facturé.")
tf(n, "Une clé étrangère empêche d'insérer une catégorie qui n'existe pas dans la table des catégories.", True,
   "C'est l'intégrité référentielle.")


# 2 ─────────────────────────────────────────────────────── LMD (TP2)
n = lesson("sql-lmd", "Requêtes et agrégats", [
    sec("Écrire",
        "`INSERT` peut ajouter **plusieurs lignes** d'un coup. `UPDATE` sans `WHERE` touche "
        "**toutes** les lignes. Pour supprimer, on commence par les tables qui **référencent** "
        "(lignes, stocks), puis les tables référencées.",
        code="INSERT INTO a_couleurs (DESIGNATION) VALUES ('Rouge'), ('Vert'), ('Bleu');\n"
             "UPDATE stocksprix SET PRIX = PRIX * 0.9;   -- -10 % sur tout\n"
             "DELETE FROM stocksprix WHERE STOCK = 0;"),
    sec("Lire",
        "**Jointure** pour afficher un libellé au lieu d'un ID. **Sous-requête** pour ne pas "
        "taper une valeur en dur. Une expression peut être nommée avec `AS`.",
        code="SELECT A.CODE_ARTICLE, C.DESIGNATION\n  FROM articles A\n"
             "  JOIN a_categories C ON A.CATEGORIE = C.ID_CATEGORIE;\n\n"
             "SELECT * FROM stocksprix WHERE PRIX = (SELECT MAX(PRIX) FROM stocksprix);"),
    sec("Agréger",
        "`SUM`, `COUNT`, `MAX`, `MIN`, `AVG` résument plusieurs lignes. Avec `GROUP BY`, on "
        "obtient un résultat **par groupe**. Règle : **toute colonne affichée hors agrégat "
        "doit être dans le `GROUP BY`**. Pour filtrer sur un agrégat : `HAVING`, pas `WHERE`.",
        code="SELECT E.NO_FCT, C.NOM_MAGASIN, SUM(L.QUANTITE * L.PRIX) AS MONTANT\n"
             "  FROM factures_entetes E\n  JOIN clients C ON E.CLIENT = C.ID_CLIENT\n"
             "  JOIN factures_lignes L ON L.NO_FCT = E.NO_FCT\n GROUP BY E.NO_FCT, C.NOM_MAGASIN;"),
])
mcq(n, "Que fait cette requête ?", ["Baisse le prix d'un article de 10 %", "Baisse tous les prix de 10 %",
    "Met tous les prix à 0,9", "Erreur : WHERE obligatoire"], 1,
    "Sans WHERE, l'UPDATE touche toutes les lignes.", code="UPDATE stocksprix SET PRIX = PRIX * 0.9;")
mcq(n, "Comment trouver les articles les plus chers sans taper le prix en dur ?",
    ["WHERE PRIX = MAX(PRIX)", "WHERE PRIX = (SELECT MAX(PRIX) FROM stocksprix)", "ORDER BY PRIX LIMIT 0", "GROUP BY MAX"], 1,
    "Un agrégat ne peut pas être dans un WHERE directement : on passe par une sous-requête.")
mcq(n, "Pourquoi cette requête est-elle refusée (ou fausse) ?", ["SUM n'existe pas",
    "C.NOM_MAGASIN est affiché mais absent du GROUP BY", "Il manque ORDER BY", "JOIN interdit avec SUM"], 1,
    "Toute colonne hors agrégat doit être dans le GROUP BY.",
    code="SELECT E.NO_FCT, C.NOM_MAGASIN, SUM(L.QUANTITE * L.PRIX)\n  FROM factures_entetes E\n"
         "  JOIN clients C ON E.CLIENT = C.ID_CLIENT\n  JOIN factures_lignes L ON L.NO_FCT = E.NO_FCT\n GROUP BY E.NO_FCT;")
mcq(n, "Pour ne garder que les factures dont le total dépasse 1000 :", ["WHERE SUM(...) > 1000",
    "HAVING SUM(L.QUANTITE * L.PRIX) > 1000", "ORDER BY 1000", "LIMIT 1000"], 1,
    "WHERE filtre les lignes avant le regroupement, HAVING filtre les groupes.")
mcq(n, "Dans quel ordre supprimer un client et ses factures ?",
    ["Client, puis en-têtes, puis lignes", "Lignes, puis en-têtes, puis client", "N'importe lequel", "En-têtes, puis client, puis lignes"], 1,
    "On supprime d'abord ce qui référence, sinon la clé étrangère bloque.")
mcq(n, "Combien de lignes insère cette requête ?", ["1", "3", "0, erreur de syntaxe", "Autant que de couleurs existantes"], 1,
    "Un INSERT peut avoir plusieurs groupes de VALUES.",
    code="INSERT INTO a_couleurs (DESIGNATION) VALUES ('Rouge'), ('Vert'), ('Bleu');")
mcq(n, "Pour afficher le nom de la catégorie à côté de chaque article :", ["Une sous-requête dans FROM uniquement",
    "Une jointure articles ↔ a_categories sur l'ID de catégorie", "GROUP BY CATEGORIE", "UNION"], 1,
    "JOIN ... ON A.CATEGORIE = C.ID_CATEGORIE.")
order(n, "Remets dans l'ordre la requête du total par facture.",
      ["SELECT E.NO_FCT, SUM(L.QUANTITE * L.PRIX) AS MONTANT", "  FROM factures_entetes E",
       "  JOIN factures_lignes L ON L.NO_FCT = E.NO_FCT", " WHERE E.DATE_FCT >= '2026-01-01'",
       " GROUP BY E.NO_FCT", "HAVING MONTANT > 1000", " ORDER BY MONTANT DESC;"],
      "SELECT, FROM, JOIN, WHERE, GROUP BY, HAVING, ORDER BY.")
tf(n, "`COUNT(*)` compte aussi les lignes qui contiennent des NULL.", True,
   "COUNT(*) compte les lignes ; COUNT(colonne) ignore les NULL de cette colonne.")


# 3 ───────────────────────────────────────── Fonctions SQL utiles
n = lesson("sql-fonctions", "Fonctions SQL utiles", [
    sec("Dates et contexte",
        "`CURDATE()` date du jour, `CURTIME()` heure, `CURRENT_USER()` utilisateur connecté. "
        "`DATE_FORMAT(d, '%d/%m/%Y')` formate une date ; `'%Y%m'` donne par exemple `202612`."),
    sec("Calculs",
        "`DIV` : division entière (`83 DIV 10` = 8). `MOD` : reste (`MOD(83, 10)` = 3, "
        "s'écrit aussi `83 MOD 10`). Utiles pour découper un nombre chiffre par chiffre."),
    sec("Chaînes",
        "`SUBSTRING(ch, depart, longueur)` : **les positions commencent à 1**. `CONCAT(a, b, …)` "
        "colle des chaînes. `LEFT(ch, n)` : les n premiers caractères. `LPAD(ch, n, '0')` "
        "complète à gauche (`LPAD(42, 5, '0')` = `00042`).",
        code="SELECT SUBSTRING('300012', 2, 3);   -- '000'\nSELECT LPAD(7, 3, '0');            -- '007'\n"
             "SELECT CONCAT('2026', '12', '001'); -- '202612001'"),
    sec("NULL et dernier ID",
        "On teste l'absence de valeur avec **`IS NULL`**, jamais `= NULL` (toujours inconnu). "
        "`LAST_INSERT_ID()` donne l'ID `AUTO_INCREMENT` créé par le dernier `INSERT` de la connexion."),
])
mcq(n, "Que vaut `83 DIV 10` ?", ["8.3", "8", "3", "830"], 1, "DIV est la division entière.")
mcq(n, "Que vaut `MOD(83, 10)` ?", ["8", "3", "0.3", "830"], 1, "Le reste de 83 divisé par 10.")
mcq(n, "Que vaut `SUBSTRING('ABCDEF', 2, 3)` ?", ["'BCD'", "'CDE'", "'ABC'", "'BC'"], 0,
    "On part de la position 2 (B), sur 3 caractères.")
mcq(n, "Que vaut `LPAD(42, 5, '0')` ?", ["'42000'", "'00042'", "42", "'0042'"], 1, "Complète à gauche jusqu'à 5 caractères.")
mcq(n, "Le 15 décembre 2026, `DATE_FORMAT(CURDATE(), '%Y%m')` vaut…", ["'2026-12'", "'202612'", "'122026'", "'15/12/2026'"], 1,
    "%Y année sur 4 chiffres, %m mois sur 2.")
mcq(n, "Comment tester qu'une variable n'a pas de valeur ?", ["IF x = NULL THEN", "IF x IS NULL THEN", "IF x == '' THEN", "IF NOT x THEN"], 1,
    "x = NULL vaut toujours NULL, jamais vrai.")
mcq(n, "Quelle fonction donne l'identifiant AUTO_INCREMENT qui vient d'être créé ?",
    ["MAX(ID)", "LAST_INSERT_ID()", "CURRENT_ID()", "ROW_COUNT()"], 1,
    "MAX(ID) peut renvoyer l'ID inséré par quelqu'un d'autre au même moment.")
mcq(n, "Quelle fonction donne l'utilisateur MySQL connecté (utile dans un journal) ?",
    ["USER_NAME()", "CURRENT_USER()", "WHOAMI()", "SESSION_ID()"], 1, "Par exemple root@localhost.")
tf(n, "En SQL, `SUBSTRING` numérote les caractères à partir de 0.", False, "À partir de 1, contrairement à PHP ou Java.")


# 4 ───────────────────────────────── Procédures et fonctions stockées
n = lesson("sql-stock", "Procédures et fonctions stockées", [
    sec("Procédure ou fonction ?",
        "Une **procédure** (`CREATE PROCEDURE`) s'appelle avec **`CALL`** ; elle peut faire des "
        "`SELECT` et a des paramètres `IN`, `OUT`, `INOUT`.\n\n"
        "Une **fonction** (`CREATE FUNCTION ... RETURNS type`) renvoie **une valeur** avec "
        "`RETURN` et s'utilise **dans une requête** : `SELECT cherOuPas(PRIX) FROM stockprix;`."),
    sec("DELIMITER",
        "Le corps contient des `;`. On change donc de délimiteur avant la création pour que "
        "le client n'envoie pas la commande au premier `;`, puis on le remet. On place un "
        "`DROP ... IF EXISTS` avant chaque création.",
        code="DELIMITER //\nDROP PROCEDURE IF EXISTS compterPersonnes //\n"
             "CREATE PROCEDURE compterPersonnes()\nBEGIN\n  DECLARE x INT;\n"
             "  SELECT COUNT(*) INTO x FROM personnes;\n  SELECT x AS nbP;\nEND //\nDELIMITER ;\n\n"
             "CALL compterPersonnes();"),
    sec("Variables",
        "**Locales** : `DECLARE x INT DEFAULT 2;` **au début** du `BEGIN`, puis `SET x = …;`. "
        "Elles disparaissent à la fin du bloc.\n\n"
        "**De session** : `SET @total = 0;`, sans `DECLARE`, avec `@`. Elles durent toute la connexion.\n\n"
        "`SELECT col INTO var FROM … WHERE …;` range un résultat dans une variable : la requête "
        "doit renvoyer **une seule ligne**."),
    sec("Paramètres",
        "`IN` (par défaut) : valeur d'entrée, une modification ne sort pas. `OUT` : la procédure "
        "écrit le résultat dedans. `INOUT` : les deux. À l'appel, on passe des variables de "
        "session pour récupérer les sorties.",
        code="CREATE PROCEDURE carre(IN n INT, OUT res INT)\nBEGIN\n  SET res = n * n;\nEND\n\n"
             "CALL carre(7, @r);\nSELECT @r;   -- 49"),
])
mcq(n, "Comment exécute-t-on une procédure stockée ?", ["SELECT maProc();", "CALL maProc();", "EXEC maProc;", "RUN maProc();"], 1,
    "Une fonction s'utilise dans un SELECT, une procédure s'appelle avec CALL.")
mcq(n, "Quelle différence principale entre fonction et procédure stockée ?",
    ["Aucune", "La fonction renvoie une valeur (RETURN) et s'utilise dans une requête",
     "La procédure est plus rapide", "La fonction ne peut pas avoir de paramètre"], 1,
    "CREATE FUNCTION ... RETURNS type, puis SELECT maFonction(...).")
mcq(n, "À quoi sert `DELIMITER //` ?", ["À commenter le code", "À ce que les ; du corps ne terminent pas la commande CREATE",
    "À séparer deux bases", "À déclarer une variable"], 1, "On le remet ensuite avec DELIMITER ;")
mcq(n, "Où doit-on placer les `DECLARE` de variables locales ?", ["N'importe où", "Au début du bloc BEGIN … END",
    "Après le END", "Avant DELIMITER"], 1, "MySQL exige les DECLARE en tête du bloc.")
mcq(n, "Quelle variable est **de session** ?", ["DECLARE total INT;", "@total", "total", "OUT total"], 1,
    "Le @ marque une variable de session, qui vit tant que la connexion est ouverte.")
mcq(n, "Après ces lignes, que vaut `@r` ?", ["7", "14", "49", "NULL"], 2, "OUT : la procédure écrit dans @r.",
    code="CREATE PROCEDURE carre(IN n INT, OUT res INT)\nBEGIN\n  SET res = n * n;\nEND\n\nCALL carre(7, @r);")
mcq(n, "Ce paramètre est modifié dans la procédure. Que vaut `@x` après l'appel ?", ["5", "10", "NULL", "Erreur"], 0,
    "IN : la modification reste à l'intérieur de la procédure.",
    code="CREATE PROCEDURE doubler(IN v INT)\nBEGIN\n  SET v = v * 2;\nEND\n\nSET @x = 5;\nCALL doubler(@x);")
mcq(n, "Quel mode pour un paramètre lu **et** modifié par la procédure ?", ["IN", "OUT", "INOUT", "REF"], 2,
    "INOUT : entrée et sortie.")
mcq(n, "`SELECT PRIX INTO p FROM stockprix;` sur une table de 50 lignes :", ["p reçoit le premier prix",
    "p reçoit la somme", "Erreur : le SELECT INTO doit renvoyer une seule ligne", "p reçoit une liste"], 2,
    "Il faut un WHERE (ou un agrégat) qui garantit une ligne.")
mcq(n, "Comment utiliser une fonction stockée `cherOuPas(prix)` ?", ["CALL cherOuPas(PRIX);",
    "SELECT cherOuPas(S.PRIX) FROM stockprix S;", "EXEC cherOuPas;", "On ne peut pas l'utiliser en SQL"], 1,
    "Une fonction s'utilise comme une fonction SQL native.")
order(n, "Remets dans l'ordre la création d'une procédure.",
      ["DELIMITER //", "DROP PROCEDURE IF EXISTS compterPersonnes //", "CREATE PROCEDURE compterPersonnes()",
       "BEGIN", "  SELECT COUNT(*) AS nb FROM personnes;", "END //", "DELIMITER ;"],
      "Changer de délimiteur, supprimer l'ancienne version, créer, remettre le délimiteur.")
tf(n, "Une variable de session `@v` doit être déclarée avec `DECLARE`.", False, "On l'affecte directement : SET @v = 1;")


# 5 ──────────────────────────────────────────── Contrôle et curseurs
n = lesson("sql-controle", "Conditions, boucles et curseurs", [
    sec("Conditions",
        "`IF … THEN … ELSEIF … THEN … ELSE … END IF;`\n\n"
        "`CASE` type 1 compare une valeur : `CASE v WHEN 100 THEN … END CASE;`. Type 2 teste "
        "des conditions : `CASE WHEN prix > 50 THEN … ELSE … END CASE;`.",
        code="IF prix > 100 THEN\n  SET res = 'cher';\nELSEIF prix > 20 THEN\n  SET res = 'moyen';\n"
             "ELSE\n  SET res = 'pas cher';\nEND IF;"),
    sec("Boucles",
        "`WHILE cond DO … END WHILE;` teste **avant** : peut ne jamais s'exécuter.\n\n"
        "`REPEAT … UNTIL cond END REPEAT;` teste **après** : s'exécute **au moins une fois**, et "
        "s'arrête quand la condition devient vraie.",
        code="SET i = 1;\nWHILE i <= 12 DO\n  SET i = i + 1;\nEND WHILE;"),
    sec("Curseurs",
        "Un **curseur** parcourt ligne par ligne le résultat d'un `SELECT`. Ordre : déclarer "
        "les variables, le curseur, puis le **handler** qui lève un drapeau quand il n'y a "
        "plus de ligne. Ensuite `OPEN`, boucle de `FETCH`, `CLOSE`.",
        code="DECLARE fin INT DEFAULT 0;\nDECLARE p DECIMAL(10,2);\n"
             "DECLARE c CURSOR FOR SELECT PRIX FROM stockprix;\n"
             "DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin = 1;\nOPEN c;\nFETCH c INTO p;\n"
             "WHILE fin = 0 DO\n  -- traiter p\n  FETCH c INTO p;\nEND WHILE;\nCLOSE c;"),
])
mcq(n, "Quelle boucle s'exécute toujours au moins une fois ?", ["WHILE", "REPEAT … UNTIL", "FOR", "Aucune"], 1,
    "REPEAT teste la condition à la fin.")
mcq(n, "`REPEAT … UNTIL cond` s'arrête quand…", ["cond est fausse", "cond est vraie", "après 10 tours", "le curseur est fermé"], 1,
    "UNTIL = jusqu'à ce que la condition soit vraie.")
mcq(n, "Que vaut `res` pour un prix de 30 ?", ["'cher'", "'moyen'", "'pas cher'", "NULL"], 1,
    "30 n'est pas > 100, mais est > 20.",
    code="IF prix > 100 THEN SET res = 'cher';\nELSEIF prix > 20 THEN SET res = 'moyen';\nELSE SET res = 'pas cher';\nEND IF;")
mcq(n, "Combien de tours fait cette boucle ?", ["0", "3", "4", "Infinie"], 1, "i vaut 1, 2, 3 puis 4 : la condition devient fausse.",
    code="SET i = 1;\nWHILE i <= 3 DO\n  SET i = i + 1;\nEND WHILE;")
mcq(n, "Cette boucle ne s'arrête jamais. Pourquoi ?", ["WHILE est mal écrit", "i n'est jamais modifié dans la boucle",
    "Il manque CLOSE", "DO est en trop"], 1, "Sans SET i = i + 1, la condition reste vraie.",
    code="SET i = 1;\nWHILE i <= 3 DO\n  SET total = total + i;\nEND WHILE;")
mcq(n, "À quoi sert `DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin = 1;` ?",
    ["À ignorer les erreurs SQL", "À lever un drapeau quand le curseur n'a plus de ligne", "À fermer la connexion", "À créer un index"], 1,
    "Le FETCH suivant la dernière ligne déclenche NOT FOUND.")
mcq(n, "Que fait `FETCH c INTO p;` ?", ["Ouvre le curseur", "Lit la ligne suivante du curseur dans p", "Compte les lignes", "Ferme le curseur"], 1,
    "Une ligne à chaque appel.")
order(n, "Remets dans l'ordre l'utilisation d'un curseur.",
      ["DECLARE fin INT DEFAULT 0;", "DECLARE c CURSOR FOR SELECT PRIX FROM stockprix;",
       "DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin = 1;", "OPEN c;", "FETCH c INTO p;  -- dans une boucle tant que fin = 0",
       "CLOSE c;"],
      "Variables, curseur, handler (dans cet ordre de déclaration), puis OPEN, FETCH, CLOSE.")
tf(n, "Avec `CASE` de type 2, chaque `WHEN` contient une condition complète (`WHEN prix > 50 THEN`).", True,
   "Le type 1 compare une seule valeur à des constantes.")


# 6 ───────────────────────────────────────── Fonction numéro de facture
n = lesson("sql-facture", "Fonction : numéro de facture", [
    sec("Le besoin (TP3)",
        "Créer l'en-tête d'une facture et renvoyer son numéro au format **`AAAAMMXXX`** : "
        "année, mois, puis un compteur sur 3 chiffres qui **repart à 001 chaque mois**."),
    sec("L'algorithme",
        "1. Préfixe du mois : `DATE_FORMAT(CURDATE(), '%Y%m')`.\n\n"
        "2. Plus grand numéro qui commence par ce préfixe : `MAX` avec `LIKE CONCAT(prefixe, '%')`.\n\n"
        "3. Aucun (`IS NULL`) : partir de `AAAAMM000`.\n\n"
        "4. Ajouter 1, insérer l'en-tête, renvoyer le numéro.",
        code="CREATE FUNCTION genereFacture(idClient INT) RETURNS INT\nBEGIN\n"
             "  DECLARE maxi INT;\n  DECLARE prefixe VARCHAR(6);\n"
             "  SET prefixe = DATE_FORMAT(CURDATE(), '%Y%m');\n"
             "  SELECT MAX(NO_FCT) INTO maxi FROM factures_entetes\n   WHERE NO_FCT LIKE CONCAT(prefixe, '%');\n"
             "  IF maxi IS NULL THEN\n    SET maxi = CONCAT(prefixe, '000');\n  END IF;\n"
             "  INSERT INTO factures_entetes(CLIENT, NO_FCT, DATE_FCT)\n       VALUES (idClient, maxi + 1, CURDATE());\n"
             "  RETURN maxi + 1;\nEND"),
    sec("À savoir",
        "On l'appelle dans une requête : `SELECT genereFacture(1);`. Si MySQL refuse de créer "
        "une fonction (journal binaire actif), on lance une fois "
        "`SET GLOBAL log_bin_trust_function_creators = 1;`."),
])
mcq(n, "En décembre 2026, la plus grande facture du mois est 202612007. Numéro suivant ?",
    ["202612008", "202701001", "202612001", "2026120071"], 0, "maxi + 1.")
mcq(n, "Première facture de janvier 2027 (aucune facture ce mois-ci) ?", ["202701000", "202701001", "202612001", "1"], 1,
    "maxi est NULL, on part de 202701000, puis + 1.")
mcq(n, "Pourquoi `LIKE CONCAT(prefixe, '%')` ?", ["Pour trier", "Pour ne regarder que les factures du mois en cours",
    "Pour concaténer les numéros", "Pour éviter une injection"], 1, "Le compteur repart à chaque nouveau mois.")
mcq(n, "Que se passe-t-il sans le bloc `IF maxi IS NULL` pour le premier mois ?",
    ["Le numéro vaut 1", "maxi + 1 vaut NULL : facture sans numéro", "Erreur de syntaxe", "Rien de spécial"], 1,
    "NULL + 1 = NULL.")
mcq(n, "Comment appelle-t-on cette fonction pour le client 1 ?", ["CALL genereFacture(1);", "SELECT genereFacture(1);",
    "EXEC genereFacture 1;", "genereFacture(1);"], 1, "Une fonction s'utilise dans un SELECT.")
order(n, "Remets dans l'ordre le corps de la fonction.",
      ["SET prefixe = DATE_FORMAT(CURDATE(), '%Y%m');",
       "SELECT MAX(NO_FCT) INTO maxi FROM factures_entetes WHERE NO_FCT LIKE CONCAT(prefixe, '%');",
       "IF maxi IS NULL THEN SET maxi = CONCAT(prefixe, '000'); END IF;",
       "INSERT INTO factures_entetes(CLIENT, NO_FCT, DATE_FCT) VALUES (idClient, maxi + 1, CURDATE());",
       "RETURN maxi + 1;"],
      "Préfixe, maximum du mois, cas du premier numéro, insertion, retour.")


# 7 ──────────────────────────────────────────────────────── EAN-13
n = lesson("sql-ean13", "Code-barres EAN-13", [
    sec("Structure",
        "13 chiffres : 7 pour le pays et le fabricant (300 à 379 = France), 5 pour le produit, "
        "et une **clé de contrôle** qui détecte une erreur de lecture."),
    sec("Calcul de la clé",
        "Sur les 12 premiers chiffres, de gauche à droite : rang **impair × 1**, rang **pair × 3**. "
        "On additionne (somme S), puis **clé = (10 − S MOD 10) MOD 10**.\n\n"
        "Exemple `300012300001` : S = 3+0+0+0+1+6+3+0+0+0+0+3 = 16, clé = (10 − 6) MOD 10 = **4**.\n\n"
        "Le dernier `MOD 10` sert quand S est multiple de 10 : la clé vaut 0, pas 10."),
    sec("En SQL (TP3)",
        "`genereCodeBarre()` lit le début du code et le dernier numéro dans une table "
        "`parametres`, incrémente ce numéro, le complète à 5 chiffres, puis calcule la clé dans "
        "une boucle `WHILE` avec `SUBSTRING`.",
        code="SET i = 1; SET s = 0;\nWHILE i <= 12 DO\n  IF MOD(i, 2) = 1 THEN\n"
             "    SET s = s + SUBSTRING(code, i, 1);\n  ELSE\n    SET s = s + 3 * SUBSTRING(code, i, 1);\n"
             "  END IF;\n  SET i = i + 1;\nEND WHILE;\nSET cle = MOD(10 - MOD(s, 10), 10);"),
])
mcq(n, "Clé du code `300012300001` ?", ["6", "4", "0", "1"], 1, "S = 16 ; (10 − 6) MOD 10 = 4.")
mcq(n, "Si S = 40, que vaut la clé ?", ["10", "0", "4", "6"], 1, "(10 − 0) MOD 10 = 0 : c'est le rôle du dernier MOD.")
mcq(n, "Si S = 57, que vaut la clé ?", ["7", "3", "5", "0"], 1, "57 MOD 10 = 7 ; 10 − 7 = 3.")
mcq(n, "Quel coefficient pour le 2e chiffre ?", ["1", "2", "3", "0"], 2, "Rangs pairs × 3, rangs impairs × 1.")
mcq(n, "Quelle fonction complète le numéro produit 42 en '00042' ?", ["CONCAT(42, '000')", "LPAD(42, 5, '0')",
    "LEFT(42, 5)", "SUBSTRING(42, 1, 5)"], 1, "LPAD complète à gauche.")
mcq(n, "Que lit `SUBSTRING(code, i, 1)` ?", ["Les i premiers chiffres", "Le i-ème chiffre", "Le chiffre i fois", "La clé"], 1,
    "Un seul caractère à la position i.")
tf(n, "On stocke un code-barres EAN-13 dans une colonne `BIGINT`.", False,
   "C'est un identifiant, pas un nombre : CHAR(13) garde les zéros de tête.")


# 8 ──────────────────────────────────────────────────────── Triggers
n = lesson("sql-trigger", "Triggers", [
    sec("Principe",
        "Un **trigger** (déclencheur) s'exécute **tout seul** quand une ligne d'une table est "
        "insérée, modifiée ou supprimée. On ne l'appelle jamais.\n\n"
        "**Moment** : `BEFORE` (corriger ou refuser la donnée) ou `AFTER` (tracer). "
        "**Événement** : `INSERT`, `UPDATE` ou `DELETE`. `FOR EACH ROW` : une exécution par ligne touchée.",
        code="DELIMITER //\nDROP TRIGGER IF EXISTS trg_clients_upd //\n"
             "CREATE TRIGGER trg_clients_upd AFTER UPDATE ON clients\nFOR EACH ROW\nBEGIN\n"
             "  -- instructions\nEND //\nDELIMITER ;"),
    sec("OLD et NEW",
        "`INSERT` : seulement **NEW** (la ligne créée). `UPDATE` : **OLD** (avant) et **NEW** "
        "(après). `DELETE` : seulement **OLD** (la ligne supprimée).\n\n"
        "On lit une colonne avec `OLD.TELEPHONE`, `NEW.TELEPHONE`. Dans un `BEFORE`, on peut "
        "modifier la ligne avant écriture : `SET NEW.NOM = UPPER(NEW.NOM);`."),
    sec("Usages",
        "Historiser les modifications, tenir un stock ou un total à jour, interdire une opération."),
])
mcq(n, "Dans un trigger `AFTER DELETE`, quelle pseudo-ligne existe ?", ["NEW", "OLD", "Les deux", "Aucune"], 1,
    "La ligne supprimée est dans OLD.")
mcq(n, "Dans un trigger `AFTER INSERT`, quelle pseudo-ligne existe ?", ["NEW", "OLD", "Les deux", "Aucune"], 0,
    "Il n'y avait pas de ligne avant.")
mcq(n, "Dans un trigger sur `UPDATE`, l'ancien téléphone s'écrit…", ["NEW.TELEPHONE", "OLD.TELEPHONE", "@TELEPHONE", "TELEPHONE_OLD"], 1,
    "OLD = avant la modification.")
mcq(n, "Pour mettre automatiquement le nom en majuscules avant l'enregistrement :",
    ["AFTER INSERT avec UPDATE clients", "BEFORE INSERT avec SET NEW.NOM = UPPER(NEW.NOM)", "Une procédure appelée par PHP", "AFTER DELETE"], 1,
    "Seul un BEFORE peut encore modifier NEW.")
mcq(n, "Une requête UPDATE modifie 10 clients. Combien de fois s'exécute un trigger `FOR EACH ROW` ?",
    ["1", "10", "0", "Ça dépend de l'index"], 1, "Une fois par ligne touchée.")
mcq(n, "Comment exécute-t-on un trigger ?", ["CALL trg();", "SELECT trg();", "Il se déclenche seul sur l'événement", "Depuis PDO avec exec()"], 2,
    "On ne l'appelle jamais.")
tf(n, "Dans un trigger `BEFORE UPDATE`, on peut lire OLD et modifier NEW.", True, "OLD est en lecture seule, NEW modifiable en BEFORE.")


# 9 ─────────────────────────────────────────── Trigger d'historisation
n = lesson("sql-histo", "Trigger d'historisation", [
    sec("La table journal (TP6)",
        "`histo_modifs_clients` garde qui a changé quoi et quand : `MODE` ('C', 'M' ou 'S'), "
        "`ID_CLIENT`, `NOM_COLONNE`, `ANCIENNE_VALEUR` (NULL à la création), "
        "`NOUVELLE_VALEUR` (NULL à la suppression), `LADATE` (`CURDATE()`), `LHEURE` "
        "(`CURTIME()`), `UTILISATEUR` (`CURRENT_USER()`)."),
    sec("Trois triggers",
        "**Création** (`AFTER INSERT`) : une ligne de journal par colonne, avec `NEW.` et 'C'.\n\n"
        "**Modification** (`AFTER UPDATE`) : pour chaque colonne, on n'écrit **que si elle a changé**.\n\n"
        "**Suppression** (`AFTER DELETE`) : une ligne par colonne, avec `OLD.` et 'S'.",
        code="IF NOT (OLD.TELEPHONE <=> NEW.TELEPHONE) THEN\n"
             "  INSERT INTO histo_modifs_clients(MODE, ID_CLIENT, NOM_COLONNE, ANCIENNE_VALEUR,\n"
             "              NOUVELLE_VALEUR, LADATE, LHEURE, UTILISATEUR)\n"
             "  VALUES ('M', NEW.ID_CLIENT, 'TELEPHONE', OLD.TELEPHONE, NEW.TELEPHONE,\n"
             "          CURDATE(), CURTIME(), CURRENT_USER());\nEND IF;"),
    sec("Le piège des NULL",
        "`OLD.col != NEW.col` vaut **NULL** si l'une des deux valeurs est NULL : le `IF` ne "
        "s'exécute pas et le changement n'est pas tracé. **`<=>`** compare aussi les NULL "
        "(`NULL <=> NULL` vaut vrai), d'où `NOT (OLD.col <=> NEW.col)`."),
])
mcq(n, "Pour le trigger de **suppression**, on remplit la table journal avec…", ["NEW.", "OLD.", "@", "LAST_INSERT_ID()"], 1,
    "La ligne supprimée n'existe plus que dans OLD.")
mcq(n, "Le téléphone passe de NULL à '0565000000'. `IF OLD.TELEPHONE != NEW.TELEPHONE` est…",
    ["vrai : on trace", "NULL : on ne trace pas", "faux : on ne trace pas", "une erreur"], 1,
    "Toute comparaison classique avec NULL donne NULL.")
mcq(n, "Que vaut `NULL <=> NULL` ?", ["NULL", "1 (vrai)", "0 (faux)", "Erreur"], 1, "<=> est l'égalité qui accepte les NULL.")
mcq(n, "Quel mode écrire dans le journal pour une modification ?", ["'C'", "'M'", "'S'", "'U'"], 1, "C création, M modification, S suppression.")
mcq(n, "Que vaut `ANCIENNE_VALEUR` dans le journal pour une création ?", ["La nouvelle valeur", "NULL", "''", "0"], 1,
    "Il n'y avait pas de valeur avant.")
mcq(n, "Pourquoi un trigger `AFTER` plutôt que `BEFORE` pour historiser ?",
    ["BEFORE n'existe pas", "On ne trace que ce qui a vraiment été écrit", "AFTER est obligatoire avec INSERT", "Pour modifier NEW"], 1,
    "Si l'écriture échoue, rien n'est journalisé.")
order(n, "Remets dans l'ordre le trigger de modification (une colonne).",
      ["CREATE TRIGGER trg_clients_upd AFTER UPDATE ON clients", "FOR EACH ROW", "BEGIN",
       "  IF NOT (OLD.TELEPHONE <=> NEW.TELEPHONE) THEN",
       "    INSERT INTO histo_modifs_clients(...) VALUES ('M', NEW.ID_CLIENT, 'TELEPHONE', OLD.TELEPHONE, NEW.TELEPHONE, CURDATE(), CURTIME(), CURRENT_USER());",
       "  END IF;", "END //"],
      "En-tête du trigger, FOR EACH ROW, test du changement, insertion dans le journal.")


# 10 ─────────────────────────────────────────────── PDO : connexion
n = lesson("sql-pdo", "PDO : connexion et lecture", [
    sec("Se connecter",
        "PDO parle à MySQL, PostgreSQL… avec les mêmes méthodes. Le **DSN** décrit la base.",
        code="$dsn = 'mysql:host=localhost;dbname=mezabi3;charset=utf8mb4';\n$options = [\n"
             "    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,\n    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,\n"
             "    PDO::ATTR_EMULATE_PREPARES => false\n];\ntry {\n    $pdo = new PDO($dsn, $user, $pass, $options);\n"
             "} catch (PDOException $e) {\n    echo 'Base injoignable : ' . $e->getMessage();\n}"),
    sec("Les trois options",
        "`ERRMODE_EXCEPTION` : une erreur SQL **lève une exception** (sinon elle passe en "
        "silence). `DEFAULT_FETCH_MODE` : forme des lignes lues. `EMULATE_PREPARES => false` : "
        "**vraies** requêtes préparées côté serveur."),
    sec("Lire",
        "Sans donnée externe : `query()`. Ligne par ligne : `while ($l = $res->fetch())`. Tout "
        "d'un coup : `fetchAll()`. `FETCH_ASSOC` → `$l['NOM']` ; `FETCH_OBJ` → `$l->NOM`. "
        "`rowCount()` : nombre de lignes touchées.",
        code="$res = $pdo->query('SELECT ID, NOM FROM personnes ORDER BY NOM');\n"
             "while ($ligne = $res->fetch()) {\n    echo $ligne['NOM'];\n}"),
    sec("Ranger le code en fonctions",
        "Dans les TP, chaque accès est une fonction d'un fichier `..._fonctions.php` "
        "(`connecteBD()`, `verifCategorieClient($pdo, $cat)`…). La page n'a plus de SQL. "
        "`connecteBD` **relance** l'exception : c'est la page qui décide du message. C'est le "
        "« modèle » du MVC vu en R3.01."),
])
mcq(n, "À quoi sert `PDO::ERRMODE_EXCEPTION` ?", ["À cacher les erreurs", "À lever une exception à chaque erreur SQL",
    "À accélérer les requêtes", "À fermer la connexion"], 1, "Indispensable pour les try/catch et les transactions.")
mcq(n, "Avec `FETCH_OBJ`, comment lire la colonne NOM ?", ["$ligne['NOM']", "$ligne->NOM", "$ligne.NOM", "$ligne(NOM)"], 1,
    "FETCH_ASSOC donnerait $ligne['NOM'].")
mcq(n, "Que manque-t-il au DSN pour que les accents passent bien ?", ["port=3306", "charset=utf8mb4", "user=root", "rien"], 1,
    "Le charset de la connexion doit correspondre à celui de la base.",
    code="$dsn = 'mysql:host=localhost;dbname=mezabi3';")
mcq(n, "Que fait `PDO::ATTR_EMULATE_PREPARES => false` ?", ["Désactive les requêtes préparées",
    "Force de vraies requêtes préparées côté serveur", "Active le cache", "Désactive les exceptions"], 1,
    "Le serveur reçoit le modèle et les valeurs séparément.")
mcq(n, "Quelle exception attraper autour de `new PDO(...)` ?", ["SQLException", "PDOException", "DBError", "MysqlException"], 1,
    "PDOException hérite d'Exception.")
mcq(n, "Après `$res->fetch()` sur la dernière ligne, l'appel suivant renvoie…", ["la première ligne", "false", "null", "une exception"], 1,
    "C'est ce qui arrête la boucle while.")
mcq(n, "Pourquoi `connecteBD()` relance-t-elle l'exception au lieu d'afficher un message ?",
    ["Par obligation de PHP", "Pour laisser la page décider quoi afficher", "Pour fermer la base", "Pour éviter les injections"], 1,
    "La fonction d'accès aux données ne s'occupe pas de l'affichage.")
order(n, "Écris la connexion PDO.",
      ["$dsn = 'mysql:host=localhost;dbname=mezabi3;charset=utf8mb4';",
       "$options = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];", "try {",
       "    $pdo = new PDO($dsn, $user, $pass, $options);", "} catch (PDOException $e) {",
       "    echo 'Base injoignable';", "}"],
      "DSN, options, puis création dans un try.")


# 11 ─────────────────────────────────────── Requêtes préparées
n = lesson("sql-prep", "Requêtes préparées", [
    sec("Le principe",
        "La requête part en deux temps : le **modèle** avec des emplacements, puis les **valeurs**. "
        "Le serveur ne mélange jamais les valeurs au code SQL : pas d'injection possible."),
    sec("? ou :nom",
        "Les `?` se remplissent **dans l'ordre**. Les paramètres nommés `:nom` sont plus lisibles "
        "quand il y en a beaucoup.",
        code="$stmt = $pdo->prepare('SELECT * FROM personnes WHERE NOM = ? AND PRENOM = ?');\n"
             "$stmt->execute([$nom, $prenom]);\n\n"
             "$stmt = $pdo->prepare('SELECT * FROM personnes WHERE NOM = :leNom');\n"
             "$stmt->execute(['leNom' => $nom]);"),
    sec("bindParam et ID créé",
        "`bindParam` lie une **variable** : sa valeur est lue au moment de `execute()` (pratique "
        "pour réexécuter). Type optionnel : `PDO::PARAM_STR`, `PDO::PARAM_INT`. Après un "
        "`INSERT`, `$pdo->lastInsertId()` donne l'ID créé ; après `UPDATE`/`DELETE`, "
        "`rowCount()` donne le nombre de lignes modifiées.",
        code="$stmt = $pdo->prepare('INSERT INTO personnes (NOM, PRENOM) VALUES (:leNom, :lePrenom)');\n"
             "$stmt->bindParam('leNom', $nom);\n$stmt->bindParam('lePrenom', $prenom);\n"
             "$stmt->execute();\n$id = $pdo->lastInsertId();"),
    sec("LIKE",
        "Le `%` va **dans la valeur**, pas dans le SQL : `$motif = 'Dup%';` puis `NOM LIKE ?`."),
])
mcq(n, "Les `?` sont remplis…", ["par nom", "dans l'ordre du tableau passé à execute()", "au hasard", "par type"], 1,
    "Le premier élément va dans le premier ?.")
mcq(n, "Recherche des noms qui commencent par 'Dup' :", ["prepare(\"... LIKE '?%'\") puis execute(['Dup'])",
    "prepare('... LIKE ?') puis execute(['Dup%'])", "query(\"... LIKE 'Dup%'\") avec la saisie concaténée", "prepare('... = ?') puis execute(['Dup'])"], 1,
    "Un ? entre quotes n'est plus un emplacement, c'est le texte '?'.")
mcq(n, "Comment récupérer l'ID AUTO_INCREMENT du client qu'on vient d'insérer ?", ["$stmt->rowCount()",
    "$pdo->lastInsertId()", "SELECT MAX(ID)", "$stmt->fetch()"], 1, "MAX(ID) peut renvoyer l'ID d'un autre utilisateur.")
mcq(n, "Après un `DELETE` préparé, que donne `$stmt->rowCount()` ?", ["L'ID supprimé", "Le nombre de lignes supprimées",
    "true ou false", "Le nombre de colonnes"], 1, "Utile pour vérifier qu'il y avait bien quelque chose à supprimer.")
mcq(n, "Que vaut le NOM inséré ?", ["'Alice'", "'Bob'", "NULL", "Erreur"], 1,
    "bindParam lie la variable : sa valeur est lue au moment d'execute().",
    code="$nom = 'Alice';\n$stmt->bindParam('leNom', $nom);\n$nom = 'Bob';\n$stmt->execute();")
mcq(n, "Ce code plante. Pourquoi ?", ["Il faut :leNom dans le tableau", "Il manque une valeur : 2 emplacements, 1 valeur",
    "prepare n'accepte pas AND", "execute ne prend pas de tableau"], 1, "Autant de valeurs que d'emplacements.",
    code="$stmt = $pdo->prepare('SELECT * FROM personnes WHERE NOM = ? AND PRENOM = ?');\n$stmt->execute([$nom]);")
mcq(n, "Vérifier qu'une catégorie existe dans `c_types` (TP5) :", ["return $stmt->fetchAll();",
    "return $stmt->rowCount() > 0;", "return $stmt;", "return true;"], 1, "Au moins une ligne trouvée = elle existe.",
    code="$stmt = $pdo->prepare('SELECT CODE_TYPE FROM c_types WHERE CODE_TYPE = :t');\n$stmt->execute(['t' => $categorie]);")
order(n, "Insère une personne et affiche son ID.",
      ["$stmt = $pdo->prepare('INSERT INTO personnes (NOM, PRENOM) VALUES (:n, :p)');",
       "$stmt->bindParam('n', $nom);", "$stmt->bindParam('p', $prenom);", "$stmt->execute();",
       "echo 'Créé avec l\\'ID ' . $pdo->lastInsertId();"],
      "Préparer, lier, exécuter, puis lire l'ID.")
tf(n, "Un nom de colonne ou de table peut être passé par un `?`.", False,
   "Les marqueurs ne remplacent que des valeurs. Pour trier par colonne, on choisit le SQL dans une liste fixe.")


# 12 ─────────────────────────────────────────────── Injection SQL
n = lesson("sql-injection", "Injection SQL", [
    sec("Le mécanisme",
        "Une injection glisse du SQL dans une donnée saisie. Elle n'est possible que si la "
        "requête est **fabriquée en collant des chaînes**.",
        code="$prenom = \"Jean'; DELETE FROM personnes; -- \";\n"
             "$sql = \"SELECT * FROM personnes WHERE PRENOM = '$prenom'\";\n"
             "// devient : ... WHERE PRENOM = 'Jean'; DELETE FROM personnes; -- '"),
    sec("Lecture de l'attaque",
        "La quote **ferme la chaîne**, `DELETE` devient une deuxième instruction, et `--` "
        "transforme la fin en **commentaire**. Autre classique : `' OR '1'='1` rend un `WHERE` "
        "toujours vrai et contourne une connexion."),
    sec("Se protéger",
        "**Requêtes préparées** pour toute valeur externe (formulaire, URL, cookie). Valider les "
        "champs côté serveur. Échapper à l'affichage avec `htmlspecialchars` (contre le XSS, "
        "une autre injection). Donner à l'utilisateur MySQL de l'appli **uniquement les droits utiles**."),
])
mcq(n, "Dans l'attaque `Jean'; DELETE FROM personnes; -- `, à quoi sert `--` ?", ["À soustraire",
    "À mettre la fin de la requête d'origine en commentaire", "À fermer la quote", "À rien"], 1,
    "Il neutralise la quote restante qui provoquerait une erreur.")
mcq(n, "Lequel de ces codes est vulnérable ?", ["prepare('... WHERE ID = ?') puis execute([$id])",
    "query(\"SELECT * FROM clients WHERE ID = \" . $_GET['id'])", "query('SELECT COUNT(*) FROM clients')", "prepare('... :id') puis execute(['id' => $id])"], 1,
    "Une valeur de l'URL est collée dans le SQL.")
mcq(n, "Saisie `' OR '1'='1` dans le mot de passe d'une requête concaténée :",
    ["Mot de passe refusé", "Le WHERE devient toujours vrai : connexion sans mot de passe", "Erreur PHP", "La table est supprimée"], 1,
    "OR '1'='1' est vrai pour toutes les lignes.")
mcq(n, "`htmlspecialchars` protège contre…", ["l'injection SQL", "le XSS (HTML/JS injecté dans la page)", "les transactions", "les triggers"], 1,
    "Contre l'injection SQL, ce sont les requêtes préparées.")
mcq(n, "Pourquoi éviter de connecter l'appli avec le compte root ?",
    ["root est plus lent", "En cas d'injection, l'attaquant aurait tous les droits", "root n'accepte pas PDO", "Pour l'encodage"], 1,
    "Principe du moindre privilège.")
tf(n, "Une valeur venant d'une liste déroulante HTML est sûre et peut être concaténée dans le SQL.", False,
   "Toute requête HTTP se forge : un attaquant envoie ce qu'il veut.")


# 13 ─────────────────────────────────────── Transactions et CALL
n = lesson("sql-transac", "Transactions et appels de procédures", [
    sec("Transaction",
        "Plusieurs requêtes qui doivent réussir **ensemble** : `commit` enregistre tout, "
        "`rollBack` annule tout. Il faut `ERRMODE_EXCEPTION` pour sauter dans le `catch`. "
        "Cas typiques : une facture (en-tête + lignes), un virement (débit + crédit).",
        code="try {\n    $pdo->beginTransaction();\n"
             "    $stmt = $pdo->prepare('INSERT INTO personnes (NOM, PRENOM) VALUES (?, ?)');\n"
             "    foreach ($personnes as $p) {\n        $stmt->execute([$p->getNom(), $p->getPrenom()]);\n    }\n"
             "    $pdo->commit();\n} catch (Exception $e) {\n    $pdo->rollBack();\n"
             "    echo 'Insertions annulées : ' . $e->getMessage();\n}"),
    sec("Appeler une procédure",
        "`CALL` s'envoie comme une requête. Si la procédure fait un `SELECT`, on lit son "
        "résultat avec `fetch()`. Avec des paramètres, on la prépare.",
        code="$res = $pdo->query('CALL combienDePersonnes()')->fetchAll();\necho $res[0]['nbP'];\n\n"
             "$stmt = $pdo->prepare('CALL creerPersonne(:nom, :prenom)');\n"
             "$stmt->execute(['nom' => $nom, 'prenom' => $prenom]);\n$id = $stmt->fetch()['ID'];"),
    sec("Appeler une fonction",
        "Une fonction stockée s'utilise dans un `SELECT` : "
        "`$pdo->query('SELECT genereFacture(1) AS num')->fetch()['num']`."),
])
mcq(n, "La 4e insertion d'une boucle de 5 échoue dans une transaction. Combien de lignes restent en base ?",
    ["3", "0", "4", "5"], 1, "Le rollBack annule aussi les 3 premières.")
mcq(n, "Sans `ERRMODE_EXCEPTION`, que se passe-t-il quand une insertion échoue dans le try ?",
    ["rollBack automatique", "Pas d'exception : on arrive au commit avec des données partielles", "PHP s'arrête", "La transaction se répète"], 1,
    "execute() renvoie juste false.")
mcq(n, "Quelle méthode valide définitivement la transaction ?", ["save()", "commit()", "execute()", "end()"], 1,
    "rollBack() fait l'inverse.")
mcq(n, "Quel cas justifie le plus une transaction ?", ["Afficher une liste", "Enregistrer un en-tête de facture et ses lignes",
    "Compter les clients", "Se connecter"], 1, "Une facture sans ses lignes serait incohérente.")
mcq(n, "Comment appeler depuis PHP la procédure `creerPersonne` avec un nom saisi ?",
    ["query(\"CALL creerPersonne('$nom')\")", "prepare('CALL creerPersonne(:nom)') puis execute", "SELECT creerPersonne($nom)", "exec('creerPersonne')"], 1,
    "Une valeur externe passe toujours par une requête préparée, même pour CALL.")
mcq(n, "Comment lire le résultat de `CALL combienDePersonnes()` qui fait `SELECT x AS nbP` ?",
    ["$pdo->lastInsertId()", "->fetchAll() puis [0]['nbP']", "$stmt->rowCount()", "On ne peut pas"], 1, "Le SELECT de la procédure renvoie un résultat normal.")
order(n, "Remets la transaction dans l'ordre.",
      ["try {", "    $pdo->beginTransaction();", "    $stmt->execute([...]);  // en-tête et lignes", "    $pdo->commit();",
       "} catch (Exception $e) {", "    $pdo->rollBack();", "}"],
      "beginTransaction, requêtes, commit ; rollBack dans le catch.")


# 14 ─────────────────────────────────────── Validation de formulaire
n = lesson("sql-form", "Valider un formulaire avant insertion", [
    sec("La logique de la page (TP5)",
        "1. Formulaire pas envoyé : on l'affiche vide.\n\n"
        "2. Envoyé : on teste chaque champ et on note les erreurs.\n\n"
        "3. Erreurs : on réaffiche le formulaire, champs fautifs en rouge, valeurs reprises.\n\n"
        "4. Sinon : insertion par requête préparée et message avec l'ID créé, sans réafficher le formulaire."),
    sec("Les contrôles",
        "Textes : présents, non vides, `strlen($x) <= 35`. Téléphone : 10 chiffres. Email : "
        "`filter_var($mail, FILTER_VALIDATE_EMAIL)`. Code postal : regex française. Catégorie : "
        "doit exister en base.",
        code=r"""$ok = preg_match('/^[0-9]{10}$/', $tel);
$ok = preg_match('/^(?:0[1-9]|[1-8]\d|9[0-8])\d{3}$/', $cp);
$ok = filter_var($mail, FILTER_VALIDATE_EMAIL) !== false;
$ok = isset($_POST['ville']) && trim($_POST['ville']) !== '' && strlen($_POST['ville']) <= 35;"""),
    sec("Réafficher les valeurs",
        "On remet ce qui a été saisi, échappé.",
        code="<input name=\"ville\" value=\"<?= htmlspecialchars($_POST['ville'] ?? '') ?>\">"),
    sec("Côté serveur obligatoire",
        "`required` ou `pattern` en HTML aident l'utilisateur mais se contournent : le contrôle "
        "PHP est obligatoire."),
])
mcq(n, "Que vérifie `/^[0-9]{10}$/` ?", ["Au moins 10 chiffres", "Exactement 10 chiffres et rien d'autre",
    "Un nombre inférieur à 10", "10 caractères quelconques"], 1, "^ et $ ancrent le début et la fin.")
mcq(n, "Lequel est accepté par la regex de code postal du TP5 ?", ["00500", "12000", "99000", "1200"], 1,
    "Le département va de 01 à 98 : 00 et 99 sont refusés, et il faut 5 chiffres.",
    code=r"/^(?:0[1-9]|[1-8]\d|9[0-8])\d{3}$/")
mcq(n, "Comment valider un email en PHP ?", ["strpos($mail, '@')", "filter_var($mail, FILTER_VALIDATE_EMAIL)",
    "is_email($mail)", "preg_match('/@/', $mail)"], 1, "filter_var renvoie la valeur si elle est valide, false sinon.")
mcq(n, "Le formulaire contient une erreur. Que faire ?", ["Insérer quand même", "Réafficher le formulaire avec les valeurs saisies et les erreurs",
    "Vider le formulaire", "Rediriger vers l'accueil"], 1, "L'utilisateur ne doit pas tout retaper.")
mcq(n, "Pourquoi `?? ''` dans `htmlspecialchars($_POST['ville'] ?? '')` ?", ["Pour échapper", "Pour éviter une alerte si le champ n'existe pas encore (premier affichage)",
    "Pour vider le champ", "Pour la sécurité SQL"], 1, "?? donne '' quand la clé n'existe pas.")
mcq(n, "L'attribut HTML `required` est présent. Le contrôle PHP est-il utile ?", ["Non", "Oui : une requête peut être envoyée sans passer par le formulaire",
    "Seulement sur mobile", "Seulement pour les emails"], 1, "Le serveur ne fait confiance à rien de ce qu'il reçoit.")
order(n, "Remets dans l'ordre le traitement de la page formulaire.",
      ["if (!isset($_POST['nom'])) { /* afficher le formulaire vide */ }",
       "else { $erreurs = verifierChamps($_POST);", "  if (count($erreurs) > 0) { /* réafficher avec erreurs et valeurs */ }",
       "  else { $id = insererClient($pdo, $_POST);", "    echo \"Client créé : $id\"; }", "}"],
      "Pas envoyé → vide ; envoyé → contrôles ; erreurs → réaffichage ; sinon insertion et confirmation.")


import pratique_r307  # noqa: E402

pratique_r307.add(K)
import sql_bac  # noqa: E402

sql_bac.add(K)
import production  # noqa: E402

production.r307(K)
import cas  # noqa: E402

cas.r307(K)
import cas2  # noqa: E402

cas2.r307(K)
K.write()
