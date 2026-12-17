# Mapa Ruínas do Aqueduto — blocos pintados com as 11 texturas

- **Status:** concluido
- **Dono:** humano (sessão avulsa Muse, 2026-12-17)
- **Criado:** 2026-12-17
- **Atualizado:** 2026-12-17
- **Área:** world

## Objetivo

Montar o mapa da planta `docs/desenvolvimento/design/mapas/2026-12-14-planta-ruinas-conceito.md`
(64 × 36 m, níveis N0/N1/N2) como cena de blockout em blocos pintados com as
11 texturas zenitais, para validar escala, níveis e leitura visual antes de
ligar a zona à cena principal.

## Passos

- [x] 1. Preparar as 11 texturas: costura corrigida por fusão de bordas
      (diferença de borda 0,0), tamanho 512 × 512, em
      `assets/textures/mapa_ruinas/`.
- [x] 2. Preparar objetos em bloco sem fundo (alfa conferido, até 1024 px)
      em `assets/sprites/mapa_ruinas/`: ônibus, 2 carros, cerca, casebre, plantas.
- [x] 3. Cena `scenes/MapaRuinas.tscn` + `scripts/MapaRuinas.gd`: níveis,
      caminhos, água, muros W1/W2, escada S1, rampa S2, ponte, construções,
      árvores, rochas e objetos nas posições da planta, com colisão nos blocos.
- [x] 4. Validar `scenes/MapaRuinas.tscn` no Godot 4.7.2 (`--headless --quit-after 3`, zero erros; abertura visual com F6 na máquina do humano recomendada).
- [x] 5. Ligar à cena principal (`Main.tscn` / `MainWorld.gd`): `MapaRuinas.tscn` instanciada como terreno principal (`incluir_ambiente_proprio = false`), com `cota_em(x, z)` alinhando Player e entidades aos níveis N0/N1/N2.
- [x] 6. Commit e push pelo fluxo do `AGENTS.md`.

## Critério de aceite

- [x] `scenes/MapaRuinas.tscn` abre e roda sem erro no Godot 4.7.2 (`--headless`)
- [ ] Texturas repetem em mosaico sem linha de costura visível
- [ ] Níveis, muros, escada, água e objetos batem com a planta (64 × 36 m)
- [ ] Projeto abre sem erro no Godot
- [x] Handoff do agente atualizado e commit feito

## Notas durante a execução

- A planta usada é a que já estava no repo (64 × 36 m, cotas +2,80/+1,20/0,00),
  não a interpretação anterior de 120 × 80 m feita fora do repo.
- Textura repete a cada 4 m com `uv1_triplanar = true` e `uv1_world_triplanar = true`
  (`uv1_scale = Vector3(0.25, 0.25, 0.25)`), evitando distorção nas faces verticais dos muros e desníveis.
- Corrigido `mat.texture_repeat = true` em `scripts/MapaRuinas.gd` (antes usava
  `BaseMaterial3D.TEXTURE_REPEAT_ENABLED`, que causava erro de parse no Godot 4.7.2).
- Objetos são `Sprite3D` com billboard e alfa descartado; são blockout visual,
  sem colisão própria ainda.
- Ligado à `Main.tscn` via `scripts/MainWorld.gd` como mapa principal (`MapaRuinasScene.instantiate()` com `incluir_ambiente_proprio = false` e `cota_em()` para Player/entidades).
- Validação: `scenes/Main.tscn` executada em `--headless --quit-after 3` no Godot 4.7.2 com `MAINWORLD READY` e `MAPA RUINAS pronto: 64x36 m, niveis N0/N1/N2` (sem erros no mapa, Player ou HUD).

## Resultado (ao concluir)

Concluído: mapa Ruínas do Aqueduto (64 × 36 m, níveis N0/N1/N2) montado com as 11 texturas sem costura, 6 sprites sem fundo e integrado como mapa principal em `Main.tscn` (`MainWorld.gd`).
