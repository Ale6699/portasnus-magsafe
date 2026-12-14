// Portasnus MagSafe — scatola con coperchio scorrevole
// Si aggancia al retro del telefono (o di una cover MagSafe) con un anello magnetico adesivo.
// Tutte le misure in mm. Cambia i parametri qui sotto e riesporta.
//
// Esporta:  openscad -D 'part="body"' -o body.stl portasnus-magsafe.scad
//           openscad -D 'part="lid"'  -o lid.stl  portasnus-magsafe.scad

part = "both";          // "body", "lid", "both" (affiancati), "assembled" (solo per vedere)

/* [Bustine] */
pouch_w   = 15;         // larghezza bustina (slim ~14, regular ~19)
pouch_l   = 39;         // lunghezza bustina (slim ~38, regular ~37)
pouch_t   = 6.5;        // spazio in altezza per la bustina
cols      = 4;          // bustine per fila
rows      = 2;          // file
gap       = 0.6;        // gioco tra le bustine

/* [Scatola] */
wall      = 2.2;        // spessore pareti
floor_t   = 2.0;        // spessore fondo (anello compreso)
corner_r  = 6;          // raggio angoli
rib_h     = 2.5;        // nervatura centrale tra le due file (0 = niente)

/* [Coperchio scorrevole] */
lid_t     = 1.6;        // spessore coperchio
groove_d  = 1.3;        // profondità della guida nelle pareti
lip_t     = 0.5;        // parete piena sopra lo smusso a 45° della guida
clear     = 0.25;       // gioco di stampa (alza a 0.3–0.35 se scorre duro)

/* [Anello MagSafe] */
ring_od    = 56.5;      // diametro esterno sede (anello da ~55–56 mm)
ring_id    = 45.0;      // diametro interno sede (anello da ~46 mm)
ring_depth = 1.0;       // profondità sede = spessore anello
strip      = true;      // sede per la striscia di allineamento sotto l'anello
strip_w    = 4.5;
strip_l    = 10;
strip_gap  = 2;         // distanza tra anello e striscia
ring_off   = 12.5;      // anello spostato verso l'alto della scatola: la scatola resta sotto le fotocamere.
                        // Bordo alto scatola = (altezza scatola / 2) - ring_off sopra il centro MagSafe (30.2 mm di base):
                        // misura sul tuo telefono la distanza tra centro MagSafe e fotocamere e regola qui.

$fn = 96;

// ---- misure derivate ----
in_x = cols*pouch_w + (cols+1)*gap;              // vano lungo X (scorrimento)
in_y = rows*pouch_l + (rows+1)*gap + (rib_h>0 ? 1.2 : 0);
out_x = in_x + 2*wall;
out_y = in_y + 2*wall;
z_groove = floor_t + pouch_t;                    // base della guida
groove_h = lid_t + 2*clear;
out_z = z_groove + groove_h + groove_d + lip_t;  // la guida chiude a 45°: niente sbalzi da supportare

echo(str("Ingombro scatola: ", out_x, " x ", out_y, " x ", out_z, " mm"));
assert(ring_od < out_x - 2 && ring_off + ring_od/2 < out_y/2 - 1.5, "L'anello non ci sta: riduci ring_off o ring_od");
assert(!strip || ring_off - ring_od/2 - strip_gap - strip_l > -out_y/2 + 1.5, "La striscia esce dal bordo: accorciala o metti strip=false");
echo(str("Bordo alto scatola sopra il centro MagSafe: ", out_y/2 - ring_off, " mm"));

module rr(x, y, h, r) {   // parallelepipedo con angoli arrotondati, centrato in XY
    linear_extrude(h) offset(r) square([x-2*r, y-2*r], center=true);
}

module body() {
    difference() {
        rr(out_x, out_y, out_z, corner_r);
        // vano bustine (aperto fino in cima)
        translate([0,0,floor_t]) rr(in_x, in_y, out_z, max(corner_r-wall, 1));
        // guida del coperchio: pareti lunghe e parete sinistra, aperta a destra
        // (parte verticale alta quanto il coperchio, poi tetto a 45° che si stampa senza supporti)
        translate([(wall + 1 - groove_d)/2, 0, z_groove]) hull() {
            rr(in_x + groove_d + wall + 1, in_y + 2*groove_d, groove_h, max(corner_r-wall+groove_d, 1));
            translate([groove_d/2, 0, 0]) rr(in_x + wall + 1, in_y, groove_h + groove_d, max(corner_r-wall, 1));
        }
        // parete destra abbassata fino alla guida, per far uscire il coperchio
        translate([out_x/2 - wall - 0.01, -in_y/2, z_groove]) cube([wall + 1, in_y, out_z]);
        // sede anello MagSafe sul fondo (lato telefono)
        translate([0,ring_off,-0.01]) difference() {
            cylinder(d=ring_od, h=ring_depth + 0.01);
            translate([0,0,-1]) cylinder(d=ring_id, h=ring_depth + 2);
        }
        if (strip)
            translate([-strip_w/2, ring_off - ring_od/2 - strip_gap - strip_l, -0.01])
                cube([strip_w, strip_l, ring_depth + 0.01]);
    }
    // nervatura centrale tra le due file
    if (rib_h > 0 && rows == 2)
        translate([-in_x/2, -0.6, floor_t - 0.01]) cube([in_x, 1.2, rib_h]);
    // dentino di chiusura sulla parete destra
    translate([out_x/2 - wall/2, 0, z_groove - 0.01])
        scale([1, 1, 0.6]) sphere(d=1.6, $fn=24);
}

module lid() {
    lx = in_x + groove_d + wall - clear;           // dal fondo guida sinistra al bordo esterno destro
    ly = in_y + 2*groove_d - 2*clear;
    difference() {
        translate([0,0,0]) rr(lx, ly, lid_t, max(corner_r-wall+groove_d-clear, 1));
        // presa per il dito: tre scanalature vicino al bordo che esce
        for (i=[0:2]) translate([lx/2 - 7 - i*3.2, -ly/4, lid_t - 0.5]) cube([1.4, ly/2, 1]);
        // incavo per il dentino di chiusura (sotto)
        translate([lx/2 - wall/2, 0, -0.01]) cylinder(d=1.8, h=0.6, $fn=24);
    }
}

// posizione del coperchio montato: bordo destro a filo con l'esterno
lid_x = (out_x/2) - (in_x + groove_d + wall - clear)/2;

if (part == "body") body();
else if (part == "lid") lid();
else if (part == "assembled") { body(); color("silver") translate([lid_x, 0, z_groove + clear]) lid(); }
else { body(); translate([0, out_y + 8, 0]) lid(); }
