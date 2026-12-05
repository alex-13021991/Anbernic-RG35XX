# Dependencies

The game links the verified SDL2 PowerVR 0.1.0, not the SDK SDL2.
Its exact SHA256 is checked during preparation and packaging.
libopenmpt 0.7.1 is compiled statically by upstream CMake, using included pinned sources.
AngelScript, IXWebSocket, jsoncpp and the other bundled components come from the pinned upstream tree.
OpenAL Soft 1.22.0, ALSA 1.2.10, Ogg 1.3.5, Vorbis 1.3.7, mpg123 1.25.15,
curl 8.1.2, OpenSSL 1.1.1u and zlib 1.3 use target SDK libraries.
GCC runtime 11.4.0 is bundled privately as required by NEEDED.

The package script follows all NEEDED entries recursively. ALSA is also included for runtime dlopen.
glibc and the proprietary PowerVR EGL/GLES driver stay system prerequisites.
`LD_LIBRARY_PATH` is set by env *after* powervr-run, so transitive private dependencies can be found.
RPATH/RUNPATH on the executable is `$ORIGIN/lib`.

Source archives, source URLs and SHA256 are in dependencies/. Full license texts are in dependencies/licenses/.
runtime-manifest.json records the exact redistributed SDK library files and checksums.
SDL2-PowerVR-sources contains the original SDL2 port patches and build scripts; SDL2 is not rebuilt for this game.
