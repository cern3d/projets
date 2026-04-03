open State
open Iterator
open Game

let fake_mouse = Flux.constant (400., false)
let fake_mouse_down = Flux.constant (Box.supx /. 2., false)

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

let%test_unit "score_is_non_negative" =
  let etat = { etat0 with ball = (400., 300.), (0., 400.) } in
  let states = take 200 (run_with_mouse fake_mouse etat) in
  let scores = List.map (fun e -> e.score) states in
  assert (List.for_all (fun s -> s >= 0) scores)

let%test_unit "blocks_disappear_on_collision" =
  (* Position the ball just below the blocks with upward velocity *)
  let etat = { etat0 with ball = (400., 550.), (0., -200.) } in
  let states = take 200 (run_with_mouse fake_mouse etat) in
  let initial_blocks = List.length (List.filter (fun b -> b.alive) etat.blocks) in
  let blocks_counts =
    List.map (fun e -> List.length (List.filter (fun b -> b.alive) e.blocks)) states
  in
  (* Check if at least one state has fewer alive blocks than we started with *)
  assert (List.exists (fun n -> n < initial_blocks) blocks_counts)

let%test_unit "lives_decrease_when_ball_exits_bottom" =
  let etat = { etat0 with ball = (Box.supx /. 2., 10.), (0., -500.); lives = 3 } in
  let states = take 50 (run_with_mouse fake_mouse_down etat) in
  let lives_history = List.map (fun e -> e.lives) states in
  assert (List.exists (fun l -> l < 3) lives_history)
