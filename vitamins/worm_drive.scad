// Drive train inside the extruder housing, in machine coordinates:
// 5 mm axle along Y, 30T worm wheel + drive gear on it, worm on the motor shaft.
include <../config.scad>

module worm_drive() {
    rotate([-90, 0, 0]) translate([drive_axle_x, -extruder_split_z, 0]) {   // axle frame: Z along +Y
        color("silver") translate([0, 0, drive_axle_y[0]]) cylinder(d = drive_axle_d, h = drive_axle_y[1] - drive_axle_y[0]);
        for (y = bearing_y) color("lightsteelblue") translate([0, 0, y - bearing_w / 2]) cylinder(d = bearing_od, h = bearing_w);
        color("goldenrod") translate([0, 0, motor_xy[1] - worm_wheel_w / 2])
            cylinder(d = worm_module * (worm_wheel_teeth + 2), h = worm_wheel_w);
        color("darkgoldenrod") translate([0, 0, drive_gear_y - drive_gear_len / 2]) cylinder(d = drive_gear_od, h = drive_gear_len);
    }
    // worm: threads at the bottom, set-screw hub on the motor shaft above
    translate([motor_xy[0], motor_xy[1], worm_top_z - worm_len]) {
        color("lightgray") cylinder(d = worm_od, h = worm_thread_len);
        color("silver") cylinder(d = worm_hub_d, h = worm_len);
    }
    // filament
    color("red") translate([0, 0, nozzle_tip_z]) cylinder(d = filament_d, h = motor_face_z - nozzle_tip_z);
}

worm_drive();
