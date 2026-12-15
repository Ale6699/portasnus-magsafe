// Portasnus MagSafe v2 rev B — due scomparti, due sportelli scorrevoli
//   sopra: bustine nuove, lo sportello esce a DESTRA (batteria con fulmine in rilievo)
//   sotto: bustine usate, lo sportello esce a SINISTRA (cestino in rilievo)
// Si aggancia al telefono con un anello magnetico adesivo "MagSafe" incollato sotto.
// Misure in mm. "Destra" e "sinistra" sono viste guardando il retro del telefono, fotocamere in alto.
//
// Esporta:  openscad -D 'part="body"' -o portasnus-body.stl  portasnus-magsafe.scad
//           openscad -D 'part="new"'  -o portasnus-door-new.stl  portasnus-magsafe.scad
//           openscad -D 'part="used"' -o portasnus-door-used.stl portasnus-magsafe.scad
//           openscad -D 'part="plate"' -o portasnus-piatto.stl portasnus-magsafe.scad

part = "plate";      // body, new, used, plate (tre pezzi affiancati), basi2, sportelli4, assembled (solo per vedere)
open_new  = 0.5;     // solo per "assembled": apertura sportello nuovi (0..1)
open_used = 0.3;     // solo per "assembled": apertura sportello usati (0..1)

/* [Bustine] */
pouch_w  = 15;       // larghezza bustina
pouch_l  = 39;       // lunghezza bustina
pouch_t  = 5.0;      // spazio in altezza per la bustina (era 6.5)
cols     = 4;        // bustine per scomparto
gap      = 0.6;      // gioco tra le bustine

/* [Scatola] */
wall     = 2.8;      // pareti esterne (rev B: era 2.6, sotto 0.8 mm all'uscita)
div_w    = 3.2;      // muro centrale tra i due scomparti (ospita le due guide)
floor_t  = 1.6;      // fondo, anello compreso (era 2.0)
corner_r = 11;       // raggio degli angoli in pianta
round_top = 1.6;     // arrotondamento spigolo superiore
chamfer_bot = 1.0;   // smusso spigolo inferiore (lato telefono): sul piatto non si affloscia

/* [Sportelli] */
lid_t    = 1.2;      // spessore sportelli (era 1.6)
groove_d = 1.0;      // profondità della guida
lip_t    = 0.4;      // parete piena sopra lo smusso a 45°
clear    = 0.25;     // gioco di stampa: alza a 0.3–0.35 se scorrono duri
relief_h = 1.0;      // altezza dei disegni in rilievo (rev B: era 0.45)
grip_d   = 0.35;     // profondità delle righe della presa
spring_l = 22;       // lamella a molla sul bordo lungo dello sportello
spring_w = 1.2;      // spessore della lamella
spring_slot = 0.8;   // taglio che la separa dallo sportello
bump_h   = 0.8;      // quanto sporge il dente della lamella
bump_l   = 4;        // lunghezza del dente
notch_d  = 0.65;     // profondità della tacca nella guida (da chiuso il dente ci sta libero)
spring_x = 4;        // lamella spostata di tanto verso il lato chiuso
icon_mm  = 24;       // larghezza dei disegni

/* [Anello MagSafe] */
ring_od    = 56.5;
ring_id    = 45.0;
ring_depth = 1.0;    // spessore anello: sopra restano floor_t - ring_depth = 0.6 mm
strip      = false;  // incasso per la linguetta di allineamento: spento, gli anelli comprati non ce l'hanno
strip_w    = 4.5;
strip_l    = 10;
strip_gap  = 2;
ring_tabs  = 8;      // ponticelli da staccare dentro l'incasso: reggono il velo sopra l'anello (0 = nessuno)
tab_w      = 0.8;    // spessore dei ponticelli (due passate d'ugello)
tab_l      = 3;      // lunghezza dei ponticelli
top_clear  = 30.2;   // bordo alto della scatola sopra il centro MagSafe (spazio per le fotocamere)

$fn = 64;

// ---- misure derivate ----
band  = pouch_l + 2*gap;                  // larghezza in Y di uno scomparto
in_x  = cols*pouch_w + (cols+1)*gap;
out_x = in_x + 2*wall;
out_y = 2*band + div_w + 2*wall;
dh    = div_w/2;
z_g   = floor_t + pouch_t;                // base delle guide
g_h   = lid_t + 2*clear;
out_z = z_g + g_h + groove_d + lip_t;
ring_off = out_y/2 - top_clear;           // anello spostato verso l'alto della scatola
yo_d  = out_y/2 - (wall - groove_d + clear);   // bordo lungo esterno dello sportello
yg_d  = out_y/2 - (wall - groove_d);           // fondo della guida esterna
y_gr  = out_y/2 - (wall - groove_d);      // fondo della guida
exit_dy = y_gr + 0.8 - (out_y/2 - corner_r);
exit_x  = out_x/2 - corner_r + sqrt(corner_r*corner_r - exit_dy*exit_dy);
exit_y  = y_gr - groove_d;

echo(str("Ingombro: ", out_x, " x ", out_y, " x ", out_z, " mm   (anello spostato di ", ring_off, " mm)"));
assert(ring_off + ring_od/2 < out_y/2 - chamfer_bot, "L'anello esce dal fondo: riduci top_clear o ring_od");
assert(floor_t - ring_depth >= 0.6, "Sopra l'anello restano meno di 0.6 mm: alza floor_t");

module outer2d(d=0) offset(delta=-d) offset(r=corner_r) square([out_x-2*corner_r, out_y-2*corner_r], center=true);

// guscio con spigoli arrotondati sopra e sotto
module shell() {
    st = 8;
    hull() {
        linear_extrude(0.01) outer2d(chamfer_bot);
        translate([0,0,chamfer_bot]) linear_extrude(0.01) outer2d(0);
        for (i=[0:st]) { a = 90*i/st; z = out_z - round_top*(1-sin(a)) - 0.01; d = round_top*(1-cos(a));
            translate([0,0,z]) linear_extrude(0.01) outer2d(d); }
    }
}

// impronta di uno scomparto a distanza d dal bordo esterno.
// s=+1 scomparto sopra (esce a destra), s=-1 scomparto sotto (esce a sinistra)
// ext = di quanto allungarla verso il lato d'uscita
module slot2d(s, d, ext=0) {
    edge = dh - wall + d;                                 // bordo verso il muro centrale
    intersection() {
        translate([-out_x, s>0 ? edge : -out_y]) square([2*out_x, out_y - edge]);
        hull() { outer2d(d); translate([s*ext, 0]) outer2d(d); }
    }
}

module body() {
    difference() {
        shell();
        for (s=[1,-1]) {
            // vano bustine
            translate([0,0,floor_t]) linear_extrude(out_z) slot2d(s, wall);
            // guida dello sportello + tetto a 45°, aperta sul lato d'uscita
            hull() {
                translate([0,0,z_g]) linear_extrude(g_h) slot2d(s, wall-groove_d, 40);
                translate([0,0,z_g]) linear_extrude(g_h + groove_d) slot2d(s, wall, 40);
            }
            // parete d'uscita abbassata fino alla guida
            translate([0,0,z_g]) linear_extrude(out_z) slot2d(s, wall, 40);
            // angolo d'uscita: taglio netto dove la parete scenderebbe sotto 0.8 mm
            translate([s>0 ? exit_x : -exit_x-40, s>0 ? exit_y : -exit_y-40, z_g]) cube([40, 40, 20]);
            // tacca dove scatta il dente della lamella, a sportello chiuso
            translate([-s*spring_x - (bump_l+0.4)/2, s>0 ? yg_d - 0.1 : -yg_d - notch_d, z_g]) cube([bump_l + 0.4, notch_d + 0.1, g_h]);
        }
        // sede anello MagSafe e striscia di allineamento (sotto, lato telefono)
        translate([0, ring_off, -0.01]) difference() {
            cylinder(d=ring_od, h=ring_depth+0.01, $fn=128);
            translate([0,0,-1]) cylinder(d=ring_id, h=ring_depth+2, $fn=128);
        }
        if (strip) translate([-strip_w/2, ring_off - ring_od/2 - strip_gap - strip_l, -0.01])
            cube([strip_w, strip_l, ring_depth+0.01]);
    }
    // ponticelli nell'incasso dell'anello: stampati sul piatto fino al velo, si staccano con una pinza prima di incollare l'anello
    r_tab = (ring_od + ring_id)/4;
    for (i=[0:ring_tabs-1]) if (ring_tabs > 0)
        translate([0, ring_off, 0]) rotate(i*360/ring_tabs + 22.5) translate([r_tab - tab_w/2, -tab_l/2, 0]) cube([tab_w, tab_l, ring_depth + 0.01]);
}

// ---- disegni in rilievo ----
module bolt() polygon([[1.2,9],[-4.6,-0.6],[-0.6,-0.6],[-2,-9],[4.6,1.2],[0.6,1.2]]);
module icon_charge() {               // batteria con fulmine
    w = 22; h = 11.5; t = 1.3;
    difference() { offset(r=2) square([w-4, h-4], center=true); offset(r=0.8) square([w-2*t-1.6, h-2*t-1.6], center=true); }
    translate([w/2 + 0.9, 0]) offset(r=0.5) square([1.4, 4], center=true);
    offset(r=0.3) scale(0.56) bolt();   // le punte del fulmine larghe almeno 0.8 mm
}
module icon_trash() {                // cestino
    t = 1.2;
    translate([0, 9]) offset(r=0.5) square([17, 1.4], center=true);                     // coperchio
    translate([0, 10.6]) difference() { offset(r=0.6) square([5, 2.6], center=true); square([4, 2], center=true); translate([0,-1.5]) square([4,2], center=true); } // maniglia
    difference() {                                                                       // corpo
        polygon([[-7.5, 7.5], [7.5, 7.5], [5.8, -9], [-5.8, -9]]);
        offset(delta=-t) polygon([[-7.5, 7.5], [7.5, 7.5], [5.8, -9], [-5.8, -9]]);
    }
    for (x=[-3, 0, 3]) translate([x, -0.8]) offset(r=0.5) square([0.4, 11], center=true); // righe
}

// ---- sportello ----
module door2d(s) {
    d = wall - groove_d + clear;
    edge = dh - groove_d + clear;
    intersection() {
        translate([-out_x, s>0 ? edge : -out_y]) square([2*out_x, out_y - edge]);
        hull() { outer2d(d); translate([s*d, 0]) outer2d(d); }   // il lato d'uscita arriva a filo col bordo esterno
    }
}
module door(s) {
    cy = s*(dh + band/2);           // centro dello scomparto in Y
    ex = s*out_x/2;                 // lato d'uscita
    difference() {
        hull() {                    // bordo superiore smussato
            linear_extrude(lid_t - 0.4) door2d(s);
            linear_extrude(lid_t) offset(delta=-0.4) door2d(s);
        }
        // presa per il dito vicino al lato d'uscita
        for (i=[0:2]) translate([ex - s*(6 + i*2.6), cy, lid_t - grip_d + 0.5]) cube([1.2, 16, 1], center=true);
        // taglio che libera la lamella a molla lungo il bordo esterno
        translate([-s*spring_x, s*(yo_d - spring_w - spring_slot/2), -0.01]) hull()
            for (dx=[-1,1]) translate([dx*(spring_l - spring_slot)/2, 0, 0]) cylinder(d=spring_slot, h=lid_t + 0.02, $fn=16);
    }
    // dente della lamella: preme nella guida e scatta nella tacca
    translate([-s*spring_x, 0, 0]) linear_extrude(lid_t)
        polygon([[-bump_l/2, s*(yo_d - 0.5)], [-0.5, s*(yo_d + bump_h)], [0.5, s*(yo_d + bump_h)], [bump_l/2, s*(yo_d - 0.5)]]);
    // disegno in rilievo, verso il lato chiuso
    translate([-s*6, cy, lid_t - 0.01]) linear_extrude(relief_h)
        resize([icon_mm, 0], auto=true) if (s>0) icon_charge(); else icon_trash();
}

// sportelli in posizione di stampa: appoggiati sul piatto, centrati
module door_print(s) translate([0, -s*(dh + band/2), 0]) door(s);

slide = in_x - 6;     // corsa massima mostrata in "assembled"

if (part == "body") body();
else if (part == "new")  door_print(1);
else if (part == "used") door_print(-1);
else if (part == "assembled") {
    body();
    color("darkorange") translate([open_new*slide, 0, z_g + clear]) door(1);
    color("silver")     translate([-open_used*slide, 0, z_g + clear]) door(-1);
}
else if (part == "basi2") {  // due scatole affiancate
    for (i=[-1,1]) translate([i*(out_x/2 + 5), 0, 0]) body();
}
else if (part == "sportelli4") {  // due sportelli nuove e due usate
    for (i=[-1,1]) { translate([i*38, 25, 0]) door_print(1); translate([i*38, -25, 0]) door_print(-1); }
}
else if (part == "plate") {  // piatto di stampa
    body();
    translate([out_x + 8, band/2 + 4, 0]) door_print(1);
    translate([out_x + 8, -band/2 - 4, 0]) door_print(-1);
}
