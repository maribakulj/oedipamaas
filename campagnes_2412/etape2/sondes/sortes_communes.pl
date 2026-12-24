% La table de sortes des sondes S6 et S7 (candidate ; spécification § 4.3). Un couple n'est déclaré disjoint que si aucun
% synset de WordNet 3.0 n'est sous les deux (INV-S1), vérifié au chargement.
sorte(personne, 100007846). sorte(animal, 100015388). sorte(plante, 100017222). sorte(artefact, 100021939).
sorte(nourriture, 100021265). sorte(partie_du_corps, 105220461). sorte(lieu, 100027167). sorte(substance, 100019613).
sorte(objet_naturel, 100019128). sorte(sentiment, 100026192). sorte(acte, 100030358). sorte(evenement, 100029378).
sorte(attribut, 100024264). sorte(communication, 100033020). sorte(groupe, 100031264).
:- table desc/2.
desc(S, D) :- ( wordnet:hyp(D0, S) ; wordnet:ins(D0, S) ), ( D = D0 ; desc(D0, D) ).
:- dynamic disj/2, sous_sorte/2.
preparer_sortes :-
    findall(A-Ds, ( sorte(A, S), findall(D, desc(S, D), D0), sort([S|D0], Ds) ), T),
    forall(member(A-Ds, T), forall(member(D, Ds), assertz(sous_sorte(D, A)))),
    forall(( member(A-DA, T), member(B-DB, T), A @< B, ord_intersection(DA, DB, []) ), ( assertz(disj(A, B)), assertz(disj(B, A)) )),
    aggregate_all(count, disj(_, _), ND), NP is ND // 2, format("couples de sortes déclarés disjoints (INV-S1 vérifié) : ~d~n", [NP]).
disjoints(S1, S2) :- sous_sorte(S1, A), sous_sorte(S2, B), disj(A, B), !.
% La cohérence d'une sorte (spécification § 4.3, INV-S2) : la catégorie du fichier lexicographique d'un synset, quand elle
% correspond à une sorte, doit être parmi les sortes que lui donne l'hyperonymie ; sinon les deux sources de WordNet se
% contredisent sur ce synset, qui n'entre dans aucune exclusion.
lexsorte('noun.person', personne). lexsorte('noun.animal', animal). lexsorte('noun.plant', plante).
lexsorte('noun.artifact', artefact). lexsorte('noun.food', nourriture). lexsorte('noun.body', partie_du_corps).
lexsorte('noun.location', lieu). lexsorte('noun.substance', substance). lexsorte('noun.feeling', sentiment).
lexsorte('noun.act', acte). lexsorte('noun.event', evenement). lexsorte('noun.attribute', attribut).
lexsorte('noun.communication', communication). lexsorte('noun.group', groupe).
coherent(S) :- ( wordnet:lexfile(S, Lf), lexsorte(Lf, A) -> sous_sorte(S, A) ; true ).
disjoints_coherents(S1, S2) :- coherent(S1), coherent(S2), disjoints(S1, S2).
