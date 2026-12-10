import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart';
import 'package:revizz/core/providers.dart';
import 'package:revizz/features/progress/data/local_store.dart';
import 'package:revizz/features/progress/domain/progress.dart';
import 'package:revizz/features/session/presentation/exercise_views.dart';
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

    // Answer every question with the first option until the end.
    while (find.text('Session terminée !').evaluate().isEmpty) {
      final options = find.byType(AnswerTile);
      await tester.tap(options.first);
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
}
