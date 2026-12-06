# Memória durável — protótipo

## Padrões do projeto que uso

- Godot 4.7.2 em `C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe`.
- Teste rápido sem abrir janela: `godot --headless --path . --quit-after 240` → deve imprimir só `MAINWORLD READY`.
- Import/erros do editor: `godot --headless --path . --editor --quit`.
- Viewport 1600×900; câmera top-down 55°, FOV 48.

## Armadilhas

- `HUD.tscn` e `TurnBattle.tscn` têm 1 nó cada: toda a UI/3D é criada em código. "Sumiu da cena" = olhe o `.gd`.
- `msaa_3d=2` significa **4×**, e `soft_shadow_filter_quality=3` é o máximo — os dois primeiros knobs a testar.
- `MainWorld` cria um `StandardMaterial3D` novo por mesh de blockout: impede batching.

## Caminhos e comandos úteis

- Cena principal: `res://scenes/Main.tscn`
- Assets externos (forge2D): `Projeto Game AI\AnimalsHerblife\game_icons` e `human_apose`

## Decisões que me afetam

- D004 — push direto em `main`, sem `--force`
- D006 — pixel art: MSAA não agrega, priorizar perf
