#version 320 es
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 u_res;
uniform float u_time;
uniform float u_page;
uniform vec3 u_bg;
uniform vec3 u_base;
uniform vec3 u_accent;

out vec4 frag_color;

// 2D simplex noise, kept inline so the field has no texture or package
// dependency. The domain is warped before the beam is sampled, which is what
// makes the light read as fluid rather than as a smeared gradient.
vec3 mod289(vec3 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
vec2 mod289(vec2 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
vec3 permute(vec3 x) { return mod289(((x * 34.0) + 1.0) * x); }

float snoise(vec2 v) {
  const vec4 C = vec4(
    0.211324865405187,
    0.366025403784439,
    -0.577350269189626,
    0.024390243902439
  );

  vec2 i = floor(v + dot(v, C.yy));
  vec2 x0 = v - i + dot(i, C.xx);
  vec2 i1 = x0.x > x0.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
  vec4 x12 = x0.xyxy + C.xxzz;
  x12.xy -= i1;

  i = mod289(i);
  vec3 p = permute(
    permute(i.y + vec3(0.0, i1.y, 1.0)) + i.x + vec3(0.0, i1.x, 1.0)
  );

  vec3 m = max(
    0.5 - vec3(dot(x0, x0), dot(x12.xy, x12.xy), dot(x12.zw, x12.zw)),
    0.0
  );
  m = m * m;
  m = m * m;

  vec3 x = 2.0 * fract(p * C.www) - 1.0;
  vec3 h = abs(x) - 0.5;
  vec3 ox = floor(x + 0.5);
  vec3 a0 = x - ox;
  m *= 1.79284291400159 - 0.85373472095314 * (a0 * a0 + h * h);

  vec3 g;
  g.x = a0.x * x0.x + h.x * x0.y;
  g.yz = a0.yz * x12.xz + h.yz * x12.yw;
  return 130.0 * dot(m, g);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / u_res;
  uv.y = 1.0 - uv.y;
  uv.x *= u_res.x / max(u_res.y, 1.0);

  // page is the live PageController value, so the field moves under the finger
  // instead of waiting for onPageChanged to fire after the gesture ends.
  float p = clamp(u_page, 0.0, 2.0);

  vec2 st = uv * 0.78 + vec2(p * 0.28, -p * 0.12);
  st += vec2(
    snoise(st + u_time * 0.045),
    snoise(st - u_time * 0.045)
  ) * 0.34;
  st += vec2(
    sin(u_time * 0.05 + p) * 0.06,
    cos(u_time * 0.04 - p) * 0.04
  );

  float beam = smoothstep(
    0.02,
    0.78,
    snoise(vec2(
      st.x + st.y * 1.5 - u_time * 0.12 + p * 0.25,
      u_time * 0.018
    ))
  );
  float veil = smoothstep(
    -0.35,
    0.85,
    snoise(vec2(
      st.y - st.x * 0.9 + u_time * 0.07 - p * 0.3,
      u_time * 0.012 + 4.0
    ))
  );

  // A third field decides whether the beam leans oxblood or bronze.
  float tint = snoise(uv * 1.35 + vec2(u_time * 0.06, p * 0.45)) * 0.5 + 0.5;
  vec3 glow = mix(u_base, u_accent, clamp(tint * 0.85 + 0.08, 0.0, 1.0));

  // A low constant lift keeps the house colour present at rest; without it a
  // quiet beam can read as flat black until swiping changes the domain.
  vec3 color = u_bg
    + u_base * 0.18
    + glow * beam * 0.72
    + u_base * veil * 0.30;
  frag_color = vec4(color, 1.0);
}
