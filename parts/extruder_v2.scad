// Extruder v2 — worm-drive direct extruder, NEMA8 hanging below at the front.
// Split horizontally at the drive axle (xv2_axle_z). Reuses the existing
// lever + lever bracket (reference STLs) raised by xv2_raise.
//   extruder_v2_bottom(), extruder_v2_top()  — print split face down/up. ASA.
include <../config.scad>

R = "../reference/";
module lever_ref()   translate([0, 10, xv2_raise]) import(str(R, "effector_group/extruder-lever.stl"));
module bracket_ref() translate([0, 10, xv2_raise]) import(str(R, "effector_group/lever-holder.stl"));

mx = xv2_motor_xy[0]; my = xv2_motor_xy[1];

module xv2_body() {
    // main block along the axle
    translate([xv2_x[0], xv2_y[0], xv2_motor_face_z])
        cube([xv2_x[1] - xv2_x[0], xv2_y[1] - xv2_y[0], xv2_top_z - xv2_motor_face_z]);
    // foot down to the platform (filament side only, clear of the motor)
    translate([xv2_x[0], xv2_base_y_min, xv2_base_z])
        cube([xv2_x[1] - xv2_x[0], xv2_y[1] - xv2_base_y_min, xv2_top_z - xv2_base_z]);
    // motor flange + worm column
    translate([mx - xv2_flange / 2, my - xv2_flange / 2, xv2_motor_face_z])
        cube([xv2_flange, xv2_flange, xv2_top_z - xv2_motor_face_z]);
}

module along_y(x, z, d, y0, y1) translate([x, y1, z]) rotate([90, 0, 0]) cylinder(d = d, h = y1 - y0);

module xv2_cuts() {
    za = xv2_axle_z;
    // axle, bearings, drive gear + secondary gear, worm wheel (teeth + hub)
    along_y(drive_axle_x, za, drive_axle_d + 0.6, xv2_y[0] - 1, xv2_y[1] + 1);
    for (y = xv2_bearing_y) along_y(drive_axle_x, za, bearing_od + 0.2, y - bearing_w / 2 - 0.1, y + bearing_w / 2 + 0.1);
    for (x = [drive_axle_x, -drive_axle_x])
        along_y(x, za, xv2_gear_cavity_d, -xv2_gear_cavity_y, xv2_gear_cavity_y);
    along_y(drive_axle_x, za, xv2_wheel_od + 2, my - worm_wheel_w / 2 - 1, my + worm_wheel_w / 2 + xv2_wheel_hub_l + 1);
    // worm: hub bore + thread cavity, motor boss recess, M2 screws with head pockets
    translate([mx, my, xv2_motor_face_z - 1]) {
        cylinder(d = worm_hub_d + 2, h = worm_len - worm_thread_len + 1.5);
        translate([0, 0, worm_len - worm_thread_len]) cylinder(d = worm_od + 1.5, h = worm_thread_len + 3);
        cylinder(d = nema8_boss_d + 0.4, h = nema8_boss_h + 1.3);
    }
    for (sx = [-1, 1], sy = [-1, 1]) translate([mx + sx * nema8_hole_spacing / 2, my + sy * nema8_hole_spacing / 2, 0]) {
        cylinder(d = m2_clear, h = 100);
        translate([0, 0, xv2_motor_face_z + 4]) cylinder(d = m2_head_d, h = 100);   // 4 mm flange, M2x6..8
    }
    // filament: constrained 2 mm path, PTFE inlet on top
    cylinder(d = xv2_filament_d, h = 200);
    translate([0, 0, xv2_top_z - 8]) cylinder(d = xv2_ptfe_d, h = 10);
    // lever: swept clearance (reference lever, small offsets)
    for (dx = [-0.4, 0, 0.4], dz = [-0.4, 0, 0.4]) translate([dx, 0, dz]) lever_ref();
    // lever cut-out on the -X side
    translate([xv2_x[0] - 1, -14.8, xv2_base_z - 1]) cube([xv2_lever_slot_x[0] - xv2_x[0] + 1, 21, xv2_axle_z - xv2_base_z + 1]);
    translate([xv2_x[0] - 1, -14.8, xv2_axle_z - 0.01]) cube([xv2_lever_slot_x[1] - xv2_x[0] + 1, 21, 20]);
    // lever pivot M3 along Y through the whole body
    along_y(lever_pivot[0], lever_pivot[1] + xv2_raise, m3_clear, xv2_y[0] - 1, xv2_y[1] + 1);
    // hotend screw heads on the platform top
    for (a = [45:90:315]) rotate(a) translate([hotend_stack_hole_r, 0, xv2_base_z - 1]) cylinder(d = m3_head_d + 1, h = 4.5);
    // base bolts: heat-set inserts from below
    for (b = xv2_base_bolts) translate([b[0], b[1], xv2_base_z - 0.1]) cylinder(d = m3_insert_d, h = m3_insert_l);
    // halves bolts: clearance + head pocket in the top, inserts in the bottom
    for (b = xv2_halves_bolts) translate([b[0], b[1], 0]) {
        translate([0, 0, xv2_axle_z - m3_insert_l]) cylinder(d = m3_insert_d, h = m3_insert_l + 0.1);
        translate([0, 0, xv2_axle_z]) cylinder(d = m3_clear, h = 50);
        translate([0, 0, xv2_top_z - 3.5]) cylinder(d = m3_head_d, h = 10);
    }
}

module xv2_solid() difference() { xv2_body(); xv2_cuts(); }

module extruder_v2_bottom() intersection() { xv2_solid(); translate([-100, -100, 0]) cube([200, 200, xv2_axle_z]); }
module extruder_v2_top()    intersection() { xv2_solid(); translate([-100, -100, xv2_axle_z]) cube([200, 200, 100]); }

part = "both";  // [both, bottom, top]
if (part == "bottom" || part == "both") color("royalblue") extruder_v2_bottom();
if (part == "top"    || part == "both") color("deepskyblue") extruder_v2_top();
