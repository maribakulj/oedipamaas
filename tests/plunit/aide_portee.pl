/*  Outils communs des tests de la portée, parties I (identité niée) et III (œuvre sujet) :
    docs/PORTEE_NEGATION_MODALITE.md 0.5, § « Mise en œuvre de I et III ». Aucune valeur attendue ici : des accesseurs
    sur les assertions (docs/ASSERTIONS.md), les analyses (donnees_portee/arbres.pl, arbres_012.pl, arbres_013.pl), et un K minuscule pour la partie III
    (mêmes faits injectés que tests/plunit/test_figuration.pl).  */
:- module(aide_portee, [ cas_de_portee/4, avec_surete/2, lire/3, lire_analyse/6, options_de_nom/2,
                         sur_mot/4, entites_du_groupe/4, entites_du_mot/4, qualif/3, admissible/2, figuree/2,
                         noms_de/3, proprietes_de/3, lies/3, paires_coref/2, appuis/2, phrase_main/5,
                         preparer_mini_k/1, restaurer_mini_k/1, graine_fixee/1, graine_variable/1 ]).
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module(library(lists)).
:- use_module(library(apply)).

:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/../../oedipamaas/k/figuration_lexique.pl'], F),
   use_module(F, []).

:- dynamic cas_de_portee/4.
:- prolog_load_context(directory, D),
   forall(member(Nom, ['arbres.pl', 'arbres_012.pl', 'arbres_013.pl']),  % 012, 013 : les phrases de ces versions
          ( atomic_list_concat([D, '/donnees_portee/', Nom], F),
            setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                               ( repeat, read_term(S, T, []),
                                 ( T == end_of_file -> !
                                 ; T = cas(I, La, Tx, Ps), assertz(cas_de_portee(I, La, Tx, Ps)), fail ) ),
                               close(S)) )).

% --- les options --------------------------------------------------------------------------------------------------

options_de_nom(sans, []).
options_de_nom(identites, [identites]).
options_de_nom(oeuvre, [oeuvre_sujet]).
options_de_nom(deux, [identites, oeuvre_sujet]).

% avec_surete(+Liste, :But) : But avec OEDIPAMAAS_SURETE = la liste (absente si vide) ; la valeur d'avant revient
:- meta_predicate avec_surete(+, 0).
avec_surete(Os, But) :-
    ( getenv('OEDIPAMAAS_SURETE', Avant) -> true ; Avant = aucune ),
    setup_call_cleanup(poser(Os), once(But), remettre(Avant)).
poser([]) :- !, unsetenv('OEDIPAMAAS_SURETE').
poser(Os) :- atomic_list_concat(Os, ',', V), setenv('OEDIPAMAAS_SURETE', V).
remettre(aucune) :- !, unsetenv('OEDIPAMAAS_SURETE').
remettre(V) :- setenv('OEDIPAMAAS_SURETE', V).

% les phrases « Le personnage représenté… » sont lues en notice (ancrage requis), les autres en description
% (ancrage par construction) : protocole 1.5, chemin du noyau
genre_du_cas(Id, notice, requis) :- memberchk(Id, [rep_fr, rep_en, rep2_en]), !.
genre_du_cas(_, description, par_construction).

% lire(+NomDOptions, +Id, -Faits)
lire(Nom, Id, Fs) :-
    options_de_nom(Nom, Os), cas_de_portee(Id, La, T, Ps), genre_du_cas(Id, G, A),
    lire_analyse(Os, La, G-A, T, Ps, Fs).

lire_analyse(Os, La, G-A, Texte, Ps, Fs) :-
    avec_surete(Os, interpretation:interpreter(Texte, La, G, 0, Ps, Fs, [ancrage(A), recit_rapporte(true)])).

% --- accès aux assertions -------------------------------------------------------------------------------------------

% la K-ième occurrence du mot dans le texte (mot entier) : positions en caractères
occurrence(Texte, Mot, K, D, F) :-
    atom_length(Mot, L),
    findall(D0-F0, ( sub_atom(Texte, D0, L, _, Mot), F0 is D0 + L, borne(Texte, D0, F0) ), Os),
    nth1(K, Os, D-F).
borne(T, D, F) :-
    ( D =:= 0 -> true ; D1 is D - 1, sub_atom(T, D1, 1, _, C), \+ char_type(C, alnum) ),
    ( sub_atom(T, F, 1, _, C2) -> \+ char_type(C2, alnum) ; true ).

% sur_mot(+Faits, +Id, +Mot-K ou Mot, -E) : E est une entité dont le passage recouvre ce mot
sur_mot(Fs, Id, M, E) :-
    ( M = Mot-K -> true ; Mot = M, K = 1 ),
    cas_de_portee(Id, _, Texte, _), occurrence(Texte, Mot, K, D, F),
    member(entite(E, _, P), Fs), memberchk(passage(P, D2, F2), Fs), D2 < F, D < F2.

entites_du_mot(Fs, Id, Mot, Es) :-
    findall(E, sur_mot(Fs, Id, Mot, E), Es0), sort(Es0, Es),
    ( Es == [] -> throw(error(aucune_entite_sur_le_mot(Id, Mot), _)) ; true ).

% les entités des mots d'un groupe de désignation ; chaque mot listé doit porter au moins une entité
entites_du_groupe(Fs, Id, Mots, Es) :-
    maplist(entites_du_mot(Fs, Id), Mots, Ess), append(Ess, Es0), sort(Es0, Es).

qualif(Fs, A, q(Pol, Mod, Por)) :- memberchk(polarite(A, Pol), Fs), memberchk(modalite(A, Mod), Fs), memberchk(portee(A, Por), Fs).

% prémisse admissible (docs/ASSERTIONS.md), portée « oeuvre » comprise (appui du genre)
admissible(Fs, A) :-
    qualif(Fs, A, q(pos, affirme, Por)), memberchk(Por, [represente, oeuvre]), memberchk(enonciateur(A, auteur), Fs).

figuree(Fs, E) :- qualif(Fs, E, q(pos, affirme, represente)).

noms_de(Fs, E, As) :- findall(A, member(nom(A, E, _, _), Fs), As).
proprietes_de(Fs, E, As) :- findall(A, member(propriete(A, E, _, _), Fs), As).

% lies(+Faits, +E1, +E2) : la coréférence (fermeture symétrique et transitive) relie E1 et E2
lies(Fs, E1, E2) :- atteint(Fs, [E1], [E1], E2).
atteint(_, [E|_], _, E) :- !.
atteint(Fs, [X|File], Vus, E) :-
    findall(Y, ( ( member(coref(X, Y), Fs) ; member(coref(Y, X), Fs) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(File, Ys, File1), append(Vus, Ys, Vus1),
    atteint(Fs, File1, Vus1, E).

paires_coref(Fs, Ps) :-
    findall(A-B, ( member(coref(X, Y), Fs), msort([X, Y], [A, B]) ), Ps0), sort(Ps0, Ps).

% les appuis positifs d'une lecture : ce que le noyau peut tirer des assertions, repéré par l'entité (ou l'événement) et le
% contenu, sans les identifiants d'assertion ni les passages
appuis(Fs, As) :- findall(Ap, appui(Fs, Ap), As0), sort(As0, As).
appui(Fs, a(E, entite(T))) :- member(entite(E, T, _), Fs), admissible(Fs, E).
appui(Fs, a(E, nom(N))) :- member(nom(A, E, N, _), Fs), admissible(Fs, A), admissible(Fs, E).
appui(Fs, a(E, propriete(P))) :- member(propriete(A, E, P, _), Fs), admissible(Fs, A), admissible(Fs, E).
appui(Fs, a(V, evenement(P))) :- member(evenement(V, P, _), Fs), admissible(Fs, V).
appui(Fs, a(E, role(V, R))) :- member(role(V, R, E), Fs), admissible(Fs, V), admissible(Fs, E).
appui(Fs, a(E1, relation(R, E2))) :-
    member(relation(A, E1, R, E2, _), Fs), admissible(Fs, A), admissible(Fs, E1), admissible(Fs, E2).
appui(Fs, a(E, nombre(N))) :- member(nombre(E, N), Fs), admissible(Fs, E).

% --- analyses faites à la main (contre-exemples et générateur) : w(Forme, Lemme, Catégorie, Traits, Tête, Relation) ----

phrase_main(Ws, Texte, P0, P1, phrase(Ms)) :- mots(Ws, Texte, 1, P0, Ms, P1).
mots([], _, _, P, [], P).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms], P) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms, P).

% --- les graines des générateurs ------------------------------------------------------------------------------------

graine_fixee(20261226).
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_PORTEE', A), atom_number(A, G), integer(G) -> true ; G = 7 ).

% --- le K minuscule de la partie III --------------------------------------------------------------------------------
% racine de la classe support_ou_representation (100000010) ; figure et model ont, en anglais, un sens de la classe ET un
% sens noun.person ; « figure » en français n'a que le sens de la classe (WOLF, § III, perte déclarée)

:- dynamic wordnet:s/6, wordnet:hyp/2, wordnet:ins/2, wordnet:sim/2, wordnet:mp/2, wordnet:mm/2, wordnet:ms/2,
           wordnet:lexfile/2, wordnet:der/4, wordnet:per/4, ressources:wolf/2.

n(100000010, 'noun.artifact', [], [representation], ['représentation']).
n(100000101, 'noun.artifact', [100000010], [painting, picture], [tableau]).
n(100000102, 'noun.artifact', [100000010], [engraving], [gravure]).
n(100000103, 'noun.artifact', [100000010], [frame], [cadre]).
n(100000104, 'noun.artifact', [100000010], [drawing], [dessin]).        % 0.12 : sujets coordonnés
n(100000120, 'noun.artifact', [100000010], [figure], [figure]).
n(100000121, 'noun.artifact', [100000010], [model], []).
n(100000007, 'noun.Tops', [], [person], [personne]).
n(100000220, 'noun.person', [100000007], [figure], []).
n(100000221, 'noun.person', [100000007], [model], ['modèle']).
n(100000201, 'noun.person', [100000007], [woman], [femme]).
n(100000202, 'noun.person', [100000007], [man], [homme]).
n(100000301, 'noun.animal', [], [lion], [lion]).
n(100000302, 'noun.artifact', [], [book], [livre]).
n(100000303, 'noun.artifact', [], [ship], [navire]).
n(100000304, 'noun.artifact', [], [wall], [mur]).
n(100000305, 'noun.artifact', [], [lantern], [lanterne]).

preparer_mini_k(Avant) :-
    findall(C-S, figuration_lexique:racine_figuration(C, S), Avant),
    retractall(figuration_lexique:racine_figuration(_, _)),
    assertz(figuration_lexique:racine_figuration(support_ou_representation, 100000010)),
    vider_wordnet,
    forall(n(S, Lf, Hs, En, Fr),
           ( forall(nth1(K, En, W), assertz(wordnet:s(S, K, W, n, 1, 0))),
             assertz(wordnet:lexfile(S, Lf)),
             forall(member(H, Hs), assertz(wordnet:hyp(S, H))),
             forall(member(W, Fr), assertz(ressources:wolf(S, W))) )),
    assertz(wordnet:s(200000010, 1, show, v, 1, 0)), assertz(wordnet:lexfile(200000010, 'verb.creation')),
    assertz(ressources:wolf(200000010, montrer)),
    abolish_all_tables.

vider_wordnet :-
    retractall(wordnet:s(_, _, _, _, _, _)), retractall(wordnet:hyp(_, _)), retractall(wordnet:ins(_, _)),
    retractall(wordnet:sim(_, _)), retractall(wordnet:mp(_, _)), retractall(wordnet:mm(_, _)),
    retractall(wordnet:ms(_, _)), retractall(wordnet:lexfile(_, _)), retractall(wordnet:der(_, _, _, _)),
    retractall(wordnet:per(_, _, _, _)), retractall(ressources:wolf(_, _)).

restaurer_mini_k(Avant) :-
    vider_wordnet,
    retractall(figuration_lexique:racine_figuration(_, _)),
    forall(member(C-S, Avant), assertz(figuration_lexique:racine_figuration(C, S))),
    abolish_all_tables.
