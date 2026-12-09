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
