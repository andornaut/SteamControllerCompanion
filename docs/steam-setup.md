# Set up WoW and the layout in Steam

Start WoW from Steam so the layout applies only to WoW. Your other games and desktop keep their usual controls.

## Install the layout

1. Copy `controller_neptune_steam_controller_companion.vdf` from the add-on's `SteamLayout` folder to `controller_base/templates` in your Steam folder
2. Restart Steam

Repeat these steps when an update changes the layout.

## Set up the game

1. In Steam, add Battle.net as a non-Steam game. You can rename it to World of Warcraft
2. In the shortcut's controller settings, choose the "World of Warcraft Forever - Steam Controller Companion" template. Leave Steam's Desktop Layout unchanged
3. Start Battle.net from Steam. If WoW doesn't open, click Play in Battle.net

To check the default setup in gamepad mode, press <kbd>R4</kbd> in WoW. The map should open.

If nothing happens, type `/scc` outside combat and check the action assigned to <kbd>R4</kbd>. Under **Setup**, check that WoW detects a gamepad and lists <kbd>R4</kbd> as the last back button key. If the key is missing, check the template on the Battle.net shortcut.
