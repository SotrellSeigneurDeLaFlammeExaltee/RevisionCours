"""Cas pratiques : un projet fictif suivi étape par étape.

Chaque fonction est appelée par le script de sa matière, juste avant
`K.write()`. Les situations sont inventées ; les exercices reprennent les
notions des fiches (reformulées, jamais copiées du cours) et restent
compréhensibles seuls, car ils servent aussi dans les sessions du jour.
"""


def r307(K):
    N = lambda t: f"R3.07 · {t}"  # noqa: E731
    tables, req = N("Créer les tables"), N("Requêtes et agrégats")
    K.case("cas-r307-torrefacteur", "La boutique du torréfacteur",
           "Un torréfacteur de Rodez vend son café en ligne. Tu reprends sa base MySQL "
           "(clients, produits, commandes) : il veut des tables solides, des statistiques, "
           "un site qui ne se fait pas pirater et des commandes jamais à moitié enregistrées.", [
        ("Première table : les produits. Le code produit change quand le fournisseur change, "
         "et le prix doit être exact au centime.",
         K.fill(tables, "Complète la table des produits d'une boutique de café.",
                "CREATE TABLE produits (\n  ID_PRODUIT INT ___ PRIMARY KEY,\n"
                "  CODE VARCHAR(12) NOT NULL ___,\n  NOM VARCHAR(40) NOT NULL,\n"
                "  PRIX ___ NOT NULL\n);",
                ["AUTO_INCREMENT", "UNIQUE", "DECIMAL(8,2)"],
                "Clé technique auto-incrémentée (le code métier peut changer), code en UNIQUE, "
                "prix en DECIMAL : FLOAT donnerait des erreurs d'arrondi.",
                distractors=["FLOAT", "INDEX"])),
        ("Chaque ligne de commande désigne un produit. Le torréfacteur a déjà trouvé des lignes "
         "qui pointent vers des produits supprimés.",
         K.mcq(tables, "Quelle contrainte garantit qu'une ligne de commande désigne un produit "
                       "qui existe ?",
               ["FOREIGN KEY (ID_PRODUIT) REFERENCES produits(ID_PRODUIT)",
                "UNIQUE (ID_PRODUIT)", "CHECK (ID_PRODUIT > 0)", "INDEX (ID_PRODUIT)"], 0,
               "La clé étrangère oblige la valeur à exister dans la table référencée ; "
               "UNIQUE, CHECK et INDEX ne regardent que la table elle-même.")),
        ("Le gérant veut le chiffre d'affaires de chaque produit, mais seulement ceux qui "
         "dépassent 500 €.",
         K.fill(req, "Chiffre d'affaires par produit, au-dessus de 500 €.",
                "SELECT p.NOM, SUM(l.QTE * l.PRIX_UNITAIRE) AS ca\nFROM lignes l\n"
                "___ produits p ON p.ID_PRODUIT = l.ID_PRODUIT\n___ p.NOM\n___ ca > 500;",
                ["JOIN", "GROUP BY", "HAVING"],
                "On joint les lignes à leur produit, on regroupe par produit, puis HAVING filtre "
                "les groupes : WHERE ne peut pas porter sur un agrégat.",
                distractors=["WHERE", "ORDER BY"])),
        ("Un stagiaire a écrit la liste des clients qui n'ont jamais commandé. Elle ne renvoie "
         "jamais rien.",
         K.bug(req, "Cette requête doit lister les clients sans commande. Quelle ligne est fausse ?",
               ["SELECT c.NOM", "FROM clients c",
                "LEFT JOIN commandes co ON co.ID_CLIENT = c.ID_CLIENT",
                "WHERE co.ID_CLIENT = NULL;"], 3,
               "Une comparaison avec NULL n'est jamais vraie : il faut WHERE co.ID_CLIENT IS NULL.")),
        ("Sur le site, la recherche colle la saisie dans la requête. Un visiteur tape "
         "`' OR '1'='1` et voit tous les clients.",
         K.mcq(N("Injection SQL"), "Quelle correction règle l'injection SQL à la source ?",
               ["Une requête préparée, la saisie passée en paramètre",
                "Retirer les guillemets de la saisie à la main",
                "Limiter le champ à 20 caractères",
                "Masquer les messages d'erreur SQL"], 0,
               "Avec une requête préparée, la valeur n'est jamais lue comme du SQL. Filtrer "
               "à la main oublie toujours un cas ; cacher les erreurs ne bloque rien.")),
        ("Tu réécris la recherche avec PDO.",
         K.fill(N("Requêtes préparées"), "Complète la recherche de produits avec PDO.",
                "$stmt = $pdo->___('SELECT NOM, PRIX FROM produits WHERE NOM LIKE :motif');\n"
                "$stmt->___(['motif' => \"%$saisie%\"]);\n"
                "$produits = $stmt->___(PDO::FETCH_ASSOC);",
                ["prepare", "execute", "fetchAll"],
                "prepare envoie la requête avec son paramètre nommé, execute fournit la valeur, "
                "fetchAll récupère toutes les lignes.",
                distractors=["query", "exec", "fetch"])),
        ("Valider une commande enregistre la commande puis ses lignes. Si une étape échoue, "
         "rien ne doit rester en base.",
         K.order(N("Transactions et appels de procédures"),
                 "Remets dans l'ordre l'enregistrement d'une commande en transaction.",
                 ["$pdo->beginTransaction();",
                  "Insérer la commande dans commandes",
                  "$id = $pdo->lastInsertId();",
                  "Insérer chaque ligne avec ID_COMMANDE = $id",
                  "$pdo->commit();"],
                 "On ouvre la transaction, on crée la commande, on récupère son identifiant pour "
                 "les lignes, puis on valide. En cas d'exception : rollBack().")),
        ("Le stock ne doit jamais devenir négatif, même si quelqu'un modifie la base à la main.",
         K.mcq(N("Triggers"), "Quel mécanisme empêche à coup sûr un stock négatif ?",
               ["Un trigger BEFORE UPDATE qui lève une erreur (SIGNAL) si NEW.STOCK < 0",
                "Un trigger AFTER UPDATE qui remet le stock à 0",
                "Un contrôle en JavaScript dans le formulaire",
                "Une vue qui n'affiche que les stocks positifs"], 0,
               "Le trigger BEFORE s'exécute avant l'écriture et peut la refuser. En AFTER, la "
               "ligne est déjà écrite ; le JavaScript se contourne ; une vue ne protège rien.")),
    ])


def r301(K):
    N = lambda t: f"R3.01 · {t}"  # noqa: E731
    secu = N("Sécurité")
    K.case("cas-r301-club", "L'inscription au club de sport",
           "L'association sportive de l'IUT veut une page d'inscription en PHP : formulaire, "
           "enregistrement en base, espace membre. Tu t'en charges, du formulaire jusqu'au "
           "passage sous Yasmf.", [
        ("Le formulaire envoie nom, e-mail et mot de passe, et crée un compte.",
         K.mcq(N("Formulaires GET et POST"),
               "Quelle méthode pour un formulaire d'inscription avec mot de passe ?",
               ["POST", "GET", "HEAD", "Peu importe"], 0,
               "POST : les données ne passent pas dans l'URL (historique, journaux) et la "
               "requête modifie l'état du serveur. GET est fait pour lire.")),
        ("Le script reçoit la saisie et affiche le nom sur la page de confirmation.",
         K.fill(N("Valider et afficher sans risque"),
                "Lis le nom envoyé puis affiche-le sans risque.",
                "$nom = trim($_POST['nom'] ___ '');\necho 'Bienvenue ' . ___($nom);",
                ["??", "htmlspecialchars"],
                "?? donne une valeur par défaut si le champ manque ; htmlspecialchars neutralise "
                "le HTML et le JavaScript glissés dans la saisie (XSS).",
                distractors=["?:", "strip_tags", "addslashes"])),
        ("Il faut ranger le mot de passe en base.",
         K.mcq(secu, "Comment enregistrer le mot de passe d'un membre ?",
               ["password_hash($mdp, PASSWORD_DEFAULT)", "md5($mdp)",
                "base64_encode($mdp)", "En clair, la base est protégée"], 0,
               "password_hash sale et hache avec un algorithme lent, prévu pour ça ; on vérifie "
               "avec password_verify. md5 se casse vite, base64 se décode.")),
        ("Après l'inscription, un membre rafraîchit la page : son inscription part une seconde fois.",
         K.mcq(N("Redirections et PRG"), "Comment éviter le double envoi au rafraîchissement ?",
               ["Après le POST, rediriger (header('Location: ...') puis exit)",
                "Désactiver la touche F5 en JavaScript",
                "Passer le formulaire en GET",
                "Stocker le formulaire dans un cookie"], 0,
               "Schéma POST-Redirect-GET : la page affichée vient d'un GET, que l'on peut "
               "recharger sans rien renvoyer.")),
        ("L'espace membre affiche « headers already sent » et ne redirige pas les visiteurs.",
         K.bug(N("Sessions"), "Quelle ligne empêche la redirection ?",
               ["<?php", "echo '<h1>Espace membre</h1>';", "session_start();",
                "if (!isset($_SESSION['membre'])) {", "    header('Location: connexion.php');",
                "    exit;", "}"], 1,
               "Rien ne doit être affiché avant session_start() et header() : ils envoient des "
               "en-têtes HTTP. Le titre s'affiche après la vérification.")),
        ("À la connexion réussie, on veut éviter qu'un pirate impose son identifiant de session.",
         K.short(N("Sessions"),
                 "Quelle fonction appelle-t-on juste après une connexion réussie, contre la "
                 "fixation de session ?",
                 ["session_regenerate_id(true)", "session_regenerate_id",
                  "session_regenerate_id()"],
                 "session_regenerate_id(true) donne un nouvel identifiant et supprime l'ancien.")),
        ("Le club passe le site sous Yasmf. Tu suis une requête de bout en bout.",
         K.order(N("Yasmf : cycle d'une requête"), "Remets dans l'ordre le trajet d'une requête Yasmf.",
                 ["index.php reçoit la requête", "Le routeur lit controller et action",
                  "La fabrique crée le contrôleur et son service",
                  "Le contrôleur remplit une View", "render() produit le HTML"],
                 "Point d'entrée unique, routeur, fabrique, action du contrôleur, puis rendu de la vue.")),
        ("Avant la mise en ligne, tu fais le point sur les attaques.",
         K.match(secu, "Associe chaque risque à sa parade.",
                 [("XSS", "htmlspecialchars à l'affichage"),
                  ("Injection SQL", "Requête préparée"),
                  ("CSRF", "Jeton aléatoire dans le formulaire"),
                  ("Base volée", "password_hash"),
                  ("Double envoi", "Redirection après POST")],
                 "Chaque attaque a sa parade : échapper, préparer, vérifier un jeton, hacher, rediriger.")),
    ])


def r309(K):
    N = lambda t: f"R3.09 · {t}"  # noqa: E731
    sym, rsa, sig = (N("Symétrique, asymétrique et Diffie-Hellman"), N("RSA"),
                     N("Hachage et signature"))
    K.case("cas-r309-messagerie", "La messagerie de la startup",
           "Une startup lance une messagerie pour ses clients. Tu conçois sa sécurité : "
           "s'entendre sur une clé, chiffrer, signer, ranger les mots de passe et supporter "
           "une liaison radio bruitée. Les nombres sont petits pour calculer à la main.", [
        ("Alice et Bob s'entendent sur une clé par Diffie-Hellman avec p = 23 et g = 5. "
         "Alice garde a = 6 et publie A = 8 ; Bob publie B = 19.",
         K.short(sym, "Avec p = 23, a = 6 et B = 19, quel secret commun Alice calcule-t-elle ?",
                 ["2"],
                 "s = B^a mod p = 19^6 mod 23 = 2. Bob trouve la même valeur avec A^b = 8^15 mod 23.")),
        ("Ce secret sert de clé pour tous les messages de la conversation.",
         K.mcq(sym, "Une fois la clé partagée, comment chiffrer les messages ?",
               ["Chiffrement symétrique (AES) avec cette clé",
                "RSA sur chaque message", "Un hachage SHA-256", "Vigenère avec cette clé"], 0,
               "Le symétrique est rapide ; l'asymétrique et Diffie-Hellman servent à établir "
               "la clé. Un hachage ne se déchiffre pas ; Vigenère est cassé.")),
        ("Le serveur crée sa paire RSA avec p = 5, q = 11 et e = 3.",
         K.short(rsa, "Avec p = 5, q = 11 et e = 3, quelle est la clé privée d ?", ["27"],
                 "n = 55, φ(n) = 4 × 10 = 40 ; d est l'inverse de 3 modulo 40 : 3 × 27 = 81 = 2 × 40 + 1.")),
        ("Un client envoie le message m = 2 au serveur, chiffré avec sa clé publique (e = 3, n = 55).",
         K.short(rsa, "Chiffre m = 2 avec la clé publique (e = 3, n = 55). Quel est c ?", ["8"],
                 "c = m^e mod n = 2^3 mod 55 = 8. Le serveur retrouve m avec 8^27 mod 55 = 2.")),
        ("Le serveur publie une annonce de maintenance ; les clients doivent être sûrs qu'elle vient de lui.",
         K.mcq(sig, "Pour signer son annonce, le serveur utilise…",
               ["sa clé privée", "sa clé publique", "la clé publique du client",
                "le secret Diffie-Hellman"], 0,
               "On signe (l'empreinte du message) avec sa clé privée ; tout le monde vérifie avec "
               "la clé publique.")),
        ("Les mots de passe sont stockés hachés. Un collègue demande à quoi sert le sel.",
         K.mcq(sig, "Pourquoi ajouter un sel avant de hacher un mot de passe ?",
               ["Deux mots de passe identiques donnent des empreintes différentes",
                "Pour pouvoir déchiffrer l'empreinte", "Pour hacher plus vite",
                "Pour raccourcir l'empreinte"], 0,
               "Le sel, aléatoire et propre à chaque compte, rend inutiles les tables précalculées "
               "et cache les mots de passe communs.")),
        ("Les messages passent aussi par une liaison radio bruitée, protégée par un code de "
         "distance minimale 3.",
         K.short(N("Codes détecteurs et correcteurs"),
                 "Combien d'erreurs par mot un code de distance minimale 3 peut-il corriger ?", ["1"],
                 "Il corrige ⌊(d − 1)/2⌋ = 1 erreur et en détecte d − 1 = 2.")),
        ("Bilan de l'architecture : chaque besoin a son outil.",
         K.match(sig, "Associe chaque besoin à l'outil qui y répond.",
                 [("Confidentialité", "Chiffrement"), ("Intégrité", "Empreinte (hachage)"),
                  ("Prouver l'émetteur", "Signature"),
                  ("Clé sur un canal public", "Diffie-Hellman")],
                 "Chiffrer cache, hacher détecte les modifications, signer prouve l'origine, "
                 "Diffie-Hellman établit une clé sans l'envoyer.")),
    ])


def r308(K):
    N = lambda t: f"R3.08 · {t}"  # noqa: E731
    disc = N("Lois discrètes usuelles")
    K.case("cas-r308-usine", "Le contrôle qualité de l'usine",
           "Une usine fabrique des composants électroniques ; 3 % sortent défectueux. Le "
           "responsable qualité te confie ses calculs : lots, approximations, mesures et "
           "état des machines.", [
        ("On prélève un lot de 20 composants, indépendants. X compte les défectueux.",
         K.mcq(disc, "Quelle loi suit X, le nombre de défectueux sur 20 si 3 % sont défectueux ?",
               ["B(20 ; 0,03)", "P(0,03)", "G(0,03)", "U(0 ; 20)"], 0,
               "20 épreuves indépendantes, même probabilité de succès : loi binomiale.")),
        ("Le responsable veut savoir combien de défectueux attendre par lot.",
         K.short(disc, "X suit B(20 ; 0,03). Que vaut E(X) ?", ["0,6"],
                 "E(X) = n × p = 20 × 0,03 = 0,6.", tolerance=0.001)),
        ("Un client exige des lots sans aucun défaut.",
         K.short(disc, "X suit B(20 ; 0,03). Calcule P(X = 0), arrondi à 0,001.", ["0,544"],
                 "P(X = 0) = 0,97^20 ≈ 0,544 : un lot sur deux environ est parfait.",
                 tolerance=0.002)),
        ("Pour les gros lots de 200 pièces, le calcul binomial devient lourd.",
         K.mcq(disc, "Pour B(200 ; 0,03), quelle approximation utiliser ?",
               ["Poisson de paramètre 6", "Poisson de paramètre 0,03",
                "Géométrique de paramètre 0,03", "Uniforme sur 0..200"], 0,
               "n grand et p petit : B(n ; p) ≈ P(np), ici np = 200 × 0,03 = 6.")),
        ("Le diamètre D d'une pièce suit N(10 ; 0,2²), en mm. Au-delà de 10,4 mm, elle est rejetée.",
         K.short(N("Loi normale"), "D suit N(10 ; 0,2²). Calcule P(D > 10,4) (Φ(2) ≈ 0,9772).",
                 ["0,0228"],
                 "Z = (10,4 − 10) / 0,2 = 2, donc P(D > 10,4) = 1 − Φ(2) ≈ 0,0228.",
                 tolerance=0.0005)),
        ("Chaque heure, on mesure la moyenne de 100 pièces.",
         K.short(N("Loi des grands nombres et TCL"),
                 "Diamètres d'écart-type 0,2 mm : quel est l'écart-type de la moyenne de 100 pièces ?",
                 ["0,02"], "σ / √n = 0,2 / 10 = 0,02 mm : la moyenne varie dix fois moins.",
                 tolerance=0.0001)),
        ("Une machine réglée le reste le lendemain avec probabilité 0,9 ; déréglée, elle est "
         "réparée avec probabilité 0,6. Elle est réglée aujourd'hui.",
         K.short(N("Chaînes de Markov"),
                 "Réglée → réglée : 0,9 ; déréglée → réglée : 0,6. Partant réglée, probabilité "
                 "d'être réglée dans 2 jours ?",
                 ["0,87"], "0,9 × 0,9 + 0,1 × 0,6 = 0,81 + 0,06 = 0,87.", tolerance=0.001)),
        ("Sur le long terme, quelle part du temps la machine est-elle réglée ?",
         K.short(N("Chaînes de Markov"),
                 "Réglée → réglée : 0,9 ; déréglée → réglée : 0,6. Proportion de temps réglée à "
                 "long terme (à 0,01 près) ?",
                 ["0,857", "6/7"],
                 "π = 0,9 π + 0,6 (1 − π) donne 0,7 π = 0,6, soit π = 6/7 ≈ 0,857.",
                 tolerance=0.006)),
    ])


def r304(K):
    N = lambda t: f"R3.04 · {t}"  # noqa: E731
    solid = N("Principes SOLID")
    K.case("cas-r304-livraison", "Refactoriser l'appli de livraison",
           "Une appli de livraison de repas a grossi trop vite : une classe fait tout, chaque "
           "nouveauté casse quelque chose. Tu mènes la remise à plat, principe par principe et "
           "patron par patron.", [
        ("La classe Commande calcule le prix, envoie les e-mails et écrit en base.",
         K.mcq(solid, "Une classe qui calcule, envoie des e-mails et écrit en base viole d'abord…",
               ["la responsabilité unique (S)", "la substitution de Liskov (L)",
                "la ségrégation des interfaces (I)", "l'inversion des dépendances (D)"], 0,
               "Elle a trois raisons de changer : on la découpe en trois classes.")),
        ("Pour ajouter la livraison à vélo, il faut modifier un grand switch sur le mode de livraison.",
         K.mcq(N("Patrons de comportement"),
               "Quel patron permet d'ajouter un mode de livraison sans toucher au code existant ?",
               ["Stratégie", "Singleton", "Décorateur", "Façade"], 0,
               "Chaque mode devient une classe qui implémente une interface commune : on en "
               "ajoute une sans modifier les autres (ouvert/fermé).")),
        ("Quand une commande change d'état, le client, le restaurant et la compta doivent être prévenus.",
         K.mcq(N("Patrons de comportement"),
               "Plusieurs objets doivent réagir au changement d'état d'une commande. Quel patron ?",
               ["Observateur", "Adaptateur", "Fabrique", "Composite"], 0,
               "Les abonnés s'inscrivent auprès de la commande, qui les notifie sans les connaître.")),
        ("Le nouveau prestataire de paiement propose une interface différente de celle de l'appli.",
         K.mcq(N("Patrons de structure"),
               "Comment brancher un service externe dont l'interface ne correspond pas à la tienne ?",
               ["Un adaptateur", "Un singleton", "Une stratégie", "Un observateur"], 0,
               "L'adaptateur implémente l'interface attendue et traduit les appels vers le service.")),
        ("Les notifications (SMS, e-mail, push) sont créées avec des new un peu partout.",
         K.mcq(N("Patrons de conception : création"),
               "Quel patron regroupe la création des notifications selon leur type ?",
               ["Fabrique", "Observateur", "Façade", "Itérateur"], 0,
               "La fabrique centralise le choix de la classe concrète : le reste du code ne "
               "dépend que de l'interface Notification.")),
        ("Dans le modèle, une commande contient des lignes qui n'existent pas sans elle.",
         K.mcq(N("Diagramme de classes UML"),
               "Commande contient des Lignes détruites avec elle. Quelle relation UML ?",
               ["Composition (losange plein)", "Agrégation (losange vide)",
                "Héritage (triangle)", "Dépendance (pointillés)"], 0,
               "Composition : la partie ne vit pas sans le tout.")),
        ("Pour la revue de code finale, tu récapitules SOLID à l'équipe.",
         K.match(solid, "Associe chaque principe SOLID à sa règle.",
                 [("S", "Une seule raison de changer"),
                  ("O", "Ajouter sans modifier"),
                  ("L", "Une sous-classe remplace sa mère"),
                  ("I", "Des interfaces petites et ciblées"),
                  ("D", "Dépendre d'abstractions")],
                 "Responsabilité unique, ouvert/fermé, Liskov, ségrégation des interfaces, "
                 "inversion des dépendances.")),
    ])


def droit(K):
    N = lambda t: f"Droit · {t}"  # noqa: E731
    donnees, acteurs = N("RGPD et données personnelles"), N("RGPD : acteurs et principes")
    K.case("cas-droit-covoiturage", "L'appli de covoiturage étudiant",
           "Le BDE lance une appli de covoiturage entre étudiants : profils, trajets, notes. "
           "Avant l'ouverture, tu vérifies que tout respecte le RGPD.", [
        ("Chaque conducteur renseigne son numéro étudiant.",
         K.mcq(donnees, "Le numéro étudiant d'un conducteur est-il une donnée personnelle ?",
               ["Oui, indirectement identifiante", "Non, c'est un simple numéro",
                "Seulement s'il est affiché publiquement", "Seulement avec le nom à côté"], 0,
               "Une liste permet de le relier à la personne : il la rend identifiable.")),
        ("Une case permet d'indiquer une situation de handicap pour obtenir une place adaptée.",
         K.mcq(donnees, "Une information sur le handicap d'un utilisateur est…",
               ["une donnée de santé, donc sensible : interdite sauf exception",
                "une donnée ordinaire", "une donnée publique",
                "hors RGPD car fournie volontairement"], 0,
               "Les données de santé sont sensibles ; il faut une exception, par exemple un "
               "consentement explicite.")),
        ("Le BDE décide pourquoi et comment les données sont traitées ; un hébergeur les stocke "
         "selon ses instructions.",
         K.mcq(acteurs, "L'hébergeur qui stocke les données pour le BDE, selon ses instructions, est…",
               ["sous-traitant", "responsable du traitement", "responsable conjoint", "DPO"], 0,
               "Il traite pour le compte du responsable (le BDE), qui fixe finalités et moyens.")),
        ("L'inscription affiche « J'accepte les offres des partenaires », case déjà cochée.",
         K.tf(acteurs, "Une case précochée « J'accepte les offres des partenaires » vaut consentement.",
              False, "Le consentement suppose une action positive : une case précochée ne vaut pas.")),
        ("Le trésorier veut vendre les trajets nominatifs à une auto-école partenaire.",
         K.mcq(acteurs, "Revendre les trajets nominatifs à une auto-école, sans rien demander, heurte…",
               ["la limitation des finalités", "la portabilité", "le droit à l'oubli seulement",
                "rien, les données appartiennent au BDE"], 0,
               "Les données ont été collectées pour le covoiturage : les réutiliser pour un "
               "autre but demande une nouvelle base juridique.")),
        ("Un ancien membre demande ses trajets dans un fichier pour les importer dans une autre appli.",
         K.mcq(acteurs, "Recevoir ses données dans un format lisible par machine pour les "
                        "réutiliser ailleurs, c'est le droit…",
               ["à la portabilité", "d'opposition", "de rectification", "à la limitation"], 0,
               "Portabilité : format structuré, courant, lisible par machine.")),
        ("Pour des statistiques, on remplace les noms par un numéro aléatoire et on garde la "
         "table de correspondance.",
         K.tf(donnees, "Remplacer les noms par des numéros en gardant la table de correspondance "
                       "rend les données anonymes.",
              False, "C'est une pseudonymisation : la table permet de revenir aux personnes, ce "
                     "sont toujours des données personnelles.")),
    ])


def r302(K):
    N = lambda t: f"R3.02 · {t}"  # noqa: E731
    classe, hachage = N("Classe, constructeur et this"), N("Ensembles et tables de hachage")
    K.case("cas-r302-mediatheque", "Le logiciel de la médiathèque",
           "La médiathèque du quartier veut gérer ses livres et ses DVD en Java : fiches, "
           "recherche rapide, réservations. Tu écris les classes et choisis les bonnes "
           "collections.", [
        ("Tu commences par la classe Livre ; son constructeur reçoit le titre.",
         K.fill(classe, "Complète le constructeur de la classe Livre.",
                "public class Livre {\n  private String titre;\n\n"
                "  public ___(String titre) {\n    ___.titre = titre;\n  }\n}",
                ["Livre", "this"],
                "Le constructeur porte le nom de la classe, sans type de retour ; this désigne "
                "l'objet courant, obligatoire quand le paramètre a le même nom que l'attribut.",
                distractors=["void", "super"])),
        ("Deux fiches du même livre (même ISBN) existent : `l1 == l2` renvoie false.",
         K.mcq(classe, "Deux objets Livre ont le même ISBN mais l1 == l2 vaut false. Que faire ?",
               ["Redéfinir equals (comparer les ISBN) et l'utiliser",
                "Utiliser === à la place de ==", "Rendre l'attribut isbn static",
                "Comparer les hashCode avec =="], 0,
               "Sur des objets, == compare les références ; equals, redéfinie, compare les valeurs.")),
        ("Livre et Dvd héritent de Document, dont l'attribut titre est private avec un getter getTitre().",
         K.bug(N("Héritage"), "Cette classe ne compile pas. Quelle ligne est fautive ?",
               ["public class Dvd extends Document {", "  private int duree;",
                "  public Dvd(String titre, int duree) {", "    super(titre);",
                "    this.duree = duree;", "  }", "  public String resume() {",
                "    return titre + \" (\" + duree + \" min)\";", "  }", "}"], 7,
               "Une classe fille n'accède pas aux membres private de sa mère : il faut getTitre().")),
        ("Le catalogue est une List<Document> qui mélange livres et DVD ; on affiche "
         "doc.resume() pour chacun.",
         K.mcq(N("Polymorphisme"),
               "Dans une List<Document> mélangeant Livre et Dvd, quelle version de resume() "
               "s'exécute pour chaque élément ?",
               ["Celle de la classe réelle de l'objet", "Toujours celle de Document",
                "Celle de la première classe ajoutée", "Aucune : il faut un cast"], 0,
               "Liaison dynamique : la méthode est choisie à l'exécution selon le type réel.")),
        ("À l'accueil, on retrouve un document par son ISBN parmi 10 000, des centaines de fois par jour.",
         K.mcq(hachage, "Quelle structure pour retrouver vite un document par son ISBN ?",
               ["HashMap<String, Document>", "ArrayList<Document> parcourue",
                "LinkedList<Document>", "Une pile de documents"], 0,
               "Une table de hachage trouve une clé en temps constant ; une liste se parcourt.")),
        ("Pour la page d'accueil, il faut la liste des auteurs, sans doublon et triée.",
         K.mcq(hachage, "Des auteurs sans doublon et triés : quelle collection ?",
               ["TreeSet<String>", "HashSet<String>", "ArrayList<String>", "LinkedList<String>"], 0,
               "Un Set refuse les doublons ; TreeSet garde l'ordre (Comparable), HashSet aucun.")),
        ("Les réservations d'un livre très demandé : premier arrivé, premier servi.",
         K.fill(N("Piles et files"), "Complète la file des réservations.",
                "Queue<String> resa = new LinkedList<>();\nresa.___(\"Léa\");\n"
                "resa.offer(\"Tom\");\nString suivant = resa.___(); // Léa, retirée de la file",
                ["offer", "poll"],
                "offer ajoute en queue, poll retire et renvoie la tête (null si vide) ; peek "
                "lirait sans retirer.",
                distractors=["push", "peek", "pop"])),
        ("Les ISBN sont aussi rangés dans un arbre binaire de recherche pour l'inventaire.",
         K.mcq(N("Récursivité et arbres"),
               "Quel parcours d'un ABR donne les ISBN dans l'ordre croissant ?",
               ["Infixe (gauche, nœud, droite)", "Préfixe (nœud, gauche, droite)",
                "Postfixe (gauche, droite, nœud)", "En largeur"], 0,
               "À gauche les plus petits, à droite les plus grands : l'infixe sort tout trié.")),
    ])


def sae(K):
    N = lambda t: f"SAE S3.01 · {t}"  # noqa: E731
    git, reseau = N("Git et GitHub"), N("Sockets et threads JavaFX")
    K.case("cas-sae-quiz", "Le quiz en réseau de l'équipe",
           "Ton équipe de SAÉ code un quiz multijoueur en JavaFX : un serveur, des clients, "
           "des questions lues dans un fichier, des scores sauvegardés. Tu prends en charge "
           "la partie score et réseau, en respectant les règles Git du projet.", [
        ("Tu démarres la fonctionnalité de score sur sa propre branche.",
         K.order(git, "Remets dans l'ordre le travail sur une nouvelle branche.",
                 ["git branch score", "git checkout score", "git add Score.java",
                  "git commit -m \"feat: calcul du score\"", "git push -u origin score"],
                 "Créer la branche, s'y placer, indexer, valider, puis publier avec le suivi (-u).")),
        ("Tu corriges un bug : le score devenait négatif après une mauvaise réponse.",
         K.mcq(N("Commits conventionnels"), "Quel message de commit respecte la convention ?",
               ["fix: score négatif après une mauvaise réponse", "fix",
                "US3.2", "correction de trucs"], 0,
               "type: description explicite. Un type ou un identifiant seul ne suffit pas.")),
        ("Tu ajoutes le dossier build/ au .gitignore.",
         K.mcq(N("Commits conventionnels"), "Ajouter build/ au .gitignore : quel type de commit ?",
               ["chore", "feat", "fix", "style"], 0,
               "chore : ni code ni tests (configuration du dépôt).")),
        ("Le pseudo d'un joueur doit faire 3 à 12 lettres ou chiffres.",
         K.fill(N("Expressions régulières en Java"),
                "Vérifie qu'un pseudo contient 3 à 12 lettres ou chiffres.",
                "if (pseudo.___(\"[a-zA-Z0-9]{___}\")) {\n  // pseudo accepté\n}",
                ["matches", "3,12"],
                "matches exige que toute la chaîne corresponde ; {3,12} veut dire entre 3 et 12 fois.",
                distractors=["find", "3-12"])),
        ("Les questions sont lues ligne à ligne dans questions.txt, mais la boucle ne s'arrête jamais.",
         K.bug(N("Fichiers et sérialisation en Java"),
               "Cette lecture ne s'arrête pas en fin de fichier. Quelle ligne est fautive ?",
               ["try (BufferedReader in = new BufferedReader(new FileReader(\"questions.txt\"))) {",
                "  String ligne = in.readLine();", "  while (ligne != \"\") {",
                "    questions.add(ligne);", "    ligne = in.readLine();", "  }", "}"], 2,
               "readLine() renvoie null en fin de fichier : while (ligne != null).")),
        ("Les meilleurs scores doivent survivre à la fermeture : on garde l'objet Classement entier.",
         K.mcq(N("Fichiers et sérialisation en Java"),
               "Comment enregistrer un objet Classement entier dans un fichier ?",
               ["ObjectOutputStream.writeObject, Classement implémente Serializable",
                "PrintWriter.println(classement)", "DataOutputStream.writeInt",
                "RandomAccessFile.seek"], 0,
               "La sérialisation écrit l'objet entier ; on le relit avec readObject et un cast.")),
        ("Le serveur attend que les joueurs se connectent.",
         K.mcq(reseau, "Que fait serverSocket.accept() ?",
               ["Il bloque jusqu'à un client et renvoie une nouvelle Socket pour dialoguer",
                "Il renvoie null tant qu'aucun client n'est là", "Il envoie les questions",
                "Il ferme la connexion précédente"], 0,
               "accept() est bloquant ; on échange ensuite sur la socket qu'il renvoie.")),
        ("Quand un joueur clique sur « Rejoindre », toute la fenêtre se fige quelques secondes.",
         K.mcq(reseau, "L'IHM JavaFX gèle pendant la connexion au serveur. Que faire ?",
               ["Faire l'échange réseau dans une Task en arrière-plan",
                "Ajouter Thread.sleep avant la connexion", "Passer la fenêtre en plein écran",
                "Ouvrir la socket dans le constructeur de la vue"], 0,
               "L'interface n'a qu'un thread : un appel bloquant dedans la gèle.")),
    ])


def r303(K):
    N = lambda t: f"R3.03 · {t}"  # noqa: E731
    acteurs, exig, us = (N("Projet et acteurs"), N("Exigences et analyse métier"),
                         N("User stories, backlog et tests d'acceptation"))
    K.case("cas-r303-cantine", "La réservation de repas au restaurant U",
           "Le restaurant universitaire veut que les étudiants réservent leur repas en ligne. "
           "Une ESN est choisie pour le réaliser. Tu fais l'analyse : acteurs, besoin réel, "
           "user stories et tests d'acceptation.", [
        ("Premier rendez-vous : chacun se présente.",
         K.match(acteurs, "Associe chaque acteur à son rôle.",
                 [("Service de restauration", "MOA"), ("ESN qui développe", "MOE"),
                  ("Cabinet qui aide le client", "AMOA"), ("Étudiant qui réserve", "Utilisateur final")],
                 "La MOA exprime le besoin et valide, la MOE réalise, l'AMOA assiste la MOA, "
                 "l'utilisateur final utilise le produit au quotidien.")),
        ("Le client veut tout le périmètre, un mois plus tôt, au même prix.",
         K.mcq(acteurs, "Avancer la date sans budget en plus, à périmètre égal, risque de dégrader…",
               ["la qualité", "rien, c'est possible", "le nombre d'utilisateurs", "la MOA"], 0,
               "Triangle d'or : périmètre/qualité, coût, délais. Rapide et pas cher : qualité dégradée.")),
        ("Le gérant demande « un bouton pour exporter les réservations en Excel ».",
         K.mcq(exig, "Face à « un bouton pour exporter en Excel », que fait l'analyste ?",
               ["Creuser le besoin : quelles données, pour qui, quand, sous quelle forme",
                "Ajouter le bouton tel quel", "Refuser, Excel n'est pas une exigence",
                "Le reporter au prochain projet"], 0,
               "Une demande cache souvent une solution : le vrai besoin est peut-être de "
               "prévoir les quantités en cuisine.")),
        ("Les tests montrent que l'appli respecte la spécification à la lettre.",
         K.tf(exig, "Une appli conforme à sa spécification est forcément validée.", False,
              "Elle est vérifiée (bien faite). Validée veut dire qu'elle répond au besoin réel : "
              "pas garanti si la spécification était mal comprise.")),
        ("Tu écris la première user story.",
         K.fill(us, "Complète la user story.",
                "___ client du restaurant U, je veux réserver mon repas la veille ___ ne "
                "pas faire la queue.",
                ["En tant que", "afin de"],
                "En tant que <rôle>, je veux <action> afin de <bénéfice>.",
                distractors=["Pour", "parce que"])),
        ("Le PO propose l'US « Gérer tout le restaurant ».",
         K.mcq(us, "« Gérer tout le restaurant » ne tient pas dans un sprint. Quel critère INVEST manque ?",
               ["Small", "Indépendante", "Négociable", "Valeur"], 0,
               "Small : une US doit tenir dans un sprint ; on la découpe.")),
        ("Tu écris le scénario nominal de la réservation.",
         K.order(us, "Remets ce test d'acceptation dans l'ordre.",
                 ["Given un étudiant connecté avec 5 € sur son compte",
                  "And le menu du lendemain est publié",
                  "When il réserve un repas à 3,30 €",
                  "Then sa réservation est confirmée",
                  "And son solde passe à 1,70 €"],
                 "Given le contexte, When l'action, Then le résultat ; And prolonge l'étape précédente.")),
        ("L'équipe rédige ce qui rend un travail « fini ».",
         K.tf(us, "La définition de Fini est propre à chaque user story.", False,
              "Elle est commune à toutes les US ; les tests d'acceptation, eux, sont propres à une US.")),
    ])


def r310(K):
    GP, AG = "(Gestion de projets)", "(Agilité / SCRUM)"
    K.case("cas-r310-festival", "Le site du festival",
           "Une association organise un festival de musique et commande son site de billetterie "
           "pour l'édition 2027. Tu pilotes le projet : cadrage, planning, charge, suivi, "
           "puis passage en Scrum.", [
        ("L'association hésite sur ce qu'il faut gérer comme un projet.",
         K.mcq(f"Concept de projet {GP}", "Lequel est un projet ?",
               ["Créer le site de billetterie de l'édition 2027",
                "Répondre chaque jour aux mails des festivaliers",
                "Mettre à jour le programme chaque semaine",
                "Payer les factures chaque mois"], 0,
               "Un projet est temporaire et unique ; le reste est permanent et répétitif (opérations).")),
        ("Au lancement, tu écris objectifs, exclusions, livrables et critères d'acceptation.",
         K.mcq(f"Processus de management de projet {GP}",
               "L'énoncé du contenu (objectifs, exclusions, livrables) s'écrit pendant…",
               ["le démarrage", "l'exécution", "la clôture", "la surveillance"], 0,
               "Démarrage : le QUOI. Il engage sur le résultat et se vérifie au début et à la fin.")),
        ("Tu construis le planning à partir de la commande.",
         K.order(f"Décomposition PBS WBS RBS CBS {GP}", "Remets la démarche de planification dans l'ordre.",
                 ["PBS : arbre des livrables", "WBS : toutes les tâches", "Durées des tâches",
                  "RBS et CBS : ressources et coûts", "PERT : ordonnancement", "GANTT : planning à barres"],
                 "Des livrables aux tâches, puis durées, ressources et coûts, réseau PERT, enfin Gantt.")),
        ("La maquette demande 6 j·h ; deux graphistes y sont disponibles à 50 %.",
         K.short(f"Jour·homme et durée des tâches {GP}",
                 "6 j·h de travail, 2 personnes disponibles à 50 % : combien de jours ?", ["6"],
                 "Durée = charge ÷ (personnes × disponibilité) = 6 ÷ (2 × 0,5) = 6 jours.",
                 tolerance=0.01)),
        ("Réunion de lancement : une demi-journée avec 4 personnes.",
         K.short(f"Jour·homme et durée des tâches {GP}",
                 "Une réunion de 0,5 jour à 4 personnes représente combien de j·h ?", ["2"],
                 "0,5 jour × 4 personnes = 2 j·h.", tolerance=0.01)),
        ("Chaque mois, une instance décide des arbitrages avec un compte rendu.",
         K.mcq(f"Pilotage de projet {GP}", "Qui préside le comité de pilotage (COPIL) ?",
               ["Le commanditaire", "Le Scrum Master", "Un développeur", "Un festivalier"], 0,
               "Le COPIL est l'instance de décision, présidée par le commanditaire, compte rendu obligatoire.")),
        ("La billetterie passe en Scrum : il faut décider de l'ordre des fonctionnalités.",
         K.mcq(f"Scrum – rôles {AG}", "Qui ordonne le Product Backlog ?",
               ["Le Product Owner", "Le Scrum Master", "Toute l'équipe par vote", "Le COPIL"], 0,
               "Le PO, représentant unique du client, garant de la valeur.")),
        ("Fin du sprint : l'équipe, seule, discute de sa façon de travailler.",
         K.mcq(f"Scrum – événements {AG}",
               "L'équipe seule améliore sa façon de travailler en fin de sprint : c'est…",
               ["la rétrospective", "la revue de sprint", "la mêlée quotidienne", "l'affinage"], 0,
               "La revue améliore le produit (avec les parties prenantes), la rétrospective le processus.")),
        ("Le festival est passé : tu compares le prévu et le réel.",
         K.mcq(f"Clôture de projet {GP}", "À la clôture, pourquoi garder les écarts mesurés ?",
               ["Pour alimenter une base de métriques et mieux estimer les prochains projets",
                "Pour désigner un coupable", "Pour recalculer le budget passé",
                "Ce n'est pas utile"], 0,
               "Les métriques par type de projet améliorent les estimations suivantes.")),
    ])


def r306(K):
    n = "R3.06 · Table de routage IP"
    K.case("cas-r306-mediatheque", "Le réseau de la médiathèque",
           "La médiathèque a deux réseaux : les postes du public en 192.168.1.0/24, reliés au "
           "routeur R1 (192.168.1.254). R1 est relié à R2 par 10.0.0.0/30 (R1 = 10.0.0.1, "
           "R2 = 10.0.0.2). R2 dessert les serveurs en 192.168.2.0/24 et sort vers Internet. "
           "Tu écris les tables de routage.", [
        ("Un poste du public, 192.168.1.10, doit joindre Internet.",
         K.mcq(n, "Postes en 192.168.1.0/24 derrière R1 (192.168.1.254) : prochain saut de la "
                  "ligne Défaut d'un poste ?",
               ["192.168.1.254", "10.0.0.2", "*", "192.168.2.254"], 0,
               "La passerelle doit être joignable directement depuis le poste : c'est R1 côté LAN.")),
        ("Toujours dans la table du poste : la ligne de son propre réseau.",
         K.short(n, "Dans la table d'une machine, quel prochain saut pour son propre réseau "
                    "(directement relié) ?", ["*"],
                 "Réseau directement joignable : pas de routeur intermédiaire, on note *.")),
        ("Dans la table de R1, il faut une ligne vers les serveurs 192.168.2.0/24.",
         K.short(n, "R1 (10.0.0.1) est relié à R2 (10.0.0.2), qui dessert 192.168.2.0/24. "
                    "Prochain saut de R1 vers 192.168.2.0/24 ?", ["10.0.0.2"],
                 "Réseau du LAN non directement relié : P.S. = le routeur qui y mène, R2.")),
        ("Tu comptes les lignes « * » de R1.",
         K.short(n, "R1 a une patte en 192.168.1.0/24 et une en 10.0.0.0/30. Combien de lignes "
                    "avec P.S. = * dans sa table ?", ["2"],
                 "Un routeur a une ligne directe par branche connectée : ici deux.")),
        ("Il reste la ligne Défaut de R1.",
         K.tf(n, "R2 sort vers Internet : la ligne Défaut de R1 a pour prochain saut 10.0.0.2.", True,
              "Toute destination inconnue part vers R2, qui mène à Internet.")),
    ])
