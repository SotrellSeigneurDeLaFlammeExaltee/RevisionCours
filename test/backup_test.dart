import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/backup/data/text_backup_codec.dart';
import 'package:revizz/features/backup/domain/backup.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/insights/domain/insights.dart';
import 'package:revizz/features/progress/data/local_store.dart';
import 'package:revizz/features/progress/domain/progress.dart';
import 'package:revizz/features/reports/domain/content_report.dart';
import 'package:revizz/features/session/domain/paused_session.dart';
import 'package:revizz/features/session/domain/session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Matcher get refused => throwsA(isA<BackupException>());

TrueFalseExercise tf(String id) => TrueFalseExercise(
  id: id,
  subjectId: 'A',
  notion: 'n',
  explanation: 'e',
  statement: 's',
  answer: true,
);

void main() {
  const codec = TextBackupCodec();
  final madeAt = DateTime(2026, 12, 21, 22);

  group('TextBackupCodec', () {
    test('reads back what it wrote, even wrapped on several lines', () {
      final text = codec.encode(
        Backup(madeAt: madeAt, data: {'progress.v1': '{"é": 1}'}),
      );
      final wrapped = text.replaceAllMapped(
        RegExp('.{1,20}'),
        (m) => '${m[0]}\n',
      );
      final back = codec.decode(wrapped);
      expect(back.madeAt, madeAt);
      expect(back.data, {'progress.v1': '{"é": 1}'});
    });

    test('refuses anything else, without another error type', () {
      final good = codec.encode(Backup(madeAt: madeAt, data: {'a': 'b'}));
      String pack(Object? json) =>
          TextBackupCodec.prefix +
          base64Encode(gzip.encode(utf8.encode(jsonEncode(json))));
      for (final bad in [
        '',
        'bonjour',
        TextBackupCodec.prefix,
        good.substring(0, good.length ~/ 2),
        '${TextBackupCodec.prefix}@@@',
        pack([]),
        pack({'madeAt': 'hier', 'data': <String, String>{}}),
        pack({
          'madeAt': '2026-12-21',
          'data': {'a': 1},
        }),
      ]) {
        expect(() => codec.decode(bad), refused, reason: bad);
      }
    });

    test('refuses a small text that unzips to a huge one', () {
      final bomb = List.filled(TextBackupCodec.maxJsonLength + 1, 0x20);
      final text = TextBackupCodec.prefix + base64Encode(gzip.encode(bomb));
      expect(text.length, lessThan(TextBackupCodec.maxTextLength));
      expect(
        () => codec.decode(text),
        throwsA(
          isA<BackupException>().having(
            (e) => e.message,
            'message',
            contains('grosse'),
          ),
        ),
      );
    });
  });

  group('LocalStore', () {
    late LocalStore store;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      store = LocalStore(SharedPreferencesAsync());
    });

    test('moves everything to another phone', () async {
      await store.saveProgress(const Progress(xp: 420, streak: 9));
      await store.saveMistakes(MistakeBook({'q1': madeAt}));
      final saved = await store.exportAll();

      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final other = LocalStore(SharedPreferencesAsync());
      await other.saveExams(ExamCalendar({'R3.01': madeAt}));
      await other.importAll({...saved, 'later.v9': 'ignored'});
      expect((await other.loadProgress()).xp, 420);
      expect((await other.loadMistakes()).entries.keys, ['q1']);
      expect((await other.loadExams()).dates, isEmpty, reason: 'remplacé');
    });

    test('a damaged backup changes nothing', () async {
      await store.saveProgress(const Progress(xp: 420));
      const good = '{"xp":1,"streak":0,"bestStreak":0,"freezes":0}';
      for (final bad in [
        <String, String>{},
        {'progress.v1': 'oops'},
        {'progress.v1': good.replaceFirst('1', '-5')},
        {'progress.v1': good, 'cards.v1': '{"q": 3}'},
        {'progress.v1': good, 'exams.v1': '[]'},
      ]) {
        await expectLater(store.importAll(bad), refused, reason: '$bad');
      }
      expect((await store.loadProgress()).xp, 420);
    });
  });

  group('PausedSession', () {
    test('goes on where the session stopped', () {
      final all = {for (final id in 'abcd'.split('')) id: tf(id)};
      final session = Session([...all.values]);
      session
        ..answer(correct: false)
        ..next()
        ..answer(correct: true)
        ..next();
      final saved = PausedSession.fromJson(
        jsonDecode(jsonEncode(PausedSession.of(session, madeAt).toJson()))
            as Map<String, dynamic>,
      );
      expect(saved.left, 3);
      final back = saved.restore((id) => all[id])!;
      expect(back.queue.map((e) => e.id), ['c', 'a', 'd']);
      expect(back.firstAttempts, {'a': false, 'b': true});
      expect((back.xp, back.combo, back.total), (session.xp, 1, 4));
      expect(back.progress, session.progress);
      // Already asked twice: not a third time.
      back
        ..next()
        ..answer(correct: false)
        ..next();
      expect(back.queue.map((e) => e.id), ['d']);
    });

    test('skips questions that left the pack', () {
      final paused = PausedSession.of(Session([tf('a'), tf('b')]), madeAt);
      expect(
        paused
            .restore((id) => id == 'b' ? tf('b') : null)!
            .queue
            .map((e) => e.id),
        ['b'],
      );
      expect(paused.restore((_) => null), isNull);
    });
  });

  test('a report is listed once per question, ready to send', () {
    ContentReport report(String id, {String comment = ''}) => ContentReport(
      exerciseId: id,
      question: 'Que vaut\nx ?',
      reason: ReportReason.unclear,
      at: madeAt,
      comment: comment,
    );
    final book = const ReportBook()
        .add(report('q1'))
        .add(report('q2'))
        .add(report('q1', comment: 'manque une unité'));
    final back = ReportBook.fromJson(
      jsonDecode(jsonEncode(book.toJson())) as Map<String, dynamic>,
    );
    expect(back.length, 2);
    expect(
      back.toText('2026.12.21'),
      allOf(
        contains('cours 2026.12.21'),
        contains('q1 : L\'énoncé n\'est pas clair'),
        contains('Que vaut x ?'),
        contains('Note : manque une unité'),
      ),
    );
  });
}
