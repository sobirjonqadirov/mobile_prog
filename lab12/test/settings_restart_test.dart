import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab12/data/people_api.dart';
import 'package:lab12/data/settings_store.dart';
import 'package:lab12/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a fresh app restores settings and reuses the refreshed seed', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SettingsStore(prefs).setSeed('first-session');
    final requests = <Uri>[];

    Future<void> launch() async {
      // Reload the mock backing store, then create fresh stores, Cubits and UI.
      await prefs.reload();
      final api = PeopleApi(
        client: MockClient((request) async {
          requests.add(request.url);
          final query = request.url.queryParameters;
          return http.Response(
            jsonEncode({
              'results': [],
              'info': {
                'seed': query['seed'],
                'page': int.parse(query['page']!),
              },
            }),
            200,
          );
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        RepositoryProvider<PeopleApi>.value(
          value: api,
          child: PeopleBookApp(settings: SettingsStore(prefs)),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await launch();
    await tap(find.byTooltip('Settings'));
    await tap(find.text('Dark mode'));
    await tap(find.widgetWithText(ChoiceChip, '10'));
    await tap(find.widgetWithText(FilterChip, 'US'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Trigger the same callback as a pull-to-refresh.
    final refresh = tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    await refresh;
    final seed = requests.last.queryParameters['seed']!;
    expect(seed, isNotEmpty);
    expect(seed, isNot('first-session'));

    await tap(find.text('Load more (0 shown)'));
    expect(requests.last.queryParameters, containsPair('page', '2'));
    expect(requests.last.queryParameters, containsPair('seed', seed));
    expect(requests.last.queryParameters, containsPair('results', '10'));
    expect(requests.last.queryParameters, containsPair('nat', 'us'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    requests.clear();
    await launch();

    final firstRequest = requests.first.queryParameters;
    expect(firstRequest['page'], '1');
    expect(firstRequest['seed'], seed);
    expect(firstRequest['results'], '10');
    expect(firstRequest['nat'], 'us');
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tap(find.byTooltip('Settings'));
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '10')).selected,
      isTrue,
    );
    expect(
      tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'US')).selected,
      isTrue,
    );

    await tap(find.text('Reset settings'));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    expect(requests.last.queryParameters['results'], '20');
    expect(requests.last.queryParameters.containsKey('nat'), isFalse);
  });
}
