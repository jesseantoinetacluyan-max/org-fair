import 'package:http/http.dart' as http;

import '../../models/fair_event.dart';
import '../event_source.dart';

/// Sanity (hosted headless CMS), HTTP Query API with GROQ.
///
/// Schema type in your Studio: name 'fairEvent', fields title (string),
/// orgId (string), startsAt (datetime), venue (string),
/// description (text), cancelled (boolean).
class SanityEventSource implements EventSource {
  SanityEventSource(
    this.client, {
    required this.projectId,
    this.dataset = 'production',
    this.token = '',
  });

  final http.Client client;
  final String projectId;
  final String dataset;
  final String token;

  static const query =
      '*[_type == "fairEvent"] | order(startsAt asc) '
      '{_id, title, orgId, startsAt, venue, description, cancelled}';

  @override
  String get name => 'Sanity';

  @override
  Future<List<FairEvent>> fetchEvents() async {
    if (projectId.trim().isEmpty) {
      throw const CmsException('Sanity project ID is missing. Check cms.json.');
    }
    if (dataset.trim().isEmpty) {
      throw const CmsException('Sanity dataset is missing. Check cms.json.');
    }

    final uri = Uri.https(
      '$projectId.apicdn.sanity.io',
      '/v2025-02-19/data/query/$dataset',
      {'query': query},
    );
    final headers = <String, String>{};
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    // EXPLAIN E3: Open one of the other two CMS files and compare. Which
    // lines differ, and which are the same? Why is the parsing the part
    // that changes most from one CMS to another?
    final json = await getJson(client, uri, cms: name, headers: headers);
    if (json is! Map<String, dynamic>) {
      throw const CmsException('Sanity returned an unexpected JSON response.');
    }
    final result = json['result'];
    if (result is! List) {
      throw const CmsException('Sanity response did not contain an event list.');
    }

    try {
      return result.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('An event entry was not an object.');
        }
        final id = item['_id'] as String? ?? '';
        final title = item['title'] as String? ?? '';
        final orgId = item['orgId'] as String? ?? '';
        final startsAt = item['startsAt'] as String? ?? '';
        final venue = item['venue'] as String? ?? '';
        if (id.isEmpty || title.isEmpty || orgId.isEmpty || startsAt.isEmpty) {
          throw const FormatException('An event is missing a required field.');
        }
        return FairEvent(
          id: id,
          orgId: orgId,
          title: title,
          startsAt: DateTime.parse(startsAt),
          venue: venue,
          description: item['description'] as String? ?? '',
          cancelled: item['cancelled'] as bool? ?? false,
        );
      }).toList(growable: false);
    } on TypeError catch (error) {
      throw CmsException('Sanity event fields have an unexpected type: $error');
    } on FormatException catch (error) {
      throw CmsException('Sanity event data is incomplete or invalid: $error');
    }
  }
}
