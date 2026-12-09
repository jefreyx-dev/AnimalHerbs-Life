# Handoff — personagem

_Atualizado: 2026-12-09_

## Estado atual

Plano B executado: base Superhero Quaternius (M/F), 65 ossos, UAL tocando sem
retarget. O `Player.gd` usa `PlayerVisual`; a espada fica no osso `hand_r`.
A textura realista foi trocada por uma **provisória de naufrágio**, gerada por
`tools/generate_player_texture.py` e aplicada em runtime (só o albedo; normal e
roughness originais continuam). Colisão, câmera, ataque e game feel mantidos.
O player agora usa **cel shading** (flat shading, bandas duras, sombra colorida
e contorno) alinhado à Bíblia de Arte (D011/D012); mundo e mobs ainda não.
Testes headless verdes e screenshots em `docs/personagens/` e
`Desktop\AnimalHerbs\prints\`.

## Última sessão

Integrou o modelo, as animações da UAL, filtro nearest, o hook de customização
física e a textura provisória de sobrevivente; registrou a decisão D007. Nas
sessões seguintes, casou a velocidade da animação com o passo real, corrigiu o
encaixe da espada e fez o ataque durar o clipe inteiro (2,2x, ~0,70 s). Em
09/12, a pedido do humano, o player recebeu o shader de cel shading
(`assets/shaders/player_toon.gdshader`), cabelo placeholder com franja/laterais
e luz de prévia na criação. Commit: `76c537f art(player): adiciona cel shading
flat com contorno`.

## Próximo passo

1. Estender o cel shading a mobs, itens e cenário (hoje só o player). Reutilizar
   `player_toon.gdshader` ou uma variante com sombra por material.
2. Quando o `human_apose` do forge2D chegar, trocar a malha/textura mantendo o
   esqueleto de 65 ossos e a UAL. A textura pintada atual e o cabelo procedural
   não seguem a bíblia (blocos de cor + malha facetada).
3. Passar `Player.apply_appearance(...)` para a tela de criação (agente UI).
   Já implementado em `CharacterCreation.gd`.
4. Se o deslize dos pés ainda incomodar, rever `walk_speed`/`sprint_speed`
   (6,2/9,6 m/s) contra o passo natural (1,02/3,51 m/s).
5. Ligar `Interact` e `Death01` quando fizer sentido no gameplay.

## Bloqueios e dúvidas

- `human_apose` continua vazio; o Quaternius é placeholder.
- Limites da customização (altura, porte, cabelo, pele) ainda em aberto.
- A textura pintada e o cabelo procedural são provisórios; a Bíblia de Arte pede
  blocos de cor e malha facetada.
- Mundo/mobs ainda não usam o cel shading; a mistura é visível em jogo.

## Onde parei

`docs/planos/em-execucao/2026-12-06-personagem-forge2d.md`, passos 1–8 concluídos;
9 (malha final) pendente. A UI de criação foi concluída em
`docs/planos/concluidos/2026-12-09-criacao-personagem.md` e o cel shading em
`docs/planos/concluidos/2026-12-09-cel-shading-personagem.md`. O grip da espada
foi validado em close e está correto.

## Pendências de repositório

- `project.godot` tem alteração externa (remoção de MSAA) ainda não commitada.
- A biblioteca externa em `assets/animals`, `assets/enemies`, `assets/items`,
  `assets/characters/racas` e `UAL1_Standard_RM.glb` está untracked; não faz
  parte desta frente.
