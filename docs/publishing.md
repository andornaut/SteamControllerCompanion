# Publishing

Use these details on [CurseForge](https://authors.curseforge.com) and [Wago Addons](https://addons.wago.io/developers).

## Project

| Field                 | Value                                                               |
| --------------------- | ------------------------------------------------------------------- |
| Name                  | Steam Controller Companion                                          |
| Logo                  | [`media/logo.png`](../media/logo.png), 400x400                      |
| Main category         | Miscellaneous                                                       |
| Additional categories | None                                                                |
| License               | MIT                                                                 |
| Source                | `https://github.com/andornaut/SteamControllerCompanion`             |
| Issues                | `https://github.com/andornaut/SteamControllerCompanion/issues`      |
| Description           | [`add-on-page.md`](./add-on-page.md) without its title, as Markdown |
| Screenshots           | None yet                                                            |

Summary

```text
Choose what the back buttons do in WoW Forever. Hold Menu to switch Steam and WoW from gamepad to mouse and keyboard or back again. Requires Steam and a 2026 Steam Controller.
```

## File

Run `make package` to build the archive or download it from the GitHub release.

| Field        | Value                                                                      |
| ------------ | -------------------------------------------------------------------------- |
| File         | `dist/SteamControllerCompanion-<version>.zip`                              |
| Display name | `SteamControllerCompanion-<version>`                                       |
| Release type | Release on CurseForge, Stable on Wago                                      |
| Game version | WoW Forever 1.60.1, which is `Interface` 16001 in the add-on's `.toc` file |
| Changelog    | "First release." for the first release, then the GitHub release notes      |

List any changes to the Steam layout in the changelog so players know when to copy the file again.

## Automatic uploads

To upload each release automatically, set the project ID and API key for each site as described in [Releasing](../README.md#releasing). The workflow skips sites without a project ID. Upload the file to those sites by hand.
