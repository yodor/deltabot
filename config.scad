// =============================================================================
// deltabot — global configuration
// Every part includes this file. Change a value here and all parts follow.
//
// Organised as a chain of reference values ("datums"):
//   1. MACHINE      towers, frame, bed            — tower_ext_r scales the frame
//   2. KINEMATICS   rails, carriages, arms        — delta_radius is derived
//   3. EFFECTOR     laser-cut plate               — follows the arm joint line
//   4. VITAMINS     bought parts (dimensions)
//   5. TOOL HEAD    stack on the effector         — hotend seat, extruder seat,
//                   drive axle, worm/motor, lever — each relative to its parent
//   6. FASTENERS    screws, inserts, print fit
//   7. WIP          extruder v2 / hotend mount v2 (motor-down study, parked)
// Only the values marked PRIMARY are free numbers; everything else is derived.
// Run `make report` to print the derived values and the checks.
//
// Coordinate convention
//   Origin  = machine centre = nozzle axis; Z0 = underside of the effector plate
//   Units   = mm
//   Towers  = Klipper naming: A front-left (210°), B front-right (330°),
//             C rear (90°). Angles measured CCW from +X.
// Tags: [m] measured from your files  [v] vendor / Klipper  [?] guess
// =============================================================================

$fa = 2;      // circle resolution for preview / export
$fs = 0.2;

// =============================================================================
// 1. MACHINE
// =============================================================================
tower_angles             = [210, 330, 90];          // PRIMARY  A, B, C
tower_angles_calibrated  = [209.91, 329.96, 90];    // [v] Klipper stepper_a/b/c angle
function tower_dir(i) = tower_angles[i];
// directions halfway between towers (the plate edges / effector tips)
edge_angles  = [for (a = tower_angles) a + 180];

extrusion                = 20;                      // PRIMARY  2020 vertical
tower_ext_r              = 193.5;                   // PRIMARY  centre -> extrusion axis: frame scale
tower_ext_r_ref          = 193.5;                   //          value the plate was measured at
frame_grow               = tower_ext_r - tower_ext_r_ref;   // 0 today; >0 = bigger frame
frame_height             = 680;                     // [m] plate 1 bottom -> plate 3 top

bed_size                 = 235;                     // PRIMARY  square bed platform (laser cut, 5 mm)
// the platform hangs on the side-panel slots with 3 bolts (4 mm holes on the
// slot circle) and its front edge is flush with the plate front edge
bed_holes_r              = 111.61;                  // [m] = frame_panel_slot_r today
bed_center_y             = -3.99;                   // [m] front edge at y -121.49 (plate edge -121.62)
print_radius             = 160;                     // Klipper (deliberately large)

// ---------------------------------------------------- frame plate (laser) ---
// One design, cut 3x: bottom pair + top. Tower features ride on tower_ext_r;
// the centre field stays fixed.
frame_plate_t            = 5;
frame_plate_corner_r     = 30;                      // outer corner radius
frame_plate_corner_c     = tower_ext_r - 10.26;     // centre -> corner-arc centre (183.24)
//   -> straight edge distance from centre = corner_c/2 + corner_r = 121.62
frame_plate_edge         = frame_plate_corner_c / 2 + frame_plate_corner_r;

// keyed square hole the vertical extrusion passes through
frame_ext_hole           = extrusion + 0.1;
frame_ext_key_w          = 6;                       // keys engage the 2020 T-slots
frame_ext_key_depth      = 2.5;
frame_ext_screw_d        = 4;                       // M4 clearance, pair beside extrusion
frame_ext_screw_x        = 18;                      //   +/- offset across the tower
frame_ext_screw_r        = tower_ext_r + 0.5;       //   radial position (194)

// opening inboard of each tower (carriage / belt / motor clearance)
// polygon in tower-local coords: X across tower, Y radial (outward)
frame_tower_opening = [for (p = [
    [-21.0, -36.74], [ 21.0, -36.74], [ 21.0, -30.5],
    [ 17.844, -16.968], [ 9.233, -14.002],
    [ -9.233, -14.002], [-17.844, -16.968], [-21.0, -30.5]
]) [p[0], tower_ext_r + p[1]]];
frame_tower_hole_d       = 8.08;                    // pair of M8 holes (plate clamp bolts)
frame_tower_hole_x       = 30;
frame_tower_hole_r       = tower_ext_r - 24.15;     // 169.35

// belt tensioner v2 (bottom of each tower's travel), 3 printed parts:
//   track  - bolted on the 2020 face with 2x M4 (slotted heads, slides on over the bolts)
//   slider - wraps the 2020 sides + the track, carries a 5 mm shaft in 2x MR105ZZ,
//            16T GT2 idler (grub screw) between the walls
//   shelf  - clamps the 2020 below the track (1x M4 into the slot); the tension M4
//            sits head-up in a hex pocket in the slider floor, goes down through the
//            shelf, nut below the shelf pulls the slider down = belt tension
// Idler: 16T GT2, 6 mm belt, 5 mm bore, Ø13 flanges, 14.5 long (hub + teeth), M2 grub,
// on a 5 x 24 h6 pin; fills the 15 mm wall gap. Hub on the track side puts the teeth
// at ~20-27 from the 2020 face (belt was measured at 19-25).
// Part frame (parts/tensioner.scad): x sideways (0 = tower centre), y = depth from
// the 2020 face toward the bed, z up from the part bottom.
// Heights above the top of plate 2.
tensioner_z              = 60;                      // [m] shelf bottom (shelf top is 80 above plate 2)
belt_length              = 1155;                    // [m] GT2 6 mm, per tower (closed length incl. carriage clamp)
tensioner_depth          = 31.5;                    // [m] front face, from the 2020 face
tensioner_w              = 28;                      // [m] over the clamp arms
tensioner_inner_r        = tower_ext_r - extrusion / 2 - tensioner_depth;   // 152

// --- fits / tolerances (the knobs) ---
tens_fit_ext             = 0.05;   // [m] per side: arms on the 2020 sides, slider channel on the track
tens_fit_claw_x          = 0.2;    // [m] slider claw tip to track tongue (sideways)
tens_fit_claw_y          = 0.2;    // [m] slider claw to track plate back (depth)
tens_fit_face            = 0;      // [m] slider front wall to track front face
tens_bearing_d           = 10.1;   // [m] MR105ZZ pocket (10 x 5 x 4) — press fit in PETG
tens_bearing_depth       = 4.1;    // [m] pocket depth (bearing 4)
tens_bearing_lip_d       = 7;      // [m] bore of the stop lip on the outer side of each wall (holds the outer race)
tens_hole_m4             = 4.0;    // [m] track + shelf bolts into the 2020 slot
tens_hole_m4_clear       = 4.2;    // [m] tension bolt through the shelf
tens_head_slot           = 8;      // [m] M4 head slots (track: 4 deep, open to the ends)
tens_head_hex_af         = 7.2;    // [m] tension bolt head pocket in the slider floor (M4 head AF 7)
tens_head_hole_t         = 3;      // [m] floor left under the head pocket (bolt hole Ø tens_hole_m4_clear)
tens_floor_hole_d        = 2;      // [m] belt pin holes through slider floor + shelf plate (push the belt round the idler)
tens_floor_hole_x        = 7.5;    // [m] ... at +/- this, on the bolt line

// --- main dimensions ---
tens_arm_t               = 4;      // [m] clamp arms on the 2020 sides
tens_arm_back            = 8;      // [m] how far the arms reach back along the 2020
tens_front_ch            = 4.5;    // [m] 45° chamfer on the two front corners (slider + shelf plate)
tens_box_w               = 20;     // [m] track plate width
tens_track_h             = 30;     // [m]
tens_track_plate_t       = 3.9;    // [m] plate (front of the track)
tens_track_tongue_w      = 12.8;   // [m] tongue on the 2020 face, behind the plate
tens_track_tongue_t      = 3.6;    // [m] -> track front face at 3.6 + 3.9 = 7.5 from the 2020
tens_track_bolt_z        = [4, 26];// [m] M4 positions from the track bottom
tens_slider_h            = 26;     // [m]
tens_wall_t              = 4.5;    // [m] bearing walls
tens_wall_gap            = 15;     // [m] between the bearing walls (pulley + spacers)
tens_shaft_z             = 16;     // [m] shaft centre above the slider bottom
tens_floor_t             = 6;      // [m] slider floor (flat)
tens_side_t              = 4.5;    // [m] slider side walls (full height, full width 28)
tens_bolt_y              = 22;     // [m] tension bolt from the 2020 face
tens_shelf_h             = 20;     // [m]
tens_shelf_plate_t       = 8;      // [m]
tens_shelf_bolt_z        = 6;      // [m] M4 into the 2020 slot, above the shelf bottom
tens_shelf_front_low     = 12;     // [m] block front at the bottom ...
tens_shelf_front_high    = 16;     // [m] ... and under the plate (sloped front)
tens_track_tens_gap      = 1;      // [?] slider bottom above the shelf top in the STL assembly
tensioner_h              = tens_shelf_h + tens_track_tens_gap + tens_track_h;   // 51
bed_z                    = 25;                      // [m] bed surface above plate 2

// --- measured with GPOLAR (2026-12-12), nozzle Z 15 = effector plate level with the shelf plate ---
// Effector edge to tensioner front: 0.7-0.8 at R 117 toward A (D 210) and B (D 330);
// toward C (D 90) contact at R 117, 0.7-0.8 at R 116. All 3 tensioners measure 51.42-51.45
// front -> 2020 back, so the difference is Klipper's origin, not the parts: delta
// calibration leaves (0,0) about 0.5 mm toward C (+Y) from the frame centre.
tens_meas_gap            = 0.75;                    // [m] effector edge -> tensioner front at the R below
tens_meas_r              = [117, 117, 116];         // [m] A, B, C (Klipper coordinates)
klipper_origin_dy        = 0.5;                     // [v] Klipper (0,0) minus frame centre, Y (derived from the above)
safe_r_toward_ab         = 115;                     // [v] keep parts within this toward A/B for Z ~14-58 (2-3 mm margin)

// side panel slots (one per edge, between towers)
frame_panel_slot_w       = 4;                       // panel material thickness + gap
frame_panel_slot_l       = 241 + frame_grow * sqrt(3);    // grows with the triangle side
frame_panel_slot_r       = frame_plate_edge - 10.01;      // 111.61

// centre field (fixed, independent of the frame scale)
frame_center_hole_d      = 3;
frame_ring1_r            = 66;                      // 6x M3 @ 30°+60°k
frame_ring2_r            = 105;                     // 3x M3 on tower directions
frame_pass_d             = 20;                      // 6x 20 mm pass-throughs
frame_pass_r             = 35;                      //   @ 30°+60°k

// =============================================================================
// 2. KINEMATICS  (Haydn Huntley MagBallArms, MGN15 rails)
// =============================================================================
rail_block_h             = 16;                      // [v] MGN15 rail + block height
carriage_plate_t         = 7;                       // [m] belt clamp adds 2 more on the outer face
ball_offset              = 7.375;                   // [m] ball centre from its mounting face
ball_extra_offset        = 0;                       // PRIMARY  extra standoff toward the centre (planned 11)
arm_length               = 288.15;                  // PRIMARY [v] ball centre to ball centre
arm_spacing              = 70;                      // PRIMARY  same on carriage and effector
effector_joint_offset    = 27.703;                  // PRIMARY  nozzle axis -> effector joint line

arm_joint_spacing        = arm_spacing;             // effector
carriage_joint_spacing   = arm_spacing;             // carriage (holes x -45 / +25 today)
carriage_block_holes     = [25, 20];                // [m] across x along the rail
carriage_joint_r = tower_ext_r - extrusion / 2 - rail_block_h - carriage_plate_t - ball_offset
                   - ball_extra_offset;                                                       // 153.125
delta_radius_geom        = carriage_joint_r - effector_joint_offset;   // 125.42 from geometry
delta_radius             = 125.04;                  // [v] Klipper, calibrated

// =============================================================================
// 3. EFFECTOR PLATE (laser)
// =============================================================================
effector_t               = 4;
effector_edge            = effector_joint_offset + 7.103;   // long edge (faces tower), 34.806
effector_tip             = 50.5;                    // centre -> truncated tip flat
effector_round_r         = 4;                       // outer corner rounding
effector_rim             = 12;                      // plate width around the window
effector_joint_hole_d    = 2.91;                    // ball-stud screw (tapped M3?)
effector_joint_z         = effector_t + ball_offset;        // 11.4, balls on the top face

// hotend opening
effector_hole_d          = 26;                      // central clearance
effector_win_edge        = effector_edge - effector_rim;    // 22.806
effector_win_tip         = effector_tip - effector_rim;     // 38.5
effector_tongue_w        = 12;                      // tongues reaching into the cut-out
effector_tongue_r        = 17;                      //   centre of rounded end = screw
effector_tongue_hole_d   = 2.905;                   //   hotend mount screw (tapped M3?)

// accessory mounting holes
effector_acc_r1          = effector_joint_offset + 1.104;   // 3x on tower directions, 28.807
effector_acc_r2          = 33.71;                   // 6x, 3 mirrored pairs
effector_acc_r2_spread   = 28.725;                  //   +/- deg from tip direction
effector_acc_hole_d      = 3;

// =============================================================================
// 4. VITAMINS (bought parts)
// =============================================================================
// hotend: Mellow FluxHeat V6 + ALPS pressure sensor
alps_d                   = 22.3;                    // [v]
alps_h                   = 8;                       // [v]
alps_hole_square         = 11.3;                    // [v] 4 holes
hotend_len               = 52.4;                    // [v] heatsink top -> nozzle tip
heatsink_d               = 22.3;                    // [v]
heatsink_h               = 16.5;                    // [v] scaled from drawing
heater_gap               = 4.3;                     // [v] scaled: heatsink -> sock top
sock_w                   = 16;                      // [v]
sock_d                   = 19;                      // [?] depth not on the drawing
sock_h                   = 29.4;                    // [v] scaled, sock top -> nozzle tip

// drive gears: dual-drive BMG style (1.75/5.0); planned swap to the Mellow
// RNC "DDG" basic kit (Sherpa Mini type, same BMG geometry)
drive_gear_od            = 9;                       // [?] measure when the kit arrives
drive_gear_len           = 11;                      // [?]
drive_gear_eff_d         = 7.3;                     // [v] typical BMG hob; 4.25 axle offset agrees

// worm set: 0.5 module, single start, 30T brass wheel (5 mm bore, helical
// teeth), steel worm (4 mm bore) -> 30:1
worm_module              = 0.5;
worm_wheel_teeth         = 30;
worm_wheel_w             = 4;                       // [?] model face width (real teeth 5, hub 8)
worm_od                  = 10;                      // [m] calipers
worm_len                 = 20;                      // [m] total, threads + set-screw hub
worm_thread_len          = 8.5;                     // [m] calipers
worm_hub_d               = 8;                       // [?]
worm_pitch_d             = worm_od - 2 * worm_module;              // 9.0
worm_center_dist_ideal   = (worm_pitch_d + worm_module * worm_wheel_teeth) / 2;  // 12.0

// NEMA8: StepperOnline 8HS15-0604S. 0.6 A, 11 ohm, 5.5 mH, 0.04 Nm; TMC5160 at 48 V
nema8_size               = 20.3;                    // [v] max
nema8_len                = 39.3;                    // [v] max
nema8_hole_spacing       = 15.0;                    // [m] works on the real motor (datasheet says 15.4)
nema8_boss_d             = 16;                      // [v]
nema8_boss_h             = 1.5;                     // [v]
nema8_shaft_d            = 4;                       // [v] D-flat 3.5, 7 long
nema8_shaft_len          = 10;                      // [v] +/-1

// arms
arm_rod_d                = 6;                       // [m] carbon rod
arm_cup_d                = 12;                      // [m] magnet cup
arm_cup_len              = 36;                      // [m]
ball_d                   = 9.55;                    // [m] steel ball

// =============================================================================
// 5. TOOL HEAD — stack on the effector (origin nozzle axis, Z0 effector underside)
// =============================================================================
filament_d               = 1.75;

// hotend seat: the ALPS ring bolts to the underside of the hotend-mount platform
hotend_mount_under_z     = 32;                      // PRIMARY [m] hotend seat plane
hotend_mount_platform_t  = 6;                       // [m]
hotend_mount_top_z       = hotend_mount_under_z + hotend_mount_platform_t;  // 38, extruder seat
hotend_stack_hole_r      = 8;                       // [m] 4x M3 on r8 (=11.3 square @45°)

// drive axle: along Y, beside the filament, at the housing split plane
drive_axle_x             = 4.25;                    // PRIMARY [m] filament -> axle
drive_axle_h             = 12.9;                    // PRIMARY [m] extruder seat -> axle
extruder_split_z         = hotend_mount_top_z + drive_axle_h;  // 50.9
extruder_top_t           = 11.5;                    // [m] top half
extruder_top_z           = extruder_split_z + extruder_top_t;  // 62.4
drive_axle_d             = 5;                       // [m] matches gear 5 mm bore
drive_axle_y             = [-15.9, 24.4];           // [m] housing length
bearing_od               = 9;                       // [m] pocket 9.2 -> MR95ZZ 5x9x3 [?]
bearing_w                = 3;                       // [m] pocket ~3
bearing_y                = [-13.5, 21.8];           // [m] pocket centres
drive_gear_y             = 0;                       // on the filament axis

// worm drive: the wheel sits on the axle, the worm on the motor shaft
// worm <-> wheel centre distance: the knob. 11.88 is what the printed housing
// has and what works; 12.0 is the nominal for this worm set. Motor follows.
worm_center_dist         = 11.88;                   // PRIMARY [m] adjustable
motor_y                  = 8.9;                     // PRIMARY [m] motor axis along the drive axle
motor_xy                 = [drive_axle_x + worm_center_dist, motor_y];   // [16.13, 8.9]
motor_holder_flange_t    = 4;                       // [m]
motor_face_z             = extruder_top_z + motor_holder_flange_t;      // 66.4
// worm hangs from the shaft: hub (set screws) at top, threads below
worm_top_z               = motor_face_z - 0.5;
worm_thread_mid_z        = worm_top_z - worm_len + worm_thread_len / 2; // ~50.15, mesh at 50.9

// lever (dual-drive idler arm), relative to the drive axle
lever_pivot              = [-8.5, extruder_split_z - 6.85];        // [x, z] M3 along Y, 44.05
secondary_shaft          = [-drive_axle_x, extruder_split_z];      // [x, z] 3 mm, on the lever
// lever holder: bolted from below to the extruder top with 2 screws; the
// lever's tension screw (M3, along X) threads into it through a captive nut.
lever_holder_screws      = [[-4.95, -11.3], [-4.95, 2.7]];  // [m] 2.0 holes, into the holder
lever_holder_screw_d     = 2.0;
lever_tension_screw      = [-4.3, extruder_split_z + 14.36]; // [y, z], along X, 3.0 hole
lever_tension_screw_d    = 3.0;

// motor cooling: 2x 20x20x6 fans stacked in front of the motor (-Y side)
motor_fan_size           = 20;
motor_fan_t              = 6;
motor_fan_y              = motor_y - 16.5;          // [m] centre of the 6 mm thickness (-7.6)
motor_fan_z              = [motor_face_z + 10, motor_face_z + 30];   // [m] (76.4, 96.4)

// nozzle: hotend hangs from its seat
nozzle_tip_z = hotend_mount_under_z - alps_h - hotend_len;   // = -28.4

// =============================================================================
// 6. FASTENERS / PRINT FIT (ASA)
// =============================================================================
m3_clear                 = 3.3;
m3_insert_d              = 4.0;                     // heat-set insert hole
m3_insert_l              = 6;
m3_head_d                = 6;
m2_clear                 = 2.4;
m2_head_d                = 4.2;

// =============================================================================
// 7. WIP — Extruder v2: NEMA8 hanging below, front position (step 8, parked)
// =============================================================================
xv2_raise            = 10.1;                        // axle raised above today's
xv2_axle_z           = extruder_split_z + xv2_raise;        // 61.0
xv2_motor_xy         = [drive_axle_x + worm_center_dist, -20.75];   // [16.13, -20.75]
xv2_motor_face_z     = xv2_axle_z - (worm_len - worm_thread_len / 2) - 0.5; // 44.75, face up
xv2_bearing_y        = [8.5, -26.5];                // axle bearings (5x9x3)
xv2_wheel_hub_l      = 8;                           // [m] 13 total - 5 teeth
xv2_wheel_od         = worm_module * (worm_wheel_teeth + 2);   // 16
xv2_y                = [-29.5, 11.5];               // main body length along the axle
xv2_x                = [-12, 16];
xv2_top_z            = xv2_axle_z + 11.5;           // 72.5
xv2_base_z           = hotend_mount_top_z;          // 38, sits on the platform
xv2_base_y_min       = -9.5;                        // below this the body starts at the motor face
xv2_flange           = 23;                          // square around the motor axis
xv2_lever_slot_x     = [-4.8, -6.9];                // lever cut-out: bottom half / top half
xv2_gear_cavity_d    = 12.5;
xv2_gear_cavity_y    = 6.5;                         // +/- around the filament
xv2_filament_d       = 2.0;                         // constrained path
xv2_ptfe_d           = 4.1;                         // inlet at the top
xv2_halves_bolts     = [[13.5, 9.5], [-2.5, 9.5], [11, -27.5], [-3, -27.5], [24.5, -20.75]];
xv2_base_bolts       = [[-10.5, 10], [13, 8], [12, -8.5]];  // from under the platform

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
