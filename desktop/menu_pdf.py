"""
Prende dal menu cartaceo originale (desktop/menu-cartaceo.pdf, fatto con Canva) le parti fisse
su cui l'app disegna il menu modificabile (desktop/assets/menu-carta/):
- copertina.jpg e chiusura.jpg: la prima e l'ultima pagina, così come sono;
- sfondo.jpg: una pagina interna senza testi e senza linee (foto, riquadro bianco, logo);
- foto-cocktail.jpg e foto-panino.jpg: le foto in fondo alle pagine 11 e 13.

I testi del menu NON vengono da qui: sono in desktop/assets/menu-carta.json e si cambiano dall'app.
Da rilanciare solo se cambia la grafica di base:   python desktop\\menu_pdf.py
Serve PyMuPDF:   pip install pymupdf
"""
from pathlib import Path

import pymupdf

DESKTOP = Path(__file__).resolve().parent
PDF = DESKTOP / "menu-cartaceo.pdf"
CARTELLA = DESKTOP / "assets" / "menu-carta"
ZOOM = 2.5  # 595 pt → circa 1490 pixel di larghezza: nitido anche stampato

# le foto in fondo ad alcune pagine: (pagina, nome, riquadro in punti)
FOTO = [(11, "foto-cocktail", (45, 421, 553, 804)), (13, "foto-panino", (45, 573, 553, 804))]


def senza_testi(doc, numero: int) -> pymupdf.Page:
    """La pagina senza testi e senza le linee divisorie (il resto della grafica resta)."""
    pagina = doc[numero - 1]
    for blocco in pagina.get_text("dict")["blocks"]:
        for riga in blocco.get("lines", []):
            for pezzo in riga["spans"]:
                pagina.add_redact_annot(pymupdf.Rect(pezzo["bbox"]), fill=False)
    for disegno in pagina.get_drawings():
        r = disegno["rect"]
        if r.width < 12 and r.height > 30:  # linea verticale tra le colonne
            pagina.add_redact_annot(r + (-1, -1, 1, 1), fill=False)
    pagina.apply_redactions(images=pymupdf.PDF_REDACT_IMAGE_NONE,
                            graphics=pymupdf.PDF_REDACT_LINE_ART_REMOVE_IF_COVERED,
                            text=pymupdf.PDF_REDACT_TEXT_REMOVE)
    return pagina


def salva(pagina: pymupdf.Page, nome: str, riquadro=None) -> None:
    pix = pagina.get_pixmap(matrix=pymupdf.Matrix(ZOOM, ZOOM), clip=pymupdf.Rect(riquadro) if riquadro else None)
    pix.save(CARTELLA / f"{nome}.jpg", jpg_quality=85)


def main() -> None:
    CARTELLA.mkdir(parents=True, exist_ok=True)
    doc = pymupdf.open(PDF)
    salva(doc[0], "copertina")
    salva(doc[doc.page_count - 1], "chiusura")
    salva(senza_testi(doc, 2), "sfondo")
    for numero, nome, riquadro in FOTO:
        salva(senza_testi(doc, numero), nome, riquadro)
    print(f"Basi del menu in {CARTELLA}")


if __name__ == "__main__":
    main()
