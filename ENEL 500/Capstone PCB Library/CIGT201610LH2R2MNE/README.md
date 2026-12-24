# CIGT201610LH2R2MNE: Altium footprint and schematic symbol

Altium library parts for the Samsung Electro-Mechanics CIGT201610LH2R2MNE, a 2.2 uH ±20% power inductor in the 2016 metric (0806) size. All values come from page 1 of the manufacturer's Specification Sheet.

## Using it in Altium Designer

1. Open the PcbLib and click its tab. File > Run Script > Browse > From file, pick `CIGT201610LH2R2MNE.PrjScr`, choose `CreateFootprint`, OK.
2. Open the SchLib and click its tab. File > Run Script, choose `CreateSymbol`, OK.
3. Check both, then save the libraries.

For a workspace component, run the same procedures in the new footprint and symbol tabs. Don't use the Run button in the script editor: the library is then not the active document.

## Footprint: `SEMCO_IND_2016_0806_H1.0`

- Two pads, 0.8 x 1.8 mm, at x = ±0.8 mm, with a 0.8 mm gap. This is the recommended land pattern (A = 0.8, B = 0.8, C = 1.8).
- Body 2.0 x 1.6 mm nominal (±0.2), height 1.0 mm max. No 3D model.
- Solder mask and paste follow the board rules.
- Chosen, not from the datasheet: silkscreen lines above and below the pads (0.16 mm from copper), 0.3 mm courtyard (Mechanical 15), assembly outline (Mechanical 13).
- No pin-1 mark. The datasheet shows no polarity.

## Symbol: `CIGT201610LH2R2MNE`

Inductor coil, designator `L?`, two passive pins on the 100 mil grid with names and numbers hidden. Ratings are stored as hidden parameters.

| Rating | Max | Typ |
|---|---|---|
| DC resistance | 139 mOhm | 116 mOhm |
| Isat (30% inductance drop) | 2.0 A | 2.3 A |
| Irms (40 °C rise) | 1.8 A | 2.0 A |

The absolute maximum voltage is 20 V DC.

## Status

The script has not been run in Altium yet. Print the footprint 1:1 and compare it with a real part before ordering boards.

## Rebuilding

`generator/gen_altium.py` is the usual generator plus `"polarized": false` and `"graphic": "inductor"`. From this folder:

```
python generator/gen_altium.py generator/CIGT201610LH2R2MNE_spec.json .
```
