# Migration notes

The supplied PixelFork APK is an HTML/JavaScript application using Three.js, not a Godot project. This repository is a native GDScript migration and does not wrap the old application in a WebView.

The original game's design reference, scripts and assets are preserved in the companion project archive under migration_reference/. This first Godot baseline provides a third-person character, procedurally generated monochrome terrain, mobile-first project settings, and the initial systems scaffold.

The current GitHub bootstrap scene is intentionally small. The companion ZIP contains the expanded project layout with separate world streaming, survival, combat, enemy AI, campfire, touch HUD, save manager and source-preservation folders. Story quests, all nine complete regions, NPCs, crafting, complete inventory, bosses, audio, cinematic sequences and native extension builds still require staged porting and device validation.
