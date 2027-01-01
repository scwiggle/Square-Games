shader_type canvas_item;

uniform sampler3D noise: repeat_enable;
uniform sampler3D color_noise: repeat_enable;

const int slices = 50;
const float slice_range = 2.0;

const float slice_step = slice_range / float(slices);

const vec3 colors[] = {
	vec3(0, 255, 255.0) / 255.0,
	vec3(255.0, 0, 255.0) / 255.0,
	vec3(0, 0, 255.0) / 255.0
};

void fragment() {
	vec3 out_color = vec3(0, 0, 0);
	float out_alpha = 0.0;
	
	vec2 ray = (UV - 0.5) * vec2(REGION_RECT.w / REGION_RECT.z, 1.0) / 1.5;
	
	float offset = TIME / 10.0;
	float step_length = length(ray) * slice_step;
	
	for (int i = 0; i < slices; i++) {
		float dist = (float(i) * slice_step);
		
		vec3 sample_position = vec3(ray * dist, offset + dist);
		
		float texture_density = texture(noise, sample_position).r;
		
		float alpha_here = 1.0 - exp(-smoothstep(0.4, 0.7, texture_density) * slice_step * 0.7);
		
		float color_total = 0.0;
		vec3 color_here = vec3(0.0);
		
		for (int i2 = 0; i2 < 3; i2++) {
			float weight = exp(texture(color_noise, sample_position + float(i2) * vec3(17.3, 31.7, 47.1) / 128.0).r * 5.0);
			color_here += weight * colors[i2];
			color_total += weight;
		}
		color_here /= color_total;
		
		out_color += (1.0 - out_alpha) * alpha_here * color_here;
		out_alpha += (1.0 - out_alpha) * alpha_here;
	}
	
	
	COLOR = vec4(out_color, out_alpha);
	
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
