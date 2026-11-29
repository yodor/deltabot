// Effector group, assembled from the original Tinkercad STL exports in
// reference/. Used as the target while each part is rebuilt parametrically:
// swap an import() for the new module and check that it lines up.
//
// The Tinkercad exports share one frame with the nozzle axis at (0, -10);
// shifting by +10 in Y puts the nozzle at the machine origin like config.scad.

include <../config.scad>
use <../vitamins/fluxheat_v6_alps.scad>
use <../vitamins/nema8.scad>
use <../vitamins/worm_drive.scad>
use <../vitamins/fan.scad>

R = "../reference/";
show_printed  = true;
show_vitamins = true;       // hotend, motor, worm drive, fans

// NEMA8 flange on top of extruder-top, Tinkercad frame (16 mm boss, 15 mm M2 square)
tc_motor_xy  = [16.13, -1.10];
tc_flange_z  = 62.4;

module ref(f, c) color(c) import(str(R, f));

module effector_group_reference() translate([0, 10, 0]) if (show_printed) {
    ref("effector_plate.stl",                    "silver");
    ref("effector_group/hotend-mount.stl",       "orange");
    ref("effector_group/extruder-bottom.stl",    "royalblue");
    ref("effector_group/extruder-top.stl",       "deepskyblue");
    ref("effector_group/extruder-lever.stl",     "crimson");
    ref("effector_group/lever-bracket.stl",      "gold");
    ref("effector_group/fanduct-hotend.stl",     "limegreen");
    ref("effector_group/fanduct-layers.stl",     "purple");
    // exported away from its real place: its flange (hole centre 72, 29.5,
    // bottom z 75) is moved onto the motor flange of extruder-top
    translate([tc_motor_xy[0] - 72, tc_motor_xy[1] - 29.5, tc_flange_z - 75])
        ref("effector_group/nema8-attachment-and-fan-holder.stl", "dimgray");
}

// bought parts, machine frame (config.scad)
module effector_group_vitamins() {
    translate([0, 0, hotend_mount_under_z]) fluxheat_v6_alps();
    translate([motor_xy[0], motor_xy[1], motor_face_z]) nema8();
    worm_drive();
    for (z = motor_fan_z) translate([motor_xy[0], motor_fan_y, z]) rotate([-90, 0, 0])
        axial_fan(motor_fan_size, motor_fan_t);
}

echo(str("worm centre distance: design ", worm_center_dist, " / ideal ", worm_center_dist_ideal,
          ";  worm thread zone ", worm_top_z - worm_len, "..", worm_top_z - worm_len + worm_thread_len,
          " must contain axle z ", extruder_split_z));

effector_group_reference();
if (show_vitamins) effector_group_vitamins();
