// =============================================================================
// deltabot — global configuration
// Every part includes this file. Change a value here and all parts follow.
//
// Coordinate convention
//   Origin  = machine centre (nozzle axis at X0 Y0 when homed to centre)
//   Units   = mm
//   Towers  = Klipper naming: A front-left (210°), B front-right (330°),
//             C rear (90°). Angles measured CCW from +X.
// =============================================================================

$fa = 2;      // circle resolution for preview / export
$fs = 0.2;

// ---------------------------------------------------------------- towers ----
tower_angles = [210, 330, 90];          // A, B, C
function tower_dir(i) = tower_angles[i];
// directions halfway between towers (the plate edges / effector tips)
edge_angles  = [for (a = tower_angles) a + 180];

// ------------------------------------------------------- frame extrusion ----
extrusion        = 20;                   // 2020 vertical
tower_ext_r      = 193.5;                // plate centre -> vertical extrusion centre

// ---------------------------------------------------- frame plate (laser) ---
// One design, cut 3x: bottom pair + top.
frame_plate_t            = 5;
frame_plate_corner_r     = 30;           // outer corner radius
frame_plate_corner_c     = 183.24;       // centre -> corner-arc centre
//   -> straight edge distance from centre = corner_c/2 + corner_r = 121.62

// keyed square hole the vertical extrusion passes through
frame_ext_hole           = 20.1;
frame_ext_key_w          = 6;            // keys engage the 2020 T-slots
frame_ext_key_depth      = 2.5;
frame_ext_screw_d        = 4;            // M4 clearance, pair beside extrusion
frame_ext_screw_x        = 18;           //   +/- offset across the tower
frame_ext_screw_r        = 194;          //   radial position

// opening inboard of each tower (carriage / belt / motor clearance)
// polygon in tower-local coords: X across tower, Y radial (outward)
frame_tower_opening = [
    [-21.0, 156.76], [ 21.0, 156.76], [ 21.0, 163.0],
    [ 17.844, 176.532], [ 9.233, 179.498],
    [ -9.233, 179.498], [-17.844, 176.532], [-21.0, 163.0]
];
frame_tower_hole_d       = 8.08;         // pair of 8 mm holes beside opening
frame_tower_hole_x       = 30;
frame_tower_hole_r       = 169.35;

// side panel slots (one per edge, between towers)
frame_panel_slot_w       = 4;            // panel material thickness + gap
frame_panel_slot_l       = 241;
frame_panel_slot_r       = 111.61;       // centre -> slot centreline

// centre field
frame_center_hole_d      = 3;
frame_ring1_r            = 66;           // 6x M3 @ 30°+60°k
frame_ring2_r            = 105;          // 3x M3 on tower directions
frame_pass_d             = 20;           // 6x 20 mm pass-throughs
frame_pass_r             = 35;           //   @ 30°+60°k

// ------------------------------------------------- effector plate (laser) ---
effector_t               = 4;
effector_edge            = 34.806;       // centre -> long edge (faces tower)
effector_tip             = 50.5;         // centre -> truncated tip flat
effector_round_r         = 4;            // outer corner rounding

// arm joints — pair per tower, on the edge facing it
arm_joint_spacing        = 70;           // must match carriage spacing
effector_joint_offset    = 27.703;       // centre -> joint line (Klipper: part of delta_radius calc)
effector_joint_hole_d    = 2.91;         // ball-stud screw (tapped M3?)

// hotend opening
effector_hole_d          = 26;           // central clearance
effector_win_edge        = 22.806;       // inner cut-out: edge distance
effector_win_tip         = 38.5;         //                tip flat distance
effector_tongue_w        = 12;           // tongues reaching into the cut-out
effector_tongue_r        = 17;           //   centre of rounded end = screw
effector_tongue_hole_d   = 2.905;        //   hotend mount screw (tapped M3?)

// accessory mounting holes
effector_acc_r1          = 28.807;       // 3x on tower directions
effector_acc_r2          = 33.71;        // 6x, 3 mirrored pairs
effector_acc_r2_spread   = 28.725;       //   +/- deg from tip direction
effector_acc_hole_d      = 3;

// =============================================================================
// Effector group — measured from the Tinkercad exports (step 2) and vendor data
// Machine frame: nozzle axis at X0 Y0; Z0 = underside of the effector plate.
// [m] measured from your files   [v] vendor drawing   [?] guess, please confirm
// =============================================================================
filament_d               = 1.75;

// ------------------------------------------------------- hotend mount -------
hotend_mount_top_z       = 38;           // [m] extruder-bottom sits here
hotend_mount_under_z     = 32;           // [m] ALPS ring bolts to this face
hotend_stack_hole_r      = 8;            // [m] 4x M3 on r8 (=11.3 square @45°)

// ------------------------------- hotend: Mellow FluxHeat V6 + ALPS sensor ----
alps_d                   = 22.3;         // [v]
alps_h                   = 8;            // [v]
alps_hole_square         = 11.3;         // [v] 4 holes; hotend uses 2, extruder 2
hotend_len               = 52.4;         // [v] heatsink top -> nozzle tip
heatsink_d               = 22.3;         // [v]
heatsink_h               = 16.5;         // [v] scaled from drawing
heater_gap               = 4.3;          // [v] scaled: heatsink -> sock top
sock_w                   = 16;           // [v]
sock_d                   = 19;           // [?] depth not on the drawing
sock_h                   = 29.4;         // [v] scaled, sock top -> nozzle tip
nozzle_tip_z = hotend_mount_under_z - alps_h - hotend_len;   // = -28.4

// ------------------------------------------------ extruder drivetrain -------
// housing split plane / drive axle along Y, 4.25 mm beside the filament
extruder_split_z         = 50.9;         // [m]
drive_axle_x             = 4.25;         // [m]
drive_axle_d             = 5;            // [m] matches gear 5 mm bore
drive_axle_y             = [-15.9, 24.4];// [m] housing length
bearing_od               = 9;            // [m] pocket 9.2 -> MR95ZZ 5x9x3 [?]
bearing_w                = 3;            // [m] pocket ~3
bearing_y                = [-13.5, 21.8];// [m] pocket centres
// dual-drive BMG-style gears (1.75/5.0); planned swap to the Mellow RNC
// "DDG" basic kit (Sherpa Mini type, same BMG geometry)
drive_gear_od            = 9;            // [?] measure when the kit arrives
drive_gear_len           = 11;           // [?]
drive_gear_y             = 0;            // on the filament axis
drive_gear_eff_d         = 7.3;          // [v] typical BMG hob; 4.25 axle offset agrees

// worm set: 0.5 module, 30T brass wheel (5 mm bore), steel worm (4 mm bore)
worm_module              = 0.5;
worm_wheel_teeth         = 30;           // ratio 30:1 with a single-start worm
worm_wheel_w             = 4;            // [?] face width
worm_od                  = 10;           // [m] calipers
worm_len                 = 20;           // [m] total, threads + set-screw hub
worm_thread_len          = 8.5;          // [m] calipers
worm_hub_d               = 8;            // [?]
worm_pitch_d             = worm_od - 2 * worm_module;              // 9.0
worm_center_dist_ideal   = (worm_pitch_d + worm_module * worm_wheel_teeth) / 2;  // 12.0
// worm <-> wheel centre distance: the knob. 11.88 is what the printed housing
// has and what works; 12.0 is the nominal for this worm set. Motor follows.
worm_center_dist         = 11.88;        // [m] adjustable
motor_y                  = 8.9;          // [m] motor axis along the drive axle
motor_xy                 = [drive_axle_x + worm_center_dist, motor_y];   // [16.13, 8.9]

// NEMA8 motor: StepperOnline 8HS15-0604S, shaft down into the housing
// 0.6 A, 11 ohm, 5.5 mH, 0.04 Nm holding; BIQU TMC5160 at 48 V
// worm: single start (30:1); wheel teeth are helical to match the worm lead
motor_holder_flange_t    = 4;            // [m]
motor_face_z = hotend_mount_top_z + 24.4 + motor_holder_flange_t; // 66.4 [m]
nema8_size               = 20.3;         // [v] max
nema8_len                = 39.3;         // [v] max -> top at z 105.7 (holder top 106.4)
nema8_hole_spacing       = 15.0;         // [m] works on the real motor (datasheet says 15.4)
nema8_boss_d             = 16;           // [v]
nema8_boss_h             = 1.5;          // [v]
nema8_shaft_d            = 4;            // [v] D-flat 3.5, 7 long
nema8_shaft_len          = 10;           // [v] +/-1
// worm hangs from the shaft: hub (set screws) at top, threads below
worm_top_z               = motor_face_z - 0.5;
worm_thread_mid_z        = worm_top_z - worm_len + worm_thread_len / 2; // ~50.15, mesh at 50.9

// motor cooling: 2x 20x20x6 fans stacked in front of the motor (-Y side)
motor_fan_size           = 20;
motor_fan_t              = 6;
motor_fan_y              = -7.6;         // [m] centre of the 6 mm thickness
motor_fan_z              = [76.4, 96.4]; // [m] from the holder screw holes

// ------------------------------------------------------- arms / carriage ----
// Haydn Huntley MagBallArms; values from printer.cfg (Klipper, calibrated)
arm_length               = 288.15;       // [v] ball centre to ball centre
arm_rod_d                = 6;            // [m] carbon rod
arm_cup_d                = 12;           // [m] magnet cup
arm_cup_len              = 36;           // [m]
ball_d                   = 9.55;         // [m] steel ball
ball_offset              = 7.375;        // [m] ball centre from its mounting face
carriage_joint_spacing   = 70;           // [m] carriage holes x -45 / +25
carriage_plate_t         = 7;            // [m] belt clamp adds 2 more on the outer face
carriage_block_holes     = [25, 20];     // [m] across x along the rail
rail_block_h             = 16;           // [v] MGN15 rail + block height
delta_radius             = 125.04;       // [v] Klipper; geometry gives 125.4:
//   193.5 - 10 (2020 face) - 16 (MGN15) - 7 (carriage) - 7.375 (ball) - 27.703
tower_angles_calibrated  = [209.91, 329.96, 90]; // [v] Klipper stepper_a/b/c angle
effector_joint_z         = effector_t + ball_offset;  // 11.4, balls on the top face [?]
print_radius             = 160;          // Klipper (deliberately large)
bed_size                 = 235;          // square bed, offset to the front
bed_center_y             = -13;          // [?] from mesh_origin; mesh x +-100, y -113..87

// --------------------------------------------------- lever holder ----------
// Bolted from below to the extruder top with 2 screws; the lever's tension
// screw (M3, along X) threads into it through a captive nut. [m], current design.
lever_holder_screws      = [[-4.95, -11.3], [-4.95, 2.7]];  // 2.0 holes, into the holder
lever_holder_screw_d     = 2.0;
lever_tension_screw      = [-4.3, extruder_split_z + 14.36]; // [y, z], along X, 3.0 hole
lever_tension_screw_d    = 3.0;

// =============================================================================
// Extruder v2: NEMA8 hanging below, front position (step 8)
// =============================================================================
xv2_axle_z           = 61.0;             // drive axle / housing split (was 50.9)
xv2_raise            = xv2_axle_z - extruder_split_z;      // 10.1, lever + bracket move by this
xv2_motor_xy         = [drive_axle_x + worm_center_dist, -20.75];   // [16.13, -20.75]
xv2_motor_face_z     = xv2_axle_z - (worm_len - worm_thread_len / 2) - 0.5; // 44.75, face up
xv2_bearing_y        = [8.5, -26.5];     // axle bearings (5x9x3)
xv2_wheel_hub_l      = 8;                // [m] 13 total - 5 teeth
xv2_wheel_od         = worm_module * (worm_wheel_teeth + 2);   // 16
xv2_y                = [-29.5, 11.5];    // main body length along the axle
xv2_x                = [-12, 16];
xv2_top_z            = xv2_axle_z + 11.5;                   // 72.5
xv2_base_z           = hotend_mount_top_z;                  // 38, sits on the platform
xv2_base_y_min       = -9.5;             // below this the body starts at the motor face
xv2_flange           = 23;               // square around the motor axis
xv2_lever_slot_x     = [-4.8, -6.9];     // lever cut-out: bottom half / top half
xv2_gear_cavity_d    = 12.5;
xv2_gear_cavity_y    = 6.5;              // +/- around the filament
xv2_filament_d       = 2.0;              // constrained path
xv2_ptfe_d           = 4.1;              // inlet at the top
xv2_halves_bolts     = [[13.5, 9.5], [-2.5, 9.5], [11, -27.5], [-3, -27.5], [24.5, -20.75]];
xv2_base_bolts       = [[-10.5, 10], [13, 8], [12, -8.5]];  // from under the platform
m3_clear             = 3.3;
m3_insert_d          = 4.0;              // heat-set insert hole
m3_insert_l          = 6;
m3_head_d            = 6;
m2_clear             = 2.4;
m2_head_d            = 4.2;

// hotend mount v2: platform at the ALPS ring, three legs
hmv2_platform_t      = hotend_mount_top_z - hotend_mount_under_z;  // 6
hmv2_legs            = [                  // effector holes the legs bolt to
    [effector_tongue_r * cos(90),  effector_tongue_r * sin(90)],   // tongue, tapped M3
    [effector_tongue_r * cos(210), effector_tongue_r * sin(210)],  // tongue, tapped M3
    // !! leg 3 is hit by a tower-B arm over ~24% of the bed: position to be decided
    [effector_acc_r2 * cos(30 - effector_acc_r2_spread),
     effector_acc_r2 * sin(30 - effector_acc_r2_spread)]           // accessory hole (33.7, 0.75)
];
hmv2_leg_d           = 8.5;
hmv2_foot_d          = 12;
hmv2_foot_h          = 6;
hmv2_pad_r           = 6.5;              // platform around each leg top
hmv2_center_r        = 14;
