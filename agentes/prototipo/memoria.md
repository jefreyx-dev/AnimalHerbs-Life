# Memória durável — protótipo

## Padrões do projeto que uso

- Godot 4.7.2 em `C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe`.
- Teste rápido sem abrir janela: `godot --headless --path . --quit-after 240` → deve imprimir só `MAINWORLD READY`.
- Import/erros do editor: `godot --headless --path . --editor --quit`.
- Viewport 1600×900; câmera top-down 55°, FOV 48.
- Máquina de referência (piso do projeto): Ryzen 5 3400G, Vega 11 (iGPU, 2 GB compartilhados), ~6 GB RAM, tela 59 Hz. Orçamento de 16,6 ms/frame.

## Armadilhas

- `HUD.tscn` e `TurnBattle.tscn` têm 1 nó cada: toda a UI/3D é criada em código. "Sumiu da cena" = olhe o `.gd`.
- MSAA (`msaa_3d=2` = 4×) e soft shadows 3 foram desligados/baixados em `722d6b2`; se o look voltar "duro", testar FXAA antes de reverter.
- D3D12 em iGPU pode render menos que Vulkan: testar backend antes de cortar qualidade visual.
- 8 GB de RAM total: editor + Godot + navegador competem. Não rodar import pesado em paralelo.
- Sessões paralelas mexem nos mesmos docs: antes de reescrever um plano/handoff, checar `git status` e `git show HEAD:<arquivo>` para não apagar progresso de outro agente.
- `MainWorld` já cacheia materiais por albedo/roughness (`722d6b2`); não voltar a criar material por mesh.

## Caminhos e comandos úteis

- Cena principal: `res://scenes/Main.tscn`
- Assets externos (forge2D): `Projeto Game AI\AnimalsHerblife\game_icons` e `human_apose`

## Decisões que me afetam

- D004 — push direto em `main`, sem `--force`
- D006 — pixel art: MSAA não agrega, priorizar perf
