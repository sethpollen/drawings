#!/usr/bin/env python3
"""
Generate a print-ready 2-up half-letter OGRE Quick Reference Card PDF
(two 5.5" x 8.5" cards side-by-side on one 11" x 8.5" US Letter landscape sheet).

Uses Blender-rendered unit thumbnails from reference_card/thumbnails/*.png
and official 6th Edition stats & Combat Results Table.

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

# --- Color Palette (OGRE 6th Edition inspired, crisp on white paper & grayscale) ---
C_CHARCOAL   = (30, 36, 43)      # Primary dark header / frame
C_SLATE      = (64, 74, 86)      # Subtitles / muted dark text
C_INK        = (24, 28, 34)      # Body text
C_CRIMSON    = (162, 28, 26)     # OGRE / Combine red
C_CRIMSON_DK = (128, 20, 18)     # Darker crimson
C_CRIMSON_BG = (253, 243, 242)   # Soft crimson card tint
C_BLUE       = (30, 75, 133)     # Defender / Paneurope blue
C_BLUE_BG    = (240, 245, 251)   # Soft table header / zebra tint
C_ZEBRA      = (247, 249, 252)   # Subtle alternating row fill
C_AMBER      = (224, 152, 24)    # Accent gold / Yellow status disk
C_AMBER_BD   = (176, 112, 8)     # Yellow disk border
C_RULE       = (196, 204, 214)   # Crisp light divider lines
C_RULE_DK    = (130, 140, 152)   # Medium border lines
C_WHITE      = (255, 255, 255)

# CRT result colors (matching OGRE 6th Ed. Designer's Edition p. 24)
CRT_STYLE = {
    "NE": ((24, 108, 42),  (236, 247, 238)),   # Forest green on pale mint
    "D":  ((176, 90, 0),   (254, 244, 224)),   # Dark amber on pale cream
    "X":  ((176, 22, 22),  (253, 234, 234)),   # Bold crimson on pale rose
}

# Defender units (original OGRE models present in stl/)
DEFENDER_UNITS = [
    {
        "thumb": "heavy_tank.png",
        "name":  "Heavy Tank",
        "tag":   "HVY • 1 AU",
        "atk":   "4 / 2",
        "def":   "D3",
        "mov":   "M3",
        "notes": "Main battle tank; carries 1 INF squad.\nRams Ogre = 2 treads.",
    },
    {
        "thumb": "missile_tank.png",
        "name":  "Missile Tank",
        "tag":   "MSL • 1 AU",
        "atk":   "3 / 4",
        "def":   "D2",
        "mov":   "M2",
        "notes": "Long-range missile support.\nRams Ogre = 1 tread.",
    },
    {
        "thumb": "gev.png",
        "name":  "GEV",
        "tag":   "GEV • 1 AU",
        "atk":   "2 / 2",
        "def":   "D2",
        "mov":   "M4-3",
        "notes": "Moves 4, fires, then moves 3 more.\nCrosses water; rams Ogre = 1 tread.",
    },
    {
        "thumb": "howitzer.png",
        "name":  "Howitzer",
        "tag":   "HWZ • 2 AU",
        "atk":   "6 / 8",
        "def":   "D1",
        "mov":   "M0",
        "notes": "Costs 2 AU. Immobile heavy gun;\nauto-destroyed if rammed.",
    },
    {
        "thumb": "infantry_bot.png",
        "name":  "Infantry",
        "tag":   "INF • 3 = 1 AU",
        "atk":   "1 / 1",
        "def":   "D1",
        "mov":   "M2",
        "notes": "Per squad/bot (stack ≤3 → 3/1, D3).\nD = -1 bot. Crosses ridges; no ram.",
    },
    {
        "thumb": "command_post.png",
        "name":  "Command Post",
        "tag":   "CP • Target",
        "atk":   "—",
        "def":   "D0",
        "mov":   "M0",
        "notes": "Defense objective; destroyed by any\nhit. Costs Ogre 0 treads to ram.",
    },
]

# OGRE Mark III & Mark V specs (official 6th Edition record sheets, pp. 8 & 17)
OGRE_COMPONENTS = [
    ("Main Battery (MB)",   "4 / 3", "D4",   "1",  "2",  "Heavy railgun"),
    ("Secondary Bat. (2B)", "3 / 2", "D3",   "4",  "6",  "Light railgun"),
    ("Missiles (M)",        "6 / 5", "D3",   "2",  "6",  "1-shot each"),
    ("Antipersonnel (AP)",  "1 / 1", "D1",   "8",  "12", "INF & D0 only"),
    ("Treads (Move 3→0)",   "—",     "1-1*", "45", "60", "-1 M per 15 / 20"),
]

# Official Combat Results Table (OGRE 6th Edition, pp. 16 & 24)
CRT_ODDS = ["1-2", "1-1", "2-1", "3-1", "4-1"]
CRT_ROWS = [
    ("1", ["NE", "NE", "NE", "D",  "D"]),
    ("2", ["NE", "NE", "D",  "D",  "X"]),
    ("3", ["NE", "D",  "D",  "X",  "X"]),
    ("4", ["NE", "D",  "X",  "X",  "X"]),
    ("5", ["D",  "X",  "X",  "X",  "X"]),
    ("6", ["X",  "X",  "X",  "X",  "X"]),
]


class OgreReferencePDF(FPDF):
    def __init__(self):
        # US Letter Landscape: 279.4 mm x 215.9 mm (11" x 8.5")
        super().__init__(orientation="L", unit="mm", format="Letter")
        self.set_auto_page_break(False)
        self.set_margins(0, 0, 0)
        self._register_fonts()
        self._thumb_sizes = {}

    def _register_fonts(self):
        self.add_font("Noto", "", os.path.join(FONT_DIR, "NotoSans-Regular.ttf"))
        self.add_font("Noto", "B", os.path.join(FONT_DIR, "NotoSans-Bold.ttf"))
        self.add_font("Noto", "I", os.path.join(FONT_DIR, "NotoSans-Italic.ttf"))
        self.add_font("NotoSemi", "", os.path.join(FONT_DIR, "NotoSans-SemiBold.ttf"))
        self.add_font("NotoCond", "", os.path.join(FONT_DIR, "NotoSans-Condensed.ttf"))
        self.add_font("NotoCond", "B", os.path.join(FONT_DIR, "NotoSans-CondensedBold.ttf"))
        self.add_font("NotoBlack", "", os.path.join(FONT_DIR, "NotoSans-CondensedBlack.ttf"))
        # Fallback font for arrows & math glyphs (→, ≤, ≥)
        self.add_font("DejaVuCond", "", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed.ttf"))
        self.add_font("DejaVuCond", "B", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed-Bold.ttf"))
        self.set_fallback_fonts(["DejaVuCond"])

    def _place_thumb_fit(self, filename, box_x, box_y, box_w, box_h, pad=0.7):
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

    def _section_bar(self, x, y, w, h, title, right_note, bg_color):
        self.set_fill_color(*bg_color)
        self.rect(x, y, w, h, style="F")
        # Left amber accent notch
        self.set_fill_color(*C_AMBER)
        self.rect(x, y, 1.5, h, style="F")

        self.set_text_color(*C_WHITE)
        self.set_font("NotoBlack", "", 8.2)
        self.set_xy(x + 3.0, y + 0.55)
        self.cell(w * 0.52, h - 1.1, title, align="L")

        if right_note:
            self.set_font("NotoCond", "", 6.8)
            self.set_text_color(228, 234, 242)
            self.set_xy(x + w * 0.42, y + 0.55)
            self.cell(w * 0.58 - 2.0, h - 1.1, right_note, align="R")

    def draw_cut_guide(self):
        mid_x = 279.4 / 2.0  # 139.7 mm (exact 5.5")
        self.set_draw_color(175, 182, 190)
        self.set_line_width(0.22)
        dash = 2.4
        gap = 2.0
        y = 3.5
        while y < 215.9 - 3.5:
            y2 = min(y + dash, 215.9 - 3.5)
            self.line(mid_x, y, mid_x, y2)
            y += dash + gap

        # Small crop ticks at top & bottom edges
        self.set_draw_color(110, 118, 128)
        self.set_line_width(0.3)
        self.line(mid_x, 0.0, mid_x, 3.0)
        self.line(mid_x, 212.9, mid_x, 215.9)

    def draw_card(self, origin_x):
        """Draw one complete 5.5\" x 8.5\" portrait reference card starting at origin_x."""
        half_w = 279.4 / 2.0   # 139.7 mm
        sheet_h = 215.9        # 8.5"
        margin_x = 6.6         # ~0.26"
        margin_y = 6.4         # ~0.25"

        cx = origin_x + margin_x
        cy = margin_y
        cw = half_w - 2 * margin_x     # 126.5 mm
        ch = sheet_h - 2 * margin_y    # 203.1 mm

        # Outer tactical card border
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.45)
        self.rect(cx - 1.0, cy - 1.0, cw + 2.0, ch + 2.0, style="D")

        y = cy

        # =====================================================================
        # 1. HEADER BANNER (10.8 mm)
        # =====================================================================
        hdr_h = 10.8
        self.set_fill_color(*C_CHARCOAL)
        self.rect(cx, y, cw, hdr_h, style="F")
        # Crimson left stripe & thin bottom accent rule
        self.set_fill_color(*C_CRIMSON)
        self.rect(cx, y, 2.6, hdr_h, style="F")
        self.set_fill_color(*C_AMBER)
        self.rect(cx, y + hdr_h - 0.85, cw, 0.85, style="F")

        # Title
        self.set_xy(cx + 4.5, y + 1.2)
        self.set_font("NotoBlack", "", 15.5)
        self.set_text_color(*C_WHITE)
        self.cell(18.5, 7.6, "OGRE", align="L")

        self.set_xy(cx + 23.0, y + 2.3)
        self.set_font("NotoCond", "B", 10.5)
        self.set_text_color(246, 184, 58)
        self.cell(48.0, 5.8, "QUICK REFERENCE CARD", align="L")

        self.set_xy(cx + 70.0, y + 2.0)
        self.set_font("NotoCond", "", 7.2)
        self.set_text_color(205, 213, 222)
        self.cell(cw - 72.0, 3.3, "6TH EDITION RULES", align="R")
        self.set_xy(cx + 70.0, y + 5.2)
        self.set_font("NotoCond", "B", 7.0)
        self.set_text_color(235, 240, 246)
        self.cell(cw - 72.0, 3.3, "ORIGINAL UNITS  •  3D TABLETOP", align="R")

        y += hdr_h + 2.2

        # =====================================================================
        # 2. DEFENDER UNITS TABLE (84.6 mm)
        # =====================================================================
        sec1_h = 5.0
        self._section_bar(cx, y, cw, sec1_h, "DEFENDER UNITS", "Attack / Range   •   Defense   •   Movement", C_BLUE)
        y += sec1_h

        # Column widths summing to 126.5 mm
        col_w = [19.5, 24.5, 14.0, 10.5, 12.5, 45.5]
        col_headers = ["MODEL", "UNIT", "ATK/RNG", "DEF", "MOV", "SPECIAL / NOTES"]
        col_aligns = ["C", "L", "C", "C", "C", "L"]

        th_h = 4.6
        self.set_fill_color(*C_BLUE_BG)
        self.rect(cx, y, cw, th_h, style="F")
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.25)
        self.line(cx, y + th_h, cx + cw, y + th_h)

        self.set_font("NotoCond", "B", 6.8)
        self.set_text_color(*C_BLUE)
        tx = cx
        for w_i, label, al in zip(col_w, col_headers, col_aligns):
            self.set_xy(tx + (1.2 if al == "L" else 0), y + 0.5)
            self.cell(w_i - (1.2 if al == "L" else 0), th_h - 1.0, label, align=al)
            tx += w_i
        y += th_h

        row_h = 12.1
        for idx, u in enumerate(DEFENDER_UNITS):
            if idx % 2 == 1:
                self.set_fill_color(*C_ZEBRA)
                self.rect(cx, y, cw, row_h, style="F")

            # Bottom row separator
            self.set_draw_color(*C_RULE)
            self.set_line_width(0.18)
            self.line(cx, y + row_h, cx + cw, y + row_h)

            # Vertical subtle dividers between stat columns
            self.set_draw_color(222, 228, 235)
            vx = cx + col_w[0] + col_w[1]
            for k in range(2, 6):
                self.line(vx, y + 1.0, vx, y + row_h - 1.0)
                vx += col_w[k]

            # Col 0: Miniature render
            self._place_thumb_fit(u["thumb"], cx + 0.5, y + 0.3, col_w[0] - 1.0, row_h - 0.6, pad=0.45)

            # Col 1: Unit name + tag
            x1 = cx + col_w[0]
            self.set_xy(x1 + 1.2, y + 2.3)
            self.set_font("Noto", "B", 8.1)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[1] - 1.5, 4.0, u["name"], align="L")

            self.set_xy(x1 + 1.2, y + 6.5)
            self.set_font("NotoCond", "", 6.7)
            self.set_text_color(*C_SLATE)
            self.cell(col_w[1] - 1.5, 3.4, u["tag"], align="L")

            # Col 2: Attack / Range
            x2 = x1 + col_w[1]
            self.set_xy(x2, y + 3.4)
            self.set_font("Noto", "B", 9.0)
            self.set_text_color(*C_CRIMSON_DK if u["atk"] != "—" else C_SLATE)
            self.cell(col_w[2], 5.4, u["atk"], align="C")

            # Col 3: Defense
            x3 = x2 + col_w[2]
            self.set_xy(x3, y + 3.4)
            self.set_font("Noto", "B", 9.0)
            self.set_text_color(*C_BLUE)
            self.cell(col_w[3], 5.4, u["def"], align="C")

            # Col 4: Movement
            x4 = x3 + col_w[3]
            self.set_xy(x4, y + 3.4)
            self.set_font("Noto", "B", 8.8)
            self.set_text_color(*C_CHARCOAL)
            self.cell(col_w[4], 5.4, u["mov"], align="C")

            # Col 5: Notes (2 crisp lines)
            x5 = x4 + col_w[4]
            lines = u["notes"].split("\n")
            self.set_font("NotoCond", "", 6.9)
            self.set_text_color(*C_INK)
            self.set_xy(x5 + 1.4, y + 2.4)
            self.cell(col_w[5] - 1.8, 3.6, lines[0], align="L")
            if len(lines) > 1:
                self.set_xy(x5 + 1.4, y + 6.3)
                self.cell(col_w[5] - 1.8, 3.6, lines[1], align="L")

            y += row_h

        # Crisp closing line of Defender table
        self.set_draw_color(*C_BLUE)
        self.set_line_width(0.35)
        self.line(cx, y, cx + cw, y)

        y += 2.4

        # =====================================================================
        # 3. THE OGRE — MARK III & MARK V (40.8 mm)
        # =====================================================================
        sec2_h = 5.0
        self._section_bar(
            cx, y, cw, sec2_h,
            "THE OGRE  (MARK III & MARK V)",
            "Ignores D results  •  Needs X to destroy  •  Crosses ridges",
            C_CRIMSON,
        )
        y += sec2_h

        ogre_box_h = 35.6
        # Left portrait panel for OGRE miniature
        ogre_pic_w = 24.5
        self.set_fill_color(*C_CRIMSON_BG)
        self.rect(cx, y, ogre_pic_w, ogre_box_h, style="F")
        self._place_thumb_fit("ogre.png", cx + 0.6, y + 0.8, ogre_pic_w - 1.2, 24.5, pad=0.4)

        self.set_xy(cx, y + 25.3)
        self.set_font("NotoBlack", "", 7.3)
        self.set_text_color(*C_CRIMSON_DK)
        self.cell(ogre_pic_w, 3.4, "OGRE MECH", align="C")
        self.set_xy(cx, y + 28.6)
        self.set_font("NotoCond", "", 6.2)
        self.set_text_color(*C_SLATE)
        self.cell(ogre_pic_w, 3.0, "Mk III: 17 AU (Sz 7)", align="C")
        self.set_xy(cx, y + 31.5)
        self.cell(ogre_pic_w, 3.0, "Mk V: 25 AU (Sz 8)", align="C")

        # Right table for OGRE weapons & treads (102.0 mm)
        ox = cx + ogre_pic_w
        ow = cw - ogre_pic_w
        ocol = [31.5, 13.5, 10.5, 11.5, 11.5, 23.5]  # sum = 102.0
        oheaders = ["COMPONENT", "ATK/RNG", "DEF", "MK III", "MK V", "NOTES"]
        oaligns = ["L", "C", "C", "C", "C", "L"]

        oh_h = 4.4
        self.set_fill_color(248, 232, 230)
        self.rect(ox, y, ow, oh_h, style="F")
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.22)
        self.line(ox, y + oh_h, ox + ow, y + oh_h)

        self.set_font("NotoCond", "B", 6.6)
        self.set_text_color(*C_CRIMSON_DK)
        tx = ox
        for w_i, lbl, al in zip(ocol, oheaders, oaligns):
            self.set_xy(tx + (1.2 if al == "L" else 0), y + 0.45)
            self.cell(w_i - (1.2 if al == "L" else 0), oh_h - 0.9, lbl, align=al)
            tx += w_i

        oy = y + oh_h
        orow_h = 4.95
        for idx, (comp, atk, dfn, mk3, mk5, note) in enumerate(OGRE_COMPONENTS):
            if idx % 2 == 1:
                self.set_fill_color(252, 248, 248)
                self.rect(ox, oy, ow, orow_h, style="F")
            self.set_draw_color(*C_RULE)
            self.set_line_width(0.15)
            self.line(ox, oy + orow_h, ox + ow, oy + orow_h)

            tx = ox
            # Component
            self.set_xy(tx + 1.2, oy + 0.55)
            self.set_font("Noto", "B", 6.9)
            self.set_text_color(*C_CHARCOAL)
            self.cell(ocol[0] - 1.2, orow_h - 1.1, comp, align="L")
            tx += ocol[0]

            # Atk/Rng
            self.set_xy(tx, oy + 0.55)
            self.set_font("Noto", "B", 7.4)
            self.set_text_color(*C_CRIMSON_DK if atk != "—" else C_SLATE)
            self.cell(ocol[1], orow_h - 1.1, atk, align="C")
            tx += ocol[1]

            # Def
            self.set_xy(tx, oy + 0.55)
            self.set_font("Noto", "B", 7.3)
            self.set_text_color(*C_BLUE)
            self.cell(ocol[2], orow_h - 1.1, dfn, align="C")
            tx += ocol[2]

            # Mk III
            self.set_xy(tx, oy + 0.55)
            self.set_font("Noto", "B", 7.6)
            self.set_text_color(*C_CHARCOAL)
            self.cell(ocol[3], orow_h - 1.1, mk3, align="C")
            tx += ocol[3]

            # Mk V
            self.set_xy(tx, oy + 0.55)
            self.set_font("Noto", "B", 7.6)
            self.set_text_color(*C_CRIMSON)
            self.cell(ocol[4], orow_h - 1.1, mk5, align="C")
            tx += ocol[4]

            # Note
            self.set_xy(tx + 1.0, oy + 0.55)
            self.set_font("NotoCond", "", 6.5)
            self.set_text_color(*C_SLATE)
            self.cell(ocol[5] - 1.2, orow_h - 1.1, note, align="L")

            oy += orow_h

        # OGRE tread rule footer strip
        foot_h = ogre_box_h - (oh_h + len(OGRE_COMPONENTS) * orow_h)
        self.set_fill_color(246, 242, 240)
        self.rect(ox, oy, ow, foot_h, style="F")
        self.set_xy(ox + 1.3, oy + 0.65)
        self.set_font("NotoCond", "", 6.25)
        self.set_text_color(*C_INK)
        self.multi_cell(
            ow - 2.2, 2.7,
            "*Treads: single-unit attacks only at 1-1 (5–6 = X; lose Atk treads; ≤3 INF in one hex may combine).\n"
            "Move drops at Mk III: 30 / 15 / 0 treads left  •  Mk V: 40 / 20 / 0 treads left.",
        )

        # Border around OGRE section
        self.set_draw_color(*C_CRIMSON)
        self.set_line_width(0.35)
        self.rect(cx, y, cw, ogre_box_h, style="D")
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.22)
        self.line(ox, y, ox, y + ogre_box_h)

        y += ogre_box_h + 2.4

        # =====================================================================
        # 4. COMBAT RESULTS TABLE (CRT) + RESULTS & RAMMING KEY (42.8 mm)
        # =====================================================================
        sec3_h = 5.0
        self._section_bar(
            cx, y, cw, sec3_h,
            "COMBAT RESULTS TABLE (CRT)",
            "Odds always round down in defender's favor",
            C_CHARCOAL,
        )
        y += sec3_h

        crt_area_h = 37.6
        crt_w = 68.5
        gap_x = 2.4
        key_x = cx + crt_w + gap_x
        key_w = cw - crt_w - gap_x  # 55.6 mm

        # --- Left: Official CRT Grid ---
        c_roll_w = 11.5
        c_odd_w = (crt_w - c_roll_w) / 5.0  # 11.4 mm each
        c_hdr_h = 5.2
        c_row_h = 4.65
        c_foot_h = crt_area_h - c_hdr_h - 6 * c_row_h  # 4.5 mm

        # Header row
        self.set_fill_color(*C_CRIMSON_DK)
        self.rect(cx, y, crt_w, c_hdr_h, style="F")
        self.set_font("NotoBlack", "", 7.5)
        self.set_text_color(*C_WHITE)
        self.set_xy(cx, y + 0.85)
        self.cell(c_roll_w, c_hdr_h - 1.7, "1d6", align="C")
        for i, odd in enumerate(CRT_ODDS):
            self.set_xy(cx + c_roll_w + i * c_odd_w, y + 0.85)
            self.cell(c_odd_w, c_hdr_h - 1.7, odd, align="C")

        # Die rows 1–6
        ry = y + c_hdr_h
        for roll_str, results in CRT_ROWS:
            # Roll number cell
            self.set_fill_color(*C_CRIMSON)
            self.rect(cx, ry, c_roll_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 8.6)
            self.set_text_color(*C_WHITE)
            self.set_xy(cx, ry + 0.55)
            self.cell(c_roll_w, c_row_h - 1.1, roll_str, align="C")

            # Result cells
            for i, res in enumerate(results):
                fg, bg = CRT_STYLE[res]
                rx = cx + c_roll_w + i * c_odd_w
                self.set_fill_color(*bg)
                self.rect(rx, ry, c_odd_w, c_row_h, style="F")
                self.set_font("NotoBlack", "", 8.3)
                self.set_text_color(*fg)
                self.set_xy(rx, ry + 0.55)
                self.cell(c_odd_w, c_row_h - 1.1, res, align="C")

            # Horizontal grid line
            self.set_draw_color(210, 215, 222)
            self.set_line_width(0.18)
            self.line(cx, ry + c_row_h, cx + crt_w, ry + c_row_h)
            ry += c_row_h

        # Vertical grid lines inside CRT
        self.set_draw_color(210, 215, 222)
        self.set_line_width(0.18)
        for i in range(5):
            vx = cx + c_roll_w + i * c_odd_w
            self.line(vx, y + c_hdr_h, vx, ry)

        # Auto-NE / Auto-X footer bar under CRT
        self.set_fill_color(238, 241, 245)
        self.rect(cx, ry, crt_w, c_foot_h, style="F")
        self.set_xy(cx, ry + 0.75)
        self.set_font("NotoCond", "B", 6.8)
        self.set_text_color(*C_CHARCOAL)
        self.cell(crt_w, c_foot_h - 1.5, "Worse than 1-2 = Auto NE     •     5-1 or better = Auto X", align="C")

        # Crisp border around CRT
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.35)
        self.rect(cx, y, crt_w, crt_area_h, style="D")

        # --- Right: Results & Ramming Key ---
        self.set_fill_color(250, 251, 253)
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.28)
        self.rect(key_x, y, key_w, crt_area_h, style="DF")

        ky = y + 1.4
        kx = key_x + 1.8
        kw = key_w - 3.2

        def draw_badge_line(badge, badge_rgb, text, line_h=2.75):
            nonlocal ky
            # Pill badge
            bw = 5.4
            bh = 3.2
            self.set_fill_color(*badge_rgb)
            self.rect(kx, ky + 0.1, bw, bh, style="F")
            self.set_font("NotoBlack", "", 6.5)
            self.set_text_color(*C_WHITE)
            self.set_xy(kx, ky + 0.25)
            self.cell(bw, bh - 0.3, badge, align="C")

            self.set_xy(kx + bw + 1.3, ky + 0.1)
            self.set_font("NotoCond", "", 6.45)
            self.set_text_color(*C_INK)
            self.multi_cell(kw - bw - 1.3, line_h, text)
            ky = max(ky + bh + 1.1, self.get_y() + 0.9)

        draw_badge_line("NE", (28, 122, 48),  "No effect on target.")
        draw_badge_line("D",  (196, 102, 0),  "Disabled (no move/fire; 2nd D = X).\nINF: -1 squad. Ogre: no effect.")
        draw_badge_line("X",  (176, 22, 22),  "Destroyed (remove unit / weapon).")

        # Divider before Ramming rules
        self.set_draw_color(*C_RULE)
        self.set_line_width(0.2)
        self.line(kx, ky + 0.2, kx + kw, ky + 0.2)
        ky += 1.3

        self.set_xy(kx, ky)
        self.set_font("NotoCond", "B", 6.7)
        self.set_text_color(*C_CRIMSON_DK)
        self.cell(kw, 3.0, "RAMMING  (Max 2/turn for Ogre)", align="L")
        ky += 3.1

        self.set_xy(kx, ky)
        self.set_font("NotoCond", "", 6.25)
        self.set_text_color(*C_INK)
        self.multi_cell(
            kw, 2.75,
            "• Ogre vs. Armor: 1–3 = D, 4–6 = X (HWZ, CP,\n"
            "  or disabled = auto X). Lose 2 treads (HVY) or 1.\n"
            "• Ogre vs. INF: Entering w/ AP left kills 1 squad.\n"
            "• Armor vs. Ogre: Armor X; Ogre -1 tread (HVY -2).",
        )

        y += crt_area_h + 2.4

        # =====================================================================
        # 5. BOTTOM FOOTER: TURN SEQUENCE + 3D TABLETOP KEY (16.3 mm)
        # =====================================================================
        bot_h = cy + ch - y  # fills exact remaining height cleanly (~16.3 mm)
        left_w = 57.5
        right_x = cx + left_w + 2.4
        right_w = cw - left_w - 2.4  # 66.6 mm

        # Left Box: Turn Sequence
        self.set_fill_color(*C_BLUE_BG)
        self.set_draw_color(*C_BLUE)
        self.set_line_width(0.28)
        self.rect(cx, y, left_w, bot_h, style="DF")

        self.set_fill_color(*C_BLUE)
        self.rect(cx, y, left_w, 4.0, style="F")
        self.set_xy(cx + 1.8, y + 0.35)
        self.set_font("NotoBlack", "", 6.7)
        self.set_text_color(*C_WHITE)
        self.cell(left_w - 3.0, 3.3, "TURN SEQUENCE", align="L")

        self.set_xy(cx + 1.8, y + 4.7)
        self.set_font("NotoCond", "", 6.45)
        self.set_text_color(*C_INK)
        self.multi_cell(
            left_w - 3.2, 2.75,
            "1. Recovery: Remove 1 Yellow disk per disabled unit.\n"
            "2. Movement: Move units; resolve rams immediately.\n"
            "3. Fire: Each unit/weapon fires once (combine OK).\n"
            "4. GEV 2nd Move: Move GEVs up to 3 more hexes.",
        )

        # Right Box: 3D Tabletop State & Terrain Key
        self.set_fill_color(252, 250, 245)
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.28)
        self.rect(right_x, y, right_w, bot_h, style="DF")

        self.set_fill_color(*C_CHARCOAL)
        self.rect(right_x, y, right_w, 4.0, style="F")
        self.set_xy(right_x + 1.8, y + 0.35)
        self.set_font("NotoBlack", "", 6.7)
        self.set_text_color(*C_WHITE)
        self.cell(right_w - 3.0, 3.3, "3D STATUS DISKS & TERRAIN", align="L")

        # Draw crisp mini yellow disk stack icons!
        dy1 = y + 5.1
        # 2 stacked disks icon
        self.set_fill_color(*C_AMBER)
        self.set_draw_color(*C_AMBER_BD)
        self.set_line_width(0.22)
        self.ellipse(right_x + 1.9, dy1 + 1.1, 3.8, 1.5, style="DF")
        self.ellipse(right_x + 1.9, dy1 + 0.1, 3.8, 1.5, style="DF")

        self.set_xy(right_x + 6.7, dy1 - 0.25)
        self.set_font("NotoCond", "B", 6.4)
        self.set_text_color(*C_CHARCOAL)
        self.cell(14.3, 2.8, "2 Yellow Disks:", align="L")
        self.set_font("NotoCond", "", 6.35)
        self.set_text_color(*C_INK)
        self.cell(right_w - 22.0, 2.8, "Disabled (enemy turn; 2→1→clear).", align="L")

        # 1 disk icon
        dy2 = y + 8.3
        self.set_fill_color(*C_AMBER)
        self.set_draw_color(*C_AMBER_BD)
        self.ellipse(right_x + 1.9, dy2 + 0.55, 3.8, 1.5, style="DF")

        self.set_xy(right_x + 6.7, dy2 - 0.15)
        self.set_font("NotoCond", "B", 6.4)
        self.set_text_color(*C_CHARCOAL)
        self.cell(14.3, 2.8, "1 Yellow Disk:", align="L")
        self.set_font("NotoCond", "", 6.35)
        self.set_text_color(*C_INK)
        self.cell(right_w - 22.0, 2.8, "Recovers on your next Recovery phase.", align="L")

        # Facing & Terrain bullets
        self.set_xy(right_x + 1.8, y + 11.4)
        self.set_font("NotoCond", "", 6.25)
        self.set_text_color(*C_INK)
        self.multi_cell(
            right_w - 3.2, 2.8,
            "• Facing: Turn minis 180° when moved or fired; reset at turn end.\n"
            "• Ridges: Only Ogre & INF cross (fire over OK). Craters block all.",
        )


def main():
    pdf = OgreReferencePDF()
    pdf.set_title("OGRE 6th Edition Quick Reference Card (2-Up Half-Letter)")
    pdf.set_creator("build_reference_card.py (fpdf2)")
    pdf.add_page()

    # Left half (0" to 5.5") and Right half (5.5" to 11.0")
    pdf.draw_card(0.0)
    pdf.draw_card(279.4 / 2.0)
    pdf.draw_cut_guide()

    pdf.output(OUT_PDF)
    print(f"Wrote {OUT_PDF}")


if __name__ == "__main__":
    main()
