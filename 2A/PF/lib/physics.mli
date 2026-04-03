open State

val step :
  (float * bool) ->
  etat ->
  etat option

(* exposed for testing *)
val aabb_collision :
  (float * float * float * float) ->
  (float * float * float * float) ->
  bool

val rebond_x : float -> float -> float
