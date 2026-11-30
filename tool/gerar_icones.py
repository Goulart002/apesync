"""Gera as imagens do ícone do ApêSync a partir do logo do app.

O logo é o mesmo do AppLogo (lib/widgets/common.dart): casinha branca
(ícone "cottage" do Material) sobre o verde-água da paleta padrão.

Uso (precisa do Pillow: pip install pillow):
    python tool/gerar_icones.py

Gera:
    assets/icone/icone.png          1024x1024, fundo verde (iPhone, Android antigo)
    assets/icone/icone_frente.png   1024x1024, só a casinha (ícone adaptativo do
                                    Android; o sistema recorta as bordas)
    assets/icone/abertura.png       1024x1024, casinha menor (tela de abertura)
    docs/loja/icone-512.png         ícone da ficha da Google Play
    docs/loja/grafico-destaque.png  1024x500, "gráfico de recursos" da Google Play

Depois rode:
    dart run flutter_launcher_icons
    dart run flutter_native_splash:create
"""

import os
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
VERDE = (0x0F, 0x76, 0x6E)
BRANCO = (255, 255, 255)
CASINHA = chr(0xEF8A)  # Icons.cottage_outlined


def flutter_root() -> Path:
    flutter = shutil.which("flutter")
    if not flutter:
        raise SystemExit("Não achei o flutter no PATH.")
    return Path(flutter).resolve().parent.parent


def fonte(nome: str, tamanho: int) -> ImageFont.FreeTypeFont:
    pasta = flutter_root() / "bin" / "cache" / "artifacts" / "material_fonts"
    return ImageFont.truetype(str(pasta / nome), tamanho)


def casinha(lado: int, proporcao: float) -> Image.Image:
    """Casinha branca centralizada num quadrado transparente."""
    img = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    alvo = int(lado * proporcao)
    f = fonte("materialicons-regular.otf", alvo)
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = d.textbbox((0, 0), CASINHA, font=f)
    d.text(((lado - (x1 - x0)) / 2 - x0, (lado - (y1 - y0)) / 2 - y0),
           CASINHA, font=f, fill=BRANCO)
    return img


def icone_cheio(lado: int) -> Image.Image:
    """Fundo verde inteiro (o sistema arredonda os cantos) + casinha."""
    fundo = Image.new("RGBA", (lado, lado), VERDE + (255,))
    fundo.alpha_composite(casinha(lado, 0.58))
    return fundo.convert("RGB")  # a Apple não aceita transparência


def grafico_destaque() -> Image.Image:
    larg, alt = 1024, 500
    img = Image.new("RGB", (larg, alt), VERDE)
    d = ImageDraw.Draw(img)

    # Logo: quadrado branco arredondado com a casinha verde.
    lado = 220
    x, y = 110, (alt - lado) // 2
    d.rounded_rectangle((x, y, x + lado, y + lado), radius=int(lado * 0.28),
                        fill=BRANCO)
    logo = casinha(lado, 0.58)
    verde = Image.new("RGBA", logo.size, VERDE + (255,))
    img.paste(verde, (x, y), logo)

    texto_x = x + lado + 60
    d.text((texto_x, 150), "ApêSync", font=fonte("roboto-bold.ttf", 96),
           fill=BRANCO)
    linhas = ["Divida contas e tarefas", "da sua casa sem estresse."]
    sub = fonte("roboto-regular.ttf", 40)
    for i, linha in enumerate(linhas):
        d.text((texto_x, 285 + i * 52), linha, font=sub, fill=(0xE6, 0xF4, 0xF2))
    return img


def main() -> None:
    pasta_icone = RAIZ / "assets" / "icone"
    pasta_loja = RAIZ / "docs" / "loja"
    pasta_icone.mkdir(parents=True, exist_ok=True)
    pasta_loja.mkdir(parents=True, exist_ok=True)

    icone_cheio(1024).save(pasta_icone / "icone.png", optimize=True)
    # Ícone adaptativo: o flutter_launcher_icons já encolhe a imagem 16% de
    # cada lado para caber no recorte do Android.
    casinha(1024, 0.6).save(pasta_icone / "icone_frente.png", optimize=True)
    # Abertura do Android 12+: o sistema mostra só o círculo central (2/3).
    casinha(1024, 0.42).save(pasta_icone / "abertura.png", optimize=True)
    icone_cheio(512).save(pasta_loja / "icone-512.png", optimize=True)
    grafico_destaque().save(pasta_loja / "grafico-destaque.png", optimize=True)

    for p in sorted([*pasta_icone.glob("*.png"), *pasta_loja.glob("*.png")]):
        print(p.relative_to(RAIZ), Image.open(p).size)


if __name__ == "__main__":
    os.chdir(RAIZ)
    main()
