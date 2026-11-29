// Motor-down study: NEMA8 hanging below the extruder, worm pointing up.
// Open in OpenSCAD, Window > Customizer, and move the sliders; the console
// prints the clearances (negative = collision).
//
// Geometry rules:
//  - the worm must sit worm_center_dist_ideal (12.0) from the drive axle, at
//    axle height, so the motor axis is at x = drive_axle_x +/- 12;
//  - the worm wheel can slide along the axle, so motor Y is free;
//  - the worm hub grips the motor shaft, threads above it, centred on the axle.

include <../config.scad>
use <../parts/effector_plate.scad>
use <../vitamins/fluxheat_v6_alps.scad>
use <../vitamins/nema8.scad>

/* [Study] */
// raise the extruder (drive axle) above today's height [mm]
extruder_raise = 10;   // [0:1:20]
// also raise the hotend by the same amount (moves the nozzle up)
raise_hotend   = false;
// motor body length: 39.3 = 8HS15 today, ~33 / ~28 = shorter NEMA8s
motor_len      = 39.3; // [28:0.5:40]
// motor on the +X side (+1, where it is today) or the idler side (-1)
motor_side     = 1;    // [-1, 1]
// motor position along the axle (Y)
motor_y        = 20.75;// [-35:0.25:35]
// show the current hotend-mount (its feet block most positions)
show_current_mount = true;

/* [Hidden] */
R      = extruder_raise;
axle_z = extruder_split_z + R;
mx     = drive_axle_x + motor_side * worm_center_dist_ideal;
face_z = axle_z - (worm_len - worm_thread_len / 2) - 0.5;
bot_z  = face_z - motor_len;
hot_z  = hotend_mount_under_z + (raise_hotend ? R : 0);

module study() {
    effector_plate();
    translate([0, 0, hot_z]) fluxheat_v6_alps();
    if (show_current_mount)
        color("orange", 0.5) translate([0, 10, 0]) import("../reference/effector_group/hotend-mount.stl");
    // drive axle, drive gear at the filament, worm wheel under the worm
    rotate([-90, 0, 0]) translate([drive_axle_x, -axle_z, 0]) {
        color("silver") translate([0, 0, min(-12, motor_y - 6)])
            cylinder(d = drive_axle_d, h = abs(motor_y) + 18);
        color("darkgoldenrod") translate([0, 0, -drive_gear_len / 2]) cylinder(d = drive_gear_od, h = drive_gear_len);
        color("goldenrod") translate([0, 0, motor_y - worm_wheel_w / 2])
            cylinder(d = worm_module * (worm_wheel_teeth + 2), h = worm_wheel_w);
    }
    // worm (hub at the bottom on the shaft, threads on top) and motor
    translate([mx, motor_y, face_z]) {
        color("silver") translate([0, 0, 0.5]) cylinder(d = worm_hub_d, h = worm_len - worm_thread_len);
        color("lightgray") translate([0, 0, 0.5 + worm_len - worm_thread_len]) cylinder(d = worm_od, h = worm_thread_len);
        mirror([0, 0, 1]) nema8(len = motor_len);
    }
    color("red") translate([0, 0, hot_z - alps_h - hotend_len]) cylinder(d = filament_d, h = axle_z + 15);
}

// clearances (2D footprint checks)
half = nema8_size / 2;
function d_box_pt(cx, cy, px, py) =
    let(dx = max(abs(px - cx) - half, 0), dy = max(abs(py - cy) - half, 0)) sqrt(dx * dx + dy * dy);
clear_heatsink = d_box_pt(mx, motor_y, 0, 0) - heatsink_d / 2;
legs = [for (a = tower_angles) [effector_tongue_r * cos(a), effector_tongue_r * sin(a)]];
clear_legs = min([for (l = legs) d_box_pt(mx, motor_y, l[0], l[1])]) - 12.1 / 2;
echo(str("motor axis x=", mx, " y=", motor_y, " | face z=", face_z, " bottom z=", bot_z,
         " | above effector top: ", bot_z - effector_t,
         " | to heatsink: ", clear_heatsink, " | to current mount feet: ", clear_legs));

study();
