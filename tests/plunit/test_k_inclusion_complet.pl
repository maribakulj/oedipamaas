:- encoding(utf8).
/*  Tests de la règle de passage hyperonymie -> inclusion en mode `complet` (décision de l'orchestrateur du 07/12 ; docs/NOYAU_0_4.md, § 1.2 et § 3.3).

    Attendus (la spécification de la décision, non les sorties du code) :
    - en `complet`, l'inclusion est compilée quand la relation d'hyperonymie ET la règle ne sont pas rejetées ; son fondement est la conjonction des deux statuts :
      `attestee` si les deux sont attestées (et non contestées) ; `connaissance_contestee` si l'une est contestée ; `connaissance_non_attestee` sinon ;
      aucun fait si l'une est rejetée ; la provenance cite la relation et, quand elle est une source d'incertitude, la règle ;
    - en `attestees_seules` rien ne change : seules les inclusions dont la relation et la règle sont attestées ;
    - une inclusion hypothétique n'est jamais un pas certain (fondement attestee/postulat seulement) ; INV-K2 et INV-K1 tiennent ;
    - le domaine de la règle ne change pas (une instance, une hiérarchie documentaire, un verbe : aucune inclusion).

    Le compilateur est appelé sur des termes de k.pl écrits à la main (compiler:compiler/3), et le validateur (valider/3) sur le résultat. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module('../../oedipamaas/k/compiler', []).
:- use_module('../../oedipamaas/k/valider', []).

regle('regle:hyperonymie_vers_inclusion_0_1').

prov(L, I, prov('f:wordnet30:data.noun', ligne(L), I)).

% Termes : deux hyperonymies nominales (c1 < c2 < c3), une instance (c4 -> c2) qui n'est pas une hyperonymie, un concept verbal (c5) relié à c2.
% Statuts : [R12, R23, Regle] au format Statut/Etat
termes(Statuts, Termes) :-
    Statuts = [S12, S23, SR],
    regle(RId),
    Rels = [r12-['wn30:1-n', 'wn30:2-n'], r23-['wn30:2-n', 'wn30:3-n'], r52-['wn30:5-v', 'wn30:2-n']],
    findall(relation(Rel, hyperonymie, Args, lecture, ressource_externe, P), ( member(Rel-Args, Rels), prov(1, Rel, P) ), Rs),
    Q = [qualification(r12, S12, _, [], []), qualification(r23, S23, _, [], []), qualification(r52, proposee, normal, [], []), qualification(RId, SR, _, [], [])],
    maplist(etat, Q),
    findall(concept(C, wordnet30, '3.0', prov('f:wordnet30:data.noun', ligne(1), C), [categorie-Cat]),
            member(C-Cat, ['wn30:1-n'-n, 'wn30:2-n'-n, 'wn30:3-n'-n, 'wn30:5-v'-v]), Cs),
    Termes = [ressource(wordnet30, '3.0', 'licence', wordnet, 'source', '2026-12-07'),
              regle_passage(RId, '0.1', 'enonce', 'justification', hyperonymie, inclusion, [contre_exemple])
              | Tous],
    append([Rs, Q, Cs], Tous).

% un statut écrit `attestee`, `proposee`, `rejetee` : état normal ; `contestee` : statut attestee, état contesté
etat(qualification(_, S, E, _, _)) :- ( S == contestee -> true ; E = normal ).
normalise(Termes0, Termes) :- maplist(normalise_q, Termes0, Termes).
normalise_q(qualification(R, contestee, E, J, P), qualification(R, attestee, contestee, J, P)) :- !, E = contestee.
normalise_q(T, T).

cfg(Mode, [k_nomme(k_essai, [wordnet30], [attestee], [], iconographie_fr, Mode), config(pivot, wordnet30), config(perimetre_restreint, false)]).

compile(Mode, Statuts, Compile, Termes) :-
    termes(Statuts, T0), normalise(T0, Termes), cfg(Mode, Cfg),
    compiler:compiler(Cfg, Termes, Compile).

fondement_de(Compile, A, B, F) :- findall(F0, member(fondement_k(inclus(A, B), F0), Compile), [F]).
inclusions(Compile, Ps) :- findall(A-B, member(inclusion_k(A, B, _, _, _), Compile), Ps0), sort(Ps0, Ps).

:- begin_tests(k_inclusion_complet).

% les quatre cas de la conjonction, sur le pas c1 -> c2 (la règle varie, la relation r12 varie)
test(attestee_et_attestee_donne_attestee) :-
    compile(complet, [attestee, attestee, attestee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F), F = attestee(prov_k(Items, _)),
    Items == [rel(r12)].
test(relation_attestee_et_regle_proposee_donne_non_attestee_et_cite_la_regle) :-
    compile(complet, [attestee, attestee, proposee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F),
    F = hypothese(connaissance_non_attestee, prov_k(Items, []), conditions(toutes, iconographie_fr)),
    regle(R), Items == [regle(R), rel(r12)].
test(relation_proposee_et_regle_attestee_donne_non_attestee_sans_citer_la_regle_attestee) :-
    compile(complet, [proposee, attestee, attestee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F),
    F = hypothese(connaissance_non_attestee, prov_k([rel(r12)], []), conditions(toutes, iconographie_fr)).
test(relation_proposee_et_regle_proposee_donne_non_attestee) :-
    compile(complet, [proposee, proposee, proposee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F),
    F = hypothese(connaissance_non_attestee, prov_k(Items, []), _), regle(R), Items == [regle(R), rel(r12)].
test(une_regle_contestee_donne_contestee_meme_si_la_relation_est_attestee) :-
    compile(complet, [attestee, attestee, contestee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F),
    F = hypothese(connaissance_contestee, prov_k(Items, _), conditions(toutes, iconographie_fr)),
    regle(R), memberchk(regle(R), Items), memberchk(rel(r12), Items).
test(une_relation_contestee_donne_contestee_meme_si_la_regle_est_attestee) :-
    compile(complet, [contestee, attestee, attestee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F),
    F = hypothese(connaissance_contestee, _, _).
test(une_regle_contestee_l_emporte_sur_une_relation_proposee) :-
    compile(complet, [proposee, attestee, contestee], C, _),
    fondement_de(C, 'wn30:1-n', 'wn30:2-n', F), F = hypothese(connaissance_contestee, _, _).
test(une_regle_rejetee_ne_donne_aucune_inclusion_en_complet) :-
    compile(complet, [attestee, attestee, rejetee], C, _),
    inclusions(C, []), \+ member(fondement_k(inclus(_, _), _), C).
test(une_relation_rejetee_ne_donne_pas_de_fait_les_autres_restent) :-
    compile(complet, [rejetee, proposee, proposee], C, _),
    inclusions(C, Ps), Ps == ['wn30:2-n'-'wn30:3-n'].

test(chaque_inclusion_visible_a_un_fondement_et_un_seul_et_inclus_vaut_sous_pour_le_validateur) :-
    compile(complet, [proposee, attestee, proposee], C, T),
    inclusions(C, Ps), Ps \== [],
    forall(member(A-B, Ps), findall(F, member(fondement_k(inclus(A, B), F), C), [_])),
    cfg(complet, [Nomme|_]),
    append([[Nomme], T, C], Tous), valider_sans_violation(Tous).

% le domaine de la règle ne change pas : le verbe c5 relié à c2 n'est jamais une inclusion
test(le_domaine_de_la_regle_est_inchange_un_verbe_ne_passe_pas) :-
    compile(complet, [proposee, proposee, proposee], C, _),
    inclusions(C, Ps), \+ member('wn30:5-v'-_, Ps), \+ member(_-'wn30:5-v', Ps),
    sort(Ps, ['wn30:1-n'-'wn30:2-n', 'wn30:2-n'-'wn30:3-n']).

% attestees_seules : rien ne change
test(attestees_seules_garde_seulement_les_inclusions_dont_la_relation_et_la_regle_sont_attestees) :-
    compile(attestees_seules, [attestee, proposee, attestee], C, _),
    inclusions(C, Ps), Ps == ['wn30:1-n'-'wn30:2-n'],
    findall(F, member(fondement_k(inclus(_, _), F), C), [attestee(_)]).
test(attestees_seules_avec_une_regle_non_attestee_n_a_aucune_inclusion_ni_hypothese) :-
    compile(attestees_seules, [attestee, attestee, proposee], C, _),
    inclusions(C, []), \+ member(fondement_k(inclus(_, _), hypothese(_, _, _)), C).
test(attestees_seules_avec_une_regle_contestee_n_a_aucune_inclusion) :-
    compile(attestees_seules, [attestee, attestee, contestee], C, _),
    inclusions(C, []).

% une inclusion hypothétique (ici le pas c1 -> c2) n'est jamais un pas certain : le fondement qui la porte n'est ni attestee/1 ni postulat/2
% (le noyau lit le fondement : certain/2 de satisfaction_reference.pl et du vérificateur ; INV-X1 et le § 3.3 n'en sont pas affaiblis)
test(une_inclusion_dont_la_relation_ou_la_regle_n_est_pas_attestee_n_est_jamais_certaine) :-
    forall(( member(S, [[proposee, proposee, proposee], [attestee, attestee, proposee], [proposee, attestee, attestee],
                        [attestee, attestee, contestee], [contestee, attestee, attestee]]) ),
           (   compile(complet, S, C, _),
               fondement_de(C, 'wn30:1-n', 'wn30:2-n', F), \+ certain(F)
           )).
test(seule_la_conjonction_de_deux_attestations_est_certaine) :-
    compile(complet, [attestee, attestee, attestee], C, _),
    forall(member(fondement_k(inclus(_, _), F), C), certain(F)).

certain(attestee(_)).
certain(postulat(_, _)).

% le validateur ne trouve aucune violation primaire dans les termes lus + compilés
valider_sans_violation(Tous) :-
    valider:verifier_c3(Tous, Vs),
    (   Vs == [] -> true ; throw(violations_inattendues(Vs)) ).

:- end_tests(k_inclusion_complet).
