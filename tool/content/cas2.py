"""Deuxième série de cas pratiques : SQL, web, Java et un cas transverse.

Même règle que cas.py : chaque étape crée un exercice qui reste compréhensible
seul, avec la notion et le chapitre du cours qu'il entraîne.
"""


def r307(K):
    N = lambda t: f"R3.07 · {t}"  # noqa: E731
    req, trig, proc = N("Requêtes et agrégats"), N("Triggers"), N("Transactions et appels de procédures")
    K.case("cas-r307-soldes", "Les soldes du magasin de vêtements",
           "Tu travailles sur la base du magasin (articles, stocks, clients, factures). "
           "Les soldes arrivent : la gérante veut savoir quoi solder, qui relancer, et que "
           "les stocks ne deviennent jamais faux. Les requêtes s'exécutent pour de vrai.", [
        ("Avant tout, la gérante veut voir les déclinaisons en rupture pour ne pas les annoncer.",
         K.sql(req, "Liste la désignation des articles qui ont au moins une déclinaison en "
                    "rupture (STOCK = 0), sans doublon.",
               "boutique",
               "SELECT DISTINCT a.DESIGNATION FROM articles a "
               "JOIN stocksprix s ON s.ARTICLE = a.ID_ARTICLE WHERE s.STOCK = 0",
               "Jointure articles–stocksprix, filtre sur STOCK = 0, et DISTINCT car un article "
               "peut avoir plusieurs déclinaisons en rupture.")),
        ("Elle soldera en priorité les catégories qui dorment en stock.",
         K.sql(req, "Pour chaque catégorie (LIBELLE), donne le stock total, de la plus "
                    "fournie à la moins fournie.",
               "boutique",
               "SELECT c.LIBELLE, SUM(s.STOCK) AS total FROM a_categories c "
               "JOIN articles a ON a.CATEGORIE = c.ID_CATEGORIE "
               "JOIN stocksprix s ON s.ARTICLE = a.ID_ARTICLE "
               "GROUP BY c.LIBELLE ORDER BY total DESC",
               "Deux jointures pour remonter du stock à la catégorie, GROUP BY la catégorie, "
               "SUM du stock, puis ORDER BY … DESC.", ordered=True)),
        ("Les clients qui n'ont jamais acheté recevront un bon de réduction.",
         K.sql(req, "Liste le nom et le prénom des clients qui n'ont aucune facture.",
               "boutique",
               "SELECT c.NOM, c.PRENOM FROM clients c "
               "LEFT JOIN factures_entetes f ON f.CLIENT = c.ID_CLIENT "
               "WHERE f.NO_FCT IS NULL",
               "LEFT JOIN garde tous les clients ; ceux sans facture ont des colonnes de "
               "facture à NULL, qu'on teste avec IS NULL (NOT IN ou NOT EXISTS marchent aussi).")),
        ("Une vendeuse a saisi une remise qui rend un prix négatif. Il faut l'empêcher "
         "côté base, quelle que soit l'appli.",
         K.mcq(trig, "Quel trigger empêche d'enregistrer un prix négatif dans stocksprix ?",
               ["BEFORE UPDATE, qui lève une erreur avec SIGNAL si NEW.PRIX < 0",
                "AFTER UPDATE, qui lève une erreur avec SIGNAL si OLD.PRIX < 0",
                "BEFORE DELETE, qui remet l'ancien prix si NEW.PRIX < 0",
                "AFTER INSERT, qui corrige OLD.PRIX quand il passe sous 0"], 0,
               "Pour refuser, il faut agir AVANT l'écriture et regarder la nouvelle valeur "
               "(NEW). OLD est l'ancienne valeur ; un DELETE n'a pas de NEW.")),
        ("Une vente enregistre la ligne de facture puis baisse le stock. Hier, une panne "
         "entre les deux a laissé un stock faux.",
         K.order(proc, "Remets dans l'ordre l'enregistrement d'une vente en PHP.",
                 ["$pdo->beginTransaction();",
                  "$ligne->execute([...]);",
                  "$stock->execute([...]);",
                  "$pdo->commit();"],
                 "Tout ou rien : on ouvre la transaction, on fait les deux écritures, on "
                 "valide. En cas d'exception, rollBack() annule les deux.")),
        ("Bilan des soldes : la gérante veut le chiffre d'affaires de chaque facture.",
         K.sql(req, "Pour chaque facture (NO_FCT), donne son montant total "
                    "(somme de QUANTITE × PRIX).",
               "boutique",
               "SELECT NO_FCT, SUM(QUANTITE * PRIX) AS montant FROM factures_lignes "
               "GROUP BY NO_FCT",
               "Le montant d'une facture est la somme de ses lignes : GROUP BY NO_FCT et "
               "SUM(QUANTITE * PRIX).")),
    ])


def r301(K):
    N = lambda t: f"R3.01 · {t}"  # noqa: E731
    form, valid, sess = N("Formulaires GET et POST"), N("Valider et afficher sans risque"), N("Sessions")
    sec, upload, prg = N("Sécurité"), N("Envoi de fichiers"), N("Redirections et PRG")
    K.case("cas-r301-asso", "Le site de l'association de jeux",
           "L'association de jeux de société de l'IUT veut un petit site PHP : inscription aux "
           "soirées, espace membre et galerie de photos. Tu le construis étape par étape.", [
        ("Le formulaire d'inscription envoie pseudo, e-mail et mot de passe.",
         K.mcq(form, "Quelle méthode HTTP pour le formulaire d'inscription ?",
               ["POST : il envoie des données sensibles et modifie le serveur",
                "GET : les données restent visibles et peuvent être partagées",
                "GET : c'est la seule méthode qu'un formulaire HTML sait utiliser",
                "POST : c'est obligatoire dès qu'un formulaire a plus de deux champs"], 0,
               "POST pour ce qui modifie le serveur ou transporte un mot de passe ; GET met les "
               "données dans l'URL (historique, journaux).")),
        ("Le pseudo s'affiche ensuite dans la page « Bienvenue ».",
         K.fill(valid, "Complète la validation puis l'affichage du pseudo.",
                "$pseudo = trim($_POST['pseudo'] ?? '');\n"
                "if (___($pseudo) < 3) {\n    $erreurs[] = 'Pseudo trop court';\n}\n"
                "echo 'Bienvenue ' . ___($pseudo);",
                ["strlen", "htmlspecialchars"],
                "On valide la longueur à la réception, on échappe à l'affichage contre le XSS.",
                distractors=["count", "addslashes"])),
        ("Le mot de passe est stocké en base.",
         K.mcq(sec, "Comment stocker le mot de passe d'un membre ?",
               ["password_hash() à l'inscription, puis password_verify() à la connexion",
                "md5() à l'inscription, puis comparaison des deux empreintes md5()",
                "En clair, mais dans une table que seul l'administrateur peut lire",
                "base64_encode() à l'inscription, puis décodage à la connexion"], 0,
               "password_hash sale et ralentit le hachage ; md5 est cassé, base64 n'est pas "
               "un chiffrement et le clair est exclu.")),
        ("Une fois connecté, le membre reste reconnu de page en page.",
         K.fill(sess, "Complète la connexion du membre.",
                "___();\nif (password_verify($mdp, $membre['mdp'])) {\n"
                "    session_regenerate_id(true);\n    $_SESSION['___'] = $membre['id'];\n}",
                ["session_start", "membre"],
                "session_start avant tout accès à $_SESSION ; régénérer l'id à la connexion "
                "évite la fixation de session.",
                distractors=["setcookie", "password"])),
        ("Après l'inscription à une soirée, un F5 réinscrit le membre une deuxième fois.",
         K.mcq(prg, "Comment éviter la double inscription au rechargement ?",
               ["Rediriger en GET après le traitement du POST (Post/Redirect/Get)",
                "Désactiver le bouton du formulaire en JavaScript après le clic",
                "Afficher un message demandant de ne pas recharger la page",
                "Passer le formulaire en GET pour que le rechargement soit sans effet"], 0,
               "Après la redirection, recharger ne refait qu'un GET : le POST n'est pas renvoyé.")),
        ("Les membres peuvent envoyer une photo de soirée pour la galerie.",
         K.mcq(upload, "Quelle vérification protège vraiment l'envoi de photos ?",
               ["Vérifier le type réel du fichier et le renommer côté serveur",
                "Vérifier que le nom du fichier se termine par .jpg ou .png",
                "Faire confiance à $_FILES['photo']['type'] envoyé par le navigateur",
                "Limiter la taille du fichier dans un attribut HTML du formulaire"], 0,
               "Le nom et le type annoncé viennent du client et se falsifient : on contrôle le "
               "contenu et on choisit soi-même le nom stocké.")),
    ])

    # Cas transverse : web, SQL et sécurité dans le même site.
    K.case("cas-r301-billetterie", "L'audit de la billetterie du gala",
           "Le BDE vend les places du gala avec un site PHP + MySQL écrit à la va-vite. "
           "On te demande un audit de sécurité avant l'ouverture des ventes : tu repères chaque "
           "faille et tu proposes la correction.", [
        ("La page de recherche construit sa requête ainsi : "
         "`\"SELECT * FROM billets WHERE nom = '\" . $_GET['nom'] . \"'\"`.",
         K.mcq(sec, "Quelle faille contient cette page de recherche ?",
               ["Une injection SQL : la saisie est collée dans la requête",
                "Une faille CSRF : la requête part sans jeton de formulaire",
                "Une faille XSS : la saisie est affichée sans être échappée",
                "Aucune : la requête est faite en GET, donc en lecture seule"], 0,
               "Concaténer une saisie dans du SQL permet d'en changer le sens.")),
        ("Tu proposes la correction avec PDO.",
         K.produce(N("PDO et base de données"),
                   "Réécris la recherche des billets par nom avec PDO, sans faille.",
                   "$stmt = $pdo->prepare('SELECT * FROM billets WHERE nom = ?');\n"
                   "$stmt->execute([$_GET['nom'] ?? '']);\n$billets = $stmt->fetchAll();",
                   ["`prepare` avec un paramètre `?` ou nommé",
                    "La saisie passe par `execute`, jamais concaténée",
                    "Une valeur par défaut si le paramètre manque"],
                   "Requête préparée : la valeur ne peut plus être lue comme du SQL.")),
        ("Le nom de l'acheteur est affiché tel quel sur le billet en ligne. Quelqu'un s'est "
         "inscrit sous le nom `<script>…</script>`.",
         K.tf(valid, "Échapper avec htmlspecialchars au moment de l'affichage suffit à "
                     "neutraliser ce nom piégé.", True,
              "Le navigateur affiche alors &lt;script&gt; comme du texte au lieu de l'exécuter.")),
        ("Le lien « Annuler mon billet » est `annuler.php?id=42`, en GET, sans autre contrôle.",
         K.mcq(sec, "Quel est le risque de ce lien d'annulation ?",
               ["Un site tiers peut déclencher l'annulation à l'insu du membre (CSRF)",
                "Le serveur risque de mettre ce lien en cache et de le rejouer seul",
                "Le navigateur refusera d'exécuter un lien qui contient un paramètre",
                "Aucun risque, puisque l'utilisateur doit être connecté pour cliquer"], 0,
               "Une action qui modifie doit passer en POST avec un jeton anti-CSRF, et vérifier "
               "que le billet appartient au membre connecté.")),
        ("Le panier de l'acheteur est gardé dans un cookie `prix_total=45`.",
         K.mcq(N("Cookies"), "Pourquoi ce cookie est-il un problème ?",
               ["Le client peut modifier sa valeur et payer le prix qu'il veut",
                "Un cookie ne peut contenir que du texte, pas un nombre",
                "Les cookies expirent toujours à la fermeture du navigateur",
                "Le navigateur refuse les cookies dont le nom contient un _"], 0,
               "Tout ce qui vient du client se falsifie : le prix se recalcule côté serveur, "
               "en session ou depuis la base.")),
    ])


def r302(K):
    N = lambda t: f"R3.02 · {t}"  # noqa: E731
    coll, hash_, poly, rec = (N("Collections et listes"), N("Ensembles et tables de hachage"),
                              N("Polymorphisme"), N("Récursivité et arbres"))
    K.case("cas-r302-tournoi", "Le gestionnaire du tournoi d'e-sport",
           "Le club e-sport organise un tournoi et te confie son petit logiciel Java : "
           "inscriptions, classement, types de matchs et tableau final.", [
        ("Les équipes s'inscrivent une à une ; il faut garder l'ordre d'arrivée.",
         K.mcq(coll, "Quelle collection pour la liste des inscrits, dans l'ordre d'arrivée ?",
               ["Une ArrayList<Equipe>, qui garde l'ordre d'insertion",
                "Un HashSet<Equipe>, qui garde lui aussi l'ordre d'insertion",
                "Une HashMap<Equipe, Integer>, triée par nom d'équipe",
                "Un tableau Equipe[] de taille fixe, redimensionné tout seul"], 0,
               "ArrayList garde l'ordre ; HashSet ne garantit aucun ordre, un tableau ne "
               "s'agrandit pas.")),
        ("Une équipe ne doit pas pouvoir s'inscrire deux fois sous le même nom.",
         K.produce(hash_, "Écris `equals` et `hashCode` de `Equipe`, égales si elles ont le "
                          "même `nom`, pour qu'un `HashSet` refuse les doublons.",
                   "@Override\npublic boolean equals(Object o) {\n"
                   "    return o instanceof Equipe e && nom.equals(e.nom);\n}\n\n"
                   "@Override\npublic int hashCode() {\n    return nom.hashCode();\n}",
                   ["`equals(Object)` vérifie le type", "Compare `nom` avec `equals`",
                    "`hashCode` se calcule sur `nom` seulement"],
                   "HashSet range d'abord par hashCode, puis compare avec equals : les deux "
                   "doivent utiliser les mêmes champs.")),
        ("On compte les victoires de chaque équipe au fil des matchs.",
         K.fill(hash_, "Complète le comptage des victoires.",
                "Map<String, Integer> victoires = new ___<>();\n"
                "victoires.___(gagnant, victoires.getOrDefault(gagnant, 0) + 1);",
                ["HashMap", "put"],
                "Une HashMap associe une clé (l'équipe) à une valeur (son compteur).",
                distractors=["ArrayList", "add"])),
        ("Il existe des matchs en BO1 et en BO3, qui ne se gagnent pas pareil.",
         K.short(poly, "Qu'affiche ce code ?", ["2"],
                 "La méthode appelée dépend du type réel de l'objet (Bo3), pas du type déclaré.",
                 code="abstract class Match { abstract int manchesPourGagner(); }\n"
                      "class Bo1 extends Match { int manchesPourGagner() { return 1; } }\n"
                      "class Bo3 extends Match { int manchesPourGagner() { return 2; } }\n\n"
                      "Match m = new Bo3();\nSystem.out.println(m.manchesPourGagner());")),
        ("Le tableau final est un arbre : chaque match a deux matchs fils (les demi-finales…).",
         K.short(rec, "Avec cette méthode, combien de matchs compte un tableau de 3 niveaux "
                      "(finale, demi-finales, quarts) ?", ["7"],
                 "1 + 2 + 4 = 7 : chaque niveau double le nombre de matchs.",
                 code="int nbMatchs(Noeud n) {\n    if (n == null) return 0;\n"
                      "    return 1 + nbMatchs(n.gauche) + nbMatchs(n.droite);\n}")),
    ])
