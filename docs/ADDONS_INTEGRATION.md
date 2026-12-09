# Ten-library integration status

The project uses Godot 4.7.2 stable with the Compatibility renderer for the Android-first baseline. Do not copy arbitrary native binaries into addons: every GDExtension must match the exact Godot minor version and Android ARM64 ABI.

| Library | Integration path | Current status |
|---|---|---|
| JoltPhysics | Built-in Godot 3D physics backend | Enabled in project settings |
| Terrain3D | Godot GDExtension | Planned; mobile support is experimental |
| Effekseer | Godot integration + Android native library | Planned; use Godot particles as fallback |
| godot_voxel | Godot GDExtension | Planned; verify Android ARM64 binary |
| RecastNavigation | Native NavigationServer3D baseline; Recast/Detour only for custom baking/crowds | Built-in baseline |
| Material Maker | External authoring tool; export PBR maps | Asset pipeline |
| ozz-animation | Custom C++ GDExtension bridge | Deferred |
| meshoptimizer | Offline mesh optimization / gltfpack | Asset pipeline |
| FastNoiseLite | Built-in Godot FastNoiseLite | Used by procedural terrain |
| bgfx | Custom renderer integration | Excluded; not a drop-in Godot add-on |

## Android gate

1. Pin Godot 4.7.2 and its export templates.
2. Build any native extension for Android ARM64 and the exact engine version.
3. Smoke-test on a physical device.
4. Profile heat, memory and frame-time before enabling an extension in release exports.

No placeholder .gdextension manifests are included.
