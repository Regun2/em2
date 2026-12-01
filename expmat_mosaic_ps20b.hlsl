#include "expmat_common.h"
// the world turns into huge pixels as you walk away, and sharpens as you approach
float4 main(float2 uv : TEXCOORD0) : COLOR {
    float cells = lerp(36.0, 260.0, NEARNESS * NEARNESS);
    float2 grid = float2(cells * ASPECT, cells);
    float2 q = (floor(uv * grid) + 0.5) / grid;
    float3 col = floor(sqrt(max(tex2D(SCREEN, q).rgb, 0)) * 7.0 + 0.5) / 7.0;
    col *= col;
    float2 f = abs(frac(uv * grid) - 0.5);
    col *= 1.0 - 0.35 * step(0.42, max(f.x, f.y)) * (1.0 - NEARNESS);
    return float4(col, 1);
}
