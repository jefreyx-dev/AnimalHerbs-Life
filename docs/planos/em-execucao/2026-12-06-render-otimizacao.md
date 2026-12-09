# Render mais leve sem perder o look

- **Status:** em execucao
- **Dono:** `agentes/prototipo`
- **Criado:** 2026-12-06
- **Atualizado:** 2026-12-09
- **Área:** world | ui

## Objetivo

Reduzir o custo de GPU do protótipo com medição antes/depois, sem mudança visual que quebre a direção de arte pixel art.

## Máquina de referência

Definida pelo humano em 09/12/2026: **o próprio PC de desenvolvimento**, que é o piso realista de hardware do projeto.

| Item | Especificação |
|---|---|
| CPU | AMD Ryzen 5 3400G (4C/8T, 3.7 GHz) |
| GPU | AMD Radeon RX Vega 11 — iGPU, VRAM compartilhada |
| RAM | ~5,9 GB utilizáveis (8 GB no total, divididos com a iGPU) |
| Tela | 1920×1080 @ 59 Hz |
| SO | Windows 11 build 22000 |
| Driver AMD | 31.0.21923.11000 |

Consequências para o alvo:

- Orçamento de **16,6 ms por frame** (59 Hz). Meta: 59–60 fps estáveis em 1600×900.
- **VRAM e RAM apertadas**: textura grande, atlas mal empacotado e import pesado custam caro.
- iGPU não perdoa SSAO, glow, 4 shadow splits e MSAA ao mesmo tempo.
- 1600×900 a 60 fps é meta **otimista** nesta GPU; se não fechar, testar resolução interna menor antes de cortar mais qualidade.

## Config inicial (06/12, antes do `722d6b2`)

| Item | Era |
|---|---|
| Renderer | Forward+ |
| Driver | D3D12 |
| MSAA 3D | 4× (`anti_aliasing/quality/msaa_3d=2`) |
| Sombra direcional | 4 splits (`SHADOW_PARALLEL_4_SPLITS`) + soft shadow quality 3 (máximo) |
| Sombra posicional | soft shadow quality 3 (máximo) |
| SSAO | ligado (radius 1.8, intensity 1.6) |
| Glow | ligado (0.55, bloom 0.18) |
| Fog | ligado (densidade 0.0015) |
| Tonemap | ACES |

**Já aplicado:** MSAA off, sombra Soft Very Low, 2 splits, SSAO off, SDFGI/SSIL off, materiais do blockout compartilhados por albedo/roughness (`722d6b2`, `f4c1ee1`). Tudo em bloco, **sem medição**.

## Hipóteses (confirmar com medição, não assumir)

1. **MSAA 4× era o maior custo e não serve para pixel art** — já desligado; confirmar o ganho.
2. Soft shadow no máximo + 4 splits é caro numa câmera top-down que vê pouca área.
3. SSAO + glow + fog somam custo fixo de tela cheia — caro em iGPU.
4. Blockout cria um `StandardMaterial3D` novo por caixa — material único por mesh impede batching (endereçado no `722d6b2`).
5. **D3D12 no Vega 11 pode perder para Vulkan.** Testar backend antes de cortar mais qualidade visual.
6. `MainWorld._process` roda sempre (câmera); `HUD._process` faz polling de input e `_refresh_side_panel()` recria nós ao abrir o inventário.
7. `TurnBattle.gd` constrói a cena 3D inteira em código a cada batalha — possível pico ao entrar/sair.

## Passos

- [ ] 1. Baseline: medir FPS e frame time em 3 pontos fixos (caverna, floresta, ruínas), com Monitors/Profiler, anotando CPU e GPU. _(adiado: humano pediu para simplificar sem medir agora)_
- [x] 2. Aplicar mudanças de knob: MSAA 4×→off; soft shadow 3→1; splits 4→2; SSAO off. _(aplicado em bloco, sem medição; ver commit 722d6b2)_
- [x] 3. Compartilhar materiais e malhas no blockout (um material por tipo, não por mesh). _(cache por albedo/roughness em `MainWorld.gd`)_
- [ ] 4. Medir pico de frame ao entrar/sair da batalha e ao abrir/fechar o inventário. _(adiado junto com o baseline)_
- [ ] 5. Documentar a config final em `docs/contexto.md` (e em `decisoes.md` se for estrutural).
- [x] 6. Commit `perf(render): ...` por grupo de mudança, com número antes/depois no corpo. _(722d6b2; sem números porque não houve medição)_
- [ ] 7. **Backend:** rodar a mesma cena em D3D12 e Vulkan e comparar frame time; ficar com o melhor.
- [ ] 8. Medir o look atual (sem SDFGI/SSIL/MSAA) — o humano relatou "um pouco duro". Se for serrilhado, testar FXAA (`screen_space_aa`) antes de cogitar voltar MSAA.

## Critério de aceite

- [ ] **59–60 fps** (display de 59 Hz) em 1600×900 na máquina de referência, nos 3 pontos.
- [ ] **Frame time ≤ 16,6 ms**, sem pico ao entrar/sair da batalha.
- [ ] Sem regressão visual perceptível (prints antes/depois).
- [ ] Config final documentada para não regredir.

## Notas durante a execução

- 06/12: `sdfgi_enabled`/`ssil_enabled` desligados em `f4c1ee1` para o humano comparar look e custo.
- 06/12: o plano foi executado sem baseline por pedido do humano ("projeto novo, não precisa medir tudo"). Revisitar medição quando o protótipo estabilizar.
- 06/12: máquina de referência confirmada — AMD Ryzen 5 3400G (Vega iGPU), 8 GB (5,92 GB usáveis). 1600×900 a 60 fps é meta otimista para essa GPU; validar e, se preciso, testar resolução interna menor.
- 06/12: feedback visual após desligar MSAA: "ficou um pouco duro". Se for serrilhado, testar FXAA (`screen_space_aa`) antes de voltar o MSAA.
- 09/12: FXAA ligado em `MainWorld._ready` (`d0fb413`). Se borrar, remover a linha; se ainda estiver duro, o problema é contraste/luz, não serrilhado.
- 09/12: orçamento fechado em 16,6 ms/frame (tela 59 Hz). Baseline e comparação D3D12 vs Vulkan são os próximos números a produzir.
- 09/12: se o baseline ficar abaixo de 30 fps, o problema não é knob de qualidade: investigar draw calls e cena antes de continuar.

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
