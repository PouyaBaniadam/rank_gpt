import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/preset_model_data.dart';
import '../providers/auth_provider.dart';
import '../providers/search_provider.dart';
import '../utils/pdf_helper.dart';
import 'auth_screen.dart';
import 'dot_fields.dart';
import 'timeline_shader_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _queryController = TextEditingController(
    text: "What are the best AI and deep learning solutions for medical diagnosis?",
  );

  List<String> _userDocs = [
    "Deep learning and CNN algorithms analyze MRI images with high accuracy for early tumor detection.",
    "Genomic AI models analyze patient genetic profiles to predict cancer risks years before onset.",
    "Surgical robots perform complex surgeries with millimeter precision in hospitals.",
    "Machine learning accelerates drug discovery and therapeutic molecule formulations.",
    "Customer service AI chatbots like ChatGPT are used in e-commerce stores.",
    "Healthy diet and daily exercise are key factors for maintaining cardiovascular health.",
    "Quantum computers challenge modern cryptocurrency encryption standards.",
    "Neural networks analyze CT scans for rapid stroke detection in emergency rooms.",
    "The discovery of penicillin in 1928 revolutionized modern clinical medicine.",
    "Predictive AI systems estimate critical ICU patient mortality risks in real time.",
    "Pandas library tutorials in Python help developers manipulate structured tabular data.",
    "Telemedicine devices monitor patient vital signs remotely from home.",
  ];

  DateTime _lastBannerTime = DateTime.now().subtract(const Duration(seconds: 5));

  void _showTopBanner(BuildContext context, String message, {bool isError = false}) {
    final now = DateTime.now();
    if (now.difference(_lastBannerTime).inMilliseconds < 1500) {
      return;
    }
    _lastBannerTime = now;

    final overlay = Overlay.of(context, rootOverlay: true);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: 50,
        left: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isError ? const Color(0xFF2D1619) : AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isError ? Colors.redAccent : AppTheme.emeraldAccent,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                message,
                style: TextStyle(
                  color: isError ? Colors.redAccent : AppTheme.emeraldAccent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 3000), () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SearchProvider>();
      provider.loadHistory();
      provider.loadModels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Column(
        children: [
          const CustomTitleBar(title: 'RankGPT - Doc implementation'),
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DotField(
                    dotRadius: 2.0,
                    dotSpacing: 22.0,
                    bulgeStrength: 25.0,
                    glowRadius: 0.0,
                    gradientFrom: AppTheme.primaryAccent,
                    gradientTo: Color(0xFFA855F7),
                    glowColor: AppTheme.primaryAccent,
                  ),
                ),
                SafeArea(
                  top: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 900;
                      if (isNarrow) {
                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              _buildLeftTimelineControlPanel(provider, auth, isNarrow: true),
                              const SizedBox(height: 16),
                              _buildLiveExplainerBanner(provider),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 500,
                                child: _buildRightDocumentMatrixCanvas(provider),
                              ),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 380,
                              child:
                                  _buildLeftTimelineControlPanel(provider, auth, isNarrow: false),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                children: [
                                  _buildLiveExplainerBanner(provider),
                                  const SizedBox(height: 16),
                                  Expanded(child: _buildRightDocumentMatrixCanvas(provider)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveExplainerBanner(SearchProvider provider) {
    String explanation = "System Idle. Enter query and click 'Start Search' to initiate.";
    IconData icon = Icons.info_outline;
    Color color = AppTheme.primaryAccent;

    if (provider.pipelineStage == 'bm25' && provider.currentStatus == 'completed') {
      explanation = "Phase 1 Complete: BM25 keyword matching filtered the top candidate passages.";
      icon = Icons.filter_alt;
    } else if (provider.pipelineStage == 'rankgpt' || provider.pipelineStage == 'rankgpt_phase2') {
      if (provider.currentStatus == 'completed') {
        explanation =
            "Phase 2 Complete: Final passage ordering generated. Click 'Run LLM Judge' to evaluate.";
        icon = Icons.check_circle_outline;
        color = AppTheme.emeraldAccent;
      } else {
        explanation = provider.pipelineStage == 'rankgpt_phase2'
            ? "Phase 2 (Deep): Secondary LLM is performing fine-grained re-ranking."
            : "Phase 2 Active: RankGPT is using listwise neural attention to re-rank passages.";
        icon = Icons.view_sidebar;
        color = AppTheme.primaryAccent;
      }
    }

    if (provider.isEvaluating) {
      explanation =
          "Phase 3 Active: LLM Judge is evaluating passage relevance (0-2) and calculating nDCG@10.";
      icon = Icons.gavel;
      color = Colors.amber;
    } else if (provider.ndcgScore != null) {
      explanation =
          "Phase 3 Complete: Quality benchmark score (nDCG@10: ${provider.ndcgScore!.toStringAsFixed(2)}) calculated successfully!";
      icon = Icons.verified;
      color = AppTheme.emeraldAccent;
    }

    return AppTheme.buildBlurCard(
      opacity: 0.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                explanation,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 22),
              tooltip: "Read Original Research Paper",
              onPressed: () => _downloadAndOpenPaperPdf(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftTimelineControlPanel(
    SearchProvider provider,
    AuthProvider auth, {
    required bool isNarrow,
  }) {
    return AppTheme.buildBlurCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool canExpand = !isNarrow && constraints.maxHeight > 600;

            final List<Widget> children = [
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/logo.svg',
                    height: 75,
                    colorFilter: const ColorFilter.mode(
                      AppTheme.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: AppTheme.emeraldAccent,
                      size: 22,
                    ),
                    tooltip: "New Search Session",
                    onPressed: () {
                      provider.resetToNewSearch();
                      _queryController.clear();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
                    tooltip: "Sign Out (${auth.username})",
                    onPressed: () => auth.logout(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _queryController,
                maxLines: 4,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13.5),
                decoration: const InputDecoration(
                  hintText: "Enter search query...",
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            provider.isSearching ? Colors.redAccent : AppTheme.primaryAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                      ),
                      onPressed: provider.isSearching
                          ? () => provider.stopSearch()
                          : () => provider.startSearch(_queryController.text, _userDocs),
                      icon: provider.isSearching
                          ? const Icon(Icons.stop, size: 19, color: Colors.white)
                          : const Icon(Icons.play_arrow, size: 19, color: Colors.white),
                      label: Text(
                        provider.isSearching ? "Stop Search" : "Start Search",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.history, color: AppTheme.emeraldAccent, size: 24),
                    tooltip: "Search history",
                    onPressed: () async {
                      await provider.loadHistory();
                      if (context.mounted) {
                        _showHistorySheet(context);
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.upload_file, color: AppTheme.textSecondary, size: 24),
                    tooltip: "Handle documents",
                    onPressed: () => _showDocumentUploadDialog(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune, color: AppTheme.textSecondary, size: 24),
                    tooltip: "Settings",
                    onPressed: () => _showConfigSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "Timelines",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              if (canExpand)
                Expanded(
                  child: _buildConnectedTimeline(provider, isExpanded: true),
                )
              else
                SizedBox(
                  height: 260,
                  child: _buildConnectedTimeline(provider, isExpanded: false),
                ),
              const SizedBox(height: 16),
              _buildLinearProgressChart(provider),
              const SizedBox(height: 16),
              _buildStatsFooter(provider),
            ];

            if (canExpand) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              );
            } else {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              );
            }
          },
        ),
      ),
    );
  }

  double _calculateOverallProgress(SearchProvider provider) {
    if (provider.ndcgScore != null) return 1.0;
    if (provider.pipelineStage == 'rankgpt' || provider.pipelineStage == 'rankgpt_phase2') {
      if (provider.currentStatus == 'completed') return 0.85;
      return 0.25 + (provider.progressPercentage / 100.0) * 0.60;
    }
    if (provider.pipelineStage == 'bm25' && provider.currentStatus == 'completed') return 0.25;
    return 0.0;
  }

  Widget _buildConnectedTimeline(SearchProvider provider, {bool isExpanded = true}) {
    bool isCancelled = provider.currentStatus == 'cancelled';

    double line1Fill = 0.0;
    bool line1Done = false;
    bool line1Cancelled = false;

    if (provider.pipelineStage == 'bm25' && provider.currentStatus == 'completed') {
      line1Fill = 1.0;
      line1Done = true;
    } else if (provider.pipelineStage == 'rankgpt' ||
        provider.pipelineStage == 'rankgpt_phase2' ||
        provider.ndcgScore != null) {
      line1Fill = 1.0;
      line1Done = true;
    } else if (provider.pipelineStage == 'bm25' && isCancelled) {
      line1Fill = 0.5;
      line1Cancelled = true;
    }

    double line2Fill = 0.0;
    bool line2Done = false;
    bool line2Cancelled = false;

    if (provider.pipelineStage == 'rankgpt' || provider.pipelineStage == 'rankgpt_phase2') {
      if (provider.currentStatus == 'completed') {
        line2Fill = 1.0;
        line2Done = true;
      } else if (isCancelled) {
        line2Fill = (provider.progressPercentage / 100.0);
        line2Cancelled = true;
      } else {
        line2Fill = (provider.progressPercentage / 100.0);
      }
    } else if (provider.ndcgScore != null) {
      line2Fill = 1.0;
      line2Done = true;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepRow(
          title: "BM25 Retrieval",
          subtitle: "First-stage candidate selection",
          isDone: line1Done,
          isActive: provider.pipelineStage == 'bm25' && !isCancelled,
        ),
        if (isExpanded)
          Expanded(
            child: _buildConnectorSegment(
              fill: line1Fill,
              isDone: line1Done,
              isCancelled: line1Cancelled,
            ),
          )
        else
          SizedBox(
            height: 42,
            child: _buildConnectorSegment(
              fill: line1Fill,
              isDone: line1Done,
              isCancelled: line1Cancelled,
            ),
          ),
        _buildStepRow(
          title: provider.useTwoStage ? "RankGPT (Two-Stage)" : "RankGPT Sliding Window",
          subtitle: isCancelled
              ? "Stopped at window ${provider.currentWindow}"
              : provider.isSearching
                  ? "Window ${provider.currentWindow} of ${provider.totalWindows}"
                  : "Neural listwise re-ranking",
          isDone: line2Done,
          isActive:
              (provider.pipelineStage == 'rankgpt' || provider.pipelineStage == 'rankgpt_phase2') &&
                  !line2Done &&
                  !isCancelled,
        ),
        if (isExpanded)
          Expanded(
            child: _buildConnectorSegment(
              fill: line2Fill,
              isDone: line2Done,
              isCancelled: line2Cancelled,
            ),
          )
        else
          SizedBox(
            height: 42,
            child: _buildConnectorSegment(
              fill: line2Fill,
              isDone: line2Done,
              isCancelled: line2Cancelled,
            ),
          ),
        _buildStepRow(
          title: "LLM Judge Evaluation",
          subtitle: provider.ndcgScore != null
              ? "nDCG@10: ${provider.ndcgScore!.toStringAsFixed(2)}"
              : "Quality benchmark",
          isDone: provider.ndcgScore != null,
          isActive: provider.isEvaluating,
        ),
      ],
    );
  }

  Widget _buildConnectorSegment({
    required double fill,
    required bool isDone,
    bool isCancelled = false,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Center(
            child: ShaderTimelineSegment(fill: fill, isDone: isDone, isCancelled: isCancelled),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(child: SizedBox()),
      ],
    );
  }

  Widget _buildStepRow({
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isDone,
  }) {
    final color = isDone
        ? AppTheme.emeraldAccent
        : isActive
            ? AppTheme.primaryAccent
            : AppTheme.textSecondary;
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Center(
            child: Icon(
              isDone
                  ? Icons.check_circle
                  : isActive
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
              color: color,
              size: 26,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLinearProgressChart(SearchProvider provider) {
    double progress = _calculateOverallProgress(provider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Completion percentage",
              style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
            ),
            Text(
              "${(progress * 100).toInt()}%",
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: AppTheme.backgroundColor,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress == 1.0 ? AppTheme.emeraldAccent : AppTheme.primaryAccent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsFooter(SearchProvider provider) {
    return AppTheme.buildBlurCard(
      opacity: 0.3,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Execution Time:",
                  style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
                ),
                Text(
                  "${provider.latencySeconds.toStringAsFixed(2)}s",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Tokens:",
                  style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
                ),
                Text(
                  "${provider.totalTokens}",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Estimated Cost:",
                  style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
                ),
                Text(
                  "\$${provider.totalCostUsd.toStringAsFixed(6)}",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.emeraldAccent,
                  ),
                ),
              ],
            ),
            if (provider.currentDocuments.isNotEmpty &&
                !provider.isSearching &&
                provider.ndcgScore == null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emeraldAccent,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  onPressed: provider.isEvaluating ? null : () => provider.runJudgeEvaluation(),
                  icon: provider.isEvaluating
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.gavel, size: 17, color: Colors.white),
                  label: Text(
                    provider.isEvaluating ? "Evaluating..." : "Run LLM Judge",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRightDocumentMatrixCanvas(SearchProvider provider) {
    if (provider.currentDocuments.isEmpty) {
      return AppTheme.buildBlurCard(
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.dashboard_customize, size: 48, color: AppTheme.textSecondary),
              SizedBox(height: 12),
              Text(
                "Document Canvas Empty",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "Enter query and click 'Start Search' to begin",
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return AppTheme.buildBlurCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisExtent: 130,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemCount: provider.currentDocuments.length,
          itemBuilder: (context, index) {
            final doc = provider.currentDocuments[index];
            final isHighlighted = provider.highlightIndices.contains(index);
            final judgeScore =
                provider.judgeScores.length > index ? provider.judgeScores[index] : null;

            final bool isDimmedInPhase2 = (provider.pipelineStage == 'rankgpt_phase2' &&
                provider.currentStatus != 'completed' &&
                index >= provider.topKSecondary);

            return Opacity(
              opacity: isDimmedInPhase2 ? 0.35 : 1.0,
              child: GestureDetector(
                key: ValueKey('doc_${doc.originalIndex}'),
                onTap: () =>
                    _showDocumentDetailDialog(context, doc.text, index + 1, doc.originalIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppTheme.primaryAccent.withValues(alpha: 0.18)
                        : AppTheme.backgroundColor.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isHighlighted ? AppTheme.primaryAccent : AppTheme.cardBorderColor,
                      width: isHighlighted ? 2.0 : 1.0,
                    ),
                    boxShadow: isHighlighted
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryAccent.withValues(alpha: 0.25),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "#${index + 1}",
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            if (judgeScore != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: judgeScore == 2
                                      ? AppTheme.emeraldAccent.withValues(alpha: 0.2)
                                      : judgeScore == 1
                                          ? Colors.amber.withValues(alpha: 0.2)
                                          : Colors.red.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  "Score $judgeScore",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: judgeScore == 2
                                        ? AppTheme.emeraldAccent
                                        : judgeScore == 1
                                            ? Colors.amber
                                            : Colors.red,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            doc.text,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
                  .animate(key: ValueKey('anim_${doc.originalIndex}_$index'))
                  .fadeIn(duration: 320.ms, curve: Curves.easeOut)
                  .scale(
                    begin: const Offset(0.88, 0.88),
                    end: const Offset(1, 1),
                    duration: 380.ms,
                    curve: Curves.easeOutBack,
                  )
                  .moveY(begin: 18, end: 0, duration: 380.ms, curve: Curves.easeOutCubic),
            );
          },
        ),
      ),
    );
  }

  void _showDocumentDetailDialog(
    BuildContext context,
    String text,
    int currentRank,
    int origIndex,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          width: 500,
          child: AppTheme.buildBlurCard(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Rank #$currentRank (BM25 Orig: #$origIndex)",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryAccent,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.textSecondary, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    text,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDocumentUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            List<TextEditingController> docControllers =
                _userDocs.map((doc) => TextEditingController(text: doc)).toList();
            TextEditingController bulkController =
                TextEditingController(text: _userDocs.join("\n"));

            return Dialog(
              backgroundColor: Colors.transparent,
              child: SizedBox(
                width: 650,
                height: 550,
                child: AppTheme.buildBlurCard(
                  child: DefaultTabController(
                    length: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Document Knowledge Base",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: AppTheme.textSecondary,
                                  size: 20,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const TabBar(
                            indicatorColor: AppTheme.primaryAccent,
                            labelColor: AppTheme.primaryAccent,
                            unselectedLabelColor: AppTheme.textSecondary,
                            tabs: [
                              Tab(icon: Icon(Icons.style, size: 18), text: "Cards"),
                              Tab(icon: Icon(Icons.format_align_left, size: 18), text: "Bulk"),
                              Tab(icon: Icon(Icons.folder_special, size: 18), text: "Presets"),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: TabBarView(
                              children: [
                                Column(
                                  children: [
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: docControllers.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 10,
                                              right: 10,
                                              left: 10,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 12,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppTheme.cardColor,
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    "#${index + 1}",
                                                    style: const TextStyle(
                                                      color: AppTheme.primaryAccent,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: TextField(
                                                    controller: docControllers[index],
                                                    style: const TextStyle(
                                                      color: AppTheme.textPrimary,
                                                      fontSize: 12,
                                                    ),
                                                    decoration: const InputDecoration(
                                                      hintText: "Enter passage text...",
                                                      contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 10,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.redAccent,
                                                    size: 20,
                                                  ),
                                                  onPressed: () => setDialogState(
                                                    () => _userDocs.removeAt(index),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.cardColor,
                                        side: const BorderSide(color: AppTheme.primaryAccent),
                                      ),
                                      onPressed: () => setDialogState(
                                        () => _userDocs.add("New passage text..."),
                                      ),
                                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                                      label: const Text(
                                        "Add New Card",
                                        style: TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    const Text(
                                      "Paste passages below (one per line):",
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: bulkController,
                                        maxLines: 12,
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 12,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: "Paste passages here...",
                                        ),
                                        onChanged: (val) => _userDocs = val
                                            .split("\n")
                                            .where((line) => line.trim().isNotEmpty)
                                            .toList(),
                                      ),
                                    ),
                                  ],
                                ),
                                ListView.builder(
                                  itemCount: AppPresets.list.length,
                                  itemBuilder: (context, index) {
                                    final preset = AppPresets.list[index];
                                    return _buildPresetTile(
                                      preset.title,
                                      preset.subtitle,
                                      () {
                                        String matchingQuery = _queryController.text;

                                        if (preset.title.contains("Medical")) {
                                          matchingQuery =
                                              "What are the best AI techniques for MRI stroke and tumor detection?";
                                        } else if (preset.title.contains("Financial")) {
                                          matchingQuery =
                                              "How does quantum computing and blockchain impact financial security?";
                                        } else if (preset.title.contains("Software") ||
                                            preset.title.contains("Engineering")) {
                                          matchingQuery =
                                              "What are the best courses and tools for Java and Python developers?";
                                        } else if (preset.title.contains("Renewable") ||
                                            preset.title.contains("Energy")) {
                                          matchingQuery =
                                              "What are the most efficient clean energy technologies for the electrical grid?";
                                        } else if (preset.title.contains("Space")) {
                                          matchingQuery =
                                              "How are space telescopes and rovers used to explore Mars and the universe?";
                                        } else if (preset.title.contains("Cybersecurity") ||
                                            preset.title.contains("Cyber")) {
                                          matchingQuery =
                                              "What are the most effective zero trust and threat detection strategies for network defense?";
                                        } else if (preset.title.contains("Quantum")) {
                                          matchingQuery =
                                              "How do qubits and quantum error correction algorithms advance quantum computing?";
                                        } else if (preset.title.contains("Robotics")) {
                                          matchingQuery =
                                              "How do SLAM and inverse kinematics enable autonomous mobile robots?";
                                        } else if (preset.title.contains("Autonomous") ||
                                            preset.title.contains("Mobility")) {
                                          matchingQuery =
                                              "How do LiDAR sensors and computer vision enable autonomous driving perception?";
                                        } else if (preset.title.contains("Agritech") ||
                                            preset.title.contains("Farming")) {
                                          matchingQuery =
                                              "How do multispectral drones and precision irrigation optimize crop yield in agriculture?";
                                        }

                                        setState(() {
                                          _userDocs = List.from(preset.documents);
                                          _queryController.text = matchingQuery;
                                        });
                                        Navigator.pop(context);
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.emeraldAccent,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _userDocs = docControllers
                                        .map((c) => c.text)
                                        .where((t) => t.trim().isNotEmpty)
                                        .toList(),
                                  );
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  "Apply Knowledge Base",
                                  style: TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPresetTile(String title, String subtitle, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        title: Text(
          title,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
        trailing: const Icon(Icons.download, color: AppTheme.primaryAccent, size: 20),
        onTap: onTap,
      ),
    );
  }

  void _showHistorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Consumer<SearchProvider>(
        builder: (context, provider, child) {
          return AppTheme.buildBlurCard(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                height: 450,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Search History & Snapshots",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Click any past search to restore its full state.",
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: provider.historyList.isEmpty
                          ? const Center(
                              child: Text(
                                "No history recorded yet.",
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            )
                          : ListView.builder(
                              itemCount: provider.historyList.length,
                              itemBuilder: (context, index) {
                                final item = provider.historyList[index];
                                final historyId = item['id'] as int;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                      title: Text(
                                        item['query'],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        "Model: ${item['model_name']} | Time: ${item['latency_seconds'] ?? 0}s",
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (item['ndcg_score'] != null)
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    AppTheme.emeraldAccent.withValues(alpha: 0.2),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                "nDCG: ${(item['ndcg_score'] as num).toStringAsFixed(2)}",
                                                style: const TextStyle(
                                                  color: AppTheme.emeraldAccent,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          const SizedBox(width: 4),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.redAccent,
                                              size: 20,
                                            ),
                                            tooltip: "Delete History Item",
                                            onPressed: () => provider.deleteHistoryItem(historyId),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.restore,
                                              color: AppTheme.primaryAccent,
                                              size: 20,
                                            ),
                                            tooltip: "Restore State",
                                            onPressed: () {
                                              _queryController.text = item['query'];
                                              provider.loadHistorySnapshot(historyId);
                                              Navigator.pop(context);
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showConfigSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Consumer<SearchProvider>(
        builder: (context, provider, child) {
          final models = provider.availableModels.isNotEmpty
              ? provider.availableModels
              : [
                  {
                    "id": "gemini-2.5-flash-lite",
                    "name": "Gemini 2.5 Flash Lite",
                    "input_price_per_1k": 0.003,
                    "output_price_per_1k": 0.015,
                    "thinking": true,
                    "note": "Lightweight"
                  },
                  {
                    "id": "gemini-2.5-flash",
                    "name": "Gemini 2.5 Flash",
                    "input_price_per_1k": 0.008,
                    "output_price_per_1k": 0.035,
                    "thinking": true,
                    "note": "Stable and well-known"
                  },
                  {
                    "id": "gemini-3.1-flash-lite",
                    "name": "Gemini 3.1 Flash Lite",
                    "input_price_per_1k": 0.004,
                    "output_price_per_1k": 0.020,
                    "thinking": true,
                    "note": "Lightweight and high volume"
                  },
                  {
                    "id": "gemini-3.5-flash-lite",
                    "name": "Gemini 3.5 Flash Lite",
                    "input_price_per_1k": 0.005,
                    "output_price_per_1k": 0.025,
                    "thinking": true,
                    "note": "Fast and cheap"
                  },
                  {
                    "id": "gemini-3.5-flash",
                    "name": "Gemini 3.5 Flash",
                    "input_price_per_1k": 0.012,
                    "output_price_per_1k": 0.060,
                    "thinking": true,
                    "note": "Strong and stable"
                  },
                  {
                    "id": "gemini-3.6-flash",
                    "name": "Gemini 3.6 Flash",
                    "input_price_per_1k": 0.015,
                    "output_price_per_1k": 0.075,
                    "thinking": true,
                    "note": "Best current choice"
                  },
                  {
                    "id": "gemma-4-31b-it",
                    "name": "Gemma 4 31B",
                    "input_price_per_1k": 0.002,
                    "output_price_per_1k": 0.008,
                    "thinking": false,
                    "note": "Very cheap and strong"
                  },
                  {
                    "id": "gemma-4-26b-a4b-it",
                    "name": "Gemma 4 26B",
                    "input_price_per_1k": 0.001,
                    "output_price_per_1k": 0.005,
                    "thinking": false,
                    "note": "Very cheap and lightweight"
                  }
                ];

          return AppTheme.buildBlurCard(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Pipeline Configurations",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Primary Ranker Model:",
                              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            _buildModelDropdown(
                              models,
                              provider.modelName,
                              (val) => provider.updateConfig(modelName: val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Judge Model:",
                              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            _buildModelDropdown(
                              models,
                              provider.judgeModelName,
                              (val) => provider.updateConfig(judgeModelName: val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // --- Window Size Slider ---
                  Text(
                    "Window Size: ${provider.windowSize}",
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  Slider(
                    value: provider.windowSize.toDouble(),
                    min: 4,
                    max: 30,
                    divisions: 26,
                    activeColor: AppTheme.primaryAccent,
                    onChanged: (val) {
                      final newWin = val.toInt();
                      if (provider.stepSize >= newWin) {
                        final autoStep = (newWin / 2).floor().clamp(1, newWin);
                        provider.updateConfig(windowSize: newWin, stepSize: autoStep);

                        _showTopBanner(
                          context,
                          "Step size auto-adjusted to $autoStep to match window bounds.",
                          isError: false,
                        );
                      } else {
                        provider.updateConfig(windowSize: newWin);
                      }
                    },
                  ),

                  // --- Step Size Slider ---
                  Text(
                    "Step Size: ${provider.stepSize}",
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  Slider(
                    value: provider.stepSize.toDouble(),
                    min: 1,
                    max: 20,
                    divisions: 19,
                    activeColor: AppTheme.primaryAccent,
                    onChanged: (val) {
                      final newStep = val.toInt();
                      if (newStep >= provider.windowSize) {
                        _showTopBanner(
                          context,
                          "Step size must be strictly smaller than Window size!",
                          isError: true,
                        );
                      } else {
                        provider.updateConfig(stepSize: newStep);
                      }
                    },
                  ),
                  const Divider(color: AppTheme.cardBorderColor, height: 30),
                  Material(
                    color: Colors.transparent,
                    child: SwitchListTile(
                      title: const Text(
                        "Two-Stage Deep Re-ranking",
                        style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                      ),
                      subtitle: const Text(
                        "Use a stronger model for final top results.",
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                      ),
                      value: provider.useTwoStage,
                      activeThumbColor: AppTheme.emeraldAccent,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => provider.updateConfig(useTwoStage: val),
                    ),
                  ),
                  if (provider.useTwoStage) ...[
                    const SizedBox(height: 10),
                    const Text(
                      "Secondary Ranker Model:",
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    _buildModelDropdown(
                      models,
                      provider.secondaryModelName,
                      (val) => provider.updateConfig(secondaryModelName: val),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Top K to Re-rank: ${provider.topKSecondary}",
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                    Slider(
                      value: provider.topKSecondary.toDouble(),
                      min: 10,
                      max: 50,
                      divisions: 40,
                      activeColor: AppTheme.emeraldAccent,
                      onChanged: (val) => provider.updateConfig(topKSecondary: val.toInt()),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModelDropdown(
    List<dynamic> models,
    String currentValue,
    Function(String?) onChanged,
  ) {
    return DropdownButton<String>(
      value: models.any((m) => m["id"] == currentValue) ? currentValue : models.first["id"],
      isExpanded: true,
      dropdownColor: AppTheme.cardColor,
      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12),
      items: models.map((m) {
        final String name = m["name"]?.toString() ?? m["id"].toString();
        final double inPrice = (m["input_price_per_1k"] ?? 0.0).toDouble();
        final double outPrice = (m["output_price_per_1k"] ?? 0.0).toDouble();
        return DropdownMenuItem<String>(
          value: m["id"].toString(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                "\$$inPrice/\$$outPrice",
                style: const TextStyle(
                  color: AppTheme.emeraldAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Future<void> _downloadAndOpenPaperPdf(BuildContext context) async {
    try {
      final byteData = await rootBundle.load('assets/pdf/rank_gpt_paper.pdf');
      final bytes = byteData.buffer.asUint8List();

      if (kIsWeb) {
        openPdfOnWeb(bytes);
      } else {
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/RankGPT_Research_Paper.pdf';
        final file = File(filePath);

        await file.writeAsBytes(bytes, flush: true);

        final result = await OpenFilex.open(filePath);

        if (result.type != ResultType.done && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open PDF: ${result.message}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening PDF: $e')),
        );
      }
    }
  }
}
