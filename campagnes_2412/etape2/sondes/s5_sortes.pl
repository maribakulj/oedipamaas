% S5 : une table de sortes disjointes est-elle tenable sur WordNet 3.0 ? Pour des sortes candidates, le nombre de synsets
% placés sous les deux (hyperonymie et instance, clôture réflexive et transitive).
:- consult(charger).
sorte(entite_physique, 'physical entity', 1). sorte(abstraction, abstraction, 6).
sorte(personne, person, 1). sorte(animal, animal, 1). sorte(plante, plant, 2). sorte(artefact, artifact, 1).
sorte(nourriture, food, 1). sorte(partie_du_corps, 'body part', 1). sorte(acte, act, 2). sorte(evenement, event, 1).
sorte(attribut, attribute, 2). sorte(communication, communication, 2). sorte(lieu, location, 1). sorte(substance, substance, 1).
sorte(objet_naturel, 'natural object', 1). sorte(sentiment, feeling, 1). sorte(groupe, group, 1).
id(Nom, S) :- sorte(Nom, W, K), wordnet:s(S, _, W, n, K, _), !.
:- dynamic sous_de/2.
descendants(S, Ds) :- findall(D, desc(S, D), D0), sort([S|D0], Ds).
:- table desc/2.
desc(S, D) :- ( wordnet:hyp(D0, S) ; wordnet:ins(D0, S) ), ( D = D0 ; desc(D0, D) ).
main :-
    findall(Nom-S-Ds, ( sorte(Nom, _, _), id(Nom, S), descendants(S, Ds) ), T),
    forall(member(Nom-S-Ds, T), ( length(Ds, N), wordnet:s(S, 1, W, _, _, _), format("~w = ~w (~w) : ~d synsets~n", [Nom, S, W, N]) )),
    format("~nCouples de sortes et synsets placés sous les deux (0 : disjointes dans WordNet) :~n", []),
    forall(( append(_, [A-_-DA|R], T), member(B-_-DB, R) ),
      ( ord_intersection(DA, DB, I), length(I, NI),
        ( NI > 0 -> length(I, _), premiers(3, I, Ex), findall(Wx, ( member(X, Ex), wordnet:s(X, 1, Wx, _, _, _) ), Wxs),
                    format("  ~w / ~w : ~d  ex. ~w~n", [A, B, NI, Wxs])
        ;   format("  ~w / ~w : 0~n", [A, B]) ) )).
premiers(K, Xs, P) :- length(Xs, L), M is min(K, L), length(P, M), append(P, _, Xs).
:- initialization((main, halt)).
