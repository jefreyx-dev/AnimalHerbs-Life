# Personagem: importar e rigar o humano do forge2D

- **Status:** em execucao
- **Dono:** `agentes/personagem`
- **Criado:** 2026-12-06
- **Atualizado:** 2026-12-06
- **Área:** player

## Objetivo

Substituir o boneco montado em código por um humano rigado, com roupa de naufrágio e textura pixel art, animado e pronto para receber as outras 8 raças trocando malha/textura.

## O que existe hoje

- `scripts/Player.gd` monta o visual em código: `CapsuleMesh` (torso), `SphereMesh` (cabeça), `BoxMesh` (espada), além das malhas de debug de hitbox.
- Movimento, sprint, stealth, ataque, interação e câmera **já funcionam** no `CharacterBody3D`. Trocar o visual, não a lógica.
- Kits já na máquina: `Projeto Game AI\Universal Animation Library[Standard]` e `Universal Base Characters[Standard]`.
- Direção de arte: `docs/desenvolvimento/arte/direcao-de-arte-fase-1.md`.

## Passos

- [ ] 1. Confirmar o pacote no forge2D (`...\AnimalsHerblife\human_apose`): hoje a pasta existe vazia. Validar nome, escala em metros, eixo (Y-up, frente -Z), A-pose, textura e formato de export.
- [ ] 2. Definir esqueleto compatível com **Humanoid / `SkeletonProfileHumanoid`**, para permitir retarget da Universal Animation Library.
- [ ] 3. Exportar `.glb` (malha + armature + textura) e colocar em `assets/characters/player/`.
- [ ] 4. Ajustar import no Godot: Root Type = Skeleton3D, escala, filtro **nearest** e mipmap conforme direção de arte.
- [ ] 5. Trocar as malhas procedurais do `Player.gd` pelo modelo, mantendo `CapsuleShape3D` e a câmera (55°, FOV 48).
- [ ] 6. Animar: idle, walk, run, attack, hit via `AnimationTree`, ligado às mesmas ações de input.
- [ ] 7. Validar altura do modelo vs. cápsula, alcance do ataque e shake de câmera.

## Critério de aceite

- [ ] Personagem visível, animando ao andar, correr e atacar.
- [ ] Colisão e câmera iguais ou melhores que as do protótipo.
- [ ] Nenhum erro de import no console.
- [ ] Estrutura pronta para as outras raças sem reescrever o `Player.gd`.

## Em aberto

- A textura pixel art vai no modelo 3D ou o personagem vira sprite/billboard? O `human_apose` sugere 3D — **confirmar antes de exportar**.
- Paleta e detalhes da roupa de naufrágio dependem da spec de arte.

## Notas durante a execução

_(preencher durante o trabalho)_

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
