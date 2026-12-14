/*  La correction de l'analyse (analyse_corrigee.pl) sur les vrais libellés d'Iconclass : demande la base compilée
    (OEDIPAMAAS_BASE : wordnet.qlf et libelles_lus.qlf) ; sinon sauté. Ce que les tests gardent : le domaine de la règle est
    fermé (les noms en -ing qui sont de vrais noms ne changent jamais), la correction est déterministe et idempotente, elle ne
    touche que les mots qu'elle trace, et ses comptes sur les libellés anglais (base du 24/11 : 81 394 compilations) sont ceux de
    la mesure de la tâche (PLAN.md, RAPPORT.md du brouillon F1).  */
:- use_module('../../oedipamaas/socle/analyse_corrigee').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(aggregate)).
:- encoding(utf8).

configure :-
    getenv('OEDIPAMAAS_BASE', B),
    atom_concat(B, '/wordnet.qlf', W), atom_concat(B, '/libelles_lus.qlf', L),
    exists_file(W), exists_file(L).

charger :-
    (   current_predicate(libelles_lus:partie/7) -> true
    ;   getenv('OEDIPAMAAS_BASE', B),
        atom_concat(B, '/wordnet.qlf', W), atom_concat(B, '/libelles_lus.qlf', L),
        load_files(W, []), load_files(L, [])
    ).

% toutes les analyses anglaises : N-R-Ph0
analyses(Xs) :- charger, findall(N-R-Ph, libelles_lus:partie(N, en, R, _, _, _, Ph), Xs).

% les mots VERB qu'une correction a produits, par leur trace
verbe_trace(mot(_, _, _, 'VERB', Tr, _, _, _, _), T) :- ( memberchk('Reecrit'=gerondif, Tr), T = f1 ; memberchk('LemmeOrigine'=_, Tr), T = s2 ).
% un gérondif que la règle a écarté (le nom pourrait être le patient) garde sa catégorie NOUN et porte la trace
abstention(mot(_, _, _, _, Tr, _, _, _, _), X) :- memberchk('NonReecrit'=X, Tr).
tracee(M) :- ( verbe_trace(M, _) ; abstention(M, _) ), !.

:- begin_tests(libelles, [condition(configure)]).

% la correction est déterministe : deux passes donnent le même résultat
test(deterministe) :-
    analyses(Xs),
    forall(member(_-_-Ph, Xs),
           ( analyse_corrigee:corriger_analyse(en, Ph, P1), analyse_corrigee:corriger_analyse(en, Ph, P2), P1 == P2 )).

% idempotente : un mot réécrit n'est pas réécrit une seconde fois
test(idempotente) :-
    analyses(Xs),
    forall(member(_-_-Ph, Xs),
           ( analyse_corrigee:corriger_analyse(en, Ph, P1), analyse_corrigee:corriger_analyse(en, P1, P2), P1 == P2 )).

% le français n'est jamais touché
test(francais_inchange) :-
    charger,
    forall(( libelles_lus:partie(_, fr, _, _, _, _, Ph), Ph \== [] ), analyse_corrigee:corriger_analyse(fr, Ph, Ph)).

% une analyse change seulement si elle porte une trace : pas de correction silencieuse
test(chaque_changement_est_trace) :-
    analyses(Xs),
    forall(( member(_-_-Ph, Xs), analyse_corrigee:corriger_analyse(en, Ph, P1), P1 \== Ph ),
           ( member(phrase(Ms), P1), member(M, Ms), tracee(M) -> true )).

% les mots de l'analyse corrigée sont les mêmes (formes et positions) : seuls l'étiquette, le lemme, la tête et la relation changent
test(les_formes_ne_changent_pas) :-
    analyses(Xs),
    forall(( member(_-_-Ph, Xs), analyse_corrigee:corriger_analyse(en, Ph, P1) ),
           ( findall(F-D, ( member(phrase(Ms), Ph), member(mot(_, F, _, _, _, _, _, D, _), Ms) ), A),
             findall(F-D, ( member(phrase(Ms), P1), member(mot(_, F, _, _, _, _, _, D, _), Ms) ), A) )).

% le domaine est fermé : un vrai nom en -ing (painting, building, wedding, clothing, drawing, carving, offering de WordNet…)
% reste NOUN, quel que soit son entourage dans les libellés
test(les_vrais_noms_en_ing_restent_des_noms) :-
    analyses(Xs),
    forall(( member(_-_-Ph, Xs), analyse_corrigee:corriger_analyse(en, Ph, P1),
             member(phrase(Ms), P1), member(mot(_, F, _, 'VERB', Tr, _, _, _, _), Ms), memberchk('Reecrit'=gerondif, Tr) ),
           \+ memberchk(F, [painting, building, wedding, clothing, drawing, carving, king, ring, spring, evening, dropping])).

% « painting », « building » : étiquetés NOUN dans le libellé, ils le restent, avec ou sans modificateur nominal
test(painting_reste_nom) :-
    analyses(Xs),
    aggregate_all(count, ( member(_-_-Ph, Xs), member(phrase(Ms), Ph), member(mot(_, F, _, 'NOUN', _, _, _, _, _), Ms),
                           memberchk(F, [painting, building, paintings, buildings]) ), N),
    N > 0,
    forall(( member(_-_-Ph, Xs), analyse_corrigee:corriger_analyse(en, Ph, P1),
             member(phrase(Ms0), Ph), member(mot(I, F, _, 'NOUN', _, _, _, _, _), Ms0), memberchk(F, [painting, building, paintings, buildings]),
             member(phrase(Ms1), P1), memberchk(mot(I, F, _, C1, _, _, _, _, _), Ms1) ),
           C1 == 'NOUN').

% les libellés nommés par la tâche
% (C2 b : « preaching » sans dépendant, et la base n'a pas les cadres verbaux de WordNet : le nom pourrait être le patient, la règle
% s'abstient et le dit)
test(john_the_baptist_preaching) :-
    charger, once(libelles_lus:partie('73C11', en, 1, _, 'John the Baptist preaching', _, Ph)),
    analyse_corrigee:corriger_analyse(en, Ph, P1),
    once(( member(phrase(Ms), P1), member(mot(_, preaching, _, 'NOUN', Tr, _, _, _, _), Ms), memberchk('NonReecrit'=patient_possible, Tr) )),
    \+ ( member(phrase(Ms), P1), member(mot(_, preaching, _, 'VERB', _, _, _, _, _), Ms) ).
test(salome_dancing) :-
    charger, once(libelles_lus:partie('73C133', en, 1, _, _, _, Ph)),
    analyse_corrigee:corriger_analyse(en, Ph, P1),
    once(( member(phrase(Ms), P1), member(mot(_, dancing, dance, 'VERB', _, _, acl, _, _), Ms) )).

% les comptes : mots réécrits dans les libellés anglais (F1 : gérondifs ; S2 : lemmes), et gérondifs écartés (patient possible), sur la
% base sans cadres verbaux de WordNet (la comparaison des contributions, C1, est dans requetes_iconclass:analyse_corrigee/4)
test(comptes_f1_s2) :-
    analyses(Xs),
    findall(T, ( member(_-_-Ph, Xs), analyse_corrigee:corriger_analyse(en, Ph, P1), P1 \== Ph,
                 member(phrase(Ms), P1), member(M, Ms), ( verbe_trace(M, T) ; abstention(M, patient_possible), T = patient_possible ) ), Ts),
    aggregate_all(count, member(f1, Ts), F1), aggregate_all(count, member(s2, Ts), S2),
    aggregate_all(count, member(patient_possible, Ts), Pp),
    assertion(F1 =:= 186), assertion(S2 =:= 705), assertion(Pp =:= 268).

:- end_tests(libelles).
