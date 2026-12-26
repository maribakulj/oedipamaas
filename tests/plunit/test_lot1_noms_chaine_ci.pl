/*  Lot 1 de la campagne B, correction D2, niveau « chaîne CI sur extraits » : I-D2-1 à I-D2-4 et le tableau d'exemples sur les notations des EXTRAITS
    REDISTRIBUABLES de tests/donnees_ci/ (la base de la CI, outils/ci/construire_base_ci.sh : ses libellés lus par UDPipe).

    SPÉCIFICATION. docs/CAMPAGNE_B_LOT1.md (v4), § 1 (I-D2-1 à I-D2-4, tableau d'exemples), § 5 (A2 : une notation sans nom entre parenthèses garde sa liste ; vérifié par
    verifier_definition/5 ; D-a) et § 6 (D-d : une forme de Kn au sens de D-a n'est jamais retirée : vérifié par verifier_definition/5, violation `D-a_D-d`) et § 7 (les mots de Kn sont séparés sur la ponctuation : `98B(BRUTUS, D.J.)4`
    garde DECIMUS JUNIUS BRUTUS ; v3 : ce test n'existait pas ; il est SAUTÉ, avec le message de plunit, si l'extrait ne contient pas la notation). D-c et les retraits expliqués exigent
    les libellés et les mots clés de la base : ils sont dans outils/base/controle_listes_d2.pl, pas ici). Les attendus viennent de ce texte :
    ni du code testé, ni de ses sorties. L'état « avant » est celui de `main` (ec1dec2b), figé dans tests/plunit/references/definitions_avant_lot1.pl.
    Les vérifications sont celles de outils/base/controle_listes_d2.pl (le même vérificateur, vérifier_definition/5), appliquées ici à toutes les définitions
    que les deux états calculent en direct (definitions:definition/3) sur la base de la CI ; hors CI, outils/base/controle_listes_d2.pl compare deux index
    complets (avant / après), ce qui couvre toute la base.

    VUE EN UNION (26/12, coordination de classe). Depuis la règle « un « et » d'un libellé de classe exige ses termes » (docs/preuves/COORDINATION_DE_CLASSE.md,
    § 1, R1 ; spécification v0.2, R1 et R7), une définition de classe ou de genre coordonnée par « et » a un groupe exigé par terme, et non plus un seul groupe
    d'alternatives. Ce changement de forme est voulu et n'est pas celui du lot D2 : les invariants I-D2-1 à I-D2-4, qui comparent au squelette d'avant le lot (une
    union), se vérifient sur la définition d'après RELUE EN UNION par l'accesseur que la spécification fixe (definitions:exigences_en_union/4, R7 : les têtes en
    union, comme avant le renforcement ; une incohérence y est une erreur). Il ne change que les classes et les genres coordonnés ; la forme conjonctive elle-même
    est l'objet de tests/plunit/test_coord_classes_spec.pl. L'état figé « avant » n'est pas modifié.

    GROUPES RÉELS (26/12, correction C2 de la revue ciblée v0.6). La vue en union est recalculée par le moteur : elle ne montre plus les listes de noms des
    groupes réellement exigés d'une définition coordonnée (une coordination qui viderait ces listes la laisserait verte). verifier_groupes/5 applique donc la
    MÊME propriété (controle_listes_d2:verifier_definition/5) à chaque groupe exigé de la définition réelle, sans appeler aucun accesseur du moteur et quelle que
    soit la forme (union ou conjonction). La preuve (§ 1, « La condition suffisante » : Q_u = H ∨ X1 ∨ … ∨ Xn devient H ∨ (∃X1 ∧ … ∧ ∃Xn), et sous A16
    H ∨ ⋁j ⋀i ∃Xi) ne fait que regrouper les alternatives ; elle n'en change aucune et n'en perd aucune. L'unité comparée est donc l'alternative :
      - chaque alternative de chaque groupe d'après correspond à une alternative d'avant qui vérifie la propriété (même squelette ; I-D2-1 à I-D2-4) ;
      - chaque alternative d'avant se retrouve ainsi dans au moins un groupe d'après ;
      - aucun groupe n'est vide.
    LIMITES : la répartition des alternatives entre les groupes (la forme) n'est pas contrôlée ici (test_coord_classes_spec.pl) ; l'appariement se fait sans
    position : deux alternatives de même squelette qui échangeraient leurs listes ne seraient pas vues ici (la vue en union les voit, position par position,
    hors des groupes coordonnés).
    L'unité « controle_groupes » (définitions construites à la main et tirées au hasard) ne demande pas la base : elle tourne toujours. Graine du générateur :
    fixée (20261226), plus une graine variable OEDIPAMAAS_GRAINE_LOT1 (7 par défaut), écrite sur la sortie d'erreur.

    PRÉREQUIS (comme tests/plunit/test_inv_nec_chaine_ci.pl). OEDIPAMAAS_CI_CHAINE=1 : la chaîne est voulue ; un prérequis absent est alors un ÉCHEC
    (OEDIPAMAAS_CI_BASE : la base de la CI). Sans OEDIPAMAAS_CI_CHAINE=1, le niveau est SAUTÉ, avec un message sur la sortie d'erreur (jamais en silence). Le nom
    de ce fichier contient « chaine_ci » : le job « chaîne complète sur extraits » de .github/workflows/tests.yml le lance.
    OEDIPAMAAS_LOT1_PREFIXE (facultatif, usage local) : ne contrôler que les notations dont le code commence par ce préfixe (par exemple 11H), pour
    essayer ce fichier sur une base intégrale sans attendre les 22 000 définitions.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('references/definitions_avant_lot1', []).
:- use_module('../../outils/base/controle_listes_d2', [verifier_definition/5]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

:- set_test_options([output(always)]).
:- dynamic base_chargee/0, paire_def/4.

chaine_voulue :-
    (   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_lot1_noms_chaine_ci : SAUTÉ (OEDIPAMAAS_CI_CHAINE=1 absente : la chaîne complète sur extraits n'est pas voulue)~n", []), fail
    ).

exists_file_in(Dir, F) :- directory_file_path(Dir, F, P), exists_file(P).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

preparer :-
    (   base_chargee -> true
    ;   (   getenv('OEDIPAMAAS_CI_BASE', Base), Base \== '', exists_file_in(Base, 'libelles_lus.pl') -> true
        ;   throw(error(existence_error(variable_d_environnement, 'OEDIPAMAAS_CI_BASE (la base de la CI, outils/ci/construire_base_ci.sh) : OEDIPAMAAS_CI_CHAINE=1 la rend obligatoire'), _))
        ),
        forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( exists_file_in(Base, F) -> true ; throw(error(existence_error(fichier_de_la_base, F), _)) )),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
        calculer_les_deux_etats,
        assertz(base_chargee)
    ).

prefixe_ok(N) :- ( getenv('OEDIPAMAAS_LOT1_PREFIXE', P), P \== '' -> sub_atom(N, 0, _, _, P) ; true ).

% les définitions de chaque notation des extraits, dans les deux états ; l'état d'après est aussi déclaré au vérificateur (héritage de la personne)
calculer_les_deux_etats :-
    retractall(paire_def(_, _, _, _)),
    findall(N, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), prefixe_ok(N) ), Ns),
    forall(( member(N, Ns), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _) ),
           (   resultat(definitions_avant_lot1, N, L, A), resultat(definitions, N, L, P),
               assertz(paire_def(N, L, A, P)),
               (   P = def(D) -> assertz(controle_listes_d2:ap_def(N, L, D)) ; true ) )).
resultat(Mod, N, L, R) :-
    (   catch(Mod:definition(N, L, D), E, ( R = erreur(E) )) -> ( var(R) -> R = def(D) ; true ) ; R = aucune ).

% --- la propriété du lot D2 sur les groupes réellement exigés (voir l'en-tête, « GROUPES RÉELS ») --------------------------------------------------------------
% verifier_groupes(+N, +L, +DefAvant, +DefApres, -Violations) : DefApres est la définition telle que le moteur la rend, non relue
verifier_groupes(N, L, def(T1, E1, _, _, _), def(T2, E2, _, _, _), Vs) :-
    findall(v(groupe_vide_ou_mal_forme, N, L, G), ( member(G, E2), G \= un_de([_|_]) ), Vg),
    alternatives_des_groupes(E1, A1s), alternatives_des_groupes(E2, A2s0), sort(A2s0, A2s),
    findall(v(alternative_apres_sans_origine, N, L, A2-Causes),
            ( member(A2, A2s), \+ ( member(A1, A1s), ecarts(N, L, T1-A1, T2-A2, []) ),
              findall(C, ( member(A1, A1s), ecarts(N, L, T1-A1, T2-A2, Cs), \+ memberchk(v(squelette, _, _, _), Cs), member(v(C, _, _, _), Cs) ), Cs0),
              sort(Cs0, Causes) ),
            Va),
    findall(v(alternative_avant_perdue, N, L, A1),
            ( member(A1, A1s), \+ ( member(A2, A2s), ecarts(N, L, T1-A1, T2-A2, []) ) ),
            Vp),
    append([Vg, Va, Vp], Vs).
alternatives_des_groupes(Exige, As) :- findall(A, ( member(un_de(Alts), Exige), member(A, Alts) ), As).
% la propriété du test d'origine (le vérificateur du lot), appliquée à une alternative d'avant et une alternative d'après
ecarts(N, L, T1-A1, T2-A2, Vs) :-
    controle_listes_d2:verifier_definition(N, L, def(T1, [un_de([A1])], [], [], []), def(T2, [un_de([A2])], [], [], []), Vs).

% la mutation de la revue (toute liste de noms vidée), et le choix d'un groupe où l'appliquer
vider_les_listes(T, T) :- var(T), !.
vider_les_listes(nom(Ks), nom([])) :- is_list(Ks), !.
vider_les_listes(T, T1) :- compound(T), !, T =.. [F|As], maplist(vider_les_listes, As, As1), T1 =.. [F|As1].
vider_les_listes(T, T).
nom_non_vide(G) :- sub_term(S, G), compound(S), S = nom([_|_]), !.
% remplacer_groupe(?I, +Exige, ?Ancien, ?Nouveau, ?Exige1) : Exige1 est Exige où le I-ième groupe Ancien devient Nouveau
remplacer_groupe(I, Exige, Ancien, Nouveau, Exige1) :- nth1(I, Exige, Ancien, Reste), nth1(I, Exige1, Nouveau, Reste).

% --- contrôle du contrôle : définitions construites à la main (la base n'est pas nécessaire) -----------------------------------------------------------------
:- begin_tests(controle_groupes).

classe(Groupes, def(classe, Groupes, [], [], [])).
exemple_avant(D) :- classe([un_de([[nom(['MARY'])], [mot(unicorn)], [mot(dove), nom(['PETER', 'PIERRE'])]])], D).
exemple_conjonction(D) :- classe([un_de([[nom(['MARY'])]]), un_de([[mot(unicorn)]]), un_de([[mot(dove), nom(['PETER', 'PIERRE'])]])], D).
causes(Avant, Apres, Noms) :- verifier_groupes('00T', en, Avant, Apres, Vs), findall(C, member(v(C, _, _, _), Vs), Cs), sort(Cs, Noms).

test(positif_union_inchangee) :- exemple_avant(A), causes(A, A, Cs), assertion(Cs == []).
test(positif_conjonction) :- exemple_avant(A), exemple_conjonction(P), causes(A, P, Cs), assertion(Cs == []).

test(negatif_liste_videe_dans_un_groupe_coordonne) :-
    exemple_avant(A), classe([un_de([[nom([])]]), un_de([[mot(unicorn)]]), un_de([[mot(dove), nom(['PETER', 'PIERRE'])]])], P),
    verifier_groupes('00T', en, A, P, Vs),
    assertion(memberchk(v(alternative_apres_sans_origine, '00T', en, [nom([])]-['I-D2-3', 'I-D2-4']), Vs)),
    assertion(memberchk(v(alternative_avant_perdue, '00T', en, [nom(['MARY'])]), Vs)).
test(negatif_cle_ajoutee) :-
    exemple_avant(A), classe([un_de([[nom(['MARY', 'ANNE'])]]), un_de([[mot(unicorn)]]), un_de([[mot(dove), nom(['PETER', 'PIERRE'])]])], P),
    causes(A, P, Cs), assertion(Cs \== []).
test(negatif_liste_de_classe_reduite) :-
    exemple_avant(A), classe([un_de([[nom(['MARY'])]]), un_de([[mot(unicorn)]]), un_de([[mot(dove), nom(['PETER'])]])], P),
    causes(A, P, Cs), assertion(Cs \== []).
test(negatif_alternative_perdue) :-
    exemple_avant(A), classe([un_de([[nom(['MARY'])]]), un_de([[mot(unicorn)]])], P),
    causes(A, P, Cs), assertion(Cs == [alternative_avant_perdue]).
test(negatif_groupe_vide) :-
    exemple_avant(A), exemple_conjonction(def(T, E, C, Ct, Ms)), append(E, [un_de([])], E1),
    causes(A, def(T, E1, C, Ct, Ms), Cs), assertion(Cs == [groupe_vide_ou_mal_forme]).
test(negatif_cle_du_nom_de_notation_retiree) :-
    A = def(individu, [un_de([[nom(['NERO', 'CHRIST'])]])], [], [], []), P = def(individu, [un_de([[nom(['CHRIST'])]])], [], [], []),
    verifier_groupes('98B(NERO)', en, A, P, Vs),
    assertion(( member(v(alternative_apres_sans_origine, _, _, _-Causes), Vs), memberchk('I-D2-2', Causes) )).

% limites : un retrait légitime du lot D2 ; une liste déjà vide avant ; une alternative répétée dans plusieurs groupes (forme conjonctive d'A16) ;
% une définition sans liste
test(limite_retrait_du_lot_sur_un_individu) :-
    A = def(individu, [un_de([[nom(['NERO', 'CHRIST'])]])], [], [], []), P = def(individu, [un_de([[nom(['NERO'])]])], [], [], []),
    verifier_groupes('98B(NERO)', en, A, P, Vs), assertion(Vs == []).
test(limite_liste_vide_avant_et_apres) :-
    classe([un_de([[nom([])], [mot(dove)]])], A), classe([un_de([[nom([])]]), un_de([[mot(dove)]])], P), causes(A, P, Cs), assertion(Cs == []).
test(limite_alternative_dans_plusieurs_groupes) :-
    classe([un_de([[mot(a)], [mot(b)], [nom(['X'])], [mot(d)]])], A),                                                    % (a et b) ou (X et d)
    classe([un_de([[mot(a)], [nom(['X'])]]), un_de([[mot(a)], [mot(d)]]), un_de([[mot(b)], [nom(['X'])]]), un_de([[mot(b)], [mot(d)]])], P),
    causes(A, P, Cs), assertion(Cs == []).
test(limite_definition_sans_liste) :-
    classe([un_de([[mot(a)], [mot(b)]])], A), classe([un_de([[mot(a)]]), un_de([[mot(b)]])], P), causes(A, P, Cs), assertion(Cs == []).

% générateur : une union d'alternatives (listes disjointes d'une alternative à l'autre) et une forme conjonctive tirée au hasard (disjonction de
% conjonctions, plus des alternatives juxtaposées) sont acceptées ; toute mutation d'une liste, ou la perte d'une alternative, est refusée
graine_variable(G) :- ( getenv('OEDIPAMAAS_GRAINE_LOT1', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 7 ).
test(generateur_formes_et_mutations, [forall(member(Source, [fixe, variable]))]) :-
    ( Source == fixe -> Graine = 20261226 ; graine_variable(Graine) ),
    format(user_error, "test_lot1_noms_chaine_ci : générateur des groupes, graine ~w ~w (OEDIPAMAAS_GRAINE_LOT1)~n", [Source, Graine]),
    set_random(seed(Graine)),
    numlist(1, 400, Is),
    maplist(un_tirage(Graine), Is, Genres), sort(Genres, Vus),
    assertion(Vus == [ajouter, perdre, reduire, vider]).                     % les quatre mutations ont toutes été tirées

un_tirage(Graine, I, Genre) :-
    random_between(2, 6, K), numlist(1, K, Ns), maplist(alternative_tiree, Ns, Alts),
    forme_tiree(Alts, Groupes),
    classe([un_de(Alts)], A), classe(Groupes, P),
    verifier_groupes('00T', en, A, P, Vs),
    (   Vs == [] -> true ; throw(forme_refusee(graine(Graine), tirage(I), A, P, Vs)) ),
    random_member(Genre-Mutant, [vider-_, ajouter-_, reduire-_, perdre-_]),
    mutation_tiree(Genre, Groupes, Mutant), classe(Mutant, Q),
    verifier_groupes('00T', en, A, Q, Vm),
    (   Vm \== [] -> true ; throw(mutation_acceptee(graine(Graine), tirage(I), Genre, A, Q)) ).

% une alternative : un nom (deux ou trois clés propres à son rang), parfois avec un mot ; ou un mot seul (la première porte toujours un nom)
alternative_tiree(I, Alt) :-
    random_between(1, 3, F), ( I =:= 1, F =:= 3 -> F1 = 1 ; F1 = F ),
    format(atom(K1), "K~dA", [I]), format(atom(K2), "K~dB", [I]), format(atom(K3), "K~dC", [I]), format(atom(W), "w~d", [I]),
    random_member(Ks, [[K1, K2], [K1, K2, K3]]),
    (   F1 =:= 1 -> Alt = [nom(Ks)] ; F1 =:= 2 -> Alt = [mot(W), nom(Ks)] ; Alt = [mot(W)] ).
% la forme : des alternatives juxtaposées (H, parfois aucune), le reste en coordinations de termes ; un groupe exigé par choix d'un terme dans chaque coordination
forme_tiree(Alts, Groupes) :-
    random_permutation(Alts, P), length(P, K), Hmax is K - 2, random_between(0, Hmax, NH), length(H, NH), append(H, Termes, P),
    decouper(Termes, Coordinations),
    findall(un_de(G), ( maplist([C, T]>>member(T, C), Coordinations, Choisis), append(Choisis, H, G) ), Groupes).
decouper([], []) :- !.
decouper(Ts, [C|Cs]) :- length(Ts, K), random_between(1, K, N), length(C, N), append(C, Reste, Ts), decouper(Reste, Cs).

mutation_tiree(vider, Gs, Gs1) :- muter_une_liste([_, []]>>true, Gs, Gs1).
mutation_tiree(ajouter, Gs, Gs1) :- muter_une_liste([Ks, ['INTRUS'|Ks]]>>true, Gs, Gs1).
mutation_tiree(reduire, Gs, Gs1) :- muter_une_liste([[_|Ks], Ks]>>true, Gs, Gs1).
mutation_tiree(perdre, Gs, Gs1) :-                                                          % une alternative disparaît de tous les groupes
    alternatives_des_groupes(Gs, As0), sort(As0, As), random_member(A, As),
    findall(un_de(R), ( member(un_de(G), Gs), exclude(==(A), G, R), R \== [] ), Gs1).
% F appliquée à la liste de noms d'UNE alternative d'UN groupe tiré au hasard
muter_une_liste(F, Gs, Gs1) :-
    findall(I-J, ( nth1(I, Gs, un_de(Alts)), nth1(J, Alts, Alt), memberchk(nom(_), Alt) ), Places), random_member(I-J, Places),
    remplacer_groupe(I, Gs, un_de(Alts), un_de(Alts1), Gs1),
    nth1(J, Alts, Alt, R), nth1(J, Alts1, Alt1, R),
    select(nom(Ks), Alt, nom(Ks1), Alt1), !, call(F, Ks, Ks1).

:- end_tests(controle_groupes).

:- begin_tests(chaine_ci, [condition(chaine_voulue), setup(preparer)]).

% au moins une définition d'individu dans les extraits, sans quoi les tests suivants ne prouveraient rien
test(extraits_non_vides) :-
    findall(N-L, ( paire_def(N, L, def(def(individu, _, _, _, _)), _) ), Is), assertion(Is \== []),
    length(Is, K), format(user_error, "test_lot1_noms_chaine_ci : ~d définitions d'individu dans les extraits~n", [K]).

% l'état d'après ne lève aucune exception que l'état d'avant ne levait pas, et ne perd aucune définition
test(aucune_exception_nouvelle_aucune_perte) :-
    findall(N-L-R, ( paire_def(N, L, A, P), \+ A = erreur(_), P = erreur(R) ), Es), assertion(Es == []),
    findall(N-L, ( paire_def(N, L, def(_), P), P == aucune ), Ps), assertion(Ps == []).
test(pas_de_definition_nouvelle) :- findall(N-L, ( paire_def(N, L, aucune, def(_)) ), Ns), assertion(Ns == []).

% I-D2-1 à I-D2-4 sur toutes les définitions des extraits (vérificateur de outils/base/controle_listes_d2.pl), la définition d'après relue en union (voir l'en-tête)
test(invariants_i_d2_sur_les_extraits) :-
    findall(V, ( paire_def(N, L, def(D1), def(D2)), vue_en_union(N, L, D2, U2), controle_listes_d2:verifier_definition(N, L, D1, U2, Vs), member(V, Vs) ), Vios),
    aggregate_all(count, paire_def(_, _, def(_), def(_)), Compte), length(Vios, NV),
    format(user_error, "test_lot1_noms_chaine_ci : ~d définitions comparées, ~d violation(s)~n", [Compte, NV]),
    (   Vios == [] -> true ; forall(member(V, Vios), format(user_error, "violation : ~q~n", [V])), fail ).

% la relecture en union ne doit pas être vide de sens : les extraits contiennent des classes coordonnées par « et » (leur forme diffère de leur vue en union),
% et seules des classes et des genres sont dans ce cas
test(relecture_en_union_non_vide_et_bornee_aux_classes_et_genres) :-
    findall(T-N-L, ( paire_def(N, L, _, def(D)), D = def(T, _, _, _, _), vue_en_union(N, L, D, U), U \== D ), Rs),
    assertion(Rs \== []),
    findall(T, ( member(T-_-_, Rs), \+ memberchk(T, [classe, genre]) ), Autres), assertion(Autres == []),
    length(Rs, K), format(user_error, "test_lot1_noms_chaine_ci : ~d définitions coordonnées relues en union~n", [K]).

% I-D2-1 à I-D2-4 sur chaque groupe exigé des définitions RÉELLES (sans relecture par le moteur ; voir l'en-tête, « GROUPES RÉELS »)
test(invariants_i_d2_sur_chaque_groupe_exige) :-
    findall(V, ( paire_def(N, L, def(D1), def(D2)), verifier_groupes(N, L, D1, D2, Vs), member(V, Vs) ), Vios),
    aggregate_all(count, paire_def(_, _, def(_), def(_)), Compte), length(Vios, NV),
    format(user_error, "test_lot1_noms_chaine_ci : groupes réels : ~d définitions comparées, ~d violation(s)~n", [Compte, NV]),
    (   Vios == [] -> true ; forall(limit(20, member(V, Vios)), format(user_error, "violation : ~q~n", [V])), fail ).

% pas de passage à vide : les extraits contiennent des définitions à plus de groupes qu'avant (les coordonnées) dont des groupes portent une liste de noms.
% La mutation de la revue (toute liste de noms vidée), appliquée à un seul groupe à la fois de chaque définition réelle, est refusée à chaque fois ; appliquée à
% tous les groupes de ces définitions (la mutation de la revue elle-même), aussi
test(mutation_listes_videes_refusee_sur_les_groupes_reels) :-
    findall(N-L, ( paire_def(N, L, def(def(_, E1, _, _, _)), def(def(_, E2, _, _, _))), coordonnee_avec_listes(E1, E2) ), Coord),
    assertion(Coord \== []),
    findall(N-L-I-C, ( paire_def(N, L, def(D1), def(def(T, E2, Co, Ct, Ms))),
                       remplacer_groupe(I, E2, G, G1, E3), nom_non_vide(G), vider_les_listes(G, G1),
                       ( memberchk(N-L, Coord) -> C = coordonnee ; C = autre ),
                       verifier_groupes(N, L, D1, def(T, E3, Co, Ct, Ms), []) ), Acceptes),
    aggregate_all(count, ( paire_def(N, L, def(_), def(def(_, E, _, _, _))), member(G, E), nom_non_vide(G) ), Mutants),
    aggregate_all(count, ( member(N-L, Coord), paire_def(N, L, _, def(def(_, E, _, _, _))), member(G, E), nom_non_vide(G) ), MutantsC),
    length(Coord, NC), length(Acceptes, NA),
    format(user_error, "test_lot1_noms_chaine_ci : ~d définitions coordonnées à listes de noms ; ~d groupes vidés un à un (~d dans les coordonnées), ~d accepté(s) à tort~n",
           [NC, Mutants, MutantsC, NA]),
    assertion(MutantsC > 0),
    assertion(Acceptes == []),
    findall(N-L, ( member(N-L, Coord), paire_def(N, L, def(D1), def(def(T, E2, Co, Ct, Ms))), vider_les_listes(E2, E3),
                   verifier_groupes(N, L, D1, def(T, E3, Co, Ct, Ms), []) ), NonVues),
    assertion(NonVues == []).
coordonnee_avec_listes(E1, E2) :-
    length(E1, K1), length(E2, K2), K2 > K1,
    include(nom_non_vide, E2, [_|_]).

% le tableau d'exemples, sur les extraits (les lignes que les extraits contiennent) : FOURTEEN HOLY HELPERS, en et fr
test(quatorze_saints_auxiliaires_une_seule_cle) :-
    N = '11H(FOURTEEN HOLY HELPERS)',
    forall(member(L, [en, fr]),
           (   paire_def(N, L, def(def(_, Ex1, _, _, _)), def(def(_, Ex2, _, _, _))) ->
               listes(Ex1, [Av|_]), listes(Ex2, [Ap|_]), length(Av, NAv),
               assertion(Ap == ['FOURTEEN HOLY HELPERS']),
               assertion(Av \== Ap),                                    % précondition : la liste d'avant avait les noms des membres
               format(user_error, "~w ~w : ~d clés avant, après ~q~n", [N, L, NAv, Ap])
           ;   format(user_error, "~w ~w : absent des extraits (non contrôlé)~n", [N, L]), fail )).
listes(Ex, Ls) :- findall(Ks, sous_nom(Ex, Ks), Ls).
sous_nom(T, Ks) :- compound(T), T = nom(Ks), is_list(Ks).
sous_nom(T, Ks) :- compound(T), \+ T = nom(_), T =.. [_|As], member(A, As), sous_nom(A, Ks).
vue_en_union(N, L, def(T, Exige, C, Ct, Ms), def(T, Union, C, Ct, Ms)) :- definitions:exigences_en_union(N, L, def(T, Exige, C, Ct, Ms), Union).

:- end_tests(chaine_ci).

% v4 (§ 7) : le nom de notation « NOM, initiales » : « Decimus Junius Brutus » partage BRUTUS avec Kn (mots séparés sur la ponctuation, règle 2) : la clé reste, dans les deux langues,
% quand elle était dans la liste d'avant. Test conditionnel : SAUTÉ (plunit le compte comme sauté) quand les extraits ne contiennent pas la notation.
brutus_present :- preparer, paire_def('98B(BRUTUS, D.J.)4', _, def(_), def(_)), !.
:- begin_tests(chaine_ci_v4, [condition(chaine_voulue), setup(preparer)]).
test(brutus_decimus_junius_brutus_garde, [condition(brutus_present)]) :-
    N = '98B(BRUTUS, D.J.)4',
    findall(L, ( member(L, [en, fr]), paire_def(N, L, def(def(_, Ex1, _, _, _)), def(def(_, Ex2, _, _, _))),
                 listes(Ex1, [Av|_]), listes(Ex2, [Ap|_]),
                 assertion(memberchk('DECIMUS JUNIUS BRUTUS', Av)),         % précondition : la clé était dans la liste d'avant
                 assertion(memberchk('DECIMUS JUNIUS BRUTUS', Ap)), assertion(memberchk('BRUTUS, D.J.', Ap)),
                 format(user_error, "~w ~w : avant ~q, après ~q~n", [N, L, Av, Ap]) ), Ls),
    assertion(Ls == [en, fr]).                                              % les deux langues ont été contrôlées (pas de passage à vide)
listes(Ex, Ls) :- findall(Ks, sous_nom(Ex, Ks), Ls).
sous_nom(T, Ks) :- compound(T), T = nom(Ks), is_list(Ks).
sous_nom(T, Ks) :- compound(T), \+ T = nom(_), T =.. [_|As], member(A, As), sous_nom(A, Ks).
:- end_tests(chaine_ci_v4).
