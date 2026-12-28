---
id: steam-0001
title: Improve controller setup, travel and button choices
status: done
approved: User requested every proposed improvement except localization
---

## Scope

Show gamepad detection and the last back button key, recover after reconnecting, check the Steam layout and add four button choices. Choose a travel spell when mounting is unavailable.

## Decisions

Use WoW's own left click for ground spells when "Interact on Left Click" is off. Only the player changes that setting.

## Verification

Run `make check` and `make package`. Check the seven shortcuts against the bundled layout and simulate reconnecting during a Menu hold and in combat.

## Outcome

All 39 tests passed. The layout test caught all seven changed keys, a missing modifier, swapped buttons, a changed hold and a reversed mode switch in isolated copies.
