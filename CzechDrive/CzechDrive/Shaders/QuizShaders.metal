#include <metal_stdlib>
using namespace metal;

// MARK: - Redwood Accent Palette
// Primary: #F15060 (coral-red) -> half3(0.945, 0.314, 0.376)
// Dark: #D04050 -> half3(0.816, 0.251, 0.314)
// Light: #FF7080 -> half3(1.0, 0.439, 0.502)
// Warm bg: #FDFBF7 -> half3(0.992, 0.984, 0.969)
// Text: #333333 -> half3(0.2, 0.2, 0.2)

// MARK: - Pulse Circle (Redwood accent)
[[ stitchable ]] half4 pulseCircle(float2 position, half4 color, float2 center, float time, half4 tint) {
    float dist = distance(position, center);
    float radius = 30.0 + 10.0 * sin(time * 4.0);
    float alpha = 1.0 - smoothstep(radius - 5.0, radius + 5.0, dist);
    // Use redwood accent if tint is default
    half3 accent = half3(0.945, 0.314, 0.376);
    half3 finalTint = all(tint.rgb == half3(1.0)) ? accent : tint.rgb;
    return half4(finalTint, alpha * 0.5);
}

// MARK: - Wave Gradient (Redwood palette)
[[ stitchable ]] half4 waveGradient(float2 position, half4 color, float2 size, float time) {
    float normalizedX = position.x / size.x;
    float wave = sin(normalizedX * 10.0 + time * 3.0) * 0.5 + 0.5;
    // Redwood palette: warm cream -> coral -> deep rose
    half3 cream = half3(0.992, 0.984, 0.969);
    half3 coral = half3(0.945, 0.314, 0.376);
    half3 rose = half3(0.816, 0.251, 0.314);
    half3 mixed = mix(cream, coral, wave);
    half3 final = mix(mixed, rose, wave * wave * 0.3);
    return half4(final, 0.8);
}

// MARK: - Correct Flash (Redwood green + accent glow)
[[ stitchable ]] half4 correctFlash(float2 position, half4 color, float progress) {
    half3 green = half3(0.2, 0.85, 0.4);
    half3 white = half3(1.0, 1.0, 1.0);
    half3 final = mix(green, white, progress);
    return half4(final, progress * 0.25);
}

// MARK: - Incorrect Shake (Redwood red flash)
[[ stitchable ]] half4 incorrectShake(float2 position, half4 color, float progress) {
    half3 red = half3(0.945, 0.2, 0.2);
    half3 white = half3(1.0, 1.0, 1.0);
    half3 final = mix(red, white, progress);
    return half4(final, progress * 0.2);
}

// MARK: - Accent Glow (Pulsing redwood glow behind active elements)
[[ stitchable ]] half4 accentGlow(float2 position, half4 color, float2 center, float time) {
    float dist = distance(position, center);
    float pulse = 0.5 + 0.5 * sin(time * 2.0);
    float radius = 60.0 + 20.0 * pulse;
    float alpha = 1.0 - smoothstep(radius - 30.0, radius + 10.0, dist);
    half3 accent = half3(0.945, 0.314, 0.376);
    return half4(accent, alpha * 0.08 * pulse);
}

// MARK: - Grain Texture (Subtle paper texture for Redwood bg)
[[ stitchable ]] half4 grainTexture(float2 position, half4 color, float time) {
    float noise = fract(sin(dot(position, float2(12.9898, 78.233)) + time * 0.01) * 43758.5453);
    half3 bg = half3(0.992, 0.984, 0.969);
    half3 grain = half3(0.98, 0.97, 0.95);
    half3 final = mix(bg, grain, noise * 0.03);
    return half4(final, 1.0);
}

// MARK: - Progress Ripple (Ripple effect on progress bars)
[[ stitchable ]] half4 progressRipple(float2 position, half4 color, float2 size, float progress, float time) {
    float normalizedX = position.x / size.x;
    float ripple = sin((normalizedX - progress) * 40.0 - time * 8.0) * exp(-abs(normalizedX - progress) * 20.0);
    half3 accent = half3(0.945, 0.314, 0.376);
    half3 white = half3(1.0, 1.0, 1.0);
    half3 final = mix(accent, white, ripple * 0.5 + 0.5);
    float alpha = (normalizedX < progress) ? 1.0 : 0.15;
    return half4(final, alpha);
}
