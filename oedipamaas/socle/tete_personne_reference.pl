/*  Vérification indépendante du terme tete_personne/1 (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 11 à § 13).

    L'oracle (satisfaction_reference.pl) et le vérificateur (verificateur.pl) LISENT tete_personne(E) dans le graphe : c'est le
    lecteur qui juge le mot. Ce module rejuge le mot depuis les sources brutes (WordNet 3.0 en Prolog : wn_s.pl, wn_hyp.pl ;
    WOLF : wn-data-fra.tab), sans la base compilée, sans le lecteur et sans le moteur. Ni l'oracle ni le vérificateur ne le
    chargent : il sert aux tests et aux comparaisons.

    Règle :
    - seuls les synsets nominaux comptent (§ 12) ;
    - on monte à person.n.01 par les seules hyperonymies : les instances ne comptent pas (§ 12) ;
    - anglais : le mot est un nom de personne si son premier sens nominal descend de person.n.01 (§ 11) ;
    - français : le rang d'un synset WOLF est le rang WordNet de ce synset pour son mot de tête anglais (mot 1 de wn_s.pl) ;
      le premier rang du mot français est le minimum parmi ses synsets nominaux ; à égalité, au moins un synset de premier
      rang qui descend de person.n.01 suffit (§ 12) ;
    - français : le mot est cherché dans WOLF en minuscules, sans confondre les casses : une entrée à majuscule (nom propre,
      gentilé) n'est pas la tête et ne prête ni son sens ni son rang à son homographe en minuscules (§ 13) ;
    - un mot sans sens connu n'est pas un nom de personne. */
:- module(tete_personne_reference, [
    charger_personnes/2,        % +DossierWordNetProlog, +FichierWolf
    jugement_personne/3,        % +Langue, +Lemme, -Jugement
    verifier_tetes_personne/3   % +Langue, +Graphe, -Ecarts
]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(ressources_designation, [marque_relation/2]).

% sens(Mot, Synset, Rang) : noms seulement, mot en minuscules ; rang_tete(Synset, Rang) : rang du mot de tête du synset ;
% wolf_synset(Mot, Synset) : mot tel que WOLF l'écrit
:- dynamic sens/3, rang_tete/2, hyperonyme/2, wolf_synset/2, charge/0.

personne_n_01(100007846).

charger_personnes(DirWn, Wolf) :-
    must_be(atom, DirWn), must_be(atom, Wolf),
    vider,
    directory_file_path(DirWn, 'wn_s.pl', Fs), directory_file_path(DirWn, 'wn_hyp.pl', Fh),
    lire_clauses(Fs, noter_sens), lire_clauses(Fh, noter_hyp),
    lire_wolf(Wolf),
    forall(member(T, [sens(_, _, _), rang_tete(_, _), hyperonyme(_, _), wolf_synset(_, _)]), exige(T)),
    % un synset nominal de WOLF sans rang dans WordNet rendrait le minimum faux en silence : on le refuse
    forall(wolf_synset(Mot, Id), ( rang_tete(Id, _) -> true ; throw(error(existence_error(rang_wordnet, Mot-Id), _)) )),
    assertz(charge).

vider :-
    retractall(sens(_, _, _)), retractall(rang_tete(_, _)), retractall(hyperonyme(_, _)),
    retractall(wolf_synset(_, _)), retractall(charge).

exige(T) :- ( \+ \+ call(T) -> true ; functor(T, Nom, _), throw(error(existence_error(donnees_wordnet, Nom), _)) ).

lire_clauses(Fichier, Noter) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Noter), close(S)).
lire_termes(S, Noter) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   call(Noter, T), lire_termes(S, Noter) ).

% les noms : identifiants de synset en 1xxxxxxxx
nom_synset(Id) :- Id >= 100000000, Id < 200000000.
noter_sens(s(Id, Num, Mot, _, Rang, _)) :- !,
    (   nom_synset(Id)
    ->  downcase_atom(Mot, M), assertz(sens(M, Id, Rang)),
        ( Num =:= 1 -> assertz(rang_tete(Id, Rang)) ; true )
    ;   true ).
noter_sens(_).
noter_hyp(hyp(A, B)) :- !, ( nom_synset(A) -> assertz(hyperonyme(A, B)) ; true ).
noter_hyp(_).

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
    ->  Id is 100000000 + N, atom_string(Mot, Mot0), assertz(wolf_synset(Mot, Id))
    ;   true ).

% --- le jugement -----------------------------------------------------------------------------------------------------

descend_de_personne(Id) :- monter([Id], []).
monter([X|Pile], Vus) :-
    (   personne_n_01(X) -> true
    ;   memberchk(X, Vus) -> monter(Pile, Vus)
    ;   findall(P, hyperonyme(X, P), Ps), append(Ps, Pile, Pile1), monter(Pile1, [X|Vus]) ).

jugement_personne(Langue, Lemme, Jugement) :-
    must_be(oneof([en, fr]), Langue), must_be(atom, Lemme),
    ( charge -> true ; throw(error(existence_error(donnees_wordnet, non_chargees), _)) ),
    downcase_atom(Lemme, M),
    premiers_synsets(Langue, M, Ids),
    ( member(Id, Ids), descend_de_personne(Id) -> J = oui ; J = non ), !,
    Jugement = J.

% les synsets de premier rang du mot ; la liste est vide pour un mot sans sens nominal connu
premiers_synsets(en, M, Ids) :-
    findall(Id, sens(M, Id, 1), Ids0), sort(Ids0, Ids),
    ( Ids = [_, _|_] -> throw(error(domain_error(un_seul_premier_sens, M-Ids), _)) ; true ).
premiers_synsets(fr, M, Ids) :-
    findall(R-Id, ( wolf_synset(M, Id), rang_tete(Id, R) ), Paires),
    (   aggregate_all(min(R0), member(R0-_, Paires), Min)
    ->  findall(Id, member(Min-Id, Paires), Ids0), sort(Ids0, Ids)
    ;   Ids = [] ).

% --- un graphe -------------------------------------------------------------------------------------------------------

% Ecarts :
%   injustifie(E, Mots)   tete_personne(E) alors qu'aucune mention de sa classe n'est un nom de personne
%   manquant(E, Mots)     E gouverne par une marque du génitif, une mention de sa classe est un nom de personne, aucun trait
verifier_tetes_personne(Langue, G, Ecarts) :-
    must_be(oneof([en, fr]), Langue), must_be(list, G),
    findall(E, member(tete_personne(E), G), Traits0), sort(Traits0, Traits),
    findall(E, ( member(relation(_, E, M, _, _), G), marque_relation(Langue, M) ), Gouv0), sort(Gouv0, Gouv),
    findall(X, ( member(E, Traits), ecart_trait(Langue, G, E, X) ), X1),
    findall(X, ( member(E, Gouv), ecart_manquant(Langue, G, E, X) ), X2),
    append(X1, X2, Xs), sort(Xs, Ecarts).

ecart_trait(Langue, G, E, injustifie(E, Mots)) :-
    mots_de_classe(G, E, Mots),
    \+ ( member(W, Mots), jugement_personne(Langue, W, oui) ).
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
