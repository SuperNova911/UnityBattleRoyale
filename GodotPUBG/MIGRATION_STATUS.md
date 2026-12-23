# Migration status

## Safety boundary

- Original project remains under `UnityPUBG/`; this Godot port is additive under `GodotPUBG/`.
- Do not delete Unity scenes, prefabs, `.meta` files, ScriptableObjects, source models or Photon settings during migration.
- Keep Unity as the reference build until each Godot feature has a documented parity test and user-approved handoff.

## Port ledger

| Subsystem | Current Unity behavior mapped | Godot status | Gate before calling it migrated |
| --- | --- | --- | --- |
| Main menu/name | Photon connect flow and persisted nickname | Prototype menu and local player name | Implement online room flow and save preference |
| Movement/combat | Rigidbody movement, drop/fly, aim/attack, weapon data | WASD/arrows, touch D-pad, projectile, shield-first health in blockout arena | Match movement, drop/landing, melee/ranged cooldown, ammo, death/drop tests |
| Inventory/loot | Item stacks, rarity, backpack, armor, consumables, spawn weights | Not ported | Convert all data assets and pass stack/loot/spawn tests |
| World/ring | Unity scenes, terrain, spawn points, rounds, minimap | Flat test arena only | Decide shipping scene; convert terrain/assets and validate ring/camera/spawn positions |
| Online play | Photon Cloud rooms, RPC, ownership, scene sync | Not ported | Select host/backend/relay/matchmaking architecture and test reconnect/authority |
| Android | Unity 2019 Android configuration | Not exported | Install Godot export templates/SDK, set package/signing, test physical devices |

This is a playable migration slice, not a complete game port or a release APK.