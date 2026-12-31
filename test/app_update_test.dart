import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:revizz/features/app_update/data/github_releases.dart';
import 'package:revizz/features/app_update/domain/app_release.dart';

void main() {
  AppVersion v(String text) => AppVersion.tryParse(text)!;

  Future<AppVersion?> latest(String body, [int status = 200]) => GitHubReleases(
    client: MockClient((_) async => http.Response(body, status)),
  ).latest();

  test('versions compare as numbers', () {
    expect(v('v0.10.0').isNewerThan(v('0.9.9')), isTrue);
    expect(v('1.0.0').isNewerThan(v('0.99.99')), isTrue);
    expect(v('0.8.0').isNewerThan(v('v0.8.0')), isFalse);
    expect(v('0.8.0').isNewerThan(v('0.8.1')), isFalse);
  });

  test('anything else than a version is refused', () {
    for (final bad in ['', 'v1', '1.2', '1.2.3-beta', '1.2.3/../x', ' 1.2.3']) {
      expect(AppVersion.tryParse(bad), isNull, reason: bad);
    }
  });

  test('the latest release is read, whatever goes wrong', () async {
    expect((await latest('{"tag_name":"v0.9.0"}')).toString(), '0.9.0');
    expect(await latest('{"tag_name":"../evil"}'), isNull);
    expect(await latest('{"tag_name":3}'), isNull);
    expect(await latest('[]'), isNull);
    expect(await latest('not json'), isNull);
    expect(await latest('{"tag_name":"v0.9.0"}', 403), isNull);
    expect(await latest('{"x":"${'a' * 600000}","tag_name":"v9.0.0"}'), isNull);
  });

  test('the link is the APK the release workflow publishes', () {
    expect(
      GitHubReleases().downloadOf(v('0.7.0')).toString(),
      'https://github.com/SotrellSeigneurDeLaFlammeExaltee/RevisionCours'
      '/releases/download/v0.7.0/Revizz-v0.7.0.apk',
    );
  });
}
