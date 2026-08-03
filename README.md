<div align="center">

  <h1>✨ RankGPT Studio: Neural Search & Re-Ranking Flutter GUI</h1>

  <p>
    <b>A Cross-Platform (Desktop & Web) Interface Featuring GLSL Fragment Shader Timelines, Real-Time SSE Stream Visualizers, Dynamic Matrix Document Grids, and Automated Benchmark Analytics for RankGPT.</b>
  </p>

  <p>
    <a href="https://flutter.dev">
      <img src="https://img.shields.io/badge/Framework-Flutter%203.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    </a>
    <a href="https://dart.dev">
      <img src="https://img.shields.io/badge/Language-Dart%203.x-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    </a>
    <a href="https://github.com/PouyaBaniadam/RankGPT">
      <img src="https://img.shields.io/badge/Backend-FastAPI_Engine-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI Backend Repo" />
    </a>
    <a href="https://arxiv.org/abs/2304.09542">
      <img src="https://img.shields.io/badge/Paper-arXiv%3A2304.09542-B31B1B?style=for-the-badge&logo=arxiv&logoColor=white" alt="Paper arXiv" />
    </a>
  </p>

  <br />

  <table align="center">
    <tr>
      <td align="center"><b>Frontend Repository (This Repo)</b></td>
      <td align="center"><b>Backend Repository (FastAPI Engine)</b></td>
    </tr>
    <tr>
      <td align="center"><code>https://github.com/PouyaBaniadam/rank_gpt</code></td>
      <td align="center"><a href="https://github.com/PouyaBaniadam/RankGPT"><code>https://github.com/PouyaBaniadam/RankGPT</code></a></td>
    </tr>
  </table>

</div>

<hr />

<!-- Single Image Showcase -->
<!-- Single Image Showcase -->
<div align="center">

<h2>🖥️ RankGPT Studio Workspace</h2>

![RankGPT Studio Workspace](assets/screenshots/dashboard.png)

  <p>
    <i>Interactive neural search workspace featuring real-time sliding window visualizers, GLSL shader timeline connectors, live token/cost tracking, and LLM-as-a-Judge nDCG@10 evaluation.</i>
  </p>

</div>

<hr />

## 📖 Overview

**RankGPT Studio** is an interactive, cross-platform graphical workbench for visual information
retrieval and neural passage re-ranking. Built with Flutter, it connects via **Server-Sent Events (
SSE)** to the [RankGPT FastAPI Backend Engine](https://github.com/PouyaBaniadam/RankGPT) to render
the inner workings of Large Language Model passage re-ranking in real time.

The application visualizes the **Back-to-First Sliding Window Strategy** proposed in the research
paper *
*["Is ChatGPT Good at Search? Investigating Large Language Models as Re-Ranking Agents"](https://arxiv.org/abs/2304.09542)
** (*Sun et al., 2023*). Users can observe how candidate passages retrieved by BM25 bubble up
through neural attention windows, inspect live token consumption and cost metrics, execute two-stage
re-ranking pipelines, and benchmark quality using $nDCG@10$ LLM-as-a-Judge evaluation.

---

## ✨ Key Features & UX Innovations

- 🎨 **GLSL Fragment Shader Timeline (`timeline_shader_widget.dart`):** Animated timeline connection
  segments powered by hardware-accelerated GLSL fragment shaders (`timeline_connector.frag`).
- 🌌 **Interactive Dot Field Physics (`dot_fields.dart`):** Interactive canvas background painter
  responding to mouse velocity, cursor distance, and radial light glow.
- ⚡ **Real-Time SSE Stream Processing (`sse_service.dart`):** Non-blocking HTTP stream processing
  rendering active sliding window highlights and document position updates live.
- 📚 **10 Industry Knowledge Base Presets (`preset_model_data.dart`):** Pre-populated domain datasets
  for Medical AI, Fintech, Software Engineering, Renewable Energy, Space Exploration, Cybersecurity,
  Quantum Computing, Robotics, Autonomous Mobility, and Agritech.
- 📄 **In-App Research Paper Viewer (`pdf_helper.dart`):** Integrated native/web PDF helper
  displaying the original Sun et al. RankGPT research paper directly within the application.
- 📊 **LLM-as-a-Judge Benchmark ($nDCG@10$):** Executes automated relevance scoring ($0, 1, 2$) and
  computes Normalized Discounted Cumulative Gain metrics.

---

## 🔬 Aligning UI with the Research Paper

| Paper Concept                    | UI Implementation                                                                                |
|:---------------------------------|:-------------------------------------------------------------------------------------------------|
| **BM25 Candidate Selection**     | First stage timeline status update showing initial document retrieval.                           |
| **Back-to-First Sliding Window** | Active window passages are highlighted with animated glowing borders (`highlight_indices`).      |
| **Two-Stage Pipeline**           | Secondary deep re-ranking phase dims non-participating items and refines the top $K$ candidates. |
| **Missing ID Recovery**          | Document matrix seamlessly updates cards without UI jumps or missing element glitches.           |
| **$nDCG@10$ Evaluation**         | LLM-as-a-Judge scores ($0, 1, 2$) are displayed as colored badges on document cards.             |

---

## 🛠️ Project Architecture & File Tree

```
lib/
├── core/
│   ├── app_theme.dart               # Dark glassmorphism theme & blur container builders
│   └── constants.dart               # Global constants and fallback definitions
├── models/
│   ├── preset_model_data.dart       # 10 Industry datasets with pre-populated passages & queries
│   └── rank_event.dart              # Document ranking data models
├── providers/
│   ├── auth_provider.dart           # Authentication state & JWT token management
│   └── search_provider.dart         # Core state manager handling SSE streams & history
├── services/
│   └── sse_service.dart             # HTTP client streaming SSE events from FastAPI backend
├── utils/
│   ├── pdf_helper.dart              # Conditional exporter for Web/Desktop PDF handling
│   ├── pdf_helper_stub.dart         # Native desktop PDF file opener (`open_filex`)
│   └── pdf_helper_web.dart          # Web Blob object URL PDF viewer
├── views/
│   ├── auth_screen.dart             # Login & Registration screen
│   ├── dashboard_screen.dart        # Main dual-pane workspace, grid matrix & history modals
│   ├── dot_fields.dart              # Interactive canvas particle field painter
│   └── timeline_shader_widget.dart  # Hardware-accelerated GLSL shader timeline connector
├── widgets/
│   └── custom_title_bar.dart        # Desktop window controls (`bitsdojo_window`)
└── main.dart                        # Flutter application entry point
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.20.0`)
- Dart SDK (`>= 3.3.0`)
- Running instance of the [RankGPT FastAPI Backend Engine](https://github.com/PouyaBaniadam/RankGPT)

### 1. Clone the Repository

```bash
git clone https://github.com/PouyaBaniadam/rank_gpt.git
cd rank_gpt
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Add Paper PDF & Screenshot

- Place your app screenshot at: `./assets/screenshots/dashboard.png`
- Ensure the paper PDF is present at: `./assets/pdf/rank_gpt_paper.pdf`

### 4. Configure Backend Connection

By default, the app points to `https://rankgpt.axonhub.ir/api`. To connect to a local backend
instance, edit `lib/services/sse_service.dart`:

```dart
// lib/services/sse_service.dart
static const String baseUrl = "http://localhost:8001/api";
```

### 5. Run Application

```bash
# For Desktop (Windows / macOS / Linux)
flutter run -d windows
flutter run -d macos
flutter run -d linux

# For Web
flutter run -d chrome
```

---

## 🔗 Cross-Repository Integration (FastAPI Backend)

This frontend interface requires the **RankGPT Engine Backend** to execute BM25 retrieval, sliding
window permutations, and LLM-as-a-Judge evaluations.

<div align="center">
  <a href="https://github.com/PouyaBaniadam/RankGPT">
    <img src="https://img.shields.io/badge/Connect_to-FastAPI_Backend_Repository-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI Backend Repo" />
  </a>
</div>

---

## 📜 Citation

If you use this project in your research or academic work, please cite the original paper:

```bibtex
@article{sun2023chatgpt,
  title={Is ChatGPT Good at Search? Investigating Large Language Models as Re-Ranking Agents},
  author={Sun, Weiwei and Yan, Lingyong and Ma, Xinyu and Wang, Shuaiqiang and Ren, Pengjie and Chen, Zhumin and Yin, Dawei and Ren, Zhaochun},
  journal={arXiv preprint arXiv:2304.09542},
  year={2023}
}
```

---
