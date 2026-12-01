#include "expmat_common.h"
// false colour heat-camera lens, based on brightness (not real temperature)
float4 main(float2 uv : TEXCOORD0) : COLOR {
    float3 s = tex2D(SCREEN, uv).rgb;
    float l = saturate(pow(max(dot(s, float3(0.299, 0.587, 0.114)), 0.0001), 0.55));
    float3 c = lerp(float3(0.0, 0.0, 0.08), float3(0.2, 0.0, 0.55), saturate(l * 4));
    c = lerp(c, float3(0.85, 0.03, 0.12), saturate(l * 4 - 1));
    c = lerp(c, float3(1.0, 0.65, 0.0), saturate(l * 4 - 2));
    c = lerp(c, float3(1.0, 1.0, 0.85), saturate(l * 4 - 3));
    c *= 0.88 + 0.12 * sin(uv.y * 700.0 - TIME * 8.0);
    c += (hash(uv * 400.0 + frac(TIME)) - 0.5) * 0.05;
    return float4(saturate(c), 1);
}
