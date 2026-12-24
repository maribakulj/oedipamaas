% S9 : l'appariement forcé des deux libellés (spécification § 4.2, règle C-trad) : un mot u (en) et un mot v (fr) d'une même
% notation sont appariés si, à catégorie égale, ils partagent un sens, que v est le seul partenaire de u et u le seul de v.
:- consult(charger).
:- dynamic part/4.
mots(N, L, Ws) :- compilation:mots_de(N, L, Ws).
preparer :- forall(( definitions_index:definition(N, en, _), mots(N, en, Us), mots(N, fr, Vs), member(U, Us), member(V, Vs),
                    once(( compilation:sens_lex(en, U, P, S), compilation:sens_lex(fr, V, P, S) )) ), assertz(part(N, U, V, x))).
main :- preparer,
  aggregate_all(count, U-N, distinct(U-N, part(N, U, _, _)), NU),
  aggregate_all(count, ( distinct(U-N, part(N, U, _, _)), apparie(N, U, _) ), NA),
  format("mots anglais (notation, mot) avec au moins un partenaire français : ~d ; appariés (appariement forcé) : ~d~n", [NU, NA]),
  forall(member(N-U, ['11D353'-crown, '11D353'-head, '25F23(WEASEL)'-weasel, '11F232'-serpent, '10'-cosmos, '11D351'-crown]),
    ( findall(V, part(N, U, V, _), Vs), ( apparie(N, U, V1) -> R = V1 ; R = non ), format("  ~w ~q : partenaires ~w ; apparié : ~w~n", [N, U, Vs, R]) )).
apparie(N, U, V) :- findall(V0, part(N, U, V0, _), [V]), findall(U0, part(N, U0, V, _), [U]).
:- initialization((main, halt)).
