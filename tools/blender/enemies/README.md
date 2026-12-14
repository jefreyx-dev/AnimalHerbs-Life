# Gerador de inimigos zumbis

Um script gera os quatro GLBs da primeira leva. Ele reconstrói tudo do zero,
salva o `.blend` fonte, exporta o `.glb` e renderiza os previews 3/4 e topo.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" ^
  --background --factory-startup --python "tools\blender\enemies\gerar_inimigos_zumbi.py"
```

Saída:

```
assets/enemies/zombie/hound/zombie_hound.glb
assets/enemies/zombie/moss_wolf/moss_wolf.glb
assets/enemies/zombie/rabbit/zombie_rabbit.glb
assets/enemies/zombie/spider/zombie_spider.glb
```

# Javali Cogumelo (chefe)

`rig_javali.py` importa a malha estática do javali, usa a armadura do Bull como
fonte de rig, cria pesos por distância aos ossos, reduz as texturas 4096 para
1024 e exporta o GLB com os clipes Idle, Walk, Run, Attack, Damage e Death.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" ^
  --background --factory-startup --python "tools\blender\enemies\rig_javali.py"
```

Saída:

```
assets/enemies/boss/javali/models/javali.glb
assets/enemies/boss/javali/animations/javali_animations.glb
assets/enemies/boss/javali/textures/javali_{basecolor,normal,orm}.png
assets/enemies/boss/javali/images/javali_preview_{3q,top}.png
```

