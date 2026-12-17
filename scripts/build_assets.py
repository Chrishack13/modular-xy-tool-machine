"""Build script for Modular CoreXY Tool Machine CAD assets.

Exports:
  1. All 17 printable binary STLs into stl/printed_parts/ (from cad/printed_parts.scad)
  2. All 15 modular PBR binary STLs into docs/models/ (for Three.js interactive viewer)
  3. All 3 full-assembly showcase binary STLs into stl/showcase/
  4. 6 high-resolution colored PNG renders into media/renders/
  5. Annotated 3-panel wide media/renders/showcase_banner.png via Pillow
"""

from __future__ import annotations

import struct
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageOps

REPO_ROOT = Path(__file__).resolve().parent.parent
PRINTED_SCAD = REPO_ROOT / "cad" / "printed_parts.scad"
SHOWCASE_SCAD = REPO_ROOT / "cad" / "machine_showcase.scad"
OPENSCAD_COM = Path(r"C:\Program Files (x86)\OpenSCAD\openscad.com")

PRINTED_STL_DIR = REPO_ROOT / "stl" / "printed_parts"
DOCS_MODELS_DIR = REPO_ROOT / "docs" / "models"
SHOWCASE_STL_DIR = REPO_ROOT / "stl" / "showcase"
RENDERS_DIR = REPO_ROOT / "media" / "renders"


def merge_binstl(parts_with_offsets: list[tuple[Path, tuple[float, float, float]]], out_path: Path) -> None:
    """Fast binary STL merger (0.05s) that avoids slow OpenSCAD CGAL full-scene unions."""
    out_path.parent.mkdir(parents=True, exist_ok=True)
    total_tris = 0
    chunks: list[bytes] = []
    for stl_path, (ox, oy, oz) in parts_with_offsets:
        data = stl_path.read_bytes()
        count = struct.unpack("<I", data[80:84])[0]
        total_tris += count
        if ox == 0.0 and oy == 0.0 and oz == 0.0:
            chunks.append(data[84 : 84 + count * 50])
        else:
            buf = bytearray(count * 50)
            for i in range(count):
                off = 84 + i * 50
                rec = struct.unpack("<12fH", data[off : off + 50])
                nx, ny, nz = rec[0], rec[1], rec[2]
                v1 = (rec[3] + ox, rec[4] + oy, rec[5] + oz)
                v2 = (rec[6] + ox, rec[7] + oy, rec[8] + oz)
                v3 = (rec[9] + ox, rec[10] + oy, rec[11] + oz)
                struct.pack_into("<12fH", buf, i * 50, nx, ny, nz, *v1, *v2, *v3, rec[12])
            chunks.append(bytes(buf))
    header = b"Modular CoreXY Desktop Tool Machine Showcase Binary STL".ljust(80, b"\0")
    out_path.write_bytes(header + struct.pack("<I", total_tris) + b"".join(chunks))
    print(f"[STL Merge] -> {out_path.relative_to(REPO_ROOT)} ({total_tris} triangles)", flush=True)


def run_openscad(scad_file: Path, args: list[str], label: str) -> None:
    cmd = [str(OPENSCAD_COM), *args, str(scad_file)]
    print(f"[OpenSCAD] {label} ...", flush=True)
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print(res.stdout)
        print(res.stderr, file=sys.stderr)
        raise RuntimeError(f"OpenSCAD failed for {label} (exit {res.returncode})")


def export_stl(
    scad_file: Path,
    export_part: str,
    out_path: Path,
    extra_defs: dict[str, object] | None = None,
) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    args = [
        "--export-format", "binstl",
        "-o", str(out_path),
        "-D", f'export_part="{export_part}"',
    ]
    if extra_defs:
        for k, v in extra_defs.items():
            val = f'"{v}"' if isinstance(v, str) else str(v)
            args.extend(["-D", f"{k}={val}"])
    run_openscad(scad_file, args, f"STL -> {out_path.relative_to(REPO_ROOT)}")


def render_png(
    export_part: str,
    out_path: Path,
    camera: str,
    imgsize: str = "1600,1200",
    colorscheme: str = "Tomorrow",
    viewall: bool = False,
    extra_defs: dict[str, object] | None = None,
) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    # NOTE: Do NOT pass --render (OpenSCAD 2021.01 strips color() under --render).
    args = [
        "-o", str(out_path),
        f"--imgsize={imgsize}",
        "--projection=p",
        f"--colorscheme={colorscheme}",
        f"--camera={camera}",
    ]
    if viewall:
        args.extend(["--autocenter", "--viewall"])
    args.extend(["-D", f'export_part="{export_part}"'])
    if extra_defs:
        for k, v in extra_defs.items():
            val = f'"{v}"' if isinstance(v, str) else str(v)
            args.extend(["-D", f"{k}={val}"])
    run_openscad(SHOWCASE_SCAD, args, f"PNG -> {out_path.relative_to(REPO_ROOT)}")


def build_showcase_banner() -> None:
    def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
        for cand in [
            rf"C:\Windows\Fonts\segoeui{'b' if bold else ''}.ttf",
            rf"C:\Windows\Fonts\arial{'bd' if bold else ''}.ttf",
        ]:
            if Path(cand).exists():
                return ImageFont.truetype(cand, size)
        return ImageFont.load_default()

    f_hdr = load_font(30, bold=True)
    f_sub = load_font(19, bold=False)
    f_cap = load_font(20, bold=True)
    f_cap_sub = load_font(15, bold=False)

    panels = [
        (
            RENDERS_DIR / "hero_laser_iso.png",
            "1. Phase 1: CoreXY Diode Laser",
            "360x330 mm area | 2040 + MGN12H | Honeycomb bed",
            (56, 189, 248),
        ),
        (
            RENDERS_DIR / "hero_plotter_iso.png",
            "2. Safe Pen & PCB Marker Plotter",
            "Quick-change dovetail | Zero-hazard calibration",
            (251, 191, 36),
        ),
        (
            RENDERS_DIR / "hero_pcb_cnc_3axis_iso.png",
            "3. Phase 2: 3-Axis PCB CNC Spindle",
            "3rd NEMA 17 + T8 leadscrew + ER11 + Z-probe",
            (74, 222, 128),
        ),
    ]

    pw, ph = 540, 440
    pad = 22
    top_h = 92
    cap_h = 68
    w = pad * 4 + pw * 3
    h = top_h + pad + cap_h + ph + pad

    banner = Image.new("RGB", (w, h), (13, 17, 23))
    draw = ImageDraw.Draw(banner)
    draw.rectangle([0, 0, w, top_h], fill=(22, 27, 34))
    draw.text(
        (pad, 14),
        "Modular CoreXY Desktop Tool Machine — 2-Axis Laser to 3-Axis PCB CNC",
        fill=(240, 246, 252),
        font=f_hdr,
    )
    draw.text(
        (pad, 52),
        "Zero-Cut 2040 Frame | MGN12H Linear Rails | Dual-Plane 10 mm CoreXY Belts | Quick-Change Dovetail Toolhead | Ender 3 V2 Printable",
        fill=(139, 148, 158),
        font=f_sub,
    )

    for idx, (img_path, title, sub, accent) in enumerate(panels):
        x0 = pad + idx * (pw + pad)
        y0 = top_h + pad
        draw.rectangle([x0, y0, x0 + pw, y0 + cap_h], fill=(30, 38, 50))
        draw.text((x0 + 14, y0 + 8), title, fill=accent, font=f_cap)
        draw.text((x0 + 14, y0 + 38), sub, fill=(203, 213, 225), font=f_cap_sub)
        with Image.open(img_path) as im:
            rgb = im.convert("RGB")
            # Tightly crop near-white OpenSCAD background whitespace so the machine fills each banner panel
            bg_mask = rgb.point(lambda p: 0 if p > 242 else 255).convert("L")
            bbox = bg_mask.getbbox()
            if bbox:
                pad_px = 24
                x_min = max(0, bbox[0] - pad_px)
                y_min = max(0, bbox[1] - pad_px)
                x_max = min(rgb.width, bbox[2] + pad_px)
                y_max = min(rgb.height, bbox[3] + pad_px)
                rgb = rgb.crop((x_min, y_min, x_max, y_max))
            fitted = ImageOps.contain(rgb, (pw, ph), method=Image.Resampling.LANCZOS)
            canvas = Image.new("RGB", (pw, ph), (245, 247, 250))
            canvas.paste(fitted, ((pw - fitted.width) // 2, (ph - fitted.height) // 2))
            banner.paste(canvas, (x0, y0 + cap_h))
        draw.rectangle([x0, y0, x0 + pw, y0 + cap_h + ph], outline=(48, 54, 61), width=2)

    out = RENDERS_DIR / "showcase_banner.png"
    banner.save(out, quality=95)
    print(f"[Pillow] Banner -> {out.relative_to(REPO_ROOT)}", flush=True)


def main() -> None:
    if not OPENSCAD_COM.exists():
        raise FileNotFoundError(f"OpenSCAD CLI not found at {OPENSCAD_COM}")

    # 1. Export all 17 printable STLs (Ender 3 V2 ready)
    printed_exports = [
        ("corner_riser_front_left", "01_corner_riser_front_left.stl"),
        ("corner_riser_front_right", "02_corner_riser_front_right.stl"),
        ("front_belt_tensioner_sled", "03_front_belt_tensioner_sled_x2.stl"),
        ("corner_riser_rear_left", "04_corner_riser_rear_left.stl"),
        ("corner_riser_rear_right", "05_corner_riser_rear_right.stl"),
        ("nema17_motor_mount_A", "06_nema17_motor_mount_A.stl"),
        ("nema17_motor_mount_B", "07_nema17_motor_mount_B.stl"),
        ("xy_gantry_joiner_left", "08_xy_gantry_joiner_left.stl"),
        ("xy_gantry_joiner_right", "09_xy_gantry_joiner_right.stl"),
        ("x_carriage_universal_plate", "10_x_carriage_universal_plate.stl"),
        ("toolhead_laser_mount_body", "11_toolhead_laser_mount_body.stl"),
        ("toolhead_laser_focus_slider", "12_toolhead_laser_focus_slider.stl"),
        ("toolhead_pen_plotter_mount", "13_toolhead_pen_plotter_mount.stl"),
        ("toolhead_z_axis_spindle_frame", "14_toolhead_z_axis_spindle_frame.stl"),
        ("toolhead_z_axis_spindle_clamp", "15_toolhead_z_axis_spindle_clamp.stl"),
        ("endstop_bracket_xy", "16_endstop_bracket_xy_x2.stl"),
        ("electronics_enclosure_base", "17_electronics_enclosure_base.stl"),
    ]
    skip_stl = "--png-only" in sys.argv
    if not skip_stl:
        for part_name, filename in printed_exports:
            export_stl(PRINTED_SCAD, part_name, PRINTED_STL_DIR / filename)

    # 2. Export 15 modular PBR STLs for docs/models/ (Three.js viewer)
    pbr_exports = [
        ("part_mdf_baseboard", "mdf_baseboard.stl"),
        ("part_honeycomb_bed", "honeycomb_bed.stl"),
        ("part_frame_extrusions_2040", "frame_extrusions_2040.stl"),
        ("part_frame_mgn12h_rails", "frame_mgn12h_rails.stl"),
        ("part_frame_printed_corners", "frame_printed_corners.stl"),
        ("part_frame_motors_pulleys", "frame_motors_pulleys.stl"),
        ("part_frame_electronics_box", "frame_electronics_box.stl"),
        ("part_belts_static_frame", "belts_static_frame.stl"),
        ("part_gantry_y_beam_rail", "gantry_y_beam_rail.stl"),
        ("part_gantry_y_printed_joiners", "gantry_y_printed_joiners.stl"),
        ("part_carriage_x_universal", "carriage_x_universal.stl"),
        ("part_tool_laser_module", "tool_laser_module.stl"),
        ("part_tool_pen_plotter", "tool_pen_plotter.stl"),
        ("part_tool_z_axis_frame", "tool_z_axis_frame.stl"),
        ("part_tool_z_spindle_carriage", "tool_z_spindle_carriage.stl"),
    ]
    if not skip_stl:
        for part_name, filename in pbr_exports:
            export_stl(SHOWCASE_SCAD, part_name, DOCS_MODELS_DIR / filename)

    # 3. Build 3 full-assembly showcase STLs by fast binary merging of modular PBR STLs
    static_parts = [
        (DOCS_MODELS_DIR / "mdf_baseboard.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "honeycomb_bed.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "frame_extrusions_2040.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "frame_mgn12h_rails.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "frame_printed_corners.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "frame_motors_pulleys.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "frame_electronics_box.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "belts_static_frame.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "gantry_y_beam_rail.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "gantry_y_printed_joiners.stl", (0.0, 0.0, 0.0)),
        (DOCS_MODELS_DIR / "carriage_x_universal.stl", (0.0, 0.0, 0.0)),
    ]
    merge_binstl(
        [*static_parts, (DOCS_MODELS_DIR / "tool_laser_module.stl", (0.0, 0.0, 0.0))],
        SHOWCASE_STL_DIR / "corexy_machine_laser.stl",
    )
    merge_binstl(
        [*static_parts, (DOCS_MODELS_DIR / "tool_pen_plotter.stl", (0.0, 0.0, 0.0))],
        SHOWCASE_STL_DIR / "corexy_machine_pen_plotter.stl",
    )
    merge_binstl(
        [
            *static_parts,
            (DOCS_MODELS_DIR / "tool_z_axis_frame.stl", (0.0, 0.0, 0.0)),
            (DOCS_MODELS_DIR / "tool_z_spindle_carriage.stl", (0.0, 0.0, -18.0)),
        ],
        SHOWCASE_STL_DIR / "corexy_machine_3axis_pcb_cnc.stl",
    )

    # 4. Render 6 high-resolution colored PNGs
    render_png(
        "scene_laser",
        RENDERS_DIR / "hero_laser_iso.png",
        camera="0,0,40,62,0,38,1050",
        viewall=True,
        extra_defs={"demo_x": 25, "demo_y": -20},
    )
    render_png(
        "scene_plotter",
        RENDERS_DIR / "hero_plotter_iso.png",
        camera="0,0,40,62,0,38,1050",
        viewall=True,
        extra_defs={"demo_x": -35, "demo_y": 15},
    )
    render_png(
        "scene_pcb_cnc",
        RENDERS_DIR / "hero_pcb_cnc_3axis_iso.png",
        camera="0,0,40,62,0,38,1050",
        viewall=True,
        extra_defs={"demo_x": 0, "demo_y": -10, "demo_z": 18},
    )
    render_png(
        "scene_rear_motors_closeup",
        RENDERS_DIR / "detail_corexy_rear_motors.png",
        camera="0,255,115,55,0,155,1020",
        extra_defs={"demo_x": 0, "demo_y": 20},
    )
    render_png(
        "scene_toolhead_closeup",
        RENDERS_DIR / "detail_modular_toolhead_closeup.png",
        camera="25,-65,110,64,0,34,540",
        extra_defs={"demo_x": 25, "demo_y": -20, "explode_tool": 28},
    )
    render_png(
        "scene_top_belts",
        RENDERS_DIR / "overview_top_belts.png",
        camera="0,15,90,0,0,0,100",
        viewall=True,
        extra_defs={"demo_x": 35, "demo_y": 10},
    )

    # 5. Build 3-panel wide showcase banner
    build_showcase_banner()
    print("All CAD assets built successfully.")


if __name__ == "__main__":
    main()
