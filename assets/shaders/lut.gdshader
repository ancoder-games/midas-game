shader_type canvas_item;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform sampler3D Lut; // This is the name for your imported LUT

void fragment() {
    COLOR = texture(Lut, texture(SCREEN_TEXTURE, SCREEN_UV).rgb).rgba;
}