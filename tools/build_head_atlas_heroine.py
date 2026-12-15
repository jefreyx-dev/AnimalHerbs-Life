"""Monta o atlas 2D da heroína do machado (4 vistas x 5 expressões).

A guerreira do machado é um corpo sem cabeça no GLB, como o arqueiro, e recebe
uma camada 2D. As fontes são só as artes dela:

- o corpo inteiro em frente (`Gemini_...4u8vun...png`), de onde sai a cabeça
  com o penteado e a trança;
- o corpo de costas (`...4u8vun... (1).png`), para a vista de costas;
- a prancha de expressões dela (`...z8pmb...png`) com o rosto careca em 5
  expressões e as linhas de golpe/nocaute.

O rosto de cada expressão é registrado sobre a cabeça da arte pela silhueta de
pele (mesma técnica do arqueiro), e o cabelo escuro volta por cima. As vistas
3/4 e perfil usam a mesma cabeça de frente: o sprite gira para encarar a câmera,
então o rosto continua legível em vez de virar um perfil desenhado à mão que não
temos. A trança comprida é 3D no jogo e balança com o vento.

Uso:
    python tools/build_head_atlas_heroine.py <pasta personagens> [saída]
"""

import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_head_atlas import (  # noqa: E402
    FRAME_H,
    FRAME_W,
    compose,
    fit_frame,
    hair_mask,
    key_background,
)

FRONT_BODY = "2/Gemini_Generated_Image_4u8vun4u8vun4u8v.png"
BACK_BODY = "2/Gemini_Generated_Image_4u8vun4u8vun4u8v (1).png"
EXPR_SHEET = "2/Gemini_Generated_Image_z8pmb9z8pmb9z8pm.png"

# Células da prancha de expressões (x0, y0, x1, y1).
EXPR_ROWS = [(55, 208), (222, 393), (405, 548)]
EXPR_COLS = [(125, 247), (279, 401), (431, 553), (585, 707), (739, 861)]
HURT_CELLS = [(128, 757, 252, 890), (287, 757, 411, 890), (423, 757, 547, 890)]
DEAD_CELLS = [(128, 946, 252, 1088), (288, 946, 412, 1088), (422, 946, 546, 1088)]

# (nome, (coluna, linha) da expressão na vista de frente)
EXPRESSIONS = [
    ("neutral", (0, 0)),
    ("attack", (4, 0)),
    ("run", (1, 0)),
    ("hurt", None),
    ("dead", None),
]

# Recorte da cabeça nos desenhos de corpo inteiro: proporção da bbox do corpo.
HEAD_FRONT = (0.295, 0.000, 0.185)  # margem lateral, topo, altura
HEAD_BACK = (0.315, 0.000, 0.170)


def crop_cell(sheet: Image.Image, box) -> Image.Image:
    x0, y0, x1, y1 = box
    cell = sheet.crop((x0 + 5, y0 + 5, x1 - 5, y1 - 5))
    cell = key_background(cell)
    bbox = cell.getchannel("A").point(lambda v: 255 if v > 18 else 0).getbbox()
    if bbox is None:
        raise SystemExit("célula vazia: %s" % (box,))
    return cell.crop(bbox)


def head_from_body(path: str, spec) -> Image.Image:
    im = key_background(Image.open(path))
    bbox = im.getchannel("A").point(lambda v: 255 if v > 18 else 0).getbbox()
    x0, y0, x1, y1 = bbox
    w = x1 - x0
    h = y1 - y0
    margin, top, height = spec
    return im.crop((x0 + int(w * margin), y0 + int(h * top),
                    x1 - int(w * margin), y0 + int(h * (top + height))))


def fit_scale(img: Image.Image, target_height: int = 318) -> Image.Image:
    scale = min(target_height / img.height, (FRAME_W - 18) / img.width)
    return img.resize((max(1, int(round(img.width * scale))),
                       max(1, int(round(img.height * scale)))),
                      Image.Resampling.LANCZOS)


def main() -> None:
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    out_dir = sys.argv[2] if len(sys.argv) > 2 else os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "..", "assets",
        "characters", "axe", "head")
    os.makedirs(out_dir, exist_ok=True)

    front = head_from_body(os.path.join(root, FRONT_BODY), HEAD_FRONT)
    back = head_from_body(os.path.join(root, BACK_BODY), HEAD_BACK)
    sheet = key_background(Image.open(os.path.join(root, EXPR_SHEET)))
    print("cabeça frente", front.size, "costas", back.size)

    atlas = Image.new("RGBA", (FRAME_W * 4, FRAME_H * len(EXPRESSIONS)))
    mask_atlas = Image.new("L", atlas.size, 0)

    for line, (name, cell) in enumerate(EXPRESSIONS):
        for view in range(4):
            if view == 3:
                frame = fit_frame(fit_scale(back), 0, 0)
            else:
                if name == "hurt":
                    box = HURT_CELLS[view]
                elif name == "dead":
                    box = DEAD_CELLS[view]
                else:
                    col, line_index = cell
                    box = (EXPR_COLS[col][0], EXPR_ROWS[line_index][0],
                           EXPR_COLS[col][1], EXPR_ROWS[line_index][1])
                face = crop_cell(sheet, box)
                frame = fit_frame(fit_scale(compose(front, face)), 0, 0)
            atlas.paste(frame, (view * FRAME_W, line * FRAME_H))
            mask_atlas.paste(hair_mask(frame), (view * FRAME_W, line * FRAME_H))
            print("linha %d %-7s vista %d ok" % (line, name, view))

    atlas.save(os.path.join(out_dir, "head_atlas.png"))
    mask_atlas.save(os.path.join(out_dir, "head_hair_mask.png"))
    print("atlas", atlas.size, "mascara", mask_atlas.size)


if __name__ == "__main__":
    main()
