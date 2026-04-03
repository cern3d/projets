module Init = struct
  let dt = 1. /. 60. (* 60 Hz *)
end

module Box = struct
  let marge = 10.
  let infx = 10.
  let infy = 10.
  let supx = 790.
  let supy = 590.
end

type block =
  { pos : float * float (* top-left corner *)
  ; w : float
  ; h : float
  ; alive : bool
  }

type etat =
  { ball : (float * float) * (float * float)
  ; paddle : float * bool
  ; blocks : block list
  ; score : int
  ; lives : int
  }

  (* init_blocks : int -> int -> block list
     Initialise la liste des briques du jeu en calculant leurs positions
     et dimensions en fonction de l'espace disponible dans la Box.
     Paramètres :
         rows : int, nombre de rangées de briques
         cols : int, nombre de colonnes de briques
     Retour :
     - Une liste de structures 'block' initialisées
  *)

let init_blocks rows cols =
  let gap = 5. in
  let w, h =
    (Box.supx -. Box.infx -. (float_of_int (cols - 1) *. gap)) /. float_of_int cols, 10.
  in
  let rec make r c acc =
    if r >= rows
    then acc
    else if c >= cols
    then make (r + 1) 0 acc
    else (
      let block =
        { pos = Box.infx +. (float c *. (w +. gap)), Box.supy -. (float r *. (h +. gap))
        ; w
        ; h
        ; alive = true
        }
      in
      make r (c + 1) (block :: acc))
  in
  make 0 0 []

let etat0 =
  { ball = (Box.supx /. 2., 40.), (300., 300.)
  ; paddle = Box.supx /. 2., false
  ; blocks = init_blocks 9 10
  ; score = 0
  ; lives = 3
  }

(* score : etat -> int
     Extrait le score courant d'un état donné.
     Paramètres :
         etat : etat, l'état actuel du jeu
     Retour :
     - l'entier représentant le score actuel
  *)
let score etat : int = etat.score
let paddle_w = 60.
let paddle_h = 10.
let ball_r = 5.
