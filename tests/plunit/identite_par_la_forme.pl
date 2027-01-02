/*  Aide de test : l'identité « dite par la forme » de SPEC_DISTINCTION.md v0.2, écrite pour les tests, sans aucun code du moteur.
    Ce fichier n'est pas un fichier de tests.

      (a) épithète : N1 puis N2, contigus, avec au plus un déterminant défini entre eux, sans ponctuation ni conjonction.
      (b) apposition à virgule : N1, virgule (guillemets ignorés), déterminant défini, N2 (modifieurs de N2 admis entre les deux),
          et N1 n'est le complément d'aucun nom ou verbe placé avant lui par une préposition ; rien d'autre entre N1 et la virgule.

      etablie_par_la_forme(+Mots, +I, +J)   les noms de têtes I et J (positions des mots d'une phrase) sont dits identiques ;
                                            Mots : mot(I, Forme, Lemme, UPOS, Traits, Tête, Relation, Début, Fin)
      sans_identites_etablies(+Phrases, +Requete0, -Requete)
                                            Requete0 sans les distincts(X, Y) dont X et Y sont dans la même classe des meme ÉTABLIS
                                            de la même alternative ; rien d'autre n'est retiré. La variable v(e_P_I) est le mot I
                                            de la phrase P ; toute autre variable n'établit rien (son distincts reste).

    Un nom de plusieurs mots (flat, compound, fixed) est pris comme un tout. Déterminant défini : UPOS DET avec les traits
    PronType=Art et Definite=Def (aucune liste de mots).  */
:- module(identite_par_la_forme, [ etablie_par_la_forme/3, sans_identites_etablies/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

% --- La forme ----------------------------------------------------------------------------------------------------------

etablie_par_la_forme(Ms, I, J) :-
    I \== J,
    etendue(Ms, I, DebI, FinI), etendue(Ms, J, DebJ, FinJ),
    (   FinI < DebJ -> N1 = I, Deb1 = DebI, Fin1 = FinI, N2 = J, Deb2 = DebJ
    ;   FinJ < DebI -> N1 = J, Deb1 = DebJ, Fin1 = FinJ, N2 = I, Deb2 = DebI ),
    findall(M, ( member(M, Ms), M = mot(K, _, _, _, _, _, _, _, _), K > Fin1, K < Deb2 ), Entre),
    (   epithete(Entre) -> true ; apposition_a_virgule(Ms, N1, Deb1, N2, Entre) ), !.

etendue(Ms, I, Deb, Fin) :-
    parties_du_nom(Ms, [I], Ids), min_list(Ids, Deb), max_list(Ids, Fin).
parties_du_nom(Ms, Ids0, Ids) :-
    findall(K, ( member(mot(K, _, _, _, _, H, D, _, _), Ms), memberchk(H, Ids0), \+ memberchk(K, Ids0), relation_de_nom(D) ), Ks),
    (   Ks == [] -> Ids = Ids0 ; append(Ids0, Ks, Ids1), parties_du_nom(Ms, Ids1, Ids) ).
relation_de_nom(D) :- atomic_list_concat([B|_], ':', D), memberchk(B, [flat, compound, fixed]).

epithete([]).
epithete([M]) :- defini(M).

defini(mot(_, _, _, 'DET', Traits, _, _, _, _)) :- memberchk('PronType'='Art', Traits), memberchk('Definite'='Def', Traits).

guillemet(mot(_, F, _, _, _, _, _, _, _)) :- memberchk(F, ['"', '\'', '«', '»', '“', '”', '‘', '’']).
virgule(mot(_, ',', _, _, _, _, _, _, _)).

apposition_a_virgule(Ms, N1, Deb1, N2, Entre0) :-
    exclude(guillemet, Entre0, [V, D|Modifieurs]),
    virgule(V), defini(D),
    forall(member(M, Modifieurs), modifieur_de(Ms, M, N2)),
    \+ complement_prepositionnel(Ms, N1, Deb1).

modifieur_de(Ms, mot(K, _, _, U, _, _, _, _, _), N2) :- U \== 'PUNCT', U \== 'CCONJ', domine(Ms, N2, K).
domine(Ms, A, K) :-
    memberchk(mot(K, _, _, _, _, H, _, _, _), Ms), H > 0, ( H == A -> true ; domine(Ms, A, H) ).

% N1, ou le premier conjoint dont il dépend, porte une préposition et a pour gouverneur un nom ou un verbe placé avant
complement_prepositionnel(Ms, N1, Deb1) :-
    premier_conjoint(Ms, N1, C),
    ( porte_preposition(Ms, C) -> true ; porte_preposition(Ms, N1) ),
    memberchk(mot(C, _, _, _, _, H, _, _, _), Ms), H > 0, H < Deb1,
    memberchk(mot(H, _, _, U, _, _, _, _, _), Ms), memberchk(U, ['NOUN', 'PROPN', 'VERB']).
premier_conjoint(Ms, N, C) :-
    (   memberchk(mot(N, _, _, _, _, H, conj, _, _), Ms) -> premier_conjoint(Ms, H, C) ; C = N ).
porte_preposition(Ms, N) :- member(mot(_, _, _, _, _, N, D, _, _), Ms), atomic_list_concat([case|_], ':', D), !.

% --- Le retrait ---------------------------------------------------------------------------------------------------------

sans_identites_etablies(Phrases, requete(N, F0), requete(N, F)) :- !, retirer(Phrases, [], F0, F).
sans_identites_etablies(_, R, R).

retirer(Ph, Memes0, F0, F) :-
    (   nonvar(F0), F0 = et(Fs0)
    ->  findall(X-Y, ( member(G, Fs0), atome_de(G, meme(X, Y)), etabli(Ph, X, Y) ), Locaux),
        append(Memes0, Locaux, Memes),
        exclude(levee(Memes), Fs0, Fs1), maplist(retirer(Ph, Memes), Fs1, Fs), F = et(Fs)
    ;   nonvar(F0), F0 = ou(Fs0) -> maplist(retirer(Ph, Memes0), Fs0, Fs), F = ou(Fs)
    ;   F = F0 ).
% les atomes d'une conjonction, à travers les conjonctions emboîtées (pas à travers les disjonctions)
atome_de(G, A) :- nonvar(G), G = et(Gs), !, member(H, Gs), atome_de(H, A).
atome_de(A, A).

etabli(Phrases, v(X), v(Y)) :-
    mot_de(X, P, I), mot_de(Y, P, J),
    nth1(P, Phrases, phrase(Ms)),
    etablie_par_la_forme(Ms, I, J).
mot_de(V, P, I) :-
    atomic_list_concat([e, Ps, Is|Suite], '_', V), ( Suite == [] -> true ; Suite = [T], atom_concat(t, _, T) ),
    atom_number(Ps, P), atom_number(Is, I).

levee(Memes, G) :- nonvar(G), G = distincts(A, B), meme_classe(Memes, [A], B).
meme_classe(Memes, Vus, B) :-
    (   member(V, Vus), V == B -> true
    ;   findall(Y, ( member(X, Vus), ( member(X0-Y, Memes), X0 == X ; member(Y-X1, Memes), X1 == X ), \+ memberchk(Y, Vus) ), Ys0),
        sort(Ys0, Ys), Ys \== [], append(Vus, Ys, Vus1), meme_classe(Memes, Vus1, B) ).
