"""Extrai a cabeça 2D (4 vistas) e a máscara de cabelo da folha de penteados.

A folha de referência tem fundo branco puro. Primeiro o fundo é removido por
flood fill a partir das bordas; depois as cabeças da primeira fileira são
recortadas por componente conexo (frente, 3/4, perfil e costas). O RGB
transparente é preenchido com a cor opaca mais próxima (color bleed) para não
aparecer halo claro com filtro linear/mipmap.

Uso:
    python tools/build_head_atlas.py <pasta com a folha> <pasta de saída>

Gera `head_atlas.png` (1520x360, 4 vistas) e `head_hair_mask.png`.
"""

import os
import sys
from collections import deque

import numpy as np
from PIL import Image

SHEET_NAME = "Referência de penteados masculinos em anime.png"

# (índice do componente na primeira fileira, dx, dy) em pixels do atlas.
# O deslocamento alinha o centro do crânio das 4 vistas; o perfil é assimétrico
# (nariz à esquerda, cabelo à direita), por isso precisa empurrar.
VIEWS = [
	(0, 0, 0),     # frente
	(1, 7, 10),    # 3/4
	(2, 14, 6),    # perfil
	(4, 0, -6),    # costas
]

FRAME_W = 380
FRAME_H = 360


def key_background(im: Image.Image, tol: int = 26) -> Image.Image:
	"""Torna transparente o fundo claro conectado às bordas."""
	im = im.convert("RGBA")
	w, h = im.size
	px = im.load()
	seen = bytearray(w * h)
	queue = deque()

	def light(x: int, y: int) -> bool:
		r, g, b, a = px[x, y]
		return a > 0 and min(r, g, b) > 255 - tol * 3 \
			and (max(r, g, b) - min(r, g, b)) < 12

	for x in range(w):
		for y in (0, h - 1):
			if not seen[y * w + x] and light(x, y):
				seen[y * w + x] = 1
				queue.append((x, y))
	for y in range(h):
		for x in (0, w - 1):
			if not seen[y * w + x] and light(x, y):
				seen[y * w + x] = 1
				queue.append((x, y))
	while queue:
		x, y = queue.popleft()
		px[x, y] = (px[x, y][0], px[x, y][1], px[x, y][2], 0)
		for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
			nx, ny = x + dx, y + dy
			if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx] \
					and light(nx, ny):
				seen[ny * w + nx] = 1
				queue.append((nx, ny))
	return im


def components(im: Image.Image, min_area: int = 12000) -> list:
	"""Bounding boxes dos componentes conexos do alfa, por linha."""
	w, h = im.size
	alpha = im.getchannel("A")
	px = alpha.load()
	mask = bytearray(w * h)
	for y in range(h):
		for x in range(w):
			if px[x, y] > 40:
				mask[y * w + x] = 1
	seen = bytearray(w * h)
	boxes = []
	for y in range(h):
		for x in range(w):
			i = y * w + x
			if not mask[i] or seen[i]:
				continue
			queue = deque([(x, y)])
			seen[i] = 1
			x0 = x1 = x
			y0 = y1 = y
			n = 0
			while queue:
				cx, cy = queue.popleft()
				n += 1
				x0 = min(x0, cx)
				x1 = max(x1, cx)
				y0 = min(y0, cy)
				y1 = max(y1, cy)
				for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
					nx, ny = cx + dx, cy + dy
					if 0 <= nx < w and 0 <= ny < h:
						j = ny * w + nx
						if mask[j] and not seen[j]:
							seen[j] = 1
							queue.append((nx, ny))
			if n < min_area:
				continue
			boxes.append((x0, y0, x1 + 1, y1 + 1, n))
	boxes.sort(key=lambda b: (b[1] // 120, b[0]))
	return boxes


def bleed(img: Image.Image, passes: int = 26) -> Image.Image:
	"""Preenche o RGB dos pixels transparentes com a cor opaca mais próxima."""
	arr = np.asarray(img.convert("RGBA")).astype(np.float32)
	rgb = arr[:, :, :3].copy()
	alpha = arr[:, :, 3]
	known = alpha > 8
	for _ in range(passes):
		acc = np.zeros_like(rgb)
		count = np.zeros(alpha.shape, dtype=np.float32)
		for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
			shifted = np.zeros_like(rgb)
			shifted_mask = np.zeros(alpha.shape, dtype=bool)
			ys = slice(max(0, dy), rgb.shape[0] + min(0, dy))
			xs = slice(max(0, dx), rgb.shape[1] + min(0, dx))
			ys2 = slice(max(0, -dy), rgb.shape[0] + min(0, -dy))
			xs2 = slice(max(0, -dx), rgb.shape[1] + min(0, -dx))
			shifted[ys, xs] = rgb[ys2, xs2]
			shifted_mask[ys, xs] = known[ys2, xs2]
			acc += shifted * shifted_mask[:, :, None]
			count += shifted_mask
		fill = (~known) & (count > 0)
		rgb[fill] = acc[fill] / count[fill][:, None]
		known = known | fill
	out = np.dstack([rgb, alpha]).astype(np.uint8)
	return Image.fromarray(out, "RGBA")


def hair_mask(img: Image.Image) -> Image.Image:
	arr = np.asarray(img.convert("RGBA")).astype(np.float32) / 255.0
	r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
	mx = arr[:, :, :3].max(axis=2)
	mn = arr[:, :, :3].min(axis=2)
	sat = np.where(mx > 1e-4, (mx - mn) / np.maximum(mx, 1e-4), 0.0)
	warm = (r > g) & (g >= b)
	hair = ((mx < 0.30) | (warm & (sat > 0.26) & (mx < 0.66))).astype(np.uint8) * 255
	hair[arr[:, :, 3] < 0.15] = 0
	return Image.fromarray(hair, "L")


def main() -> None:
	if len(sys.argv) < 3:
		print(__doc__)
		sys.exit(1)
	src_dir, out_dir = sys.argv[1], sys.argv[2]
	os.makedirs(out_dir, exist_ok=True)

	sheet = key_background(Image.open(os.path.join(src_dir, SHEET_NAME)))
	boxes = components(sheet)
	row = [b for b in boxes if b[1] < sheet.size[1] // 3]
	print("componentes na primeira fileira:", len(row))
	if len(row) < 5:
		raise SystemExit("esperava 5 cabeças na primeira fileira")

	atlas = Image.new("RGBA", (FRAME_W * len(VIEWS), FRAME_H), (0, 0, 0, 0))
	mask_atlas = Image.new("L", atlas.size, 0)
	for i, (component, dx, dy) in enumerate(VIEWS):
		x0, y0, x1, y1, _n = row[component]
		img = sheet.crop((x0, y0, x1, y1))
		bbox = img.getchannel("A").point(lambda v: 255 if v > 18 else 0).getbbox()
		img = bleed(img.crop(bbox))
		x = i * FRAME_W + (FRAME_W - img.width) // 2 + dx
		y = (FRAME_H - img.height) // 2 + dy
		atlas.alpha_composite(img, (x, y))
		mask_atlas.paste(hair_mask(img), (x, y))
		print("vista %d: %s px em (%d, %d)" % (i, img.size, x, y))

	atlas.save(os.path.join(out_dir, "head_atlas.png"))
	mask_atlas.save(os.path.join(out_dir, "head_hair_mask.png"))
	print("atlas", atlas.size, "mascara", mask_atlas.size)


if __name__ == "__main__":
	main()
