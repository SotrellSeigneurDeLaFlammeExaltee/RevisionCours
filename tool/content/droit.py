"""Droit du numérique : fiches et exercices pour Revizz.

Écrit à partir des notes de cours du vault (questions de révision du partiel
comprises), reformulées. Lancer depuis la racine :
    python3 tool/content/droit.py
"""

from kit import Kit, sec

K = Kit("Droit", "Droit du numérique", "#64748B")
lesson, mcq, tf, order = K.lesson, K.mcq, K.tf, K.order


# 1 ─────────────────────────────────────────── Repères
n = lesson("droit-reperes", "Repères et méthode", [
    sec("L'idée centrale",
        "Ce qui est **techniquement possible** n'est pas forcément **autorisé**. Le droit se "
        "prend en compte **dès la conception** : la conformité fait partie de la qualité."),
    sec("Les bases",
        "**Droit objectif** : l'ensemble des règles applicables dans une société. **Droits "
        "subjectifs** : les prérogatives d'une personne (droit d'accès à ses données).\n\n"
        "Deux branches : **droit public** (administration) et **droit privé** (contrats entre "
        "personnes ou entreprises).\n\n"
        "**Jurisprudence** : l'ensemble des décisions de justice ; elle interprète et précise "
        "les règles et sert de référence aux jugements suivants."),
    sec("Hiérarchie des normes (Kelsen)",
        "Du plus fort au plus faible : **Constitution** (4 octobre 1958) > droit international > "
        "droit de l'UE (RGPD, DSA) > **lois** (Informatique et Libertés du 6 janvier 1978, LCEN "
        "du 21 juin 2004) > règlements (décrets, arrêtés). Une norme inférieure respecte les "
        "normes supérieures.\n\n"
        "**CNIL** : protection des données personnelles. **ANSSI** : cybersécurité."),
    sec("Méthode d'analyse",
        "1. Identifier les faits. 2. Les qualifier juridiquement. 3. Poser le problème "
        "juridique. 4. Chercher les règles (Légifrance, EUR-Lex). 5. Appliquer et conclure.\n\n"
        "**Syllogisme** : majeure (la règle), mineure (les faits), conclusion.\n\n"
        "Exemple : un alternant exploite une faille sans mission de test → **accès frauduleux** "
        "à un système, même pour « juste vérifier ». Il fallait signaler la faille."),
])
mcq(n, "Qu'est-ce que la jurisprudence ?", ["L'ensemble des lois", "L'ensemble des décisions de justice, qui interprètent et précisent les règles",
    "La Constitution", "Les contrats"], 1, "Question signalée : une réponse partielle vaut zéro.")
mcq(n, "Que désigne le droit objectif ?", ["Les droits d'une personne", "L'ensemble des règles juridiques applicables dans une société",
    "Le droit pénal", "La jurisprudence"], 1, "Les droits d'une personne sont les droits subjectifs.")
mcq(n, "Les deux grandes branches du droit :", ["Civil et pénal", "Public et privé", "National et européen", "Écrit et oral"], 1,
    "Public : l'administration ; privé : les relations entre personnes.")
mcq(n, "Au sommet de la pyramide des normes en France :", ["Le RGPD", "La Constitution", "La loi", "Les décrets"], 1, "Constitution du 4 octobre 1958.")
mcq(n, "Date de la loi Informatique et Libertés ?", ["6 janvier 1978", "4 octobre 1958", "21 juin 2004", "25 mai 2018"], 0,
    "La prof demande de réviser les dates.")
mcq(n, "Le RGPD est applicable depuis le…", ["6 janvier 1978", "21 juin 2004", "25 mai 2018", "1er janvier 2020"], 2, "Règlement européen.")
mcq(n, "La LCEN date du…", ["21 juin 2004", "25 mai 2018", "4 octobre 1958", "6 janvier 1978"], 0, "Loi pour la confiance dans l'économie numérique.")
mcq(n, "Quel organisme veille à la protection des données personnelles ?", ["L'ANSSI", "La CNIL", "L'Arcep", "Le Conseil d'État"], 1,
    "L'ANSSI s'occupe de la cybersécurité.")
mcq(n, "Un alternant teste une faille trouvée par hasard, sans mission, « juste pour vérifier ». Juridiquement :",
    ["C'est légal car l'intention est bonne", "C'est un accès frauduleux à un système", "C'est autorisé s'il est salarié", "C'est du droit civil seulement"], 1,
    "L'intention ne rend pas l'accès légal.")
order(n, "Remets dans l'ordre la méthode d'analyse juridique.",
      ["Identifier les faits", "Qualifier juridiquement les faits", "Formuler le problème juridique",
       "Rechercher les règles applicables", "Appliquer la règle et conclure"],
      "Faits, qualification, problème, règles, solution.")
tf(n, "La Constitution est la règle suprême en droit français.", True, "Elle est au sommet de la pyramide de Kelsen.")


# 2 ─────────────────────────────────────────── Contrats
n = lesson("droit-contrats", "Contrats informatiques", [
    sec("Ce qu'est un contrat informatique",
        "Un **outil juridique** et un **outil de gestion de projet**. Pas de modèle unique ; "
        "l'écrit n'est **pas obligatoire**, mais fortement recommandé. Exemples : développement "
        "de logiciel, licence, maintenance, hébergement, **SaaS**, intégration, **infogérance**.\n\n"
        "Validité : des parties **capables** (pas une personne sous tutelle ; un mineur seulement "
        "s'il est émancipé, sauf actes courants), un **accord de volontés**, un contenu **licite et certain**.\n\n"
        "Code civil : liberté contractuelle, **force obligatoire**, **bonne foi**."),
    sec("Obligations",
        "**De moyens** : tout mettre en œuvre pour réaliser ce qui est convenu. **De résultat** : "
        "livrer le résultat convenu.\n\n"
        "Le **cahier des charges** définit besoins et exigences ; en cas de litige, il **prouve** "
        "ce qui était attendu. C'est un outil de prévention des litiges."),
    sec("Les clauses clés",
        "**Objet** (la plus importante), **durée**, **prix** (au **forfait** ou **en régie**), "
        "**confidentialité**, **propriété intellectuelle** (licence ou cession : payer ne transfère "
        "pas automatiquement les droits), **maintenance** et **SLA**, **responsabilité**, "
        "**réversibilité** (récupérer ses données en fin de contrat), **résiliation** (mettre fin "
        "au contrat pour l'avenir), **protection des données**.\n\n"
        "**Licence** : utiliser un logiciel sans en être propriétaire."),
    sec("Les risques d'un projet",
        "Besoin mal défini, modifications en cours de route (prévoir une **procédure de gestion "
        "des changements**), dépendance au fournisseur, sécurité, fin du contrat (prévoir la "
        "sortie dès la négociation)."),
])
mcq(n, "Un contrat informatique doit-il être signé sur papier ?", ["Oui, toujours", "Non, mais l'écrit est recommandé", "Seulement au-delà de 1 500 €", "Seulement en SaaS"], 1,
    "Question de récap du chapitre 2.")
mcq(n, "Quelle clause permet de récupérer ses données à la fin d'un contrat SaaS ?", ["Résiliation", "Réversibilité", "Confidentialité", "Prix"], 1,
    "Question annoncée pour le partiel.")
mcq(n, "Quelle clause permet de mettre fin au contrat selon les conditions prévues ?", ["Réversibilité", "Résiliation", "Objet", "SLA"], 1,
    "Question signalée importante.")
mcq(n, "Obligation de résultat :", ["Tout mettre en œuvre pour y arriver", "Livrer le résultat convenu", "Payer à l'avance", "Garder le secret"], 1,
    "Pour l'obligation de moyens, on s'engage sur les efforts.")
mcq(n, "Une licence logicielle transfère-t-elle tous les droits d'auteur ?", ["Oui, toujours", "Non, cela dépend du contrat et de la clause de cession",
    "Oui si on a payé", "Non, jamais aucun droit"], 1, "Elle donne un droit d'utilisation.")
mcq(n, "Prix calculé selon le temps passé :", ["Au forfait", "En régie", "En SLA", "En licence"], 1, "Le forfait est un prix global.")
mcq(n, "À quoi sert principalement le cahier des charges ?", ["Fixer le prix seul", "Définir précisément besoins et exigences (et servir de preuve)",
    "Remplacer le contrat", "Choisir le langage"], 1, "Outil de prévention des litiges.")
mcq(n, "Un mineur non émancipé peut-il signer un contrat de développement ?", ["Oui", "Non (sauf actes courants de la vie)", "Oui avec un témoin", "Seulement en ligne"], 1,
    "Il n'a pas la capacité de contracter.")
mcq(n, "Lequel **n'est pas** un risque contractuel cité en cours ?", ["Besoin mal défini", "Dépendance au fournisseur", "Modifications du projet", "Choix de la couleur du logo"], 3,
    "Les quatre autres : besoin, changements, dépendance, sécurité (et fin du contrat).")
tf(n, "Il existe un modèle unique de contrat informatique imposé par la loi.", False, "La rédaction s'adapte à chaque projet.")


# 3 ─────────────────────────────────────────── Inexécution
n = lesson("droit-inexec", "Inexécution du contrat", [
    sec("Définition",
        "Une partie ne respecte pas, **totalement ou partiellement**, une obligation : retard, "
        "prestation non conforme, client qui ne paie pas. La **recette** vérifie la conformité."),
    sec("Ce que peut faire la victime",
        "Suspendre sa propre obligation, **exiger l'exécution** (la correction du logiciel), "
        "obtenir une **réduction du prix**, la **résolution** du contrat, ou des **dommages et "
        "intérêts** si elle prouve le **manquement, le préjudice et le lien de causalité**."),
    sec("Limites",
        "**Force majeure** : événement hors de contrôle, imprévisible et irrésistible. Une panne, "
        "une cyberattaque ou de simples difficultés techniques **n'en sont pas automatiquement**.\n\n"
        "Une **clause limitative de responsabilité** n'est pas toujours valable : elle est écartée "
        "si elle **vide de sa substance l'obligation essentielle**."),
    sec("Cas pratique type",
        "Logiciel à 18 000 € au forfait, livré un mois en retard, export CSV prévu au cahier des "
        "charges mais non fonctionnel, responsabilité limitée à 1 000 €. Le retard peut être une "
        "inexécution (vérifier les circonstances) ; l'export manquant est une **exécution "
        "imparfaite** ; le client peut exiger la **correction** ; la clause à 1 000 € peut être "
        "écartée si elle vide l'obligation essentielle."),
])
mcq(n, "Un retard de livraison entraîne-t-il toujours une indemnisation ?", ["Oui", "Non : il faut vérifier les circonstances et prouver un préjudice",
    "Oui si le contrat est écrit", "Non, jamais"], 1, "Question de récap du chapitre 2.")
mcq(n, "L'export CSV prévu au cahier des charges ne marche pas. C'est…", ["un cas de force majeure", "une exécution imparfaite (non-conformité)",
    "normal", "une résiliation"], 1, "Écart entre prévu et livré.")
mcq(n, "Le prestataire invoque des « difficultés techniques » pour son retard. Est-ce une force majeure ?",
    ["Oui, toujours", "Non, pas automatiquement", "Oui si c'est un bug", "Oui si le client est prévenu"], 1,
    "Il faut un événement imprévisible, irrésistible et extérieur.")
mcq(n, "Une clause limitant la responsabilité à 1 000 € sur un projet de 18 000 € est-elle forcément valable ?",
    ["Oui, c'est signé", "Non, elle peut être écartée si elle vide l'obligation essentielle", "Non, elles sont toutes interdites", "Oui si elle est en gras"], 1,
    "Contrôle de l'obligation essentielle.")
mcq(n, "Que peut demander le client dont le logiciel ne fonctionne pas ?", ["Seulement l'annulation", "L'exécution (la correction) et la réparation du préjudice prouvé",
    "Une amende pénale", "Rien"], 1, "Plusieurs sanctions sont possibles.")
mcq(n, "Pour obtenir des dommages et intérêts, il faut prouver…", ["seulement le retard", "le manquement, le préjudice et le lien de causalité",
    "la mauvaise foi", "rien"], 1, "Les trois conditions.")
tf(n, "Une cyberattaque est automatiquement un cas de force majeure.", False, "Il faut vérifier ses caractères au cas par cas.")


# 4 ─────────────────────────────────────────── RGPD
n = lesson("droit-rgpd", "RGPD et données personnelles", [
    sec("Vie privée",
        "Protégée par le Code civil, la Convention européenne des droits de l'homme et la Charte "
        "des droits fondamentaux de l'UE (qui distingue vie privée et protection des données)."),
    sec("Donnée personnelle",
        "**« Toute information se rapportant à une personne physique identifiée ou "
        "identifiable »** (à savoir par cœur). Elle peut être **publique** ; elle n'est pas "
        "forcément confidentielle.\n\n"
        "**Directement identifiante** : nom et prénom, photo, numéro de sécurité sociale, mail "
        "nominatif. **Indirectement** : identifiant de compte, téléphone, **adresse IP**, "
        "**numéro étudiant** (si une liste permet de le relier). Statistiques réellement "
        "anonymes, adresse générique `contact@…` : **non**."),
    sec("Traitement",
        "Toute opération sur des données personnelles, automatisée ou non : collecte, "
        "enregistrement, conservation, consultation, modification, transmission, suppression. "
        "**La simple conservation est déjà un traitement.**"),
    sec("Données sensibles",
        "Origine raciale ou ethnique, opinions politiques, convictions religieuses ou "
        "philosophiques, appartenance syndicale, données génétiques, biométriques (pour "
        "identifier), **santé**, vie ou orientation sexuelle. **Traitement interdit sauf "
        "exception.** Un numéro de carte bancaire n'en fait **pas** partie (mais reste risqué)."),
    sec("Anonymiser ou pseudonymiser",
        "**Anonymisation** réelle : plus personne n'est identifiable, ce ne sont plus des données "
        "personnelles. **Pseudonymisation** : les identifiants sont remplacés, mais une "
        "information conservée à part permet de revenir à la personne. **Pseudonymiser n'est "
        "pas anonymiser.**"),
])
mcq(n, "Définition d'une donnée personnelle selon le RGPD :", ["Une information confidentielle", "Toute information se rapportant à une personne physique identifiée ou identifiable",
    "Une donnée stockée sur un serveur", "Le nom et le prénom uniquement"], 1, "À savoir par cœur.")
mcq(n, "Laquelle **n'est pas** une donnée personnelle ?", ["Une adresse IP", "Un numéro étudiant", "contact@entreprise.fr", "Un historique de navigation lié à un compte"], 2,
    "Une adresse générique n'identifie personne ; une adresse avec le nom, si.")
mcq(n, "Laquelle est une donnée sensible au sens du RGPD ?", ["Une adresse mail", "Une donnée de santé", "Un numéro de téléphone", "Le nom sur une carte bancaire"], 1,
    "Question vue en classe.")
mcq(n, "Un numéro de carte bancaire est-il une donnée sensible au sens du RGPD ?", ["Oui", "Non, mais il est très risqué en pratique", "Oui s'il est complet", "Seulement en ligne"], 1,
    "Catégorie juridique ≠ niveau de risque.")
mcq(n, "Un numéro étudiant est-il une donnée personnelle ?", ["Non, c'est un numéro", "Oui, si l'établissement peut le relier à une identité",
    "Seulement s'il est public", "Non, c'est anonyme"], 1, "Donnée indirectement identifiante.")
mcq(n, "Une appli ne fait que **stocker** des adresses sans jamais les lire. Est-ce un traitement ?", ["Non", "Oui, la conservation est un traitement",
    "Seulement si elle les vend", "Seulement si c'est automatisé"], 1, "La simple conservation suffit.")
mcq(n, "On remplace les noms par des codes, la table de correspondance est gardée à part. C'est…", ["une anonymisation", "une pseudonymisation",
    "un chiffrement asymétrique", "une suppression"], 1, "On peut revenir à la personne : ce sont toujours des données personnelles.")
mcq(n, "Principe pour les données sensibles :", ["Traitement libre", "Traitement interdit sauf exception", "Traitement sur simple information", "Traitement après 1 an"], 1,
    "Une base légale ordinaire ne suffit pas.")
mcq(n, "Différence directement / indirectement identifiante ?", ["Aucune", "Directe : identifie seule (nom, photo) ; indirecte : avec d'autres informations (IP, téléphone)",
    "Directe : publique ; indirecte : privée", "Directe : papier ; indirecte : numérique"], 1, "Question de révision.")
tf(n, "Une information publique peut être une donnée personnelle.", True, "Une donnée personnelle n'est pas forcément confidentielle.")


# 5 ─────────────────────────────────────────── Acteurs et principes du RGPD
n = lesson("droit-acteurs", "RGPD : acteurs et principes", [
    sec("Champ d'application",
        "Organismes **publics et privés** : entreprises, associations, écoles, administrations, "
        "indépendants. **Pas** les traitements d'une personne pour une activité **strictement "
        "personnelle ou domestique**.\n\n"
        "Piège : des faits **antérieurs à 2018** → vérifier si le RGPD s'applique, et appliquer "
        "le **principe de faveur** (la règle la plus favorable à la personne)."),
    sec("Les acteurs",
        "**Personne concernée** : celle dont on traite les données. **Responsable du traitement** : "
        "détermine les **finalités et les moyens** (pourquoi et comment). **Sous-traitant** : "
        "traite **pour le compte** du responsable, selon ses instructions. **Responsables "
        "conjoints** : décident ensemble (deux organismes qui collaborent ne le sont **pas "
        "automatiquement**). **DPO** : informe, conseille, contrôle, fait le lien avec la CNIL ; "
        "obligatoire **seulement dans certains cas** (organismes publics, suivi à grande échelle, "
        "données sensibles à grande échelle)."),
    sec("Principes",
        "**Licéité** (une base juridique), **loyauté**, **transparence** (informer clairement). "
        "**Limitation des finalités** : finalités déterminées, explicites et légitimes ; pas de "
        "réutilisation libre pour un autre but.\n\n"
        "**Consentement** valable : libre, spécifique, éclairé, univoque, par une **action "
        "positive** (une case précochée ne vaut pas).\n\n"
        "**Portabilité** : recevoir ses données dans un format structuré, courant et lisible par machine."),
])
mcq(n, "Qui détermine les finalités et les moyens d'un traitement ?", ["Le sous-traitant", "Le responsable du traitement", "Le DPO", "La CNIL"], 1,
    "Pourquoi et comment.")
mcq(n, "Un hébergeur stocke les données d'un site pour le compte de son client. C'est…", ["le responsable du traitement", "un sous-traitant",
    "la personne concernée", "le DPO"], 1, "Il agit sur instructions.")
mcq(n, "Deux organisations collaborent sur un projet. Sont-elles responsables conjointes ?", ["Oui, automatiquement", "Pas automatiquement : il faut analyser leur rôle réel",
    "Non, jamais", "Oui si elles signent un contrat"], 1, "Question signalée par la prof.")
mcq(n, "Le DPO est-il obligatoire dans toutes les entreprises ?", ["Oui", "Non, seulement dans certains cas", "Seulement au-delà de 50 salariés", "Seulement en SaaS"], 1,
    "Organismes publics, suivi à grande échelle, données sensibles à grande échelle.")
mcq(n, "À qui le RGPD ne s'applique-t-il pas ?", ["Aux associations", "À une personne pour une activité strictement personnelle ou domestique",
    "Aux administrations", "Aux petites entreprises"], 1, "Ton carnet d'adresses perso n'est pas concerné.")
mcq(n, "Lequel est un consentement valable ?", ["Une case précochée", "Une case que l'utilisateur coche lui-même, après une information claire",
    "Le silence", "La poursuite de la navigation sans information"], 1, "Action positive, éclairée, univoque.")
mcq(n, "Un utilisateur a donné son adresse pour recevoir sa facture. Peut-on l'utiliser pour de la publicité ?",
    ["Oui, il l'a donnée volontairement", "Pas librement : limitation des finalités", "Oui après 1 an", "Oui si l'entreprise a un DPO"], 1,
    "Une donnée collectée pour un but ne se réutilise pas pour n'importe quel autre.")
mcq(n, "Que permet le droit à la portabilité ?", ["Effacer ses données", "Recevoir ses données dans un format structuré et lisible par machine",
    "Interdire tout traitement", "Choisir son DPO"], 1, "Pour les réutiliser ailleurs.")
mcq(n, "Cas pratique avec des faits de 2015 : que vérifier ?", ["Rien de spécial", "Si le RGPD s'applique (non-rétroactivité) et appliquer le principe de faveur",
    "Seulement le Code pénal", "Le DPO"], 1, "Piège annoncé.")
tf(n, "Le RGPD interdit en principe toute collecte de données personnelles.", False,
   "Il encadre : un traitement licite, transparent, proportionné et sécurisé est permis.")


import pratique_droit  # noqa: E402

pratique_droit.add(K)
import cas  # noqa: E402

cas.droit(K)
import complements  # noqa: E402

complements.droit(K)
K.write()
