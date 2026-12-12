---
name: clone-design-overlay-webgl-lottie-rive
description: Platform overlay for WebGL, Three.js (major version, colorSpace, DPR cap, virtual-clock shader trace), Unicorn Studio (pinned SDK, client-only, string booleans, no duplicate observers), Spline/Rive MP4/WebM export rules, @lottiefiles/dotlottie-react WASM worker (ban lottie-web), and canvas captureStream() fallback.
---

# WebGL, Three.js, Unicorn Studio, Spline, Rive & Lottie Overlay

Apply this overlay whenever the source site includes `<canvas>`, WebGL shaders, **Three.js**, **Unicorn Studio**, **Spline**, **Rive**, or **Lottie** animations.

## 1. Three.js Extraction & Rebuild Rules

- **Detection**: `window.__THREE__`, `THREE.REVISION`, `<canvas data-engine="three.js ...">`, WebGL2/WebGL1 context creation with Three.js uniforms (`modelViewMatrix`, `projectionMatrix`).
- **Major-Version & `colorSpace` Audit**:
  - Record exact `THREE.REVISION` (e.g., `152+`, `160+`).
  - For **r152+**: use `renderer.outputColorSpace = THREE.SRGBColorSpace` and `THREE.ColorManagement.enabled = true` (do **not** use deprecated `THREE.sRGBEncoding` / `outputEncoding`).
  - For **r155+ / r165+**: account for physical lighting defaults (`useLegacyLights` removed in r165) when reproducing scene intensity and tone mapping (`ACESFilmicToneMapping`, `toneMappingExposure`).
- **DPR Cap (Mandatory)**:
  - Always clamp device pixel ratio in rebuilt renderers: `renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2))`. Never pass unbounded `window.devicePixelRatio` on 3x/4x mobile/Retina screens.
- **Virtual-Clock Shader Trace (Verification & Capture)**:
  - In an isolated extraction/verification context, hook `requestAnimationFrame`, `performance.now()`, and `WebGLRenderingContext.prototype.shaderSource` to:
    1. Capture raw vertex/fragment GLSL sources and active uniform names (`uTime`, `uResolution`, `uMouse`, `uProgress`).
    2. Step a deterministic virtual clock (`t = 0, 16.67, 33.33, ...` ms) so shader motion and frame diffs can be captured without wall-clock flakiness.
  - Record shader/scene timing parameters in `src/blueprint/motion.ts`.

---

## 2. Unicorn Studio Rules

- **Detection**: `unicornStudio.umd.js`, `UnicornStudio.init()`, `[data-us-project]`, `unicorn.studio` CDN assets.
- **Four Mandatory Invariants**:
  1. **Pinned SDK version**: Pin the exact discovered Unicorn Studio SDK version (`unicornstudio.js@X.Y.Z`) — never float `@latest` or unversioned CDN URLs.
  2. **Client-only execution**: Render and initialize strictly on the client (`'use client'`, `useEffect`, or `dynamic(..., { ssr: false })`). Never invoke `UnicornStudio.init()` during SSR.
  3. **String `"true"` / `"false"` booleans**: Pass `data-us-*` attributes as explicit string literals (`data-us-production="true"`, `data-us-lazyload="true"`), never bare HTML boolean attributes or JSX `boolean` props that React may omit or coerce improperly.
  4. **No duplicate observers or WebGL context leaks**: Guard initialization with a ref/singleton check and call `UnicornStudio.destroy()` (or scene cleanup) on unmount so React StrictMode double-mounts and route changes do not register duplicate `IntersectionObserver`/`ResizeObserver` listeners or exhaust browser WebGL contexts.

---

## 3. Spline & Rive — Non-Interactive Video Export Rule

- **Detection**:
  - **Spline**: `@splinetool/runtime`, `<spline-viewer>`, `.splinecode` fetches.
  - **Rive**: `@rive-app/canvas`, `@rive-app/webgl`, `.riv` asset loads.
- **Non-Interactive -> MP4/WebM Export Rule**:
  - Inspect whether the Spline or Rive canvas binds to user pointer/hover/click state machines or interactive scroll scrubbing.
  - **If non-interactive** (ambient hero loop, background 3D object, continuous decorative animation):
    - **DO NOT** ship `@splinetool/runtime` or `@rive-app/*` WASM/WebGL runtimes in the rebuilt app.
    - Export/record the animation loop to muted, `playsInline`, looping **MP4 (H.264)** + **WebM (VP9)** `<video>` with a static `poster` fallback (and honor `prefers-reduced-motion: reduce` by pausing/showing poster).
  - **If genuinely interactive** (verified state machine inputs, cursor tracking, click triggers): keep the minimal runtime (`@rive-app/react-canvas` or `@splinetool/react-spline`) lazy-loaded below-the-fold or behind an intersection observer with a DPR cap of `2`.

---

## 4. Lottie — `@lottiefiles/dotlottie-react` WASM Worker (Ban `lottie-web`)

- **Ban `lottie-web`**:
  - **NEVER** install or import `lottie-web`, `bodymovin`, or `react-lottie` (heavy main-thread SVG/Canvas DOM thrashing, large bundle footprint, expression evaluation hazards).
- **Standard Runtime**:
  - Use **`@lottiefiles/dotlottie-react`** (`DotLottieReact`), which executes rendering inside a dedicated **WASM worker** off the main thread.
  - Prefer compact `.lottie` archives (convert legacy Lottie `.json` payloads where practical, or pass validated JSON cleanly to `DotLottieReact`), and wire `prefers-reduced-motion` pause/static-frame controls into `src/blueprint/motion.ts`.

---

## 5. `<canvas>` `captureStream()` Fallback

When a `<canvas>` uses a closed-source/proprietary engine, obfuscated WASM renderer, or unextractable Spline/Rive/WebGL scene that cannot be cleanly rebuilt from source:

1. Lock the capture viewport and DPR (`<= 2`) and align the animation loop period.
2. Record the `<canvas>` directly via `canvas.captureStream(60)` + `MediaRecorder` (`video/webm;codecs=vp9` at high bitrate) over one seamless loop cycle.
3. Transcode the recorded stream with `ffmpeg` into:
   - Loop-ready **MP4** (`-c:v libx264 -pix_fmt yuv420p -movflags +faststart -an`)
   - Loop-ready **WebM** (`-c:v libvpx-vp9 -b:v 0 -crf 28 -an`)
   - First-frame **poster** (`-frames:v 1`)
4. Mount as an accessible, reduced-motion-aware `<video autoplay loop muted playsInline poster="...">` element in `src/`.
