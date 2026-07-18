# Compatibility Baseline

This project follows the official RedLoader template and documentation inspected on 2026-07-17.

| Component | Version | Evidence and use |
| --- | --- | --- |
| RedLoader | `0.8.6` | Latest official GitHub release at project creation; pinned as `loaderVersion` in `manifest.json`. |
| RedLoader.Templates | `1.2.7` | Latest official NuGet template package; its project targets `net6` and uses the `_RedLoader/net6` and `_RedLoader/Game` paths. |
| .NET SDK | `6.0.424` | Verified build SDK in the CrossOver build bottle; the official template targets `net6` and requires .NET 6. |
| Sons of the Forest | Not pinned | The infrastructure-only scaffold does not pin `gameVersion`; verify the installed game and RedLoader-generated assemblies before publishing. |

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

## Lifecycle API used

The mod derives from `SonsSdk.SonsMod` and overrides only the official lifecycle methods:

- `OnInitializeMod()` writes `Rabbit Hatchery Mod loaded.`.
- `OnDeinitializeMod()` writes `Rabbit Hatchery Mod unloaded.`.

No update callbacks, scene callbacks, SDK event subscriptions, Harmony patching, prefab work, asset loading, UI, commands, or game-specific types are used.

## Official sources

- [RedLoader repository](https://github.com/ToniMacaroni/RedLoader)
- [RedLoader 0.8.6 release](https://github.com/ToniMacaroni/RedLoader/releases/tag/0.8.6)
- [RedLoader.Templates repository](https://github.com/ToniMacaroni/RedLoader.Templates)
- [RedLoader.Templates 1.2.7 package](https://www.nuget.org/packages/RedLoader.Templates/1.2.7)
- [Creating mods](https://tonimacaroni.github.io/RedLoader/articles/creating-mods.html)
- [Installing mods](https://tonimacaroni.github.io/RedLoader/articles/installing-mods.html)
