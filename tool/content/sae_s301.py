"""SAE S3.01 : fiches et exercices pour Revizz (Git, Java fichiers/regex/sockets).

Écrit à partir des notes du vault, reformulées. Lancer depuis la racine :
    python3 tool/content/sae_s301.py
"""

from kit import Kit, sec

K = Kit("SAE S3.01", "SAE Application", "#EC4899")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────── Git
n = lesson("sae-git", "Git et GitHub", [
    sec("Le cycle de base",
        "`git add fichier` met le fichier dans l'**index**, `git commit -m \"…\"` enregistre une "
        "révision. `git status` montre l'index et les fichiers modifiés, `git log` l'historique."),
    sec("Annuler",
        "`git restore fichier` : revenir à la version du dernier commit. `git restore --staged "
        "fichier` : le retirer de l'index. `git commit --amend` : corriger le dernier commit "
        "(message ou fichier oublié). `git reset --hard <commit>` : revenir à un commit, **les "
        "modifications sont perdues**."),
    sec("Branches et distant",
        "`git branch nom` crée, `git checkout nom` (ou `git switch`) s'y place, `git merge nom` "
        "fusionne **dans la branche courante**, `git branch -d nom` supprime une branche fusionnée.\n\n"
        "`git clone url`, `git pull origin main`, `git push -u origin branche` (crée le suivi).",
        code="git checkout -b feat/inscription\ngit add src/Inscription.java\n"
             "git commit -m \"feat: US1.2 formulaire d'inscription\"\ngit push -u origin feat/inscription"),
    sec("Ce qui est noté dans la SAE",
        "README (contributeurs, rôles, lien Drive), `.gitignore` soigné, commits réguliers et "
        "explicites, branches aux noms clairs **non supprimées** (preuves), contribution "
        "**équilibrée** ; chacun doit avoir commits, branches, plusieurs **merges** et au moins "
        "un fichier de configuration."),
])
mcq(n, "Quelle commande met un fichier dans l'index ?", ["git commit", "git add", "git push", "git status"], 1, "Le commit enregistre ensuite l'index.")
mcq(n, "Tu as oublié un fichier dans ton dernier commit (pas encore poussé) :", ["git reset --hard", "git add oubli.java puis git commit --amend",
    "git revert", "git branch -d"], 1, "--amend complète le dernier commit.")
mcq(n, "`git merge dev` exécuté sur la branche main :", ["fusionne main dans dev", "fusionne dev dans main", "supprime dev", "crée une branche"], 1,
    "On fusionne dans la branche courante.")
mcq(n, "Quelle commande peut faire perdre du travail ?", ["git status", "git log", "git reset --hard", "git branch"], 2, "Les modifications non commitées disparaissent.")
mcq(n, "Retirer un fichier de l'index sans perdre ses modifications :", ["git restore --staged fichier", "git restore fichier", "git rm fichier", "git reset --hard"], 0,
    "Sans --staged, on écraserait les modifications.")
mcq(n, "Pour la SAE, que faire des branches intermédiaires une fois fusionnées ?", ["Les supprimer", "Les garder : elles servent de preuve", "Les renommer", "Les rebaser"], 1,
    "Recommandation des enseignants.")
order(n, "Remets dans l'ordre le travail sur une nouvelle fonctionnalité.",
      ["git checkout -b feat/panier", "git add src/Panier.java", "git commit -m \"feat: US2.1 ajout au panier\"",
       "git push -u origin feat/panier", "git checkout main", "git merge feat/panier"],
      "Branche, index, commit, push, retour sur main, fusion.")


# 2 ─────────────────────────────────────────── Commits conventionnels
n = lesson("sae-commits", "Commits conventionnels", [
    sec("Le format",
        "`type: description courte et explicite` (portée facultative entre parenthèses). "
        "**Un commit = une tâche.**"),
    sec("Les types",
        "`feat` nouvelle fonctionnalité · `fix` correction de bug · `docs` documentation · "
        "`style` mise en forme du **code** sans effet · `refactor` restructuration sans changer "
        "le comportement · `perf` performances · `test` tests · `build` dépendances, build · "
        "`chore` ni code ni tests (.gitignore) · `revert` annulation · `ci` intégration continue."),
    sec("Le piège",
        "Un identifiant seul ne suffit pas : `feat: US4.5` est refusé ; "
        "`feat: US4.5 suppression d'une commande` est accepté."),
])
mcq(n, "Tu corriges une erreur de calcul du prix :", ["feat:", "fix:", "refactor:", "style:"], 1, "Correction de bug.")
mcq(n, "Tu supprimes des break dans Commande sans changer le comportement :", ["fix:", "perf:", "refactor:", "style:"], 2,
    "Restructuration sans effet visible.")
mcq(n, "Tu mets à jour le .gitignore :", ["chore:", "build:", "docs:", "feat:"], 0, "Ni code ni tests.")
mcq(n, "Tu changes la version de JavaFX dans le pom.xml :", ["chore:", "build:", "ci:", "perf:"], 1, "Build et dépendances.")
mcq(n, "Tu réindentes un package :", ["style:", "refactor:", "fix:", "docs:"], 0, "style = mise en forme du code (pas le style de l'appli).")
mcq(n, "Lequel est accepté ?", ["feat: US4.5", "feat: US4.5 ajout de la suppression d'une commande", "update", "Feat - US4.5"], 1,
    "Un message doit dire ce qui a été fait.")
tf(n, "Le type `style` sert quand on change les couleurs de l'interface de l'application.", False,
   "Il concerne la mise en forme du code ; un changement visible de l'appli est un feat ou un fix.")


# 3 ─────────────────────────────────────────── Regex Java
n = lesson("sae-regex", "Expressions régulières en Java", [
    sec("Les classes",
        "`Pattern.compile(\"motif\")` compile, `motif.matcher(chaine)` crée le moteur, "
        "`while (m.find())` parcourt les occurrences. Motif mal écrit : `PatternSyntaxException`.",
        code="Pattern p = Pattern.compile(\"\\\\d{2}/\\\\d{2}/\\\\d{4}\");\nMatcher m = p.matcher(texte);\n"
             "int nb = 0;\nwhile (m.find()) nb++;"),
    sec("Syntaxe",
        "`.` n'importe quel caractère · `[abc]` un parmi · `[a-z]` intervalle · `[^0-9]` tout sauf · "
        "`\\d` chiffre · `\\w` caractère de mot · `\\s` espace. En Java, **l'antislash se double** : "
        "`\"\\\\d\"`.\n\n"
        "`?` 0 ou 1 · `*` 0 ou plus · `+` 1 ou plus · `{n}` exactement n · `{n,m}` entre n et m."),
    sec("Méthodes utiles",
        "`s.matches(regex)` : la **chaîne entière** doit correspondre. `split(regex)` découpe. "
        "`replaceAll(regex, remplacement)` remplace."),
])
mcq(n, "Que reconnaît `[A-Z][a-z]+` ?", ["Un mot tout en majuscules", "Une majuscule suivie d'au moins une minuscule", "Une lettre", "Rien"], 1,
    "+ = au moins une fois.")
mcq(n, "`\"12345\".matches(\"\\\\d{3}\")` vaut…", ["true", "false", "Erreur", "3"], 1, "matches exige que toute la chaîne corresponde : 5 chiffres ≠ 3.")
mcq(n, "Quel motif pour un code postal à 5 chiffres ?", ["\\d+", "\\d{5}", "[0-5]", "\\w{5}"], 1, "Exactement 5 chiffres (avec matches).")
mcq(n, "`\"Dupon.\"` reconnaît « Dupont », « Dupond »… et aussi :", ["« Dupon »", "« Duponh »", "« Dupontt »", "Rien d'autre"], 1,
    "Le point accepte n'importe quel caractère.")
mcq(n, "Pourquoi écrire `\"\\\\d\"` en Java ?", ["Erreur de frappe", "L'antislash doit être échappé dans une chaîne Java", "Pour deux chiffres", "Pour les nombres négatifs"], 1,
    "La chaîne Java \"\\\\d\" contient \\d.")
mcq(n, "Que vaut `\"a,b;c\".split(\"[,;]\").length` ?", ["1", "2", "3", "5"], 2, "Découpe sur la virgule ou le point-virgule.")
tf(n, "`?` signifie « 0 ou 1 fois ».", True, "Comme dans https? qui accepte http et https.")


# 4 ─────────────────────────────────────────── Fichiers Java
n = lesson("sae-fichiers", "Fichiers et sérialisation en Java", [
    sec("Texte",
        "Écrire : `PrintWriter` (`println`, `printf`). Lire : `BufferedReader(new FileReader(nom))` "
        "avec `readLine()`, qui renvoie **null** en fin de fichier.\n\n"
        "**Toujours fermer** les flux : `try-with-resources`. Gérer les `IOException`.",
        code="try (BufferedReader in = new BufferedReader(new FileReader(\"questions.csv\"))) {\n"
             "    String ligne;\n    while ((ligne = in.readLine()) != null) {\n        traiter(ligne);\n    }\n"
             "} catch (IOException e) {\n    System.err.println(\"Lecture impossible : \" + e.getMessage());\n}"),
    sec("Binaire",
        "Séquentiel : `DataOutputStream`/`DataInputStream` (`writeInt`, `readDouble`). Accès direct : "
        "`RandomAccessFile` et `seek(position)`."),
    sec("Sérialisation",
        "Enregistrer un **objet entier** : `ObjectOutputStream.writeObject(obj)` ; relire : "
        "`readObject()` puis un cast. La classe implémente **`Serializable`** ; `transient` exclut "
        "un attribut."),
])
mcq(n, "Que renvoie `readLine()` en fin de fichier ?", ["\"\"", "null", "-1", "une exception"], 1, "C'est le test d'arrêt de la boucle.")
mcq(n, "Pour sauvegarder un objet Quiz entier, la classe Quiz doit…", ["être final", "implémenter Serializable", "avoir un main", "être abstraite"], 1,
    "Sinon NotSerializableException.")
mcq(n, "À quoi sert `transient` ?", ["À rendre l'attribut constant", "À exclure l'attribut de la sérialisation", "À le rendre public", "À le synchroniser"], 1,
    "Utile pour un mot de passe ou un cache.")
mcq(n, "Pourquoi le try-with-resources ?", ["Pour aller plus vite", "Le flux est fermé automatiquement, même en cas d'exception", "Pour éviter les IOException", "Pour lire en binaire"], 1,
    "Plus d'oubli de close().")
mcq(n, "Lire le 100ᵉ enregistrement binaire sans lire les 99 premiers :", ["BufferedReader", "RandomAccessFile avec seek", "Scanner", "PrintWriter"], 1,
    "Accès direct.")
tf(n, "Un fichier texte écrit sous Windows utilise CR+LF comme fin de ligne, sous Linux LF.", True, "Attention en lisant des fichiers d'un autre système.")


# 5 ─────────────────────────────────────────── Sockets et JavaFX
n = lesson("sae-sockets", "Sockets et threads JavaFX", [
    sec("Client",
        "`new Socket(InetAddress.getByName(ip), port)` se connecte ; on écrit sur "
        "`getOutputStream()`, on lit sur `getInputStream()` (**bloquant**), puis `close()`."),
    sec("Serveur",
        "`new ServerSocket(port)` ; **`accept()` bloque** jusqu'à l'arrivée d'un client et "
        "**renvoie une nouvelle socket** sur laquelle on dialogue ; on ferme les deux. Les échanges "
        "se font en **octets** (attention au tampon et aux conversions). L'IP du serveur : la "
        "laisser **modifiable** par l'utilisateur."),
    sec("JavaFX",
        "L'interface tourne dans **un seul thread** (JavaFX Application Thread). Un échange réseau "
        "dedans **gèle l'IHM** : on le lance en arrière-plan avec une **`Task`** JavaFX."),
])
mcq(n, "Que fait `serverSocket.accept()` ?", ["Envoie un message", "Bloque jusqu'à un client et renvoie une nouvelle socket", "Ferme le serveur", "Choisit le port"], 1,
    "On dialogue ensuite sur la socket renvoyée.")
mcq(n, "L'appli JavaFX se fige pendant l'attente du serveur. Pourquoi ?", ["Le port est faux", "L'échange bloquant s'exécute dans le thread de l'IHM",
    "Il manque close()", "Java est lent"], 1, "À déplacer dans une Task.")
mcq(n, "Quelle classe pour un traitement long en arrière-plan avec JavaFX ?", ["Thread brut", "Task", "Timer", "Socket"], 1, "Recommandée car sûre avec l'IHM.")
mcq(n, "Comment obtenir l'IP du serveur de façon fiable ?", ["getLocalHost() suffit toujours", "Aucune méthode n'est fiable : la laisser modifiable par l'utilisateur",
    "Lire /etc/hosts", "Toujours 127.0.0.1"], 1, "Plusieurs interfaces réseau possibles.")
order(n, "Remets dans l'ordre le côté serveur.",
      ["ServerSocket serveur = new ServerSocket(port);", "Socket client = serveur.accept();", "lire la requête sur client.getInputStream()",
       "répondre sur client.getOutputStream()", "client.close(); serveur.close();"],
      "Ouvrir, attendre un client, lire, répondre, fermer les deux.")


import pratique_sae  # noqa: E402

pratique_sae.add(K)
import cas  # noqa: E402

cas.sae(K)
import production  # noqa: E402

production.sae(K)
K.write()
