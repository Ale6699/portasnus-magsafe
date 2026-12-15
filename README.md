# Portasnus MagSafe

Una scatolina sottile stampata in 3D per le bustine di snus, con uno scomparto per le nuove e uno per le usate, che si attacca col MagSafe al retro dell'iPhone (o di una cover MagSafe) e si stacca quando devi caricarlo.

![Render del portasnus](docs/portasnus-render.png)

## Com'è fatto (v2, rev C)

- **Sottile:** 68,6 × 89,2 × **9,7 mm**. Il prototipo v1 era alto 12,4 mm.
- **Due scomparti** separati da un muro centrale largo 3,2 mm, che fa anche da guida agli sportelli:
  - **sopra le bustine nuove**: lo sportello esce a **destra** e ha in rilievo una batteria con un fulmine;
  - **sotto le bustine usate**: lo sportello esce a **sinistra** e ha in rilievo un cestino.
  "Destra" e "sinistra" sono viste guardando il retro del telefono, con le fotocamere in alto.
- **4 + 4 bustine slim**, fino a 15 × 39 × 5 mm l'una.
- **Ergonomia:** spigolo superiore arrotondato (1,6 mm), smusso da 1 mm sul lato telefono e angoli da 11 mm. Il bordo d'uscita degli sportelli segue la curva della scatola.
- **Chiusura:** sul bordo lungo di ogni sportello c'è una lamella a molla (22 mm, ricavata con un taglio) con un dente da 0,8 mm. Il dente preme nella guida per tutta la corsa e da chiuso scatta in una tacca: lo sportello non si sfila anche girando la scatola.
- **Magnete:** sotto c'è la sede per un anello adesivo "MagSafe" (circa 55–56 mm esterni, 46 mm interni, spesso 1 mm); niente incasso per la linguetta, perché gli anelli usati non ce l'hanno. Sopra l'anello restano 0,6 mm di plastica.
- **Fotocamere:** il bordo alto della scatola resta 30,2 mm sopra il centro del MagSafe (parametro `top_clear`).
- **Stampa:** non servono supporti, perché le guide chiudono a 45°. Nell'incasso dell'anello ci sono 8 piccoli ponticelli (0,8 × 3 mm) che reggono il velo: si staccano con una pinza prima di incollare l'anello.

### Rev C

- Il vecchio dentino sporgeva 0,48 mm ma lo sportello ha 0,5 mm di gioco in altezza: girando la scatola lo sportello ci passava sopra e si sfilava. Ora tiene una lamella a molla laterale, dove il gioco è di 0,25 mm.
- 8 ponticelli staccabili nell'incasso dell'anello al posto dei supporti.
- Tolto l'incasso della linguetta (`strip = false`).

### Rev B (verifica col disegno tecnico)

Il controllo di stampabilità sulla prima v2 ha trovato pareti sotto gli 0,8 mm (due passate d'ugello) e alcuni dettagli troppo fini. Correzioni:
pareti esterne da 2,6 a **2,8 mm**, angolo d'uscita delle guide ripulito dagli spigoli a lama, smusso da 1 mm al posto del raccordo sul fondo, fulmine ingrossato, rilievi da 0,45 a **1,0 mm**, righe della presa profonde 0,35 mm e dentino di scatto spostato verso l'interno. Le misure interne (vani, guide, gioco) non cambiano.

## File

| Cartella | Contenuto |
|---|---|
| `cad/portasnus-magsafe.scad` | Modello parametrico OpenSCAD: tutte le misure sono in cima al file |
| `cad/portasnus_v2.py` | Lo stesso modello in build123d, per i controlli di stampa e collisioni (`cad run`) |
| `cad/portasnus_drawing.py` | Script del disegno tecnico |
| `stl/portasnus-body.stl` | Scatola |
| `stl/portasnus-door-new.stl` | Sportello delle nuove (batteria) |
| `stl/portasnus-door-used.stl` | Sportello delle usate (cestino) |
| `stl/portasnus-piatto.stl` | I tre pezzi affiancati in un solo piatto |
| `gcode/portasnus_v2C_i3mega_PETG.gcode` | v2 rev C, i tre pezzi insieme, Anycubic i3 Mega, PETG: circa 2 h 04 min, 28 g |
| `gcode/portasnus_v2C_2basi_i3mega_PETG.gcode` | Due scatole (`stl/portasnus-2-basi.stl`): circa 2 h 41 min, 39 g |
| `gcode/portasnus_v2C_4sportelli_i3mega_PETG.gcode` | Quattro sportelli, 2 nuove + 2 usate (`stl/portasnus-4-sportelli.stl`): circa 1 h 29 min, 18 g |
| `gcode/v1_*.gcode` | G-code del prototipo v1 (non adatti alla v2) |
| `viewer/` | Anteprima 3D nel browser (Three.js) e scena del render |
| `docs/` | Disegno tecnico quotato (`portasnus_v2_disegno.pdf`, 4 fogli) e render |

## Stampa

Profili PrusaSlicer usati: **Anycubic i3 Mega**, **0.20mm QUALITY @MEGA**, **Generic PETG @MEGA**, con 3 perimetri, riempimento 20% e nessun supporto. Sportelli con il disegno verso l'alto. I rilievi sono alti 1 mm e vengono puliti anche a 0,2 mm.

**Spegni i supporti nello slicer.** Con i supporti automatici lo slicer riempie tutto l'incasso dell'anello, e poi va staccato a mano. I ponticelli bastano. Se non li vuoi, metti `ring_tabs = 0`.

PrusaSlicer segnala "Long bridging extrusions". L'avviso viene dal velo sopra la sede dell'anello e si stampa bene anche senza supporti.

## Montaggio

1. Stacca gli 8 ponticelli nell'incasso con una pinza; non serve rifinire.
2. Incolla l'anello nella sede sotto la scatola.
3. Infila lo sportello con la batteria nello scomparto sopra, entrando da destra. Infila quello con il cestino nello scomparto sotto, entrando da sinistra.

## Modificare le misure

Apri `cad/portasnus-magsafe.scad` e cambia i parametri:

- `pouch_w`, `pouch_l`, `pouch_t`: misure delle bustine (per le regular usa circa 19 × 37).
- `top_clear`: distanza tra il centro del MagSafe e il bordo alto della scatola. Misurala sul telefono fino al bordo basso delle fotocamere.
- `floor_t`, `lid_t` (insieme a `pouch_t`): lo spessore totale.
- `ring_od`, `ring_id`, `ring_depth`: misure dell'anello che hai comprato.
- `clear`: gioco degli sportelli. Se scorrono duri, portalo a 0,3–0,35 e ristampa solo gli sportelli.

Poi esporta i pezzi:

```bash
openscad -D 'part="body"'  -o stl/portasnus-body.stl      cad/portasnus-magsafe.scad
openscad -D 'part="new"'   -o stl/portasnus-door-new.stl  cad/portasnus-magsafe.scad
openscad -D 'part="used"'  -o stl/portasnus-door-used.stl cad/portasnus-magsafe.scad
openscad -D 'part="plate"' -o stl/portasnus-piatto.stl    cad/portasnus-magsafe.scad
```

Per il G-code, taglia **un solo STL alla volta**. Se passi più file insieme alla riga di comando di PrusaSlicer, ognuno sovrascrive il G-code del precedente.

```bash
prusa-slicer -g --printer-profile "Anycubic i3 Mega" --print-profile "0.20mm QUALITY @MEGA" \
  --material-profile "Generic PETG @MEGA" --perimeters 3 --fill-density 20% \
  --output gcode/portasnus_v2C_i3mega_PETG.gcode stl/portasnus-piatto.stl
```

## Anteprima 3D

`viewer/index.html` carica i modelli da `body.stl.txt`, `door-new.stl.txt` e `door-used.stl.txt`, che sono gli stessi pezzi in formato STL testuale. Va aperta tramite un server locale, perché il browser blocca `fetch` sui file aperti direttamente:

```bash
cd viewer && python3 -m http.server 8000
```

Poi apri `http://localhost:8000`.
