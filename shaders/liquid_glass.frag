#version 460 core
#include <flutter/runtime_effect.glsl>

// Light on the surface of a rounded piece of glass. It draws light only: the
// page behind the glass is not sampled.

precision highp float;

uniform vec2 uSize;
uniform float uRadius;
uniform vec2 uLight;       // Position of the light, 0..1.
uniform float uHighlight;  // Strength of the bright spot.
uniform float uReflection; // Strength of the edge light.
uniform float uRefraction; // Strength of the coloured bands.

out vec4 fragColor;

float roundedBox(vec2 p, vec2 halfSize, float r) {
  vec2 q = abs(p) - halfSize + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 p = FlutterFragCoord().xy - uSize * 0.5;
  vec2 halfSize = uSize * 0.5;
  float r = min(uRadius, min(halfSize.x, halfSize.y));
  float d = roundedBox(p, halfSize, r);
  if (d > 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  vec2 e = vec2(1.0, 0.0);
  vec2 normal = normalize(vec2(
    roundedBox(p + e.xy, halfSize, r) - roundedBox(p - e.xy, halfSize, r),
    roundedBox(p + e.yx, halfSize, r) - roundedBox(p - e.yx, halfSize, r)
  ) + 1e-5);
  vec2 light = (uLight - 0.5) * uSize;
  vec2 toLight = normalize(light - p + 1e-5);

  // The rim is brighter where it faces the light.
  float rim = exp(d / 5.0);
  float facing = pow(abs(dot(normal, toLight)), 3.0);
  float edge = rim * (0.25 + 0.75 * facing) * uReflection;

  // A wide, soft spot under the light.
  vec2 spread = (p - light) / vec2(max(uSize.x * 0.35, 1.0), uSize.y);
  float spot = exp(-dot(spread, spread) * 2.5) * uHighlight * 0.35;

  // Thin coloured bands next to the rim, like light split by an edge.
  float band = exp(-pow((d + 6.0) / 3.5, 2.0)) * uRefraction * 0.5;
  float phase = dot(normal, vec2(0.8, 0.6)) * 3.0;
  vec3 split = 0.5 + 0.5 * cos(phase + vec3(0.0, 2.1, 4.2));

  float alpha = clamp(edge + spot + band, 0.0, 0.85);
  vec3 color = (vec3(1.0) * (edge + spot) + split * band)
      / max(edge + spot + band, 1e-4);
  fragColor = vec4(color * alpha, alpha);
}
