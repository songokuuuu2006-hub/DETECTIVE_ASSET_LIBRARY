# DETECTIVE — الملف الأسود
**UMARUX · Android 3D investigation prototype**

This repository contains the active Godot project for the first DETECTIVE chapter. Target platform: Android phones, landscape orientation, offline-first.

## Implemented in the current prototype
- Procedural Moroccan street block with sidewalks, building shells, shopfronts, randomized Arabic business signs, street-name plates and clue prop.
- Road-safety details: zebra crossing, stop line, pedestrian crossing signs and animated traffic lights.
- In-game clock with an accelerated day/night cycle and randomly changing sunny, windy, cloudy, foggy, rainy and winter weather; rain and snow-like particles appear during precipitation.
- Named detective selection: Amer (male) or Iman (female), with the selected name displayed above the character.
- Third-person player controller with walking and running.
- On-screen hold controls for forward/back/left/right and running, plus an interaction button.
- A first evidence interaction, branching witness questions, follow-up clue, objective HUD, and in-game case-file view.
- A medium-sized neighborhood block with ten shop entrances, a reusable furnished interior, and enter/exit interaction for the listed local businesses.
- Two-way traffic-light phases coordinated with AI vehicles: traffic stops on red/yellow and proceeds on its green phase; player-driven vehicles remain manually controlled.
- A live Moroccan street traffic prototype: cars, taxis, delivery trucks and motorcycles, with player enter/drive/exit controls.
- Two selectable detective leads (Amer and Iman) load the licensed rigged Business Man / Business Woman GLB models when available, with a procedural fallback.
- Ten named civilian profiles are loaded from `data/characters.json`; pedestrians patrol short sidewalk routes and can be approached for their individual Darija witness lines.
- Chapter 1 case data is stored in `data/case_chapter_01.json`, including the missing-person record, objectives, evidence chain and suspect-vehicle description.
- Procedural distant crowd-vocal ambience, footsteps and interaction sound effects.
- Polished rounded UI buttons; translucent touch movement controls.
- Five-language UI coverage for Arabic, French, English, Italian and Spanish, including vehicle prompts, map objectives and witness dialogue.
- Investigation progress (evidence, witness statement, second clue) saved locally and restored on relaunch.
- Main menu, language cycling (Arabic, French, English, Italian, Spanish), quality and frame-rate settings.
- Settings saved locally through Godot ConfigFile.
- Master audio mute setting.

## Honest development status
This is still a development prototype, **not a finished commercial-quality game and not an APK**. The detective leads and civilian models use two licensed rigged GLB human assets downloaded during CI when available; the procedural fallback is retained for missing assets. Civilian profiles and case records are data-driven. The surrounding city, traffic fleet and many props remain procedural prototype geometry, not production-quality city/vehicle asset packs. Crowd ambience is synthesized, not recorded human Darija voices. The shop entrances currently lead to one shared reusable interior rather than unique interiors for every business. There is no recorded dialogue, authentic street ambience, final music, full branching story, or Android release build yet. The loading screen is a short scene-initialization display, not a measurement of asset download progress.

## Build prerequisites
Use Godot 4.3 compatible project tools. Android export requires matching Godot export templates, Android SDK, JDK, and a configured Android export preset. Do not publish an APK until CI succeeds and the result has been installed and tested on a physical Android device.

## Asset and license policy
Only add assets whose exact license and source have been checked and recorded in `ASSET_LICENSES.md`. Do not include ripped assets, copyrighted game audio, or unverified downloads.
