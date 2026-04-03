open Physics
open State


(* Axis-Aligned Bounding Box Collision Tests *)
let%test "aabb_collision_overlap" = aabb_collision (0., 0., 10., 10.) (5., 5., 15., 15.)

let%test "aabb_collision_no_overlap" =
  not (aabb_collision (0., 0., 10., 10.) (20., 20., 30., 30.))

let%test "aabb_collision_edge_case" = aabb_collision (0., 0., 10., 10.) (9., 9., 20., 20.)

(* X-Axis Rebound (Reflection) Tests *)
let%test "rebond_x_lower_boundary" = rebond_x Box.infx (-100.) = 100.
let%test "rebond_x_upper_boundary" = rebond_x Box.supx 100. = -100.
let%test "rebond_x_no_collision" = rebond_x 400. 100. = 100.
