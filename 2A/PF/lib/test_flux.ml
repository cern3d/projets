open State
open Iterator
open Game

(* Helper for tests: constant mouse input *)
let fake_mouse = Flux.constant (400., false)

(* Helper to extract n elements from a flux for verification *)
let take n flux =
  let rec aux n f acc =
    if n = 0
    then List.rev acc
    else (
      match Flux.uncons f with
      | None -> List.rev acc
      | Some (x, f') -> aux (n - 1) f' (x :: acc))
  in
  aux n flux []

(* Test that the game loop actually produces the requested number of states *)
let%test_unit "run_produces_states" =
  let states = take 10 (run_with_mouse fake_mouse etat0) in
  assert (List.length states = 10)

(* Test that the ball position is actually changing between consecutive states *)
let%test_unit "states_evolve" =
  let states = take 5 (run_with_mouse fake_mouse etat0) in
  match states with
  | e1 :: e2 :: _ ->
    let (x1, y1), _ = e1.ball in
    let (x2, y2), _ = e2.ball in
    (* Verify that the ball has moved in at least one dimension *)
    assert (x1 <> x2 || y1 <> y2)
  | _ ->
    (* Fail if the flux didn't produce enough states to compare *)
    assert false
