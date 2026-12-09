# Android export checklist

- Use Godot 4.7.2 editor and matching export templates.
- Install and configure Android SDK and JDK in Editor Settings.
- Export ARM64 only for the first target build.
- Keep landscape orientation.
- Keep Compatibility renderer until target-device profiling is complete.
- Test thermal behaviour, memory and touch latency on the physical phone.
- Add native GDExtensions only after their Android ARM64 binaries load successfully.
