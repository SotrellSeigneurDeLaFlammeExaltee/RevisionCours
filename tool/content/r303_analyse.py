"""R3.03 Analyse : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault, reformulées. Les 18 exercices écrits
avant ce script sont conservés (keep_legacy). Lancer depuis la racine :
    python3 tool/content/r303_analyse.py
"""

from kit import Kit, sec

K = Kit("R3.03", "Analyse", "#3B82F6")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────── Projet et acteurs
n = lesson("ana-acteurs", "Projet et acteurs", [
    sec("Projet",
        "Un **effort temporaire** pour créer un produit, un service ou un résultat **unique** "
        "(unique par son contexte, pas forcément sans équivalent). Il a un début et une fin ; "
        "son résultat, lui, dure. **Ouvrage** : le résultat visé. **Œuvre** : les activités pour le produire."),
    sec("Qui fait quoi",
        "**MOA** : le client, qui exprime le besoin, détient l'expertise métier et **valide**. "
        "**MOE** : le prestataire qui **réalise** (souvent une ESN). **AMOA** : un tiers qui "
        "**assiste la MOA**. **Utilisateur final** : celui qui utilisera le produit au quotidien, "
        "pas toujours présent aux décisions.\n\n"
        "**Parties prenantes** : toute personne ou organisation affectée par le projet ou qui peut "
        "l'influencer, membre de l'équipe ou non.\n\n"
        "Exemple ENT : MOA = le département, MOE = l'éditeur/ESN, AMOA = l'Éducation nationale, "
        "utilisateurs = élèves, profs, parents."),
    sec("Triangle d'or",
        "**Périmètre/qualité**, **coût**, **délais** : changer l'un touche les autres. « Bon, "
        "rapide, pas cher : choisissez-en deux. » Rapide + pas cher → qualité dégradée ; bon + "
        "pas cher → lent ; bon + rapide → cher.",
        diagram="qcd_triangle"),
])
mcq(n, "Une mairie commande une appli de réservation de salles. La mairie est…", ["la MOE", "la MOA", "l'AMOA", "l'utilisateur final seulement"], 1,
    "Elle exprime le besoin et validera.")
mcq(n, "L'ESN qui développe l'appli de la mairie est…", ["la MOA", "la MOE", "l'AMOA", "une partie prenante extérieure"], 1, "Elle réalise.")
mcq(n, "Un cabinet de conseil aide la mairie à rédiger son cahier des charges :", ["MOE", "AMOA", "Utilisateur final", "Sponsor"], 1,
    "Assistance à maîtrise d'ouvrage.")
mcq(n, "On veut livrer plus tôt sans budget en plus. Quel levier reste ?", ["Augmenter la qualité", "Réduire le périmètre", "Ajouter des développeurs gratuitement", "Aucun"], 1,
    "Triangle d'or : on joue sur le périmètre.", diagram="qcd_triangle")
mcq(n, "Le résultat d'un projet…", ["disparaît à la fin du projet", "dure au-delà du projet", "est toujours un logiciel", "est la méthode de travail"], 1,
    "C'est le projet qui est temporaire, pas l'ouvrage.")
tf(n, "Une partie prenante fait forcément partie de l'équipe projet.", False, "Elle peut être extérieure tout en étant affectée ou influente.")


# 2 ─────────────────────────────────────────── Exigences
n = lesson("ana-exigences", "Exigences et analyse métier", [
    sec("Exigence et élicitation",
        "**Exigence** : condition ou capacité que le système doit présenter. **Élicitation** : "
        "faire émerger les exigences avec les parties prenantes (entretiens, questionnaires, "
        "observation du poste, ateliers…). Elles se **construisent** au fil des échanges.\n\n"
        "**Une demande cache souvent une solution** : « un bouton pour exporter » → le vrai besoin "
        "est peut-être « transmettre une synthèse à un partenaire ». Creuser : quelles données, "
        "pour qui, quel format, quand ?"),
    sec("Le travail sur les exigences",
        "Élicitation → analyse → documentation (texte : US, règles ; matrices : traçabilité ; "
        "schémas : cas d'utilisation, classes) → gestion (priorités, changements) → "
        "communication → vérification et validation.\n\n"
        "Dans un texte de besoin : les **noms** donnent les concepts (classes), les **verbes** les actions."),
    sec("Vérifier ou valider",
        "**Vérification** : fait-on **correctement** le produit (conforme à la spécification) ? "
        "**Validation** : fait-on **le bon** produit (répond au besoin réel) ? Un produit peut "
        "être vérifié mais non validé."),
])
mcq(n, "Le client dit « il me faut un bouton Export Excel ». Première réaction d'analyste ?", ["Coder le bouton", "Chercher le besoin réel derrière (pour qui, quoi, pourquoi)",
    "Refuser", "Proposer un PDF"], 1, "Une demande cache souvent une solution.")
mcq(n, "Le calcul de TVA donne le résultat prévu par la spécification. C'est…", ["une validation", "une vérification", "une élicitation", "une recette client"], 1,
    "On contrôle la conformité à ce qui est spécifié.")
mcq(n, "Les utilisateurs trouvent l'outil inadapté à leur travail réel, bien qu'il respecte la spec. Il est…", ["vérifié mais non validé", "validé mais non vérifié",
    "ni l'un ni l'autre", "les deux"], 0, "Bonne réalisation, mauvais produit.")
mcq(n, "Dans « le client passe une commande de plusieurs articles », les futures classes sont…", ["passe, commande", "client, commande, article", "plusieurs", "de"], 1,
    "Les noms donnent les concepts métier.")
mcq(n, "Laquelle est une technique d'élicitation ?", ["Le refactoring", "L'observation du poste de travail", "Le déploiement", "La compilation"], 1,
    "Voir comment l'utilisateur travaille vraiment.")
order(n, "Remets dans l'ordre le travail sur les exigences.",
      ["Élicitation", "Analyse", "Documentation", "Gestion (priorités, changements)", "Communication", "Vérification et validation"],
      "Du recueil au contrôle.")


# 3 ─────────────────────────────────────────── Scrum et US
n = lesson("ana-us", "User stories, backlog et tests d'acceptation", [
    sec("User story",
        "*En tant que <rôle>, je veux <action> afin de <bénéfice>.* Les **3C** : Card (courte, "
        "volontairement incomplète), Conversation (préciser avec le PO), Confirmation (tests "
        "d'acceptation).\n\n"
        "**INVEST** : Indépendante, Négociable, Valeur, Estimable, Small (tient dans un sprint), Testable."),
    sec("Backlog et PO",
        "Le **Product Owner** est seul responsable du **Backlog produit** : la liste ordonnée de "
        "tout ce qui pourrait être fait. Il contient des US, des **Enablers** (infrastructure), des "
        "**Spikes** (études exploratoires limitées dans le temps). Un item est une **exigence "
        "métier**, pas une tâche : on découpe en tâches au Sprint Planning."),
    sec("Tests d'acceptation (Gherkin)",
        "**Given** le contexte, **When** l'action, **Then** le résultat observable, **And** pour "
        "enchaîner. Plusieurs scénarios par US : nominal, cas limites, cas d'erreur. Les règles "
        "métier détaillées sont isolées à part.",
        code="Given un membre connecté « Jean »\nAnd une formation avec des places disponibles\n"
             "When Jean valide son inscription\nThen il reçoit une confirmation\nAnd le nombre de places diminue de 1"),
    sec("Définition de Fini",
        "Conditions pour qu'un travail soit **terminé**, communes à **toutes** les US (≠ tests "
        "d'acceptation, propres à une US). Deux portées : **item** (pendant le sprint : revue de "
        "code, tests GWT passés) et **incrément** (fin de sprint : pas de régression, build OK)."),
])
mcq(n, "Laquelle est une user story bien formée ?", ["Créer la table users", "En tant qu'enseignant, je veux dupliquer un devoir afin de le donner à un autre groupe",
    "Faire le CSS", "Le site doit être rapide"], 1, "Rôle, action, bénéfice.")
mcq(n, "« Initialiser le dépôt et la CI » dans le backlog, c'est…", ["une user story", "un Enabler", "un Spike", "un test d'acceptation"], 1, "Exigence technique d'infrastructure.")
mcq(n, "Étudier pendant 2 jours si une librairie de cartes convient :", ["un Enabler", "un Spike", "une US", "la DoD"], 1, "Étude exploratoire timeboxée.")
mcq(n, "Le S de INVEST signifie que l'US…", ["est simple à coder", "tient dans un seul sprint", "est sécurisée", "est signée"], 1, "Small.")
mcq(n, "Dans Gherkin, l'action de l'utilisateur se met après…", ["Given", "When", "Then", "And"], 1, "Given : contexte ; Then : résultat.")
mcq(n, "« Le code a été relu par un autre membre » est plutôt…", ["un test d'acceptation de l'US", "un critère de la Définition de Fini", "une user story", "un Spike"], 1,
    "Il s'applique à toutes les US.")
mcq(n, "Quand découpe-t-on une US en tâches techniques ?", ["À l'écriture de l'US", "Au Sprint Planning", "À la rétrospective", "Jamais"], 1,
    "Le backlog garde des exigences métier.")
order(n, "Remets le scénario Gherkin dans l'ordre.",
      ["Given un membre connecté « Jean »", "And une formation avec des places disponibles", "When Jean valide son inscription",
       "Then il reçoit une confirmation", "And le nombre de places diminue de 1"],
      "Contexte, action, résultats.")
tf(n, "Il faut écrire au moins un scénario de cas d'erreur, pas seulement le cas nominal.", True, "Nominal, limites, erreurs.")


import production  # noqa: E402

production.r303(K)
import cas  # noqa: E402

cas.r303(K)
K.write(keep_legacy=True)
