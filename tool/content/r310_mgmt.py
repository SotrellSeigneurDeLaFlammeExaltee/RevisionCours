"""R3.10 Management des SI : fiches de cours pour Revizz.

Les 54 exercices (écrits avant les scripts) sont conservés ; chaque fiche reprend
leur notion exacte pour que « M'entraîner sur cette fiche » les retrouve.
Écrit à partir des notes du vault, reformulées. Lancer depuis la racine :
    python3 tool/content/r310_mgmt.py
"""

from kit import Kit, sec

K = Kit("R3.10", "Management des SI", "#F59E0B")
GP, AG = "(Gestion de projets)", "(Agilité / SCRUM)"

K.lesson("mgmt-projet", "Concept de projet", [
    sec("Projet ou opération ?",
        "Un projet est **temporaire et unique** ; une opération est **permanente et répétitive**. "
        "Il avance par étapes (jalons) et son succès se mesure aux **livrables**."),
    sec("Trois orientations",
        "**Délais**, **coûts**, **qualité/périmètre** : on ne peut pas tout maximiser à la fois.",
        diagram="qcd_triangle"),
], notion=f"Concept de projet {GP}")

K.lesson("mgmt-processus", "Processus de management de projet", [
    sec("Les 5 processus",
        "**Démarrage** (QUOI ?), **planification** (QUAND ? QUI ? COMMENT ?), **exécution**, "
        "**surveillance et maîtrise** (sur toute la durée), **clôture**.",
        diagram="five_processes"),
    sec("L'énoncé du contenu",
        "Au démarrage : objectifs, **exclusions**, critères d'acceptation, livrables, contraintes. "
        "Il engage sur le résultat et se vérifie au début et à la fin."),
    sec("Fin d'un projet informatique",
        "Recette fonctionnelle → recette provisoire → **bascule** → période de **garantie** → recette définitive."),
], notion=f"Processus de management de projet {GP}")

K.lesson("mgmt-decomp", "Décomposition PBS, WBS, RBS, CBS", [
    sec("De la commande au planning",
        "**PBS** (arbre des livrables) → **WBS** (toutes les tâches) → durées → **RBS** "
        "(ressources) et **CBS** (coûts) → **PERT/MPM** (ordonnancement en réseau) → **GANTT** "
        "(diagramme à barres).",
        diagram="planning_chain"),
    sec("Points d'attention",
        "Le PBS contient les livrables demandés par la MOA, exigés par nos méthodes et "
        "nécessaires à la production, avec un responsable par élément. Le WBS se construit "
        "depuis le PBS et sert de base au Gantt. **Budget = CBS + marges et provisions.**"),
], notion=f"Décomposition PBS WBS RBS CBS {GP}")

K.lesson("mgmt-jh", "Jour·homme et durée des tâches", [
    sec("Définition",
        "1 **jour·homme** = le travail d'une personne pendant une journée. "
        "**Durée = charge ÷ (personnes × disponibilité).**"),
    sec("Trois cas types",
        "Durée imposée : réunion de 0,5 j à 3 personnes = **1,5 j·h**.\n\n"
        "Délai imposé : 3 j·h à faire en 2 jours → **1,5 personne**.\n\n"
        "Moyens contraints : 3 j·h avec une personne disponible à 20 % → **15 jours**."),
], notion=f"Jour·homme et durée des tâches {GP}")

K.lesson("mgmt-pilotage", "Pilotage de projet", [
    sec("Le COPIL",
        "Instance de **décision** présidée par le commanditaire (MOA, MOE, parties prenantes), à "
        "périodicité fixe, avec **compte rendu obligatoire**."),
    sec("Le paradoxe du projet",
        "Plus on connaît le projet, moins on peut agir dessus : il faut un **tableau de bord dès le début**.",
        diagram="project_paradox"),
    sec("Suivre l'avancement",
        "Gantt d'avancement, **courbe en S** (valeur planifiée et coût réel cumulés), Kanban.",
        diagram="s_curve"),
], notion=f"Pilotage de projet {GP}")

K.lesson("mgmt-cloture", "Clôture de projet", [
    sec("Tirer le bilan",
        "Mesurer les **écarts** (délais, coûts, qualité), recueillir la vue du client, et "
        "alimenter une **base de métriques** par type de projet pour mieux estimer les suivants."),
], notion=f"Clôture de projet {GP}")

K.lesson("mgmt-manifeste", "Manifeste agile", [
    sec("Origine",
        "2001, 17 experts du logiciel, en rupture avec les approches prédictives : on avance de "
        "façon **itérative et incrémentale**."),
    sec("Les 4 valeurs",
        "Les **individus et interactions** plutôt que les processus et outils. Un **logiciel "
        "opérationnel** plutôt qu'une documentation exhaustive. La **collaboration avec le client** "
        "plutôt que la négociation de contrat. **Réagir au changement** plutôt que suivre un plan."),
    sec("Les 12 principes, en 4 familles",
        "Priorité au client et livraisons fréquentes ; humain et rythme durable (face à face, "
        "confiance) ; excellence et simplicité (équipes auto-organisées, minimiser le travail "
        "inutile) ; qualité (le logiciel opérationnel mesure l'avancement)."),
], notion=f"Manifeste agile {AG}")

K.lesson("mgmt-roles", "Scrum : rôles", [
    sec("Product Owner",
        "Représentant **unique** du client, garant de la valeur ; il gère et ordonne le Product Backlog."),
    sec("Scrum Master",
        "Leader **au service** de l'équipe : autorité sur le **processus** seulement, aucune sur "
        "les personnes. Ni chef de projet, ni intermédiaire avec le client."),
    sec("Équipe de développement",
        "3 à 9 personnes, **auto-organisée**, sans hiérarchie ni rôles imposés, pluridisciplinaire ; "
        "elle livre un incrément utilisable à chaque sprint.",
        diagram="scrum_cycle"),
], notion=f"Scrum – rôles {AG}")

K.lesson("mgmt-events", "Scrum : événements", [
    sec("Le sprint",
        "**1 mois maximum** ; objectif, durée, qualité et équipe figés pendant le sprint.",
        diagram="scrum_cycle"),
    sec("Planifier",
        "**Affinage** : estimer les US (suite de Fibonacci, planning poker). **Sprint planning** : "
        "partie 1 le **quoi** (backlog priorisé, incrément précédent, vélocité → but du sprint), "
        "partie 2 le **comment** (tâches d'un jour au plus)."),
    sec("Pendant et après",
        "**Mêlée quotidienne** : 15 min debout ; fait hier, prévu aujourd'hui, obstacles ; les "
        "problèmes se règlent à part ; mise à jour du board et du burndown.\n\n"
        "**Revue** : équipe et parties prenantes, 4 h max, seulement ce qui est fini (DoD) → "
        "améliorer le **produit**. **Rétrospective** : entre membres de l'équipe → améliorer le **processus**."),
], notion=f"Scrum – événements {AG}")

import cas  # noqa: E402

cas.r310(K)
import production  # noqa: E402

production.r310(K)
K.legacy()
import complements  # noqa: E402

complements.r310(K)
K.write()
