#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uFill;
uniform float uIsDone;
uniform float uIsCancelled;

out vec4 fragColor;

float hash(float n) {
    return fract(sin(n) * 43758.5453123);
}

void main() {
    vec2 st = FlutterFragCoord().xy / uSize;
    float aspect = uSize.y / uSize.x;

    float distFromCenter = abs(st.x - 0.5);
    float coreLine = smoothstep(0.11, 0.022, distFromCenter);

    vec3 bgTrack = vec3(0.14, 0.16, 0.23);
    vec3 activeTrack = vec3(0.42, 0.45, 0.98);
    vec3 doneTrack = vec3(0.05, 0.82, 0.58);
    vec3 cancelledTrack = vec3(0.92, 0.22, 0.22);
    vec3 sparkColor = vec3(0.68, 0.58, 1.0);
    vec3 doneSpark = vec3(0.35, 1.0, 0.75);
    vec3 cancelledSpark = vec3(1.0, 0.35, 0.35);

    vec3 color = bgTrack * coreLine * 0.30;
    float alpha = coreLine * 0.30;

    if (uIsCancelled > 0.5) {
        if (st.y <= uFill) {
            color = cancelledTrack * coreLine;
            alpha = coreLine * 0.95;
            float pulse = 0.5 + 0.5 * sin(uTime * 2.5);
            color += vec3(1.0, 0.3, 0.3) * pulse * 0.35 * coreLine;
        }

        if (uFill > 0.008) {
            const int CANCELLED_SPARKS = 18;

            for (int i = 0; i < CANCELLED_SPARKS; i++) {
                float id = float(i);

                float seed = hash(id * 15.3 + 3.1);
                float seed2 = hash(id * 23.7 + 6.2);
                float seed3 = hash(id * 37.1 + 8.4);

                float life = 1.8 + 1.2 * seed;
                float birth = hash(id * 9.7) * 4.0;
                float age = mod(uTime * 0.6 + birth, life);
                float progress = age / life;

                if (progress > 0.85) continue;

                float baseY = 0.05 + 0.90 * seed2;
                baseY = min(baseY, uFill * 0.98);

                float vy = -0.08 + 0.16 * seed3;
                float y = baseY + vy * progress;

                if (y < 0.01 || y > uFill + 0.03) continue;

                float side = (seed > 0.5) ? 1.0 : -1.0;
                float x = 0.5 + side * (0.045 + 0.08 * progress);

                float size = 0.009 + 0.007 * hash(id * 29.3);
                size *= (1.0 - progress * 0.5);

                vec2 diff = (st - vec2(x, y)) * vec2(1.0, aspect);
                float d = length(diff);

                float glow = smoothstep(size * 2.0, 0.0, d);
                float halo = smoothstep(size * 3.5, size * 0.4, d) * 0.25;

                float fadeIn = smoothstep(0.0, 0.12, progress);
                float fadeOut = smoothstep(0.85, 0.45, progress);
                float lifeFade = fadeIn * fadeOut;

                float sparkAlpha = (glow + halo) * lifeFade * (0.6 + 0.4 * seed);

                color += cancelledSpark * sparkAlpha * 1.4;
                alpha = max(alpha, sparkAlpha * 0.85);
            }
        }
    } else if (uIsDone > 0.5) {
        color = doneTrack * coreLine;
        alpha = coreLine * 0.96;

        float shimmer = 0.5 + 0.5 * sin(st.y * 14.0 - uTime * 2.8);
        shimmer = pow(shimmer, 3.0);
        color += doneTrack * shimmer * 0.35 * coreLine;
        alpha = max(alpha, coreLine * (0.96 + shimmer * 0.15));

        float pulse = 0.7 + 0.3 * sin(uTime * 1.6);
        color *= (0.85 + 0.15 * pulse);

        const int DONE_SPARKS = 12;
        for (int i = 0; i < DONE_SPARKS; i++) {
            float id = float(i);
            float seed = hash(id * 17.3 + 4.1);
            float seed2 = hash(id * 29.7 + 8.5);

            float life = 2.4 + 1.6 * seed;
            float birth = hash(id * 11.1) * 5.0;
            float age = mod(uTime * 0.7 + birth, life);
            float progress = age / life;

            if (progress > 0.85) continue;

            float y = fract(seed2 + uTime * 0.08 * (0.4 + seed));
            float side = (seed > 0.5) ? 1.0 : -1.0;
            float x = 0.5 + side * (0.04 + 0.06 * progress);

            float size = 0.007 + 0.005 * hash(id * 41.2);
            size *= (1.0 - progress * 0.6);

            vec2 diff = (st - vec2(x, y)) * vec2(1.0, aspect);
            float d = length(diff);

            float glow = smoothstep(size * 2.0, 0.0, d);
            float halo = smoothstep(size * 3.6, size * 0.5, d) * 0.25;

            float fade = smoothstep(0.0, 0.15, progress) * smoothstep(0.85, 0.45, progress);
            float sparkAlpha = (glow + halo) * fade * (0.55 + 0.45 * seed);

            color += doneSpark * sparkAlpha * 1.2;
            alpha = max(alpha, sparkAlpha * 0.75);
        }
    } else if (uFill > 0.0) {
        if (st.y <= uFill) {
            color = activeTrack * coreLine;
            alpha = coreLine * 0.94;
        }

        if (uFill > 0.008) {
            const int SPARKS = 36;

            for (int i = 0; i < SPARKS; i++) {
                float id = float(i);

                float seed = hash(id * 13.7 + 2.3);
                float seed2 = hash(id * 27.1 + 5.9);
                float seed3 = hash(id * 41.3 + 9.1);

                float life = 1.25 + 0.85 * seed;
                float birth = hash(id * 8.3) * 3.2;
                float age = mod(uTime + birth, life);
                float progress = age / life;

                if (progress > 0.88) continue;

                float baseY = 0.05 + 0.90 * seed2;
                baseY = min(baseY, uFill * 0.97);

                float vy = -0.15 + 0.30 * seed3;
                float gravity = 0.23;
                float y = baseY + vy * progress - 0.5 * gravity * progress * progress;

                if (y < 0.01 || y > uFill + 0.04) continue;

                float side = (seed > 0.5) ? 1.0 : -1.0;
                float outSpeed = 0.18 + 0.20 * hash(id * 19.5);
                float x = 0.5 + side * (0.055 + outSpeed * progress * (1.0 + 0.6 * sin(progress * 5.8)));

                float wobble = 0.018 * sin(uTime * 2.9 + id * 3.7) * (1.0 - progress);
                x += wobble * side;

                float size = 0.011 + 0.010 * hash(id * 33.1);
                size *= (1.0 - progress * 0.50);

                vec2 diff = (st - vec2(x, y)) * vec2(1.0, aspect);
                float d = length(diff);

                float glow = smoothstep(size * 2.15, 0.0, d);
                float halo = smoothstep(size * 3.9, size * 0.48, d) * 0.30;

                float fadeIn = smoothstep(0.0, 0.09, progress);
                float fadeOut = smoothstep(0.88, 0.48, progress);
                float lifeFade = fadeIn * fadeOut;

                float brightness = 0.75 + 0.55 * hash(id * 51.7);
                float sparkAlpha = (glow + halo) * lifeFade * brightness;

                color += sparkColor * sparkAlpha * 1.65;
                alpha = max(alpha, sparkAlpha * 0.90);
            }
        }
    }

    fragColor = vec4(color, clamp(alpha, 0.0, 1.0));
}