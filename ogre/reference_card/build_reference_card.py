#!/usr/bin/env python3
"""
Generate a clean, uncluttered 2-up half-letter OGRE Reference Card PDF
(two 5.5" x 8.5" cards side-by-side on one 11" x 8.5" US Letter landscape sheet,
each with a 0.4" margin on all four sides).

Contains the Defender Unit Stats table (with red defender & copper CP Blender
renders) and the official Combat Results Table (including an armor Ram column).

Usage:
    python3 reference_card/build_reference_card.py
"""

import os
from fpdf import FPDF
from PIL import Image

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
THUMB_DIR = os.path.join(REPO_ROOT, "reference_card", "thumbnails")
OUT_PDF = os.path.join(REPO_ROOT, "ogre_reference_card.pdf")

FONT_DIR = "/usr/share/fonts/truetype/noto"
DEJAVU_DIR = "/usr/share/fonts/truetype/dejavu"

MM_PER_INCH = 25.4
CARD_MARGIN_MM = 0.4 * MM_PER_INCH  # 10.16 mm (0.4") on all four sides of each half-sheet card

# --- Clean Charcoal + Crimson palette ---
C_CHARCOAL   = (30, 35, 42)
C_SLATE      = (86, 94, 104)
C_INK        = (28, 32, 38)
C_CRIMSON    = (166, 28, 26)
C_CRIMSON_DK = (132, 20, 18)
C_RAM_HDR    = (64, 72, 82)
C_HDR_TINT   = (244, 245, 247)
C_ZEBRA      = (249, 250, 251)
C_RULE       = (208, 213, 220)
C_RULE_DK    = (140, 148, 158)
C_WHITE      = (255, 255, 255)

# Official CRT colors (high-contrast in color and grayscale)
CRT_STYLE = {
    "NE": ((24, 108, 42),  (236, 247, 238)),
    "D":  ((176, 90, 0),   (254, 244, 224)),
    "X":  ((176, 22, 22),  (253, 234, 234)),
}

UNITS = [
    {
        "thumb": "heavy_tank.png",
        "name":  "Heavy Tank",
        "cost":  "1 AU",
        "atk":   "4 / 2",
        "def":   "D3",
        "mov":   "M3",
        "notes": "Ram costs 2 OGRE\ntreads instead of 1.",
    },
    {
        "thumb": "missile_tank.png",
        "name":  "Missile Tank",
        "cost":  "1 AU",
        "atk":   "3 / 4",
        "def":   "D2",
        "mov":   "M2",
        "notes": "",
    },
    {
        "thumb": "gev.png",
        "name":  "GEV",
        "cost":  "1 AU",
        "atk":   "2 / 2",
        "def":   "D2",
        "mov":   "M4-3",
        "notes": "Moves 4, fires,\nthen moves 3.\nNo ram after fire.",
    },
    {
        "thumb": "howitzer.png",
        "name":  "Howitzer",
        "cost":  "2 AU",
        "atk":   "6 / 8",
        "def":   "D1",
        "mov":   "M0",
        "notes": "Auto-X if rammed.",
    },
    {
        "thumb": "infantry_bot.png",
        "name":  "Infantry",
        "cost":  "3 = 1 AU",
        "atk":   "1 / 1",
        "def":   "D1",
        "mov":   "M2",
        "notes": "Reduced instead of\nbeing rammed.",
    },
]

# CRT: 5 combat odds columns + armor Ram column (Rule 6.02: 1-3 = D, 4-6 = X)
# + Ogre Tread column (Rule 7.13.2: 1-4 = NE, 5-6 = X)
CRT_ODDS = ["1-2", "1-1", "2-1", "3-1", "4-1"]
CRT_ROWS = [
    ("1", ["NE", "NE", "NE", "D",  "D"], "D", "NE"),
    ("2", ["NE", "NE", "D",  "D",  "X"], "D", "NE"),
    ("3", ["NE", "D",  "D",  "X",  "X"], "D", "NE"),
    ("4", ["NE", "D",  "X",  "X",  "X"], "X", "NE"),
    ("5", ["D",  "X",  "X",  "X",  "X"], "X", "X"),
    ("6", ["X",  "X",  "X",  "X",  "X"], "X", "X"),
]


class OgreReferencePDF(FPDF):
    def __init__(self):
        super().__init__(orientation="L", unit="mm", format="Letter")
        self.set_auto_page_break(False)
        self.set_margins(0, 0, 0)
        self._register_fonts()
        self._thumb_sizes = {}

    def _register_fonts(self):
        self.add_font("Noto", "", os.path.join(FONT_DIR, "NotoSans-Regular.ttf"))
        self.add_font("Noto", "B", os.path.join(FONT_DIR, "NotoSans-Bold.ttf"))
        self.add_font("NotoCond", "", os.path.join(FONT_DIR, "NotoSans-Condensed.ttf"))
        self.add_font("NotoCond", "B", os.path.join(FONT_DIR, "NotoSans-CondensedBold.ttf"))
        self.add_font("NotoBlack", "", os.path.join(FONT_DIR, "NotoSans-CondensedBlack.ttf"))
        self.add_font("DejaVuCond", "", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed.ttf"))
        self.add_font("DejaVuCond", "B", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed-Bold.ttf"))
        self.set_fallback_fonts(["DejaVuCond"])

    def _place_thumb_fit(self, filename, box_x, box_y, box_w, box_h, pad=0.6):
        path = os.path.join(THUMB_DIR, filename)
        if filename not in self._thumb_sizes:
            with Image.open(path) as im:
                self._thumb_sizes[filename] = im.size
        iw, ih = self._thumb_sizes[filename]
        avail_w = box_w - 2 * pad
        avail_h = box_h - 2 * pad
        scale = min(avail_w / iw, avail_h / ih)
        dw = iw * scale
        dh = ih * scale
        dx = box_x + (box_w - dw) * 0.5
        dy = box_y + (box_h - dh) * 0.5
        self.image(path, x=dx, y=dy, w=dw, h=dh)

    def _section_bar(self, x, y, w, h, title, right_note=""):
        self.set_fill_color(*C_CHARCOAL)
        self.rect(x, y, w, h, style="F")
        self.set_fill_color(*C_CRIMSON)
        self.rect(x, y, 2.2, h, style="F")

        self.set_text_color(*C_WHITE)
        self.set_font("NotoBlack", "", 9.6)
        self.set_xy(x + 3.6, y + 0.7)
        self.cell(w * 0.55, h - 1.4, title, align="L")

        if right_note:
            self.set_font("NotoCond", "", 7.6)
            self.set_text_color(218, 224, 232)
            self.set_xy(x + w * 0.42, y + 0.7)
            self.cell(w * 0.58 - 2.2, h - 1.4, right_note, align="R")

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

        # Outer border sits at exact 0.4" (10.16 mm) margin from all four edges of the half-sheet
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

        # =====================================================================
        # 1. UNIT STATS TABLE (123.1 mm)
        # =====================================================================
        sec1_h = 6.0
        self._section_bar(cx, y, cw, sec1_h, "UNITS")
        y += sec1_h

        # Column widths summing to 117.38 mm
        col_w = [24.0, 26.5, 17.0, 12.5, 14.5, 22.88]
        col_headers = ["", "UNIT", "ATK / RNG", "DEF", "MOV", "NOTES"]
        col_aligns = ["C", "L", "C", "C", "C", "L"]

        th_h = 5.5
        self.set_fill_color(*C_HDR_TINT)
        self.rect(cx, y, cw, th_h, style="F")
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.26)
        self.line(cx, y + th_h, cx + cw, y + th_h)

        self.set_font("NotoCond", "B", 7.8)
        self.set_text_color(*C_SLATE)
        tx = cx
        for w_i, label, al in zip(col_w, col_headers, col_aligns):
            self.set_xy(tx + (1.2 if al == "L" else 0), y + 0.75)
            self.cell(w_i - (1.2 if al == "L" else 0), th_h - 1.5, label, align=al)
            tx += w_i
        y += th_h

        row_h = 21.4
        for idx, u in enumerate(UNITS):
            if idx % 2 == 1:
                self.set_fill_color(*C_ZEBRA)
                self.rect(cx, y, cw, row_h, style="F")

            self.set_draw_color(*C_RULE)
            self.set_line_width(0.2)
            self.line(cx, y + row_h, cx + cw, y + row_h)

            # Subtle vertical stat dividers
            self.set_draw_color(228, 232, 238)
            vx = cx + col_w[0] + col_w[1]
            for k in range(2, 6):
                self.line(vx, y + 2.0, vx, y + row_h - 2.0)
                vx += col_w[k]

            # Col 0: Crisp unit render
            self._place_thumb_fit(u["thumb"], cx + 0.5, y + 0.7, col_w[0] - 1.0, row_h - 1.4, pad=0.5)

            # Col 1: Unit name + cost
            x1 = cx + col_w[0]
            self.set_xy(x1 + 1.3, y + 5.4)
            self.set_font("Noto", "B", 10.2)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[1] - 1.6, 5.2, u["name"], align="L")

            self.set_xy(x1 + 1.3, y + 11.1)
            self.set_font("NotoCond", "", 8.0)
            self.set_text_color(*C_SLATE)
            self.cell(col_w[1] - 1.6, 4.2, u["cost"], align="L")

            # Col 2: Attack / Range (large, bold, ultra-legible)
            x2 = x1 + col_w[1]
            self.set_xy(x2, y + 7.2)
            self.set_font("Noto", "B", 13.5)
            self.set_text_color(*C_CRIMSON_DK)
            self.cell(col_w[2], 7.0, u["atk"], align="C")

            # Col 3: Defense
            x3 = x2 + col_w[2]
            self.set_xy(x3, y + 7.2)
            self.set_font("Noto", "B", 13.5)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[3], 7.0, u["def"], align="C")

            # Col 4: Movement
            x4 = x3 + col_w[3]
            self.set_xy(x4, y + 7.2)
            self.set_font("Noto", "B", 12.6)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[4], 7.0, u["mov"], align="C")

            # Col 5: Minimal notes (only where needed)
            x5 = x4 + col_w[4]
            if u["notes"]:
                lines = u["notes"].split("\n")
                self.set_font("NotoCond", "", 7.4)
                self.set_text_color(*C_INK)
                lh = 4.0 if len(lines) >= 3 else 4.3
                start_y = y + (row_h - len(lines) * lh) * 0.5
                for li, line_txt in enumerate(lines):
                    self.set_xy(x5 + 1.1, start_y + li * lh)
                    self.cell(col_w[5] - 1.3, lh, line_txt, align="L")

            y += row_h

        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.35)
        self.line(cx, y, cx + cw, y)

        y += 5.5

        # =====================================================================
        # 2. COMBAT RESULTS TABLE + RAM & TREAD COLUMNS
        # =====================================================================
        sec2_h = 6.0
        self._section_bar(cx, y, cw, sec2_h, "COMBAT RESULTS TABLE", "Odds round down to defender")
        y += sec2_h

        crt_h = cy + ch - y  # fills exact remaining height cleanly (~59.28 mm)
        c_roll_w = 12.58
        c_odd_w = 14.60       # 5 columns = 73.00 mm
        c_ram_w = 15.90
        c_tread_w = cw - c_roll_w - 5 * c_odd_w - c_ram_w  # 15.90 mm
        ram_x = cx + c_roll_w + 5 * c_odd_w
        tread_x = ram_x + c_ram_w

        c_hdr_h = 8.0
        c_foot_h = 6.38
        c_row_h = (crt_h - c_hdr_h - c_foot_h) / 6.0  # 8.20 mm each

        # CRT column headers (odds in dark crimson, RAM & TREAD in charcoal-slate)
        self.set_fill_color(*C_CRIMSON_DK)
        self.rect(cx, y, ram_x - cx, c_hdr_h, style="F")
        self.set_fill_color(*C_RAM_HDR)
        self.rect(ram_x, y, c_ram_w + c_tread_w, c_hdr_h, style="F")

        self.set_font("NotoBlack", "", 10.6)
        self.set_text_color(*C_WHITE)
        self.set_xy(cx, y + 1.15)
        self.cell(c_roll_w, c_hdr_h - 2.3, "DIE", align="C")
        for i, odd in enumerate(CRT_ODDS):
            self.set_xy(cx + c_roll_w + i * c_odd_w, y + 1.15)
            self.cell(c_odd_w, c_hdr_h - 2.3, odd, align="C")
        self.set_xy(ram_x, y + 1.15)
        self.cell(c_ram_w, c_hdr_h - 2.3, "RAM", align="C")
        self.set_xy(tread_x, y + 1.15)
        self.cell(c_tread_w, c_hdr_h - 2.3, "TREAD", align="C")

        # Die Roll rows 1-6
        ry = y + c_hdr_h
        for roll_str, results, ram_res, tread_res in CRT_ROWS:
            self.set_fill_color(*C_CRIMSON)
            self.rect(cx, ry, c_roll_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 13.0)
            self.set_text_color(*C_WHITE)
            self.set_xy(cx, ry + 0.9)
            self.cell(c_roll_w, c_row_h - 1.8, roll_str, align="C")

            # Combat odds cells
            for i, res in enumerate(results):
                fg, bg = CRT_STYLE[res]
                rx = cx + c_roll_w + i * c_odd_w
                self.set_fill_color(*bg)
                self.rect(rx, ry, c_odd_w, c_row_h, style="F")
                self.set_font("NotoBlack", "", 12.6)
                self.set_text_color(*fg)
                self.set_xy(rx, ry + 0.9)
                self.cell(c_odd_w, c_row_h - 1.8, res, align="C")

            # Armor Ram result cell
            fg, bg = CRT_STYLE[ram_res]
            self.set_fill_color(*bg)
            self.rect(ram_x, ry, c_ram_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 12.6)
            self.set_text_color(*fg)
            self.set_xy(ram_x, ry + 0.9)
            self.cell(c_ram_w, c_row_h - 1.8, ram_res, align="C")

            # Ogre Tread result cell
            fg, bg = CRT_STYLE[tread_res]
            self.set_fill_color(*bg)
            self.rect(tread_x, ry, c_tread_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 12.6)
            self.set_text_color(*fg)
            self.set_xy(tread_x, ry + 0.9)
            self.cell(c_tread_w, c_row_h - 1.8, tread_res, align="C")

            self.set_draw_color(214, 219, 226)
            self.set_line_width(0.2)
            self.line(cx, ry + c_row_h, cx + cw, ry + c_row_h)
            ry += c_row_h

        # Vertical grid lines between odds columns and between RAM & TREAD
        self.set_draw_color(214, 219, 226)
        self.set_line_width(0.2)
        for i in range(5):
            vx = cx + c_roll_w + i * c_odd_w
            self.line(vx, y + c_hdr_h, vx, ry)
        self.line(tread_x, y + c_hdr_h, tread_x, ry)

        # Distinct separator line between 4-1 odds and RAM/TREAD columns
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.55)
        self.line(ram_x, y, ram_x, ry)

        # Auto-NE / Auto-X footer strip
        self.set_fill_color(*C_HDR_TINT)
        self.rect(cx, ry, cw, c_foot_h, style="F")
        self.set_xy(cx, ry + 1.0)
        self.set_font("NotoCond", "B", 8.2)
        self.set_text_color(*C_CHARCOAL)
        self.cell(cw, c_foot_h - 2.0, "Worse than 1-2 = Auto NE     •     5-1 or better = Auto X", align="C")

        # Border around CRT
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.38)
        self.rect(cx, y, cw, crt_h, style="D")


def main():
    pdf = OgreReferencePDF()
    pdf.set_title("OGRE Unit & Combat Reference Card (2-Up Half-Letter)")
    pdf.set_creator("build_reference_card.py (fpdf2)")
    pdf.add_page()

    pdf.draw_card(0.0)
    pdf.draw_card(279.4 / 2.0)
    pdf.draw_cut_guide()

    pdf.output(OUT_PDF)
    print(f"Wrote {OUT_PDF}")


if __name__ == "__main__":
    main()
