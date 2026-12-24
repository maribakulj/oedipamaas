:- consult(charger).
chaine(S) :- wordnet:s(S, 1, W, _, _, _), wordnet:lexfile(S, Lf), format(" ~w(~w,~w)", [W, S, Lf]), ( ( wordnet:hyp(S, P) ; wordnet:ins(S, P) ) -> chaine(P) ; nl ).
main :- chaine(111636566), chaine(112567490).
:- initialization((main, halt)).
