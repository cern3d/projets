open State
open Iterator

let graphic_format =
  Format.sprintf
    " %dx%d+50+50"
    (int_of_float ((2. *. Box.marge) +. Box.supx -. Box.infx))
    (int_of_float ((2. *. Box.marge) +. Box.supy -. Box.infy))

    (* draw_state : etat -> unit
     Affiche l'intégralité des éléments de l'état actuel (balle, raquette, briques, HUD).
     Paramètres :
         etat : etat, l'état actuel du jeu à dessiner
     Retour :
     - unit
  *)
let draw_state etat =
  let (x, y), _ = etat.ball in
  Graphics.draw_circle (int_of_float x) (int_of_float y) 5;
  let px, _ = etat.paddle in
  let w = 60
  and h = 10 in
  Graphics.fill_rect (int_of_float (px -. (float w /. 2.))) 20 w h;
  (* blocks *)
  List.iter
    (fun b ->
       if b.alive
       then (
         let bx, by = b.pos in
         Graphics.set_color Graphics.red;
         Graphics.fill_rect
           (int_of_float bx)
           (int_of_float by)
           (int_of_float b.w)
           (int_of_float b.h)))
    etat.blocks;
  Graphics.set_color Graphics.black;
  Graphics.moveto (int_of_float Box.infx) (int_of_float (Box.infy +. 5.));
  Graphics.draw_string (Printf.sprintf "Lives: %d | Score: %d" etat.lives etat.score)

  (* draw : etat flux -> unit
     Initialise la fenêtre graphique et gère la boucle d'affichage à partir d'un flux d'états.
     Paramètres :
         flux_etat : etat flux, la séquence des états de jeu produite par le moteur
     Retour :
     - unit, affiche le score final dans la console à la fermeture
  *)
let draw flux_etat =
  let rec loop flux_etat last_score =
    match Flux.(uncons flux_etat) with
    | None -> last_score
    | Some (etat, flux_etat') ->
      Graphics.clear_graph ();
      (* DESSIN ETAT *)
      draw_state etat;
      (* FIN DESSIN ETAT *)
      Graphics.synchronize ();
      Unix.sleepf Init.dt;
      loop flux_etat' (score etat)
  in
  Graphics.open_graph graphic_format;
  Graphics.auto_synchronize false;
  let score = loop flux_etat 0 in
  Format.printf "Score final : %d@\n" score;
  Graphics.close_graph ()
