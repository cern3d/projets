open State

let contact_x x dx =
  let xmin, xmax = Box.infx, Box.supx in
  (x <= xmin && dx < 0.) || (x >= xmax && dx > 0.)

let rebond_x : float -> float -> float = fun x dx -> if contact_x x dx then -.dx else dx

let block_box b =
  let x, y = b.pos in
  x, y, x +. b.w, y +. b.h

(* paddle_box : etat -> float * float * float * float
     Calcule les coordonnées de la boîte englobante de la raquette.
     Paramètres :
         etat : etat, l'état actuel pour obtenir la position de la raquette
     Retour :
     - un tuple (xmin, ymin, xmax, ymax)
  *)
let paddle_box etat =
  let px, _ = etat.paddle in
  px -. (paddle_w /. 2.), 20., px +. (paddle_w /. 2.), 20. +. paddle_h

(* ball_box : etat -> float * float * float * float
     Calcule les coordonnées de la boîte englobante de la balle.
     Paramètres :
         etat : etat, l'état actuel pour obtenir la position de la balle
     Retour :
     - un tuple (xmin, ymin, xmax, ymax)
  *)
let ball_box etat =
  let (x, y), _ = etat.ball in
  x -. ball_r, y -. ball_r, x +. ball_r, y +. ball_r


  (* aabb_collision : (float*float*float*float) -> (float*float*float*float) -> bool
     Teste la collision entre deux boîtes englobantes (AABB).
     Paramètres :
         box1, box2 : coordonnées (min/max) des deux objets
     Retour :
     - true si les boîtes se chevauchent, false sinon
  *)
let aabb_collision (x1_min, y1_min, x1_max, y1_max) (x2_min, y2_min, x2_max, y2_max) =
  x1_min < x2_max && x1_max > x2_min && y1_min < y2_max && y1_max > y2_min

let acceleration = 1.025
let max_v = 600.
let gravity = -150.0
let time_accel = 1.0005


  (* accel : float -> float
     Applique une accélération à une vitesse tout en respectant un plafond maximum.
     Paramètres :
         v : float, la vitesse actuelle
     Retour :
     - la nouvelle vitesse limitée par max_v
  *)
let accel v =
  let new_v = v *. acceleration in
  if new_v > max_v then max_v else if new_v < -.max_v then -.max_v else new_v


  (* reset_ball : etat -> etat
     Réinitialise la position de la balle et retire une vie.
     Paramètres :
         etat : etat, l'état actuel avant perte de vie
     Retour :
     - le nouvel état avec la balle au centre et lives - 1
  *)
let reset_ball etat =
  { etat with ball = (Box.supx /. 2., 40.), (300., 300.); lives = etat.lives - 1 }


(* step : (float * bool) -> etat -> etat option
     Calcule l'étape suivante du jeu (physique, collisions, score).
     Paramètres :
         inputs : (mouse_x, pressed), entrées utilisateur
         etat : etat, l'état actuel du jeu
     Retour :
     - Some(etat) pour l'étape suivante, ou None si la partie est finie (game over)
  *)  
let step ((mouse_x, _pressed) : float * bool) (etat : etat) : etat option =
  let (x, y), (vx, vy) = etat.ball in
  (* gravity constantly modifying vy*)
  let vy_g = vy +. (gravity *. Init.dt) in
  let vx_t = vx *. time_accel in
  let vy_t = vy_g *. time_accel in
  (* Wall collisions *)
  let vx' = rebond_x x vx_t in
  let vy' = if y >= Box.supy && vy_t > 0. then -.vy_t else vy_t in
  (* Ball moves *)
  let x' = x +. (vx' *. Init.dt) in
  let y' = y +. (vy' *. Init.dt) in
  (* Game over if ball leaves bottom *)
  if y' < Box.infy
  then if etat.lives > 1 then Some (reset_ball etat) else None
  else (
    let ball_tmp = (x', y'), (vx', vy') in
    (* Update paddle from mouse *)
    let old_px, _ = etat.paddle in
    (* old paddle postion *)
    let paddle_x = min Box.supx (max Box.infx mouse_x) in
    let paddle_y = snd etat.paddle in
    let paddle_speed = (paddle_x -. old_px) /. Init.dt in
    let etat_tmp = { etat with ball = ball_tmp; paddle = paddle_x, paddle_y } in
    (* Paddle collision *)
    let bx_min, by_min, bx_max, by_max = ball_box etat_tmp in
    let px_min, py_min, px_max, py_max = paddle_box etat_tmp in
    let vx_tmp, vy_tmp =
      if aabb_collision (bx_min, by_min, bx_max, by_max) (px_min, py_min, px_max, py_max)
      then
        accel vx' +. (paddle_speed *. 0.2), -.accel vy'
        (* reflect vertically, impulses and accelerates until a limit of v = 600 *)
      else vx', vy'
    in
    (* Block collisions and score increment *)
    let vx_final, vy_final, blocks', score_inc =
      List.fold_left
        (fun (vx_acc, vy_acc, acc_blocks, acc_score) b ->
           if not b.alive
           then vx_acc, vy_acc, b :: acc_blocks, acc_score
           else (
             let b_minx, b_miny, b_maxx, b_maxy = block_box b in
             if
               aabb_collision
                 (bx_min, by_min, bx_max, by_max)
                 (b_minx, b_miny, b_maxx, b_maxy)
             then
               ( accel vx_acc
               , -.accel vy_acc
               , { b with alive = false } :: acc_blocks
               , acc_score + 1 )
             else vx_acc, vy_acc, b :: acc_blocks, acc_score))
        (vx_tmp, vy_tmp, [], 0)
        etat_tmp.blocks
    in
    let ball_final = (x', y'), (vx_final, vy_final) in
    (* Return updated state *)
    Some
      { etat_tmp with
        ball = ball_final
      ; blocks = List.rev blocks'
      ; score = etat_tmp.score + score_inc
      })
