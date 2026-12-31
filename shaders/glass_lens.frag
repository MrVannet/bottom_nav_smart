#version 460 core
#include <flutter/runtime_effect.glsl>

// A clear lens over the navigation. It bends what is behind it at the edge.

precision highp float;

uniform vec2 uSize;     // Size of the input. Set by the engine.
uniform vec4 uLens;     // Left, top, width and height of the lens, in pixels.
uniform float uEdge;    // Width of the bent edge, in pixels.
uniform float uBend;    // How far the edge is bent, in pixels.
uniform float uSplit;   // How far the colours split at the edge, in pixels.
uniform sampler2D uInput;

out vec4 fragColor;

float pill(vec2 p, vec2 halfSize) {
  float r = min(halfSize.x, halfSize.y);
  vec2 q = abs(p) - halfSize + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec4 look(vec2 point) {
  vec2 uv = clamp(point / uSize, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uInput, uv);
}

void main() {
  vec2 point = FlutterFragCoord().xy;
  vec2 halfSize = uLens.zw * 0.5;
  vec2 p = point - uLens.xy - halfSize;
  float d = pill(p, halfSize);
  if (d >= 0.0) {
    fragColor = look(point);
    return;
  }
  // 0 in the flat middle, 1 at the rim. The rim squeezes in what lies beside
  // the lens. This direction never shows anything twice.
  float t = clamp(1.0 + d / uEdge, 0.0, 1.0);
  float bend = t * t;
  vec2 e = vec2(1.0, 0.0);
  vec2 normal = normalize(vec2(
    pill(p + e.xy, halfSize) - pill(p - e.xy, halfSize),
    pill(p + e.yx, halfSize) - pill(p - e.yx, halfSize)
  ) + 1e-5);
  vec2 source = point + normal * bend * uBend;
  vec2 split = normal * bend * uSplit;
  vec4 middle = look(source);
  fragColor = vec4(look(source - split).r, middle.g, look(source + split).b,
      middle.a);
}
