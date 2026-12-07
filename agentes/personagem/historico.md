# Histórico — personagem

## 2026-12-06

- Fez: recebeu a pasta de agente e o plano de import/rig.
- Resultado: nada alterado no projeto ainda.
- Commit(s): `docs(agentes): cria agentes de personagem, ui e prototipo`.
- Aprendizado: —

## 2026-12-06 (sessão 2)

- Fez: executou o Plano B aprovado — base Superhero Quaternius (M/F), esqueleto
  de 65 ossos, clipes da UAL sem retarget, `PlayerVisual`, integração no
  `Player.gd`, espada no `hand_r`, filtro nearest, hook de customização,
  testes headless e screenshots de revisão.
- Resultado: personagem visível e animando no jogo; `tests/test_player_visual.gd`
  verde (65 ossos, 9 clipes, altura, walk sem root motion).
- Commit(s): `b07f7ff` (assets) e `276790e` (feat).
- Aprendizado: o projeto usa +Z como frente; não girar o glTF em PI. `class_name`
  global pode falhar em headless com cache velho; usar `preload` no `Player.gd`.
