// Derived values and checks. Run: make report   (or: openscad -o report.echo report.scad)
// Nothing is drawn; every line is an ECHO. A failed hard check stops with an assert.
include <config.scad>

function f(x) = round(x * 1000) / 1000;

echo("== 1. MACHINE");
echo(str("tower_ext_r ", tower_ext_r, "  (frame_grow ", frame_grow, ")"));
echo(str("frame plate: corner centre ", f(frame_plate_corner_c), ", edge ", f(frame_plate_edge),
         ", width ", f(2 * (frame_plate_corner_c * cos(30) + frame_plate_corner_r)),
         ", panel slot ", f(frame_panel_slot_l), " @ r ", f(frame_panel_slot_r)));
echo(str("bed ", bed_size, " x ", bed_size, ", centre y ", bed_center_y));

echo("== 2. KINEMATICS");
echo(str("carriage ball radius ", f(carriage_joint_r), " = tower ", tower_ext_r, " - ", extrusion / 2,
         " - rail ", rail_block_h, " - carriage ", carriage_plate_t, " - ball ", ball_offset));
echo(str("delta_radius from geometry ", f(delta_radius_geom), "  | Klipper calibrated ", delta_radius,
         "  | difference ", f(delta_radius_geom - delta_radius)));
echo(str("arm_length ", arm_length, ", arm_spacing ", arm_spacing, ", effector joint offset ", effector_joint_offset));

echo("== 3. EFFECTOR");
echo(str("edge ", f(effector_edge), ", tip ", effector_tip, ", window edge ", f(effector_win_edge),
         ", ball centre z ", f(effector_joint_z)));

echo("== 5. TOOL HEAD (Z0 = effector underside)");
echo(str("hotend seat z ", hotend_mount_under_z, " -> nozzle tip z ", f(nozzle_tip_z)));
echo(str("extruder seat z ", hotend_mount_top_z, " -> drive axle z ", f(extruder_split_z),
         " -> extruder top z ", f(extruder_top_z), " -> motor face z ", f(motor_face_z),
         " -> motor top z ", f(motor_face_z + nema8_len)));
echo(str("worm centre distance ", worm_center_dist, " (nominal ", worm_center_dist_ideal,
         ", ", f(worm_center_dist - worm_center_dist_ideal), ") -> motor axis ", [f(motor_xy[0]), f(motor_xy[1])]));
thread_lo = worm_top_z - worm_len;
thread_hi = thread_lo + worm_thread_len;
echo(str("worm threads z ", f(thread_lo), "..", f(thread_hi), " around axle z ", f(extruder_split_z)));
echo(str("lever pivot ", [f(lever_pivot[0]), f(lever_pivot[1])], ", secondary shaft ",
         [f(secondary_shaft[0]), f(secondary_shaft[1])], ", tension screw y/z ",
         [f(lever_tension_screw[0]), f(lever_tension_screw[1])]));

// ---- hard checks --------------------------------------------------------
assert(thread_lo < extruder_split_z && extruder_split_z < thread_hi,
       "worm threads do not reach the drive axle height");
assert(abs(worm_center_dist - worm_center_dist_ideal) <= 0.3,
       "worm centre distance more than 0.3 from nominal");
assert(motor_face_z - worm_top_z >= 0.2, "worm hub touches the motor face");
assert(effector_win_edge > effector_hole_d / 2, "effector window smaller than the hotend clearance");
// ---- soft checks ---------------------------------------------------------
if (abs(delta_radius_geom - delta_radius) > 1)
    echo("WARNING: geometric delta_radius differs from Klipper by more than 1 mm");
echo("== checks passed");
