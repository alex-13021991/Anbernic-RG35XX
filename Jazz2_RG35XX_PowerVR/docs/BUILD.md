# Сборка / Build

Ubuntu WSL, Bash, Python 3, CMake >=3.15, make, patch, unzip, tar.
Buildroot SDK GCC 11.4.0 at `$HOME/RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot`.
Override with `SDK=/path/to/sdk`. SDK and firmware are never modified.

```sh
bash scripts/fetch-sources.sh
bash scripts/build-dependencies.sh
bash scripts/prepare-sources.sh
bash scripts/build.sh
bash scripts/package.sh
```

Original sources remain unchanged. Work tree and objects are under `.work/`.
libopenmpt 0.7.1 is built by upstream CMake; target audio libraries come from the SDK.
CPU flags: `-mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard`.
Release optimizations and upstream LTO are retained. Renderer: OpenGL, ES2; window/input: SDL2.
`NCINE_WITH_BACKWARD=OFF` excludes optional crash stack unwinding; no graphics/audio features are disabled.

For a clean rebuild use a fresh checkout; never edit sources/jazz2-native.

## Штатный конвертер и проверка ресурсов

`bash scripts/build-tools.sh` builds the current upstream AssetPacker for Ubuntu x86_64.
It uses the included zlib headers and host libz.so.1; override HOST_ZLIB if needed. No sudo required.
The game also contains the current converter and can generate Cache from original JJ2 data at first launch.
Use `.work/host-tools/Utilities/AssetPacker/AssetPacker --help` for standalone conversion commands,
and `AssetPacker verify-formats /path/to/Content` for native level/tileset round-trip verification.
