#include "expmat_common.h"
// gravity lens: bends the world behind the prop around a dark core
float4 main(float2 uv : TEXCOORD0) : COLOR {
    float2 d = (uv - C1.xy) * float2(ASPECT, 1);
    float r = length(d) / max(C1.z, 0.001);
    float fall = saturate(1.2 - r);
    float ang = fall * fall * (2.0 + 5.0 * NEARNESS) + fall * sin(TIME * 0.7) * 0.4;
    float s, c; sincos(ang, s, c);
    float2 q = float2(d.x * c - d.y * s, d.x * s + d.y * c);
    q *= 1.0 + fall * (0.5 + 0.7 * NEARNESS);
    float2 o = C1.xy + q / float2(ASPECT, 1);
    float2 ab = d / float2(ASPECT, 1) * 0.06 * fall;
    float3 col = float3(tex2D(SCREEN, o + ab).r, tex2D(SCREEN, o).g, tex2D(SCREEN, o - ab).b);
    float core = 0.14 + 0.22 * NEARNESS;
    col *= smoothstep(core, core + 0.12, r);
    float ring = exp(-pow((r - core - 0.1) * 14.0, 2));
    float swirl = 0.65 + 0.35 * sin(atan2(d.y, d.x) * 3.0 - TIME * 4.0 + r * 18.0);
    col += ring * swirl * float3(1.0, 0.45, 0.12) * 1.4;
    return float4(col, 1);
}
