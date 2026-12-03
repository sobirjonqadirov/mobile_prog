import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https('randomuser.me', '/api/1.4/', {
      'seed': seed,
      'page': '$page',
      'results': '$results',
      'inc': 'name,location,email,login,dob,phone,id,picture,nat',
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });

    try {
      final json = await _get(uri);
      return PeoplePage.fromJson(json);
    } on TimeoutException {
      throw const ApiException('The request took too long. Please try again.');
    } on http.ClientException {
      throw const ApiException('Could not connect. Check your connection.');
    } on FormatException {
      throw const ApiException('The server returned unreadable data.');
    } on TypeError {
      throw const ApiException('The server returned unexpected person data.');
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw ApiException('The server returned status ${response.statusCode}.');
    }

    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    final error = json['error'];
    if (error is String) {
      throw ApiException(error);
    }

    return json;
  }

  void close() => _client.close();
}
