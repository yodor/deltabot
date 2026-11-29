// Effector group, assembled from the original Tinkercad STL exports in
// reference/. Used as the target while each part is rebuilt parametrically:
// swap an import() for the new module and check that it lines up.
//
// The Tinkercad exports share one frame with the nozzle axis at (0, -10);
// shifting by +10 in Y puts the nozzle at the machine origin like config.scad.

R = "../reference/";
show_motor = true;          // NEMA8 placeholder

// NEMA8 motor flange on top of extruder-top (16 mm boss, 15 mm M2 square)
motor_xy     = [16.13, -1.10];      // Tinkercad frame
motor_face_z = 62.4;                // top of extruder-top
holder_flange_t = 3.5;

module ref(f, c) color(c) import(str(R, f));

module effector_group_reference() translate([0, 10, 0]) {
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
    translate([motor_xy[0] - 72, motor_xy[1] - 29.5, motor_face_z - 75])
        ref("effector_group/nema8-attachment-and-fan-holder.stl", "dimgray");
    if (show_motor)
        color("black", 0.35)
            translate([motor_xy[0] - 10, motor_xy[1] - 10, motor_face_z + holder_flange_t])
                cube([20, 20, 30]);
}

effector_group_reference();
