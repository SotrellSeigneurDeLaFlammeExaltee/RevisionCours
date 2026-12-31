import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/app_update/data/github_releases.dart';
import '../features/app_update/domain/app_release.dart';
import '../features/backup/data/text_backup_codec.dart';
import '../features/backup/domain/backup.dart';
import '../features/reports/domain/content_report.dart';
import '../features/session/domain/paused_session.dart';
import '../features/session/domain/session.dart';
import '../features/sql/data/sqlite_engine.dart';
import '../features/sql/domain/sql.dart';
import '../features/content/data/content_pack_parser.dart';
import '../features/content/data/pack_updater.dart';
import '../features/content/domain/pack_update.dart';
import '../features/content/domain/content_pack.dart';
import '../features/generators/domain/default_generators.dart';
import '../features/generators/domain/exercise_generator.dart';
import '../features/insights/domain/insights.dart';
import '../features/progress/data/local_store.dart';
import '../features/reminders/data/device_reminders.dart';
import '../features/reminders/domain/reminders.dart';
import '../features/feedback/data/device_sound.dart';
import '../features/feedback/domain/sound.dart';
import '../features/progress/domain/engagement.dart';
import '../features/progress/domain/progress.dart';
import '../features/review/domain/memory.dart';

/// Single place where concrete implementations are chosen (DIP):
/// tests override these providers with fakes.
final localStoreProvider = Provider<LocalStore>(
  (ref) => LocalStore(SharedPreferencesAsync()),
);

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final contentPackProvider = FutureProvider<ContentPack>((ref) async {
  // Decoded here: loadString hands big files to an isolate, which is slower
  // to start than this small decode and never completes in widget tests.
  final bytes = await rootBundle.load('content/pack.json');
  final source = utf8.decode(bytes.buffer.asUint8List());
  final bundled = ContentPackParser(ExerciseRegistry.defaults()).parse(source);
  final pack = await ref.read(packUpdaterProvider).load(bundled);
  final subjectIds = {for (final s in pack.subjects) s.id};
  return pack.withExercises(
    ref.read(generatorsProvider).sample(Random(), subjectIds),
  );
});

/// Exercises made with new values each session (calculations, outputs).
final generatorsProvider = Provider<GeneratorRegistry>(
  (ref) => defaultGenerators(),
);

final progressProvider = AsyncNotifierProvider<ProgressNotifier, Progress>(
  ProgressNotifier.new,
);

class ProgressNotifier extends AsyncNotifier<Progress> {
  @override
  Future<Progress> build() => ref.read(localStoreProvider).loadProgress();

  Future<void> completeSession(int xpEarned, {bool perfect = false}) async {
    final now = ref.read(clockProvider)();
    final current = state.value ?? const Progress();
    final next = const ProgressRules().completeSession(
      current,
      now,
      xpEarned,
      perfect: perfect,
      dailyGoal: (await ref.read(prefsProvider.future)).dailyGoal,
    );
    await ref.read(localStoreProvider).saveProgress(next);
    state = AsyncData(next);
  }
}

final reviewRecorderProvider = Provider<ReviewRecorder>(
  (ref) => ReviewRecorder(ref.read(localStoreProvider)),
);

/// Spaced-repetition cards, reloaded after each session.
final cardsProvider = FutureProvider(
  (ref) => ref.read(localStoreProvider).loadAll(),
);

final mistakesProvider = AsyncNotifierProvider<MistakesNotifier, MistakeBook>(
  MistakesNotifier.new,
);

class MistakesNotifier extends AsyncNotifier<MistakeBook> {
  @override
  Future<MistakeBook> build() => ref.read(localStoreProvider).loadMistakes();

  Future<void> record(Map<String, bool> results) async {
    final now = ref.read(clockProvider)();
    final current = await future;
    final next = current.update(results, now);
    await ref.read(localStoreProvider).saveMistakes(next);
    state = AsyncData(next);
  }
}

final examsProvider = AsyncNotifierProvider<ExamsNotifier, ExamCalendar>(
  ExamsNotifier.new,
);

class ExamsNotifier extends AsyncNotifier<ExamCalendar> {
  @override
  Future<ExamCalendar> build() => ref.read(localStoreProvider).loadExams();

  Future<void> set(String subjectId, DateTime? day) async {
    final next = (await future).set(subjectId, day);
    await ref.read(localStoreProvider).saveExams(next);
    state = AsyncData(next);
  }
}

/// Questions the user found wrong, until they are shared.
final reportsProvider = AsyncNotifierProvider<ReportsNotifier, ReportBook>(
  ReportsNotifier.new,
);

class ReportsNotifier extends AsyncNotifier<ReportBook> {
  @override
  Future<ReportBook> build() => ref.read(localStoreProvider).loadReports();

  Future<void> add(ContentReport report) async =>
      _save((await future).add(report));

  Future<void> clear() => _save(const ReportBook());

  Future<void> _save(ReportBook book) async {
    await ref.read(localStoreProvider).saveReports(book);
    state = AsyncData(book);
  }
}

/// The session left unfinished, offered again on the first screen.
final pausedSessionProvider =
    AsyncNotifierProvider<PausedSessionNotifier, PausedSession?>(
      PausedSessionNotifier.new,
    );

class PausedSessionNotifier extends AsyncNotifier<PausedSession?> {
  @override
  Future<PausedSession?> build() => ref.read(localStoreProvider).loadSession();

  /// Remembers where [session] stands, once it has an answer to keep.
  Future<void> keep(Session session) async {
    if (session.firstAttempts.isEmpty) return;
    await _save(PausedSession.of(session, ref.read(clockProvider)()));
  }

  Future<void> clear() => _save(null);

  /// Before another session: the answers already given still teach the
  /// memory, only the end of the session is dropped.
  Future<void> settle() async {
    final paused = await future;
    if (paused == null) return;
    await ref
        .read(reviewRecorderProvider)
        .record(paused.firstAttempts, paused.savedAt);
    await ref.read(mistakesProvider.notifier).record(paused.firstAttempts);
    ref.invalidate(cardsProvider);
    await clear();
  }

  Future<void> _save(PausedSession? session) async {
    await ref.read(localStoreProvider).saveSession(session);
    state = AsyncData(session);
  }
}

final backupCodecProvider = Provider<BackupCodec>(
  (ref) => const TextBackupCodec(),
);

/// Copies all saved data to a text, and puts it back.
final backupServiceProvider = Provider(BackupService.new);

class BackupService {
  BackupService(this._ref);

  final Ref _ref;

  BackupStore get _store => _ref.read(localStoreProvider);

  Future<String> export() async => _ref
      .read(backupCodecProvider)
      .encode(
        Backup(
          madeAt: _ref.read(clockProvider)(),
          data: await _store.exportAll(),
        ),
      );

  /// Throws a [BackupException] and changes nothing if it is unreadable.
  Future<void> restore(Backup backup) async {
    await _store.importAll(backup.data);
    _ref
      ..invalidate(progressProvider)
      ..invalidate(cardsProvider)
      ..invalidate(mistakesProvider)
      ..invalidate(examsProvider)
      ..invalidate(prefsProvider)
      ..invalidate(reminderSettingsProvider)
      ..invalidate(reportsProvider)
      ..invalidate(pausedSessionProvider);
    await _ref.read(engagementSyncProvider).sync();
  }
}

/// Saves everything a finished quiz or mock exam teaches the app.
final sessionSaverProvider = Provider(SessionSaver.new);

/// What changed with a finished session, to celebrate it.
class SessionOutcome {
  const SessionOutcome({
    required this.before,
    required this.after,
    required this.goal,
    required this.xpBefore,
    required this.xpAfter,
    required this.badges,
  });

  final Progress before;
  final Progress after;

  /// The daily goal, and the XP of the day before and after the session.
  final int goal;
  final int xpBefore;
  final int xpAfter;
  final List<Achievement> badges;

  bool get challengeWon => after.challengesWon > before.challengesWon;
  bool get levelUp => after.level > before.level;
  bool get goalReached => xpBefore < goal && xpAfter >= goal;
  bool get streakUp => after.streak > before.streak;

  /// Worth a celebration screen.
  bool get notable =>
      levelUp || goalReached || streakUp || challengeWon || badges.isNotEmpty;
}

class SessionSaver {
  SessionSaver(this._ref);

  final Ref _ref;

  Future<SessionOutcome> save(Map<String, bool> firstAttempts, int xp) async {
    final now = _ref.read(clockProvider)();
    const rules = ProgressRules();
    final before = await _ref.read(progressProvider.future);
    final goal = (await _ref.read(prefsProvider.future)).dailyGoal;
    final statsBefore = await _ref.read(badgeStatsProvider.future);
    await _ref.read(reviewRecorderProvider).record(firstAttempts, now);
    await _ref.read(mistakesProvider.notifier).record(firstAttempts);
    final perfect =
        firstAttempts.isNotEmpty && firstAttempts.values.every((ok) => ok);
    await _ref
        .read(progressProvider.notifier)
        .completeSession(xp, perfect: perfect);
    _ref.invalidate(cardsProvider);
    final after = await _ref.read(progressProvider.future);
    final statsAfter = await _ref.read(badgeStatsProvider.future);
    await _ref.read(engagementSyncProvider).sync();
    return SessionOutcome(
      before: before,
      after: after,
      goal: goal,
      xpBefore: rules.xpToday(before, now),
      xpAfter: rules.xpToday(after, now),
      badges: Achievements.newlyUnlocked(statsBefore, statsAfter),
    );
  }
}

/// Runs the queries of SQL exercises.
final sqlEngineProvider = Provider<SqlEngine>((ref) => const SqliteEngine());

/// Short sounds of answers and rewards, silent if the user turned them off.
final soundProvider = Provider<SoundPlayer>(
  (ref) => DeviceSoundPlayer(
    enabled: () => ref.read(prefsProvider).value?.sound ?? true,
  ),
);

/// Looping decorative animations (blinking fox); off in widget tests, where
/// an endless animation never lets the screen settle.
final ambientMotionProvider = Provider<bool>((ref) => true);

/// Daily goal and sound, chosen by the user.
final prefsProvider = AsyncNotifierProvider<PrefsNotifier, AppPrefs>(
  PrefsNotifier.new,
);

class PrefsNotifier extends AsyncNotifier<AppPrefs> {
  @override
  Future<AppPrefs> build() => ref.read(localStoreProvider).loadPrefs();

  Future<void> save(AppPrefs prefs) async {
    await ref.read(localStoreProvider).savePrefs(prefs);
    state = AsyncData(prefs);
  }
}

/// Everything badges are computed from.
final badgeStatsProvider = FutureProvider<BadgeStats>((ref) async {
  final progress = await ref.watch(progressProvider.future);
  final cards = await ref.watch(cardsProvider.future);
  final pack = await ref.watch(contentPackProvider.future);
  final now = ref.read(clockProvider)();
  final mastery = Mastery();
  final solid = pack.lessons
      .where(
        (l) =>
            Mastery.level(
              mastery.ofNotion(l.notion, pack.exercises, cards, now),
            ) ==
            MasteryLevel.solid,
      )
      .length;
  return BadgeStats(
    bestStreak: progress.bestStreak,
    xp: progress.xp,
    sessions: progress.sessions,
    perfectSessions: progress.perfectSessions,
    seenQuestions: cards.length,
    solidNotions: solid,
    challengesWon: progress.challengesWon,
  );
});

/// Time allowed per question in a mock exam; null for no timer (tests).
final examTimePerQuestionProvider = Provider<Duration?>(
  (ref) => MockExam.perQuestion,
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => DeviceReminderScheduler(),
);

final widgetPublisherProvider = Provider<WidgetPublisher>(
  (ref) => DeviceWidgetPublisher(),
);

final reminderSettingsProvider =
    AsyncNotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
      ReminderSettingsNotifier.new,
    );

class ReminderSettingsNotifier extends AsyncNotifier<ReminderSettings> {
  @override
  Future<ReminderSettings> build() =>
      ref.read(localStoreProvider).loadReminders();

  Future<void> save(ReminderSettings settings) async {
    await ref.read(localStoreProvider).saveReminders(settings);
    state = AsyncData(settings);
    await ref.read(engagementSyncProvider).sync();
  }
}

/// Keeps notifications and the home-screen widget in step with progress.
final engagementSyncProvider = Provider(EngagementSync.new);

class EngagementSync {
  EngagementSync(this._ref);

  final Ref _ref;

  /// Never throws: reminders and widget are a bonus, not a reason to crash.
  Future<void> sync() async {
    try {
      final now = _ref.read(clockProvider)();
      final progress = await _ref.read(progressProvider.future);
      final settings = await _ref.read(reminderSettingsProvider.future);
      const rules = ProgressRules();
      final streak = rules.visibleStreak(progress, now);
      await _ref
          .read(reminderSchedulerProvider)
          .replaceAll(
            const ReminderPlanner().plan(
              settings: settings,
              now: now,
              doneToday: rules.status(progress, now) == StreakStatus.safe,
              streak: streak,
            ),
          );
      final last = progress.lastSessionDay;
      await _ref
          .read(widgetPublisherProvider)
          .publish(
            WidgetSnapshot(
              streak: progress.streak,
              level: progress.level,
              lastSessionDay: last == null ? null : WidgetSnapshot.day(last),
            ),
          );
    } on Object catch (e) {
      debugPrint('Rappels / widget non mis à jour : $e');
    }
  }
}

final remotePackSourceProvider = Provider<RemotePackSource>(
  (ref) => GitHubPackSource(),
);

final packCacheProvider = Provider<PackCache>((ref) => FilePackCache());

final packUpdaterProvider = Provider(
  (ref) => PackUpdater(
    parser: ContentPackParser(ExerciseRegistry.defaults()),
    verifier: Ed25519PackVerifier(),
    cache: ref.read(packCacheProvider),
    source: ref.read(remotePackSourceProvider),
  ),
);

/// Looks for a newer signed pack; the app reloads its content if found.
final contentUpdateProvider = Provider(ContentUpdate.new);

class ContentUpdate {
  ContentUpdate(this._ref);

  final Ref _ref;

  /// The new version, or null if the content is already up to date.
  Future<String?> check() async {
    try {
      final current = await _ref.read(contentPackProvider.future);
      final next = await _ref.read(packUpdaterProvider).update(current);
      if (next == null) return null;
      _ref.invalidate(contentPackProvider);
      return next.version;
    } on Object catch (e) {
      debugPrint('Mise à jour du contenu impossible : $e');
      return null;
    }
  }
}

/// The version of this build, set by the release workflow. Null for a
/// development build, which never offers an update.
final appVersionProvider = Provider<AppVersion?>(
  (ref) => AppVersion.tryParse(const String.fromEnvironment('REVIZZ_VERSION')),
);

final appReleaseSourceProvider = Provider<AppReleaseSource>(
  (ref) => GitHubReleases(),
);

final linkOpenerProvider = Provider<LinkOpener>(
  (ref) => const BrowserLinkOpener(),
);

/// A published version newer than this one, or null.
final appUpdateProvider = FutureProvider<AppVersion?>((ref) async {
  final current = ref.watch(appVersionProvider);
  if (current == null) return null;
  final latest = await ref.watch(appReleaseSourceProvider).latest();
  return latest != null && latest.isNewerThan(current) ? latest : null;
});
