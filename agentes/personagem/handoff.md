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
física e a textura provisória de sobrevivente; registrou a decisão D007.

## Próximo passo

1. Revisar no jogo andar/correr/atacar/stealth e ajustar o grip da espada e a
   velocidade das animações (pés sem deslizar).
2. Quando o `human_apose` do forge2D chegar, trocar a malha/textura mantendo o
   esqueleto de 65 ossos e a UAL.
3. Passar `Player.apply_appearance(...)` para a tela de criação (agente UI).
4. Substituir a textura provisória por arte manual de naufrágio (tecido, corda,
   algas, botas) quando a frente de arte definir a paleta final.

## Bloqueios e dúvidas

- `human_apose` continua vazio; o Quaternius é placeholder.
- Limites da customização (altura, porte, cabelo, pele) ainda em aberto.

## Onde parei

`docs/planos/em-execucao/2026-12-06-personagem-forge2d.md`, passos 1–7 e 8a
concluídos; passos 8 (ajuste fino), 9 (malha final) e 10 (UI) pendentes.

## Pendências de repositório

- `project.godot` tem alteração externa (remoção de MSAA) ainda não commitada.
- A biblioteca externa em `assets/animals`, `assets/enemies`, `assets/items`,
  `assets/characters/racas` e `UAL1_Standard_RM.glb` está untracked; não faz
  parte desta frente.
