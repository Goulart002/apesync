"""Gera o PDF da proposta de monetização a partir de docs/monetizacao.md.

Uso (precisa do pacote markdown: pip install markdown):
    python tool/gerar_pdf_monetizacao.py

Gera docs/monetizacao/proposta.html (com as capturas de docs/monetizacao/) e
imprime em docs/monetizacao/proposta-monetizacao-apesync.pdf com o Microsoft
Edge ou o Google Chrome sem janela (--headless).
"""

import shutil
import subprocess
import sys
from pathlib import Path

import markdown

RAIZ = Path(__file__).resolve().parent.parent
ORIGEM = RAIZ / "docs" / "monetizacao.md"
PASTA = RAIZ / "docs" / "monetizacao"
HTML = PASTA / "proposta.html"
PDF = PASTA / "proposta-monetizacao-apesync.pdf"

NAVEGADORES = [
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    "msedge",
    "google-chrome",
    "chromium",
]

ESTILO = """
@page { size: A4; margin: 16mm 15mm 18mm; }
* { box-sizing: border-box; }
body { font-family: "Segoe UI", Roboto, Arial, sans-serif; color: #1A1D1F;
       font-size: 10.5pt; line-height: 1.5; margin: 0; }
h1 { color: #0F766E; font-size: 24pt; margin: 0 0 4pt; }
h1 + p { color: #6B7280; margin: 0 0 2pt; }
h1 + p + p { color: #6B7280; margin: 0 0 14pt; }
h2 { color: #0F766E; font-size: 15pt; margin: 20pt 0 6pt; padding-bottom: 3pt;
     border-bottom: 2px solid #B7E4DF; page-break-after: avoid; }
h3 { font-size: 12pt; margin: 14pt 0 4pt; page-break-after: avoid; }
p, li { orphans: 3; widows: 3; }
ul, ol { padding-left: 18pt; margin: 4pt 0 8pt; }
li { margin: 2pt 0; }
table { width: 100%; border-collapse: collapse; margin: 6pt 0 10pt;
        font-size: 9.5pt; }
tr { page-break-inside: avoid; }
thead { display: table-header-group; }
th { background: #E6F4F2; color: #0F766E; text-align: left; }
th, td { border: 1px solid #E5E7EB; padding: 5pt 7pt; vertical-align: top; }
tr:nth-child(even) td { background: #FAFBFA; }
code { font-family: Consolas, monospace; font-size: 9pt; background: #F0F1F3;
       padding: 0 3pt; border-radius: 3pt; }
strong { color: #111827; }
/* Tabelas de capturas de tela */
table.telas { page-break-inside: avoid; }
table.telas th { background: none; color: #1A1D1F; text-align: center;
                 border: none; font-size: 9pt; }
table.telas td { border: none; background: none !important; text-align: center; }
table.telas img { width: 150pt; border: 1px solid #E5E7EB; border-radius: 10pt; }
.capa { background: #0F766E; color: #fff; border-radius: 12pt; padding: 18pt 20pt;
        margin-bottom: 16pt; display: flex; align-items: center; gap: 16pt; }
.capa img { width: 64pt; height: 64pt; border-radius: 16pt; }
.capa h1 { color: #fff; margin: 0; }
.capa p { color: #E6F4F2 !important; margin: 2pt 0 0 !important; }
"""


def navegador() -> str:
    for caminho in NAVEGADORES:
        if Path(caminho).exists() or shutil.which(caminho):
            return caminho
    raise SystemExit("Não achei o Edge nem o Chrome para imprimir o PDF.")


def main() -> None:
    texto = ORIGEM.read_text(encoding="utf-8")
    # As imagens no .md são relativas a docs/; o HTML fica em docs/monetizacao/.
    texto = texto.replace("](monetizacao/", "](")
    linhas = texto.split("\n")
    titulo = linhas[0].lstrip("# ").strip()
    subtitulo, equipe = linhas[2].strip(), linhas[4].strip()
    corpo = "\n".join(linhas[5:])

    html_corpo = markdown.markdown(corpo, extensions=["tables", "sane_lists"])
    # "R$ 19,90" não quebra entre o cifrão e o valor.
    html_corpo = html_corpo.replace("R$ ", "R$&nbsp;").replace("US$ ", "US$&nbsp;")
    # Tabelas que só têm imagens viram a grade de capturas.
    partes = html_corpo.split("<table>")
    for i in range(1, len(partes)):
        fim = partes[i].find("</table>")
        if "<img" in partes[i][:fim]:
            partes[i] = '<table class="telas">' + partes[i]
        else:
            partes[i] = "<table>" + partes[i]
    html_corpo = "".join(partes)

    capa = (
        '<div class="capa"><img src="../loja/icone-512.png" alt="">'
        f"<div><h1>{titulo}</h1><p>{subtitulo}</p><p>{equipe}</p></div></div>"
    )
    HTML.write_text(
        "<!DOCTYPE html><html lang='pt-BR'><head><meta charset='utf-8'>"
        f"<title>{titulo}</title><style>{ESTILO}</style></head>"
        f"<body>{capa}{html_corpo}</body></html>",
        encoding="utf-8",
    )

    subprocess.run(
        [
            navegador(),
            "--headless",
            "--disable-gpu",
            "--no-pdf-header-footer",
            f"--print-to-pdf={PDF}",
            HTML.as_uri(),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        timeout=120,
    )
    if not PDF.exists():
        raise SystemExit("O navegador não gerou o PDF.")
    print(PDF.relative_to(RAIZ), PDF.stat().st_size // 1024, "KB")


if __name__ == "__main__":
    sys.exit(main())
