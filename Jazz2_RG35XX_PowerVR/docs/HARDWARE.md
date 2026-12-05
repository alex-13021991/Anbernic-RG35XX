# Hardware

Original RG35XX (2022), ATM7039S, Cortex-A9 ARMv7-A NEON hard-float, 256 MB RAM.
PowerVR SGX544MP1, DDK 1.14@3625561, EGL 1.4, GLES 2.0 / GLSL ES 1.00.
GarlicOS Enhanced 1.4.9-0.4, Linux 3.10.37, glibc 2.37.
640x480 physical display, approximately 60.5 Hz.
RG35XX Plus / H / 2024 (H700) are not supported targets.

Native GLES2 FBO rendering and SDL2 PowerVR presentation, through powervr-run.
No desktop GL, gl4es, X11, Wayland, CPU framebuffer presentation or GLES3.
