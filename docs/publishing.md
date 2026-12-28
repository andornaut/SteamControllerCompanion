# Publishing

What to enter on [CurseForge](https://authors.curseforge.com) and [Wago Addons](https://addons.wago.io/developers).

## Project

| Field                 | Value                                                               |
| --------------------- | ------------------------------------------------------------------- |
| Name                  | Steam Controller Companion                                          |
| Logo                  | None yet. CurseForge takes 400x400                                  |
| Main category         | Miscellaneous                                                       |
| Additional categories | None                                                                |
| License               | MIT                                                                 |
| Source                | `https://github.com/andornaut/SteamControllerCompanion`             |
| Issues                | `https://github.com/andornaut/SteamControllerCompanion/issues`      |
| Description           | [`add-on-page.md`](./add-on-page.md) without its title, as Markdown |
| Screenshots           | None yet                                                            |

Summary:

```text
Steam Controller Companion is an add-on for World of Warcraft: Forever that lets you choose what the back buttons of the 2026 Steam Controller do. It also switches WoW between gamepad and mouse mode together with Steam. It needs the 2026 Steam Controller and Steam.
```

## File

Run `make package` to build the archive, or download it from the GitHub release.

| Field        | Value                                                                      |
| ------------ | -------------------------------------------------------------------------- |
| File         | `dist/SteamControllerCompanion-<version>.zip`                              |
| Display name | `SteamControllerCompanion-<version>`                                       |
| Release type | Release on CurseForge, Stable on Wago                                      |
| Game version | WoW Forever 1.60.1, which is `Interface` 16001 in the add-on's `.toc` file |
| Changelog    | "First release." for the first release, then the GitHub release notes      |

Mention any changes to the Steam layout in the changelog because players copy the file themselves.

## Automatic uploads

The release workflow can upload each new version. For each site, set the project ID and API key as described under [Releasing](../README.md#releasing). Without the ID, the workflow skips that site and you need to upload the file by hand.
