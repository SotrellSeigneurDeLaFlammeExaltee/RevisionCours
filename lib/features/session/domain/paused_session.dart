import '../../content/domain/exercise.dart';
import 'session.dart';

/// A session left before its end, saved to be resumed where it stopped.
///
/// Only exercise ids are kept: the exercises come back from the pack.
class PausedSession {
  const PausedSession({
    required this.savedAt,
    required this.played,
    required this.queue,
    required this.retried,
    required this.firstAttempts,
    required this.combo,
    required this.bestCombo,
    required this.xp,
  });

  factory PausedSession.of(Session s, DateTime now) => PausedSession(
    savedAt: now,
    played: [for (final e in s.played) e.id],
    queue: [for (final e in s.queue) e.id],
    retried: s.retried,
    firstAttempts: s.firstAttempts,
    combo: s.combo,
    bestCombo: s.bestCombo,
    xp: s.xp,
  );

  final DateTime savedAt;
  final List<String> played;
  final List<String> queue;
  final Set<String> retried;
  final Map<String, bool> firstAttempts;
  final int combo;
  final int bestCombo;
  final int xp;

  /// Questions left; 0 when only the reward is still to be collected.
  int get left => queue.length;

  /// Rebuilds the session with the exercises found by [find]; those that
  /// left the pack meanwhile are skipped. Null if nothing is left of it.
  Session? restore(Exercise? Function(String id) find) {
    final known = {
      for (final id in {...played, ...queue}) id: ?find(id),
    };
    final session = Session.resumed(
      played: [for (final id in played) ?known[id]],
      queue: [for (final id in queue) ?known[id]],
      retried: {...retried},
      firstAttempts: {...firstAttempts},
      combo: combo,
      bestCombo: bestCombo,
      xp: xp,
    );
    return session.played.isEmpty ? null : session;
  }

  Map<String, dynamic> toJson() => {
    'savedAt': savedAt.toIso8601String(),
    'played': played,
    'queue': queue,
    'retried': [...retried],
    'firstAttempts': firstAttempts,
    'combo': combo,
    'bestCombo': bestCombo,
    'xp': xp,
  };

  factory PausedSession.fromJson(Map<String, dynamic> json) => PausedSession(
    savedAt: DateTime.parse(json['savedAt'] as String),
    played: [...(json['played'] as List<dynamic>).cast<String>()],
    queue: [...(json['queue'] as List<dynamic>).cast<String>()],
    retried: {...(json['retried'] as List<dynamic>).cast<String>()},
    firstAttempts: {
      ...(json['firstAttempts'] as Map<String, dynamic>).cast<String, bool>(),
    },
    combo: json['combo'] as int,
    bestCombo: json['bestCombo'] as int,
    xp: json['xp'] as int,
  );
}
