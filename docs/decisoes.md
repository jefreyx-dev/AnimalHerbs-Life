# Decisões

Registro curto de decisões que afetam sessões futuras. Uma entrada por decisão, **mais recente no topo**, e não se apaga: decisão revertida muda o `Status`, não desaparece.

Formato:

```md
## D000 — Título curto
- **Data:** AAAA-MM-DD
- **Status:** proposta | aceita | substituída por D000
- **Contexto:** o problema
- **Decisão:** o que foi escolhido
- **Consequências:** o que isso obriga daqui pra frente
```

---

## D017 — Rig Blender reaproveitado e balanço procedural de rabo/trança
- **Data:** 2026-12-14
- **Status:** aceita
- **Contexto:** os corpos das personagens 2 e 3 chegaram como GLB estáticos (sem esqueleto, sem clipes, sem cabeça no caso da 2). O arqueiro já tinha um pipeline Blender (proxy voxel + transferência de pesos + esqueleto Mixamo) que resolvia isso. O rabo do esquilo e a trança da guerreira são massas que precisam de movimento, mas nenhum clipe da biblioteca tem trilha para eles.
- **Decisão:** `tools/blender/build_character.py` generaliza o rig do arqueiro com `--model`, `--name`, `--arm-angle`, `--tail` e `--fbx`; o esquilo ganha os ossos `mixamorig:Tail`/`Tail2` (9.305 verts) e `bake_animations.py` recebe `--out-name`, `--anim-dir` e `--fbx-dir` para assar qualquer corpo. O balanço é **procedural no Godot**: `scripts/WindSwayModifier.gd` soma um giro de vento em `Tail`/`Tail2` depois do `AnimationPlayer` (os clipes não têm trilha) e a trança é uma corrente de 12 gomos 3D presa ao osso `Head`, com vento e inércia de velocidade (`PlayerVisual._update_braid`).
- **Consequências:** rigar outro modelo estático é um comando, sem retrabalho manual no Blender. O rabo e a trança não têm colisão e não seguem clipes de dano/morte (o modificador roda sempre); a trança não é a mesma malha do atlas 2D, então trocar o penteado no desenho exige trocar o atlas, não a trança.

## D016 — Elenco de três heróis e combo de três golpes
- **Data:** 2026-12-14
- **Status:** aceita
- **Contexto:** o jogo tinha um herói só (arqueira). O humano pediu dois selecionáveis com identidade própria: a guerreira do machado dourado (combo de três golpes e trança) e o esquilo tekko (garra de antebraço, golpes rápidos). Cada um tem arma, altura, cabeça (2D ou 3D) e clipes de ataque diferentes.
- **Decisão:** `scripts/CharacterCatalog.gd` passa a ser a fonte única (id, nome, retrato, modelo, atlas de cabeça, arma, clipes do combo, dano/stamina/velocidade/alcance por passo, altura-alvo, trança/rabo). `GameState.appearance_character` guarda a escolha e a criação de personagem ganhou a linha **PERSONAGEM** com retratos. `PlayerVisual.setup(..., character)` monta modelo, cabeça, arma e acessórios do herói; o Player lê o perfil de ataque do catálogo e encadeia até três golpes com janela de 0,55 s e fila de input. A mira continua exclusiva de quem tem arco (`has_bow()`).
- **Consequências:** herói novo = entrada no catálogo + GLB assado + retrato; não há `if` espalhado por personagem. O combo não usa ação de input nova. O `Player.gd`/`MainWorld.gd` commitaram **só os hunks do personagem** — lock-on, câmera, HUD e masmorra seguem como trabalho concorrente.

## D015 — Mira procedural, trava de alvo e flecha real
- **Data:** 2026-12-14
- **Status:** aceita
- **Contexto:** o arco era só visual: o clique atacava corpo a corpo com o arco e não havia como mirar nem atirar. Além disso, os braços caíam para dentro do peito em todos os clipes: o retarget por *swing* (só direção do osso) descartava o roll, então as ombreiras giravam para o esterno.
- **Decisão:** segurar o **botão direito** entra em mira, sem ação nova no `project.godot` (o input concorrente não é tocado). A pose de puxar a corda é procedural (`scripts/AimPoseModifier.gd`, um `SkeletonModifier3D` que roda depois do `AnimationPlayer`) e mistura por `influence` com Idle/Walk. Mirando, o arco é reorientado em **mundo** (limbos verticais, flecha para a frente) em vez de seguir o roll da mão, e a posição vem da mão já posada pelo modificador (no `_process` o esqueleto ainda está na pose do `AnimationPlayer`). O alvo vem do `locked_target` manual quando existe; senão a mira trava no inimigo mais centralizado dentro de 12° e 28 m. O clique esquerdo dispara `scripts/Arrow.gd` (raycast por quadro, 44 m/s, dano 26, 8 de stamina, 0,6 s de recarga) e chama `take_hit`. O retículo é desenhado em código (`scripts/AimReticle.gd`) num `CanvasLayer` do `ArcheryController`, sem tocar no `HUD.gd` concorrente. O roll dos braços é corrigido pós-multiplicando cada key por `Quaternion(UP, ±24°)` no braço e pelo giro inverso no antebraço (`PlayerVisual._apply_arm_twist()`), para a ombreira abrir sem puxar a mão para dentro. O ângulo caiu de 42° para 24°: 42° levantava a aba da ombreira e abria uma fresta na frente do ombro, onde a parte anterior do braço parecia faltar. Cada `setup` duplica a biblioteca de animações antes de editar: o `PackedScene` é cacheado e o `AnimationPlayer` compartilha os recursos, então sem a cópia o twist se acumulava entre a prévia da criação e o `apply_appearance` (84° em jogo). Um segundo `SkeletonModifier3D` (`scripts/ArmPoseModifier.gd`) inclina os braços ~3° para frente e 4° para fora, para a capa não cobrir o braço direito/o arco, e zera o peso na mira; a inclinação frontal é pequena de propósito, porque 9° também descolava a aba da ombreira.
- **Consequências:** mirar bloqueia o golpe corpo a corpo e reduz a velocidade; atirar exige mira. Sem clipe de arco na biblioteca, a pose é procedural e some quando houver clipe próprio. O retículo não usa a fonte do HUD. O lock-on/câmera manuais continuam trabalho concorrente: o arqueiro funciona sem eles (auto-lock), e usa `locked_target` quando o campo existir. Editar clipes em runtime exige duplicar a biblioteca por instância; sem isso qualquer mudança de pose acumula entre setups.

## D014 — Arco procedural, expressões por evento e herói em escala de mundo

- **Data:** 2026-12-14
- **Status:** aceita
- **Contexto:** o arqueiro ainda empunhava a espada provisória, tinha uma única expressão neutra na cabeça 2D e media 1,37 m — bem menor que o antigo Quaternius (1,8 m) e que o cenário. Interact e Death01 existiam no GLB mas não estavam ligados.
- **Decisão:** a espada sai; entra um **arco recurvo procedural** (`scripts/WeaponBuilder.gd`) preso ao `mixamorig_RightHand`, com aljava e flechas nas costas. O ataque atual (Sword_Attack) vira uma bordoada com o arco até existir combate a distância. A cabeça 2D passa a ter **5 expressões** (neutra, ataque, corrida, dano, morte) escolhidas pelo estado do Player, com o penteado preservado por composição das folhas. A altura do corpo é normalizada para **1,78 m** no `setup` e a cápsula de 1,45 m continua. Interact toca `Interact` por 0,6 s; HP zero toca `Death01` e renasce após o clipe. Os hitboxes de depuração passam a começar desligados.
- **Consequências:** arma e aljava são código, não asset — mudar forma/cor é no `WeaponBuilder`/`PlayerVisual`. Clipe de expressão novo exige reconstruir o atlas (`tools/build_head_atlas.py`). O atlas agora tem 4 vistas x 5 linhas; `hframes=4`, `vframes=5`. A morte bloqueia input pelo `death_timer`; o respawn fica em (0, 0.5, 4) até existir ponto de renascimento. Combate a distância ainda não existe: o arco é visual.

## D013 — Corpo do arqueiro (rig Mixamo) + cabeça 2D em billboard

- **Data:** 2026-12-14
- **Status:** aceita
- **Contexto:** o pacote `personagens/1` trouxe um corpo de arqueiro **sem cabeça** (as referências são intencionalmente decapitadas) e folhas 2D de rostos e penteados. O corpo usa um rig **Mixamo de 65 ossos** (`mixamorig:*`), diferente da UAL/Quaternius, que exigia retarget. O humano escolheu montar a cabeça em camadas 2D.
- **Decisão:** o corpo do arqueiro substitui o Quaternius. O rig é o Mixamo (`mixamorig_*` no Godot); a UAL, os 3 clipes espanhóis e os 2 FBX Mixamo são retargetados por delta e assados **dentro de `archer.glb`** (48 clipes, só rotação). A cabeça é um atlas 2D de 4 vistas (frente, 3/4, perfil, costas) preso ao osso `mixamorig_Head`, com o cabelo tingido por máscara e a vista escolhida pelo ângulo câmera/personagem. Um herói só: altura, porte e cor de cabelo são escolhíveis; não há raça nem gênero.
- **Consequências:** o `PlayerVisual` não usa mais a UAL em runtime nem a textura de sobrevivente; o GLB é a fonte única do corpo e dos clipes. Clipe novo precisa ser assado no rig Mixamo (`tools/blender/bake_animations.py`). O billboard é feito girando o `Sprite3D` no eixo Y em código, porque o material próprio não recebe o billboard nativo. A tela de criação perdeu o seletor de gênero. D007 fica substituída.

## D012 — Cel shading no personagem (flat + contorno)

- **Data:** 2026-12-09
- **Status:** aceita
- **Contexto:** o humano pediu um visual mais anime/cel shading, alinhado à Bíblia de Arte (D011). O jogador ainda usava `StandardMaterial3D` realista e o mundo seguia a direção anterior.
- **Decisão:** `assets/shaders/player_toon.gdshader` com bandas duras, flat shading por derivadas, sombra colorida, rim/fill e contorno inverted hull (`next_pass`). O `PlayerVisual` aplica no corpo, olhos/sobrancelhas, cabelo e espada; a criação de personagem ganhou uma luz de prévia. Mundo, mobs e itens continuam nos materiais atuais por enquanto.
- **Consequências:** novos personagens/mobs devem reutilizar o shader para manter a linguagem. A textura pintada e o cabelo placeholder são provisórios: a bíblia pede blocos de cor e malha facetada. Revalidar 1600×900 e 1280×720 ao mexer no shader; o rim precisa continuar multiplicado pelo `ALBEDO` para não lavar o cabelo.

## D012 — Taxonomia das criaturas: Verdalis, Putris, HerbBeast, Murcho

- **Data:** 2026-12-11
- **Status:** aceita
- **Contexto:** o protótipo chamava de "HerbBeast" qualquer criatura cultivada. A v1 separa a planta do animal zumbi e reserva "HerbBeast" para a forma evoluída.
- **Decisão:** **Verdalis** = planta carnívora (broto/muda/adulta) que nasce de semente; **Putris** = animal zumbi que dropa partes do corpo e da cadeia alimentar; **HerbBeast** = Verdalis adulto evoluído com partes de Putris (evo 1–3); **Murcho** = pet montável, espécie já evoluída e capturável. Nome é contrato: o modelo de dados separa `kind`.
- **Consequências:** o código atual (`create_herbbeast`, fusão de DNA, `mutant_bonus`) representa a v0 e deve ser substituído, não estendido. Design em `docs/desenvolvimento/design/herbbeasts.md`.

## D011 — Bíblia de Arte é a referência visual master da fase 1

- **Data:** 2026-12-09
- **Status:** aceita
- **Contexto:** o humano entregou a Bíblia de Arte (13 referências, 4 categorias) como o visual desejado do jogo. Ela define uma linguagem diferente da registrada em D006: low-poly facetado, flat shading, cel-shading com sombra colorida, ambiência de ruína retomada pela natureza, iconografia pintada e UI diegética.
- **Decisão:** a bíblia vira referência **master** para 3D, cenário, paleta e iconografia. O HTML fica em `docs/desenvolvimento/arte/referencias/` (29 MB, imagens embutidas) com resumo operacional em `biblia-de-arte-resumo.md`. Todo asset novo é conferido contra o checklist dela.
- **Consequências:** shader cel com `shadow_color` por material e flat shading passam a ser requisito técnico. Abre divergência direta com D006 (pixel art/sem dithering/nearest) e D009 (tipografia pixel), além do kit de UI já entregue. Nenhum asset novo de personagem/UI deve ser produzido antes de o humano escolher o lado — a decisão antiga fica **em revisão**, não apagada.

## D010 — Criação de personagem com presets e prévia no pawn

- **Data:** 2026-12-09
- **Status:** aceita
- **Contexto:** o plano do personagem deixou `Player.apply_appearance` pronto, mas a primeira partida não tinha tela de criação. O modelo Quaternius FullBody é careca e o material de cabelo só cobre as sobrancelhas.
- **Decisão:** overlay na primeira partida (`MainWorld`), com prévia do próprio pawn e uma `Camera3D` temporária. Opções: gênero (M/F), altura **0.95 / 1.00 / 1.05**, porte **0.95 / 1.00 / 1.05** e seis cores de cabelo. A escolha fica em `GameState` (`character_created` + `appearance_*`). O cabelo provisório é uma calota + volume na nuca presos ao osso `Head`; a malha final do forge2D substitui.
- **Consequências:** a tela reaparece a cada novo processo até existir save. As faixas são provisórias; se a cápsula/rig mudar, revisar. A tela usa o tema/kit e não pode introduzir `StyleBoxFlat`/`ColorRect`. O `autoshot` agora captura `00_character_creation.png` e confirma antes das outras capturas.

## D009 — Tipografia pixel via fontes OFL versionadas

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** a UI já era 100% asset-driven, mas ainda usava a fonte padrão do Godot. O plano `2026-12-06-ui-forge2d.md` pedia uma fonte pixel com acentos pt-BR para fechar o visual.
- **Decisão:** usar **Silkscreen** (títulos/status) e **Pixelify Sans** (corpo/botões/números), ambas do Google Fonts sob **SIL Open Font License 1.1**. Os `.ttf`, as licenças e um README ficam em `assets/ui/fonts/`; o tema aponta as variações para cada fonte. Import sem antialiasing, hinting, subpixel ou mipmaps.
- **Consequências:** a tipografia é a única peça visual fora do forge2D; é asset versionado, não UI procedural. Se o projeto exigir autoria 100% própria, gerar uma bitmap font no forge2D e trocar só as referências do tema. O gerador do kit continua fora do repo.

## D008 — UI em resolução nativa (sem stretch fracionário)

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** com `stretch/mode="canvas_items"` e viewport 1600×900, a janela de 1280×720 aplicava escala 0.8 e quebrava os traços finos das fontes pixel (12,8 px). A spec da UI proíbe escala fracionária.
- **Decisão:** `display/window/stretch/mode="disabled"`. A UI é ancorada e renderizada na resolução nativa da janela; 1600×900 é a referência de layout e 1280×720 o mínimo validado. O mundo 3D também passa a renderizar na resolução da janela.
- **Consequências:** não há downscale de UI nem de fonte entre 1600×900 e 1280×720. Todo layout novo precisa caber em 1280×720 e usar âncoras, não posições absolutas. Em telas muito grandes/high-DPI, avaliar um fator de escala de UI próprio no futuro.

## D007 — Personagem único com base Quaternius de 65 ossos (Plano B)

- **Data:** 2026-12-06
- **Status:** substituída por D013
- **Contexto:** o pacote `human_apose` do forge2D não chegou (pasta vazia) e o projeto precisava do personagem jogável. O GDD externo previa 9 raças, mas este projeto terá **um único personagem principal**, com características físicas escolhidas pelo jogador.
- **Decisão:** adotar o **Plano B**: usar o corpo Superhero do Universal Base Characters (Quaternius) como placeholder e base de rig, em **3D texturizado**, com o **esqueleto de 65 ossos** da Universal Animation Library. A UAL toca direto, sem retarget nem `SkeletonProfileHumanoid`/`BoneMap`. O visual é montado por `scripts/PlayerVisual.gd`; a customização expõe `setup(gender, height, build, hair_color)` e `Player.apply_appearance(...)`.
- **Consequências:** não haverá troca de raça no jogo. Quando o pacote do forge2D chegar, ele substitui a malha mantendo o mesmo esqueleto e a UAL. A textura realista do Quaternius é provisória; a textura pixel art de naufrágio e a tela de criação de personagem ficam para as frentes de arte/UI. O filtro nearest é aplicado em runtime no `PlayerVisual`; o Root Type do glTF continua o padrão (o `Skeleton3D` é localizado por nome, o que é mais robusto para a UAL).

## D006 — Pixel art de alta densidade, sem dithering; UI minimalista

- **Data:** 2026-12-06
- **Status:** em revisão — conflita com D011
- **Contexto:** os assets da fase 1 estão sendo gerados proceduralmente no forge2D e precisavam de uma direção visual única, para não virar mistura de estilos.
- **Decisão:** pixel art com alta densidade de pixels, pouco ruído, **sem dithering**; UI minimalista. Personagem humano com roupa de naufrágio. Filtro nearest em UI e personagem.
- **Consequências:** texturas não podem depender de antialiasing; **MSAA deixa de ter função** e vira custo puro (ver plano de render). Print/screenshot em resolução inteira. Detalhe em `docs/desenvolvimento/arte/direcao-de-arte-fase-1.md`.

## D005 — UI final vem de assets; Godot não desenha interface

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** `HUD.tscn` tem 1 nó e a interface inteira nasce em `HUD.gd` com `StyleBoxFlat`, cores hardcoded e divisores gerados por código. Isso impede arte consistente e amarra o visual ao script.
- **Decisão:** toda arte de UI é produzida no forge2D (`game_icons`) e chega ao Godot como textura/atlas com 9-slice. O Godot só posiciona, anima e reage. `StyleBoxFlat`, `ColorRect` decorativo e cor hardcoded saem do HUD.
- **Consequências:** spec visual e atlas são pré-requisito para reescrever o HUD; assets versionados no repo, fonte no forge2D.

## D004 — Remote no GitHub, push direto em `main`

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** o histórico local já estava estável e a máquina é a única que trabalha no projeto, mas backup e acesso de outros harnesses/dispositivos exigiam um remoto. A D003 previa revisar isso quando houvesse remote.
- **Decisão:** `origin` = `https://github.com/jefreyx-dev/AnimalHerbs-Life.git`. Trabalho continua direto em `main`, sem PR e sem branch de longa duração. Push no fim de cada sessão, sempre depois do handoff.
- **Consequências:** `main` remoto é a fonte de verdade. Nunca `push --force`. Push rejeitado = parar, ler `origin` e resolver com `pull --rebase`, nunca sobrescrever. Repositório é público: nada de credencial, chave ou caminho sensível em arquivo versionado — `.gitignore` cobre `export_presets.cfg`, que pode conter caminhos locais.

## D003 — Repositório git local, sem remote

- **Data:** 2026-12-06
- **Status:** substituída por D004
- **Contexto:** múltiplos harnesses trabalham no mesmo projeto e o histórico precisa ser confiável antes de existir remoto.
- **Decisão:** um único repo git na raiz do projeto, local. Nada de `push`, nada de branch de longa duração por enquanto. Trabalho direto em `main`.
- **Consequências:** serviu para consolidar o histórico inicial. Revisada no mesmo dia ao criar o remoto.

## D002 — Documentação em pt-BR, código em inglês

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** o dono do projeto fala português; o ecossistema Godot e os identificadores ficam melhores em inglês.
- **Decisão:** `docs/`, `agentes/`, planos e mensagens de commit em português. Nomes de arquivos, variáveis, funções, nós e classes em inglês.
- **Consequências:** não traduza identificadores existentes; não escreva doc em inglês "para padronizar".

## D001 — Memória do projeto em arquivos versionados no repo

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** o projeto vai ser tocado por harnesses diferentes (opencode, Claude Code, Codex, Cursor...), cada um com contexto próprio e descartável. Sem memória compartilhada, o contexto se perde a cada troca.
- **Decisão:** toda memória durável vive em `docs/` e `agentes/`, versionada no git, com `AGENTS.md` na raiz como porta de entrada. Nenhum agente depende de histórico de conversa.
- **Consequências:** encerrar sessão sem handoff e commit é considerado trabalho incompleto. Pastas de agente são criadas só para funções de longo prazo.
