open Physics
open State


(* Helper for simple motion *)
let%test_unit "step_simple_motion" =
  let etat = { etat0 with ball = (100., 100.), (0., 100.); lives = 3 } in
  match step (100., false) etat with
  | None -> assert false
  | Some e' ->
    let (_, y'), _ = e'.ball in
    assert (y' > 100.)

(* Helper for losing a life *)
let%test_unit "ball_lost" =
  let etat = { etat0 with ball = (200., 15.), (0., -300.); lives = 2 } in
  match step (200., false) etat with
  | None -> assert false
  | Some e' -> assert (e'.lives = 1)

(* Helper for game over state *)
let%test_unit "game_over" =
  let etat = { etat0 with ball = (200., 15.), (0., -300.); lives = 1 } in
  match step (200., false) etat with
  | None -> () (* Success: None indicates game over *)
  | Some _ -> assert false

(* Helper for paddle physics *)
let%test_unit "paddle_collision" =
  let etat =
    { etat0 with
      ball = (Box.supx /. 2., 30.), (0., -200.)
    ; paddle = Box.supx /. 2., false
    }
  in
  match step (Box.supx /. 2., false) etat with
  | None -> assert false
  | Some e' ->
    let _, (_, vy') = e'.ball in
    assert (vy' > 0.)

(* Helper for block interaction *)
let%test_unit "block_collision_and_score" =
  let block = { pos = 100., 100.; w = 40.; h = 10.; alive = true } in
  let etat =
    { etat0 with ball = (110., 105.), (0., 50.); blocks = [ block ]; score = 0 }
  in
  match step (110., false) etat with
  | None -> assert false
  | Some e' ->
    assert (e'.score = 1);
    assert (List.for_all (fun b -> not b.alive) e'.blocks)
