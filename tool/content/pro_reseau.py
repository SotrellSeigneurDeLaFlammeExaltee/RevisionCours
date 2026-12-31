"""Petites matières : R3.06 Réseaux, R3.12 Anglais, R3.13 Communication, R3.14 PPP.

Écrit à partir des notes du vault, reformulées. Lancer depuis la racine :
    python3 tool/content/pro_reseau.py
"""

import complements
from kit import Kit, sec

# ─────────────────────────────────────────────── R3.06 Réseaux
K = Kit("R3.06", "Architecture des réseaux", "#06B6D4")
n = K.lesson("reseau-routage", "Table de routage IP", [
    sec("Les colonnes",
        "Pour chaque **réseau destinataire** : le **prochain saut** (P.S., IP du routeur suivant, "
        "ou `*` si le réseau est directement joignable) et l'**interface** (IP locale par "
        "laquelle sortir)."),
    sec("Trois sortes de lignes",
        "**Défaut** : toute destination inconnue ; P.S. = la **passerelle**, avec une IP "
        "accessible depuis la machine.\n\n"
        "**Réseaux directement reliés** : P.S. = `*` ; un routeur a une ligne par branche connectée.\n\n"
        "**Réseaux du LAN non directement reliés** : P.S. = le routeur qui y mène.\n\n"
        "Une machine ordinaire a souvent 2 lignes : Défaut et son propre réseau. On supprime une "
        "ligne dont le chemin est identique à celui de la ligne Défaut."),
    sec("Suivre un chemin",
        "Dans chaque table, chercher le réseau destinataire ; s'il est absent, prendre Défaut. "
        "Suivre le P.S. de routeur en routeur jusqu'à une ligne `*` : accès direct."),
])
K.mcq(n, "Que signifie `*` dans la colonne prochain saut ?", ["Toutes les destinations", "Réseau directement joignable, pas de routeur intermédiaire",
      "Ligne par défaut", "Erreur"], 1, "On livre directement sur ce réseau.")
K.mcq(n, "La ligne Défaut d'une machine pointe vers…", ["elle-même", "sa passerelle (premier routeur vers l'extérieur)", "le serveur DNS", "*"], 1,
      "Pour toute destination inconnue.")
K.mcq(n, "Combien de lignes a généralement une machine standard ?", ["1", "2 (Défaut et son réseau)", "Une par réseau d'Internet", "0"], 1,
      "Tout le reste passe par la passerelle.")
K.mcq(n, "Un routeur relié à 3 réseaux a combien de lignes « directement relié » ?", ["1", "3", "0", "Une par machine"], 1, "Une par branche connectée.")
K.mcq(n, "Le réseau destinataire n'est pas dans la table. Que fait la machine ?", ["Elle jette le paquet", "Elle utilise la ligne Défaut", "Elle demande au DNS", "Elle diffuse à tous"], 1,
      "C'est le rôle de la route par défaut.")
K.mcq(n, "Quand peut-on supprimer une ligne vers un réseau du LAN ?", ["Jamais", "Quand son chemin est le même que celui de la ligne Défaut", "Quand le réseau est petit", "Toujours"], 1,
      "Simplification vue en TD.")
K.tf(n, "Le prochain saut doit être une adresse IP accessible directement depuis la machine.", True,
     "On ne peut envoyer qu'à un voisin sur un réseau relié.")
import cas  # noqa: E402

cas.r306(K)
complements.r306(K)
K.write()


# ─────────────────────────────────────────────── R3.12 Anglais
K = Kit("R3.12", "Anglais", "#EF4444")
n = K.lesson("anglais-cv", "CV in English", [
    sec("Order of sections",
        "1. **Header** : name, address **with « France »**, e-mail, phone in `+33`.\n\n"
        "2. **EXPERIENCE** (the most important) : SAé projects, internships, jobs. Action verbs "
        "**in the past tense, without subject** : *developed a quiz application in Java*.\n\n"
        "3. **EDUCATION & TRAINING**. 4. **LANGUAGES** with the CEFR level (B1, B2…). "
        "5. **FURTHER INFORMATION** (clubs, sport, *driving licence*). 6. **REFERENCES** : never "
        "empty, or *References available upon request*."),
    sec("Translations",
        "Baccalauréat → *Secondary School leaving diploma* (never « Baccalaureate »). Mention → "
        "*passed with distinction*. BUT Informatique → *University Technological Bachelor in "
        "Computer Science*. Stage → *internship, work placement*. Stagiaire → *intern, trainee*. "
        "Alternance → *work/study programme*. Licence → *Bachelor's degree*.\n\n"
        "Levels : *basic → lower intermediate → intermediate → upper intermediate → fluent → native speaker*."),
])
K.mcq(n, "Most important section of an English CV for a student :", ["Hobbies", "Experience", "References", "Header"], 1, "Projects, internships and jobs.")
K.mcq(n, "How do you write an experience line ?", ["I have developed an app", "Developed a quiz application in Java", "Develop app", "Developing"], 1,
      "Past tense, no subject.")
K.mcq(n, "Le Bac se traduit par…", ["Baccalaureate", "Secondary School leaving diploma", "High degree", "Bachelor"], 1, "Jamais « Baccalaureate ».")
K.mcq(n, "Un stage se traduit par…", ["stage", "internship / work placement", "training course", "apprenticeship"], 1, "Le stagiaire : intern, trainee.")
K.mcq(n, "Alternance :", ["alternation", "work/study programme, sandwich course", "part-time job", "internship"], 1, "Expression à connaître.")
K.mcq(n, "BUT Informatique :", ["Computer Science BUT", "University Technological Bachelor in Computer Science", "Master of IT", "Bachelor of Arts"], 1,
      "Avec la date September 2025 – present.")
K.mcq(n, "What if you have no references to give ?", ["Leave the section empty", "References available upon request", "Remove the header", "Write « none »"], 1,
      "The section is never empty.")
K.tf(n, "In the header, the postal address must end with « France ».", True, "The CV may be read abroad.")
complements.r312(K)
K.write()


# ─────────────────────────────────────────────── R3.13 Communication
K = Kit("R3.13", "Communication professionnelle", "#F97316")
n = K.lesson("com-cr", "Compte rendu de réunion", [
    sec("Le principe",
        "Une **synthèse structurée**, pas une retranscription : aller à l'essentiel et dire "
        "**qui fait quoi, pour quand**, pour vérifier l'avancement à la réunion suivante."),
    sec("Plan type",
        "1. Informations générales (objet, date, lieu, animateur, rédacteur, participants, excusés). "
        "2. Objectifs. 3. Synthèse des points abordés (tableau horaire / thème / synthèse). "
        "4. **Décisions** (décision, raison, personnes concernées). 5. **Plan d'action** (action, "
        "responsable, échéance, priorité). 6. Points en attente. 7. Prochaine réunion. 8. Conclusion."),
])
K.mcq(n, "Un compte rendu doit…", ["retranscrire tout ce qui a été dit", "synthétiser et dire qui fait quoi pour quand", "donner l'avis du rédacteur", "être oral"], 1,
      "C'est un outil de suivi.")
K.mcq(n, "Que contient le plan d'action ?", ["La liste des participants", "Action, responsable, échéance, priorité", "L'ordre du jour", "Les excusés"], 1,
      "Il permet de vérifier l'avancement.")
K.mcq(n, "Où noter une question restée sans réponse ?", ["Nulle part", "Dans les points en attente", "Dans les décisions", "Dans l'en-tête"], 1,
      "Elle sera reprise plus tard.")
K.order(n, "Remets dans l'ordre le plan du compte rendu.",
        ["Informations générales", "Objectifs de la réunion", "Synthèse des points abordés", "Décisions prises",
         "Plan d'action", "Points en attente", "Prochaine réunion", "Conclusion"],
        "Du contexte vers la suite à donner.")
n = K.lesson("com-commission", "Commission de travail", [
    sec("Définition",
        "Un petit groupe désigné pour **étudier une question** et faire des **propositions** à ceux "
        "qui décident : elle prépare et conseille, **elle ne tranche pas**. Permanente (sécurité, "
        "RH) ou temporaire (un projet)."),
    sec("Le devoir du S3",
        "Rôles : coordinateur, responsable planning, communication, qualité, secrétaire-rapporteur. "
        "Identifier les difficultés (répartition, communication, retards, suivi, responsabilités "
        "floues), puis un **plan d'action concret**.\n\n"
        "Les 3 règles proposées dès le premier jour : un **tableau des tâches** à jour, des **rôles "
        "clairs**, des **points courts et réguliers**."),
])
K.mcq(n, "Une commission de travail…", ["prend les décisions", "étudie une question et fait des propositions", "remplace la direction", "rédige le contrat"], 1,
      "Elle conseille, elle ne tranche pas.")
K.mcq(n, "Qui rédige les comptes rendus de la commission ?", ["Le coordinateur", "Le secrétaire-rapporteur", "Le responsable qualité", "Personne"], 1,
      "Rôle dédié.")
K.mcq(n, "Laquelle n'est pas une des 3 règles proposées pour une équipe info ?", ["Un tableau des tâches à jour", "Des rôles clairs",
      "Des points courts et réguliers", "Un seul développeur qui commite"], 3, "Au contraire : contribution équilibrée.")
complements.r313(K)
K.write()


# ─────────────────────────────────────────────── R3.14 PPP
K = Kit("R3.14", "Projet professionnel", "#84CC16")
n = K.lesson("ppp-cv", "CV par compétences et lettre", [
    sec("CV par compétences",
        "Montrer ce que tu **sais faire**, avec des **preuves** (GitHub, portfolio, SAE), pas une "
        "simple liste chronologique. « Je maîtrise Java » ne prouve rien ; « conception de la base "
        "et développement PHP de l'appli Festiplan, en équipe avec Git » si.\n\n"
        "Les 6 compétences du BUT : C1 réaliser, C2 optimiser, C3 administrer, C4 gérer des "
        "données, C5 conduire un projet, C6 collaborer.\n\n"
        "Pour chacune : ce que je sais, ce que je sais faire, l'expérience, la **preuve**, le "
        "niveau (initié, autonome, maîtrise)."),
    sec("Lettre de motivation (stage)",
        "1. **Accroche** précise (formation, période et durée du stage, missions recherchées). "
        "2. **Pourquoi cette entreprise** (personnalisé). 3. **Ce que j'apporte** : 2 ou 3 "
        "compétences, chacune avec une preuve. 4. **Ce que je veux apprendre**. 5. **Conclusion** : "
        "proposer un entretien, remercier."),
])
K.mcq(n, "Quelle formulation convient à un CV par compétences ?", ["Je maîtrise Java", "Développé en équipe une appli de quiz en Java (Git, tests JUnit)",
      "Bon en informatique", "Stage"], 1, "Une compétence se démontre par une réalisation.")
K.mcq(n, "Que vaut-il mieux éviter en accroche de lettre ?", ["La période du stage", "« Je suis actuellement étudiant… »", "Le type de missions", "La formation"], 1,
      "Être précis tout de suite.")
K.mcq(n, "Que mettre dans « ce que j'apporte » ?", ["Toutes ses qualités", "2 ou 3 compétences utiles, chacune avec une preuve", "Le salaire souhaité", "Son CV recopié"], 1,
      "Compétence → situation → réalisation → apprentissage.")
K.mcq(n, "C4 dans le BUT Informatique :", ["Conduire un projet", "Gérer des données", "Collaborer", "Optimiser"], 1, "C5 : conduire un projet ; C6 : collaborer.")
K.order(n, "Remets dans l'ordre le plan de la lettre de motivation.",
        ["Accroche : formation, période, missions", "Pourquoi cette entreprise", "Ce que j'apporte (avec preuves)",
         "Ce que je veux apprendre", "Conclusion : proposer un entretien"],
        "Plan en 5 parties du cours.")
n = K.lesson("ppp-entretien", "Pitch et entretien (STAR)", [
    sec("Le pitch",
        "Se présenter en 1 à 2 minutes : qui je suis, ce que je fais, mes compétences (une qualité "
        "**illustrée par un exemple**), mon projet, ce que je recherche, ma valeur ajoutée. "
        "Cohérent avec le CV et la lettre."),
    sec("Les questions à préparer",
        "**Parcours** : pourquoi le BUT, un projet marquant.\n\n"
        "**Compétences** : une difficulté technique et comment tu l'as résolue.\n\n"
        "**Personnalité** : qualités, axe d'amélioration, travail en équipe.\n\n"
        "**Motivation** : pourquoi cette entreprise, ce que tu sais d'elle, où tu te vois dans "
        "3 à 5 ans."),
    sec("Méthode STAR",
        "**S**ituation (contexte), **T**âche (ce qu'on attendait de toi), **A**ction (ce que **tu** "
        "as fait : dire « je »), **R**ésultat (chiffré si possible, et ce que tu en retiens)."),
])
K.mcq(n, "Dans STAR, que signifie le A ?", ["Ambition", "Action : ce que j'ai fait", "Analyse", "Accroche"], 1, "Dire « je », pas « on ».")
K.mcq(n, "Pourquoi dire « je » plutôt que « on » dans l'Action ?", ["Par politesse", "Le recruteur veut savoir ce que toi tu as fait", "C'est plus court", "Ce n'est pas important"], 1,
      "Il évalue ta contribution.")
K.mcq(n, "Un bon Résultat dans STAR est…", ["vague", "concret, idéalement chiffré, avec ce que tu en retiens", "une excuse", "une question"], 1, "Ex. : temps de chargement divisé par 2.")
K.order(n, "Remets la méthode STAR dans l'ordre.", ["Situation", "Tâche", "Action", "Résultat"], "S, T, A, R.")
K.tf(n, "Le pitch doit rester cohérent avec le CV et la lettre de motivation.", True, "Le recruteur compare les trois.")
complements.r314(K)
K.write()
