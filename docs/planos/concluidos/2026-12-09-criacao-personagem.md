# Criação de personagem (primeira partida)

- **Status:** concluido
- **Dono:** `agentes/ui`
- **Criado:** 2026-12-09
- **Atualizado:** 2026-12-09
- **Área:** ui | player

## Objetivo

Abrir uma tela de criação de personagem na primeira partida, com prévia 3D ao vivo do
modelo e as opções já expostas por `Player.apply_appearance`: gênero, altura, porte e
cor de cabelo. A escolha é aplicada ao jogador e mantida durante a partida.

## Passos

- [x] 1. Guardar a aparência em `GameState` (gênero, altura, porte, cabelo e flag de
      criação concluída) e fazer o `Player` ler esses valores no `_ready`.
- [x] 2. Criar `scripts/CharacterCreation.gd`: overlay sobre o tema `ui_theme.tres`,
      com painel 9-slice, opções em botões (estado selecionado = `AccentButton`),
      divisor do kit e botão de confirmar. Sem `StyleBoxFlat`/`ColorRect`/`Polygon2D`.
- [x] 3. Integrar no `MainWorld`: pausar o player, esconder o HUD, criar câmera de
      prévia em close e restaurar tudo ao confirmar. Persistir a escolha no `GameState`.
- [x] 4. Atualizar o `autoshot` para capturar `00_character_creation.png`, confirmar a
      criação e seguir para as capturas existentes.
- [x] 5. Validar em 1600×900 e 1280×720; atualizar spec, handoff, histórico e memória;
      commit e push.

## Critério de aceite

- [x] Na primeira partida, a tela de criação aparece antes do HUD de exploração.
- [x] Trocar gênero/altura/porte/cabelo atualiza a prévia 3D na hora.
- [x] Confirmar fecha a tela, restaura câmera/HUD e mantém a aparência escolhida.
- [x] A aparência continua correta depois de voltar da batalha (recarga da cena).
- [x] Nenhum `StyleBoxFlat`, `ColorRect` decorativo ou `Polygon2D` na tela.
- [x] Legível em 1600×900 e 1280×720, sem corte de texto.
- [x] Projeto abre sem erro no Godot; handoff atualizado e commits feitos.

## Notas durante a execução

- Faixas provisórias: altura e porte em 0.95 / 1.00 / 1.05 (evita estourar a cápsula
  e o rig). Cabelo: Natural (sem tint), Preto, Castanho, Ruivo, Loiro, Branco.
- **Cabelo provisório:** o Quaternius FullBody é careca; o material "Hair" é só das
  sobrancelhas. Foi adicionada uma calota (esfera no osso Head) + volume na nuca,
  tingidos pela cor escolhida. A malha final do forge2D substitui isso.
- A prévia usa o próprio pawn do mundo e uma `Camera3D` temporária; não duplica o
  modelo em `SubViewport`.
- Durante a criação: player com `physics_process` desligado, HUD oculto, companion,
  anel de som e hitboxes de debug ocultos. Tudo é restaurado ao confirmar.
- O `autoshot` captura `00_character_creation.png`, chama `confirm()` e só então
  segue para exploração/inventário/batalha.
- Testes: `tests/test_player_visual.gd` cobre a calota de cabelo; o novo
  `tests/test_character_creation.gd` cobre abrir, confirmar, fechar e persistir a
  aparência no reload da cena.
- Validação: 1600×900 e 1280×720; capturas em
  `C:\Users\User\Desktop\AnimalHerbs\prints\00_character_creation_*.png`.
- Sem save entre processos: a criação reaparece a cada nova execução. A flag
  `GameState.character_created` só evita reabrir na mesma partida.

## Resultado (ao concluir)

Tela de criação funcional com prévia 3D ao vivo, opções de gênero/altura/porte/cabelo
e confirmação que aplica e persiste a aparência. O HUD e o loop de exploração/batalha
continuam funcionando, e a aparência sobrevive à recarga da cena. O cabelo é um
placeholder até a malha final do forge2D.
