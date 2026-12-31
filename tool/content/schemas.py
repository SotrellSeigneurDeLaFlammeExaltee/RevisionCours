"""Schémas des fiches : où chacun s'affiche. Lancé par tout.py, en dernier.

Un schéma est dessiné par l'appli (lib/features/diagrams) : ici, on ne donne que
son identifiant. Une section renommée fait échouer la génération.
"""
import json

SCHEMAS = {
    # (matière, titre de la fiche, titre de la section) : identifiant
    ("R3.01", "Sécurité", "CSRF"): "csrf",
    ("R3.01", "PDO et base de données", "Lire"): "prepared_query",
    ("R3.01", "Envoi de fichiers", "Le traitement"): "file_upload",
    ("R3.02", "Polymorphisme", "Liaison dynamique"): "dynamic_binding",
    ("R3.02", "Collections et listes", "ArrayList ou LinkedList ?"): "lists_compared",
    ("R3.02", "Piles et files", "LIFO et FIFO"): "stack_queue",
    ("R3.02", "Ensembles et tables de hachage", "Table de hachage"): "hash_table",
    ("R3.02", "Récursivité et arbres", "ABR et parcours"): "search_tree",
    ("R3.02", "Matrice creuse", "L'idée"): "sparse_matrix",
    ("R3.03", "Exigences et analyse métier", "Vérifier ou valider"): "verify_validate",
    ("R3.04", "Diagramme de classes UML", "Une classe"): "uml_class",
    ("R3.04", "Diagramme de classes UML", "Les flèches"): "uml_arrows",
    ("R3.04", "Patrons de structure", "Composite"): "expression_tree",
    ("R3.04", "Patrons de structure", "Décorateur"): "decorator_layers",
    ("R3.04", "Patrons de comportement", "Stratégie"): "strategy",
    ("R3.04", "Patrons de comportement", "Observateur"): "observer",
    ("R3.06", "Table de routage IP", "Trois sortes de lignes"): "routing_table",
    ("R3.07", "Conditions, boucles et curseurs", "Curseurs"): "cursor",
    ("R3.07", "Code-barres EAN-13", "Calcul de la clé"): "ean_weights",
    ("R3.07", "Triggers", "OLD et NEW"): "old_new",
    ("R3.07", "Requêtes préparées", "Le principe"): "prepared_query",
    ("R3.07", "Transactions et appels de procédures", "Transaction"): "transaction",
    ("R3.08", "Lois continues", "Densité"): "continuous_laws",
    ("R3.08", "Loi normale", "Fractiles et repères"): "normal_curve",
    ("R3.08", "Chaînes de Markov", "Évolution"): "markov_chain",
    ("R3.09", "Symétrique, asymétrique et Diffie-Hellman", "Diffie-Hellman"): "diffie_hellman",
    ("R3.09", "RSA", "Chiffrer et déchiffrer"): "rsa",
    ("R3.09", "Hachage et signature", "Signature numérique"): "signature",
    ("R3.14", "Pitch et entretien (STAR)", "Méthode STAR"): "star",
    ("SAE S3.01", "Git et GitHub", "Le cycle de base"): "git_areas",
    ("SAE S3.01", "Sockets et threads JavaFX", "Serveur"): "sockets",
    ("Droit", "Repères et méthode", "Hiérarchie des normes (Kelsen)"): "norms_pyramid",
    ("Droit", "RGPD : acteurs et principes", "Les acteurs"): "gdpr_actors",
}


def main(path="content/pack.json"):
    with open(path, encoding="utf-8") as f:
        pack = json.load(f)
    todo = dict(SCHEMAS)
    for lesson in pack["lessons"]:
        for section in lesson["sections"]:
            diagram = todo.pop((lesson["subject"], lesson["title"], section["heading"]), None)
            if diagram:
                section["diagram"] = diagram
    assert not todo, f"sections introuvables : {list(todo)}"
    with open(path, "w", encoding="utf-8") as f:
        json.dump(pack, f, ensure_ascii=False, indent=1)
    print(f"{len(SCHEMAS)} schémas placés dans les fiches")


if __name__ == "__main__":
    main()
