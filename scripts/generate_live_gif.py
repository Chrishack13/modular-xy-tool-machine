#!/usr/bin/env python3
"""
Generate Live Animated CoreXY Kinematics & Dual-Plane Belt Simulation GIF
=========================================================================
Renders a looping 960x500 dark-telemetry animation (media/corexy_live_simulation.gif)
for README.md showing exact Dual-Plane CoreXY kinematics (Delta A = X+Y, Delta B = X-Y),
rotating rear NEMA 17 drive pulleys, live moving X-gantry & universal carriage,
progressive toolpath engraving, synchronized motor curves, and live telemetry HUD.
"""

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
RENDERS = ROOT / "media" / "renders"
OUT_GIF = ROOT / "media" / "corexy_live_simulation.gif"


def generate_toolpath(n_frames=78):
    """Smooth closed laser-star + PCB trace hybrid path in machine coordinates (mm)."""
    ts = np.linspace(0, 2 * math.pi, n_frames, endpoint=False)
    xs, ys = [], []
    for t in ts:
        # Crisp 5-point star + smooth orbital modulation inside 360x330 envelope
        r = 78.0 + 36.0 * math.cos(5.0 * t)
        x = r * math.cos(t)
        y = r * math.sin(t) + 10.0
        xs.append(x)
        ys.append(y)
    return np.array(xs), np.array(ys)


def build_gif():
    W, H = 960, 500
    MX, MY, MW, MH = 14, 48, 466, 438

    # Right panel geometry matching meteor-m2-4-coastal-lrpt-capture dark telemetry layout
    GX, GY, GW, GH = 496, 48, 450, 175   # CoreXY Motor A / B position chart
    FX, FY, FW, FH = 496, 236, 450, 152  # Mode Showcase / Active Toolhead preview
    HX, HY, HW, HH = 496, 400, 450, 86   # Live Telemetry HUD

    try:
        f_hdr = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 17)
        f_sub = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 12)
        f_mono = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 13)
        f_sm = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 11)
    except Exception:
        f_hdr = f_sub = f_mono = f_sm = ImageFont.load_default()

    # Load real CAD renders for the 3 toolhead modes shown in Panel B
    thumb_laser = Image.open(RENDERS / "hero_laser_iso.png").convert("RGB")
    thumb_plot = Image.open(RENDERS / "hero_plotter_iso.png").convert("RGB")
    thumb_cnc = Image.open(RENDERS / "hero_pcb_cnc_3axis_iso.png").convert("RGB")

    def prep_thumb(im, tw=136, th=110):
        # Crop slightly around center so machine fills thumbnail crisply
        w, h = im.size
        c = im.crop((int(w * 0.08), int(h * 0.06), int(w * 0.92), int(h * 0.94)))
        return c.resize((tw, th), Image.Resampling.LANCZOS)

    thumbs = [
        ("PHASE 1A · 10W DIODE LASER", "450 nm · 360×330 mm · Air Assist", (56, 189, 248), prep_thumb(thumb_laser)),
        ("PHASE 1B · PEN / PCB PLOTTER", "Zero-Hazard Cal · Etch Resist", (245, 158, 11), prep_thumb(thumb_plot)),
        ("PHASE 2 · 3-AXIS PCB CNC", "3rd NEMA 17 · T8 · ER11 Spindle", (34, 197, 94), prep_thumb(thumb_cnc)),
    ]

    # Map machine coordinates (-320..+320 mm X, -310..+320 mm Y) into map box (MW x MH)
    scale = min((MW - 28) / 640.0, (MH - 28) / 640.0)
    cx_m = MW / 2.0
    cy_m = MH / 2.0 + 4.0

    def m2px(x_mm, y_mm):
        # +X right, +Y up (rear motors at top of top-down view!)
        return cx_m + x_mm * scale, cy_m - y_mm * scale

    # Pre-render static dark frame & right panel chrome
    static_frame = Image.new("RGBA", (W, H), (10, 14, 23, 255))
    sd = ImageDraw.Draw(static_frame)

    # Header bar
    sd.rectangle([0, 0, W, 38], fill=(15, 23, 38, 255))
    sd.line([(0, 38), (W, 38)], fill=(51, 65, 85, 255), width=1)
    sd.ellipse([14, 13, 24, 23], fill=(56, 189, 248, 255))
    sd.text((32, 9), "MODULAR COREXY TOOL MACHINE · LIVE DUAL-PLANE KINEMATICS SIMULATOR", fill=(241, 245, 249, 255), font=f_hdr)

    for (rx, ry, rw, rh) in [(GX, GY, GW, GH), (FX, FY, FW, FH), (HX, HY, HW, HH)]:
        sd.rounded_rectangle([rx, ry, rx + rw, ry + rh], radius=8, fill=(15, 23, 38, 255), outline=(45, 60, 84, 255), width=1)

    sd.text((GX + 10, GY + 7), "COREXY DIFFERENTIAL KINEMATICS: ΔA = X+Y (CYAN) · ΔB = X-Y (AMBER)", fill=(125, 211, 252, 255), font=f_sm)
    sd.text((FX + 10, FY + 7), "QUICK-CHANGE DOVETAIL TOOLHEAD ECOSYSTEM (PHASE 1 → PHASE 2)", fill=(134, 239, 172, 255), font=f_sm)

    # Pre-render static machine top-down base (MW x MH)
    mach_static = Image.new("RGBA", (MW, MH), (9, 13, 22, 255))
    md = ImageDraw.Draw(mach_static)

    # Subtle CAD grid
    for g in range(-300, 301, 50):
        x0, y0 = m2px(g, -300)
        x1, y1 = m2px(g, 300)
        md.line([(x0, y0), (x1, y1)], fill=(30, 41, 59, 110), width=1)
        x0, y0 = m2px(-300, g)
        x1, y1 = m2px(300, g)
        md.line([(x0, y0), (x1, y1)], fill=(30, 41, 59, 110), width=1)

    # 600x600 MDF baseboard
    p0 = m2px(-300, 300); p1 = m2px(300, -300)
    md.rectangle([p0[0], p0[1], p1[0], p1[1]], fill=(38, 30, 22, 255), outline=(120, 90, 58, 200), width=2)

    # 400x400 metal honeycomb bed
    hb0 = m2px(-200, 195); hb1 = m2px(200, -205)
    md.rectangle([hb0[0], hb0[1], hb1[0], hb1[1]], fill=(18, 25, 36, 255), outline=(71, 85, 105, 220), width=1)
    # Honeycomb mesh lines
    for hx in range(-180, 181, 20):
        a, b = m2px(hx, 195), m2px(hx, -205)
        md.line([a, b], fill=(34, 46, 66, 130), width=1)
    for hy in range(-185, 185, 20):
        a, b = m2px(-200, hy), m2px(200, hy)
        md.line([a, b], fill=(34, 46, 66, 130), width=1)

    # Workpiece PCB / wood sheet on center of bed
    wp0 = m2px(-135, 135); wp1 = m2px(135, -115)
    md.rectangle([wp0[0], wp0[1], wp1[0], wp1[1]], fill=(24, 44, 34, 255), outline=(34, 197, 94, 150), width=1)

    # 2040 V-Slot aluminum perimeter extrusions (Left, Right, Front, Rear)
    alu_col = (148, 163, 184, 235)
    alu_out = (203, 213, 225, 255)
    for (ax0, ay0, ax1, ay1) in [
        (-270, 260, -250, -250),  # Left Y rail
        (250, 260, 270, -250),    # Right Y rail
        (-250, -230, 250, -250),  # Front beam
        (-250, 260, 250, 240),    # Rear beam
    ]:
        q0, q1 = m2px(ax0, ay0), m2px(ax1, ay1)
        md.rectangle([q0[0], q0[1], q1[0], q1[1]], fill=alu_col, outline=alu_out, width=1)

    # 4 Orange PETG Corner Risers
    for (cx, cy) in [(-260, -240), (260, -240), (-260, 250), (260, 250)]:
        q0, q1 = m2px(cx - 20, cy + 20), m2px(cx + 20, cy - 20)
        md.rounded_rectangle([q0[0], q0[1], q1[0], q1[1]], radius=3, fill=(234, 88, 12, 240), outline=(253, 186, 116, 255), width=1)

    # Stationary Rear NEMA 17 Motor Bodies (A = -190, 276; B = +190, 276)
    for (mx_c, my_c, lbl, col) in [(-190, 276, "MTR A (Z138)", (56, 189, 248)), (190, 276, "MTR B (Z120)", (245, 158, 11))]:
        q0, q1 = m2px(mx_c - 22, my_c + 22), m2px(mx_c + 22, my_c - 22)
        md.rounded_rectangle([q0[0], q0[1], q1[0], q1[1]], radius=3, fill=(24, 34, 52, 255), outline=col, width=2)
        lx, ly = m2px(mx_c, my_c)
        md.text((lx - 38, ly - 26), lbl, fill=col, font=f_sm)

    # E-Stop mushroom switch front-left
    ex, ey = m2px(-270, -268)
    md.ellipse([ex - 8, ey - 8, ex + 8, ey + 8], fill=(225, 29, 72, 255), outline=(250, 204, 21, 255), width=2)
    md.text((ex + 12, ey - 6), "E-STOP", fill=(253, 164, 175, 255), font=f_sm)

    # Generate smooth 78-frame kinematics trajectory
    N_FRAMES = 78
    xs, ys = generate_toolpath(N_FRAMES)
    a_pos = xs + ys
    b_pos = xs - ys

    # Pre-draw Panel A static chart grid + full reference curves
    g_l, g_r, g_t, g_b = 38, 14, 28, 22
    pw, ph = GW - g_l - g_r, GH - g_t - g_b
    lim = 175.0
    for val in [-150, -75, 0, 75, 150]:
        yy = GY + g_t + ph - ((val + lim) / (2 * lim)) * ph
        sd.line([(GX + g_l, yy), (GX + GW - g_r, yy)], fill=(30, 41, 59, 255), width=1)
        sd.text((GX + 5, yy - 6), f"{val:+4d}", fill=(100, 116, 139, 255), font=f_sm)

    pts_a_all = [(GX + g_l + (i / (N_FRAMES - 1)) * pw, GY + g_t + ph - ((a_pos[i] + lim) / (2 * lim)) * ph) for i in range(N_FRAMES)]
    pts_b_all = [(GX + g_l + (i / (N_FRAMES - 1)) * pw, GY + g_t + ph - ((b_pos[i] + lim) / (2 * lim)) * ph) for i in range(N_FRAMES)]
    sd.line(pts_a_all, fill=(56, 189, 248, 80), width=2)
    sd.line(pts_b_all, fill=(245, 158, 11, 80), width=2)

    frames = []
    P_RAD = 6.37  # 20T GT2 pulley pitch radius (mm)

    for fi in range(N_FRAMES):
        x, y = float(xs[fi]), float(ys[fi])
        dA, dB = float(a_pos[fi]), float(b_pos[fi])
        mode_idx = (fi * 3) // N_FRAMES  # Cycles smoothly across Laser -> Plotter -> PCB CNC!
        m_title, m_sub, m_col, m_thumb = thumbs[mode_idx]

        frame = static_frame.copy()
        mframe = mach_static.copy()
        d = ImageDraw.Draw(mframe)

        # 1. Engraved / Plotted / Milled Toolpath Trail so far
        if fi >= 1:
            trail_pts = [m2px(xs[k], ys[k]) for k in range(fi + 1)]
            d.line(trail_pts, fill=(*m_col, 235), width=2)

        # 2. Moving Horizontal 2040 X-Gantry Beam (at Y = y + 36 mm so tool tip aligns cleanly at (x, y))
        gy = y + 36.0
        gx0, gy0 = m2px(-256, gy + 10)
        gx1, gy1 = m2px(256, gy - 10)
        d.rectangle([gx0, gy0, gx1, gy1], fill=(176, 190, 206, 235), outline=(226, 232, 240, 255), width=1)

        # Orange XY Joiners riding Left/Right MGN12H rails
        for jx_c in (-260, 260):
            j0, j1 = m2px(jx_c - 15, gy + 18), m2px(jx_c + 15, gy - 18)
            d.rounded_rectangle([j0[0], j0[1], j1[0], j1[1]], radius=2, fill=(249, 115, 22, 245), outline=(254, 215, 170, 255), width=1)

        # 3. Dual-Plane 10 mm CoreXY Belts (Plane A Cyan Z=138, Plane B Amber Z=120)
        gy_a = gy + 6.0
        gy_b = gy - 6.0
        belt_a = [
            (-190, 276), (-264, 252), (-264, -240), (-252, -240), (-252, gy_a),
            (x - 14, gy_a), (x + 14, gy_a), (252, gy_a), (252, 246), (-180, 246), (-190, 276)
        ]
        belt_b = [
            (190, 276), (264, 252), (264, -240), (252, -240), (252, gy_b),
            (x + 14, gy_b), (x - 14, gy_b), (-252, gy_b), (-252, 242), (180, 242), (190, 276)
        ]
        d.line([m2px(p[0], p[1]) for p in belt_a], fill=(34, 211, 238, 220), width=2)
        d.line([m2px(p[0], p[1]) for p in belt_b], fill=(245, 158, 11, 210), width=2)

        # 4. Rotating NEMA 17 Motor Pulley Rotors (exact angles dA/P_RAD & dB/P_RAD!)
        for (mx_c, my_c, ang, col) in [(-190, 276, dA / P_RAD, (34, 211, 238)), (190, 276, dB / P_RAD, (245, 158, 11))]:
            px_m, py_m = m2px(mx_c, my_c)
            r_px = 9
            d.ellipse([px_m - r_px, py_m - r_px, px_m + r_px, py_m + r_px], fill=(15, 23, 42, 255), outline=col, width=2)
            dx_r, dy_r = math.cos(ang) * (r_px - 1), math.sin(ang) * (r_px - 1)
            d.line([(px_m - dx_r, py_m - dy_r), (px_m + dx_r, py_m + dy_r)], fill=(248, 250, 252, 255), width=2)

        # 5. Universal X-Carriage + Active Toolhead + Glowing Laser/Spindle Focal Point
        c0, c1 = m2px(x - 22, gy + 16), m2px(x + 22, gy - 20)
        d.rounded_rectangle([c0[0], c0[1], c1[0], c1[1]], radius=3, fill=(14, 165, 233, 235), outline=(224, 242, 254, 255), width=2)
        tx, ty = m2px(x, y)
        # Toolhead body offset forward to focal spot
        d.line([( (c0[0] + c1[0]) / 2, c1[1] ), (tx, ty)], fill=(*m_col, 220), width=3)
        d.ellipse([tx - 7, ty - 7, tx + 7, ty + 7], fill=(*m_col, 110))
        d.ellipse([tx - 3.5, ty - 3.5, tx + 3.5, ty + 3.5], fill=(248, 250, 252, 255), outline=m_col, width=1)

        # Paste clipped top-down machine canvas
        frame.paste(mframe, (MX, MY))
        draw = ImageDraw.Draw(frame)
        draw.rectangle([MX, MY, MX + MW, MY + MH], outline=(56, 189, 248, 140), width=1)

        # Panel A: Active Differential CoreXY Motor Traces + Playhead
        if fi >= 1:
            draw.line(pts_a_all[:fi + 1], fill=(56, 189, 248, 255), width=2)
            draw.line(pts_b_all[:fi + 1], fill=(245, 158, 11, 255), width=2)
        cur_gx = GX + g_l + (fi / (N_FRAMES - 1)) * pw
        draw.line([(cur_gx, GY + g_t), (cur_gx, GY + g_t + ph)], fill=(244, 63, 94, 220), width=1)
        ax_pt, ay_pt = pts_a_all[fi]
        bx_pt, by_pt = pts_b_all[fi]
        draw.ellipse([ax_pt - 3.5, ay_pt - 3.5, ax_pt + 3.5, ay_pt + 3.5], fill=(56, 189, 248, 255), outline=(255, 255, 255, 255))
        draw.ellipse([bx_pt - 3.5, by_pt - 3.5, bx_pt + 3.5, by_pt + 3.5], fill=(245, 158, 11, 255), outline=(255, 255, 255, 255))

        # Panel B: Active Quick-Change Toolhead Showcase (Real CAD render + specs)
        frame.paste(m_thumb, (FX + 12, FY + 30))
        draw.rectangle([FX + 12, FY + 30, FX + 12 + m_thumb.width, FY + 30 + m_thumb.height], outline=m_col, width=2)
        draw.rounded_rectangle([FX + 160, FY + 32, FX + FW - 14, FY + 54], radius=4, fill=(11, 22, 38, 255), outline=m_col, width=1)
        draw.text((FX + 168, FY + 36), m_title, fill=m_col, font=f_sub)
        draw.text((FX + 162, FY + 64), m_sub, fill=(226, 232, 240, 255), font=f_sm)
        draw.text((FX + 162, FY + 86), "Mount: 45° Dovetail + 40×40 M5", fill=(148, 163, 184, 255), font=f_sm)
        draw.text((FX + 162, FY + 104), "Plug : GX16-4 (+V/GND/PWM/Probe)", fill=(148, 163, 184, 255), font=f_sm)
        draw.text((FX + 162, FY + 122), "Click to launch Live 3D Three.js →", fill=(125, 211, 252, 255), font=f_sm)

        # Panel C: Live Telemetry HUD
        z_val = -0.06 if mode_idx == 2 else 0.0
        feed = 320 if mode_idx == 2 else 4800
        pwr = "12,000 RPM · Z-PROBE" if mode_idx == 2 else ("S850 (85% PWM)" if mode_idx == 0 else "PEN DOWN · DRY CAL")
        draw.text((HX + 14, HY + 12), f"POS   : X={x:+6.1f} mm   Y={y:+6.1f} mm   Z={z_val:5.2f} mm", fill=(248, 250, 252, 255), font=f_mono)
        draw.text((HX + 14, HY + 36), f"COREXY: ΔA={dA:+6.1f} mm  ΔB={dB:+6.1f} mm  F{feed}", fill=(125, 211, 252, 255), font=f_mono)
        draw.text((HX + 14, HY + 60), f"TOOL  : {pwr}", fill=m_col, font=f_mono)

        frames.append(frame.convert("P", palette=Image.Palette.ADAPTIVE, colors=200))

    frames[0].save(
        OUT_GIF,
        save_all=True,
        append_images=frames[1:],
        duration=85,
        loop=0,
        optimize=True,
    )
    print(f"[GIF] Saved {OUT_GIF} ({OUT_GIF.stat().st_size / 1e6:.2f} MB, {len(frames)} frames)")


if __name__ == "__main__":
    build_gif()
