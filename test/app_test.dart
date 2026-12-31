import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:fsrs/fsrs.dart';
import 'package:revizz/core/providers.dart';
import 'package:revizz/features/app_update/domain/app_release.dart';
import 'package:revizz/features/lessons/presentation/lesson_screen.dart';
import 'package:revizz/features/content/domain/pack_update.dart';
import 'package:revizz/features/insights/domain/insights.dart';
import 'package:revizz/features/progress/data/local_store.dart';
import 'package:revizz/features/feedback/domain/sound.dart';
import 'package:revizz/features/progress/domain/engagement.dart';
import 'package:revizz/features/progress/presentation/celebration_screen.dart';
import 'package:revizz/features/selfcheck/presentation/self_check_view.dart';
import 'package:revizz/features/sql/presentation/sql_query_view.dart';
import 'package:revizz/features/progress/domain/progress.dart';
import 'package:revizz/features/reminders/domain/reminders.dart';
import 'package:revizz/features/reports/domain/content_report.dart';
import 'package:revizz/features/session/domain/paused_session.dart';
import 'package:revizz/features/session/presentation/exercise_views.dart';
import 'package:revizz/features/session/presentation/order_view.dart';
import 'package:revizz/features/session/presentation/practice_views.dart';
import 'package:revizz/features/session/presentation/session_screen.dart';
import 'package:revizz/main.dart';

/// In-memory replacement for the device storage.
class FakeStore implements LocalStore {
  Progress progress = Progress.initial;
  Map<String, Card> cards = {};

  @override
  Future<Progress> loadProgress() async => progress;
  @override
  Future<void> saveProgress(Progress p) async => progress = p;
  @override
  Future<Map<String, Card>> loadAll() async => {...cards};
  @override
  Future<void> saveAll(Map<String, Card> c) async => cards = c;

  MistakeBook mistakes = const MistakeBook();
  ExamCalendar exams = const ExamCalendar();

  @override
  Future<MistakeBook> loadMistakes() async => mistakes;
  @override
  Future<void> saveMistakes(MistakeBook b) async => mistakes = b;
  @override
  Future<ExamCalendar> loadExams() async => exams;
  @override
  Future<void> saveExams(ExamCalendar e) async => exams = e;

  ReminderSettings reminders = const ReminderSettings();

  @override
  Future<ReminderSettings> loadReminders() async => reminders;
  @override
  Future<void> saveReminders(ReminderSettings r) async => reminders = r;

  AppPrefs prefs = const AppPrefs();

  @override
  Future<AppPrefs> loadPrefs() async => prefs;
  @override
  Future<void> savePrefs(AppPrefs p) async => prefs = p;

  ReportBook reports = const ReportBook();

  @override
  Future<ReportBook> loadReports() async => reports;
  @override
  Future<void> saveReports(ReportBook b) async => reports = b;

  PausedSession? session;

  @override
  Future<PausedSession?> loadSession() async => session;
  @override
  Future<void> saveSession(PausedSession? s) async => session = s;

  Map<String, String> imported = {};

  @override
  Future<Map<String, String>> exportAll() async => {
    'progress.v1': jsonEncode(progress.toJson()),
  };
  @override
  Future<void> importAll(Map<String, String> data) async {
    imported = data;
    progress = Progress.fromJson(
      jsonDecode(data['progress.v1']!) as Map<String, dynamic>,
    );
  }
}

class FakeScheduler implements ReminderScheduler {
  List<PlannedReminder> planned = [];

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      planned = reminders;
}

class FakePublisher implements WidgetPublisher {
  WidgetSnapshot? last;

  @override
  Future<void> publish(WidgetSnapshot snapshot) async => last = snapshot;
}

class NoCache implements PackCache {
  @override
  Future<SignedPack?> read() async => null;
  @override
  Future<void> write(SignedPack pack) async {}
}

class NoRemote implements RemotePackSource {
  @override
  Future<SignedPack?> fetch() async => null;
}

class FakeReleases implements AppReleaseSource {
  FakeReleases([this.version]);

  final AppVersion? version;

  @override
  Future<AppVersion?> latest() async => version;
  @override
  Uri downloadOf(AppVersion version) => Uri.https('example.org', '/$version');
}

class FakeOpener implements LinkOpener {
  Uri? opened;

  @override
  Future<bool> open(Uri link) async {
    opened = link;
    return true;
  }
}

/// The app with in-memory storage, notifications and widget.
Widget testApp(
  FakeStore store, {
  FakeScheduler? scheduler,
  FakePublisher? publisher,
  AppVersion? published,
  FakeOpener? opener,
}) => ProviderScope(
  overrides: [
    appVersionProvider.overrideWithValue(const AppVersion(0, 8, 0)),
    appReleaseSourceProvider.overrideWithValue(FakeReleases(published)),
    linkOpenerProvider.overrideWithValue(opener ?? FakeOpener()),
    localStoreProvider.overrideWithValue(store),
    reminderSchedulerProvider.overrideWithValue(scheduler ?? FakeScheduler()),
    widgetPublisherProvider.overrideWithValue(publisher ?? FakePublisher()),
    examTimePerQuestionProvider.overrideWithValue(null),
    soundProvider.overrideWithValue(const SilentPlayer()),
    ambientMotionProvider.overrideWithValue(false),
    packCacheProvider.overrideWithValue(NoCache()),
    remotePackSourceProvider.overrideWithValue(NoRemote()),
  ],
  child: const RevizzApp(),
);

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Opens the settings from the first screen.
Future<void> openSettings(WidgetTester tester) async {
  await tapText(tester, 'Moi');
  await tester.scrollUntilVisible(
    find.text('Réglages'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tapText(tester, 'Réglages');
}

/// Answers the exercise on screen, whatever its kind.
///
/// The screen is made tall first: a long exercise would otherwise leave its
/// button unbuilt below the fold, and fail one run in a few.
Future<void> answerCurrent(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();

  T? view<T extends Widget>() {
    final found = find.byType(T);
    return found.evaluate().isEmpty ? null : tester.widget<T>(found);
  }

  if (view<McqView>() != null || view<TrueFalseView>() != null) {
    final options = find.byType(AnswerTile);
    await tester.ensureVisible(options.first);
    await tester.tap(options.first);
  } else if (view<FindBugView>() != null) {
    final line = find.byType(OrderLine).first;
    await tester.ensureVisible(line);
    await tester.tap(line);
  } else if (view<ShortAnswerView>() case final v?) {
    await tester.enterText(find.byType(TextField), v.exercise.answers.first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Valider');
  } else if (view<FillBlankView>() case final v?) {
    for (final word in v.exercise.answers) {
      final chip = find.widgetWithText(ActionChip, word).first;
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Valider');
  } else if (view<SqlQueryView>() case final v?) {
    await tester.enterText(
      find.byKey(const ValueKey('sql-input')),
      v.exercise.expected,
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Valider');
  } else if (view<SelfCheckView>() case final v?) {
    await tester.enterText(
      find.byKey(const ValueKey('self-check-input')),
      v.exercise.model,
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Voir le corrigé');
    for (final box in find.byType(CheckboxListTile).evaluate().toList()) {
      final target = find.byWidget(box.widget);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Valider');
  } else if (view<MatchView>() case final v?) {
    for (final (left, right) in v.exercise.pairs) {
      await tapText(tester, left);
      await tapText(tester, right);
    }
  } else {
    while (find.text('Valider').evaluate().isEmpty) {
      final waiting = find.byType(OrderLine).last;
      await tester.ensureVisible(waiting);
      await tester.tap(waiting);
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Valider');
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a full session updates streak, XP and memory', (tester) async {
    final store = FakeStore();
    final scheduler = FakeScheduler();
    final publisher = FakePublisher();
    await tester.pumpWidget(
      testApp(store, scheduler: scheduler, publisher: publisher),
    );
    await tester.pumpAndSettle();
    expect(find.text('Session du jour'), findsOneWidget);

    await tester.tap(find.text('Session du jour'));
    await tester.pumpAndSettle();

    // Answer every question until the end, whatever its kind.
    while (find.text('Session terminée !').evaluate().isEmpty) {
      await answerCurrent(tester);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Ouvre ton coffre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    // First session: celebrated, with the first badge.
    final celebration = tester.widget<CelebrationScreen>(
      find.byType(CelebrationScreen),
    );
    expect(celebration.outcome.badges.map((b) => b.id), contains('first'));
    expect(celebration.outcome.streakUp, isTrue);
    await tapText(tester, 'Continuer');

    expect(store.progress.streak, 1);
    expect(store.progress.xp, greaterThan(Progress.initial.xp));
    expect(store.cards, hasLength(10));
    expect(find.text('Encore une session ?'), findsOneWidget);
    // Today is done: no reminder left for today, the widget shows the streak.
    final today = DateTime.now();
    expect(
      scheduler.planned.where(
        (r) => r.at.day == today.day && r.at.month == today.month,
      ),
      isEmpty,
    );
    expect(scheduler.planned, isNotEmpty);
    expect(publisher.last?.streak, 1);
  });

  testWidgets('a session left before its end can be resumed', (tester) async {
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Session du jour');
    for (var i = 0; i < 2; i++) {
      await answerCurrent(tester);
      await tapText(tester, 'Continuer');
    }
    final left = store.session!.left;
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('Ta session n\'est pas finie'), findsOneWidget);

    await tapText(tester, 'Ta session n\'est pas finie');
    expect(find.byType(SessionScreen), findsOneWidget);
    while (find.text('Session terminée !').evaluate().isEmpty) {
      await answerCurrent(tester);
      await tapText(tester, 'Continuer');
    }
    expect(left, inInclusiveRange(8, 10));
    // The back gesture opens the chest, then saves: nothing is lost.
    for (var i = 0; i < 2; i++) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(store.cards, hasLength(10));
    expect(store.session, isNull);
    await tapText(tester, 'Continuer');
    expect(find.text('Ta session n\'est pas finie'), findsNothing);
  });

  testWidgets('another session keeps the answers of the one left', (
    tester,
  ) async {
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Session du jour');
    await answerCurrent(tester);
    await tapText(tester, 'Continuer');
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(store.cards, isEmpty);
    await tapText(tester, 'Session du jour');
    expect(store.cards, hasLength(1));
    expect(store.session, isNull);
  });

  testWidgets('a question can be reported, then copied', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Session du jour');
    await answerCurrent(tester);
    await tester.tap(find.byTooltip('Signaler une erreur'));
    await tester.pumpAndSettle();
    await tapText(tester, ReportReason.typo.label);
    await tapText(tester, 'Signaler');
    expect(store.reports.reports.single.reason, ReportReason.typo);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.text('1 question à vérifier'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapText(tester, '1 question à vérifier');
    expect(copied.single, contains(store.reports.reports.single.exerciseId));
  });

  testWidgets('progress is copied, then restored on another phone', (
    tester,
  ) async {
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return call.method == 'Clipboard.getData' ? {'text': clipboard} : null;
      },
    );
    final store = FakeStore()..progress = const Progress(xp: 1234);
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.text('Restaurer une sauvegarde'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapText(tester, 'Copier ma progression');
    expect(clipboard, startsWith('REVIZZ1:'));

    // The message goes away and frees the bottom of the screen.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    store.progress = Progress.initial;
    await tapText(tester, 'Restaurer une sauvegarde');
    await tapText(tester, 'Coller');
    expect(find.textContaining('remplacera ta'), findsOneWidget);
    await tapText(tester, 'Restaurer');
    expect(store.progress.xp, 1234);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Aujourd\'hui');
    expect(find.text('⭐ 1234 XP'), findsOneWidget);
  });

  testWidgets('a subject opens its course sheets', (tester) async {
    await tester.pumpWidget(testApp(FakeStore()));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cours');
    final web = find.text('Développement web');
    await tester.scrollUntilVisible(
      web,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(web);
    await tester.pumpAndSettle();
    expect(find.text('Fiches de cours'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sessions'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapText(tester, 'Sessions');
    final practice = find.text('M\'entraîner sur cette fiche');
    await tester.scrollUntilVisible(
      practice,
      300,
      scrollable: find
          .descendant(
            of: find.byType(LessonScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('M\'entraîner sur cette fiche'), findsOneWidget);
  });

  testWidgets('a mock exam is graded and fills the mistake book', (
    tester,
  ) async {
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cours');
    final sql = find.text('SQL et programmation');
    await tester.scrollUntilVisible(
      sql,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'SQL et programmation');
    await tapText(tester, 'S\'entraîner');
    await tapText(tester, 'Mini-contrôle chronométré · noté sur 20');

    for (var i = 0; i < 20; i++) {
      await answerCurrent(tester);
      await tapText(tester, i == 19 ? 'Voir ma note' : 'Question suivante');
    }
    expect(find.textContaining('/ 20'), findsOneWidget);
    await tapText(tester, 'Terminer');
    expect(find.text('Terminer'), findsNothing, reason: 'écran fermé');

    expect(store.cards, hasLength(20));
    expect(store.progress.streak, 1);
    // Typed answers, blanks and pairs are answered right: not all missed.
    expect(store.mistakes.length, lessThan(20));
  });

  testWidgets('the eve of an exam plans sheets and key questions', (
    tester,
  ) async {
    // A missed question of a notion that has a sheet comes first.
    final pack = jsonDecode(File('content/pack.json').readAsStringSync());
    final sheets = {for (final l in pack['lessons']) l['notion']};
    final missed = (pack['exercises'] as List).firstWhere(
      (e) =>
          e['subject'] == 'R3.07' &&
          e['type'] == 'mcq' &&
          sheets.contains(e['notion']),
    );
    final store = FakeStore()
      ..mistakes = MistakeBook({missed['id'] as String: DateTime.now()})
      ..exams = ExamCalendar({
        'R3.07': DateTime.now().add(const Duration(days: 1)),
      });
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Veille d\'examen · 20 min'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Veille d\'examen · 20 min');
    expect(find.text('Veille d\'examen · R3.07'), findsOneWidget);
    await tapText(tester, 'Lancer les questions clés');
    // A wrong answer offers the sheet of its notion.
    final mcq = tester.widget<McqView>(find.byType(McqView));
    expect(mcq.exercise.id, missed['id']);
    final right = mcq.exercise.choices[mcq.exercise.answerIndex];
    final wrong = find.byWidgetPredicate(
      (w) => w is AnswerTile && w.label != right,
    );
    await tester.ensureVisible(wrong.first);
    await tester.tap(wrong.first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Revoir la fiche');
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('M\'entraîner sur cette fiche'), findsNothing);
  });

  testWidgets('settings change the reminder plan', (tester) async {
    final store = FakeStore();
    final scheduler = FakeScheduler();
    await tester.pumpWidget(testApp(store, scheduler: scheduler));
    await tester.pumpAndSettle();
    await tapText(tester, 'Moi');
    await tester.scrollUntilVisible(
      find.text('Réglages'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Réglages');
    expect(find.textContaining('Version des cours'), findsOneWidget);
    await tapText(tester, 'Me rappeler de réviser');
    expect(store.reminders.enabled, isFalse);
    expect(scheduler.planned, isEmpty);
    await tapText(tester, 'Sons');
    expect(store.prefs.sound, isFalse);
    await tapText(tester, 'Chercher de nouveaux cours');
    expect(find.text('Tes cours sont déjà à jour.'), findsOneWidget);
  });

  testWidgets('the profile sets the daily goal and lists badges', (
    tester,
  ) async {
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    expect(find.text('Objectif du jour'), findsOneWidget);
    expect(find.text('0 / 50 XP'), findsOneWidget);
    await tapText(tester, 'Moi');
    await tester.scrollUntilVisible(
      find.text('Sérieux · 100 XP'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Sérieux · 100 XP');
    expect(store.prefs.dailyGoal, 100);
    expect(find.text('0 sur 18 débloqués'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Major de promo'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Major de promo'), findsOneWidget);
  });

  testWidgets('a practical case is played step by step, then graded', (
    tester,
  ) async {
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tapText(tester, 'Pratique');
    // The cases are in a horizontal carousel.
    await tester.scrollUntilVisible(
      find.text('La boutique du torréfacteur'),
      300,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
      ),
    );
    await tapText(tester, 'La boutique du torréfacteur');
    expect(find.text('La situation'), findsOneWidget);
    await tapText(tester, 'Commencer');
    expect(find.text('Étape 1 / 8'), findsOneWidget);

    while (find.textContaining('/ 20').evaluate().isEmpty) {
      await answerCurrent(tester);
      await tapText(tester, 'Continuer');
    }
    await tapText(tester, 'Terminer');
    expect(store.cards, hasLength(8));
    expect(store.progress.streak, 1);
  });

  testWidgets('the course search finds a sheet by its title', (tester) async {
    await tester.pumpWidget(testApp(FakeStore()));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cours');
    await tester.enterText(find.byType(TextField), 'diffie');
    await tester.pumpAndSettle();
    expect(
      find.text('Symétrique, asymétrique et Diffie-Hellman'),
      findsOneWidget,
    );
    expect(find.text('Développement web'), findsNothing);
  });

  testWidgets('express drills play generated exercises', (tester) async {
    final store = FakeStore();
    await tester.pumpWidget(testApp(store));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Calculs express'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Calculs express');
    while (find.text('Session terminée !').evaluate().isEmpty) {
      await answerCurrent(tester);
      await tapText(tester, 'Continuer');
    }
    expect(store.cards.keys, everyElement(startsWith('gen-')));
  });

  testWidgets('a newer app is offered, then opened in the browser', (
    tester,
  ) async {
    final opener = FakeOpener();
    await tester.pumpWidget(
      testApp(
        FakeStore(),
        published: const AppVersion(0, 9, 0),
        opener: opener,
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Revizz 0.9.0 est disponible');
    expect(opener.opened, Uri.parse('https://example.org/0.9.0'));
  });

  testWidgets('the same version offers nothing', (tester) async {
    await tester.pumpWidget(
      testApp(FakeStore(), published: const AppVersion(0, 8, 0)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('est disponible'), findsNothing);
  });
}
