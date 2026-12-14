# Portasnus MagSafe

Una scatolina stampata in 3D per 8 bustine di snus, con coperchio scorrevole, che si attacca col MagSafe al retro dell'iPhone (o di una cover MagSafe) e si stacca quando devi caricarlo.

![Render del portasnus](docs/portasnus-render.png)

## Com'è fatto

- **Due pezzi:** la scatola (67,4 × 85,4 × 12,4 mm) e il coperchio, che scorre di lato e si chiude con un piccolo clic.
- **Capienza:** 8 bustine slim, in 2 file da 4, fino a 15 × 39 × 6,5 mm l'una.
- **Magnete:** sotto la scatola c'è la sede per un anello magnetico adesivo "MagSafe" (circa 55–56 mm esterni, 46 mm interni, spesso 1 mm) e per la sua striscetta di allineamento.
- **Fotocamere:** l'anello è spostato di 12,5 mm verso l'alto della scatola. Così il bordo alto della scatola resta 30,2 mm sopra il centro del MagSafe e non tocca le fotocamere.
- **Stampa:** non servono supporti, perché la guida del coperchio chiude a 45°.

## File

| Cartella | Contenuto |
|---|---|
| `cad/portasnus-magsafe.scad` | Modello parametrico OpenSCAD: tutte le misure sono in cima al file |
| `stl/portasnus-body.stl` | Scatola |
| `stl/portasnus-lid.stl` | Coperchio |
| `stl/portasnus-piatto.stl` | Scatola e coperchio affiancati in un solo piatto |
| `gcode/portasnus_i3mega_PETG.gcode` | Tutti e due i pezzi, Anycubic i3 Mega, PETG: circa 2 h 13 min, 31 g |
| `gcode/portasnus_scatola_i3mega_PETG.gcode` | Solo la scatola, Anycubic i3 Mega, PETG: circa 1 h 25 min, 20 g |
| `viewer/` | Anteprima 3D nel browser (Three.js) e scena del render |
| `docs/portasnus-render.png` | Render dei pezzi montati su un telefono |

## Stampa

I G-code sono fatti con PrusaSlicer 2.9.7 e questi profili: **Anycubic i3 Mega**, **0.20mm QUALITY @MEGA** e **Generic PETG @MEGA**, con 3 perimetri, riempimento 20% e nessun supporto. Temperature: ugello 230 °C al primo strato e 240 °C dopo, piatto a 90 °C.

PrusaSlicer segnala "Long bridging extrusions". L'avviso viene dal velo di plastica sopra la sede dell'anello, che fa un ponte di circa 6 mm: si stampa bene anche senza supporti.

Usa il PETG e non il PLA: il PLA si deforma col caldo, in tasca o in macchina.

## Montaggio

1. Incolla l'anello nella sede sotto la scatola, con la striscetta verso il basso, cioè lontano dalle fotocamere.
2. Infila il coperchio nella guida dal lato aperto. Quando si chiude fa un piccolo clic.

## Modificare le misure

Apri `cad/portasnus-magsafe.scad` e cambia i parametri:

- `pouch_w`, `pouch_l`, `pouch_t`: misure delle bustine (per le regular usa circa 19 × 37).
- `ring_off`: di quanto spostare l'anello verso l'alto. Misura sul telefono la distanza tra il centro del MagSafe e il bordo basso delle fotocamere: il bordo alto della scatola deve restare più in basso.
- `ring_od`, `ring_id`, `ring_depth`: misure dell'anello che hai comprato.
- `clear`: gioco del coperchio. Se scorre duro, portalo a 0,3–0,35 e ristampa solo il coperchio.

Poi esporta i pezzi:

```bash
openscad -D 'part="body"' -o stl/portasnus-body.stl cad/portasnus-magsafe.scad
openscad -D 'part="lid"'  -o stl/portasnus-lid.stl  cad/portasnus-magsafe.scad
openscad -D 'part="both"' -o stl/portasnus-piatto.stl cad/portasnus-magsafe.scad
```

Per il G-code, taglia **un solo STL alla volta**. Se passi più file insieme alla riga di comando di PrusaSlicer, ognuno sovrascrive il G-code del precedente.

```bash
prusa-slicer -g --printer-profile "Anycubic i3 Mega" --print-profile "0.20mm QUALITY @MEGA" \
  --material-profile "Generic PETG @MEGA" --perimeters 3 --fill-density 20% \
  --output gcode/portasnus_i3mega_PETG.gcode stl/portasnus-piatto.stl
```

## Anteprima 3D

`viewer/index.html` carica i modelli da `body.stl.txt` e `lid.stl.txt`, che sono gli stessi pezzi in formato STL testuale. Va aperta tramite un server locale, perché il browser blocca `fetch` sui file aperti direttamente:

```bash
cd viewer && python3 -m http.server 8000
```

Poi apri `http://localhost:8000`.
