# Steam Controller Companion

[![Test](https://github.com/andornaut/SteamControllerCompanion/actions/workflows/test.yml/badge.svg?branch=main&event=push)](https://github.com/andornaut/SteamControllerCompanion/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/license/MIT)

Steam Controller Companion is an add-on for World of Warcraft: Forever that lets you choose what the back buttons of the 2026 Steam Controller do. It also switches WoW between gamepad and mouse mode together with Steam.

You need the 2026 Steam Controller and Steam. The add-on does nothing useful without them.

## Features

- Opens your map or bags, mounts up and more from the four back buttons
- Uses the right pad as a mouse and the left pad to zoom. Tap either pad once to select and twice to use
- Switches Steam and WoW between the gamepad and the mouse and keyboard when you hold <kbd>Menu</kbd>
- Opens WoW's gamepad bar editor when you hold <kbd>View</kbd>

[Gamepad Auto Bars](https://github.com/andornaut/GamepadAutoBars) is a separate add-on that goes well with this one. It fills WoW's gamepad bars for you.

## Getting started

Copy the [`SteamControllerCompanion`](./SteamControllerCompanion) folder into WoW's `AddOns` folder:

```bash
git clone https://github.com/andornaut/SteamControllerCompanion.git
cp -r SteamControllerCompanion/SteamControllerCompanion "/path/to/World of Warcraft/_forever_/Interface/AddOns/"
```

Then follow the [setup guide](./docs/steam-setup.md) to add WoW and the layout to Steam. The add-on can't check that you're using the layout.

## Controls

The layout is Steam's own desktop layout with a few changes. It has the same gamepad and desktop modes, but starts in gamepad mode. These are the controls in gamepad mode:

| Control                                    | Action                                                   |
| ------------------------------------------ | -------------------------------------------------------- |
| Right pad                                  | Move the mouse                                           |
| Left pad                                   | Swipe up or down to zoom                                 |
| Tap either pad once                        | Left click, which selects                                |
| Tap either pad twice                       | Right click, which uses                                  |
| Press the right pad                        | Left click, which selects                                |
| Press the left pad                         | Right click, which uses                                  |
| <kbd>L4</kbd>                              | Auto-run                                                 |
| <kbd>L5</kbd>                              | Travel                                                   |
| <kbd>R4</kbd>                              | Map                                                      |
| <kbd>R5</kbd>                              | Bags                                                     |
| Hold <kbd>View</kbd>                       | Edit the gamepad bars                                    |
| Hold <kbd>Menu</kbd>                       | Switch to desktop mode and WoW's mouse and keyboard mode |
| All others, and a short press of those two | WoW's usual controls                                     |

In desktop mode, all controls are Steam's own, and holding <kbd>Menu</kbd> switches back to gamepad mode in both Steam and WoW.

Travel picks a random favorite mount if you can ride one. Otherwise, it uses Travel Form or Ghost Wolf. If you have none of these, it does nothing.

### Switching modes

Holding <kbd>Menu</kbd> also turns WoW's Gamepad (Alpha) mode on or off. When a notice names the new mode, you can let go of the button. WoW reloads its interface each time, which takes a few seconds.

WoW can't change its mode in combat. The add-on then changes it the first time you press something after combat. If WoW is in mouse and keyboard mode while Steam is in gamepad mode, such as after you start WoW, press any gamepad button to turn gamepad mode on.

### Clicks

In gamepad mode, a left click in the game world only selects, even if WoW's "Interact on Left Click" is on. Only dragging with the right mouse button turns the camera. Clicks work as usual on windows and buttons.

Set the pad controls, haptics, sensitivity and tap timing in Steam. An add-on can't change them.

## Configuration

Enter `/scc`, or open the add-on from WoW's add-on menu. The options apply to all your characters.

| Option                                                        | Choices                                                                                     |
| ------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| <kbd>L4</kbd>, <kbd>L5</kbd>, <kbd>R4</kbd> and <kbd>R5</kbd> | Auto-run, Bags, Character, Friends, Group finder, Map, Quest log, Spellbook, Travel or None |
| Hold <kbd>View</kbd>                                          | Edit the gamepad bars in WoW's own editor, or open the Steam Controller Companion options   |
| Reset to defaults                                             | Press it twice to reset every option                                                        |

## Keys sent by the layout

| Control                                     | Key                                                                                              |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| <kbd>L4</kbd>                               | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F11</kbd>                                                  |
| <kbd>L5</kbd>, <kbd>R4</kbd>, <kbd>R5</kbd> | <kbd>Shift</kbd>+<kbd>F11</kbd>, <kbd>Ctrl</kbd>+<kbd>F12</kbd>, <kbd>Shift</kbd>+<kbd>F12</kbd> |
| Hold <kbd>Menu</kbd> in gamepad mode        | <kbd>Ctrl</kbd>+<kbd>F11</kbd>                                                                   |
| Hold <kbd>Menu</kbd> in desktop mode        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F10</kbd>                                                  |
| Hold <kbd>View</kbd> in gamepad mode        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F12</kbd>                                                  |

The add-on uses these keys instead of anything you bound to them. To get your own back, turn the add-on off in WoW's add-on list.

## Developing

Requires Docker and GNU Make.

```bash
make check    # tests and lint, in containers
make test     # Lua tests
make lint     # luacheck, Prettier, markdownlint and shellcheck
make package  # build dist/SteamControllerCompanion-<version>.zip (requires zip)
```

`npm install` adds a commit hook that formats the staged files with Prettier.

The [tests](./tests) run the add-on against a [stand-in for WoW's API](./tests/wow.lua). [`scripts/compare-layout`](./scripts/compare-layout) prints how the Steam layout differs from Steam's own desktop layout on your computer.

After changing or adding Lua files in the AddOns folder, enter `/reload` in WoW. Restart WoW after adding a new image.

The add-on has no icon yet. Draw it in `media/icon.svg`, then convert it and add `## IconTexture: Interface\AddOns\SteamControllerCompanion\Icon` to the `.toc` file. WoW reads a 64 x 64 TGA version. When WoW shrinks a larger image, it skips pixels, which makes the icon look noisy in the add-on list:

```bash
rsvg-convert -w 1024 media/icon.svg \
  | convert - -resize 64x64 -alpha set -orient TopLeft -depth 8 -compress none SteamControllerCompanion/Icon.tga
rsvg-convert -w 400 media/icon.svg -o media/logo.png # For the add-on sites
```

### Releasing

Set `Version` in [SteamControllerCompanion.toc](./SteamControllerCompanion/SteamControllerCompanion.toc), then push a matching `v`-prefixed semantic version tag from an up-to-date `main`. The release fails if the tag doesn't match. The [release workflow](.github/workflows/release.yml) builds the archive and creates the GitHub Release. It can also upload the archive to CurseForge and Wago Addons.

```bash
git tag -a v0.0.1 -m "Release v0.0.1"
git push origin v0.0.1
```

Each upload needs a repository variable and a secret. The workflow skips the upload if the variable is missing.

- CurseForge uses `CURSEFORGE_PROJECT_ID` and `CURSEFORGE_TOKEN`
- Wago Addons uses `WAGO_PROJECT_ID` and `WAGO_TOKEN`

[docs/publishing.md](./docs/publishing.md) lists what to enter on both sites, including for manual uploads. Both sites use the text from [docs/add-on-page.md](./docs/add-on-page.md). After editing it, paste the updated text into both pages.

This add-on is not affiliated with Blizzard Entertainment or Valve.
