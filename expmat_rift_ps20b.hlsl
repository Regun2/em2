#include "expmat_common.h"
// window into another space: layered stars that stay put in the world while you look around
float4 main(float2 uv : TEXCOORD0) : COLOR {
    float2 p = (uv - 0.5) * float2(ASPECT, 1) + float2(-C2.x, C2.y) * 0.65;
    float n = vnoise(p * 3 + TIME * 0.05) * 0.6 + vnoise(p * 7 - TIME * 0.08) * 0.4;
    float3 col = lerp(float3(0.002, 0.001, 0.012), float3(0.18, 0.02, 0.3), smoothstep(0.35, 0.85, n));
    float teal = saturate(1.0 - n * 2.2);
    col += float3(0.0, 0.18, 0.28) * teal * teal;
    for (int i = 0; i < 2; i++) {
        float k = 14.0 + i * 18.0;
        float2 g = (p + float2(TIME * 0.012 * (i + 1), i * 3.7)) * k;
        float2 id = floor(g), f = frac(g) - 0.5;
        float h = hash(id + i * 17.0);
        f -= (float2(hash(id + 3.1), hash(id + 7.7)) - 0.5) * 0.6;
        float tw = 0.7 + 0.3 * sin(TIME * (2 + 4 * h) + h * 40);
        col += step(0.8, h) * exp(-dot(f, f) * 90.0) * tw * (1.3 - i * 0.45);
    }
    // a spiral gate opens at the centre of the prop as you approach
    float2 d = (uv - C1.xy) * float2(ASPECT, 1);
    float r = length(d) / max(C1.z, 0.001);
    float arm = 0.5 + 0.5 * sin(atan2(d.y, d.x) * 5.0 + r * 16.0 - TIME * 5.0);
    col += NEARNESS * exp(-r * r * 3.0) * (pow(arm, 3) * float3(0.2, 0.8, 1.0) + 0.25 * float3(0.7, 0.3, 1.0));
    return float4(col, 1);
}
