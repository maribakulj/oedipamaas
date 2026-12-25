:- encoding(utf8).
/*  La règle `pivot_sens_a_sens_0_2` du pivot de DBnary : un sens français vers un synset, ou rien au premier rang.
    Source des attentes : docs/PIVOT_SENS_A_SENS.md (§§ 2 à 5 et précisions 0.2.1 du § 3 ; invariants I1 à I7 ; précision 0.3.2
    du § 3 bis pour un jugement sur un couple de rang 2 : erreur de configuration, qui remplace la lecture 0.2.1 « violation
    INV-J1 ») et, pour le jugement qui vise une relation absente, docs/SPECIFICATION_K.md (§ 6.4, INV-J1). Aucune attente n'est tirée de la sortie de la
    modification. La seule valeur gelée (I4) est la sortie du transformer d'AVANT la modification (origin/main), que la spécification
    désigne comme référence du comportement par défaut. Données : toutes synthétiques et inventées.

    Interface supposée : transformer:transformer(Cfg, Termes, Resultat), option config(regle_pivot_dbnary, R). Ce qui dépend de la
    forme concrète d'un alignement est isolé dans la section « forme des termes ».

    Lectures retenues quand la spécification ne fixe pas un détail (marquées « LECTURE : » à côté des tests) :
      L1  (précision 0.2.1) au rang 2, Via est celle de la règle 0.1 pour le couple ; au rang 1, ce sont les traductions de cette même
          liste (donc qui donnent le synset) attachées à un sens qui le détermine, puis les termes determination/2. Une traduction
          attachée à la fois à un sens déterminant et à un sens non déterminant est citée (§ 3 ; I3 l'exige quand elle justifie) ;
      L2  un sens cité par une traduction mais absent de la liste `sens` de l'entrée française n'est pas « un sens de E » ;
      L3  les formes écrites d'une même traduction sont des formes distinctes pour la convergence ;
      L4  un sens déterminé suffit, même si une forme sans rapport du même sens est polysémique (définition littérale de
          accord:determination/3) ;
      L5  le manifeste « nomme la règle » : l'atome de la règle figure dans un de ses termes (la forme du terme est libre).

    Générateur : graine fixée 2512, et graine variable OEDIPAMAAS_GRAINE (entier ; 7 par défaut).  */
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/flux').
:- use_module('../../oedipamaas/k/transformer').
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/cles').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(sha)).
:- use_module(library(occurs)).

:- discontiguous scenario/3.

:- dynamic ici_/1, a_nettoyer/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(forall(retract(a_nettoyer(D)), catch(delete_directory_and_contents(D), _, true))).

regle_01(pivot_traduction_anglaise_0_1).
regle_02(pivot_sens_a_sens_0_2).
methode_01(alignement_automatique(pivot_traduction_anglaise_0_1)).
methode_r1(alignement_automatique(pivot_sens_a_sens_0_2)).
methode_r2(alignement_automatique(pivot_forme_seule_0_2)).

% =================================================================================================================================
% Forme des termes (à ajuster ici si l'interface diffère sur un détail de forme)
% =================================================================================================================================

% al(Id, Ress, Version, E, Pivot, VPivot, C, Methode, Statut, Via)
alignement_de(Res, al(Id, R, V, E, P, VP, C, M, S, Via)) :- member(alignement(Id, R, V, E, P, VP, C, M, S, Via), Res).
alignements_db(Res, Als) :- findall(A, ( alignement_de(Res, A), A = al(_, dbnary_fr, _, _, _, _, _, _, _, _) ), Als).

rang_de(al(_, _, _, _, _, _, _, M, S, _), Rang) :-
    (   methode_r1(M), S == proposee -> Rang = 1
    ;   methode_r2(M), S == rang_inferieur -> Rang = 2
    ;   Rang = autre
    ).

% les termes determination(S, J) de Via, et les traductions
via_determinations(Via, Ds) :- findall(determination(S, J), member(determination(S, J), Via), Ds0), sort(Ds0, Ds).
via_traductions(Via, Trs) :- findall(T, ( member(T, Via), T \= determination(_, _) ), Ts0), sort(Ts0, Trs).

couples_rang(Res, Rang, Cs) :-
    alignements_db(Res, Als),
    findall(E-C, ( member(A, Als), rang_de(A, Rang), A = al(_, _, _, E, _, _, C, _, _, _) ), Cs0), sort(Cs0, Cs).
couples_db(Res, Cs) :-
    alignements_db(Res, Als),
    findall(E-C, member(al(_, _, _, E, _, _, C, _, _, _), Als), Cs0), sort(Cs0, Cs).

relations_db(Res, Rs) :-
    findall(r(E, C, M, P), member(relation(_, lexicalisation, [e(dbnary_fr, _, E), C], M, _, P), Res), Rs0), sort(Rs0, Rs).

votes(Res, Vs) :- findall(vote(Id, K, C, Es, Fs, St), member(vote(Id, K, C, Es, Fs, St), Res), Vs0), sort(Vs0, Vs).
couples_votes(Res, Cs) :-
    findall(E-C, ( member(vote(_, _, C, Es, _, _), Res), member(e(dbnary_fr, _, E), Es) ), Cs0), sort(Cs0, Cs).

% =================================================================================================================================
% Construction des entrées synthétiques
% =================================================================================================================================

prov_de(X, prov(f, bloc(X), X)).

concept_n(N, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-n', [N]).
concept_v(N, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-v', [N]).
numero(C, N) :- atom_concat('wn30:', Reste, C), sub_atom(Reste, 0, 8, _, A), atom_number(A, N).

lemme(Lemme, Cat, N, entree(wordnet30, '3.0', Id, Lemme, P, [concept-C, categorie-Cat, langue-en, lex_id-0])) :-
    (   Cat == n -> concept_n(N, C) ; concept_v(N, C) ),
    format(atom(Id), '~w/~w', [C, Lemme]), prov_de(Id, P).

% l'inventaire commun aux scénarios (Lemme-Synsets nominaux)
inventaire_base([ mo1-[1], mo2-[2],
                  poa-[10, 11], pob-[11, 12], poc-[12, 13], pod-[30, 31], pom-[1, 50],
                  dua-[20, 21], dub-[20, 21],
                  big_cat-[40],
                  'Mixte'-[60], mixte-[60],                    % deux graphies, un seul synset : W n'a qu'un synset
                  'Ambi'-[61], ambi-[62],                      % deux graphies, deux synsets : polysémique
                  nv-[70] ]).
wordnet_base(Es) :-
    inventaire_base(I),
    findall(E, ( member(L-Ns, I), member(N, Ns), lemme(L, n, N, E) ), Es0),
    lemme(nv, v, 71, EV),                                      % « nv » a aussi un synset verbal, hors de l'inventaire nominal
    append(Es0, [EV], Es).

% une entrée française (sens : les ws_ de l'entrée)
fr(E, Lab, Sens, X) :- fr(E, E, Lab, noun, Sens, X).
fr(E, Iri, Lab, Cat, Sens, entree(dbnary_fr, v1, E, Lab, prov(f, bloc(Iri), E),
                                  [categorie-Cat, categorie_dbnary-'-nom-', langue-fr, nombre_de_sens-N, sens-Sens])) :-
    length(Sens, N).
% une traduction anglaise de l'entrée d'IRI Iri, attachée aux sens Ss
tr(Tr, Forme, Iri, Ss, entree(dbnary_fr, v1, Tr, Forme, P, [langue-en, traduction_de-Iri, sens-Ss])) :- prov_de(Tr, P).

ressources([ ressource(wordnet30, '3.0', l, wordnet, s, d), ressource(dbnary_fr, v1, l, dbnary, s, d),
             ressource(wolf, w1, l, wolf, s, d), ressource(aat, a1, l, thesaurus, s, d) ]).
% un appui WOLF qui garantit qu'il y a toujours au moins un alignement et un vote (exiger_non_vide, INV-E1), indépendamment de DBnary
lest(entree(wolf, w1, '99999999-n/lest', lest, P, [concept-'wn30:99999999-n', categorie-n, langue-fr])) :- prov_de(lest, P).

termes(Wn, Fr, Tr, Extra, Termes) :-
    ressources(R), lest(L),
    append([R, Wn, [L], Extra, Fr, Tr], Termes).
termes(Fr, Tr, Termes) :- wordnet_base(W), termes(W, Fr, Tr, [], Termes).

cfg_defaut([config(pivot, wordnet30)]).
cfg(R, [config(pivot, wordnet30), config(regle_pivot_dbnary, R)]).

lancer_defaut(T, Res) :- cfg_defaut(C), transformer:transformer(C, T, Res), !.
lancer_01(T, Res) :- regle_01(R), cfg(R, C), transformer:transformer(C, T, Res), !.
lancer_02(T, Res) :- regle_02(R), cfg(R, C), transformer:transformer(C, T, Res), !.

% =================================================================================================================================
% Modèle de référence, écrit d'après le § 2 (indépendant du code testé et de accord.pl)
% =================================================================================================================================

francaises(T, Es) :-
    findall(E-fr(Iri, Sens), ( member(entree(dbnary_fr, _, E, _, prov(_, bloc(Iri), _), A), T), memberchk(langue-fr, A),
                              memberchk(categorie-noun, A), memberchk(sens-Sens, A) ), Es0),
    sort(Es0, Es).
traductions(T, Ts) :-
    findall(t(Tr, K, Iri, Ss), ( member(entree(dbnary_fr, _, Tr, F, _, A), T), memberchk(langue-en, A),
                                 memberchk(traduction_de-Iri, A), memberchk(sens-Ss, A), cle_recherche(F, K) ), Ts0),
    sort(Ts0, Ts).
% l'inventaire nominal de WordNet : clé -> synsets (les traits de soulignement du lemme sont des espaces)
inventaire(T, Inv) :-
    findall(K-C, ( member(entree(wordnet30, _, _, L, _, A), T), memberchk(categorie-n, A), memberchk(concept-C, A),
                   atomic_list_concat(Ms, '_', L), atomic_list_concat(Ms, ' ', L2), cle_recherche(L2, K) ), Ps0),
    sort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Inv).

% les couples de la règle 0.1 : E-C, et les traductions qui donnent C (Via de la 0.1)
ref_01(T, Couples) :-
    francaises(T, Es), traductions(T, Ts), inventaire(T, Inv),
    findall((E-C)-Tr, ( member(E-fr(Iri, _), Es), member(t(Tr, K, Iri, _), Ts), get_assoc(K, Inv, Cs), member(C, Cs) ), P0),
    sort(P0, P), group_pairs_by_key(P, Couples).

% les clés des formes anglaises attachées au sens S de l'entrée d'IRI Iri (Ks du § 2)
ks(T, Iri, S, Ks) :- traductions(T, Ts), findall(K, ( member(t(_, K, Iri, Ss), Ts), memberchk(S, Ss) ), Ks0), sort(Ks0, Ks).

% D(S) : mono(W) ou convergence(A, B), § 2
determines(Ks, Inv, D) :-
    findall(C, ( member(W, Ks), get_assoc(W, Inv, [C]) ), M),
    findall(C, ( member(A, Ks), member(B, Ks), A @< B, get_assoc(A, Inv, CA), get_assoc(B, Inv, CB),
                 ord_intersection(CA, CB, [C]) ), V),
    append(M, V, D0), sort(D0, D).

% les triplets (E, C, S) tels que le sens S de E détermine C
ref_determinations(T, L) :-
    francaises(T, Es), inventaire(T, Inv),
    findall(d(E, C, S), ( member(E-fr(Iri, Sens), Es), member(S, Sens), ks(T, Iri, S, Ks), determines(Ks, Inv, [C]) ), L0),
    sort(L0, L).

% Via attendue au rang 1 (0.2.1, L1) : les traductions du couple attachées à un sens qui détermine ce synset
ref_via_rang_1(T, E, C, Via) :-
    francaises(T, Es), traductions(T, Ts), inventaire(T, Inv), ref_determinations(T, Ref),
    memberchk(E-fr(Iri, _), Es),
    findall(Tr, ( member(t(Tr, K, Iri, Ss), Ts), get_assoc(K, Inv, Cs), memberchk(C, Cs),
                  member(S, Ss), memberchk(d(E, C, S), Ref) ), L0),
    sort(L0, Via).

ref_rangs(T, R1, R2, C01) :-
    ref_01(T, P), pairs_keys(P, C01),
    ref_determinations(T, D),
    findall(E-C, ( member(E-C, C01), memberchk(d(E, C, _), D) ), R1),
    ord_subtract(C01, R1, R2).

% =================================================================================================================================
% Le contrôle des invariants d'une sortie 0.2 contre la sortie 0.1 sur les mêmes termes : liste des violations
% =================================================================================================================================

violations(T, R01, R02, Vs) :-
    couples_db(R01, C01), couples_rang(R02, 1, R1), couples_rang(R02, 2, R2), couples_rang(R02, autre, Autres),
    findall(V, violation(T, R01, R02, C01, R1, R2, Autres, V), Vs0), sort(Vs0, Vs).

violation(_, _, _, _, _, _, Autres, ni_rang_1_ni_rang_2(C)) :- member(C, Autres).
violation(_, _, _, C01, R1, _, _, i1_rang_1_hors_de_la_0_1(C)) :- member(C, R1), \+ ord_memberchk(C, C01).
violation(_, _, _, C01, R1, R2, _, i2_union_differente_de_la_0_1(Manque, Ajout)) :-
    ord_union(R1, R2, U), ord_subtract(C01, U, Manque), ord_subtract(U, C01, Ajout), \+ (Manque == [], Ajout == []).
violation(_, _, _, _, R1, R2, _, i2_rangs_non_disjoints(C)) :- ord_intersection(R1, R2, I), member(C, I).
violation(_, _, R02, _, _, _, _, couple_en_double) :-
    alignements_db(R02, Als), findall(E-C, member(al(_, _, _, E, _, _, C, _, _, _), Als), L), msort(L, M), sort(L, S), M \== S.
violation(_, _, R02, _, _, _, _, identifiants_d_alignement_en_double) :-
    findall(I, alignement_de(R02, al(I, _, _, _, _, _, _, _, _, _)), L), msort(L, M), sort(L, S), M \== S.
violation(_, R01, R02, _, _, _, _, champs_de_l_alignement_differents_de_la_0_1(X)) :-
    champs(R01, A), champs(R02, B), A \== B, ord_symdiff(A, B, X).
% relations : exactement les couples de rang 1, une par couple, de méthode 0.2 (§ 3)
violation(_, _, R02, _, R1, _, _, relations_differentes_du_rang_1(Rc)) :-
    relations_db(R02, Rs), findall(E-C, member(r(E, C, _, _), Rs), Rc0), sort(Rc0, Rc), Rc \== R1.
violation(_, _, R02, _, _, _, _, relation_de_methode_inattendue(E-C, M)) :-
    relations_db(R02, Rs), member(r(E, C, M, _), Rs), \+ methode_r1(M).
violation(_, R01, R02, _, R1, _, _, provenance_des_relations) :-
    relations_db(R01, A0), findall(E-C-P, ( member(r(E, C, _, P), A0), ord_memberchk(E-C, R1) ), A1), sort(A1, A),
    relations_db(R02, B0), findall(E-C-P, member(r(E, C, _, P), B0), B1), sort(B1, B), A \== B.
% votes : ceux de la 0.1 dont on retire les entrées des couples de rang 2 (§ 3)
violation(_, R01, R02, _, _, R2, _, votes_inattendus(Attendus, Lus)) :-
    votes(R01, V01), votes_sans(V01, R2, Attendus), votes(R02, Lus), Attendus \== Lus.
violation(_, _, R02, _, R1, _, _, votes_dbnary_differents_du_rang_1(Cv)) :-
    couples_votes(R02, Cv), Cv \== R1.
% rang 2 : aucune justification de détermination ; L1 (0.2.1) : Via = Via de la 0.1
violation(_, _, R02, _, _, _, _, rang_2_avec_determination(E-C)) :-
    alignements_db(R02, Als), member(A, Als), rang_de(A, 2), A = al(_, _, _, E, _, _, C, _, _, Via), via_determinations(Via, [_|_]).
violation(_, R01, R02, _, _, _, _, via_rang_2_differente_de_la_0_1(E-C, Att, Lu)) :-
    alignements_db(R02, Als), member(A, Als), rang_de(A, 2), A = al(_, _, _, E, _, _, C, _, _, Via), sort(Via, Lu),
    alignements_db(R01, Als1), memberchk(al(_, _, _, E, _, _, C, _, _, Via1), Als1), sort(Via1, Att), Att \== Lu.
% rang 1 (0.2.1) : les seules traductions d'un sens déterminant, puis les determination/2
violation(T, _, R02, _, _, _, _, via_rang_1_differente(E-C, Att, Lu)) :-
    alignements_db(R02, Als), member(A, Als), rang_de(A, 1), A = al(_, _, _, E, _, _, C, _, _, Via),
    via_traductions(Via, Lu), ref_via_rang_1(T, E, C, Att), Att \== Lu.
violation(_, _, R02, _, _, _, _, traduction_apres_une_determination(E-C, Via)) :-
    alignements_db(R02, Als), member(A, Als), rang_de(A, 1), A = al(_, _, _, E, _, _, C, _, _, Via),
    append(_, [determination(_, _)|Apres], Via), member(X, Apres), X \= determination(_, _).
% I3 et § 3 : justifications du rang 1
violation(T, _, R02, _, _, _, _, V) :- violation_i3(T, R02, V).

champs(Res, L) :-
    findall(c(R, V, E, P, VP, C), alignement_de(Res, al(_, R, V, E, P, VP, C, _, _, _)), L0), sort(L0, L).

votes_sans(V01, R2, V) :-
    findall(vote(Id, K, C, Es1, Fs1, St),
            ( member(vote(Id, K, C, Es, _, St), V01),
              exclude({C, R2}/[e(dbnary_fr, _, E)]>>memberchk(E-C, R2), Es, Es1), Es1 \== [],
              findall(F, ( member(e(R, _, _), Es1), famille(R, F) ), Fs0), sort(Fs0, Fs1) ),
            V0),
    sort(V0, V).
famille(R, F) :- ressources(Rs), memberchk(ressource(R, _, _, F, _, _), Rs).

violation_i3(T, R02, V) :-
    francaises(T, Es), traductions(T, Ts), inventaire(T, Inv), ref_determinations(T, Ref),
    alignements_db(R02, Als), member(A, Als), rang_de(A, 1), A = al(_, _, _, E, _, _, C, _, _, Via),
    memberchk(E-fr(Iri, Sens), Es),
    via_determinations(Via, Ds), via_traductions(Via, TrsVia),
    (   Ds == [], V = i3_rang_1_sans_justification(E-C)
    ;   member(determination(S, J), Ds),
        \+ justification_valide(T, Ts, Inv, Iri, Sens, TrsVia, C, S, J),
        V = i3_justification_invalide(E-C, determination(S, J))
    ;   member(d(E, C, S), Ref), \+ member(determination(S, _), Ds),
        V = sens_determinant_absent_de_via(E-C, S)
    ).

justification_valide(T, Ts, Inv, Iri, Sens, TrsVia, C, S, J) :-
    memberchk(S, Sens),
    % les traductions citées dans Via ET attachées à S
    findall(K, ( member(Tr, TrsVia), member(t(Tr, K, Iri, Ss), Ts), memberchk(S, Ss) ), Kc0), sort(Kc0, Kc),
    ks(T, Iri, S, Ka),
    accord:determination(Ka, Inv, determine(C, _)),
    accord:determination(Kc, Inv, determine(C, _)),
    (   J = mono(W) -> memberchk(W, Kc), get_assoc(W, Inv, [C])
    ;   J = convergence(A, B) -> memberchk(A, Kc), memberchk(B, Kc), A \== B,
        get_assoc(A, Inv, CA), get_assoc(B, Inv, CB), ord_intersection(CA, CB, [C])
    ).

% =================================================================================================================================
% Les scénarios : scenario(Nom, Francaises, Traductions) ; leurs attentes sont écrites à la main d'après le § 2
% =================================================================================================================================

attendu_nombres(L, N) :- findall(E-X, ( member(E-C, L), numero(C, X) ), N0), sort(N0, N).

obtenu(Nom, obtenu(R1, R2, Autres)) :-
    scenario(Nom, Fr, Tr), termes(Fr, Tr, T), lancer_02(T, Res),
    couples_rang(Res, 1, A), couples_rang(Res, 2, B), couples_rang(Res, autre, C),
    attendu_nombres(A, R1), attendu_nombres(B, R2), attendu_nombres(C, Autres).

sortie(Nom, Res) :- scenario(Nom, Fr, Tr), termes(Fr, Tr, T), lancer_02(T, Res).

% les justifications d'un couple, hors de tout détail d'ordre
dets(Nom, E, N, Ds) :-
    sortie(Nom, Res), alignements_db(Res, Als), concept_n(N, C),
    memberchk(al(_, _, _, E, _, _, C, _, _, Via), Als), via_determinations(Via, Ds).

scenario(mono_attachee, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1).
scenario(mono_sans_sens, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [], T1).
scenario(mono_entree_sans_aucun_sens, [F], [T1]) :-
    fr(e1, mot, [], F), tr(t1, mo1, e1, [], T1).
scenario(convergence, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [s1], T2).
scenario(deux_synsets_communs, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, dua, e1, [s1], T1), tr(t2, dub, e1, [s1], T2).
scenario(intersection_vide, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, pod, e1, [s1], T2).
scenario(polysemique_seule, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1).
scenario(convergence_dont_une_sans_sens, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [], T2).
scenario(sens_differents, [F], [T1, T2]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [s2], T2).
scenario(divergence_mono, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1), tr(t2, mo2, e1, [s1], T2).
scenario(divergence_mono_convergence, [F], [T1, T2, T3]) :-
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1), tr(t2, poa, e1, [s1], T2), tr(t3, pob, e1, [s1], T3).
scenario(divergence_de_convergences, [F], [T1, T2, T3]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [s1], T2), tr(t3, poc, e1, [s1], T3).
scenario(un_sens_determine_un_autre_non, [F], [T1, T2]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pod, e1, [s2], T2).
scenario(determine_par_un_autre_sens, [F], [T1, T2, T3]) :-      % s1 diverge ; s2 détermine mo1 : le couple (e1, 1) est au rang 1
    fr(e1, mot, [s1, s2], F), tr(t1, mo1, e1, [s1, s2], T1), tr(t2, mo2, e1, [s1], T2), tr(t3, mo1, e1, [s2], T3).
scenario(deux_sens_determinants, [F], [T1, T2]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, mo1, e1, [s1], T1), tr(t2, mo1, e1, [s2], T2).
scenario(traduction_a_deux_sens, [F], [T1, T2]) :-             % t1 (poa) est attachée à s1 et s2 ; pob seulement à s2
    fr(e1, mot, [s1, s2], F), tr(t1, poa, e1, [s1, s2], T1), tr(t2, pob, e1, [s2], T2).
scenario(mono_et_polysemique_sans_rapport, [F], [T1, T2]) :-    % LECTURE L4
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pod, e1, [s1], T2).
scenario(mono_et_convergence_sur_le_meme_synset, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pom, e1, [s1], T2).
scenario(lemme_a_soulignement_et_cle_pliee, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, 'BIG  Cat', e1, [s1], T1).
scenario(verbe_hors_de_l_inventaire, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, nv, e1, [s1], T1).
scenario(deux_graphies_un_synset, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, 'MIXTE', e1, [s1], T1).
scenario(deux_graphies_deux_synsets, [F], [T1]) :-
    fr(e1, mot, [s1], F), tr(t1, ambi, e1, [s1], T1).
scenario(meme_cle_repetee, [F], [T1, T2]) :-                   % deux traductions, une seule clé : pas de convergence
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, 'POA', e1, [s1], T2).
scenario(entree_verbale, [V], [T1]) :-
    fr(ev, ev, mot, verb, [s1], V), tr(t1, mo1, ev, [s1], T1).
scenario(entree_adjectivale, [V], [T1]) :-
    fr(ea, ea, mot, adj, [s1], V), tr(t1, mo1, ea, [s1], T1).
scenario(entree_sans_traduction, [F, G], [T1]) :-
    fr(e1, mot, [s1], F), fr(e2, autre, [s2], G), tr(t1, mo1, e2, [s2], T1).
scenario(traduction_non_anglaise, [F], [T1, G]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1),
    prov_de(tde, P), G = entree(dbnary_fr, v1, tde, pob, P, [langue-de, traduction_de-e1, sens-[s1]]).
scenario(deux_entrees_distinctes, [F, G], [T1, T2]) :-         % aucune convergence entre deux entrées
    fr(e1, mot, [s1], F), fr(e2, autre, [s2], G), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e2, [s2], T2).
scenario(entree_a_plusieurs_etiquettes, [F, G], [T1]) :-       % IRI/forme : les traductions sont celles de l'IRI de l'entrée lue
    fr('iri:x/un', 'iri:x', un, noun, [s1], F), fr('iri:x/deux', 'iri:x', deux, noun, [s1], G),
    tr(t1, mo1, 'iri:x', [s1], T1).
scenario(trois_formes_une_hors_jeu, [F], [T1, T2, T3]) :-
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [s1], T2), tr(t3, pod, e1, [s1], T3).
scenario(sens_inconnu_de_l_entree, [F], [T1]) :-               % LECTURE L2
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s9], T1).
% précisions 0.2.1 : une traduction polysémique d'un sens NON déterminant a le synset qu'un autre sens détermine
scenario(polysemique_d_un_sens_non_determinant, [F], [T1, T2]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pom, e1, [s2], T2).
scenario(convergence_et_polysemique_d_un_autre_sens, [F], [T1, T2, T3]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [s1], T2), tr(t3, poa, e1, [s2], T3).
scenario(traduction_sans_sens_partage_le_synset, [F], [T1, T2]) :-
    fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pom, e1, [], T2).
scenario(traduction_a_deux_formes, [F], [T1, T2]) :-           % LECTURE L3 : une seule traduction t1, deux formes écrites
    fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t1, pob, e1, [s1], T2).

% =================================================================================================================================
via_de(Nom, N, Via) :-
    sortie(Nom, Res), alignements_db(Res, Als), concept_n(N, C),
    memberchk(al(_, _, _, e1, _, _, C, _, _, Via0), Als), msort(Via0, Via).

:- begin_tests(pivot_via).

% positif / négatif (0.2.1) : la traduction polysémique du sens non déterminant n'est pas dans Via du rang 1
test(traduction_d_un_sens_non_determinant_est_exclue_du_rang_1, [true(Via == [t1, determination(s1, mono(mo1))])]) :-
    via_de(polysemique_d_un_sens_non_determinant, 1, Via).
test(les_rangs_du_cas, [true(O == obtenu([e1-1], [e1-50], []))]) :- obtenu(polysemique_d_un_sens_non_determinant, O).
test(son_autre_synset_reste_au_rang_2_avec_sa_traduction, [true(Via == [t2])]) :-
    via_de(polysemique_d_un_sens_non_determinant, 50, Via).
test(la_meme_regle_vaut_pour_une_convergence, [true(Via == [t1, t2, determination(s1, convergence(poa, pob))])]) :-
    via_de(convergence_et_polysemique_d_un_autre_sens, 11, Via).
test(au_rang_2_via_garde_les_traductions_de_tous_les_sens, [true(Via == [t1, t3])]) :-
    via_de(convergence_et_polysemique_d_un_autre_sens, 10, Via).
% témoin : la traduction polysémique du sens DÉTERMINANT est citée
test(traduction_polysemique_du_sens_determinant_est_citee, [true(Via == [t1, t2, determination(s1, mono(mo1))])]) :-
    via_de(mono_et_convergence_sur_le_meme_synset, 1, Via).
% cas limites : traduction sans sens ; traduction du sens déterminant qui n'a pas le synset ; traduction à deux sens
test(une_traduction_sans_sens_n_est_pas_citee_au_rang_1, [true(Via == [t1, determination(s1, mono(mo1))])]) :-
    via_de(traduction_sans_sens_partage_le_synset, 1, Via).
test(une_traduction_qui_ne_donne_pas_le_synset_n_est_pas_citee, [true(Via == [t1, determination(s1, mono(mo1))])]) :-
    via_de(mono_et_polysemique_sans_rapport, 1, Via).
test(une_traduction_a_deux_sens_dont_un_determinant_est_citee,
     [true(Via == [t1, t2, determination(s2, convergence(poa, pob))])]) :- via_de(traduction_a_deux_sens, 11, Via).
test(deux_sens_determinants_leurs_deux_traductions,
     [true(Via == [t1, t2, determination(s1, mono(mo1)), determination(s2, mono(mo1))])]) :-
    via_de(deux_sens_determinants, 1, Via).

:- end_tests(pivot_via).

:- begin_tests(pivot_rang).

% --- traduction monosémique attachée à un sens : rang 1, mono ------------------------------------------------------------------
test(mono_attachee_est_au_rang_1, [true(O == obtenu([e1-1], [], []))]) :- obtenu(mono_attachee, O).
test(mono_attachee_est_justifiee_par_mono, [true(D == [determination(s1, mono(mo1))])]) :- dets(mono_attachee, e1, 1, D).
test(traduction_monosemique_sans_sens_reste_au_rang_2, [true(O == obtenu([], [e1-1], []))]) :- obtenu(mono_sans_sens, O).
test(entree_sans_aucun_sens_reste_au_rang_2, [true(O == obtenu([], [e1-1], []))]) :- obtenu(mono_entree_sans_aucun_sens, O).

% --- convergence de deux formes d'un même sens ---------------------------------------------------------------------------------
test(un_seul_synset_commun_est_au_rang_1, [true(O == obtenu([e1-11], [e1-10, e1-12], []))]) :- obtenu(convergence, O).
test(convergence_justifiee, [true(D == [determination(s1, convergence(poa, pob))])]) :- dets(convergence, e1, 11, D).
test(deux_synsets_communs_ne_determinent_rien, [true(O == obtenu([], [e1-20, e1-21], []))]) :- obtenu(deux_synsets_communs, O).
test(aucun_synset_commun_ne_determine_rien, [true(O == obtenu([], [e1-10, e1-11, e1-30, e1-31], []))]) :-
    obtenu(intersection_vide, O).
test(troisieme_forme_sans_rapport_ne_defait_pas_la_convergence, [true(O == obtenu([e1-11], [e1-10, e1-12, e1-30, e1-31], []))]) :-
    obtenu(trois_formes_une_hors_jeu, O).
test(une_forme_repetee_ne_converge_pas_avec_elle_meme, [true(O == obtenu([], [e1-10, e1-11], []))]) :- obtenu(meme_cle_repetee, O).
% LECTURE L3
test(deux_formes_ecrites_d_une_traduction_convergent, [true(O == obtenu([e1-11], [e1-10, e1-12], []))]) :-
    obtenu(traduction_a_deux_formes, O).

% --- traduction polysémique seule, traductions sans sens -----------------------------------------------------------------------
test(polysemique_seule_met_tous_ses_synsets_au_rang_2, [true(O == obtenu([], [e1-10, e1-11], []))]) :- obtenu(polysemique_seule, O).
test(une_traduction_sans_sens_ne_participe_pas_a_la_convergence, [true(O == obtenu([], [e1-10, e1-11, e1-12], []))]) :-
    obtenu(convergence_dont_une_sans_sens, O).

% --- la convergence est par sens ------------------------------------------------------------------------------------------------
test(deux_sens_differents_ne_convergent_pas, [true(O == obtenu([], [e1-10, e1-11, e1-12], []))]) :- obtenu(sens_differents, O).
test(deux_entrees_differentes_ne_convergent_pas,
     [true(O == obtenu([], [e1-10, e1-11, e2-11, e2-12], []))]) :- obtenu(deux_entrees_distinctes, O).
test(une_traduction_attachee_a_deux_sens_compte_pour_les_deux, [true(O == obtenu([e1-11], [e1-10, e1-12], []))]) :-
    obtenu(traduction_a_deux_sens, O).
test(la_convergence_du_second_sens_est_attribuee_au_second_sens, [true(D == [determination(s2, convergence(poa, pob))])]) :-
    dets(traduction_a_deux_sens, e1, 11, D).
% LECTURE L2
test(un_sens_absent_de_l_entree_ne_determine_rien, [true(O == obtenu([], [e1-1], []))]) :- obtenu(sens_inconnu_de_l_entree, O).

% --- divergence -----------------------------------------------------------------------------------------------------------------
test(deux_mono_divergents_aucun_rang_1, [true(O == obtenu([], [e1-1, e1-2], []))]) :- obtenu(divergence_mono, O).
test(mono_contre_convergence_aucun_rang_1, [true(O == obtenu([], [e1-1, e1-10, e1-11, e1-12], []))]) :-
    obtenu(divergence_mono_convergence, O).
test(deux_convergences_divergentes_aucun_rang_1, [true(O == obtenu([], [e1-10, e1-11, e1-12, e1-13], []))]) :-
    obtenu(divergence_de_convergences, O).
% LECTURE L4
test(mono_determine_meme_avec_une_polysemique_sans_rapport, [true(O == obtenu([e1-1], [e1-30, e1-31], []))]) :-
    obtenu(mono_et_polysemique_sans_rapport, O).
test(mono_et_convergence_sur_le_meme_synset_la_justification_est_la_premiere,
     [true(D == [determination(s1, mono(mo1))])]) :- dets(mono_et_convergence_sur_le_meme_synset, e1, 1, D).

% --- plusieurs sens -------------------------------------------------------------------------------------------------------------
test(un_sens_determine_un_autre_non, [true(O == obtenu([e1-1], [e1-30, e1-31], []))]) :- obtenu(un_sens_determine_un_autre_non, O).
test(un_sens_divergent_n_empeche_pas_un_autre_de_determiner, [true(O == obtenu([e1-1], [e1-2], []))]) :-
    obtenu(determine_par_un_autre_sens, O).
test(le_sens_divergent_n_est_pas_cite_comme_justification, [true(D == [determination(s2, mono(mo1))])]) :-
    dets(determine_par_un_autre_sens, e1, 1, D).
test(chaque_sens_determinant_est_cite, [true(D == [determination(s1, mono(mo1)), determination(s2, mono(mo1))])]) :-
    dets(deux_sens_determinants, e1, 1, D).

% --- formes, clés, inventaire nominal ---------------------------------------------------------------------------------------------
test(cle_pliee_et_lemme_a_soulignement, [true(O == obtenu([e1-40], [], []))]) :- obtenu(lemme_a_soulignement_et_cle_pliee, O).
test(l_inventaire_est_nominal_un_homographe_verbal_ne_rend_pas_polysemique, [true(O == obtenu([e1-70], [], []))]) :-
    obtenu(verbe_hors_de_l_inventaire, O).
test(deux_graphies_d_un_meme_synset_restent_monosemiques, [true(O == obtenu([e1-60], [], []))]) :- obtenu(deux_graphies_un_synset, O).
test(deux_graphies_de_deux_synsets_sont_polysemiques, [true(O == obtenu([], [e1-61, e1-62], []))]) :-
    obtenu(deux_graphies_deux_synsets, O).

% --- ce qui ne donne rien ------------------------------------------------------------------------------------------------------
test(entree_verbale_ne_donne_rien, [true(O == obtenu([], [], []))]) :- obtenu(entree_verbale, O).
test(entree_adjectivale_ne_donne_rien, [true(O == obtenu([], [], []))]) :- obtenu(entree_adjectivale, O).
test(entree_nominale_sans_traduction_ne_donne_rien, [true(O == obtenu([e2-1], [], []))]) :- obtenu(entree_sans_traduction, O).
test(une_traduction_allemande_ne_converge_pas, [true(O == obtenu([], [e1-10, e1-11], []))]) :- obtenu(traduction_non_anglaise, O).
test(les_etiquettes_d_une_entree_partagent_les_traductions,
     [true(O == obtenu(['iri:x/deux'-1, 'iri:x/un'-1], [], []))]) :- obtenu(entree_a_plusieurs_etiquettes, O).

:- end_tests(pivot_rang).

% =================================================================================================================================
:- begin_tests(pivot_qualification).

% rang 1 : relation et vote présents, statut proposee (§ 3)
test(rang_1_donne_relation_et_vote) :-
    sortie(un_sens_determine_un_autre_non, Res), concept_n(1, C),
    relations_db(Res, Rs), memberchk(r(e1, C, M, _), Rs), methode_r1(M),
    once(( member(vote(_, mot, C, Es, Fs, proposee), Res), memberchk(e(dbnary_fr, v1, e1), Es), memberchk(dbnary, Fs) )).
% rang 2 : ni relation ni vote
test(rang_2_ne_donne_ni_relation_ni_vote) :-
    sortie(un_sens_determine_un_autre_non, Res),
    forall(( member(N, [30, 31]), concept_n(N, C) ),
           ( \+ member(relation(_, lexicalisation, [e(dbnary_fr, _, e1), C], _, _, _), Res),
             \+ ( member(vote(_, _, C, Es, _, _), Res), memberchk(e(dbnary_fr, _, e1), Es) ) )).
test(un_mot_entierement_au_rang_2_n_a_ni_relation_ni_vote) :-
    sortie(polysemique_seule, Res), relations_db(Res, []), couples_votes(Res, []),
    couples_rang(Res, 2, [_, _]).
% cas limite : le rang 2 partage sa clé de vote avec WOLF : le vote reste, sans l'entrée DBnary ni sa famille
test(le_vote_partage_avec_wolf_perd_l_entree_de_rang_2_et_sa_famille) :-
    scenario(polysemique_seule, Fr, Tr), wordnet_base(W), concept_n(10, C),
    prov_de(wx, P), Wolf = entree(wolf, w1, '00000010-n/mot', mot, P, [concept-C, categorie-n, langue-fr]),
    termes(W, Fr, Tr, [Wolf], T), lancer_02(T, Res),
    findall(Es-Fs, member(vote(_, mot, C, Es, Fs, _), Res), L),
    L == [[e(wolf, w1, '00000010-n/mot')]-[wolf]].
% le fait d'alignement de rang 2 est gardé avec sa provenance de traductions (L1)
test(le_rang_2_est_garde_dans_k_avec_ses_traductions) :-
    sortie(polysemique_seule, Res), alignements_db(Res, Als), concept_n(10, C),
    memberchk(al(_, dbnary_fr, v1, e1, wordnet30, '3.0', C, M, rang_inferieur, Via), Als),
    methode_r2(M), sort(Via, [t1]).
test(le_rang_1_porte_les_traductions_et_la_determination, [true(Via == [t1, t2, determination(s1, convergence(poa, pob))])]) :-
    sortie(convergence, Res), alignements_db(Res, Als), concept_n(11, C),
    memberchk(al(_, _, _, e1, _, _, C, _, _, Via0), Als), msort(Via0, Via).
test(rien_n_est_certifie_aucun_statut_attestee) :-
    sortie(deux_sens_determinants, Res),
    \+ member(alignement(_, _, _, _, _, _, _, _, attestee, _), Res),
    \+ member(vote(_, _, _, _, _, attestee), Res).

:- end_tests(pivot_qualification).

% =================================================================================================================================
% I1, I2, I3 : sur tous les scénarios et sur des jeux pseudo-aléatoires
% =================================================================================================================================

graine_fixe(2512).
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE : un entier', A) )     % pas de repli silencieux
    ;   G = 7
    ).
graines([F, V]) :- graine_fixe(F), graine_variable(V), format(user_error, "pivot_sens_a_sens : graines ~w et ~w (OEDIPAMAAS_GRAINE)~n", [F, V]).

% un jeu de 125 entrées : 120 au hasard, sur 30 mots anglais (40 % monosémiques), des synsets en petit nombre pour provoquer des convergences,
% des entrées à 0..3 sens, 0..6 traductions, dont 30 % sans sens et 10 % attachées à deux sens ; 10 % d'entrées verbales
jeu_aleatoire(Graine, Termes) :-
    set_random(seed(Graine)),
    findall(M-Ns, ( between(1, 30, I), format(atom(M), 'w~d', [I]), synsets_au_hasard(Ns) ), Vocab),
    findall(E, ( member(M-Ns, [cva-[101, 102], cvb-[102, 103]|Vocab]), member(N, Ns), lemme(M, n, N, E) ), Wn),
    pairs_keys(Vocab, Mots0), append(Mots0, [inconnu1, inconnu2], Mots),      % deux mots absents de WordNet
    numlist(1, 120, Is),
    maplist(entree_au_hasard(Mots), Is, Fr, TrsL),
    % cinq entrées qui convergent à coup sûr (sans cela, certaines graines n'en tirent aucune) ; les quatre dernières ont en plus
    % une traduction au hasard sur le même sens, qui peut la faire diverger
    numlist(121, 125, Js),
    maplist(entree_convergente(Mots), Js, FrC, TrsC),
    append(TrsL, Tr0), append(TrsC, Tr1),
    append(Fr, FrC, FrTout), append(Tr0, Tr1, TrTout),
    termes(Wn, FrTout, TrTout, [], Termes).

entree_convergente(Mots, I, F, Trs) :-
    format(atom(E), 'f~d', [I]), format(atom(Lab), 'mot~d', [I]), format(atom(S), 's~d_1', [I]),
    fr(E, Lab, [S], F),
    format(atom(T1), 't~d_1', [I]), format(atom(T2), 't~d_2', [I]), format(atom(T3), 't~d_3', [I]),
    tr(T1, cva, E, [S], U1), tr(T2, cvb, E, [S], U2),
    (   I =:= 121 -> Trs = [U1, U2] ; random_member(M, Mots), tr(T3, M, E, [S], U3), Trs = [U1, U2, U3] ).

synsets_au_hasard(Ns) :-
    (   maybe(0.4) -> K = 1 ; random_between(2, 3, K) ),
    findall(N, ( between(1, K, _), random_between(1, 25, N) ), Ns0), sort(Ns0, Ns).

entree_au_hasard(Mots, I, F, Trs) :-
    format(atom(E), 'f~d', [I]), format(atom(Lab), 'mot~d', [I]),
    random_between(0, 3, NS),
    findall(S, ( between(1, NS, K), format(atom(S), 's~d_~d', [I, K]) ), Sens),
    (   maybe(0.1) -> Cat = verb ; Cat = noun ),
    fr(E, E, Lab, Cat, Sens, F),
    random_between(0, 6, NT),
    findall(J, between(1, NT, J), Js),
    maplist(traduction_au_hasard(Mots, E, Sens, I), Js, Trs).

traduction_au_hasard(Mots, E, Sens, I, J, T) :-
    format(atom(Tr), 't~d_~d', [I, J]), random_member(M, Mots),
    (   ( Sens == [] ; maybe(0.3) ) -> Ss = []
    ;   maybe(0.1), Sens = [_, _|_] -> random_permutation(Sens, [A, B|_]), sort([A, B], Ss)
    ;   random_member(S, Sens), Ss = [S]
    ),
    tr(Tr, M, E, Ss, T).

comparer_au_modele(T, Ecarts) :-
    ref_rangs(T, R1, R2, C01),
    lancer_01(T, R01), lancer_02(T, R02),
    couples_db(R01, L01), couples_rang(R02, 1, L1), couples_rang(R02, 2, L2),
    findall(E, ( member(Nom-Att-Lu, [modele_01-C01-L01, rang_1-R1-L1, rang_2-R2-L2]),
                 Att \== Lu, ord_subtract(Att, Lu, Manque), ord_subtract(Lu, Att, Trop), E = ecart(Nom, manque(Manque), en_trop(Trop)) ),
            Es0),
    violations(T, R01, R02, Vs),
    append(Es0, Vs, Ecarts).

tronquer(L, L2) :- length(L, N), ( N =< 5 -> L2 = L ; length(L2, 5), append(L2, _, L) ).

% auxiliaires des groupes ci-dessous (hors des blocs de tests : ils sont partagés)
defaut_conforme(T, R) :-
    ref_01(T, P), alignements_db(R, Als),
    findall((E-C)-Via, ( member(al(_, _, _, E, _, _, C, M, proposee, Via0), Als), methode_01(M), sort(Via0, Via) ), L0), sort(L0, L),
    length(Als, N), length(L, N), L == P,
    \+ member(determination(_, _), R).
% valeur gelée : sha1 de write_canonical de la sortie, sans option, du transformer d'origin/main (avant la modification) sur tous les
% scénarios de ce fichier (I4 : « identique, terme pour terme, à celle d'avant la modification »). Ne JAMAIS la recalculer avec le code modifié.
empreinte_avant('cc0243ffb05b5c65634a841e972185b28ce09806').
% --- I5 : WOLF, WordNet, AAT et les autres langues ne changent pas -----------------------------------------------------------------
jeu_i5(T) :-
    wordnet_base(W), concept_n(10, C10), concept_n(1, C1),
    scenario(un_sens_determine_un_autre_non, Fr, Tr), scenario(polysemique_seule, Fr2, Tr2),
    prov_de(wa, P1), prov_de(wb, P2), prov_de(aa, P3),
    Extra = [ entree(wolf, w1, '00000010-n/mot', mot, P1, [concept-C10, categorie-n, langue-fr]),
              entree(wolf, w1, '00000001-n/mot', mot, P2, [concept-C1, categorie-n, langue-fr]),
              entree(aat, a1, 'aat:1', 'mot', P3, [concept-'aat:1', langue-en]) ],
    maplist(renommer_entree, Fr2, Fr3), maplist(renommer_tr, Tr2, Tr3),
    append(Fr, Fr3, F), append(Tr, Tr3, U),
    termes(W, F, U, Extra, T).
renommer_entree(entree(R, V, _, Lab, _, A), entree(R, V, e9, Lab, prov(f, bloc(e9), e9), A)).
renommer_tr(entree(R, V, _, Fo, _, A0), entree(R, V, t9, Fo, prov(f, bloc(t9), t9), A)) :-
    select(traduction_de-_, A0, traduction_de-e9, A).
hors_dbnary(Res, Sortie) :-
    findall(X, ( member(X, Res), hors_dbnary_terme(X) ), S0), sort(S0, Sortie).
hors_dbnary_terme(entree(_, _, _, _, _, _)).
hors_dbnary_terme(cle(_, _, _, _, _)).
hors_dbnary_terme(alignement(_, R, _, _, _, _, _, _, _, _)) :- R \== dbnary_fr.
hors_dbnary_terme(relation(_, _, [e(R, _, _), _], _, _, _)) :- R \== dbnary_fr.
votes_hors_dbnary(Res, L) :-
    findall(K-C-Es, ( member(vote(_, K, C, Es0, _, _), Res), exclude([e(dbnary_fr, _, _)]>>true, Es0, Es), Es \== [] ), L0),
    sort(L0, L).
% --- I6 : aucune exhaustivité --------------------------------------------------------------------------------------------------------
parle_d_exhaustivite(Terme) :-
    sub_term(S, Terme), ( atom(S) -> A = S ; compound(S), functor(S, A, _) ), atom(A), sub_atom(A, _, _, _, exhaust), !.
foncteurs(Res, Fs) :- findall(N/A, ( member(X, Res), functor(X, N, A) ), Fs0), sort(Fs0, Fs).
% --- I7 : déterminisme ------------------------------------------------------------------------------------------------------------
octets(R, S) :- with_output_to(string(S), ( member(X, R), write_canonical(X), nl, fail ; true )).
% --- le choix de la règle (§ 4) ------------------------------------------------------------------------------------------------------
essai(R, Issue) :-
    scenario(mono_attachee, Fr, Tr), termes(Fr, Tr, T), cfg(R, C),
    catch(( transformer:transformer(C, T, _) -> Issue = reussi ; Issue = echec ), error(_, _), Issue = erreur).
lexique(Ts, L) :-
    findall(X, ( member(X, Ts), ( X = alignement(_, _, _, _, _, _, _, _, _, _) ; X = relation(_, _, _, _, _, _)
                                ; X = vote(_, _, _, _, _, _) ; X = lexicalisation_k(_, _, _, _, _, _, _)
                                ; X = mot_retenu_k(_, _, _, _, _) ) ), L0),
    sort(L0, L).
anglais(Ts, L) :-
    findall(X, ( member(X, Ts), ( X = lexicalisation_k(_, _, _, _, en, _, _) ; X = mot_retenu_k(en, _, _, _, _)
                                ; X = entree(wordnet30, _, _, _, _, _) ) ), L0),
    sort(L0, L).

:- begin_tests(pivot_invariants).

test(i1_i2_i3_sur_tous_les_scenarios, [true(Echecs == [])]) :-
    findall(Nom-V, ( scenario(Nom, Fr, Tr), termes(Fr, Tr, T),
                     ( lancer_01(T, R01), lancer_02(T, R02) -> violations(T, R01, R02, Vs) ; Vs = [echec_de_transformer] ),
                     Vs \== [], tronquer(Vs, V) ), Echecs).

test(modele_de_reference_et_invariants_sur_jeux_aleatoires, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-E, ( member(G, Gs), jeu_aleatoire(G, T), comparer_au_modele(T, Es), Es \== [], tronquer(Es, E) ), Echecs).

% le générateur exerce bien les cas du § 2 (sinon la propriété serait vide)
test(le_generateur_exerce_mono_convergence_divergence_et_rang_2) :-
    graines(Gs),
    forall(member(G, Gs),
           ( jeu_aleatoire(G, T), inventaire(T, Inv), francaises(T, Es), traductions(T, Ts),
             length(Es, NE), NE >= 80,
             findall(R, ( member(_-fr(Iri, Sens), Es), member(S, Sens),
                          findall(K, ( member(t(_, K, Iri, Ss), Ts), memberchk(S, Ss) ), Ks0), sort(Ks0, Ks),
                          accord:determination(Ks, Inv, R) ), Rs),
             memberchk(determine(_, mono(_)), Rs), memberchk(determine(_, convergence(_, _)), Rs),
             memberchk(divergence(_), Rs), memberchk(indetermine, Rs),
             ref_rangs(T, R1, R2, _), length(R1, N1), length(R2, N2), N1 >= 10, N2 >= 10 )).

% le générateur produit aussi des couples de rang 1 dont la Via est strictement plus petite que celle de la 0.1 (0.2.1)
test(le_generateur_exerce_la_restriction_de_via_au_rang_1) :-
    graines(Gs),
    forall(member(G, Gs),
           ( jeu_aleatoire(G, T), ref_rangs(T, R1, _, _), ref_01(T, P),
             once(( member(E-C, R1), memberchk((E-C)-V01, P), ref_via_rang_1(T, E, C, V1), ord_subtract(V01, V1, [_|_]) )) )).

test(la_graine_fixe_reproduit_le_jeu) :-
    graine_fixe(G), jeu_aleatoire(G, A), jeu_aleatoire(G, B), A == B.

% --- I4 : le défaut est inchangé -------------------------------------------------------------------------------------------------
test(i4_sans_option_egale_la_0_1_explicite, [true(Echecs == [])]) :-
    findall(N, ( scenario(N, Fr, Tr), termes(Fr, Tr, T), lancer_defaut(T, A), lancer_01(T, B), A \== B ), Echecs).
test(i4_sans_option_egale_la_0_1_sur_jeux_aleatoires) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_defaut(T, A), lancer_01(T, B), A == B )).
% le défaut est la 0.1 du § 1 : mêmes couples, même méthode, statut proposee, aucune trace des rangs
test(i4_le_defaut_est_la_regle_0_1_du_modele, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G, ( member(G, Gs), jeu_aleatoire(G, T), lancer_defaut(T, R), \+ defaut_conforme(T, R) ), Echecs).
test(i4_identique_terme_pour_terme_a_avant_la_modification, [true(H == A)]) :-
    empreinte_des_scenarios(H), empreinte_avant(A).
% cas limite et négatif : l'option 0.2 change bien la sortie (sinon I4 serait satisfait trivialement)
test(i4_la_0_2_change_la_sortie) :-
    scenario(polysemique_seule, Fr, Tr), termes(Fr, Tr, T), lancer_defaut(T, A), lancer_02(T, B), A \== B.



test(i5_wolf_wordnet_aat_entrees_cles_alignements_relations_inchanges) :-
    once(jeu_i5(T)), lancer_01(T, A), lancer_02(T, B),
    hors_dbnary(A, HA), hors_dbnary(B, HB), HA == HB,
    memberchk(alignement(_, wolf, _, _, _, _, _, _, proposee, []), B).
test(i5_les_votes_des_autres_ressources_sont_inchanges) :-
    once(jeu_i5(T)), lancer_01(T, A), lancer_02(T, B),
    votes_hors_dbnary(A, VA), votes_hors_dbnary(B, VB), VA == VB, VA \== [].
test(i5_sur_les_jeux_aleatoires) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_01(T, A), lancer_02(T, B),
                                        hors_dbnary(A, HA), hors_dbnary(B, HB), HA == HB,
                                        votes_hors_dbnary(A, V), votes_hors_dbnary(B, V) )).

test(i6_la_0_2_ne_produit_aucune_exhaustivite_ni_aucun_genre_de_terme_nouveau) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_01(T, A), lancer_02(T, B),
                                        \+ parle_d_exhaustivite(B),
                                        foncteurs(A, FA), foncteurs(B, FB), ord_subset(FB, FA) )).
test(i6_le_controle_detecte_une_exhaustivite) :-
    parle_d_exhaustivite([exhaustivite(x, y)]), \+ parle_d_exhaustivite([alignement(a, b)]).
test(i6_un_mot_entierement_au_rang_2_ne_ferme_rien) :-
    sortie(polysemique_seule, R), \+ parle_d_exhaustivite(R).

test(i7_deux_appels_memes_octets) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_02(T, A), lancer_02(T, B), A == B,
                                        octets(A, S), octets(B, S) )).
test(i7_le_modele_de_test_distingue_deux_sorties_differentes) :-
    scenario(polysemique_seule, Fr, Tr), termes(Fr, Tr, T), lancer_01(T, A), lancer_02(T, B), octets(A, SA), octets(B, SB), SA \== SB.
% cas limite : les sens d'une entrée dans un autre ordre donnent les mêmes rangs
test(l_ordre_des_sens_ne_change_pas_les_rangs) :-
    fr(e1, mot, [s1, s2], F1), fr(e1, mot, [s2, s1], F2), tr(t1, mo1, e1, [s2], U1), tr(t2, poa, e1, [s1], U2),
    termes([F1], [U1, U2], T1), termes([F2], [U2, U1], T2),
    lancer_02(T1, A), lancer_02(T2, B), couples_rang(A, 1, L1), couples_rang(B, 1, L1), couples_rang(A, 2, L2), couples_rang(B, 2, L2),
    L1 \== [].

test(les_deux_valeurs_connues_sont_acceptees) :-
    essai(pivot_traduction_anglaise_0_1, reussi), essai(pivot_sens_a_sens_0_2, reussi).
test(valeur_inconnue_est_une_erreur, [forall(member(R, [pivot_inexistant, pivot_sens_a_sens_0_1, pivot_sens_a_sens_0_3,
                                                        pivot_sens_a_sens, '', 42])),
                                      true(I == erreur)]) :- essai(R, I).
% cas limite : même sans aucune entrée DBnary, une valeur inconnue est refusée
test(valeur_inconnue_refusee_meme_sans_entree_dbnary, [true(I == erreur)]) :-
    termes([], [], T), cfg(pivot_inexistant, C),
    catch(( transformer:transformer(C, T, _) -> I = reussi ; I = echec ), error(_, _), I = erreur).

:- end_tests(pivot_invariants).

% =================================================================================================================================
% Mutation légère : le contrôle des invariants doit rejeter des sorties fautives
% =================================================================================================================================

base_mutation(T, R01, R02) :-
    scenario(un_sens_determine_un_autre_non, Fr, Tr), termes(Fr, Tr, T), lancer_01(T, R01), lancer_02(T, R02).
detecte(Mutant, T, R01, Label) :- violations(T, R01, Mutant, Vs), memberchk(Label, Vs).
aln_rang2(R, A) :- member(A, R), A = alignement(_, dbnary_fr, _, _, _, _, _, M, _, _), methode_r2(M), !.

:- begin_tests(pivot_mutants).

test(la_sortie_non_mutee_est_sans_violation, [true(Vs == [])]) :-
    base_mutation(T, R01, R02), violations(T, R01, R02, Vs).
test(mutant_relation_sur_un_couple_de_rang_2) :-
    base_mutation(T, R01, R02), aln_rang2(R02, alignement(_, _, V, E, _, _, C, M, _, _)),
    prov_de(E, P),
    detecte([relation(x, lexicalisation, [e(dbnary_fr, V, E), C], M, ressource_externe, P)|R02], T, R01,
            relations_differentes_du_rang_1(_)).
test(mutant_vote_sur_un_couple_de_rang_2) :-
    base_mutation(T, R01, R02), aln_rang2(R02, alignement(_, _, V, E, _, _, C, _, _, _)),
    detecte([vote(x, mot, C, [e(dbnary_fr, V, E)], [dbnary], proposee)|R02], T, R01, votes_dbnary_differents_du_rang_1(_)).
test(mutant_determination_sur_un_couple_de_rang_2) :-
    base_mutation(T, R01, R02), aln_rang2(R02, A), A = alignement(I, R, V, E, P, VP, C, M, S, Via),
    once(select(A, R02, alignement(I, R, V, E, P, VP, C, M, S, [determination(s2, mono(mo1))|Via]), R03)),
    detecte(R03, T, R01, rang_2_avec_determination(E-C)).
test(mutant_rang_2_efface_viole_la_partition) :-
    base_mutation(T, R01, R02), aln_rang2(R02, A), selectchk(A, R02, R03),
    detecte(R03, T, R01, i2_union_differente_de_la_0_1(_, _)).
test(mutant_rang_1_hors_de_la_0_1) :-
    base_mutation(T, R01, R02), methode_r1(M), concept_n(99, C),
    detecte([alignement(x, dbnary_fr, v1, e1, wordnet30, '3.0', C, M, proposee, [t1])|R02], T, R01,
            i1_rang_1_hors_de_la_0_1(e1-C)).
test(mutant_rang_1_sans_determination) :-
    base_mutation(T, R01, R02), concept_n(1, C),
    A = alignement(I, R, V, E, P, VP, C, M, S, Via), member(A, R02), R == dbnary_fr, !,
    exclude([X]>>(X = determination(_, _)), Via, Via1),
    selectchk(A, R02, alignement(I, R, V, E, P, VP, C, M, S, Via1), R03),
    detecte(R03, T, R01, i3_rang_1_sans_justification(E-C)).
test(mutant_justification_attribuee_au_mauvais_sens) :-
    base_mutation(T, R01, R02), concept_n(1, C),
    A = alignement(I, R, V, E, P, VP, C, M, S, _), member(A, R02), R == dbnary_fr, !,
    selectchk(A, R02, alignement(I, R, V, E, P, VP, C, M, S, [determination(s2, mono(mo1)), t1]), R03),
    detecte(R03, T, R01, i3_justification_invalide(E-C, determination(s2, mono(mo1)))).
% la Via « de la 0.1 » au rang 1 (lecture 0.1 de la spécification, corrigée en 0.2.1) doit être rejetée
test(mutant_via_cite_la_traduction_d_un_sens_non_determinant) :-
    scenario(polysemique_d_un_sens_non_determinant, Fr, Tr), termes(Fr, Tr, T), lancer_01(T, R01), lancer_02(T, R02),
    violations(T, R01, R02, []),
    A = alignement(I, R, V, E, P, VP, C, M, proposee, Via), member(A, R02), R == dbnary_fr, !,
    selectchk(A, R02, alignement(I, R, V, E, P, VP, C, M, proposee, [t2|Via]), R03),
    detecte(R03, T, R01, via_rang_1_differente(E-C, _, _)).

:- end_tests(pivot_mutants).

% =================================================================================================================================
% L'intégration : un K construit par la commande sur des ressources inventées, chargé par le noyau (§§ 3 à 5)
% =================================================================================================================================

nouveau_dossier(D) :- tmp_file(k_pivot, D), make_directory_path(D), assertz(a_nettoyer(D)).
chemin(D, N, P) :- atomic_list_concat([D, '/', N], P).
ecrire(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), write(S, Texte), close(S)).
ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

% WordNet inventé : zorgon (1 synset) ; wug {2, 3} et blick {2, 4} (convergent sur 2) ; toma {5, 6}
data_noun("  1 Echantillon synthetique : licence inventee
90000001 03 n 01 zorgon 0 000 | un nom
90000002 03 n 02 wug 0 blick 0 000 | deux noms
90000003 03 n 01 wug 0 000 | un autre
90000004 03 n 01 blick 0 000 | un autre
90000005 03 n 01 toma 0 000 | un autre
90000006 03 n 01 toma 0 000 | un autre
").

aat_h("<http://vocab.getty.edu/aat/90000101> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/90000100> .
").
aat_s("<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
").
aat_t("<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000001> .
<http://vocab.getty.edu/aat/term/9100000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"lest thesaurus\"@en .
<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000002> .
<http://vocab.getty.edu/aat/term/9100000002> <http://www.w3.org/2008/05/skos-xl#literalForm> \"lest fils\"@en .
").

prefixes("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .
@prefix lexinfo: <http://www.lexinfo.net/ontology/2.0/lexinfo#> .
@prefix lexvo: <http://lexvo.org/id/iso639-3/> .
@prefix ontolex: <http://www.w3.org/ns/lemon/ontolex#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .
@prefix lime: <http://www.w3.org/ns/lemon/lime#> .
@prefix dcterms: <http://purl.org/dc/terms/> .
").
% (Mot, traductions Forme-attachee) : machin : zorgon attachée ; bidule : wug et blick attachées ; truc : toma attachée ;
% chose : zorgon SANS sens ; duo, deux sens : ws_1 wug et blick (détermine 90000002), ws_2 wug seule (polysémique, ne détermine pas)
mot(duo, [wug-oui, blick-oui, wug-ws(2)]).
mot(machin, [zorgon-oui]).
mot(bidule, [wug-oui, blick-oui]).
mot(truc, [toma-oui]).
mot(chose, [zorgon-non]).

sens_de_mot(M, N) :- mot(M, Trs), findall(I, ( member(_-A, Trs), ( A = ws(I) -> true ; I = 1 ) ), L0), sort(L0, L), member(N, L).
entree_ttl(M, T) :-
    findall(R, ( sens_de_mot(M, N), format(string(R), "dbn-fra:__ws_~d_~w__nom__1", [N, M]) ), Refs),
    atomics_to_string(Refs, ", ", Liste),
    findall(D, ( member(R, Refs), format(string(D), "~s a ontolex:LexicalSense .~n", [R]) ), Ds),
    atomics_to_string(Ds, Decl),
    format(string(T), "dbn-fra:~w__nom__1 a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"~w\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun ;
    ontolex:sense ~s .
~s", [M, M, Liste, Decl]).
tr_ttl(M, I, F-_, T) :-
    format(string(T), "dbn-fra:__tr_eng_~d_~w__nom__1 a dbnary:Translation ;
    dbnary:isTranslationOf dbn-fra:~w__nom__1 ;
    dbnary:targetLanguage lexvo:eng ;
    dbnary:writtenForm \"~w\"@en .
", [I, M, M, F]).
lien_ttl(M, I, _-A, T) :- ( A == oui -> N = 1 ; A = ws(N) ), !,
    format(string(T), "dbn-fra:__tr_eng_~d_~w__nom__1 dbnary:isTranslationOf dbn-fra:__ws_~d_~w__nom__1 .
", [I, M, N, M]).
lien_ttl(_, _, _, "").

dbnary_textes(Onto, Enh, Lime) :-
    prefixes(P),
    findall(M-Trs, mot(M, Trs), Mots),
    findall(T, ( member(M-_, Mots), entree_ttl(M, T) ), Es),
    findall(T, ( member(M-Trs, Mots), nth1(I, Trs, Tr), tr_ttl(M, I, Tr, T) ), Ts),
    findall(T, ( member(M-Trs, Mots), nth1(I, Trs, Tr), lien_ttl(M, I, Tr, T) ), Ls),
    append([[P], Es, Ts], O0), atomics_to_string(O0, Onto),
    atomics_to_string([P|Ls], Enh),
    atomics_to_string([P, "<http://kaiko.getalp.org/dbnary/fra/fra_dbnary_lexicon> a lime:Lexicon ;
    dbnary:wiktionaryDumpVersion \"20261101\" ;
    dcterms:created \"2026-11-01\" .
"], Lime).

% écrit les ressources sous D ; la configuration ne diffère que par la règle (R = aucune : la clé n'est pas écrite)
ecrire_config(D, R, Jugements, Config) :-
    chemin(D, 'wn/dict/data.noun', N), data_noun(TN), ecrire(N, TN),
    dbnary_textes(TO, TE, TL),
    chemin(D, 'dbnary/fr_dbnary_ontolex.ttl.bz2', DO), ecrire_bz2(DO, TO),
    chemin(D, 'dbnary/fr_dbnary_enhancement.ttl.bz2', DE), ecrire_bz2(DE, TE),
    chemin(D, 'dbnary/fr_dbnary_lime.ttl.bz2', DL), ecrire_bz2(DL, TL),
    chemin(D, 'jugements.pl', J), ecrire(J, Jugements),
    % WOLF est exigé par la commande : une ligne sans rapport avec les mots français observés
    chemin(D, 'omw/wn-data-fra.tab', W), ecrire(W, "# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n90000001-n\tfra:lemma\tlest\n"),
    % l'AAT aussi est exigé : un concept sans rapport
    chemin(D, 'aat_src/AATOut_HierarchicalRels.nt', FH), aat_h(TH), ecrire(FH, TH),
    chemin(D, 'aat_src/AATOut_1Subjects.nt', FS), aat_s(TS), ecrire(FS, TS),
    chemin(D, 'aat_src/AATOut_2Terms.nt', FT), aat_t(TT), ecrire(FT, TT),
    chemin(D, 'aat/explicit.zip', Zip), file_directory_name(Zip, ZD), make_directory_path(ZD),
    ( exists_file(Zip) -> true
    ; process_create(path(zip), ['-q', '-X', '-j', Zip, FH, FS, FT], [process(Pz)]), process_wait(Pz, exit(0)) ),
    maplist([F, H]>>empreinte_fichier(F, H), [N, W, DO, DE, DL, Zip], [HN, HW, HDO, HDE, HDL, HZ]),
    chemin(D, wn, RWn), chemin(D, omw, ROmw), chemin(D, dbnary, RDb), chemin(D, aat, RAat),
    (   R == aucune -> Regle = []
    ;   R = mode(Rg, Mode) -> Regle = [config(regle_pivot_dbnary, Rg), config(pivot_rang_2, Mode)]
    ;   Regle = [config(regle_pivot_dbnary, R)]
    ),
    Cfg0 = [
        config(nom_de_la_configuration, 'pivot synthetique'),
        config(pivot, wordnet30),
        config(perimetre_restreint, false),
        config(familles_editoriales, [wordnet]),
        config(jugements, 'jugements.pl'),
        config(redaction_fichier, 'config.pl'),
        historique(aucun, 'K d essai : aucun jugement'),
        k_nomme(k_pivot_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [], iconographie_fr, complet),
        regle_statut(statut_effectif_0_1, '0.1', 'regle du statut effectif de l essai'),
        ressource(wordnet30, '3.0', 'licence WordNet de l essai', wordnet, 'https://example.invalid/wordnet', '2026-11-23'),
        ressource(wolf, 'essai 1.0 (fra)', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'),
        licence(wolf, 'CeCILL-C', oui, oui, partage_identique),
        config(chemins_ressource, r(wolf, ROmw)), config(empreinte_declaree, d(W, HW)),
        config(wolf_fichier, W), config(wolf_version, 'essai 1.0 (fra)'),
        ressource(aat, 'essai, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'https://example.invalid/aat', '2026-11-28'),
        licence(aat, 'ODC-By 1.0', oui, non, avec_attribution),
        config(chemins_ressource, r(aat, RAat)), config(empreinte_declaree, d(Zip, HZ)),
        config(aat_zip, Zip), config(aat_version, 'essai, Last-Modified 17/10/2026'), config(aat_extraction, tout),
        config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt'), config(aat_membre_sujets, 'AATOut_1Subjects.nt'),
        config(aat_membre_termes, 'AATOut_2Terms.nt'),
        ressource(dbnary_fr, 'extraction essai du dump 20261101', 'CC BY-SA 4.0', dbnary, 'https://example.invalid/dbnary', '2026-11-28'),
        ressource(redaction, '0.1', 'propre au projet', redaction, 'ecrit a la main', '2026-12-06'),
        licence(wordnet30, 'licence WordNet de l essai', oui, non, avec_attribution),
        licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique),
        licence(redaction, 'propre au projet', non, non, permise),
        config(chemins_ressource, r(wordnet30, RWn)), config(chemins_ressource, r(dbnary_fr, RDb)),
        config(empreinte_declaree, d(N, HN)), config(empreinte_declaree, d(DO, HDO)),
        config(empreinte_declaree, d(DE, HDE)), config(empreinte_declaree, d(DL, HDL)),
        config(wordnet_fichier, N), config(wordnet_version, '3.0'), config(wordnet_extraction, tout),
        config(dbnary_dossier, RDb), config(dbnary_version, 'extraction essai du dump 20261101'),
        config(dbnary_telechargement, '2026-11-28'), config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
        config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2'), config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2'),
        config(dbnary_entrees, toutes)
    ],
    append(Cfg0, Regle, Cfg),
    chemin(D, 'config.pl', Config),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), forall(member(T, Cfg), format(S, "~q.~n", [T])), close(S)).

construire_dans(Config, Sortie, Code, Err) :-
    ici_(Ici), atomic_list_concat([Ici, '/../../oedipamaas/k/construire.pl'], Construire),
    process_create(path(swipl), [Construire, '--config', Config, '--sortie', Sortie],
                   [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(P)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(P, exit(Code)).

:- dynamic k_cache/2, k_ouverts_noyau/2.
% k(Variante, k(Code, Err, Dossier, Sortie, Termes, Manifeste, Sens)) ; Sens : les sens français visibles par le noyau, par mot
% Variante : defaut, regle(R), ou jugee(R, Jugements) ; un code 1 (violation primaire) écrit aussi k.pl, que le noyau ne charge pas
k(Variante, K) :- k_cache(Variante, K), !.
k(Variante, K) :-
    ( Variante = regle(R) -> J = "% aucun jugement\n" ; Variante = jugee(R, J) -> true ; R = aucune, J = "% aucun jugement\n" ),
    nouveau_dossier(D), ecrire_config(D, R, J, Config), chemin(D, sortie, S),
    construire_dans(Config, S, Code, Err),
    (   memberchk(Code, [0, 1])
    ->  chemin(S, 'k.pl', KPl), chemin(S, 'manifeste.pl', MPl),
        lire_termes(KPl, k, Ts), lire_termes(MPl, manifeste, Man)
    ;   format(user_error, "construction de K : code ~w~n~s~n", [Code, Err]), Ts = [], Man = []
    ),
    (   Code == 0
    ->  connaissances_k:charger(S),
        findall(M-N, ( mot(M, _), connaissances_k:sens(fr, n, M, N), integer(N) ), Sens0), sort(Sens0, Sens),
        findall(M-Id, ( mot(M, _), connaissances_k:sens(fr, n, M, ouvert(Id)) ), Ouv0), sort(Ouv0, Ouv),
        retractall(k_ouverts_noyau(Variante, _)), assertz(k_ouverts_noyau(Variante, Ouv))
    ;   Sens = []
    ),
    K = k(Code, Err, D, S, Ts, Man, Sens),
    assertz(k_cache(Variante, K)).

violations_ecrites(S, Vs) :-
    chemin(S, 'violations.pl', P),
    setup_call_cleanup(open(P, read, F, [encoding(utf8)]), lire_tout(F, Vs), close(F)).
lire_tout(F, L) :- read_term(F, T, []), ( T == end_of_file -> L = [] ; L = [T|R], lire_tout(F, R) ).

% IRI de l'entrée française d'un mot, lue dans le K de la 0.1 (identifiant seulement, aucune attente)
iri_entree(M, E) :- r01(V), k_termes(V, Ts), once(( member(entree(dbnary_fr, _, E, M, _, A), Ts), memberchk(langue-fr, A) )).
ws_de(Iri, M, N) :- between(1, 9, N), format(atom(Fin), '__ws_~d_~w__nom__1', [N, M]), sub_atom(Iri, _, _, 0, Fin).
tr_de(Iri, M, I) :- format(atom(Fin), '__tr_eng_~d_~w__nom__1', [I, M]), sub_atom(Iri, _, _, 0, Fin).
% les sens ouverts de DBnary dans k.pl : Mot-N (numéro du ws_)
ouverts_k(Ts, L) :-
    findall(M-N, ( member(ouvert_k(fr, n, M, Iri, dbnary_fr, _), Ts), ws_de(Iri, M, N) ), L0), sort(L0, L).
% les traductions (numéros) citées par l'alignement DBnary (Mot, synset), et ses determination/2
via_k(Ts, M, N, Is, Ds) :-
    concept_n(N, C),
    member(entree(dbnary_fr, _, E, M, _, _), Ts),
    member(alignement(_, dbnary_fr, _, E, _, _, C, _, _, Via), Ts), !,
    findall(I, ( member(X, Via), atom(X), ( between(1, 9, I), tr_de(X, M, I) -> true ) ), Is0), msort(Is0, Is),
    include([X]>>(X = determination(_, _)), Via, Ds),
    length(Via, Total), length(Is, NI), length(Ds, ND), Total =:= NI + ND.

jugement_texte(Id, Mot, N, Statut, Texte) :-
    iri_entree(Mot, E), concept_n(N, C),
    format(string(Texte), "~q.~n", [jugement(Id, lexicalisation(dbnary_fr, E, C), Statut, personne(relectrice_a), relecture_de_test,
                                             iconographie_fr, guide_0_1, '2026-11-29', 'justification de l essai', [])]).
k_juge(Regle, Id, Mot, N, Statut, K) :- jugement_texte(Id, Mot, N, Statut, J), k(jugee(Regle, J), K).

% une seule INV-J1 primaire ; son objet est le jugement gardé dans K (identifiant renommé par K), son détail le sélecteur visé
inv_j1(S, Ts, Selecteur, Statut) :-
    violations_ecrites(S, Vs), findall(O-D, member(violation('INV-J1', primaire, O, D), Vs), [jugement(Id)-Detail]),
    memberchk(jugement(Id, _, Statut, _, _, _, _, _, _, _), Ts),
    once(sub_term(Selecteur, Detail)).
% § 3 bis, 0.3.2 : les trois écritures de la règle 0.2 (option absente, c'est-à-dire `cache` ; `cache` ; `visible_marque`)
ecriture_02(pivot_sens_a_sens_0_2).
ecriture_02(mode(pivot_sens_a_sens_0_2, cache)).
ecriture_02(mode(pivot_sens_a_sens_0_2, visible_marque)).
% les manquements à l'erreur de configuration : code 2 ; rien d'écrit (ni k.pl, ni manifeste, ni violations : « avant toute
% construction ») ; le message nomme le jugement et le couple (entrée, synset)
manquements_au_refus(k(Code, Err, _, S, _, _, _), Id, Mot, N, Ms) :-
    iri_entree(Mot, E), concept_n(N, C),
    findall(M, manque_au_refus(Code, Err, S, [Id, E, C], M), Ms).
manque_au_refus(Code, _, _, _, code(Code)) :- Code \== 2.
manque_au_refus(_, _, S, _, ecrit(F)) :- member(F, ['k.pl', 'manifeste.pl', 'violations.pl']), chemin(S, F, P), exists_file(P).
manque_au_refus(_, Err, _, Noms, non_nomme(X)) :- member(X, Noms), \+ sub_string(Err, _, _, _, X).
relation_dbnary(Ts, Mot, N, IdRel) :-
    concept_n(N, C), member(entree(dbnary_fr, _, E, Mot, _, _), Ts),
    member(relation(IdRel, lexicalisation, [e(dbnary_fr, _, E), C], _, _, _), Ts), !.

k_termes(V, Ts) :- k(V, k(Code, _, _, _, Ts, _, _)), Code == 0.
k_sens(V, Sens) :- k(V, k(Code, _, _, _, _, _, Sens)), Code == 0.
r01(regle(pivot_traduction_anglaise_0_1)).
r02(regle(pivot_sens_a_sens_0_2)).

couples_k(Ts, Rang, L) :-
    findall(M-N, ( member(alignement(_, dbnary_fr, _, E, _, _, C, Me, St, _), Ts),
                   rang_de(al(_, _, _, _, _, _, _, Me, St, _), Rang),
                   memberchk(entree(dbnary_fr, _, E, M, _, _), Ts), numero(C, N) ), L0), sort(L0, L).

:- begin_tests(pivot_k_integration).

test(la_construction_0_2_aboutit, [true(C == 0)]) :- r02(V), k(V, k(C, _, _, _, _, _, _)).
test(la_construction_sans_option_aboutit, [true(C == 0)]) :- k(defaut, k(C, _, _, _, _, _, _)).

test(k_0_2_les_rangs_dans_k_pl, [true(R1-R2 == [bidule-90000002, duo-90000002, machin-90000001]-[bidule-90000003, bidule-90000004, chose-90000001, duo-90000003, duo-90000004, truc-90000005, truc-90000006])]) :-
    r02(V), k_termes(V, Ts), couples_k(Ts, 1, R1), couples_k(Ts, 2, R2).
test(k_0_2_aucune_relation_ni_vote_de_rang_2) :-
    r02(V), k_termes(V, Ts),
    forall(( member(alignement(_, dbnary_fr, Ve, E, _, _, C, Me, _, _), Ts), methode_r2(Me) ),
           ( \+ member(relation(_, lexicalisation, [e(dbnary_fr, Ve, E), C], _, _, _), Ts),
             \+ ( member(vote(_, _, C, Es, _, _), Ts), memberchk(e(dbnary_fr, Ve, E), Es) ) )),
    member(alignement(_, dbnary_fr, _, _, _, _, _, M2, rang_inferieur, _), Ts), methode_r2(M2), !.
test(k_0_2_rang_1_est_visible_et_rang_2_invisible_pour_le_noyau,
     [true(S == [bidule-190000002, duo-190000002, machin-190000001])]) :- r02(V), k_sens(V, S).
% témoin : sous la 0.1 le noyau voit tous les couples (la différence vient bien de la règle)
test(k_0_1_tous_les_couples_sont_visibles,
     [true(S == [bidule-190000002, bidule-190000003, bidule-190000004, chose-190000001, duo-190000002, duo-190000003,
                 duo-190000004, machin-190000001, truc-190000005, truc-190000006])]) :- r01(V), k_sens(V, S).
test(k_0_2_le_rang_1_n_est_pas_atteste) :-
    r02(V), k_termes(V, Ts),
    forall(( member(qualification(Id, S, _, _, _), Ts), member(relation(Id, lexicalisation, [e(dbnary_fr, _, _), _], _, _, _), Ts) ),
           S == proposee),
    once(member(relation(_, lexicalisation, [e(dbnary_fr, _, _), _], _, _, _), Ts)).
test(k_le_manifeste_nomme_la_regle_employee) :-       % LECTURE L5
    r02(V2), k(V2, k(0, _, _, _, _, M2, _)), k(defaut, k(0, _, _, _, _, M0, _)),
    once(( sub_term(A, M2), A == pivot_sens_a_sens_0_2 )),
    once(( sub_term(B, M0), B == pivot_traduction_anglaise_0_1 )).
test(k_i4_sans_option_memes_alignements_relations_et_votes_que_la_0_1) :-
    r01(V1), k_termes(V1, A), k_termes(defaut, B),
    lexique(A, LA), lexique(B, LB), LA == LB, LA \== [].
test(k_i5_l_anglais_ne_change_pas) :-
    r01(V1), r02(V2), k_termes(V1, A), k_termes(V2, B),
    anglais(A, EA), anglais(B, EB), EA == EB, EA \== [].
test(k_i6_aucune_exhaustivite) :-
    r01(V1), r02(V2), k_termes(V1, A), k_termes(V2, B),
    findall(X, ( member(X, A), parle_d_exhaustivite(X), X \= regle_exhaustivite(_, _, _, _, _, _, _) ), XA),
    findall(X, ( member(X, B), parle_d_exhaustivite(X), X \= regle_exhaustivite(_, _, _, _, _, _, _) ), XB),
    XB == XA.
test(k_i7_deux_constructions_donnent_les_memes_octets) :-
    r02(V), k(V, k(0, _, D, S, _, _, _)),
    chemin(D, 'config.pl', Config), chemin(D, sortie_bis, S2),
    construire_dans(Config, S2, Code, _), Code == 0,
    forall(member(F, ['k.pl', 'manifeste.pl', 'violations.pl']),
           ( chemin(S, F, P1), chemin(S2, F, P2),
             read_file_to_string(P1, C1, []), read_file_to_string(P2, C2, []), C1 == C2 )).

% --- précisions 0.2.1 : Via du rang 1 et sens ouvert --------------------------------------------------------------------------
test(k_0_2_via_du_rang_1_sans_la_traduction_du_sens_non_determinant) :-
    r02(V), k_termes(V, Ts), via_k(Ts, duo, 90000002, Is, Ds),
    Is == [1, 2], Ds = [determination(Ws, convergence(A, B))], ws_de(Ws, duo, 1), msort([A, B], [blick, wug]).
test(k_0_2_via_du_rang_2_garde_les_traductions_des_deux_sens, [true(Is-Ds == [1, 3]-[])]) :-
    r02(V), k_termes(V, Ts), via_k(Ts, duo, 90000003, Is, Ds).
test(k_0_2_le_sens_non_determinant_reste_un_sens_ouvert, [true(L == [chose-1, duo-2, truc-1])]) :-
    r02(V), k_termes(V, Ts), ouverts_k(Ts, L).
test(k_0_2_le_noyau_voit_le_sens_ouvert_a_cote_du_rang_1) :-
    r02(V), once(k_sens(V, S)), memberchk(duo-190000002, S), once(k_ouverts_noyau(V, O)),
    findall(N, ( member(duo-Id, O), ws_de(Id, duo, N) ), Ns), Ns == [2].
% témoin : sous la 0.1 la traduction du sens 2 est citée, ce sens est donc couvert
test(k_0_1_le_second_sens_est_couvert) :-
    r01(V), k_termes(V, Ts), ouverts_k(Ts, L), \+ memberchk(duo-_, L).

% --- précision 0.3.2 : un jugement qui désigne une lexicalisation DBnary de rang 2 est une erreur de configuration --------------
% témoin positif : sous la 0.1 la relation existe, le jugement s'applique (règle 0.1 inchangée), attesté comme rejeté
test(j1_sous_la_0_1_le_jugement_trouve_sa_relation, [forall(member(St0, [attestee, rejetee])), true(Code-St == 0-St0)]) :-
    atom_concat(j_truc_, St0, Id),
    k_juge(pivot_traduction_anglaise_0_1, Id, truc, 90000005, St0, k(Code, _, _, S, Ts, _, _)),
    violations_ecrites(S, Vs), \+ member(violation('INV-J1', _, _, _), Vs),
    relation_dbnary(Ts, truc, 90000005, Rel), memberchk(qualification(Rel, St, _, _, _), Ts).
test(j_032_sous_la_0_2_une_attestation_sur_un_rang_2_est_une_erreur_de_configuration,
     [forall(ecriture_02(R)), true(Ms == [])]) :-
    k_juge(R, j_truc, truc, 90000005, attestee, K),
    manquements_au_refus(K, j_truc, truc, 90000005, Ms).
test(j_032_sous_la_0_2_un_rejet_sur_un_rang_2_est_une_erreur_de_configuration,
     [forall(ecriture_02(R)), true(Ms == [])]) :-
    k_juge(R, j_truc_rejet, truc, 90000005, rejetee, K),
    manquements_au_refus(K, j_truc_rejet, truc, 90000005, Ms).
% sans repli : aucun K chargeable ne sort de la commande, et un jugement de rang 1 écrit à côté ne fait pas passer la configuration
test(j_032_aucun_repli_silencieux, [forall(ecriture_02(R)), true(Ms-Issue == []-refuse)]) :-
    jugement_texte(j_machin, machin, 90000001, attestee, J1), jugement_texte(j_truc, truc, 90000005, attestee, J2),
    string_concat(J1, J2, J), k(jugee(R, J), K), K = k(_, _, _, S, _, _, _),
    manquements_au_refus(K, j_truc, truc, 90000005, Ms),
    catch(( connaissances_k:charger(S) -> Issue = charge ; Issue = refuse ), error(_, _), Issue = refuse).
% cas limite : sur un couple de rang 1 le même jugement s'applique sans violation, sous les trois écritures
test(j1_sous_la_0_2_le_jugement_sur_un_rang_1_s_applique,
     [forall(( ecriture_02(R), member(St0, [attestee, rejetee]) )), true(Code-St == 0-St0)]) :-
    atom_concat(j_machin_, St0, Id),
    k_juge(R, Id, machin, 90000001, St0, k(Code, _, _, S, Ts, _, _)),
    violations_ecrites(S, Vs), \+ member(violation('INV-J1', _, _, _), Vs),
    relation_dbnary(Ts, machin, 90000001, Rel), memberchk(qualification(Rel, St, _, _, _), Ts).
% un sélecteur rel(Id) avec l'identifiant que la 0.1 donne au couple : la relation n'existe pas en 0.2, INV-J1 (§ 6.4), le
% jugement est gardé et ne s'applique à rien
test(j1_sous_la_0_2_le_selecteur_rel_de_la_0_1_reste_une_inv_j1, [forall(ecriture_02(R)), true(Code == 1)]) :-
    r01(V), k_termes(V, T01), relation_dbnary(T01, truc, 90000005, Rel01),
    format(string(J), "~q.~n", [jugement(j_rel01, rel(Rel01), attestee, personne(relectrice_a), relecture_de_test,
                                         iconographie_fr, guide_0_1, '2026-11-29', 'justification de l essai', [])]),
    k(jugee(R, J), k(Code, _, _, S, Ts, _, _)),
    inv_j1(S, Ts, rel(Rel01), attestee),
    \+ member(relation(Rel01, _, _, _, _, _), Ts),
    forall(( relation_dbnary(Ts, truc, 90000005, Rel), member(qualification(Rel, St, _, _, _), Ts) ), St == proposee).

:- end_tests(pivot_k_integration).

% =================================================================================================================================
% les scénarios ajoutés avec 0.2.1 restent hors de la valeur gelée (calculée sur les précédents avec le code d'origin/main)
scenario_021(polysemique_d_un_sens_non_determinant).
scenario_021(convergence_et_polysemique_d_un_autre_sens).
scenario_021(traduction_sans_sens_partage_le_synset).
empreinte_des_scenarios(H) :-
    findall(N-S, ( scenario(N, Fr, Tr), \+ scenario_021(N), termes(Fr, Tr, T), lancer_defaut(T, R), octets(R, S) ), L),
    with_output_to(string(Tout), write_canonical(L)),
    sha_hash(Tout, B, [encoding(utf8)]), hex_bytes_(B, H).
hex_bytes_(B, H) :- maplist([X, A]>>format(atom(A), '~|~`0t~16r~2+', [X]), B, As), atomic_list_concat(As, H).
