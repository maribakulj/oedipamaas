/*  Lexique de la négation et de la modalité dans les ressources, étape A : le déplacement à sortie identique
    (docs/LEXIQUE_LECTURE.md 1.1, §§ 2 et 3). Tests écrits d'après la spécification, sans l'implémentation.

    L'INVENTAIRE ci-dessous (inventaire/2) est l'état de départ fixé par le § 3 : les listes du § 1 telles que
    oedipamaas/socle/interpretation.pl les écrivait avant le déplacement, y compris la liste de nie_jeton/4 qui devient
    la classe negation_nominale. Il est figé : on ne le recalcule jamais d'après le code. Le § 3 ne nomme que cette
    dernière classe de la ressource (second argument de mot_grammatical/3 et de entree_lexicale/5) : les autres sont
    reconnues par leur CONTENU. La provenance est comparée exactement : declaration(lecteur_historique), et pour les
    entrées sous option [declaration(lecteur_historique), condition(option_surete(negations))].

    Les faits de lecture figés (attendu/3) ont été calculés avec le lecteur d'AVANT le déplacement : le § 3 exige des
    sorties identiques, avec et sans OEDIPAMAAS_SURETE. Les analyses en dépendances sont faites à la main (sans
    analyseur), comme tests/plunit/test_surete_lecteur.pl ; toutes les phrases sont inventées.

    Version 1.2 (§ 3, revue du 26/12) : les deux verbes d'existence (`exister`, `exist`) rejoignent l'inventaire, dans la
    classe `existence` ; la section finale (lexique_existence*) les teste. L'empreinte versions.regles est testée par
    test_lecture_lexique_empreinte.pl.

    Graines du générateur : 20261226 (fixée) et OEDIPAMAAS_GRAINE_LEXIQUE (7 par défaut), reportées avec la phrase dans le
    message d'échec.  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(pairs)).
:- encoding(utf8).

% la ressource de la spécification (§ 3), quand elle existe ; sinon les tests de la ressource échouent (attendu)
:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/../../oedipamaas/k/lecture_lexique.pl'], F),
   (   exists_file(F) -> use_module(F, []) ; true ).
:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/../../oedipamaas/socle/interpretation.pl'], F),
   assertz(fichier_du_lecteur(F)).

% --- l'inventaire figé (§ 1 et § 3), dans l'ordre d'écriture -----------------------------------------------------------

inventaire(negation_det,   [no, neither, aucun, aucune, nul, nulle]).
inventaire(negation_case,  [sans, without]).
inventaire(negation_cc,    [ni, nor, neither]).
inventaire(negation_adv,   [pas, not, jamais, never, point, plus, nullement]).
inventaire(negation_adj,   [absent, absente, missing, invisible]).
inventaire(negation_adj_option, [disparu, disparue, manquant, manquante]).     % OEDIPAMAAS_SURETE=negations
inventaire(presence,       [visible, 'présent', present, 'représenter', represent, figurer, montrer, show, depict,
                            'apparaître', appear, voir, see, 'représenté', depicted, shown]).
inventaire(modal_adv,      ['peut-être'-possible, perhaps-possible, possibly-possible, maybe-possible,
                            possiblement-possible, probablement-probable, probably-probable, likely-probable,
                            vraisemblablement-probable, apparemment-probable, apparently-probable,
                            traditionnellement-traditionnel, traditionally-traditionnel, autrefois-ancien,
                            formerly-ancien, anciennement-ancien, jadis-ancien, previously-ancien]).
inventaire(modal_verbe,    [pouvoir-possible, may-possible, might-possible, could-possible, can-possible,
                            sembler-probable, seem-probable, 'paraître'-probable, dire-traditionnel,
                            call-traditionnel]).
inventaire(alternative_cc, [ou, or]).
inventaire(negation_nominale, [not, pas]).                                    % nie_jeton/4, sous l'option negations
inventaire(existence,      [exister, exist]).                                  % 1.2 : hors de presence
% 1.4, « Classes ajoutées pour la portée » (docs/PORTEE_NEGATION_MODALITE.md ; sans provenance par entrée)
inventaire(copule,         ['être', be]).
inventaire(focalisation,   [seulement, uniquement, only, just, merely]).
inventaire(correction,     [mais, but]).
inventaire(negation_composee, [longer]).
inventaire(adverbe_de_lieu, ['derrière', devant, 'près', loin, behind, beside, near, far]).
% 1.5 : sorties du code du moteur (partitif nié sous oeuvre_sujet ; auxiliaire du temps, non modal)
inventaire(partitif,       [de, 'd\'']).
inventaire(auxiliaire_du_temps, [avoir, have]).

% § 2 et § 3 : les classes grammaticales (non déclarées closes) ; les autres classes sont les classes ouvertes
classe_de_grammaire(negation_det). classe_de_grammaire(negation_case). classe_de_grammaire(negation_cc).
classe_de_grammaire(negation_adv). classe_de_grammaire(alternative_cc). classe_de_grammaire(negation_nominale).
classe_de_grammaire(copule). classe_de_grammaire(focalisation). classe_de_grammaire(correction).
classe_de_grammaire(negation_composee). classe_de_grammaire(adverbe_de_lieu).
classe_de_grammaire(partitif). classe_de_grammaire(auxiliaire_du_temps).

% la langue de chaque mot (§ 3, « chaque entrée reçoit sa langue ») ; partages : les graphies des deux langues
mots_de_langue(fr, [aucun, aucune, nul, nulle, sans, ni, pas, jamais, point, plus, nullement, absente, disparu, disparue,
                    manquant, manquante, 'présent', 'représenter', figurer, montrer, 'apparaître', voir, 'représenté',
                    'peut-être', possiblement, probablement, vraisemblablement, apparemment, traditionnellement,
                    autrefois, anciennement, jadis, pouvoir, sembler, 'paraître', dire, ou, exister,
                    'être', seulement, uniquement, mais, 'derrière', devant, 'près', loin, de, 'd\'', avoir]).

mots_de_langue(en, [no, neither, without, nor, not, never, missing, present, represent, show, depict, appear, see,
                    depicted, shown, perhaps, possibly, maybe, probably, likely, apparently, traditionally, formerly,
                    previously, may, might, could, can, seem, call, or, exist,
                    be, only, just, merely, but, longer, behind, beside, near, far, have]).

mots_partages([absent, invisible, visible]).

% les entrées attendues de chaque classe de la ressource : Forme-Valeur (§ 3 : « oui » hors de la modalité)
entrees_attendues(negation_adj, Es) :- !,
    inventaire(negation_adj, A), inventaire(negation_adj_option, B), append(A, B, C),
    maplist([M, M-oui]>>true, C, Es).
entrees_attendues(presence, Es) :- !, inventaire(presence, L), maplist([M, M-oui]>>true, L, Es).
entrees_attendues(existence, Es) :- !, inventaire(existence, L), maplist([M, M-oui]>>true, L, Es).
entrees_attendues(modal_adv, Es) :- !, inventaire(modal_adv, Es).
entrees_attendues(modal_verbe, Es) :- !, inventaire(modal_verbe, Es).

tous_les_mots(Ms) :-
    findall(M, ( inventaire(_, L), member(E, L), ( E = M-_ -> true ; M = E ) ), Ms0), sort(Ms0, Ms).

% --- la ressource -------------------------------------------------------------------------------------------------------

% la garde commune n'exige que les mots, pour qu'un défaut de clôture ne masque pas les autres résultats
ressource_presente :-
    (   predicate_property(lecture_lexique:mot_grammatical(_, _, _), defined),
        predicate_property(lecture_lexique:entree_lexicale(_, _, _, _, _), defined)
    ->  true
    ;   throw(ressource_absente('oedipamaas/k/lecture_lexique.pl (§ 3)'))
    ).

grammaticales(Ts) :- ressource_presente, findall(t(L, C, F), lecture_lexique:mot_grammatical(L, C, F), Ts).
lexicales(Es) :- ressource_presente, findall(e(L, C, M, V, P), lecture_lexique:entree_lexicale(L, C, M, V, P), Es).

% docs/DISCOURS_SUR_L_OEUVRE.md 1.0, D1 : la classe grammaticale auxiliaire_etre. La spécification fixe son nom, sa
% langue et son caractère grammatical, pas la liste de ses mots : elle sort de l'inventaire « au mot près », et ses
% propres tests n'exigent qu'un noyau (verbes dont l'auxiliaire est être) et des absents (verbes transitifs, dont le
% « est … -é » est un passif présent).
classe_au_contenu_non_fixe(auxiliaire_etre).
noyau_auxiliaire_etre([aller, arriver, venir, devenir, partir, entrer, 'naître', mourir, rester, tomber]).
hors_auxiliaire_etre([accompagner, entourer, couronner, 'représenter', avoir, porter, tenir, peindre, 'décorer']).

classes_fixees(Ts, Fixes) :- exclude([t(_, C, _)]>>classe_au_contenu_non_fixe(C), Ts, Fixes).

% un ensemble (trié, sans doublon) par classe de la ressource, puis la liste triée de ces ensembles
ensembles_par_classe(Paires, Ensembles) :-
    findall(C, member(C-_, Paires), Cs0), sort(Cs0, Cs),
    findall(S, ( member(C, Cs), findall(X, member(C-X, Paires), Xs), sort(Xs, S) ), Ss), msort(Ss, Ensembles).

ensembles_grammaticaux(Attendus) :-
    findall(S, ( classe_de_grammaire(N), inventaire(N, L), sort(L, S) ), Ss), msort(Ss, Attendus).
ensembles_ouverts(Attendus) :-
    findall(S, ( member(N, [negation_adj, presence, modal_adv, modal_verbe, existence]), entrees_attendues(N, L),
                 sort(L, S) ), Ss),
    msort(Ss, Attendus).

contient_sous_terme(T, Motif) :- sub_term(S, T), nonvar(S), S = Motif, !.

langue_de_la_forme(L, F) :-
    (   mots_partages(P), memberchk(F, P) -> memberchk(L, [fr, en]) ; mots_de_langue(L, Ms), memberchk(F, Ms) ).

mot_d_option(M) :- inventaire(negation_adj_option, L), memberchk(M, L).

:- begin_tests(lexique_ressource).

test(module_present) :-
    ressource_presente, assertion(predicate_property(lecture_lexique:classe_grammaticale(_, _, _), defined)).

% § 3 : chaque mot des anciennes listes est dans la ressource, et aucun autre (classes grammaticales)
test(classes_grammaticales_exactes) :-
    grammaticales(Ts0), classes_fixees(Ts0, Ts), findall(C-F, member(t(_, C, F), Ts), Ps), ensembles_par_classe(Ps, Obtenus),
    ensembles_grammaticaux(Attendus), assertion(Obtenus == Attendus).
% § 3 : la liste de nie_jeton/4 est la classe negation_nominale, fr « pas », en « not », et rien d'autre
test(negation_nominale_exacte) :-
    grammaticales(Ts), findall(L-F, member(t(L, negation_nominale, F), Ts), P0), msort(P0, P),
    assertion(P == [en-not, fr-pas]).
% idem pour les classes ouvertes, avec la valeur des modaux
test(classes_ouvertes_exactes) :-
    lexicales(Es), findall(C-(M-V), member(e(_, C, M, V, _), Es), Ps), ensembles_par_classe(Ps, Obtenus),
    ensembles_ouverts(Attendus), assertion(Obtenus == Attendus).
% négatif, au mot près : rien en plus (les listes voisines du lecteur ne sont pas déplacées), rien en moins
test(aucun_mot_en_plus_ni_en_moins) :-
    grammaticales(Ts0), classes_fixees(Ts0, Ts), lexicales(Es),
    findall(F, ( member(t(_, _, F), Ts) ; member(e(_, _, F, _, _), Es) ), Fs0), sort(Fs0, Fs),
    tous_les_mots(Ms),
    subtract(Fs, Ms, EnPlus), subtract(Ms, Fs, EnMoins),
    assertion(EnPlus-EnMoins == []-[]).
% limite : pas de triplet écrit deux fois (les accès rendraient deux fois la même solution)
test(pas_de_doublon) :-
    grammaticales(Ts), lexicales(Es),
    findall(L-C-F, ( member(t(L, C, F), Ts) ; member(e(L, C, F, _, _), Es) ), K),
    msort(K, KT), sort(K, KU), assertion(KT == KU).
% limite : neither est déterminant et conjonction ; les mots accentués gardent leur accent
test(neither_dans_deux_classes) :-
    grammaticales(Ts), findall(C, member(t(_, C, neither), Ts), Cs0), sort(Cs0, Cs), assertion(length(Cs, 2)).

% § 3 : la langue est explicite
test(langues_fr_ou_en) :-
    grammaticales(Ts), lexicales(Es), findall(cj(L, C, J), lecture_lexique:classe_grammaticale(L, C, J), Cj),
    forall(( member(t(L, _, _), Ts) ; member(e(L, _, _, _, _), Es) ; member(cj(L, _, _), Cj) ),
           assertion(memberchk(L, [fr, en]))).
test(chaque_mot_dans_sa_langue) :-
    grammaticales(Ts0), classes_fixees(Ts0, Ts), lexicales(Es),
    findall(L-F, ( member(t(L, _, F), Ts) ; member(e(L, _, F, _, _), Es) ), Ps),
    exclude([L-F]>>langue_de_la_forme(L, F), Ps, Fautes), assertion(Fautes == []).

% § 3 : la provenance, et la marque des entrées sous option
test(provenance_historique) :-
    lexicales(Es), assertion(Es \== []),
    forall(member(E, Es),
           ( E = e(_, _, M, _, P),
             (   mot_d_option(M)
             ->  assertion(M-P == M-[declaration(lecteur_historique), condition(option_surete(negations))])
             ;   assertion(M-P == M-declaration(lecteur_historique))
             ) )).
test(entrees_sous_option_marquees) :-
    lexicales(Es),
    forall(inventaire(negation_adj_option, Os),
           forall(member(O, Os),
                  ( findall(P, member(e(_, _, O, _, P), Es), [P1|Prs]),
                    forall(member(P, [P1|Prs]),
                           assertion(P == [declaration(lecteur_historique), condition(option_surete(negations))])) ))).
% négatif : aucune autre entrée n'est sous condition
test(aucune_autre_condition) :-
    lexicales(Es),
    findall(M, ( member(e(_, _, M, _, P), Es), \+ mot_d_option(M), contient_sous_terme(P, condition(_)) ), Fautes),
    assertion(Fautes == []).

% § 3 : chaque classe grammaticale est déclarée, langue par langue, avec la clôture non_etablie
test(classes_grammaticales_declarees) :-
    grammaticales(Ts), findall(L-C, member(t(L, C, _), Ts), P0), sort(P0, Ps), assertion(Ps \== []),
    forall(member(L-C, Ps),
           ( findall(Cl, lecture_lexique:classe_grammaticale(L, C, Cl), Cls),
             assertion(L-C-Cls == L-C-[non_etablie]) )).
% § 2, négatif : aucune classe grammaticale n'est déclarée close, et classe_close/3 est remplacé
test(aucune_classe_declaree_close) :-
    ressource_presente,
    forall(lecture_lexique:classe_grammaticale(L, C, Cl), assertion(L-C-Cl == L-C-non_etablie)),
    assertion(\+ current_predicate(lecture_lexique:classe_close/3)).
% limite : une classe ouverte n'est pas une classe grammaticale
test(classes_ouvertes_non_grammaticales) :-
    lexicales(Es), findall(C, member(e(_, C, _, _, _), Es), Cs0), sort(Cs0, Ouvertes), assertion(Ouvertes \== []),
    forall(member(C, Ouvertes), assertion(\+ lecture_lexique:classe_grammaticale(_, C, _))).

% § 3 : une graphie commune aux deux langues reçoit deux entrées, et un accès ne rend qu'une solution par mot
test(graphie_commune_deux_entrees) :-
    lexicales(Es), mots_partages(Ms),
    forall(member(M, Ms),
           ( findall(L, member(e(L, _, M, _, _), Es), L0), msort(L0, Ls), assertion(M-Ls == M-[en, fr]) )).
test(graphie_commune_une_solution, [forall(member(S, [aucune, negations]))]) :-
    avec_surete(S, forall(member(N-M, [negation_adj-absent, negation_adj-invisible, presence-visible]),
                          ( solutions_liees(N, M, Sols), assertion(N-M-Sols == N-M-[oui]) ))).

% DISCOURS_SUR_L_OEUVRE, D1 : positif (le noyau), négatif (les transitifs ; aucune entrée anglaise), limite (déclarée
% non close, sans entrée lexicale)
test(auxiliaire_etre_noyau) :-
    grammaticales(Ts), findall(M, member(t(fr, auxiliaire_etre, M), Ts), Ms), noyau_auxiliaire_etre(N),
    subtract(N, Ms, Manquants), assertion(Manquants == []).
test(auxiliaire_etre_sans_les_transitifs) :-
    grammaticales(Ts), findall(M, member(t(fr, auxiliaire_etre, M), Ts), Ms), assertion(Ms \== []),
    hors_auxiliaire_etre(H), intersection(Ms, H, Fautes), assertion(Fautes == []).
test(auxiliaire_etre_francaise_grammaticale_non_close) :-
    grammaticales(Ts), lexicales(Es),
    findall(L, member(t(L, auxiliaire_etre, _), Ts), Ls0), sort(Ls0, Ls), assertion(Ls == [fr]),
    findall(Cl, lecture_lexique:classe_grammaticale(fr, auxiliaire_etre, Cl), Cls), assertion(Cls == [non_etablie]),
    assertion(\+ member(e(_, auxiliaire_etre, _, _, _), Es)).

:- end_tests(lexique_ressource).

% --- § 3 : interpretation.pl ne contient plus aucun mot de ces classes --------------------------------------------------

predicat_d_acces(negation_det, 1). predicat_d_acces(negation_case, 1). predicat_d_acces(negation_cc, 1).
predicat_d_acces(negation_adv, 1). predicat_d_acces(negation_adj, 1). predicat_d_acces(presence, 1).
predicat_d_acces(modal_adv, 2). predicat_d_acces(modal_verbe, 2). predicat_d_acces(alternative_cc, 1).

% les clauses du fichier, lues comme texte (les commentaires ne comptent pas)
clauses_du_lecteur(Cs) :-
    fichier_du_lecteur(F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S, Cs), close(S)).
lire_termes(S, Cs) :-
    read_term(S, T, [module(user)]),
    (   T == end_of_file -> Cs = [] ; Cs = [T|R], lire_termes(S, R) ).

sans_module(M, T) :- nonvar(M), M = _:M1, !, sans_module(M1, T).
sans_module(T, T).

tete_de(C0, H) :- ( nonvar(C0), C0 = (H0 :- _) -> true ; H0 = C0 ), sans_module(H0, H).

est_clause_d_acces(C) :- tete_de(C, H), callable(H), functor(H, N, A), predicat_d_acces(N, A), !.

mots_dans(T, Mots, Trouves) :-
    findall(M, ( sub_term(M, T), atom(M), memberchk(M, Mots) ), Ms), sort(Ms, Trouves).

% une faute : un mot de l'inventaire dans une clause d'un des neuf prédicats, ou dans un appel à l'un d'eux
faute(C, Mots, Ms) :- est_clause_d_acces(C), mots_dans(C, Mots, Ms), Ms \== [].
faute(C, Mots, Ms) :-
    \+ est_clause_d_acces(C),
    sub_term(G, C), compound(G), functor(G, N, A), predicat_d_acces(N, A), mots_dans(G, Mots, Ms), Ms \== [].

fautes(Cs, Fs) :- tous_les_mots(Mots), findall(C-Ms, ( member(C, Cs), faute(C, Mots, Ms) ), Fs).

% les mots de l'inventaire qui servent AUSSI à d'autres listes du lecteur, hors du § 1 (verbes de représentation, mots
% spatiaux) : on ne les cherche que dans les neuf prédicats
mots_d_autres_listes([montrer, show, 'représenter', figurer, voir, see, 'apparaître', appear, depict, represent, point,
                      present, visible,
                      'derrière', devant, 'près', behind, beside, near,                % lieu_case/1
                      de, 'd\'', avoir, have]).                % 1.5 : la lecture de base de main les employait déjà

% 1.5 : ces quatre mots ne sont admis que là où main (343dbcee) les écrivait déjà ; les règles de la portée les lisent
% dans les classes partitif et auxiliaire_du_temps
listes_de_main(argument_d_un_evenement_nie/2).   listes_de_main(cas_de_citation/3).
listes_de_main(dans_grappe_de_base/2).           listes_de_main(auxiliaire_d_anteriorite/1).
listes_de_main(passif_parfait/2).                listes_de_main(present_fini/2).

:- begin_tests(lexique_hors_du_moteur).

% positif : les neuf prédicats restent, comme accès (§ 3)
test(les_neuf_predicats_restent) :-
    clauses_du_lecteur(Cs),
    forall(predicat_d_acces(N, A),
           assertion(( member(C, Cs), tete_de(C, H), callable(H), functor(H, N, A) ))).
% le critère : aucun mot en argument de ces prédicats
test(aucun_mot_dans_les_clauses_d_acces) :-
    clauses_du_lecteur(Cs), fautes(Cs, Fs),
    findall(M, ( member(_-Ms, Fs), member(M, Ms) ), Ms0), sort(Ms0, Restants),
    assertion(Restants == []).
% les mots ne sont pas déménagés dans une autre liste du fichier (hors ceux que d'autres listes employaient déjà)
test(aucun_mot_ailleurs_dans_le_fichier) :-
    clauses_du_lecteur(Cs), tous_les_mots(Tous), mots_d_autres_listes(Autres), subtract(Tous, Autres, Mots),
    mots_dans(Cs, Mots, Restants), assertion(Restants == []).
test(classes_1_5_sorties_du_code) :-
    clauses_du_lecteur(Cs),
    findall(N/A, ( member(C, Cs), mots_dans(C, [de, 'd\'', avoir, have], [_|_]), tete_de(C, H), callable(H),
                   functor(H, N, A), \+ listes_de_main(N/A) ), Ps0), sort(Ps0, Nouveaux),
    assertion(Nouveaux == []).
% § 3 : la liste de nie_jeton/4 a quitté le moteur
test(nie_jeton_sans_liste_de_mots) :-
    clauses_du_lecteur(Cs),
    findall(C, ( member(C, Cs), tete_de(C, H), callable(H), functor(H, nie_jeton, 4) ), Ns), assertion(Ns \== []),
    mots_dans(Ns, [not, pas], Restants), assertion(Restants == []).
% le détecteur n'est pas aveugle : il voit un fait, un corps, un appel ; il ignore les autres mots
test(detecteur_voit_les_mots) :-
    fautes([negation_det(no), (negation_adj(X) :- memberchk(X, [disparu])), (m:modal_adv(perhaps, possible) :- true),
            (p(x) :- alternative_cc(ou))], Fs),
    assertion(length(Fs, 4)).
test(detecteur_ignore_le_reste) :-
    fautes([(negation_det(X) :- lecture_lexique:mot_grammatical(_, negation_det, X)),
            (modal_adv(M, V) :- lecture_lexique:entree_lexicale(_, modal_adv, M, V, _)),
            autre_oeuvre_case('après'), (p(L) :- memberchk(L, [montrer]))], Fs),
    assertion(Fs == []).

:- end_tests(lexique_hors_du_moteur).

% --- § 3 : les accès rendent ce que les listes rendaient -----------------------------------------------------------------

% la valeur d'OEDIPAMAAS_SURETE le temps d'un but ; `aucune` : la variable n'est pas définie ; la valeur d'avant revient
avec_surete(V, But) :-
    ( getenv('OEDIPAMAAS_SURETE', Avant) -> true ; Avant = aucune ),
    setup_call_cleanup(poser(V), But, poser(Avant)).
poser(aucune) :- !, unsetenv('OEDIPAMAAS_SURETE').
poser(V) :- setenv('OEDIPAMAAS_SURETE', V).

arite(N, A) :- predicat_d_acces(N, A).

solutions(N, Sols) :-
    arite(N, 1), !, G =.. [N, X], findall(X, interpretation:G, Sols).
solutions(N, Sols) :-
    G =.. [N, X, V], findall(X-V, interpretation:G, Sols).

solutions_liees(N, M, Sols) :-
    arite(N, 1), !, G =.. [N, M], findall(oui, interpretation:G, Sols).
solutions_liees(N, M, Sols) :-
    G =.. [N, M, V], findall(V, interpretation:G, Sols).

% les solutions attendues d'un appel lié, sous la valeur Surete de la variable
attendues_liees(N, M, Surete, Sols) :-
    inventaire(N, L),
    (   arite(N, 2) -> findall(V, member(M-V, L), Sols)
    ;   N == negation_adj, option_active(Surete), mot_d_option(M) -> Sols = [oui]
    ;   findall(oui, member(M, L), Sols)
    ).

option_active(S) :- S \== aucune, atomic_list_concat(Os, ',', S), memberchk(negations, Os).

non_mots([gone, lost, perdu, after, 'après', avec, with, mais, and, et, the, le, red, rouge, toujours, always, should,
          must, devoir, vouloir, 'present ', 'Present', pa, nott, sans_, without_, peut, 'peut être', negations, oui,
          possible, probable, ancien, traditionnel, disparus, manquants, absents, '']).

:- begin_tests(lexique_acces).

% sans option : les mêmes solutions, dans le même ordre
test(sans_option, [forall(predicat_d_acces(N, _))]) :-
    avec_surete(aucune, solutions(N, Sols)), inventaire(N, Attendu), assertion(Sols == Attendu).
% negation_adj/1 sous l'option : les quatre adjectifs, puis les quatre de l'option
test(negation_adj_sous_option) :-
    avec_surete(negations, solutions(negation_adj, Sols)),
    inventaire(negation_adj, A), inventaire(negation_adj_option, B), append(A, B, Attendu),
    assertion(Sols == Attendu).
% négatif : l'option ne touche aucune autre classe
test(option_sans_effet_ailleurs, [forall((predicat_d_acces(N, _), N \== negation_adj))]) :-
    avec_surete(negations, solutions(N, Sols)), inventaire(N, Attendu), assertion(Sols == Attendu).
% limite : un appel lié réussit exactement comme avant (une fois, la bonne valeur), pour chaque mot et chaque prédicat,
% sous des valeurs voisines de l'option
test(appel_lie_exact,
     [forall((member(S, [aucune, negations, 'nombres,negations', nombres, negation, '']), predicat_d_acces(N, _)))]) :-
    tous_les_mots(Ms), non_mots(Ns), append(Ms, Ns, Vocabulaire),
    avec_surete(S, forall(member(M, Vocabulaire),
                          ( solutions_liees(N, M, Obtenu), attendues_liees(N, M, S, Attendu),
                            assertion(Obtenu-M == Attendu-M) ))).
test(mot_d_option_sans_option) :-
    avec_surete(aucune, \+ interpretation:negation_adj(disparu)),
    avec_surete(negations, interpretation:negation_adj(disparu)),
    avec_surete(negations, \+ interpretation:negation_adj(gone)).

:- end_tests(lexique_acces).

% --- § 3 : la sortie est identique --------------------------------------------------------------------------------------

phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

% interpreter/5, sans OEDIPAMAAS_REFONTE (prototype hors du sujet, remis après)
lire(Surete, Langue, Texte, Ws, Faits) :-
    phrase_de(Texte, Ws, P),
    ( getenv('OEDIPAMAAS_REFONTE', Refonte) -> true ; Refonte = aucune ),
    setup_call_cleanup(
        unsetenv('OEDIPAMAAS_REFONTE'),
        avec_surete(Surete, once(interpretation:interpreter(Texte, Langue, description, [P], Faits))),
        ( Refonte == aucune -> true ; setenv('OEDIPAMAAS_REFONTE', Refonte) )).

% --- les phrases inventées : cas(Nom, Langue, Texte, Mots)
cas(no_dog, en, 'No dog sleeps.',
    [w('No', no, 'DET', [], 2, det), w(dog, dog, 'NOUN', [], 3, nsubj), w(sleeps, sleep, 'VERB', [], 0, root)]).
cas(sans_cadre, fr, 'Un tableau sans cadre.',
    [w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(tableau, tableau, 'NOUN', [], 0, root),
     w(sans, sans, 'ADP', [], 4, case), w(cadre, cadre, 'NOUN', [], 2, nmod)]).
cas(pas_d_epee, fr, 'L\'ange ne tient pas d\'épée.',
    [w('L\'', le, 'DET', ['Definite'='Def'], 2, det), w(ange, ange, 'NOUN', [], 4, nsubj),
     w(ne, ne, 'ADV', [], 4, advmod), w(tient, tenir, 'VERB', [], 0, root), w(pas, pas, 'ADV', [], 4, advmod),
     w('d\'', de, 'DET', [], 7, det), w('épée', 'épée', 'NOUN', [], 4, obj)]).
cas(perhaps_a_saint, en, 'Perhaps a saint.',
    [w('Perhaps', perhaps, 'ADV', [], 3, advmod), w(a, a, 'DET', ['Definite'='Ind'], 3, det),
     w(saint, saint, 'NOUN', [], 0, root)]).
cas(semble_dormir, fr, 'Il semble dormir.',
    [w('Il', il, 'PRON', [], 2, nsubj), w(semble, sembler, 'VERB', [], 0, root),
     w(dormir, dormir, 'VERB', ['VerbForm'='Inf'], 2, xcomp)]).
cas(arm_is_missing, en, 'The arm is missing.',
    [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(arm, arm, 'NOUN', [], 4, nsubj),
     w(is, be, 'AUX', [], 4, cop), w(missing, missing, 'ADJ', [], 0, root)]).
cas(bras_a_disparu, fr, 'Le bras a disparu.',
    [w('Le', le, 'DET', ['Definite'='Def'], 2, det), w(bras, bras, 'NOUN', [], 4, nsubj),
     w(a, avoir, 'AUX', [], 4, 'aux:tense'), w(disparu, 'disparaître', 'VERB', ['VerbForm'='Part', 'Tense'='Past'], 0, root)]).
cas(bras_disparu_epithete, fr, 'Un bras disparu et une main manquante.',
    [w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(bras, bras, 'NOUN', [], 0, root),
     w(disparu, disparu, 'ADJ', [], 2, amod), w(et, et, 'CCONJ', [], 6, cc),
     w(une, un, 'DET', ['Definite'='Ind'], 6, det), w(main, main, 'NOUN', [], 2, conj),
     w(manquante, manquant, 'ADJ', [], 6, amod)]).
cas(neither_nor, en, 'Neither a cat nor a dog sleeps.',
    [w('Neither', neither, 'CCONJ', [], 3, 'cc:preconj'), w(a, a, 'DET', ['Definite'='Ind'], 3, det),
     w(cat, cat, 'NOUN', [], 7, nsubj), w(nor, nor, 'CCONJ', [], 6, cc), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
     w(dog, dog, 'NOUN', [], 3, conj), w(sleeps, sleep, 'VERB', [], 0, root)]).
cas(chien_ou_chat, fr, 'Un chien ou un chat.',
    [w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(chien, chien, 'NOUN', [], 0, root), w(ou, ou, 'CCONJ', [], 5, cc),
     w(un, un, 'DET', ['Definite'='Ind'], 5, det), w(chat, chat, 'NOUN', [], 2, conj)]).
cas(lion_pas_visible, fr, 'Un lion n\'est pas visible.',
    [w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(lion, lion, 'NOUN', [], 6, nsubj),
     w('n\'', ne, 'ADV', [], 6, advmod), w(est, 'être', 'AUX', [], 6, cop), w(pas, pas, 'ADV', [], 6, advmod),
     w(visible, visible, 'ADJ', [], 0, root)]).
cas(may_hold, en, 'A monk may hold a lamp.',
    [w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(monk, monk, 'NOUN', [], 4, nsubj),
     w(may, may, 'AUX', [], 4, aux), w(hold, hold, 'VERB', ['VerbForm'='Inf'], 0, root),
     w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(lamp, lamp, 'NOUN', [], 4, obj)]).
cas(autrefois, fr, 'Autrefois un moine priait.',
    [w('Autrefois', autrefois, 'ADV', [], 4, advmod), w(un, un, 'DET', ['Definite'='Ind'], 3, det),
     w(moine, moine, 'NOUN', [], 4, nsubj), w(priait, prier, 'VERB', [], 0, root)]).
cas(terre_apparait_peut_etre, fr, 'La terre apparaît peut-être.',
    [w('La', le, 'DET', ['Definite'='Def'], 2, det), w(terre, terre, 'NOUN', [], 3, nsubj),
     w('apparaît', 'apparaître', 'VERB', [], 0, root), w('peut-être', 'peut-être', 'ADV', [], 3, advmod)]).
cas(no_inscription, en, 'No inscription explains them.',
    [w('No', no, 'DET', [], 2, det), w(inscription, inscription, 'NOUN', [], 3, nsubj),
     w(explains, explain, 'VERB', [], 0, root), w(them, they, 'PRON', [], 3, obj)]).
% les langues mêlées : la conduite actuelle consulte toutes les langues, quelle que soit celle du texte
cas(mot_anglais_texte_francais, fr, 'No dog, perhaps a cat.',
    [w('No', no, 'DET', [], 2, det), w(dog, dog, 'NOUN', [], 0, root), w(',', ',', 'PUNCT', [], 6, punct),
     w(perhaps, perhaps, 'ADV', [], 6, advmod), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
     w(cat, cat, 'NOUN', [], 2, conj)]).
cas(mot_francais_texte_anglais, en, 'Un chien sans collier ou un chat.',
    [w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(chien, chien, 'NOUN', [], 0, root),
     w(sans, sans, 'ADP', [], 4, case), w(collier, collier, 'NOUN', [], 2, nmod), w(ou, ou, 'CCONJ', [], 7, cc),
     w(un, un, 'DET', ['Definite'='Ind'], 7, det), w(chat, chat, 'NOUN', [], 2, conj)]).

% groupe nominal nié (negation_nominale), dans les deux langues, mêlées, et « never » qui n'est pas de la classe
cas(os_pas_corps, fr, 'Un os, pas un corps.', Ws) :- groupe_nominal('Un', os, pas, un, corps, Ws).
cas(bone_not_body, en, 'A bone, not a body.', Ws) :- groupe_nominal('A', bone, not, a, body, Ws).
cas(os_not_corps, fr, 'Un os, not un corps.', Ws) :- groupe_nominal('Un', os, not, un, corps, Ws).
cas(bone_pas_body, en, 'A bone, pas a body.', Ws) :- groupe_nominal('A', bone, pas, a, body, Ws).
cas(bone_never_body, en, 'A bone, never a body.', Ws) :- groupe_nominal('A', bone, never, a, body, Ws).

groupe_nominal(D1, N1, Neg, D2, N2,
    [w(D1, D1, 'DET', ['Definite'='Ind'], 2, det), w(N1, N1, 'NOUN', [], 0, root), w(',', ',', 'PUNCT', [], 6, punct),
     w(Neg, Neg, 'ADV', [], 6, advmod), w(D2, D2, 'DET', ['Definite'='Ind'], 6, det), w(N2, N2, 'NOUN', [], 2, appos)]).

% Les faits figés, calculés avec le lecteur d'avant le déplacement : attendu(Surete, Nom, Faits). Quand les faits sous
% une valeur de OEDIPAMAAS_SURETE sont ceux sans option, meme_que_sans_option(Surete, Nom) le dit.
attendu(aucune, no_dog,
    [texte('No dog sleeps.'), doc(en, description), enonciateur(e_1_2, auteur), enonciateur(v_1_3, auteur),
     modalite(e_1_2, affirme), modalite(v_1_3, affirme), polarite(e_1_2, neg), polarite(v_1_3, pos),
     portee(e_1_2, represente), portee(v_1_3, represente), entite(e_1_2, dog, pn_1_2_2),
     evenement(v_1_3, sleep, p_1_3), passage(p_1_3, 7, 13), passage(pn_1_2_2, 3, 6), role(v_1_3, agent, e_1_2)]).
attendu(aucune, sans_cadre,
    [texte('Un tableau sans cadre.'), doc(fr, description), enonciateur(e_1_2, auteur), enonciateur(e_1_4, auteur),
     modalite(e_1_2, affirme), modalite(e_1_4, affirme), polarite(e_1_2, pos), polarite(e_1_4, neg),
     portee(e_1_2, represente), portee(e_1_4, represente), entite(e_1_2, tableau, pn_1_2_2),
     entite(e_1_4, cadre, pn_1_4_4), passage(pn_1_2_2, 3, 10), passage(pn_1_4_4, 16, 21)]).
attendu(aucune, pas_d_epee,
    [texte('L\'ange ne tient pas d\'épée.'), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_7, auteur), enonciateur(v_1_4, auteur), modalite(e_1_2, affirme), modalite(e_1_7, affirme),
     modalite(v_1_4, affirme), polarite(e_1_2, pos), polarite(e_1_7, neg), polarite(v_1_4, neg),
     portee(e_1_2, represente), portee(e_1_7, represente), portee(v_1_4, represente), entite(e_1_2, ange, pn_1_2_2),
     entite(e_1_7, épée, pn_1_7_7), evenement(v_1_4, tenir, p_1_4), passage(p_1_4, 10, 15), passage(pn_1_2_2, 2, 6),
     passage(pn_1_7_7, 22, 26), role(v_1_4, agent, e_1_2), role(v_1_4, patient, e_1_7)]).
attendu(aucune, perhaps_a_saint,
    [texte('Perhaps a saint.'), doc(en, description), enonciateur(e_1_3, auteur), modalite(e_1_3, possible),
     polarite(e_1_3, pos), portee(e_1_3, represente), entite(e_1_3, saint, pn_1_3_3), passage(pn_1_3_3, 10, 15)]).
attendu(aucune, semble_dormir,
    [texte('Il semble dormir.'), doc(fr, description), enonciateur(v_1_3, auteur), modalite(v_1_3, probable),
     polarite(v_1_3, pos), portee(v_1_3, represente), evenement(v_1_3, dormir, p_1_3), passage(p_1_3, 10, 16)]).
attendu(aucune, arm_is_missing,
    [texte('The arm is missing.'), doc(en, description), enonciateur(e_1_2, auteur), modalite(e_1_2, affirme),
     polarite(e_1_2, neg), portee(e_1_2, represente), entite(e_1_2, arm, pn_1_2_2), passage(pn_1_2_2, 4, 7)]).
attendu(aucune, bras_a_disparu,
    [texte('Le bras a disparu.'), doc(fr, description), enonciateur(e_1_2, auteur), enonciateur(q_1_4, auteur),
     modalite(e_1_2, affirme), modalite(q_1_4, affirme), polarite(e_1_2, pos), polarite(q_1_4, pos),
     portee(e_1_2, represente), portee(q_1_4, represente), entite(e_1_2, bras, pn_1_2_2), passage(p_1_4, 10, 17),
     passage(pn_1_2_2, 3, 7), propriete(q_1_4, e_1_2, disparaître, p_1_4)]).
attendu(aucune, bras_disparu_epithete,
    [texte('Un bras disparu et une main manquante.'), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), enonciateur(q_1_3, auteur), enonciateur(q_1_7, auteur), modalite(e_1_2, affirme),
     modalite(e_1_6, affirme), modalite(q_1_3, affirme), modalite(q_1_7, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, pos), polarite(q_1_3, pos), polarite(q_1_7, pos), portee(e_1_2, represente),
     portee(e_1_6, represente), portee(q_1_3, represente), portee(q_1_7, represente), entite(e_1_2, bras, pn_1_2_2),
     entite(e_1_6, main, pn_1_6_6), passage(p_1_3, 8, 15), passage(p_1_7, 28, 37), passage(pn_1_2_2, 3, 7),
     passage(pn_1_6_6, 23, 27), propriete(q_1_3, e_1_2, disparu, p_1_3), propriete(q_1_7, e_1_6, manquant, p_1_7)]).
attendu(aucune, neither_nor,
    [texte('Neither a cat nor a dog sleeps.'), doc(en, description), enonciateur(e_1_3, auteur),
     enonciateur(e_1_6, auteur), enonciateur(v_1_7, auteur), modalite(e_1_3, affirme), modalite(e_1_6, affirme),
     modalite(v_1_7, affirme), polarite(e_1_3, neg), polarite(e_1_6, neg), polarite(v_1_7, pos),
     portee(e_1_3, represente), portee(e_1_6, represente), portee(v_1_7, represente), entite(e_1_3, cat, pn_1_3_3),
     entite(e_1_6, dog, pn_1_6_6), evenement(v_1_7, sleep, p_1_7), passage(p_1_7, 24, 30),
     passage(pn_1_3_3, 10, 13), passage(pn_1_6_6, 20, 23), role(v_1_7, agent, e_1_3)]).
attendu(aucune, chien_ou_chat,
    [texte('Un chien ou un chat.'), alternative(g_1_2, [e_1_2, e_1_5]), doc(fr, description),
     enonciateur(e_1_2, auteur), enonciateur(e_1_5, auteur), modalite(e_1_2, affirme), modalite(e_1_5, affirme),
     polarite(e_1_2, pos), polarite(e_1_5, pos), portee(e_1_2, represente), portee(e_1_5, represente),
     entite(e_1_2, chien, pn_1_2_2), entite(e_1_5, chat, pn_1_5_5), passage(pn_1_2_2, 3, 8),
     passage(pn_1_5_5, 15, 19)]).
attendu(aucune, lion_pas_visible,
    [texte('Un lion n\'est pas visible.'), doc(fr, description), enonciateur(e_1_2, auteur),
     modalite(e_1_2, affirme), polarite(e_1_2, neg), portee(e_1_2, represente), entite(e_1_2, lion, pn_1_2_2),
     passage(pn_1_2_2, 3, 7)]).
attendu(aucune, may_hold,
    [texte('A monk may hold a lamp.'), doc(en, description), enonciateur(e_1_2, auteur), enonciateur(e_1_6, auteur),
     enonciateur(v_1_4, auteur), modalite(e_1_2, affirme), modalite(e_1_6, possible), modalite(v_1_4, possible),
     polarite(e_1_2, pos), polarite(e_1_6, pos), polarite(v_1_4, pos), portee(e_1_2, represente),
     portee(e_1_6, represente), portee(v_1_4, represente), entite(e_1_2, monk, pn_1_2_2),
     entite(e_1_6, lamp, pn_1_6_6), evenement(v_1_4, hold, p_1_4), passage(p_1_4, 11, 15), passage(pn_1_2_2, 2, 6),
     passage(pn_1_6_6, 18, 22), role(v_1_4, agent, e_1_2), role(v_1_4, patient, e_1_6)]).
attendu(aucune, autrefois,
    [texte('Autrefois un moine priait.'), doc(fr, description), enonciateur(e_1_3, auteur),
     enonciateur(v_1_4, auteur), modalite(e_1_3, affirme), modalite(v_1_4, ancien), polarite(e_1_3, pos),
     polarite(v_1_4, pos), portee(e_1_3, represente), portee(v_1_4, represente), entite(e_1_3, moine, pn_1_3_3),
     evenement(v_1_4, prier, p_1_4), passage(p_1_4, 19, 25), passage(pn_1_3_3, 13, 18), role(v_1_4, agent, e_1_3)]).
attendu(aucune, terre_apparait_peut_etre,
    [texte('La terre apparaît peut-être.'), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(v_1_3, auteur), modalite(e_1_2, affirme), modalite(v_1_3, possible), polarite(e_1_2, pos),
     polarite(v_1_3, pos), portee(e_1_2, represente), portee(v_1_3, represente), entite(e_1_2, terre, pn_1_2_2),
     evenement(v_1_3, apparaître, p_1_3), passage(p_1_3, 9, 17), passage(pn_1_2_2, 3, 8), role(v_1_3, agent, e_1_2)]).
attendu(aucune, no_inscription,
    [texte('No inscription explains them.'), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(v_1_3, auteur), modalite(e_1_2, affirme), modalite(v_1_3, affirme), polarite(e_1_2, neg),
     polarite(v_1_3, pos), portee(e_1_2, represente), portee(v_1_3, represente),
     entite(e_1_2, inscription, pn_1_2_2), evenement(v_1_3, explain, p_1_3), passage(p_1_3, 15, 23),
     passage(pn_1_2_2, 3, 14), role(v_1_3, agent, e_1_2)]).
attendu(aucune, mot_anglais_texte_francais,
    [texte('No dog, perhaps a cat.'), doc(fr, description), enonciateur(e_1_2, auteur), enonciateur(e_1_6, auteur),
     modalite(e_1_2, affirme), modalite(e_1_6, possible), polarite(e_1_2, neg), polarite(e_1_6, pos),
     portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, dog, pn_1_2_2),
     entite(e_1_6, cat, pn_1_6_6), passage(pn_1_2_2, 3, 6), passage(pn_1_6_6, 18, 21)]).
attendu(aucune, mot_francais_texte_anglais,
    [texte('Un chien sans collier ou un chat.'), alternative(g_1_2, [e_1_2, e_1_7]), doc(en, description),
     enonciateur(e_1_2, auteur), enonciateur(e_1_4, auteur), enonciateur(e_1_7, auteur), modalite(e_1_2, affirme),
     modalite(e_1_4, affirme), modalite(e_1_7, affirme), polarite(e_1_2, pos), polarite(e_1_4, neg),
     polarite(e_1_7, pos), portee(e_1_2, represente), portee(e_1_4, represente), portee(e_1_7, represente),
     entite(e_1_2, chien, pn_1_2_2), entite(e_1_4, collier, pn_1_4_4), entite(e_1_7, chat, pn_1_7_7),
     passage(pn_1_2_2, 3, 8), passage(pn_1_4_4, 14, 21), passage(pn_1_7_7, 28, 32)]).
attendu(negations, bras_a_disparu,
    [texte('Le bras a disparu.'), doc(fr, description), enonciateur(e_1_2, auteur), enonciateur(q_1_4, auteur),
     modalite(e_1_2, affirme), modalite(q_1_4, affirme), polarite(e_1_2, neg), polarite(q_1_4, pos),
     portee(e_1_2, represente), portee(q_1_4, represente), entite(e_1_2, bras, pn_1_2_2), passage(p_1_4, 10, 17),
     passage(pn_1_2_2, 3, 7), propriete(q_1_4, e_1_2, disparaître, p_1_4)]).
attendu(negations, bras_disparu_epithete,
    [texte('Un bras disparu et une main manquante.'), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, neg),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bras, pn_1_2_2),
     entite(e_1_6, main, pn_1_6_6), passage(pn_1_2_2, 3, 7), passage(pn_1_6_6, 23, 27)]).
attendu('modalites,negations', no_dog,
    [texte('No dog sleeps.'), doc(en, description), enonciateur(e_1_2, auteur), enonciateur(v_1_3, auteur),
     modalite(e_1_2, affirme), modalite(v_1_3, non_affirme), polarite(e_1_2, neg), polarite(v_1_3, pos),
     portee(e_1_2, represente), portee(v_1_3, represente), entite(e_1_2, dog, pn_1_2_2),
     evenement(v_1_3, sleep, p_1_3), passage(p_1_3, 7, 13), passage(pn_1_2_2, 3, 6), role(v_1_3, agent, e_1_2)]).
attendu('modalites,negations', bras_a_disparu,
    [texte('Le bras a disparu.'), doc(fr, description), enonciateur(e_1_2, auteur), enonciateur(q_1_4, auteur),
     modalite(e_1_2, affirme), modalite(q_1_4, affirme), polarite(e_1_2, neg), polarite(q_1_4, pos),
     portee(e_1_2, represente), portee(q_1_4, represente), entite(e_1_2, bras, pn_1_2_2), passage(p_1_4, 10, 17),
     passage(pn_1_2_2, 3, 7), propriete(q_1_4, e_1_2, disparaître, p_1_4)]).
attendu('modalites,negations', bras_disparu_epithete,
    [texte('Un bras disparu et une main manquante.'), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, neg),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bras, pn_1_2_2),
     entite(e_1_6, main, pn_1_6_6), passage(pn_1_2_2, 3, 7), passage(pn_1_6_6, 23, 27)]).
attendu('modalites,negations', terre_apparait_peut_etre,
    [texte('La terre apparaît peut-être.'), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(v_1_3, auteur), modalite(e_1_2, possible), modalite(v_1_3, possible), polarite(e_1_2, pos),
     polarite(v_1_3, pos), portee(e_1_2, represente), portee(v_1_3, represente), entite(e_1_2, terre, pn_1_2_2),
     evenement(v_1_3, apparaître, p_1_3), passage(p_1_3, 9, 17), passage(pn_1_2_2, 3, 8), role(v_1_3, agent, e_1_2)]).
attendu('modalites,negations', no_inscription,
    [texte('No inscription explains them.'), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(v_1_3, auteur), modalite(e_1_2, affirme), modalite(v_1_3, non_affirme), polarite(e_1_2, neg),
     polarite(v_1_3, pos), portee(e_1_2, represente), portee(v_1_3, represente),
     entite(e_1_2, inscription, pn_1_2_2), evenement(v_1_3, explain, p_1_3), passage(p_1_3, 15, 23),
     passage(pn_1_2_2, 3, 14), role(v_1_3, agent, e_1_2)]).
attendu(aucune, os_pas_corps,
    [texte('Un os, pas un corps.'), coref(e_1_2, e_1_6), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, pos), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, os, pn_1_2_2),
     entite(e_1_6, corps, pn_1_6_6), passage(pn_1_2_2, 3, 5), passage(pn_1_6_6, 14, 19)]).
attendu(aucune, bone_not_body,
    [texte('A bone, not a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, pos), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 14, 18)]).
attendu(aucune, os_not_corps,
    [texte('Un os, not un corps.'), coref(e_1_2, e_1_6), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, pos), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, os, pn_1_2_2),
     entite(e_1_6, corps, pn_1_6_6), passage(pn_1_2_2, 3, 5), passage(pn_1_6_6, 14, 19)]).
attendu(aucune, bone_pas_body,
    [texte('A bone, pas a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, pos), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 14, 18)]).
attendu(aucune, bone_never_body,
    [texte('A bone, never a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, pos), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 16, 20)]).
attendu(negations, os_pas_corps,
    [texte('Un os, pas un corps.'), coref(e_1_2, e_1_6), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, os, pn_1_2_2),
     entite(e_1_6, corps, pn_1_6_6), passage(pn_1_2_2, 3, 5), passage(pn_1_6_6, 14, 19)]).
attendu(negations, bone_not_body,
    [texte('A bone, not a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 14, 18)]).
attendu(negations, os_not_corps,
    [texte('Un os, not un corps.'), coref(e_1_2, e_1_6), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, os, pn_1_2_2),
     entite(e_1_6, corps, pn_1_6_6), passage(pn_1_2_2, 3, 5), passage(pn_1_6_6, 14, 19)]).
attendu(negations, bone_pas_body,
    [texte('A bone, pas a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 14, 18)]).
attendu('modalites,negations', os_pas_corps,
    [texte('Un os, pas un corps.'), coref(e_1_2, e_1_6), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, os, pn_1_2_2),
     entite(e_1_6, corps, pn_1_6_6), passage(pn_1_2_2, 3, 5), passage(pn_1_6_6, 14, 19)]).
attendu('modalites,negations', bone_not_body,
    [texte('A bone, not a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 14, 18)]).
attendu('modalites,negations', os_not_corps,
    [texte('Un os, not un corps.'), coref(e_1_2, e_1_6), doc(fr, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, os, pn_1_2_2),
     entite(e_1_6, corps, pn_1_6_6), passage(pn_1_2_2, 3, 5), passage(pn_1_6_6, 14, 19)]).
attendu('modalites,negations', bone_pas_body,
    [texte('A bone, pas a body.'), coref(e_1_2, e_1_6), doc(en, description), enonciateur(e_1_2, auteur),
     enonciateur(e_1_6, auteur), modalite(e_1_2, affirme), modalite(e_1_6, affirme), polarite(e_1_2, pos),
     polarite(e_1_6, neg), portee(e_1_2, represente), portee(e_1_6, represente), entite(e_1_2, bone, pn_1_2_2),
     entite(e_1_6, body, pn_1_6_6), passage(pn_1_2_2, 2, 6), passage(pn_1_6_6, 14, 18)]).
meme_que_sans_option(negations, bone_never_body).
meme_que_sans_option('modalites,negations', bone_never_body).
meme_que_sans_option(negations, no_dog).
meme_que_sans_option(negations, sans_cadre).
meme_que_sans_option(negations, pas_d_epee).
meme_que_sans_option(negations, perhaps_a_saint).
meme_que_sans_option(negations, semble_dormir).
meme_que_sans_option(negations, arm_is_missing).
meme_que_sans_option(negations, neither_nor).
meme_que_sans_option(negations, chien_ou_chat).
meme_que_sans_option(negations, lion_pas_visible).
meme_que_sans_option(negations, may_hold).
meme_que_sans_option(negations, autrefois).
meme_que_sans_option(negations, terre_apparait_peut_etre).
meme_que_sans_option(negations, no_inscription).
meme_que_sans_option(negations, mot_anglais_texte_francais).
meme_que_sans_option(negations, mot_francais_texte_anglais).
meme_que_sans_option('modalites,negations', sans_cadre).
meme_que_sans_option('modalites,negations', pas_d_epee).
meme_que_sans_option('modalites,negations', perhaps_a_saint).
meme_que_sans_option('modalites,negations', semble_dormir).
meme_que_sans_option('modalites,negations', arm_is_missing).
meme_que_sans_option('modalites,negations', neither_nor).
meme_que_sans_option('modalites,negations', chien_ou_chat).
meme_que_sans_option('modalites,negations', lion_pas_visible).
meme_que_sans_option('modalites,negations', may_hold).
meme_que_sans_option('modalites,negations', autrefois).
meme_que_sans_option('modalites,negations', mot_anglais_texte_francais).
meme_que_sans_option('modalites,negations', mot_francais_texte_anglais).

reference(Surete, Nom, Faits) :-
    (   attendu(Surete, Nom, Faits) -> true ; meme_que_sans_option(Surete, Nom), attendu(aucune, Nom, Faits) ).

:- begin_tests(lexique_comportement_fige).

test(memes_faits,
     [forall((member(S, [aucune, negations, 'modalites,negations']), cas(N, _, _, _)))]) :-
    cas(N, L, T, Ws), !, lire(S, L, T, Ws, Fs), reference(S, N, Attendu), assertion(Fs == Attendu).
% les phrases ne sont pas vides de sens : la négation et la modalité y jouent bien (les références ne sont pas inertes)
test(la_negation_et_la_modalite_jouent) :-
    forall(member(N-F, [no_dog-polarite(e_1_2, neg), sans_cadre-polarite(e_1_4, neg), pas_d_epee-polarite(e_1_7, neg),
                        perhaps_a_saint-modalite(e_1_3, possible), semble_dormir-modalite(v_1_3, probable),
                        arm_is_missing-polarite(e_1_2, neg), autrefois-modalite(v_1_4, ancien),
                        neither_nor-polarite(e_1_6, neg), chien_ou_chat-alternative(g_1_2, [e_1_2, e_1_5])]),
           ( reference(aucune, N, Fs), assertion(memberchk(F, Fs)) )),
    % groupe nominal : nié par « not » ou « pas » sous l'option seulement (§ 3, negation_nominale) ; « never » non
    forall(member(N2, [os_pas_corps, bone_not_body, os_not_corps, bone_pas_body]),
           ( reference(aucune, N2, F0), reference(negations, N2, F1),
             assertion(memberchk(polarite(e_1_6, pos), F0)), assertion(memberchk(polarite(e_1_6, neg), F1)),
             assertion(memberchk(polarite(e_1_2, pos), F1)) )),
    reference(negations, bone_never_body, Nv), assertion(memberchk(polarite(e_1_6, pos), Nv)),
    % « le bras a disparu » : nié sous l'option seulement
    reference(aucune, bras_a_disparu, A), reference(negations, bras_a_disparu, B),
    assertion(memberchk(polarite(e_1_2, pos), A)), assertion(memberchk(polarite(e_1_2, neg), B)).
% les langues mêlées : la langue du texte ne restreint pas la recherche à l'étape A
test(toutes_les_langues_consultees) :-
    reference(aucune, mot_anglais_texte_francais, A), assertion(memberchk(polarite(e_1_2, neg), A)),
    assertion(memberchk(modalite(e_1_6, possible), A)),
    reference(aucune, mot_francais_texte_anglais, B), assertion(memberchk(polarite(e_1_4, neg), B)),
    assertion(memberchk(alternative(g_1_2, [e_1_2, e_1_7]), B)),
    reference(negations, os_not_corps, C), assertion(memberchk(polarite(e_1_6, neg), C)),
    reference(negations, bone_pas_body, D), assertion(memberchk(polarite(e_1_6, neg), D)).

:- end_tests(lexique_comportement_fige).

% --- la propriété : pour tout mot, dans les gabarits, la lecture suit l'inventaire ---------------------------------------
%
% Chaque gabarit met le mot X à la place où la grammaire le consulte ; l'attendu vient de l'inventaire seul. Les deux
% langues de texte sont essayées : à l'étape A, toutes les listes sont consultées (§ 3).

dans_la_classe(N, X) :- inventaire(N, L), memberchk(X, L).
adjectif_d_absence(S, X) :-
    ( dans_la_classe(negation_adj, X) -> true ; option_active(S), mot_d_option(X) ).

gabarit(det, X, Texte, [w(X, X, 'DET', [], 2, det), w(dog, dog, 'NOUN', [], 3, nsubj),
                        w(sleeps, sleep, 'VERB', [], 0, root)]) :-
    atomic_list_concat([X, ' dog sleeps.'], Texte).
gabarit(case, X, Texte, [w('A', a, 'DET', [], 2, det), w(man, man, 'NOUN', [], 0, root), w(X, X, 'ADP', [], 4, case),
                         w(dog, dog, 'NOUN', [], 2, nmod)]) :-
    atomic_list_concat(['A man ', X, ' dog.'], Texte).
gabarit(cc, X, Texte, [w('A', a, 'DET', [], 2, det), w(cat, cat, 'NOUN', [], 5, nsubj), w(X, X, 'CCONJ', [], 4, cc),
                       w(dog, dog, 'NOUN', [], 2, conj), w(sleeps, sleep, 'VERB', [], 0, root)]) :-
    atomic_list_concat(['A cat ', X, ' dog sleeps.'], Texte).
gabarit(adv, X, Texte, [w('Man', man, 'NOUN', [], 3, nsubj), w(X, X, 'ADV', [], 3, advmod),
                        w(sleeps, sleep, 'VERB', [], 0, root)]) :-
    atomic_list_concat(['Man ', X, ' sleeps.'], Texte).
gabarit(aux, X, Texte, [w('Man', man, 'NOUN', [], 3, nsubj), w(X, X, 'AUX', [], 3, aux),
                        w(sleeps, sleep, 'VERB', [], 0, root)]) :-
    atomic_list_concat(['Man ', X, ' sleeps.'], Texte).
gabarit(principal, X, Texte, [w('Man', man, 'NOUN', [], 2, nsubj), w(X, X, 'VERB', [], 0, root),
                              w(sleep, sleep, 'VERB', ['VerbForm'='Inf'], 2, xcomp)]) :-
    atomic_list_concat(['Man ', X, ' sleep.'], Texte).
gabarit(attribut, X, Texte, [w('Dog', dog, 'NOUN', [], 3, nsubj), w(is, be, 'AUX', [], 3, cop),
                             w(X, X, 'ADJ', [], 0, root)]) :-
    atomic_list_concat(['Dog is ', X, '.'], Texte).
gabarit(epithete, X, Texte, [w('A', a, 'DET', [], 3, det), w(X, X, 'ADJ', [], 3, amod), w(dog, dog, 'NOUN', [], 0, root)]) :-
    atomic_list_concat(['A ', X, ' dog.'], Texte).
gabarit(presence_niee, X, Texte, [w('Dog', dog, 'NOUN', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop),
                                  w(not, not, 'PART', [], 4, advmod), w(X, X, 'ADJ', [], 0, root)]) :-
    atomic_list_concat(['Dog is not ', X, '.'], Texte).

% groupe nominal nié (negation_nominale) : « A bone, X a body. »
gabarit(nominal, X, Texte, [w('A', a, 'DET', [], 2, det), w(bone, bone, 'NOUN', [], 0, root),
                            w(',', ',', 'PUNCT', [], 6, punct), w(X, X, 'ADV', [], 6, advmod),
                            w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(body, body, 'NOUN', [], 2, appos)]) :-
    atomic_list_concat(['A bone, ', X, ' a body.'], Texte).

nom_de_gabarit(G) :- member(G, [det, case, cc, adv, aux, principal, attribut, epithete, presence_niee, nominal]).

% verifier(+Gabarit, +Mot, +Surete, +Faits)
verifier(det, X, _, Fs) :-
    ( dans_la_classe(negation_det, X) -> P = neg ; P = pos ), memberchk(polarite(e_1_2, P), Fs).
verifier(case, X, _, Fs) :-
    (   dans_la_classe(negation_case, X)
    ->  memberchk(polarite(e_1_4, neg), Fs), \+ memberchk(relation(_, _, _, _, _), Fs)
    ;   memberchk(polarite(e_1_4, pos), Fs), memberchk(relation(r_1_4, e_1_2, X, e_1_4, _), Fs)
    ).
verifier(cc, X, _, Fs) :-
    ( dans_la_classe(negation_cc, X) -> P = neg ; P = pos ), memberchk(polarite(e_1_4, P), Fs),
    (   dans_la_classe(alternative_cc, X) -> memberchk(alternative(g_1_2, [e_1_2, e_1_4]), Fs)
    ;   \+ memberchk(alternative(_, _), Fs)
    ).
verifier(adv, X, _, Fs) :-
    ( dans_la_classe(negation_adv, X) -> P = neg ; P = pos ), memberchk(polarite(v_1_3, P), Fs),
    inventaire(modal_adv, L), ( memberchk(X-M, L) -> true ; M = affirme ), memberchk(modalite(v_1_3, M), Fs).
verifier(aux, X, _, Fs) :-
    inventaire(modal_verbe, L), ( memberchk(X-M, L) -> true ; M = affirme ), memberchk(modalite(v_1_3, M), Fs),
    memberchk(polarite(v_1_3, pos), Fs).
verifier(principal, X, _, Fs) :-
    inventaire(modal_verbe, L),
    (   memberchk(X-M, L)
    ->  \+ memberchk(evenement(v_1_2, _, _), Fs), memberchk(modalite(v_1_3, M), Fs)
    ;   memberchk(evenement(v_1_2, X, _), Fs), memberchk(modalite(v_1_3, affirme), Fs)
    ).
verifier(attribut, X, S, Fs) :-
    ( adjectif_d_absence(S, X) -> P = neg ; P = pos ), memberchk(polarite(e_1_1, P), Fs),
    (   ( adjectif_d_absence(S, X) ; dans_la_classe(presence, X) )
    ->  \+ memberchk(propriete(_, _, _, _), Fs)
    ;   memberchk(propriete(q_1_3, e_1_1, X, _), Fs)
    ).
verifier(epithete, X, S, Fs) :-
    ( adjectif_d_absence(S, X) -> P = neg ; P = pos ), memberchk(polarite(e_1_3, P), Fs),
    (   adjectif_d_absence(S, X) -> \+ memberchk(propriete(_, _, _, _), Fs)
    ;   memberchk(propriete(q_1_2, e_1_3, X, _), Fs)
    ).
verifier(nominal, X, S, Fs) :-
    ( option_active(S), dans_la_classe(negation_nominale, X) -> P = neg ; P = pos ),
    inventaire(modal_adv, L), ( memberchk(X-M, L) -> true ; M = affirme ),
    memberchk(polarite(e_1_2, pos), Fs), memberchk(polarite(e_1_6, P), Fs), memberchk(modalite(e_1_6, M), Fs).
verifier(presence_niee, X, S, Fs) :-
    ( ( dans_la_classe(presence, X) ; adjectif_d_absence(S, X) ) -> P = neg ; P = pos ),
    memberchk(polarite(e_1_1, P), Fs).

vocabulaire(V) :-
    tous_les_mots(Ms),
    subtract([gone, lost, perdu, avec, with, mais, but, and, et, le, red, rouge, toujours, always, should, must, devoir,
              vouloir, pa, nott, sansa, neithe, disparus, absents, peut, dormir], Ms, Autres),
    append(Ms, Autres, V).

% la lecture d'un essai suit-elle l'inventaire ? sinon, l'essai entier est rendu
essai(S, Langue, G, X) :-
    once(gabarit(G, X, Texte, Ws)),
    lire(S, Langue, Texte, Ws, Fs),
    (   verifier(G, X, S, Fs) -> true ; assertion(essai_conforme(S, Langue, G, X) == vrai) ).

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_LEXIQUE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 7 ).

% une phrase à trois mots tirés : « D dog A M sleeps. » ; déterminant, adverbe et auxiliaire indépendants
essai_compose(Graine, N) :-
    set_random(seed(Graine)),
    vocabulaire(V),
    format(user_error, "~n[lexique] graine ~w, ~w phrases composées~n", [Graine, N]),
    forall(between(1, N, I), essai_compose_(Graine, I, V)).
essai_compose_(Graine, I, V) :-
    mot_tire(negation_det, V, D), mot_tire(adverbes, V, A), mot_tire(modal_verbe, V, M),
    random_member(Langue, [fr, en]), random_member(S, [aucune, negations]),
    atomic_list_concat([D, ' dog ', A, ' ', M, ' sleeps.'], Texte),
    lire(S, Langue, Texte,
         [w(D, D, 'DET', [], 2, det), w(dog, dog, 'NOUN', [], 5, nsubj), w(A, A, 'ADV', [], 5, advmod),
          w(M, M, 'AUX', [], 5, aux), w(sleeps, sleep, 'VERB', [], 0, root)], Fs),
    ( dans_la_classe(negation_det, D) -> PD = neg ; PD = pos ),
    ( dans_la_classe(negation_adv, A) -> PV = neg ; PV = pos ),
    inventaire(modal_adv, LA), inventaire(modal_verbe, LV),
    findall(Mo, ( memberchk(A-Mo, LA) ; memberchk(M-Mo, LV) ), Mos0),
    ( Mos0 == [] -> Mos = [affirme] ; Mos = Mos0 ),
    (   memberchk(polarite(e_1_2, PD), Fs), memberchk(polarite(v_1_5, PV), Fs),
        memberchk(modalite(v_1_5, Obtenu), Fs), memberchk(Obtenu, Mos)
    ->  true
    ;   assertion(essai_compose(graine(Graine), essai(I), Texte, Langue, S) == conforme)
    ).

% groupes nominaux : mot, langue du texte et valeur de la variable tirés (la négation n'agit que sous `negations`)
essai_nominal(Graine, N) :-
    set_random(seed(Graine)),
    vocabulaire(V),
    format(user_error, "~n[lexique] graine ~w, ~w groupes nominaux~n", [Graine, N]),
    forall(between(1, N, I), essai_nominal_(Graine, I, V)).
essai_nominal_(Graine, I, V) :-
    mot_tire(nominaux, V, X),
    random_member(Langue, [fr, en]),
    random_member(S, [aucune, negations, 'nombres,negations', nombres, negation, '']),
    once(gabarit(nominal, X, Texte, Ws)),
    lire(S, Langue, Texte, Ws, Fs),
    (   verifier(nominal, X, S, Fs) -> true
    ;   assertion(essai_nominal(graine(Graine), essai(I), Texte, Langue, S) == conforme)
    ).

% un mot : une fois sur deux de la classe visée, sinon de tout le vocabulaire
mot_tire(Classe, V, X) :-
    (   maybe
    ->  classe_visee(Classe, L), random_member(X, L)
    ;   random_member(X, V)
    ).
classe_visee(adverbes, L) :- !, inventaire(negation_adv, A), inventaire(modal_adv, B), pairs_keys(B, C), append(A, C, L).
classe_visee(modal_verbe, L) :- !, inventaire(modal_verbe, B), pairs_keys(B, L).
classe_visee(nominaux, L) :- !, inventaire(negation_nominale, A), append(A, [never, jamais, nullement, point, plus], L).
classe_visee(C, L) :- inventaire(C, L).

:- begin_tests(lexique_comportement_general).

% exhaustif : chaque mot de l'inventaire et quelques mots étrangers, à chaque place, dans les deux langues de texte
test(chaque_mot_a_chaque_place, [forall(nom_de_gabarit(G))]) :-
    vocabulaire(V),
    forall(( member(X, V), member(Langue, [fr, en]) ), essai(aucune, Langue, G, X)).
test(chaque_mot_sous_l_option, [forall(member(G, [attribut, epithete, presence_niee, det, adv, nominal]))]) :-
    vocabulaire(V), forall(( member(X, V), member(Langue, [fr, en]) ), essai(negations, Langue, G, X)).
test(phrases_composees_graine_fixee) :- essai_compose(20261226, 300).
test(phrases_composees_graine_variable) :- graine_variable(G), essai_compose(G, 300).
test(groupes_nominaux_graine_fixee) :- essai_nominal(20261226, 200).
test(groupes_nominaux_graine_variable) :- graine_variable(G), essai_nominal(G, 200).

:- end_tests(lexique_comportement_general).

% --- 1.2 (§ 3) : la classe ouverte `existence` ---------------------------------------------------------------------------

% les entrées de la classe, telles quelles
entrees_d_existence(Es) :-
    ressource_presente,
    findall(e(L, M, V, P), lecture_lexique:entree_lexicale(L, existence, M, V, P), Es0), msort(Es0, Es).

:- begin_tests(lexique_existence).

% positif : exactement `exister` (fr) et `exist` (en), valeur oui, même provenance que les autres entrées déplacées
test(les_deux_entrees_exactement) :-
    entrees_d_existence(Es),
    assertion(Es == [e(en, exist, oui, declaration(lecteur_historique)),
                     e(fr, exister, oui, declaration(lecteur_historique))]).
% négatif : ni l'autre langue, ni une forme voisine, ni une classe grammaticale du même nom
test(rien_d_autre) :-
    ressource_presente,
    forall(member(L-M, [en-exister, fr-exist, fr-existe, en-exists, en-'Exist', fr-'Exister', fr-existence, en-existed,
                        fr-'préexister', en-coexist, fr-subsister, en-live, fr-'être', en-be]),
           assertion(\+ lecture_lexique:entree_lexicale(L, existence, M, _, _))),
    assertion(\+ lecture_lexique:classe_grammaticale(_, existence, _)),
    assertion(\+ lecture_lexique:mot_grammatical(_, existence, _)).
% § 3 : « il n'est pas versé dans presence »
test(hors_de_presence_dans_la_ressource) :-
    ressource_presente,
    forall(member(M, [exister, exist]), assertion(\+ lecture_lexique:entree_lexicale(_, presence, M, _, _))).
% limite : un appel à variable libre énumère les deux entrées, chaque mot une seule fois, dans une seule classe
test(une_entree_par_mot) :-
    ressource_presente,
    forall(member(M, [exister, exist]),
           ( findall(C-L, lecture_lexique:entree_lexicale(L, C, M, _, _), S), assertion(M-S = M-[existence-_]) )).
% négatif : l'accès presence/1 ne les rend pas, avec ou sans option
test(presence_ne_les_rend_pas, [forall(member(S, [aucune, negations, modalites, 'modalites,negations']))]) :-
    avec_surete(S, forall(member(M, [exister, exist]), assertion(\+ interpretation:presence(M)))).

% interpretation.pl ne contient plus ces deux mots (ni en liste, ni ailleurs dans ses clauses)
test(le_lecteur_ne_les_contient_plus) :-
    clauses_du_lecteur(Cs), mots_dans(Cs, [exister, exist], Restants), assertion(Restants == []).

:- end_tests(lexique_existence).

% --- 1.2 : le comportement, à sortie identique ----------------------------------------------------------------------------
%
% Étape A : le déplacement ne change aucune sortie. Deux faits de la spécification le fixent : les mots d'existence vont
% avec presence dans la règle de l'existence modalisée (docs/mesures/SURETE_LECTEUR.md, X3 : « le sujet d'un verbe de
% présence modalisé prend sa modalité » ; option modalites), et les autres appelants de presence/1 ne les voient pas.

% « La terre X peut-être. » (adverbe) ; « Earth may X. » (auxiliaire)
modalise_par(adverbe(Adv), X, Texte,
             [w('La', le, 'DET', ['Definite'='Def'], 2, det), w(terre, terre, 'NOUN', [], 3, nsubj),
              w(X, X, 'VERB', [], 0, root), w(Adv, Adv, 'ADV', [], 3, advmod)]) :-
    atomic_list_concat(['La terre ', X, ' ', Adv, '.'], Texte).
modalise_par(auxiliaire(Aux), X, Texte,
             [w('Earth', earth, 'NOUN', [], 3, nsubj), w(Aux, Aux, 'AUX', [], 3, aux), w(X, X, 'VERB', [], 0, root)]) :-
    atomic_list_concat(['Earth ', Aux, ' ', X, '.'], Texte).

marque(adverbe(A), M) :- inventaire(modal_adv, L), member(A-M, L).
marque(auxiliaire(A), M) :- inventaire(modal_verbe, L), member(A-M, L).

sujet_de(adverbe(_), e_1_2).
sujet_de(auxiliaire(_), e_1_1).

existant(X) :- ( dans_la_classe(presence, X) -> true ; dans_la_classe(existence, X) ).

% la modalité attendue du sujet
modalite_du_sujet(S, X, Marque, M) :-
    (   S \== aucune, atomic_list_concat(Os, ',', S), memberchk(modalites, Os), existant(X) -> marque(Marque, M0), !, M = M0
    ;   M = affirme
    ).

essai_modalise(S, Langue, Marque, X, Etiquette) :-
    once(modalise_par(Marque, X, Texte, Ws)),
    lire(S, Langue, Texte, Ws, Fs),
    modalite_du_sujet(S, X, Marque, M), sujet_de(Marque, E),
    (   memberchk(modalite(E, M), Fs) -> true
    ;   findall(Mo, member(modalite(E, Mo), Fs), Obtenu),
        assertion(essai_modalise(Etiquette, Texte, Langue, S, attendu(M), obtenu(Obtenu)) == conforme)
    ).

% « Dog is not X » ne se construit pas pour un verbe : « Dog not X. » et « Man not X a dog. », la négation sur le verbe
niee(intransitif, X, Texte, e_1_1,
     [w('Dog', dog, 'NOUN', [], 3, nsubj), w(not, not, 'PART', [], 3, advmod), w(X, X, 'VERB', [], 0, root)]) :-
    atomic_list_concat(['Dog not ', X, '.'], Texte).
niee(objet, X, Texte, e_1_5,
     [w('Man', man, 'NOUN', [], 3, nsubj), w(not, not, 'PART', [], 3, advmod), w(X, X, 'VERB', [], 0, root),
      w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(dog, dog, 'NOUN', [], 3, obj)]) :-
    atomic_list_concat(['Man not ', X, ' a dog.'], Texte).

non_existants([dormir, marcher, existe, exists, existed, coexist, live, be, 'préexister']).

vocabulaire_modalise(V) :-
    inventaire(presence, P), inventaire(existence, E), non_existants(N), append([P, E, N], V).

marques(Ms) :-
    inventaire(modal_adv, A), inventaire(modal_verbe, B),
    findall(adverbe(W), member(W-_, A), As), findall(auxiliaire(W), member(W-_, B), Bs), append(As, Bs, Ms).

essais_d_existence(Graine, N) :-
    set_random(seed(Graine)),
    vocabulaire_modalise(V), marques(Ms), inventaire(existence, Ex), non_existants(Non),
    format(user_error, "~n[existence] graine ~w, ~w phrases modalisées~n", [Graine, N]),
    forall(between(1, N, I),
           ( random_member(Groupe, [Ex, Non, V]), random_member(X, Groupe), random_member(Marque, Ms),
             random_member(Langue, [fr, en]), random_member(S, [aucune, modalites, negations, 'modalites,negations']),
             essai_modalise(S, Langue, Marque, X, graine(Graine)-essai(I)) )).

:- begin_tests(lexique_existence_comportement).

% positif : le sujet d'un verbe d'existence modalisé prend la modalité, sous l'option modalites
test(existence_modalisee,
     [forall((member(X, [exister, exist]), member(Langue, [fr, en]),
              member(Marque, [adverbe('peut-être'), adverbe(probably), adverbe(jadis), auxiliaire(may)])))]) :-
    essai_modalise(modalites, Langue, Marque, X, positif).
% négatif : sans l'option, rien ; avec elle, un verbe hors des deux classes ne transmet rien
test(existence_sans_l_option,
     [forall((member(X, [exister, exist]), member(S, [aucune, negations])))]) :-
    essai_modalise(S, fr, adverbe('peut-être'), X, sans_option).
test(verbe_hors_classes, [forall((non_existants(N), member(X, N)))]) :-
    essai_modalise(modalites, fr, adverbe('peut-être'), X, hors_classes),
    essai_modalise(modalites, en, auxiliaire(may), X, hors_classes).
% limite : un verbe d'existence non modalisé reste affirmé sous l'option
test(existence_non_modalisee, [forall(member(X, [exister, exist]))]) :-
    lire(modalites, fr, 'La terre tourne.',
         [w('La', le, 'DET', ['Definite'='Def'], 2, det), w(terre, terre, 'NOUN', [], 3, nsubj),
          w(tourne, X, 'VERB', [], 0, root)], Fs),
    assertion(memberchk(modalite(e_1_2, affirme), Fs)).
% § 3 : les autres appelants de presence/1 ne changent pas : nier un verbe d'existence ne nie ni son sujet ni son objet
% (témoin : un verbe de présence les nie)
test(presence_niee_inchangee,
     [forall((member(Forme, [intransitif, objet]), member(S, [aucune, 'modalites,negations']),
              member(X-P, [appear-neg, show-neg, exister-pos, exist-pos, dormir-pos])))]) :-
    niee(Forme, X, Texte, E, Ws), lire(S, en, Texte, Ws, Fs),
    assertion(memberchk(polarite(E, P), Fs)).

% propriété générale : la modalité du sujet suit l'inventaire (presence ou existence), l'option et la marque
test(exhaustif_toutes_les_marques) :-
    vocabulaire_modalise(V), marques(Ms),
    forall(( member(X, V), member(Marque, Ms) ), essai_modalise(modalites, fr, Marque, X, exhaustif)).
test(phrases_tirees_graine_fixee) :- essais_d_existence(20261226, 300).
test(phrases_tirees_graine_variable) :- graine_variable(G), essais_d_existence(G, 300).

:- end_tests(lexique_existence_comportement).
