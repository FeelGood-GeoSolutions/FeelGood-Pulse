# FeelGood Pulse - QField Plugin

Give QField a voice and a touch: **Pulse** plays a sound and vibrates your device for the things that matter in the field. 🔊📳


## Features

- Assign a **sound** and a **vibration pattern** to 26 actions in 6 groups, each switchable on or off (everything is **off** until you switch it on)
- Choose from 11 bundled sounds or use **your own `.wav` / `.mp3` files** via a built-in file browser
- 8 vibration patterns, adjustable strength, per-action and master volume
- Long-press the toolbar button to **mute or unmute** all feedback


## Installation

1. Copy the [link to the zipped repository](https://github.com/FeelGood-GeoSolutions/FeelGood-Pulse/archive/refs/heads/main.zip)
2. In QField, go to **Settings → Manage Plugins → Install plugin from URL**
3. Paste the copied link and confirm
4. Grant plugin permissions if prompted
5. Done! 🎉


## Usage

- **Tap** the toolbar button to open the settings
    - **Actions** tab: tap an action to choose its sound, volume and vibration, or use the speaker / vibrate icons to switch them on or off quickly
    - **General** tab: master switches, volume, vibration strength, accuracy target, toolbar button
- **Hold** the toolbar button to mute or unmute all feedback

### Available actions

| Group | Actions |
|---|---|
| Digitizing | vertex added, vertex removed, geometry confirmed, digitizing cancelled |
| Features | feature saved, form discarded, save blocked by invalid fields, feature identified |
| Positioning | GPS receiver connected / disconnected, GPS position found / lost, centimeter precision (RTK fixed) reached / lost, accuracy target reached, correction data (NTRIP) connected / lost |
| Tracking | tracking started / stopped |
| QFieldCloud | synchronization finished / failed |
| Application | project loaded, map mode changed, active layer changed, screen lock toggled, layout export finished |

### Using your own sounds

Choose **My own file…** in the sound list of an action and browse to a `.wav` or `.mp3` file. WAV files play with the lowest delay and are best for frequent actions.

### Languages

The plugin is available in English and German (`main_de.qm`); QField picks the language of the app. To add a language, copy `main_de.ts` to `main_<code>.ts`, translate it with Qt Linguist and compile it with `lrelease main_<code>.ts -qm main_<code>.qm`. When changing texts, use `qsTranslate("FeelGoodPulse", "…")` (plain `qsTr()` is not applied inside JavaScript expressions) and refresh the `.ts` file with `lupdate`.


## Custom Plugin Development

Need a custom QField plugin?  
We offer professional plugin development tailored to your workflow. [Contact us](https://www.feelgoodgeosolutions.de/kontakt) to discuss your requirements!


## Bug Reports & Suggestions

If you encounter any bugs 🪲 or have suggestions for improvements, please open an issue on our [GitHub Issues page](https://github.com/FeelGood-GeoSolutions/FeelGood-Pulse/issues) or contact us directly.


## About Us

<img src="https://nx42125.your-storageshare.de/apps/files_sharing/publicpreview/ToJDbZ9oQt5mHcm?file=/&fileId=188926&x=1920&y=1080&a=true" alt="FeelGood GeoSolutions GmbH">

Our goal is to create sustainable and resilient living environments through the use and integration of geodata, where efficiency and job satisfaction go hand in hand with protecting our environment. Learn more about us on our [website](https://www.feelgoodgeosolutions.de/%C3%BCber-uns).


## Support Us

If you find this plugin helpful, consider supporting us by:

- Starring this repository ⭐
- Sharing feedback
- [Engaging our services or hiring us for your next project](https://www.feelgoodgeosolutions.de/services)
- Spreading the word!


## License & Attributions

### Main Plugin Code
This plugin is licensed under the **GNU General Public License v2.0 (GPLv2)**.

### Icons
This plugin uses icons from [Google Material Symbols](https://fonts.google.com/icons), which are licensed under the **Apache License 2.0**. You must comply with the terms of both GPLv2 and Apache 2.0 when redistributing this plugin.

---
