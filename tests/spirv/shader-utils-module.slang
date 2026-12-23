// Module containing utility functions for debug tests
module shader_utils_module;

// Helper function to calculate distance from center
public float calculateDistanceFromCenterModule(float2 uv)
{
    float2 center = float2(0.5, 0.5);
    return length(uv - center);
}

// A module-scope static global, read by a public function, so that debug global
// variables can be checked for imported modules too.
static float moduleScale = 0.5;

// Additional utility function - simple smoothstep fade
public float createRadialFadeModule(float2 uv, float radius)
{
    float dist = calculateDistanceFromCenterModule(uv);
    return smoothstep(radius, 0.0, dist) * moduleScale;
}
