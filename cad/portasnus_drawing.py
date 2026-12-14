"""Disegno tecnico del Portasnus MagSafe v2 (scatola + due sportelli), dal gemello build123d."""
from cad.eng_drawing import Sheet, eng_drawing
from portasnus_v2 import (BAND, CORNER_R, DH, DIV_W, FLOOR_T, LID_T, OUT_X, OUT_Y, OUT_Z, RELIEF_H,
                          RING_DEPTH, RING_ID, RING_OD, RING_OFF, STRIP_GAP, STRIP_L, STRIP_W, WALL, Z_G,
                          G_H, band_y, scatola, sportello_nuove, sportello_usate)

COMMON = dict(material="PETG", author="Portasnus", revision="B",
              revisions=[("A", "2026-12-13", "V2 PRIMA STAMPA"),
                         ("B", "2026-12-14", "PARETE 2.8, RILIEVI 1.0, SMUSSO FONDO")])
X, Y = OUT_X / 2, OUT_Y / 2
IX = X - WALL                       # filo interno delle pareti laterali


@eng_drawing(out="../docs/portasnus_v2_disegno.pdf")
def portasnus_drawing():
    body = scatola().shape
    s1 = Sheet("A3", scale=1.0, title="PORTASNUS MAGSAFE V2 - SCATOLA", part_number="PSM-V2-01", **COMMON,
               notes=["QUOTE NOMINALI IN MM, NESSUNA TOLLERANZA PRESCRITTA.",
                      "STAMPA FDM PETG, LATO TELEFONO SUL PIATTO.",
                      "ANELLO MAGNETICO INCASSATO DAL LATO TELEFONO."])
    top, front, right, iso = s1.three_views(body, iso=True)
    top.overall()
    top.dim((-IX, band_y(1), Z_G), (IX, band_y(1), Z_G), text="<> VANO")         # larghezza vano
    top.dim((0, DH, FLOOR_T), (0, DH + BAND, FLOOR_T), text="<> VANO")           # profondità vano nuove
    top.dim((0, -DH, FLOOR_T), (0, DH, FLOOR_T), text="<> SETTO")                # setto centrale
    top.radius((X - CORNER_R, Y - CORNER_R, OUT_Z), CORNER_R, angle=45)
    front.dim((-X, -Y, 0), (-X, -Y, OUT_Z))
    front.dim((X, -Y, 0), (X, -Y, Z_G), text="<> PIANO GUIDA")

    s1b = Sheet("A4", scale=1.0, title="PORTASNUS MAGSAFE V2 - LATO TELEFONO", part_number="PSM-V2-01", **COMMON,
                notes=[f"INCASSO ANELLO E LINGUETTA PROFONDI {RING_DEPTH}.",
                       f"FONDO {FLOOR_T}: SOPRA L'ANELLO RESTANO {FLOOR_T - RING_DEPTH:.1f} MM DI PLASTICA.",
                       "CENTRO ANELLO = CENTRO MAGSAFE DEL TELEFONO."])
    bottom = s1b.view(body, "bottom", at=(105, 130), label="VISTA DA SOTTO")
    bottom.diameter((0, RING_OFF, 0), RING_OD / 2, angle=30)
    bottom.diameter((0, RING_OFF, 0), RING_ID / 2, angle=210)
    bottom.dim((0, Y, 0), (0, RING_OFF, 0), text="<> DA BORDO")
    sy = RING_OFF - RING_OD / 2 - STRIP_GAP
    bottom.dim((-STRIP_W / 2, sy - STRIP_L, 0), (STRIP_W / 2, sy - STRIP_L, 0))
    bottom.dim((STRIP_W / 2, sy, 0), (STRIP_W / 2, sy - STRIP_L, 0))

    sheets = [s1, s1b]
    for i, (fn, name) in enumerate(((sportello_nuove, "NUOVE - SCORRE A DESTRA"),
                                    (sportello_usate, "USATE - SCORRE A SINISTRA")), start=2):
        door = fn().shape
        bb = door.bounding_box()
        s = Sheet("A4", scale=1.0, title=f"SPORTELLO {name}", part_number=f"PSM-V2-0{i}", **COMMON,
                  notes=[f"GIOCO NELLA GUIDA 0.25 PER LATO, GUIDA ALTA {G_H:.2f}.",
                         f"RILIEVO {RELIEF_H} SOPRA LA LASTRA {LID_T}."])
        t, f, r = s.three_views(door)
        t.overall()
        f.dim((bb.min.X, bb.min.Y, 0), (bb.min.X, bb.min.Y, LID_T), text="<> LASTRA")
        r.dim((bb.max.X, bb.min.Y, 0), (bb.max.X, bb.min.Y, bb.max.Z))
        sheets.append(s)
    return sheets


if __name__ == "__main__":
    portasnus_drawing()
