:- encoding(utf8).
/*  Le rang 2 « visible et marqué » du pivot de DBnary : `config(pivot_rang_2, cache | visible_marque)`.
    Source des attentes : docs/PIVOT_SENS_A_SENS.md, précision 0.3 (§ 3 bis, invariants I8, I9, I10), avec les §§ 2, 3 (et 0.2.1),
    4 et 5 pour la règle 0.2 elle-même, et la précision 0.3.2 pour les jugements ; docs/SPECIFICATION_K.md (§ 6.3 codes de sortie,
    § 6.4 INV-J1 et INV-Q1, § 3.3 statuts et contestation). Aucune attente n'est tirée de la
    sortie du code testé. Données : toutes synthétiques et inventées. Jeux synthétiques et construction de K repris de
    test_pivot_sens_a_sens.pl (même auteur).

    Interface : transformer:transformer(Cfg, Termes, Res) ; la commande construire.pl ; le fait `rang_relation(IdRelation, 2)` de
    k.pl ; connaissances_k:rang_relation/2 après charger/1.

    Lectures retenues quand la spécification ne fixe pas un détail (marquées « LECTURE : » à côté des tests) :
      L1  « erreur de configuration » : une exception error/2 de transformer/3 ; pour la commande construire.pl, le code 2
          (configuration mal typée, § 6.3) et aucun k.pl ;
      L2  `cache` avec la règle 0.1 : « valable seulement avec la règle 0.2 », mais seules deux erreurs sont nommées (autre valeur,
          `visible_marque` avec la 0.1). Accepté seulement si la sortie est celle de la 0.1 ; une erreur convient aussi ;
      L3  deux déclarations contradictoires de l'option sont une erreur (pas de repli silencieux, règle du dépôt) ;
      L4  (remplacée par la Précision 0.3.1) I8 et I9 portent sur les sens de concept ; un sens ouvert est de rang 1 par convention,
          la règle de rang ne s'appliquant qu'aux faits dont la provenance cite au moins une relation. Les sens ouverts de chaque
          variante ne relèvent donc ni d'I8 ni d'I9 : ils sont fixés par le § 3 et la précision 0.2.1 (les sens des traductions citées
          sont couverts, les autres ouverts), avec SPECIFICATION_K § 7.2 (un sens ouvert n'a aucun pas) ;
      L5  `rang_relation/2` est contrôlé dans k.pl ; la sortie de transformer/3 peut le porter ou non (si elle le porte, exactement) ;
      L6  le manifeste d'une construction `visible_marque` nomme l'option (contrat ; le § 3 bis ne le dit pas) ;
      L7  (0.3.2, qui remplace la lecture « le jugement trouve sa relation de rang 2 ») un sélecteur rel(Id) portant l'identifiant
          que la relation de rang 2 a en `visible_marque` désigne cette lexicalisation DBnary : erreur de configuration dans les
          deux modes (« dans les deux modes » : la même configuration a la même issue) ;
      L9  « avant toute construction » : ni k.pl, ni manifeste.pl, ni violations.pl ; « nommés » : le message porte l'identifiant
          du jugement, l'IRI de l'entrée et le synset, quelle que soit sa forme ;
      L10 « un jugement de la configuration » : tout jugement, même d'un autre périmètre ou non recevable (INV-Q1) ;
      L8  « le noyau et le vérificateur ne le lisent pas » : socle/satisfaction.pl, satisfaction_reference.pl, verificateur.pl.

    Précision 0.3.1 (ajoutée après l'implémentation) : voir L4. Un nœud ouvert n'a ni relation citée ni pas d'inclusion ; les unités
    rang2_k_convention et rang2_k_sens_ouverts_sans_pas le fixent. La sortie qui applique le rang par fait n'est pas testée ici.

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

r01_(pivot_traduction_anglaise_0_1).
r02_(pivot_sens_a_sens_0_2).
methode_01(alignement_automatique(pivot_traduction_anglaise_0_1)).
methode_r1(alignement_automatique(pivot_sens_a_sens_0_2)).
methode_r2(alignement_automatique(pivot_forme_seule_0_2)).

% =================================================================================================================================
% Entrées synthétiques pour transformer/3
% =================================================================================================================================

prov_de(X, prov(f, bloc(X), X)).
concept_n(N, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-n', [N]).
numero(C, N) :- atom_concat('wn30:', Reste, C), sub_atom(Reste, 0, 8, _, A), atom_number(A, N).
lemme(Lemme, N, entree(wordnet30, '3.0', Id, Lemme, P, [concept-C, categorie-n, langue-en, lex_id-0])) :-
    concept_n(N, C), format(atom(Id), '~w/~w', [C, Lemme]), prov_de(Id, P).

inventaire_base([ mo1-[1], mo2-[2], poa-[10, 11], pob-[11, 12], pod-[30, 31], pom-[1, 50], p12-[1, 2], dua-[20, 21], dub-[20, 21] ]).
wordnet_base(Es) :- inventaire_base(I), findall(E, ( member(L-Ns, I), member(N, Ns), lemme(L, N, E) ), Es).

fr(E, Lab, Sens, X) :- fr(E, E, Lab, noun, Sens, X).
fr(E, Iri, Lab, Cat, Sens, entree(dbnary_fr, v1, E, Lab, prov(f, bloc(Iri), E),
                                  [categorie-Cat, categorie_dbnary-'-nom-', langue-fr, nombre_de_sens-N, sens-Sens])) :-
    length(Sens, N).
tr(Tr, Forme, Iri, Ss, entree(dbnary_fr, v1, Tr, Forme, P, [langue-en, traduction_de-Iri, sens-Ss])) :- prov_de(Tr, P).

ressources([ ressource(wordnet30, '3.0', l, wordnet, s, d), ressource(dbnary_fr, v1, l, dbnary, s, d),
             ressource(wolf, w1, l, wolf, s, d), ressource(aat, a1, l, thesaurus, s, d) ]).
lest(entree(wolf, w1, '99999999-n/lest', lest, P, [concept-'wn30:99999999-n', categorie-n, langue-fr])) :- prov_de(lest, P).
termes(Wn, Fr, Tr, Extra, Termes) :- ressources(R), lest(L), append([R, Wn, [L], Extra, Fr, Tr], Termes).
termes(Fr, Tr, Termes) :- wordnet_base(W), termes(W, Fr, Tr, [], Termes).

scenario(mono, [F], [T1]) :- fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1).
scenario(polysemique_seule, [F], [T1]) :- fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1).
scenario(sans_sens, [F], [T1]) :- fr(e1, mot, [s1], F), tr(t1, mo1, e1, [], T1).
scenario(convergence, [F], [T1, T2]) :- fr(e1, mot, [s1], F), tr(t1, poa, e1, [s1], T1), tr(t2, pob, e1, [s1], T2).
scenario(divergence, [F], [T1, T2]) :- fr(e1, mot, [s1], F), tr(t1, mo1, e1, [s1], T1), tr(t2, mo2, e1, [s1], T2).
scenario(deux_synsets_communs, [F], [T1, T2]) :- fr(e1, mot, [s1], F), tr(t1, dua, e1, [s1], T1), tr(t2, dub, e1, [s1], T2).
scenario(un_sens_determine_un_autre_non, [F], [T1, T2]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pod, e1, [s2], T2).
scenario(polysemique_d_un_sens_non_determinant, [F], [T1, T2]) :-
    fr(e1, mot, [s1, s2], F), tr(t1, mo1, e1, [s1], T1), tr(t2, pom, e1, [s2], T2).
% s2 n'a que des synsets déjà au rang 1 par d'autres sens : aucun couple de rang 2
scenario(sens_sans_couple_de_rang_2, [F], [T1, T2, T3]) :-
    fr(e1, mot, [s1, s2, s3], F), tr(t1, mo1, e1, [s1], T1), tr(t2, p12, e1, [s2], T2), tr(t3, mo2, e1, [s3], T3).
% le même synset au rang 1 pour une entrée et au rang 2 pour une autre de même étiquette
scenario(deux_entrees_meme_mot, [F, G], [T1, T2]) :-
    fr(e1, mot, [s1], F), fr(e2, mot, [s2], G), tr(t1, mo1, e1, [s1], T1), tr(t2, pom, e2, [s2], T2).
scenario(tout_au_rang_1, [F, G], [T1, T2]) :-
    fr(e1, mot, [s1], F), fr(e2, autre, [s2], G), tr(t1, mo1, e1, [s1], T1), tr(t2, mo2, e2, [s2], T2).
scenario(sans_traduction_et_verbe, [F, V], [T1]) :-
    fr(e1, mot, [s1], F), fr(ev, ev, mot, verb, [s1], V), tr(t1, mo1, ev, [s1], T1).

% =================================================================================================================================
% Configurations et lancement
% =================================================================================================================================

cfg_regle(R, [config(pivot, wordnet30), config(regle_pivot_dbnary, R)]).
cfg_r2(R, V, [config(pivot, wordnet30), config(regle_pivot_dbnary, R), config(pivot_rang_2, V)]).

lancer_01(T, Res) :- r01_(R), cfg_regle(R, C), transformer:transformer(C, T, Res), !.
lancer_02(T, Res) :- r02_(R), cfg_regle(R, C), transformer:transformer(C, T, Res), !.
lancer_cache(T, Res) :- r02_(R), cfg_r2(R, cache, C), transformer:transformer(C, T, Res), !.
lancer_vm(T, Res) :- r02_(R), cfg_r2(R, visible_marque, C), transformer:transformer(C, T, Res), !.

issue(Cfg, Termes, Issue) :-
    catch(( transformer:transformer(Cfg, Termes, _) -> Issue = reussi ; Issue = echec ), error(_, _), Issue = erreur).
jeu_mono(T) :- scenario(mono, Fr, Tr), termes(Fr, Tr, T).

% =================================================================================================================================
% Modèle de référence (§ 2), repris du fichier précédent : indépendant du code testé
% =================================================================================================================================

francaises(T, Es) :-
    findall(E-fr(Iri, Sens), ( member(entree(dbnary_fr, _, E, _, prov(_, bloc(Iri), _), A), T), memberchk(langue-fr, A),
                              memberchk(categorie-noun, A), memberchk(sens-Sens, A) ), Es0),
    sort(Es0, Es).
traductions(T, Ts) :-
    findall(t(Tr, K, Iri, Ss), ( member(entree(dbnary_fr, _, Tr, F, _, A), T), memberchk(langue-en, A),
                                 memberchk(traduction_de-Iri, A), memberchk(sens-Ss, A), cle_recherche(F, K) ), Ts0),
    sort(Ts0, Ts).
inventaire(T, Inv) :-
    findall(K-C, ( member(entree(wordnet30, _, _, L, _, A), T), memberchk(categorie-n, A), memberchk(concept-C, A),
                   atomic_list_concat(Ms, '_', L), atomic_list_concat(Ms, ' ', L2), cle_recherche(L2, K) ), Ps0),
    sort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Inv).
determines(Ks, Inv, D) :-
    findall(C, ( member(W, Ks), get_assoc(W, Inv, [C]) ), M),
    findall(C, ( member(A, Ks), member(B, Ks), A @< B, get_assoc(A, Inv, CA), get_assoc(B, Inv, CB),
                 ord_intersection(CA, CB, [C]) ), V),
    append(M, V, D0), sort(D0, D).
% les couples de la règle 0.1 et ceux de rang 1
ref_rangs(T, R1, R2, C01) :-
    francaises(T, Es), traductions(T, Ts), inventaire(T, Inv),
    findall(E-C, ( member(E-fr(Iri, _), Es), member(t(_, K, Iri, _), Ts), get_assoc(K, Inv, Cs), member(C, Cs) ), P0),
    sort(P0, C01),
    findall(E-C, ( member(E-fr(Iri, Sens), Es), member(S, Sens),
                   findall(K, ( member(t(_, K, Iri, Ss), Ts), memberchk(S, Ss) ), Ks0), sort(Ks0, Ks),
                   determines(Ks, Inv, [C]) ), R10),
    sort(R10, R1),
    ord_subtract(C01, R1, R2).

% =================================================================================================================================
% La sortie de transformer/3 avec `visible_marque` contre la 0.1 et contre `cache` (§ 3 bis) : liste des violations
% =================================================================================================================================

al_db(Res, al(Id, E, C, P, VP, V, M, S, Via)) :- member(alignement(Id, dbnary_fr, V, E, P, VP, C, M, S, Via), Res).
al_sans_id(Res, L) :- findall(x(E, C, P, VP, V, M, S, Via), al_db(Res, al(_, E, C, P, VP, V, M, S, Via)), L0), msort(L0, L).
al_rang(Res, M, L) :- al_sans_id(Res, L0), include(de_methode(M), L0, L).
de_methode(M, x(_, _, _, _, _, Mx, _, _)) :- Mx == M.
rel_db(Res, r(Id, E, C, M, P)) :- member(relation(Id, lexicalisation, [e(dbnary_fr, _, E), C], M, ressource_externe, P), Res).
rels(Res, L) :- findall(x(E, C, M, P), rel_db(Res, r(_, E, C, M, P)), L0), msort(L0, L).
votes_sans_id(Res, L) :- findall(v(K, C, Es, Fs, St), member(vote(_, K, C, Es, Fs, St), Res), L0), msort(L0, L).
reste(Res, L) :- exclude(terme_du_pivot, Res, L0), msort(L0, L).
terme_du_pivot(alignement(_, dbnary_fr, _, _, _, _, _, _, _, _)).
terme_du_pivot(relation(_, lexicalisation, [e(dbnary_fr, _, _), _], _, _, _)).
terme_du_pivot(vote(_, _, _, _, _, _)).
terme_du_pivot(rang_relation(_, _)).
ids_rels_r2(Res, Ids) :- methode_r2(M2), findall(Id, rel_db(Res, r(Id, _, _, M2, _)), L), sort(L, Ids).

violations_vm(T, R01, Cache, VM, Vs) :-
    ref_rangs(T, R1, R2, C01),
    findall(V, violation_vm(R1, R2, C01, R01, Cache, VM, V), Vs0), sort(Vs0, Vs).

violation_vm(_, _, _, _, C, VM, alignements_de_rang_1_differents_de_cache) :-
    methode_r1(M), al_rang(C, M, A), al_rang(VM, M, B), A \== B.
violation_vm(_, _, _, _, C, VM, alignements_de_rang_2_differents_de_cache_au_statut_pres) :-
    methode_r2(M), al_rang(C, M, A0), al_rang(VM, M, B0), sans_statut(A0, A), sans_statut(B0, B), A \== B.
violation_vm(_, _, _, _, _, VM, statut_non_proposee(E-C, S)) :- al_db(VM, al(_, E, C, _, _, _, _, S, _)), S \== proposee.
violation_vm(_, _, C01, _, _, VM, relations_differentes_de_la_0_1(L)) :-
    findall(E-C, rel_db(VM, r(_, E, C, _, _)), L0), msort(L0, L), L \== C01.
violation_vm(R1, _, _, _, _, VM, methode_de_relation(E-C, M)) :-
    rel_db(VM, r(_, E, C, M, _)),
    ( ord_memberchk(E-C, R1) -> \+ methode_r1(M) ; \+ methode_r2(M) ).
violation_vm(_, _, _, R01, _, VM, provenance_des_relations) :-
    findall(E-C-P, rel_db(R01, r(_, E, C, _, P)), A0), msort(A0, A),
    findall(E-C-P, rel_db(VM, r(_, E, C, _, P)), B0), msort(B0, B), A \== B.
violation_vm(_, _, _, _, _, VM, identifiants_de_relation_en_double) :-
    findall(I, member(relation(I, _, _, _, _, _), VM), L), msort(L, M), sort(L, S), M \== S.
violation_vm(_, _, _, R01, _, VM, votes_differents_de_la_0_1) :-
    votes_sans_id(R01, A), votes_sans_id(VM, B), A \== B.
violation_vm(_, _, _, _, C, VM, autres_termes_changes(Manque, Ajout)) :-
    reste(C, A), reste(VM, B), A \== B, subtract(A, B, Manque), subtract(B, A, Ajout).
% LECTURE L5 : si la transformation porte le marquage, il est exact
violation_vm(_, _, _, _, _, VM, marquage(Marques, Attendus)) :-
    findall(I-N, member(rang_relation(I, N), VM), M0), M0 \== [],
    msort(M0, Marques), ids_rels_r2(VM, Ids), findall(I-2, member(I, Ids), Attendus), Marques \== Attendus.

sans_statut(L0, L) :- findall(x(E, C, P, VP, V, M, Via), member(x(E, C, P, VP, V, M, _, Via), L0), L).

% la sortie `visible_marque` idéale, construite d'après le § 3 bis à partir de la 0.1 et de `cache` (témoin des mutants)
ideale(R01, Cache, VM) :-
    methode_r2(M2),
    findall(X, ( member(X0, Cache), ideal_terme(X0, X) ), Base0),
    exclude([X]>>(X = vote(_, _, _, _, _, _)), Base0, Base),
    findall(relation(Id2, lexicalisation, [e(dbnary_fr, V, E), C], M2, ressource_externe, P),
            ( member(alignement(_, dbnary_fr, V, E, _, _, C, M2, rang_inferieur, _), Cache),
              member(relation(Id1, lexicalisation, [e(dbnary_fr, V, E), C], _, ressource_externe, P), R01),
              atom_concat(ideal_, Id1, Id2) ), Nouvelles),
    findall(vote(A, B, C, D, E, F), member(vote(A, B, C, D, E, F), R01), Votes),
    append([Base, Nouvelles, Votes], VM).
ideal_terme(alignement(I, dbnary_fr, V, E, P, VP, C, M, rang_inferieur, Via),
            alignement(I, dbnary_fr, V, E, P, VP, C, M, proposee, Via)) :- !.
ideal_terme(X, X).

comparer(T, Vs) :-
    lancer_01(T, R01), lancer_cache(T, C), lancer_vm(T, VM), violations_vm(T, R01, C, VM, Vs).
tronquer(L, L2) :- length(L, N), ( N =< 4 -> L2 = L ; length(L2, 4), append(L2, _, L) ).

% =================================================================================================================================
% Jeux pseudo-aléatoires (transformer/3)
% =================================================================================================================================

graine_fixe(2512).
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE : un entier', A) )
    ;   G = 7
    ).
graines([F, V]) :- graine_fixe(F), graine_variable(V).

jeu_aleatoire(Graine, Termes) :-
    set_random(seed(Graine)),
    findall(M-Ns, ( between(1, 30, I), format(atom(M), 'w~d', [I]), synsets_au_hasard(25, Ns) ), Vocab),
    findall(E, ( member(M-Ns, [cva-[101, 102], cvb-[102, 103], cvm-[104], cvp-[104, 105]|Vocab]), member(N, Ns),
                 lemme(M, N, E) ), Wn),
    pairs_keys(Vocab, Mots0), append(Mots0, [inconnu1, inconnu2], Mots),
    numlist(1, 120, Is),
    maplist(entree_au_hasard(Mots), Is, Fr, TrsL),
    numlist(121, 125, Js), maplist(entree_convergente, Js, FrC, TrsC),
    % un même mot sur deux entrées, qui met un même synset au rang 1 par l'une et au rang 2 par l'autre (quelle que soit la graine)
    fr(f126, part, [s126_1], FP1), fr(f127, part, [s127_1], FP2),
    tr(t126_1, cvm, f126, [s126_1], TP1), tr(t127_1, cvp, f127, [s127_1], TP2),
    append(TrsL, Tr0), append(TrsC, Tr1), append([FP1, FP2|Fr], FrC, FrTout), append([TP1, TP2|Tr0], Tr1, TrTout),
    termes(Wn, FrTout, TrTout, [], Termes).
synsets_au_hasard(Max, Ns) :-
    (   maybe(0.4) -> K = 1 ; random_between(2, 3, K) ),
    findall(N, ( between(1, K, _), random_between(1, Max, N) ), Ns0), sort(Ns0, Ns).
entree_convergente(I, F, [U1, U2]) :-
    format(atom(E), 'f~d', [I]), format(atom(Lab), 'mot~d', [I]), format(atom(S), 's~d_1', [I]),
    fr(E, Lab, [S], F),
    format(atom(T1), 't~d_1', [I]), format(atom(T2), 't~d_2', [I]),
    tr(T1, cva, E, [S], U1), tr(T2, cvb, E, [S], U2).
entree_au_hasard(Mots, I, F, Trs) :-
    format(atom(E), 'f~d', [I]),
    ( maybe(0.15), I > 10 -> J is I - 10 ; J = I ),           % des étiquettes partagées entre entrées
    format(atom(Lab), 'mot~d', [J]),
    random_between(0, 3, NS), findall(S, ( between(1, NS, K), format(atom(S), 's~d_~d', [I, K]) ), Sens),
    ( maybe(0.1) -> Cat = verb ; Cat = noun ),
    fr(E, E, Lab, Cat, Sens, F),
    random_between(0, 6, NT), findall(Q, between(1, NT, Q), Qs),
    maplist(traduction_au_hasard(Mots, E, Sens, I), Qs, Trs).
traduction_au_hasard(Mots, E, Sens, I, J, T) :-
    format(atom(Tr), 't~d_~d', [I, J]), random_member(M, Mots),
    (   ( Sens == [] ; maybe(0.3) ) -> Ss = []
    ;   maybe(0.1), Sens = [_, _|_] -> random_permutation(Sens, [A, B|_]), sort([A, B], Ss)
    ;   random_member(S, Sens), Ss = [S]
    ),
    tr(Tr, M, E, Ss, T).

octets(R, S) :- with_output_to(string(S), ( member(X, R), write_canonical(X), nl, fail ; true )).

% =================================================================================================================================
:- begin_tests(rang2_configuration).

test(cache_est_acceptee_avec_la_0_2, [true(I == reussi)]) :- jeu_mono(T), r02_(R), cfg_r2(R, cache, C), issue(C, T, I).
test(visible_marque_est_acceptee_avec_la_0_2, [true(I == reussi)]) :-
    jeu_mono(T), r02_(R), cfg_r2(R, visible_marque, C), issue(C, T, I).
% LECTURE L1
test(valeur_inconnue_est_une_erreur,
     [forall(member(V, [visible, marque, visible_marquee, 'VISIBLE_MARQUE', cache_marque, rang_2(visible_marque), '', 2, "cache"])),
      true(I == erreur)]) :-
    jeu_mono(T), r02_(R), cfg_r2(R, V, C), issue(C, T, I).
test(valeur_inconnue_refusee_avec_la_0_1_aussi, [true(I == erreur)]) :-
    jeu_mono(T), r01_(R), cfg_r2(R, visible, C), issue(C, T, I).
test(visible_marque_avec_la_0_1_est_une_erreur, [true(I == erreur)]) :-
    jeu_mono(T), r01_(R), cfg_r2(R, visible_marque, C), issue(C, T, I).
test(visible_marque_sans_regle_donc_0_1_est_une_erreur, [true(I == erreur)]) :-
    jeu_mono(T), issue([config(pivot, wordnet30), config(pivot_rang_2, visible_marque)], T, I).
% cas limite : sans aucune entrée DBnary, la configuration est refusée de même
test(valeur_inconnue_refusee_sans_entree_dbnary, [true(I == erreur)]) :-
    termes([], [], T), r02_(R), cfg_r2(R, visible, C), issue(C, T, I).
test(visible_marque_avec_0_1_refusee_sans_entree_dbnary, [true(I == erreur)]) :-
    termes([], [], T), r01_(R), cfg_r2(R, visible_marque, C), issue(C, T, I).
% LECTURE L2
test(cache_avec_la_0_1_est_une_erreur_ou_la_0_1) :-
    scenario(polysemique_seule, Fr, Tr), termes(Fr, Tr, T), r01_(R), cfg_r2(R, cache, C),
    lancer_01(T, A),
    catch(( transformer:transformer(C, T, B) -> A == B ; fail ), error(_, _), true).
% LECTURE L3
test(deux_valeurs_contradictoires_sont_une_erreur, [true(I == erreur)]) :-
    jeu_mono(T), r02_(R), issue([config(pivot, wordnet30), config(regle_pivot_dbnary, R),
                                 config(pivot_rang_2, cache), config(pivot_rang_2, visible_marque)], T, I).

:- end_tests(rang2_configuration).

% =================================================================================================================================
:- begin_tests(rang2_cache).

test(cache_identique_a_la_0_2_sans_option_sur_les_scenarios, [true(Echecs == [])]) :-
    findall(N, ( scenario(N, Fr, Tr), termes(Fr, Tr, T), \+ ( lancer_02(T, A), lancer_cache(T, B), A == B ) ), Echecs).
test(cache_identique_a_la_0_2_sur_les_jeux_aleatoires) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_02(T, A), lancer_cache(T, B), A == B )).
% le comportement est bien celui du § 3 : le rang 2 reste `rang_inferieur`, sans relation, sans marquage
test(cache_ne_donne_ni_relation_ni_marque_au_rang_2, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-X, ( member(G, Gs), jeu_aleatoire(G, T), lancer_cache(T, C), ref_rangs(T, R1, R2, _),
                   findall(E-K, rel_db(C, r(_, E, K, _, _)), L0), msort(L0, L),
                   findall(E-K, al_db(C, al(_, E, K, _, _, _, _, rang_inferieur, _)), I0), msort(I0, I),
                   ( L \== R1 -> X = relations ; I \== R2 -> X = rang_2 ; member(rang_relation(_, _), C) -> X = marque ; fail ) ),
            Echecs).
% cas limite et négatif : `visible_marque` change la sortie dès qu'il y a un rang 2 (sinon `cache` serait satisfait trivialement)
test(visible_marque_differe_de_cache_quand_il_y_a_un_rang_2) :-
    scenario(polysemique_seule, Fr, Tr), termes(Fr, Tr, T), lancer_cache(T, A), lancer_vm(T, B), A \== B.
test(sans_aucun_rang_2_les_deux_valeurs_donnent_la_meme_sortie, [true(A == B)]) :-
    scenario(tout_au_rang_1, Fr, Tr), termes(Fr, Tr, T), lancer_cache(T, A0), lancer_vm(T, B0), msort(A0, A), msort(B0, B).

:- end_tests(rang2_cache).

% =================================================================================================================================
:- begin_tests(rang2_visible).

test(sur_tous_les_scenarios, [true(Echecs == [])]) :-
    findall(N-V, ( scenario(N, Fr, Tr), termes(Fr, Tr, T),
                   ( comparer(T, Vs) -> true ; Vs = [echec_de_transformer] ), Vs \== [], tronquer(Vs, V) ), Echecs).
test(sur_les_jeux_aleatoires, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-V, ( member(G, Gs), jeu_aleatoire(G, T), comparer(T, Vs), Vs \== [], tronquer(Vs, V) ), Echecs).
test(le_generateur_exerce_les_deux_rangs_et_les_couples_partages) :-
    graines(Gs),
    forall(member(G, Gs),
           ( jeu_aleatoire(G, T), ref_rangs(T, R1, R2, _), length(R1, N1), length(R2, N2), N1 >= 10, N2 >= 10,
             francaises(T, Es), findall(E-L, ( member(entree(dbnary_fr, _, E, L, _, _), T), memberchk(E-_, Es) ), Ls),
             % un même (mot, concept) au rang 1 par une entrée et au rang 2 par une autre
             once(( member(E1-C, R1), member(E2-C, R2), memberchk(E1-L, Ls), memberchk(E2-L, Ls) )) )).
test(relation_et_vote_au_rang_2) :-
    scenario(polysemique_seule, Fr, Tr), termes(Fr, Tr, T), lancer_vm(T, R), concept_n(10, C), methode_r2(M),
    once(rel_db(R, r(_, e1, C, M, _))),
    once(( member(vote(_, mot, C, Es, Fs, proposee), R), memberchk(e(dbnary_fr, v1, e1), Es), memberchk(dbnary, Fs) )),
    memberchk(alignement(_, dbnary_fr, v1, e1, wordnet30, '3.0', C, M, proposee, [t1]), R).
test(rien_n_est_certifie) :-
    scenario(polysemique_seule, Fr, Tr), termes(Fr, Tr, T), lancer_vm(T, R),
    \+ member(alignement(_, _, _, _, _, _, _, _, attestee, _), R), \+ member(vote(_, _, _, _, _, attestee), R),
    once(rel_db(R, _)).
test(aucune_exhaustivite) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_vm(T, R), once(rel_db(R, _)),
                                        \+ ( sub_term(S, R), compound(S), functor(S, A, _), sub_atom(A, _, _, _, exhaust) ) )).
test(deterministe) :-
    graines(Gs), forall(member(G, Gs), ( jeu_aleatoire(G, T), lancer_vm(T, A), lancer_vm(T, B), A == B,
                                        octets(A, S), octets(B, S) )).

% mutants : le contrôle rejette des sorties fautives (témoins construits d'après le § 3 bis, sans la sortie testée)
base_mutation(T, R01, C, VM) :-
    scenario(un_sens_determine_un_autre_non, Fr, Tr), termes(Fr, Tr, T), lancer_01(T, R01), lancer_02(T, C), ideale(R01, C, VM).
detecte(T, R01, C, Mutant, Label) :- violations_vm(T, R01, C, Mutant, Vs), memberchk(Label, Vs).
test(mutant_temoin_ideal_sans_violation, [true(Vs == [])]) :- base_mutation(T, R01, C, VM), violations_vm(T, R01, C, VM, Vs).
test(mutant_relation_de_rang_2_oubliee) :-
    base_mutation(T, R01, C, VM), methode_r2(M),
    once(select(relation(_, lexicalisation, _, M, _, _), VM, Mu)), detecte(T, R01, C, Mu, relations_differentes_de_la_0_1(_)).
test(mutant_statut_rang_inferieur_conserve) :-
    base_mutation(T, R01, C, VM), methode_r2(M), R = dbnary_fr,
    once(select(alignement(I, R, V, E, P, VP, K, M, proposee, Via), VM, alignement(I, R, V, E, P, VP, K, M, rang_inferieur, Via), Mu)),
    detecte(T, R01, C, Mu, statut_non_proposee(E-K, rang_inferieur)).
test(mutant_relation_de_rang_2_a_la_methode_de_rang_1) :-
    base_mutation(T, R01, C, VM), methode_r1(M1), methode_r2(M2),
    once(select(relation(I, lexicalisation, [E, K], M2, S, P), VM, relation(I, lexicalisation, [E, K], M1, S, P), Mu)),
    detecte(T, R01, C, Mu, methode_de_relation(_, M1)).
test(mutant_vote_oublie) :-
    base_mutation(T, R01, C, VM), once(select(vote(_, _, _, _, _, _), VM, Mu)),
    detecte(T, R01, C, Mu, votes_differents_de_la_0_1).
% un alignement altéré est vu, à chacun des deux rangs
test(mutant_alignement_de_rang_1_altere) :-
    base_mutation(T, R01, C, VM), methode_r1(M), R = dbnary_fr,
    once(select(alignement(I, R, V, E, P, VP, K, M, S, _), VM, alignement(I, R, V, E, P, VP, K, M, S, [autre]), Mu)),
    detecte(T, R01, C, Mu, alignements_de_rang_1_differents_de_cache).
test(mutant_alignement_de_rang_2_altere) :-
    base_mutation(T, R01, C, VM), methode_r2(M), R = dbnary_fr,
    once(select(alignement(I, R, V, E, P, VP, K, M, S, _), VM, alignement(I, R, V, E, P, VP, K, M, S, [autre]), Mu)),
    detecte(T, R01, C, Mu, alignements_de_rang_2_differents_de_cache_au_statut_pres).
test(les_filtres_par_methode_ne_sont_pas_vides, [true(N1-N2 == 1-2)]) :-
    base_mutation(_, _, C, _), methode_r1(M1), methode_r2(M2), al_rang(C, M1, A), al_rang(C, M2, B), length(A, N1), length(B, N2).
test(mutant_marquage_en_trop) :-
    base_mutation(T, R01, C, VM), methode_r1(M1), once(member(relation(I, lexicalisation, _, M1, _, _), VM)),
    detecte(T, R01, C, [rang_relation(I, 2)|VM], marquage(_, _)).

:- end_tests(rang2_visible).

% =================================================================================================================================
% Le K construit par la commande sur des ressources inventées, chargé par le noyau (I8, I9, I10)
%   jeu(Synsets : N-Lemmes, Entrees : ent(Mot, K, Sens, Forme-NumeroDeSens (0 : sans sens)), Wolf : N-Mot)
% =================================================================================================================================

jeu_k(principal, jeu([ 90000001-[zorgon, rorp], 90000002-[wug, blick], 90000003-[wug], 90000004-[blick], 90000005-[toma],
                       90000006-[toma], 90000013-[dorp], 90000014-[dorp], 90000015-[rorp] ],
                     [ ent(duo, 1, [1, 2], [wug-1, blick-1, wug-2]),     % 2 au rang 1 ; 3 et 4 au rang 2
                       ent(machin, 1, [1], [zorgon-1]),                  % rang 1
                       ent(bidule, 1, [1], [wug-1, blick-1]),            % 2 au rang 1 ; 3 et 4 au rang 2
                       ent(truc, 1, [1], [toma-1]),                      % rang 2
                       ent(chose, 1, [1], [zorgon-0]),                   % sans sens : rang 2 ; le sens 1 reste ouvert
                       ent(mixte, 1, [1], [dorp-1]),                     % rang 2 ; WOLF porte aussi 13
                       ent(bip, 1, [1], [zorgon-1]),                     % (bip, 1) au rang 1 ...
                       ent(bip, 2, [1], [rorp-1]) ],                     % ... et au rang 2 par l'entrée 2 ; 15 au rang 2
                     [ 90000001-lest, 90000013-mixte, 90000006-seulwolf ])).
jeu_k(sans_rang_2, jeu([ 90000001-[zorgon], 90000005-[toma] ],
                       [ ent(machin, 1, [1], [zorgon-1]), ent(truc, 1, [1], [toma-1]) ], [ 90000001-lest ])).
% trio : le sens 2 n'a que des synsets déjà au rang 1 par les sens 1 et 3 (aucun couple de rang 2)
jeu_k(trio, jeu([ 90000011-[azor, pzor], 90000012-[bzor, pzor] ],
                [ ent(trio, 1, [1, 2, 3], [azor-1, pzor-2, bzor-3]) ], [ 90000011-lest ])).
% un pas d'inclusion 41 -> 42 ; `ouvrant` 2 sans traduction (ouvert partout) ; `flou` par le seul rang 2 (ouvert en `cache`)
jeu_k(hier, jeu([ 90000041-[hia, hipoly], 90000042-[hic], 90000043-[hipoly] ],
                [ ent(ouvrant, 1, [1, 2], [hia-1]), ent(flou, 1, [1], [hipoly-1]) ], [ 90000042-lest ])).
% entrées sans sens déclaré : `nu` sans traduction, `seul` avec une traduction (lexicalisé au seul rang 2)
jeu_k(sans_sens_declare, jeu([ 90000051-[sia] ], [ ent(nu, 1, [], []), ent(seul, 1, [], [sia-0]) ], [ 90000051-lest ])).
jeu_k(alea(Graine), jeu(Synsets, Entrees, Wolf)) :-
    set_random(seed(Graine)),
    findall(N-[F], ( between(1, 14, I), N is 90000020 + I, format(atom(F), 'fil~d', [I]) ), Base),
    findall(M-Ns, ( between(1, 16, I), format(atom(M), 'eng~d', [I]), synsets_au_hasard(14, Ns0),
                    findall(N, ( member(X, Ns0), N is 90000020 + X ), Ns) ), Vocab0),
    Vocab = [cva-[90000021, 90000022], cvb-[90000022, 90000023], cvm-[90000024], cvp-[90000024, 90000025]|Vocab0],
    findall(N-Ls, ( member(N-[F], Base), findall(M, ( member(M-Ns, [cvn-[90000025]|Vocab]), memberchk(N, Ns) ), Ms), Ls = [F|Ms] ),
            Synsets),
    pairs_keys(Vocab, Mots),
    findall(E, ( between(1, 36, I), entree_k_alea(Mots, I, E) ), Es0),
    % `rouv` 2 : ses seuls synsets sont au rang 1 par les sens 1 et 3 (rouvert par 0.2.1)
    Entrees = [ent(conv, 1, [1], [cva-1, cvb-1]), ent(part, 1, [1], [cvm-1]), ent(part, 2, [1], [cvp-1]),
               ent(rouv, 1, [1, 2, 3], [cvm-1, cvp-2, cvn-3])|Es0],
    findall(N-M, ( between(1, 12, _), random_between(1, 14, X), N is 90000020 + X, random_between(1, 28, J),
                   format(atom(M), 'mot~d', [J]) ), Wolf0),
    sort(Wolf0, Wolf).
entree_k_alea(Mots, I, ent(Mot, K, Sens, Trs)) :-
    ( I > 28 -> J is I - 28, K = 2 ; J = I, K = 1 ),
    format(atom(Mot), 'mot~d', [J]),
    random_between(0, 3, NS), findall(S, between(1, NS, S), Sens),
    random_between(0, 4, NT),
    findall(F-S, ( between(1, NT, _), random_member(F, Mots),
                   ( ( Sens == [] ; maybe(0.3) ) -> S = 0 ; random_member(S, Sens) ) ), Trs).

% --- écriture des ressources ---------------------------------------------------------------------------------------------------
nouveau_dossier(D) :- tmp_file(k_rang2, D), make_directory_path(D), assertz(a_nettoyer(D)).
chemin(D, N, P) :- atomic_list_concat([D, '/', N], P).
ecrire(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), write(S, Texte), close(S)).
ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

% hiérarchie inventée (synset, hyperonyme) : une chaîne sur les synsets des jeux aléatoires, un pas dans le jeu `hier`
hyperonyme(90000041, 90000042).
hyperonyme(N, P) :- between(90000021, 90000033, N), P is N + 1.
pointeurs(N, Texte) :-
    findall(X, ( hyperonyme(N, P), format(string(X), " @ ~d n 0000", [P]) ), Xs),
    length(Xs, Nb), atomics_to_string(Xs, Corps), format(string(Texte), "~|~`0t~d~3+~s", [Nb, Corps]).

data_noun(Synsets, Texte) :-
    findall(L, ( member(N-Ls, Synsets), length(Ls, Nb),
                 findall(X, ( member(Lm, Ls), format(string(X), "~w 0", [Lm]) ), Xs), atomics_to_string(Xs, " ", Mots),
                 pointeurs(N, Ptr),
                 format(string(L), "~d 03 n ~|~`0t~16r~2+ ~s ~s | un nom~n", [N, Nb, Mots, Ptr]) ), Lignes),
    atomics_to_string(["  1 Echantillon synthetique : licence inventee\n"|Lignes], Texte).

prefixes("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .
@prefix lexinfo: <http://www.lexinfo.net/ontology/2.0/lexinfo#> .
@prefix lexvo: <http://lexvo.org/id/iso639-3/> .
@prefix ontolex: <http://www.w3.org/ns/lemon/ontolex#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .
@prefix lime: <http://www.w3.org/ns/lemon/lime#> .
@prefix dcterms: <http://purl.org/dc/terms/> .
").

entree_ttl(ent(M, K, Sens, _), T) :-
    findall(R, ( member(N, Sens), format(string(R), "dbn-fra:__ws_~d_~w__nom__~d", [N, M, K]) ), Refs),
    findall(D, ( member(R, Refs), format(string(D), "~s a ontolex:LexicalSense .~n", [R]) ), Ds),
    atomics_to_string(Ds, Decl),
    ( Refs == [] -> Lien = "" ; atomics_to_string(Refs, ", ", Liste), format(string(Lien), " ;~n    ontolex:sense ~s", [Liste]) ),
    format(string(T), "dbn-fra:~w__nom__~d a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"~w\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun~s .
~s", [M, K, M, Lien, Decl]).
tr_ttl(M, K, I, F, T) :-
    format(string(T), "dbn-fra:__tr_eng_~d_~w__nom__~d a dbnary:Translation ;
    dbnary:isTranslationOf dbn-fra:~w__nom__~d ;
    dbnary:targetLanguage lexvo:eng ;
    dbnary:writtenForm \"~w\"@en .
", [I, M, K, M, K, F]).
lien_ttl(M, K, I, N, T) :-
    ( N =:= 0 -> T = ""
    ; format(string(T), "dbn-fra:__tr_eng_~d_~w__nom__~d dbnary:isTranslationOf dbn-fra:__ws_~d_~w__nom__~d .
", [I, M, K, N, M, K]) ).

dbnary_textes(Entrees, Onto, Enh, Lime) :-
    prefixes(P),
    findall(T, ( member(E, Entrees), entree_ttl(E, T) ), Es),
    findall(T, ( member(ent(M, K, _, Trs), Entrees), nth1(I, Trs, F-_), tr_ttl(M, K, I, F, T) ), Ts),
    findall(T, ( member(ent(M, K, _, Trs), Entrees), nth1(I, Trs, _-N), lien_ttl(M, K, I, N, T) ), Ls),
    append([[P], Es, Ts], O0), atomics_to_string(O0, Onto),
    atomics_to_string([P|Ls], Enh),
    atomics_to_string([P, "<http://kaiko.getalp.org/dbnary/fra/fra_dbnary_lexicon> a lime:Lexicon ;
    dbnary:wiktionaryDumpVersion \"20261101\" ;
    dcterms:created \"2026-11-01\" .
"], Lime).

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

% l'archive AAT porte des dates : une seule est fabriquée et copiée, pour que les constructions soient comparables à l'octet
:- dynamic zip_commun/1.
zip_aat(Zip) :- zip_commun(Zip), !.
zip_aat(Zip) :-
    nouveau_dossier(D),
    chemin(D, 'AATOut_HierarchicalRels.nt', FH), aat_h(TH), ecrire(FH, TH),
    chemin(D, 'AATOut_1Subjects.nt', FS), aat_s(TS), ecrire(FS, TS),
    chemin(D, 'AATOut_2Terms.nt', FT), aat_t(TT), ecrire(FT, TT),
    chemin(D, 'explicit.zip', Zip),
    process_create(path(zip), ['-q', '-X', '-j', Zip, FH, FS, FT], [process(Pz)]), process_wait(Pz, exit(0)),
    assertz(zip_commun(Zip)).

% Options : les termes config(regle_pivot_dbnary, _) et config(pivot_rang_2, _) à écrire (aucun : la clé est absente)
ecrire_config(D, jeu(Synsets, Entrees, Wolf), Options, Jugements, Config) :-
    chemin(D, 'wn/dict/data.noun', N), data_noun(Synsets, TN), ecrire(N, TN),
    dbnary_textes(Entrees, TO, TE, TL),
    chemin(D, 'dbnary/fr_dbnary_ontolex.ttl.bz2', DO), ecrire_bz2(DO, TO),
    chemin(D, 'dbnary/fr_dbnary_enhancement.ttl.bz2', DE), ecrire_bz2(DE, TE),
    chemin(D, 'dbnary/fr_dbnary_lime.ttl.bz2', DL), ecrire_bz2(DL, TL),
    chemin(D, 'jugements.pl', J), ecrire(J, Jugements),
    findall(L, ( member(S-M, Wolf), format(string(L), "~d-n\tfra:lemma\t~w~n", [S, M]) ), LW),
    atomics_to_string(["# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n"|LW], TW),
    chemin(D, 'omw/wn-data-fra.tab', W), ecrire(W, TW),
    zip_aat(ZipCommun),
    chemin(D, 'aat/explicit.zip', Zip), file_directory_name(Zip, ZD), make_directory_path(ZD), copy_file(ZipCommun, Zip),
    maplist([F, H]>>empreinte_fichier(F, H), [N, W, DO, DE, DL, Zip], [HN, HW, HDO, HDE, HDL, HZ]),
    chemin(D, wn, RWn), chemin(D, omw, ROmw), chemin(D, dbnary, RDb), chemin(D, aat, RAat),
    Cfg0 = [
        config(nom_de_la_configuration, 'pivot synthetique'),
        config(pivot, wordnet30),
        config(perimetre_restreint, false),
        config(familles_editoriales, [wordnet]),
        config(jugements, 'jugements.pl'),
        config(redaction_fichier, 'config.pl'),
        historique(aucun, 'K d essai : aucun jugement'),
        k_nomme(k_rang2_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [], iconographie_fr, complet),
        regle_statut(statut_effectif_0_1, '0.1', 'regle du statut effectif de l essai'),
        regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', 'l hyperonymie nominale de l essai vaut inclusion',
                      'justification de l essai', hyperonymie, inclusion, [instance_n_est_pas_une_inclusion]),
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
    append(Cfg0, Options, Cfg),
    chemin(D, 'config.pl', Config),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), forall(member(T, Cfg), format(S, "~q.~n", [T])), close(S)).

construire_dans(Config, Sortie, Code, Err) :-
    ici_(Ici), atomic_list_concat([Ici, '/../../oedipamaas/k/construire.pl'], Construire),
    process_create(path(swipl), [Construire, '--config', Config, '--sortie', Sortie],
                   [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(P)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(P, exit(Code)).

% --- la construction d'une variante, et ce que le noyau en voit ------------------------------------------------------------------
options(v01, [config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)]).
options(v02, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2)]).
options(cache, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2), config(pivot_rang_2, cache)]).
options(vm, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2), config(pivot_rang_2, visible_marque)]).
options(vm_01, [config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1), config(pivot_rang_2, visible_marque)]).
options(vm_defaut, [config(pivot_rang_2, visible_marque)]).
options(sans_option, []).
options(inconnue, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2), config(pivot_rang_2, visible)]).

:- dynamic k_cache/2.
% k(Jeu, Variante, Jugements) -> k(Code, Err, Dossier, Sortie, Termes, Manifeste, Faits, Marques)
%   Faits  : f(Langue, Cat, Mot, Noeud, NatureDuFondement, Rang) pour chaque sens/4 visible
%   Marques : ce que rend connaissances_k:rang_relation/2 (liste R-N), ou `indisponible` s'il n'existe pas
construit(Jeu, Variante, K) :- construit(Jeu, Variante, "% aucun jugement\n", K).
construit(Jeu, Variante, Jug, K) :-
    Cle = c(Jeu, Variante, Jug),
    (   k_cache(Cle, K0) -> K = K0
    ;   once(jeu_k(Jeu, J)), options(Variante, Os),
        nouveau_dossier(D), ecrire_config(D, J, Os, Jug, Config), chemin(D, sortie, S),
        construire_dans(Config, S, Code, Err),
        chemin(S, 'k.pl', KPl), chemin(S, 'manifeste.pl', MPl),
        (   memberchk(Code, [0, 1]), exists_file(KPl)
        ->  lire_termes(KPl, k, Ts), lire_termes(MPl, manifeste, Man)
        ;   Ts = [], Man = []
        ),
        (   Code == 0 -> connaissances_k:charger(S), faits_noyau(J, Faits), marques_chargees(Marques)
        ;   Faits = [], Marques = indisponible
        ),
        K = k(Code, Err, D, S, Ts, Man, Faits, Marques),
        assertz(k_cache(Cle, K))
    ).
termes_k(Jeu, V, Ts) :- construit(Jeu, V, k(Code, Err, _, _, Ts, _, _, _)), exiger_code_0(Code, Err).
faits_k(Jeu, V, Fs) :- construit(Jeu, V, k(Code, Err, _, _, _, _, Fs, _)), exiger_code_0(Code, Err), Fs \== [].
marques_k(Jeu, V, Ms) :- construit(Jeu, V, k(Code, Err, _, _, _, _, _, Ms)), exiger_code_0(Code, Err).
exiger_code_0(0, _) :- !.
exiger_code_0(Code, Err) :- format(user_error, "construction de K : code ~w~n~s~n", [Code, Err]), fail.

marques_chargees(M) :-
    catch(( findall(R-N, connaissances_k:rang_relation(R, N), L), msort(L, M) ), error(existence_error(_, _), _), M = indisponible).

faits_noyau(jeu(Synsets, Entrees, Wolf), Faits) :-
    findall(fr-M, ( member(ent(M, _, _, _), Entrees) ; member(_-M, Wolf) ), Fr),
    findall(en-M, ( member(_-Ls, Synsets), member(M, Ls) ), En),
    append(Fr, En, Mots0), sort(Mots0, Mots),
    findall(f(L, Cat, M, N, Nature, Rang),
            ( member(L-M, Mots), connaissances_k:sens(L, Cat, M, N),
              connaissances_k:fondement(sens(L, Cat, M, N), F), nature(F, Nature, prov_k(Items, _)), rang_du_fait(Items, Rang) ),
            Faits0),
    msort(Faits0, Faits).
nature(attestee(P), attestee, P).
nature(postulat(Id, P), postulat(Id), P).
nature(hypothese(N, P, C), hypothese(N, C), P).
% § 3 bis : rang 2 ssi toutes les relations citées sont de rang 2 (LECTURE L4 : sans relation citée, le fait n'est pas de rang 2)
rang_du_fait(Items, Rang) :-
    findall(R, member(rel(R), Items), Rs),
    (   Rs \== [], forall(member(R, Rs), catch(connaissances_k:rang_relation(R, 2), error(existence_error(_, _), _), fail))
    ->  Rang = 2 ; Rang = 1 ).

% les sens (sans la nature ni le rang), concepts ou ouverts
concepts(Fs, L) :- findall(s(La, C, M, N), ( member(f(La, C, M, N, _, _), Fs), integer(N) ), L0), sort(L0, L).
concepts_de_rang(Fs, R, L) :- findall(s(La, C, M, N), ( member(f(La, C, M, N, _, R), Fs), integer(N) ), L0), sort(L0, L).
ouverts(Fs, L) :- findall(s(La, C, M, N), ( member(f(La, C, M, N, _, _), Fs), \+ integer(N) ), L0), sort(L0, L).
avec_nature_concepts(Fs, L) :- findall(s(La, C, M, N, Nat), ( member(f(La, C, M, N, Nat, _), Fs), integer(N) ), L0), sort(L0, L).
avec_nature_ouverts(Fs, L) :- findall(s(La, C, M, N, Nat), ( member(f(La, C, M, N, Nat, _), Fs), \+ integer(N) ), L0), sort(L0, L).
ecart(A, B, ecart(Manque, Trop)) :- subtract(A, B, Manque), subtract(B, A, Trop).

% --- les sens ouverts attendus, d'après le jeu seul (§ 2, § 3, 0.2.1) ; V = v01 | cache | vm -------------------------------------
synsets_de(Synsets, F, Cs) :- findall(N, ( member(N-Ls, Synsets), memberchk(F, Ls) ), Cs0), sort(Cs0, Cs).
inventaire_jeu(Synsets, Inv) :-
    findall(F-N, ( member(N-Ls, Synsets), member(F, Ls) ), Ps0), sort(Ps0, Ps),
    group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Inv).
ws_iri(N, M, K, Iri) :- format(atom(Iri), 'http://kaiko.getalp.org/dbnary/fra/__ws_~d_~w__nom__~d', [N, M, K]).
couple_de(Synsets, Trs, C) :- member(F-_, Trs), synsets_de(Synsets, F, Cs), member(C, Cs).
% le sens S détermine C
determine_sens(Inv, Trs, S, C) :- findall(F, member(F-S, Trs), Ks0), sort(Ks0, Ks), determines(Ks, Inv, [C]).
rang_1_de(Inv, Sens, Trs, C) :- member(S, Sens), determine_sens(Inv, Trs, S, C), !.
% la traduction F-S est citée dans un Via
citee(v01, Synsets, _, _, _, F-_) :- synsets_de(Synsets, F, [_|_]).
citee(cache, Synsets, Inv, _, Trs, F-S) :- S > 0, synsets_de(Synsets, F, Cs), member(C, Cs), determine_sens(Inv, Trs, S, C).
citee(vm, Synsets, Inv, Sens, Trs, F-S) :-
    (   citee(cache, Synsets, Inv, Sens, Trs, F-S)
    ;   synsets_de(Synsets, F, Cs), member(C, Cs), \+ rang_1_de(Inv, Sens, Trs, C)
    ).
% tous les nœuds ouverts attendus : les sens déclarés non couverts, et l'entrée sans sens déclaré qui n'a aucune lexicalisation
% dans la variante (SPECIFICATION_K § 7.1 et § 7.2 : « une entrée sans lexicalisation non rejetée » est le nœud `ouvert(Id)`)
ouverts_ref(jeu(Synsets, Entrees, _), V, Ouverts) :-
    inventaire_jeu(Synsets, Inv),
    findall(s(fr, n, M, ouvert(Iri)),
            ( member(ent(M, K, Sens, Trs), Entrees), ouvert_attendu(V, Synsets, Inv, M, K, Sens, Trs, Iri) ),
            L0),
    sort(L0, Ouverts).
ouvert_attendu(V, Synsets, Inv, M, K, Sens, Trs, Iri) :-
    member(S, Sens),
    \+ ( member(F-S, Trs), citee(V, Synsets, Inv, Sens, Trs, F-S) ),
    ws_iri(S, M, K, Iri).
ouvert_attendu(V, Synsets, _, M, K, [], Trs, Iri) :-
    \+ lexicalisee_sans_sens(V, Synsets, Trs),
    format(atom(Iri), 'http://kaiko.getalp.org/dbnary/fra/~w__nom__~d', [M, K]).
% sans sens déclaré, aucun couple n'est au rang 1 : `cache` ne donne aucune lexicalisation
lexicalisee_sans_sens(V, Synsets, Trs) :- V \== cache, once(couple_de(Synsets, Trs, _)).
ouverts_vus(Jeu, V, L) :- faits_k(Jeu, V, Fs), ouverts(Fs, L).
mots_ouverts(V, Ms) :- ouverts_vus(sans_sens_declare, V, L), findall(M, member(s(_, _, M, _), L), L0), sort(L0, Ms).
charger_k(Jeu, V) :-
    construit(Jeu, V, k(Code, Err, _, S, _, _, _, _)), exiger_code_0(Code, Err), connaissances_k:charger(S).
noeuds_ouverts(Jeu, V, Ns) :-
    faits_k(Jeu, V, Fs), findall(O, member(f(_, _, _, O, _, _), Fs), L0), include([X]>>(\+ integer(X)), L0, L1), sort(L1, Ns),
    Ns \== [], forall(member(O, Ns), connaissances_k:concept(O)).
% les pas depuis O, demandés des deux façons : second argument libre, puis lié à chaque concept
pas_depuis(O, P-Y) :-
    member(P, [sous, inclus]),
    (   G =.. [P, O, Y], connaissances_k:G
    ;   connaissances_k:concept(Y), G2 =.. [P, O, Y], connaissances_k:G2
    ).

% I10 sur les termes de k.pl : (relations marquées, relations d'alignements pivot_forme_seule_0_2)
relations_k_r2(Ts, Ids) :-
    methode_r2(M),
    findall(Id, ( member(alignement(_, dbnary_fr, V, E, _, _, C, M, _, _), Ts),
                  member(relation(Id, lexicalisation, [e(dbnary_fr, V, E), C], _, _, _), Ts) ), L),
    sort(L, Ids).
marques_de_k(Ts, L) :- findall(R-N, member(rang_relation(R, N), Ts), L0), msort(L0, L).
couples_rel_k(Ts, L) :-
    findall(M-N, ( member(relation(_, lexicalisation, [e(dbnary_fr, _, E), C], _, _, _), Ts),
                   memberchk(entree(dbnary_fr, _, E, M, _, _), Ts), numero(C, N) ), L0), msort(L0, L).
sans_fichier(K, F) :- K = k(_, _, _, S, _, _, _, _), chemin(S, F, P), \+ exists_file(P).
octets_fichier(Jeu, V, F, C) :-
    construit(Jeu, V, k(0, _, _, S, _, _, _, _)), chemin(S, F, P), read_file_to_string(P, C, []).

hors_configuration(Jeu, V, L) :-
    termes_k(Jeu, V, Ts), exclude([T]>>(T = fichier(_, redaction, 'config.pl', _, _)), Ts, L).

% =================================================================================================================================
:- begin_tests(rang2_k_configuration).

test(les_variantes_valides_se_construisent, [forall(member(V, [v01, v02, cache, vm])), true(C == 0)]) :-
    construit(principal, V, k(C, _, _, _, _, _, _, _)).
% LECTURE L1 : code 2 et aucun k.pl
test(une_configuration_fautive_est_refusee, [forall(member(V, [inconnue, vm_01, vm_defaut])), true(C-Ecrit == 2-non)]) :-
    construit(principal, V, K), K = k(C, _, _, _, _, _, _, _),
    ( sans_fichier(K, 'k.pl') -> Ecrit = non ; Ecrit = oui ).

% LECTURE L6
test(le_manifeste_nomme_l_option) :-
    construit(principal, vm, k(0, _, _, _, _, M, _, _)), once(( sub_term(A, M), A == visible_marque )).
test(le_manifeste_sans_l_option_ne_dit_pas_visible_marque, [forall(member(V, [v01, v02, cache]))]) :-
    construit(principal, V, k(0, _, _, _, _, M, _, _)), M \== [], \+ ( sub_term(A, M), A == visible_marque ).
test(le_manifeste_de_visible_marque_nomme_toujours_la_regle_0_2) :-
    construit(principal, vm, k(0, _, _, _, _, M, _, _)), once(( sub_term(A, M), A == pivot_sens_a_sens_0_2 )).

:- end_tests(rang2_k_configuration).

% =================================================================================================================================
:- begin_tests(rang2_k_cache).

% k.pl enregistre l'empreinte et la taille du fichier de configuration, qui diffère par la ligne de l'option : ce seul
% enregistrement est mis de côté ; violations.pl est comparé à l'octet
test(cache_memes_termes_k_pl_que_la_0_2_sans_option, [true(E == ecart([], []))]) :-
    hors_configuration(principal, v02, A), hors_configuration(principal, cache, B), A \== [], ecart(A, B, E).
test(cache_memes_octets_de_violations_que_la_0_2_sans_option) :-
    octets_fichier(principal, v02, 'violations.pl', A), octets_fichier(principal, cache, 'violations.pl', B), A == B.
test(cache_et_0_1_ne_marquent_rien, [forall(member(V, [v01, v02, cache])), true(T-M == []-[])]) :-
    termes_k(principal, V, Ts), marques_de_k(Ts, T), marques_k(principal, V, M).
test(cache_les_relations_sont_celles_du_rang_1,
     [true(L == [bidule-90000002, bip-90000001, duo-90000002, machin-90000001])]) :-
    termes_k(principal, cache, Ts), couples_rel_k(Ts, L).
% cas limite : charger un K `cache` après un K `visible_marque` ne garde aucune marque
test(recharger_un_k_cache_oublie_les_marques, [true(M2 == [])]) :-
    construit(principal, vm, k(0, _, _, S1, _, _, _, _)), construit(principal, cache, k(0, _, _, S2, _, _, _, _)),
    connaissances_k:charger(S1), marques_chargees(M1), M1 \== indisponible, M1 \== [],
    connaissances_k:charger(S2), marques_chargees(M2).

:- end_tests(rang2_k_cache).

% =================================================================================================================================
% I10 : marquage exact
:- begin_tests(rang2_k_i10).

test(i10_marques_de_k_pl_exactement_les_relations_de_rang_2) :-
    termes_k(principal, vm, Ts), relations_k_r2(Ts, Ids), Ids \== [],
    findall(I-2, member(I, Ids), Att), msort(Att, A), marques_de_k(Ts, M), M == A.
test(i10_l_interface_chargee_rend_les_memes_marques_sans_doublon) :-
    termes_k(principal, vm, Ts), marques_de_k(Ts, M), M \== [], marques_k(principal, vm, L), L == M.
% positif, d'après le jeu : les couples marqués sont ceux du rang 2, et eux seuls (bip-90000001 par la seule entrée 2)
test(i10_les_couples_marques_sont_ceux_du_rang_2,
     [true(L == [bidule-90000003, bidule-90000004, bip-90000001, bip-90000015, chose-90000001, duo-90000003, duo-90000004,
                 mixte-90000013, mixte-90000014, truc-90000005, truc-90000006])]) :-
    termes_k(principal, vm, Ts),
    findall(M-N, ( member(rang_relation(R, 2), Ts),
                   member(relation(R, lexicalisation, [e(dbnary_fr, _, E), C], _, _, _), Ts),
                   memberchk(entree(dbnary_fr, _, E, M, _, _), Ts), numero(C, N) ), L0), msort(L0, L).
% négatif : ni les relations de rang 1, ni celles de WOLF, ni les autres
test(i10_aucune_autre_relation_n_est_marquee) :-
    termes_k(principal, vm, Ts), methode_r2(M2), once(member(rang_relation(_, _), Ts)),
    forall(member(rang_relation(R, N), Ts),
           ( N == 2, memberchk(relation(R, lexicalisation, [e(dbnary_fr, _, _), _], M2, _, _), Ts) )).
test(i10_marque_une_fois_par_relation_et_identifiants_uniques) :-
    termes_k(principal, vm, Ts), findall(R, member(rang_relation(R, _), Ts), L), L \== [], msort(L, S), sort(L, S),
    findall(I, member(relation(I, _, _, _, _, _), Ts), Is), msort(Is, IM), sort(Is, IM).
% cas limite : un K sans aucun rang 2 n'a aucune marque, et l'interface existe
test(i10_sans_rang_2_aucune_marque, [true(T-M == []-[])]) :-
    termes_k(sans_rang_2, vm, Ts), marques_de_k(Ts, T), marques_k(sans_rang_2, vm, M).
test(i10_les_relations_de_rang_2_sont_proposees) :-
    termes_k(principal, vm, Ts), findall(R, member(rang_relation(R, 2), Ts), Rs), Rs \== [],
    forall(member(R, Rs), memberchk(qualification(R, proposee, _, _, _), Ts)).
test(les_relations_de_visible_marque_sont_celles_de_la_0_1) :-
    termes_k(principal, v01, A), termes_k(principal, vm, B), couples_rel_k(A, L), couples_rel_k(B, L), L \== [].
% LECTURE L8
test(le_noyau_et_le_verificateur_ne_lisent_pas_la_marque,
     [forall(member(F, ['satisfaction.pl', 'satisfaction_reference.pl', 'verificateur.pl']))]) :-
    ici_(Ici), atomic_list_concat([Ici, '/../../oedipamaas/socle/', F], P), read_file_to_string(P, S, []),
    \+ sub_string(S, _, _, _, "rang_relation").

:- end_tests(rang2_k_i10).

% =================================================================================================================================
% Précision 0.3.2 : un jugement qui désigne une lexicalisation DBnary de rang 2 est une erreur de configuration (code 2, rien
% d'écrit, couple et jugement nommés), dans les deux modes ; rang 1, autres ressources et règle 0.1 inchangés

mode_02(v02).                % option pivot_rang_2 absente : `cache`
mode_02(cache).
mode_02(vm).
statut_juge(attestee).
statut_juge(rejetee).

iri_entree(M, K, Iri) :- format(atom(Iri), 'http://kaiko.getalp.org/dbnary/fra/~w__nom__~d', [M, K]).
jugement_texte(Id, Sel, St, Methode, Perimetre, Texte) :-
    format(string(Texte), "~q.~n", [jugement(Id, Sel, St, personne(relectrice_a), Methode, Perimetre, guide_0_1, '2026-11-29',
                                             'justification de l essai', [])]).
jugement_texte(Id, Sel, St, Texte) :- jugement_texte(Id, Sel, St, relecture_de_test, iconographie_fr, Texte).
% le couple M-K-N : l'entrée K du mot M et le synset N
selecteur_couple(M-K-N, lexicalisation(dbnary_fr, Iri, C)) :- iri_entree(M, K, Iri), concept_n(N, C).
relation_du_couple(Ts, M-K-N, R) :-
    iri_entree(M, K, Iri), concept_n(N, C), once(member(relation(R, lexicalisation, [e(dbnary_fr, _, Iri), C], _, _, _), Ts)).

couple_rang_2(truc-1-90000005).
couple_rang_2(chose-1-90000001).          % traduction sans sens
couple_rang_2(mixte-1-90000013).          % WOLF porte aussi ce synset pour ce mot
couple_rang_2(bip-2-90000001).            % le même (mot, synset) est au rang 1 par l'entrée 1
couple_rang_2(duo-1-90000003).            % entrée dont un autre couple est au rang 1
couple_rang_1(machin-1-90000001).
couple_rang_1(duo-1-90000002).
couple_rang_1(bip-1-90000001).

manquements_au_refus(k(Code, Err, _, S, _, _, _, _), Id, M-K-N, Ms) :-
    iri_entree(M, K, Iri), concept_n(N, C),
    findall(X, manque_au_refus(Code, Err, S, [Id, Iri, C], X), Ms).
manque_au_refus(Code, _, _, _, code(Code)) :- Code \== 2.
manque_au_refus(_, _, S, _, ecrit(F)) :- member(F, ['k.pl', 'manifeste.pl', 'violations.pl']), chemin(S, F, P), exists_file(P).
manque_au_refus(_, Err, _, Noms, non_nomme(X)) :- member(X, Noms), \+ sub_string(Err, _, _, _, X).

% le jugement accepté : code 0, la relation désignée a le statut jugé, et elle n'est pas marquée
manquements_a_l_accord(k(Code, _, _, _, Ts, _, _, _), Relation, St, Ms) :-
    findall(X, manque_a_l_accord(Code, Ts, Relation, St, X), Ms).
manque_a_l_accord(Code, _, _, _, code(Code)) :- Code \== 0.
manque_a_l_accord(_, Ts, R, St, statut(R, Lus)) :-
    findall(S, member(qualification(R, S, _, _, _), Ts), Lus), Lus \== [St].
manque_a_l_accord(_, Ts, R, _, marquee(R)) :- memberchk(rang_relation(R, _), Ts).

violations_de(k(_, _, _, S, _, _, _, _), Vs) :-
    chemin(S, 'violations.pl', P),
    setup_call_cleanup(open(P, read, F, [encoding(utf8)]), lire_tout(F, Vs), close(F)).
lire_tout(F, L) :- read_term(F, T, []), ( T == end_of_file -> L = [] ; L = [T|R], lire_tout(F, R) ).

:- begin_tests(rang2_k_jugements).

% la prémisse des attentes, par le modèle du § 2 : les couples ci-dessus ont bien le rang annoncé
test(les_couples_juges_ont_le_rang_annonce, [true(Faux == [])]) :-
    once(jeu_k(principal, jeu(Synsets, Entrees, _))), inventaire_jeu(Synsets, Inv),
    findall(C-Att,
            ( ( couple_rang_1(C), Att = 1 ; couple_rang_2(C), Att = 2 ),
              C = M-K-N,
              \+ ( memberchk(ent(M, K, Sens, Trs), Entrees), once(couple_de(Synsets, Trs, N)),
                   ( rang_1_de(Inv, Sens, Trs, N) -> Lu = 1 ; Lu = 2 ), Lu == Att ) ),
            Faux).

% attesté et rejeté, les deux modes (et l'option absente), cinq couples de rang 2
test(sur_un_rang_2_erreur_de_configuration,
     [forall(( mode_02(V), statut_juge(St), couple_rang_2(C) )), true(Ms == [])]) :-
    selecteur_couple(C, Sel), jugement_texte(j_r2, Sel, St, J),
    construit(principal, V, J, K), manquements_au_refus(K, j_r2, C, Ms).
% positif : sur un couple de rang 1 le jugement est accepté et s'applique
test(sur_un_rang_1_le_jugement_est_accepte,
     [forall(( mode_02(V), statut_juge(St), couple_rang_1(C) )), true(Ms == [])]) :-
    selecteur_couple(C, Sel), jugement_texte(j_r1, Sel, St, J),
    construit(principal, V, J, K), K = k(_, _, _, _, Ts, _, _, _),
    ( relation_du_couple(Ts, C, R) -> manquements_a_l_accord(K, R, St, Ms) ; Ms = [relation_absente(C)] ).
% négatif : sous la règle 0.1 (nommée ou par défaut) les mêmes jugements sur les mêmes couples sont acceptés
test(la_regle_0_1_est_inchangee,
     [forall(( member(V, [v01, sans_option]), statut_juge(St), couple_rang_2(C) )), true(Ms == [])]) :-
    selecteur_couple(C, Sel), jugement_texte(j_01, Sel, St, J),
    construit(principal, V, J, K), K = k(_, _, _, _, Ts, _, _, _),
    ( relation_du_couple(Ts, C, R) -> manquements_a_l_accord(K, R, St, Ms) ; Ms = [relation_absente(C)] ).
% négatif : un couple que la 0.1 n'a pas n'est pas un couple de rang 2 ; il reste une INV-J1 (§ 6.4)
test(un_couple_absent_reste_une_inv_j1, [forall(mode_02(V)), true(Code-N == 1-1)]) :-
    selecteur_couple(truc-1-90000001, Sel), jugement_texte(j_absent, Sel, attestee, J),
    construit(principal, V, J, K), K = k(Code, _, _, _, _, _, _, _),
    violations_de(K, Vs), findall(x, member(violation('INV-J1', primaire, _, _), Vs), Xs), length(Xs, N).
% négatif : la lexicalisation WOLF du même (mot, synset) qu'un couple DBnary de rang 2 se juge, par couple comme par rel(Id)
test(une_lexicalisation_wolf_reste_jugeable,
     [forall(( mode_02(V), statut_juge(St), member(Forme, [couple, rel]) )), true(Ms == [])]) :-
    termes_k(principal, vm, Ts0), concept_n(90000013, C),
    once(member(relation(R, lexicalisation, [e(wolf, _, W), C], _, _, _), Ts0)),
    ( Forme == couple -> Sel = lexicalisation(wolf, W, C) ; Sel = rel(R) ),
    jugement_texte(j_wolf, Sel, St, J), construit(principal, V, J, K),
    manquements_a_l_accord(K, R, St, Ms).

% sélecteur rel(Id) : l'identifiant de la relation de rang 2 en `visible_marque` (L7), et celui d'une relation de rang 1
test(selecteur_rel_d_une_relation_de_rang_2,
     [forall(( mode_02(V), statut_juge(St), member(C, [truc-1-90000005, bip-2-90000001, mixte-1-90000013]) )), true(Ms == [])]) :-
    termes_k(principal, vm, Ts0), relation_du_couple(Ts0, C, R), memberchk(rang_relation(R, 2), Ts0),
    jugement_texte(j_rel2, rel(R), St, J), construit(principal, V, J, K),
    manquements_au_refus(K, j_rel2, C, Ms).
test(selecteur_rel_d_une_relation_de_rang_1,
     [forall(( mode_02(V), statut_juge(St), couple_rang_1(C) )), true(Ms == [])]) :-
    termes_k(principal, V, Ts0), relation_du_couple(Ts0, C, R),
    jugement_texte(j_rel1, rel(R), St, J), construit(principal, V, J, K),
    manquements_a_l_accord(K, R, St, Ms).

% N3 (revue de la PR #133) : une entrée à DEUX couples de rang 2 (duo : 90000003 et 90000004) ; un jugement sur le second est refusé
% comme sur le premier, par lexicalisation/3 et par rel(Id), et le couple nommé est le sien, pas l'autre. Les deux sont essayés, chacun
% dans sa configuration : le « second » est couvert quel que soit l'ordre interne des alignements
test(un_jugement_sur_chacun_des_deux_couples_de_rang_2_d_une_entree,
     [forall(( mode_02(V), statut_juge(St), member(Forme, [couple, rel]),
               member(N-Autre, [90000004-90000003, 90000003-90000004]) )), true(Ms == [])]) :-
    couples_du_jeu(principal, 2, R2), findall(X, member(duo-1-X, R2), [90000003, 90000004]),
    ( Forme == couple -> selecteur_couple(duo-1-N, Sel)
    ; termes_k(principal, vm, Ts0), relation_du_couple(Ts0, duo-1-N, R), memberchk(rang_relation(R, 2), Ts0), Sel = rel(R) ),
    jugement_texte(j_second, Sel, St, J), construit(principal, V, J, K),
    manquements_au_refus(K, j_second, duo-1-N, Ms0),
    K = k(_, Err, _, _, _, _, _, _), concept_n(Autre, CAutre),
    ( sub_string(Err, _, _, _, CAutre) -> Ms = [autre_couple_nomme(CAutre)|Ms0] ; Ms = Ms0 ).

% cas limites : un jugement de rang 1 à côté d'un jugement de rang 2 ; la configuration est refusée et nomme le fautif
test(un_rang_1_a_cote_ne_fait_pas_passer_la_configuration,
     [forall(( mode_02(V), member(Ordre, [avant, apres]) )), true(Ms == [])]) :-
    selecteur_couple(machin-1-90000001, S1), selecteur_couple(truc-1-90000005, S2),
    jugement_texte(j_bon, S1, attestee, J1), jugement_texte(j_fautif, S2, rejetee, J2),
    ( Ordre == avant -> string_concat(J2, J1, J) ; string_concat(J1, J2, J) ),
    construit(principal, V, J, K), manquements_au_refus(K, j_fautif, truc-1-90000005, Ms).
% L10 : un jugement qui ne s'appliquerait pas (autre périmètre) ou non recevable (méthode `aucune`) désigne pourtant le couple
test(un_jugement_inapplicable_sur_un_rang_2_est_refuse_aussi,
     [forall(( mode_02(V), member(Me-Per, [relecture_de_test-perimetre_d_essai, aucune-iconographie_fr]) )), true(Ms == [])]) :-
    selecteur_couple(truc-1-90000005, Sel), jugement_texte(j_inap, Sel, attestee, Me, Per, J),
    construit(principal, V, J, K), manquements_au_refus(K, j_inap, truc-1-90000005, Ms).
% « aucun k.pl écrit » : une sortie déjà présente n'est pas réécrite par la configuration fautive
test(la_configuration_fautive_ne_reecrit_pas_un_k_present, [forall(member(V, [cache, vm])), true(Code-Change == 2-[])]) :-
    once(jeu_k(principal, Jeu)), options(V, Os), nouveau_dossier(D), chemin(D, sortie, S),
    ecrire_config(D, Jeu, Os, "% aucun jugement\n", Config), construire_dans(Config, S, 0, _),
    Fichiers = ['k.pl', 'manifeste.pl', 'violations.pl'],
    findall(F-T, ( member(F, Fichiers), chemin(S, F, P), read_file_to_string(P, T, []) ), Avant),
    selecteur_couple(truc-1-90000005, Sel), jugement_texte(j_apres, Sel, attestee, J),
    ecrire_config(D, Jeu, Os, J, Config), construire_dans(Config, S, Code, _),
    findall(F, ( member(F-T, Avant), chemin(S, F, P), \+ ( exists_file(P), read_file_to_string(P, T, []) ) ), Change).

% la raison de 0.3.2 : avec les jugements acceptés, un fait n'est jamais de rang 1 en vue marquée et invisible en `cache`.
% Rejet de la seule relation de rang 1 (DBnary de bip, WOLF de mixte) : le fait reste visible par le rang 2, donc de rang 2
test(rejet_de_la_relation_de_rang_1_le_fait_passe_au_rang_2,
     [forall(member(M-N-Cas, [bip-190000001-dbnary, mixte-190000013-wolf])), true(C-R1-R2 == []-[]-[N])]) :-
    ( Cas == dbnary -> selecteur_couple(bip-1-90000001, Sel)
    ; termes_k(principal, vm, Ts0), concept_n(90000013, K13),
      once(member(relation(_, lexicalisation, [e(wolf, _, W), K13], _, _, _), Ts0)), Sel = lexicalisation(wolf, W, K13) ),
    jugement_texte(j_rejet, Sel, rejetee, J),
    construit(principal, cache, J, k(0, _, _, _, _, _, Fc, _)), construit(principal, vm, J, k(0, _, _, _, _, _, Fv, _)),
    findall(X, ( member(f(fr, _, M, X, _, _), Fc), X == N ), C),
    findall(X, ( member(f(fr, _, M, X, _, 1), Fv), X == N ), R1),
    findall(X, ( member(f(fr, _, M, X, _, 2), Fv), X == N ), R2).
% propriété : des jugements tirés au hasard (attesté, rejeté, ou les deux : contesté) sur des lexicalisations DBnary de rang 1 et
% WOLF ; I8 et I9 tiennent (§ 3 bis)
test(propriete_i8_i9_avec_des_jugements_acceptes, [true(Echecs == [])]) :-
    graines(Gs),
    % un échec du tirage ou d'une construction est un échec du test, jamais un cas sauté
    findall(G-E, ( member(G, Gs), ( ecarts_avec_jugements(G, E0) -> E = E0 ; E = echec_de_l_essai ), E \== [] ), Echecs).
% propriété : sur des couples tirés au hasard des K pseudo-aléatoires, refus au rang 2 et accord au rang 1, par couple et par rel(Id)
test(propriete_refus_au_rang_2_et_accord_au_rang_1, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-X, ( member(G, Gs),
                   (   cas_aleatoires(G, Cas)
                   ->  member(Ca, Cas), ( essai_cas(G, Ca, Ms0) -> Ms = Ms0 ; Ms = echec_de_l_essai ), Ms \== [], X = Ca-Ms
                   ;   X = tirage_impossible ) ),
            Echecs).

:- end_tests(rang2_k_jugements).

% les couples de la 0.1 d'un jeu, avec leur rang d'après le modèle
couples_du_jeu(Jeu, Rang, Cs) :-
    once(jeu_k(Jeu, jeu(Synsets, Entrees, _))), inventaire_jeu(Synsets, Inv),
    findall(M-K-N, ( member(ent(M, K, Sens, Trs), Entrees), couple_de(Synsets, Trs, N),
                     ( rang_1_de(Inv, Sens, Trs, N) -> R = 1 ; R = 2 ), R == Rang ), Cs0),
    sort(Cs0, Cs).
prendre(N, L, P) :- random_permutation(L, Q), length(Q, Len), M is min(N, Len), length(P, M), append(P, _, Q).

cas_aleatoires(G, Cas) :-
    couples_du_jeu(alea(G), 1, R1), couples_du_jeu(alea(G), 2, R2),
    set_random(seed(G)), prendre(4, R1, P1), prendre(4, R2, P2), length(P1, 4), length(P2, 4),
    findall(cas(Rg, I, C), ( member(Rg-P, [1-P1, 2-P2]), nth1(I, P, C) ), Cas).
% mode, statut et forme du sélecteur tournent avec le rang du tirage
essai_cas(G, cas(Rg, I, C), Ms) :-
    Iv is (I + Rg) mod 3, nth0(Iv, [v02, cache, vm], V),
    Is is I mod 2, nth0(Is, [attestee, rejetee], St),
    (   I =< 2 -> selecteur_couple(C, Sel)
    ;   termes_k(alea(G), vm, Ts0), relation_du_couple(Ts0, C, R0), Sel = rel(R0) ),
    jugement_texte(j_alea, Sel, St, J), construit(alea(G), V, J, K),
    (   Rg == 2 -> manquements_au_refus(K, j_alea, C, Ms)
    ;   K = k(_, _, _, _, Ts, _, _, _),
        ( relation_du_couple(Ts, C, R) -> manquements_a_l_accord(K, R, St, Ms) ; Ms = [relation_absente] )
    ).

ecarts_avec_jugements(G, Ecarts) :-
    couples_du_jeu(alea(G), 1, R1), termes_k(alea(G), vm, Ts0),
    findall(lexicalisation(wolf, W, C), member(relation(_, lexicalisation, [e(wolf, _, W), C], _, _, _), Ts0), Ws0),
    sort(Ws0, Ws),
    set_random(seed(G)), prendre(6, R1, P1), prendre(6, Ws, Pw), maplist(selecteur_couple, P1, Sd),
    append(Sd, Pw, Sels),
    findall(T, ( nth1(I, Sels, Sel), random_member(Sts, [[attestee], [rejetee], [attestee, rejetee]]),
                 member(St, Sts), format(atom(Id), 'j~d_~w', [I, St]), jugement_texte(Id, Sel, St, T) ), Textes),
    atomics_to_string(Textes, J),
    construit(alea(G), v01, J, k(C1, E1, _, _, _, _, F1, _)), exiger_code_0(C1, E1),
    construit(alea(G), cache, J, k(C2, E2, _, _, _, _, F2, _)), exiger_code_0(C2, E2),
    construit(alea(G), vm, J, k(C3, E3, _, _, _, _, F3, _)), exiger_code_0(C3, E3),
    faits_k(alea(G), vm, Sans),
    findall(X, ecart_juge(F1, F2, F3, Sans, X), Ecarts).
ecart_juge(F1, _, F3, _, i8(E)) :- avec_nature_concepts(F1, A), avec_nature_concepts(F3, B), ecart(A, B, E), E \== ecart([], []).
ecart_juge(_, F2, F3, _, i9(E)) :- concepts(F2, A), concepts_de_rang(F3, 1, B), ecart(A, B, E), E \== ecart([], []).
% témoins de non-vacuité : les jugements changent des natures, et la vue marquée garde du rang 2
ecart_juge(_, _, F3, Sans, jugements_sans_effet) :- avec_nature_concepts(F3, A), avec_nature_concepts(Sans, A).
ecart_juge(_, _, F3, _, aucun_rang_2) :- concepts_de_rang(F3, 2, []).

% =================================================================================================================================
% I8 : la vue de la règle 0.1
:- begin_tests(rang2_k_i8).

test(i8_memes_sens_de_concept_et_memes_natures_que_la_0_1, [true(E == ecart([], []))]) :-
    faits_k(principal, v01, A), faits_k(principal, vm, B),
    avec_nature_concepts(A, LA), avec_nature_concepts(B, LB), ecart(LA, LB, E).
% hors I8 (Précision 0.3.1) : sur ce jeu, sans réouverture 0.2.1, le § 3 donne à la main le seul `chose` 1 (traduction sans sens)
% ouvert dans la 0.1 comme en `visible_marque`, avec la même nature
test(principal_sens_ouverts_de_la_0_1_et_de_visible_marque,
     [true(A-B == [O]-[O])]) :-
    ws_iri(1, chose, 1, W), O = s(fr, n, chose, ouvert(W), hypothese(connaissance_non_attestee, conditions(fr, iconographie_fr))),
    faits_k(principal, v01, F1), faits_k(principal, vm, F2), avec_nature_ouverts(F1, A), avec_nature_ouverts(F2, B).
% témoin positif : la 0.1 a bien des sens de chaque sorte à comparer
test(i8_temoin_la_0_1_voit_les_rangs_2_et_le_sens_ouvert_de_chose) :-
    faits_k(principal, v01, A), concepts(A, C), ouverts(A, O),
    memberchk(s(fr, n, truc, 190000005), C), memberchk(s(fr, n, truc, 190000006), C),
    memberchk(s(fr, n, chose, ouvert(_)), O), \+ memberchk(s(fr, n, truc, ouvert(_)), O).
% négatif : avec `cache`, la vue n'est pas celle de la 0.1 (sinon I8 serait trivial)
test(i8_cache_ne_donne_pas_la_vue_de_la_0_1) :-
    faits_k(principal, v01, A), faits_k(principal, cache, B), concepts(A, CA), concepts(B, CB), CA \== CB,
    ord_subset(CB, CA).
% cas limite : un sens dont tous les synsets sont déjà au rang 1 par d'autres sens (aucun couple de rang 2 à montrer)
test(i8_sens_sans_couple_de_rang_2_memes_concepts, [true(E == ecart([], []))]) :-
    faits_k(trio, v01, A), faits_k(trio, vm, B), avec_nature_concepts(A, LA), avec_nature_concepts(B, LB), ecart(LA, LB, E).
% Précision 0.3.1 : I8 ne porte pas sur les sens ouverts. 0.2.1 rouvre `trio` 2 (ses synsets sont au rang 1 par les sens 1 et 3,
% sa traduction n'est pas citée), que la 0.1 couvrait ; sans aucun rang 2, `visible_marque` et `cache` voient la même chose
test(sens_sans_couple_de_rang_2_est_rouvert_par_0_2_1,
     [true(A-C-V == []-[s(fr, n, trio, ouvert(W))]-[s(fr, n, trio, ouvert(W))])]) :-
    ws_iri(2, trio, 1, W),
    faits_k(trio, v01, F1), faits_k(trio, cache, F2), faits_k(trio, vm, F3), ouverts(F1, A), ouverts(F2, C), ouverts(F3, V).

:- end_tests(rang2_k_i8).

% =================================================================================================================================
% I9 : la vue de l'état B
:- begin_tests(rang2_k_i9).

test(i9_les_faits_de_rang_1_sont_ceux_de_cache, [true(E == ecart([], []))]) :-
    faits_k(principal, cache, C), faits_k(principal, vm, V),
    concepts_de_rang(V, 2, [_|_]), concepts(C, LC), concepts_de_rang(V, 1, L1), ecart(LC, L1, E).
test(i9_les_faits_de_rang_2_sont_exactement_les_absents_de_cache, [true(E == ecart([], []))]) :-
    faits_k(principal, cache, C), faits_k(principal, vm, V),
    concepts(C, LC), concepts(V, LV), ord_subtract(LV, LC, Absents), Absents \== [],
    concepts_de_rang(V, 2, L2), ecart(Absents, L2, E).
% positif et négatif, d'après le jeu : rang par fait, et non « dès qu'une relation de rang 2 est citée »
test(i9_un_sens_porte_aussi_par_wolf_est_de_rang_1) :-
    faits_k(principal, vm, V), concepts_de_rang(V, 1, L1), concepts_de_rang(V, 2, L2),
    memberchk(s(fr, n, mixte, 190000013), L1), memberchk(s(fr, n, mixte, 190000014), L2),
    \+ memberchk(s(fr, n, mixte, 190000013), L2), memberchk(s(fr, n, seulwolf, 190000006), L1).
test(i9_un_sens_porte_aussi_par_une_entree_de_rang_1_est_de_rang_1) :-
    faits_k(principal, vm, V), concepts_de_rang(V, 1, L1), concepts_de_rang(V, 2, L2),
    memberchk(s(fr, n, bip, 190000001), L1), \+ memberchk(s(fr, n, bip, 190000001), L2),
    memberchk(s(fr, n, bip, 190000015), L2).
test(i9_le_fait_partage_cite_bien_une_relation_marquee) :-
    % le cas est réel : la provenance de (bip, 1) cite une relation de rang 2 à côté d'une de rang 1
    construit(principal, vm, k(0, _, _, S, Ts, _, _, _)), connaissances_k:charger(S),
    connaissances_k:fondement(sens(fr, n, bip, 190000001), F), nature(F, _, prov_k(Items, _)),
    findall(R, member(rel(R), Items), Rs),
    once(( member(R2, Rs), memberchk(rang_relation(R2, 2), Ts) )),
    once(( member(R1, Rs), \+ memberchk(rang_relation(R1, 2), Ts) )).
% cas limite : sans rang 2, tout est de rang 1 et égal à cache
test(i9_sans_rang_2_tout_est_de_rang_1) :-
    faits_k(sans_rang_2, cache, C), faits_k(sans_rang_2, vm, V), concepts(C, L), concepts_de_rang(V, 1, L),
    concepts_de_rang(V, 2, []), marques_k(sans_rang_2, vm, []), L \== [].
% hors I9 (Précision 0.3.1) : un sens couvert par le seul rang 2 est ouvert en `cache` et ne l'est plus en `visible_marque` ;
% aucun sens n'est ouvert en `visible_marque` sans l'être en `cache` (§ 3, 0.2.1)
test(i9_les_sens_ouverts_de_visible_marque_sont_inclus_dans_ceux_de_cache) :-
    faits_k(principal, cache, C), faits_k(principal, vm, V), ouverts(C, OC), ouverts(V, OV),
    ord_subset(OV, OC), OV \== OC.
test(l_anglais_est_le_meme_dans_les_trois_vues) :-
    faits_k(principal, v01, A), faits_k(principal, cache, B), faits_k(principal, vm, V),
    include([f(en, _, _, _, _, _)]>>true, A, E), include([f(en, _, _, _, _, _)]>>true, B, E),
    include([f(en, _, _, _, _, _)]>>true, V, E), E \== [].

:- end_tests(rang2_k_i9).

% =================================================================================================================================
% Déterminisme et propriété sur des K pseudo-aléatoires
:- begin_tests(rang2_k_proprietes).

test(deux_constructions_memes_octets, [forall(member(F, ['k.pl', 'manifeste.pl', 'violations.pl']))]) :-
    construit(principal, vm, k(0, _, D, S, Ts, _, _, _)), once(member(rang_relation(_, _), Ts)),
    chemin(D, 'config.pl', Config), chemin(D, sortie_bis, S2),
    ( exists_directory(S2) -> true ; construire_dans(Config, S2, Code, _), Code == 0 ),
    chemin(S, F, P1), chemin(S2, F, P2), read_file_to_string(P1, C1, []), read_file_to_string(P2, C2, []), C1 == C2.

% le générateur exerce les deux rangs, le partage d'un fait entre rangs, et les sens ouverts
test(le_generateur_de_k_exerce_les_cas) :-
    graines(Gs),
    forall(member(G, Gs),
           ( faits_k(alea(G), v01, A), faits_k(alea(G), cache, C), concepts(A, CA), concepts(C, CC),
             length(CC, NC), NC >= 5, ord_subtract(CA, CC, D), length(D, ND), ND >= 5,
             % le fait partagé entre les deux rangs
             memberchk(s(fr, n, part, 190000024), CC) )).
test(propriete_i8_concepts, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-T, ( member(G, Gs), faits_k(alea(G), v01, A), faits_k(alea(G), vm, B),
                   avec_nature_concepts(A, LA), avec_nature_concepts(B, LB), ecart(LA, LB, E), E \== ecart([], []),
                   resume(E, T) ), Echecs).
% hors I8 et I9 (Précision 0.3.1) : les nœuds ouverts de chaque variante sont exactement ceux du modèle, avec les inclusions
% 0.1 <= visible_marque <= cache (§ 3, 0.2.1)
test(propriete_sens_ouverts_des_trois_variantes, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-V-T, ( member(G, Gs), once(jeu_k(alea(G), J)), member(V, [v01, cache, vm]),
                     ouverts_ref(J, V, Att), ouverts_vus(alea(G), V, Obt), ecart(Att, Obt, E), E \== ecart([], []),
                     resume(E, T) ), Echecs),
    forall(member(G, Gs),
           ( ouverts_vus(alea(G), v01, A), ouverts_vus(alea(G), cache, C), ouverts_vus(alea(G), vm, M),
             ord_subset(A, M), ord_subset(M, C) )).
test(le_generateur_de_k_exerce_les_sens_ouverts) :-
    graines(Gs), ws_iri(2, rouv, 1, Rouv),
    forall(member(G, Gs),
           ( once(jeu_k(alea(G), J)), ouverts_ref(J, v01, A), ouverts_ref(J, vm, M), ouverts_ref(J, cache, C),
             A \== [], ord_subtract(C, M, CM), length(CM, N1), N1 >= 3,
             ord_memberchk(s(fr, n, rouv, ouvert(Rouv)), M), \+ ord_memberchk(s(fr, n, rouv, ouvert(Rouv)), A) )).
% le modèle lui-même sur les jeux écrits à la main (mêmes attentes que les tests exacts ci-dessus)
test(le_modele_des_sens_ouverts_retrouve_les_jeux_a_la_main) :-
    once(jeu_k(trio, T)), ws_iri(2, trio, 1, W2),
    ouverts_ref(T, v01, []), ouverts_ref(T, vm, [s(fr, n, trio, ouvert(W2))]), ouverts_ref(T, cache, [s(fr, n, trio, ouvert(W2))]),
    once(jeu_k(principal, P)), ws_iri(1, chose, 1, Wc),
    ouverts_ref(P, v01, [s(fr, n, chose, ouvert(Wc))]), ouverts_ref(P, vm, [s(fr, n, chose, ouvert(Wc))]),
    ws_iri(2, duo, 1, Wd), ws_iri(1, truc, 1, Wt), ws_iri(1, mixte, 1, Wm), ws_iri(1, bip, 2, Wb),
    msort([s(fr, n, chose, ouvert(Wc)), s(fr, n, duo, ouvert(Wd)), s(fr, n, truc, ouvert(Wt)), s(fr, n, mixte, ouvert(Wm)),
           s(fr, n, bip, ouvert(Wb))], Cache),
    ouverts_ref(P, cache, Cache), ouverts_vus(principal, cache, Cache).
test(propriete_i9, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-T, ( member(G, Gs), faits_k(alea(G), cache, C), faits_k(alea(G), vm, V),
                   concepts(C, LC), concepts_de_rang(V, 1, L1), ecart(LC, L1, E), E \== ecart([], []), resume(E, T) ), Echecs),
    forall(member(G, Gs), ( faits_k(alea(G), vm, V2), concepts_de_rang(V2, 2, [_|_]) )).
test(propriete_i10) :-
    graines(Gs),
    forall(member(G, Gs),
           ( termes_k(alea(G), vm, Ts), relations_k_r2(Ts, Ids), Ids \== [], findall(I-2, member(I, Ids), At0), msort(At0, At),
             marques_de_k(Ts, At), marques_k(alea(G), vm, At) )).
test(propriete_cache_memes_termes_k_pl_que_la_0_2) :-
    graines(Gs),
    forall(member(G, Gs), ( hors_configuration(alea(G), v02, A), hors_configuration(alea(G), cache, B), A == B )).

resume(ecart(M, T), manque(NM, M1)-en_trop(NT, T1)) :- length(M, NM), length(T, NT), tronquer(M, M1), tronquer(T, T1).

:- end_tests(rang2_k_proprietes).

% =================================================================================================================================
% Précision 0.3.1 : la convention de rang des faits sans relation citée
:- begin_tests(rang2_k_convention).

% la prémisse : un sens ouvert ne cite aucune relation ; il est donc de rang 1
test(un_sens_ouvert_ne_cite_aucune_relation_et_est_de_rang_1,
     [forall(( member(Jeu-V, [principal-vm, principal-cache, trio-vm, hier-vm, hier-cache]) )), true(Fautifs == [])]) :-
    charger_k(Jeu, V), faits_k(Jeu, V, Fs), memberchk(f(_, _, _, ouvert(_), _, _), Fs),
    findall(M-O-Items-R,
            ( member(f(L, Cat, M, O, _, _), Fs), \+ integer(O), connaissances_k:fondement(sens(L, Cat, M, O), F),
              nature(F, _, prov_k(Items, _)), rang_du_fait(Items, R), ( memberchk(rel(_), Items) -> true ; R \== 1 ) ),
            Fautifs).
% l'entrée elle-même, sans sens déclaré, est le nœud ouvert quand elle n'a aucune lexicalisation dans la variante
test(une_entree_sans_sens_declare_est_ouverte_sans_lexicalisation,
     [true(A-C-M == [nu]-[nu, seul]-[nu])]) :-
    mots_ouverts(v01, A), mots_ouverts(cache, C), mots_ouverts(vm, M).
% la convention : sans relation citée, jamais de rang 2 (pas de « toutes les relations sont de rang 2 » vrai à vide)
test(un_fait_sans_relation_citee_n_est_pas_de_rang_2, [true(R1-R2 == 1-1)]) :-
    charger_k(principal, vm), rang_du_fait([], R1), rang_du_fait([jugement(j_inconnu)], R2).
% négatif : la convention ne rend pas tout rang 1 ; une relation marquée seule donne le rang 2, avec ou sans autre élément
test(un_fait_dont_toutes_les_relations_sont_marquees_est_de_rang_2, [true(R1-R2 == 2-2)]) :-
    charger_k(principal, vm), once(connaissances_k:rang_relation(R, 2)),
    rang_du_fait([rel(R)], R1), rang_du_fait([jugement(j_inconnu), rel(R)], R2).
% cas limite : une relation marquée et une non marquée
test(une_relation_non_marquee_suffit_pour_le_rang_1, [true(Rg == 1)]) :-
    charger_k(principal, vm), once(connaissances_k:rang_relation(R, 2)),
    rang_du_fait([rel(R), rel(relation_non_marquee)], Rg).

:- end_tests(rang2_k_convention).

% =================================================================================================================================
% SPECIFICATION_K § 7.2 : un sens ouvert n'a aucun pas (`sous`, `inclus`) ; il ne porte donc aucune inclusion vers un concept
:- begin_tests(rang2_k_sens_ouverts_sans_pas).

% positif de contrôle : le K compile bien des pas entre concepts, et le sens rouvert en `cache` porte une inclusion en vm
test(les_pas_entre_concepts_existent, [forall(member(V, [v01, cache, vm]))]) :-
    charger_k(hier, V),
    once(connaissances_k:sous(190000041, 190000042)), once(connaissances_k:inclus(190000041, 190000042)).
% témoin du relevé lui-même : depuis un concept qui a un pas, il rend `sous` et `inclus`
test(le_releve_des_pas_voit_un_pas_existant, [true(Ps == [inclus, sous])]) :-
    charger_k(hier, vm), findall(P, pas_depuis(190000041, P-190000042), L), sort(L, Ps).
test(flou_porte_une_inclusion_en_visible_marque) :-
    charger_k(hier, vm),
    once(( connaissances_k:sens(fr, n, flou, N), integer(N), connaissances_k:inclus(N, 190000042) )).
% négatif : aucun pas depuis un nœud ouvert
test(aucun_pas_depuis_un_noeud_ouvert,
     [forall(( member(Jeu, [hier, principal, trio, sans_sens_declare]), member(V, [v01, cache, vm]), \+ (Jeu-V == trio-v01) )),
      true(Pas == [])]) :-
    charger_k(Jeu, V), noeuds_ouverts(Jeu, V, Os),
    findall(O-P, ( member(O, Os), pas_depuis(O, P) ), Pas).
% la 0.1 ne laisse aucun sens ouvert sur `trio` (le cas exclu ci-dessus n'est pas un test désactivé : il n'y a rien à tester)
test(trio_en_0_1_n_a_aucun_noeud_ouvert, [true(O == [])]) :-
    faits_k(trio, v01, Fs), ouverts(Fs, O).
% cas limite : le même sens, ouvert en `cache` seulement, n'a plus aucun pas dès qu'il est ouvert
test(flou_ouvert_en_cache_ne_porte_aucune_inclusion, [true(Pas == [])]) :-
    charger_k(hier, cache), ws_iri(1, flou, 1, W),
    findall(N, connaissances_k:sens(fr, n, flou, N), [ouvert(W)]),
    findall(P, pas_depuis(ouvert(W), P), Pas).
% propriété sur les K pseudo-aléatoires : des sens ouverts, des pas entre concepts, et aucun pas depuis un sens ouvert
test(propriete_aucun_pas_depuis_un_sens_ouvert, [true(Echecs == [])]) :-
    graines(Gs),
    findall(G-V-O-P,
            ( member(G, Gs), member(V, [v01, cache, vm]), charger_k(alea(G), V), noeuds_ouverts(alea(G), V, Os), member(O, Os),
              pas_depuis(O, P) ),
            Echecs),
    forall(( member(G, Gs), member(V, [v01, cache, vm]) ),
           ( charger_k(alea(G), V), noeuds_ouverts(alea(G), V, _), once(connaissances_k:inclus(190000021, 190000022)) )).

:- end_tests(rang2_k_sens_ouverts_sans_pas).
