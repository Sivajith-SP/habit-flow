# Animation Principles for Lottie & UI Micro-Interactions

This reference outlines the core 2D animation principles, mathematical timing considerations, character rigging fundamentals, and visual quality criteria required to produce professional animations for HabitFlow using the Lottie Creator MCP server.

---

## 1. Classical Principles Adapted for UI Micro-Interactions

While classical character animation originates from film (Disney's 12 principles), UI micro-interactions and mobile mascot animations require a disciplined, purpose-driven application:

### Squash and Stretch
- **Purpose**: Conveys mass, flexibility, impact, and organic life.
- **Rule of Volume Preservation**: If an object squashes vertically ($Y < 1.0$), it must expand horizontally ($X > 1.0$) such that $X \times Y \approx 1.0$.
  - *Example*: In a bounce landing, scale drops to `{x: 1.15, y: 0.85}` on impact, then springs back to `{x: 0.95, y: 1.05}` during the rebound before settling at `{x: 1.0, y: 1.0}`.
- **Application in HabitFlow**: When the HabitFlow mascot lands from a celebration hop or when a habit checkmark button is tapped.

### Anticipation
- **Purpose**: Prepares the user's eye for an upcoming action, preventing jarring or sudden movements.
- **Implementation**: Move in the opposite direction before the primary action.
  - *Example*: Before jumping up 40 pixels, the character crouches down 10 pixels over 0.15s, squashes slightly (`{x: 1.08, y: 0.92}`), and tilts eyes down before launching upward.
- **UI Duration**: Keep anticipation brief (100ms–200ms) so interactions remain responsive and energetic.

### Follow-Through, Drag, and Overlapping Action
- **Purpose**: Prevents robotic motion where all parts start and stop simultaneously.
- **Overlapping Action**: Different parts of a character or illustration move at different rates.
  - *Example*: When the mascot's body jumps, the sprouting leaf on top trails behind (drag). When the body stops at the peak, the leaf overshoots upward and oscillates before resting.
- **Follow-Through / Overshoot**: Moving slightly past the target pose before settling back.
  - *Target*: Position $Y = 100$.
  - *Trajectory*: $Y=0 \rightarrow Y=106 \rightarrow Y=98 \rightarrow Y=100$.

### Slow In and Slow Out (Easing & Spacing)
- **Purpose**: Replicates physics—objects accelerate due to force and decelerate due to friction.
- **Rule**: Linear movement feels robotic. Every mechanical or organic UI animation must use easing curves:
  - **Ease-Out**: Fast entry, gentle deceleration. Ideal for UI entrances, reveals, and popup confirmations.
  - **Ease-In**: Slow start, accelerating exit. Ideal for dismissed elements or elements being cleared.
  - **Ease-In-Out**: Smooth acceleration and deceleration. Ideal for ongoing cyclical movements, breathing cycles, and idle loops.

### Arcs of Motion
- **Purpose**: Organic movement travels along curved trajectories, not rigid straight vectors.
- **Implementation**: When limbs wave, leaves sway, or an element bounces, ensure pivot points create natural radial arcs rather than diagonal linear paths.

### Secondary Action
- **Purpose**: Adds life and depth without distracting from the main action.
- **Examples**:
  - Main action: Mascot jumps with excitement.
  - Secondary action: Cheeks blush, eyes blink softly at apex, leaf flutters, small celebration sparkles emanate.

---

## 2. Timing, Spacing, and Keyframe Math

### Frame Rate & Time Standards
- Standard UI Animation FPS: **60 FPS** (or 30 FPS for low-power lightweight loops).
- Duration targets:
  - **Micro-feedback (Taps, Toggles, Checkmarks)**: 250ms – 450ms (0.25s – 0.45s).
  - **State Transitions (Dialogs, Cards, Badges)**: 400ms – 600ms (0.4s – 0.6s).
  - **Mascot Celebrations & Streaks**: 1.2s – 2.0s.
  - **Idle / Ambient Breathing Loops**: 2.0s – 3.5s.
  - **Loading Spinners / Progress Loops**: 1.0s – 1.5s per cycle.

### Keyframe Staggering and Delays
In Lottie Creator, all keyframe times are strictly ascending and within `[startSec, endSec]`. When staggering animations (e.g., leaf moves 0.1s after the head):
- Hold initial value from time $0$ to start of movement $t_{\text{start}}$:
  ```javascript
  // Node stays at initial value until 0.15s, then moves until 0.45s
  creator.animate(leafNode, PropertyType.Rotation, [
    [0.0, 0.0],
    [0.15, 0.0],
    [0.45, 0.26] // ~15 degrees in radians
  ]);
  ```

---

## 3. Seamless Looping Techniques

A seamless loop repeats indefinitely without stutter, sudden frame pops, or visual discontinuities.

### The Boundary Equality Rule
For any animated property $P$:
$$P(t=0) = P(t=T_{\text{end}})$$
$$\left.\frac{dP}{dt}\right|_{t=0} = \left.\frac{dP}{dt}\right|_{t=T_{\text{end}}}$$
Both the value and the directional velocity must match across the loop boundary.

### Seamless Loop Strategies
1. **Sine Wave / Ping-Pong Cycle**:
   - $t = 0.0$: Neutral pose (e.g., $Y = 120$)
   - $t = 0.5 T$: Peak pose (e.g., $Y = 112$)
   - $t = T$: Return to neutral pose (e.g., $Y = 120$)
   - Use symmetrical easing in and out at extremes.
2. **Phase-Shifted Secondary Loops**:
   - For ambient idle (breathing + leaf sway):
     - Body breathing: 2.4s cycle.
     - Leaf sway: 2.4s cycle with a 0.2s phase offset, keeping the start and end keyframes aligned.
3. **Continuous Rotational Loops (Loaders)**:
   - Full rotation in radians is $2\pi \approx 6.283185$.
   - Clockwise: $[[0, 0], [T, -6.283185]]$
   - Counter-clockwise: $[[0, 0], [T, 6.283185]]$
   - Ensure interpolation is constant or perfectly cyclical to avoid speed hiccups at $t = T$.

---

## 4. HabitFlow Mascot Anatomy & Character Rigging

The HabitFlow mascot embodies growth, steady daily progress, mindfulness, and calm encouragement.

```
       (\  /)      <- Sprouting Leaves (Pivots at stem base)
       ( • ‿ • )   <- Head & Face (Parent container)
        /     \    <- Soft Rounded Body
       o       o   <- Limbs (Subtle sway / celebrate)
```

### Hierarchy & Pivot Rigging
In Lottie Creator, rotation and scale occur around the **AnchorPoint**. By default, `insertEllipse` and `insertRect` place the anchor point at their geometric center.

To rotate an appendage (e.g., a sprouting leaf, an arm) around its base/joint:
1. Identify the pivot point $P = (x_p, y_p)$ in composition space.
2. Calculate offset:
   $$\text{AnchorPoint} = P - \text{ShapeCenter}$$
   $$\text{Position} = P$$
3. Or group at pivot $P$:
   - Create group: `const joint = creator.createGroup(comp, P.x, P.y);`
   - Insert shape at its initial position.
   - Attach with `creator.setParentInPlace(shape, joint);`
   - Animate `joint` with `PropertyType.Rotation`.

### 5 Primary Character States
1. **Idle State (Habit Dashboard / Rest)**:
   - Gentle vertical breathing ($Y$ scale $+3\%$, $X$ scale $-2\%$, period: 2.5s).
   - Occasional natural double-blink (at $t = 1.2s$ and $t = 1.35s$).
   - Soft leaf sway ($\pm 0.08$ radians).
2. **Happy / Habit Logged**:
   - Quick anticipation crouch (scale: `{x: 1.05, y: 0.9}`).
   - Crisp upward pop (height: $-24\text{px}$, scale: `{x: 0.95, y: 1.08}`).
   - Eyes squint into joyful crescents (`^ ^`).
   - Settle back with two gentle decaying bounces.
3. **Celebration / Streak Completed**:
   - Energetic 360° spin or double-hop.
   - Arms raise in victory.
   - Confetti or sparkle particles expand outward with staggered ease-out curves and fading opacity (`setOpacity` from $1.0 \rightarrow 0.0$).
4. **Success / Task Check**:
   - Checkmark stroke draws dynamically or bounces in.
   - Mascot smiles and nods affirmatively.
5. **Loading / Processing**:
   - Mascot juggles small habit dots or sways rhythmically side-to-side.
   - Perfectly looped (1.2s – 1.6s duration).

---

## 5. Visual Quality & Review Checklist

Before approving any animation composition:
- [ ] **No Sudden Pops**: Are all initial and final values smooth? No frame cuts or keyframe collisions.
- [ ] **Volume Integrity**: Does squash and stretch maintain reasonable volume without rubbery collapse?
- [ ] **Silhouette Clarity**: Is the character's pose readable at 48x48 pixels on a mobile screen?
- [ ] **Color Contrast**: Do all greens, creams, and accents meet contrast guidelines against both light and dark backgrounds?
- [ ] **Clean Vectors**: Are shapes crisp vectors rather than pixelated raster images?
- [ ] **Hierarchy**: Does the primary element draw attention first, with secondary effects supporting rather than cluttering?
