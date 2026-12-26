/*  La désignation relationnelle : la compilation de la branche (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 2, 6, 7).

    Un individu dont le nom de notation Kn est relationnel (R-P : « X'S R », « R OF X ») est désigné par ses formes (nom/2)
    ET par la description R(p, x), nom(x, X). Chaque atome nom(v(V), Ks) d'une suffisante dont Ks contient le nom Kn de la
    notation (ou de son ancêtre) devient
        ou([nom(v(V), Ks), relationnelle(v(V), r(Nombre, Tete, Tetes, Ks), v(dr_xI), [type(v(V), Tete), D, nom(v(dr_xI), KsX)]), ...])
    D : la disjonction des marques de la langue de la requête (ressources_designation:marque_relation/2). Une branche par tête
    de R dans la langue de la requête ; les variables des possesseurs sont fraîches (N4).

    La branche n'est ajoutée qu'à la suffisante : la nécessaire ne la porte pas (un code obtenu par la seule branche a donc
    necessaire: false). Elle s'ajoute APRÈS toutes les corrections de l'index (compiler_tout.pl, compiler_avec_voisins/3), qui
    ne la voient pas.

    Aucune branche (la notation garde sa requête) quand :
      - Kn n'est pas relationnel ;
      - R n'est pas un seul mot (hors article) dans Kn (« MERRY WIVES OF WINDSOR » : un modifieur de R n'est pas lu) ;
      - la tête de R est un nom déverbal ou agentif (P-3) ;
      - aucune tête de R n'est trouvée dans la langue de la requête (en français, la traduction de R, lue dans les formes
        françaises de Ks, parmi les mots WOLF des synsets de R) ;
      - aucune clé de possesseur.
*/
:- module(designation_relationnelle, [ corriger_designation_relationnelle/2,  % +Compilations, -Compilations
                                       ajouter_branches/4,            % +N, +Langue, +Formule, -Formule
                                       deverbal/2,                    % +Langue, +Lemme
                                       nombre_de_la_tete/2            % +TeteDeKn, -singulier|pluriel
                                     ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(noms_relationnels, [nom_de_la_notation/2, relationnel/4, relation_de_forme/4, lemmes_de_r/2, contient_r/2,
                                  mot_de_synset_de_r/3, lemmes_nom/2]).
:- use_module(ressources_designation).
:- use_module(requetes, [bien_formee/2]).
:- use_module(definitions, []).
:- use_module(arbre, []).

% --- les compilations de l'index ---------------------------------------------------------------------------------------

% une étape d'ensemble de la compilation (la convention corriger_* de compiler_tout.pl) : les raisons et les statuts ne
% changent pas, seules les suffisantes reçoivent la branche
corriger_designation_relationnelle(Cs0, Cs) :-
    must_be(list, Cs0),
    maplist(ajouter_a_une, Cs0, Cs).
ajouter_a_une(compilation(N, L, T, requete(Id, F0), Nec, St, Rs, Fa), compilation(N, L, T, requete(Id, F), Nec, St, Rs, Fa)) :-
    memberchk(St, [compilee, partielle]), !,
    ajouter_branches(N, L, F0, F),
    (   F == F0 -> true
    ;   bien_formee(requete(Id, F), Es), ( Es == [] -> true ; throw(error(branche_mal_formee(N, L, Es), _)) )
    ).
ajouter_a_une(C, C).

ajouter_branches(N, L, F0, F) :-
    must_be(oneof([en, fr]), L),
    ajouter_(F0, N, L, F, 1, _).

ajouter_(et(Fs0), N, L, et(Fs), I0, I) :- !, ajouter_liste(Fs0, N, L, Fs, I0, I).
ajouter_(ou(Fs0), N, L, ou(Fs), I0, I) :- !, ajouter_liste(Fs0, N, L, Fs, I0, I).
ajouter_(nom(v(V), Ks), N, L, F, I0, I) :-
    branches(N, L, v(V), Ks, I0, I, Bs), Bs \== [], !,
    F = ou([nom(v(V), Ks)|Bs]).
ajouter_(F, _, _, F, I, I).
ajouter_liste([], _, _, [], I, I).
ajouter_liste([F0|Fs0], N, L, [F|Fs], I0, I) :- ajouter_(F0, N, L, F, I0, I1), ajouter_liste(Fs0, N, L, Fs, I1, I).

% --- les branches d'un atome nom ---------------------------------------------------------------------------------------

branches(N, L, P, Ks, I0, I, Bs) :-
    (   notation_relationnelle(N, Ks, Kn, Tete),
        r_est_un_mot(Kn, Tete),
        lemmes_de_r(Tete, Tetes), Tetes \== [],
        \+ ( member(T0, Tetes), deverbal(en, T0) )
    ->  nombre_de_la_tete(Tete, Nombre),
        tetes_de_la_langue(L, Tetes, Ks, Rqs0),
        exclude(deverbal(L), Rqs0, Rqs),
        cles_des_possesseurs(Kn, Tetes, Ks, KsX),
        marques(L, Marques),
        (   KsX == []
        ->  Bs = [], I = I0
        ;   branches_(Rqs, P, Nombre, Tetes, Ks, KsX, Marques, I0, I, Bs)
        )
    ;   Bs = [], I = I0
    ).

branches_([], _, _, _, _, _, _, I, I, []).
branches_([Rq|Rqs], P, Nb, Tetes, Ks, KsX, Marques, I0, I,
          [relationnelle(P, r(Nb, Rq, Tetes, Ks), X, [type(P, Rq), D, nom(X, KsX)])|Bs]) :-
    atom_concat(dr_x, I0, Nx), X = v(Nx), I1 is I0 + 1,
    findall(relation(P, M, X), member(M, Marques), Rels),
    ( Rels = [D] -> true ; D = ou(Rels) ),
    branches_(Rqs, P, Nb, Tetes, Ks, KsX, Marques, I1, I, Bs).

marques(L, Ms) :-
    findall(M, marque_relation(L, M), Ms0), sort(Ms0, Ms),
    ( Ms \== [] -> true ; throw(error(existence_error(marques_relation, L), _)) ).

% le nom Kn de la notation N, sinon de son premier ancêtre nommé, quand Ks le contient et qu'il est relationnel
notation_relationnelle(N, Ks, Kn, Tete) :-
    (   A = N ; arbre:ancetre(N, A) ),
    nom_de_la_notation(A, [Kn]), memberchk(Kn, Ks),
    relationnel(Kn, definitions:cle_d_individu, _, Tete), !.

article(A) :- memberchk(A, ['THE', 'A', 'AN', 'LE', 'LA', 'LES', 'UN', 'UNE']).

% R, dans le segment de Kn qui porte la relation, est le seul mot Tete (article mis à part)
r_est_un_mot(Kn, Tete) :-
    atomic_list_concat(Segments, ',', Kn),
    member(S, Segments), atomic_list_concat(Ws0, ' ', S), exclude(==(''), Ws0, Ws),
    (   append(_, [G|R0], Ws), noms_relationnels:genitif(G, _), exclude(article, R0, R), R == [Tete]
    ;   append(Avant0, [Lien|_], Ws), memberchk(Lien, ['OF', 'DE']), exclude(article, Avant0, Avant), Avant == [Tete]
    ), !.

% le nombre de la notation (P-5) : celui de la tête de R dans Kn, par le lemme et la forme de WordNet
nombre_de_la_tete(Tete, Nb) :-
    must_be(atom, Tete), downcase_atom(Tete, W),
    (   lemmes_nom(W, Ls), member(L, Ls), L \== W, wordnet:s(_, _, L, n, _, _) -> Nb = pluriel ; Nb = singulier ).

% les têtes de R dans la langue de la requête : en anglais les lemmes de la tête de Kn ; en français les mots WOLF des mêmes
% synsets qui sont la tête d'une forme relationnelle française de Ks (au singulier ou au pluriel)
tetes_de_la_langue(en, Tetes, _, Tetes).
tetes_de_la_langue(fr, Tetes, Ks, Rqs) :-
    findall(W,
            ( member(K, Ks), relation_de_forme(K, definitions:cle_d_individu, _, Tk), contient_r(Tetes, Tk),
              downcase_atom(Tk, T), mot_de_synset_de_r(fr, Tetes, W0), downcase_atom(W0, W), meme_mot(W, T) ),
            Ws0),
    sort(Ws0, Rqs).
meme_mot(W, W) :- !.
meme_mot(W, T) :- ( atom_concat(W, s, T) ; atom_concat(W, x, T) ), !.

% les clés du possesseur : le X de chaque forme de Ks qui porte R ou sa traduction, et celui de Kn
cles_des_possesseurs(Kn, Tetes, Ks, KsX) :-
    findall(KX,
            ( member(K, [Kn|Ks]), possesseur_de(K, Tetes, X), atomic_list_concat(X, ' ', KX) ),
            KXs),
    sort(KXs, KsX).
possesseur_de(K, Tetes, X) :-
    (   relationnel(K, definitions:cle_d_individu, X, Tk), contient_r(Tetes, Tk)
    ;   relation_de_forme(K, definitions:cle_d_individu, X, Tk), contient_r(Tetes, Tk)
    ).

% --- P-3 : les noms déverbaux ou agentifs ------------------------------------------------------------------------------

% deverbal(+Langue, +Lemme) : un suffixe agentif ET un lien dérivationnel de WordNet vers un verbe. En anglais, le verbe
% n'est pas le nom lui-même (conversion : father, mother) et partage son radical (found -> founder, succeed -> successor).
% En français, les synsets du mot (WOLF) ont un lien dérivationnel vers un verbe : le radical ne se compare pas d'une langue
% à l'autre.
deverbal(L, W) :-
    atom(W), suffixe_agentif(L, S), atom_concat(Base, S, W), Base \== '', !,
    derive_d_un_verbe(L, W).
derive_d_un_verbe(en, W) :-
    wordnet:s(S, Num, W, n, _, _), wordnet:der(S, Num, S2, Num2), wordnet:s(S2, Num2, V, v, _, _),
    V \== W, meme_radical(W, V), !.
derive_d_un_verbe(fr, W) :-
    ressources:wolf(S, W), wordnet:s(S, Num, _, n, _, _), wordnet:der(S, Num, S2, Num2), wordnet:s(S2, Num2, _, v, _, _), !.

meme_radical(N, V) :-
    atom_codes(N, Ns), atom_codes(V, Vs), prefixe_commun(Ns, Vs, P),
    length(Ns, LN), length(Vs, LV), P >= max(3, min(LN, LV) - 2).
prefixe_commun([C|As], [C|Bs], P) :- !, prefixe_commun(As, Bs, P0), P is P0 + 1.
prefixe_commun(_, _, 0).
