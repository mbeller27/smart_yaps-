# Enhanced Teleprompter Plan (Mode 2 - Pace Master)

# Goal
Upgrade the Teleprompter to "Pace Master" standards as per user specification. This includes recording pacing history, displaying it in a post-session chart, and providing "Big Data" style insights.

## User Review Required
> [!NOTE]
> **Chart Library**: Using `fl_chart` (already in project) instead of `syncfusion_flutter_charts` to minimize dependencies. It is fully capable of the required Line Chart.

## Proposed Changes

### 1. Logic Enhancements (`mode_2_page.dart`)
-   **History Tracking**:
    -   New List `List<double> _wpmHistory`: Records WPM/Latency every second.
    -   New List `List<String> _insightLogs`: Records specific events (e.g., "Minute 1: Speed spike").
-   **Calibration (Simulated)**:
    -   Default `targetWpm` starts at 130 (Standard).

### 2. UI Enhancements (`mode_2_page.dart`)
-   **Dynamic Visuals**: 
    -   Teleprompter text color shifts based on latency (Green=Sync, Red=Drift).
-   **Post-Session Summary**:
    -   **Line Chart**: Visualizes Pace (WPM) vs Target over time.
    -   **Insights Card**:
        -   "Industry Benchmark": Compare average WPM to TED Talks (160) or News Anchors (140).
        -   "Stability Score": Variance calculation.

## Implementation Steps
1.  [ ] **Update Logic**: Add periodic sampling of `latency/wpm` to a history list.
2.  [ ] **Update Summary Modal**: Replace the simple "Saved" sheet with a detailed Dashboard containing the Chart and Insight text.
