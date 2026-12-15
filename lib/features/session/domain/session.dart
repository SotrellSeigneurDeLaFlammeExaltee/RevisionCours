import '../../content/domain/exercise.dart';
import '../../progress/domain/progress.dart';

/// One playing session: a queue of exercises, combo and XP.
///
/// A wrong answer sends the exercise back to the end of the queue once,
/// so the session ends on knowledge the user just fixed.
class Session {
  Session(List<Exercise> exercises, {this.xpRules = const XpRules()})
    : _queue = [...exercises],
      played = List.unmodifiable(exercises),
      total = exercises.length;

  final XpRules xpRules;
  final List<Exercise> _queue;
  final Set<String> _retried = {};

  /// Results of the first attempt of each exercise, for spaced repetition.
  final Map<String, bool> firstAttempts = {};

  /// The exercises of the session, in their first order.
  final List<Exercise> played;

  final int total;
  int combo = 0;
  int bestCombo = 0;
  int xp = 0;

  Exercise get current => _queue.first;
  bool get isOver => _queue.isEmpty;

  /// Exercises answered right, out of [total].
  int get correctCount => firstAttempts.values.where((ok) => ok).length;

  /// 0..1, counting re-asked exercises in the remaining work.
  double get progress => 1 - _queue.length / (total + _retried.length);

  /// Records the answer to [current] and returns the XP it earned.
  int answer({required bool correct}) {
    final exercise = current;
    firstAttempts.putIfAbsent(exercise.id, () => correct);
    combo = correct ? combo + 1 : 0;
    if (combo > bestCombo) bestCombo = combo;
    final earned = xpRules.forAnswer(correct: correct, combo: combo);
    xp += earned;
    if (!correct && _retried.add(exercise.id)) _queue.add(exercise);
    return earned;
  }

  void next() => _queue.removeAt(0);
}
