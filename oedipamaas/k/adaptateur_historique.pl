:- encoding(utf8).
/*  L'adaptateur du K historique (docs/NOYAU_0_4.md, § 1.4) : l'interface K 0.4 sur WordNet 3.0 (wordnet:s/hyp/ins) et WOLF (ressources:wolf), c'est-à-dire
    sur ce que lisent les fichiers figés socle/connaissances_{commun,en,fr}.pl, qui ne sont pas modifiés. Chargé après la base (wordnet, ressources).

        sens(en, Cat, Mot, N)   les synsets (entiers) de WordNet ; fondement attestee(prov(wordnet30, synset))
        sens(fr, Cat, Mot, N)   les synsets de WOLF ; fondement hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))
        sous(A, B), inclus(A, B)   hyp (attestee(prov(wordnet30, hyp))) et ins (postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins)))
        concept(N)              integer(N) ; aucun exhaustif (sauf l'option exhaustivite(convention_d30))
        perimetre(historique), version(V)

    Contrairement au K historique, sens/4 ne rend jamais le mot lui-même (E3) et la lexicalisation n'est plus un pas de sous/2 (E2). La graphie avec
    trait d'union ou avec espace d'un mot est reconnue comme dans connaissances_commun.

    Deux options, pour la comparaison avec 0.3 SEULEMENT, que version/1 affiche (`definir_options/1`, ou la variable d'environnement
    OEDIPAMAAS_ADAPTATEUR_OPTIONS : une liste de ces termes, lue comme terme Prolog) :
        exhaustivite(convention_d30)  chaque inventaire non vide est déclaré exhaustif, fondement postulat('convention:d30_inventaire_clos', _) ;
        wolf(convention_d30)          les sens de WOLF sont fondés par le postulat 'convention:d30_wolf' (au lieu d'une hypothèse).
    Avec les deux options et une seule langue, 0.4 rend la vue de 0.3 (à la forme des hypothèses près).  */
:- module(adaptateur_historique, [ sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                                   cle_de_nom/2, alias/2, distincts_documentes/3, definir_options/1, options_actives/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../socle/noms_propres', []).

:- dynamic option_active/1, options_lues/0.

%!  definir_options(+Options)  remplace les options (une liste de exhaustivite(convention_d30) et wolf(convention_d30))
definir_options(Options) :-
    must_be(list, Options),
    forall(member(O, Options), ( option_connue(O) -> true ; domain_error(option_de_l_adaptateur, O) )),
    retractall(option_active(_)), retractall(options_lues),
    forall(member(O, Options), assertz(option_active(O))),
    assertz(options_lues).

option_connue(exhaustivite(convention_d30)).
option_connue(wolf(convention_d30)).

options_actives(Os) :-
    lire_options,
    findall(O, option_active(O), Os0), sort(Os0, Os).

lire_options :-
    (   options_lues -> true
    ;   getenv('OEDIPAMAAS_ADAPTATEUR_OPTIONS', T)
    ->  term_to_atom(L, T), definir_options(L)
    ;   assertz(options_lues)
    ).

actif(O) :- lire_options, option_active(O).

version(V) :-
    options_actives(Os),
    format(atom(V), 'adaptateur_historique 0.4 ; wordnet 3.0 ; wolf omw-1.4 ; perimetre(historique) ; options(~w)', [Os]).
perimetre(historique).

% --- les sens ---------------------------------------------------------------------------------------------------------------
sens(L, Cat, W, S) :-
    atom(W),
    findall(S0, sens_(L, Cat, W, S0), Ss0), sort(Ss0, Ss),
    member(S, Ss).

sens_(L, Cat, W, S) :- ( W1 = W ; graphie(W, W1) ), sens1(L, Cat, W1, S).
sens1(en, Cat, W, S) :- pos(Cat, Ps), member(P, Ps), wordnet:s(S, _, W, P, _, _).
sens1(fr, Cat, W, S) :- prefixe(Cat, Pre), ressources:wolf(S, W), S // 100000000 =:= Pre.

graphie(W, W2) :- sub_atom(W, _, _, _, '-'), atomic_list_concat(Ps, '-', W), atomic_list_concat(Ps, ' ', W2).
graphie(W, W2) :- sub_atom(W, _, _, _, ' '), atomic_list_concat(Ps, ' ', W), atomic_list_concat(Ps, '-', W2).
pos(n, [n]). pos(v, [v]). pos(a, [a, s]). pos(r, [r]).
prefixe(n, 1). prefixe(v, 2). prefixe(a, 3).

concept(N) :- integer(N).

% --- les pas : un seul prédicat, sous = inclus (l'instance de WordNet vaut inclusion dans le K historique) -----------------------
inclus(S, P) :- integer(S), findall(S-P0, pas(S, P0, _), Ps0), sort(Ps0, Ps), member(S-P, Ps).
sous(S, P) :- inclus(S, P).

% le fondement d'un pas : hyp l'emporte sur ins (jamais deux fondements)
pas(S, P, attestee(prov(wordnet30, hyp))) :- wordnet:hyp(S, P).
pas(S, P, postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins))) :- wordnet:ins(S, P), \+ wordnet:hyp(S, P).

% --- l'exhaustivité : aucune, sauf la convention D30 -----------------------------------------------------------------------------
exhaustif(sens(L, Cat, W)) :-
    actif(exhaustivite(convention_d30)), atom(W),
    sens_(L, Cat, W, _), !.

% --- le fondement ------------------------------------------------------------------------------------------------------------------
fondement(sens(L, Cat, W, S), F) :- !,
    atom(W), sens(L, Cat, W, S), !,
    fondement_sens(L, F).
fondement(inclus(A, B), F) :- !,
    integer(A), findall(F0, pas(A, B, F0), Fs0), sort(Fs0, Fs), member(F, Fs).
fondement(exhaustif(sens(L, Cat, W)), postulat('convention:d30_inventaire_clos', prov(convention_d30, inventaire_non_vide))) :-
    exhaustif(sens(L, Cat, W)).

fondement_sens(en, attestee(prov(wordnet30, synset))).
fondement_sens(fr, F) :-
    (   actif(wolf(convention_d30))
    ->  F = postulat('convention:d30_wolf', prov(wolf, omw_1_4))
    ;   F = hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))
    ).

% --- les noms (tranche 1 : inchangés) ---------------------------------------------------------------------------------------------
cle_de_nom(Nom, C) :- noms_propres:normaliser_nom(Nom, C).
alias(_, _) :- fail.
distincts_documentes(_, _, _) :- fail.
