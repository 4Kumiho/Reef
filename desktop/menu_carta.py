"""
Menu cartaceo modificabile: disegna le pagine a partire da menu-carta.json.

Lo stesso codice serve per l'anteprima nell'app (immagini), per «Visualizza menu» e per il PDF
(vettoriale: i testi restano testi). Le pagine sono A4 (595,5 × 842,25 punti) e si disegnano
sulle basi prese dal menu originale di Canva (assets/menu-carta/, create da menu_pdf.py),
con i suoi caratteri: Berkshire Swash per i titoli e Glacial Indifference per i testi.

Ogni pagina è un elenco di righe. Una riga può stare su tutta la larghezza («intera») oppure nella
colonna sinistra o destra («sx», «dx»): le righe in colonna una dopo l'altra formano un blocco a due
colonne con la linea nera in mezzo. Tipi di riga:
  titolo · sottotitolo · voce (nome, descrizione, fino a 3 prezzi) · intestazione (sopra i prezzi)
  testo (corsivo rosso o piccolo) · nota (riquadro oro) · foto (in fondo alla pagina) · spazio
Se il contenuto non ci sta, la pagina si rimpicciolisce da sola (fino a MINIMO);
se avanza spazio, si allargano gli spazi tra le righe (fino a ARIA), come nell'originale.
"""
import json
from pathlib import Path

from PySide6.QtCore import QMarginsF, QPointF, QRectF, QSizeF, Qt
from PySide6.QtGui import (QColor, QFont, QFontDatabase, QFontMetricsF, QImage, QPageLayout, QPageSize,
                           QPainter, QPdfWriter, QTextOption)
from PySide6.QtQuick import QQuickImageProvider

L, H = 595.5, 842.25           # pagina A4 in punti
PANNELLO = (45, 553, 804)       # riquadro bianco: sinistra, destra, fondo
ALTO, BASSO = 186, 790          # dove può stare il testo
COLONNE = {"intera": (84, 512), "sx": (84, 274), "dx": (322, 512)}
LINEA_X = 297.5                 # linea nera tra le colonne
CASELLA = 32                    # larghezza di ogni prezzo (40 sulle righe a tutta larghezza)
MINIMO = 0.55                   # rimpicciolimento massimo
ARIA = 1.8                      # se avanza spazio, gli spazi tra le righe crescono fino a tanto
COLORI = {"oro": "#e8c183", "rosso": "#a3494a", "nero": "#000000", "bianco": "#ffffff"}
FOTO = ("foto-cocktail", "foto-panino")
TITOLI, TESTI = "Berkshire Swash", "Glacial Indifference"

_immagini: dict = {}
_metrica_dev = None
_misure: dict = {}  # pagina (in JSON) → (scala, aria): l'anteprima si ridisegna a ogni tasto


def carica_font(assets: Path) -> None:
    for f in sorted((assets / "fonts").glob("*.ttf")):
        QFontDatabase.addApplicationFont(str(f))


def _immagine(assets: Path, nome: str) -> QImage:
    if nome not in _immagini:
        _immagini[nome] = QImage(str(assets / "menu-carta" / f"{nome}.jpg"))
    return _immagini[nome]


def _dev():
    """Dispositivo a 72 dpi per misurare i testi in punti."""
    global _metrica_dev
    if _metrica_dev is None:
        _metrica_dev = QImage(4, 4, QImage.Format.Format_RGB32)
        _metrica_dev.setDotsPerMeterX(2835)
        _metrica_dev.setDotsPerMeterY(2835)
    return _metrica_dev


def _font(famiglia: str, punti: float, grassetto=False) -> QFont:
    f = QFont(famiglia)
    f.setPointSizeF(max(1.0, punti))
    f.setBold(grassetto)
    f.setHintingPreference(QFont.HintingPreference.PreferNoHinting)
    return f


def _righe_testo(testo: str, font: QFont, larghezza: float) -> list:
    """Divide il testo in righe che stanno nella larghezza (a capo tra le parole)."""
    m = QFontMetricsF(font, _dev())
    out = []
    for paragrafo in str(testo).split("\n"):
        riga = ""
        for parola in paragrafo.split(" "):
            prova = (riga + " " + parola) if riga else parola
            if riga and m.horizontalAdvance(prova) > larghezza:
                out.append(riga)
                riga = parola
            else:
                riga = prova
        out.append(riga)
    return out


def _prezzo(p: str) -> str:
    p = str(p or "").strip()
    return "" if not p else p if p == "/" or "€" in p else "€ " + p


class _Impaginatore:
    """Calcola cosa disegnare (testi, riquadri, linee) per una pagina a una certa scala."""

    def __init__(self, k: float, aria: float = 1.0):
        self.k = k
        self.a = aria  # moltiplica solo gli spazi vuoti, non i caratteri
        self.ops = []  # ("testo", rect, font, colore, allineamento, testo) | ("riquadro", rect, colore) | ("linea", rect)

    def testo(self, x, y, w, h, font, colore, testo, allinea=Qt.AlignmentFlag.AlignLeft):
        self.ops.append(("testo", QRectF(x, y, w, h), font, colore, allinea, testo))

    def riga(self, r: dict, x0: float, x1: float, y: float, primo: bool, disegna: bool) -> float:
        """Altezza della riga (e, se disegna, aggiunge cosa disegnare). y = dove comincia."""
        k, a, w = self.k, self.a, x1 - x0
        casella = (40 if w > 300 else CASELLA) * k
        t = r.get("tipo", "voce")
        if t == "spazio":
            return 12 * k * a
        if t in ("titolo", "sottotitolo"):
            titolo = t == "titolo"
            px = (40 if r.get("grande") else 25) if titolo else 15
            f = _font(TITOLI, px * k)
            righe = _righe_testo(r.get("testo", ""), f, w)
            sopra = 0 if primo else (16 if titolo else 6) * k * a
            passo = px * 1.3 * k
            if disegna:
                for i, s in enumerate(righe):
                    self.testo(x0, y + sopra + i * passo, w, passo * 1.2, f, COLORI["oro" if titolo else "rosso"], s, Qt.AlignmentFlag.AlignHCenter)
            dopo = (px * 1.79 if titolo else 31) * k - passo  # come nell'originale: 44,7 pt sotto un titolo da 25
            return sopra + len(righe) * passo + dopo * a
        if t == "intestazione":
            f = _font(TESTI, 7 * k)
            if disegna:
                prezzi = r.get("prezzi") or []
                for i, p in enumerate(prezzi):
                    cx = x1 - (len(prezzi) - i) * casella
                    self.testo(cx, y, casella + 2 * k, 10 * k, f, COLORI["nero"], str(p).upper(), Qt.AlignmentFlag.AlignHCenter)
            return 12 * k * a
        if t == "testo":
            corsivo = r.get("stile", "corsivo") == "corsivo"
            f = _font(TITOLI, 17 * k) if corsivo else _font(TESTI, 7 * k)
            passo = (23.3 if corsivo else 10) * k
            righe = _righe_testo(r.get("testo", ""), f, w)
            colore = COLORI.get(r.get("colore") or ("rosso" if corsivo else "nero"), "#000000")
            if disegna:
                for i, s in enumerate(righe):
                    self.testo(x0, y + i * passo, w, passo * 1.3, f, colore, s, Qt.AlignmentFlag.AlignHCenter)
            return len(righe) * passo + (4 if corsivo else 2) * k * a
        if t == "nota":
            larga = min(w, (200 if w > 250 else 130) * k)
            pad = 9 * k
            rosso = r.get("colore") == "rosso"
            f = _font(TITOLI, 11 * k) if rosso else _font(TESTI, 10 * k, True)
            passo = (15.5 if rosso else 13.5) * k
            righe = _righe_testo(r.get("testo", ""), f, larga - 2 * pad)
            alta = len(righe) * passo + 2 * pad
            sopra = 0 if primo else 10 * k * a
            if disegna:
                bx = x0 + (w - larga) / 2
                self.ops.append(("riquadro", QRectF(bx, y + sopra, larga, alta), COLORI["oro"]))
                for i, s in enumerate(righe):
                    self.testo(bx + pad, y + sopra + pad + i * passo, larga - 2 * pad, passo * 1.3, f,
                               COLORI["rosso" if rosso else "bianco"], s, Qt.AlignmentFlag.AlignHCenter)
            return sopra + alta + 10 * k * a
        # voce: nome (anche su più righe), prezzi a destra, descrizione sotto
        grande = bool(r.get("grande"))
        pn = (13.3 if grande else 10) * k
        prezzi = [_prezzo(p) for p in (r.get("prezzi") or [])][:3]
        while prezzi and not prezzi[-1]:
            prezzi.pop()
        spazio_prezzi = len(prezzi) * casella
        fn = _font(TESTI, pn, True)
        nomi = _righe_testo(r.get("nome", ""), fn, w - spazio_prezzi - 6 * k)
        passo_n = pn * 1.36
        fd = _font(TESTI, (9 if grande else 7) * k)
        passo_d = (12 if grande else 9.4) * k
        descr = _righe_testo(r["descrizione"], fd, w) if r.get("descrizione") else []
        alto_nome = (len(nomi) - 1) * passo_n + pn * 1.43
        if disegna:
            for i, s in enumerate(nomi):
                self.testo(x0, y + i * passo_n, w - spazio_prezzi, passo_n * 1.3, fn, COLORI["nero"], s)
            fp = _font(TESTI, pn, grande)
            for i, p in enumerate(prezzi):
                cx = x1 - (len(prezzi) - i) * casella
                self.testo(cx, y, casella, passo_n * 1.3, fp, COLORI["nero"], p, Qt.AlignmentFlag.AlignRight)
            for i, s in enumerate(descr):
                self.testo(x0, y + alto_nome + i * passo_d, w, passo_d * 1.3, fd, COLORI["nero"], s)
        fine = alto_nome + len(descr) * passo_d
        return fine + ((7.6 if descr else 4.7) if not grande else (14 if descr else 22)) * k * a


def _blocchi(righe: list) -> list:
    """Raggruppa le righe: [("intera", riga)] oppure [("colonne", [sx], [dx])]."""
    out = []
    for r in righe:
        if r.get("tipo") == "foto":
            continue
        col = r.get("col") if r.get("col") in ("sx", "dx") else "intera"
        if col == "intera":
            out.append(("intera", r))
        else:
            if not out or out[-1][0] != "colonne":
                out.append(("colonne", [], []))
            out[-1][1 if col == "sx" else 2].append(r)
    return out


def impagina(pagina: dict, k: float, disegna: bool, aria: float = 1.0):
    """Ritorna (altezza usata, operazioni)."""
    imp = _Impaginatore(k, aria)
    y = ALTO
    primo = True
    for b in _blocchi(pagina.get("righe") or []):
        if b[0] == "intera":
            x0, x1 = COLONNE["intera"]
            y += imp.riga(b[1], x0, x1, y, primo, disegna)
            primo = False
            continue
        inizio, fondi = y, []
        for lato, righe in (("sx", b[1]), ("dx", b[2])):
            x0, x1 = COLONNE[lato]
            yy, p = inizio, primo
            for r in righe:
                yy += imp.riga(r, x0, x1, yy, p, disegna)
                p = False
            fondi.append(yy)
        fine = max(fondi)
        if disegna and b[1] and b[2]:
            alto = inizio + (0 if primo else 8 * k)
            imp.ops.append(("linea", QRectF(LINEA_X - 1.5, alto, 3, max(0, fine - alto - 4 * k))))
        y = fine + 6 * k * aria
        primo = False
    return y - ALTO, imp.ops


def _foto(pagina: dict) -> list:
    return [r.get("immagine") for r in pagina.get("righe") or [] if r.get("tipo") == "foto" and r.get("immagine") in FOTO]


def _spazio(pagina: dict, assets: Path) -> float:
    spazio = BASSO - ALTO
    foto = _foto(pagina)
    if foto:
        img = _immagine(assets, foto[-1])
        alta = (PANNELLO[1] - PANNELLO[0]) * img.height() / max(1, img.width())
        spazio = PANNELLO[2] - alta - 14 - ALTO
    return spazio


def scala(pagina: dict, assets: Path) -> float:
    """La scala a cui la pagina ci sta (1 = come l'originale)."""
    if "immagine" in pagina:
        return 1.0
    spazio = _spazio(pagina, assets)
    k = 1.0
    while k > MINIMO and impagina(pagina, k, False)[0] > spazio:
        k = round(k - 0.025, 3)
    return k


def aria(pagina: dict, k: float, assets: Path) -> float:
    """Quanto allargare gli spazi tra le righe perché la pagina sia piena (solo se avanza spazio)."""
    spazio = _spazio(pagina, assets)
    a = 1.0
    while a < ARIA and impagina(pagina, k, False, round(a + 0.05, 2))[0] <= spazio:
        a = round(a + 0.05, 2)
    return a


def misure(pagina: dict, assets: Path) -> tuple:
    """(scala, aria) della pagina, ricordate finché la pagina non cambia."""
    chiave = json.dumps(pagina, sort_keys=True)
    if chiave not in _misure:
        if len(_misure) > 300:
            _misure.clear()
        k = scala(pagina, assets)
        _misure[chiave] = (k, aria(pagina, k, assets) if k >= 1 and "immagine" not in pagina else 1.0)
    return _misure[chiave]


def disegna(p: QPainter, pagina: dict, assets: Path) -> None:
    """Disegna una pagina in coordinate in punti (0..595,5 × 0..842,25)."""
    p.setRenderHint(QPainter.RenderHint.Antialiasing)
    p.setRenderHint(QPainter.RenderHint.TextAntialiasing)
    p.setRenderHint(QPainter.RenderHint.SmoothPixmapTransform)
    tutta = QRectF(0, 0, L, H)
    if "immagine" in pagina:
        p.drawImage(tutta, _immagine(assets, pagina["immagine"] if pagina["immagine"] in ("copertina", "chiusura") else "copertina"))
        return
    p.drawImage(tutta, _immagine(assets, "sfondo"))
    for nome in _foto(pagina)[-1:]:
        img = _immagine(assets, nome)
        larga = PANNELLO[1] - PANNELLO[0]
        alta = larga * img.height() / max(1, img.width())
        p.drawImage(QRectF(PANNELLO[0], PANNELLO[2] - alta, larga, alta), img)
    k, a = misure(pagina, assets)
    _, ops = impagina(pagina, k, True, a)
    opz = QTextOption()
    opz.setWrapMode(QTextOption.WrapMode.NoWrap)
    for op in ops:
        if op[0] == "riquadro":
            p.fillRect(op[1], QColor(op[2]))
        elif op[0] == "linea":
            p.fillRect(op[1], QColor("#000000"))
        else:
            _, rect, font, colore, allinea, testo = op
            p.setFont(font)
            p.setPen(QColor(colore))
            opz.setAlignment(allinea | Qt.AlignmentFlag.AlignTop)
            p.drawText(rect, testo, opz)


def immagine(pagina: dict, assets: Path, larghezza: int) -> QImage:
    z = larghezza / L
    img = QImage(larghezza, round(H * z), QImage.Format.Format_RGB32)
    img.fill(QColor("#ffffff"))
    # 72 dpi: i caratteri si misurano in punti, lo zoom lo fa il painter
    img.setDotsPerMeterX(2835)
    img.setDotsPerMeterY(2835)
    p = QPainter(img)
    p.scale(z, z)
    disegna(p, pagina, assets)
    p.end()
    return img


def pdf(dati: dict, assets: Path, percorso: str) -> bool:
    w = QPdfWriter(percorso)
    w.setTitle("Menu Reef Café")
    w.setCreator("Reef Staff")
    w.setResolution(72)
    w.setPageLayout(QPageLayout(QPageSize(QSizeF(L, H), QPageSize.Unit.Point, "Menu", QPageSize.SizeMatchPolicy.ExactMatch),
                                QPageLayout.Orientation.Portrait, QMarginsF(0, 0, 0, 0)))
    p = QPainter()
    if not p.begin(w):
        return False
    for i, pagina in enumerate(dati.get("pagine") or []):
        if i:
            w.newPage()
        disegna(p, pagina, assets)
    return p.end()


class Anteprime(QQuickImageProvider):
    """image://carta/<chiave>/<giro>/<pagina>: chiave = «menu» (salvato) o «bozza» (in modifica)."""

    def __init__(self, assets: Path):
        super().__init__(QQuickImageProvider.ImageType.Image)
        self.assets = assets
        self.dati = {"menu": {"pagine": []}, "bozza": {"pagine": []}}

    def imposta(self, chiave: str, testo: str) -> list:
        try:
            d = json.loads(testo)
        except ValueError:
            return []
        self.dati[chiave] = d
        return [misure(p, self.assets)[0] for p in d.get("pagine") or []]

    def requestImage(self, ident, size, richiesta):
        chiave, _, n = ident.split("/")[:3]
        pagine = self.dati.get(chiave, {}).get("pagine") or []
        i = int(n) if n.isdigit() else 0
        larghezza = richiesta.width() if richiesta.width() > 0 else 1200
        img = immagine(pagine[i], self.assets, larghezza) if i < len(pagine) else QImage(larghezza, round(larghezza * H / L), QImage.Format.Format_RGB32)
        if size is not None:
            size.setWidth(img.width())
            size.setHeight(img.height())
        return img
