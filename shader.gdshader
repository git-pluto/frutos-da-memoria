shader_type canvas_item;

// padrão da mancha de aquarela
uniform sampler2D textura_de_ruido : repeat_enable;
uniform sampler2D textura_do_papel;

// progresso  (0.0 = só o papel, 1.0 = pintura toda revelada)
uniform float quantidade_revelada : hint_range(0.0, 1.0) = 0.0;

uniform float suavidade_da_borda : hint_range(0.01, 0.5) = 0.1;

// valores maiores = manchas menores
uniform float escala_das_manchas : hint_range(1.0, 10.0) = 3.0; 

void fragment() {
    
    vec4 cor_da_imagem = texture(TEXTURE, UV);
    vec4 cor_do_papel = texture(textura_do_papel, UV);
    
    // multiplica o uv (x,y) pra encolher as manchas
	//COLOR = texture(TEXTURE, UV);
    float valor_do_ruido = texture(textura_de_ruido, UV * escala_das_manchas).r;
    
    // calcula a distância do babadp do pixel atual até o centro da tela ui
    float distancia_do_centro = distance(UV, vec2(0.5, 0.5));
    
    float revelacao_ajustada = (quantidade_revelada * 2.0) - distancia_do_centro;
    
    //calcula o babado la da mistura 
	//smootgstep = (min, max, x)
    float mistura = smoothstep(valor_do_ruido - suavidade_da_borda, valor_do_ruido + suavidade_da_borda, revelacao_ajustada);
    
    //aplica cor
    COLOR = mix(cor_do_papel, cor_da_imagem, mistura);
}