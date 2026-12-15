import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scrollable;
import 'package:fsrs/fsrs.dart';
import 'package:revizz/core/providers.dart';
import 'package:revizz/features/lessons/presentation/lesson_screen.dart';
import 'package:revizz/features/progress/data/local_store.dart';
import 'package:revizz/features/progress/domain/progress.dart';
import 'package:revizz/features/session/presentation/exercise_views.dart';
import 'package:revizz/features/session/presentation/order_view.dart';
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
}

void main() {
  testWidgets('a full session updates streak, XP and memory', (tester) async {
    final store = FakeStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(store)],
        child: const RevizzApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Session du jour'), findsOneWidget);

    await tester.tap(find.text('Session du jour'));
    await tester.pumpAndSettle();

    // Answer every question with the first option until the end; for an
    // ordering exercise, place the lines as they come, then check.
    while (find.text('Session terminée !').evaluate().isEmpty) {
      final options = find.byType(AnswerTile);
      if (options.evaluate().isNotEmpty) {
        await tester.ensureVisible(options.first);
        await tester.tap(options.first);
      } else {
        while (find.text('Valider').evaluate().isEmpty) {
          final waiting = find.byType(OrderLine).last;
          await tester.ensureVisible(waiting);
          await tester.tap(waiting);
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(find.text('Valider'));
        await tester.tap(find.text('Valider'));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Ouvre ton coffre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(store.progress.streak, 1);
    expect(store.progress.xp, greaterThan(Progress.initial.xp));
    expect(store.cards, hasLength(10));
    expect(find.text('Encore une session ?'), findsOneWidget);
  });

  testWidgets('a subject opens its course sheets', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(FakeStore())],
        child: const RevizzApp(),
      ),
    );
    await tester.pumpAndSettle();
    final web = find.text('Développement web');
    await tester.scrollUntilVisible(web, 200);
    await tester.tap(web);
    await tester.pumpAndSettle();
    expect(find.text('Fiches de cours'), findsOneWidget);

    await tester.tap(find.text('Sessions'));
    await tester.pumpAndSettle();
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
}
