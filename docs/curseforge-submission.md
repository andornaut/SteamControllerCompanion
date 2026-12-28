# CurseForge submission

What to enter for Steam Controller Companion on [CurseForge](https://authors.curseforge.com/#/projects/1911970), in the order of its forms. [Wago Addons](#wago-addons) uses the same text.

The description and changelog are for version 0.0.1.

## Project

| Field                 | Value                                                                                  |
| --------------------- | -------------------------------------------------------------------------------------- |
| Name                  | Steam Controller Companion                                                             |
| Summary               | [Copy from below](#summary)                                                            |
| Description           | [Copy from below](#description), as Markdown                                           |
| Logo                  | [`media/logo.png`](../media/logo.png), 400x400                                         |
| Main category         | Miscellaneous                                                                          |
| Additional categories | None                                                                                   |
| License               | MIT License                                                                            |
| Project distribution  | Allow distribution to 3rd party                                                        |
| Source                | `https://github.com/andornaut/SteamControllerCompanion`                                |
| Issues                | `https://github.com/andornaut/SteamControllerCompanion/issues`                         |
| Images                | [`switch.png`](../screenshots/switch.png), [`options.png`](../screenshots/options.png) |

### Summary

One line of up to 256 characters that doesn't repeat the description:

```text
Choose what the back buttons of the 2026 Steam Controller do in WoW Forever, and switch Steam and WoW between gamepad and mouse and keyboard together.
```

### Description

CurseForge wants links to other projects at the bottom and doesn't allow links to downloads hosted elsewhere.

```markdown
Steam Controller Companion is an add-on for World of Warcraft: Forever that lets you choose what the four back buttons of the 2026 Steam Controller do. It also switches Steam and WoW between gamepad mode and mouse and keyboard mode together.

## Features

- Set L4, L5, R4 and R5 to open your map, bags, calendar, achievements, talents, guild, character panel, spellbook, quest log, group finder or friends list. You can also use them to toggle auto-run or to travel by mount, Travel Form or Ghost Wolf
- Move the pointer with the right pad and zoom with the left pad. Tap or press either pad once to select something or twice to use it
- Hold Menu to switch both Steam and WoW from gamepad to mouse and keyboard or back again
- Hold View to open this add-on's options, or set it to any of the actions above

## Getting started

You need Steam and a 2026 Steam Controller.

Install the add-on, then follow the [setup guide](https://github.com/andornaut/SteamControllerCompanion/blob/main/docs/steam-setup.md) to add WoW and the included controller layout to Steam. Start WoW from Steam and press R4 to open the map.

Enter `/scc` to open the options. They also show whether WoW sees a gamepad and the last back button shortcut that WoW received.

After an update, check the changelog to see if the Steam layout has changed. If it has, copy the layout again.

## Switching modes

WoW reloads its interface each time you switch modes. Wait for it to finish before you hold Menu again.

WoW can't switch modes in combat. Wait for the notice after the fight, then click or press a key such as Space to finish the switch.

In gamepad mode, the add-on turns off WoW's "Interact on Left Click" option, so that one tap only selects. It restores your setting in mouse and keyboard mode.

## More

To fill WoW's gamepad bars automatically, see the separate add-on [Gamepad Auto Bars](https://github.com/andornaut/GamepadAutoBars). Each add-on also works on its own.

The [source and the full guide](https://github.com/andornaut/SteamControllerCompanion) are on GitHub, where you can also report problems.

This add-on is not affiliated with Blizzard Entertainment or Valve.
```

## File

Download the archive from the GitHub release, or run `make package` to build it.

| Field        | Value                                                                                            |
| ------------ | ------------------------------------------------------------------------------------------------ |
| File         | `SteamControllerCompanion-<version>.zip`                                                         |
| Display name | `SteamControllerCompanion-<version>`                                                             |
| Release type | Release                                                                                          |
| Game version | WoW Forever 1.60.1 and 1.60.2, which are `Interface` 16001 and 16002 in the add-on's `.toc` file |
| Changelog    | [Copy from below](#changelog), as Markdown                                                       |

Archive the old file only once CurseForge shows the new one as Approved.

### Changelog

List any changes to the Steam layout so players know when to copy it again.

```markdown
First release.
```

## Wago Addons

Enter the same values on [Wago Addons](https://addons.wago.io/developers), except that the release type is Stable.

## Automatic uploads

The release workflow can upload each new version to both sites. For each site, set the project ID and API key as described under [Releasing](../README.md#releasing). Without the ID, the workflow skips that site and you need to upload the file by hand. It uses the GitHub release notes as the changelog, and it doesn't change the summary, description or images.
