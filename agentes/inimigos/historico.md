# Histórico — inimigos

## 2026-12-09

- Fez: análise do board "animais zombie", separação das refs de ambientação, plano da primeira leva e dispatch de 2 subagentes de asset.
- Resultado: 4 modelos em produção (cão, lobo de musgo, coelho, aranha); nenhum integrado.
- Commit(s): docs(inimigos): cria plano da primeira leva de animais zumbis
- Aprendizado: o board mostra 6 pins por carga para visitante; os outros 4 só aparecem em reloads. Pins 6–9 não são inimigos.

## 2026-12-09 (assets)

- Fez: gerou 4 animais zumbis low-poly no Blender 5.3 com script único, salvou `.blend`, exportou `.glb`, renderizou previews 3/4/topo e reimportou cada GLB para conferir.
- Resultado: `zombie_hound` (1.192 tri), `moss_wolf` (960), `zombie_rabbit` (656), `zombie_spider` (972), todos com partes separadas para animação procedural. Contato em `docs/desenvolvimento/arte/inimigos/contato_primeira_leva.jpg`.
- Commit(s): `3ebb6e3` art(inimigos): adiciona primeira leva de animais zumbis
- Aprendizado: Blender Workbench renderiza headless no Windows; os subagentes caíram por limite de uso e a geração local resolveu sem bloquear.

## 2026-12-11 (integração)

- Fez: criou `ZombieVisual.gd` com toon shading, contorno e animação procedural; integrou no `SmallMob` com colisão por criatura e fallback; fez o `MainWorld` spawnar as quatro silhuetas.
- Resultado: os 4 inimigos aparecem no mundo, com leitura distinta em showcase 3D. Batalha por turnos ainda não usa os modelos.
- Commit(s): `864df65` feat(mobs): integra animais zumbis no mundo
- Aprendizado: o GLB mantém os nomes dos nós e materiais; dá para animar sem rig. O `player_toon` precisa de fill extra para mobs pequenos na sombra.

## 2026-12-14 (chefe javali)

- Fez: rigou o javali estático com a armadura do Bull no Blender headless, criou pesos por distância, reduziu texturas 4096→1024, exportou GLB com seis clipes e integrou como `GiantMob`/`JavaliVisual`; adicionou drop `dna_javali`.
- Resultado: chefe de 2,1 m no mundo em `(-20, 0, 17)`, 420 HP, 26 ATK, cabeçada antes da batalha; `javali.glb` caiu de 41,6 MB para 6,3 MB.
- Commit(s): `c6f34e6` feat(mobs): adiciona chefe Javali Cogumelo rigado
- Aprendizado: `ARMATURE_AUTO` falhou silenciosamente na malha Meshy (peso zero); pesos manuais resolvem. `image.scale()` não afeta o export glTF enquanto a imagem estiver packed — recarregar do disco antes de exportar.


