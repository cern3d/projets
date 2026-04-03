

module Init : sig
  val dt : float
end

module Box : sig
  val marge : float
  val infx : float
  val infy : float
  val supx : float
  val supy : float
end

type block =
  { pos : float * float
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

val paddle_w : float
val paddle_h : float
val ball_r : float

val init_blocks : int -> int -> block list

val etat0 : etat

val score : etat -> int
