# HydraLuau

![Estimated port progress](https://img.shields.io/badge/Hydra_port-98%25-orange)

**Estimated Hydra port progress: 98%.** See [scope and calculation](PROGRESS.md). This is a provisional subsystem estimate, not a measured symbol or behavioral equivalence score.

Roblox-native 2D compatibility layer based on HydraLegacy's reconstructed resource and animation formats. It is not a direct C++ engine port.

## Try the demo

Install Rojo 7 and its Studio plugin, then run `rojo serve` in this folder and connect the plugin. Play the place. The reusable module is `src/Hydra`; the demo is separate.

## Studio runtime smoke test

Start a client Play session and paste the contents of [tests/studio_smoke.luau](tests/studio_smoke.luau) into Studio's client Command Bar. It checks actual GUI creation, sprite geometry and picking, native menu initialization and text properties, animation construction and cleanup. The test is not executed by the command-line workflow.

## Asset pipeline

On Windows, with HydraLegacy cloned beside this repository:

```powershell
cmake -S tools/exporter -B build -DHYDRA_LEGACY_DIR=../HydraLegacy
cmake --build build --config Release
py -m pip install Pillow
py tools/convert.py ../RaftPirates/assets ../RobloxPirates/src/Generated --exporter build/Release/hydra_luau_export.exe --image-output staging
```

Use the same CMake dependency setup as HydraLegacy. To stage PVR images, add --image-decoder PATH_TO_HYDRA_TOOL_EXE (built separately in HydraLegacy). The generated upload-files.json maps original resource paths to staged files; multiple logical aliases may share one upload ID. Omit --exporter for XML-only conversion. The converter retains menu ASTs and embedded event source as data, expands neither arbitrary scripts nor dynamic variables at export time, emits TexturePacker cell metadata, and bakes decoded AE compositions into sampled draw tables. Rotated cells are unpacked to separate PNGs when staging is enabled.

Upload authorized images and audio through Roblox Studio or Creator Dashboard and map asset-manifest.json paths to IDs in the game project's AssetIds module. Rojo syncs scripts, not uploaded image/audio assets. Do not commit credentials or assume the original assets are licensed for redistribution.

## Pass 2

Compact Rev1.5 keyframe tracks, independent property interpolation, nested compositions, animation remapping and queueing, initial PSI particle simulation, and Menu Redux component variables and explicit Luau event bindings are now supported. The separate APK conversion bundle uses a Python decoder for the supplied Raft Pirates archive. Baked frame compatibility is retained.

## Pass 3

Added Menu Redux expression and restricted event execution, component lifecycle hooks, bitmap-font glyph layout, nine-slice panels, CRC32 localization, queued messaging, TMX tilemap rendering, and animation-bound particle and audio effects. The new GitHub Actions validation workflow compiles Luau, runs core tests and builds the Rojo project. Original game functions still need explicit Luau bindings; arbitrary original Lua scripts are not executed.

## Pass 4

Conditional Menu Redux scripts, short-circuit expressions, state transitions, timer dispatch, animation text overrides, nested effect identity and particle tails. Added `.clang-format` for the C++ exporter and `stylua.toml` for Luau (clang-format does not format Luau). See [RobloxPirates setup](https://github.com/mlnitoon2/RobloxPirates/blob/main/SETUP.md) for complete game import instructions.

## Pass 5

One shared PreRender animation scheduler, automatic cleanup on parent destruction, cached atlas lookups and immutable cells, cached composition hierarchy and draw order. Formatting uses StyLua 2.5.0 and clang-format. See [Roblox performance guidance](https://create.roblox.com/docs/performance-optimization/improve).

## Pass 6

Pooled particle sprites to reduce GUI allocation churn, active sound volume/mute controls, descriptive service names and logical whitespace enforced by the formatting workflow. Roblox Studio runtime remains unverified.

## Pass 7

Original Menu Redux template interpolation (including component:GetVar forms), preflight property evaluation, dynamic sprite registration, atlas-aware nine-slice rendering, component sizing/tint/rotation, and bounded numeric for loops. Original menu event execution remains a subset of Lua; native game functions require explicit bindings. Studio parity is still unverified.

## Pass 23

Fixed numerical animation frame order across zero-padded and unpadded names, added extensionless native image/audio lookup, and connected a single managed MP3 track with finite loops and separate music volume to menu playback. The Roblox mixer is still an adaptation, not native sample output.

## Pass 22

Original menu string-call syntax, hexadecimal literals, table constructors, bounded pairs/ipairs loops, component and element absolute size methods and child lookup fallback. Added RIFF/WAVE decoding for integer PCM and float PCM to the portable reference audio path. Actual Roblox audio still uses uploaded assets. Regression coverage expanded.

## Pass 21

Native bar and slider elements now mount with directional atlas clipping, touch percent changes and peg updates. Element clipping is recognized. The PCM reference mixer supports reconstructed stereo pan, resampling, interpolation, looping, pause, gain, clipping and completion ordering. Actual Roblox playback still uses uploaded sounds; PCM is not routed to Roblox speakers.

## Pass 20

Menu Redux now registers swipe components, supports native scroll bounds, touch capture, six-pixel click suppression, momentum and animated scroll targets. Touch-up precedes release as in the reconstructed native dispatcher. Menu scripts support scoped do blocks and repeat-until loops with local condition scope. Pure regression tests added; Studio integration is not yet verified. Animated sprite-sheet components now resolve numbered frames in native order, advance at configured FPS, support looping and stop at the final frame. Touch-only swipe sources can be enabled without a button action.

## Pass 19

Ported the reconstructed ARM particle RNG, including signed arithmetic shifts and 32-bit wraparound, and added deterministic sequence checks. Particle systems now accept the native random-source, scale, pickability, tint, mask and auto-delete flag APIs; actual auto-delete ownership remains with callers. Default particle capacity matches HydraLegacy. Native stored path mode 3 is supported. Sound playback accepts initial pitch and pauseAll; native stereo pan and sample mixing remain unsupported by Roblox Sound.

## Pass 18

Nested composition seeks use the local effect clock, animation completion callbacks cannot overwrite a replacement playback, failed state transitions release the dispatcher, and subpixel crops that round to zero are rejected. Core regression coverage added. Studio audio/visual parity remains unverified.

## Pass 17

Native zero-based composition IDs, indexed queueing, explicit sound-seek interval handling, clearing orphaned one-shots, uncropped layer size queries and zero-opacity sprite visibility. Original composition IDs require imported index metadata. Rendering and Studio parity remain unverified.

## Pass 16

Native layer position/scale/rotation/opacity queries, loop-marker time reduction, explicit animation seeking, raw crop bounds and layer tint handling, suppression of emitter-marker textures and paused audio voice initialization. Native affine shear, blend modes and Studio execution remain unverified.

## Pass 15

Menu touch components now dispatch absolute and relative logical-screen coordinates, pointer drag deltas and release events, with dynamic component dimensions and connection cleanup. Sprite maskWidth/maskHeight use true atlas cropping instead of texture scaling, and variables expose IsSet and truncating integer conversion. Roblox input behavior still needs Studio testing.

Native sound-effect intervals, particle path modes, immediate particle sprite redraw and centered rotation, ordered random range sampling, per-cell clipping for health meters, and animation priority/clear-values queries. The renderer still uses Roblox GUI and audio, and exact native mixer/shear and Studio parity remain unverified.

## Pass 14

Bounded while loops, block-local variable restoration, native menu receiver routing, targeted response envelopes and script diagnostics cleanup. Fixes menu initialization/listener behavior needed by quest and tabbed store scripts. Remaining native engine fidelity and actual Studio execution are unverified.

## Pass 13

Optional packed texture alpha masks for sprite picking, including cropped and flipped cells; menu script globals persist between events while local declarations remain invocation-local. Alpha masks are generated from converted original textures, not Roblox asset downloads. Lexical block scope, exact rotated clipping and native rendering remain incomplete.

## Pass 12

Menu root event and stored-script dispatch, root message listeners, dynamic root templates, touch initialization/release handling, AE component UI priorities, and extensionless resource/atlas/menu path resolution were also added. Root lifecycle and Roblox input behavior still require Studio tests.

Affine trimmed-rectangle hit tests, visible sprite picking, animation layer picking, ancestor clip checks and Canvas clipping containers. Pixel-alpha picking and exact shear/rotated clipping remain unsupported by this GUI implementation.

## Pass 11

Text component sizing, alignment, sibling/child references, menu show/hide bindings and nested popup layer ordering are expanded. Added pure hierarchy tests for explicit parent order, inherited opacity and cyclic parents.

Composition hierarchy resolution exposed as a reusable world-transform API, parent-index resolution by native layer order, animation outer rotation/flips/tint/priority, layer position and size queries, and effect transform propagation. Roblox GUI transforms approximate affine shear; exact native rendering and hit picking remain incomplete.

## Pass 10

Native-style particle update ordering and per-tick movement (60 Hz adaptation), lifetime scaling and visibility, voice pause/pitch/loop/completion and master volume, animation effect cleanup and a MenuRedux popup stack with lifecycle navigation. Roblox audio playback and fixed update cadence are platform adaptations; native mixing and Studio visual parity remain unverified.

## Pass 9

Cached expression compilation and parsed menu scripts (bounded caches), indexed stored-script dispatch, typed engine message envelopes, dynamic tick subscriptions, lifecycle hide/show, absolute component coordinates, and corrected variable conversion. These support the original Raft Pirates HUD event bridge.

## Pass 8

Menu lifecycle callbacks, frame ticks, event argument bindings, bounded dynamic template instantiation, popup navigation hooks and dependent-element sizing. Added multiline control-flow normalization and boolean variable access. Native game-specific message bindings and Studio layout verification are still incomplete.

## Current limitations

Static Menu Redux properties, simple anchors, template defaults, sprite/text/touch and AE elements are supported; complex relative layout, full dynamic scripts, original font parity and event APIs remain incomplete. AE playback supports sampled nested transforms and atlas crops, but GUI rotation cannot reproduce arbitrary affine shear; AE text overrides exist, but original text layers and full particle/sound behavior are incomplete; initial automatic effect dispatch is implemented; PVR staging is supported via the optional HydraLegacy hydra_tool decoder. Large compositions may need chunking. This port has not been validated in Roblox Studio or compiled against the latest HydraLegacy. No original game media is included.
