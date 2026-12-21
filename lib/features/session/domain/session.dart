import '../../content/domain/exercise.dart';
import '../../progress/domain/progress.dart';

/// One playing session: a queue of exercises, combo and XP.
///
/// A wrong answer asks the exercise again once, just before the last one:
/// the planner puts a well-known exercise there, so that a session ends on
/// a success (peak-end rule).
class Session {
  Session(List<Exercise> exercises, {this.xpRules = const XpRules()})
    : _queue = [...exercises],
      _retried = {},
      firstAttempts = {},
      played = List.unmodifiable(exercises);

  /// A session picked up where it stopped.
  Session.resumed({
    required List<Exercise> played,
    required List<Exercise> queue,
    required this._retried,
    required this.firstAttempts,
    required this.combo,
    required this.bestCombo,
    required this.xp,
    this.xpRules = const XpRules(),
  }) : _queue = [...queue],
       played = List.unmodifiable(played);

  final XpRules xpRules;
  final List<Exercise> _queue;
  final Set<String> _retried;

  /// Results of the first attempt of each exercise, for spaced repetition.
  final Map<String, bool> firstAttempts;

  /// The exercises of the session, in their first order.
  final List<Exercise> played;

  int get total => played.length;
  int combo = 0;
  int bestCombo = 0;
  int xp = 0;

  Exercise get current => _queue.first;
  bool get isOver => _queue.isEmpty;

  /// What is left to ask, [current] first.
  List<Exercise> get queue => List.unmodifiable(_queue);

  /// Ids of the exercises already asked twice.
  Set<String> get retried => Set.unmodifiable(_retried);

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
    if (!correct && _retried.add(exercise.id)) {
      // Never right after itself: the last exercise is then asked again last.
      _queue.insert(
        _queue.length > 2 ? _queue.length - 1 : _queue.length,
        exercise,
      );
    }
    return earned;
  }

  void next() => _queue.removeAt(0);
}
