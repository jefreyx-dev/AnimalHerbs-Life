# Console limpo: zerar erros e avisos do Godot

- **Status:** em execucao
- **Dono:** `agentes/prototipo`
- **Criado:** 2026-12-06
- **Atualizado:** 2026-12-06
- **Área:** world | player | hud | battle | docs

## Objetivo

O projeto abre, roda e joga (explorar → interagir → batalha → voltar) sem nenhum `ERROR` ou `WARNING` no console. Base limpa antes de mexer em render e de importar os assets finais.

## Estado conhecido em 06/12/2026

- Godot 4.7.2 em `C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe`.
- `godot --headless --path . --quit-after 240` roda **limpo**: só imprime `MAINWORLD READY`.
- `godot --headless --path . --editor --quit` também não acusou erro de import.
- Conclusão provisória: o que suja o console deve estar em **render janela/D3D12**, em **fluxo interativo** (HUD, inventário, batalha) ou em aviso que só aparece no editor. Não trabalhar de memória — capturar o log real.

## Passos

- [ ] 1. Capturar o console real: abrir no editor, F5, jogar até entrar e sair de uma batalha, copiar o Output inteiro para `docs/desenvolvimento/pesquisa/2026-12-06-log-console.md`. _(adiado: humano pediu para ler o código primeiro, sem rodar testes agora)_
- [x] 2. Classificar linha por linha: fatal / erro de script / erro de recurso / warning de import / spam de print. Ordenar por frequência. _(feito por leitura estática, sem log; ver notas)_
- [ ] 3. Rodar cada cena isolada para separar problema de cena de problema de fluxo: `Main.tscn`, `HUD.tscn`, `TurnBattle.tscn`. _(adiado junto com o passo 1)_
- [x] 4. Corrigir um grupo por commit, do erro que aparece sempre para o que aparece em caso raro. Anotar aqui o que era e o que virou. _(commit 53c38e9: instância liberada no prompt + tipagem do player em mobs/zonas)_
- [x] 5. Limpar prints de debug (`MainWorld.gd`, `HUD.gd`, `TurnBattle.gd`) ou concentrar atrás de uma flag única de debug. _(nenhum print de debug nos scripts de gameplay; restam só os de diagnóstico em `MainWorld.gd` e `TurnBattle.gd`, ambos atrás de `autoshot.flag`)_
- [ ] 6. Revalidar o fluxo completo e anexar o log limpo. _(adiado até o humano rodar o jogo)_

## Critério de aceite

- [ ] Abrir o projeto no editor sem `ERROR` nem `WARNING` no console.
- [ ] Explorar, abrir inventário, interagir e vencer uma batalha sem erro.
- [ ] Log final limpo salvo em `docs/desenvolvimento/pesquisa/`.
- [ ] Um commit por correção, no formato `fix(escopo): ...`.

## Notas durante a execução

- 06/12: execução sem log real, por leitura estática (pedido do humano). Nenhum `print()` de debug nos 10 scripts de gameplay.
- 06/12: corrigido em `53c38e9` — `_nearby_interactables` podia guardar instância já liberada; casts de `Node3D` → `PlayerController` em `SmallMob`, `GiantMob` e `EncounterZone`.
- Suspeitas anotadas, fora do escopo desta passada:
  - `TurnBattle.gd` / `MainWorld.gd`: screenshot salva em caminho absoluto pessoal (`c:/Users/.../prints`) — falha se a pasta não existir e fere a regra de não versionar caminho pessoal.
  - `TurnBattle.gd:37`: `get_image()` pode vir `null` (headless) antes do `save_png`.
  - `Player.gd:180`: `herbbeasts_changed` duas vezes no mesmo frame pode duplicar o rig do companheiro.
  - `GameState.gd:68`: comparar `timer` float com `== 0.0`; usar `<= 0.0`.
  - `GameState.gd:314`: `RANKS.find()` inválido devolve `-1` e cai silenciosamente em `"S"`.
  - `SmallMob.mob_name` e `TurnBattle.beast_rigs` são campos mortos; `battle_context["active"]` é escrito e nunca lido/resetado.
  - `assets/ui/ui_theme.tres` (untracked) é carregado por `HUD.gd`/`TurnBattle.gd`; precisa ser commitado junto com a frente de UI ou vira erro de recurso.

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
