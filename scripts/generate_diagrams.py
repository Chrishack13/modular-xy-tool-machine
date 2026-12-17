"""Generate high-resolution dark-theme engineering diagrams using Pillow:
  1. media/diagrams/wiring_schematic_mks_dlc32.png
  2. media/diagrams/wiring_schematic_stm32_grblhal.png
  3. media/diagrams/corexy_belt_routing_diagram.png
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REPO_ROOT = Path(__file__).resolve().parent.parent
DIAG_DIR = REPO_ROOT / "media" / "diagrams"

BG = (13, 17, 23)
PANEL = (22, 27, 34)
BOX = (30, 38, 50)
BORDER = (56, 68, 86)
TEXT = (240, 246, 252)
MUTED = (148, 163, 184)
CYAN = (56, 189, 248)
AMBER = (251, 191, 36)
GREEN = (74, 222, 128)
RED = (248, 113, 113)
PURPLE = (192, 132, 252)
BLUE = (96, 165, 250)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    cands = [
        rf"C:\Windows\Fonts\segoeui{'b' if bold else ''}.ttf",
        rf"C:\Windows\Fonts\consola{'b' if bold else ''}.ttf",
        rf"C:\Windows\Fonts\arial{'bd' if bold else ''}.ttf",
    ]
    for p in cands:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def mono(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    cands = [
        rf"C:\Windows\Fonts\consola{'b' if bold else ''}.ttf",
        rf"C:\Windows\Fonts\segoeui{'b' if bold else ''}.ttf",
    ]
    for p in cands:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def draw_header(draw: ImageDraw.ImageDraw, w: int, title: str, subtitle: str) -> None:
    draw.rectangle([0, 0, w, 92], fill=PANEL)
    draw.line([0, 92, w, 92], fill=BORDER, width=2)
    draw.text((28, 14), title, fill=TEXT, font=font(28, True))
    draw.text((28, 52), subtitle, fill=MUTED, font=font(17, False))


def draw_block(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    w: int,
    h: int,
    title: str,
    lines: list[str],
    accent: tuple[int, int, int] = CYAN,
) -> None:
    draw.rounded_rectangle([x, y, x + w, y + h], radius=10, fill=BOX, outline=accent, width=2)
    draw.rounded_rectangle([x, y, x + w, y + 36], radius=10, fill=(24, 31, 42))
    draw.rectangle([x, y + 24, x + w, y + 36], fill=(24, 31, 42))
    draw.line([x, y + 36, x + w, y + 36], fill=accent, width=1)
    draw.text((x + 12, y + 7), title, fill=accent, font=font(17, True))
    cy = y + 46
    for ln in lines:
        draw.text((x + 12, cy), ln, fill=TEXT, font=mono(14, False))
        cy += 22


def draw_wire(
    draw: ImageDraw.ImageDraw,
    pts: list[tuple[int, int]],
    col: tuple[int, int, int],
    label: str = "",
    lx: int = 0,
    ly: int = 0,
    width: int = 3,
) -> None:
    draw.line(pts, fill=col, width=width)
    for px, py in [pts[0], pts[-1]]:
        draw.ellipse([px - 4, py - 4, px + 4, py + 4], fill=col)
    if label:
        draw.rectangle([lx - 4, ly - 2, lx + len(label) * 8 + 8, ly + 18], fill=BG)
        draw.text((lx, ly), label, fill=col, font=mono(13, True))


def build_mks_dlc32_diagram() -> None:
    w, h = 1600, 1000
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)

    draw_header(
        d,
        w,
        "Primary Wiring Schematic — MKS DLC32 v2.1 (ESP32 + FluidNC)",
        "24V DC Bus | Emergency E-Stop | 2x CoreXY TMC2209 + Optional Phase 2 Z-Axis | GX16-4 Quick-Change Toolhead",
    )

    # Power Chain (Top Left -> Center)
    draw_block(
        d, 35, 125, 250, 150,
        "230V AC -> 24V 10A PSU",
        [
            "L / N / PE (Earth to frame)",
            "Output: +24V DC (240W)",
            "Output: GND (0V Common)",
            "Wire: 16 AWG Silicone",
        ],
        RED,
    )
    draw_block(
        d, 355, 125, 250, 150,
        "Emergency Stop (NC)",
        [
            "Latching Mushroom Switch",
            "Breaks +24V Main Feed",
            "Mounts Front-Left MDF",
            "Contact Rating: >=10A DC",
        ],
        AMBER,
    )
    draw_block(
        d, 35, 340, 250, 150,
        "Optional 24V->12V Buck",
        [
            "Only if using 12V Laser!",
            "Input: +24V / GND",
            "Output: +12V 5A -> GX16",
            "CRITICAL: Tie GNDs!",
        ],
        PURPLE,
    )

    # Main Controller Board (Center)
    draw_block(
        d, 675, 125, 430, 460,
        "MKS DLC32 v2.1 (ESP32 + FluidNC)",
        [
            "POWER IN : +24V / GND (16 AWG)",
            "------------------------------------",
            "X SLOT   : TMC2209 (Motor A - Left)",
            "           UART/Standalone 1/16, Vref=0.9V",
            "Y SLOT   : TMC2209 (Motor B - Right)",
            "           UART/Standalone 1/16, Vref=0.9V",
            "Z SLOT   : TMC2209 (Phase 2 Z-Axis)",
            "------------------------------------",
            "X-LIMIT  : GPIO 36 (NC Switch -> GND)",
            "Y-LIMIT  : GPIO 35 (NC Switch -> GND)",
            "Z-LIMIT  : GPIO 34 (Phase 2 Z-Max)",
            "PROBE    : GPIO 22 (Phase 2 PCB Clip)",
            "------------------------------------",
            "LASER    : 3-Pin JST (24V/12V | GND | PWM)",
            "           PWM = GPIO 32 (5 kHz TTL)",
            "USB/WIFI : USB-C + WebUI / LightBurn",
        ],
        CYAN,
    )

    # Motors & Endstops (Bottom Left / Center)
    draw_block(
        d, 35, 560, 270, 165,
        "NEMA 17 Motor A (Rear-Left)",
        [
            "CoreXY Equation: A = X + Y",
            "Coil A: 1A/1B (Red/Blue)",
            "Coil B: 2A/2B (Grn/Blk)",
            "20 AWG 4-Wire Shielded",
        ],
        CYAN,
    )
    draw_block(
        d, 345, 560, 270, 165,
        "NEMA 17 Motor B (Rear-Right)",
        [
            "CoreXY Equation: B = X - Y",
            "Stationary on MDF Rear",
            "Verify pairs w/ multimeter",
            "20 AWG 4-Wire Shielded",
        ],
        AMBER,
    )
    draw_block(
        d, 35, 765, 580, 145,
        "Limit Switches (Normally Closed - Fail-Safe)",
        [
            "X-Min Switch: Mounted on X-Gantry Left End -> COM + NC (22 AWG)",
            "Y-Min Switch: Mounted on Left Y-Rail Front -> COM + NC (22 AWG)",
            "Z-Max + PCB Z-Probe (Phase 2): Alligator clip on copper + bit",
        ],
        GREEN,
    )

    # GX16-4 Umbilical & Swappable Toolheads (Right Side)
    draw_block(
        d, 1175, 160, 385, 200,
        "GX16-4 Quick-Change Toolhead Plug",
        [
            "Pin 1: +24V (or +12V via Buck) [18AWG]",
            "Pin 2: GND Common Return       [18AWG]",
            "Pin 3: TTL PWM (GPIO32, 0-5V)  [22AWG]",
            "Pin 4: Z-Probe / Spare         [22AWG]",
            "Aux:   4-Pin JST-XH for Phase 2 Z Motor",
        ],
        GREEN,
    )
    draw_block(
        d, 1175, 410, 385, 175,
        "Toolhead 1: 5W/10W Diode Laser",
        [
            "Pins 1,2,3 -> Laser Driver Board",
            "FluidNC M4 Dynamic Power Mode",
            "Air Assist 12V/24V Fan/Pump",
            "Manual Z-Focus Dovetail (30 mm)",
        ],
        BLUE,
    )
    draw_block(
        d, 1175, 625, 385, 140,
        "Toolhead 2: Pen / PCB Plotter",
        [
            "Passive Spring-Loaded Marker",
            "Zero electrical power needed",
            "Ideal for Phase 1 calibration",
        ],
        AMBER,
    )
    draw_block(
        d, 1175, 795, 385, 150,
        "Toolhead 3 (Phase 2): 3-Axis PCB CNC",
        [
            "3rd NEMA 17 -> MKS Z-Slot",
            "775 / 300W ER11 Spindle -> MOSFET",
            "GX16 Pin 4 -> Copper PCB Z-Probe",
        ],
        PURPLE,
    )

    # Wiring Paths (routed cleanly through gutters — zero crossing over boxes!)
    # 24V & GND bus across top
    draw_wire(d, [(285, 175), (355, 175)], RED, "+24V", 300, 148)
    draw_wire(d, [(605, 175), (675, 175)], RED, "+24V", 622, 148)
    draw_wire(d, [(285, 295), (645, 295), (645, 215), (675, 215)], MUTED, "GND 16AWG", 440, 302, width=2)
    # 24V feed to optional 12V buck
    draw_wire(d, [(160, 275), (160, 340)], PURPLE, "24V", 170, 298)
    # 12V buck routed neatly under Motor A/B boxes along gutter Y=745 -> right gutter X=1130
    draw_wire(d, [(285, 445), (322, 445), (322, 745), (1130, 745), (1130, 250), (1175, 250)], PURPLE, "12V Opt.", 760, 750, width=2)

    # Motor A routed along gutter Y=535 -> X=635 -> X-Slot
    draw_wire(d, [(170, 560), (170, 530), (635, 530), (635, 260), (675, 260)], CYAN, "X-Slot 4-pin", 370, 505)
    # Motor B routed along gutter X=652 -> Y-Slot
    draw_wire(d, [(615, 645), (652, 645), (652, 345), (675, 345)], AMBER, "Y-Slot", 618, 695)
    # Limit switches routed into bottom of MKS box
    draw_wire(d, [(615, 835), (725, 835), (725, 585)], GREEN, "NC Limits + Probe", 625, 808)

    # Right side outputs to GX16 & Phase 2 Z-axis
    draw_wire(d, [(1105, 210), (1175, 210)], RED, "24V/GND", 1110, 185)
    draw_wire(d, [(1105, 495), (1145, 495), (1145, 285), (1175, 285)], CYAN, "PWM", 1110, 470)
    draw_wire(d, [(1105, 405), (1158, 405), (1158, 865), (1175, 865)], PURPLE, "Z-Step", 1110, 380)
    draw_wire(d, [(1367, 360), (1367, 410)], GREEN, "GX16", 1376, 376)

    # Legend bar at bottom
    d.rectangle([35, 930, 1105, 975], fill=PANEL, outline=BORDER, width=1)
    d.text(
        (55, 943),
        "SAFETY RULE: Never hot-plug stepper motors while powered. Always tie 12V buck GND to MKS DLC32 GND if using a 12V laser.",
        fill=AMBER,
        font=font(15, True),
    )

    out = DIAG_DIR / "wiring_schematic_mks_dlc32.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    print(f"[Diagram] -> {out.relative_to(REPO_ROOT)}")


def build_stm32_diagram() -> None:
    w, h = 1600, 980
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)

    draw_header(
        d,
        w,
        "STM32 Alternative Wiring — STM32F446RE Nucleo-64 / STM32F411 Black Pill + grblHAL",
        "Full 3.3V Logic Safety | CNC Shield v3 Modification | NPN/MOSFET 3.3V -> 5V Laser TTL Level Shifter",
    )

    draw_block(
        d, 40, 130, 340, 350,
        "STM32F446RE Nucleo / Black Pill",
        [
            "Firmware: grblHAL (STM32F4xx)",
            "CoreXY Kinematics Enabled",
            "3.3V Logic MCU (USB Virtual COM)",
            "--------------------------------",
            "PA10 / PB3  : X_STEP / Y_STEP",
            "PB4  / PB10 : X_DIR  / Y_DIR",
            "PA9         : STEPPERS_ENABLE",
            "PB5  / PA8  : Z_STEP / Z_DIR",
            "PC7  / PB6  : X_LIM / Y_LIM (NC)",
            "PA6         : Z_LIM (Phase 2)",
            "PA7 (TIM3)  : SPINDLE_PWM (3.3V)",
            "PC1         : Z_PROBE (Active Low)",
        ],
        CYAN,
    )

    draw_block(
        d, 460, 130, 370, 350,
        "CNC Shield v3 (3.3V Modded!)",
        [
            "CRITICAL: Disconnect 5V->VDD pin!",
            "Feed 3.3V from STM32 to Shield VDD",
            "so TMC2209/A4988 VIO = 3.3V safe.",
            "--------------------------------",
            "VMOT Bus  : +24V DC (100uF cap)",
            "X Driver  : CoreXY Motor A",
            "Y Driver  : CoreXY Motor B",
            "Z Driver  : Phase 2 Z-Axis",
            "Limit Pins: 100nF RC noise filter",
            "           to GND on X/Y/Z limits",
        ],
        AMBER,
    )

    draw_block(
        d, 910, 130, 650, 290,
        "3.3V -> 5V Laser TTL PWM Level Shifter (Required for Diode Lasers!)",
        [
            "Many 12V/24V diode lasers require >=4.5V TTL PWM for full 100% power.",
            "Build this 3-part buffer (or use a SN74AHCT125N / 74HCT14 IC):",
            "",
            "  STM32 PA7 (3.3V PWM) --[ 1k Ohm ]--+--> Gate/Base (2N7000 / 2N2222)",
            "                                     |    Source/Emitter -> GND",
            "  +5V Reg --[ 1k Ohm Pull-up ]-------+--> Drain/Collector -> Laser PWM",
            "  (Note: Use 2-stage or non-inverting 74HCT125 to avoid inverted PWM!)",
        ],
        GREEN,
    )

    draw_block(
        d, 910, 460, 650, 210,
        "Power Distribution (24V PSU + 5V Buck)",
        [
            "24V 10A PSU -> E-Stop -> CNC Shield VMOT (+24V) + 24V Laser Power",
            "24V -> 5V 2A Buck Converter -> STM32 5V_VIN + 5V Pull-up Rail",
            "All GNDs (PSU 0V, Buck GND, STM32 GND, Laser GND) bonded at star point.",
        ],
        RED,
    )

    draw_block(
        d, 40, 540, 790, 280,
        "Why Choose STM32 grblHAL vs MKS DLC32 (ESP32 FluidNC)?",
        [
            "MKS DLC32 v2.1 (Recommended Default):",
            "  + Zero soldering, built-in 24V->5V buck, native 5V laser port, Wi-Fi WebUI.",
            "  + Plug-and-play YAML config; ideal if you want fast mechanical progress.",
            "",
            "STM32F446RE / F411 (For Custom Embedded Control):",
            "  + You already know STM32! Ultra-deterministic hardware timers (100+ kHz).",
            "  + Easy to add custom hardware (e.g. OLED DRO, rotary encoder, CAN/UART).",
            "  - Requires external 3.3V/5V regulation + CNC Shield + TTL buffer.",
        ],
        PURPLE,
    )

    draw_block(
        d, 910, 710, 650, 110,
        "grblHAL Key Parameters (CoreXY + Laser Mode)",
        [
            "$32=1 (Laser Mode)   $30=1000 (Max PWM)   $100=80.0 (X steps/mm)",
            "$101=80.0 (Y steps/mm)   $102=400.0 (Z T8x8)   $22=1 (Homing Enable)",
        ],
        BLUE,
    )

    draw_wire(d, [(380, 250), (460, 250)], CYAN, "3.3V IO", 388, 226)
    # Route PA7 PWM cleanly underneath the CNC Shield box (gutter Y=502)
    draw_wire(d, [(210, 480), (210, 508), (875, 508), (875, 270), (910, 270)], GREEN, "PA7 PWM (3.3V)", 520, 498)
    draw_wire(d, [(910, 540), (855, 540), (855, 320), (830, 320)], RED, "+24V", 858, 420)

    d.rectangle([40, 865, 1560, 935], fill=PANEL, outline=BORDER, width=1)
    d.text(
        (60, 888),
        "TIP: If you use an STM32F446RE Nucleo-64, its Arduino Uno headers fit a modified CNC Shield v3 directly once the 5V pin is bent out!",
        fill=CYAN,
        font=font(16, True),
    )

    out = DIAG_DIR / "wiring_schematic_stm32_grblhal.png"
    img.save(out)
    print(f"[Diagram] -> {out.relative_to(REPO_ROOT)}")


def build_belt_routing_diagram() -> None:
    w, h = 1500, 1120
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)

    draw_header(
        d,
        w,
        "Dual-Plane Orthogonal CoreXY Belt Routing Blueprint (Top-Down View)",
        "Upper Plane A (Cyan, Z = 138 mm) | Lower Plane B (Amber, Z = 120 mm) | Zero Belt Twist | 18 mm Plane Clearance",
    )

    # Coordinate transform: machine X in [-320..+320], Y in [-290..+320] -> canvas
    cx, cy = 560, 620
    scale = 1.45

    def to_px(mx: float, my: float) -> tuple[int, int]:
        # +X right, +Y up on screen
        return (int(cx + mx * scale), int(cy - my * scale))

    # Draw MDF boundary
    p1 = to_px(-300, 300)
    p2 = to_px(300, -300)
    d.rectangle([p1[0], p1[1], p2[0], p2[1]], fill=(36, 30, 24), outline=(140, 105, 65), width=3)

    # Draw Honeycomb Bed
    b1 = to_px(-200, 175)
    b2 = to_px(200, -225)
    d.rectangle([b1[0], b1[1], b2[0], b2[1]], fill=(24, 28, 34), outline=(90, 100, 115), width=2)
    d.text((b1[0] + 15, b1[1] + 12), "400x400 mm Honeycomb Laser Bed (360x330 mm Working Envelope)", fill=MUTED, font=font(14, True))

    # Draw 2040 Frame Extrusions
    ext_color = (70, 80, 95)
    for (x0, y0, x1, y1) in [
        (-270, 250, -250, -250),
        (250, 250, 270, -250),
        (-250, -230, 250, -250),
        (-250, 250, 250, 230),
        (-250, 10, 250, -10),  # Gantry at Y=0
    ]:
        q1 = to_px(x0, y0)
        q2 = to_px(x1, y1)
        d.rectangle([q1[0], q1[1], q2[0], q2[1]], fill=ext_color, outline=(130, 145, 165), width=1)

    # Motor bodies
    for mx, name, col in [(-190, "Motor A", CYAN), (190, "Motor B", AMBER)]:
        m1 = to_px(mx - 21, 276 + 21)
        m2 = to_px(mx + 21, 276 - 21)
        d.rectangle([m1[0], m1[1], m2[0], m2[1]], fill=BOX, outline=col, width=2)
        mp = to_px(mx, 312)
        d.text((mp[0] - 34, mp[1]), name, fill=col, font=font(15, True))

    # X-Carriage at (0, 0)
    c1 = to_px(-36, -23)
    c2 = to_px(36, 32)
    d.rectangle([c1[0], c2[1], c2[0], c1[1]], fill=(20, 75, 105), outline=CYAN, width=2)
    d.text((to_px(-30, -34)[0], to_px(-30, -34)[1]), "X-Carriage", fill=TEXT, font=font(13, True))

    # Belt A (Cyan, Z=138) path — drawn 2 px higher on horizontal crossover spans so both planes stay visible!
    def to_px_a(mx: float, my: float) -> tuple[int, int]:
        px, py = to_px(mx, my)
        return (px, py - 2)

    def to_px_b(mx: float, my: float) -> tuple[int, int]:
        px, py = to_px(mx, my)
        return (px, py + 2)

    belt_a_pts = [
        to_px_a(-196.37, 276),
        to_px_a(-196.37, 256.37),
        to_px_a(-202.74, 250),
        to_px_a(-260, 250),
        to_px_a(-266.37, 243.63),
        to_px_a(-266.37, -242),
        to_px_a(-253.63, -242),
        to_px_a(-253.63, 19.63),
        to_px_a(-247.26, 26),
        to_px_a(-18, 26),
    ]
    belt_a_pts2 = [
        to_px_a(18, 26),
        to_px_a(247.26, 26),
        to_px_a(253.63, 32.37),
        to_px_a(253.63, 243.63),
        to_px_a(247.26, 250),
        to_px_a(-177.26, 250),
        to_px_a(-183.63, 256.37),
        to_px_a(-183.63, 276),
    ]
    d.line(belt_a_pts, fill=CYAN, width=4)
    d.line(belt_a_pts2, fill=CYAN, width=4)

    # Belt B (Amber, Z=120) path
    belt_b_pts = [
        to_px_b(196.37, 276),
        to_px_b(196.37, 256.37),
        to_px_b(202.74, 250),
        to_px_b(260, 250),
        to_px_b(266.37, 243.63),
        to_px_b(266.37, -242),
        to_px_b(253.63, -242),
        to_px_b(253.63, 19.63),
        to_px_b(247.26, 26),
        to_px_b(18, 26),
    ]
    belt_b_pts2 = [
        to_px_b(-18, 26),
        to_px_b(-247.26, 26),
        to_px_b(-253.63, 32.37),
        to_px_b(-253.63, 243.63),
        to_px_b(-247.26, 250),
        to_px_b(177.26, 250),
        to_px_b(183.63, 256.37),
        to_px_b(183.63, 276),
    ]
    d.line(belt_b_pts, fill=AMBER, width=3)
    d.line(belt_b_pts2, fill=AMBER, width=3)

    # Legend at bottom-left of frame
    leg1 = to_px(-270, -275)
    d.text((leg1[0], leg1[1]), "CYAN = Belt A (Z=138mm Upper)    |    AMBER = Belt B (Z=120mm Lower)", fill=TEXT, font=font(14, True))

    # Draw all Pulley circles
    pulleys = [
        (-190, 276, CYAN), (-202.74, 256.37, CYAN), (-177.26, 256.37, CYAN),
        (190, 276, AMBER), (202.74, 256.37, AMBER), (177.26, 256.37, AMBER),
        (-260, -242, CYAN), (260, -242, AMBER),
        (-260, 243.63, CYAN), (-247.26, 243.63, AMBER),
        (260, 243.63, AMBER), (247.26, 243.63, CYAN),
        (-247.26, 19.63, CYAN), (-247.26, 32.37, AMBER),
        (247.26, 19.63, AMBER), (247.26, 32.37, CYAN),
    ]
    for px, py, col in pulleys:
        pt = to_px(px, py)
        d.ellipse([pt[0] - 8, pt[1] - 8, pt[0] + 8, pt[1] + 8], fill=BG, outline=col, width=3)

    # Annotations on Right Panel
    draw_block(
        d, 1050, 140, 415, 250,
        "CoreXY Kinematics Equations",
        [
            "Delta_X = 0.5 * (Delta_A + Delta_B)",
            "Delta_Y = 0.5 * (Delta_A - Delta_B)",
            "",
            "20T GT2 Pulley = 40.0 mm / rev",
            "1.8 deg Stepper (200 steps/rev)",
            "1/16 Microstepping = 3200 steps/rev",
            "Resolution: 80.0 steps/mm (0.0125 mm)",
            "Belt Width: 10 mm GT2 Fiberglass",
        ],
        CYAN,
    )
    draw_block(
        d, 1050, 420, 415, 260,
        "Why Dual-Plane Orthogonal?",
        [
            "1. Belt A runs strictly at Z = 138 mm.",
            "2. Belt B runs strictly at Z = 120 mm.",
            "3. Zero belt twisting or crossing rub!",
            "4. Both motors stay stationary at rear:",
            "   zero moving motor mass on gantry.",
            "5. Dual Y-drive prevents racking during",
            "   Phase 2 PCB milling cuts.",
            "6. Front Tensioner Sleds adjust slack.",
        ],
        AMBER,
    )
    draw_block(
        d, 1050, 710, 415, 220,
        "Pulley & Belt Checklist",
        [
            "2x 20T Drive Pulleys (5 mm bore)",
            "8x 20T Flanged Toothed Idlers (5 mm)",
            "4x 20T Flanged Smooth Idlers (5 mm)",
            "Total Belt Length: ~5.2 m (buy 6 m)",
            "Both belts MUST be equal tension!",
            "Verify square diagonals within 0.5 mm.",
        ],
        GREEN,
    )

    out = DIAG_DIR / "corexy_belt_routing_diagram.png"
    img.save(out)
    print(f"[Diagram] -> {out.relative_to(REPO_ROOT)}")


def main() -> None:
    build_mks_dlc32_diagram()
    build_stm32_diagram()
    build_belt_routing_diagram()
    print("All diagrams generated successfully.")


if __name__ == "__main__":
    main()
