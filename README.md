**English** · [Русский](docs/readme/README.ru.md) · [Українська](docs/readme/README.uk.md) · [简体中文](docs/readme/README.zh.md) · [Deutsch](docs/readme/README.de.md) · [Français](docs/readme/README.fr.md) · [Español](docs/readme/README.es.md) · [Polski](docs/readme/README.pl.md)

# Heroes of Might and Magic III for Mac with Apple silicon

**[Download Heroes-III.dmg](https://github.com/IvanGrigin/heroes3-mac/releases/latest/download/Heroes-III.dmg)** (1.8 GB)

A build of [VCMI 1.8.0](https://vcmi.eu) tuned for the Mac: a sharp Retina picture, a list of 30 languages in the main
menu, and multiplayer. It runs natively on arm64 without an emulator, on macOS 11 and later.

![Main menu](docs/screenshots/menu-en.jpg)

| Language list | Battle |
| --- | --- |
| ![Language list](docs/screenshots/languages-en.jpg) | ![Battle in English](docs/screenshots/battle-en.jpg) |

| Network game: the host plays in Russian | The guest plays the same game in Ukrainian |
| --- | --- |
| ![Host map](docs/screenshots/map-ru.jpg) | ![Guest map](docs/screenshots/map-guest-uk.jpg) |

**[Download Heroes-III.dmg](https://github.com/IvanGrigin/heroes3-mac/releases/latest/download/Heroes-III.dmg)** (1.8 GB)

The disk image has everything inside: the engine, the game data, and all 30 languages. The game data belongs to its rights
holders, so the image is for personal use only. The code in this repository contains no game files.

## Install

1. Download and open [`Heroes-III.dmg`](https://github.com/IvanGrigin/heroes3-mac/releases/latest/download/Heroes-III.dmg).
2. Drag the game onto the Applications folder.
3. Start it from Applications.

The game has no paid Apple signature. If macOS blocks the first start of a downloaded copy, open System Settings →
Privacy & Security and click Open Anyway. You only do this once.

The game starts in Russian. To change the language, click the button in the bottom right corner of the main menu and pick
one from the list. The game restarts by itself, and your saves stay.

## What changed in the engine

All changes are in commits on top of the untouched VCMI source (`src/`, based on commit `319be55`).

- **Retina.** The window is drawn in screen pixels. Before, macOS stretched a picture of half the size.
- **Scale.** On the Mac the interface uses a whole-number scale, 300% on a 3024×1964 display, so nothing is blurred.
- **Languages.** A button in the main menu opens the list, and the game restarts in the chosen language.
- **Log.** The level is `info` instead of `trace`: 0.7 MB instead of 80 MB in 20 seconds of a computer-only game, which
  got through 72 game days instead of 51 in that time.
- **Small things.** Less repeated work on the map, in battles, and with the cursor and text. Scrolling is even at 60 and
  120 Hz.

## Build

You need a Mac with Apple silicon, `cmake`, [`uv`](https://docs.astral.sh/uv/), the Xcode command line tools, and about
1 GB of space for the engine.

1. Build the engine: `work/setup.sh`. The first run takes about ten minutes.
2. Prepare `stage/Герои III.app`. If you already have an image, copy the app from it:
   `ditto "/Volumes/Heroes III/Герои III.app" "stage/Герои III.app"`. Otherwise take `VCMI.app` 1.8.0, add the game data
   (`extract.sh` reads it from an image of the Mac version), fix the map names (`work/rename_maps.py`), and install the
   translations (`work/lang/get.sh`, then `python3 -I work/lang/install.py`).
3. Put the engine into the app and sign it: `work/assemble.sh`.
4. Build the disk image: `work/release.sh Heroes-III.dmg`. It never overwrites an existing file.

`work/release.sh` signs the app locally. If the keychain has a Developer ID Application certificate, it signs with that,
sends the image to Apple for notarization (`notarytool` profile `heroes`), and staples the result. This path is untested,
because there is no such certificate yet. The game itself was tested in the hardened runtime that Apple requires.

## Test

| Command | What it does |
| --- | --- |
| `work/lang/all.sh` | plays every language briefly with no window, sound, or network |
| `work/view.sh ukrainian` | takes a picture of a game in one language |
| `work/langwin.sh english german` | takes pictures of the language list and of the menu after a switch, needs `work/lang_patch.py` |
| `work/mp.sh` | plays a network game between two copies on one Mac, needs `work/mp_patch.py` |
| `work/meter <pid> 5` | counts new frames in a window, build it with `swiftc -O work/meter.swift -o work/meter` |
| `python3 -I work/lang/cover.py` | measures how complete the translations are |

Not tested: a game between two different Macs, the online lobby, an external display.

## Languages

The share of translated text. English is the original. The packs come from the
[VCMI catalog](https://github.com/vcmi-mods), and their authors translated part of the text by machine.

| Language | Game | Maps | Campaigns | New engine windows |
| --- | ---: | ---: | ---: | ---: |
| Ελληνικά | 100% | 100% | 99% | 0% |
| 日本語 | 99% | 99% | 100% | 88% |
| Русский | 99% | 100% | 100% | 100% |
| Српски | 99% | 100% | 100% | 77% |
| Български | 98% | 100% | 99% | 0% |
| 简体中文 | 98% | 100% | 99% | 100% |
| Українська | 98% | 100% | 100% | 100% |
| Беларуская | 97% | 100% | 98% | 0% |
| Latviešu | 97% | 98% | 97% | 77% |
| Lietuvių | 95% | 99% | 98% | 89% |
| Suomi | 92% | 92% | 92% | 0% |
| Português | 94% | 94% | 92% | 96% |
| Norsk | 92% | 91% | 92% | 0% |
| Română | 93% | 91% | 91% | 73% |
| Svenska | 94% | 91% | 92% | 100% |
| Čeština | 93% | 90% | 90% | 100% |
| Nederlands | 92% | 90% | 92% | 77% |
| Pilipino | 92% | 90% | 91% | 77% |
| Polski | 93% | 92% | 90% | 97% |
| Türkçe | 90% | 90% | 90% | 89% |
| Deutsch | 91% | 90% | 88% | 100% |
| Tiếng Việt | 88% | 91% | 92% | 97% |
| Français | 91% | 92% | 76% | 94% |
| Føroyskt | 53% | 95% | 96% | 0% |
| 한국어 | 97% | 94% | 51% | 0% |
| Magyar | 87% | 44% | 68% | 96% |
| Italiano | 83% | 29% | 35% | 45% |
| Español | 90% | 29% | 75% | 78% |
| 正體字 | 96% | 48% | 24% | 97% |

## Folders

- `src/`: VCMI with the changes;
- `start.m`: the launcher, which sets up the player profile and the list of translation packs;
- `work/`: build and test scripts;
- `dmg/`: the look of the disk image window and the app entitlements;
- `usb/`: the instructions shipped with the game, in Russian and English;
- `docs/tickets/`: task descriptions, progress, and measurements, in Russian.

## License

VCMI and the changes to it are under GPL v2 or later, see [`src/license.txt`](src/license.txt). The Noto fonts are under
the SIL Open Font License.

---

**[Download Heroes-III.dmg](https://github.com/IvanGrigin/heroes3-mac/releases/latest/download/Heroes-III.dmg)** (1.8 GB)
