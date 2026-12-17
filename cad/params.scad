// =============================================================================
// Modular CoreXY Desktop Tool Machine — Master Parametric Dimensions
// Single source of truth for cad/printed_parts.scad and cad/machine_showcase.scad
// Units: millimeters (mm). Origin (0,0,0) = center of top surface of MDF baseboard.
// =============================================================================

$fn = 32;

// --- Animation & Showcase Variables (override via -D in OpenSCAD CLI) ---
demo_x       = 0;     // Toolhead X in [-180, +180]
demo_y       = 0;     // Gantry Y in [-145, +185]
demo_z       = 0;     // Phase 2 Z carriage offset in [0, 50] (0 = raised, 40 = lowered)
explode_tool = 0;     // Quick-change toolhead forward slide [0, 80]

// --- Printer Tolerances (Ender 3 V2 calibrated) ---
FIT_TOL      = 0.25;  // Sliding / mating clearance
M3_HOLE      = 3.3;   // M3 clearance
M3_TAP       = 2.8;   // M3 plastic self-tap / insert pilot
M4_HOLE      = 4.3;   // M4 clearance
M5_HOLE      = 5.3;   // M5 clearance
M5_NUT_AF    = 8.2;   // M5 hex nut across-flats (8.0 nominal + tol)
M5_NUT_H     = 4.3;   // M5 hex nut thickness
M3_NUT_AF    = 5.7;   // M3 hex nut across-flats
M3_NUT_H     = 2.6;

// --- Baseboard & Safety Honeycomb Bed ---
MDF_W        = 600;
MDF_D        = 600;
MDF_H        = 18;    // Top surface at Z = 0, bottom at Z = -18

BED_W        = 400;
BED_D        = 400;
BED_H        = 20;    // Sits on MDF: Z in [0, 20]
BED_CENTER_Y = -25;   // Y in [-225, +175] -> centered under laser nozzle

// --- 2040 V-Slot Extrusions (All 5 identical 500 mm — ZERO cutting) ---
EXT_LEN      = 500;
EXT_W        = 20;
EXT_H        = 40;
FRAME_Z_BOT  = 50;    // Bottom of 2040 rails at Z=50 (clears bed + front access)
FRAME_Z_TOP  = FRAME_Z_BOT + EXT_H; // Z = 90

LEFT_X       = -260;  // Left Y extrusion center X in [-270, -250]
RIGHT_X      =  260;  // Right Y extrusion center X in [+250, +270]
FRONT_Y      = -240;  // Front crossbar center Y in [-250, -230]
REAR_Y       =  240;  // Rear crossbar center Y in [+230, +250]

// Moving X-gantry beam (500 mm long, 20x40 upright: Y in [gY-10, gY+10], Z in [110, 150])
GANTRY_Z_BOT = 110;
GANTRY_Z_TOP = 150;

// --- MGN12H Linear Rails (All 3 identical 450 mm — ZERO cutting) ---
RAIL_LEN     = 450;
RAIL_W       = 12;
RAIL_H       = 8;     // Rail height
CAR_L        = 45.4;  // MGN12H block length
CAR_W        = 27;    // MGN12H block width
CAR_H_TOTAL  = 13;    // Combined rail + block height (8 + 5)

// Y rails sit on top of Left/Right 2040 (Z=90 -> rail top Z=98, block top Z=103)
Y_RAIL_Z_BOT = FRAME_Z_TOP;               // 90
Y_CAR_Z_TOP  = FRAME_Z_TOP + CAR_H_TOTAL; // 103

// X rail sits on front face of X-gantry beam at lower slot (Z=120, Y=gY-10 -> front face gY-23)
X_RAIL_Z     = 120;
X_CAR_FRONT  = -10 - CAR_H_TOTAL;         // -23 relative to gY

// --- CoreXY Dual-Plane Kinematics (10 mm GT2 Belts, 20T Pulleys) ---
BELT_W       = 10.0;
BELT_T       = 1.5;
PULLEY_PITCH_R = 6.37; // 20T GT2 pitch radius (D = 12.73 mm)
PULLEY_OD    = 16.0;   // Flange OD
PULLEY_H     = 14.0;   // Total flanged height for 10 mm belt

Z_PLANE_A    = 138.0;  // Upper belt plane (Belt A)
Z_PLANE_B    = 120.0;  // Lower belt plane (Belt B) — 18 mm clear separation

// Y belt lines
Y_BELT_OUTER_X = 260 + PULLEY_PITCH_R; // +/- 266.37
Y_BELT_INNER_X = 260 - PULLEY_PITCH_R; // +/- 253.63

// Rear crossover line (between rear corner stacks and motor guide idlers)
REAR_CROSS_Y   = 250.0;

// Front 180-deg tensioner idlers
FRONT_IDLER_Y  = -242.0;

// Rear corner stacked idlers (axis centers)
REAR_CORNER_Y       = REAR_CROSS_Y - PULLEY_PITCH_R; // +243.63
REAR_INNER_IDLER_X  = 247.26; // Inner idler tangent on X = 253.63 & Y = 250

// Rear NEMA 17 Motors (stationary, upright, shaft UP)
MOTOR_NEMA_W   = 42.3;
MOTOR_NEMA_H   = 40.0;
MOTOR_POS_X    = 190.0;
MOTOR_POS_Y    = 276.0;
MOTOR_A_FACE_Z = 120.0; // Body Z in [80, 120], pulley center Z = 138
MOTOR_B_FACE_Z = 102.0; // Body Z in [62, 102], pulley center Z = 120

// Motor guide idlers (180 deg wrap into rear crossover)
MOTOR_GUIDE_Y       = 250.0 + PULLEY_PITCH_R; // +256.37
MOTOR_GUIDE_X_INNER = MOTOR_POS_X - 2 * PULLEY_PITCH_R; // 177.26
MOTOR_GUIDE_X_OUTER = MOTOR_POS_X + 2 * PULLEY_PITCH_R; // 202.74

// XY Gantry Joiner Idlers (relative to gY)
GANTRY_BELT_Y        = 26.0; // X-axis belt runs at gY + 26.0 (16 mm behind extrusion)
JOINER_IDLER_X       = 247.26;
JOINER_FRONT_IDLER_Y = GANTRY_BELT_Y - PULLEY_PITCH_R; // +19.63 relative to gY
JOINER_REAR_IDLER_Y  = GANTRY_BELT_Y + PULLEY_PITCH_R; // +32.37 relative to gY

// --- Universal Quick-Change X-Carriage & Toolhead Interface ---
X_PLATE_W      = 72;
X_PLATE_H      = 74;
X_PLATE_T      = 9;     // Front plate thickness: Y in [gY-32, gY-23]
DOVETAIL_W_BOT = 38;
DOVETAIL_W_TOP = 44;
DOVETAIL_D     = 6;
DOVETAIL_H     = 52;
TOOL_GRID_S    = 40;    // 40x40 mm M5 bolt square around center

// Electronics Enclosure (Rear-Left outside frame)
ELEC_BOX_W     = 148;
ELEC_BOX_D     = 112;
ELEC_BOX_H     = 52;
ELEC_BOX_X     = -110;  // Centered near rear left/center on MDF
ELEC_BOX_Y     = 225;   // Wait: rear crossbar is at Y=230..250! Place enclosure at front-left or rear-outside.
// Let's place electronics enclosure safely at Left-Side outside frame or Rear-Right/Center-Rear clear of motors:
// Motor A is X=-190, Y=276 (box X -211..-169, Y 255..297).
// Motor B is X=+190, Y=276 (box X +169..+211, Y 255..297).
// Between X=-140 and X=+140, Y=255..300 is completely open, OR X in [-100, +100], Y=255..298!
// Wait: MDF goes from Y=-300 to Y=+300! Y=255 to Y=298 is only 43mm deep.
// What if MDF extends or electronics sits UNDER the rear crossbar on MDF at X=0, Y=195? No, laser bed ends at Y=175!
// Actually Y in [185, 295]? Rear crossbar is at Z=50..90, Y=230..250! So below Z=50 there is 50mm of open space under the rear crossbar, OR right beside X=0, Y=240 at Z=0..46, OR on a side wing?
// Even better: X in [-74, +74], Y in [182, 294] at Z in [0, 46] slides cleanly UNDER the rear crossbar (which starts at Z=50)!
// Let's check clearance: Rear crossbar bottom is Z=50! 46 mm box height leaves 4 mm clearance under the 2040 crossbar, and 7 mm behind honeycomb bed (Y_bed_max = 175)!
ELEC_CEN_X     = 0;
ELEC_CEN_Y     = 240;
ELEC_H_MAX     = 46;    // Fits cleanly under Z=50 rear 2040 crossbar!
