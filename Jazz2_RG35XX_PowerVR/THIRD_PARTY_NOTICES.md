# Third-party notices

Jazz² Resurrection / nCine / Death code and bundled upstream dependencies retain their original notices in sources/jazz2-native.
Main project: GPL-3.0 (LICENSE). Copyright holders and per-component licenses are recorded in upstream source headers.
No ownership of proprietary Epic MegaGames / Jazz Jackrabbit 2 data is claimed; those data are excluded from public artifacts.

| Component | Version | License / source |
|---|---|---|
| SDL2 PowerVR | 0.1.0 / SDL 2.28.4 | zlib; dependencies/SDL2-PowerVR-sources and SDL2-2.28.4.tar.gz |
| libopenmpt | 0.7.1 | BSD-style; included source archive and licenses |
| OpenAL Soft | 1.22.0 | LGPL-2.0-or-later; included source archive |
| ALSA lib | 1.2.10 | LGPL-2.1-or-later; included source archive |
| libogg | 1.3.5 | BSD-style; included source archive |
| libvorbis | 1.3.7 | BSD-style; included source archive |
| mpg123 | 1.25.15 | LGPL-2.1; included source archive |
| curl | 8.1.2 | curl license; included source archive |
| OpenSSL | 1.1.1u | OpenSSL/SSLeay licenses; included source archive |
| zlib | 1.3 | zlib; included source archive |
| GCC runtime | 11.4.0 | GPL-3.0 with GCC Runtime Library Exception 3.1 |
| CPython msgfmt.py | 3.12.8 | PSF; included CPython license |

All library license files extracted from source distributions are in dependencies/licenses and included in the install ZIP.
All included source archives are pinned by dependencies/SHA256SUMS, with origin URLs in source-manifest.json.
SDK runtime libraries are dynamically linked, can be replaced by compatible user builds, and are individually recorded by SHA256
in dependencies/runtime-manifest.json. Build scripts do not install into the system SDK.
GCC 11.4.0 complete runtime source: https://gcc.gnu.org/pub/gcc/releases/gcc-11.4.0/gcc-11.4.0.tar.xz
The exception permits redistribution of eligible runtime binaries without the GCC source requirement; its full text is included.

SDL2 source modifications and build scripts are preserved for reference; this port uses the verified binary without modifying it.
The PowerVR proprietary DDK, system EGL/GLES libraries, firmware and loader are prerequisites and are not redistributed here.
