# Handoff — personagem

_Atualizado: 2026-12-14_

## Estado atual

O corpo Quaternius foi **substituído pelo arqueiro** do pacote `personagens/1`
(rig Mixamo, 65 ossos) e a cabeça agora é **2D em camadas**, presa ao osso
`mixamorig_Head`. As 48 animações (UAL + 3 clipes espanhóis + 2 FBX Mixamo)
foram retargetadas e assadas dentro de `assets/characters/archer/archer.glb`;
não há mais UAL em runtime. A criação de personagem oferece altura, porte e
cabelo (o seletor de gênero saiu). Colisão, câmera, ataque e game feel
continuam iguais. Testes headless verdes; previews em `docs/personagens/`.

## Última sessão

Montou o pipeline completo: rig por proxy de voxel, A-pose em coordenadas de
mundo, retarget por delta (mundo no tronco, swing nos membros), bake/export do
GLB, atlas 2D de 4 vistas com color bleed e máscara de cabelo, `PlayerVisual`
novo e previews. Corrigiu os 312 vértices sem peso (esticões) e 1.705 vértices
da capa que seguiam o antebraço/mão nas costas. Cabeça 2D valida em Idle, Walk
e Sword_Attack. Commit: `2a5a8e2`.

## Próximo passo

1. Revisar os pesos de tecido nos clipes de giro/two-hand
   (`Charged_Spinning_Attack`, `Idle_2hand`): a capa ainda abre em triângulos
   em alguns quadros. Ver `tools/blender/build_archer.py` (`fix_back_cloth`,
   `fix_cloth_weights`).
2. Decidir a arma do arqueiro: manter a espada provisória ou modelar um arco
   simples; o arco dourado do pacote tem 542.993 verts.
3. Usar as expressões faciais da folha (25 rostos) por evento: dano, ataque,
   morte. Hoje só a neutra está no atlas.
4. Reavaliar a escala do herói (1,37 m com cabeça) contra mobs e cenário.
5. Ligar `Interact` e `Death01` quando fizer sentido no gameplay.

## Bloqueios e dúvidas

- Tecido em poses extremas ainda estica; não bloqueia o gameplay atual.
- O corpo é bem menor que o antigo (1,8 m). Decidir se escala o modelo ou o
  mundo.
- A cabeça 2D é uma vista por ângulo (4 no total); não há expressões nem
  transição suave entre vistas.

## Onde parei

Plano ativo: `docs/planos/em-execucao/2026-12-14-personagem-arqueiro-cabeca-2d.md`,
passos 1–9 concluídos; 10–13 pendentes. O plano do Quaternius
(`2026-12-06-personagem-forge2d.md`) foi movido para `concluidos/` com nota de
substituição. Decisão nova: D013; D007 substituída.

## Pendências de repositório

- Trabalho concorrente não commitado: `project.godot`, `GiantMob.gd`, `HUD.gd`,
  `InteractableItem.gd`, `MainWorld.gd`, `Player.gd`, `SmallMob.gd`, `Dungeon*`
  e assets untracked. Não faz parte desta frente; não commitar junto.
- `tools/blender/__pycache__` é lixo local, não versionar.
