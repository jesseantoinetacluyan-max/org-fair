import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:org_fair/data/cms/sanity_source.dart';

final sanityAnswer = jsonEncode({
  'query': '*[_type == "fairEvent"]',
  'result': [
    {
      '_id': 'fairEvent-k7f2a9',
      'title': 'Hour of Code',
      'orgId': 'csc',
      'startsAt': '2026-11-08T05:00:00.000Z',
      'venue': 'WVSU Gym',
      'description': 'No experience needed.',
      'cancelled': false,
    },
    {
      '_id': 'fairEvent-p3m8q1',
      'title': 'Photo Walk',
      'orgId': 'pixel',
      'startsAt': '2026-11-09T22:00:00.000Z',
      'venue': 'Calle Real',
      'description': null,
      'cancelled': true,
    },
    {
      '_id': 'fairEvent-z9r2t5',
      'title': 'Open Jam',
      'orgId': 'tunog',
      'startsAt': '2026-11-14T09:00:00.000Z',
      'venue': 'WVSU Quadrangle',
      'description': null,
      'cancelled': null,
    },
  ],
  'ms': 4,
});

void main() {
  test('Sanity request uses project, dataset and GROQ query', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response(sanityAnswer, 200);
    });

    await SanityEventSource(
      client,
      projectId: 'zp7mbokg',
      dataset: 'production',
    ).fetchEvents();

    expect(sent.method, 'GET');
    expect(sent.url.host, 'zp7mbokg.apicdn.sanity.io');
    expect(sent.url.path, '/v2025-02-19/data/query/production');
    expect(sent.url.queryParameters['query'], SanityEventSource.query);
    expect(sent.headers.containsKey('Authorization'), isFalse);
  });

  test('Sanity JSON becomes FairEvent objects and nulls get defaults', () async {
    final client = MockClient(
      (request) async => http.Response(sanityAnswer, 200),
    );
    final events = await SanityEventSource(
      client,
      projectId: 'zp7mbokg',
    ).fetchEvents();

    expect(events, hasLength(3));
    expect(events.first.id, 'fairEvent-k7f2a9');
    expect(events.first.orgId, 'csc');
    expect(events.first.title, 'Hour of Code');
    expect(events.first.startsAt, DateTime.utc(2026, 11, 8, 5));
    expect(events.first.venue, 'WVSU Gym');
    expect(events.first.description, 'No experience needed.');
    expect(events.first.cancelled, isFalse);
    expect(events[1].cancelled, isTrue);
    expect(events[1].description, '');
    expect(events[2].cancelled, isFalse);
  });

  test('optional read token is added only when supplied', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response(sanityAnswer, 200);
    });

    await SanityEventSource(
      client,
      projectId: 'zp7mbokg',
      token: 'read-only-example',
    ).fetchEvents();

    expect(sent.headers['Authorization'], 'Bearer read-only-example');
  });
}
