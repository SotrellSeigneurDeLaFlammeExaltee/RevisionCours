"""Compléments des matières les plus minces : R3.06, R3.10, R3.12, R3.13, R3.14, Droit.

Écrit à partir des notes du vault, reformulées. Chaque fonction est appelée en
dernier par le script de sa matière : les ids existants ne bougent pas.
"""


def _notion(K, start):
    """La notion de la fiche dont le titre commence par `start`."""
    return next(l["notion"] for l in K.lessons if l["title"].startswith(start))


def r306(K):
    n = _notion(K, "Table de routage")
    K.match(n, "Associe chaque ligne de table à son prochain saut.",
            [("Réseau directement relié", "*"),
             ("Défaut d'une machine", "sa passerelle"),
             ("Réseau du LAN derrière un autre routeur", "ce routeur")],
            "`*` veut dire : pas de routeur intermédiaire.")
    K.short(n, "R1 est relié à 192.168.1.0, 192.168.2.0 et 10.0.0.0. Combien de lignes avec `*` "
               "contient sa table ?", ["3", "trois"],
            "Une ligne par réseau directement relié.")
    K.bug(n, "PC1 est dans 192.168.1.0, sa passerelle est R1 (192.168.1.1 d'un côté, 10.0.0.1 de "
             "l'autre). Quelle ligne de sa table est fausse ?",
          ["Destinataire    P.S.        Interface",
           "192.168.1.0     *           192.168.1.20",
           "Défaut          10.0.0.1    192.168.1.20"], 2,
          "Le prochain saut doit être joignable depuis PC1 : c'est l'adresse de R1 de son côté, "
          "192.168.1.1.")
    K.order(n, "Un paquet part de M2 vers M4, sur un réseau qui n'est pas relié à M2. Remets les "
               "étapes dans l'ordre.",
            ["M2 cherche le réseau de M4 dans sa table",
             "Absent : M2 prend la ligne Défaut",
             "M2 envoie le paquet à R1, sa passerelle",
             "R1 trouve la ligne qui mène à R2",
             "R2 est relié au réseau de M4 (ligne `*`)",
             "R2 livre le paquet à M4"],
            "Chaque routeur ne connaît que le saut suivant, jamais le chemin entier.")
    K.tf(n, "La table d'une machine contient le chemin complet jusqu'à la destination.", False,
         "Elle donne seulement le prochain saut ; chaque routeur décide ensuite du sien.")
    K.mcq(n, "Dans une table de routage, la colonne interface contient…",
          ["l'IP de la machine d'arrivée", "l'IP locale par laquelle sortir",
           "l'IP du prochain routeur", "le nom du réseau visé"], 1,
          "Le prochain routeur, lui, est dans la colonne P.S.")
    K.produce(n, "Écris la table de PC1 (192.168.1.20), seul derrière sa passerelle 192.168.1.1. "
                 "Colonnes : destinataire, P.S., interface.",
              "Destinataire    P.S.           Interface\n"
              "192.168.1.0     *              192.168.1.20\n"
              "Défaut          192.168.1.1    192.168.1.20",
              ["Une ligne pour son propre réseau, avec `*`",
               "Une ligne Défaut vers 192.168.1.1",
               "L'interface est l'adresse de PC1 sur les deux lignes",
               "Aucune ligne en trop"],
              "Une machine ordinaire a deux lignes : son réseau et Défaut.")


def r310(K):
    n = _notion(K, "Clôture")
    K.mcq(n, "À quoi sert une base de métriques par type de projet ?",
          ["Noter les membres de l'équipe", "Mieux estimer les projets suivants",
           "Calculer le prix de vente", "Remplacer le bilan de clôture"], 1,
          "Les écarts constatés aujourd'hui affinent les estimations de demain.")
    K.tf(n, "Au bilan de clôture, on recueille aussi le point de vue du client.", True,
         "Un projet dans les délais peut quand même décevoir le client.")
    K.produce(n, "Une appli prévue en 40 j·h et 3 mois a pris 52 j·h et 4 mois ; le client est "
                 "content du résultat. Rédige un bilan de clôture en 4 lignes.",
              "Charge : 52 j·h pour 40 prévus, soit +12 j·h (+30 %).\n"
              "Délai : 4 mois pour 3 prévus, soit +1 mois.\n"
              "Client : satisfait du livrable.\n"
              "À retenir : noter ces écarts dans la base de métriques pour estimer le prochain "
              "projet du même type.",
              ["L'écart de charge est chiffré (+12 j·h ou +30 %)",
               "L'écart de délai est chiffré (+1 mois)",
               "L'avis du client est mentionné",
               "Une leçon est tirée pour les projets suivants"],
              "Clore un projet, c'est comparer le prévu au réel et garder la leçon.")
    n = _notion(K, "Concept de projet")
    K.match(n, "Projet ou opération ? Associe.",
            [("Développer une nouvelle appli", "Projet : unique, avec une fin"),
             ("Sauvegarder les serveurs chaque nuit", "Opération : répétitive"),
             ("Fin d'une étape importante", "Jalon"),
             ("Ce qui est remis au client", "Livrable")],
            "Un projet est temporaire et unique ; une opération est permanente.")


def r312(K):
    n = _notion(K, "CV in English")
    K.match(n, "Match the French word with its translation.",
            [("Stagiaire", "Intern, trainee"),
             ("Alternance", "Work/study programme"),
             ("Mention", "Passed with distinction"),
             ("Permis de conduire", "Driving licence"),
             ("Licence (diplôme)", "Bachelor's degree")],
            "Attention : driving licence, mais Bachelor's degree pour la licence.")
    K.order(n, "Put the sections of the English CV in order.",
            ["Header", "Experience", "Education & training", "Languages",
             "Further information", "References"],
            "Experience comes before education.")
    K.order(n, "Order these levels, from the lowest to the highest.",
            ["Basic", "Lower intermediate", "Intermediate", "Upper intermediate", "Fluent",
             "Native speaker"],
            "Ajoute aussi le niveau du CECRL : B1, B2, C1…")
    K.fill(n, "Complete these experience lines (past tense, no subject).",
           "___ a quiz application in Java\n___ in a team of five with Git\n___ the database",
           ["Developed", "Worked", "Designed"],
           "Des verbes d'action au prétérit, sans « I ».",
           distractors=["Developing", "I work", "Design"])
    K.mcq(n, "Your phone number in the header should be written…",
          ["06 12 34 56 78", "+33 6 12 34 56 78", "0033 (0)6 12 34", "33-06-12-34"], 1,
          "Le format international, sans le 0 du début.")
    K.short(n, "BUT2 commencé en septembre 2025 et toujours en cours : complète la date du CV. "
               "September 2025 – …", ["present", "Present"],
            "« Present » pour une formation ou un emploi en cours.")
    K.mcq(n, "BAFA se traduit par…",
          ["First Aid Certificate", "Summer camp supervisor certificate",
           "Bachelor of Fine Arts", "Teaching licence"], 1,
          "First Aid Certificate, c'est le brevet de secourisme.")
    K.produce(n, "Write three experience lines about your SAé project, in English.",
              "Developed a quiz application in Java and JavaFX\n"
              "Designed the network protocol between client and server\n"
              "Worked in a team of five using Git and Scrum",
              ["Each line starts with an action verb", "Verbs are in the past tense",
               "There is no subject (no « I »)", "At least one technology is named"],
              "Trois lignes concrètes valent mieux qu'un long paragraphe.")


def r313(K):
    n = _notion(K, "Compte rendu")
    K.match(n, "Où range-t-on chaque information dans le compte rendu ?",
            [("« Léa est excusée »", "Informations générales"),
             ("« On choisit MySQL, car l'équipe le connaît »", "Décisions"),
             ("« Tom livre la maquette vendredi »", "Plan d'action"),
             ("« Budget : on attend la réponse »", "Points en attente")],
            "Une décision se note avec sa raison ; une action, avec un responsable et une date.")
    K.mcq(n, "Laquelle est une bonne ligne de plan d'action ?",
          ["Améliorer la communication", "Inès : tests de connexion, pour le 12/11",
           "Tout le monde avance sur le code", "Il faudrait revoir la base"], 1,
          "Une action, un responsable, une échéance.")
    K.tf(n, "Un compte rendu reprend les propos de chacun, mot pour mot.", False,
         "C'est une synthèse par thème, pas une retranscription.")
    K.produce(n, "Réunion : « Bon, la page de connexion est finie. Pour les tests, Inès s'en "
                 "occupe d'ici le 12. Le logo, on verra quand le client aura répondu. » "
                 "Rédige-en le compte rendu.",
              "Synthèse : la page de connexion est terminée.\n"
              "Plan d'action : tests de la connexion, Inès, pour le 12.\n"
              "Points en attente : choix du logo, en attente du client.",
              ["L'avancement est résumé en une phrase",
               "L'action a un responsable et une échéance",
               "Le logo est dans les points en attente",
               "Aucune phrase orale n'est recopiée"],
              "On trie l'information par rubrique au lieu de suivre la conversation.")
    n = _notion(K, "Commission")
    K.match(n, "Associe chaque rôle de la commission à sa mission.",
            [("Coordinateur", "Anime le groupe et suit l'ensemble"),
             ("Responsable planning", "Suit les échéances"),
             ("Responsable qualité", "Vérifie ce qui est rendu"),
             ("Secrétaire-rapporteur", "Rédige les comptes rendus")],
            "Des rôles clairs évitent les responsabilités floues.")
    K.tf(n, "Une commission de travail peut être permanente.", True,
         "Oui, par exemple pour la sécurité ; d'autres ne durent que le temps d'un projet.")
    K.produce(n, "Quelles règles mettrais-tu en place dès demain dans une équipe d'étudiants en "
                 "informatique ? Donne-en trois, applicables tout de suite.",
              "1. Un tableau des tâches partagé, mis à jour à chaque avancée.\n"
              "2. Un rôle clair pour chacun, écrit dès le premier jour.\n"
              "3. Un point court à jour fixe, avec un compte rendu : qui fait quoi, pour quand.",
              ["Trois règles distinctes", "Chacune peut s'appliquer dès demain",
               "La répartition du travail est traitée", "Le suivi dans le temps est traité"],
              "C'est la question posée à la soutenance : des règles concrètes, pas des intentions.")


def r314(K):
    n = _notion(K, "CV par compétences")
    K.match(n, "Associe chaque compétence du BUT à une preuve.",
            [("C1 Réaliser", "Une application développée en Java"),
             ("C3 Administrer", "Un serveur installé et configuré"),
             ("C4 Gérer des données", "Une base conçue et interrogée en SQL"),
             ("C5 Conduire un projet", "Un planning suivi du début à la fin"),
             ("C6 Collaborer", "Un travail d'équipe avec Git")],
            "Une même SAE peut prouver plusieurs compétences.")
    K.produce(n, "Transforme « Je connais PHP » en une ligne de CV par compétences.",
              "Développement en PHP et MySQL d'un site de réservation, en équipe de 4 "
              "(Git, requêtes préparées), présenté au client.",
              ["Une réalisation précise est citée", "Le contexte est donné (projet, équipe)",
               "Au moins un outil ou une technique est nommé", "Il n'y a pas de « je maîtrise »"],
              "Une compétence se démontre par ce qu'on a réalisé.")
    K.bug(n, "Quelle phrase affaiblit cette lettre de motivation ?",
          ["En BUT Informatique, je cherche un stage de 10 semaines dès avril.",
           "Votre logiciel de gestion agricole m'intéresse pour ses cartes.",
           "Je maîtrise déjà tout ce qu'il faut pour ce poste.",
           "En SAE, j'ai conçu la base d'une appli de covoiturage.",
           "J'aimerais en parler avec vous lors d'un entretien."], 2,
          "Un stage sert à apprendre : dis ce que tu veux approfondir, sans prétendre tout savoir.")
    K.tf(n, "Un même paragraphe « pourquoi votre entreprise » peut servir pour toutes les lettres.",
         False, "Quelques lignes personnalisées (produits, projets, technologies) valent mieux.")
    n = _notion(K, "Pitch")
    K.order(n, "Remets le pitch dans l'ordre.",
            ["Qui je suis", "Ce que je fais actuellement", "Mes compétences",
             "Mon projet professionnel", "Ce que je recherche", "Ma valeur ajoutée"],
            "Du parcours vers ce que l'entreprise y gagne.")
    K.match(n, "Associe chaque phrase à une lettre de STAR.",
            [("« En SAE, à 5, sur un quiz en réseau »", "Situation"),
             ("« Je devais faire communiquer deux postes »", "Tâche"),
             ("« J'ai écrit le serveur et ses tests »", "Action"),
             ("« Deux joueurs s'affrontent sans coupure »", "Résultat")],
            "Le contexte, l'attendu, ce que tu as fait, ce que ça a donné.")
    K.mcq(n, "« Quel est votre axe d'amélioration ? » La meilleure réponse :",
          ["« Je n'en vois pas »", "Un vrai défaut, et ce que tu fais pour progresser",
           "« Je suis trop perfectionniste »", "Un défaut qui empêche de faire le stage"], 1,
          "Le recruteur juge ton recul, pas ta perfection.")
    K.produce(n, "« Racontez une difficulté technique et comment vous l'avez résolue. » Réponds "
                 "avec la méthode STAR.",
              "S : en SAE, notre quiz en réseau se figeait dès qu'on attendait l'adversaire.\n"
              "T : je devais rendre l'interface fluide avant la démonstration.\n"
              "A : j'ai déplacé l'échange réseau dans une tâche de fond et testé sur deux postes.\n"
              "R : plus aucun blocage pendant la démo, et je pense maintenant aux threads dès le "
              "départ.",
              ["Le contexte tient en une phrase", "Ce qu'on attendait de toi est clair",
               "L'action est dite avec « je »", "Le résultat est concret",
               "Tu dis ce que tu en retiens"],
              "Prépare deux ou trois histoires : elles répondent à la plupart des questions.")


def droit(K):
    n = _notion(K, "Repères")
    K.match(n, "Associe chaque date à son texte.",
            [("4 octobre 1958", "Constitution"),
             ("6 janvier 1978", "Informatique et Libertés"),
             ("21 juin 2004", "LCEN"),
             ("25 mai 2018", "RGPD applicable")],
            "Quatre dates à connaître par cœur.")
    K.order(n, "Range ces normes, de la plus forte à la plus faible.",
            ["Constitution", "Droit international", "Droit de l'Union européenne", "Loi",
             "Règlement (décret, arrêté)"],
            "C'est la pyramide de Kelsen : chaque norme respecte celles du dessus.")
    K.mcq(n, "Quel est le rôle de l'ANSSI ?",
          ["Protéger les données personnelles", "Piloter la cybersécurité",
           "Juger les litiges du numérique", "Rédiger les lois"], 1,
          "Les données personnelles, c'est la CNIL.")
    n = _notion(K, "Contrats")
    K.match(n, "Associe chaque clause à son utilité.",
            [("Réversibilité", "Récupérer ses données à la fin"),
             ("Résiliation", "Mettre fin au contrat"),
             ("Confidentialité", "Garder les informations secrètes"),
             ("Niveau de service", "Fixer la qualité attendue")],
            "Savoir citer au moins quatre clauses.")
    K.mcq(n, "Que faut-il, entre autres, pour qu'un contrat soit valide ?",
          ["Un notaire et deux témoins", "Un accord de volonté et la capacité à contracter",
           "Un écrit signé par les deux parties", "Un prix fixé à l'avance"], 1,
          "S'y ajoute un contenu licite et certain. L'écrit est conseillé, pas obligatoire.")
    K.order(n, "Le client demande une nouvelle fonctionnalité en cours de projet. Remets la "
               "procédure de changement dans l'ordre.",
            ["Rédiger la demande", "Évaluer les conséquences (coût, délai)",
             "Faire valider par les deux parties", "Réaliser la modification"],
            "Prévue au contrat, elle évite de discuter après coup.")
    n = _notion(K, "Inexécution")
    K.produce(n, "Un logiciel à livrer le 1er juin arrive le 1er juillet ; le prestataire évoque "
                 "des difficultés techniques. Le client peut-il être indemnisé ? Rédige ta réponse.",
              "En principe, oui : un mois de retard sur la date prévue peut être une inexécution "
              "du contrat.\n"
              "Il faut vérifier les circonstances : calendrier modifié, demandes ajoutées par le "
              "client, force majeure. De simples difficultés techniques ne suffisent pas à "
              "excuser le retard.\n"
              "Pour être indemnisé, le client doit prouver son préjudice et le lien avec le retard.",
              ["Le retard est qualifié d'inexécution possible",
               "Les circonstances à vérifier sont citées",
               "Les difficultés techniques n'excusent pas automatiquement",
               "Le préjudice et le lien de causalité sont à prouver"],
              "« En principe… cependant » : la réponse attendue est nuancée.")
    n = _notion(K, "RGPD et données")
    K.match(n, "Associe chaque terme à sa définition.",
            [("Anonymiser", "Plus personne n'est identifiable"),
             ("Pseudonymiser", "Identifiable avec une information gardée à part"),
             ("Traitement", "Toute opération sur des données personnelles"),
             ("Donnée sensible", "Traitement interdit, sauf exception")],
            "Pseudonymiser, ce n'est pas anonymiser : le RGPD s'applique encore.")
