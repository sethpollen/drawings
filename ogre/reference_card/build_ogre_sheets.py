#!/usr/bin/env python3
"""
Generate a 2-up half-letter OGRE Record Sheets PDF:
  - Left card (5.5" x 8.5"):  OGRE MARK III
  - Right card (5.5" x 8.5"): OGRE MARK V

Matches the 0.4" (10.16 mm) margin, visual stat style (crimson ATK/RNG +
charcoal D#), and Combat Results Table (including RAM column) of
ogre_reference_card.pdf.

Usage:
    python3 reference_card/build_ogre_sheets.py
"""

import os
from fpdf import FPDF
from PIL import Image

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
THUMB_PATH = os.path.join(REPO_ROOT, "reference_card", "thumbnails", "ogre_gunmetal.png")
OUT_PDF = os.path.join(REPO_ROOT, "ogre_record_sheets.pdf")

FONT_DIR = "/usr/share/fonts/truetype/noto"
DEJAVU_DIR = "/usr/share/fonts/truetype/dejavu"

MM_PER_INCH = 25.4
CARD_MARGIN_MM = 0.4 * MM_PER_INCH  # 10.16 mm (0.4") matching ogre_reference_card.pdf

# --- Cohesive Gunmetal / Charcoal + Crimson Palette ---
C_CHARCOAL   = (30, 35, 42)
C_GUNMETAL   = (58, 66, 76)
C_RAM_HDR    = (64, 72, 82)
C_SLATE      = (86, 94, 104)
C_INK        = (28, 32, 38)
C_CRIMSON    = (166, 28, 26)
C_CRIMSON_DK = (132, 20, 18)
C_PANEL_BG   = (244, 246, 249)
C_HDR_TINT   = (244, 245, 247)
C_ZEBRA      = (248, 249, 251)
C_RULE       = (204, 210, 218)
C_RULE_DK    = (132, 140, 150)
C_BOX_BD     = (52, 58, 66)
C_WHITE      = (255, 255, 255)

CRT_STYLE = {
    "NE": ((24, 108, 42),  (236, 247, 238)),
    "D":  ((176, 90, 0),   (254, 244, 224)),
    "X":  ((176, 22, 22),  (253, 234, 234)),
}

CRT_ODDS = ["1-2", "1-1", "2-1", "3-1", "4-1"]
CRT_ROWS = [
    ("1", ["NE", "NE", "NE", "D",  "D"], "D", "NE"),
    ("2", ["NE", "NE", "D",  "D",  "X"], "D", "NE"),
    ("3", ["NE", "D",  "D",  "X",  "X"], "D", "NE"),
    ("4", ["NE", "D",  "X",  "X",  "X"], "X", "NE"),
    ("5", ["D",  "X",  "X",  "X",  "X"], "X", "X"),
    ("6", ["X",  "X",  "X",  "X",  "X"], "X", "X"),
]

OGRE_SPECS = [
    {
        "title":        "OGRE MARK III",
        "au":           "17 AU",
        "main_cnt":     1,
        "sec_cnt":      4,
        "msl_cnt":      2,
        "ap_cnt":       8,
        "treads_total": 45,
        "treads_tier":  15,   # 3 tiers of 15 (1 row of 15 per tier, grouped 5-5-5)
        "treads_rows":  1,
    },
    {
        "title":        "OGRE MARK V",
        "au":           "25 AU",
        "main_cnt":     2,
        "sec_cnt":      6,
        "msl_cnt":      6,
        "ap_cnt":       12,
        "treads_total": 60,
        "treads_tier":  20,   # 3 tiers of 20 (2 rows of 10 per tier, grouped 5-5)
        "treads_rows":  2,
    },
]

RULES_ITEMS = [
    ("Damage:",  "Ignores D results (needs X). Destroyed only when all weapons & treads are gone."),
    ("AP:",      "Max 1 AP attack/turn per infantry hex. Reducing infantry requires at least one AP weapon."),
    ("Ramming:", "Max 2/turn. Spend 1 MP to ram again."),
]


class OgreSheetsPDF(FPDF):
    def __init__(self):
        super().__init__(orientation="L", unit="mm", format="Letter")
        self.set_auto_page_break(False)
        self.set_margins(0, 0, 0)
        self._register_fonts()
        with Image.open(THUMB_PATH) as im:
            self._ogre_img_size = im.size

    def _register_fonts(self):
        self.add_font("Noto", "", os.path.join(FONT_DIR, "NotoSans-Regular.ttf"))
        self.add_font("Noto", "B", os.path.join(FONT_DIR, "NotoSans-Bold.ttf"))
        self.add_font("NotoCond", "", os.path.join(FONT_DIR, "NotoSans-Condensed.ttf"))
        self.add_font("NotoCond", "B", os.path.join(FONT_DIR, "NotoSans-CondensedBold.ttf"))
        self.add_font("NotoBlack", "", os.path.join(FONT_DIR, "NotoSans-CondensedBlack.ttf"))
        self.add_font("DejaVuCond", "", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed.ttf"))
        self.add_font("DejaVuCond", "B", os.path.join(DEJAVU_DIR, "DejaVuSansCondensed-Bold.ttf"))
        self.set_fallback_fonts(["DejaVuCond"])

    def _place_ogre_fit(self, box_x, box_y, box_w, box_h, pad=0.9):
        iw, ih = self._ogre_img_size
        avail_w = box_w - 2 * pad
        avail_h = box_h - 2 * pad
        scale = min(avail_w / iw, avail_h / ih)
        dw = iw * scale
        dh = ih * scale
        dx = box_x + (box_w - dw) * 0.5
        dy = box_y + (box_h - dh) * 0.5
        self.image(THUMB_PATH, x=dx, y=dy, w=dw, h=dh)

    def _section_bar(self, x, y, w, h, title, right_note=""):
        self.set_fill_color(*C_CHARCOAL)
        self.rect(x, y, w, h, style="F")
        self.set_fill_color(*C_CRIMSON)
        self.rect(x, y, 2.0, h, style="F")

        self.set_text_color(*C_WHITE)
        self.set_font("NotoBlack", "", 8.6)
        self.set_xy(x + 3.4, y + 0.55)
        self.cell(w * 0.52, h - 1.1, title, align="L")

        if right_note:
            self.set_font("NotoCond", "", 7.2)
            self.set_text_color(218, 224, 232)
            self.set_xy(x + w * 0.42, y + 0.55)
            self.cell(w * 0.58 - 2.0, h - 1.1, right_note, align="R")

    def _draw_checkboxes(self, x, y, count, box_size, gap=1.0, group_size=None, group_gap=2.4):
        """Draw crisp square damage checkboxes with optional grouping."""
        self.set_fill_color(*C_WHITE)
        self.set_draw_color(*C_BOX_BD)
        self.set_line_width(0.34)
        cx = x
        for i in range(count):
            self.rect(cx, y, box_size, box_size, style="DF")
            cx += box_size + gap
            if group_size and (i + 1) % group_size == 0 and (i + 1) < count:
                cx += (group_gap - gap)

    def _draw_inline_weapon_row(
        self, x, y, w, h, name, label_w, atk_rng, def_str,
        count, box_size=4.6, gap=1.0, group_size=None, group_gap=2.4, sub_tag="",
    ):
        """Compact single-line weapon row: [Name] [Checkboxes] [4 / 3 | D4]."""
        self.set_fill_color(*C_ZEBRA)
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.24)
        self.rect(x, y, w, h, style="DF")

        self.set_fill_color(*C_CRIMSON)
        self.rect(x, y, 1.4, h, style="F")

        # Left label (optional tiny sub-tag stacked under name if provided)
        if sub_tag:
            self.set_xy(x + 2.5, y + 1.0)
            self.set_font("NotoBlack", "", 8.0)
            self.set_text_color(*C_CHARCOAL)
            self.cell(label_w, 3.6, name, align="L")

            self.set_xy(x + 2.5, y + 4.7)
            self.set_font("NotoCond", "", 6.3)
            self.set_text_color(*C_SLATE)
            self.cell(label_w, 3.0, sub_tag, align="L")
        else:
            self.set_xy(x + 2.5, y + (h - 4.4) * 0.5)
            self.set_font("NotoBlack", "", 8.2)
            self.set_text_color(*C_CHARCOAL)
            self.cell(label_w, 4.4, name, align="L")

        # Inline checkboxes right next to the label
        bx = x + 2.5 + label_w + 1.2
        by = y + (h - box_size) * 0.5
        self._draw_checkboxes(bx, by, count, box_size, gap=gap, group_size=group_size, group_gap=group_gap)

        # Right-aligned consistent stat block: crimson "4 / 3" | charcoal "D4"
        def_w = 8.4
        atk_w = 12.6
        def_x = x + w - def_w - 1.2
        div_x = def_x - 0.8
        atk_x = div_x - atk_w - 0.6

        self.set_xy(atk_x, y + (h - 4.8) * 0.5)
        self.set_font("Noto", "B", 10.2)
        self.set_text_color(*C_CRIMSON_DK)
        self.cell(atk_w, 4.8, atk_rng, align="R")

        self.set_draw_color(*C_RULE)
        self.set_line_width(0.24)
        self.line(div_x, y + 1.6, div_x, y + h - 1.6)

        self.set_xy(def_x, y + (h - 4.8) * 0.5)
        self.set_font("Noto", "B", 10.2)
        self.set_text_color(*C_CHARCOAL)
        self.cell(def_w, 4.8, def_str, align="C")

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

    def draw_ogre_card(self, origin_x, spec):
        """Draw one 5.5\" x 8.5\" OGRE Record Sheet with 0.4\" margin on all sides."""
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

        # =====================================================================
        # 1. HEADER BANNER (7.8 mm)
        # =====================================================================
        hdr_h = 7.8
        self.set_fill_color(*C_CHARCOAL)
        self.rect(cx, y, cw, hdr_h, style="F")
        self.set_fill_color(*C_CRIMSON)
        self.rect(cx, y, 2.6, hdr_h, style="F")

        self.set_xy(cx + 4.4, y + 0.9)
        self.set_font("NotoBlack", "", 12.8)
        self.set_text_color(*C_WHITE)
        self.cell(58.0, 6.0, spec["title"], align="L")

        self.set_xy(cx + 64.0, y + 1.5)
        self.set_font("NotoCond", "B", 8.2)
        self.set_text_color(220, 226, 234)
        self.cell(cw - 66.2, 4.8, f'{spec["au"]}   •   MOVE STARTS AT 3', align="R")

        y += hdr_h + 2.0

        # =====================================================================
        # 2. COMPACT PORTRAIT + INLINE WEAPON ROWS (39.6 mm total)
        # =====================================================================
        hero_h = 28.8
        pic_w = 28.8
        gap_w = 1.8
        wx = cx + pic_w + gap_w
        ww = cw - pic_w - gap_w  # 86.78 mm

        # Left: Dark gunmetal OGRE Mech render
        self.set_fill_color(*C_PANEL_BG)
        self.set_draw_color(*C_RULE_DK)
        self.set_line_width(0.24)
        self.rect(cx, y, pic_w, hero_h, style="DF")
        self._place_ogre_fit(cx, y, pic_w, hero_h, pad=1.0)

        # Right: 3 inline weapon rows (Main Battery, Missiles, Secondary)
        wrow_gap = 1.2
        wrow_h = (hero_h - 2 * wrow_gap) / 3.0  # 8.8 mm each
        lbl_w = 22.8

        self._draw_inline_weapon_row(
            wx, y, ww, wrow_h,
            name="MAIN BATTERY", label_w=lbl_w,
            atk_rng="4 / 3", def_str="D4",
            count=spec["main_cnt"], box_size=4.8, gap=1.2,
        )
        self._draw_inline_weapon_row(
            wx, y + wrow_h + wrow_gap, ww, wrow_h,
            name="MISSILES", label_w=lbl_w, sub_tag="1-shot each",
            atk_rng="6 / 5", def_str="D3",
            count=spec["msl_cnt"], box_size=4.6, gap=0.95,
            group_size=3 if spec["msl_cnt"] == 6 else None, group_gap=2.2,
        )
        self._draw_inline_weapon_row(
            wx, y + 2 * (wrow_h + wrow_gap), ww, wrow_h,
            name="SECONDARY", label_w=lbl_w,
            atk_rng="3 / 2", def_str="D3",
            count=spec["sec_cnt"], box_size=4.6, gap=0.95,
            group_size=3 if spec["sec_cnt"] == 6 else None, group_gap=2.2,
        )

        y += hero_h + 1.4

        # Full-width Antipersonnel inline row (9.4 mm)
        ap_h = 9.4
        self._draw_inline_weapon_row(
            cx, y, cw, ap_h,
            name="ANTIPERSONNEL", label_w=24.8, sub_tag="INF & D0 CP only",
            atk_rng="1 / 1", def_str="D1",
            count=spec["ap_cnt"],
            box_size=4.6 if spec["ap_cnt"] <= 8 else 4.3,
            gap=1.1 if spec["ap_cnt"] <= 8 else 0.85,
            group_size=4, group_gap=2.2,
        )

        y += ap_h + 2.6

        # =====================================================================
        # 3. TREAD UNITS TRACK (48.0 mm: bar 4.8 + 3 tiers x 14.4 mm)
        # =====================================================================
        sec_t_h = 4.8
        t_note = f'{spec["treads_total"]} Total   •   -1 Move per {spec["treads_tier"]}'
        self._section_bar(cx, y, cw, sec_t_h, "TREAD UNITS", t_note)
        y += sec_t_h

        tier_h = 14.4
        tiers = [
            ("M3", "→ 2", False),
            ("M2", "→ 1", False),
            ("M1", "→ 0", True),
        ]
        t_top = y
        left_w = 12.2
        right_w = 11.4
        mid_x = cx + left_w
        mid_w = cw - left_w - right_w  # 93.78 mm

        for idx, (mv_lbl, drop_lbl, is_zero) in enumerate(tiers):
            ty = y + idx * tier_h
            if idx % 2 == 1:
                self.set_fill_color(*C_ZEBRA)
                self.rect(cx, ty, cw, tier_h, style="F")

            # Left Movement Tier Badge
            self.set_fill_color(*C_GUNMETAL)
            self.rect(cx, ty, left_w, tier_h, style="F")
            self.set_font("NotoBlack", "", 10.6)
            self.set_text_color(*C_WHITE)
            self.set_xy(cx, ty + (tier_h - 5.6) * 0.5)
            self.cell(left_w, 5.6, mv_lbl, align="C")

            # Tread Checkboxes
            if spec["treads_rows"] == 1:
                # Mark III: 15 boxes in 1 crisp row (5-5-5), 5.0 mm square
                bsize = 5.0
                gap = 0.65
                ggap = 2.5
                row_w = 15 * bsize + 12 * gap + 2 * ggap  # 87.8 mm
                bx = mid_x + (mid_w - row_w) * 0.5
                by = ty + (tier_h - bsize) * 0.5
                self._draw_checkboxes(bx, by, 15, bsize, gap=gap, group_size=5, group_gap=ggap)
            else:
                # Mark V: 20 boxes in 2 crisp rows of 10 (5-5), 5.0 mm square!
                bsize = 5.0
                gap = 1.15
                ggap = 4.2
                row_w = 10 * bsize + 8 * gap + 1 * ggap  # 63.4 mm
                bx = mid_x + (mid_w - row_w) * 0.5
                vgap = 1.6
                total_h = 2 * bsize + vgap
                by0 = ty + (tier_h - total_h) * 0.5
                self._draw_checkboxes(bx, by0, 10, bsize, gap=gap, group_size=5, group_gap=ggap)
                self._draw_checkboxes(bx, by0 + bsize + vgap, 10, bsize, gap=gap, group_size=5, group_gap=ggap)

            # Right Speed-Drop Indicator
            self.set_font("NotoBlack", "", 9.2)
            self.set_text_color(*C_CRIMSON if is_zero else C_CHARCOAL)
            if spec["treads_rows"] == 1:
                self.set_xy(cx + cw - right_w, ty + (tier_h - 5.0) * 0.5)
            else:
                self.set_xy(cx + cw - right_w, ty + tier_h - 6.6)
            self.cell(right_w - 0.6, 5.0, drop_lbl, align="C")

            if idx < 2:
                self.set_draw_color(*C_RULE)
                self.set_line_width(0.24)
                self.line(cx + left_w, ty + tier_h, cx + cw, ty + tier_h)
                self.set_draw_color(100, 108, 118)
                self.line(cx, ty + tier_h, cx + left_w, ty + tier_h)

        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.35)
        self.rect(cx, t_top, cw, 3 * tier_h, style="D")

        y = t_top + 3 * tier_h + 2.6

        # =====================================================================
        # 4. CONCISE OGRE RULES BOX (20.2 mm: bar 4.8 + box 15.4 mm)
        # =====================================================================
        sec_r_h = 4.8
        self._section_bar(cx, y, cw, sec_r_h, "OGRE RULES")
        y += sec_r_h

        rules_h = 15.4
        self.set_fill_color(251, 252, 253)
        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.35)
        self.rect(cx, y, cw, rules_h, style="DF")

        rx = cx + 2.0
        rw = cw - 3.6
        label_w = 15.6
        row_step = (rules_h - 2.4) / len(RULES_ITEMS)
        ry = y + 1.2

        for lbl, body in RULES_ITEMS:
            self.set_xy(rx, ry)
            self.set_font("NotoCond", "B", 7.4)
            self.set_text_color(*C_CRIMSON_DK)
            self.cell(label_w, row_step, lbl, align="L")

            self.set_xy(rx + label_w, ry)
            self.set_font("NotoCond", "", 7.3)
            self.set_text_color(*C_INK)
            self.cell(rw - label_w, row_step, body, align="L")
            ry += row_step

        y += rules_h + 2.6

        # =====================================================================
        # 5. COMBAT RESULTS TABLE + RAM & TREAD COLUMNS (fills remaining ~64.0 mm)
        # =====================================================================
        sec_c_h = 5.0
        self._section_bar(cx, y, cw, sec_c_h, "COMBAT RESULTS TABLE", "Odds round down to defender")
        y += sec_c_h

        crt_h = cy + ch - y  # exact remaining height (~59.0 mm)
        c_roll_w = 12.58
        c_odd_w = 14.60       # 5 columns = 73.00 mm
        c_ram_w = 15.90
        c_tread_w = cw - c_roll_w - 5 * c_odd_w - c_ram_w  # 15.90 mm
        ram_x = cx + c_roll_w + 5 * c_odd_w
        tread_x = ram_x + c_ram_w

        c_hdr_h = 7.4
        c_foot_h = 5.8
        c_row_h = (crt_h - c_hdr_h - c_foot_h) / 6.0  # ~7.6 mm each

        # Header row
        self.set_fill_color(*C_CRIMSON_DK)
        self.rect(cx, y, ram_x - cx, c_hdr_h, style="F")
        self.set_fill_color(*C_RAM_HDR)
        self.rect(ram_x, y, c_ram_w + c_tread_w, c_hdr_h, style="F")

        self.set_font("NotoBlack", "", 10.4)
        self.set_text_color(*C_WHITE)
        self.set_xy(cx, y + 1.1)
        self.cell(c_roll_w, c_hdr_h - 2.2, "DIE", align="C")
        for i, odd in enumerate(CRT_ODDS):
            self.set_xy(cx + c_roll_w + i * c_odd_w, y + 1.1)
            self.cell(c_odd_w, c_hdr_h - 2.2, odd, align="C")
        self.set_xy(ram_x, y + 1.1)
        self.cell(c_ram_w, c_hdr_h - 2.2, "RAM", align="C")
        self.set_xy(tread_x, y + 1.1)
        self.cell(c_tread_w, c_hdr_h - 2.2, "TREAD", align="C")

        # Die Roll rows 1-6
        ry = y + c_hdr_h
        for roll_str, results, ram_res, tread_res in CRT_ROWS:
            self.set_fill_color(*C_CRIMSON)
            self.rect(cx, ry, c_roll_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 12.6)
            self.set_text_color(*C_WHITE)
            self.set_xy(cx, ry + 0.85)
            self.cell(c_roll_w, c_row_h - 1.7, roll_str, align="C")

            for i, res in enumerate(results):
                fg, bg = CRT_STYLE[res]
                rx = cx + c_roll_w + i * c_odd_w
                self.set_fill_color(*bg)
                self.rect(rx, ry, c_odd_w, c_row_h, style="F")
                self.set_font("NotoBlack", "", 12.2)
                self.set_text_color(*fg)
                self.set_xy(rx, ry + 0.85)
                self.cell(c_odd_w, c_row_h - 1.7, res, align="C")

            fg, bg = CRT_STYLE[ram_res]
            self.set_fill_color(*bg)
            self.rect(ram_x, ry, c_ram_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 12.2)
            self.set_text_color(*fg)
            self.set_xy(ram_x, ry + 0.85)
            self.cell(c_ram_w, c_row_h - 1.7, ram_res, align="C")

            fg, bg = CRT_STYLE[tread_res]
            self.set_fill_color(*bg)
            self.rect(tread_x, ry, c_tread_w, c_row_h, style="F")
            self.set_font("NotoBlack", "", 12.2)
            self.set_text_color(*fg)
            self.set_xy(tread_x, ry + 0.85)
            self.cell(c_tread_w, c_row_h - 1.7, tread_res, align="C")

            self.set_draw_color(214, 219, 226)
            self.set_line_width(0.2)
            self.line(cx, ry + c_row_h, cx + cw, ry + c_row_h)
            ry += c_row_h

        # Vertical dividers
        self.set_draw_color(214, 219, 226)
        self.set_line_width(0.2)
        for i in range(5):
            vx = cx + c_roll_w + i * c_odd_w
            self.line(vx, y + c_hdr_h, vx, ry)
        self.line(tread_x, y + c_hdr_h, tread_x, ry)

        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.55)
        self.line(ram_x, y, ram_x, ry)

        # Auto-NE / Auto-X strip
        self.set_fill_color(*C_HDR_TINT)
        self.rect(cx, ry, cw, c_foot_h, style="F")
        self.set_xy(cx, ry + 0.95)
        self.set_font("NotoCond", "B", 8.0)
        self.set_text_color(*C_CHARCOAL)
        self.cell(cw, c_foot_h - 1.9, "Worse than 1-2 = Auto NE     •     5-1 or better = Auto X", align="C")

        self.set_draw_color(*C_CHARCOAL)
        self.set_line_width(0.38)
        self.rect(cx, y, cw, crt_h, style="D")


def main():
    pdf = OgreSheetsPDF()
    pdf.set_title("OGRE Mark III & Mark V Record Sheets (2-Up Half-Letter)")
    pdf.set_creator("build_ogre_sheets.py (fpdf2)")
    pdf.add_page()

    pdf.draw_ogre_card(0.0, OGRE_SPECS[0])
    pdf.draw_ogre_card(279.4 / 2.0, OGRE_SPECS[1])
    pdf.draw_cut_guide()

    pdf.output(OUT_PDF)
    print(f"Wrote {OUT_PDF}")


if __name__ == "__main__":
    main()
