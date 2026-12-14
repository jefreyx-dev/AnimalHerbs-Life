"""Monta o atlas da cabeça 2D: 4 vistas x 5 expressões.

Fontes:
- `Referência de penteados masculinos em anime.png` (fileira 1): cabeças com
  cabelo em frente, 3/4, perfil e costas — é a base de cada vista.
- `Prancha de Expressões Faciais Anime.png` (grade 5x5): rostos carecas em
  frente, 3/4 e perfil com 5 expressões.

O rosto careca de cada expressão é registrado sobre a base pela silhueta da
pele do queixo para baixo (o cabelo não atrapalha), escalado e colado; por
cima volta a camada de cabelo da base (o componente escuro ligado ao topo da
cabeça). Assim o penteado não some e olhos/sobrancelhas/boca são os da
expressão. As costas repetem a base: não há rosto para trocar.

Uso:
    python tools/build_head_atlas.py <pasta com as folhas> [pasta de saída]

Gera `head_atlas.png` (1520x1800, 4 colunas x 5 linhas) e
`head_hair_mask.png`.
"""

import os
import sys
from collections import deque

import numpy as np
from PIL import Image

HAIR_SHEET = "Referência de penteados masculinos em anime.png"
EXPR_SHEET = "Prancha de Expressões Faciais Anime.png"

# Índices das vistas com cabelo na primeira fileira da folha de penteados:
# frente, 3/4, perfil e costas. dx/dy alinham o crânio das 4 vistas.
VIEWS = [
	(0, 0, 0),
	(1, 7, 10),
	(2, 14, 6),
	(4, 0, -6),
]

# (coluna, linha) na prancha de expressões, por vista (frente, 3/4, perfil).
# A linha 2 coluna 3 é um 3/4 surpreso que serve de "dano" no perfil.
EXPRESSIONS = [
	("neutral", [(0, 0), (0, 1), (0, 2)]),
	("attack", [(4, 0), (4, 1), (4, 2)]),
	("run", [(1, 0), (1, 1), (1, 2)]),
	("hurt", [(3, 0), (3, 1), (3, 2)]),
	("dead", [(2, 0), (2, 1), (2, 2)]),
]

FRAME_W = 380
FRAME_H = 360
NEIGHBORS = ((1, 0), (-1, 0), (0, 1), (0, -1),
			 (1, 1), (1, -1), (-1, 1), (-1, -1))


def key_background(im: Image.Image) -> Image.Image:
	"""Torna transparente o fundo claro/acinzentado conectado às bordas."""
	im = im.convert("RGBA")
	w, h = im.size
	px = im.load()
	seen = bytearray(w * h)
	queue = deque()

	def light(x: int, y: int) -> bool:
		r, g, b, a = px[x, y]
		return a > 0 and min(r, g, b) > 170 \
			and (max(r, g, b) - min(r, g, b)) < 24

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
		for dx, dy in NEIGHBORS:
			nx, ny = x + dx, y + dy
			if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx] \
					and light(nx, ny):
				seen[ny * w + nx] = 1
				queue.append((nx, ny))
	return im


def components(im: Image.Image, min_area: int = 12000) -> list:
	"""Bounding boxes dos componentes conexos do alfa."""
	w, h = im.size
	px = im.getchannel("A").load()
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
			if n >= min_area:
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


def hair_layer(base: Image.Image) -> Image.Image:
	"""Recorta só o cabelo da base: pixels escuros ligados ao topo da cabeça."""
	arr = np.asarray(base.convert("RGBA"))
	h, w = arr.shape[:2]
	lum = arr[:, :, :3].mean(axis=2)
	dark = (arr[:, :, 3] > 60) & (lum < 130)
	seen = np.zeros((h, w), dtype=bool)
	queue = deque()
	top = max(4, int(h * 0.22))
	for y in range(min(top, h)):
		for x in range(w):
			if dark[y, x] and not seen[y, x]:
				seen[y, x] = True
				queue.append((x, y))
	while queue:
		x, y = queue.popleft()
		for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
			nx, ny = x + dx, y + dy
			if 0 <= nx < w and 0 <= ny < h and dark[ny, nx] and not seen[ny, nx]:
				seen[ny, nx] = True
				queue.append((nx, ny))
	out = np.zeros_like(arr)
	out[seen] = arr[seen]
	return Image.fromarray(out, "RGBA")


def skin_mask(im: Image.Image) -> np.ndarray:
	arr = np.asarray(im.convert("RGBA")).astype(np.float32)
	r, g, b, a = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2], arr[:, :, 3]
	return (a > 60) & (r > 140) & (r > g + 6) & (g >= b) & (r - b > 25)


def register_face(base: Image.Image, face: Image.Image) -> tuple:
	"""Acha (s, ox, oy) que encaixa o rosto na base pela pele do queixo/queixo.

	A busca ignora a parte de cima do rosto (onde o cabelo da base cobre a
	testa) e casa só mandíbula, queixo e pescoço, que são iguais nos desenhos.
	"""
	a = skin_mask(base)
	b = skin_mask(face)
	ys, xs = np.nonzero(a)
	ax0, ay0, ax1, ay1 = xs.min(), ys.min(), xs.max(), ys.max()
	a_low = a.copy()
	a_low[: ay0 + int((ay1 - ay0) * 0.45)] = False
	ys, xs = np.nonzero(b)
	bx0, by0, bx1, by1 = xs.min(), ys.min(), xs.max(), ys.max()
	b_low = b.copy()
	b_low[: by0 + int((by1 - by0) * 0.45)] = False

	q = 4
	a_small = Image.fromarray(a_low.astype(np.uint8) * 255).resize(
		(max(1, base.width // q), max(1, base.height // q)),
		Image.Resampling.BILINEAR)
	a_arr = np.asarray(a_small) > 90
	a_area = int(a_arr.sum())
	b_img = Image.fromarray(b_low.astype(np.uint8) * 255)
	best = (0.0, 1.0, 0, 0)
	for scale in np.arange(0.80, 1.40, 0.04):
		small = b_img.resize(
			(max(1, int(face.width * scale / q)), max(1, int(face.height * scale / q))),
			Image.Resampling.BILINEAR)
		b_arr = np.asarray(small) > 90
		b_area = int(b_arr.sum())
		if b_area == 0 or b_arr.shape[0] >= a_arr.shape[0] \
				or b_arr.shape[1] >= a_arr.shape[1]:
			continue
		for oy in range(0, a_arr.shape[0] - b_arr.shape[0] + 1):
			for ox in range(0, a_arr.shape[1] - b_arr.shape[1] + 1):
				sub = a_arr[oy:oy + b_arr.shape[0], ox:ox + b_arr.shape[1]]
				inter = int(np.count_nonzero(sub & b_arr))
				if inter == 0:
					continue
				iou = inter / float(a_area + b_area - inter)
				if iou > best[0]:
					best = (iou, scale, ox * q, oy * q)
	return best


def compose(base: Image.Image, face: Image.Image) -> Image.Image:
	"""Cola o rosto da expressão na base e devolve o cabelo por cima."""
	_iou, scale, ox, oy = register_face(base, face)
	fw = max(1, int(round(face.width * scale)))
	fh = max(1, int(round(face.height * scale)))
	face_scaled = face.resize((fw, fh), Image.Resampling.LANCZOS)
	out = base.copy()
	layer = Image.new("RGBA", out.size, (0, 0, 0, 0))
	layer.alpha_composite(face_scaled, (ox, oy))
	out.alpha_composite(layer)
	out.alpha_composite(hair_layer(base))
	return out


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


def fit_frame(img: Image.Image, dx: int, dy: int) -> Image.Image:
	"""Recorta o alfa, bleeda e centraliza num quadro 380x360."""
	bbox = img.getchannel("A").point(lambda v: 255 if v > 18 else 0).getbbox()
	img = bleed(img.crop(bbox))
	frame = Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))
	x = (FRAME_W - img.width) // 2 + dx
	y = (FRAME_H - img.height) // 2 + dy
	frame.alpha_composite(img, (x, y))
	return frame


def main() -> None:
	src_dir = sys.argv[1] if len(sys.argv) > 1 else "."
	out_dir = sys.argv[2] if len(sys.argv) > 2 else os.path.join(
		os.path.dirname(os.path.abspath(__file__)), "..", "assets",
		"characters", "archer", "head")
	os.makedirs(out_dir, exist_ok=True)

	hair_sheet = key_background(Image.open(os.path.join(src_dir, HAIR_SHEET)))
	expr_sheet = key_background(Image.open(os.path.join(src_dir, EXPR_SHEET)))
	hair_boxes = components(hair_sheet, 12000)
	hair_row = [b for b in hair_boxes if b[1] < hair_sheet.size[1] // 3]
	expr_boxes = components(expr_sheet, 8000)
	if len(hair_row) < 5:
		raise SystemExit("esperava 5 cabeças com cabelo na primeira fileira")
	if len(expr_boxes) < 25:
		raise SystemExit("esperava 25 rostos na prancha de expressões")
	expr_grid = sorted(expr_boxes, key=lambda b: (round((b[1] + b[3]) / 2 / 200.0), b[0]))[:25]

	rows = len(EXPRESSIONS)
	atlas = Image.new("RGBA", (FRAME_W * 4, FRAME_H * rows), (0, 0, 0, 0))
	mask_atlas = Image.new("L", atlas.size, 0)

	bases = []
	for view_index, (component, _dx, _dy) in enumerate(VIEWS):
		x0, y0, x1, y1, _n = hair_row[component]
		base = hair_sheet.crop((x0, y0, x1, y1))
		bbox = base.getchannel("A").point(lambda v: 255 if v > 18 else 0).getbbox()
		bases.append(base.crop(bbox))

	for row, (name, view_cells) in enumerate(EXPRESSIONS):
		for view_index in range(4):
			if view_index == 3:
				frame = fit_frame(bases[view_index].copy(), *VIEWS[view_index][1:])
			else:
				col, expr_row = view_cells[view_index]
				cell_index = expr_row * 5 + col
				ex0, ey0, ex1, ey1, _n = expr_grid[cell_index]
				face = expr_sheet.crop((ex0, ey0, ex1, ey1))
				bbox = face.getchannel("A").point(lambda v: 255 if v > 18 else 0).getbbox()
				face = face.crop(bbox)
				composed = compose(bases[view_index], face)
				frame = fit_frame(composed, *VIEWS[view_index][1:])
			x = view_index * FRAME_W
			y = row * FRAME_H
			atlas.paste(frame, (x, y))
			mask_atlas.paste(hair_mask(frame), (x, y))
			print("linha %d %-7s vista %d ok" % (row, name, view_index))

	atlas.save(os.path.join(out_dir, "head_atlas.png"))
	mask_atlas.save(os.path.join(out_dir, "head_hair_mask.png"))
	print("atlas", atlas.size, "mascara", mask_atlas.size)


if __name__ == "__main__":
	main()
