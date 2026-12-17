// =============================================================================
// Modular CoreXY Desktop Tool Machine — Full Showcase & Modular PBR Exporter
// Imports params.scad and printed_parts.scad, places all real printable parts
// alongside detailed hardware, dual-plane CoreXY belts, and 3 swappable toolheads.
// =============================================================================

include <params.scad>
use <printed_parts.scad>

// NOTE: Overridden via -D export_part="..." by scripts/build_assets.py
export_part = "scene_laser";

// Clamp demo positions to guaranteed working envelope
tX = max(-180, min(180, demo_x));
gY = max(-145, min(185, demo_y));
tZ = max(0, min(50, demo_z));

// Color palette
C_MDF       = [0.68, 0.50, 0.31];
C_BED       = [0.16, 0.18, 0.21];
C_ALU       = [0.76, 0.79, 0.84];
C_RAIL      = [0.22, 0.25, 0.30];
C_CARRIAGE  = [0.12, 0.55, 0.35];
C_PETG_ORG  = [0.96, 0.45, 0.12];
C_PETG_CYAN = [0.15, 0.72, 0.92];
C_MOTOR     = [0.15, 0.15, 0.17];
C_BRASS     = [0.85, 0.68, 0.25];
C_BELT_A    = [0.14, 0.75, 0.96]; // Upper Plane A = Cyan
C_BELT_B    = [0.98, 0.62, 0.12]; // Lower Plane B = Amber
C_LASER_ALU = [0.16, 0.28, 0.48];
C_LASER_SHD = [0.95, 0.35, 0.05, 0.65];
C_BEAM      = [0.22, 0.55, 1.00, 0.75];
C_PCB_GRN   = [0.10, 0.42, 0.22];

// -----------------------------------------------------------------------------
// Hardware Primitives
// -----------------------------------------------------------------------------
module extrusion_2040(len=EXT_LEN) {
    // Upright 20x40 profile centered in X/Y, spanning Z in [0, 40]
    color(C_ALU)
    difference() {
        translate([-10, -len/2, 0])
            cube([20, len, 40]);
        // Visual V-slot grooves along Y
        for (sz = [10, 30]) {
            translate([-10.5, -len/2 - 1, sz - 2.5]) cube([2.5, len + 2, 5]);
            translate([  8.0, -len/2 - 1, sz - 2.5]) cube([2.5, len + 2, 5]);
        }
        translate([-2.5, -len/2 - 1, -0.5]) cube([5, len + 2, 2.5]);
        translate([-2.5, -len/2 - 1, 38.0]) cube([5, len + 2, 2.5]);
    }
}

module mgn12h_rail_only(len=RAIL_LEN) {
    color(C_RAIL)
    translate([-RAIL_W/2, -len/2, 0])
        cube([RAIL_W, len, RAIL_H]);
}

module mgn12h_block_only() {
    color(C_CARRIAGE)
    translate([-CAR_W/2, -CAR_L/2, 3])
        cube([CAR_W, CAR_L, CAR_H_TOTAL - 3]); // Z=3..13 (top at 13)
}

module nema17_motor_hw() {
    // Origin = mounting face center (Z=0), body extends Z in [-40, 0], shaft Z in [0, +24]
    color(C_MOTOR)
    translate([-21, -21, -MOTOR_NEMA_H])
        cube([42, 42, MOTOR_NEMA_H]);
    color(C_ALU) {
        translate([-15, -15, -3]) cube([30, 30, 3.2]);
        cylinder(d=22, h=2, $fn=32);
        cylinder(d=5, h=24, $fn=24);
    }
    // JST rear connector housing
    color([0.9, 0.9, 0.92])
    translate([-8, 18, -MOTOR_NEMA_H + 4])
        cube([16, 6, 8]);
}

module gt2_pulley_hw() {
    // Centered vertically at Z=0, total height 14 mm for 10 mm belt
    color(C_ALU) {
        translate([0, 0, -7]) cylinder(d=PULLEY_OD, h=1.5, $fn=32);
        translate([0, 0, -5.5]) cylinder(r=PULLEY_PITCH_R, h=11.0, $fn=32);
        translate([0, 0,  5.5]) cylinder(d=PULLEY_OD, h=1.5, $fn=32);
    }
    color(C_RAIL)
    translate([0, 0, -8])
        cylinder(d=5.1, h=16, $fn=20);
}

module belt_segment(p1, p2, z_plane, col) {
    // Draws a straight 10 mm tall x 1.5 mm thick GT2 belt span between 2D points p1, p2
    dx = p2[0] - p1[0];
    dy = p2[1] - p1[1];
    len = sqrt(dx*dx + dy*dy);
    ang = atan2(dy, dx);
    if (len > 0.5) {
        color(col)
        translate([p1[0], p1[1], z_plane])
            rotate([0, 0, ang])
                translate([0, -BELT_T/2, -BELT_W/2])
                    cube([len, BELT_T, BELT_W]);
    }
}

// -----------------------------------------------------------------------------
// Static Sub-Assemblies (used both for full scenes & modular PBR STLs)
// -----------------------------------------------------------------------------
module part_mdf_baseboard() {
    color(C_MDF)
    translate([-MDF_W/2, -MDF_D/2, -MDF_H])
        cube([MDF_W, MDF_D, MDF_H]);
    // Rubber feet at 4 corners underneath MDF
    color([0.1, 0.1, 0.12])
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx*265, sy*265, -MDF_H - 8])
            cylinder(d=26, h=8, $fn=24);
    }
}

module part_honeycomb_bed() {
    // 400x400x20 mm metal frame + honeycomb grid + sample workpiece
    translate([0, BED_CENTER_Y, 0]) {
        color(C_BED)
        difference() {
            translate([-BED_W/2, -BED_D/2, 0])
                cube([BED_W, BED_D, BED_H]);
            translate([-BED_W/2 + 12, -BED_D/2 + 12, 2])
                cube([BED_W - 24, BED_D - 24, BED_H]);
        }
        // Honeycomb / slatted grill bars inside frame (spaced at 35 mm for crisp fast CGAL export)
        color([0.28, 0.30, 0.34])
        for (ix = [-175:35:175]) {
            translate([ix - 0.9, -BED_D/2 + 12, 2])
                cube([1.8, BED_D - 24, BED_H - 2.5]);
        }
        for (iy = [-175:35:175]) {
            translate([-BED_W/2 + 12, iy - 0.9, 2])
                cube([BED_W - 24, 1.8, BED_H - 2.5]);
        }
        // Sample workpiece (FR4 copper-clad PCB / plywood coaster at center)
        color([0.78, 0.56, 0.24])
        translate([-75, -55, BED_H])
            cube([150, 110, 3]);
    }
}

module part_frame_extrusions_2040() {
    // Left & Right Y-axis 500 mm rails
    translate([LEFT_X, 0, FRAME_Z_BOT]) extrusion_2040(EXT_LEN);
    translate([RIGHT_X, 0, FRAME_Z_BOT]) extrusion_2040(EXT_LEN);
    // Front & Rear 500 mm crossbars
    translate([0, FRONT_Y, FRAME_Z_BOT]) rotate([0, 0, 90]) extrusion_2040(EXT_LEN);
    translate([0, REAR_Y,  FRAME_Z_BOT]) rotate([0, 0, 90]) extrusion_2040(EXT_LEN);
}

module part_frame_mgn12h_rails() {
    // Left & Right Y MGN12H 450 mm linear rails
    translate([LEFT_X,  0, Y_RAIL_Z_BOT]) mgn12h_rail_only(RAIL_LEN);
    translate([RIGHT_X, 0, Y_RAIL_Z_BOT]) mgn12h_rail_only(RAIL_LEN);
}

module part_frame_printed_corners() {
    color(C_PETG_ORG) {
        translate([LEFT_X,  FRONT_Y, 0]) corner_riser_front(-1);
        translate([RIGHT_X, FRONT_Y, 0]) corner_riser_front(1);
        translate([LEFT_X,  FRONT_IDLER_Y, Z_PLANE_A]) front_belt_tensioner_sled();
        translate([RIGHT_X, FRONT_IDLER_Y, Z_PLANE_B]) front_belt_tensioner_sled();

        translate([LEFT_X,  REAR_Y, 0]) corner_riser_rear(-1);
        translate([RIGHT_X, REAR_Y, 0]) corner_riser_rear(1);

        translate([-MOTOR_POS_X, MOTOR_POS_Y, 0]) nema17_motor_mount(true);
        translate([ MOTOR_POS_X, MOTOR_POS_Y, 0]) nema17_motor_mount(false);

        // Endstop brackets
        translate([LEFT_X + 16, -185, FRAME_Z_BOT + 12]) rotate([0, 0, 90]) endstop_bracket_xy();
    }
}

module part_frame_motors_pulleys() {
    // Motor A (Left, face Z=120, pulley Z=138)
    translate([-MOTOR_POS_X, MOTOR_POS_Y, MOTOR_A_FACE_Z]) nema17_motor_hw();
    translate([-MOTOR_POS_X, MOTOR_POS_Y, Z_PLANE_A]) gt2_pulley_hw();

    // Motor B (Right, face Z=102, pulley Z=120)
    translate([MOTOR_POS_X, MOTOR_POS_Y, MOTOR_B_FACE_Z]) nema17_motor_hw();
    translate([MOTOR_POS_X, MOTOR_POS_Y, Z_PLANE_B]) gt2_pulley_hw();

    // Motor A guide idlers (Plane A)
    translate([-MOTOR_GUIDE_X_OUTER, MOTOR_GUIDE_Y, Z_PLANE_A]) gt2_pulley_hw();
    translate([-MOTOR_GUIDE_X_INNER, MOTOR_GUIDE_Y, Z_PLANE_A]) gt2_pulley_hw();

    // Motor B guide idlers (Plane B)
    translate([MOTOR_GUIDE_X_OUTER, MOTOR_GUIDE_Y, Z_PLANE_B]) gt2_pulley_hw();
    translate([MOTOR_GUIDE_X_INNER, MOTOR_GUIDE_Y, Z_PLANE_B]) gt2_pulley_hw();

    // Front tensioner idlers
    translate([LEFT_X,  FRONT_IDLER_Y, Z_PLANE_A]) gt2_pulley_hw();
    translate([RIGHT_X, FRONT_IDLER_Y, Z_PLANE_B]) gt2_pulley_hw();

    // Rear corner stacked idlers
    translate([LEFT_X,               REAR_CORNER_Y, Z_PLANE_A]) gt2_pulley_hw();
    translate([-REAR_INNER_IDLER_X,  REAR_CORNER_Y, Z_PLANE_B]) gt2_pulley_hw();
    translate([RIGHT_X,              REAR_CORNER_Y, Z_PLANE_B]) gt2_pulley_hw();
    translate([ REAR_INNER_IDLER_X,  REAR_CORNER_Y, Z_PLANE_A]) gt2_pulley_hw();
}

module part_frame_electronics_box() {
    translate([ELEC_CEN_X, ELEC_CEN_Y, 0]) {
        color([0.18, 0.21, 0.26])
            electronics_enclosure_base();
        // MKS DLC32 v2.1 PCB inside box + 3x TMC2209 heatsinks
        color(C_PCB_GRN)
        translate([-48, -36, 9])
            cube([96, 72, 2]);
        color(C_PETG_CYAN)
        for (ix = [-24, 0, 24]) {
            translate([ix - 6, -8, 11])
                cube([12, 16, 12]);
        }
        // E-Stop mushroom switch mounted at front-left MDF corner (-202, -278, 0) clear of corner riser foot
    }
    // External E-Stop box at front-left corner of MDF
    translate([-202, -278, 0]) {
        color([0.92, 0.78, 0.08])
        translate([-22, -16, 0])
            cube([44, 32, 26]);
        color([0.85, 0.10, 0.10])
        translate([0, 0, 26])
            cylinder(d=30, h=14, $fn=32);
    }
}

module part_belts_static_frame(cur_x = tX, cur_y = gY) {
    // Draws both complete dual-plane CoreXY belt paths for any (cur_x, cur_y)
    gy_b = cur_y + GANTRY_BELT_Y;
    gy_f = cur_y + JOINER_FRONT_IDLER_Y;
    gy_r = cur_y + JOINER_REAR_IDLER_Y;

    // --- BELT A (Cyan, Z = 138.0) ---
    // Motor A (-190, 276) -> outer guide (-202.74, 256.37) -> rear cross (-260, 250) -> front-left (-260, -242)
    belt_segment([-MOTOR_POS_X - PULLEY_PITCH_R, MOTOR_POS_Y], [-MOTOR_GUIDE_X_OUTER + PULLEY_PITCH_R, MOTOR_GUIDE_Y], Z_PLANE_A, C_BELT_A);
    belt_segment([-MOTOR_GUIDE_X_OUTER, REAR_CROSS_Y], [-260, REAR_CROSS_Y], Z_PLANE_A, C_BELT_A);
    belt_segment([-Y_BELT_OUTER_X, REAR_CORNER_Y], [-Y_BELT_OUTER_X, FRONT_IDLER_Y], Z_PLANE_A, C_BELT_A);
    // Front-left (-260, -242) -> inner Y -> Left Joiner front (-247.26, gy+19.63) -> X carriage clamp (cur_x-18, gy+26)
    belt_segment([-Y_BELT_INNER_X, FRONT_IDLER_Y], [-Y_BELT_INNER_X, gy_f], Z_PLANE_A, C_BELT_A);
    belt_segment([-JOINER_IDLER_X, gy_b], [cur_x - 18, gy_b], Z_PLANE_A, C_BELT_A);
    // X carriage right clamp (cur_x+18, gy+26) -> Right Joiner rear (+247.26, gy+32.37) -> inner Y -> Rear-Right inner (+247.26, 243.63) -> Motor A inner guide
    belt_segment([cur_x + 18, gy_b], [JOINER_IDLER_X, gy_b], Z_PLANE_A, C_BELT_A);
    belt_segment([Y_BELT_INNER_X, gy_r], [Y_BELT_INNER_X, REAR_CORNER_Y], Z_PLANE_A, C_BELT_A);
    belt_segment([REAR_INNER_IDLER_X, REAR_CROSS_Y], [-MOTOR_GUIDE_X_INNER, REAR_CROSS_Y], Z_PLANE_A, C_BELT_A);
    belt_segment([-MOTOR_GUIDE_X_INNER - PULLEY_PITCH_R, MOTOR_GUIDE_Y], [-MOTOR_POS_X + PULLEY_PITCH_R, MOTOR_POS_Y], Z_PLANE_A, C_BELT_A);

    // --- BELT B (Amber, Z = 120.0) ---
    // Motor B (+190, 276) -> outer guide (+202.74, 256.37) -> rear cross (+260, 250) -> front-right (+260, -242)
    belt_segment([MOTOR_POS_X + PULLEY_PITCH_R, MOTOR_POS_Y], [MOTOR_GUIDE_X_OUTER - PULLEY_PITCH_R, MOTOR_GUIDE_Y], Z_PLANE_B, C_BELT_B);
    belt_segment([MOTOR_GUIDE_X_OUTER, REAR_CROSS_Y], [260, REAR_CROSS_Y], Z_PLANE_B, C_BELT_B);
    belt_segment([Y_BELT_OUTER_X, REAR_CORNER_Y], [Y_BELT_OUTER_X, FRONT_IDLER_Y], Z_PLANE_B, C_BELT_B);
    // Front-right (+260, -242) -> inner Y -> Right Joiner front (+247.26, gy+19.63) -> X carriage right clamp
    belt_segment([Y_BELT_INNER_X, FRONT_IDLER_Y], [Y_BELT_INNER_X, gy_f], Z_PLANE_B, C_BELT_B);
    belt_segment([JOINER_IDLER_X, gy_b], [cur_x + 18, gy_b], Z_PLANE_B, C_BELT_B);
    // X carriage left clamp -> Left Joiner rear (-247.26, gy+32.37) -> inner Y -> Rear-Left inner (-247.26, 243.63) -> Motor B inner guide
    belt_segment([cur_x - 18, gy_b], [-JOINER_IDLER_X, gy_b], Z_PLANE_B, C_BELT_B);
    belt_segment([-Y_BELT_INNER_X, gy_r], [-Y_BELT_INNER_X, REAR_CORNER_Y], Z_PLANE_B, C_BELT_B);
    belt_segment([-REAR_INNER_IDLER_X, REAR_CROSS_Y], [MOTOR_GUIDE_X_INNER, REAR_CROSS_Y], Z_PLANE_B, C_BELT_B);
    belt_segment([MOTOR_GUIDE_X_INNER + PULLEY_PITCH_R, MOTOR_GUIDE_Y], [MOTOR_POS_X - PULLEY_PITCH_R, MOTOR_POS_Y], Z_PLANE_B, C_BELT_B);
}

// -----------------------------------------------------------------------------
// Moving Gantry Y Sub-Assemblies (Local origin at Y = 0 for modular PBR STL)
// -----------------------------------------------------------------------------
module part_gantry_y_beam_rail() {
    // Moving 500 mm 2040 X-gantry beam (Z=110..150) + X MGN12H rail (Z=120, Y=-10..-18) + Y MGN12H blocks
    translate([0, 0, GANTRY_Z_BOT])
        rotate([0, 0, 90])
            extrusion_2040(EXT_LEN);
    // X MGN12H rail mounted horizontally on front face
    translate([0, -10, X_RAIL_Z])
        rotate([0, 90, 90])
            mgn12h_rail_only(RAIL_LEN);
    // Left & Right Y MGN12H blocks (at X=+-260, Z=90..103)
    translate([LEFT_X,  0, Y_RAIL_Z_BOT]) mgn12h_block_only();
    translate([RIGHT_X, 0, Y_RAIL_Z_BOT]) mgn12h_block_only();
}

module part_gantry_y_printed_joiners() {
    color(C_PETG_ORG) {
        translate([LEFT_X,  0, Y_CAR_Z_TOP]) xy_gantry_joiner(-1);
        translate([RIGHT_X, 0, Y_CAR_Z_TOP]) xy_gantry_joiner(1);
    }
    // 4x Moving CoreXY joiner idlers
    translate([-JOINER_IDLER_X, JOINER_FRONT_IDLER_Y, Z_PLANE_A]) gt2_pulley_hw();
    translate([-JOINER_IDLER_X, JOINER_REAR_IDLER_Y,  Z_PLANE_B]) gt2_pulley_hw();
    translate([ JOINER_IDLER_X, JOINER_FRONT_IDLER_Y, Z_PLANE_B]) gt2_pulley_hw();
    translate([ JOINER_IDLER_X, JOINER_REAR_IDLER_Y,  Z_PLANE_A]) gt2_pulley_hw();
}

// -----------------------------------------------------------------------------
// Moving X-Carriage Sub-Assembly (Local origin at X = 0, Y = 0)
// -----------------------------------------------------------------------------
module part_carriage_x_universal() {
    // X MGN12H block (front face at Y=-23, Z=120)
    translate([0, -10, X_RAIL_Z])
        rotate([0, 90, 90])
            mgn12h_block_only();
    // Universal printed X-carriage plate
    color(C_PETG_CYAN)
    x_carriage_universal_plate();
}

// -----------------------------------------------------------------------------
// Interchangeable Toolheads (Local origin at X=0, Y=-32, Z=126 = X-carriage front)
// -----------------------------------------------------------------------------
module part_tool_laser_module(show_beam = false) {
    translate([0, -32, 126]) {
        color(C_PETG_ORG) {
            toolhead_laser_mount_body();
            translate([0, -22, 0])
                toolhead_laser_focus_slider();
        }
        // 10W Diode Laser Heatsink + Fan + Brass Lens + Orange Shield
        translate([0, -50, 0]) {
            color(C_LASER_ALU)
            translate([-20, -20, -36])
                cube([40, 40, 74]);
            // Top 40mm cooling fan
            color(C_MOTOR)
            translate([-18, -18, 38])
                cube([36, 36, 10]);
            // Brass focusing lens barrel
            color(C_BRASS)
            translate([0, 0, -48])
                cylinder(d=14, h=12, $fn=24);
            // Protective orange acrylic shield skirt
            color(C_LASER_SHD)
            translate([-22, -22, -62])
                difference() {
                    cube([44, 44, 22]);
                    translate([2, 2, -1]) cube([40, 40, 24]);
                }
            // Simulated blue 450nm laser beam down to workpiece (Z_local=-126+23 = -103)
            if (show_beam) {
                color(C_BEAM)
                translate([0, 0, -103])
                    cylinder(d1=0.6, d2=2.2, h=55, $fn=16);
            }
        }
    }
}

module part_tool_pen_plotter() {
    translate([0, -32, 126]) {
        color(C_PETG_ORG)
            toolhead_pen_plotter_mount();
        // Sharpie / PCB Etch-Resist Marker + Stainless Spring
        translate([0, -28, -88]) {
            color([0.12, 0.12, 0.14])
                cylinder(d=13, h=110, $fn=24);
            color([0.85, 0.15, 0.18])
                cylinder(d=13.4, h=18, $fn=24);
            color([0.1, 0.1, 0.12])
                translate([0, 0, -10])
                    cylinder(d1=1.2, d2=6, h=10, $fn=16);
            color(C_ALU)
            translate([0, 0, 80])
                cylinder(d=15, h=22, $fn=20);
        }
    }
}

module part_tool_z_axis_frame() {
    translate([0, -32, 126]) {
        color(C_PETG_ORG)
            toolhead_z_axis_spindle_frame();
        // 3rd NEMA 17 stepper on top (Y=-33, Z=+50 facing DOWN)
        translate([0, -33, 50])
            rotate([180, 0, 0])
                nema17_motor_hw();
        // 2x Ø8x150 mm polished linear rods + T8 leadscrew
        color(C_ALU) {
            for (sx = [-20, 20]) {
                translate([sx, -33, -64])
                    cylinder(d=8, h=114, $fn=20);
            }
            translate([0, -33, -64])
                cylinder(d=8, h=114, $fn=20);
        }
    }
}

module part_tool_z_spindle_carriage() {
    // Moving Z carriage + 775/300W ER11 Spindle (local Z=0 is centered at Z=126)
    translate([0, -65, 126]) {
        color(C_PETG_CYAN)
            toolhead_z_axis_spindle_clamp();
        // Spindle motor cylinder (44 mm OD) + ER11 collet + V-bit
        translate([0, -36, -34]) {
            color(C_ALU)
                cylinder(d=44, h=76, $fn=36);
            color(C_MOTOR)
                translate([0, 0, 76])
                    cylinder(d=44, h=14, $fn=36);
            // ER11 collet nut & shaft
            color(C_RAIL)
                translate([0, 0, -24])
                    cylinder(d=19, h=24, $fn=6);
            color(C_BRASS)
                translate([0, 0, -40])
                    cylinder(d1=0.3, d2=3.175, h=16, $fn=16);
        }
    }
}

// -----------------------------------------------------------------------------
// Full Scene Composer
// -----------------------------------------------------------------------------
module full_machine_scene(tool_mode = "laser", show_beam = true) {
    part_mdf_baseboard();
    part_honeycomb_bed();
    part_frame_extrusions_2040();
    part_frame_mgn12h_rails();
    part_frame_printed_corners();
    part_frame_motors_pulleys();
    part_frame_electronics_box();
    part_belts_static_frame(tX, gY);

    // Moving Y Gantry at Y = gY
    translate([0, gY, 0]) {
        part_gantry_y_beam_rail();
        part_gantry_y_printed_joiners();

        // Moving X Carriage at X = tX
        translate([tX, 0, 0]) {
            part_carriage_x_universal();

            // Active Toolhead (with optional quick-change forward explode offset)
            translate([0, -explode_tool, 0]) {
                if (tool_mode == "laser") {
                    part_tool_laser_module(show_beam = show_beam);
                } else if (tool_mode == "plotter") {
                    part_tool_pen_plotter();
                } else if (tool_mode == "pcb_cnc") {
                    part_tool_z_axis_frame();
                    translate([0, 0, -tZ])
                        part_tool_z_spindle_carriage();
                }
            }
        }
    }
}

// -----------------------------------------------------------------------------
// CLI Dispatch (15 Modular PBR STLs + 3 Full Showcase STLs + PNG Scenes)
// -----------------------------------------------------------------------------
if      (export_part == "part_mdf_baseboard")           part_mdf_baseboard();
else if (export_part == "part_honeycomb_bed")           part_honeycomb_bed();
else if (export_part == "part_frame_extrusions_2040")   part_frame_extrusions_2040();
else if (export_part == "part_frame_mgn12h_rails")      part_frame_mgn12h_rails();
else if (export_part == "part_frame_printed_corners")   part_frame_printed_corners();
else if (export_part == "part_frame_motors_pulleys")    part_frame_motors_pulleys();
else if (export_part == "part_frame_electronics_box")   part_frame_electronics_box();
else if (export_part == "part_belts_static_frame")      part_belts_static_frame(0, 0);
else if (export_part == "part_gantry_y_beam_rail")      part_gantry_y_beam_rail();
else if (export_part == "part_gantry_y_printed_joiners")part_gantry_y_printed_joiners();
else if (export_part == "part_carriage_x_universal")    part_carriage_x_universal();
else if (export_part == "part_tool_laser_module")       part_tool_laser_module(false);
else if (export_part == "part_tool_pen_plotter")        part_tool_pen_plotter();
else if (export_part == "part_tool_z_axis_frame")       part_tool_z_axis_frame();
else if (export_part == "part_tool_z_spindle_carriage") part_tool_z_spindle_carriage();

else if (export_part == "scene_laser")                  full_machine_scene("laser", true);
else if (export_part == "scene_plotter")                full_machine_scene("plotter", false);
else if (export_part == "scene_pcb_cnc")                full_machine_scene("pcb_cnc", false);

else if (export_part == "scene_rear_motors_closeup")    full_machine_scene("laser", false);
else if (export_part == "scene_toolhead_closeup")       full_machine_scene("laser", true);
else if (export_part == "scene_top_belts")              full_machine_scene("laser", false);
else                                                    full_machine_scene("laser", true);
