# Handoff — UI

_Atualizado: 2026-12-09_

## Estado atual

HUD, batalha e **criação de personagem** são **asset-driven**. O kit do forge2D está em `assets/ui/` (24 peças + 8 ícones 64×64), com `ui_theme.tres`, atlas e JSON. Não há `StyleBoxFlat`, `ColorRect` decorativo nem `Polygon2D` na UI. A tipografia é pixel (Silkscreen + Pixelify Sans, OFL) e a UI renderiza na resolução nativa da janela.

Os planos `2026-12-06-ui-forge2d.md` e `2026-12-09-criacao-personagem.md` foram concluídos e movidos para `docs/planos/concluidos/`.

## Última sessão

- Criação de personagem na primeira partida: `scripts/CharacterCreation.gd` (overlay, painel de 448 px à esquerda com altura do conteúdo) integrado no `MainWorld`.
- Prévia ao vivo no próprio pawn com `Camera3D` temporária; player pausado e HUD, companion, anel de som e hitboxes de debug ocultos durante a escolha.
- Opções: gênero masculino/feminino; altura e porte 0.95 / 1.00 / 1.05; cabelo Natural, Preto, Castanho, Ruivo, Loiro e Branco.
- `GameState` guarda `character_created` + `appearance_*`; o `Player` lê no spawn e `apply_appearance` aplica na hora.
- Cabelo provisório em `PlayerVisual._setup_hair()` (calota + volume na nuca presos ao osso `Head`), já que o Quaternius FullBody é careca.
- `autoshot` captura `00_character_creation.png`, confirma a criação e segue para exploração/inventário/batalha.
- Validado com autoshot em 1600×900 e 1280×720; `test_player_visual.gd` e `test_character_creation.gd` com 0 falhas.
- Commit: `18a1201 feat(ui): adiciona criacao de personagem com previa 3D`.

## Próximo passo

1. Save entre processos: hoje `character_created` só existe em memória, então a criação reaparece a cada nova execução. Persistir a aparência quando houver sistema de save.
2. Substituir o cabelo provisório pela malha final do forge2D quando ela chegar (mesmo osso `Head`).
3. Revisar as faixas 0.95 / 1.00 / 1.05 se a cápsula/rig mudar.
4. Opcional: carregar do atlas em runtime se o profiling pedir.

## Bloqueios e dúvidas

- Sem bloqueio técnico.
- Dúvida de escopo: a fonte é OFL, não gerada no forge2D (D009), e o cabelo é placeholder. Confirmar se a tela de criação precisa de mais opções (tom de pele, roupa) antes do save.

## Onde parei

Criação de personagem concluída, validada em 1600×900 e 1280×720, plano em `docs/planos/concluidos/`, commit `18a1201`. Assets não rastreados de outras frentes (`assets/animals/`, `characters/racas/`, `enemies/`, `items/`, `T_Hair_*`) continuam no working tree, intocados.
