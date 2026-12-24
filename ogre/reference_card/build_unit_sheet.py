#!/usr/bin/env python3
"""
Generate a clean, high-legibility 2-up half-letter OGRE Non-OGRE Unit Sheet PDF
(two 5.5" x 8.5" cards side-by-side on one 11" x 8.5" US Letter landscape sheet,
each with a 0.4" margin on all four sides).

Covers all 14 non-OGRE unit types from INVENTORY.md and TO_PRINT.md using
two-color Gold + Gunmetal Gray Blender studio renders, without the CRT so all
14 units fit comfortably on a single half-page.

Usage:
    python3 reference_card/build_unit_sheet.py
"""

import io
import os
from fpdf import FPDF
from PIL import Image

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
THUMB_DIR = os.path.join(REPO_ROOT, "reference_card", "thumbnails_gold")
OUT_PDF = os.path.join(REPO_ROOT, "ogre_unit_sheet.pdf")

FONT_DIR = "/usr/share/fonts/truetype/noto"
DEJAVU_DIR = "/usr/share/fonts/truetype/dejavu"

MM_PER_INCH = 25.4
CARD_MARGIN_MM = 0.4 * MM_PER_INCH  # 10.16 mm (0.4") matching ogre_record_sheets.pdf

# --- Cohesive Charcoal + Crimson palette (matches ogre_record_sheets.pdf) ---
C_CHARCOAL   = (30, 35, 42)
C_SLATE      = (86, 94, 104)
C_INK        = (28, 32, 38)
C_CRIMSON    = (166, 28, 26)
C_CRIMSON_DK = (132, 20, 18)
C_HDR_TINT   = (244, 245, 247)
C_ZEBRA      = (248, 249, 251)
C_RULE       = (214, 219, 226)
C_RULE_GRP   = (146, 154, 165)
C_RULE_DK    = (132, 140, 150)
C_DIVIDER    = (228, 232, 238)
C_WHITE      = (255, 255, 255)

# All 14 non-OGRE units from INVENTORY.md + TO_PRINT.md
# group_break=True draws a slightly bolder rule above the row to separate unit classes.
UNITS = [
    # --- Tanks & Tracked Armor ---
    {
        "thumb": "light_tank.png",
        "name":  "Light Tank",
        "cost":  "0.5 AU",
        "atk":   "2 / 2",
        "atk_sub": "",
        "def":   "D2",
        "def_sub": "",
        "mov":   "M3",
        "notes": "",
        "group_break": False,
    },
    {
        "thumb": "heavy_tank.png",
        "name":  "Heavy Tank",
        "cost":  "1 AU",
        "atk":   "4 / 2",
        "atk_sub": "",
        "def":   "D3",
        "def_sub": "",
        "mov":   "M3",
        "notes": "Ram: 2 OGRE treads.",
        "group_break": False,
    },
    {
        "thumb": "superheavy_tank.png",
        "name":  "Superheavy Tank",
        "cost":  "2 AU",
        "atk":   "6* / 3",
        "atk_sub": "+ 2 AP (1/1)",
        "def":   "D5",
        "def_sub": "",
        "mov":   "M3",
        "notes": "Crosses ridges.\nRams: 1d6 vs Ogre (takes 1-1).\nRammed: 1-1 CRT, 3 treads.",
        "group_break": False,
    },
    {
        "thumb": "missile_tank.png",
        "name":  "Missile Tank",
        "cost":  "1 AU",
        "atk":   "3 / 4",
        "atk_sub": "",
        "def":   "D2",
        "def_sub": "",
        "mov":   "M2",
        "notes": "",
        "group_break": False,
    },
    # --- Ground Effect Vehicles ---
    {
        "thumb": "light_gev.png",
        "name":  "Light GEV",
        "cost":  "0.5 AU",
        "atk":   "1 / 2",
        "atk_sub": "",
        "def":   "D1",
        "def_sub": "",
        "mov":   "M4-3",
        "notes": "",
        "group_break": True,
    },
    {
        "thumb": "gev.png",
        "name":  "GEV",
        "cost":  "1 AU",
        "atk":   "2 / 2",
        "atk_sub": "",
        "def":   "D2",
        "def_sub": "",
        "mov":   "M4-3",
        "notes": "",
        "group_break": False,
    },
    {
        "thumb": "gev_pc.png",
        "name":  "GEV-PC",
        "cost":  "1 AU",
        "atk":   "1 / 2",
        "atk_sub": "",
        "def":   "D2",
        "def_sub": "",
        "mov":   "M3-2",
        "notes": "Carries 3 inf. squads.\n(See riding rules below.)",
        "group_break": False,
    },
    # --- Artillery & Emplacements ---
    {
        "thumb": "howitzer.png",
        "name":  "Howitzer",
        "cost":  "2 AU",
        "atk":   "6 / 8",
        "atk_sub": "",
        "def":   "D1",
        "def_sub": "",
        "mov":   "M0",
        "notes": "Auto-X if rammed.",
        "group_break": True,
    },
    {
        "thumb": "mobile_howitzer.png",
        "name":  "Mobile Howitzer",
        "cost":  "2 AU",
        "atk":   "6 / 6",
        "atk_sub": "",
        "def":   "D2",
        "def_sub": "",
        "mov":   "M1",
        "notes": "If rammed: 2 OGRE treads.",
        "group_break": False,
    },
    {
        "thumb": "lad.png",
        "name":  "Light Art. Drone",
        "cost":  "1 AU",
        "atk":   "2 / 8",
        "atk_sub": "",
        "def":   "D1",
        "def_sub": "",
        "mov":   "M0",
        "notes": "Auto-X if rammed.",
        "group_break": False,
    },
    {
        "thumb": "laser_turret.png",
        "name":  "Laser Turret",
        "cost":  "Scenario",
        "atk":   "2 / 30",
        "atk_sub": "",
        "def":   "20–40",
        "def_sub": "SP (or D1)",
        "mov":   "M0",
        "notes": "LOS: ridges/craters block.\n2/30 if idle; ≤10 SP: no fire.\nOGRE msl: 10+ on 2d6.",
        "group_break": False,
    },
    # --- Infantry & Command Posts ---
    {
        "thumb": "infantry_cube.png",
        "name":  "Infantry",
        "cost":  "3 = 1 AU",
        "atk":   "1 / 1",
        "atk_sub": "",
        "def":   "D1",
        "def_sub": "",
        "mov":   "M2",
        "notes": "ATK/DEF = cubes (3/hex); D = -1.\nCrosses ridges.\nOgre/SHVY w/ AP reduces.",
        "group_break": True,
    },
    {
        "thumb": "command_post.png",
        "name":  "Command Post",
        "cost":  "Scenario",
        "atk":   "—",
        "atk_sub": "",
        "def":   "D0",
        "def_sub": "Hard: D1–3",
        "mov":   "M0",
        "notes": "If rammed: Auto-X, DEF treads.",
        "group_break": False,
    },
    {
        "thumb": "mobile_cp.png",
        "name":  "Mobile CP",
        "cost":  "Scenario",
        "atk":   "—",
        "atk_sub": "",
        "def":   "D0",
        "def_sub": "Hard: D1–3",
        "mov":   "M1",
        "notes": "If rammed: Auto-X, DEF treads.",
        "group_break": False,
    },
]


class OgreUnitSheetPDF(FPDF):
    def __init__(self):
        super().__init__(orientation="L", unit="mm", format="Letter")
        self.set_auto_page_break(False)
        self.set_margins(0, 0, 0)
        self._register_fonts()
        self._thumb_cache = {}

    def _register_fonts(self):
        self.add_font("Noto", "", os.path.join(FONT_DIR, "NotoSans-Regular.ttf"))
        self.add_font("Noto", "B", os.path.join(FONT_DIR, "NotoSans-Bold.ttf"))
        self.add_font("NotoCond", "", os.path.join(FONT_DIR, "NotoSans-Condensed.ttf"))
        self.add_font("NotoCond", "B", os.path.join(FONT_DIR, "NotoSans-CondensedBold.ttf"))
        self.add_font("NotoBlack", "", os.path.join(FONT_DIR, "NotoSans-CondensedBlack.ttf"))
        self.add_font("DejaVuCond", "", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed.ttf"))
        self.add_font("DejaVuCond", "B", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed-Bold.ttf"))
        self.set_fallback_fonts(["DejaVuCond"])

    def _get_cropped_thumb(self, filename):
        if filename not in self._thumb_cache:
            path = os.path.join(THUMB_DIR, filename)
            with Image.open(path) as im:
                im = im.convert("RGBA")
                bbox = im.getbbox()
                if bbox:
                    pad_px = 4
                    x0 = max(0, bbox[0] - pad_px)
                    y0 = max(0, bbox[1] - pad_px)
                    x1 = min(im.width, bbox[2] + pad_px)
                    y1 = min(im.height, bbox[3] + pad_px)
                    im = im.crop((x0, y0, x1, y1))
                buf = io.BytesIO()
                im.save(buf, format="PNG")
                self._thumb_cache[filename] = (buf.getvalue(), im.size)
        return self._thumb_cache[filename]

    def _place_thumb_fit(self, filename, box_x, box_y, box_w, box_h, pad=0.45):
        png_bytes, (iw, ih) = self._get_cropped_thumb(filename)
        avail_w = box_w - 2 * pad
        avail_h = box_h - 2 * pad
        scale = min(avail_w / iw, avail_h / ih)
        dw = iw * scale
        dh = ih * scale
        dx = box_x + (box_w - dw) * 0.5
        dy = box_y + (box_h - dh) * 0.5
        self.image(io.BytesIO(png_bytes), x=dx, y=dy, w=dw, h=dh)

    def _section_bar(self, x, y, w, h, title, right_note=""):
        self.set_fill_color(*C_CHARCOAL)
        self.rect(x, y, w, h, style="F")
        self.set_fill_color(*C_CRIMSON)
        self.rect(x, y, 2.2, h, style="F")

        self.set_text_color(*C_WHITE)
        self.set_font("NotoBlack", "", 9.4)
        self.set_xy(x + 3.6, y + 0.65)
        self.cell(w * 0.55, h - 1.3, title, align="L")

        if right_note:
            self.set_font("NotoCond", "", 7.4)
            self.set_text_color(218, 224, 232)
            self.set_xy(x + w * 0.40, y + 0.65)
            self.cell(w * 0.60 - 2.2, h - 1.3, right_note, align="R")

    def draw_cut_guide(self):
        mid_x = 279.4 / 2.0  # 139.7 mm (exact 5.5")
        self.set_draw_color(178, 184, 192)
        self.set_line_width(0.22)
        dash, gap = 2.5, 2.1
        y = 3.5
        while y < 215.9 - 3.5:
            self.line(mid_x, y, mid_x, min(y + dash, 215.9 - 3.5))
            y += dash + gap

        self.set_draw_color(110, 118, 128)
        self.set_line_width(0.3)
        self.line(mid_x, 0.0, mid_x, 3.0)
        self.line(mid_x, 212.9, mid_x, 215.9)

    def draw_card(self, origin_x):
        """Draw one 5.5\" x 8.5\" portrait card with 0.4\" (10.16 mm) margin on all sides."""
        half_w = 279.4 / 2.0   # 139.7 mm
        sheet_h = 215.9        # 8.5"

        frame_x = origin_x + CARD_MARGIN_MM
        frame_y = CARD_MARGIN_MM
        frame_w = half_w - 2 * CARD_MARGIN_MM    # 119.38 mm (4.70")
        frame_h = sheet_h - 2 * CARD_MARGIN_MM   # 195.58 mm (7.70")

        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.45)
        self.rect(frame_x, frame_y, frame_w, frame_h, style="D")

        pad = 1.0
        cx = frame_x + pad
        cy = frame_y + pad
        cw = frame_w - 2 * pad   # 117.38 mm
        ch = frame_h - 2 * pad   # 193.58 mm

        y = cy

        # 1. Section Header Bar
        sec_h = 5.6
        self._section_bar(cx, y, cw, sec_h, "UNIT REFERENCE", "1 AU = 6 VP  •  Non-OGRE Forces")
        y += sec_h

        # 2. Column Headers
        # Widths sum to 117.38 mm
        col_w = [19.0, 26.2, 15.2, 13.0, 12.2, 31.78]
        col_headers = ["", "UNIT", "ATK / RNG", "DEF", "MOV", "NOTES"]
        col_aligns = ["C", "L", "C", "C", "C", "L"]

        th_h = 4.6
        self.set_fill_color(*C_HDR_TINT)
        self.rect(cx, y, cw, th_h, style="F")
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.26)
        self.line(cx, y + th_h, cx + cw, y + th_h)

        self.set_font("NotoCond", "B", 7.4)
        self.set_text_color(*C_SLATE)
        tx = cx
        for w_i, label, al in zip(col_w, col_headers, col_aligns):
            self.set_xy(tx + (1.1 if al == "L" else 0), y + 0.55)
            self.cell(w_i - (1.1 if al == "L" else 0), th_h - 1.1, label, align=al)
            tx += w_i
        y += th_h

        # 3. 14 Unit Rows + 2-Line Bottom Legend Strip
        foot_h = 8.4
        avail_rows_h = (cy + ch) - y - foot_h
        row_h = avail_rows_h / len(UNITS)  # ~12.50 mm per row

        for idx, u in enumerate(UNITS):
            if idx % 2 == 1:
                self.set_fill_color(*C_ZEBRA)
                self.rect(cx, y, cw, row_h, style="F")

            # Stronger top divider between logical unit groups
            if u["group_break"]:
                self.set_draw_color(*C_RULE_GRP)
                self.set_line_width(0.38)
                self.line(cx, y, cx + cw, y)

            # Bottom hairline
            self.set_draw_color(*C_RULE)
            self.set_line_width(0.18)
            self.line(cx, y + row_h, cx + cw, y + row_h)

            # Subtle vertical stat dividers
            self.set_draw_color(*C_DIVIDER)
            self.set_line_width(0.18)
            vx = cx + col_w[0] + col_w[1]
            for k in range(2, 6):
                self.line(vx, y + 1.4, vx, y + row_h - 1.4)
                vx += col_w[k]

            # Col 0: Crisp Gold+Gray unit thumbnail
            self._place_thumb_fit(u["thumb"], cx + 0.3, y + 0.35, col_w[0] - 0.6, row_h - 0.7, pad=0.35)

            # Col 1: Unit name + cost
            x1 = cx + col_w[0]
            self.set_xy(x1 + 1.1, y + 2.50)
            self.set_font("NotoCond", "B", 9.3)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[1] - 1.5, 4.3, u["name"], align="L")

            self.set_xy(x1 + 1.1, y + 7.10)
            self.set_font("NotoCond", "", 7.3)
            self.set_text_color(*C_SLATE)
            self.cell(col_w[1] - 1.5, 3.6, u["cost"], align="L")

            # Col 2: Attack / Range (with optional sub-line for SHVY 2 AP)
            x2 = x1 + col_w[1]
            if u["atk_sub"]:
                self.set_xy(x2, y + 2.15)
                self.set_font("Noto", "B", 10.6)
                self.set_text_color(*C_CRIMSON_DK)
                self.cell(col_w[2], 4.8, u["atk"], align="C")

                self.set_xy(x2, y + 7.15)
                self.set_font("NotoCond", "B", 6.8)
                self.set_text_color(*C_CRIMSON)
                self.cell(col_w[2], 3.4, u["atk_sub"], align="C")
            else:
                self.set_xy(x2, y + (row_h - 5.2) * 0.5)
                self.set_font("Noto", "B", 11.2)
                self.set_text_color(*C_CRIMSON_DK if u["atk"] != "—" else C_SLATE)
                self.cell(col_w[2], 5.2, u["atk"], align="C")

            # Col 3: Defense (with optional sub-line for Laser SP or Hardened CP)
            x3 = x2 + col_w[2]
            if u["def_sub"]:
                self.set_xy(x3, y + 2.15)
                self.set_font("Noto", "B", 10.0 if len(u["def"]) > 3 else 11.0)
                self.set_text_color(*C_CHARCOAL)
                self.cell(col_w[3], 4.8, u["def"], align="C")

                self.set_xy(x3, y + 7.15)
                self.set_font("NotoCond", "", 6.7)
                self.set_text_color(*C_SLATE)
                self.cell(col_w[3], 3.4, u["def_sub"], align="C")
            else:
                self.set_xy(x3, y + (row_h - 5.2) * 0.5)
                self.set_font("Noto", "B", 11.2)
                self.set_text_color(*C_CHARCOAL)
                self.cell(col_w[3], 5.2, u["def"], align="C")

            # Col 4: Movement
            x4 = x3 + col_w[3]
            self.set_xy(x4, y + (row_h - 5.2) * 0.5)
            self.set_font("Noto", "B", 10.0 if "-" in u["mov"] else 11.0)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[4], 5.2, u["mov"], align="C")

            # Col 5: Concise tabletop notes
            x5 = x4 + col_w[4]
            if u["notes"]:
                lines = u["notes"].split("\n")
                self.set_font("NotoCond", "", 6.75)
                self.set_text_color(*C_INK)
                lh = 3.25 if len(lines) >= 3 else 3.50
                start_y = y + (row_h - len(lines) * lh) * 0.5
                max_w = col_w[5] - 1.6
                for li, line_txt in enumerate(lines):
                    sw = self.get_string_width(line_txt)
                    if sw > max_w:
                        print(f"WARNING: note overflow on {u['name']!r}: {line_txt!r} ({sw:.2f} > {max_w:.2f} mm)")
                    self.set_xy(x5 + 0.9, start_y + li * lh)
                    self.cell(col_w[5] - 1.1, lh, line_txt, align="L")

            y += row_h

        # 4. Crisp 2-Line Legend Footer Strip
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.35)
        self.line(cx, y, cx + cw, y)

        self.set_fill_color(*C_HDR_TINT)
        self.rect(cx, y, cw, foot_h, style="F")

        foot_lines = [
            "6* = one 6/3 or two 3/3  •  GEVs: move, fire, 2nd move (no ram after fire)  •  Standard ram: 1 OGRE tread",
            "GEV-PC Riders: may fire while mounted  •  1 roll hits both (separate odds)  •  Full move to mount; no move on dismount",
        ]
        self.set_font("NotoCond", "B", 6.6)
        self.set_text_color(*C_CHARCOAL)
        f_lh = 3.45
        f_start = y + (foot_h - len(foot_lines) * f_lh) * 0.5
        for fi, fline in enumerate(foot_lines):
            sw = self.get_string_width(fline)
            if sw > cw - 2.0:
                print(f"WARNING: footer overflow line {fi}: ({sw:.2f} > {cw - 2.0:.2f} mm)")
            self.set_xy(cx, f_start + fi * f_lh)
            self.cell(cw, f_lh, fline, align="C")


def main():
    pdf = OgreUnitSheetPDF()
    pdf.set_title("OGRE Non-OGRE Unit Sheet (2-Up Half-Letter)")
    pdf.set_creator("build_unit_sheet.py (fpdf2)")
    pdf.add_page()

    pdf.draw_card(0.0)
    pdf.draw_card(279.4 / 2.0)
    pdf.draw_cut_guide()

    pdf.output(OUT_PDF)
    print(f"Wrote {OUT_PDF}")


if __name__ == "__main__":
    main()
