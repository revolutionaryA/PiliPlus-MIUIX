#version 460 core
#include <flutter/runtime_effect.glsl>

// Apple iOS 26 / visionOS inspired Liquid Glass Fresnel Rim & Specular Glint Shader.
// Designed for 120fps on Android (both Skia & Impeller): pure analytical SDF math,
// zero offscreen texture readback, early-out for interior pixels.

uniform vec2 uSize;        // logical size (w, h)
uniform float uRadius;     // corner radius
uniform float uIsDark;     // 1.0 dark mode, 0.0 light mode
uniform float uFocusX;     // normalized [0..1] interactive highlight focus X
uniform float uFocusAmt;   // [0..1] spotlight intensity along the rim
uniform vec3 uAccent;      // active theme primary RGB [0..1]
uniform float uIntensity;  // overall glass specular intensity [0..1.5]

out vec4 fragColor;

float roundedBoxSdf(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + vec2(r);
  return min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0))) - r;
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 halfSize = uSize * 0.5;
  float r = min(uRadius, min(halfSize.x, halfSize.y));
  vec2 p = pos - halfSize;

  float d = roundedBoxSdf(p, halfSize, r);

  // Outside the rounded box or deep inside interior -> fast early exit.
  if (d > 0.5 || d < -18.0) {
    fragColor = vec4(0.0);
    return;
  }

  // Anti-aliased inside mask.
  float inside = smoothstep(0.5, -0.75, d);

  // Compute approximate outward normal on the rounded perimeter (never zero-length).
  vec2 sgn = vec2(p.x >= 0.0 ? 1.0 : -1.0, p.y >= 0.0 ? 1.0 : -1.0);
  vec2 q = abs(p) - halfSize + vec2(r);
  vec2 nDir = max(q, vec2(0.0));
  vec2 n;
  if (length(nDir) > 0.001) {
    n = normalize(nDir) * sgn;
  } else {
    n = (q.x > q.y) ? vec2(sgn.x, 0.0) : vec2(0.0, sgn.y);
  }

  // Normalized coordinates [0..1] for directional glazing.
  vec2 uv = pos / max(uSize, vec2(1.0));

  // Crisp 1.15px specular rim band along the edge.
  float rimBand = smoothstep(-1.45, -0.15, d) * inside;

  // Soft 14px internal curved-glass meniscus glow near the top edge (NaN-safe, no pow(0)).
  float topGrad = clamp(1.0 - uv.y * 1.45, 0.0, 1.0);
  float topMeniscus = smoothstep(-14.0, -0.5, d) * (topGrad * topGrad) * inside;

  // Dual opposing light directions (top-left primary key light, bottom-right subtle bounce).
  vec2 keyLight = normalize(vec2(-0.42, -0.91));
  vec2 bounceLight = normalize(vec2(0.48, 0.88));
  float keyDot = max(dot(n, keyLight), 0.0);
  float bounceDot = max(dot(n, bounceLight), 0.0);
  float keySpec = keyDot * keyDot;
  float bounceSpec = bounceDot * bounceDot * bounceDot;

  // Subtle chromatic prismatic dispersion along glancing edges.
  vec3 prism = vec3(
      0.96 + 0.08 * clamp(-n.x, 0.0, 1.0),
      0.98,
      0.96 + 0.09 * clamp(n.x, 0.0, 1.0));

  // Interactive spotlight glow along the rim near uFocusX (e.g., active nav pill / touch).
  float distFocus = abs(uv.x - uFocusX);
  float focusHalo = exp(-distFocus * distFocus * 18.0) * uFocusAmt;

  float darkScale = mix(0.72, 1.0, uIsDark);
  vec3 baseRimColor = mix(vec3(1.0), prism, 0.55);

  // Combine rim specular + base glass border + meniscus + interactive accent glow.
  float rimAlpha =
      rimBand * (0.14 + 0.44 * keySpec + 0.16 * bounceSpec) * darkScale;
  float meniscusAlpha = topMeniscus * mix(0.11, 0.075, uIsDark);
  float focusAlpha = rimBand * focusHalo * mix(0.28, 0.46, uIsDark);

  vec3 color =
      baseRimColor * (rimAlpha + meniscusAlpha) +
      mix(uAccent, vec3(1.0), 0.42) * focusAlpha;

  float totalAlpha = clamp((rimAlpha + meniscusAlpha + focusAlpha) * uIntensity, 0.0, 0.92);
  vec3 premulRgb = min(color * uIntensity, vec3(totalAlpha));

  // Premultiplied RGBA output expected by Flutter SkSL / Impeller.
  fragColor = vec4(premulRgb, totalAlpha);
}
