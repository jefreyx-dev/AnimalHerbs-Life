# Personagem: arqueiro 3D + cabeça 2D em camadas

- **Status:** em execução
- **Dono:** `agentes/personagem`
- **Criado:** 2026-12-14
- **Atualizado:** 2026-12-14
- **Área:** player

## Objetivo

Substituir o corpo Quaternius pelo **arqueiro do pacote `personagens/1`** e montar
a cabeça em **camadas 2D**. O corpo é 3D, rigado no Mixamo (65 ossos); a cabeça
vem das folhas de rostos/penteados e é presa ao osso `Head` como billboard.
Continua sendo **um único herói**, com altura, porte e cabelo escolhíveis (sem
raças e sem gênero). Colisão, câmera, ataque e game feel existentes não mudam.

## Decisões

1. **Corpo:** arqueiro sem cabeça (42.937 verts, 1,135 m, PBR 4096²), rig
   **Mixamo** de 65 ossos (`mixamorig:*`). Substitui o Quaternius. Ver D013.
2. **Cabeça:** camadas 2D (escolha do humano). Atlas com 4 vistas desenhadas na
   folha: frente, 3/4, perfil e costas. O cabelo é tingido por máscara no shader.
3. **Animações:** retarget da UAL + 3 clipes espanhóis + 2 FBX Mixamo, assadas
   **dentro de `archer.glb`** (48 clipes, só rotação, sem root motion).
4. **Arma:** a espada provisória do protótipo continua no osso da mão direita.
   O arco dourado do pacote (542.993 verts) fica para a frente de combate.

## O que existe hoje

- `assets/characters/archer/archer.glb`: corpo + 48 clipes + textura 1024².
- `assets/characters/archer/head/head_atlas.png`: 4 vistas (1520×360).
- `assets/characters/archer/head/head_hair_mask.png`: máscara do cabelo.
- `assets/shaders/head_billboard.gdshader`: sprite + tintura por luminância.
- `scripts/PlayerVisual.gd`: carrega o GLB, remove trilhas de posição/escala,
  mede o passo, prende a espada e posiciona a cabeça 2D no osso `mixamorig_Head`.
- `tools/blender/build_archer.py`: importa corpo + FBX Mixamo, zera a pose,
  aplica A-pose, faz bind por proxy de voxel e corrige pesos de tecido.
- `tools/blender/bake_animations.py`: retarget e bake dos clipes no rig Mixamo.
- `tools/build_head_atlas.py`: recorta as 4 vistas, bleeda a cor sob o alfa,
  monta o atlas e a máscara de cabelo.
- `scripts/CharacterCreation.gd`: altura, porte e cabelo (sem gênero).
- `tests/test_player_visual.gd`: contrato headless do novo visual.
- `tests/preview_player_visual.gd`, `preview_hand.gd`, `preview_archer_anim.gd`:
  PNGs de revisão em `docs/personagens/` e no temp.

## Passos

- [x] 1. Organizar o pacote em `modelos/`, `imagens/` e `animacoes/`.
- [x] 2. Importar o corpo e o FBX Mixamo; zerar a pose, aplicar A-pose e escalar
      pelo pescoço.
- [x] 3. Bind por proxy de voxel (remesh 0,02 + decimate 0,35 + data transfer),
      fundir dedos na mão e corrigir pesos de pernas/tecido.
- [x] 4. Corrigir o retarget: delta de mundo no tronco e swing nos membros.
- [x] 5. Assar 48 clipes e exportar `archer.glb`.
- [x] 6. Extrair o atlas de 4 vistas + máscara de cabelo com color bleed.
- [x] 7. Trocar o `PlayerVisual` para o GLB novo, cabeça 2D e ossos Mixamo.
- [x] 8. Atualizar testes headless, calibração de passo e previews.
- [x] 9. Remover o seletor de gênero da criação (um herói só).
- [ ] 10. Revisar pesos de tecido em poses extremas (giro e duas mãos ainda
      abrem a capa em alguns quadros).
- [ ] 11. Revisar o tamanho/forma da arma para o arqueiro; decidir entre manter
      a espada provisória ou modelar um arco simples.
- [ ] 12. Usar as expressões faciais da folha (25 rostos) por evento de gameplay
      (dano, ataque, morte) em vez da expressão neutra única.
- [ ] 13. Ligar clipes de duas mãos/giro ao combate quando o gameplay pedir.

## Critério de aceite

- [x] Cabeça 2D acompanha o osso Head em Idle, Walk e Sword_Attack.
- [x] A vista da cabeça troca com o ângulo da câmera (frente/3-4/perfil/costas).
- [x] Cabelo escolhido tinge o sprite sem perder o sombreado pintado.
- [x] Altura e porte escalam o personagem e a cabeça juntos.
- [x] Colisão, câmera e ataque continuam iguais.
- [x] Nenhum erro de script/shader nos testes headless.
- [ ] Tecido sem esticões em qualquer clipe da biblioteca.
- [ ] Pés 100% sem deslize (depende de rever a velocidade do jogo).

## Em aberto

- Expressões faciais: a folha tem 25 rostos; hoje só a neutra é usada.
- O corpo é bem menor que o antigo (1,37 m com cabeça); avaliar escala contra
  mobs e cenário.
- O arco dourado do pacote não está no jogo; a espada provisória continua.
- Interact e Death01 seguem carregados, mas não ligados ao gameplay.

## Notas durante a execução

- O rig Mixamo importa em centímetros (Armature com escala ~0,0075). A arma é
  compensada em `WeaponPivot`; a cabeça não herda a escala porque é posicionada
  em coordenadas de mundo.
- Os ossos chegam ao Godot com underscore: `mixamorig_Head`, `mixamorig_RightHand`.
- O esqueleto fica girado 90° em X dentro da Armature; o eixo "para frente" dos
  ossos é **+Y local**, não Z. A medição de passo usa esse eixo e converte cm→m.
- O billboard nativo do `Sprite3D` não vale com `material_override`; o sprite é
  girado no eixo Y em `_process`.
- O retarget preserva o alvo com erro ~0°, mas ombros/quadril têm offsets de
  rest diferentes: por isso o tronco usa delta de mundo e os membros usam swing.
- 312 vértices ficaram sem peso no bind e travavam no repouso (esticões); o
  `ensure_weighted` os prende ao osso mais próximo.
- A capa tinha 1.705 vértices ligados a antebraço/mão nas costas; o
  `fix_back_cloth` move esse tecido para quadril/lombar.
- O `class_name PlayerVisual` não é confiável em headless com cache velho; o
  `Player.gd` usa `preload`.

## Resultado (ao concluir)

Em andamento: corpo, animações, cabeça 2D e testes verdes. Falta revisar tecido
em poses extremas, escala/arma e expressões.
