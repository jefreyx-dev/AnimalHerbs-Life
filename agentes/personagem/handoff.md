# Handoff — personagem

_Atualizado: 2026-12-06_

## Estado atual

Plano B executado: base Superhero Quaternius (M/F), 65 ossos, UAL tocando sem
retarget. O `Player.gd` usa `PlayerVisual`; a espada fica no osso `hand_r`.
A textura realista foi trocada por uma **provisória de naufrágio**, gerada por
`tools/generate_player_texture.py` e aplicada em runtime (só o albedo; normal e
roughness originais continuam). Colisão, câmera, ataque e game feel mantidos.
Testes headless verdes e screenshots em `docs/personagens/`.

## Última sessão

Integrou o modelo, as animações da UAL, filtro nearest, o hook de customização
física e a textura provisória de sobrevivente; registrou a decisão D007. Nas
sessões seguintes, casou a velocidade da animação com o passo real, corrigiu o
encaixe da espada e fez o ataque durar o clipe inteiro (2,2x, ~0,70 s).

## Próximo passo

1. Quando o `human_apose` do forge2D chegar, trocar a malha/textura mantendo o
   esqueleto de 65 ossos e a UAL.
2. Passar `Player.apply_appearance(...)` para a tela de criação (agente UI).
   Já existe trabalho em andamento de outra sessão nessa frente.
3. Substituir a textura provisória por arte manual de naufrágio (tecido, corda,
   algas, botas) quando a frente de arte definir a paleta final.
4. Se o deslize dos pés ainda incomodar, rever `walk_speed`/`sprint_speed`
   (6,2/9,6 m/s) contra o passo natural (1,02/3,51 m/s).
5. Ligar `Interact` e `Death01` quando fizer sentido no gameplay.

## Bloqueios e dúvidas

- `human_apose` continua vazio; o Quaternius é placeholder.
- Limites da customização (altura, porte, cabelo, pele) ainda em aberto.

## Onde parei

`docs/planos/em-execucao/2026-12-06-personagem-forge2d.md`, passos 1–8 concluídos;
9 (malha final) e 10 (UI) pendentes. O grip da espada foi validado em close e
está correto.

## Pendências de repositório

- `project.godot` tem alteração externa (remoção de MSAA) ainda não commitada.
- A biblioteca externa em `assets/animals`, `assets/enemies`, `assets/items`,
  `assets/characters/racas` e `UAL1_Standard_RM.glb` está untracked; não faz
  parte desta frente.
