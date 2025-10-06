// negative.glsl
extern number strength;

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
    vec4 texcolor = Texel(texture, texture_coords);
    texcolor.rgb = mix(texcolor.rgb, vec3(1.0) - texcolor.rgb, strength);
    return texcolor * color;
}