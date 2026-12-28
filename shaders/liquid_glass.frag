#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;     // tamano del cristal
uniform vec2 uOrigin;   // posicion en pantalla
uniform vec2 uScreen;   // tamano de pantalla
uniform float uRadius;
uniform float uBezel;   // ancho del borde curvo
uniform float uStrength;// fuerza de la refraccion
uniform float uFrost;   // 0 transparente, 1 esmerilado
uniform sampler2D uSharp;
uniform sampler2D uSoft;

out vec4 fragColor;

float sdBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec3 sampleAt(vec2 pos) {
  vec2 uv = clamp(pos / uScreen, 0.001, 0.999);
  return mix(texture(uSharp, uv).rgb, texture(uSoft, uv).rgb, uFrost);
}

void main() {
  vec2 local = FlutterFragCoord().xy;
  vec2 half_ = uSize * 0.5;
  vec2 p = local - half_;
  float r = min(uRadius, min(half_.x, half_.y));
  float d = sdBox(p, half_, r);
  float alpha = 1.0 - smoothstep(-1.0, 0.5, d);

  vec2 e = vec2(1.0, 0.0);
  vec2 n = vec2(sdBox(p + e.xy, half_, r) - sdBox(p - e.xy, half_, r),
                sdBox(p + e.yx, half_, r) - sdBox(p - e.yx, half_, r));
  n /= max(length(n), 0.0001);

  // Perfil de lente: casi plano en el centro, muy curvado en el borde.
  float t = clamp(1.0 + d / uBezel, 0.0, 1.0);
  float bend = t * t * t * uStrength;
  vec2 pos = uOrigin + local - n * bend;

  // Dispersion cromatica en el borde.
  vec2 ca = n * bend * 0.12;
  vec3 col = vec3(sampleAt(pos - ca).r, sampleAt(pos).g, sampleAt(pos + ca).b);

  col = mix(col, vec3(1.0), 0.07);
  float light = dot(n, normalize(vec2(-0.6, -0.8)));
  float rim = smoothstep(-2.5, -0.5, d);
  col += rim * (0.18 + 0.55 * light * light);
  col += t * t * 0.10 * max(light, 0.0);

  fragColor = vec4(col * alpha, alpha);
}
