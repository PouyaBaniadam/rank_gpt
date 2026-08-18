import 'package:flutter/material.dart';

import '../models/rank_event.dart';
import '../services/sse_service.dart';

class SearchProvider extends ChangeNotifier {
  String _pipelineStage = 'idle';

  String get pipelineStage => _pipelineStage;
  bool _isSearching = false;
  bool _isEvaluating = false;
  String _statusMessage = 'Ready to search';
  String _currentStatus = 'idle';

  List<RankDocument> _currentDocuments = [];
  List<int> _highlightIndices = [];

  int _totalTokens = 0;
  double _totalCostUsd = 0.0;
  double _latencySeconds = 0.0;
  double? _ndcgScore;
  List<int> _judgeScores = [];

  int _currentWindow = 0;
  int _totalWindows = 0;
  double _progressPercentage = 0.0;

  int _windowSize = 6;
  int _stepSize = 3;
  String _modelName = 'gemini-2.5-flash-lite';
  String _judgeModelName = 'gemini-3.6-flash';

  bool _useTwoStage = false;
  String _secondaryModelName = 'gemini-3.6-flash';
  int _topKSecondary = 20;

  int? _lastHistoryId;
  List<dynamic> _historyList = [];
  List<dynamic> _availableModels = [];

  bool get isSearching => _isSearching;

  bool get isEvaluating => _isEvaluating;

  String get statusMessage => _statusMessage;

  String get currentStatus => _currentStatus;

  List<RankDocument> get currentDocuments => _currentDocuments;

  List<int> get highlightIndices => _highlightIndices;

  int get totalTokens => _totalTokens;

  double get totalCostUsd => _totalCostUsd;

  double get latencySeconds => _latencySeconds;

  double? get ndcgScore => _ndcgScore;

  List<int> get judgeScores => _judgeScores;

  int get currentWindow => _currentWindow;

  int get totalWindows => _totalWindows;

  double get progressPercentage => _progressPercentage;

  int get windowSize => _windowSize;

  int get stepSize => _stepSize;

  String get modelName => _modelName;

  String get judgeModelName => _judgeModelName;

  bool get useTwoStage => _useTwoStage;

  String get secondaryModelName => _secondaryModelName;

  int get topKSecondary => _topKSecondary;

  List<dynamic> get historyList => _historyList;

  List<dynamic> get availableModels => _availableModels;

  void updateConfig({
    int? windowSize,
    int? stepSize,
    String? modelName,
    String? judgeModelName,
    bool? useTwoStage,
    String? secondaryModelName,
    int? topKSecondary,
  }) {
    if (windowSize != null) _windowSize = windowSize;
    if (stepSize != null) _stepSize = stepSize;
    if (modelName != null) _modelName = modelName;
    if (judgeModelName != null) _judgeModelName = judgeModelName;
    if (useTwoStage != null) _useTwoStage = useTwoStage;
    if (secondaryModelName != null) _secondaryModelName = secondaryModelName;
    if (topKSecondary != null) _topKSecondary = topKSecondary;
    notifyListeners();
  }

  void resetToNewSearch() {
    SSEService.cancelSearch();
    _pipelineStage = 'idle';
    _isSearching = false;
    _isEvaluating = false;
    _statusMessage = 'Ready to search';
    _currentStatus = 'idle';
    _currentDocuments = [];
    _highlightIndices = [];
    _totalTokens = 0;
    _totalCostUsd = 0.0;
    _latencySeconds = 0.0;
    _ndcgScore = null;
    _judgeScores = [];
    _currentWindow = 0;
    _totalWindows = 0;
    _progressPercentage = 0.0;
    _lastHistoryId = null;
    notifyListeners();
  }

  void stopSearch() {
    SSEService.cancelSearch();
    _isSearching = false;
    _currentStatus = 'cancelled';
    _statusMessage = 'Search stopped by user.';
    _highlightIndices = [];
    notifyListeners();
  }

  Future<void> loadModels() async {
    _availableModels = await SSEService.fetchModels();
    notifyListeners();
  }

  Future<void> startSearch(String query, List<String> docs) async {
    _isSearching = true;
    _statusMessage = 'Initializing search...';
    _currentStatus = 'starting';
    _highlightIndices = [];
    _totalTokens = 0;
    _totalCostUsd = 0.0;
    _latencySeconds = 0.0;
    _ndcgScore = null;
    _judgeScores = [];
    _currentWindow = 0;
    _totalWindows = 0;
    _progressPercentage = 0.0;
    notifyListeners();

    final stream = SSEService.streamSearch(
      query: query,
      documents: docs,
      windowSize: _windowSize,
      stepSize: _stepSize,
      modelName: _modelName,
      secondaryModelName: _useTwoStage ? _secondaryModelName : null,
      topKSecondary: _useTwoStage ? _topKSecondary : 0,
    );

    await for (final event in stream) {
      if (event.containsKey('pipeline_stage')) {
        _pipelineStage = event['pipeline_stage'];
      }
      _currentStatus = event['status'] ?? '';
      _statusMessage = event['message'] ?? '';

      if (event.containsKey('progress')) {
        final progress = event['progress'];
        _currentWindow = progress['current_window'] ?? 0;
        _totalWindows = progress['total_windows'] ?? 0;
        _progressPercentage = (progress['percentage'] ?? 0.0).toDouble();
      }

      if (event.containsKey('highlight_indices')) {
        _highlightIndices = List<int>.from(event['highlight_indices']);
      } else {
        _highlightIndices = [];
      }

      if (event.containsKey('current_state')) {
        final list = event['current_state'] as List;
        final newDocs = list.map((item) => RankDocument.fromJson(item)).toList();

        if (_pipelineStage == 'rankgpt_phase2' && _currentDocuments.length > newDocs.length) {
          for (int i = 0; i < newDocs.length; i++) {
            _currentDocuments[i] = newDocs[i];
          }
        } else {
          _currentDocuments = newDocs;
        }
      }

      if (event.containsKey('final_state')) {
        final list = event['final_state'] as List;
        _currentDocuments = list.map((item) => RankDocument.fromJson(item)).toList();
      }

      if (event.containsKey('total_tokens_usage')) {
        final usage = event['total_tokens_usage'];
        _totalTokens = usage['total_tokens'] ?? 0;
        _totalCostUsd = (usage['cost_usd'] ?? 0.0).toDouble();
      }

      if (event.containsKey('latency_seconds')) {
        _latencySeconds = (event['latency_seconds'] ?? 0.0).toDouble();
      }

      notifyListeners();
    }

    _isSearching = false;
    _highlightIndices = [];
    notifyListeners();
    await loadHistory();
  }

  Future<void> loadHistory() async {
    _historyList = await SSEService.fetchHistory();
    if (_historyList.isNotEmpty && _lastHistoryId == null) {
      _lastHistoryId = _historyList.first['id'];
    }
    notifyListeners();
  }

  Future<void> deleteHistoryItem(int historyId) async {
    final success = await SSEService.deleteHistory(historyId);
    if (success) {
      if (_lastHistoryId == historyId) {
        resetToNewSearch();
      }
      await loadHistory();
    }
  }

  Future<void> loadHistorySnapshot(int historyId) async {
    final detail = await SSEService.fetchHistoryDetail(historyId);
    if (detail != null) {
      _lastHistoryId = historyId;
      _pipelineStage = 'rankgpt';
      _currentStatus = 'completed';
      _statusMessage = 'Snapshot loaded from history';

      final list = detail['rankgpt_results'] as List? ?? [];
      _currentDocuments = list.map((item) => RankDocument.fromJson(item)).toList();

      final usage = detail['tokens_usage'] ?? {};
      _totalTokens = usage['total_tokens'] ?? 0;
      _totalCostUsd = (usage['cost_usd'] ?? 0.0).toDouble();
      _latencySeconds = (detail['latency_seconds'] ?? 0.0).toDouble();

      _ndcgScore = detail['ndcg_score'] != null ? (detail['ndcg_score'] as num).toDouble() : null;
      _judgeScores = List<int>.from(detail['judge_scores'] ?? []);

      notifyListeners();
    }
  }

  Future<void> runJudgeEvaluation() async {
    if (_lastHistoryId == null) return;
    _isEvaluating = true;
    notifyListeners();

    final result = await SSEService.evaluateHistory(_lastHistoryId!, _judgeModelName);
    if (result != null) {
      _ndcgScore = (result['ndcg_score'] ?? 0.0).toDouble();
      if (result.containsKey('judge_scores')) {
        _judgeScores = List<int>.from(result['judge_scores']);
      }
      if (result.containsKey('tokens_usage')) {
        final usage = result['tokens_usage'];
        _totalTokens = usage['total_tokens'] ?? _totalTokens;
        _totalCostUsd = (usage['cost_usd'] ?? _totalCostUsd).toDouble();
      }
    }

    _isEvaluating = false;
    notifyListeners();
    await loadHistory();
  }
}
