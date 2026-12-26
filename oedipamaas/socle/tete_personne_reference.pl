/*  Vérification indépendante du terme tete_personne/1 (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 11).

    L'oracle (satisfaction_reference.pl) et le vérificateur (verificateur.pl) LISENT tete_personne(E) dans le graphe : c'est le
    lecteur qui juge le mot. Ce module rejuge le mot depuis les sources brutes (WordNet 3.0 en Prolog : wn_s.pl, wn_hyp.pl,
    wn_ins.pl ; WOLF : wn-data-fra.tab), sans la base compilée, sans le lecteur et sans le moteur. Ni l'oracle ni le
    vérificateur ne le chargent : il sert aux tests et aux comparaisons.

    Règle (§ 11) : une tête est un nom de personne si son premier sens nominal dans WordNet 3.0 descend de person.n.01 ; en
    français, le premier rang WordNet parmi les synsets que WOLF associe au mot ; un mot sans sens connu n'en est pas un.

    Le jugement est à trois valeurs : oui, non, indetermine(Motif). Deux cas que le § 11 ne tranche pas donnent indetermine ;
    le module ne choisit pas :
    - instance : le premier sens n'atteint person.n.01 que par une relation d'instance ;
    - lectures(L) : en français, les lectures possibles de « premier rang parmi les synsets » divergent. Un mot français a
      souvent plusieurs synsets de rang 1. Lectures comparées : le rang d'un synset est le plus petit rang de ses mots
      anglais (tous) ou le rang de son premier mot (tete) ; à égalité de rang, un synset de personne suffit (un) ou c'est le
      synset le plus fréquent d'après les comptes de WordNet qui décide (compte). La lecture « tous les synsets de rang 1
      sont des personnes » est écartée par le § 11 lui-même (« femme » doit écarter, et « womanhood » est de rang 1). */
:- module(tete_personne_reference, [
    charger_personnes/2,        % +DossierWordNetProlog, +FichierWolf
    jugement_personne/3,        % +Langue, +Lemme, -Jugement
    verifier_tetes_personne/3   % +Langue, +Graphe, -Ecarts
]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(ressources_designation, [marque_relation/2]).

% sens(Mot, Synset, Rang, Compte) : noms seulement, mot en minuscules ; premier_mot(Synset, Rang) : rang du mot 1 du synset
:- dynamic sens/4, premier_mot/2, hyperonyme/2, instance_de/2, wolf_synset/2, charge/0.

personne_n_01(100007846).

charger_personnes(DirWn, Wolf) :-
    must_be(atom, DirWn), must_be(atom, Wolf),
    vider,
    directory_file_path(DirWn, 'wn_s.pl', Fs), directory_file_path(DirWn, 'wn_hyp.pl', Fh),
    directory_file_path(DirWn, 'wn_ins.pl', Fi),
    lire_clauses(Fs, noter_sens), lire_clauses(Fh, noter_hyp), lire_clauses(Fi, noter_ins),
    lire_wolf(Wolf),
    forall(member(P-N, [sens/4, premier_mot/2, hyperonyme/2, instance_de/2, wolf_synset/2]), non_vide(P, N)),
    assertz(charge).

vider :-
    retractall(sens(_, _, _, _)), retractall(premier_mot(_, _)), retractall(hyperonyme(_, _)),
    retractall(instance_de(_, _)), retractall(wolf_synset(_, _)), retractall(charge).

non_vide(sens/4, _) :- !, exige(sens(_, _, _, _), sens).
non_vide(P, N) :- functor(T, P, N), exige(T, P).
exige(T, Nom) :- ( \+ \+ call(T) -> true ; throw(error(existence_error(donnees_wordnet, Nom), _)) ).

lire_clauses(Fichier, Noter) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Noter), close(S)).
lire_termes(S, Noter) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   call(Noter, T), lire_termes(S, Noter) ).

% les noms : identifiants de synset en 1xxxxxxxx
nom_synset(Id) :- Id >= 100000000, Id < 200000000.
noter_sens(s(Id, Num, Mot, _, Rang, Compte)) :- !,
    (   nom_synset(Id)
    ->  downcase_atom(Mot, M), assertz(sens(M, Id, Rang, Compte)),
        ( Num =:= 1 -> assertz(premier_mot(Id, Rang)) ; true )
    ;   true ).
noter_sens(_).
noter_hyp(hyp(A, B)) :- !, ( nom_synset(A) -> assertz(hyperonyme(A, B)) ; true ).
noter_hyp(_).
noter_ins(ins(A, B)) :- !, assertz(instance_de(A, B)).
noter_ins(_).

% lignes « 00007846-n <tab> fra:lemma <tab> mot »
lire_wolf(Fichier) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_lignes(S), close(S)).
lire_lignes(S) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   noter_wolf(L), lire_lignes(S) ).
noter_wolf(L) :-
    (   split_string(L, "\t", "", [Code, Type, Mot0]), sub_string(Type, _, _, 0, "lemma"),
        string_concat(Chiffres, "-n", Code), number_string(N, Chiffres)
    ->  Id is 100000000 + N, string_lower(Mot0, Mot1), atom_string(Mot, Mot1), assertz(wolf_synset(Mot, Id))
    ;   true ).

% --- le jugement -----------------------------------------------------------------------------------------------------

descend(Id, Parents) :- descend_(Parents, [Id], []).
descend_(Parents, [X|Pile], Vus) :-
    (   personne_n_01(X) -> true
    ;   memberchk(X, Vus) -> descend_(Parents, Pile, Vus)
    ;   findall(P, call(Parents, X, P), Ps), append(Ps, Pile, Pile1), descend_(Parents, Pile1, [X|Vus]) ).
ou_instance(X, P) :- ( hyperonyme(X, P) ; instance_de(X, P) ).

% oui : par les seuls hyperonymes ; instance : seulement avec une relation d'instance ; non
classe_synset(Id, C) :-
    (   descend(Id, hyperonyme) -> C = oui
    ;   descend(Id, ou_instance) -> C = instance
    ;   C = non ).

jugement_personne(Langue, Lemme, Jugement) :-
    must_be(oneof([en, fr]), Langue), must_be(atom, Lemme),
    ( charge -> true ; throw(error(existence_error(donnees_wordnet, non_chargees), _)) ),
    downcase_atom(Lemme, M),
    jugement_(Langue, M, J0), !, Jugement = J0.

jugement_(en, M, J) :-
    findall(Id, sens(M, Id, 1, _), Ids0), sort(Ids0, Ids),
    premier_en(M, Ids, J).
jugement_(fr, M, J) :-
    findall(Id, wolf_synset(M, Id), Ids0), sort(Ids0, Ids),
    (   Ids == [] -> J = non
    ;   findall(Rg-Eg-V, ( member(Rg, [tous, tete]), member(Eg, [un, compte]), lecture(Rg, Eg, Ids, V) ), Ls),
        findall(V, member(_-_-V, Ls), Vs0), sort(Vs0, Vs),
        (   Vs = [oui] -> J = oui
        ;   Vs = [non] -> J = non
        ;   Vs = [instance] -> J = indetermine(instance)
        ;   J = indetermine(lectures(Ls)) ) ).

premier_en(_, [], non) :- !.
premier_en(_, [Id], J) :- !,
    classe_synset(Id, C), ( C == instance -> J = indetermine(instance) ; J = C ).
premier_en(M, Ids, _) :- throw(error(domain_error(un_seul_premier_sens, M-Ids), _)).

% une lecture du « premier rang parmi les synsets de WOLF »
lecture(Rg, Eg, Ids, Verdict) :-
    findall(R-Id, ( member(Id, Ids), rang_synset(Rg, Id, R) ), Paires0),
    (   Paires0 == [] -> throw(error(existence_error(rang_wordnet, Ids), _))
    ;   keysort(Paires0, [Min-_|_]), findall(Id, member(Min-Id, Paires0), Premiers) ),
    departager(Eg, Premiers, Retenus),
    maplist(classe_synset, Retenus, Cs),
    ( memberchk(oui, Cs) -> Verdict = oui ; memberchk(instance, Cs) -> Verdict = instance ; Verdict = non ).

rang_synset(tous, Id, R) :- aggregate_min(Id, R).
rang_synset(tete, Id, R) :- premier_mot(Id, R).
aggregate_min(Id, R) :- findall(R0, premier_rang_de(Id, R0), Rs), Rs \== [], min_list(Rs, R).
premier_rang_de(Id, R) :- sens(_, Id, R, _).

departager(un, Ids, Ids).
departager(compte, Ids, Retenus) :-
    findall(C-Id, ( member(Id, Ids), compte_synset(Id, C) ), Paires),
    pairs_keys(Paires, Cs), max_list(Cs, Max),
    findall(Id, member(Max-Id, Paires), Retenus).
compte_synset(Id, C) :- findall(C0, sens(_, Id, _, C0), Cs), sum_list(Cs, C).

% --- un graphe -------------------------------------------------------------------------------------------------------

% Ecarts :
%   injustifie(E, Mots)      tete_personne(E) alors qu'aucune mention de sa classe n'est jugée oui ou indéterminée
%   manquant(E, Mots)        E gouverne par une marque du génitif, une mention de sa classe est jugée oui, aucun trait
%   indetermine(E, Mot, Motif)  un mot d'une classe en cause que le § 11 ne tranche pas
verifier_tetes_personne(Langue, G, Ecarts) :-
    must_be(oneof([en, fr]), Langue), must_be(list, G),
    findall(E, member(tete_personne(E), G), Traits0), sort(Traits0, Traits),
    findall(E, ( member(relation(_, E, M, _, _), G), marque_relation(Langue, M) ), Gouv0), sort(Gouv0, Gouv),
    findall(X, ( member(E, Traits), ecart_trait(Langue, G, E, X) ), X1),
    findall(X, ( member(E, Gouv), ecart_manquant(Langue, G, E, X) ), X2),
    append(Traits, Gouv, Cause0), sort(Cause0, Cause),
    findall(indetermine(E2, W, Motif),
            ( member(E, Cause), classe(G, E, Cl), member(E2, Cl), mot(G, E2, W),
              jugement_personne(Langue, W, indetermine(Motif)) ), X3),
    append([X1, X2, X3], Xs), sort(Xs, Ecarts).

ecart_trait(Langue, G, E, injustifie(E, Mots)) :-
    mots_de_classe(G, E, Mots),
    \+ ( member(W, Mots), jugement_personne(Langue, W, J), J \== non ).
ecart_manquant(Langue, G, E, manquant(E, Mots)) :-
    classe(G, E, Cl), \+ ( member(E2, Cl), memberchk(tete_personne(E2), G) ),
    mots_de_classe(G, E, Mots),
    member(W, Mots), jugement_personne(Langue, W, oui), !.

mot(G, E, W) :- member(entite(E, W, _), G).
mots_de_classe(G, E, Mots) :- classe(G, E, Cl), findall(W, ( member(E2, Cl), mot(G, E2, W) ), Ws), sort(Ws, Mots).
% la classe de coréférence
classe(G, E, Cl) :- fermer(G, [E], [E], Cl).
fermer(_, [], Cl, Cl).
fermer(G, [X|Pile], Vus, Cl) :-
    findall(Y, ( ( member(coref(X, Y), G) ; member(coref(Y, X), G) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(Ys, Vus, Vus1), append(Ys, Pile, Pile1), fermer(G, Pile1, Vus1, Cl).
