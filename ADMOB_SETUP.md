# LODHACHUA – CHAMPATIPUR DRIVE V8: AdMob Banner setup

This pack is a **starter integration**, not a completed APK and not proof that ads are serving.
It keeps AdMob in test mode (`is_real = false`) while the Android plugin and app are being tested.

## IDs supplied for this project

- AdMob App ID: `ca-app-pub-3047891402152601~8162741568`
- Banner Ad Unit ID: `ca-app-pub-3047891402152601/4197381716`

These are AdMob identifiers, not passwords. Do not share account passwords, OTPs, payment details, or private account screenshots.

## Important before adding files

The project currently needs its Android export template and a compatible Godot 4 Android AdMob plugin. The Termux Godot package previously used was `4.7.stable.termux`, and its Android export templates were not installed. The plugin cannot work in a normal desktop/headless run; it is Android-only.

The plugin README used as the integration reference:
https://github.com/mircea35/Godot4-Android-Admob-Plugin

Check the plugin's latest release and compatibility with the exact Godot version before installing. The plugin instructions require files such as `GodotAdmob.gdap` and `GodotAdmob.release.aar` under `res://android/plugins/`, plus the `admob-lib` folder, a custom Android build template, and enabling the plugin in Android export settings.

## Files in this pack

- `scripts/admob_banner_helper.gd` — helper script to call `load_banner()` on the plugin's AdMob node.

## Godot editor setup (after plugin and custom template are installed)

1. Copy `scripts/admob_banner_helper.gd` into the project's `scripts/` folder.
2. Add the plugin's **AdMob node** to the main scene (only one AdMob node per scene, according to the plugin documentation).
3. Add a regular `Node` named `AdMobBannerHelper` to the main scene and attach `scripts/admob_banner_helper.gd`.
4. In the helper node's Inspector, set `admob_node_path` to the AdMob node you added.
5. Keep `is_real = false` in the helper while developing. The helper uses the supplied banner unit ID but requests test ads.
6. In Android export options, enable **Use Custom Build**, enable the AdMob plugin, and enable Internet and Access Network State permissions.
7. In the generated `res://android/build/AndroidManifest.xml`, add the App ID metadata inside the `<application>` element:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-3047891402152601~8162741568"/>
```

8. Export and install a debug APK, then verify that a test banner appears at the top and does not cover the driving controls or minimap.

## Live ads

Do not change `is_real` to `true` for development/testing. Only the account owner/parent or guardian should manage AdMob account settings, app audience declarations, consent/privacy settings, and release approval. Before release, check current Google AdMob policies and app readiness in the AdMob console. Never click your own ads or ask others to click them.

The helper intentionally does **not** switch to live ads automatically. Live serving depends on Google review, policy compliance, consent configuration, app status, and ad availability.

## Existing project issues to fix separately

The current GitHub copy previously showed:
- `Main.tscn` referenced `res://scripts/game.gd`, while the game script is at `res://game.gd`.
- The Farming System `add_child(preload(...))` line appeared outside `func _ready()` in `game.gd`.

Fix and test those project issues before attempting an Android export. Do not overwrite the existing game files with this pack.
