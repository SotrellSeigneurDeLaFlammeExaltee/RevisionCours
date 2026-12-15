import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/content/data/content_pack_parser.dart';
import '../features/content/domain/content_pack.dart';
import '../features/generators/domain/default_generators.dart';
import '../features/generators/domain/exercise_generator.dart';
import '../features/progress/data/local_store.dart';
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
  final pack = ContentPackParser(ExerciseRegistry.defaults()).parse(source);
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

  Future<void> completeSession(int xpEarned) async {
    final now = ref.read(clockProvider)();
    final current = state.value ?? const Progress();
    final next = const ProgressRules().completeSession(current, now, xpEarned);
    await ref.read(localStoreProvider).saveProgress(next);
    state = AsyncData(next);
  }
}

final reviewRecorderProvider = Provider<ReviewRecorder>(
  (ref) => ReviewRecorder(ref.read(localStoreProvider)),
);
