// =============================================================================
// Modular CoreXY Desktop Tool Machine — All 17 3D-Printable Parts
// Designed for Ender 3 V2 (220x220x250 mm bed). Max part dimension <= 180 mm.
// Print in PETG (preferred for motor/laser mounts) or PLA+ (0.20mm, 4-5 walls, 40% gyroid).
// =============================================================================

include <params.scad>

// Default CLI dispatch target ("all_plate" renders preview grid; build_assets.py overrides export_part)
export_part = "all_plate";

// -----------------------------------------------------------------------------
// Reusable Primitive Helpers
// -----------------------------------------------------------------------------
module rbox(x, y, z, r=2) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*(x/2 - r), sy*(y/2 - r), 0])
                cylinder(r=r, h=z, $fn=16);
    }
}

module hex_nut_trap(af=M5_NUT_AF, h=M5_NUT_H) {
    cylinder(d=af / cos(30), h=h, $fn=6);
}

module m5_flange_hole(h=10) {
    cylinder(d=M5_HOLE, h=h, $fn=20);
}

module nema17_bolt_pattern(h=10, d=M3_HOLE) {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx*15.5, sy*15.5, 0])
            cylinder(d=d, h=h, $fn=20);
    translate([0, 0, -0.5])
        cylinder(d=23.0, h=h+1, $fn=36); // NEMA 17 pilot boss clearance
}

module dovetail_male(w_bot=DOVETAIL_W_BOT, w_top=DOVETAIL_W_TOP, d=DOVETAIL_D, h=DOVETAIL_H) {
    linear_extrude(height=h)
        polygon([
            [-w_bot/2, 0],
            [ w_bot/2, 0],
            [ w_top/2, d],
            [-w_top/2, d]
        ]);
}

// -----------------------------------------------------------------------------
// 1 & 2. Front Corner Risers (Left & Right) — Bolt 2040 Frame to MDF Base
// Also hold the sliding Front Belt Tensioner Sled (Part 3).
// Local origin: (X_ext_center, Y_front_center, Z=0 MDF top)
// -----------------------------------------------------------------------------
module corner_riser_front(side = -1) {
    // side = -1 (Left, Plane A at Z=138), side = +1 (Right, Plane B at Z=120)
    z_idler = (side == -1) ? Z_PLANE_A : Z_PLANE_B;
    tower_top_z = z_idler + 14;

    difference() {
        union() {
            // Base foot flange bolted to MDF (4x M5 wood/T-nut screws)
            translate([0, 0, 0])
                rbox(56, 60, 8, r=3);

            // Structural riser column supporting X-Y 2040 junction (Z=0..50)
            translate([0, 0, 0])
                rbox(36, 44, FRAME_Z_BOT, r=2);

            // Outer gusset cradling Y-rail side (X = side*10..side*18, Z=50..90)
            translate([side*14, 0, FRAME_Z_BOT - 2])
                rbox(8, 44, EXT_H + 2, r=2);

            // Front end cap / tensioner housing tower (sits cleanly in front of 2040 at Y=-18..-34)
            translate([0, -22, 0])
                rbox(34, 24, tower_top_z, r=3);

            // Lateral flange along front crossbar (X inward)
            translate([-side*24, 0, FRAME_Z_BOT - 12])
                rbox(28, 28, 12, r=2);
        }

        // MDF mounting holes (4 corners on foot)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx*21, sy*22, -0.5])
                cylinder(d=M5_HOLE, h=12, $fn=20);
        }

        // Tensioner sled pocket at front (open forward along -Y, pocket at z_idler)
        translate([-11, -35, z_idler - 10])
            cube([22, 26, 20]);

        // M5 tensioning screw hole through front face of tower
        translate([0, -35, z_idler])
            rotate([-90, 0, 0])
                cylinder(d=M5_HOLE, h=30, $fn=20);

        // 2040 clamping bolt holes (into Y-extrusion end and front crossbar)
        translate([0, 0, FRAME_Z_BOT - 6])
            cylinder(d=M5_HOLE, h=20, $fn=20);
        translate([-side*26, 0, FRAME_Z_BOT - 14])
            cylinder(d=M5_HOLE, h=20, $fn=20);
        translate([side*10, -10, FRAME_Z_BOT + 10])
            rotate([0, 90, 0])
                cylinder(d=M5_HOLE, h=20, center=true, $fn=20);
        translate([side*10, 10, FRAME_Z_BOT + 30])
            rotate([0, 90, 0])
                cylinder(d=M5_HOLE, h=20, center=true, $fn=20);
    }
}

// -----------------------------------------------------------------------------
// 3. Front Belt Tensioner Sled (print 2x)
// Slides along Y inside Front Corner Riser pocket; holds M5 flanged idler.
// Local origin: center of idler axis, bottom at Z = -9.5
// -----------------------------------------------------------------------------
module front_belt_tensioner_sled() {
    difference() {
        union() {
            // U-clevis body
            translate([0, 0, -9.2])
                rbox(21.2, 24, 18.4, r=2);
        }
        // Horizontal slot for 20T flanged idler (height 14.6 mm)
        translate([-12, -14, -7.4])
            cube([24, 24, 14.8]);
        // M5 idler axle vertical hole
        translate([0, 0, -10])
            cylinder(d=M5_HOLE, h=20, $fn=24);
        // Captive M5 hex nut trap at rear of sled for tensioning bolt
        translate([0, 9, 0])
            rotate([-90, 0, 0])
                hex_nut_trap(M5_NUT_AF, 5.0);
        translate([0, 5, 0])
            rotate([-90, 0, 0])
                cylinder(d=M5_HOLE, h=10, $fn=20);
    }
}

// -----------------------------------------------------------------------------
// 4 & 5. Rear Corner Riser & Dual-Plane Idler Stack (Left & Right)
// Supports rear Y extrusion + rear crossbar + stacked Plane A & Plane B idlers.
// Local origin: (X_ext_center, Y_rear_center=240, Z=0 MDF top)
// -----------------------------------------------------------------------------
module corner_riser_rear(side = -1) {
    // side = -1 (Left): Outer idler at (0, +3.63, Z=138), Inner at (+12.74, +3.63, Z=120)
    // side = +1 (Right): Outer idler at (0, +3.63, Z=120), Inner at (-12.74, +3.63, Z=138)
    z_outer = (side == -1) ? Z_PLANE_A : Z_PLANE_B;
    z_inner = (side == -1) ? Z_PLANE_B : Z_PLANE_A;
    top_z   = max(z_outer, z_inner) + 14;
    dx_in   = -side * (REAR_INNER_IDLER_X - 260) * -1; // Wait: Left inner X=-247.26 -> dx=+12.74; Right inner X=+247.26 -> dx=-12.74
    // Let's write dx_in explicitly:
    inner_dx = (side == -1) ? 12.74 : -12.74;
    dy_idler = REAR_CORNER_Y - REAR_Y; // 243.63 - 240 = +3.63

    difference() {
        union() {
            // Base foot bolted to MDF
            rbox(60, 62, 8, r=3);
            // Main support pillar under 2040 junction (Z=0..50)
            rbox(36, 44, FRAME_Z_BOT, r=2);
            // Rear/Inner gusset rising past extrusions to support dual idler bridge
            translate([inner_dx/2, dy_idler + 2, 0])
                rbox(44, 34, top_z, r=3);
            // Lateral crossbar support flange
            translate([-side*24, 0, FRAME_Z_BOT - 12])
                rbox(28, 28, 12, r=2);
        }

        // MDF mounting holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx*22, sy*23, -0.5])
                cylinder(d=M5_HOLE, h=12, $fn=20);
        }

        // Cutout pocket for Outer Idler (at dx=0, dy=+3.63, z=z_outer)
        translate([0, dy_idler, z_outer])
            cylinder(r=12.5, h=15.0, center=true, $fn=32);
        translate([-side*14, dy_idler - 14, z_outer - 7.5])
            cube([28, 28, 15.0]);
        translate([0, dy_idler, z_outer - 16])
            cylinder(d=M5_HOLE, h=32, $fn=24);

        // Cutout pocket for Inner Idler (at dx=inner_dx, dy=+3.63, z=z_inner)
        translate([inner_dx, dy_idler, z_inner])
            cylinder(r=12.5, h=15.0, center=true, $fn=32);
        translate([inner_dx - (side == -1 ? 2 : 26), dy_idler - 14, z_inner - 7.5])
            cube([28, 28, 15.0]);
        translate([inner_dx, dy_idler, z_inner - 16])
            cylinder(d=M5_HOLE, h=32, $fn=24);

        // 2040 extrusion clearance (so corner housing doesn't collide with Y=240 crossbar)
        // Crossbar spans Y in [-10, +10], Z in [50, 90] locally; Y rail spans X in [-10, +10], Z in [50, 90]
        translate([-10.2, -10.2, FRAME_Z_BOT])
            cube([20.4, 20.4, EXT_H + 0.5]);
        translate([side == -1 ? -10 : -40, -10.2, FRAME_Z_BOT])
            cube([50, 20.4, EXT_H + 0.5]);
    }
}

// -----------------------------------------------------------------------------
// 6 & 7. Rear NEMA 17 Motor Mounts (Motor A Left / Motor B Right)
// Bolts to MDF + braces against Rear Crossbar (Y=240..250).
// Holds upright NEMA 17 + 2x M5 flanged guide idlers for 180-deg belt wrap.
// Local origin: (motor X, motor Y = 276, Z = 0 MDF top)
// -----------------------------------------------------------------------------
module nema17_motor_mount(is_A = true) {
    face_z   = is_A ? MOTOR_A_FACE_Z : MOTOR_B_FACE_Z; // 120 or 102
    z_plane  = is_A ? Z_PLANE_A : Z_PLANE_B;           // 138 or 120
    dy_cross = REAR_Y - MOTOR_POS_Y;                   // 240 - 276 = -36
    dy_guide = MOTOR_GUIDE_Y - MOTOR_POS_Y;            // 256.37 - 276 = -19.63
    dx_guide = 2 * PULLEY_PITCH_R;                     // 12.74

    difference() {
        union() {
            // Wide MDF base flange
            translate([0, -12, 0])
                rbox(76, 84, 8, r=3);

            // Motor pedestal block (Z = 0..face_z) shifted -3 mm forward so rear edge stays flush inside 600 mm MDF
            translate([0, -3, 0])
                rbox(56, 50, face_z, r=3);

            // Twin guide-idler bridge arms forward toward rear crossbar
            translate([0, dy_guide, 0])
                rbox(56, 26, z_plane + 12, r=3);

            // Forward tie bracket bolting into rear 2040 crossbar (at Y = dy_cross + 10 = -26)
            translate([0, dy_cross + 15, FRAME_Z_BOT + 4])
                rbox(56, 14, 34, r=2);
        }

        // Hollow internal recess for NEMA 17 body (43x43 mm from Z=-1 up to face_z - 6)
        translate([-22, -22, -1])
            cube([44, 44, face_z - 5]);
        // Rear access slot for NEMA 17 JST connector cable
        translate([-10, 15, -1])
            cube([20, 16, 40]);

        // NEMA 17 mounting plate hole pattern on top face (Z = face_z - 6 .. face_z)
        translate([0, 0, face_z - 6.5])
            nema17_bolt_pattern(h=8, d=M3_HOLE);

        // Twin guide-idler clevis slots at (dx = +-12.74, dy = -19.63, Z = z_plane)
        for (sx = [-1, 1]) {
            translate([sx * dx_guide, dy_guide, z_plane])
                cylinder(r=12.5, h=15.0, center=true, $fn=32);
            translate([sx * dx_guide - 12, dy_guide - 16, z_plane - 7.5])
                cube([24, 32, 15.0]);
            translate([sx * dx_guide, dy_guide, z_plane - 16])
                cylinder(d=M5_HOLE, h=32, $fn=24);
        }

        // MDF base mounting bolts
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx*30, -12 + sy*34, -0.5])
                cylinder(d=M5_HOLE, h=12, $fn=20);
        }

        // Rear 2040 crossbar M5 T-nut mounting holes
        for (sx = [-1, 1]) {
            translate([sx*18, dy_cross + 15, FRAME_Z_BOT + 20])
                rotate([90, 0, 0])
                    cylinder(d=M5_HOLE, h=20, center=true, $fn=20);
        }
    }
}

// -----------------------------------------------------------------------------
// 8 & 9. XY Gantry Joiners (Left & Right)
// Connects Y-MGN12H carriage block (Z=103) to X-gantry 2040 (Z=110..150)
// and supports the pair of staggered CoreXY idlers behind the beam.
// Local origin: (X = side*260, Y = gY, Z = Y_CAR_Z_TOP = 103)
// -----------------------------------------------------------------------------
module xy_gantry_joiner(side = -1) {
    // side = -1 (Left): Front idler A at Z=138, Rear idler B at Z=120
    // side = +1 (Right): Front idler B at Z=120, Rear idler A at Z=138
    z_front = (side == -1) ? Z_PLANE_A : Z_PLANE_B;
    z_rear  = (side == -1) ? Z_PLANE_B : Z_PLANE_A;
    dx_idler = (side == -1) ? (JOINER_IDLER_X * -1 + 260) : (JOINER_IDLER_X - 260);
    // Wait: Left X=-260, Left joiner idler X=-247.26 -> dx = +12.74
    // Right X=+260, Right joiner idler X=+247.26 -> dx = -12.74
    idler_dx = -side * 12.74;
    z_off    = Y_CAR_Z_TOP; // 103

    difference() {
        union() {
            // Base plate bolting onto MGN12H carriage (4x M3 holes, 20x20 mm pattern)
            translate([0, 0, 0])
                rbox(36, 48, 7, r=2);

            // End-cap flange clamping X-gantry 2040 end (at X_local = -side*10..-side*2, Z=7..47 -> world Z=110..150)
            translate([side*6, 0, 7])
                rbox(18, 28, 42, r=2);

            // Rear idler arm extending back to Y = +36 (world gY+36)
            translate([idler_dx, 20, 7])
                rbox(24, 38, 45, r=3);
        }

        // 4x M3 holes for MGN12H carriage (20 x 20 mm)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx*10, sy*10, -0.5])
                cylinder(d=M3_HOLE, h=12, $fn=20);
        }

        // X-gantry 2040 end-mount M5 holes (into 2040 end or side T-slot at Z_world=120, 140)
        for (zw = [120, 140]) {
            translate([side*6, 0, zw - z_off])
                rotate([0, 90, 0])
                    cylinder(d=M5_HOLE, h=24, center=true, $fn=20);
        }

        // Front idler pocket (dy = +19.63, z_world = z_front)
        translate([idler_dx, JOINER_FRONT_IDLER_Y, z_front - z_off])
            cylinder(r=12.5, h=15.0, center=true, $fn=32);
        translate([idler_dx - 13, JOINER_FRONT_IDLER_Y - 12, z_front - z_off - 7.5])
            cube([26, 24, 15.0]);
        translate([idler_dx, JOINER_FRONT_IDLER_Y, z_front - z_off - 16])
            cylinder(d=M5_HOLE, h=32, $fn=24);

        // Rear idler pocket (dy = +32.37, z_world = z_rear)
        translate([idler_dx, JOINER_REAR_IDLER_Y, z_rear - z_off])
            cylinder(r=12.5, h=15.0, center=true, $fn=32);
        translate([idler_dx - 13, JOINER_REAR_IDLER_Y - 12, z_rear - z_off - 7.5])
            cube([26, 24, 15.0]);
        translate([idler_dx, JOINER_REAR_IDLER_Y, z_rear - z_off - 16])
            cylinder(d=M5_HOLE, h=32, $fn=24);
    }
}

// -----------------------------------------------------------------------------
// 10. Universal Quick-Change X-Carriage Plate
// Bolts to front X-MGN12H carriage (at Y=-23, Z=120), provides 45-deg dovetail
// + 4x M5 grid on front, and arches cleanly over X-gantry (Z=152..160) to clamp
// Belt A (Z=138) and Belt B (Z=120) at Y=+26!
// Local origin: (tX, gY, Z=0)
// -----------------------------------------------------------------------------
module x_carriage_universal_plate() {
    difference() {
        union() {
            // Front vertical mounting plate (Y in [-32, -23], Z in [90, 162])
            translate([-X_PLATE_W/2, -32, 90])
                cube([X_PLATE_W, X_PLATE_T, 72]);

            // Over-the-top gantry bridge (Y in [-32, +32], Z in [153, 162])
            translate([-26, -32, 153])
                cube([52, 64, 9]);

            // Rear belt clamp tower (Y in [+20, +34], Z in [110, 162])
            translate([-24, 20, 110])
                cube([48, 14, 52]);

            // Cable tie / GX16 bracket ear on top-right
            translate([26, -24, 153])
                cube([14, 20, 9]);
        }

        // 4x M3 countersunk holes for X-MGN12H block (20x20 mm centered at Z=120)
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx*10, -33, 120 + sz*10])
                rotate([-90, 0, 0])
                    cylinder(d=M3_HOLE, h=14, $fn=20);
        }

        // Female 45-deg dovetail quick-change slot on front face (Z=100..152)
        translate([0, -32.1, 100])
            dovetail_male(DOVETAIL_W_BOT + FIT_TOL*2, DOVETAIL_W_TOP + FIT_TOL*2, DOVETAIL_D, DOVETAIL_H + 1);

        // 40x40 mm M5 universal bolt grid + captive hex nut pockets (centered at Z=126)
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx*20, -33, 126 + sz*20])
                rotate([-90, 0, 0]) {
                    cylinder(d=M5_HOLE, h=14, $fn=20);
                    translate([0, 0, 5.2])
                        hex_nut_trap(M5_NUT_AF, 5.0);
                }
        }

        // Center quick-lock M5 thumbscrew hole
        translate([0, -33, 145])
            rotate([-90, 0, 0]) {
                cylinder(d=M5_HOLE, h=14, $fn=20);
                translate([0, 0, 5.2])
                    hex_nut_trap(M5_NUT_AF, 5.0);
            }

        // Rear Belt A (Z=138) & Belt B (Z=120) clamp slots (Y=25..27, clamped by M3 bolts)
        for (zb = [Z_PLANE_A, Z_PLANE_B]) {
            translate([-25, 25.0, zb - 5.5])
                cube([50, 2.2, 11.0]);
            for (sx = [-14, 14]) {
                translate([sx, 19, zb])
                    rotate([-90, 0, 0])
                        cylinder(d=M3_HOLE, h=16, $fn=20);
            }
        }

        // Cable tie slots on top ear
        translate([33, -14, 152])
            cylinder(d=M4_HOLE, h=12, $fn=16);
    }
}

// -----------------------------------------------------------------------------
// 11. Modular Diode Laser Mount Body (slides onto Universal X-Carriage)
// Local origin: (0, 0, 0) = back center aligned to X-carriage front face (Y=-32, Z=126)
// -----------------------------------------------------------------------------
module toolhead_laser_mount_body() {
    difference() {
        union() {
            // Back plate with 40x40 M5 slots
            translate([-30, -8, -32])
                cube([60, 8, 64]);
            // Male dovetail tongue engaging X-carriage
            translate([0, 0, -26])
                dovetail_male(DOVETAIL_W_BOT, DOVETAIL_W_TOP, DOVETAIL_D - 0.3, DOVETAIL_H);
            // Vertical linear guide rail block for focus slider
            translate([-22, -22, -32])
                cube([44, 14, 64]);
        }
        // 40x40 mm M5 bolt holes
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx*20, -10, sz*20])
                rotate([-90, 0, 0])
                    cylinder(d=M5_HOLE, h=12, $fn=20);
        }
        // Front dovetail track for focus slider
        translate([0, -22.1, -33])
            dovetail_male(26 + FIT_TOL*2, 32 + FIT_TOL*2, 6, 66);
        // Side M4 thumb-lock screw for manual Z-focus lock
        translate([15, -15, 0])
            rotate([0, 90, 0])
                cylinder(d=M4_HOLE, h=16, $fn=20);
    }
}

// -----------------------------------------------------------------------------
// 12. Modular Laser Focus Slider + Universal 33/40mm Heatsink Clamp + Air Assist
// Local origin: mates onto toolhead_laser_mount_body front (Y=-22)
// -----------------------------------------------------------------------------
module toolhead_laser_focus_slider() {
    difference() {
        union() {
            // Slider backing plate + male dovetail
            translate([-24, -8, -34])
                cube([48, 8, 68]);
            translate([0, 0, -34])
                dovetail_male(26, 32, 5.7, 68);
            // Wrap-around U-cradle for 40x40 mm (or 33x33 w/ spacer) laser module
            translate([-25, -52, -34])
                cube([50, 44, 68]);
            // Air-assist nozzle clip boss at bottom front
            translate([-8, -56, -42])
                cube([16, 12, 12]);
        }
        // Central 40.5x40.5 mm cavity for diode laser heatsink
        translate([-20.3, -48.3, -35])
            cube([40.6, 40.6, 70]);
        // Front clamping gap so M4 bolts pinch heatsink snugly
        translate([-2, -55, -35])
            cube([4, 10, 70]);
        // 2x M4 pinch bolt holes
        for (sz = [-18, 18]) {
            translate([-26, -50, sz])
                rotate([0, 90, 0])
                    cylinder(d=M4_HOLE, h=52, $fn=20);
        }
        // Rear 33x33 / 40x40 laser backplate M3 mounting holes
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx*14, -9, sz*14])
                rotate([-90, 0, 0])
                    cylinder(d=M3_HOLE, h=12, $fn=20);
        }
        // Air-assist 6mm OD pneumatic tube bore (angled toward focal spot)
        translate([0, -52, -37])
            rotate([35, 0, 0])
                cylinder(d=6.2, h=22, center=true, $fn=20);
    }
}

// -----------------------------------------------------------------------------
// 13. Modular Spring-Loaded Pen / PCB Etch-Resist Marker Plotter
// Local origin: (0, 0, 0) mates to X-carriage front face (Y=-32, Z=126)
// -----------------------------------------------------------------------------
module toolhead_pen_plotter_mount() {
    difference() {
        union() {
            // Quick-change backplate + male dovetail
            translate([-30, -8, -32])
                cube([60, 8, 64]);
            translate([0, 0, -26])
                dovetail_male(DOVETAIL_W_BOT, DOVETAIL_W_TOP, DOVETAIL_D - 0.3, DOVETAIL_H);
            // Vertical linear guide column for spring-loaded marker sleeve
            translate([-14, -44, -44])
                cube([28, 36, 80]);
            // Top spring preload cap ear
            translate([-12, -40, 36])
                cube([24, 24, 6]);
        }
        // 40x40 M5 bolts
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx*20, -10, sz*20])
                rotate([-90, 0, 0])
                    cylinder(d=M5_HOLE, h=12, $fn=20);
        }
        // Ø16.5 mm smooth bore for Sharpie / PCB resist marker or spring sleeve
        translate([0, -28, -45])
            cylinder(d=16.5, h=84, $fn=32);
        // Side slot for vertical travel pin + M3 clamp screw
        translate([-2.5, -45, -36])
            cube([5, 16, 62]);
    }
}

// -----------------------------------------------------------------------------
// 14. Phase 2 Upgrade: Motorized 3-Axis Z-Actuator Frame
// Mounts 3rd NEMA 17 + T8 leadscrew + 2x Ø8x150 mm smooth rods.
// Local origin: (0, 0, 0) mates to X-carriage front face (Y=-32, Z=126)
// -----------------------------------------------------------------------------
module toolhead_z_axis_spindle_frame() {
    difference() {
        union() {
            // Heavy reinforced quick-change backplate + dovetail
            translate([-34, -10, -45])
                cube([68, 10, 95]);
            translate([0, 0, -26])
                dovetail_male(DOVETAIL_W_BOT, DOVETAIL_W_TOP, DOVETAIL_D - 0.3, DOVETAIL_H);
            // Top NEMA 17 motor shelf (Z = +42..+50)
            translate([-28, -56, 42])
                cube([56, 46, 8]);
            // Bottom rod & bearing anchor block (Z = -65..-55)
            translate([-28, -56, -65])
                cube([56, 46, 10]);
            // Spine gussets
            for (sx = [-1, 1])
                translate([sx*24 - 4, -26, -65])
                    cube([8, 16, 115]);
        }
        // 40x40 M5 bolts
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx*20, -11, sz*20])
                rotate([-90, 0, 0])
                    cylinder(d=M5_HOLE, h=14, $fn=20);
        }
        // Top NEMA 17 bolt pattern (centered at Y=-33, Z=42..50)
        translate([0, -33, 41.5])
            nema17_bolt_pattern(h=10, d=M3_HOLE);
        // 2x Ø8 mm smooth rod sockets (X = +-20, Y = -33)
        for (sx = [-1, 1]) {
            translate([sx*20, -33, -66])
                cylinder(d=8.2, h=118, $fn=24);
        }
        // Bottom 608ZZ bearing pocket for T8 leadscrew support (Y=-33, Z=-65..-58)
        translate([0, -33, -66])
            cylinder(d=22.2, h=8, $fn=32);
        translate([0, -33, -66])
            cylinder(d=10.0, h=14, $fn=24);
    }
}

// -----------------------------------------------------------------------------
// 15. Phase 2 Upgrade: Moving Z-Spindle Carriage + 52mm/42mm ER11 Clamp
// Rides on 2x LM8UU bearings + T8 brass nut; holds 775/300W PCB spindle.
// Local origin: (0, -33, 0) relative to Z-frame
// -----------------------------------------------------------------------------
module toolhead_z_axis_spindle_clamp() {
    difference() {
        union() {
            // LM8UU + T8 nut carrier block
            translate([-29, -12, -26])
                cube([58, 24, 52]);
            // Front split C-clamp for 44 mm (775) / 52 mm (300W ER11) spindle
            translate([0, -36, -26])
                cylinder(d=64, h=52, $fn=48);
            translate([-32, -36, -26])
                cube([64, 24, 52]);
            // Pinch ears at front
            translate([-12, -74, -26])
                cube([24, 14, 52]);
        }
        // 2x LM8UU bores (X=+-20, Y=0, Ø15.2 mm)
        for (sx = [-1, 1]) {
            translate([sx*20, 0, -28])
                cylinder(d=15.3, h=56, $fn=28);
        }
        // Center T8 brass nut clearance + flange bolt holes
        translate([0, 0, -28])
            cylinder(d=11.0, h=56, $fn=24);
        translate([0, 0, 16])
            cylinder(d=22.5, h=12, $fn=28);
        // 42 mm / 52 mm spindle bore (modeled at 44 mm for 775 ER11 spindle; 52 mm optional)
        translate([0, -36, -28])
            cylinder(d=44.2, h=56, $fn=48);
        // Front clamping slit
        translate([-2.5, -76, -28])
            cube([5, 22, 56]);
        // 2x M5 pinch bolts
        for (sz = [-14, 14]) {
            translate([-14, -66, sz])
                rotate([0, 90, 0])
                    cylinder(d=M5_HOLE, h=28, $fn=20);
        }
    }
}

// -----------------------------------------------------------------------------
// 16. XY Endstop Switch Bracket (print 2x)
// Mounts KW12-3 microswitch (19.8x6.4 mm, M2/M2.5 holes spaced 9.5 mm) to 2040.
// -----------------------------------------------------------------------------
module endstop_bracket_xy() {
    difference() {
        union() {
            rbox(28, 22, 16, r=2);
            translate([0, 11, 8])
                cube([20, 10, 16], center=true);
        }
        // 2040 T-slot M5 mounting bolt
        translate([0, -2, -1])
            cylinder(d=M5_HOLE, h=18, $fn=20);
        // Microswitch mounting holes (9.5 mm spacing)
        for (sx = [-4.75, 4.75]) {
            translate([sx, 11, 8])
                rotate([-90, 0, 0])
                    cylinder(d=2.4, h=14, center=true, $fn=16);
        }
    }
}

// -----------------------------------------------------------------------------
// 17. Ventilated Electronics Enclosure Base (MKS DLC32 v2.1 OR STM32 Nucleo)
// Fits cleanly under Z=50 rear crossbar (148 x 112 x 44 mm).
// -----------------------------------------------------------------------------
module electronics_enclosure_base() {
    w = ELEC_BOX_W;
    d = ELEC_BOX_D;
    h = 44;
    wall = 3.0;
    difference() {
        union() {
            rbox(w, d, h, r=4);
            // Side MDF mounting ears
            for (sx = [-1, 1]) {
                translate([sx*(w/2 + 8), 0, 0])
                    rbox(18, 80, 6, r=3);
            }
        }
        // Inner cavity
        translate([0, 0, wall])
            rbox(w - wall*2, d - wall*2, h, r=2);
        // Ventilation slots on left & right walls
        for (iy = [-35:10:35]) {
            translate([-w/2 - 1, iy - 2, 12])
                cube([w + 2, 4, 22]);
        }
        // Front USB / SD / 24V power entry cutout (Y = -d/2)
        translate([-40, -d/2 - 1, 10])
            cube([80, 8, 22]);
        // Rear motor & limit wire pass-through slots (Y = +d/2)
        for (sx = [-32, 32]) {
            translate([sx - 12, d/2 - 5, 14])
                cube([24, 10, 18]);
        }
        // MDF ear holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx*(w/2 + 8), sy*30, -0.5])
                cylinder(d=M5_HOLE, h=10, $fn=20);
        }
    }
    // Internal PCB standoffs for MKS DLC32 v2.1 (84 x 64 mm mounting grid)
    for (sx = [-42, 42], sy = [-32, 32]) {
        translate([sx, sy, wall])
            difference() {
                cylinder(d=7.5, h=6, $fn=20);
                cylinder(d=M3_TAP, h=7, $fn=16);
            }
    }
}

// -----------------------------------------------------------------------------
// Print-Bed Preview Plate (only when invoked standalone with default export_part)
// -----------------------------------------------------------------------------
module all_parts_preview_plate() {
    translate([-150,  110, 0]) corner_riser_front(-1);
    translate([ -70,  110, 0]) corner_riser_front(1);
    translate([  10,  110, 9.2]) front_belt_tensioner_sled();
    translate([  75,  110, 0]) corner_riser_rear(-1);
    translate([ 155,  110, 0]) corner_riser_rear(1);

    translate([-140,   10, 0]) nema17_motor_mount(true);
    translate([ -45,   10, 0]) nema17_motor_mount(false);
    translate([  50,   10, 0]) xy_gantry_joiner(-1);
    translate([ 130,   10, 0]) xy_gantry_joiner(1);

    translate([-150,  -95, 0]) rotate([90, 0, 0]) x_carriage_universal_plate();
    translate([ -65,  -95, 32]) toolhead_laser_mount_body();
    translate([  10,  -95, 34]) toolhead_laser_focus_slider();
    translate([  90,  -95, 44]) toolhead_pen_plotter_mount();
    translate([ 165,  -95, 0]) endstop_bracket_xy();

    translate([-120, -210, 65]) toolhead_z_axis_spindle_frame();
    translate([ -15, -210, 26]) toolhead_z_axis_spindle_clamp();
    translate([ 120, -210, 0]) electronics_enclosure_base();
}

// -----------------------------------------------------------------------------
// CLI Dispatch
// -----------------------------------------------------------------------------
if      (export_part == "corner_riser_front_left")        corner_riser_front(-1);
else if (export_part == "corner_riser_front_right")       corner_riser_front(1);
else if (export_part == "front_belt_tensioner_sled")      translate([0, 0, 9.2]) front_belt_tensioner_sled();
else if (export_part == "corner_riser_rear_left")         corner_riser_rear(-1);
else if (export_part == "corner_riser_rear_right")        corner_riser_rear(1);
else if (export_part == "nema17_motor_mount_A")           nema17_motor_mount(true);
else if (export_part == "nema17_motor_mount_B")           nema17_motor_mount(false);
else if (export_part == "xy_gantry_joiner_left")          xy_gantry_joiner(-1);
else if (export_part == "xy_gantry_joiner_right")         xy_gantry_joiner(1);
else if (export_part == "x_carriage_universal_plate")     translate([0, 0, 32]) rotate([-90, 0, 0]) x_carriage_universal_plate();
else if (export_part == "toolhead_laser_mount_body")      translate([0, 0, 32]) toolhead_laser_mount_body();
else if (export_part == "toolhead_laser_focus_slider")    translate([0, 0, 34]) toolhead_laser_focus_slider();
else if (export_part == "toolhead_pen_plotter_mount")     translate([0, 0, 44]) toolhead_pen_plotter_mount();
else if (export_part == "toolhead_z_axis_spindle_frame")  translate([0, 0, 65]) toolhead_z_axis_spindle_frame();
else if (export_part == "toolhead_z_axis_spindle_clamp")  translate([0, 0, 26]) toolhead_z_axis_spindle_clamp();
else if (export_part == "endstop_bracket_xy")             endstop_bracket_xy();
else if (export_part == "electronics_enclosure_base")     electronics_enclosure_base();
else                                                      all_parts_preview_plate();
