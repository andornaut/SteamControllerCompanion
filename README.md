# Steam Controller Companion

[![Test](https://github.com/andornaut/SteamControllerCompanion/actions/workflows/test.yml/badge.svg?branch=main&event=push)](https://github.com/andornaut/SteamControllerCompanion/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/license/MIT)

Steam Controller Companion is an add-on for World of Warcraft: Forever that lets you choose what the four back buttons of the 2026 Steam Controller do. It also switches Steam and WoW between gamepad mode and mouse and keyboard mode together.

## Features

- [Choose what the four back buttons do](#configuration). For example, use them to open your bags, mount up or start running
- Move the pointer with the right pad and zoom with the left. [Tap or press](#clicks) either pad once to select something or twice to use it
- Hold <kbd>Menu</kbd> to [switch Steam and WoW](#switching-modes) between gamepad mode and mouse and keyboard mode
- Hold <kbd>View</kbd> to open the options. You can change this shortcut under **View (hold)**

## Getting started

You need World of Warcraft: Forever, Steam and a 2026 Steam Controller.

Copy the [`SteamControllerCompanion`](./SteamControllerCompanion) folder into WoW's `AddOns` folder:

```bash
git clone https://github.com/andornaut/SteamControllerCompanion.git
cp -r SteamControllerCompanion/SteamControllerCompanion "/path/to/World of Warcraft/_forever_/Interface/AddOns/"
```

Follow the [setup guide](./docs/steam-setup.md) to install the layout and start WoW from Steam.

To update, replace the add-on folder, [copy the layout](./docs/steam-setup.md#install-the-layout) again in case it has changed, and restart WoW.

To fill your gamepad bars automatically, use [Gamepad Auto Bars](https://github.com/andornaut/GamepadAutoBars).

## Usage

### Controls

The layout is based on Steam's Desktop Layout and has the same two modes. It starts in gamepad mode with these defaults:

| Control                                                               | Action                                                   |
| --------------------------------------------------------------------- | -------------------------------------------------------- |
| Right pad                                                             | Move the pointer                                         |
| Left pad                                                              | Swipe up or down to zoom                                 |
| Tap or press either pad once                                          | Left-click to select a target                            |
| Tap or press either pad twice within 250 ms                           | Right-click to interact                                  |
| <kbd>L4</kbd>                                                         | Auto-run                                                 |
| <kbd>L5</kbd>                                                         | Travel (mount or form)                                   |
| <kbd>R4</kbd>                                                         | Map                                                      |
| <kbd>R5</kbd>                                                         | Bags                                                     |
| Hold <kbd>View</kbd>                                                  | Open this add-on's options                               |
| Hold <kbd>Menu</kbd>                                                  | Switch to desktop mode and WoW's mouse and keyboard mode |
| Other buttons and short presses of <kbd>View</kbd> or <kbd>Menu</kbd> | WoW's usual controls                                     |

In desktop mode, you get Steam's usual controls. Hold <kbd>Menu</kbd> to switch both Steam and WoW back to gamepad mode.

**Travel (mount or form)** asks WoW to summon a random favorite mount. Press the button again to dismount. If you can't mount where you are, the add-on tries Travel Form or Ghost Wolf. If neither is available, the button does nothing.

### Switching modes

Hold <kbd>Menu</kbd> until the new mode appears on screen, then let go. WoW turns Gamepad (Alpha) mode on or off and reloads its interface. Wait a few seconds for the reload to finish before holding <kbd>Menu</kbd> again. WoW misses button presses during the reload.

If you hold <kbd>Menu</kbd> in combat, WoW can't switch modes right away. Wait for the notice after combat, then click or press a key such as <kbd>Space</kbd> to finish the switch.

If Steam and WoW end up in different modes after a switch, hold <kbd>Menu</kbd> once more.

If Steam starts in gamepad mode but WoW is in mouse and keyboard mode, wait two seconds after login or reload, then press a gamepad button.

### Clicks

In gamepad mode, the add-on turns off WoW's **Interact on Left Click** option so a left click only selects a target. Windows and buttons still respond as usual. Leave the option off so you can use left clicks to place ground spells and drag to turn the camera.

When you switch to mouse and keyboard mode, the add-on restores your previous setting. If you remove the add-on in gamepad mode and used the option before, turn it back on manually.

Adjust the pad controls, haptics, sensitivity and tap timing in Steam. The add-on can't change them.

### Check your controller

Outside combat, type `/scc` and look under **Setup** to see whether WoW detects a gamepad. The add-on can't tell which Steam layout you've selected. In gamepad mode, press a back button and check **Last back button key** to see which shortcut WoW received.

The add-on records back button shortcuts in both of WoW's modes, even when the options are closed. It also recognizes the same shortcuts from a keyboard and ignores an extra <kbd>Alt</kbd> if WoW reports one.

After reconnecting the controller or waking your computer, check that WoW detects the gamepad again. If Steam is in gamepad mode, press a gamepad button to put WoW back in that mode.

## Configuration

Outside combat, type `/scc` or open the options from the add-on menu by the minimap. By default, you can also hold <kbd>View</kbd> in gamepad mode. Your choices apply to every character on your account.

[![Options](./screenshots/options.png)](./screenshots/options.png)

The four back buttons and **View (hold)** all offer the same actions:

- **Movement:** Auto-run or Travel (mount or form)
- **WoW windows:** Achievements, Bags, Calendar, Character, Friends, Group finder, Guild, Map, Quest log, Spellbook or Talents
- **Open this add-on's options**
- **None** to make the button do nothing

If you choose **Travel (mount or form)**, **Achievements** or **Open this add-on's options**, point to the selected action to see when you can use it.

To restore all five assignments, choose **Reset to defaults**, then **Press again to reset**.

### Keys sent by the layout

| Control                              | Key                                             |
| ------------------------------------ | ----------------------------------------------- |
| <kbd>L4</kbd> in gamepad mode        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F5</kbd>  |
| <kbd>L5</kbd> in gamepad mode        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F6</kbd>  |
| <kbd>R4</kbd> in gamepad mode        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F7</kbd>  |
| <kbd>R5</kbd> in gamepad mode        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F8</kbd>  |
| Hold <kbd>Menu</kbd> in gamepad mode | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F9</kbd>  |
| Hold <kbd>Menu</kbd> in desktop mode | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F10</kbd> |
| Hold <kbd>View</kbd> in gamepad mode | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F4</kbd>  |

The add-on overrides your bindings for the keys it uses. To get your bindings back, disable Steam Controller Companion in WoW's add-on list.

## Developing

You need Docker and GNU Make to run the tests and lint checks.

```bash
make check    # tests and lint, in containers
make test     # Lua tests
make lint     # luacheck, Prettier, markdownlint, shellcheck and ruff
make package  # build dist/SteamControllerCompanion-<version>.zip and its .sha256 checksum (requires zip and sha256sum)
```

`npm install` adds a commit hook that formats the staged files with Prettier.

The [tests](./tests) run the add-on against a [stand-in for WoW's API](./tests/wow.lua). They also check that the bundled layout sends the keys the add-on expects for the four back buttons, holding View and both Menu shortcuts.

Run [`scripts/compare-layout`](./scripts/compare-layout) to compare the bundled layout with Steam's Desktop Layout on your computer.

After you add or edit Lua files in the `AddOns` folder, type `/reload` in WoW. Restart WoW to load new images.

Edit the icon in [`media/icon.svg`](./media/icon.svg). WoW skips pixels when it shrinks large images, so the icon can look grainy in the add-on list. Use these commands to make a 64 × 64 TGA for WoW and a PNG for the add-on sites.

```bash
rsvg-convert -w 1024 media/icon.svg \
  | convert - -resize 64x64 -alpha set -orient TopLeft -depth 8 -compress none SteamControllerCompanion/Icon.tga
rsvg-convert -w 400 media/icon.svg -o media/logo.png # For the add-on sites
```

### Releasing

Set `Version` in [SteamControllerCompanion.toc](./SteamControllerCompanion/SteamControllerCompanion.toc) and bring `main` up to date. Tag `main` with the same semantic version prefixed by `v`, then push the tag. For example:

```bash
git tag -a v0.0.1 -m "Release v0.0.1"
git push origin v0.0.1
```

The [release workflow](.github/workflows/release.yml) checks that the tag matches the add-on version before it builds the archive and creates a GitHub release.

For automatic uploads, set a repository variable for the project ID and a secret for the API key. The workflow skips sites without a project ID.

- CurseForge uses `CURSEFORGE_PROJECT_ID` and `CURSEFORGE_TOKEN`
- Wago Addons uses `WAGO_PROJECT_ID` and `WAGO_TOKEN`

See the [submission guide](./docs/curseforge-submission.md) for the project details and manual upload settings. If you edit the description, paste the updated text into both sites.

This add-on is not affiliated with Blizzard Entertainment or Valve.
