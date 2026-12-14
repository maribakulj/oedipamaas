:- encoding(utf8).
/*  Le chemin canonique et les faits d'un chemin, d'après docs/NOYAU_0_4.md (section « Corrections de l'orchestrateur après
    l'audit de sûreté », point 12, et § 3.1), et non d'après une sortie.

    Les faits d'un chemin forment un ensemble. Quand le type T a le même mot et la même langue que l'assertion, et que
    S0 = Sn, `sens(LT,Cat,W,S0)` et `sens(LQ,Cat,T,Sn)` sont un seul fait, compté une fois dans le nombre de faits non
    certains. Le chemin canonique est le plus petit dans l'ordre (nombre de faits non certains, longueur, ordre standard) :
    ici [S0] (1 fait non certain, longueur 1) contre [S0, ..., Sn] (aussi 1 fait non certain, mais plus long).

    Le cas m3 : K = { sens(fr,n,chair,c7) proposé ; sens(fr,n,chair,c9) attesté ; sous(c7,c9) attesté ;
    exhaustif(sens(fr,n,chair)) attesté } ; l'assertion « chair » (fr), la requête « type(x, chair) » (fr). Les deux
    moteurs (optimisé et de référence) citent le chemin [c7], et le vérificateur accepte les preuves.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

% les K de test, construits sous un nom propre à ce fichier (jamais ceux de cas_0_4.pl)
k_cc(m3, [prop(sens(fr, n, chair, c7)), att(sens(fr, n, chair, c9)), att(sous(c7, c9)), att(exhaustif(sens(fr, n, chair)))]).
% deux sens pour le même mot, l'un sous l'autre ; les deux sens sont des nœuds du type
k_cc(deux_sens, [prop(sens(fr, n, chair, c7)), prop(sens(fr, n, chair, c8)), att(sous(c7, c8)),
                 att(exhaustif(sens(fr, n, chair)))]).
% le sens de S0 est certain : le fait unique est certain, [S0] n'a aucun fait non certain, le chemin plus long un (c9)
k_cc(s0_certain, [att(sens(fr, n, chair, c7)), prop(sens(fr, n, chair, c9)), att(sous(c7, c9)),
                  att(exhaustif(sens(fr, n, chair)))]).

module_cc(Nom, M) :-
    atomic_list_concat([k04_cc, Nom], '_', M),
    (   current_module(M) -> true ; k_cc(Nom, Fs), construire_k(M, Nom, complet, Fs) ).

% les chemins cités par les liens de couverture ou de chemin des preuves, un par sens (dans l'ordre des liens)
chemins_cites(Ps, Chs) :-
    findall(Ch, ( member(preuve(_, _, _, _, Js, _), Ps), member(j(_, _, appui(_, _, _, Lien)), Js), chemin_du_lien(Lien, Ch) ), Chs0),
    sort(Chs0, Chs).
chemin_du_lien(couverture(_, _, Chs), Ch) :- member(Ch, Chs).
chemin_du_lien(chemin(_, Ch), Ch).

resultat_cc(Moteur, Nom, Ps) :-
    module_cc(Nom, K), graphe_de(fr, [entite(e1, chair, p_1)], G), Q = requete(q, type(v(x), chair)),
    (   Moteur == optimise
    ->  appeler_optimise(K, G, Q, fr, resultat(_, Els, _)), preuves_de(Els, Ps)
    ;   satisfaction_reference:preuves_reference(K, G, Q, [langue_requete(fr)], Ps)
    ).

verifiees(Nom, Ps) :-
    module_cc(Nom, K), graphe_de(fr, [entite(e1, chair, p_1)], G), Q = requete(q, type(v(x), chair)),
    forall(member(P, Ps), ( verifier_preuve(K, G, Q, fr, P, V), assertion(V == accepte) )).

:- begin_tests(noyau_04_chemin_canonique).

% point 12, cas m3 : le chemin canonique de c7 est [c7], et non [c7, c9] (c9, autre sens de « chair », a pour chemin [c9])
test(m3_chemin_est_s0_optimise) :-
    resultat_cc(optimise, m3, Ps), assertion(Ps \== []), chemins_cites(Ps, Chs), assertion(Chs == [[c7], [c9]]).
test(m3_chemin_est_s0_reference) :-
    resultat_cc(reference, m3, Ps), assertion(Ps \== []), chemins_cites(Ps, Chs), assertion(Chs == [[c7], [c9]]).
% les deux moteurs rendent les mêmes preuves, et le vérificateur les accepte
test(m3_memes_preuves_et_verifiees) :-
    resultat_cc(optimise, m3, Po), resultat_cc(reference, m3, Pr),
    assertion(Po == Pr), verifiees(m3, Po).
% plusieurs sens pour T (c7 et c8) : chaque sens a pour chemin canonique [S], le même fait étant compté une fois
test(deux_sens_chemin_est_s0_optimise) :-
    resultat_cc(optimise, deux_sens, Ps), chemins_cites(Ps, Chs), assertion(Chs == [[c7], [c8]]).
test(deux_sens_chemin_est_s0_reference) :-
    resultat_cc(reference, deux_sens, Ps), chemins_cites(Ps, Chs), assertion(Chs == [[c7], [c8]]).
test(deux_sens_memes_preuves_et_verifiees) :-
    resultat_cc(optimise, deux_sens, Po), resultat_cc(reference, deux_sens, Pr),
    assertion(Po == Pr), verifiees(deux_sens, Po).
% S0 certain (deux sens, c7 et c9) : [c7] n a aucun fait non certain, c est le plus petit ; c9 a pour chemin [c9]
test(s0_certain_chemin_est_s0) :-
    resultat_cc(optimise, s0_certain, Po), resultat_cc(reference, s0_certain, Pr),
    chemins_cites(Po, Chs), assertion(Chs == [[c7], [c9]]), assertion(Po == Pr), verifiees(s0_certain, Po).

:- end_tests(noyau_04_chemin_canonique).
