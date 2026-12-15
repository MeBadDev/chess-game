shader_type canvas_item;

uniform vec4 bg_color : source_color = vec4(0.08, 0.09, 0.12, 1.0);
uniform vec4 diamond_color : source_color = vec4(0.35, 0.40, 0.52, 1.0);

uniform float diamond_density : hint_range(4.0, 120.0, 1.0) = 24.0;
uniform float diamond_size : hint_range(0.02, 0.48, 0.01) = 0.22;
uniform float edge_softness : hint_range(0.001, 0.1, 0.001) = 0.015;
uniform vec2 scroll_speed = vec2(0.35, 0.35);

// Wave controls
uniform float wave_amp : hint_range(0.0, 0.25, 0.005) = 0.04;
uniform float wave_freq : hint_range(0.5, 15.0, 0.1) = 4.0;
uniform float wave_speed : hint_range(0.0, 10.0, 0.1) = 2.0;

// transparency
uniform float gradiant_val: hint_range(0.0, 1.0, 0.01) = 1.0;
void fragment() {
	vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;
	float min_dim = min(resolution.x, resolution.y);

	vec2 aspect_uv = (FRAGCOORD.xy - 0.5 * resolution) / min_dim;

	// Offset Y using a sine wave across X and time
	float wave_offset = sin(aspect_uv.x * wave_freq + TIME * wave_speed) * wave_amp;
	vec2 waved_uv = vec2(aspect_uv.x, aspect_uv.y + wave_offset);

	vec2 moved_coord = waved_uv * diamond_density - scroll_speed * TIME;

	vec2 cell_uv = fract(moved_coord) - 0.5;

	float dist = abs(cell_uv.x) + abs(cell_uv.y);

	float diamond_mask = 1.0 - smoothstep(
		diamond_size - edge_softness,
		diamond_size + edge_softness,
		dist
	);

	float grad_value = mix(1.0, 0.5, gradiant_val * (UV.y - 0.2));
	vec4 gradiant = vec4(grad_value , grad_value, grad_value, 1);
	COLOR = mix(bg_color, diamond_color, diamond_mask) * gradiant;
}