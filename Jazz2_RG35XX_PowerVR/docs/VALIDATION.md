# Validation — port 2.1.8

- Upstream: 3.9.0, 84c0623da820b29bd95c897bb1978251c6af02ae.
- GCC 11.4.0: Release ARM Cortex-A9 NEON hard-float game build successful.
- Independent clean build from included sources, dependency archives and project scripts successful.
- Nine final unified patches apply with zero fuzz; resulting tree exactly matches independent build sources.
- All 2949 original source files match the pinned git-archive bytes; no nested .git in published sources.
- ARM ELF EABI5 hard-float, interpreter /lib/ld-linux-armhf.so.3.
- Private RUNPATH $ORIGIN/lib; all NEEDED names portable. No absolute SDK paths in dynamic section.
- SDL2 SHA256 matches the required 2fc0e5600155ac4f5ba0508eb2bceaeaaef990ea21843e9ed5740222baa7cb4d.
- All imported GL/EGL symbols are exported by firmware GLES2/EGL libraries; no GLES3-only imports or glReadPixels.
- Game requires GLIBC <=2.34. Every bundled library requires GLIBC <=2.37.
- All recursive non-system NEEDED libraries are included, plus ALSA for dlopen. No uClibc / x86 / gl4es / X11 / Wayland libraries.
- Russian catalog compiled; representative graphics/FPS/vibration strings verified. First-run Russian catalog loaded under QEMU.
- QEMU ARM loader --list and headless --list-packs exit 0. No GPU emulation or hardware performance claim.
- Current upstream AssetPacker built successfully with local zlib headers, without sudo.
- Owner asset verification: 30 tilesets identical; 34 levels unreadable (body truncated); 8 not current native format.
- Owner Prebaked.pak has a valid hash index; this does not prove resource compatibility.
- Launcher and Bash script syntax checks passed. Public ZIP CRC integrity check passed.
- Only Jazz2_RG35XX_PowerVR is new in the repository. Existing projects and SDK/system files were not modified.

## Outstanding

Original GOG data was supplied, extracted locally without running its installer, and reconverted with current upstream AssetPacker.
The resulting 41 levels and 29 tilesets all pass identical round-trip verification. A separate private ready-to-test ZIP contains these data; public artifacts contain none.
The new upstream level editor still has untranslated strings; game menu translations were supplemented separately.
No real-device startup, graphical output, text layout, controls, audio, rumble, VSync or FPS test has been performed.
GCC emits upstream alignment/initializer and LTO diagnostics; no runtime conclusion is drawn from successful compilation.
Publication was explicitly authorized by the owner before hardware testing on 2026-12-05. Hardware validation remains pending.
