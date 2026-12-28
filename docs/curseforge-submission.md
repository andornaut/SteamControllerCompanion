# CurseForge submission

Create the project on [CurseForge](https://authors.curseforge.com) and fill in the form from top to bottom with the values below. For Wago Addons, see the [Wago submission guide](./wago-submission.md).

Nothing has been released yet, so everything here describes the first release, 0.0.1.

## Project details

| Field                 | Value                                                          |
| --------------------- | -------------------------------------------------------------- |
| Game                  | World of Warcraft                                              |
| Class                 | Addons                                                         |
| Name                  | `Steam Controller Companion`                                   |
| Summary               | See [Summary](#summary)                                        |
| Description           | See [Description](#description)                                |
| Main category         | Miscellaneous                                                  |
| Additional categories | None. CurseForge allows up to four                             |
| Logo                  | [`media/logo.png`](../media/logo.png), a 400 × 400 PNG         |
| License               | MIT License                                                    |
| Project distribution  | Allow distribution to 3rd party                                |
| Source                | `https://github.com/andornaut/SteamControllerCompanion`        |
| Issues                | `https://github.com/andornaut/SteamControllerCompanion/issues` |
| Additional images     | None yet. Add a screenshot of the `/scc` options later         |

### Summary

One line of up to 256 characters. CurseForge prefers a single sentence that doesn't repeat the description.

```text
Choose what the back buttons of the 2026 Steam Controller do in WoW Forever, and switch Steam and WoW between gamepad and mouse and keyboard together.
```

### Description

Choose Markdown in the list above the editor, then paste this. CurseForge wants links to other projects at the bottom, and doesn't allow links to downloads hosted elsewhere.

```markdown
Steam Controller Companion lets you choose what the four back buttons do in World of Warcraft: Forever. It also keeps WoW's controls in step with Steam when you switch between gamepad and mouse and keyboard.

**You'll need Steam and a 2026 Steam Controller.**

## Features

- Set L4, L5, R4 and R5 to open your map, bags, calendar, achievements, talents, guild, character panel, spellbook, quest log, group finder or friends list. You can also use them to toggle auto-run or to travel by mount, Travel Form or Ghost Wolf
- Move the pointer with the right pad and zoom with the left pad. Tap or press either pad once to select something or twice to use it
- Hold Menu to switch both Steam and WoW from gamepad to mouse and keyboard or back again
- Hold View to open WoW's gamepad bar editor or this add-on's options

## Setup

The add-on includes a Steam controller layout that sends the shortcuts the add-on uses. Follow the [setup guide](https://github.com/andornaut/SteamControllerCompanion/blob/main/docs/steam-setup.md) to add WoW and the layout to Steam.

Type `/scc` in WoW to change your settings, check whether WoW sees a gamepad or see the last back button shortcut that WoW received.

After an update, check the changelog to see if the Steam layout has changed. If it has, copy the layout again.

## Good to know

- WoW reloads its interface each time you switch modes. Wait for it to finish before you hold Menu again
- WoW can't switch modes in combat. Wait for the notice after the fight, then click or press a key such as Space to finish the switch
- The add-on turns off WoW's "Interact on Left Click" option in gamepad mode, so that one tap only selects. It restores your setting in mouse and keyboard mode

## More

[Read the full guide, browse the source or report a problem on GitHub](https://github.com/andornaut/SteamControllerCompanion).

[Gamepad Auto Bars](https://github.com/andornaut/GamepadAutoBars) fills WoW's gamepad bars for you. You can use either add-on on its own or both together.

This add-on is not affiliated with Blizzard Entertainment or Valve.
```

## File

Run `make package` to build the archive or download it from the GitHub release.

| Field            | Value                                                                      |
| ---------------- | -------------------------------------------------------------------------- |
| File             | `dist/SteamControllerCompanion-<version>.zip`                              |
| Display name     | `SteamControllerCompanion-<version>`                                       |
| Release type     | Release                                                                    |
| Game version     | WoW Forever 1.60.1, which is `Interface` 16001 in the add-on's `.toc` file |
| Changelog        | `First release.` for 0.0.1, then the GitHub release notes, as Markdown     |
| Related projects | None. Gamepad Auto Bars is optional                                        |

List any changes to the Steam layout in the changelog so players know when to copy the file again.

## After approval

Set the project ID and API key as described in [Releasing](../README.md#releasing) to upload later releases automatically. Without the project ID, the workflow skips CurseForge and you need to upload the file by hand.

After you edit the summary or description here, paste it into CurseForge and Wago Addons again.

CurseForge's rules are in its [project guide](https://support.curseforge.com/support/solutions/articles/9000197241-moderation-policies) and [moderation policies](https://support.curseforge.com/en/support/solutions/articles/9000197279-moderation-policies).
