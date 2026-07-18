# Rabbit Hatchery Mod

Rabbit Hatchery Mod is a Sons of the Forest mod for RedLoader that raises the Rabbit Hutch food leaf capacity from 12 to 500. It changes only the food storage attached to a `BreedingStructure`; rabbit storage is not changed.

The mod has no UI, commands, prefab or asset changes, custom networking, serializer changes, breeding changes, or food-consumption changes. The stock storage request, host authority, Bolt replication, and save flow remain responsible for the stored count.

## Requirements

- Windows or CrossOver with Sons of the Forest installed.
- RedLoader installed in the game directory. The generated `_RedLoader` directory must contain the SDK and game assemblies expected by the official template.
- .NET 6 SDK, installed natively or inside the CrossOver build bottle. The project targets `net6`, matching the official RedLoader template.
- Git Bash, WSL, or another Bash environment for the scripts in `scripts/`.
- `jq`, `zip`, and `unzip` for static validation and packaging.

The compatibility baseline recorded on 2026-07-17 is:

- RedLoader release: `0.8.6`.
- RedLoader template: `RedLoader.Templates 1.2.7`.
- Target framework: `net6` / .NET 6 SDK.
- Sons of the Forest Steam build: `20228174`.

See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) for the official source links and the reference layout.

## Project layout

```text
RabbitHatcheryMod.sln
src/RabbitHatcheryMod/
  RabbitHatcheryMod.csproj
  RabbitHatcheryMod.cs
  RabbitHatcheryFeature.cs
  ModConfiguration.cs
  Patches/
    RabbitHutchFoodStoragePatch.cs
  manifest.json
scripts/
  check-env.sh
  restore.sh
  crossover-dotnet.sh
  build.sh
  build-debug.sh
  build-release.sh
  package.sh
  deploy.sh
  clean.sh
  validate-project.sh
  validate-manifest.sh
  validate-archive.sh
  validate-gitignore.sh
  verify.sh
docs/COMPATIBILITY.md
dist/
```

`bin/`, `obj/`, generated DLL/PDB files, local game files, staging directories, and ZIP archives are ignored by Git.

## Configure the game path

Set `SOTF_GAME_DIR` to the directory that directly contains `SonsOfTheForest.exe`.

PowerShell:

```powershell
$env:SOTF_GAME_DIR = 'C:\Program Files (x86)\Steam\steamapps\common\Sons Of The Forest'
```

Git Bash:

```bash
export SOTF_GAME_DIR='C:/Program Files (x86)/Steam/steamapps/common/Sons Of The Forest'
```

The scripts and MSBuild project reject a path that does not contain `SonsOfTheForest.exe`.

## CrossOver build bottle

The project can build against game files in one bottle while running the SDK from a separate build bottle. The tested setup uses:

```text
Game bottle:  /Users/nikita/Library/Application Support/CrossOver/Bottles/Steam
Build bottle: Rabbit Hatchery Build
SDK:          C:\dotnet\dotnet.exe
```

Set the host path for environment/deploy checks and the Windows path for MSBuild references:

```bash
export CROSSOVER_APP='/Users/nikita/Applications/CrossOver.app'
export CROSSOVER_BOTTLE='Rabbit Hatchery Build'
export DOTNET_CMD="$PWD/scripts/crossover-dotnet.sh"
export SOTF_GAME_DIR='/Users/nikita/Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps/common/Sons Of The Forest'
export SOTF_GAME_DIR_WIN='Y:\Library\Application Support\CrossOver\Bottles\Steam\drive_c\Program Files (x86)\Steam\steamapps\common\Sons Of The Forest'
```

`SOTF_GAME_DIR` is used for host-side executable checks and explicit deploy. `SOTF_GAME_DIR_WIN` is passed to MSBuild inside CrossOver. Verify the SDK wrapper with:

```bash
"$DOTNET_CMD" --info
```

## Check the environment

```bash
bash scripts/check-env.sh
```

This checks the operating environment, .NET 6 SDK, Git, `jq`, ZIP tools, `SOTF_GAME_DIR`, and `SonsOfTheForest.exe`.

## Restore dependencies

```bash
bash scripts/restore.sh
```

The project has no NuGet package dependency for the game SDK. It resolves RedLoader and game assemblies from the external game directory:

```text
${SOTF_GAME_DIR}/_RedLoader/net6/
${SOTF_GAME_DIR}/_RedLoader/Game/
```

Those DLLs are compile-time references only. They are not copied to the package.

## Build

Run restore first, then build the requested configuration:

```bash
bash scripts/build-debug.sh
bash scripts/build-release.sh
```

The Release DLL is written to:

```text
src/RabbitHatcheryMod/bin/Release/net6/RabbitHatcheryMod.dll
```

The build does not copy files into the installed game directory.

## Package

After a Release build:

```bash
bash scripts/package.sh
bash scripts/validate-archive.sh
```

The test installation archive is created at:

```text
dist/RabbitHatcheryMod-0.1.0.zip
```

It contains only the files required by the RedLoader mod layout:

```text
Mods/RabbitHatcheryMod.dll
Mods/RabbitHatcheryMod/manifest.json
```

Extract the archive into the game directory. RedLoader's official installation documentation describes this as extracting the mod ZIP into the Sons of the Forest folder.

## Deploy

Deploy is a dry-run by default. It validates the game executable and build output, then prints the exact copies without changing the game:

```bash
bash scripts/deploy.sh
```

To explicitly copy the Release DLL and manifest into the game directory:

```bash
bash scripts/deploy.sh --apply
```

The applied files are:

```text
${SOTF_GAME_DIR}/Mods/RabbitHatcheryMod.dll
${SOTF_GAME_DIR}/Mods/RabbitHatcheryMod/manifest.json
```

No script installs RedLoader or changes the game automatically.

## Behavior and multiplayer

- The capacity change applies only to Rabbit Hutch food leaves: `12` becomes `500`.
- The Rabbit Hutch retains the stock visual layout of 12 leaf slots. The mod does not add visual slots or assets.
- The first leaf-add interaction on each Rabbit Hutch raises its local food capacity and counter maximum to `500`. The host remains authoritative through the stock storage and Bolt flow.
- An untouched Rabbit Hutch loaded from an existing save can display the stock maximum of `12` until its first leaf-add interaction. Updating that cold display is a known follow-up task.
- In single-player, install the mod normally.
- For multiplayer players to add leaves beyond 12, install the mod on the host and every active client. A vanilla client keeps its local 12-leaf check and may not send an add request after that point.
- With the mod only on the host, the host can use the higher local capacity, but vanilla clients are limited as described above. The mod does not add a separate host-only networking protocol.

Single-player save/load testing verified adding 150 leaves and removing them again after the first interaction; the comprehensive multiplayer matrix has not been executed. The supported baseline is the Steam build and RedLoader version recorded in [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md).

## Remove the mod

Before removing the mod, if a Rabbit Hutch contains more than 12 leaves, let the stock game consume the excess or back up the save. Vanilla behavior may not handle a stored count above 12 as intended after removal.

Close the game and remove only these two installed paths:

```text
${SOTF_GAME_DIR}/Mods/RabbitHatcheryMod.dll
${SOTF_GAME_DIR}/Mods/RabbitHatcheryMod/manifest.json
```

Do not remove `_RedLoader` when removing this mod.

## Clean generated files

```bash
bash scripts/clean.sh
```

This removes the project's `bin/`, `obj/`, package staging directory, and generated project ZIP archives. It does not touch the game directory.

## Run verification

```bash
bash scripts/verify.sh
```

The full check performs project structure validation, manifest validation, environment validation, restore, Release build, package creation, and archive content validation. A missing .NET SDK or game directory is a real failure; the script does not simulate success.

## Manifest and versions

`manifest.json` follows the current RedLoader metadata schema and pins `loaderVersion` to `0.8.6`. No `gameVersion` is declared; the code is compiled against the recorded Steam build `20228174` baseline and should be checked again after game or RedLoader updates.

The schema requires a URL. This mod uses the reserved `example.com` URL because no project distribution URL was supplied. Replace it before publishing the mod.

## Official references

- [RedLoader](https://github.com/ToniMacaroni/RedLoader)
- [RedLoader.Templates](https://github.com/ToniMacaroni/RedLoader.Templates)
- [RedLoader documentation](https://tonimacaroni.github.io/RedLoader/)
- [RedLoader creating mods](https://tonimacaroni.github.io/RedLoader/articles/creating-mods.html)
- [RedLoader installing mods](https://tonimacaroni.github.io/RedLoader/articles/installing-mods.html)
