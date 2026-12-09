# ASHES OF THE SILENT WORLD — Godot 4

Native Android-first Godot migration of the PixelFork game.

## Engine baseline

- Godot 4.7.2 stable
- Mobile renderer: Compatibility / OpenGL
- Physics: built-in Jolt Physics
- Procedural terrain: built-in FastNoiseLite
- Target export: Android ARM64, landscape

## Current state

This repository was empty when migration began. The first native project scaffold is being established here. The original PixelFork APK is a separate HTML/JavaScript + Three.js application; this repository is a native GDScript port, not a WebView wrapper.

The migration baseline includes third-person movement, mobile touch controls, procedural monochrome terrain, survival stats, a basic enemy, campfire interaction, and local save support. It is not yet full feature parity with the original story/gameplay.

See `docs/ADDONS_INTEGRATION.md` for the truthful integration state of the ten requested libraries and `docs/MIGRATION_NOTES.md` for the staged port plan.

## Open

Import `project.godot` in Godot 4.7.2, then run `scenes/main.tscn`.

## Android

Use the matching export templates, Android SDK/JDK and ARM64 export target. Native GDExtensions must be compiled for the exact Godot minor version and Android ABI before enabling them.
