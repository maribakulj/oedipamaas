/*  TESTS DE COMPORTEMENT de l'étape 1 sur des libellés (réels et construits), et invariants métamorphiques.

    SPÉCIFICATION. SPEC_ETAPE1.md v0.4 (§ 13 prime ; puis § 11 A1 à A7, § 12, § 3 à § 7) ; REVUE_FORMELLE.md (§ 3.4 : 31A515 devient
    partielle ; § 6, R4, R8) ; docs/PRINCIPES_INTERPRETATION.md § 3. Les attendus viennent de ces textes, jamais du code testé ni de
    ses sorties. Le code d'avant n'a servi qu'à vérifier des interfaces (compiler/3, libelles_lus:partie/7), le type classe ou
    scène que reçoivent les formes construites, et la graphie des clés de noms (SAUL, NOAH, NOE). Les chaînes d'ancêtres viennent
    des libellés de la base.

    POINT D'ENTRÉE : requetes_iconclass:compiler(N, L, C) (§ 13). Les options et leurs exclusions se lisent dans le fichier de sortie
    (§ 13, E5), par lectures_interface.pl.

    GROUPES (tous demandent OEDIPAMAAS_BASE)
      lectures_coordination   31A515 (réel) ; lectures construites : G2, G1 (PROPN et NOUN, E7), « sceptre and/or globe »,
                              « horse and rider » (P2 n'exclut rien), conjoints verbaux (A6)
      lectures_conventions    § 13 : E1 (union et coprésence seulement), E2 (classe : union ; scène : « and » en coprésence, « or »
                              en union ; coordination imbriquée : options de langue), E7
      lectures_p5             § 13, E3 : pronoms et possessifs sans antécédent sous des ancêtres qui nomment des personnes
      lectures_metamorphique  (OEDIPAMAAS_INDEX_AVANT_ETAPE1 aussi) une ligne sans site reste identique ; aucune ligne compilee
                              avant ne reçoit une suffisante plus permissive sans raison et statut partielle (inclusion.pl, K d30,
                              « indetermine » compte comme un échec) ; au-delà de la borne, compilation d'avant à l'identique (E6) ;
                              la nécessaire reste projetée (A5) ; jamais invalide
    GRAINES : 20261224 (fixe) et OEDIPAMAAS_GRAINE ; taille des échantillons : OEDIPAMAAS_N_ETAPE1 (défaut 100 ; les lignes compilee
    avant et coordonnées sont toutes vérifiées).

    NON DÉCIDÉ (aucun attendu) : voir le rapport, section « Passe 2 ».  */
:- encoding(utf8).
:- use_module(lectures_base).
:- use_module(lectures_interface).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

% ================================================================================================================================
% Les lectures construites : w(Forme, Lemme, UPOS, Traits, Tete, Relation)
% ================================================================================================================================

hote_classe('31A515').           % une classe sans personne héritée
hote_verbal('71E1135').          % pour une forme verbale (le type classe ou scène vient du libellé construit, pas de l'hôte)

sing(['Number'='Sing']).
sn(X, T, R, w(X, X, 'NOUN', ['Number'='Sing'], T, R)).      % un nom au singulier : tête T, relation R

cas(peinture_du_visage, fr, [w(peinture, peinture, 'NOUN', ['Number'='Sing'], 0, root), w(du, du, 'DET', [], 3, det),
                             w(visage, visage, 'NOUN', ['Number'='Sing'], 1, nmod)]).
cas(red_hat_and_coat, en, [w(red, red, 'ADJ', [], 2, amod), w(hat, hat, 'NOUN', S, 0, root), w(and, and, 'CCONJ', [], 4, cc),
                           w(coat, coat, 'NOUN', S, 2, conj)]) :- sing(S).
% « or » : union en classe comme en scène (§ 13, E2) ; avec « and », le type donné au libellé déciderait de la lecture
cas(head_of_man_or_horse(Attache), en,
    [w(head, head, 'NOUN', S, 0, root), w(of, of, 'ADP', [], 4, case), w(a, a, 'DET', [], 4, det), w(man, man, 'NOUN', S, 1, nmod),
     w(or, or, 'CCONJ', [], 7, cc), w(a, a, 'DET', [], 7, det), w(horse, horse, 'NOUN', S, T, conj)]) :-
    sing(S), ( Attache == man, T = 4 ; Attache == head, T = 1 ).
cas(angel_sceptre_globe, en, [w(angel, angel, 'NOUN', S, 0, root), w(with, with, 'ADP', [], 3, case),
                              w(sceptre, sceptre, 'NOUN', S, 1, nmod), w('and/or', 'and/or', 'CCONJ', [], 5, cc),
                              w(globe, globe, 'NOUN', S, 3, conj)]) :- sing(S).
cas(horse_and(X), en, [w(horse, horse, 'NOUN', S, 0, root), w(and, and, 'CCONJ', [], 3, cc), w(X, X, 'NOUN', S, 1, conj)]) :- sing(S).
cas(man_kneeling_praying, en, [w(man, man, 'NOUN', S, 0, root), w(kneeling, kneel, 'VERB', ['VerbForm'='Ger'], 1, acl),
                               w(',', ',', 'PUNCT', [], 4, punct), w(praying, pray, 'VERB', ['VerbForm'='Ger'], 2, conj)]) :- sing(S).

% § 13 : un nom commun, deux noms coordonnés, des formes de scène (un participe)
cas(seul(X), en, [W]) :- sn(X, 0, root, W).
cas(coord(X, C, Y), en, [A, w(C, C, 'CCONJ', [], 3, cc), B]) :- sn(X, 0, root, A), sn(Y, 1, conj, B).
cas(liste(X, Y, C, Z), en, [A, w(',', ',', 'PUNCT', [], 3, punct), B, w(C, C, 'CCONJ', [], 5, cc), D]) :-
    sn(X, 0, root, A), sn(Y, 1, conj, B), sn(Z, 1, conj, D).
cas(seul_dansant(X), en, [W, w(dancing, dance, 'VERB', ['VerbForm'='Ger'], 1, acl)]) :- sn(X, 0, root, W).
cas(coord_dansant(C), en, [A, w(C, C, 'CCONJ', [], 3, cc), B, w(dancing, dance, 'VERB', ['VerbForm'='Ger'], 1, acl)]) :-
    sn(man, 0, root, A), sn(woman, 1, conj, B).
cas(liste_dansant, en, [A, w(',', ',', 'PUNCT', [], 3, punct), B, w(and, and, 'CCONJ', [], 5, cc), D,
                        w(dancing, dance, 'VERB', ['VerbForm'='Ger'], 1, acl)]) :-
    sn(man, 0, root, A), sn(woman, 1, conj, B), sn(child, 1, conj, D).
% « riding horses and/or donkeys and fishing » : la coordination des montures est imbriquée dans le premier conjoint verbal
cas(imbriquee(C), en, [w(riding, ride, 'VERB', ['VerbForm'='Ger'], 0, root), H, w(C, C, 'CCONJ', [], 4, cc), D,
                       w(and, and, 'CCONJ', [], 6, cc), w(fishing, fish, 'VERB', ['VerbForm'='Ger'], 1, conj)]) :-
    sn(horse, 1, obj, H0), H0 = w(_, _, U, T, G, R), H = w(horses, horse, U, T, G, R),
    sn(donkey, 2, conj, D0), D0 = w(_, _, U2, T2, G2, R2), D = w(donkeys, donkey, U2, T2, G2, R2).
cas(head_of_goliath_or_horse, en,
    [w(head, head, 'NOUN', ['Number'='Sing'], 0, root), w(of, of, 'ADP', [], 3, case),
     w('Goliath', 'Goliath', 'PROPN', ['Number'='Sing'], 1, nmod), w(or, or, 'CCONJ', [], 6, cc), w(a, a, 'DET', [], 6, det),
     w(horse, horse, 'NOUN', ['Number'='Sing'], 3, conj)]).

% P5
cas(man_weeping_for_his_death, en, [w(man, man, 'NOUN', ['Number'='Sing'], 0, root),
    w(weeping, weep, 'VERB', ['VerbForm'='Ger'], 1, acl), w(for, for, 'ADP', [], 5, case), His, w(death, death, 'NOUN', ['Number'='Sing'], 2, obl)]) :-
    his(5, His).
cas(goliath_weeping_for_his_death, en, [w('Goliath', 'Goliath', 'PROPN', ['Number'='Sing'], 0, root),
    w(weeping, weep, 'VERB', ['VerbForm'='Ger'], 1, acl), w(for, for, 'ADP', [], 5, case), His, w(death, death, 'NOUN', ['Number'='Sing'], 2, obl)]) :-
    his(5, His).
cas(weeping_for_my_death, en, [w(weeping, weep, 'VERB', ['VerbForm'='Ger'], 0, root), w(for, for, 'ADP', [], 4, case),
    w(my, my, 'PRON', ['Case'='Gen', 'Number'='Sing', 'Person'='1', 'Poss'='Yes', 'PronType'='Prs'], 4, 'nmod:poss'),
    w(death, death, 'NOUN', ['Number'='Sing'], 1, obl)]).
cas(tearing_clothes_weeping_for_his_death, en, [w(tearing, tear, 'VERB', ['VerbForm'='Ger'], 0, root),
    w(clothes, clothes, 'NOUN', ['Number'='Plur'], 1, obj), w(and, and, 'CCONJ', [], 4, cc),
    w(weeping, weep, 'VERB', ['VerbForm'='Ger'], 1, conj), w(for, for, 'ADP', [], 7, case), His,
    w(death, death, 'NOUN', ['Number'='Sing'], 4, obl)]) :- his(7, His).
cas(holding_his_sword_a_soldier, en, [w(holding, hold, 'VERB', ['VerbForm'='Ger'], 0, root), His,
    w(sword, sword, 'NOUN', ['Number'='Sing'], 1, obj), w(',', ',', 'PUNCT', [], 6, punct), w(a, a, 'DET', [], 6, det),
    w(soldier, soldier, 'NOUN', ['Number'='Sing'], 1, nsubj)]) :- his(3, His).
cas(elle_se_promene, fr, [w(elle, elle, 'PRON', ['Gender'='Fem', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 3, nsubj),
    w(se, se, 'PRON', ['Person'='3', 'PronType'='Prs', 'Reflex'='Yes'], 3, 'expl:pv'),
    w(promène, promener, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(au, au, 'ADP', [], 5, case), w(jardin, jardin, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, obl)]).
cas(weeping_for_his_death, en, [w(weeping, weep, 'VERB', ['VerbForm'='Ger'], 0, root), w(for, for, 'ADP', [], 4, case),
    w(his, his, 'PRON', ['Case'='Gen', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 4, 'nmod:poss'),
    w(death, death, 'NOUN', ['Number'='Sing'], 1, obl)]).
cas(tearing_their_clothes, en, [w(tearing, tear, 'VERB', ['VerbForm'='Ger'], 0, root),
    w(their, their, 'PRON', ['Case'='Gen', 'Number'='Plur', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 3, 'nmod:poss'),
    w(clothes, clothes, 'NOUN', ['Number'='Plur'], 1, obj)]).
cas(bathing_with_her_child, en, [w(bathing, bathe, 'VERB', ['VerbForm'='Ger'], 0, root), w(with, with, 'ADP', [], 4, case),
    w(her, her, 'PRON', ['Case'='Gen', 'Gender'='Fem', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 4, 'nmod:poss'),
    w(child, child, 'NOUN', ['Number'='Sing'], 1, obl)]).
cas(pleurant_son_deuil, fr, [w(pleurant, pleurer, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root),
    w(son, son, 'DET', ['Number'='Sing', 'Number[psor]'='Sing', 'Person[psor]'='3', 'Poss'='Yes', 'PronType'='Prs'], 3, det),
    w(deuil, deuil, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 1, obj)]).
cas(il_se_promene, fr, [w(il, il, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 3, nsubj),
    w(se, se, 'PRON', ['Person'='3', 'PronType'='Prs', 'Reflex'='Yes'], 3, 'expl:pv'),
    w(promène, promener, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(au, au, 'ADP', [], 5, case), w(jardin, jardin, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, obl)]).
cas(son_jardin, fr, [w(promenade, promenade, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root), w(dans, dans, 'ADP', [], 4, case),
    w(son, son, 'DET', ['Number'='Sing', 'Number[psor]'='Sing', 'Person[psor]'='3', 'Poss'='Yes', 'PronType'='Prs'], 4, det),
    w(jardin, jardin, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 1, nmod)]).

his(T, w(his, his, 'PRON', ['Case'='Gen', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], T, 'nmod:poss')).

% compile(+Hote, +Cas, -Compilation) : la lecture construite est mise à la place de la partie propre de l'hôte
compile_cas(N, Cas, compilation(N, L, T, S, Ne, St, Rs, F)) :-
    charger_la_base, cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], requetes_iconclass:compiler(N, L, compilation(N, L, T, S, Ne, St, Rs, F))).
classe(Cas, C) :- hote_classe(N), compile_cas(N, Cas, C).

formule(requete(_, F), F).
statut(compilation(_, _, _, _, _, St, _, _), St).
suffisante(compilation(_, _, _, S, _, _, _, _), F) :- formule(S, F).
raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).

desaccord(C) :- raisons(C, Rs), memberchk(lectures_en_desaccord(site(1, 1, _)), Rs).

% non_etablie_par(+L, +Graphe, +Suff) : ce que dit Graphe (une requête) ne suffit pas à établir la suffisante
non_etablie_par(L, Graphe, Suff) :- inclus_dans(L, Graphe, Suff, R), R = non(_).

% le fichier de sortie (E5) d'une lecture construite
fichier_cas(N, Cas, L, Ts) :-
    charger_la_base, cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], termes_sortie([N-L], Ts)),
    once(member(lecture_statut(N, L, _, _), Ts)).                  % sans quoi un « aucun site » ne prouverait rien

feuilles(F, Fs) :- atomes_formule(F, Fs).
contient_ou_de(Atome, Feuilles) :-
    sub_term(O, Atome), compound(O), O = ou(_), feuilles(O, Fs),
    forall(member(Motif, Feuilles), \+ \+ member(Motif, Fs)), !.
% type(X, T) requis conjonctivement (hors de tout « ou »)
requis(T, type(_, T)) :- !.
requis(T, et(Fs)) :- member(F, Fs), requis(T, F), !.

% les valeurs d'un site : écartée (contexte d'exclusion fait de la seule valeur) ou restante ; ses faits
ecartee(Ts, N, L, S, V, J) :- member(lecture_exclu(N, L, C, J), Ts), C = [S=V].
valeur(Ts, N, L, S, V) :- member(lecture_site(N, L, S, _, Vs), Ts), member(V, Vs).
restante(Ts, N, L, S, V) :- valeur(Ts, N, L, S, V), \+ ecartee(Ts, N, L, S, V, _).
faits_option(Ts, N, L, S, V, Fs) :-
    findall(A-M, ( member(lecture_fait(N, L, C, A, M), Ts), memberchk(S=V, C) ), Fs).
convention(justif(convention, adaptateur_iconclass, declaree)).

option_union(Ts, N, L, S, V, T1, T2) :-
    faits_option(Ts, N, L, S, V, Fs), member(A-_, Fs), contient_ou_de(A, [type(_, T1), type(_, T2)]), !.
option_copresence(Ts, N, L, S, V, T) :-
    faits_option(Ts, N, L, S, V, Fs), member(A-_, Fs), requis(T, A), !.

% la suffisante d'une lecture construite, sur un hôte donné
suff_de(N, Cas, T, S) :- compile_cas(N, Cas, compilation(N, _, T, requete(_, S), _, _, _, _)).
% le conjoint pris seul établit-il la suffisante de la coordination ?
etablit(N, Seul, Coord, R) :- suff_de(N, Seul, _, W), suff_de(N, Coord, _, S), once(inclus_dans(en, W, S, R0)), oui_non(R0, R).
oui_non(oui, oui) :- !.
oui_non(non(_), non) :- !.
oui_non(X, X).                                      % indetermine n'est ni oui ni non : l'assertion échoue

bien_formees(compilation(_, _, _, S, Ne, St, _, _)) :-
    St \== invalide, ( S == aucune -> true ; bien_formee_formule(S) ), ( Ne == aucune -> true ; bien_formee_formule(Ne) ).

sans_variable_evenement_dans_les_contraintes(F) :-
    atomes_formule(F, As),
    \+ ( member(C, As), ( C = meme(X, Y) ; C = distincts(X, Y) ), ( evenement_var(As, X) ; evenement_var(As, Y) ) ).
evenement_var(As, V) :- memberchk(evenement(V, _), As).

% ================================================================================================================================
% Coordination
% ================================================================================================================================

:- begin_tests(lectures_coordination, [condition(base_disponible)]).

test(a515_fr_peinture_du_corps_ou_du_visage_n_est_plus_compilee_avec_la_lecture_faible) :-
    charger_la_base, requetes_iconclass:compiler('31A515', fr, C), suffisante(C, S),
    statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    % la lecture faible (un visage, sans peinture) n'établit pas la suffisante
    assertion(non_etablie_par(fr, type(v(b), visage), S)), assertion(bien_formees(C)).

test(a515_en_painting_of_body_or_face) :-
    charger_la_base, requetes_iconclass:compiler('31A515', en, C), suffisante(C, S),
    statut(C, St), assertion(St == partielle), assertion(non_etablie_par(en, type(v(b), face), S)).

test(temoin_sans_coordination_reste_compilee) :-
    classe(peinture_du_visage, C), statut(C, St), assertion(St == compilee), raisons(C, Rs),
    assertion(\+ memberchk(lectures_en_desaccord(_), Rs)), assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)).

test(g2_modifieur_distribuable) :-
    classe(red_hat_and_coat, C), statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    suffisante(C, S), assertion(non_etablie_par(en, type(v(b), coat), S)), assertion(bien_formees(C)).

test(g1_portee_les_deux_partenaires) :-
    classe(head_of_man_or_horse(man), C), statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    suffisante(C, S), assertion(non_etablie_par(en, type(v(z), horse), S)), assertion(bien_formees(C)).

test(g1_invariant_le_rattachement_de_l_analyseur_ne_change_rien) :-   % G1 : les partenaires sont la chaîne droite
    classe(head_of_man_or_horse(man), C1), classe(head_of_man_or_horse(head), C2),
    statut(C1, St1), statut(C2, St2), assertion(St1 == St2),
    suffisante(C1, S1), suffisante(C2, S2), meme_requete(en, S1, S2, R), assertion(R == oui).

test(g2_cas_d_ecole_sceptre_and_or_globe) :-
    classe(angel_sceptre_globe, C), statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    suffisante(C, S), assertion(non_etablie_par(en, type(v(z), globe), S)), assertion(bien_formees(C)).

test(p2_horse_and_rider_rien_n_est_exclu) :-        % A4, § 12 : P2 n'exclut rien (la convention de classe du § 13 est autre chose)
    classe(horse_and(rider), C), raisons(C, Rs), suffisante(C, S),
    assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)),
    assertion(type_dans(S, horse)), assertion(type_dans(S, rider)), assertion(bien_formees(C)).

test(p2_invariant_meme_traitement_que_des_conjoints_de_meme_fichier) :-   % « horse and dog » : même fichier lexicographique
    classe(horse_and(rider), C1), classe(horse_and(dog), C2),
    suffisante(C1, S1), suffisante(C2, S2), renommer(rider, dog, S1, S1r), assertion(S1r =@= S2),
    raisons(C1, R1), raisons(C2, R2), include(raison_de_lecture, R1, L1), include(raison_de_lecture, R2, L2),
    assertion(L1 == L2).

test(limite_conjoints_verbaux_ni_meme_ni_distincts) :-           % A6, R4 : jamais invalide
    hote_verbal(N), compile_cas(N, man_kneeling_praying, C),
    statut(C, St), assertion(St \== invalide), assertion(bien_formees(C)),
    ( suffisante(C, S) -> assertion(sans_variable_evenement_dans_les_contraintes(S)) ; true ).

test(g1_les_deux_partenaires_sont_dans_la_sortie) :-
    hote_classe(N), fichier_cas(N, head_of_man_or_horse(man), L, Ts),
    assertion(( member(lecture_fait(N, L, _, A, _), Ts), contient_ou_de(A, [type(_, man), type(_, horse)]) )),
    assertion(( member(lecture_fait(N, L, _, B, _), Ts), contient_ou_de(B, [type(_, head), type(_, horse)]) )).

% E7 : NOUN, PROPN et PRON sont une même catégorie
test(e7_un_nom_propre_est_un_partenaire_d_un_nom_commun) :-
    hote_classe(N), fichier_cas(N, head_of_goliath_or_horse, L, Ts),
    assertion(( member(lecture_fait(N, L, _, A, _), Ts), contient_ou_de(A, [nom(_, _), type(_, horse)]) )),
    assertion(( member(lecture_fait(N, L, _, B, _), Ts), contient_ou_de(B, [type(_, head), type(_, horse)]) )).

:- end_tests(lectures_coordination).

% ================================================================================================================================
% § 13 : E1 (les options produites), E2 (les conventions de l'adaptateur), E7
% ================================================================================================================================

% le site de coordination d'un « horse C rider » : ses valeurs restantes et écartées
site_binaire(Cas, N, L, Ts, S, Restantes, Ecartees) :-
    hote_classe(N), fichier_cas(N, Cas, L, Ts),
    once(( member(lecture_site(N, L, S, coordination, Vs), Ts), Vs = [_, _|_] )),
    findall(V, restante(Ts, N, L, S, V), Restantes),
    findall(V-J, ( member(V, Vs), ecartee(Ts, N, L, S, V, J) ), Ecartees).

:- begin_tests(lectures_conventions, [condition(base_disponible)]).

test(e1_positif_union_et_copresence_et_rien_d_autre) :-
    site_binaire(coord(horse, and, rider), N, L, Ts, S, _, _),
    forall(member(lecture_site(N, L, _, _, Vs0), Ts), ( length(Vs0, K), assertion(K =< 2) )),
    once(member(lecture_site(N, L, S, _, Vs), Ts)), assertion(Vs = [_, _]),
    assertion(( member(U, Vs), option_union(Ts, N, L, S, U, horse, rider),
                member(C, Vs), C \== U, \+ option_union(Ts, N, L, S, C, horse, rider),
                option_copresence(Ts, N, L, S, C, rider) )).

test(e1_limite_la_virgule_seule_n_ajoute_ni_apposition_ni_reformulation) :-
    hote_classe(N), fichier_cas(N, liste(horse, dog, and, cat), L, Ts),
    forall(member(lecture_site(N, L, _, coordination, Vs), Ts), ( length(Vs, K), assertion(K =< 2) )),
    assertion(\+ member(lecture_site(N, L, _, relation, _), Ts)).

test(e2_positif_classe_and_se_lit_en_union_par_convention) :-
    site_binaire(coord(horse, and, rider), N, L, Ts, S, Restantes, Ecartees),
    assertion(Restantes = [_]), Restantes = [U],
    assertion(option_union(Ts, N, L, S, U, horse, rider)),
    assertion(Ecartees = [_-_]), forall(member(V-J, Ecartees), ( assertion(convention(J)), assertion(option_copresence(Ts, N, L, S, V, rider)) )),
    compile_cas(N, coord(horse, and, rider), C), C = compilation(_, _, T, _, _, St, _, _),
    assertion(T == classe), assertion(St == compilee),
    etablit(N, seul(horse), coord(horse, and, rider), R1), etablit(N, seul(rider), coord(horse, and, rider), R2),
    assertion(R1-R2 == oui-oui).

test(e2_positif_classe_or_se_lit_en_union) :-
    hote_classe(N), classe(coord(horse, or, rider), C), statut(C, St), raisons(C, Rs),
    assertion(St == compilee), assertion(\+ memberchk(lectures_en_desaccord(_), Rs)),
    etablit(N, seul(horse), coord(horse, or, rider), R1), etablit(N, seul(rider), coord(horse, or, rider), R2),
    assertion(R1-R2 == oui-oui).

test(e2_e7_limite_classe_une_liste_en_or_chaque_element_suffit) :-
    hote_classe(N),
    forall(member(X, [horse, dog, cat]), ( etablit(N, seul(X), liste(horse, dog, or, cat), R), assertion(X-R == X-oui) )).

test(e2_positif_scene_and_se_lit_en_coprésence_par_convention) :-
    hote_classe(N), compile_cas(N, coord_dansant(and), compilation(_, _, T, _, _, _, _, _)), assertion(T == scene),
    etablit(N, seul_dansant(man), coord_dansant(and), R1), etablit(N, seul_dansant(woman), coord_dansant(and), R2),
    assertion(R1-R2 == non-non),
    fichier_cas(N, coord_dansant(and), L, Ts),
    assertion(once(( ecartee(Ts, N, L, S, U, J), convention(J), option_union(Ts, N, L, S, U, man, woman) ))),
    assertion(\+ ( restante(Ts, N, L, S2, V), option_union(Ts, N, L, S2, V, man, woman) )).

test(e2_negatif_scene_or_se_lit_en_union_pas_en_copresence) :-
    hote_classe(N), compile_cas(N, coord_dansant(or), compilation(_, _, T, _, _, _, _, _)), assertion(T == scene),
    etablit(N, seul_dansant(man), coord_dansant(or), R1), etablit(N, seul_dansant(woman), coord_dansant(or), R2),
    assertion(R1-R2 == oui-oui).

test(e2_e7_limite_scene_une_liste_en_and_exige_chaque_element) :-
    hote_classe(N),
    compile_cas(N, liste_dansant, compilation(_, _, T, _, _, _, _, _)), assertion(T == scene),
    forall(member(X, [man, woman, child]), ( etablit(N, seul_dansant(X), liste_dansant, R), assertion(X-R == X-non) )).

test(e2_limite_coordination_imbriquee_garde_ses_options_de_langue) :-
    hote_verbal(N), fichier_cas(N, imbriquee(and), L, Ts),
    assertion(( restante(Ts, N, L, S, U), option_union(Ts, N, L, S, U, horse, donkey),
                restante(Ts, N, L, S, C), C \== U, option_copresence(Ts, N, L, S, C, donkey) )),
    compile_cas(N, imbriquee(and), Cp), statut(Cp, St), assertion(St == partielle), assertion(desaccord(Cp)).

test(e2_negatif_coordination_imbriquee_en_or_jamais_de_copresence) :-   % « or » exclut la coprésence (§ 4, G3)
    hote_verbal(N), fichier_cas(N, imbriquee(or), L, Ts),
    assertion(( member(lecture_fait(N, L, _, A, _), Ts), contient_ou_de(A, [type(_, horse), type(_, donkey)]) )),
    assertion(\+ ( member(lecture_fait(N, L, Ctx, B, _), Ts), requis(donkey, B),
                    \+ ( member(S=V, Ctx), ecartee(Ts, N, L, S, V, _) ) )).

:- end_tests(lectures_conventions).

renommer(X, Y, X, Y) :- !.
renommer(X, Y, T, T1) :- compound(T), !, T =.. [F|As], maplist(renommer(X, Y), As, As1), T1 =.. [F|As1].
renommer(_, _, T, T).
raison_de_lecture(lectures_en_desaccord(_)).
raison_de_lecture(aucune_lecture_admissible(_)).
raison_de_lecture(trop_de_lectures(_)).

% ================================================================================================================================
% P5 : l'arbre comme discours
% ================================================================================================================================

% les sites d'antécédent (dimension antecedent ; designe est admise par le § 13)
sites_antecedent(Ts, N, L, Ss) :-
    findall(S, ( member(lecture_site(N, L, S, D, _), Ts), memberchk(D, [antecedent, designe]) ), S0), sort(S0, Ss).
% le nom que porte une valeur (aucun : le référent nouveau, aucun atome ajouté)
noms_option(Ts, N, L, S, V, Noms) :-
    faits_option(Ts, N, L, S, V, Fs),
    findall(K, ( member(A-_, Fs), feuilles(A, As), member(nom(_, Ks), As), member(K, Ks) ), K0), sort(K0, Noms).
nom_restant(Ts, N, L, Nom) :- restante(Ts, N, L, S, V), noms_option(Ts, N, L, S, V, Ks), memberchk(Nom, Ks).
nom_ecarte(Ts, N, L, Nom, J) :- ecartee(Ts, N, L, S, V, J), noms_option(Ts, N, L, S, V, Ks), memberchk(Nom, Ks).
% la convention E3 : un site, une seule valeur restante, toutes les autres écartées par la convention déclarée
une_restante_les_autres_par_convention(Ts, N, L, S) :-
    sites_antecedent(Ts, N, L, Ss), assertion(Ss = [_]), Ss = [S],
    findall(V, restante(Ts, N, L, S, V), Rs), assertion(Rs = [_]),
    forall(ecartee(Ts, N, L, S, _, J), assertion(convention(J))).
sans_raison_de_lecture(C) :- raisons(C, Rs), \+ ( member(R, Rs), raison_de_lecture(R) ).

:- begin_tests(lectures_p5, [condition(base_disponible)]).

% 71H33 : le plus proche ancêtre qui nomme (71H3, « story of Saul's death ») ; plus loin 71H, « story of David »
test(e3_positif_toutes_les_personnes_en_options_et_la_plus_proche_par_convention) :-
    fichier_cas('71H33', weeping_for_his_death, L, Ts),
    une_restante_les_autres_par_convention(Ts, '71H33', L, S),
    assertion(once(member(lecture_site('71H33', L, S, _, [_, _, _]), Ts))),        % SAUL, DAVID, référent nouveau
    assertion(nom_restant(Ts, '71H33', L, 'SAUL')),
    assertion(( nom_ecarte(Ts, '71H33', L, 'DAVID', J), convention(J) )),
    assertion(( ecartee(Ts, '71H33', L, S, V, _), faits_option(Ts, '71H33', L, S, V, []) )),    % le référent nouveau
    % chaque nom est posé sur la variable du pronom, avec son identifiant de mot (rang 3)
    findall(X-M, ( member(lecture_fait('71H33', L, C, A, M), Ts), memberchk(S=_, C), feuilles(A, As), member(nom(X, _), As) ), XMs),
    assertion(XMs = [_, _|_]),
    findall(X, member(X-_, XMs), Xs0), sort(Xs0, Xs), assertion(Xs = [_]),
    forall(member(_-M, XMs), assertion(memberchk(mot(site(1, 1, 3), _, _, _, _, _), M))),
    compile_cas('71H33', weeping_for_his_death, Cp), suffisante(Cp, Su),
    assertion(nom_dans(Su, 'SAUL')), assertion(\+ nom_dans(Su, 'DAVID')),
    assertion(sans_raison_de_lecture(Cp)), assertion(bien_formees(Cp)).

test(e3_positif_deux_ancetres_feminins_le_plus_proche_seul) :-       % Callisto (92C3921), Diane plus haut
    compile_cas('92C39211', bathing_with_her_child, C), suffisante(C, S),
    assertion(nom_dans(S, 'CALLISTO')), assertion(\+ nom_dans(S, 'DIANA')), assertion(sans_raison_de_lecture(C)).

test(e3_limite_un_ancetre_proche_qui_ne_nomme_personne_est_passe) :-  % 71B34, puis 71B3 « story of Noah », puis 71B
    compile_cas('71B341', weeping_for_his_death, C), suffisante(C, S),
    assertion(nom_dans(S, 'NOAH')),
    forall(member(Autre, ['CAIN', 'SETH', 'ABRAHAM']), assertion(\+ nom_dans(S, Autre))).

test(e3_limite_l_accord_en_nombre_ne_fait_que_preferer) :-          % « their », un seul nom au singulier : pas d'exclusion
    compile_cas('71H33', tearing_their_clothes, C), suffisante(C, S),
    assertion(nom_dans(S, 'SAUL')), assertion(sans_raison_de_lecture(C)),
    fichier_cas('71H33', tearing_their_clothes, L, Ts),
    forall(member(lecture_exclu('71H33', L, _, J), Ts), assertion(\+ J = justif(accord, _, _))).

test(e3_limite_l_accord_en_genre_ne_fait_que_preferer) :-           % « il » et « elle » sous Suzanne : même référent
    forall(member(Cas, [il_se_promene, elle_se_promene]),
           ( fichier_cas('71P411', Cas, L, Ts),
             assertion(nom_restant(Ts, '71P411', L, 'SUZANNE')),
             forall(member(lecture_exclu('71P411', L, _, J), Ts), assertion(\+ J = justif(accord, _, _))),
             compile_cas('71P411', Cas, C), raisons(C, Rs), assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)) )).

test(e3_possessif_francais) :-
    compile_cas('71H33', pleurant_son_deuil, C), suffisante(C, S),
    assertion(nom_dans(S, 'SAUL')), assertion(\+ nom_dans(S, 'DAVID')), assertion(sans_raison_de_lecture(C)),
    fichier_cas('71P411', son_jardin, L, Ts),
    une_restante_les_autres_par_convention(Ts, '71P411', L, _),
    assertion(nom_restant(Ts, '71P411', L, 'SUZANNE')).

test(e3_negatif_un_antecedent_dans_le_libelle) :-                    % une personne par sa tête, ou un nom, avant le possessif
    forall(member(Cas, [man_weeping_for_his_death, goliath_weeping_for_his_death]),
           ( fichier_cas('71H33', Cas, L, Ts), sites_antecedent(Ts, '71H33', L, Ss), assertion(Cas-Ss == Cas-[]) )).

test(e3_negatif_premiere_personne) :-
    fichier_cas('71H33', weeping_for_my_death, L, Ts), sites_antecedent(Ts, '71H33', L, Ss), assertion(Ss == []).

test(e3_limite_un_nom_de_chose_avant_n_est_pas_un_antecedent) :-
    fichier_cas('71H33', tearing_clothes_weeping_for_his_death, L, Ts),
    assertion(nom_restant(Ts, '71H33', L, 'SAUL')).

test(e3_limite_une_personne_apres_le_possessif_n_est_pas_un_antecedent) :-
    fichier_cas('71H33', holding_his_sword_a_soldier, L, Ts),
    assertion(nom_restant(Ts, '71H33', L, 'SAUL')).

:- end_tests(lectures_p5).

% ================================================================================================================================
% Invariants métamorphiques
% ================================================================================================================================

graine_fixe(20261224).
:- dynamic graine_tiree/1.
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G0), integer(G0) -> G = G0
    ;   get_time(T), G is truncate(T * 1000) mod 1000000007 ).
:- initialization(( graine_variable(G), retractall(graine_tiree(_)), assertz(graine_tiree(G)),
                    format(user_error, "test_lectures_libelles_spec : graines 20261224 (fixe) et ~d (OEDIPAMAAS_GRAINE)~n", [G]) )).

taille(N) :- ( getenv('OEDIPAMAAS_N_ETAPE1', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 100 ).

% les marques d'un site du premier incrément (ou qui en approchent) : coordination, virgule, pronom, possessif, deux-points
marque_de_site(mot(_, F, _, U, Tr, _, R, _, _)) :-
    (   memberchk(R, [conj, cc]) -> true
    ;   U == 'CCONJ' -> true
    ;   memberchk('Poss'='Yes', Tr) -> true
    ;   memberchk('PronType'='Prs', Tr) -> true
    ;   memberchk(F, [',', ';', ':', '&', '/', and, or, et, ou]) ).
sans_site(N) :-
    forall(libelles_lus:partie(N, _, _, _, _, _, Ph),
           \+ ( member(phrase(Ms), Ph), member(M, Ms), marque_de_site(M) )).
coordonnee(N, L) :- libelles_lus:partie(N, L, _, _, _, _, Ph), member(phrase(Ms), Ph), member(mot(_, _, _, _, _, _, conj, _, _), Ms), !.

echantillon(Graine, N, L0, L) :- set_random(seed(Graine)), random_permutation(L0, P), ( length(L, N), append(L, _, P) -> true ; L = P ).

population(sans_site, Ls) :- findall(N-L, ( ancien(N, L, T, S, _, _, _, _), S \== aucune, memberchk(T, [scene, classe]), sans_site(N) ), Ls).
population(compilee_coordonnee, Ls) :-
    findall(N-L, ( ancien(N, L, T, S, _, compilee, _, _), S \== aucune, memberchk(T, [scene, classe]), coordonnee(N, L) ), Ls).
population(compilee_quelconque, Ls) :- findall(N-L, ( ancien(N, L, _, S, _, compilee, _, _), S \== aucune ), Ls).

% les lignes compilee avant qui portent une coordination sont peu nombreuses (249 sur la base d'avant) : toutes sont vérifiées
lignes(Pop, Graine, Ls) :-
    charger_la_base, charger_avant, population(Pop, P), P \== [],
    ( Pop == compilee_coordonnee -> Ls = P ; taille(N), echantillon(Graine, N, P, Ls) ).

% les raisons qui dépendent d'autres lignes (C8, C9) : une ligne sans site peut les gagner ou les perdre
raison_d_ensemble(collision_de_soeurs(_)).
raison_d_ensemble(divergence_des_langues).

identique(N-L) :-
    ancien(N, L, T, S, Ne, St, Rs, _),
    (   requetes_iconclass:compiler_avec_voisins(N, L, compilation(N, L, T1, S1, Ne1, St1, Rs1, _)) -> true ; fail ),
    T1 == T, S1 =@= S, Ne1 =@= Ne,
    exclude(raison_d_ensemble, Rs, A), exclude(raison_d_ensemble, Rs1, B), sort(A, As), sort(B, Bs), As == Bs,
    % le statut n'est comparé que si aucune raison d'ensemble n'est en jeu d'un côté ou de l'autre
    ( ( Rs \== A ; Rs1 \== B ) -> true ; St1 == St ).

% pas plus permissive (§ 7) : compilee => la nouvelle implique l'ancienne (indetermine = échec) ; partielle => une raison nommée
note(R) :- renforcement:note_de_compilation(R).
pas_plus_permissive(N-L, Verdict) :-
    ancien(N, L, _, requete(_, Fa), _, compilee, _, _),
    requetes_iconclass:compiler(N, L, compilation(N, L, _, S, Ne, St, Rs, _)),
    (   memberchk(trop_de_lectures(_), Rs)                     % § 13, E6 : la compilation d'avant à l'identique, partielle
    ->  ancien(N, L, _, Sa, Nea, _, _, _),
        ( St == partielle, S =@= Sa, Ne =@= Nea -> Verdict = devenue_partielle ; Verdict = violation(borne(St, S, Ne)) )
    ;   St == compilee
    ->  S = requete(_, F),
        ( F == Fa -> R = oui ; inclus_dans(L, F, Fa, R) ),
        ( R == oui -> Verdict = gardee ; Verdict = violation(compilee_non_incluse(R, S)) )
    ;   St == partielle
    ->  ( exclude(note, Rs, [_|_]) -> Verdict = devenue_partielle ; Verdict = violation(partielle_sans_raison) )
    ;   St == non_prise_en_charge, S == aucune, Rs \== []
    ->  Verdict = devenue_non_prise_en_charge
    ;   Verdict = violation(statut(St, Rs))
    ).

verifier_population(Pop, Graine) :-
    lignes(Pop, Graine, Ls),
    findall(K-V, ( member(K, Ls), ( catch(pas_plus_permissive(K, V), E, V = violation(exception(E))) -> true ; V = violation(echec) ) ), Vs),
    findall(K-V, ( member(K-V, Vs), V = violation(_) ), Viol),
    aggregate_all(count, member(_-devenue_partielle, Vs), Np), aggregate_all(count, member(_-gardee, Vs), Ng),
    length(Vs, Nt), length(Viol, Nv),
    format(user_error, "pas_plus_permissive ~w, graine ~d : ~d lignes, ~d gardees, ~d devenues partielles, ~d violations~n",
           [Pop, Graine, Nt, Ng, Np, Nv]),
    forall(limit(5, member(X, Viol)), format(user_error, "  ~q~n", [X])),
    Viol == [].

necessaire_projetee(N-L) :-
    requetes_iconclass:compiler(N, L, compilation(N, L, _, S, Ne, St, _, _)),
    St \== invalide,
    ( S == aucune -> true ; bien_formee_formule(S) ),
    ( Ne == aucune -> true
    ; bien_formee_formule(Ne), atomes_formule(Ne, As), forall(member(A, As), ( functor(A, F, _), memberchk(F, [type, nom, genre, evenement]) )) ).

:- begin_tests(lectures_metamorphique, [condition(avant_disponible)]).

test(une_ligne_sans_site_reste_identique_graine_fixe) :-
    graine_fixe(G), lignes(sans_site, G, Ls), exclude(identique, Ls, Ecarts),
    length(Ls, Nt), length(Ecarts, Ne), format(user_error, "lignes sans site : ~d, ecarts : ~d ~q~n", [Nt, Ne, Ecarts]),
    assertion(Ecarts == []).

test(une_ligne_sans_site_reste_identique_graine_variable) :-
    graine_tiree(G), lignes(sans_site, G, Ls), exclude(identique, Ls, Ecarts), assertion(Ecarts == []).

test(pas_plus_permissive_lignes_coordonnees_toutes) :-
    graine_fixe(G), assertion(verifier_population(compilee_coordonnee, G)).

test(pas_plus_permissive_echantillon_graine_fixe) :-
    graine_fixe(G), assertion(verifier_population(compilee_quelconque, G)).

test(pas_plus_permissive_echantillon_graine_variable) :-
    graine_tiree(G), assertion(verifier_population(compilee_quelconque, G)).

test(necessaire_toujours_projetee_et_jamais_invalide) :-
    graine_tiree(G), lignes(compilee_coordonnee, G, Ls), exclude(necessaire_projetee, Ls, Ecarts), assertion(Ecarts == []).

:- end_tests(lectures_metamorphique).
