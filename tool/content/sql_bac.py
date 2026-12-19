"""R3.07 : requêtes à écrire, exécutées dans l'appli sur une base d'entraînement.

Les tables reprennent celles du cours (articles, a_categories, stocksprix,
clients, factures_entetes, factures_lignes), avec des données inventées.
SQL standard : l'appli exécute les requêtes avec SQLite, pas MySQL.
"""

BOUTIQUE = """
CREATE TABLE a_categories (
  ID_CATEGORIE INTEGER PRIMARY KEY,
  LIBELLE      VARCHAR(30) NOT NULL
);
CREATE TABLE articles (
  ID_ARTICLE   INTEGER PRIMARY KEY,
  CODE_ARTICLE VARCHAR(15) NOT NULL UNIQUE,
  DESIGNATION  VARCHAR(30) NOT NULL,
  CATEGORIE    INTEGER NOT NULL REFERENCES a_categories(ID_CATEGORIE)
);
CREATE TABLE couleurs (ID_COULEUR INTEGER PRIMARY KEY, LIBELLE VARCHAR(20) NOT NULL);
CREATE TABLE tailles (ID_TAILLE INTEGER PRIMARY KEY, LIBELLE VARCHAR(5) NOT NULL);
CREATE TABLE stocksprix (
  ARTICLE INTEGER NOT NULL REFERENCES articles(ID_ARTICLE),
  COULEUR INTEGER NOT NULL REFERENCES couleurs(ID_COULEUR),
  TAILLE  INTEGER NOT NULL REFERENCES tailles(ID_TAILLE),
  PRIX    DECIMAL(10,2) NOT NULL,
  STOCK   INTEGER NOT NULL,
  PRIMARY KEY (ARTICLE, COULEUR, TAILLE)
);
CREATE TABLE clients (
  ID_CLIENT   INTEGER PRIMARY KEY,
  NOM         VARCHAR(30) NOT NULL,
  PRENOM      VARCHAR(30) NOT NULL,
  VILLE       VARCHAR(30) NOT NULL,
  NOM_MAGASIN VARCHAR(30),
  TELEPHONE   VARCHAR(10)
);
CREATE TABLE factures_entetes (
  NO_FCT   INTEGER PRIMARY KEY,
  CLIENT   INTEGER NOT NULL REFERENCES clients(ID_CLIENT),
  DATE_FCT DATE NOT NULL
);
CREATE TABLE factures_lignes (
  NO_FCT   INTEGER NOT NULL REFERENCES factures_entetes(NO_FCT),
  ARTICLE  INTEGER NOT NULL REFERENCES articles(ID_ARTICLE),
  QUANTITE INTEGER NOT NULL,
  PRIX     DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (NO_FCT, ARTICLE)
);

INSERT INTO a_categories VALUES (1,'T-shirts'),(2,'Pulls'),(3,'Pantalons'),(4,'Chaussures'),
  (5,'Accessoires'),(6,'Vestes');
INSERT INTO articles VALUES
  (1,'TS-BASIC','T-shirt basique',1),(2,'TS-RAYE','T-shirt rayé',1),
  (3,'PU-LAINE','Pull en laine',2),(4,'PU-CAPU','Sweat à capuche',2),
  (5,'PA-JEAN','Jean droit',3),(6,'PA-CHINO','Chino',3),
  (7,'CH-BASK','Baskets',4),(8,'CH-BOTT','Bottines',4),
  (9,'AC-CASQ','Casquette',5),(10,'AC-ECHA','Écharpe',5),
  (11,'AC-CEIN','Ceinture',5),(12,'VE-PLUI','Veste de pluie',6);
INSERT INTO couleurs VALUES (1,'Blanc'),(2,'Noir'),(3,'Bleu'),(4,'Rouge');
INSERT INTO tailles VALUES (1,'S'),(2,'M'),(3,'L'),(4,'XL');
INSERT INTO stocksprix VALUES
  (1,1,1,12.00,20),(1,1,2,12.00,35),(1,2,2,12.00,0),(1,2,3,13.50,8),
  (2,3,2,15.00,12),(2,4,3,15.00,4),
  (3,2,2,49.90,6),(3,3,3,49.90,0),(3,4,4,54.90,2),
  (4,2,2,39.00,15),(4,2,3,39.00,9),(4,1,4,42.00,3),
  (5,3,2,59.00,10),(5,3,3,59.00,7),(5,2,4,62.00,0),
  (6,1,2,45.00,5),(6,2,3,45.00,6),
  (7,1,2,79.00,4),(7,2,3,79.00,0),
  (8,2,3,95.00,3),
  (9,3,2,18.00,25),(9,4,2,18.00,0),
  (10,4,2,22.00,14),
  (11,2,2,25.00,0);
INSERT INTO clients VALUES
  (1,'MARTIN','Léa','Rodez','Mode Aveyron','0565000001'),
  (2,'BERNARD','Hugo','Rodez',NULL,'0565000002'),
  (3,'PETIT','Inès','Albi','Le Dressing','0563000003'),
  (4,'DURAND','Tom','Toulouse','Mode Aveyron',NULL),
  (5,'LEROY','Chloé','Millau',NULL,'0565000005'),
  (6,'MOREAU','Nathan','Albi','Le Dressing','0563000006'),
  (7,'SIMON','Jade','Rodez','Style Sud',NULL),
  (8,'LAURENT','Lucas','Toulouse',NULL,'0561000008'),
  (9,'MICHEL','Emma','Millau','Style Sud','0565000009'),
  (10,'GARCIA','Noah','Rodez',NULL,'0565000010');
INSERT INTO factures_entetes VALUES
  (2601001,1,'2026-01-08'),(2601002,3,'2026-01-15'),(2601003,1,'2026-01-29'),
  (2602001,4,'2026-02-03'),(2602002,6,'2026-02-14'),(2602003,7,'2026-02-20'),
  (2603001,1,'2026-03-02'),(2603002,9,'2026-03-11'),(2603003,3,'2026-03-25'),
  (2604001,4,'2026-04-07'),(2604002,7,'2026-04-19'),(2604003,6,'2026-04-30');
INSERT INTO factures_lignes VALUES
  (2601001,1,3,12.00),(2601001,5,1,59.00),
  (2601002,3,1,49.90),(2601002,9,2,18.00),
  (2601003,7,1,79.00),
  (2602001,4,2,39.00),(2602001,10,1,22.00),(2602001,1,2,12.00),
  (2602002,8,1,95.00),
  (2602003,2,4,15.00),(2602003,9,1,18.00),
  (2603001,6,1,45.00),(2603001,4,1,39.00),
  (2603002,5,2,59.00),(2603002,1,5,12.00),
  (2603003,12,1,85.00),
  (2604001,3,1,54.90),(2604001,7,1,79.00),(2604001,9,3,18.00),
  (2604002,10,2,22.00),
  (2604003,5,1,62.00),(2604003,2,2,15.00);
"""


def add(K):
    N = lambda title: f"R3.07 · {title}"  # noqa: E731
    K.database("boutique", "Boutique de vêtements (tables du cours)", BOUTIQUE)
    sql = lambda n, q, expected, why, ordered=False: K.sql(  # noqa: E731
        n, q, "boutique", expected, why, ordered=ordered)

    # ── Sélection simple
    n = N("Requêtes et agrégats")
    sql(n, "Affiche le nom et le prénom des clients qui habitent **Rodez**.",
        "SELECT NOM, PRENOM FROM clients WHERE VILLE = 'Rodez'",
        "Un WHERE sur la colonne VILLE ; les chaînes s'écrivent entre apostrophes.")
    sql(n, "Liste les désignations des articles, **par ordre alphabétique**.",
        "SELECT DESIGNATION FROM articles ORDER BY DESIGNATION",
        "ORDER BY trie (croissant par défaut) ; sans lui, l'ordre n'est pas garanti.",
        ordered=True)
    sql(n, "Quels articles ont un code qui commence par `AC-` ? Affiche leur désignation.",
        "SELECT DESIGNATION FROM articles WHERE CODE_ARTICLE LIKE 'AC-%'",
        "LIKE avec % (n'importe quelle suite de caractères) après le préfixe.")
    sql(n, "Affiche les clients (nom, prénom) **sans** numéro de téléphone.",
        "SELECT NOM, PRENOM FROM clients WHERE TELEPHONE IS NULL",
        "On teste NULL avec IS NULL : `= NULL` n'est jamais vrai.")
    sql(n, "Dans quelles villes y a-t-il des clients ? Chaque ville **une seule fois**.",
        "SELECT DISTINCT VILLE FROM clients",
        "DISTINCT supprime les doublons du résultat.")
    sql(n, "Les 3 lignes de stocksprix les **plus chères** (article, prix), du plus cher au moins cher.",
        "SELECT ARTICLE, PRIX FROM stocksprix ORDER BY PRIX DESC LIMIT 3",
        "ORDER BY … DESC puis LIMIT 3 garde les trois premières lignes.", ordered=True)
    sql(n, "Les déclinaisons (article, couleur, taille) **en rupture** de stock.",
        "SELECT ARTICLE, COULEUR, TAILLE FROM stocksprix WHERE STOCK = 0",
        "Rupture = STOCK à 0.")
    sql(n, "Les déclinaisons dont le prix est **entre 20 et 50 €** (bornes comprises) : article et prix.",
        "SELECT ARTICLE, PRIX FROM stocksprix WHERE PRIX BETWEEN 20 AND 50",
        "BETWEEN a AND b inclut les deux bornes.")

    # ── Jointures
    sql(n, "Affiche chaque désignation d'article avec le **libellé de sa catégorie**.",
        "SELECT A.DESIGNATION, C.LIBELLE FROM articles A "
        "JOIN a_categories C ON A.CATEGORIE = C.ID_CATEGORIE",
        "Jointure sur la clé étrangère CATEGORIE → ID_CATEGORIE.")
    sql(n, "Pour la facture **2601001**, affiche la désignation, la quantité et le prix de chaque ligne.",
        "SELECT A.DESIGNATION, L.QUANTITE, L.PRIX FROM factures_lignes L "
        "JOIN articles A ON L.ARTICLE = A.ID_ARTICLE WHERE L.NO_FCT = 2601001",
        "Les lignes donnent l'id de l'article ; la jointure va chercher sa désignation.")
    sql(n, "Affiche le numéro de chaque facture avec le **nom du client** et la date.",
        "SELECT E.NO_FCT, C.NOM, E.DATE_FCT FROM factures_entetes E "
        "JOIN clients C ON E.CLIENT = C.ID_CLIENT",
        "En-tête de facture → client par la colonne CLIENT.")
    sql(n, "Quels clients n'ont **aucune facture** ? Affiche leur nom.",
        "SELECT C.NOM FROM clients C LEFT JOIN factures_entetes E ON E.CLIENT = C.ID_CLIENT "
        "WHERE E.NO_FCT IS NULL",
        "LEFT JOIN garde tous les clients ; ceux sans facture ont NULL côté facture. "
        "`WHERE ID_CLIENT NOT IN (SELECT CLIENT FROM factures_entetes)` marche aussi.")

    # ── Agrégats
    sql(n, "Combien y a-t-il d'articles dans **chaque catégorie** ? (libellé, nombre)",
        "SELECT C.LIBELLE, COUNT(*) FROM articles A "
        "JOIN a_categories C ON A.CATEGORIE = C.ID_CATEGORIE GROUP BY C.ID_CATEGORIE, C.LIBELLE",
        "GROUP BY par catégorie, COUNT(*) compte les articles de chaque groupe.")
    sql(n, "Quel est le **stock total** de chaque article ? (id article, stock total)",
        "SELECT ARTICLE, SUM(STOCK) FROM stocksprix GROUP BY ARTICLE",
        "SUM additionne le stock de toutes les déclinaisons d'un même article.")
    sql(n, "Calcule le **montant total** de chaque facture (numéro, montant = somme des quantité × prix).",
        "SELECT NO_FCT, SUM(QUANTITE * PRIX) FROM factures_lignes GROUP BY NO_FCT",
        "Le montant d'une ligne est QUANTITE * PRIX ; SUM les additionne par facture.")
    sql(n, "Quelles factures dépassent **150 €** ? (numéro, montant)",
        "SELECT NO_FCT, SUM(QUANTITE * PRIX) FROM factures_lignes GROUP BY NO_FCT "
        "HAVING SUM(QUANTITE * PRIX) > 150",
        "Un filtre sur un agrégat se met dans HAVING, pas dans WHERE.")
    sql(n, "Quels clients ont **au moins 2 factures** ? (nom, nombre de factures)",
        "SELECT C.NOM, COUNT(*) FROM clients C JOIN factures_entetes E ON E.CLIENT = C.ID_CLIENT "
        "GROUP BY C.ID_CLIENT, C.NOM HAVING COUNT(*) >= 2",
        "Jointure, regroupement par client, puis HAVING COUNT(*) >= 2.")
    sql(n, "Combien de factures par **mois** de 2026 ? Affiche le mois (`2026-01`, …) et le nombre, dans l'ordre.",
        "SELECT SUBSTR(DATE_FCT, 1, 7) AS MOIS, COUNT(*) FROM factures_entetes "
        "GROUP BY MOIS ORDER BY MOIS",
        "La date est au format AAAA-MM-JJ : ses 7 premiers caractères donnent le mois "
        "(en MySQL on écrirait plutôt DATE_FORMAT ou YEAR/MONTH).", ordered=True)
    sql(n, "Quel est le **prix moyen** des déclinaisons de chaque catégorie ? (libellé, moyenne arrondie à 2 décimales)",
        "SELECT C.LIBELLE, ROUND(AVG(S.PRIX), 2) FROM stocksprix S "
        "JOIN articles A ON S.ARTICLE = A.ID_ARTICLE "
        "JOIN a_categories C ON A.CATEGORIE = C.ID_CATEGORIE GROUP BY C.ID_CATEGORIE, C.LIBELLE",
        "Deux jointures pour remonter de la déclinaison à la catégorie, puis AVG et ROUND.")

    # ── Sous-requêtes
    sql(n, "Quelle(s) déclinaison(s) coûtent le **plus cher** ? (article, prix) Sans écrire le prix en dur.",
        "SELECT ARTICLE, PRIX FROM stocksprix WHERE PRIX = (SELECT MAX(PRIX) FROM stocksprix)",
        "Une sous-requête calcule le maximum, le WHERE garde les lignes qui l'atteignent.")
    sql(n, "Quels articles n'ont **jamais été vendus** ? (désignation)",
        "SELECT DESIGNATION FROM articles WHERE ID_ARTICLE NOT IN "
        "(SELECT ARTICLE FROM factures_lignes)",
        "NOT IN sur la liste des articles présents dans au moins une ligne de facture.")
    sql(n, "Quels articles ont été vendus en quantité totale **supérieure à la moyenne** des quantités "
        "par ligne ? (id article, quantité totale)",
        "SELECT ARTICLE, SUM(QUANTITE) FROM factures_lignes GROUP BY ARTICLE "
        "HAVING SUM(QUANTITE) > (SELECT AVG(QUANTITE) FROM factures_lignes)",
        "La sous-requête donne la moyenne ; HAVING compare le total de chaque article.")
    sql(n, "Quel est le **chiffre d'affaires par magasin** (NOM_MAGASIN des clients), du plus grand au plus petit ? "
        "Ignore les clients sans magasin.",
        "SELECT C.NOM_MAGASIN, SUM(L.QUANTITE * L.PRIX) AS CA FROM clients C "
        "JOIN factures_entetes E ON E.CLIENT = C.ID_CLIENT "
        "JOIN factures_lignes L ON L.NO_FCT = E.NO_FCT "
        "WHERE C.NOM_MAGASIN IS NOT NULL GROUP BY C.NOM_MAGASIN ORDER BY CA DESC",
        "Trois tables reliées, un filtre sur les NULL, un regroupement et un tri sur l'agrégat.",
        ordered=True)
