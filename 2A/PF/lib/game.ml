open Iterator
open State
open Physics

let game_hello () = print_endline "Hello, Newtonoiders!"

(* run_with_mouse : (float * bool) Flux.t -> etat -> etat Flux.t
     Génère le flux des états du jeu en fonction des mouvements de la souris.
     Utilise Flux.unfold pour maintenir l'état interne et consommer les entrées.
     Paramètres :
         mouse_flux : (float * bool) Flux.t, flux des positions x et clics souris
         etat0 : etat, l'état initial du jeu
     Retour :
     - un flux (Flux.t) d'états successifs représentant le déroulement de la partie
  *)
let run_with_mouse (mouse_flux : (float * bool) Flux.t) (etat0 : etat) =
  Flux.unfold
    (fun (etat, mouse_flux) ->
       match Flux.uncons mouse_flux with
       | None -> None
       | Some (mouse_evt, mouse_flux') ->
         (match step mouse_evt etat with
          | None -> None
          | Some etat' -> Some (etat', (etat', mouse_flux'))))
    (etat0, mouse_flux)
