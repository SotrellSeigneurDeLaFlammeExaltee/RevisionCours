import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'code_diagrams.dart';
import 'diagram_kit.dart';
import 'management_diagrams.dart';
import 'science_diagrams.dart';

export 'diagram_kit.dart' show DiagramCard;

/// Maps a diagram id from the content pack to the widget that draws it.
///
/// A new diagram is one new entry: nothing else changes. An id the app
/// does not know (pack newer than the app) draws nothing.
class DiagramRegistry {
  const DiagramRegistry(this._builders);

  static final defaults = DiagramRegistry({
    'scrum_cycle': (_) => const ScrumCycle(),
    'five_processes': (_) => const FiveProcesses(),
    'planning_chain': (_) => const PlanningChain(),
    'qcd_triangle': (_) => const QcdTriangle(),
    'project_paradox': (_) => const ProjectParadox(),
    's_curve': (_) => const SCurve(),
    'http_request': (_) => const DiagramFlow([
      ('Navigateur', 'requête GET / POST', diagramBlue),
      ('Serveur PHP', 'exécute le script', diagramViolet),
      ('Base MySQL', 'via PDO', RevizzColors.success),
      ('Navigateur', 'reçoit du HTML', diagramBlue),
    ]),
    'php_session': (_) => const DiagramFlow([
      ('session_start()', 'crée ou reprend', RevizzColors.fox),
      ('Cookie PHPSESSID', 'seul l\'id voyage', diagramBlue),
      (r'$_SESSION', 'données sur le serveur', diagramViolet),
      ('session_destroy()', 'à la déconnexion', RevizzColors.night),
    ]),
    'prg': (_) => const DiagramFlow([
      ('POST', 'formulaire envoyé', RevizzColors.fox),
      ('Traitement', 'valider, enregistrer', diagramViolet),
      ('302 Location', 'redirection', RevizzColors.flame),
      ('GET', 'page de résultat', RevizzColors.success),
    ]),
    'mvc': (_) => const DiagramFlow([
      ('Requête', 'index.php?action=…', diagramBlue),
      ('Contrôleur', 'chef d\'orchestre', RevizzColors.fox),
      ('Modèle', 'données, PDO', RevizzColors.success),
      ('Vue', 'HTML seulement', diagramViolet),
    ]),
    'uml_arrows': (_) => const UmlArrows(),
    'uml_class': (_) => const UmlClass(),
    'lists_compared': (_) => const ListsCompared(),
    'stack_queue': (_) => const StackAndQueue(),
    'hash_table': (_) => const HashTable(),
    'sparse_matrix': (_) => const SparseMatrix(),
    'decorator_layers': (_) => const DecoratorLayers(),
    'norms_pyramid': (_) => const NormsPyramid(),
    'normal_curve': (_) => const NormalCurve(),
    'continuous_laws': (_) => const ContinuousLaws(),
    'search_tree': (_) => const DiagramGraph(
      label: 'Arbre de recherche : 8, puis 3 et 10, puis 1, 6 et 14',
      caption: 'Infixe (trié) : 1 3 6 8 10 14 · Préfixe : 8 3 1 6 10 14',
      directed: false,
      nodes: [
        (label: '8', x: .5, y: .12, color: RevizzColors.fox),
        (label: '3', x: .28, y: .5, color: diagramBlue),
        (label: '10', x: .72, y: .5, color: diagramBlue),
        (label: '1', x: .14, y: .88, color: RevizzColors.success),
        (label: '6', x: .42, y: .88, color: RevizzColors.success),
        (label: '14', x: .86, y: .88, color: RevizzColors.success),
      ],
      edges: [
        (from: 0, to: 1, label: '<'),
        (from: 0, to: 2, label: '>'),
        (from: 1, to: 3, label: ''),
        (from: 1, to: 4, label: ''),
        (from: 2, to: 5, label: ''),
      ],
    ),
    'expression_tree': (_) => const DiagramGraph(
      label: 'Expression (2 + 3) × 4 : × relie l\'addition et 4',
      caption: '(2 + 3) × 4 : chaque nœud demande calculer() à ses enfants',
      nodes: [
        (label: '×', x: .55, y: .12, color: RevizzColors.fox),
        (label: '+', x: .35, y: .5, color: RevizzColors.fox),
        (label: '4', x: .75, y: .5, color: RevizzColors.success),
        (label: '2', x: .2, y: .88, color: RevizzColors.success),
        (label: '3', x: .5, y: .88, color: RevizzColors.success),
      ],
      edges: [
        (from: 0, to: 1, label: ''),
        (from: 0, to: 2, label: ''),
        (from: 1, to: 3, label: ''),
        (from: 1, to: 4, label: ''),
      ],
    ),
    'observer': (_) => const DiagramGraph(
      label: 'Le sujet notifie chacun de ses observateurs',
      caption: 'Le sujet ne connaît que l\'interface Observateur',
      nodes: [
        (label: 'Sujet', x: .14, y: .5, color: RevizzColors.fox),
        (label: 'Graphique', x: .8, y: .12, color: diagramBlue),
        (label: 'Tableau', x: .8, y: .5, color: diagramBlue),
        (label: 'Journal', x: .8, y: .88, color: diagramBlue),
      ],
      edges: [
        (from: 0, to: 1, label: 'notifier()'),
        (from: 0, to: 2, label: ''),
        (from: 0, to: 3, label: ''),
      ],
    ),
    'markov_chain': (_) => const DiagramGraph(
      label:
          'De 1 : 0,9 vers 1 et 0,1 vers 2. '
          'De 2 : 0,5 vers 1 et 0,5 vers 2',
      caption: 'Les flèches qui sortent d\'un état somment à 1',
      nodes: [
        (label: 'État 1', x: .22, y: .55, color: diagramBlue),
        (label: 'État 2', x: .78, y: .55, color: diagramViolet),
      ],
      edges: [
        (from: 0, to: 0, label: '0,9'),
        (from: 0, to: 1, label: '0,1'),
        (from: 1, to: 0, label: '0,5'),
        (from: 1, to: 1, label: '0,5'),
      ],
    ),
    'transaction': (_) => const DiagramGraph(
      label:
          'Après beginTransaction et les requêtes : commit si tout va bien, '
          'rollBack sinon',
      caption: 'Tout ou rien',
      nodes: [
        (label: 'beginTransaction', x: .24, y: .14, color: diagramBlue),
        (label: 'requêtes', x: .24, y: .62, color: diagramViolet),
        (label: 'commit', x: .8, y: .4, color: RevizzColors.success),
        (label: 'rollBack', x: .8, y: .86, color: RevizzColors.error),
      ],
      edges: [
        (from: 0, to: 1, label: ''),
        (from: 1, to: 2, label: 'tout va bien'),
        (from: 1, to: 3, label: 'exception'),
      ],
    ),
    'gdpr_actors': (_) => const DiagramGraph(
      label:
          'La personne confie ses données au responsable du traitement, '
          'qui donne des instructions au sous-traitant',
      aspectRatio: 1.35,
      nodes: [
        (label: 'Personne concernée', x: .5, y: .1, color: diagramBlue),
        (label: 'Responsable', x: .5, y: .5, color: RevizzColors.fox),
        (label: 'Sous-traitant', x: .24, y: .9, color: diagramViolet),
        (label: 'DPO', x: .84, y: .9, color: RevizzColors.success),
      ],
      edges: [
        (from: 0, to: 1, label: ''),
        (from: 1, to: 2, label: 'instructions'),
        (from: 3, to: 1, label: 'conseille'),
      ],
    ),
    'old_new': (_) => const DiagramTable(
      header: ['', 'OLD (avant)', 'NEW (après)'],
      rows: [
        ['INSERT', '—', '✔'],
        ['UPDATE', '✔', '✔'],
        ['DELETE', '✔', '—'],
      ],
    ),
    'routing_table': (_) => const DiagramTable(
      header: ['Réseau', 'P.S.', 'Interface'],
      rows: [
        ['192.168.1.0', '*', '192.168.1.1'],
        ['10.0.0.0', '*', '10.0.0.1'],
        ['172.16.0.0', '10.0.0.2', '10.0.0.1'],
        ['Défaut', '10.0.0.254', '10.0.0.1'],
      ],
      caption: '* : directement relié. Sinon, on passe par le P.S.',
    ),
    'ean_weights': (_) => const DiagramTable(
      header: ['3', '0', '0', '0', '1', '2', '3', '0', '0', '0', '0', '1'],
      rows: [
        [
          '×1',
          '×3',
          '×1',
          '×3',
          '×1',
          '×3',
          '×1',
          '×3',
          '×1',
          '×3',
          '×1',
          '×3',
        ],
        ['3', '0', '0', '0', '1', '6', '3', '0', '0', '0', '0', '3'],
      ],
      caption: 'S = 16 → clé = 10 − 6 = 4',
    ),
    'diffie_hellman': (_) => const DiagramTable(
      header: ['Alice', 'public', 'Bob'],
      color: diagramViolet,
      rows: [
        ['secret a = 6', 'p = 23, g = 5', 'secret b = 15'],
        ['A = 5⁶ mod 23', 'A = 8 →', 'reçoit 8'],
        ['reçoit 19', '← B = 19', 'B = 5¹⁵ mod 23'],
        ['19⁶ mod 23 = 2', '', '8¹⁵ mod 23 = 2'],
      ],
      caption: 'Même secret, jamais envoyé',
    ),
    'rsa': (_) => const DiagramFlow([
      ('Alice', 'message m', diagramBlue),
      ('c = mᵉ mod n', 'clé publique de Bob', RevizzColors.success),
      ('Réseau', 'Carole ne voit que c', RevizzColors.night),
      ('m = cᵈ mod n', 'clé privée de Bob', RevizzColors.error),
    ]),
    'signature': (_) => const DiagramFlow([
      ('Document', '', diagramBlue),
      ('Empreinte h(m)', 'taille fixe', diagramViolet),
      ('Signature', 'clé privée de l\'auteur', RevizzColors.error),
      ('Vérification', 'clé publique de l\'auteur', RevizzColors.success),
    ]),
    'strategy': (_) => const DiagramGraph(
      label: 'Le contexte garde une stratégie, remplaçable',
      caption: 'Nouvel algorithme = nouvelle classe, le contexte ne bouge pas',
      nodes: [
        (label: 'Joueur', x: .13, y: .5, color: RevizzColors.fox),
        (label: '«Strategie»', x: .5, y: .5, color: diagramViolet),
        (label: 'Aléatoire', x: .87, y: .12, color: diagramBlue),
        (label: 'Prudente', x: .87, y: .5, color: diagramBlue),
        (label: 'Agressive', x: .87, y: .88, color: diagramBlue),
      ],
      edges: [
        (from: 0, to: 1, label: ''),
        (from: 2, to: 1, label: ''),
        (from: 3, to: 1, label: ''),
        (from: 4, to: 1, label: ''),
      ],
    ),
    'dynamic_binding': (_) => const DiagramFlow([
      ('Point p', 'type déclaré : ce que le compilateur autorise', diagramBlue),
      ('new PointNom()', 'type réel de l\'objet', RevizzColors.fox),
      ('p.afficher()', 'version de PointNom', RevizzColors.success),
    ]),
    'prepared_query': (_) => const DiagramFlow([
      ('prepare()', 'le modèle SQL, avec ?', diagramBlue),
      ('execute([…])', 'les valeurs, à part', diagramViolet),
      ('fetch()', 'les lignes', RevizzColors.success),
    ]),
    'cursor': (_) => const DiagramFlow([
      ('DECLARE', 'variables, curseur, handler', diagramBlue),
      ('OPEN', '', diagramViolet),
      ('FETCH ↻', 'tant que fin = 0', RevizzColors.fox),
      ('CLOSE', '', RevizzColors.night),
    ]),
    'git_areas': (_) => const DiagramFlow([
      ('Dossier', 'fichiers modifiés', diagramBlue),
      ('Index', 'git add', diagramViolet),
      ('Dépôt local', 'git commit', RevizzColors.fox),
      ('GitHub', 'git push', RevizzColors.night),
    ]),
    'sockets': (_) => const DiagramFlow([
      ('Serveur', 'new ServerSocket(port)', diagramViolet),
      ('accept()', 'bloque, attend', RevizzColors.fox),
      ('Client', 'new Socket(ip, port)', diagramBlue),
      ('Dialogue', 'octets, dans les deux sens', RevizzColors.success),
      ('close()', 'des deux côtés', RevizzColors.night),
    ]),
    'file_upload': (_) => const DiagramFlow([
      (r'$_FILES', 'error, size', diagramBlue),
      ('Type réel', 'mime_content_type', diagramViolet),
      ('Nom sûr', 'généré', RevizzColors.fox),
      ('Déplacer', 'move_uploaded_file', RevizzColors.success),
    ]),
    'csrf': (_) => const DiagramFlow([
      ('Jeton', 'aléatoire, en session', diagramViolet),
      ('Champ caché', 'dans le formulaire', diagramBlue),
      ('POST', 'jeton renvoyé', RevizzColors.fox),
      ('hash_equals', 'pareil ? on continue', RevizzColors.success),
    ]),
    'star': (_) => const DiagramFlow([
      ('Situation', 'le contexte', diagramBlue),
      ('Tâche', 'ce qu\'on attendait', diagramViolet),
      ('Action', '« je »', RevizzColors.fox),
      ('Résultat', 'chiffré si possible', RevizzColors.success),
    ]),
    'verify_validate': (_) => const DiagramFlow([
      ('Besoin réel', 'validation : le bon produit ?', RevizzColors.fox),
      ('Spécification', 'vérification : bien fait ?', diagramBlue),
      ('Produit', '', RevizzColors.success),
    ]),
  });

  final Map<String, WidgetBuilder> _builders;

  bool knows(String? id) => _builders.containsKey(id);

  Widget build(BuildContext context, String? id) {
    final builder = _builders[id];
    if (builder == null) return const SizedBox.shrink();
    return DiagramCard(child: builder(context));
  }
}
