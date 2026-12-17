/*  Les tests d'IMPLÉMENTATION du lot 3 (chantier A ; SPEC_LOT3_DETECTEURS.md, F-33) : les détecteurs C20 relation_generalisee(Prep, lieu) et C21
    relation_generalisee(Prep, instrument) de fidelite.pl, l'interrupteur de C21, leur application ligne à ligne (corriger_lot3/2), le compte des
    atomes dont la préposition source est introuvable (atomes_sans_preposition/2) et la correction de remplace/2 (requetes_iconclass.pl).
    Les tests de SPÉCIFICATION sont dans test_lot3_detecteurs_spec.pl (autre agent) ; ceux-ci vérifient les conditions du § 2 et du § 3 de la spécification sur des
    lectures écrites à la main et sur des lignes réelles. Aucun attendu n'est tiré d'une sortie du code.

    GROUPES
      c20, c21             un cas positif et au moins un négatif par détecteur, sur des lectures écrites à la main (sans base) : la préposition trouvée directement, par un
                           ancêtre avant l'événement, par un coordonné, par le pronom d'une relative ; « gardée » seulement sur le complément lui-même (forme ou lemme, casse
                           non comptée) ; deux prépositions, une raison chacune ; la préposition introuvable ne donne pas de raison.
      interrupteur         C21 est un fait (interrupteur_detecteur(c21, _)) : actif par défaut, inactif il n'est ni évalué ni compté ; un état hors de {actif, inactif} est une erreur.
      introuvables         atomes_sans_preposition/2 compte, par statut, rôle et cause, les atomes sans préposition source ; jamais en silence.
      mecanisme            corriger_lot3/2 : une compilee qui porte une raison devient partielle (ni Q_s, ni Q_n, ni type, ni famille ne changent), une partielle reçoit la raison,
                           une non_prise_en_charge à requête aussi (P-7) sans changer de statut, aucune ligne ne devient compilee, une lecture absente est une erreur visible.
      remplace             pertes_de_contribution/3 : une préposition de lieu_case/1 ou d'instrument_case/1 n'est plus tenue pour couverte par un rôle ; agent_case/1 garde son comportement.
      reel                 (OEDIPAMAAS_BASE, un index produit avec le lot 3) les lignes citées par la mesure (lot3_mesures/prepositions_lieu).
      index_avant          OEDIPAMAAS_INDEX_AVANT_LOT3 = un requetes_index.pl produit AVANT le lot (même base) : contre l'index de OEDIPAMAAS_BASE (« après »), Q_s, Q_n, type et famille
                           inchangés (sauf les deux lignes du § 3), aucune partielle -> compilee, seules des raisons relation_generalisee ajoutées, les comptes de la spécification
                           (11 048 -> 10 725 ; 10 790 si C21 est inactif) et, si OEDIPAMAAS_LISTE_LOT3 (lignes_compilee_lieu_instrument.tsv) est donnée, l'égalité des ensembles.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(yall)).
:- encoding(utf8).

:- if(\+ getenv('OEDIPAMAAS_BASE', _)).
:- dynamic libelles_lus:partie/7.
:- initialization(format(user_error, "test_lot3_detecteurs_impl : OEDIPAMAAS_BASE absente : les groupes sur lignes réelles sont SAUTÉS~n", [])).
:- endif.
:- dynamic base_chargee/0.

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    directory_file_path(B, 'requetes_index.pl', I), exists_file(I),
    !.

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
        directory_file_path(Base, 'requetes_index.pl', Ix), load_files(Ix, [silent(true)]),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

suffisante(N, L, F) :- requetes_index:requete_compilee(N, L, _, requete(_, F), _, _, _, _), !.
raisons_reelles(N, L, Rs) :- suffisante(N, L, F), fidelite:raisons_lot3(N, L, F, Rs).

% une lecture écrite à la main : jetons t(Phrase, Rang, Forme, Lemme, Etiquette, Tete, Dependance)
j(I, F, Le, Pos, H, D, t(1, I, F, Le, Pos, H, D)).

% l'interrupteur de C21 : un état donné pendant un but, puis rétabli (même en cas d'échec ou d'exception)
avec_c21(Etat, But) :-
    findall(E, interrupteur_c21(E), Avant),
    setup_call_cleanup(( retractall(fidelite:interrupteur_detecteur(c21, _)), assertz(fidelite:interrupteur_detecteur(c21, Etat)) ),
                       once(But),
                       ( retractall(fidelite:interrupteur_detecteur(c21, _)), forall(member(E, Avant), assertz(fidelite:interrupteur_detecteur(c21, E))) )).
interrupteur_c21(E) :- fidelite:interrupteur_detecteur(c21, E).

% ================================================================================================================================
% C20 : relation_generalisee(Prep, lieu)
% ================================================================================================================================

:- begin_tests(c20).

% « Christ preaching in the synagogue » : in (case) dépend de synagogue (obl de preaching)
lecture_synagogue([T1, T2, T3, T4, T5]) :-
    j(1, 'Paul', 'Paul', 'PROPN', 2, nsubj, T1), j(2, preaching, preach, 'VERB', 0, root, T2), j(3, in, in, 'ADP', 5, case, T3),
    j(4, the, the, 'DET', 5, det, T4), j(5, synagogue, synagogue, 'NOUN', 2, obl, T5).
q_synagogue([evenement(v(v_1_2), preach), role(v(v_1_2), lieu, v(e_1_5)), role(v(v_1_2), agent, v(e_1_1))]).

test(positif_direct_en) :-
    lecture_synagogue(Ts), q_synagogue(As),
    fidelite:relation_generalisee_lieu_sur(Ts, As, Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

test(positif_direct_fr) :-
    j(1, 'Salomon', 'Salomon', 'PROPN', 2, nsubj, T1), j(2, parle, parler, 'VERB', 0, root, T2), j(3, devant, devant, 'ADP', 5, case, T3),
    j(4, le, le, 'DET', 5, det, T4), j(5, roi, roi, 'NOUN', 2, obl, T5),
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4, T5], [evenement(v(v_1_2), parler), role(v(v_1_2), lieu, v(e_1_5))], Rs),
    assertion(Rs == [relation_generalisee(devant, lieu)]).

test(prep_est_le_lemme_de_la_preposition) :-       % la forme « Dans » (majuscule) : le lemme est « dans »
    j(1, 'Dans', dans, 'ADP', 3, case, T1), j(2, la, le, 'DET', 3, det, T2), j(3, grotte, grotte, 'NOUN', 0, root, T3),
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3], [role(v(v_1_9), lieu, v(e_1_3))], Rs),
    assertion(Rs == [relation_generalisee(dans, lieu)]).

test(negatif_la_preposition_est_gardee_sur_le_complement) :-
    lecture_synagogue(Ts), q_synagogue(As),
    fidelite:relation_generalisee_lieu_sur(Ts, [relation(v(v_1_2), in, v(e_1_5))|As], Rs),
    assertion(Rs == []).

test(negatif_gardee_par_la_forme_casse_ignoree) :-
    j(1, 'In', in, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2),
    fidelite:relation_generalisee_lieu_sur([T1, T2], [role(v(v_1_9), lieu, v(e_1_2)), relation(v(v_1_9), 'IN', v(e_1_2))], Rs1),
    assertion(Rs1 == []),
    j(1, 'Under', under, 'ADP', 2, case, U1),
    fidelite:relation_generalisee_lieu_sur([U1, T2], [role(v(v_1_9), lieu, v(e_1_2)), relation(v(v_1_9), 'Under', v(e_1_2))], Rs2),
    assertion(Rs2 == []).

test(negatif_gardee_par_le_lemme_quand_la_forme_differe) :-
    j(1, 'Sous', sous, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2),
    fidelite:relation_generalisee_lieu_sur([T1, T2], [role(v(v_1_9), lieu, v(e_1_2)), relation(v(v_1_9), sous, v(e_1_2))], Rs),
    assertion(Rs == []).

test(positif_la_meme_preposition_gardee_sur_un_autre_complement_ne_compte_pas) :-
    % « preaching in the synagogue in Ephesus » : « in Ephesus » est gardé (relation), « in the synagogue » est perdu
    j(1, 'Paul', 'Paul', 'PROPN', 2, nsubj, T1), j(2, preaching, preach, 'VERB', 0, root, T2), j(3, in, in, 'ADP', 5, case, T3),
    j(4, the, the, 'DET', 5, det, T4), j(5, synagogue, synagogue, 'NOUN', 2, obl, T5), j(6, in, in, 'ADP', 7, case, T6), j(7, 'Ephesus', 'Ephesus', 'PROPN', 2, obl, T7),
    As = [evenement(v(v_1_2), preach), role(v(v_1_2), lieu, v(e_1_5)), relation(v(v_1_2), in, v(e_1_7))],
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4, T5, T6, T7], As, Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

test(positif_la_relation_vise_une_autre_variable_que_X) :-
    lecture_synagogue(Ts), q_synagogue(As),
    fidelite:relation_generalisee_lieu_sur(Ts, [relation(v(e_1_5), in, v(e_1_1))|As], Rs),     % « in » part de X au lieu de le viser
    assertion(Rs == [relation_generalisee(in, lieu)]).

test(positif_une_autre_preposition_gardee_sur_X_ne_garde_pas_celle_ci) :-
    lecture_synagogue(Ts), q_synagogue(As),
    fidelite:relation_generalisee_lieu_sur(Ts, [relation(v(v_1_2), de, v(e_1_5))|As], Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

test(deux_atomes_meme_preposition_une_seule_raison) :-
    j(1, in, in, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2), j(3, and, and, 'CCONJ', 4, cc, T3), j(4, 'Paris', 'Paris', 'PROPN', 2, conj, T4),
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4], [role(v(v_1_9), lieu, v(e_1_2)), role(v(v_1_9), lieu, v(e_1_4))], Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

test(deux_prepositions_deux_raisons_triees) :-
    j(1, devant, devant, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2), j(3, derrière, derrière, 'ADP', 4, case, T3), j(4, 'Paris', 'Paris', 'PROPN', 2, obl, T4),
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4], [role(v(v_1_2), lieu, v(e_1_4)), role(v(v_1_2), lieu, v(e_1_2))], Rs),
    assertion(Rs == [relation_generalisee(derrière, lieu), relation_generalisee(devant, lieu)]).

% la préposition est sur un ancêtre de X, avant l'événement : « devant la porte du temple » (X = temple)
test(positif_par_un_ancetre) :-
    j(1, 'Paul', 'Paul', 'PROPN', 2, nsubj, T1), j(2, prie, prier, 'VERB', 0, root, T2), j(3, devant, devant, 'ADP', 5, case, T3), j(4, la, le, 'DET', 5, det, T4),
    j(5, porte, porte, 'NOUN', 2, obl, T5), j(6, du, de, 'ADP', 8, case, T6), j(7, le, le, 'DET', 8, det, T7), j(8, temple, temple, 'NOUN', 5, nmod, T8),
    Ts = [T1, T2, T3, T4, T5, T6, T7, T8],
    fidelite:relation_generalisee_lieu_sur(Ts, [evenement(v(v_1_2), prier), role(v(v_1_2), lieu, v(e_1_8))], Rs),
    assertion(Rs == [relation_generalisee(devant, lieu)]).

% l'ancêtre ne dépasse pas l'événement : un « case » de lieu porté par l'événement lui-même n'est pas la préposition d'un complément
test(negatif_l_ancetre_s_arrete_a_l_evenement) :-
    j(1, in, in, 'ADP', 2, case, T1), j(2, live, live, 'VERB', 0, root, T2), j(3, 'Rome', 'Rome', 'PROPN', 2, obl, T3),
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role) ; l'attendu « aucune raison » devient [preposition_introuvable(Role)] (le silence laissait une perte possible sans signalement).
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3], [evenement(v(v_1_2), live), role(v(v_1_2), lieu, v(e_1_3))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).

% la tête d'une coordination : « in Rome and Paris » : Paris (conj de Rome) n'a pas de case, son coordonné Rome l'a
test(positif_par_la_tete_de_la_coordination) :-
    j(1, stay, stay, 'VERB', 0, root, T1), j(2, in, in, 'ADP', 3, case, T2), j(3, 'Rome', 'Rome', 'PROPN', 1, obl, T3), j(4, and, and, 'CCONJ', 5, cc, T4), j(5, 'Paris', 'Paris', 'PROPN', 3, conj, T5),
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4, T5], [role(v(v_1_1), lieu, v(e_1_5))], Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

% un coordonné qui suit : « Rome and in Paris » : Rome n'a pas de case, son coordonné Paris (conj de Rome) l'a
test(positif_par_un_coordonne_qui_suit) :-
    j(1, stay, stay, 'VERB', 0, root, T1), j(2, 'Rome', 'Rome', 'PROPN', 1, obl, T2), j(3, and, and, 'CCONJ', 5, cc, T3), j(4, in, in, 'ADP', 5, case, T4), j(5, 'Paris', 'Paris', 'PROPN', 2, conj, T5),
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4, T5], [role(v(v_1_1), lieu, v(e_1_2))], Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

% un pronom relatif : « la croix sur laquelle il meurt » : sur dépend du pronom (obl de l'événement, acl de croix)
test(positif_par_le_pronom_relatif) :-
    j(1, la, le, 'DET', 2, det, T1), j(2, croix, croix, 'NOUN', 0, root, T2), j(3, sur, sur, 'ADP', 4, case, T3), j(4, laquelle, lequel, 'PRON', 6, obl, T4),
    j(5, il, il, 'PRON', 6, nsubj, T5), j(6, meurt, mourir, 'VERB', 2, acl, T6),
    Ts = [T1, T2, T3, T4, T5, T6],
    fidelite:relation_generalisee_lieu_sur(Ts, [evenement(v(v_1_6), mourir), role(v(v_1_6), lieu, v(e_1_2))], Rs),
    assertion(Rs == [relation_generalisee(sur, lieu)]).

test(negatif_relatif_sans_acl) :-          % l'événement n'est pas la relative de X : aucune préposition source
    j(1, la, le, 'DET', 2, det, T1), j(2, croix, croix, 'NOUN', 0, root, T2), j(3, sur, sur, 'ADP', 4, case, T3), j(4, laquelle, lequel, 'PRON', 6, obl, T4),
    j(5, il, il, 'PRON', 6, nsubj, T5), j(6, meurt, mourir, 'VERB', 2, advcl, T6),
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role) ; l'attendu « aucune raison » devient [preposition_introuvable(Role)] (le silence laissait une perte possible sans signalement).
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3, T4, T5, T6], [role(v(v_1_6), lieu, v(e_1_2))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).

test(negatif_preposition_introuvable_variable_d_aspect) :-       % le libellé d'un aspect n'est pas lu : l'atome est compté à part (groupe introuvables)
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role) ; l'attendu « aucune raison » devient [preposition_introuvable(Role)] (le silence laissait une perte possible sans signalement).
    lecture_synagogue(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(a1_v_1_2), lieu, v(a1_e_1_5))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).

test(negatif_complement_sans_case) :-
    j(1, 'Paul', 'Paul', 'PROPN', 2, nsubj, T1), j(2, voit, voir, 'VERB', 0, root, T2), j(3, 'Rome', 'Rome', 'PROPN', 2, obl, T3),
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role) ; l'attendu « aucune raison » devient [preposition_introuvable(Role)] (le silence laissait une perte possible sans signalement).
    fidelite:relation_generalisee_lieu_sur([T1, T2, T3], [role(v(v_1_2), lieu, v(e_1_3))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).

test(negatif_case_qui_n_est_pas_de_lieu) :-     % « de » : pas dans lieu_case/1
    j(1, de, de, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2),
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role) ; l'attendu « aucune raison » devient [preposition_introuvable(Role)] (le silence laissait une perte possible sans signalement).
    fidelite:relation_generalisee_lieu_sur([T1, T2], [role(v(v_1_9), lieu, v(e_1_2))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).

test(negatif_aucun_atome_de_lieu) :-
    lecture_synagogue(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [evenement(v(v_1_2), preach), role(v(v_1_2), agent, v(e_1_1))], Rs),
    assertion(Rs == []).

test(dependance_a_sous_type_est_lue_comme_sa_base) :-       % « case:loc », « obl:lmod » : la base de la dépendance
    j(1, in, in, 'ADP', 2, 'case:loc', T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2),
    fidelite:relation_generalisee_lieu_sur([T1, T2], [role(v(v_1_9), lieu, v(e_1_2))], Rs),
    assertion(Rs == [relation_generalisee(in, lieu)]).

test(toutes_les_prepositions_de_lieu_case) :-
    forall(interpretation:lieu_case(P),
           (   j(1, P, P, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2),
               fidelite:relation_generalisee_lieu_sur([T1, T2], [role(v(v_1_9), lieu, v(e_1_2))], Rs),
               assertion(Rs == [relation_generalisee(P, lieu)]) )).

test(determinisme) :-
    lecture_synagogue(Ts), q_synagogue(As),
    call_cleanup(fidelite:relation_generalisee_lieu_sur(Ts, As, _), Det = vrai), assertion(Det == vrai).

% lot 3 suite v4.2 : D5, positifs, négatifs et cas limites de la raison preposition_introuvable(Role) (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12)
test(d5_introuvable_et_perte_ensemble_les_deux_raisons_sont_posees) :-       % un atome perdu (« in the synagogue ») et un atome dont la préposition est introuvable (variable d'aspect)
    lecture_synagogue(Ts), q_synagogue(As),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(a1_v_1_2), lieu, v(a1_e_1_5))|As], Rs),
    assertion(memberchk(relation_generalisee(in, lieu), Rs)), assertion(memberchk(preposition_introuvable(lieu), Rs)).
test(d5_deux_atomes_introuvables_une_seule_raison_par_role) :-
    lecture_synagogue(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(a1_v_1_2), lieu, v(a1_e_1_5)), role(v(a2_v_1_2), lieu, v(a2_e_1_5))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).
test(d5_aucune_raison_d_introuvable_quand_la_preposition_est_trouvee_et_gardee) :-
    lecture_synagogue(Ts), q_synagogue(As),
    fidelite:relation_generalisee_lieu_sur(Ts, [relation(v(v_1_2), in, v(e_1_5))|As], Rs),
    assertion(Rs == []).
test(d5_la_raison_introuvable_n_est_pas_une_relation_generalisee) :-
    lecture_synagogue(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(a1_v_1_2), lieu, v(a1_e_1_5))], Rs),
    assertion(\+ ( member(R, Rs), R = relation_generalisee(_, _) )).

:- end_tests(c20).

% ================================================================================================================================
% C21 : relation_generalisee(Prep, instrument)
% ================================================================================================================================

:- begin_tests(c21).

% « covenant with Moses » : with (case) dépend de Moses
lecture_moses([T1, T2, T3]) :- j(1, covenant, covenant, 'NOUN', 0, root, T1), j(2, with, with, 'ADP', 3, case, T2), j(3, 'Moses', 'Moses', 'PROPN', 1, nmod, T3).

test(positif_en) :-
    lecture_moses(Ts),
    fidelite:relation_generalisee_instrument_sur(Ts, [role(v(v_1_1), instrument, v(e_1_3))], Rs),
    assertion(Rs == [relation_generalisee(with, instrument)]).

test(positif_fr) :-
    j(1, 'St', 'St', 'PROPN', 3, nsubj, T1), j(2, est, être, 'AUX', 3, aux, T2), j(3, déchiré, déchirer, 'VERB', 0, root, T3), j(4, avec, avec, 'ADP', 5, case, T4), j(5, onglets, onglet, 'NOUN', 3, obl, T5),
    fidelite:relation_generalisee_instrument_sur([T1, T2, T3, T4, T5], [role(v(v_1_3), instrument, v(e_1_5))], Rs),
    assertion(Rs == [relation_generalisee(avec, instrument)]).

test(negatif_gardee_sur_le_complement) :-
    lecture_moses(Ts),
    fidelite:relation_generalisee_instrument_sur(Ts, [role(v(v_1_1), instrument, v(e_1_3)), relation(v(v_1_1), with, v(e_1_3))], Rs),
    assertion(Rs == []).

test(positif_with_garde_ailleurs_ne_compte_pas) :-         % 71E133 : « covenant with Moses … with a sacrifice » : le second « with » est gardé, le premier est perdu
    j(1, covenant, covenant, 'NOUN', 0, root, T1), j(2, with, with, 'ADP', 3, case, T2), j(3, 'Moses', 'Moses', 'PROPN', 1, nmod, T3),
    j(4, with, with, 'ADP', 6, case, T4), j(5, a, a, 'DET', 6, det, T5), j(6, sacrifice, sacrifice, 'NOUN', 1, nmod, T6),
    As = [role(v(v_1_1), instrument, v(e_1_3)), relation(v(v_1_1), with, v(e_1_6))],
    fidelite:relation_generalisee_instrument_sur([T1, T2, T3, T4, T5, T6], As, Rs),
    assertion(Rs == [relation_generalisee(with, instrument)]).

test(c21_ne_lit_pas_les_prepositions_de_lieu_et_c20_ne_lit_pas_with) :-
    lecture_moses(Ts),
    As = [role(v(v_1_1), instrument, v(e_1_3))],
    fidelite:relation_generalisee_lieu_sur(Ts, As, Rs1), assertion(Rs1 == []),
    j(1, in, in, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 0, root, T2),
    fidelite:relation_generalisee_instrument_sur([T1, T2], [role(v(v_1_9), instrument, v(e_1_2))], Rs2), assertion(Rs2 == [preposition_introuvable(instrument)]),   % lot 3 suite v4.2 : D5 (« in » n'est pas une préposition d'instrument : introuvable)
    fidelite:relation_generalisee_instrument_sur([T1, T2], [role(v(v_1_9), lieu, v(e_1_2))], Rs3), assertion(Rs3 == []).

test(negatif_preposition_introuvable) :-
    lecture_moses(Ts),
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role) ; l'attendu « aucune raison » devient [preposition_introuvable(Role)] (le silence laissait une perte possible sans signalement).
    fidelite:relation_generalisee_instrument_sur(Ts, [role(v(a1_v_1_1), instrument, v(a1_e_1_3))], Rs),
    assertion(Rs == [preposition_introuvable(instrument)]).

% lot 3 suite v4.2 : D5, positifs, négatifs et cas limites de la raison preposition_introuvable(Role) (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12)
test(d5_la_raison_d_un_role_n_est_pas_posee_pour_l_autre) :-
    lecture_moses(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(a1_v_1_1), instrument, v(a1_e_1_3))], Rs1), assertion(Rs1 == []),
    fidelite:relation_generalisee_instrument_sur(Ts, [role(v(a1_v_1_1), lieu, v(a1_e_1_3))], Rs2), assertion(Rs2 == []).
test(toutes_les_prepositions_d_instrument_case) :-
    forall(interpretation:instrument_case(P),
           (   j(1, P, P, 'ADP', 2, case, T1), j(2, 'Moses', 'Moses', 'PROPN', 0, root, T2),
               fidelite:relation_generalisee_instrument_sur([T1, T2], [role(v(v_1_9), instrument, v(e_1_2))], Rs),
               assertion(Rs == [relation_generalisee(P, instrument)]) )).

:- end_tests(c21).

% ================================================================================================================================
% L'interrupteur de C21
% ================================================================================================================================

:- begin_tests(interrupteur).

test(par_defaut_c21_est_actif_et_c20_aussi) :-
    assertion(fidelite:interrupteur_detecteur(c21, actif)),
    fidelite:detecteurs_lot3(Etats), assertion(Etats == [c20-actif, c21-actif]).

test(inactif_c21_n_est_plus_dans_les_etats_actifs) :-
    avec_c21(inactif, ( fidelite:detecteurs_lot3(Etats), assertion(Etats == [c20-actif, c21-inactif]) )),
    fidelite:detecteurs_lot3(Apres), assertion(Apres == [c20-actif, c21-actif]).             % rétabli

test(un_detecteur_sans_interrupteur_est_actif) :-
    retract(fidelite:interrupteur_detecteur(c21, actif)),
    call_cleanup(( fidelite:detecteurs_lot3(Etats), assertion(Etats == [c20-actif, c21-actif]) ),
                 assertz(fidelite:interrupteur_detecteur(c21, actif))).

test(un_etat_inconnu_est_une_erreur) :-
    avec_c21(peut_etre, catch(( fidelite:detecteurs_lot3(_), throw(pas_d_erreur) ), error(E, _), ( assertion(( E = domain_error(_, peut_etre) ; E = type_error(_, peut_etre) )) ))).

:- end_tests(interrupteur).

% ================================================================================================================================
% Le mécanisme : corriger_lot3/2, atomes_sans_preposition/2 (lectures écrites à la main : libelles_lus:partie/7 est alors dynamique)
% ================================================================================================================================

:- if(\+ getenv('OEDIPAMAAS_BASE', _)).

:- begin_tests(mecanisme).

% 'L3A' fr : « chat dans la grotte » ; 'L3B' fr : « pacte avec Moïse » ; 'L3C' fr : « Rome » (sans rôle). Aucun verbe : la lecture corrigée d'un verbe interroge WordNet, absent ici.
prepare :-
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)),
    assertz(libelles_lus:partie('L3A', fr, 1, propre, 'chat dans la grotte', [],
                                [phrase([mot(1, chat, chat, 'NOUN', [], 0, root, 0, 4), mot(2, dans, dans, 'ADP', [], 4, case, 5, 9),
                                         mot(3, la, le, 'DET', [], 4, det, 10, 12), mot(4, grotte, grotte, 'NOUN', [], 1, obl, 13, 19)])])),
    assertz(libelles_lus:partie('L3B', fr, 1, propre, 'pacte avec Moïse', [],
                                [phrase([mot(1, pacte, pacte, 'NOUN', [], 0, root, 0, 5), mot(2, avec, avec, 'ADP', [], 3, case, 6, 10), mot(3, 'Moïse', 'Moïse', 'PROPN', [], 1, nmod, 11, 16)])])),
    assertz(libelles_lus:partie('L3C', fr, 1, propre, 'Rome', [], [phrase([mot(1, 'Rome', 'Rome', 'PROPN', [], 0, root, 0, 4)])])).
qa(requete('L3A', et([type(v(e_1_1), chat), role(v(v_1_1), lieu, v(e_1_4))]))).
qb(requete('L3B', et([type(v(e_1_1), pacte), role(v(v_1_1), instrument, v(e_1_3))]))).
qc(requete('L3C', nom(v(e_1_1), ['ROME']))).

test(compilee_devient_partielle, [setup(prepare)]) :-
    qa(Q), C0 = compilation('L3A', fr, scene, Q, requete('L3A', type(v(e_1_5), synagogue)), compilee, [recuperee(l11_verbe_seul)], scene/1/[[role]]),
    fidelite:corriger_lot3([C0], [C]),
    assertion(C == compilation('L3A', fr, scene, Q, requete('L3A', type(v(e_1_5), synagogue)), partielle, [relation_generalisee(dans, lieu)], scene/1/[[role]])).     % Q_s, Q_n, type, famille intacts ; la note retirée

test(partielle_recoit_la_raison_sans_changer_de_statut, [setup(prepare)]) :-
    qa(Q), C0 = compilation('L3A', fr, scene, Q, aucune, partielle, [non_couvert(x)], f),
    fidelite:corriger_lot3([C0], [C]),
    assertion(C == compilation('L3A', fr, scene, Q, aucune, partielle, [non_couvert(x), relation_generalisee(dans, lieu)], f)).

test(non_prise_en_charge_avec_requete_recoit_la_raison_sans_changer_de_statut, [setup(prepare)]) :-       % P-7
    qa(Q), C0 = compilation('L3A', fr, scene, Q, Q, non_prise_en_charge, [construction_negative(x)], f),
    fidelite:corriger_lot3([C0], [C]),
    assertion(C == compilation('L3A', fr, scene, Q, Q, non_prise_en_charge, [construction_negative(x), relation_generalisee(dans, lieu)], f)).

test(sans_suffisante_rendue_telle_quelle, [setup(prepare)]) :-
    C1 = compilation('L3A', fr, rubrique, aucune, aucune, non_prise_en_charge, [type(rubrique)], rubrique-aucune),
    C2 = compilation('L3A', fr, inconnu, aucune, aucune, invalide, [echec], aucune),
    fidelite:corriger_lot3([C1, C2], Cs), assertion(Cs == [C1, C2]).

test(invalide_avec_requete_rendue_telle_quelle, [setup(prepare)]) :-
    qa(Q), C0 = compilation('L3A', fr, scene, Q, Q, invalide, [mal_formee([x])], f),
    fidelite:corriger_lot3([C0], [C]), assertion(C == C0).

test(ligne_sans_role_inchangee_et_sans_lecture_demandee, [setup(prepare)]) :-
    qc(Q), C0 = compilation('L3C', fr, scene, Q, aucune, compilee, [], f),
    fidelite:corriger_lot3([C0], [C]), assertion(C == C0),
    qc(Q2), Q2 = requete(_, F), C1 = compilation('ABSENTE', fr, scene, requete('ABSENTE', F), aucune, compilee, [], f),    % pas de rôle : la lecture n'est pas lue, donc pas d'erreur
    fidelite:corriger_lot3([C1], [C2]), assertion(C2 == C1).

test(la_raison_deja_presente_n_est_pas_dupliquee, [setup(prepare)]) :-
    qa(Q), C0 = compilation('L3A', fr, scene, Q, aucune, partielle, [relation_generalisee(dans, lieu)], f),
    fidelite:corriger_lot3([C0], [C]), assertion(C == C0).

test(une_lecture_absente_est_une_erreur_visible, [setup(prepare)]) :-
    qa(requete(_, F)), C0 = compilation('ABSENTE', fr, scene, requete('ABSENTE', F), aucune, compilee, [], f),
    fidelite:corriger_lot3([C0], [C]),
    assertion(C = compilation(_, _, _, _, _, partielle, [detecteur_en_erreur(c20, _)|_], _)).      % jamais un repli silencieux : la ligne est partielle et dit pourquoi

test(c21_raison_de_l_instrument, [setup(prepare)]) :-
    qb(Q), C0 = compilation('L3B', fr, scene, Q, aucune, compilee, [], f),
    fidelite:corriger_lot3([C0], [C]),
    assertion(C == compilation('L3B', fr, scene, Q, aucune, partielle, [relation_generalisee(avec, instrument)], f)).

test(c21_inactif_la_ligne_reste_compilee, [setup(prepare)]) :-
    qb(Q), C0 = compilation('L3B', fr, scene, Q, aucune, compilee, [], f),
    avec_c21(inactif, ( fidelite:corriger_lot3([C0], [C]), assertion(C == C0) )).

test(les_deux_detecteurs_sur_une_meme_lecture, [setup(prepare)]) :-
    j(1, in, in, 'ADP', 2, case, T1), j(2, 'Rome', 'Rome', 'PROPN', 3, obl, T2), j(3, stay, stay, 'VERB', 0, root, T3), j(4, with, with, 'ADP', 5, case, T4), j(5, 'Moses', 'Moses', 'PROPN', 3, obl, T5),
    Ts = [T1, T2, T3, T4, T5],
    As = [role(v(v_1_3), instrument, v(e_1_5)), role(v(v_1_3), lieu, v(e_1_2))],
    fidelite:relation_generalisee_lieu_sur(Ts, As, R20), fidelite:relation_generalisee_instrument_sur(Ts, As, R21),
    assertion(R20 == [relation_generalisee(in, lieu)]), assertion(R21 == [relation_generalisee(with, instrument)]).

test(determinisme, [setup(prepare)]) :-
    qa(requete(_, F)),
    call_cleanup(fidelite:raisons_lot3('L3A', fr, F, Rs), Det = vrai), assertion(Det == vrai), assertion(Rs == [relation_generalisee(dans, lieu)]).

% les atomes dont la préposition source est introuvable : comptés, sans raison
test(atomes_sans_preposition_comptes, [setup(prepare)]) :-
    Q1 = requete('L3A', et([role(v(a1_v_1_2), lieu, v(a1_e_1_5)), role(v(v_1_1), lieu, v(e_1_1))])),      % un aspect, un complément sans case (« chat » : pas de préposition)
    Q2 = requete('L3B', role(v(v_1_1), instrument, v(e_1_3))),                                                  % trouvée : rien à compter
    Q3 = requete('L3A', role(v(v_1_1), lieu, v(e_1_4))),                                                        % trouvée
    Cs = [compilation('L3A', fr, scene, Q1, aucune, partielle, [], f), compilation('L3B', fr, scene, Q2, aucune, compilee, [], f),
          compilation('L3A', fr, scene, Q3, aucune, compilee, [], f), compilation('L3C', fr, scene, aucune, aucune, invalide, [], f)],
    fidelite:atomes_sans_preposition(Cs, Comptes),
    assertion(Comptes == [partielle-lieu-introuvable-2]).

test(atomes_sans_preposition_une_lecture_absente_est_dite, [setup(prepare)]) :-
    Cs = [compilation('ABSENTE', fr, scene, requete('ABSENTE', role(v(v_1_1), lieu, v(e_1_4))), aucune, partielle, [], f)],
    fidelite:atomes_sans_preposition(Cs, Comptes), assertion(Comptes == [partielle-lieu-sans_lecture-1]).

test(atomes_sans_preposition_c21_inactif_n_est_pas_compte, [setup(prepare)]) :-
    Cs = [compilation('L3B', fr, scene, requete('L3B', role(v(a1_v_1_1), instrument, v(a1_e_1_3))), aucune, partielle, [], f)],
    fidelite:atomes_sans_preposition(Cs, C1), assertion(C1 == [partielle-instrument-introuvable-1]),
    avec_c21(inactif, ( fidelite:atomes_sans_preposition(Cs, C2), assertion(C2 == []) )).

:- end_tests(mecanisme).

:- endif.

% ================================================================================================================================
% remplace/2 : le masquage supprimé (§ 3 de la spécification)
% ================================================================================================================================

:- begin_tests(remplace).

perte(Avant, Apres, Pertes) :- requetes_iconclass:pertes_de_contribution(Avant, Apres, Pertes).

test(une_preposition_de_lieu_n_est_plus_couverte_par_le_role_lieu) :-
    perte([r(in, sychar)-in], [ro(lieu, sychar)-lieu], Ps), assertion(Ps == [in]).

test(toutes_les_prepositions_de_lieu_case) :-
    forall(interpretation:lieu_case(P), ( perte([r(P, x)-P], [ro(lieu, x)-lieu], Ps), assertion(Ps == [P]) )).

test(une_preposition_d_instrument_n_est_plus_couverte_par_le_role_instrument) :-
    perte([r(with, animals)-with], [ro(instrument, animals)-instrument], Ps), assertion(Ps == [with]),
    perte([r(avec, onglets)-avec], [ro(instrument, onglets)-instrument], Ps2), assertion(Ps2 == [avec]).

test(les_prepositions_d_agent_gardent_leur_comportement) :-
    perte([r(by, angel)-by], [ro(agent, angel)-agent], Ps1), assertion(Ps1 == []),
    perte([r(par, ange)-par], [ro(agent, ange)-agent], Ps2), assertion(Ps2 == []).

test(un_agent_ne_couvre_pas_un_autre_complement) :-
    perte([r(by, angel)-by], [ro(agent, devil)-agent], Ps), assertion(Ps == [by]).

test(le_comportement_des_autres_pertes_est_inchange) :-
    perte([r(of, x)-of], [], Ps1), assertion(Ps1 == [of]),                                  % une préposition hors des trois classes : perte, comme avant
    perte([m(3)-mot], [], Ps2), assertion(Ps2 == [mot]),                                    % un mot plein perdu
    perte([r(in, x)-in], [r(in, x)-in], Ps3), assertion(Ps3 == []),                         % un lien gardé n'est pas une perte
    perte([m(3)-mot, r(in, x)-in], [m(3)-mot, r(in, x)-in, ro(lieu, x)-lieu], Ps4), assertion(Ps4 == []).

test(un_role_d_un_autre_complement_ou_d_une_autre_classe_ne_couvre_pas) :-
    perte([r(in, x)-in], [ro(instrument, x)-instrument], Ps), assertion(Ps == [in]).

:- end_tests(remplace).

% ================================================================================================================================
% Sur des lignes réelles (OEDIPAMAAS_BASE : un index produit avec le lot 3)
% ================================================================================================================================

:- begin_tests(reel, [condition(base_disponible), setup(charger_la_base)]).

a_la_raison(Rs, Motif) :- memberchk(Motif, Rs).

test(une_ligne_de_la_liste_instrument_fr) :-
    raisons_reelles('11H(GEORGE)66', fr, Rs), assertion(a_la_raison(Rs, relation_generalisee(avec, instrument))).
test(des_lignes_de_la_liste_lieu) :-       % la préposition lue directement, en français et en anglais, et le pronom relatif (73D551 : « sur laquelle »)
    raisons_reelles('11I62(SOLOMON)71', fr, R1), assertion(a_la_raison(R1, relation_generalisee(devant, lieu))),
    raisons_reelles('44B1322', en, R2), assertion(a_la_raison(R2, relation_generalisee(before, lieu))),
    raisons_reelles('73D551', fr, R3), assertion(a_la_raison(R3, relation_generalisee(sur, lieu))).
test(l_ancetre_71W314_en) :-
    raisons_reelles('71W314', en, Rs), assertion(a_la_raison(Rs, relation_generalisee(in, lieu))).
test(la_preposition_gardee_ailleurs_ne_garde_pas_le_complement_perdu) :-
    raisons_reelles('73F223421', en, R1), assertion(a_la_raison(R1, relation_generalisee(in, lieu))),
    raisons_reelles('71O7831', en, R2), assertion(a_la_raison(R2, relation_generalisee(in, lieu))),
    raisons_reelles('71E133', en, R3), assertion(a_la_raison(R3, relation_generalisee(with, instrument))).
test(une_ligne_sans_role_n_a_pas_de_raison) :-
    raisons_reelles('11A2', en, Rs), assertion(Rs == []).
test(determinisme_sur_les_lignes_reelles) :-
    forall(member(N-L, ['11H(GEORGE)66'-fr, '73D551'-fr, '71W314'-en, '71E133'-en]),
           (   suffisante(N, L, F), call_cleanup(fidelite:raisons_lot3(N, L, F, _), Det = vrai), assertion(Det == vrai) )).

% le compte demandé par la spécification (§ 2, « Préposition introuvable ») : sur l'index, aucune ligne compilee n'a d'atome dont la préposition source soit introuvable
test(aucune_ligne_compilee_n_a_d_atome_sans_preposition) :-
    findall(compilation(N, L, T, S, Ne, St, Rs, Fa), requetes_index:requete_compilee(N, L, T, S, Ne, St, Rs, Fa), Cs),
    fidelite:atomes_sans_preposition(Cs, Comptes),
    format(user_error, "test_lot3_detecteurs_impl : atomes sans préposition source (statut-role-cause-nombre) ~q~n", [Comptes]),
    assertion(\+ member(compilee-_-_-_, Comptes)),
    assertion(\+ member(_-_-sans_lecture-_, Comptes)).

:- end_tests(reel).

% ================================================================================================================================
% L'index d'avant (sans le lot 3) contre l'index de la base (avec le lot 3)
% ================================================================================================================================

index_avant_lot3(P) :- getenv('OEDIPAMAAS_INDEX_AVANT_LOT3', P0), P0 \== '', P = P0.
index_apres_lot3(P) :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', P).
comparaison_disponible :- index_avant_lot3(A), exists_file(A), index_apres_lot3(P), exists_file(P).
liste_lot3(P) :- getenv('OEDIPAMAAS_LISTE_LOT3', P0), P0 \== '', exists_file(P0), P = P0.

:- if(\+ ( getenv('OEDIPAMAAS_INDEX_AVANT_LOT3', _) )).
:- initialization(format(user_error, "test_lot3_detecteurs_impl : OEDIPAMAAS_INDEX_AVANT_LOT3 (requetes_index.pl produit avant le lot) absente : le groupe index_avant est SAUTÉ~n", [])).
:- endif.

lire_index(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Lignes), close(S)).
lire_termes(S, Ls) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ls = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> Ls = [lig(N, L, Ty, Su, Ne, St, Rs, Fa)|Ls1], lire_termes(S, Ls1)
    ;   lire_termes(S, Ls)
    ).

lot3_raison(relation_generalisee(_, _)).
lot3_raison(preposition_introuvable(Role)) :- memberchk(Role, [lieu, instrument]).      % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12)
role_de(relation_generalisee(_, R), R).
en_parallele([A|As], [B|Bs], P) :- ( P = A-B ; en_parallele(As, Bs, P) ).

% les deux lignes dont remplace/2 change la lecture (§ 3) : la réécriture du gérondif est abandonnée, leur Q_s change (et seulement elles)
ligne_du_remplace('73C72216', en).
ligne_du_remplace('43C734', en).

% une ligne : clé, Q_s, Q_n, type, famille inchangés (sauf § 3), jamais partielle -> compilee, les raisons d'avant intactes et en tête (hors la note recuperee(_)),
% seules des raisons relation_generalisee ajoutées

% lot 3 suite v4.2 : L-16 (SPEC_FUSION_M1.md v4.2 § 4.4, K-8 ; décision L3-22) : les raisons des aspects sont renommées (a<k>_ en préfixe des variables citées) : l'ORDRE et le DÉDOUBLONNAGE des raisons
% qui citent des variables changent sur environ 1 600 lignes, sans effet de statut. Les raisons d'avant se comparent donc ainsi : celles qui ne citent aucune variable, exactement et dans l'ordre (en tête) ;
% celles qui citent une variable, modulo le préfixe d'aspect, comme ensemble. Les ajoutées sont les raisons sans variable qui suivent les premières, et les raisons à variable absentes d'avant.
sans_prefixe_aspect(T0, T) :-
    (   atom(T0), atomic_list_concat([P1|Rest], '_', T0), Rest = [E|_], memberchk(E, [e, v]), atom_concat(a, Ds, P1), atom_number(Ds, _) -> atomic_list_concat(Rest, '_', T)
    ;   compound(T0) -> T0 =.. [F|As], maplist(sans_prefixe_aspect, As, Bs), T =.. [F|Bs]
    ;   T = T0 ).
variable_citee(A) :-
    atom(A), atomic_list_concat(Ps0, '_', A),
    (   Ps0 = [P1|Ps1], atom_concat(a, Ds, P1), atom_number(Ds, _) -> true ; Ps1 = Ps0 ),
    (   Ps1 = [n|Ps2] -> true ; Ps2 = Ps1 ),
    Ps2 = [E|Ds2], memberchk(E, [e, v]), Ds2 \== [], forall(member(D, Ds2), atom_number(D, _)).
cite_une_variable(R) :- sub_term(T, R), ( T = v(_) ; variable_citee(T) ), !.
separer_raisons(Rs, Fixes, Cites) :-
    partition(cite_une_variable, Rs, Cs0, Fixes), maplist(sans_prefixe_aspect, Cs0, Cs1), sort(Cs1, Cites).
% raisons_d_avant_gardees(+Rs0, +Rs1, -Ajoutees) : Rs0 est gardée dans Rs1 (règle ci-dessus) ; Ajoutees : les raisons sans variable en plus, dans l'ordre, puis les raisons à variable nouvelles (modulo le préfixe)
raisons_d_avant_gardees(Rs0, Rs1, Ajoutees) :-
    separer_raisons(Rs0, F0, C0), separer_raisons(Rs1, F1, C1),
    append(F0, FA, F1), subtract(C0, C1, []), subtract(C1, C0, CA), append(FA, CA, Ajoutees).

verdict_lot3(K, Fond, K2, Fond2, St0, Rs0, St1, Rs1, V) :-
    (   St1 \== compilee -> exclude([R]>>( R = recuperee(_) ), Rs0, Rs0b) ; Rs0b = Rs0 ),
    (   K \== K2 -> V = interdit(cle(K))
    ;   K = N-L, ligne_du_remplace(N, L) -> V = ligne_du_remplace(St0, St1)
    ;   Fond \== Fond2 -> V = interdit(i1(K))
    ;   St0 == partielle, St1 \== partielle -> V = interdit(partielle_vers(St1, K))
    ;   \+ raisons_d_avant_gardees(Rs0b, Rs1, _) -> V = interdit(raisons_d_avant_modifiees(K))         % lot 3 suite v4.2 : L-16, modulo le préfixe d'aspect pour les raisons à variable
    ;   raisons_d_avant_gardees(Rs0b, Rs1, Ajoutes), member(R, Ajoutes), \+ lot3_raison(R) -> V = interdit(raison_etrangere(K))
    ;   raisons_d_avant_gardees(Rs0b, Rs1, []) -> ( St0 == St1 -> V = inchangee(St0) ; V = interdit(statut_change_sans_raison(K)) )
    ;   St0 == compilee, St1 == partielle -> V = compilee_vers_partielle
    ;   St0 == St1 -> V = raison_ajoutee(St0)
    ;   V = interdit(statut(K, St0, St1))
    ).

%
% lot 3 suite : (SPEC_LOT3_DETECTEURS.md § 7, SPEC_FUSION_M1.md v4.1) quand l'index « après » est celui de la suite du lot 3, il porte en plus l'effet de la suite : raisons C22
% genitif_de_nom_d_action/2, C23 suffisante_insatisfiable/2, L3-14 identite_hors_domaine/2 et renforcement_non_inscrit/1, erreurs de leurs détecteurs (c22, c23, d_m1), note
% apposition_fusionnee/3 (la fusion M1 change Q_s et la famille, jamais Q_n ni le type). Le verdict du lot 3 se rend sur la LIGNE ISOLÉE (isole_suite/10) : (a) les raisons de la
% suite absentes d'avant sont retirées (sous leur forme exacte : toute autre est étrangère et reste) ; (b) avec une note de fusion, Q_s et la famille d'avant sont restituées APRÈS le
% contrôle fusion_ok/3 (sans note Q_s est inchangée ; avec des notes, les seules variables perdues sont les R des notes ; le type et Q_n ne changent pas) ; (c) une compilee devenue
% partielle dont la suite a posé au moins une raison bloquante et qui n'a plus aucune autre raison nouvelle n'a quitté compilee que par la suite : son statut est compilee. Un verdict
% non interdit rendu sur une ligne qu'a touchée la suite s'écrit suite(Verdict), pour que le compte le dise. Rien n'est relâché pour les lignes du lot 3.
verdict(K, Fond, K2, Fond2, St0, Rs0, St1, Rs1x, V) :-
    (   K = N-L, K == K2, ligne_du_remplace(N, L) -> verdict_lot3(K, Fond, K2, Fond2, St0, Rs0, St1, Rs1x, V)
    ;   \+ fusion_ok(Fond, Fond2, Rs1x) -> V = interdit(fusion_incoherente(K))
    ;   isole_suite(Fond, Fond2, St0, Rs0, St1, Rs1x, Fond2i, St1i, Rs1y, Eff),
        verdict_lot3(K, Fond, K2, Fond2i, St0, Rs0, St1i, Rs1y, V0),
        (   Eff == oui, V0 \= interdit(_) -> V = suite(V0) ; V = V0 )
    ).

raison_de_la_suite(R) :- compound(R), functor(R, F, A), memberchk(F/A, [genitif_de_nom_d_action/2, suffisante_insatisfiable/2, identite_hors_domaine/2,
                                                                          renforcement_non_inscrit/1, apposition_fusionnee/3]).
raison_de_la_suite(detecteur_en_echec(D)) :- memberchk(D, [c22, c23, d_m1]).
raison_de_la_suite(detecteur_en_erreur(D, _)) :- memberchk(D, [c22, c23, d_m1]).
raison_de_la_suite(divergence_des_langues_apres_fusion).      % lot 3 suite v4.2 : C9 sur la forme quotient (SPEC_FUSION_M1.md v4.2 § 2.10)
raison_bloquante_de_la_suite(R) :- raison_de_la_suite(R), R \= apposition_fusionnee(_, _, _).
effet_nouveau_de_la_suite(Rs0, X) :- raison_de_la_suite(X), \+ memberchk(X, Rs0).

variables_de(T, Vs) :- findall(X, ( sub_term(v(X), T), atom(X) ), L), sort(L, Vs).
% fusion_ok(+Fond, +Fond2, +Raisons) : sans note, rien à contrôler ici (Fond \== Fond2 reste interdit par verdict_lot3/9) ; avec des notes, le type et Q_n sont inchangés et les seules
% variables que Q_s perd sont les variables retirées R des notes (sans en gagner)
fusion_ok(Fond, Fond2, Rs) :-
    findall(R, member(apposition_fusionnee(_, R, _), Rs), Rm0), sort(Rm0, Rm),
    (   Rm == [] -> true
    ;   Fond = Ty-S0-Ne-_, Fond2 = Ty2-S2-Ne2-_, Ty == Ty2, Ne == Ne2,
        variables_de(S0, V0), variables_de(S2, V2), subtract(V0, V2, P), sort(P, P1), P1 == Rm, subtract(V2, V0, Nouvelles), Nouvelles == [] ).

% isole_suite(+Fond, +Fond2, +St0, +Rs0, +St1, +Rs1x, -Fond2i, -St1i, -Rs1y, -Eff)
isole_suite(Fond, Fond2, St0, Rs0, St1, Rs1x, Fond2i, St1i, Rs1y, Eff) :-
    exclude(effet_nouveau_de_la_suite(Rs0), Rs1x, Rs1y),
    (   memberchk(apposition_fusionnee(_, _, _), Rs1x), Fond = _-Su0-_-Fa0, Fond2 = Ty2-_-Ne2-_ -> Fond2i = Ty2-Su0-Ne2-Fa0 ; Fond2i = Fond2 ),
    (   St0 == compilee, St1 == partielle, member(Xs, Rs1x), raison_bloquante_de_la_suite(Xs), \+ memberchk(Xs, Rs0),
        \+ ( member(X, Rs1y), \+ memberchk(X, Rs0) )
    ->  St1i = compilee ; St1i = St1 ),
    (   ( Rs1y \== Rs1x ; St1i \== St1 ; Fond2i \== Fond2 ) -> Eff = oui ; Eff = non ).

% le compte de lignes compilee de l'index d'après, sur la vue isolée de la suite (lignes appariées une à une, dans l'ordre : les clés dupliquées de l'index comptent chacune)
compilee_isolee(Av, Ap, K) :-
    aggregate_all(count, ( en_parallele(Av, Ap, lig(_, _, Ty, Su, Ne, St0, Rs0, Fa)-lig(_, _, Ty2, Su2, Ne2, St1, Rs1, Fa2)),
                           isole_suite(Ty-Su-Ne-Fa, Ty2-Su2-Ne2-Fa2, St0, Rs0, St1, Rs1, _, compilee, _, _) ), K).

% lot 3 suite : l'isolation de l'effet de la suite (C22, C23, L3-14, fusion M1) : positifs, négatifs, cas limites ; rien n'est relâché pour le lot 3
:- begin_tests(verdict_isolation_suite).
test(compilee_vers_partielle_par_c22_seule) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [genitif_de_nom_d_action(e_1_2, e_1_1)], V), assertion(V == suite(inchangee(compilee))).
test(compilee_vers_partielle_par_identite_hors_domaine_et_renforcement) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [identite_hors_domaine(e_1_1, e_1_3), renforcement_non_inscrit(variantes_virgule)], V), assertion(V == suite(inchangee(compilee))).
test(la_fusion_avec_note_restitue_q_s_et_la_famille) :-
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), meme(v(a), v(b))])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], compilee, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == suite(inchangee(compilee))).
test(raison_du_lot_3_en_plus_de_la_suite_reste_une_transition_du_lot_3) :-
    verdict(k-en, t-q-n-f, k-en, t-q-n-f, compilee, [], partielle, [relation_generalisee(in, lieu), genitif_de_nom_d_action(e_1_2, e_1_1)], V), assertion(V == suite(compilee_vers_partielle)).
test(partielle_qui_recoit_une_raison_de_la_suite_est_inchangee) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [a], partielle, [a, suffisante_insatisfiable(e_1_1, e_1_2)], V), assertion(V == suite(inchangee(partielle))).
test(compilee_vers_partielle_sans_aucune_raison_reste_interdite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [], V), assertion(V == interdit(statut_change_sans_raison(k-fr))).
test(compilee_vers_partielle_avec_seulement_une_note_de_fusion_reste_interdite) :-
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), meme(v(a), v(b))])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], partielle, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == interdit(statut_change_sans_raison(k-fr))).
test(raison_etrangere_reste_interdite_meme_avec_une_raison_de_la_suite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [foo(x), genitif_de_nom_d_action(e_1_2, e_1_1)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(raison_de_la_suite_mal_formee_est_etrangere) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [genitif_de_nom_d_action(e_1_2)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(partielle_vers_compilee_reste_interdite_malgre_la_suite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [a], compilee, [a, identite_hors_domaine(e_1_1, e_1_2)], V), assertion(V == interdit(partielle_vers(compilee, k-fr))).
test(q_s_changee_sans_note_reste_interdite) :-
    verdict(k-fr, t-q0-n-f, k-fr, t-q1-n-f, compilee, [], compilee, [], V), assertion(V == interdit(i1(k-fr))).
test(q_n_changee_avec_une_note_est_une_fusion_incoherente) :-
    verdict(k-fr, t-q0-n0-f0, k-fr, t-q1-n1-f1, compilee, [], compilee, [apposition_fusionnee(e_1_1, e_1_2, [])], V), assertion(V == interdit(fusion_incoherente(k-fr))).
test(la_fusion_qui_perd_une_variable_autre_que_le_r_de_la_note_est_incoherente) :-
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), nom(v(c), [y])])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], compilee, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == interdit(fusion_incoherente(k-fr))).
test(une_raison_de_la_suite_deja_presente_avant_n_est_pas_un_effet_de_la_suite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [suffisante_insatisfiable(e_1_1, e_1_2)], partielle, [suffisante_insatisfiable(e_1_1, e_1_2)], V), assertion(V == inchangee(partielle)).
test(les_deux_lignes_du_remplace_gardent_leur_verdict_propre) :-
    verdict('73C72216'-en, t-a-b-c, '73C72216'-en, t-d-e-g, partielle, [gerondif_reecrit(preaching, preach)], partielle, [gerondif_non_reecrit(perte([in]))], V), assertion(V == ligne_du_remplace(partielle, partielle)).
% lot 3 suite v4.2 : D5, C9 quotient et L-16 (SPEC_LOT3_DETECTEURS.md § 2 amendé le 17/12 ; SPEC_FUSION_M1.md v4.2 §§ 2.10 et 4.4)
test(d5_preposition_introuvable_est_une_raison_du_lot_3_la_compilee_devient_partielle) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [preposition_introuvable(lieu)], V), assertion(V == compilee_vers_partielle).
test(d5_preposition_introuvable_mal_formee_est_etrangere) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [preposition_introuvable(temps)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(d5_et_c9_quotient_ensemble_la_raison_du_lot_3_reste) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [preposition_introuvable(lieu), divergence_des_langues_apres_fusion], V), assertion(V == suite(compilee_vers_partielle)).
test(c9_quotient_est_un_effet_de_la_suite_la_compilee_redevient_compilee_pour_le_lot_3) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [divergence_des_langues_apres_fusion], V), assertion(V == suite(inchangee(compilee))).
test(l16_le_renommage_d_aspect_ne_change_pas_les_raisons_d_avant) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [non_lie([v(e_1_6), v(e_1_8)]), mot_non_couvert(a)], partielle, [non_lie([v(a1_e_1_6), v(a1_e_1_8)]), mot_non_couvert(a)], V), assertion(V == inchangee(partielle)).
test(l16_l_ordre_des_raisons_a_variable_peut_changer) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [non_lie([v(e_1_1)]), non_lie([v(e_1_2)])], partielle, [non_lie([v(a1_e_1_2)]), non_lie([v(e_1_1)])], V), assertion(V == inchangee(partielle)).
test(l16_une_raison_a_variable_perdue_reste_interdite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [non_lie([v(e_1_1)]), non_lie([v(e_1_2)])], partielle, [non_lie([v(a1_e_1_2)])], V), assertion(V == interdit(raisons_d_avant_modifiees(k-fr))).
test(l16_l_ordre_des_raisons_sans_variable_reste_exige) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [mot_non_couvert(a), mot_non_couvert(b)], partielle, [mot_non_couvert(b), mot_non_couvert(a)], V), assertion(V == interdit(raisons_d_avant_modifiees(k-fr))).
test(l16_une_raison_a_variable_etrangere_nouvelle_reste_interdite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [non_lie([v(e_1_1)])], partielle, [non_lie([v(e_1_1)]), non_lie([v(e_1_9)])], V), assertion(V == interdit(raison_etrangere(k-fr))).
:- end_tests(verdict_isolation_suite).

:- begin_tests(index_avant, [condition(comparaison_disponible)]).

test(aucune_regression_et_seules_les_raisons_du_lot_3) :-
    index_avant_lot3(A), index_apres_lot3(P), lire_index(A, Av), lire_index(P, Ap),
    length(Av, NAv), length(Ap, NAp), assertion(NAv =:= NAp), assertion(NAv > 0),
    findall(V, ( en_parallele(Av, Ap, lig(N, L, Ty, Su, Ne, St0, Rs0, Fa)-lig(N2, L2, Ty2, Su2, Ne2, St1, Rs1, Fa2)), verdict(N-L, Ty-Su-Ne-Fa, N2-L2, Ty2-Su2-Ne2-Fa2, St0, Rs0, St1, Rs1, V) ), Vs),
    msort(Vs, V1), clumped(V1, Comptes),
    format(user_error, "test_lot3_detecteurs_impl : transitions ~q~n", [Comptes]),
    assertion(\+ memberchk(interdit(_)-_, Comptes)).

% les deux lignes du § 3 : la réécriture du gérondif est abandonnée (trait gerondif_non_reecrit(perte(...))) ; elles sont partielle avant et après, leur type ne change pas (leur Q_s, leur Q_n et leur famille changent avec la lecture)
test(les_deux_lignes_du_remplace) :-
    index_avant_lot3(A), index_apres_lot3(P), lire_index(A, Av), lire_index(P, Ap),
    forall(( en_parallele(Av, Ap, lig(N, L, Ty, _, _, St0, _, _)-lig(N, L, Ty2, _, _, St1, Rs1, _)), ligne_du_remplace(N, L) ),
           (   assertion(Ty == Ty2), assertion(St0 == partielle), assertion(St1 == partielle),
               assertion(( member(gerondif_non_reecrit(perte(Ps)), Rs1), Ps \== [] )) )).

% les comptes de la spécification (§ 4) : 11 048 -> 10 725 avec C21 (10 790 sans), par détecteur et par langue
test(comptes_de_la_specification) :-
    index_avant_lot3(A), index_apres_lot3(P), lire_index(A, Av), lire_index(P, Ap),
    aggregate_all(count, member(lig(_, _, _, _, _, compilee, _, _), Av), NAv), aggregate_all(count, member(lig(_, _, _, _, _, compilee, _, _), Ap), NAp0),
    % lot 3 suite : le compte du lot 3 se lit sur la vue isolée de la suite (les lignes que la suite seule fait sortir de compilee y restent compilee) ; le compte de l'index complet est rapporté
    compilee_isolee(Av, Ap, NAp),
    format(user_error, "test_lot3_detecteurs_impl : compilee ~d -> ~d (vue isolee du lot 3) ; index complet de la suite ~d~n", [NAv, NAp, NAp0]),
    assertion(NAp0 =< NAp),
    findall(R-L-N, ( en_parallele(Av, Ap, lig(N, L, _, _, _, compilee, _, _)-lig(N, L, _, _, _, _, Rs1, _)), member(Ra, Rs1), lot3_raison(Ra), role_de(Ra, R) ), Ps0), sort(Ps0, Ps),
    findall(L-N, ( member(lieu-L-N, Ps) ), Lieu), findall(L-N, ( member(instrument-L-N, Ps) ), Instr),
    aggregate_all(count, member(en-_, Lieu), LEn), aggregate_all(count, member(fr-_, Lieu), LFr),
    aggregate_all(count, member(en-_, Instr), IEn), aggregate_all(count, member(fr-_, Instr), IFr),
    format(user_error, "test_lot3_detecteurs_impl : lieu en ~d fr ~d ; instrument en ~d fr ~d~n", [LEn, LFr, IEn, IFr]),
    assertion(LEn =:= 152), assertion(LFr =:= 106),
    (   fidelite:interrupteur_detecteur(c21, inactif)
    ->  assertion(IEn =:= 0), assertion(IFr =:= 0), assertion(NAp =:= 10790)
    ;   assertion(IEn =:= 41), assertion(IFr =:= 30), assertion(NAp =:= 10725)
    ),
    assertion(NAv =:= 11048).

% C-1 et P-7 : les lignes déjà partielles ou non_prise_en_charge reçoivent aussi la raison, sans changer de statut
test(les_lignes_deja_partielles_et_non_prise_en_charge_recoivent_la_raison) :-
    index_avant_lot3(A), index_apres_lot3(P), lire_index(A, Av), lire_index(P, Ap),
    forall(member(St, [partielle, non_prise_en_charge]),
           (   findall(N-L, ( en_parallele(Av, Ap, lig(N, L, _, _, _, St, _, _)-lig(N, L, _, _, _, St, Rs1, _)), member(R, Rs1), lot3_raison(R) ), Ls0),
               sort(Ls0, Ls), length(Ls, K), format(user_error, "test_lot3_detecteurs_impl : ~d lignes ~w portent une raison du lot 3~n", [K, St]),
               assertion(K > 0) )).

% l'ensemble (notation, langue, détecteur) des lignes compilee d'avant qui reçoivent C20 ou C21 égale la liste de la mesure (lignes_compilee_lieu_instrument.tsv), si elle est donnée
test(egalite_avec_la_liste_de_la_mesure, [condition(liste_lot3(_))]) :-
    liste_lot3(F), index_avant_lot3(A), index_apres_lot3(P), lire_index(A, Av), lire_index(P, Ap),
    read_file_to_string(F, Str, [encoding(utf8)]), split_string(Str, "\n", "", Lignes), Lignes = [_|Corps],
    findall(N-L-R, ( member(Li, Corps), Li \== "", split_string(Li, "\t", "", [Ns, Ls, Rs|_]), atom_string(N, Ns), atom_string(L, Ls), atom_string(R, Rs),
                     \+ ( R == instrument, fidelite:interrupteur_detecteur(c21, inactif) ) ), Attendus0), sort(Attendus0, Attendus),
    findall(N-L-R, ( en_parallele(Av, Ap, lig(N, L, _, _, _, compilee, _, _)-lig(N, L, _, _, _, _, Rs1, _)), member(Ra, Rs1), lot3_raison(Ra), role_de(Ra, R) ), Obtenus0), sort(Obtenus0, Obtenus),
    subtract(Attendus, Obtenus, Manquants), subtract(Obtenus, Attendus, EnPlus),
    length(Attendus, NA), length(Obtenus, NO),
    format(user_error, "test_lot3_detecteurs_impl : liste ~d, obtenu ~d, manquants ~q, en plus ~q~n", [NA, NO, Manquants, EnPlus]),
    assertion(Manquants == []), assertion(EnPlus == []).

:- end_tests(index_avant).
