open Libnewtonoid
open State
open Iterator
open Input
open Physics
open Render

(* run : etat -> etat Flux.t
     Produit le flux principal du jeu en transformant l'état initial via 
     les entrées utilisateur (souris) et les règles de physique.
     Paramètres :
         etat0 : etat, l'état initial au lancement du jeu
     Retour :
     - un flux d'états (Flux.t) qui s'arrête en cas de "Game Over"
  *)
let run (etat0 : etat) : etat Flux.t =
  Flux.unfold
    (fun (etat, mouse_flux) ->
       match Flux.uncons mouse_flux with
       | None -> None
       | Some (mouse_evt, mouse_flux') ->
         (match step mouse_evt etat with
          | None -> None (* Game over: flux ends *)
          | Some etat' -> Some (etat', (etat', mouse_flux'))))
    (etat0, mouse)

    (* Point d'entrée principal du programme :
   Lance la boucle de rendu graphique en consommant le flux généré par 'run'.
*)
let () = draw (run etat0)
