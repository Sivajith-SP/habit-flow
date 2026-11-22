# Lottie Creator MCP Server Practical Workflow

This guide details the exact operational workflow, tool selection, JavaScript scripting patterns, document management, and export protocols when using the connected `lottie-creator` Model Context Protocol (MCP) server.

---

## 1. Tool Selection & Capabilities Map

| MCP Tool Name | Action & Responsibility | When to Use |
| :--- | :--- | :--- |
| `creator_account` | Check active LottieFiles account, workspace, project ID, and credits. | At initial setup or when verifying account limits. |
| `creator_document` | Read the active document's JSON structure and composition hierarchy. | Before creating or editing, to avoid overwriting ongoing work. |
| `creator_docs` | Reference Creator API signatures, parameter types, and guides. | Before calling any new or unfamiliar Creator API method. |
| `creator_exec` | Run JavaScript scripts in the persistent Creator document sandbox. | The primary tool for building, modifying, and animating scenes. |
| `creator_preview` | Generate an interactive, playable preview card in chat for the user. | After any visual change ready for user inspection. |
| `creator_open_in_creator` | Generates a direct web browser link to open the scene in LottieFiles Creator. | When manual visual fine-tuning or web UI review is requested. |
| `creator_save_to_workspace` | Persist current animation scene to the LottieFiles Cloud project. | After animation is refined and ready to be archived. |
| `creator_download_file` | Retrieve download URL or resource URI for exported assets. | Following an export command once the asset is ready. |
| `creator_generate_media` | Generate AI background images, vectors, or sound assets. | Only when generative base assets are strictly necessary. |

---

## 2. The 12-Step Creator Workflow

```
[1. Requirements] -> [2. Composition Plan] -> [3. Check Document] -> [4. Check API Docs]
       |
       v
[5. creator_exec Script] -> [6. Vector Rigging] -> [7. Filmstrip Test] -> [8. creator_preview]
       |
       v
[9. Quality & Motion Analysis] -> [10. Refine via Edit] -> [11. Approval Gate] -> [12. Export & Download]
```

### Step 1: Understand Requirements
- Identify animation type: Icon micro-interaction, mascot idle/celebration, loading spinner, or completion badge.
- Identify display context: Screen placement, size (e.g., 24×24, 120×120, 300×300), and target background color.
- Confirm whether it must loop or play once on trigger.

### Step 2: Plan Composition Parameters
- **Dimensions**: Square compositions (e.g., 256×256 or 512×512) scale best in Flutter `BoxFit.contain`.
- **Frame Rate**: 60 FPS for fluid motion (or 30 FPS for minimal battery footprint).
- **Time Window**: `startSec = 0`, `endSec` based on micro-interaction duration (e.g., 0.4s – 2.5s).

### Step 3: Inspect Existing Document Before Modifying
Before executing any script that initializes a composition:
- Call `creator_document` or inspect with `creator.describe()`:
  - If a relevant composition already exists, **edit in place** by finding nodes with `creator.findByName("...")`.
  - **NEVER** call `createComp` blindly if an active document contains components that need to be preserved.

### Step 4: Consult Creator Docs (`creator_docs`)
If using methods outside the common baseline (`createComp`, `insertEllipse`, `insertRect`, `createGroup`, `animate`, `setOpacity`, `setStaticVec2`):
- Run `creator_docs` with `lookup: ["methodName"]` or `topic: "overview"`.
- Verify argument order and parameter types before executing.

### Step 5: Build Animation via `creator_exec`
Construct the scene in a single cohesive `creator_exec` run.
- Declare the composition.
- Insert shapes with exact coordinates and float color objects (`{red, green, blue, alpha}`).
- Set unique names on all key nodes via `creator.setName(node, "unique_name")`.
- Structure groups for pivot points and rigs.

### Step 6: Use Clean Vector Shapes
- Prefer `insertEllipse`, `insertRect`, and grouped vector paths over imported raster images.
- Keep vector shapes lightweight for optimal mobile rendering.

### Step 7: Render Filmstrip in Script Return
Include a filmstrip test at the end of the `creator_exec` script to inspect keyframe steps:
```javascript
return creator.renderFilmstrip({ tiles: 8 });
```

### Step 8: Surface Playable Preview (`creator_preview`)
- Call `creator_preview` to display an interactive, playable preview card in the conversation.
- This allows the user to see real-time playback, timing, and looping directly in the UI.

### Step 9: Analyze Visual Quality & Motion
Critique the generated preview:
- Is there any abrupt jumping or snapping at loop boundaries?
- Are ease-in and ease-out curves natural?
- Does the mascot feel alive with squash and stretch?
- Are proportions consistent with the HabitFlow visual identity?

### Step 10: Refine In-Place
When adjustments are required:
- Find existing nodes: `const [mascotBody] = creator.findByName("mascot_body");`
- Modify properties or update animations:
  ```javascript
  creator.animate(mascotBody, PropertyType.Position, [
    [0.0, { x: 128, y: 130 }],
    [0.6, { x: 128, y: 110 }],
    [1.2, { x: 128, y: 130 }]
  ]);
  return creator.renderFilmstrip({ tiles: 8 });
  ```
- **Never call `createComp` during an edit.**

### Step 11: User Approval Gate
- **MANDATORY**: Do not proceed to export or file saving until the user reviews the preview and explicitly confirms approval.
- Present the preview, summarize the motion choices, and ask for verification.

### Step 12: Export & Verification
Once approved:
1. Trigger export via `creator_exec`:
   ```javascript
   creator.export("habit_streak_celebration.json", "lottie");
   ```
2. For `"lottie"` and `"dotlottie"`, the export completes immediately.
3. Call `creator_download_file` with the exported file name to obtain the asset link or resource.
4. Verify the file size and confirm it meets Flutter performance budgets (< 150KB for JSON, < 50KB for dotLottie).

---

## 3. JavaScript Scripting Reference (`creator_exec`)

### Coordinate System & Units
- **Positions**: Pixels from top-left $(0, 0)$. Positive $X$ right, positive $Y$ down.
- **Center-based insertion**: `insertEllipse(comp, x, y, w, h, fill)` and `insertRect(comp, x, y, w, h, fill)` place $(x, y)$ at the **center** of the bounding box.
- **Text insertion**: `insertText(comp, x, y, text, size, fill)` places $(x, y)$ at the **left baseline** of the first line.
- **Rotations**: Expressed in **radians**, counter-clockwise is positive, clockwise is negative.
  - $45^\circ = \pi/4 \approx 0.785398$
  - $90^\circ = \pi/2 \approx 1.570796$
  - $180^\circ = \pi \approx 3.141593$
  - $360^\circ = 2\pi \approx 6.283185$
- **Scale**: Multiplier ratio: `{x: 1.0, y: 1.0}` = 100%, `{x: 1.2, y: 0.8}` = 120% width / 80% height.
- **Colors**: Float records `{ red: 0-1, green: 0-1, blue: 0-1, alpha: 0-1 }`.
- **Timestamps**: Expressed in fractional seconds (e.g., `0.25` = 250ms).

### HabitFlow Color Helper Constants
```javascript
const HabitColors = {
  forestGreen: { red: 0.259, green: 0.369, blue: 0.231, alpha: 1.0 }, // #425E3B
  darkGreen:   { red: 0.180, green: 0.263, blue: 0.153, alpha: 1.0 }, // #2E4327
  lightSage:   { red: 0.769, green: 0.835, blue: 0.741, alpha: 1.0 }, // #C4D5BD
  cream:       { red: 0.922, green: 0.898, blue: 0.788, alpha: 1.0 }, // #EBE5C9
  background:  { red: 0.910, green: 0.937, blue: 0.898, alpha: 1.0 }, // #E8EFE5
  white:       { red: 1.0,   green: 1.0,   blue: 1.0,   alpha: 1.0 },
  transparent: { red: 0.0,   green: 0.0,   blue: 0.0,   alpha: 0.0 }
};
```

### Complete Scene Construction Example
```javascript
// 1. Create a 256x256 composition at 60fps for 2 seconds
const comp = creator.createComp(256, 256, 60, 0, 2.0);

// 2. Main mascot rig container centered at (128, 140)
const mascotRig = creator.createGroup(comp, 128, 140);
creator.setName(mascotRig, "mascot_rig");

// 3. Body: Soft rounded ellipse in forest green
const body = creator.insertEllipse(comp, 128, 140, 96, 96, HabitColors.forestGreen);
creator.setName(body, "mascot_body");
creator.setParentInPlace(body, mascotRig);

// 4. Cheeks (blush) in cream accent
const leftCheek = creator.insertEllipse(comp, 108, 144, 12, 8, HabitColors.cream);
const rightCheek = creator.insertEllipse(comp, 148, 144, 12, 8, HabitColors.cream);
creator.setParentInPlace(leftCheek, mascotRig);
creator.setParentInPlace(rightCheek, mascotRig);

// 5. Eyes in dark forest green
const leftEye = creator.insertEllipse(comp, 114, 134, 8, 10, HabitColors.darkGreen);
const rightEye = creator.insertEllipse(comp, 142, 134, 8, 10, HabitColors.darkGreen);
creator.setName(leftEye, "left_eye");
creator.setName(rightEye, "right_eye");
creator.setParentInPlace(leftEye, mascotRig);
creator.setParentInPlace(rightEye, mascotRig);

// 6. Sprouting Leaf on top: Pivot placed at top of head (128, 92)
const leafPivot = creator.createGroup(comp, 128, 92);
creator.setName(leafPivot, "leaf_pivot");
creator.setParentInPlace(leafPivot, mascotRig);

const leafShape = creator.insertEllipse(comp, 128, 80, 22, 32, HabitColors.lightSage);
creator.setName(leafShape, "leaf_shape");
creator.setParentInPlace(leafShape, leafPivot);

// 7. Animations: Idle Breathing & Sway Loop
// Vertical breathing on mascotRig
creator.animate(mascotRig, PropertyType.Position, [
  [0.0, { x: 128, y: 140 }],
  [1.0, { x: 128, y: 135 }],
  [2.0, { x: 128, y: 140 }]
]);

// Scale squash & stretch
creator.animate(mascotRig, PropertyType.Scale, [
  [0.0, { x: 1.0, y: 1.0 }],
  [1.0, { x: 0.98, y: 1.03 }],
  [2.0, { x: 1.0, y: 1.0 }]
]);

// Leaf gentle sway (counter-clockwise and clockwise rotation)
creator.animate(leafPivot, PropertyType.Rotation, [
  [0.0, 0.0],
  [0.5, 0.12],   // ~7 degrees counter-clockwise
  [1.5, -0.12],  // ~7 degrees clockwise
  [2.0, 0.0]
]);

// Eye blink at 1.2s
creator.animate(leftEye, PropertyType.Scale, [
  [0.0, { x: 1.0, y: 1.0 }],
  [1.15, { x: 1.0, y: 1.0 }],
  [1.20, { x: 1.0, y: 0.1 }], // Blink closed
  [1.25, { x: 1.0, y: 1.0 }],
  [2.0, { x: 1.0, y: 1.0 }]
]);
creator.animate(rightEye, PropertyType.Scale, [
  [0.0, { x: 1.0, y: 1.0 }],
  [1.15, { x: 1.0, y: 1.0 }],
  [1.20, { x: 1.0, y: 0.1 }],
  [1.25, { x: 1.0, y: 1.0 }],
  [2.0, { x: 1.0, y: 1.0 }]
]);

// 8. Return visual check filmstrip
return creator.renderFilmstrip({ tiles: 8 });
```

---

## 4. Troubleshooting & Error Recovery

| Error / Symptom | Root Cause | Fix |
| :--- | :--- | :--- |
| `UNSUPPORTED_FEATURE` | Nested masks, mattes, or effects inside child shapes. | Move effects and masks to top-level groups or precomps directly under the composition. |
| Shapes rotate from center instead of base | AnchorPoint was not adjusted. | Set AnchorPoint relative to pivot: $P - \text{center}$, Position = $P$, or parent inside a group at $P$. |
| Non-ascending keyframes error | Keyframe timestamps are disordered. | Sort keyframes chronologically: $t_0 < t_1 < t_2 \le \text{duration}$. |
| Sudden jump at loop point | Initial value $P(0)$ does not equal terminal value $P(T)$. | Ensure $P(0) == P(T)$ and velocity curves match at ends. |
| Insufficient credits error | Account quota exhausted for heavy renders/AI media. | Use pure vector code scripts (`insertRect`, `insertEllipse`); avoid AI generation. |
| Node not found during edit | Wrong name queried or node was renamed. | Call `creator.describe()` to inspect active node hierarchy and names. |
