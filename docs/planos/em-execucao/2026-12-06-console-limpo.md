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

- [ ] 1. Capturar o console real: abrir no editor, F5, jogar até entrar e sair de uma batalha, copiar o Output inteiro para `docs/desenvolvimento/pesquisa/2026-12-06-log-console.md`.
- [ ] 2. Classificar linha por linha: fatal / erro de script / erro de recurso / warning de import / spam de print. Ordenar por frequência.
- [ ] 3. Rodar cada cena isolada para separar problema de cena de problema de fluxo: `Main.tscn`, `HUD.tscn`, `TurnBattle.tscn`.
- [ ] 4. Corrigir um grupo por commit, do erro que aparece sempre para o que aparece em caso raro. Anotar aqui o que era e o que virou.
- [ ] 5. Limpar prints de debug (`MainWorld.gd`, `HUD.gd`, `TurnBattle.gd`) ou concentrar atrás de uma flag única de debug.
- [ ] 6. Revalidar o fluxo completo e anexar o log limpo.

## Critério de aceite

- [ ] Abrir o projeto no editor sem `ERROR` nem `WARNING` no console.
- [ ] Explorar, abrir inventário, interagir e vencer uma batalha sem erro.
- [ ] Log final limpo salvo em `docs/desenvolvimento/pesquisa/`.
- [ ] Um commit por correção, no formato `fix(escopo): ...`.

## Notas durante a execução

_(preencher durante o trabalho)_

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
