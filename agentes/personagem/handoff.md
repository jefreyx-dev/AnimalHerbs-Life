# Handoff — personagem

_Atualizado: 2026-12-06_

## Estado atual

Plano B executado: base Superhero Quaternius (M/F), 65 ossos, UAL tocando sem
retarget. O `Player.gd` usa `PlayerVisual`; a espada fica no osso `hand_r`.
Colisão, câmera, ataque e game feel foram mantidos. Testes headless verdes e
screenshots em `docs/personagens/`.

## Última sessão

Integrou o modelo, as animações da UAL, filtro nearest, o hook de customização
física e registrou a decisão D007.

## Próximo passo

1. Revisar no jogo andar/correr/atacar/stealth e ajustar o grip da espada e a
   velocidade das animações (pés sem deslizar).
2. Quando o `human_apose` do forge2D chegar, trocar a malha/textura mantendo o
   esqueleto de 65 ossos e a UAL.
3. Passar `Player.apply_appearance(...)` para a tela de criação (agente UI).

## Bloqueios e dúvidas

- `human_apose` continua vazio; o Quaternius é placeholder.
- Textura final pixel art de naufrágio e limites da customização ainda em aberto.

## Onde parei

`docs/planos/em-execucao/2026-12-06-personagem-forge2d.md`, passos 1–7 concluídos;
passos 8–10 pendentes.

## Pendências de repositório

- `project.godot` tem alteração externa (remoção de MSAA) ainda não commitada.
- A biblioteca externa em `assets/animals`, `assets/enemies`, `assets/items`,
  `assets/characters/racas` e `UAL1_Standard_RM.glb` está untracked; não faz
  parte desta frente.
