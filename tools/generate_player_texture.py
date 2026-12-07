"""Gera texturas provisórias de naufrágio para o corpo Quaternius.

A textura base do Superhero é realista (pele + shorts escuros). Este script
separa a região de tecido pelo tom escuro e dessaturado, rebaixa a paleta para
poucas bandas (sem dithering) e aplica a paleta de sobrevivente: pele curtida
pelo sol, tecido marrom esfarrapado e manchas de alga/umidade.

Uso:
    python tools/generate_player_texture.py

Saídas:
    assets/characters/T_Superhero_Male_Survivor.png
    assets/characters/T_Superhero_Female_Survivor.png
    docs/personagens/textura_sobrevivente.png  (comparativo)
"""

from pathlib import Path

from PIL import Image, ImageChops, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parent.parent
CHARACTERS = ROOT / "assets" / "characters"
DOCS = ROOT / "docs" / "personagens"

SOURCES = {
    "male": CHARACTERS / "T_Superhero_Male_Dark.png",
    "female": CHARACTERS / "T_Superhero_Female_Dark_BaseColor.png",
}
OUTPUTS = {
    "male": CHARACTERS / "T_Superhero_Male_Survivor.png",
    "female": CHARACTERS / "T_Superhero_Female_Survivor.png",
}


def cloth_mask(image: Image.Image) -> Image.Image:
    """Máscara do tecido: pixels escuros e dessaturados (os shorts).

    A pele é quente (R bem acima de B) e o tecido é um cinza-azulado quase
    neutro; por isso o critério é luminância baixa + baixa saturação.
    """
    red, green, blue = image.split()
    darkest = ImageChops.darker(ImageChops.darker(red, green), blue)
    brightest = ImageChops.lighter(ImageChops.lighter(red, green), blue)
    neutral = ImageChops.subtract(brightest, darkest).point(lambda v: 255 if v < 24 else 0)
    dark = ImageOps.grayscale(image).point(lambda v: 255 if v < 104 else 0)
    mask = ImageChops.multiply(neutral, dark)
    # Fecha os furos de compressão sem inventar detalhe.
    return mask.filter(ImageFilter.MedianFilter(7))


def low_frequency_noise(size: tuple[int, int], seed: int, cells: int = 12) -> Image.Image:
    """Ruído suave em baixa frequência, para manchas grandes sem dithering."""
    noise = Image.effect_noise((cells, cells), 70).convert("L")
    noise = noise.resize(size, Image.Resampling.BICUBIC)
    # A semente muda a textura por gênero, mas o resultado é determinístico.
    if seed:
        noise = ImageChops.offset(noise, seed, seed * 2)
    return noise


def skin_color(image: Image.Image, mask: Image.Image) -> Image.Image:
    """Pele curtida pelo sol, em bandas. Sem manchas: leitura limpa de longe."""
    luminance = ImageOps.grayscale(image)
    return ImageOps.colorize(
        luminance,
        black=(64, 42, 32),
        mid=(148, 96, 68),
        white=(222, 168, 126),
        midpoint=120,
    )


def belt_mask(mask: Image.Image) -> Image.Image:
    """Faixa de corda no topo de cada ilha de tecido (cintura)."""
    width, height = mask.size
    source = mask.load()
    belt = Image.new("L", mask.size, 0)
    target = belt.load()
    for x in range(width):
        for y in range(height):
            if source[x, y] > 0:
                for dy in range(12):
                    if y + dy < height:
                        target[x, y + dy] = 255
                break
    return belt.filter(ImageFilter.MedianFilter(3))


def cloth_color(image: Image.Image, mask: Image.Image, seed: int) -> Image.Image:
    luminance = ImageOps.grayscale(image)
    tone = ImageOps.colorize(
        luminance,
        black=(22, 16, 12),
        mid=(64, 44, 28),
        white=(120, 88, 56),
        midpoint=96,
    )
    # Poucas manchas grandes de alga/umidade no tecido.
    noise = low_frequency_noise(image.size, seed + 11, cells=7)
    algae = noise.point(lambda v: 255 if v > 184 else 0)
    algae = ImageChops.multiply(algae, mask).filter(ImageFilter.MedianFilter(9))
    tone = Image.composite(Image.new("RGB", image.size, (42, 68, 55)), tone, algae)

    # Corda na cintura: uma faixa clara, chapada.
    tone = Image.composite(Image.new("RGB", image.size, (150, 124, 80)),
                           tone, belt_mask(mask))
    return tone


def generate(key: str) -> Image.Image:
    source = Image.open(SOURCES[key]).convert("RGB")
    source = source.resize((1024, 1024), Image.Resampling.LANCZOS)

    mask = cloth_mask(source)
    seed = 0 if key == "male" else 37

    # Rasgos: alguns buracos no tecido deixam a pele aparecer.
    holes = low_frequency_noise(source.size, seed + 5, cells=6)
    holes = holes.point(lambda v: 255 if v > 208 else 0)
    holes = ImageChops.multiply(holes, mask).filter(ImageFilter.MedianFilter(9))
    mask = ImageChops.subtract(mask, holes)

    skin = ImageOps.invert(mask)

    skin_layer = skin_color(source, skin)
    cloth_layer = cloth_color(source, mask, seed)
    result = Image.composite(cloth_layer, skin_layer, mask)

    # Paleta curta e bandas limpas; quantize sem dithering.
    result = result.quantize(colors=12, method=Image.Quantize.MEDIANCUT,
                             dither=Image.Dither.NONE).convert("RGB")
    result.save(OUTPUTS[key])
    return result


def contact_sheet(male: Image.Image, female: Image.Image) -> None:
    DOCS.mkdir(parents=True, exist_ok=True)
    width, height = 512, 512
    sheet = Image.new("RGB", (width * 2, height), (28, 24, 32))
    sheet.paste(male.resize((width, height), Image.Resampling.LANCZOS), (0, 0))
    sheet.paste(female.resize((width, height), Image.Resampling.LANCZOS), (width, 0))
    sheet.save(DOCS / "textura_sobrevivente.png")


def main() -> None:
    male = generate("male")
    female = generate("female")
    contact_sheet(male, female)
    print("Texturas geradas:")
    for path in OUTPUTS.values():
        print(" -", path.relative_to(ROOT))
    print(" - docs/personagens/textura_sobrevivente.png")


if __name__ == "__main__":
    main()
