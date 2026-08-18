import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class SSEService {
  static const String baseUrl = "https://rankgpt.axonhub.ir/api";
  static const String wsUrl = "wss://rankgpt.axonhub.ir/api";
  static WebSocketChannel? _activeChannel;

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static void cancelSearch() {
    _activeChannel?.sink.close();
    _activeChannel = null;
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
    final token = await _getToken();

    final wsUri = Uri.parse("$wsUrl/search/ws").replace(
      queryParameters: token != null ? {'token': token} : null,
    );

    try {
      _activeChannel = WebSocketChannel.connect(wsUri);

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

      _activeChannel!.sink.add(jsonEncode(bodyData));

      await for (final rawMessage in _activeChannel!.stream) {
        if (rawMessage is String && rawMessage.isNotEmpty) {
          try {
            final Map<String, dynamic> data = jsonDecode(rawMessage);
            yield data;
          } catch (e) {}
        }
      }
    } catch (e) {
      yield {"status": "cancelled", "message": "WebSocket disconnected or search stopped."};
    } finally {
      _activeChannel?.sink.close();
      _activeChannel = null;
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
