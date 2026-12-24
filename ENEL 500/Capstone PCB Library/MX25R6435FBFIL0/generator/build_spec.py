"""Writes MX25R6435FBFIL0_spec.json from the ball map and pitches on datasheet pages 8 and 84."""
import json, os
# top view; row pitch e1 = 0.20 (B-C and J-K are e = 0.40), column pitch e2 = 0.35
ROW = dict(A=1.2, B=1.0, C=.6, D=.4, E=.2, F=0, G=-.2, H=-.4, J=-.6, K=-1.0, L=-1.2)
COL = {1: -.7, 2: -.35, 3: 0, 4: .35, 5: .7}
SIG = {"D4": ("CS#", "in", "ctrl"), "H2": ("SCLK", "in", "ctrl"),
       "G3": ("SI/SIO0", "io", "data"), "F4": ("SO/SIO1", "io", "data"),
       "H4": ("WP#/SIO2", "io", "data"), "F2": ("RESET#/SIO3", "io", "data")}
NC = "A2 A4 B1 B3 B5 C1 C5 J1 J5 K1 K3 K5 L2 L4".split()
PAD, PASTE = 0.17, 0.22
balls = sorted(NC + list(SIG) + ["D2", "E3"])
assert len(balls) == len(set(balls)) == 22
xy = lambda b: {"x": COL[int(b[1])], "y": ROW[b[0]]}
pins = [dict(num=b, name=n, type=t, side="left", group=g) for b, (n, t, g) in SIG.items()]
pins += [dict(num="D2", name="VCC", type="power", side="top", group="supply"),
         dict(num="E3", name="GND", type="power", side="bottom", group="gnd")]
pins += [dict(num=b, name="NC", type="passive", side="right", group="nc") for b in NC]
spec = {
 "basename": "MX25R6435FBFIL0",
 "title": "Macronix MX25R6435F (22-ball WLCSP, 0.395 mm height, BF): Altium footprint and schematic symbol",
 "source": "MX25R6435F data sheet PM2138 Rev. 1.6: pin configuration (page 8), ordering information (pages 77-78), package outline (page 84). Body outline 2.0 x 3.5 mm is scaled from the page 84 drawing, NOT a published dimension",
 "date": "2026-12-21",
 "footprint": {
  "name": "MXIC_WLCSP22_3-2-3_P0.4_BF",
  "description": "22-ball WLCSP (3-2-3 array), 0.4 mm pitch, 0.21 mm balls, 0.395 mm max height, 0.17 mm NSMD pads. Body outline 2.0 x 3.5 mm scaled from drawing, confirm with Macronix",
  "body": {"D": 2.0, "E": 3.5, "A": 0.395},
  "mask_expansion": 0.05,
  "pads": [dict(name=b, **xy(b), dx=PAD, dy=PAD, shape="round", paste=False) for b in balls],
  "paste_windows": [dict(**xy(b), dx=PASTE, dy=PASTE) for b in balls],
  "pin1_pad": "B1", "pin1_dot": {"x": -1.45, "y": 1.6, "r": 0.15}},
 "symbol": {
  "name": "MX25R6435FBFIL0",
  "description": "64 Mbit (8M x 8) serial NOR flash, SPI/Quad I/O, 1.65-3.6 V, ultra low power, RESET# option, WLCSP-22",
  "designator": "U?", "pin_pitch_mil": 100, "pin_length_mil": 200, "pins": pins,
  "parameters": {"Manufacturer": "Macronix", "Manufacturer Part Number": "MX25R6435FBFIL0",
   "Package": "22-WLCSP (0.395 mm max height)", "Datasheet": "Macronix MX25R6435F, PM2138, Rev. 1.6"}}}
json.dump(spec, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "MX25R6435FBFIL0_spec.json"), "w"), indent=2)
P = [xy(b) for b in balls]
print("min centre distance", min(((a["x"]-b["x"])**2+(a["y"]-b["y"])**2)**.5 for i,a in enumerate(P) for b in P[:i]))
