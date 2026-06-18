import 'package:dio/dio.dart';

import '../models/report.dart';

class ApiService {
  ApiService._privateConstructor();
  static final ApiService instance = ApiService._privateConstructor();

  final Dio dio = Dio();

  Future<List<ReportItem>> fetchRemoteReports() async {
    final response = await dio.get(
      'https://api.spaceflightnewsapi.net/v4/articles',
      queryParameters: {'limit': 6},
    );

    if (response.statusCode != 200) {
      throw Exception('Error fetching remote data: ${response.statusCode}');
    }

    final responseBody = response.data as Map<String, dynamic>;
    final rawResults = responseBody['results'];
    if (rawResults is! List<dynamic>) {
      throw Exception('Unexpected remote response format');
    }

    final reports = <ReportItem>[];
    for (final raw in rawResults) {
      final map = raw as Map<String, dynamic>;
      final report = await parseRemoteJson(map);
      reports.add(report);
    }

    return reports;
  }

  Future<ReportItem> parseRemoteJson(Map<String, dynamic> rawJson) async {
    final title = rawJson['title']?.toString() ?? 'Sin título';
    final summaryText = rawJson['summary']?.toString() ?? rawJson['newsSite']?.toString() ?? 'Contenido no disponible';
    final source = rawJson['newsSite']?.toString() ?? 'API Externa';

    final parsed = _smartParse(
      title: title,
      body: rawJson['summary']?.toString() ?? rawJson['title']?.toString() ?? '',
      source: source,
    );

    return ReportItem(
      title: parsed['title'] ?? title,
      summary: parsed['summary'] ?? summaryText,
      source: source,
      synced: false,
      createdAt: DateTime.now(),
    );
  }

  Map<String, String> _smartParse({
    required String title,
    required String body,
    required String source,
  }) {
    final text = '${title.trim()}\n\n${body.trim()}';
    final summary = text.length > 240 ? '${text.substring(0, 240)}...' : text;
    return {
      'title': title,
      'summary': summary,
    };
  }
}
