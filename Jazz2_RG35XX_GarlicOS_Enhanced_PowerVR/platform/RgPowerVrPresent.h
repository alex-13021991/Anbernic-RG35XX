// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <SDL.h>
#include <GLES2/gl2.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

namespace Rg35xx {
class PowerVrPresent {
    SDL_Window* window = nullptr;
    SDL_GLContext context = nullptr;
    GLuint program = 0, texture = 0, quad = 0;
    int textureWidth = 0, textureHeight = 0;
    std::vector<unsigned short> packed;

    static void fail(const char* where, const char* reason) {
        std::fprintf(stderr, "PowerVR present: %s: %s\n", where, reason);
        std::fflush(nullptr);
        std::_Exit(EXIT_FAILURE);
    }
    static void checkGL(const char* where) {
        const GLenum error = glGetError();
        if (error != GL_NO_ERROR) {
            char code[32];
            std::snprintf(code, sizeof(code), "GL error 0x%x", error);
            fail(where, code);
        }
    }
    static GLuint compile(GLenum type, const char* text) {
        GLuint shader = glCreateShader(type);
        glShaderSource(shader, 1, &text, nullptr);
        glCompileShader(shader);
        GLint ok = 0;
        glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
        if (!ok) {
            char log[1024] = {};
            glGetShaderInfoLog(shader, sizeof(log), nullptr, log);
            fail("shader", log);
        }
        return shader;
    }
public:
    static void configureWindow() {
        const struct { SDL_GLattr attr; int value; } attrs[] = {
            {SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES},
            {SDL_GL_CONTEXT_MAJOR_VERSION, 2}, {SDL_GL_CONTEXT_MINOR_VERSION, 0},
            {SDL_GL_DOUBLEBUFFER, 1}, {SDL_GL_DEPTH_SIZE, 0}, {SDL_GL_STENCIL_SIZE, 0}
        };
        for (const auto& a : attrs)
            if (SDL_GL_SetAttribute(a.attr, a.value) < 0) fail("SDL_GL_SetAttribute", SDL_GetError());
    }
    void open(SDL_Window* target) {
        window = target;
        context = SDL_GL_CreateContext(window);
        if (!context) fail("SDL_GL_CreateContext", SDL_GetError());
        if (SDL_GL_SetSwapInterval(1) < 0 || SDL_GL_GetSwapInterval() != 1)
            fail("VSync interval 1", SDL_GetError());

        GLuint vs = compile(GL_VERTEX_SHADER, "attribute vec2 p; varying mediump vec2 uv;"
            "void main(){gl_Position=vec4(p,0.0,1.0);uv=p*0.5+0.5;}");
        GLuint fs = compile(GL_FRAGMENT_SHADER, "precision mediump float; varying mediump vec2 uv;"
            "uniform sampler2D frame; void main(){gl_FragColor=texture2D(frame,uv);}");
        program = glCreateProgram();
        glAttachShader(program, vs);
        glAttachShader(program, fs);
        glBindAttribLocation(program, 0, "p");
        glLinkProgram(program);
        GLint ok = 0;
        glGetProgramiv(program, GL_LINK_STATUS, &ok);
        if (!ok) {
            char log[1024] = {};
            glGetProgramInfoLog(program, sizeof(log), nullptr, log);
            fail("program", log);
        }
        glDeleteShader(vs);
        glDeleteShader(fs);
        glUseProgram(program);
        glUniform1i(glGetUniformLocation(program, "frame"), 0);
        const GLfloat corners[] = {-1,-1, 1,-1, -1,1, 1,1};
        glGenBuffers(1, &quad);
        glBindBuffer(GL_ARRAY_BUFFER, quad);
        glBufferData(GL_ARRAY_BUFFER, sizeof(corners), corners, GL_STATIC_DRAW);
        glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, nullptr);
        glEnableVertexAttribArray(0);
        glGenTextures(1, &texture);
        glActiveTexture(GL_TEXTURE0);
        glBindTexture(GL_TEXTURE_2D, texture);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 2);
        glDisable(GL_DITHER);
        int w, h;
        SDL_GL_GetDrawableSize(window, &w, &h);
        if (w <= 0 || h <= 0) fail("drawable", "empty display");
        glViewport(0, 0, w, h);
        checkGL("initialization");
        std::fprintf(stderr, "Jazz2 CPU RGB565 -> %s (%s), SDL=%s, screen=%dx%d, VSync=%d\n",
            glGetString(GL_RENDERER), glGetString(GL_VERSION), SDL_GetCurrentVideoDriver(),
            w, h, SDL_GL_GetSwapInterval());
    }
    void present(const void* pixels, int width, int height, int stride) {
        if (!pixels || width <= 0 || height <= 0) return;
        if (stride < width * 2) fail("upload", "invalid RGB565 stride");
        if (textureWidth != width || textureHeight != height) {
            glTexImage2D(GL_TEXTURE_2D, 0, GL_RGB, width, height, 0, GL_RGB,
                         GL_UNSIGNED_SHORT_5_6_5, nullptr);
            checkGL("RGB565 storage");
            textureWidth = width;
            textureHeight = height;
            std::fprintf(stderr, "CPU frame %dx%d, stride %d\n", width, height, stride);
        }
        // SwRaster and GL both put the bottom row first. ES2 has no unpack row length.
        if (stride != width * 2) {
            packed.resize(static_cast<size_t>(width) * height);
            for (int y = 0; y < height; ++y)
                std::memcpy(packed.data() + y * width,
                            static_cast<const unsigned char*>(pixels) + y * stride, width * 2);
            pixels = packed.data();
        }
        glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, width, height, GL_RGB, GL_UNSIGNED_SHORT_5_6_5, pixels);
        glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
        checkGL("upload/draw");
        SDL_ClearError();
        SDL_GL_SwapWindow(window);
        if (*SDL_GetError()) fail("SDL_GL_SwapWindow", SDL_GetError());
    }
    void close() {
        if (!context) return;
        glDeleteTextures(1, &texture);
        glDeleteBuffers(1, &quad);
        glDeleteProgram(program);
        SDL_GL_DeleteContext(context);
        context = nullptr;
    }
};
}
