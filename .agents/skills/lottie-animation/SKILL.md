---
name: lottie-animation
description: >-
  Expert Lottie animation designer and animator for HabitFlow using the Lottie Creator MCP server.
  Use this skill when the user asks to: create a Lottie animation, animate an icon or illustration,
  create a mascot animation, design a loading animation, create a success or celebration animation,
  edit or improve an existing Lottie animation, or prepare Lottie assets for Flutter.
---

# Lottie Animation Skill for HabitFlow

This skill equips the agent to act as a world-class 2D motion designer and character animator for the HabitFlow project. It drives the connected **Lottie Creator MCP server** (`lottie-creator`) to build, script, preview, refine, and export production-ready vector Lottie animations tailored to HabitFlow's visual identity and mobile performance standards.

> [!IMPORTANT]
> - **Primary Creation Engine**: Always use the connected Lottie Creator MCP tools (`creator_exec`, `creator_docs`, `creator_preview`, etc.). **Do not manually write raw Lottie JSON** by hand.
> - **Approval Before Export**: Never export or deliver final animation files until the user has seen and explicitly approved the visual preview.
> - **Strict Code Boundary**: Never modify existing Flutter application code (`.dart` files) or dependencies (`pubspec.yaml`) unless explicitly instructed by the user.

---

## 1. Skill Activation Triggers

This skill automatically activates when the user requests any of the following tasks:
- **Create a Lottie animation**: Any motion graphic, badge, or animated UI interaction.
- **Animate an icon or illustration**: Micro-interactions such as toggle switches, checkmarks, hearts, calendars, or habit icons.
- **Create a mascot animation**: Animating the HabitFlow sprout/leafy character in idle, happy, celebrating, or thinking poses.
- **Design a loading animation**: Seamless looping indicators, skeleton spinners, or progress dots.
- **Create a success or celebration animation**: Confetti bursts, streak milestone badges, completion popups, or reward stars.
- **Edit or improve an existing Lottie animation**: Fine-tuning timing, fixing stiffness, adjusting colors, or altering loop boundaries.
- **Prepare Lottie assets for Flutter**: Converting, compressing, naming, or optimizing animation assets for Flutter integration.

---

## 2. HabitFlow Visual Identity & Color System

All animations created for HabitFlow must strictly align with the app's brand identity: calm, encouraging, organic, friendly, and minimal with soft rounded geometries.

### Color Palette Reference

| Swatch Name | Hex Code | Float RGBA (`creator_exec` format) | Role / Usage |
| :--- | :--- | :--- | :--- |
| **Primary Forest Green** | `#425E3B` | `{ red: 0.259, green: 0.369, blue: 0.231, alpha: 1.0 }` | Primary character body, key active UI elements, dominant accents. |
| **Dark Forest Green** | `#2E4327` | `{ red: 0.180, green: 0.263, blue: 0.153, alpha: 1.0 }` | Character eyes, mouths, outlines, high-contrast details. |
| **Light Sage Green** | `#C4D5BD` | `{ red: 0.769, green: 0.835, blue: 0.741, alpha: 1.0 }` | Sprouting leaves, secondary highlights, soft backgrounds. |
| **Cream Accent** | `#EBE5C9` | `{ red: 0.922, green: 0.898, blue: 0.788, alpha: 1.0 }` | Cheeks/blush, stars, confetti particles, warm focal highlights. |
| **Soft Background** | `#E8EFE5` | `{ red: 0.910, green: 0.937, blue: 0.898, alpha: 1.0 }` | Canvas background tint (use transparent for exported overlays). |

### Mascot Character Identity
The HabitFlow companion is a friendly, rounded sprout character:
- **Shape**: Soft, organic rounded egg/oval body (never sharp or angular).
- **Face**: Wide-set expressive dark eyes with natural blink cycles, subtle cream blush spots, and gentle smiles.
- **Sprout**: One or two small sage leaves sprouting from the top that react dynamically to movement with drag, follow-through, and inertia.
- **Personality**: Grounded, calm, forgiving, and encouraging. Never erratic, frantic, or overly chaotic.

---

## 3. Lottie Creator MCP Tools & Strict Usage Rules

Use only the authentic tools registered under the `lottie-creator` MCP server. Never guess or hallucinate API names.

### Tool Directory
1. `creator_account`: Returns authorized user identity, active workspace ID, and remaining generation/render credits.
2. `creator_document`: Fetches the current document's component and node tree. Call before initializing to avoid wiping existing work.
3. `creator_docs`: Search Creator API documentation:
   - `lookup: ["methodName"]`: Exact method signature, parameters, and return types.
   - `topic: "overview"` (or `shapes`, `animation`, `paints`, `render`, `guide`).
   - `query: "fade a shape"`: Semantic how-to search.
4. `creator_exec`: Executes JavaScript in the persistent Creator runtime. The core tool for building and mutating scenes.
5. `creator_preview`: Generates a playable, interactive UI preview card for user evaluation.
6. `creator_open_in_creator`: Generates a direct web browser link to view/edit the scene in LottieFiles Creator.
7. `creator_save_to_workspace`: Saves the current animation to the user's LottieFiles cloud workspace.
8. `creator_download_file`: Retrieves the download URL or MCP resource URI for exported assets.
9. `creator_generate_media`: Generates AI media (images, SVG, audio). *Use sparingly; prefer pure vector shapes.*

### Cardinal Tool Rules
- **Rule 1 (Inspect First)**: Run `creator_document` or inspect with `creator.describe()` before modifying an existing session.
- **Rule 2 (Look Up Unfamiliar APIs)**: Run `creator_docs` before calling unfamiliar methods.
- **Rule 3 (One Exec per Phase)**: Plan coordinates and node hierarchies upfront, then construct the scene in a single clean `creator_exec` invocation.
- **Rule 4 (Vector Priority)**: Use `insertEllipse`, `insertRect`, and grouped paths. Never generate heavy raster images when vector geometries suffice.
- **Rule 5 (Filmstrip Verification)**: End animation scripts with `return creator.renderFilmstrip({ tiles: 8 });` for immediate visual inspection.
- **Rule 6 (Playable Preview)**: Call `creator_preview` to present the interactive animation to the user.
- **Rule 7 (Approval Gate)**: Do not call `creator.export` until the user has reviewed the preview and explicitly approved it.

---

## 4. The Mandatory 12-Step Animation Workflow

Every animation task must execute in the following sequence:

```mermaid
flowchart TD
    S1["1. Understand Requirements"] --> S2["2. Plan Composition"]
    S2 --> S3["3. Inspect Document (creator_document)"]
    S3 --> S4["4. Check Docs (creator_docs)"]
    S4 --> S5["5. Script Scene (creator_exec)"]
    S5 --> S6["6. Rig Vector Nodes"]
    S6 --> S7["7. Render Filmstrip ({tiles: 8})"]
    S7 --> S8["8. Present Preview (creator_preview)"]
    S8 --> S9["9. Analyze Timing & Loops"]
    S9 --> S10["10. Refine In-Place"]
    S10 --> S11{"11. User Approved?"}
    S11 -- No --> S10
    S11 -- Yes --> S12["12. Export & Download (creator_download_file)"]
```

1. **Understand Requirements**: Determine purpose, loop behavior (looping vs. one-shot), duration, and canvas size.
2. **Plan Composition**: Choose dimensions (typically 256×256 or 512×512 square), frame rate (60 FPS standard), and duration.
3. **Inspect Document**: Check if an existing scene is loaded using `creator_document`. If editing, preserve nodes.
4. **Read API Docs**: Use `creator_docs` for any method signatures or property enums needed.
5. **Build Scene**: Construct nodes using `creator_exec` in JavaScript.
6. **Use Vector Shapes**: Insert shapes (`insertEllipse`, `insertRect`) with HabitFlow float RGBA colors. Set names on nodes (`setName`).
7. **Render Filmstrip**: Return `creator.renderFilmstrip({ tiles: 8 })` to inspect the visual frames in the response.
8. **Call `creator_preview`**: Display the playable animation card in chat for the user.
9. **Analyze Motion Quality**: Check for smooth easing, anticipation, squash and stretch, and seamless looping.
10. **Refine Based on Feedback**: Mutate nodes in-place using `creator.findByName(...)`. Never re-call `createComp` for an edit.
11. **User Approval Gate**: Ask the user for confirmation. Wait for their explicit approval before exporting.
12. **Export & Verify**: Call `creator.export(file, "lottie")` or `"dotlottie"` and download via `creator_download_file`.

For an in-depth walkthrough of each step with code snippets, see [Lottie Creator Workflow Reference](./references/lottie-creator-workflow.md).

---

## 5. Professional Animation Standards

Every HabitFlow animation must meet strict professional animation quality bars:
- **No Sudden Snaps**: All position, rotation, and scale curves must ease smoothly.
- **Volume Preservation**: Squash and stretch must preserve mass ($X \times Y \approx 1.0$).
- **Loop Boundary Equality**: For looping animations, $P(0) = P(T)$ and entry velocity must equal exit velocity.
- **Clean Vector Construction**: Crisp paths with no accidental clipping or boundary overflow.
- **Mobile Performance Budget**:
  - File size: $< 150 \text{ KB}$ for JSON, $< 50 \text{ KB}$ for dotLottie.
  - Node count: Under 60 total active layers per comp.
  - 60 FPS playback on mid-tier mobile hardware.
- **Transparent Backgrounds**: Always ensure composition backgrounds are transparent for UI overlays unless an opaque card background is explicitly requested.

For detailed principles, mathematical formulas, and mascot rigging techniques, see [Animation Principles Reference](./references/animation-principles.md).

---

## 6. Flutter Integration Protocols

When delivering animations for the HabitFlow Flutter app:
- **Export Formats**: Standard `.json` Lottie for micro-interactions; `.lottie` (dotLottie) for complex multi-frame animations.
- **Asset Directory**: Instruct placement in `assets/animations/<category>/<name>.json`.
- **Naming Standard**: Use lower snake_case (e.g., `mascot_celebration.json`, `habit_check_tick.json`).
- **Code Assistance**: Provide Flutter widget integration examples using `package:lottie` (e.g., `Lottie.asset()`, `AnimationController`, `ValueDelegate` for dark mode).
- **Rule of Non-Interference**: Explain how the user can paste the code or update `pubspec.yaml`, but **never edit `.dart` or configuration files directly** unless explicitly asked.

For Flutter code patterns, caching, accessibility, and controller examples, see [Flutter Integration Reference](./references/flutter-integration.md).

---

## 7. Supporting References Directory

| Reference Document | Description |
| :--- | :--- |
| [Animation Principles](./references/animation-principles.md) | In-depth 2D animation principles, easing math, seamless looping formulas, and mascot rigging. |
| [Lottie Creator Workflow](./references/lottie-creator-workflow.md) | Practical MCP tools guide, JavaScript API signatures, in-place editing, and troubleshooting. |
| [Flutter Integration](./references/flutter-integration.md) | Asset structures, Flutter widget patterns, dynamic theming, performance budgets, and a11y. |
