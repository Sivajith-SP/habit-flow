# Flutter Integration Guide for Lottie & dotLottie Assets

This reference explains how to organize, load, control, and optimize Lottie animations within the HabitFlow Flutter application.

> [!IMPORTANT]
> **Strict Operational Rule**: Never create or modify Flutter source code (`.dart` files) or configuration files (`pubspec.yaml`) unless the user explicitly asks you to do so. Your primary responsibility is delivering verified animation assets and providing clear integration instructions.

---

## 1. Asset Organization & Conventions

### Directory Layout
Store animation assets within the project's standard assets folder:
```
habit_flow/
  assets/
    animations/
      mascot/
        mascot_idle.json
        mascot_celebration.json
        mascot_streak.json
      feedback/
        habit_completed.json
        checkbox_pop.json
      states/
        empty_habits.json
        loading_sprout.json
```

### Naming Conventions
- **Format**: Lower snake_case: `<category>_<action_or_state>.json` (or `.lottie`).
- **Examples**:
  - `mascot_celebration.json`
  - `streak_counter_badge.json`
  - `habit_check_tick.json`
  - `loading_dots_sage.json`

### Format Comparison: Lottie JSON vs dotLottie
| Feature | Standard Lottie JSON (`.json`) | dotLottie (`.lottie`) |
| :--- | :--- | :--- |
| **File Size** | Larger (uncompressed JSON text) | Up to 80% smaller (Deflate/ZIP compressed) |
| **Asset Bundling** | Inlines images/audio as Base64 | Packages image/font assets within archive |
| **Flutter Support** | Native in `package:lottie` via `Lottie.asset` | Fully supported via `Lottie.asset` (auto-detects zip) |
| **Recommendation** | Ideal for simple micro-interactions | Recommended for complex illustrations & multi-frame mascot animations |

---

## 2. Flutter Package Setup

HabitFlow uses the official Flutter Lottie package:
```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  lottie: ^3.1.0 # Or current stable version

flutter:
  assets:
    - assets/animations/
    - assets/animations/mascot/
    - assets/animations/feedback/
```

---

## 3. Playback Patterns & Code Examples

### A. Simple Autonomous Looping Animation (e.g., Idle Mascot / Loading)
```dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class MascotIdleWidget extends StatelessWidget {
  final double size;

  const MascotIdleWidget({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        'assets/animations/mascot/mascot_idle.json',
        fit: BoxFit.contain,
        repeat: true,
      ),
    );
  }
}
```

### B. Controlled One-Shot Trigger Animation (e.g., Habit Completion Check)
Use an `AnimationController` for precise start, stop, reverse, and completion callbacks:
```dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HabitCompletionCheckWidget extends StatefulWidget {
  final VoidCallback? onAnimationComplete;

  const HabitCompletionCheckWidget({super.key, this.onAnimationComplete});

  @override
  State<HabitCompletionCheckWidget> createState() => _HabitCompletionCheckWidgetState();
}

class _HabitCompletionCheckWidgetState extends State<HabitCompletionCheckWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void playCheck() {
    _controller.forward(from: 0.0).then((_) {
      widget.onAnimationComplete?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: playCheck,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Lottie.asset(
          'assets/animations/feedback/habit_completed.json',
          controller: _controller,
          onLoaded: (composition) {
            _controller.duration = composition.duration;
          },
        ),
      ),
    );
  }
}
```

### C. Dynamic Theme Recoloring (Dark Mode Adaptability)
Lottie allows delegating color values dynamically in Flutter without modifying the JSON:
```dart
Lottie.asset(
  'assets/animations/mascot/mascot_idle.json',
  delegates: LottieDelegates(
    values: [
      ValueDelegate.color(
        const ['**', 'mascot_body', '**'],
        value: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFC4D5BD) // Light Sage in dark mode
            : const Color(0xFF425E3B), // Forest Green in light mode
      ),
    ],
  ),
)
```

---

## 4. Mobile Performance & Resource Budgets

### Target Budgets for HabitFlow
- **File Size**:
  - Simple micro-interaction (check, heart, dot): `< 25 KB`
  - Mascot loop / state illustration: `< 120 KB`
  - Complex celebration / streak screen: `< 250 KB`
- **Node Count**: Keep total layer/node count below 60 elements per composition.
- **CPU / GPU Load**: 60 FPS on standard Android/iOS mid-tier devices without frame drops.

### Optimization Techniques
1. **Cache Compositions**:
   `package:lottie` caches compositions in memory by default. For frequently displayed animations (e.g. daily checklist checkmarks), ensure preload or asset key reuse:
   ```dart
   Lottie.asset(
     'assets/animations/feedback/habit_completed.json',
     decoder: LottieComposition.decodeGZip, // When using compressed dotLottie
   );
   ```
2. **Hardware Acceleration**:
   Ensure `renderMode: RenderMode.hardWare` (default in newer versions) for smooth GPU rasterization.
3. **Offscreen Ticker Management**:
   Do not leave continuous repeating animations running offscreen or inside invisible `IndexedStack` tabs. Pause or cancel the controller when views are disposed or out of view.

---

## 5. Accessibility (A11y) & Reduced Motion

Always respect system-wide accessibility settings for users who are sensitive to motion:

```dart
@override
Widget build(BuildContext context) {
  final reduceMotion = MediaQuery.of(context).disableAnimations;

  if (reduceMotion) {
    // Show static fallback or immediate completed state
    return Icon(
      Icons.check_circle_rounded,
      color: const Color(0xFF425E3B),
      size: 48,
    );
  }

  return Semantics(
    label: 'Habit completed animation',
    child: Lottie.asset(
      'assets/animations/feedback/habit_completed.json',
      repeat: false,
    ),
  );
}
```

---

## 6. Lottie Renderer Compatibility & Unsupported Features

When designing in Lottie Creator MCP, ensure your export does not rely on features unsupported by mobile Lottie runtimes (`lottie-android` and `lottie-ios`):

| Feature | Lottie Flutter Support | Lottie Creator Recommendation |
| :--- | :--- | :--- |
| **Basic Shapes (Rect, Ellipse, Paths)** | 100% Full Support | Primary approach. |
| **Solid Fills & Strokes** | 100% Full Support | Use float colors matching HabitFlow palette. |
| **Opacity & Transform Animations** | 100% Full Support | Ideal for breathing, fading, sliding, and rotating. |
| **Text Layer Animators** | Supported | Bundle Latin fonts; keep text directly under comp. |
| **Nested Mattes & Nested Masks** | Variable / Expensive | **Avoid**: Group shapes first; attach masks comp-level only. |
| **Blend Modes (e.g., Difference, Screen)** | High GPU overhead | Use normal transparency / alpha blending instead. |
| **Repeaters & Boolean Ops** | Unsupported in Creator export | Use `creator.duplicateNode` programmatically in script. |
