# CurseForge submission

These settings follow the order of the [CurseForge submission form](https://authors.curseforge.com/#/projects/1911970). [Wago Addons](#wago-addons) uses the same text.

## Project

| Field                 | Value                                                          |
| --------------------- | -------------------------------------------------------------- |
| Name                  | Steam Controller Companion                                     |
| Summary               | [Copy from below](#summary)                                    |
| Description           | [Copy from below](#description), as Markdown                   |
| Logo                  | [`media/logo.png`](../media/logo.png), 400x400                 |
| Main category         | Miscellaneous                                                  |
| Additional categories | None                                                           |
| License               | MIT License                                                    |
| Project distribution  | Allow distribution to 3rd party                                |
| Comments              | On                                                             |
| Source                | `https://github.com/andornaut/SteamControllerCompanion`        |
| Issues                | `https://github.com/andornaut/SteamControllerCompanion/issues` |
| Automatic Packaging   | Off                                                            |
| Images                | [`options.png`](../screenshots/options.png)                    |

### Summary

Use one line of up to 256 characters. Don't repeat the description.

```text
Choose what the back buttons of the 2026 Steam Controller do in WoW Forever, and switch Steam and WoW between gamepad and mouse and keyboard together.
```

### Description

The description below is for version 0.0.1. On CurseForge, put links to other projects at the end. Don't link to downloads hosted elsewhere.

```markdown
Steam Controller Companion is an add-on for World of Warcraft: Forever that lets you choose what the four back buttons of the 2026 Steam Controller do. It also switches Steam and WoW between gamepad mode and mouse and keyboard mode together.

## Features

- Set the back buttons (L4, L5, R4 and R5) to open your map, bags, calendar, achievements, talents, guild, character panel, spellbook, quest log, group finder or friends list
- Use a back button to toggle auto-run or to travel by mount, Travel Form or Ghost Wolf
- Move the pointer with the right pad and zoom with the left. Tap or press either pad once to select something or twice to use it
- Hold Menu to switch both Steam and WoW between gamepad mode and mouse and keyboard mode
- Hold View to open this add-on's options. You can also assign any back button action to View (hold)

## Getting started

You need Steam and a 2026 Steam Controller.

Install the add-on, then follow the [setup guide](https://github.com/andornaut/SteamControllerCompanion/blob/main/docs/steam-setup.md) to install the layout and start WoW from Steam.

Outside combat, type `/scc` to open the options. Under **Setup**, you can see whether WoW detects a gamepad and which back button shortcut it received last.

After an update, copy the layout again in case it has changed.

## Switching modes

WoW reloads its interface each time you switch modes. Wait for it to finish before you hold Menu again.

If you hold Menu in combat, WoW can't switch modes right away. Wait for the notice after the fight, then click or press a key such as Space to finish the switch.

In gamepad mode, the add-on turns off WoW's **Interact on Left Click** option so a single tap only selects a target. It restores your setting in mouse and keyboard mode.

## More

To fill WoW's gamepad bars automatically, use [Gamepad Auto Bars](https://www.curseforge.com/wow/addons/gamepad-auto-bars).

See [GitHub](https://github.com/andornaut/SteamControllerCompanion) for the full guide, source code and issue tracker.

This add-on is not affiliated with Blizzard Entertainment or Valve.
```

## File

Download the archive from the GitHub release, or run `make package` to build it.

| Field          | Value                                                                                            |
| -------------- | ------------------------------------------------------------------------------------------------ |
| File           | `SteamControllerCompanion-<version>.zip`                                                         |
| Display name   | `SteamControllerCompanion-<version>`                                                             |
| Release type   | Release                                                                                          |
| Release option | Publish this file automatically once approved                                                    |
| Game version   | WoW Forever 1.60.1 and 1.60.2, which are `Interface` 16001 and 16002 in the add-on's `.toc` file |
| Changelog      | Copy the GitHub release notes as Markdown                                                        |

Before CurseForge approves the project, archive the old file as soon as you upload the new one. After project approval, wait until the new file is marked **Approved** before archiving the old one.

## Wago Addons

Enter the same values on [Wago Addons](https://addons.wago.io/developers), except that the release type is Stable.

## Automatic uploads

To upload releases automatically, [configure the release workflow](../README.md#releasing) for each site. If you omit a site's project ID, upload the file there by hand.

The workflow uses the GitHub release notes as the changelog. It doesn't update the summary, description or images.

Leave CurseForge's Automatic Packaging off to avoid uploading a second file for each release. The repository includes a `.pkgmeta` file in case we turn it on later.
