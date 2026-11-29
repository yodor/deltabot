// Effector group v2: motor-down extruder at the front, new hotend mount.
include <../config.scad>
use <../parts/effector_plate.scad>
use <../parts/hotend_mount_v2.scad>
use <../parts/extruder_v2.scad>
use <../vitamins/fluxheat_v6_alps.scad>
use <../vitamins/nema8.scad>

R = "../reference/";
show_ducts = true;

module worm_drive_v2() {
    za = xv2_axle_z; mx = xv2_motor_xy[0]; my = xv2_motor_xy[1];
    rotate([-90, 0, 0]) translate([drive_axle_x, -za, 0]) {
        color("silver") translate([0, 0, xv2_y[0] + 0.5]) cylinder(d = drive_axle_d, h = xv2_y[1] - xv2_y[0] - 1);
        for (y = xv2_bearing_y) color("lightsteelblue") translate([0, 0, y - bearing_w / 2]) cylinder(d = bearing_od, h = bearing_w);
        color("darkgoldenrod") translate([0, 0, -drive_gear_len / 2]) cylinder(d = drive_gear_od, h = drive_gear_len);
        color("goldenrod") translate([0, 0, my - worm_wheel_w / 2]) {
            cylinder(d = xv2_wheel_od, h = worm_wheel_w);
            cylinder(d = 10, h = worm_wheel_w + xv2_wheel_hub_l);
        }
    }
    translate([mx, my, xv2_motor_face_z + 0.5]) {
        color("silver") cylinder(d = worm_hub_d, h = worm_len - worm_thread_len);
        color("lightgray") translate([0, 0, worm_len - worm_thread_len]) cylinder(d = worm_od, h = worm_thread_len);
    }
    translate([mx, my, xv2_motor_face_z]) mirror([0, 0, 1]) nema8();
    color("red") translate([0, 0, nozzle_tip_z]) cylinder(d = filament_d, h = xv2_top_z - nozzle_tip_z + 10);
}

effector_plate();
translate([0, 0, hotend_mount_under_z]) fluxheat_v6_alps();
color("orange") hotend_mount_v2();
color("royalblue") extruder_v2_bottom();
color("deepskyblue") extruder_v2_top();
color("crimson") translate([0, 10, xv2_raise]) import(str(R, "effector_group/extruder-lever.stl"));
color("gold") translate([0, 10, xv2_raise]) import(str(R, "effector_group/lever-bracket.stl"));
worm_drive_v2();
if (show_ducts) color("limegreen", 0.6) translate([0, 10, 0]) import(str(R, "effector_group/fanduct-hotend.stl"));
