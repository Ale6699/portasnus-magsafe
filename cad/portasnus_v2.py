"""Portasnus MagSafe v2 in build123d.

Gemello del file OpenSCAD portasnus-magsafe.scad: stessi parametri, stessa geometria,
scritto come B-rep per disegno tecnico, controlli di stampabilità e collisioni.
Misure in mm, +Z verso l'alto, fondo della scatola (lato telefono) a z=0.
Sportello s=+1: scomparto sopra (nuove), esce a destra (+X).
Sportello s=-1: scomparto sotto (usate), esce a sinistra (-X).
"""
import build123d as bd
from cad import model

# ---- parametri (uguali al .scad) ----
POUCH_W, POUCH_L, POUCH_T, COLS, GAP = 15, 39, 5.0, 4, 0.6
WALL, DIV_W, FLOOR_T, CORNER_R = 2.8, 3.2, 1.6, 11
ROUND_TOP, CHAMFER_BOT = 1.6, 1.0
LID_T, GROOVE_D, LIP_T, CLEAR = 1.2, 1.0, 0.4, 0.25
RELIEF_H, ICON_MM, GRIP_D = 1.0, 24, 0.35
RING_OD, RING_ID, RING_DEPTH = 56.5, 45.0, 1.0
STRIP, STRIP_W, STRIP_L, STRIP_GAP = False, 4.5, 10, 2   # linguetta: gli anelli comprati non ce l'hanno
RING_TABS, TAB_W, TAB_L = 8, 0.8, 3    # ponticelli da staccare nell'incasso dell'anello
TOP_CLEAR = 30.2

# ---- misure derivate ----
BAND = POUCH_L + 2 * GAP
IN_X = COLS * POUCH_W + (COLS + 1) * GAP
OUT_X = IN_X + 2 * WALL
OUT_Y = 2 * BAND + DIV_W + 2 * WALL
DH = DIV_W / 2
Z_G = FLOOR_T + POUCH_T
G_H = LID_T + 2 * CLEAR
OUT_Z = Z_G + G_H + GROOVE_D + LIP_T
RING_OFF = OUT_Y / 2 - TOP_CLEAR
SLIDE = IN_X - 6
SPRING_L, SPRING_W, SPRING_SLOT = 22, 1.2, 0.8   # lamella a molla sul bordo lungo dello sportello
BUMP_H, BUMP_L, NOTCH_D, SPRING_X = 0.8, 4, 0.65, 4
YO = OUT_Y / 2 - (WALL - GROOVE_D + CLEAR)       # bordo lungo esterno dello sportello
YG = OUT_Y / 2 - (WALL - GROOVE_D)               # fondo della guida esterna
DOOR_Z = Z_G + CLEAR


def band_y(s):
    """Centro in Y dello scomparto s."""
    return s * (DH + BAND / 2)


def rounded(w, h, r, x=0.0, y=0.0):
    return bd.Pos(x, y) * bd.RectangleRounded(w, h, r)


def halfplane(s, edge):
    """Metà piano dal bordo verso il muro centrale fino oltre il bordo esterno."""
    h = OUT_Y - edge
    return bd.Pos(0, s * (edge + h / 2)) * bd.Rectangle(4 * OUT_X, h)


def slot2d(s, d, ext=0.0):
    """Impronta dello scomparto s a distanza d dal bordo esterno, allungata di ext verso l'uscita."""
    edge = DH - WALL + d
    stretched = rounded(OUT_X - 2 * d + ext, OUT_Y - 2 * d, CORNER_R - d, x=s * ext / 2)
    return stretched & halfplane(s, edge)


def door2d(s):
    d = WALL - GROOVE_D + CLEAR
    edge = DH - GROOVE_D + CLEAR
    # allungata di d verso l'uscita: il lato d'uscita arriva a filo con il bordo esterno
    stretched = rounded(OUT_X - 2 * d + d, OUT_Y - 2 * d, CORNER_R - d, x=s * d / 2)
    return stretched & halfplane(s, edge)


def shell():
    body = bd.extrude(rounded(OUT_X, OUT_Y, CORNER_R), OUT_Z)
    body = bd.fillet(body.edges().group_by(bd.Axis.Z)[-1], ROUND_TOP)
    body = bd.chamfer(body.edges().group_by(bd.Axis.Z)[0], CHAMFER_BOT)   # smusso: il primo strato non si affloscia
    return body


def body_part():
    part = shell()
    for s in (1, -1):
        part -= bd.Pos(0, 0, FLOOR_T) * bd.extrude(slot2d(s, WALL), OUT_Z)                  # vano
        groove = bd.Pos(0, 0, Z_G) * bd.extrude(slot2d(s, WALL - GROOVE_D, 40), G_H)        # guida
        roof = bd.Pos(0, 0, Z_G + G_H) * bd.extrude(slot2d(s, WALL - GROOVE_D, 40), GROOVE_D, taper=45)
        part -= groove + roof                                                                # tetto a 45°
        part -= bd.Pos(0, 0, Z_G) * bd.extrude(slot2d(s, WALL, 40), OUT_Z)                  # parete d'uscita
    ring = bd.Pos(0, RING_OFF, 0) * bd.extrude(bd.Circle(RING_OD / 2) - bd.Circle(RING_ID / 2), RING_DEPTH)
    part -= ring
    if STRIP:                                                                                # linguetta (spenta)
        strip_y = RING_OFF - RING_OD / 2 - STRIP_GAP - STRIP_L / 2
        part -= bd.Pos(0, strip_y, RING_DEPTH / 2) * bd.Box(STRIP_W, STRIP_L, RING_DEPTH)
    # angolo d'uscita: scasso netto dove la parete scenderebbe sotto 0.8 mm
    y_g = OUT_Y / 2 - (WALL - GROOVE_D)
    dy = y_g + 0.8 - (OUT_Y / 2 - CORNER_R)
    x_cut = (OUT_X / 2 - CORNER_R) + (CORNER_R ** 2 - dy ** 2) ** 0.5
    y_cav = y_g - GROOVE_D
    for s in (1, -1):
        part -= bd.Pos(s * (x_cut + 20), s * (y_cav + 20), Z_G + 10) * bd.Box(40, 40, 20)
        nl = BUMP_L + 0.4                                                                    # tacca per il dente
        part -= bd.Pos(-s * SPRING_X, s * (YG - 0.1 + (NOTCH_D + 0.1) / 2), Z_G + G_H / 2) * bd.Box(nl, NOTCH_D + 0.1, G_H)
    r_tab = (RING_OD + RING_ID) / 4
    for i in range(RING_TABS):                                                               # ponticelli
        part += bd.Pos(0, RING_OFF, 0) * bd.Rot(0, 0, i * 360 / RING_TABS + 22.5) * bd.Pos(r_tab, 0, RING_DEPTH / 2) * bd.Box(TAB_W, TAB_L, RING_DEPTH)
    part.label = "scatola"
    part.color = "#1f2024"
    return part


# ---- disegni in rilievo ----
def bolt():
    pts = [(1.2, 9), (-4.6, -0.6), (-0.6, -0.6), (-2, -9), (4.6, 1.2), (0.6, 1.2)]
    b = bd.Polygon(*[(0.56 * x, 0.56 * y) for x, y in pts], align=None)   # le punte si fondono con la cornice
    return bd.offset(b, 0.3)                                                  # collo largo almeno 0.8 mm


def icon_charge():
    w, h, t = 22, 11.5, 1.3
    frame = rounded(w, h, 2) - rounded(w - 2 * t, h - 2 * t, 0.8)
    tip = rounded(2.4, 5, 0.5, x=w / 2 + 0.9)
    return frame + tip + bolt()


def icon_trash():
    t = 1.2
    lid = rounded(18, 2.4, 0.5, y=9)
    handle = rounded(6.2, 3.8, 0.6, y=10.6) - bd.Pos(0, 10.6) * bd.Rectangle(4, 2) - bd.Pos(0, 9.1) * bd.Rectangle(4, 2)
    outline = bd.Polygon((-7.5, 7.5), (7.5, 7.5), (5.8, -9), (-5.8, -9), align=None)
    body = outline - bd.offset(outline, -t, kind=bd.Kind.INTERSECTION)
    lines = [rounded(1.4, 12, 0.5, x=x, y=-0.8) for x in (-3, 0, 3)]
    out = lid + handle + body
    for ln in lines:
        out += ln
    return out


def icon(s):
    face = icon_charge() if s > 0 else icon_trash()
    bb = face.bounding_box()
    k = ICON_MM / bb.size.X
    c = bb.center()
    return bd.scale(bd.Pos(-c.X, -c.Y) * face, k)


def door_part(s):
    """Sportello nella sua posizione da chiuso, con il fondo a z=0."""
    cy = band_y(s)
    ex = s * OUT_X / 2
    door = bd.extrude(door2d(s), LID_T)
    door = bd.chamfer(door.edges().group_by(bd.Axis.Z)[-1], 0.4)
    for i in range(3):                                                                       # presa
        door -= bd.Pos(ex - s * (6 + i * 2.6), cy, LID_T - GRIP_D + 0.5) * bd.Box(1.2, 16, 1)
    slot = bd.extrude(bd.SlotCenterToCenter(SPRING_L - SPRING_SLOT, SPRING_SLOT), LID_T + 0.02)
    door -= bd.Pos(-s * SPRING_X, s * (YO - SPRING_W - SPRING_SLOT / 2), -0.01) * slot          # libera la lamella
    bump = bd.Polygon((-BUMP_L / 2, s * (YO - 0.5)), (-0.5, s * (YO + BUMP_H)), (0.5, s * (YO + BUMP_H)),
                      (BUMP_L / 2, s * (YO - 0.5)), align=None)
    door += bd.Pos(-s * SPRING_X, 0, 0) * bd.extrude(bump, LID_T, dir=(0, 0, 1))                                  # dente
    door += bd.Pos(-s * 6, cy, LID_T) * bd.extrude(icon(s), RELIEF_H)
    door.label = "sportello nuove" if s > 0 else "sportello usate"
    door.color = "#e8742a" if s > 0 else "#d0d3d8"
    return door


@model
def scatola():
    return body_part()


@model
def sportello_nuove():
    return door_part(1)


@model
def sportello_usate():
    return door_part(-1)


def assembled(open_new, open_used):
    parts = [scatola().shape,
             bd.Pos(open_new * SLIDE, 0, DOOR_Z) * sportello_nuove().shape,
             bd.Pos(-open_used * SLIDE, 0, DOOR_Z) * sportello_usate().shape]
    return bd.Compound(children=parts, label="portasnus v2")


@model
def montato_chiuso():
    return assembled(0, 0)


@model
def montato_aperto():
    return assembled(0.5, 0.35)


if __name__ == "__main__":
    for m in (scatola, sportello_nuove, sportello_usate, montato_chiuso, montato_aperto):
        m()
