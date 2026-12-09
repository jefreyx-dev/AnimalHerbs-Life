# Bíblia de Arte — resumo operacional

- **Status:** referência master da fase 1 (D011)
- **Fonte:** `referencias/biblia-de-arte-mmorpg-multi-escala.html` (29 MB, imagens embutidas em base64)
- **Origem externa:** `C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\Bíblia de Arte — MMORPG Multi-Escala (1).html`
- **SHA256:** `BFC98BBD0131DD0C4DEF6C61EE36A8D5E760D5D7B63004F96AE1D4FC8E0E2E45`

> As imagens internas são referências de terceiros: definem linguagem visual, não são assets para copiar.

## A fórmula do estilo

**Low-poly facetado com cel-shading de sombra colorida.** A sombra nunca é preto nem "a mesma cor mais escura" — é **outra cor**.

O mundo é sombrio, desgastado e retomado pela natureza. O personagem é claro e se lê sobre o mapa. A UI é pintada sobre fundo escuro e a cor carrega significado, não decoração.

## Geometria (refs 1, 9, 10)

- **G1 — Blockout cinza primeiro.** Todo personagem/prop nasce como volume cinza facetado. Se a silhueta não funciona em cinza, cor nenhuma salva.
- **G2 — Faceta visível, flat shading.** Planos retos, arestas marcadas, sem suavização. Cabelo, roupa e armadura são blocos, não fios ou dobras.
- **G3 — Exagero que lê de longe.** Mãos, sapatos, cabelo e acessórios maiores que o real. Contorno presente separa o personagem de qualquer fundo.
- Uma cor por bloco, faceta por faceta — **sem textura pintada por cima**.

## Iconografia de UI (refs 4–8)

- **U1 — Fundo escuro, ícone aceso.** Slot escuro, item luminoso no centro. Grade única para todo o inventário.
- **U2 — Cor = significado.** Moldura/brilho na cor do elemento ou da raridade. O jogador aprende uma vez e lê tudo por ela.
- **U3 — Barra é objeto, não retângulo.** HP, mana, XP com forma temática (lâmina, dragão, espinhos). Ornamento nas pontas, meio limpo para ler o valor.
- **UI diegética:** códice, bestiário e diário são **papel envelhecido + desenho técnico + anotação à mão**. HUD é pintado e brilhante; consulta é papel e tinta.
- Ícone legível por **silhueta + cor** antes do detalhe.

## Ambiência (refs 2, 3, 13)

- **A1 — Natureza invade arquitetura.** Hera no telhado, grama na fábrica, árvore dentro da ruína. Nenhuma construção é "nova".
- **A2 — Desgaste é narrativa.** Ferrugem, janela quebrada, grafite, muro caído: cada prop conta o que aconteceu.
- **A3 — Legível de cima.** Estrada, telhados e copas desenham o caminho do mapa na vista top-down; caminho se lê sem minimapa.
- Paleta outonal fechada: marrons, ocres, verdes escuros. **Sem grama verde-viva saturada.**

## Mood e cores (refs 1, 11, 12)

- **C1 — Toda cor é uma trinca.** Base · sombra (outra cor) · luz. Material sem trinca definida não entra.
- **C2 — Luz colore, não só ilumina.** Bioma, hora do dia e magia mudam o matiz de pele/cabelo — não é filtro por cima.
- **C3 — Personagem claro × mundo escuro.** Contraste proposital.

### Trincas de partida

| Material | Base | Sombra (outra cor) | Luz |
|---|---|---|---|
| Pele clara | `#F2A18C` | `#D95F78` (rosa) | `#FFD9C9` |
| Cabelo teal | `#57B6C9` | `#4A4A9E` (roxo) | `#BFE3EA` |
| Tecido amarelo | `#E9A91C` | `#C96A2E` (rosa-laranja) | `#F7CF6A` |
| Folhagem | `#5D7031` | `#31456B` (azul frio) | `#A8C686` |
| Tijolo gasto | `#A34A38` | `#5D2F45` (vinho) | `#F0B4A0` |
| Terra/madeira | `#8A6F4D` | `#4C4438` (cinza quente) | `#D9C9A8` |
| Cristal rosa | `#E2487A` | `#5B2A86` (roxo) | `#FFC4D6` |
| Gelo/mana | `#3F7FBF` | `#2C2C6E` (índigo) | `#CFE8FF` |

A relação entre as três cores é a regra; os hex são ponto de partida.

### Código de cor dos elementos (lei do jogo)

| Elemento | Cor |
|---|---|
| Fogo | vermelho / laranja |
| Gelo / água | azul-claro / ciano |
| Raio | amarelo (detalhe roxo) |
| Natureza | verde |
| Luz / sagrado | dourado |
| Trevas | roxo |
| Vento | ciano / verde-água |

Vale para skill, ícone, efeito de combate, barra e brilho de item.

## Checklist de aprovação

**Tem que ter**

- Silhueta em cinza aprovada antes da cor
- Facetas visíveis, flat shading
- Trinca definida (base · sombra de outra cor · luz)
- Sombra colorida no shader (`shadow_color` por material)
- Ícone legível por silhueta + cor, sobre fundo escuro
- Cor com significado (elemento, raridade ou função)
- Cenário com desgaste e vegetação invadindo
- Mapa legível de cima
- Personagem mais claro e vivo que o cenário

**Não entra**

- Sombra preta ou cinza neutra em personagem
- "Mesma cor, só mais escura" como sombra
- Modelo liso/arredondado "fofo genérico"
- Construção limpa e nova no cenário
- Ícone vetorial chapado ou com cor aleatória
- Barra retangular lisa no HUD
- Tela de consulta com cara de janela de sistema
- Grama verde-viva dominando o mapa

## Consequências técnicas no Godot

- **Cel shader** com `shadow_color` por material; sem esse parâmetro, o material está fora da bíblia.
- **Flat shading**: normais por face, sem smooth. Low-poly de verdade, não malha densa suavizada.
- Cor **por bloco/faceta**, não por textura pintada — avaliar materiais por cor ou vertex color.
- Câmera top-down: todo asset é aprovado olhando de cima.

## Divergências com o estado atual (a decidir)

1. **D006 (pixel art, sem dithering, filtro nearest)** × bíblia (low-poly facetado, cor chapada por faceta, sem textura pintada).
2. **D009 (tipografia pixel Silkscreen/Pixelify)** × UI "pintada à mão" da bíblia — a fonte pode sobreviver, mas os ícones do kit atual são nativos/pixel.
3. **UI já entregue** (kit 1×, grade 4 px, `ui_theme.tres`) × "ícone com volume, brilho e fundo escuro" da bíblia.
4. **Textura realista provisória do Quaternius** × "uma cor por bloco, sem textura".

Resolução registrada em `docs/decisoes.md` (D011). Nenhum asset novo de personagem/UI deve ser produzido antes de o humano escolher o lado dessa divergência.
