import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab12/data/people_api.dart';
import 'package:lab12/data/settings_store.dart';
import 'package:lab12/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Retry keeps the seed and displays the recovered list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsStore(await SharedPreferences.getInstance());
    await settings.setSeed('lab12');
    final seeds = <String?>[];
    final api = PeopleApi(
      client: MockClient((request) async {
        seeds.add(request.url.queryParameters['seed']);
        if (seeds.length == 1) {
          return http.Response('{"error":"Try later"}', 200);
        }
        return http.Response(
          '{"results":[],"info":{"seed":"lab12","page":1}}',
          200,
        );
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(
      RepositoryProvider<PeopleApi>.value(
        value: api,
        child: PeopleBookApp(settings: settings),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try later'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(seeds, ['lab12', 'lab12']);
    expect(find.text('Load more (0 shown)'), findsOneWidget);
  });
}
