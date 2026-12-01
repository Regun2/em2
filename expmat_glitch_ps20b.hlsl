#include "expmat_common.h"
// signal corruption that gets worse the closer you stand
float4 main(float2 uv : TEXCOORD0) : COLOR {
    float amt = 0.12 + 0.88 * NEARNESS;
    float t = floor(TIME * 12.0);
    float row = floor(uv.y * 28.0);
    float hit = step(1.0 - 0.45 * amt, hash(float2(row, t)));
    float2 o = uv;
    o.x += hit * (hash(float2(t, row)) - 0.5) * 0.16 * amt;
    float2 block = floor(uv * float2(18.0, 11.0));
    float bh = step(1.0 - 0.18 * amt, hash(block + t * 1.37));
    o += bh * (float2(hash(block + t), hash(block - t)) - 0.5) * 0.12;
    float sp = 0.004 + 0.025 * amt;
    float3 col = float3(tex2D(SCREEN, o + float2(sp, 0)).r, tex2D(SCREEN, o).g, tex2D(SCREEN, o - float2(sp, 0)).b);
    col = lerp(col, col.gbr * 1.4, bh * 0.8);
    col *= 0.85 + 0.15 * sin(uv.y * 900.0);
    col += hit * amt * float3(0.0, 0.07, 0.09);
    return float4(col, 1);
}
