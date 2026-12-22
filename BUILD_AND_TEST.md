# Build and validation notes

## Automated validation
GitHub Actions runs Godot 4.3 in headless mode to import the project, parse scripts, and start the main scene briefly. This is a project validation job, not an Android APK export.

## Android export is a separate milestone
Godot Android export requires a matching export template, Java 17, Android SDK components, and an Android export preset. The current repository does not yet contain a verified Android export preset or signing configuration. Therefore the workflow intentionally does not publish a fake or unbuildable APK.

Official Godot 4.3 requirements: https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_android.html
Command-line export requirements: https://docs.godotengine.org/en/4.3/tutorials/editor/command_line_tutorial.html

## Manual acceptance checks before first APK
- Launch and menu layout on a physical phone in landscape.
- Touch movement, running, camera follow and collision.
- Evidence and witness interaction range.
- Arabic right-to-left readability and all five language strings.
- Settings persistence after force-close and relaunch.
- Audio toggle after licensed sound assets are integrated.
- Performance on a lower-end Android device.
