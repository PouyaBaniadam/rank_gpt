import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SSEService {
  static const String baseUrl = "https://rankgpt.axonhub.ir/api";
  static http.Client? _activeClient;

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static void cancelSearch() {
    _activeClient?.close();
    _activeClient = null;
  }

  static Stream<Map<String, dynamic>> streamSearch({
    required String query,
    required List<String> documents,
    int windowSize = 20,
    int stepSize = 10,
    String modelName = "gemma-4-31b-it",
    String? secondaryModelName,
    int topKSecondary = 0,
  }) async* {
    _activeClient = http.Client();
    final token = await _getToken();

    final uri = Uri.parse("$baseUrl/search/stream").replace(
      queryParameters: token != null ? {'token': token} : null,
    );

    final request = http.Request("POST", uri);
    request.headers['Content-Type'] = 'application/json';
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final Map<String, dynamic> bodyData = {
      "query": query,
      "documents": documents,
      "top_k_bm25": documents.length,
      "window_size": windowSize,
      "step_size": stepSize,
      "model_name": modelName,
      "top_k_secondary": topKSecondary,
    };

    if (secondaryModelName != null) {
      bodyData["secondary_model_name"] = secondaryModelName;
    }

    request.body = jsonEncode(bodyData);

    try {
      final response = await _activeClient!.send(request);

      if (response.statusCode != 200) {
        yield {
          "status": "error",
          "message": "Server error: ${response.statusCode}",
        };
        return;
      }

      final streamLines = response.stream.transform(utf8.decoder).transform(const LineSplitter());

      await for (final line in streamLines) {
        if (line.startsWith("data: ")) {
          final jsonStr = line.replaceFirst("data: ", "").trim();
          if (jsonStr.isNotEmpty) {
            try {
              final Map<String, dynamic> data = jsonDecode(jsonStr);
              yield data;
            } catch (e) {}
          }
        }
      }
    } catch (e) {
      yield {"status": "cancelled", "message": "Search stopped by user."};
    } finally {
      _activeClient?.close();
      _activeClient = null;
    }
  }

  static Future<List<dynamic>> fetchHistory() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/history"),
        headers: token != null ? {'Authorization': 'Bearer $token'} : {},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["history"] ?? [];
      }
    } catch (e) {}
    return [];
  }

  static Future<bool> deleteHistory(int historyId) async {
    try {
      final token = await _getToken();
      final response = await http.delete(
        Uri.parse("$baseUrl/history/$historyId"),
        headers: token != null ? {'Authorization': 'Bearer $token'} : {},
      );
      return response.statusCode == 200;
    } catch (e) {}
    return false;
  }

  static Future<Map<String, dynamic>?> evaluateHistory(
    int historyId,
    String judgeModel,
  ) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse("$baseUrl/evaluate/$historyId"),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({"judge_model_name": judgeModel}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {}
    return null;
  }

  static Future<List<dynamic>> fetchModels() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/models"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["models"] ?? [];
      }
    } catch (e) {}
    return [];
  }

  static Future<Map<String, dynamic>?> fetchHistoryDetail(int historyId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/history/$historyId"),
        headers: token != null ? {'Authorization': 'Bearer $token'} : {},
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {}
    return null;
  }
}
