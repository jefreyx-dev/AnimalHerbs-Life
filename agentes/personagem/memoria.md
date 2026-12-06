# Memória durável — personagem

## Padrões do projeto que uso

- `Player.gd` monta o visual em código: cápsula (torso), esfera (cabeça), caixa (espada). A lógica de movimento/combate fica no mesmo `CharacterBody3D` — trocar só o visual.
- Câmera top-down em 55°, FOV 48; personagem precisa ler bem de cima.
- Base A-pose em `Projeto Game AI\AnimalsHerblife\human_apose` (forge2D).

## Armadilhas

- Escala em metros: conferir antes de exportar, senão o modelo entra gigante/pequeno.
- Retarget exige esqueleto Humanoid compatível; rig próprio inventado quebra a Universal Animation Library.
- Pixel art: filtro nearest; mipmap pode borrar a textura.

## Caminhos e comandos úteis

- Universal Animation Library: `Projeto Game AI\Universal Animation Library[Standard]`
- Universal Base Characters: `Projeto Game AI\Universal Base Characters[Standard]`
- GDD: `Projeto Game AI\GDD - Fase 1 As 9 Raças (v4).docx`

## Decisões que me afetam

- D005 — UI final vem de assets, não de código
- D006 — pixel art alta densidade, sem dithering
