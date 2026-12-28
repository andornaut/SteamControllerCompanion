# Set up WoW and the layout in Steam

You need the 2026 Steam Controller and Steam.

You start WoW from Steam, and Steam uses our controller layout only while you play. Your other games and your desktop controls don't change.

1. Copy the add-on into WoW's `AddOns` folder
2. Copy `controller_neptune_steam_controller_companion.vdf` from the add-on's `SteamLayout` folder into the `controller_base/templates` folder where Steam is installed, then restart Steam
3. In Steam, add Battle.net as a non-Steam game. You can rename it to World of Warcraft
4. Open that game's controller settings in Steam and choose the "World of Warcraft Forever - Steam Controller Companion" template. Leave Steam's Desktop Layout alone
5. Start the game from Steam, then press Play in Battle.net if WoW doesn't open

In WoW, press <kbd>R4</kbd> to check that the map opens. If it doesn't, choose the template again. When an update changes the layout, copy the file again and restart Steam.

The [README](../README.md#controls) lists the controls. Enter `/scc` in WoW to change them.

We've only tested this on Linux.

## If buttons act twice on Linux

WoW can see the controller twice and get every button past the layout. To prevent that, add this line to the game's launch options in Steam:

```text
SDL_GAMECONTROLLER_IGNORE_DEVICES=0x28de/0x1302,0x28de/0x1303,0x28de/0x1304 PROTON_DISABLE_HIDRAW=0x28DE/0x1302,0x28DE/0x1303,0x28DE/0x1304 %command%
```

If only the pads work, put `SDL_GAMECONTROLLER_ALLOW_STEAM_VIRTUAL_GAMEPAD=1` in front of that line.

For an automated setup on Linux, see this [Ansible role](https://github.com/andornaut/ansible-ctrl/tree/main/roles/games).
