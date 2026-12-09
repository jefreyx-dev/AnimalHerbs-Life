# Cel shading do personagem

- **Status:** concluido
- **Dono:** `agentes/personagem`
- **Criado:** 2026-12-09
- **Atualizado:** 2026-12-09
- **Área:** player | arte

## Objetivo

Aplicar ao jogador a linguagem da Bíblia de Arte (D011): low-poly facetado,
flat shading e cel shading com sombra colorida e contorno, sem perder a textura
provisória, a UAL e a API de aparência da criação de personagem.

## Passos

- [x] 1. Criar `assets/shaders/player_toon.gdshader` com bandas duras, flat
      shading por derivadas, sombra colorida, rim light e fill frontal.
- [x] 2. Converter corpo, olhos e sobrancelhas para `ShaderMaterial` no
      `PlayerVisual`, com contorno por `next_pass` (inverted hull).
- [x] 3. Aplicar o mesmo material ao cabelo provisório e à espada.
- [x] 4. Dar forma de anime ao cabelo placeholder (franja e laterais) sem fechar
      o rosto; desligar a sombra projetada do cabelo.
- [x] 5. Adicionar luz de prévia na criação para o spawn na sombra não esconder
      o personagem.
- [x] 6. Atualizar testes headless, validar 1600×900/1280×720 e registrar
      decisão/plano.

## Critério de aceite

- [x] Personagem com bandas duras, facetas visíveis e contorno.
- [x] Textura de sobrevivente e cor de cabelo continuam funcionando.
- [x] Criação de personagem e retorno da batalha mantêm a aparência.
- [x] Testes headless verdes; projeto abre sem erro.
- [ ] Mundo, mobs e itens no mesmo estilo (próxima frente; hoje só o player).
- [ ] Malha/textura final (a textura pintada e o cabelo placeholder ainda não
      seguem a bíblia, que pede blocos de cor e malha facetada).

## Notas durante a execução

- **Flat shading:** a normal vem de `cross(dFdx(VERTEX), dFdy(VERTEX))` no
  fragment, então o glTF não precisa ser reimportado nem ter as normais
  suavizadas quebradas.
- **Contorno:** `next_pass` `StandardMaterial3D` unshaded, `cull_front`,
  `grow` 0,011 m, cor quase preta. Cada superfície ganha o contorno; olhos e
  sobrancelhas ficam sem ele para não fechar a expressão.
- **Sombra colorida:** o fill é `shadow_color` (0,78, 0,70, 0,78) × 0,32.
  Um rosa forte (`0,86, 0,42, 0,52`) foi testado e lavava pele/cabelo; o tom
  neutro preserva o matiz e o piso de luz.
- **Rim light:** multiplicado pelo `ALBEDO`; antes somava branco e deixava o
  cabelo ruivo rosa.
- **Cabelo:** calota de 8 segmentos + volume da nuca + 5 prismas de franja e 2
  mechas laterais, presos ao osso `Head`. A sombra projetada do cabelo está
  desligada para não marcar o rosto.
- **Luz de prévia:** `OmniLight3D` temporária (energia 1,0, alcance 6 m, sem
  sombra) só durante a criação; removida ao confirmar.
- **Textura:** a de sobrevivente é pintada (barba/olhos assados). A bíblia pede
  blocos de cor, então a textura final continua pendente.
- Capturas: `C:\Users\User\Desktop\AnimalHerbs\prints\cel_flat_female.png`
  (ruivo), `cel_flat_00_character_creation.png` e `cel_00_character_creation.png`.

## Resultado (ao concluir)

O jogador agora usa cel shading com flat shading, contorno e sombra colorida,
aplicado ao corpo, cabelo e espada. A criação de personagem mostra o resultado
com luz de prévia e mantém gênero/altura/porte/cabelo funcionando. A base está
pronta para estender o estilo a mobs e ao mundo, mas a malha/textura final do
personagem ainda depende do forge2D.
