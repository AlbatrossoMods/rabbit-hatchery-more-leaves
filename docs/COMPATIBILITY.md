# Compatibility Baseline

This project follows the official RedLoader template and documentation inspected on 2026-07-17. The Rabbit Hutch food-capacity implementation is compiled against the local baseline below.

| Component | Version | Evidence and use |
| --- | --- | --- |
| RedLoader | `0.8.6` | Latest official GitHub release at project creation; pinned as `loaderVersion` in `manifest.json`. |
| RedLoader.Templates | `1.2.7` | Latest official NuGet template package; its project targets `net6` and uses the `_RedLoader/net6` and `_RedLoader/Game` paths. |
| .NET SDK | `6.0.424` | Verified build SDK in the CrossOver build bottle; the official template targets `net6` and requires .NET 6. |
| Sons of the Forest | Steam build `20228174` | Local game metadata used to verify `BreedingStructure`, `InWorldLayoutItemGroup.TryAddItem(ItemInstance, int, int)`, writable `_maxAmount`, and `ItemInstanceManager.SetItemMaxCount`. `manifest.json` does not declare `gameVersion`; recheck after game updates. |

## Verified CrossOver setup

The build was verified with the game in the existing Steam bottle and .NET SDK `6.0.424` in a separate `win10_64`/`win64` bottle named `Rabbit Hatchery Build`. The SDK is installed at `C:\dotnet\dotnet.exe`; the project passes the game bottle path to MSBuild through `SOTF_GAME_DIR_WIN` and checks the host-side game path through `SOTF_GAME_DIR`.

## External compile-time assemblies

The project resolves references through `SOTF_GAME_DIR` / MSBuild `GameDir`:

```text
${SOTF_GAME_DIR}/_RedLoader/net6/RedLoader.dll
${SOTF_GAME_DIR}/_RedLoader/net6/SonsSdk.dll
${SOTF_GAME_DIR}/_RedLoader/Game/*.dll
```

The reference list mirrors `RedLoader.Templates 1.2.7`. Every reference is marked `Private=false`, and `scripts/package.sh` copies only the mod DLL and manifest into the final ZIP.

## Lifecycle and interaction patch

The mod derives from `SonsSdk.SonsMod` and uses these lifecycle methods:

- `OnInitializeMod()` only writes a load message.
- `OnSdkInitialized()` installs one Harmony prefix for `InWorldLayoutItemGroup.TryAddItem(ItemInstance, int, int)`.
- `OnDeinitializeMod()` removes that mod's Harmony patches and writes an unload message.

The prefix routes only an item-add attempt to `RabbitHatcheryFeature`. The feature gets the parent `BreedingStructure`, compares the layout group with `_foodStorage`, and confirms that the requested item matches the group's item ID. Before the stock method continues, it sets the group's `_maxAmount` and its available item-manager maximum to `500`. It never reads or changes `_rabbitStorage`.

No update callbacks, scene callbacks, SDK event subscriptions, prefab work, asset loading, UI, commands, custom networking, serializer changes, or broad storage patches are used. The stock client request, host authority, Bolt replication, and save flow are unchanged.

## Multiplayer and runtime status

The first leaf-add interaction on each modded machine raises the local Rabbit Hutch food capacity and counter maximum to 500. For clients to add leaves beyond 12, the host and all active clients need the mod: an unmodded client retains the stock local 12-leaf capacity check before it sends the stock request to the host. With host-only installation, the host can use the larger local capacity, but vanilla clients are limited to that stock check.

The Release build and static project checks are verified for this baseline. A manual single-player save/load check added 150 leaves after the first interaction and then removed them all; the counter remained correct. The maximum of an untouched saved Hutch can still display 12 until its first leaf-add interaction. Multiplayer and rabbit-consumption behavior have not been tested and are not claimed here.

## Official sources

- [RedLoader repository](https://github.com/ToniMacaroni/RedLoader)
- [RedLoader 0.8.6 release](https://github.com/ToniMacaroni/RedLoader/releases/tag/0.8.6)
- [RedLoader.Templates repository](https://github.com/ToniMacaroni/RedLoader.Templates)
- [RedLoader.Templates 1.2.7 package](https://www.nuget.org/packages/RedLoader.Templates/1.2.7)
- [Creating mods](https://tonimacaroni.github.io/RedLoader/articles/creating-mods.html)
- [Installing mods](https://tonimacaroni.github.io/RedLoader/articles/installing-mods.html)
