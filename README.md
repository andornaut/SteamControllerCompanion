# Steam Controller Companion

[![Test](https://github.com/andornaut/SteamControllerCompanion/actions/workflows/test.yml/badge.svg?branch=main&event=push)](https://github.com/andornaut/SteamControllerCompanion/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/license/MIT)

Steam Controller Companion is an add-on for World of Warcraft: Forever that lets you choose what the four back buttons of the 2026 Steam Controller do. It also switches Steam and WoW between gamepad mode and mouse and keyboard mode together.

[![Switching to gamepad mode](./screenshots/switch.png)](./screenshots/switch.png)

## Features

- Opens your map or bags, mounts up or starts running with the [back buttons](#controls)
- Moves the pointer with the right pad and zooms with the left pad. [Tap](#clicks) either pad once to select something or twice to use it
- [Switches](#switching-modes) both Steam and WoW between gamepad mode and mouse and keyboard mode when you hold <kbd>Menu</kbd>
- Opens the add-on's [options](#configuration) when you hold <kbd>View</kbd>
- Lets you [choose](#configuration) what each back button and holding <kbd>View</kbd> do

## Getting started

You need World of Warcraft: Forever, Steam and a 2026 Steam Controller.

Copy the [`SteamControllerCompanion`](./SteamControllerCompanion) folder into WoW's `AddOns` folder:

```bash
git clone https://github.com/andornaut/SteamControllerCompanion.git
cp -r SteamControllerCompanion/SteamControllerCompanion "/path/to/World of Warcraft/_forever_/Interface/AddOns/"
```

Follow the [setup guide](./docs/steam-setup.md) to add WoW and the controller layout to Steam, then start WoW from Steam. To check that it works, press <kbd>R4</kbd>. By default, it opens the map.

Use this add-on together with [Gamepad Auto Bars](https://github.com/andornaut/GamepadAutoBars). This one lets you choose what the back buttons do and switches modes. The other one fills your gamepad bars. Each also works on its own.

To update, replace the add-on folder and restart WoW. If the changelog says that the Steam layout has changed, [copy the layout](./docs/steam-setup.md#install-the-layout) again.

## Usage

### Controls

The add-on's layout is based on Steam's Desktop Layout. It has the same two modes but starts in gamepad mode. The add-on can't tell which layout you've selected. Here are the default controls in gamepad mode:

| Control                                    | Action                                                   |
| ------------------------------------------ | -------------------------------------------------------- |
| Right pad                                  | Move the mouse                                           |
| Left pad                                   | Swipe up or down to zoom                                 |
| Tap or press either pad once               | Left click, which selects                                |
| Tap or press either pad twice              | Right click, which uses                                  |
| <kbd>L4</kbd>                              | Auto-run                                                 |
| <kbd>L5</kbd>                              | Travel                                                   |
| <kbd>R4</kbd>                              | Map                                                      |
| <kbd>R5</kbd>                              | Bags                                                     |
| Hold <kbd>View</kbd>                       | Open this add-on's options                               |
| Hold <kbd>Menu</kbd>                       | Switch to desktop mode and WoW's mouse and keyboard mode |
| All others, and a short press of those two | WoW's usual controls                                     |

In desktop mode, you get Steam's usual controls. Hold <kbd>Menu</kbd> to switch both Steam and WoW back to gamepad mode.

Travel asks WoW to summon a random favorite mount. Press it again to dismount. If you can't mount where you are, Travel tries Travel Form or Ghost Wolf. Without a usable mount or a known travel spell, the button does nothing.

### Switching modes

Hold <kbd>Menu</kbd> until you see the new mode on screen, then let go. This turns WoW's Gamepad (Alpha) mode on or off. WoW takes a few seconds to reload its interface each time. Wait for it before you hold <kbd>Menu</kbd> again, or WoW misses the second switch. If Steam and WoW end up in different modes, hold <kbd>Menu</kbd> once more.

WoW can't switch modes in combat. If you hold <kbd>Menu</kbd> during a fight, wait for the notice after combat. Click or press a key such as <kbd>Space</kbd> to finish the switch.

If Steam starts in gamepad mode but WoW still expects a mouse and keyboard, wait two seconds after login or reload, then press a gamepad button to switch WoW to gamepad mode.

### Clicks

In gamepad mode, tap or press either pad once to select a target. Tap or press twice within 250 ms to interact. Windows and buttons still respond to clicks as usual.

In gamepad mode, the add-on turns off WoW's "Interact on Left Click" option. Leave it off so WoW handles left clicks for ground spells and camera drags.

The add-on restores your previous setting when you switch to mouse and keyboard mode. If you used the option before, turn it back on manually after removing the add-on in gamepad mode.

Adjust the pad controls, haptics, sensitivity and tap timing in Steam. The add-on can't change them.

### Check your controller

Type `/scc` and look under **Setup** to see whether WoW detects a gamepad. Press a back button and check **Last back button key**. The add-on records the shortcut even when the options are closed.

The display works in both modes. It also recognizes the same shortcuts from a keyboard and ignores an extra <kbd>Alt</kbd> if WoW reports one.

If you reconnect the controller or wake your computer, check that WoW sees the gamepad again. If Steam is in gamepad mode, press a gamepad button to get WoW back into that mode.

## Configuration

Outside combat, open the options by holding <kbd>View</kbd>, with `/scc` or from the add-on menu by the minimap. The options apply to every character on your account.

| Option                                                                                 | Choices                                                                                                                                                         |
| -------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| <kbd>L4</kbd>, <kbd>L5</kbd>, <kbd>R4</kbd>, <kbd>R5</kbd> and holding <kbd>View</kbd> | Achievements, Auto-run, Bags, Calendar, Character, Friends, Group finder, Guild, Map, Open this add-on's options, Quest log, Spellbook, Talents, Travel or None |
| Reset to defaults                                                                      | Resets every option on the page. Choose it, then "Press again to reset"                                                                                         |

[![Options](./screenshots/options.png)](./screenshots/options.png)

Choose **None** to make a button do nothing. For **Travel** and **Achievements**, point to the selected action to see when you can use it.

### Keys sent by the layout

| Control                              | Key                                             |
| ------------------------------------ | ----------------------------------------------- |
| <kbd>L4</kbd>                        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F5</kbd>  |
| <kbd>L5</kbd>                        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F6</kbd>  |
| <kbd>R4</kbd>                        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F7</kbd>  |
| <kbd>R5</kbd>                        | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F8</kbd>  |
| Hold <kbd>Menu</kbd> in gamepad mode | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F9</kbd>  |
| Hold <kbd>Menu</kbd> in desktop mode | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F10</kbd> |
| Hold <kbd>View</kbd> in gamepad mode | <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>F4</kbd>  |

The add-on overrides your bindings for the keys it uses. To get your bindings back, disable Steam Controller Companion in WoW's add-on list.

## Developing

Requires Docker and GNU Make.

```bash
make check    # tests and lint, in containers
make test     # Lua tests
make lint     # luacheck, Prettier, markdownlint and shellcheck
make package  # build dist/SteamControllerCompanion-<version>.zip and its .sha256 checksum (requires zip and sha256sum)
```

`npm install` adds a commit hook that formats the staged files with Prettier.

The [tests](./tests) use a [stand-in for WoW's API](./tests/wow.lua). They also check that the bundled Steam layout sends the keys the add-on expects for all four back buttons, View and both Menu holds. Run [`scripts/compare-layout`](./scripts/compare-layout) to compare the add-on's layout to the Desktop Layout on your computer.

After you add or edit Lua files in the `AddOns` folder, type `/reload` in WoW. Restart WoW to pick up new images.

Edit the icon in [`media/icon.svg`](./media/icon.svg). WoW skips pixels when it shrinks large images, so the icon can look grainy in the add-on list. Use these commands to make a 64 × 64 TGA for WoW and a PNG for the add-on sites.

```bash
rsvg-convert -w 1024 media/icon.svg \
  | convert - -resize 64x64 -alpha set -orient TopLeft -depth 8 -compress none SteamControllerCompanion/Icon.tga
rsvg-convert -w 400 media/icon.svg -o media/logo.png # For the add-on sites
```

### Releasing

Set `Version` in [SteamControllerCompanion.toc](./SteamControllerCompanion/SteamControllerCompanion.toc). Bring `main` up to date, then tag it and push the tag. Use the same semantic version prefixed by `v`. The [release workflow](.github/workflows/release.yml) fails if the versions differ.

The workflow builds the archive and creates a GitHub release. It can also upload the archive to CurseForge and Wago Addons.

```bash
git tag -a v0.0.1 -m "Release v0.0.1"
git push origin v0.0.1
```

Set a repository variable and a secret for each site. The workflow skips any site whose project ID is missing.

- CurseForge uses `CURSEFORGE_PROJECT_ID` and `CURSEFORGE_TOKEN`
- Wago Addons uses `WAGO_PROJECT_ID` and `WAGO_TOKEN`

[docs/curseforge-submission.md](./docs/curseforge-submission.md) has the text and values to enter on both sites, including for manual uploads. After editing the description, paste it into both pages.

This add-on is not affiliated with Blizzard Entertainment or Valve.
