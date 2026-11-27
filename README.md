# HydraLuau

Roblox-native 2D compatibility layer based on HydraLegacy's reconstructed resource and animation formats. It is not a direct C++ engine port.

## Try the demo

Install Rojo 7 and its Studio plugin, then run `rojo serve` in this folder and connect the plugin. Play the place. The reusable module is `src/Hydra`; the demo is separate.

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

## Current limitations

Static Menu Redux properties, simple anchors, template defaults, sprite/text/touch and AE elements are supported; complex relative layout, nine-slice, dynamic scripts, original fonts and event APIs remain incomplete. AE playback supports sampled nested transforms and atlas crops, but GUI rotation cannot reproduce arbitrary affine shear; text, particles, sound layers are not implemented; PVR staging is supported via the optional HydraLegacy hydra_tool decoder. Large compositions may need chunking. This first pass has not been validated in Roblox Studio or compiled against the latest HydraLegacy. No original game media is included.
