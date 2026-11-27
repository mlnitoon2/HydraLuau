# Progress estimate

**25% of the HydraLegacy subsystem scope ported (engineering estimate).** This is not native binary equivalence or verified symbol coverage. Roblox-native services count only when a compatibility adapter exists.

| Area | Weight | Estimated coverage |
|---|---:|---:|
| 2D graphics / camera / input | 20 | 40% |
| Resources / formats / offline pipeline | 15 | 60% |
| AE compositions and effects | 20 | 25% |
| Menu Redux and scripting | 20 | 10% |
| Audio and particles | 10 | 10% |
| Messaging, state, utility and platform services | 10 | 0% |
| Legacy network and storage | 5 | 0% |

Weighted estimate 25%. Exact behavioral coverage is unknown until Studio integration tests. The native OpenGL/JNI backends are replaced rather than copied, but missing behavior still counts as incomplete.
