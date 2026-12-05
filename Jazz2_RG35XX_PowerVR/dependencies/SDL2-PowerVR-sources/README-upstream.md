# GarlicOS Enhanced PowerVR SDL2

Experimental SDL2 video backend for the original
Anbernic RG35XX (2022) running GarlicOS Enhanced.

## Technical specifications

- Project version: 0.1.0-dev
- Upstream SDL2: 2.28.4
- CPU: ARM Cortex-A9 / ARMv7-A / NEON
- ABI: glibc ARM hard-float
- GPU: PowerVR SGX544MP1
- PowerVR DDK: 1.14@3625561
- Graphics API: OpenGL ES 2.0
- Display: 640x480
- Window system: FLIPWSEGL
- Hardware synchronization: OWL framebuffer VSync
- Target video driver name: powervr

## Project goals

- Direct EGL window surface rendering.
- No mandatory framebuffer readback or CPU frame copying.
- Native hardware VSync.
- Linux EVDEV and joystick support.
- RG35XX vibration motor support.
- Compatibility with native SDL2 game ports.
- Reproducible builds using the Buildroot ARM SDK.

## Current status

Experimental development.

Direct EGL rendering and hardware VSync have been
verified on real RG35XX hardware.

The SDL2 backend itself is under development.

The first target application is Jazz2 Resurrection.

The original system SDL2 and RetroArch remain unchanged.

## Download precompiled tests

- [PowerVR Direct Test 0.1.0](releases/PowerVR-Direct-Test-0.1.0.zip?raw=true)
- [SDL2 PowerVR Test 0.1.0-dev](releases/SDL2-PowerVR-Test-0.1.0-dev.zip?raw=true)
- [Installation instructions (EN/RU)](releases/README.md)
- [SHA256 checksums](releases/SHA256SUMS)

### Updated test package r2

- [Download Motion and Sprite Tests](releases/SDL2-PowerVR-Test-0.1.0-dev-r2.zip?raw=true)
- [Sprite Test results](docs/test-results/0.1.0-dev-sprite.md)

Hardware accelerated rendering:
1024 alpha-blended sprites at 60.46 FPS.

### Updated test package r3

- [Download Motion, Sprite and FBO Tests](releases/SDL2-PowerVR-Test-0.1.0-dev-r3.zip?raw=true)
- [FBO Test results](docs/test-results/0.1.0-dev-fbo.md)

Hardware multipass rendering:
four intermediate passes at 60.46 FPS,
eight intermediate passes at 44.50 FPS.

---

## Release 0.1.0 — 2026-12-05

First hardware-tested release of SDL2 with a native
PowerVR backend for the original RG35XX.

Based on SDL2 2.28.4.

### Downloads

- [Runtime 0.1.0](releases/SDL2-PowerVR-Runtime-0.1.0.zip?raw=true)
- [Developer SDK 0.1.0](releases/SDL2-PowerVR-SDK-0.1.0.zip?raw=true)
- [Complete Test Package 0.1.0](releases/SDL2-PowerVR-Test-0.1.0.zip?raw=true)
- [SHA256 checksums](releases/SHA256SUMS)
- [Hardware test results](docs/test-results/0.1.0.md)

### Features

- Direct PowerVR EGL and GLES2 rendering.
- Hardware OWL VSync.
- No gl4es, glReadPixels or CPU framebuffer copying
  in the direct rendering path.
- Hardware render targets and multipass rendering.
- SDL Joystick and GameController.
- ALSA audio.
- Native rumble support.
- Hardware volume control.
- Optional MENU Escape and SDL_QUIT events.

### Build from source

Requires a compatible ARM hard-float Buildroot SDK.

    ./scripts/prepare-sources.sh
    ./scripts/build-sdl2.sh

### Environment variables

| Variable | Default |
|---|---|
| SDL_VIDEODRIVER | Set to powervr |
| SDL_AUDIODRIVER | Set to alsa |
| SDL_RG35XX_VOLUME_KEYS | 1 |
| SDL_RG35XX_MENU_ESCAPE | 0 |
| SDL_RG35XX_MENU_QUIT | 0 |

The original system SDL2 and RetroArch are not replaced.
