import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/temperature_point.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // Android emulator: 10.0.2.2, iOS simulator: localhost, real device: your host LAN IP.
  static const String _baseUrl = 'http://10.0.2.2:8000';

  Future<List<TemperaturePoint>> fetchSample() async {
    final uri = Uri.parse('$_baseUrl/api/temperatures/sample');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load sample data: ${response.body}');
    }

    return _parsePoints(response.body);
  }

  Future<List<TemperaturePoint>> uploadXml(
    Uint8List bytes,
    String filename,
  ) async {
    final uri = Uri.parse('$_baseUrl/api/temperatures/parse');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
        ),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      throw Exception('Upload failed: ${response.body}');
    }

    return _parsePoints(response.body);
  }

  List<TemperaturePoint> _parsePoints(String jsonBody) {
    final decoded = jsonDecode(jsonBody) as Map<String, dynamic>;
    final points = decoded['points'] as List<dynamic>;

    return points
        .map((raw) => TemperaturePoint.fromJson(raw as Map<String, dynamic>))
        .toList();
  }
}
