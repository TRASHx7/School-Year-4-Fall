# PPPC161LFBN-RC: Altium footprint and schematic symbol

Altium library parts for the Sullins PPPC161LFBN-RC, a 16-position, single-row, 2.54 mm (0.100 in) pitch female header with straight through-hole tails. Built from the Sullins ".100 in [2.54 mm] Contact Centers, Female Headers, Straight/Right Angle/SMT" datasheet (catalog pages 114 and 115).

Part number decoded with the "Part Number Options" key on page 115:

| Field | Code | Meaning |
|---|---|---|
| Materials | PP | Polyester insulator, phosphor bronze contacts (through-hole only) |
| Contact finish | P | Gold flash overall |
| Contact centers | C | 0.100 in (2.54 mm) |
| Positions | 16 | 16 contacts per row |
| Rows | 1 | Single row |
| Termination | LFB | Straight |
| Mounting style | N | No mounting (no SMT pegs or guide posts) |
| Suffix | RC | RoHS compliant |

Where the numbers come from:

- Pitch and hole: page 115 "PCB Layout, Recommended P.C. Board Hole Layout": 2.54 mm pitch, 1.02 mm (0.040 in) holes.
- Length: page 115 dimensions table, 16 positions: A = 38.10 mm (pin 1 to pin 16), B = 41.14 mm (body length).
- Width and height: page 114 Termination Type table, LFB, 1 row: body width B = 2.54 mm, height above board A = 8.50 mm, tail 3.20 mm.
- Tail cross-section: page 115 dimension drawing, 0.75 x 0.40 mm (diagonal 0.85 mm, so the 1.02 mm hole leaves about 0.17 mm clearance).

## Files

| File | What it is |
|---|---|
| `PPPC161LFBN-RC.pas` | Altium DelphiScript. `CreateFootprint` builds the footprint in the open PcbLib, `CreateSymbol` builds the symbol in the open SchLib. |
| `PPPC161LFBN-RC.PrjScr` | Script project, so the script shows up in File > Run Script. |
| `PPPC161LFBN-RC_pin_table.csv` | Every pin: number, name, type, symbol side, pad position, size and drill. |
| `PPPC161LFBN-RC_footprint_preview.png` | Top view of the footprint as the script draws it. |
| `PPPC161LFBN-RC_symbol_preview.png` | The schematic symbol as the script draws it. |
| `generator/` | The spec JSON and the `gen_altium.py` used to make the script. |

## Using it in Altium Designer

1. File > New > Library > PCB Library (or open the project PcbLib). Click its tab so it is the active document, then File > Run Script > Browse > From file, pick `PPPC161LFBN-RC.PrjScr`, choose `CreateFootprint` and press OK.
2. File > New > Library > Schematic Library (or open the project SchLib). Click its tab, then File > Run Script and run `CreateSymbol`.
3. Save both libraries. The symbol is already linked to footprint `SULLINS_FHDR_1X16_P2.54_VERT_LFB`.

For a workspace component (Component Editor > Add Footprint/Add Symbol > New), run the same procedures in the new footprint and symbol tabs. The scripts delete the blank default item those documents start with, so Save to Server accepts them. `RemoveEmptyFootprints` / `RemoveEmptySymbols` clean up a document an older script already filled.

Don't use the Run button inside the script editor. The script itself is then the active document, so it can't find the library and stops with a message.

## Footprint

- 16 plated through-hole pads in one row along X, 2.54 mm pitch, pin 1 on the left at x = -19.05 mm, pin 16 at x = +19.05 mm, y = 0.
- Drill 1.02 mm (datasheet recommendation). Pad 1.70 mm (0.34 mm annular ring), pin 1 square, the rest round. Copper gap between pads 0.84 mm.
- Solder mask follows the board's mask rule (no manual expansion). No paste on any pad.
- The datasheet doesn't mark pin 1 for the straight version (mounting style N), so pin 1 is the left end by convention. Match it to how you number the mating header on the other board.
- Silkscreen body outline 41.14 x 2.54 mm (offset 0.1 mm), pin-1 dot left of pin 1, assembly outline with pin-1 chamfer on Mechanical 13, courtyard (body + 0.5 mm) on Mechanical 15. Component height 8.5 mm. No 3D model.

## Symbol

Single part, 16 passive pins on the right side numbered and named 1 to 16, 100 mil pitch, designator `J?`. Hidden parameters: Manufacturer, Manufacturer Part Number, Package, Datasheet.

Checks done: 16 positions in the part number, 16 pads, 16 pins, every pin has one pad, no pads overlap, pad row (38.10 mm) fits inside the 41.14 mm body.

## Things to confirm before ordering boards

- The 1.70 mm pad and 1.02 mm drill suit normal hand or wave soldering. If the board house needs a larger annular ring, grow the pad (there is room up to about 2.0 mm).
- If this header mates with a male header on another board, check both pin 1 ends line up once the boards are stacked (one of them is mirrored).
- Print the footprint 1:1 and drop the real header on it before ordering.

## Rebuilding

```
python3 generator/gen_altium.py generator/PPPC161LFBN-RC_spec.json .
```
