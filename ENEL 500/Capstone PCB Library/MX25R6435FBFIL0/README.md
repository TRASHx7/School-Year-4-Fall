# MX25R6435FBFIL0: Altium footprint and schematic symbol

Altium library parts for the Macronix MX25R6435F 64 Mbit SPI/Quad I/O NOR flash in the 22-ball WLCSP (3-2-3 array, 0.395 mm max height), order code MX25R6435FBFIL0. Built from the MX25R6435F data sheet PM2138 Rev. 1.6 (Aug 2022):

- Ball map: 22-WLCSP top view, page 8, checked against the bottom view on page 84
- Order code: pages 77 and 78. BF = 0.395 mm height, L = ultra low power default, 0 = RESET# (not HOLD#) on the SIO3 ball
- Package: page 84. Ball 0.18 / 0.21 / 0.24 mm, e = 0.40, e1 = 0.20, e2 = 0.35, D1 = 1.40, E1 = 1.20, E2 = 2.40, height 0.395 mm max

**The data sheet does not give the body size or a land pattern.** Page 84 says to contact Macronix for complete package dimensions. See "Things to confirm" below.

## Files

| File | What it is |
|---|---|
| `MX25R6435FBFIL0.pas` | Altium DelphiScript. `CreateFootprint` builds the footprint in the open PcbLib, `CreateSymbol` builds the symbol in the open SchLib. |
| `MX25R6435FBFIL0.PrjScr` | Script project, so the script shows up in File > Run Script. |
| `MX25R6435FBFIL0_pin_table.csv` | Every ball: designator, pin name, electrical type, symbol side, pad position and size. |
| `MX25R6435FBFIL0_footprint_preview.png` | Top view of the footprint as the script draws it. |
| `MX25R6435FBFIL0_symbol_preview.png` | The schematic symbol as the script draws it. |
| `generator/` | `build_spec.py` (ball map and sizes), the spec JSON it writes, and the `gen_altium.py` used to make the script. |

## Using it in Altium Designer

1. File > New > Library > PCB Library (or open the project PcbLib). Click its tab so it is the active document, then File > Run Script > Browse > From file, pick `MX25R6435FBFIL0.PrjScr`, choose `CreateFootprint` and press OK.
2. File > New > Library > Schematic Library (or open the project SchLib). Click its tab, then File > Run Script and run `CreateSymbol`.
3. Save both libraries. The symbol is already linked to footprint `MXIC_WLCSP22_3-2-3_P0.4_BF`.

For a workspace component (Component Editor > Add Footprint/Add Symbol > New), run the same procedures in the new footprint and symbol tabs.

Don't use the Run button inside the script editor. The script itself is then the active document, so it can't find the library and stops with a message.

## Footprint

- 22 round SMD pads named with the ball designators, top view, A1 corner top left. There is no ball at A1. Row I is skipped.
- Columns 1 to 5 at x = -0.70, -0.35, 0, 0.35, 0.70 mm. Rows A to L at y = 1.2, 1.0, 0.6, 0.4, 0.2, 0, -0.2, -0.4, -0.6, -1.0, -1.2 mm.
- Pads 0.17 mm diameter, about 80 % of the 0.21 mm nominal ball (chosen, not from the data sheet). Smallest centre distance 0.40 mm, copper gap 0.23 mm.
- Solder mask expansion 0.05 mm per side (0.27 mm openings, non solder mask defined), leaving a 0.13 mm web (chosen).
- Paste: 0.22 mm square aperture per ball (chosen). Meant for a 0.08 mm stencil (area ratio 0.69); a 0.1 mm stencil gives only 0.55.
- Body outline 2.0 x 3.5 mm, **scaled from the page 84 drawing** (it measures 1.99 x 3.50 mm against D1 and E2). It sets only the silkscreen, assembly outline (Mechanical 13) and courtyard (Mechanical 15), not the pads.
- Pin-1 dot outside the A1 corner. Height 0.395 mm. No 3D model.

## Symbol

Single part, 22 pins, 100 mil pitch, pin numbers are the ball designators.

- Left: CS# (D4), SCLK (H2), SI/SIO0 (G3), SO/SIO1 (F4), WP#/SIO2 (H4), RESET#/SIO3 (F2).
- Top: VCC (D2). Bottom: GND (E3).
- Right: the 14 NC balls, typed passive. Put No ERC markers on them in the schematic.

Checks done: 22 balls in the drawing, 22 pads, 22 pins, names match on both views, no pads overlap. The script has not been run in Altium yet.

## Things to confirm before ordering boards

- **Body size.** Ask Macronix for the full 22-ball WLCSP (BF) outline, then update `body` in `generator/build_spec.py` and rebuild. Until then leave extra room around the part.
- **Land pattern.** Ask Macronix for the recommended pad, mask and stencil sizes at the same time and compare with the values above.
- **Escape routing.** E3 (GND) and G3 (SI/SIO0) sit between the other signal balls. The 0.23 mm pad gap only fits a trace of about 0.077 mm with equal spacing. The open spots at (0, 0.6) and (0, -0.6) mm take a via instead: a 0.4 mm via pad there clears the nearest pads by 0.115 mm. Check both against the board house's limits.
- **NC balls.** The data sheet doesn't say whether they may be tied to anything. Solder them, but leave them unconnected and don't route through them unless Macronix confirms it.
- Check the 0.13 mm mask web and 0.27 mm mask openings with the board house.
- Print the footprint 1:1 and compare with a real part.

## Rebuilding

```
python generator/build_spec.py
python generator/gen_altium.py generator/MX25R6435FBFIL0_spec.json .
```
