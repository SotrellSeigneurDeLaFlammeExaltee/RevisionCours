"""SAE S3.01 : exercices pratiques (trous, ligne fautive, paires)."""


def add(K):
    N = lambda title: f"SAE S3.01 · {title}"  # noqa: E731
    fill, bug, short, match = K.fill, K.bug, K.short, K.match

    n = N("Git et GitHub")
    match(n, "Associe chaque commande Git à son effet.",
          [("git add", "met en zone de préparation"), ("git commit", "enregistre un instantané local"),
           ("git push", "envoie sur le dépôt distant"), ("git pull", "récupère et fusionne"),
           ("git switch -c", "crée une branche et y passe")],
          "Travail local d'abord, partage ensuite.")
    fill(n, "Créer une branche, enregistrer et publier.",
         "git ___ -c feature/login\ngit add .\ngit ___ -m \"feat: écran de connexion\"\ngit ___ -u origin feature/login",
         ["switch", "commit", "push"], "Nouvelle branche, commit, puis push avec suivi (-u).",
         distractors=["checkout", "merge", "pull"])

    n = N("Commits conventionnels")
    match(n, "Associe chaque type de commit à son usage.",
          [("feat", "nouvelle fonctionnalité"), ("fix", "correction de bogue"), ("docs", "documentation"),
           ("refactor", "restructuration sans changer le comportement"), ("test", "ajout de tests")],
          "Format : type(portée): description.")

    n = N("Expressions régulières en Java")
    short(n, "`\"abc123\".matches(\"[a-z]+\\\\d+\")` renvoie… ?", ["true"],
          "Des lettres puis des chiffres : la chaîne entière correspond.")
    match(n, "Associe chaque motif à son sens.",
          [("\\d", "un chiffre"), ("\\w", "lettre, chiffre ou _"), ("+", "une fois ou plus"),
           ("*", "zéro fois ou plus"), ("^", "début de chaîne")],
          "En Java on double l'antislash dans la chaîne : \"\\\\d\".")

    n = N("Fichiers et sérialisation en Java")
    fill(n, "Lire un fichier ligne par ligne en fermant la ressource.",
         "___ (BufferedReader br = new BufferedReader(new FileReader(\"data.txt\"))) {\n"
         "    String ligne;\n    while ((ligne = br.___()) != ___) {\n        traiter(ligne);\n    }\n}",
         ["try", "readLine", "null"], "try-with-resources ferme le lecteur ; readLine renvoie null en fin de fichier.",
         distractors=["catch", "read", "-1"])
    bug(n, "La sérialisation lève NotSerializableException. Quelle ligne corriger ?",
        ["public class Partie {", "    private String nom;", "    private int score;", "}"], 0,
        "La classe doit implémenter Serializable : public class Partie implements Serializable.")

    n = N("Sockets et threads JavaFX")
    bug(n, "Quelle ligne fait planter l'interface JavaFX ?",
        ["new Thread(() -> {", "    String msg = lecteur.readLine();", "    label.setText(msg);", "}).start();"], 2,
        "On ne touche pas l'interface hors du thread JavaFX : Platform.runLater(() -> label.setText(msg)).")
