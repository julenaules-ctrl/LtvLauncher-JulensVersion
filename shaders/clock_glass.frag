#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uScreen;
uniform vec3 uTint;
uniform float uTintAmt;
uniform float uIce;
uniform sampler2D uMask; // r: forma de las cifras, g: la misma desenfocada (relieve)
uniform sampler2D uBack; // fondo sin el sujeto

out vec4 fragColor;

float heightAt(vec2 p) {
  return texture(uMask, p / uScreen).g;
}

vec3 backAt(vec2 p) {
  return texture(uBack, clamp(p / uScreen, 0.001, 0.999)).rgb;
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  float m = texture(uMask, p / uScreen).r;
  if (m < 0.004) {
    fragColor = vec4(0.0);
    return;
  }
  float h = heightAt(p);
  vec2 g = vec2(heightAt(p + vec2(3.0, 0.0)) - heightAt(p - vec2(3.0, 0.0)),
                heightAt(p + vec2(0.0, 3.0)) - heightAt(p - vec2(0.0, 3.0)));
  float edge = 1.0 - smoothstep(0.45, 0.92, h);
  vec2 n = -g / max(length(g), 0.0001); // hacia fuera
  vec2 bend = n * edge * 34.0;
  vec3 col = vec3(backAt(p + bend * 0.85).r, backAt(p + bend).g, backAt(p + bend * 1.18).b);
  col = mix(col, vec3(1.0), 0.30);
  float light = dot(n, normalize(vec2(-0.6, -0.8)));
  col += edge * edge * (0.15 + 0.75 * light * light);
  col = mix(col, uTint, uTintAmt);
  if (uIce > 0.5) {
    float grain = fract(sin(dot(floor(p / 3.0), vec2(12.9898, 78.233))) * 43758.5453);
    float vein = abs(sin(p.x * 0.11 + sin(p.y * 0.07) * 3.0) * sin(p.y * 0.13 + sin(p.x * 0.05) * 3.0));
    float frost = clamp(edge * 0.8 + (1.0 - smoothstep(0.0, 0.18, vein)) * 0.5 + step(0.93, grain) * 0.6, 0.0, 1.0);
    col = mix(col, vec3(0.86, 0.95, 1.0), frost * 0.75);
  }
  fragColor = vec4(min(col, vec3(1.0)) * m, m);
}
