sampler SCREEN : register(s0);
float4 C0 : register(c0); // time, closeness 0..1, screen aspect, unused
float4 C1 : register(c1); // object centre u, v, radius (fraction of screen height), unused
float4 C2 : register(c2); // view yaw, view pitch (radians), unused, unused
#define TIME C0.x
#define NEARNESS C0.y
#define ASPECT C0.z
float hash(float2 p) { return frac(sin(dot(p, float2(12.9898, 78.233))) * 43758.5453); }
float vnoise(float2 p) {
    float2 i = floor(p), f = frac(p); f = f * f * (3 - 2 * f);
    return lerp(lerp(hash(i), hash(i + float2(1,0)), f.x), lerp(hash(i + float2(0,1)), hash(i + 1), f.x), f.y);
}
