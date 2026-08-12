shader_type spatial;

render_mode unshaded, cull_front, depth_draw_opaque;

//============================
// OUTLINE
//============================
uniform float outline_width : hint_range(0.0001,0.02) = 0.0015;

//============================
// TEXTURA DEL BORDE
//============================
uniform sampler2D outline_texture : source_color;

uniform vec4 outline_tint : source_color = vec4(1.0,1.0,1.0,1.0);

// 0 = negro
// 1 = textura original
// >1 = más brillante
uniform float brightness : hint_range(0.0,2.0) = 0.5;

// Saturación
uniform float saturation : hint_range(0.0,2.0) = 1.0;

void vertex()
{
    vec3 view_normal = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);

    vec4 view_vertex = MODELVIEW_MATRIX * vec4(VERTEX,1.0);

    // Grosor casi constante en pantalla
    view_vertex.xyz += view_normal * outline_width * -view_vertex.z;

    POSITION = PROJECTION_MATRIX * view_vertex;
}

void fragment()
{
    vec4 tex = texture(outline_texture, UV);

    // Saturación
    float gray = dot(tex.rgb, vec3(0.299,0.587,0.114));
    vec3 color = mix(vec3(gray), tex.rgb, saturation);

    // Oscurecer / aclarar
    color *= brightness;

    // Tinte
    color *= outline_tint.rgb;

    ALBEDO = color;

    ALPHA = tex.a * outline_tint.a;
}