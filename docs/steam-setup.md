# Set up WoW and the layout in Steam

You'll need Steam and a 2026 Steam Controller.

Start WoW from Steam so the layout applies only to WoW. Your other games and desktop keep their usual controls.

1. Copy the add-on into WoW's `AddOns` folder
2. Copy `controller_neptune_steam_controller_companion.vdf` from the add-on's `SteamLayout` folder to `controller_base/templates` in your Steam folder. Restart Steam
3. In Steam, add Battle.net as a non-Steam game. You can rename it to World of Warcraft
4. Open the game's controller settings in Steam. Choose the "World of Warcraft Forever - Steam Controller Companion" template. Leave Steam's Desktop Layout as it is
5. Launch the game from Steam. If WoW doesn't open, click Play in Battle.net

Press <kbd>R4</kbd> in WoW. If the map doesn't open, select the template again.

When an update changes the layout, copy the file again and restart Steam.

See the [default controls](../README.md#controls) or type `/scc` in WoW to change them.

## Linux

We've only tested this setup on Linux.

If each button press registers twice, WoW may be picking up both the physical controller and Steam's virtual gamepad. Add this line to the game's launch options in Steam to hide the physical controller.

```text
PROTON_DISABLE_HIDRAW=0x28DE/0x1302,0x28DE/0x1303,0x28DE/0x1304 %command%
```

To automate setup on Linux, see the [Ansible role](https://github.com/andornaut/ansible-ctrl/tree/main/roles/games).
