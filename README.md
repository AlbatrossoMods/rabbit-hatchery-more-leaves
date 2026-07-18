# Rabbit Hatchery Mod

Rabbit Hatchery Mod is an infrastructure-only Sons of the Forest mod scaffold for RedLoader. The current build loads as a `SonsMod`, writes lifecycle messages to the RedLoader log, and contains an empty `RabbitHatcheryFeature` placeholder.

There is deliberately no Rabbit Hatchery behavior, Harmony patch, game hook, prefab change, asset, UI, configuration entry, or game command in this project.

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

See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) for the official source links and the reference layout.

## Project layout

```text
RabbitHatcheryMod.sln
src/RabbitHatcheryMod/
  RabbitHatcheryMod.csproj
  RabbitHatcheryMod.cs
  RabbitHatcheryFeature.cs
  ModConfiguration.cs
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

## Remove the mod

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

`manifest.json` follows the current RedLoader metadata schema and pins `loaderVersion` to `0.8.6`. No `gameVersion` is declared because this infrastructure-only scaffold intentionally does not pin a game version. Add the actual supported game version only after checking the installed game and RedLoader-generated assemblies.

The schema requires a URL. This autonomous scaffold uses the reserved `example.com` URL because no project distribution URL was supplied. Replace it before publishing the mod.

## Official references

- [RedLoader](https://github.com/ToniMacaroni/RedLoader)
- [RedLoader.Templates](https://github.com/ToniMacaroni/RedLoader.Templates)
- [RedLoader documentation](https://tonimacaroni.github.io/RedLoader/)
- [RedLoader creating mods](https://tonimacaroni.github.io/RedLoader/articles/creating-mods.html)
- [RedLoader installing mods](https://tonimacaroni.github.io/RedLoader/articles/installing-mods.html)
