/*  Les tests d'IMPLÉMENTATION du lot 2 (chantier A ; SPEC_LOT2_DETECTEURS.md, sha256 1a233bd6…) : les détecteurs C15 à C19 de fidelite.pl
    (negation_de_modificateur, genitif_lu_comme_identite, absolue_lue_comme_apposition, repere_temporel_perdu, adversaire_mal_rattache),
    leur application ligne à ligne (corriger_lot2/2) et la dépendance aux noms de variables e_P_I, v_P_I (position_de_variable/3).
    Les tests de SPÉCIFICATION sont dans test_lot2_detecteurs_spec.pl (autre agent) ; ceux-ci vérifient les conditions du § 2 de la spécification et les cas
    du DIAGNOSTIC (motifs_masques/jugement/DIAGNOSTIC.md, § 3 et § 6). Aucun attendu n'est tiré d'une sortie du code.

    GROUPES
      positions         la dépendance aux noms de variables, DÉCLARÉE (fidelite.pl, lot 2) : position_de_variable/3 lit e_P_I et v_P_I et rien d'autre ; sur la base,
                        toute variable e_P_I ou v_P_I de toute ligne est un mot de la lecture, et sur les lignes citées elle est le mot attendu.
      c15 à c19         un cas positif et au moins un négatif par détecteur, sur des lectures écrites à la main (sans base), et les exclusions de la spécification
                        (liste appositive de C16, « before » spatial de C18, 71F215 pour C19) sur des lignes réelles (OEDIPAMAAS_BASE).
      mecanisme         corriger_lot2/2 : une compilee qui porte une raison devient partielle (ni Q_s, ni Q_n, ni type, ni famille ne changent), une partielle reçoit la
                        raison, aucune ligne ne devient compilee, la note recuperee(_) est retirée, une ligne sans suffisante est rendue telle quelle.
      index_avant       OEDIPAMAAS_INDEX_AVANT_LOT2 = un requetes_index.pl produit AVANT le lot (même base) : contre l'index de OEDIPAMAAS_BASE (« après »), I1 (Q_s, Q_n, type,
                        famille), aucune partielle -> compilee, seules des raisons C15 à C19 ajoutées, les comptes de la spécification par détecteur et par langue (N 90,
                        G 76, A 2, T 10 : 5 fr et 5 en, C 5), C-1 (les lignes déjà partielles portent aussi la raison). Sans la variable, le groupe est sauté avec un message.  */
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
:- initialization(format(user_error, "test_lot2_detecteurs_impl : OEDIPAMAAS_BASE absente : les groupes sur lignes réelles sont SAUTÉS~n", [])).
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

% la suffisante réelle de la ligne (la requête de l'index de la base : Q_s ne change pas avec le lot 2)
suffisante(N, L, F) :- requetes_index:requete_compilee(N, L, _, requete(_, F), _, _, _, _), !.
raisons_reelles(N, L, Rs) :- suffisante(N, L, F), fidelite:raisons_lot2(N, L, F, Rs).
a_la_raison(Rs, Motif) :- memberchk(Motif, Rs).

% une lecture écrite à la main : jetons t(Phrase, Rang, Forme, Lemme, Etiquette, Tete, Dependance)
j(I, F, Le, Pos, H, D, t(1, I, F, Le, Pos, H, D)).

% ================================================================================================================================
% La dépendance aux noms de variables
% ================================================================================================================================

:- begin_tests(positions).

test(lit_e_et_v) :-
    assertion(fidelite:position_de_variable(e_1_3, 1, 3)),
    assertion(fidelite:position_de_variable(e_2_10, 2, 10)),
    assertion(fidelite:position_de_variable(v_1_2, 1, 2)).

test(ne_lit_rien_d_autre) :-
    forall(member(V, [a1_e_1_2, a2_v_1_2, p, 'e_1_x', 'e_1', 'e__2', 'e_1_2_3', x_1_2, q_1_2, 'E_1_2', 'e_-1_2', 'e_1_2.0']),
           assertion(\+ fidelite:position_de_variable(V, _, _))).

% sur la base : toute variable e_P_I ou v_P_I d'une ligne à suffisante est un mot de la lecture de la ligne (la dépendance aux noms est un contrat du compilateur)
test(toute_variable_est_un_mot, [condition(base_disponible), setup(charger_la_base)]) :-
    findall(N-L-V, ( requetes_index:requete_compilee(N, L, _, requete(_, F), _, St, _, _), memberchk(St, [compilee, partielle, non_prise_en_charge]),
                     fidelite:atomes_de_la_formule(F, As), member(A, As), A =.. [_|Args], member(v(V), Args), fidelite:position_de_variable(V, P, I),
                     requetes_iconclass:lecture_corrigee(N, L, Ph), fidelite:jetons_de_la_lecture(Ph, Ts), \+ memberchk(t(P, I, _, _, _, _, _), Ts) ), Sans),
    assertion(Sans == []).

% le garde renforcé : au-delà de l'existence d'un jeton, le mot de la variable est celui de l'entité. Sur les atomes type(v(e_P_I), T) à un seul mot, la forme ou le lemme du mot
% (casse et accents non comptés) est T pour au moins 99,5 % d'entre eux (les écarts : titres posés sur un nom propre, pluriels, composés) ; sur les evenement(v(v_P_I), Lemme), le lemme
% du mot est Lemme et le mot est un verbe pour au moins 99 %. Si le compilateur changeait la convention des noms, ces taux tomberaient.
test(la_variable_porte_le_mot_de_l_entite, [condition(base_disponible), setup(charger_la_base)]) :-
    aggregate_all(count, type_a_un_mot(_, _, _), Tot), aggregate_all(count, type_a_un_mot(_, _, ok), Ok),
    format(user_error, "test_lot2_detecteurs_impl : type(v(e_P_I), T) à un mot : ~d, dont le mot est T : ~d~n", [Tot, Ok]),
    assertion(Tot > 50000), assertion(Ok * 1000 >= Tot * 995),
    aggregate_all(count, evenement_de_la_ligne(_, ok), OkV), aggregate_all(count, evenement_de_la_ligne(_, _), TotV),
    format(user_error, "test_lot2_detecteurs_impl : evenement(v(v_P_I), Lemme) : ~d, dont le mot est le verbe de ce lemme : ~d~n", [TotV, OkV]),
    assertion(TotV > 5000), assertion(OkV * 100 >= TotV * 99).

type_a_un_mot(N, L, Verdict) :-
    requetes_index:requete_compilee(N, L, _, requete(_, F), _, St, _, _), memberchk(St, [compilee, partielle, non_prise_en_charge]),
    fidelite:atomes_de_la_formule(F, As), member(type(v(V), T), As), atom(T), \+ sub_atom(T, _, _, _, ' '), \+ sub_atom(T, _, _, _, '-'),
    fidelite:position_de_variable(V, P, I),
    requetes_iconclass:lecture_corrigee(N, L, Ph), fidelite:jetons_de_la_lecture(Ph, Ts), memberchk(t(P, I, Fo, Le, _, _, _), Ts),
    fidelite:sans_casse_ni_accents(T, T1), fidelite:sans_casse_ni_accents(Fo, F1), fidelite:sans_casse_ni_accents(Le, L1),
    ( ( T1 == F1 ; T1 == L1 ) -> Verdict = ok ; Verdict = ko ).
evenement_de_la_ligne(_, Verdict) :-
    requetes_index:requete_compilee(N, L, _, requete(_, F), _, St, _, _), memberchk(St, [compilee, partielle, non_prise_en_charge]),
    fidelite:atomes_de_la_formule(F, As), member(evenement(v(V), Lemme), As), atom(Lemme), fidelite:position_de_variable(V, P, I),
    requetes_iconclass:lecture_corrigee(N, L, Ph), fidelite:jetons_de_la_lecture(Ph, Ts), memberchk(t(P, I, _, Le, Pos, _, _), Ts),
    ( Pos == 'VERB', Le == Lemme -> Verdict = ok ; Verdict = ko ).

% et, sur les lignes citées par la spécification, le mot attendu : « la mort du Pharaon » (e_1_2 : mort, e_1_4 : Pharaon), « Osée conspire… » (v_1_2 : conspire)
test(mots_attendus, [condition(base_disponible), setup(charger_la_base)]) :-
    mot_de('71E1135', fr, e_1_2, mort), mot_de('71E1135', fr, e_1_4, 'Pharaon'),
    mot_de('71K412', fr, v_1_2, conspire), mot_de('71K412', fr, e_1_5, 'Égypte'), mot_de('71K412', fr, e_1_8, 'Assyrie'),
    mot_de('73G47', fr, e_1_2, vainqueurs), mot_de('73G47', fr, e_1_8, harpes).
mot_de(N, L, V, Forme) :-
    fidelite:position_de_variable(V, P, I),
    requetes_iconclass:lecture_corrigee(N, L, Ph), fidelite:jetons_de_la_lecture(Ph, Ts),
    assertion(memberchk(t(P, I, Forme, _, _, _, _), Ts)),
    suffisante(N, L, F), fidelite:atomes_de_la_formule(F, As),
    assertion(( member(A, As), A =.. [_|Args], memberchk(v(V), Args) )).

:- end_tests(positions).

% P-8 : les détecteurs lisent la lecture que lit le compilateur (corrigée par analyse_corrigee), non la lecture brute
:- begin_tests(lecture_corrigee, [condition(base_disponible), setup(charger_la_base)]).

test(les_detecteurs_lisent_la_lecture_corrigee) :-
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, requete(_, _), _, St, _, _), memberchk(St, [compilee, partielle, non_prise_en_charge]),
                   libelles_lus:partie(N, L, 1, _, _, _, Brute), requetes_iconclass:lecture_corrigee(N, L, Corrigee), Brute \== Corrigee ), Diff),
    length(Diff, K), format(user_error, "test_lot2_detecteurs_impl : ~d lignes dont la lecture corrigée diffère de la lecture brute~n", [K]),
    assertion(K > 0),
    forall(member(N-L, Diff),
           (   requetes_iconclass:lecture_corrigee(N, L, Corrigee), fidelite:jetons_de_la_lecture(Corrigee, Ts),
               fidelite:lecture_de_la_ligne(N, L, Ts1), assertion(Ts1 == Ts) )).

:- end_tests(lecture_corrigee).

% P-9 : les atomes meme et contre/against sur une variable d'aspect (sans position) ne sont couverts ni par C16, C17 ni par C19 ; ils sont comptés
:- begin_tests(sans_position).

test(compte_par_genre_et_prefixe) :-
    F = et([meme(v(a1_e_1_2), v(a1_e_1_4)), meme(v(e_1_2), v(a2_e_1_3)), meme(v(e_1_2), v(e_1_4)), relation(v(a1_e_1_2), against, v(e_1_5)),
            relation(v(e_1_2), contre, v(a3_e_1_5)), relation(v(e_1_2), de, v(a1_e_1_5)), relation(v(e_1_2), contre, v(e_1_5)), type(v(a1_e_1_2), x)]),
    S = requete('X', F),
    Cs = [compilation('X', fr, scene, S, S, partielle, [], f), compilation('Y', fr, scene, aucune, aucune, invalide, [], f)],
    fidelite:atomes_sans_position(Cs, Comptes),
    assertion(Comptes == [contre-a1-1, contre-a3-1, meme-a1-1, meme-a2-1]).

:- end_tests(sans_position).

% ================================================================================================================================
% C15 : la négation d'un modificateur
% ================================================================================================================================

:- begin_tests(c15).

% « activités non agressives de Psammétique » : non (ADV) dépend d'« agressives » (lemme agressif), que Q_s exige (propriete)
lecture_non_agressif([T1, T2, T3]) :- j(1, activités, activité, 'NOUN', 0, root, T1), j(2, non, non, 'ADV', 3, advmod, T2), j(3, agressives, agressif, 'ADJ', 1, amod, T3).

test(positif_fr) :-
    lecture_non_agressif(Ts),
    As = [type(v(e_1_1), activité), propriete(v(e_1_1), agressif)],
    fidelite:negation_de_modificateur_sur(Ts, As, Rs),
    assertion(Rs == [negation_de_modificateur(agressif)]).

test(positif_par_type) :-
    j(1, amour, amour, 'NOUN', 0, root, T1), j(2, non, non, 'ADV', 3, advmod, T2), j(3, réciproque, réciproque, 'ADJ', 1, amod, T3),
    fidelite:negation_de_modificateur_sur([T1, T2, T3], [type(v(e_1_1), amour), type(v(e_1_3), réciproque)], Rs),
    assertion(Rs == [negation_de_modificateur(réciproque)]).

test(positif_en_not_part) :-
    j(1, a, a, 'DET', 3, det, T1), j(2, not, not, 'PART', 3, advmod, T2), j(3, aggressive, aggressive, 'ADJ', 4, amod, T3), j(4, activity, activity, 'NOUN', 0, root, T4),
    fidelite:negation_de_modificateur_sur([T1, T2, T3, T4], [type(v(e_1_4), activity), propriete(v(e_1_4), aggressive)], Rs),
    assertion(Rs == [negation_de_modificateur(aggressive)]).

test(negatif_la_tete_n_est_pas_exigee) :-         % la tête est un lemme que Q_s n'exige pas (par exemple parce qu'il a été écarté)
    lecture_non_agressif(Ts),
    fidelite:negation_de_modificateur_sur(Ts, [type(v(e_1_1), activité)], Rs),
    assertion(Rs == []).

test(negatif_pas_une_negation) :-                  % « non » étiqueté autrement que ADV ; « not » étiqueté autrement que PART
    j(1, activités, activité, 'NOUN', 0, root, T1), j(2, non, non, 'INTJ', 3, advmod, T2), j(3, agressives, agressif, 'ADJ', 1, amod, T3),
    As = [type(v(e_1_1), activité), propriete(v(e_1_1), agressif)],
    fidelite:negation_de_modificateur_sur([T1, T2, T3], As, Rs1), assertion(Rs1 == []),
    j(2, not, not, 'ADV', 3, advmod, T2b),
    fidelite:negation_de_modificateur_sur([T1, T2b, T3], As, Rs2), assertion(Rs2 == []).

test(negatif_lemme_exige_par_un_autre_atome) :-   % seuls type et propriete comptent comme « exigé positivement »
    lecture_non_agressif(Ts),
    fidelite:negation_de_modificateur_sur(Ts, [type(v(e_1_1), activité), evenement(v(e_1_1), agressif)], Rs),
    assertion(Rs == []).

:- end_tests(c15).

:- begin_tests(c15_reel, [condition(base_disponible), setup(charger_la_base)]).

test(psammetichus_5) :- raisons_reelles('98B(PSAMMETICHUS)5', fr, Rs), assertion(a_la_raison(Rs, negation_de_modificateur(agressif))).
test(les_cinq_autres_lignes_du_diagnostic) :-
    forall(member(N-Le, ['11I19'-biblique, '25D12'-précieux, '33C31'-réciproque, '44G89'-officiel, '49D62'-euclidien]),
           ( raisons_reelles(N, fr, Rs), assertion(a_la_raison(Rs, negation_de_modificateur(Le))) )).
test(le_non_qui_ne_nie_pas_une_exigence) :-       % 98B(PSAMMETICHUS) (le libellé sans « non ») : rien
    raisons_reelles('98B(PSAMMETICHUS)', fr, Rs), assertion(\+ ( member(R, Rs), R = negation_de_modificateur(_) )).

:- end_tests(c15_reel).

% ================================================================================================================================
% C16 : le génitif lu comme identité
% ================================================================================================================================

:- begin_tests(c16).

% « la mort du Pharaon » : meme(mort, Pharaon), « du » (DET) juste avant Pharaon
lecture_mort_du_pharaon([T1, T2, T3, T4]) :-
    j(1, la, le, 'DET', 2, det, T1), j(2, mort, mort, 'NOUN', 0, root, T2), j(3, du, du, 'DET', 4, det, T3), j(4, 'Pharaon', 'Pharaon', 'PROPN', 2, appos, T4).
test(positif_du_det) :-
    lecture_mort_du_pharaon(Ts),
    fidelite:genitif_lu_comme_identite_sur(Ts, [type(v(e_1_2), mort), nom(v(e_1_4), ['PHARAON']), meme(v(e_1_2), v(e_1_4))], Rs),
    assertion(Rs == [genitif_lu_comme_identite(e_1_2, e_1_4)]).

test(positif_en_of) :-
    j(1, death, death, 'NOUN', 0, root, T1), j(2, of, of, 'ADP', 4, case, T2), j(3, the, the, 'DET', 4, det, T3), j(4, 'Pharaoh', 'Pharaoh', 'PROPN', 1, nmod, T4),
    fidelite:genitif_lu_comme_identite_sur([T1, T2, T3, T4], [type(v(e_1_1), death), nom(v(e_1_4), ['PHARAOH']), meme(v(e_1_1), v(e_1_4))], Rs),
    assertion(Rs == [genitif_lu_comme_identite(e_1_1, e_1_4)]).

test(positif_adjectif_et_determinant_sautes) :-   % « le symbole des grands Ammonites » : le déterminant « le » et l'adjectif « grands » ne sont pas la préposition
    j(1, le, le, 'DET', 2, det, T1), j(2, symbole, symbole, 'NOUN', 0, root, T2), j(3, des, un, 'DET', 5, det, T3), j(4, grands, grand, 'ADJ', 5, amod, T4),
    j(5, 'Ammonites', 'Ammonites', 'PROPN', 2, nmod, T5),
    fidelite:genitif_lu_comme_identite_sur([T1, T2, T3, T4, T5], [type(v(e_1_2), symbole), nom(v(e_1_5), ['AMMONITES']), meme(v(e_1_2), v(e_1_5))], Rs),
    assertion(Rs == [genitif_lu_comme_identite(e_1_2, e_1_5)]).

test(positif_de_la) :-                             % « la mort de la reine » : « la » (DET autre que du, des) est sauté, « de » est la préposition
    j(1, mort, mort, 'NOUN', 0, root, T1), j(2, de, de, 'ADP', 4, case, T2), j(3, la, le, 'DET', 4, det, T3), j(4, reine, reine, 'NOUN', 1, nmod, T4),
    fidelite:genitif_lu_comme_identite_sur([T1, T2, T3, T4], [type(v(e_1_1), mort), type(v(e_1_4), reine), meme(v(e_1_1), v(e_1_4))], Rs),
    assertion(Rs == [genitif_lu_comme_identite(e_1_1, e_1_4)]).

test(negatif_apposition_sans_de) :-               % « le roi Latinus » : une vraie apposition
    j(1, le, le, 'DET', 2, det, T1), j(2, roi, roi, 'NOUN', 0, root, T2), j(3, 'Latinus', 'Latinus', 'PROPN', 2, appos, T3),
    fidelite:genitif_lu_comme_identite_sur([T1, T2, T3], [type(v(e_1_2), roi), nom(v(e_1_3), ['LATINUS']), meme(v(e_1_2), v(e_1_3))], Rs),
    assertion(Rs == []).

test(negatif_liste_appositive) :-                 % « la ville de Rome », « le mois de mai », « the city of Rome » : le « de » appositif
    forall(member(Tete-Autre, [ville-'Rome', mois-mai, île-'Crète', mont-'Sinaï', royaume-'Juda']),
           (   j(1, la, le, 'DET', 2, det, T1), j(2, Tete, Tete, 'NOUN', 0, root, T2), j(3, de, de, 'ADP', 4, case, T3), j(4, Autre, Autre, 'PROPN', 2, nmod, T4),
               fidelite:genitif_lu_comme_identite_sur([T1, T2, T3, T4], [type(v(e_1_2), Tete), nom(v(e_1_4), ['X']), meme(v(e_1_2), v(e_1_4))], Rs),
               assertion(Rs == []) )),
    j(1, city, city, 'NOUN', 0, root, E1), j(2, of, of, 'ADP', 3, case, E2), j(3, 'Rome', 'Rome', 'PROPN', 1, nmod, E3),
    fidelite:genitif_lu_comme_identite_sur([E1, E2, E3], [type(v(e_1_1), city), nom(v(e_1_3), ['ROME']), meme(v(e_1_1), v(e_1_3))], Rs2),
    assertion(Rs2 == []).

test(negatif_ponctuation_entre) :-                % « Psammétique, roi d'Égypte » : une virgule entre X et Y
    j(1, 'Psammétique', 'Psammétique', 'PROPN', 0, root, T1), j(2, ',', ',', 'PUNCT', 3, punct, T2), j(3, roi, roi, 'NOUN', 1, appos, T3),
    j(4, 'd\'', de, 'ADP', 5, case, T4), j(5, 'Égypte', 'Égypte', 'PROPN', 3, nmod, T5),
    fidelite:genitif_lu_comme_identite_sur([T1, T2, T3, T4, T5], [nom(v(e_1_1), ['PSAMMETICHUS']), type(v(e_1_3), roi), nom(v(e_1_5), ['EGYPTE']), meme(v(e_1_1), v(e_1_5))], Rs),
    assertion(Rs == []).

test(negatif_relation_ou_role_entre_x_et_y) :-
    lecture_mort_du_pharaon(Ts),
    Base = [type(v(e_1_2), mort), nom(v(e_1_4), ['PHARAON']), meme(v(e_1_2), v(e_1_4))],
    forall(member(Lien, [relation(v(e_1_2), de, v(e_1_4)), relation(v(e_1_4), de, v(e_1_2)), role(v(e_1_2), agent, v(e_1_4)), role(v(e_1_4), patient, v(e_1_2))]),
           (   fidelite:genitif_lu_comme_identite_sur(Ts, [Lien|Base], Rs), assertion(Rs == []) )).

test(negatif_pas_de_preposition_directe) :-       % le mot avant Y est un nom, non un génitif
    j(1, 'Éson', 'Éson', 'PROPN', 0, root, T1), j(2, roi, roi, 'NOUN', 1, appos, T2), j(3, 'Pélias', 'Pélias', 'PROPN', 2, appos, T3),
    fidelite:genitif_lu_comme_identite_sur([T1, T2, T3], [nom(v(e_1_1), ['ESON']), type(v(e_1_2), roi), nom(v(e_1_3), ['PELIAS']), meme(v(e_1_2), v(e_1_3))], Rs),
    assertion(Rs == []).

test(positif_meme_inverse_p3) :-                  % P-3 : X et Y sont pris dans l'ordre du libellé, quel que soit l'ordre des arguments de meme
    lecture_mort_du_pharaon(Ts),
    fidelite:genitif_lu_comme_identite_sur(Ts, [type(v(e_1_2), mort), nom(v(e_1_4), ['PHARAON']), meme(v(e_1_4), v(e_1_2))], Rs),
    assertion(Rs == [genitif_lu_comme_identite(e_1_2, e_1_4)]).

test(positif_meme_dans_une_alternative_p3) :-     % P-3 : les atomes sont pris au sens large, alternatives d'un ou comprises
    lecture_mort_du_pharaon(Ts),
    fidelite:atomes_de_la_formule(et([type(v(e_1_2), mort), ou([meme(v(e_1_2), v(e_1_4)), type(v(e_1_4), pharaon)])]), As),
    fidelite:genitif_lu_comme_identite_sur(Ts, As, Rs),
    assertion(Rs == [genitif_lu_comme_identite(e_1_2, e_1_4)]).

test(negatif_phrases_differentes) :-
    j(1, mort, mort, 'NOUN', 0, root, T1),
    T3b = t(2, 3, 'Pharaon', 'Pharaon', 'PROPN', 1, nmod), T2b = t(2, 2, du, du, 'DET', 3, det),
    fidelite:genitif_lu_comme_identite_sur([T1, T2b, T3b], [type(v(e_1_1), mort), nom(v(e_2_3), ['PHARAON']), meme(v(e_1_1), v(e_2_3))], Rs),
    assertion(Rs == []).

test(negatif_variable_sans_position) :-           % une variable d'aspect n'a pas de position : la condition n'est pas établie
    lecture_mort_du_pharaon(Ts),
    fidelite:genitif_lu_comme_identite_sur(Ts, [type(v(e_1_2), mort), nom(v(a1_e_1_4), ['PHARAON']), meme(v(e_1_2), v(a1_e_1_4))], Rs),
    assertion(Rs == []).

:- end_tests(c16).

:- begin_tests(c16_reel, [condition(base_disponible), setup(charger_la_base)]).

test(positifs_du_diagnostic) :-
    forall(member(N, ['71E1135', '71O93451', '94M6121']),           % « la mort du Pharaon », « …du temple », « Hercule libère Thésée des Enfers »
           ( raisons_reelles(N, fr, Rs), assertion(a_la_raison(Rs, genitif_lu_comme_identite(_, _))) )).
test(exclusions_lexicales) :-                                          % « l'ordre du Carmel », « souffrir au nom du Christ » : écartées par la liste appositive
    forall(member(N, ['11I62(ELIJAH)1', '11Q131']),
           ( raisons_reelles(N, fr, Rs), assertion(\+ ( member(R, Rs), R = genitif_lu_comme_identite(_, _) )) )).
test(pas_en_anglais_pour_un_genitif_en_s) :-
    raisons_reelles('71E1135', en, Rs), assertion(Rs == []).

:- end_tests(c16_reel).

% ================================================================================================================================
% C17 : la construction absolue lue comme apposition
% ================================================================================================================================

:- begin_tests(c17).

% « St Marc, une corde au cou » : meme(Marc, corde) ; « corde » suit une virgule (le déterminant « une » est sauté) ; « cou » dépend de « corde », introduit par « au »
lecture_marc_corde_au_cou([T1, T2, T3, T4, T5, T6, T7]) :-
    j(1, 'St', 'St', 'PROPN', 2, flat, T1), j(2, 'Marc', 'Marc', 'PROPN', 0, root, T2), j(3, ',', ',', 'PUNCT', 5, punct, T3), j(4, une, un, 'DET', 5, det, T4),
    j(5, corde, corde, 'NOUN', 2, appos, T5), j(6, au, au, 'ADP', 7, case, T6), j(7, cou, cou, 'NOUN', 5, nmod, T7).
test(positif_au_cou) :-
    lecture_marc_corde_au_cou(Ts),
    fidelite:absolue_lue_comme_apposition_sur(Ts, [nom(v(e_1_2), ['MARC']), type(v(e_1_5), corde), meme(v(e_1_2), v(e_1_5))], Rs),
    assertion(Rs == [absolue_lue_comme_apposition(e_1_2, e_1_5)]).

test(positif_meme_inverse_p10) :-                  % P-10 : meme est symétrique ; X, Y pris dans l'ordre du libellé (Y est celui qui suit la virgule)
    lecture_marc_corde_au_cou(Ts),
    fidelite:absolue_lue_comme_apposition_sur(Ts, [nom(v(e_1_2), ['MARC']), type(v(e_1_5), corde), meme(v(e_1_5), v(e_1_2))], Rs),
    assertion(Rs == [absolue_lue_comme_apposition(e_1_2, e_1_5)]).

test(meme_inverse_et_direct_donnent_la_meme_raison_p10) :-
    lecture_marc_corde_au_cou(Ts),
    As = [nom(v(e_1_2), ['MARC']), type(v(e_1_5), corde)],
    fidelite:absolue_lue_comme_apposition_sur(Ts, [meme(v(e_1_2), v(e_1_5))|As], R1),
    fidelite:absolue_lue_comme_apposition_sur(Ts, [meme(v(e_1_5), v(e_1_2))|As], R2),
    assertion(R1 == R2), assertion(R1 \== []).

test(positif_in_en) :-                              % « St Mark, a rope in the neck » : « in » et « neck » (lemme)
    j(1, 'Mark', 'Mark', 'PROPN', 0, root, T1), j(2, ',', ',', 'PUNCT', 4, punct, T2), j(3, a, a, 'DET', 4, det, T3), j(4, rope, rope, 'NOUN', 1, appos, T4),
    j(5, in, in, 'ADP', 7, case, T5), j(6, the, the, 'DET', 7, det, T6), j(7, necks, neck, 'NOUN', 4, nmod, T7),
    fidelite:absolue_lue_comme_apposition_sur([T1, T2, T3, T4, T5, T6, T7], [nom(v(e_1_1), ['MARK']), type(v(e_1_4), rope), meme(v(e_1_1), v(e_1_4))], Rs),
    assertion(Rs == [absolue_lue_comme_apposition(e_1_1, e_1_4)]).

test(negatif_sans_virgule) :-
    lecture_marc_corde_au_cou([T1, T2, _, T4, T5, T6, T7]),
    T3 = t(1, 3, 'avec', 'avec', 'ADP', 5, case),
    fidelite:absolue_lue_comme_apposition_sur([T1, T2, T3, T4, T5, T6, T7], [nom(v(e_1_2), ['MARC']), type(v(e_1_5), corde), meme(v(e_1_2), v(e_1_5))], Rs),
    assertion(Rs == []).

test(negatif_partie_du_corps_hors_liste) :-       % « the latter in the guise of » (92B421) : « in » mais « guise » n'est pas une partie du corps
    j(1, 'Marc', 'Marc', 'PROPN', 0, root, T1), j(2, ',', ',', 'PUNCT', 3, punct, T2), j(3, latter, latter, 'NOUN', 1, appos, T3),
    j(4, in, in, 'ADP', 6, case, T4), j(5, the, the, 'DET', 6, det, T5), j(6, guise, guise, 'NOUN', 3, nmod, T6),
    fidelite:absolue_lue_comme_apposition_sur([T1, T2, T3, T4, T5, T6], [nom(v(e_1_1), ['MARC']), type(v(e_1_3), latter), meme(v(e_1_1), v(e_1_3))], Rs),
    assertion(Rs == []).

test(negatif_autre_preposition) :-                % « corde sur le cou » : ni à, au, aux, ni in
    lecture_marc_corde_au_cou([T1, T2, T3, T4, T5, _, T7]),
    T6 = t(1, 6, sur, sur, 'ADP', 7, case),
    fidelite:absolue_lue_comme_apposition_sur([T1, T2, T3, T4, T5, T6, T7], [nom(v(e_1_2), ['MARC']), type(v(e_1_5), corde), meme(v(e_1_2), v(e_1_5))], Rs),
    assertion(Rs == []).

test(negatif_le_dependant_n_est_pas_celui_de_y) :-  % « cou » dépend d'un autre mot que Y
    lecture_marc_corde_au_cou([T1, T2, T3, T4, T5, T6, _]),
    T7 = t(1, 7, cou, cou, 'NOUN', 2, nmod),
    fidelite:absolue_lue_comme_apposition_sur([T1, T2, T3, T4, T5, T6, T7], [nom(v(e_1_2), ['MARC']), type(v(e_1_5), corde), meme(v(e_1_2), v(e_1_5))], Rs),
    assertion(Rs == []).

:- end_tests(c17).

:- begin_tests(c17_reel, [condition(base_disponible), setup(charger_la_base)]).

test(positifs_du_diagnostic) :-
    forall(member(N, ['73G47', '11H(MARK)61']),
           ( raisons_reelles(N, fr, Rs), assertion(a_la_raison(Rs, absolue_lue_comme_apposition(_, _))) )).
test(l_absolue_de_73G47_n_est_pas_un_genitif) :-   % la virgule entre « bête » et « harpes » exclut C16
    raisons_reelles('73G47', fr, Rs), assertion(\+ ( member(R, Rs), R = genitif_lu_comme_identite(_, _) )).
test(autre_absolue_non_retenue) :-                 % 11H(CHARLES BORROMEO)413 « la corde des pénitents au cou » : l'analyse rattache autrement, la condition ne la retient pas
    raisons_reelles('11H(CHARLES BORROMEO)413', fr, Rs), assertion(\+ ( member(R, Rs), R = absolue_lue_comme_apposition(_, _) )).
test(sans_liste_du_corps_ce_n_est_pas_retenu) :-   % 92B421 « the latter in the guise of »
    raisons_reelles('92B421', en, Rs), assertion(\+ ( member(R, Rs), R = absolue_lue_comme_apposition(_, _) )).

:- end_tests(c17_reel).

% ================================================================================================================================
% C18 : le repère temporel perdu
% ================================================================================================================================

:- begin_tests(c18).

lecture_apres_l_accouplement([T1, T2, T3]) :- j(1, après, après, 'ADP', 3, case, T1), j(2, l, le, 'DET', 3, det, T2), j(3, accouplement, accouplement, 'NOUN', 0, root, T3).
test(positif_fr) :-
    lecture_apres_l_accouplement(Ts),
    fidelite:repere_temporel_perdu_sur(fr, non, Ts, [type(v(e_1_3), accouplement)], Rs),
    assertion(Rs == [repere_temporel_perdu(après)]).

test(positif_fr_toutes_les_formes) :-
    forall(member(W, [après, avant, pendant, durant, lors, depuis, 'jusqu\'']),
           (   j(1, W, W, 'ADP', 2, case, T1), j(2, 'fête', 'fête', 'NOUN', 0, root, T2),
               fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2], [type(v(e_1_2), 'fête')], Rs),
               assertion(Rs == [repere_temporel_perdu(W)]) )).

test(positif_en) :-
    forall(member(W-Pos, [after-'ADP', during-'ADP', while-'SCONJ', since-'SCONJ', until-'SCONJ']),
           (   j(1, W, W, Pos, 3, mark, T1), j(2, the, the, 'DET', 3, det, T2), j(3, battle, battle, 'NOUN', 0, root, T3),
               fidelite:repere_temporel_perdu_sur(en, non, [T1, T2, T3], [type(v(e_1_3), battle)], Rs),
               assertion(Rs == [repere_temporel_perdu(W)]) )).

test(positif_before_si_avant_en_francais) :-      % 71F215 en : « before » temporel, le français dit « avant » (ADP)
    j(1, selected, select, 'VERB', 0, root, T1), j(2, before, before, 'ADP', 4, case, T2), j(3, the, the, 'DET', 4, det, T3), j(4, raid, raid, 'NOUN', 1, obl, T4),
    fidelite:repere_temporel_perdu_sur(en, oui, [T1, T2, T3, T4], [evenement(v(v_1_1), select), type(v(e_1_4), raid)], Rs),
    assertion(Rs == [repere_temporel_perdu(before)]).

test(negatif_before_spatial) :-                    % « witch before judges » : l'autre langue ne dit ni « avant » ni « après » en ADP
    j(1, witch, witch, 'NOUN', 0, root, T1), j(2, before, before, 'ADP', 3, case, T2), j(3, judges, judge, 'NOUN', 1, nmod, T3),
    fidelite:repere_temporel_perdu_sur(en, non, [T1, T2, T3], [type(v(e_1_1), witch), type(v(e_1_3), judge)], Rs),
    assertion(Rs == []).

test(negatif_la_relation_a_la_forme) :-            % la préposition a une relation de même forme : le repère n'est pas perdu
    lecture_apres_l_accouplement(Ts),
    fidelite:repere_temporel_perdu_sur(fr, non, Ts, [type(v(e_1_3), accouplement), type(v(e_1_9), x), relation(v(e_1_9), après, v(e_1_3))], Rs),
    assertion(Rs == []).

test(negatif_relation_au_lemme_p1) :-               % P-1 : « jusqu'à » : la forme « jusqu' » n'est pas une relation, mais son lemme « jusque » l'est
    j(1, 'jusqu\'', jusque, 'ADP', 3, case, T1), j(2, 'à', 'à', 'ADP', 3, case, T2), j(3, 'fin', 'fin', 'NOUN', 0, root, T3),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2, T3], [type(v(e_1_3), fin), relation(v(e_1_3), jusque, v(e_1_5))], Rs),
    assertion(Rs == []),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2, T3], [type(v(e_1_3), fin)], Rs2),
    assertion(Rs2 == [repere_temporel_perdu('jusqu\'')]).

test(positif_jusque_par_le_lemme_p5) :-            % P-5 : « jusque » (ADP, lemme jusque) est retenu s'il n'y a pas de relation jusque (98B(JASON)61 fr)
    j(1, jusque, jusque, 'ADP', 2, case, T1), j(2, 'là', 'là', 'ADV', 0, root, T2),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2], [evenement(v(v_1_2), aller)], Rs),
    assertion(Rs == [repere_temporel_perdu(jusque)]),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2], [evenement(v(v_1_2), aller), relation(v(v_1_2), jusque, v(e_1_5))], Rs2),
    assertion(Rs2 == []).

test(negatif_relation_sans_casse_ni_accents_p1) :-  % P-1 : casse et accents non comptés
    j(1, 'Après', 'après', 'ADP', 2, case, T1), j(2, fête, fête, 'NOUN', 0, root, T2),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2], [type(v(e_1_2), fête), relation(v(e_1_2), apres, v(e_1_5))], Rs),
    assertion(Rs == []).

test(negatif_adverbe_p2) :-                         % P-2 : une forme étiquetée ADV n'est pas retenue (même si l'oracle du diagnostic la retient)
    j(1, avant, avant, 'ADV', 2, advmod, T1), j(2, 'parti', partir, 'VERB', 0, root, T2),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2], [evenement(v(v_1_2), partir)], Rs),
    assertion(Rs == []).

test(negatif_pas_une_preposition) :-               % « avant » adverbe ou nom (« à l'avant » : NOUN) n'est pas une préposition
    j(1, 'à', 'à', 'ADP', 3, case, T1), j(2, l, le, 'DET', 3, det, T2), j(3, avant, avant, 'NOUN', 0, root, T3),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2, T3], [type(v(e_1_3), avant)], Rs1), assertion(Rs1 == []),
    j(1, avant, avant, 'ADV', 2, advmod, U1), j(2, 'parti', 'partir', 'VERB', 0, root, U2),
    fidelite:repere_temporel_perdu_sur(fr, non, [U1, U2], [evenement(v(v_1_2), partir)], Rs2), assertion(Rs2 == []).

test(negatif_une_forme_d_une_autre_langue) :-      % « after » en français ou « après » en anglais ne sont pas des repères de la langue de la ligne
    j(1, after, after, 'ADP', 2, case, T1), j(2, 'fête', 'fête', 'NOUN', 0, root, T2),
    fidelite:repere_temporel_perdu_sur(fr, non, [T1, T2], [type(v(e_1_2), 'fête')], Rs), assertion(Rs == []).

test(before_n_est_pas_retenu_en_francais) :-       % « before » n'est retenu qu'en anglais
    j(1, before, before, 'ADP', 2, case, T1), j(2, 'fête', 'fête', 'NOUN', 0, root, T2),
    fidelite:repere_temporel_perdu_sur(fr, oui, [T1, T2], [type(v(e_1_2), 'fête')], Rs), assertion(Rs == []).

:- end_tests(c18).

:- begin_tests(c18_reel, [condition(base_disponible), setup(charger_la_base)]).

test(positifs_du_diagnostic) :-
    forall(member(N-L-W, ['31A5459'-fr-après, '33C43'-fr-après, '33C43'-en-after, '43C76'-fr-avant, '45B8'-en-after, '45I'-fr-après, '45I'-en-after,
                          '47F'-fr-avant, '47F'-en-before, '47F'-en-after, '71F215'-en-before]),
           ( raisons_reelles(N, L, Rs), assertion(a_la_raison(Rs, repere_temporel_perdu(W))) )).
test(jusqua_est_represente_p1) :-                   % 73B95 fr et 73D7 fr : « jusqu'à », relation(_, jusque, _) : le repère est écrit
    forall(member(N, ['73B95', '73D7']), ( raisons_reelles(N, fr, Rs), assertion(\+ ( member(R, Rs), R = repere_temporel_perdu(_) )) )).
test(before_spatial_non_retenu) :-                  % 13B631 « witch before judges », 44B1322 « kneeling before a ruler »
    forall(member(N, ['13B631', '44B1322']),
           ( raisons_reelles(N, en, Rs), assertion(\+ ( member(R, Rs), R = repere_temporel_perdu(_) )) )).

:- end_tests(c18_reel).

% ================================================================================================================================
% C19 : l'adversaire mal rattaché
% ================================================================================================================================

:- begin_tests(c19).

% « la guerre des Aloïdes contre les dieux » : relation(Aloïdes, contre, dieux) ; Aloïdes est le complément de « guerre » par « des », sans type ; la guerre n'est pas liée aux dieux
lecture_guerre_aloides([T1, T2, T3, T4, T5, T6]) :-
    j(1, la, le, 'DET', 2, det, T1), j(2, guerre, guerre, 'NOUN', 0, root, T2), j(3, des, un, 'DET', 4, det, T3), j(4, 'Aloïdes', 'Aloïdes', 'PROPN', 2, nmod, T4),
    j(5, contre, contre, 'ADP', 6, case, T5), j(6, dieux, dieu, 'NOUN', 4, nmod, T6).
base_guerre([type(v(e_1_2), guerre), nom(v(e_1_4), ['ALOIDES']), type(v(e_1_6), dieu), relation(v(e_1_2), des, v(e_1_4)), relation(v(e_1_4), contre, v(e_1_6))]).

test(positif_genitif) :-
    lecture_guerre_aloides(Ts), base_guerre(As),
    fidelite:adversaire_mal_rattache_sur(Ts, As, Rs),
    assertion(Rs == [adversaire_mal_rattache(e_1_4, e_1_6)]).

test(positif_role_d_un_evenement) :-               % 71K412 : role(conspirer, instrument, Égypte), relation(Égypte, contre, Assyrie)
    j(1, 'Osée', 'Osée', 'PROPN', 2, nsubj, T1), j(2, conspire, conspirer, 'VERB', 0, root, T2), j(3, avec, avec, 'ADP', 5, case, T3), j(4, l, le, 'DET', 5, det, T4),
    j(5, 'Égypte', 'Égypte', 'PROPN', 2, obl, T5), j(6, contre, contre, 'ADP', 8, case, T6), j(7, l, le, 'DET', 8, det, T7), j(8, 'Assyrie', 'Assyrie', 'PROPN', 5, nmod, T8),
    As = [nom(v(e_1_1), ['OSEE']), nom(v(e_1_5), ['EGYPTE']), nom(v(e_1_8), ['ASSYRIE']), evenement(v(v_1_2), conspirer), role(v(v_1_2), agent, v(e_1_1)),
          role(v(v_1_2), instrument, v(e_1_5)), relation(v(e_1_5), contre, v(e_1_8))],
    fidelite:adversaire_mal_rattache_sur([T1, T2, T3, T4, T5, T6, T7, T8], As, Rs),
    assertion(Rs == [adversaire_mal_rattache(e_1_5, e_1_8)]).

test(negatif_genitif_saxon_la_tete_suit_son_complement) :-   % « the Aloeids' battle against the gods » : génitif en 's, mais H (battle) suit X (Aloeids)
    j(1, 'Aloeids', 'Aloeids', 'PROPN', 3, nmod, T1), j(2, '\'s', '\'s', 'PART', 1, case, T2), j(3, battle, battle, 'NOUN', 0, root, T3),
    j(4, against, against, 'ADP', 6, case, T4), j(5, the, the, 'DET', 6, det, T5), j(6, gods, god, 'NOUN', 1, nmod, T6),
    As = [type(v(e_1_3), battle), nom(v(e_1_1), ['ALOEIDS']), type(v(e_1_6), god), relation(v(e_1_3), '\'s', v(e_1_1)), relation(v(e_1_1), against, v(e_1_6))],
    fidelite:adversaire_mal_rattache_sur([T1, T2, T3, T4, T5, T6], As, Rs),
    assertion(Rs == []).

test(negatif_x_a_un_type) :-                       % 71F215 « raid against the Midianites » : le complément a un type, c'est le raid lui-même qui est contre
    lecture_guerre_aloides(Ts), base_guerre(As0),
    fidelite:adversaire_mal_rattache_sur(Ts, [type(v(e_1_4), aloide)|As0], Rs),
    assertion(Rs == []).

test(negatif_x_est_un_evenement) :-
    lecture_guerre_aloides(Ts), base_guerre(As),
    fidelite:adversaire_mal_rattache_sur(Ts, [evenement(v(e_1_4), combattre)|As], Rs),
    assertion(Rs == []).

test(negatif_la_tete_est_liee_a_l_adversaire) :-   % la guerre est déjà reliée aux dieux : l'adversaire est bien rattaché
    lecture_guerre_aloides(Ts), base_guerre(As),
    forall(member(Lien, [relation(v(e_1_2), contre, v(e_1_6)), role(v(e_1_2), adversaire, v(e_1_6))]),
           (   fidelite:adversaire_mal_rattache_sur(Ts, [Lien|As], Rs), assertion(Rs == []) )).

test(negatif_x_n_est_le_complement_de_personne) :- % relation(X, contre, Y) sans génitif ni rôle sur X
    lecture_guerre_aloides(Ts),
    fidelite:adversaire_mal_rattache_sur(Ts, [type(v(e_1_2), guerre), nom(v(e_1_4), ['ALOIDES']), type(v(e_1_6), dieu), relation(v(e_1_4), contre, v(e_1_6))], Rs),
    assertion(Rs == []).

test(negatif_une_autre_preposition) :-
    lecture_guerre_aloides(Ts),
    fidelite:adversaire_mal_rattache_sur(Ts, [type(v(e_1_2), guerre), nom(v(e_1_4), ['ALOIDES']), type(v(e_1_6), dieu), relation(v(e_1_2), des, v(e_1_4)),
                                              relation(v(e_1_4), avec, v(e_1_6))], Rs),
    assertion(Rs == []).

:- end_tests(c19).

:- begin_tests(c19_reel, [condition(base_disponible), setup(charger_la_base)]).

test(les_cinq_lignes_du_diagnostic) :-
    forall(member(N-L, ['71E3262'-en, '71K412'-fr, '71Z21'-en, '71Z25'-en, '91C41'-en]),
           ( raisons_reelles(N, L, Rs), assertion(a_la_raison(Rs, adversaire_mal_rattache(_, _))) )).
test(f215_n_est_pas_retenue) :-                  % X (les Madianites) a un type : la clause « X n'a ni type ni evenement » l'écarte
    raisons_reelles('71F215', en, Rs), assertion(\+ ( member(R, Rs), R = adversaire_mal_rattache(_, _) )).
test(e3361_n_est_pas_retenue) :-                 % la variante large l'aurait bloquée à tort
    raisons_reelles('71E3361', en, Rs), assertion(\+ ( member(R, Rs), R = adversaire_mal_rattache(_, _) )).
test(les_deux_pertes_probables_laissees_passer) :- % 34C4 et 94B162 : la condition étroite ne les retient pas (DIAGNOSTIC § 3, C)
    forall(member(N, ['34C4', '94B162']),
           ( raisons_reelles(N, en, Rs), assertion(\+ ( member(R, Rs), R = adversaire_mal_rattache(_, _) )) )).

:- end_tests(c19_reel).

% ================================================================================================================================
% Le mécanisme : corriger_lot2/2
% ================================================================================================================================

% sur une lecture écrite à la main (sans base : libelles_lus:partie/7 est alors dynamique)
:- if(\+ getenv('OEDIPAMAAS_BASE', _)).

:- begin_tests(mecanisme_synthetique).

prepare :-
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)),
    assertz(libelles_lus:partie('T1', fr, 1, propre, 'la mort du Pharaon', [],
                                [phrase([mot(1, la, le, 'DET', [], 2, det, 0, 2), mot(2, mort, mort, 'NOUN', [], 0, root, 3, 7),
                                         mot(3, du, du, 'DET', [], 4, det, 8, 10), mot(4, 'Pharaon', 'Pharaon', 'PROPN', [], 2, appos, 11, 18)])])),
    assertz(libelles_lus:partie('T2', fr, 1, propre, 'la mort', [],
                                [phrase([mot(1, la, le, 'DET', [], 2, det, 0, 2), mot(2, mort, mort, 'NOUN', [], 0, root, 3, 7)])])).
q1(requete('T1', et([type(v(e_1_2), mort), nom(v(e_1_4), ['PHARAON']), meme(v(e_1_2), v(e_1_4))]))).
q2(requete('T2', type(v(e_1_2), mort))).

test(compilee_devient_partielle, [setup(prepare)]) :-
    q1(Q), C0 = compilation('T1', fr, scene, Q, requete('T1', type(v(e_1_2), mort)), compilee, [recuperee(l11_verbe_seul)], scene/1/[[meme, nom, type]]),
    fidelite:corriger_lot2([C0], [C]),
    assertion(C = compilation('T1', fr, scene, Q, requete('T1', type(v(e_1_2), mort)), partielle, [genitif_lu_comme_identite(e_1_2, e_1_4)], scene/1/[[meme, nom, type]])).

test(partielle_recoit_la_raison_sans_changer_de_statut, [setup(prepare)]) :-
    q1(Q), C0 = compilation('T1', fr, scene, Q, aucune, partielle, [non_couvert(x)], f),
    fidelite:corriger_lot2([C0], [C]),
    assertion(C = compilation('T1', fr, scene, Q, aucune, partielle, [non_couvert(x), genitif_lu_comme_identite(e_1_2, e_1_4)], f)).

test(ligne_sans_raison_inchangee, [setup(prepare)]) :-
    q2(Q), C0 = compilation('T2', fr, scene, Q, aucune, compilee, [], f),
    fidelite:corriger_lot2([C0], [C]), assertion(C == C0).

test(sans_suffisante_rendue_telle_quelle, [setup(prepare)]) :-
    C1 = compilation('T1', fr, rubrique, aucune, aucune, non_prise_en_charge, [type(rubrique)], rubrique-aucune),
    C2 = compilation('T1', fr, inconnu, aucune, aucune, invalide, [echec], aucune),
    fidelite:corriger_lot2([C1, C2], Cs), assertion(Cs == [C1, C2]).

test(non_prise_en_charge_avec_requete_recoit_la_raison_sans_changer_de_statut, [setup(prepare)]) :-   % P-7 : jamais non_prise_en_charge -> partielle
    q1(Q), C0 = compilation('T1', fr, scene, Q, Q, non_prise_en_charge, [construction_negative(x)], f),
    fidelite:corriger_lot2([C0], [C]),
    assertion(C == compilation('T1', fr, scene, Q, Q, non_prise_en_charge, [construction_negative(x), genitif_lu_comme_identite(e_1_2, e_1_4)], f)).

test(non_prise_en_charge_avec_requete_sans_perte_inchangee, [setup(prepare)]) :-
    q2(Q), C0 = compilation('T2', fr, scene, Q, Q, non_prise_en_charge, [construction_negative(x)], f),
    fidelite:corriger_lot2([C0], [C]), assertion(C == C0).

test(invalide_avec_requete_rendue_telle_quelle, [setup(prepare)]) :-
    q1(Q), C0 = compilation('T1', fr, scene, Q, Q, invalide, [mal_formee([x])], f),
    fidelite:corriger_lot2([C0], [C]), assertion(C == C0).

% les deux branches de detecter_lot2/6 que la lecture absente ne montre pas : un détecteur qui échoue, un détecteur qui lève
user:echoue(_, _, _, _) :- fail.
user:leve(_, _, _, _) :- throw(error(essai, _)).
test(detecteur_en_echec_est_une_raison) :-
    fidelite:detecter_lot2(c15, user:echoue, 'T1', fr, x, Rs), assertion(Rs == [detecteur_en_echec(c15)]).
test(detecteur_en_erreur_est_une_raison) :-
    fidelite:detecter_lot2(c16, user:leve, 'T1', fr, x, Rs), assertion(Rs = [detecteur_en_erreur(c16, error(essai, _))]).

test(la_raison_deja_presente_n_est_pas_dupliquee, [setup(prepare)]) :-
    q1(Q), C0 = compilation('T1', fr, scene, Q, aucune, partielle, [genitif_lu_comme_identite(e_1_2, e_1_4)], f),
    fidelite:corriger_lot2([C0], [C]), assertion(C == C0).

test(une_lecture_absente_est_une_erreur_visible, [setup(prepare)]) :-
    q1(Q0), Q0 = requete(_, F), C0 = compilation('ABSENTE', fr, scene, requete('ABSENTE', F), aucune, compilee, [], f),
    fidelite:corriger_lot2([C0], [C]),
    assertion(C = compilation(_, _, _, _, _, partielle, [detecteur_en_erreur(c15, _)|_], _)).     % jamais un repli silencieux : la ligne est partielle et dit pourquoi

test(determinisme, [setup(prepare)]) :-
    q1(Q), Q = requete(_, F),
    call_cleanup(fidelite:raisons_lot2('T1', fr, F, Rs), Det = vrai), assertion(Det == vrai), assertion(Rs == [genitif_lu_comme_identite(e_1_2, e_1_4)]).

:- end_tests(mecanisme_synthetique).

:- endif.

% sur des lignes réelles
:- begin_tests(mecanisme_reel, [condition(base_disponible), setup(charger_la_base)]).

ligne_a_partir_de_l_index(N, L, St, Rs0, C) :-
    requetes_index:requete_compilee(N, L, T, S, Ne, _, _, Fa), !, C = compilation(N, L, T, S, Ne, St, Rs0, Fa).

test(compilee_devient_partielle_71E1135) :-
    ligne_a_partir_de_l_index('71E1135', fr, compilee, [recuperee(l11_verbe_seul)], C0),
    fidelite:corriger_lot2([C0], [C]),
    C0 = compilation(N, L, T, S, Ne, _, _, Fa),
    assertion(C = compilation(N, L, T, S, Ne, partielle, [genitif_lu_comme_identite(_, _)], Fa)).         % Q_s, Q_n, type, famille inchangés ; la note recuperee retirée

test(partielle_reste_partielle_et_recoit_la_raison) :-
    ligne_a_partir_de_l_index('71E1135', fr, partielle, [non_couvert(x)], C0),
    fidelite:corriger_lot2([C0], [C]),
    assertion(C = compilation(_, _, _, _, _, partielle, [non_couvert(x), genitif_lu_comme_identite(_, _)], _)).

test(aucune_ligne_ne_devient_compilee) :-
    forall(member(N-L, ['71E1135'-fr, '73G47'-fr, '71F215'-en, '91C41'-en, '47F'-en, '98B(PSAMMETICHUS)5'-fr, '11A2'-en]),
           (   forall(member(St, [compilee, partielle]),
                      (   ligne_a_partir_de_l_index(N, L, St, [], C0), fidelite:corriger_lot2([C0], [C]),
                          arg(6, C, St1), arg(7, C, Rs1),
                          (   St == partielle -> assertion(St1 == partielle)
                          ;   % une compilee reste compilee SI ET SEULEMENT SI aucune raison du lot 2 n'est ajoutée ; sinon elle devient partielle
                              ( member(R, Rs1), user:fidelite_lot2(R) -> assertion(St1 == partielle) ; assertion(St1 == compilee) )
                          ) )) )).

test(une_ligne_sans_perte_reste_compilee) :-
    ligne_a_partir_de_l_index('11A2', en, compilee, [], C0), fidelite:corriger_lot2([C0], [C]), assertion(C == C0).

test(determinisme_sur_les_lignes_reelles) :-
    forall(member(N-L, ['71E1135'-fr, '73G47'-fr, '71F215'-en, '91C41'-en, '98B(PSAMMETICHUS)5'-fr]),
           (   suffisante(N, L, F), call_cleanup(fidelite:raisons_lot2(N, L, F, _), Det = vrai), assertion(Det == vrai) )).

:- end_tests(mecanisme_reel).

% compiler_avec_voisins/3 (L11s, C8, C9, C14, puis le lot 2) et compiler/3 seul, sur la base réelle
:- dynamic base_complete/0.
charger_la_base_complete :-
    (   base_complete -> true
    ;   charger_la_base, getenv('OEDIPAMAAS_BASE', Base),
        charger_fichier(Base, definitions_index),
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        fidelite:charger_registre_de_la_base(Base),
        assertz(base_complete)
    ).

:- begin_tests(compiler_avec_voisins, [condition(base_disponible), setup(charger_la_base_complete)]).

test(e1135_fr_devient_partielle_avec_la_raison_sans_changer_la_requete) :-
    requetes_iconclass:compiler_avec_voisins('71E1135', fr, compilation(_, _, T, S, Ne, St, Rs, Fa)),
    assertion(St == partielle), assertion(memberchk(genitif_lu_comme_identite(_, _), Rs)),
    requetes_index:requete_compilee('71E1135', fr, T0, S0, Ne0, _, _, Fa0), !,
    assertion((T, S, Ne, Fa) == (T0, S0, Ne0, Fa0)).

test(e1135_en_reste_compilee) :-
    requetes_iconclass:compiler_avec_voisins('71E1135', en, compilation(_, _, _, _, _, St, Rs, _)),
    % lot 3 suite : « death of Pharaoh » (en) porte genitif_de_nom_d_action/2 (C22, SPEC_LOT3_DETECTEURS.md § 7 : « death » est un nom d'action et « of » est dans {de, of, 's}) :
    % la ligne est partielle par la SUITE, non par le lot 2. Le lot 2 la laisse compilee : aucune raison du lot 2 ; sans raison bloquante de la suite le statut reste compilee, avec
    % une raison bloquante de la suite il est partielle (une note de fusion ne change jamais le statut).
    assertion(\+ ( member(R, Rs), user:fidelite_lot2(R) )),
    (   member(R1, Rs), raison_bloquante_de_la_suite(R1) -> assertion(St == partielle) ; assertion(St == compilee) ),
    assertion(memberchk(genitif_de_nom_d_action(_, _), Rs)).

test(compiler_seul_n_applique_pas_le_lot_2) :-          % comme C8, C9 et C14 : la décision se prend dans compiler_avec_voisins/3 et compiler_tout.pl
    requetes_iconclass:compiler('71E1135', fr, compilation(_, _, _, _, _, St, Rs, _)),
    assertion(St == compilee), assertion(\+ ( member(R, Rs), user:fidelite_lot2(R) )).

test(g47_fr_partielle_par_la_construction_absolue) :-
    requetes_iconclass:compiler_avec_voisins('73G47', fr, compilation(_, _, _, _, _, St, Rs, _)),
    assertion(St == partielle), assertion(memberchk(absolue_lue_comme_apposition(_, _), Rs)).

user:fidelite_lot2(R) :- functor(R, F, _), memberchk(F, [negation_de_modificateur, genitif_lu_comme_identite, absolue_lue_comme_apposition, repere_temporel_perdu, adversaire_mal_rattache]).

:- end_tests(compiler_avec_voisins).

% ================================================================================================================================
% L'index d'avant (sans le lot 2) contre l'index de la base (avec le lot 2)
% ================================================================================================================================

index_avant_lot2(P) :- getenv('OEDIPAMAAS_INDEX_AVANT_LOT2', P0), P0 \== '', P = P0.
index_apres_lot2(P) :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', P).
comparaison_disponible :- index_avant_lot2(A), exists_file(A), index_apres_lot2(P), exists_file(P).

:- if(\+ ( getenv('OEDIPAMAAS_INDEX_AVANT_LOT2', _) )).
:- initialization(format(user_error, "test_lot2_detecteurs_impl : OEDIPAMAAS_INDEX_AVANT_LOT2 (requetes_index.pl produit avant le lot) absente : le groupe index_avant est SAUTÉ~n", [])).
:- endif.

lire_index(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Lignes), close(S)).
lire_termes(S, Ls) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ls = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> Ls = [lig(N, L, Ty, Su, Ne, St, Rs, Fa)|Ls1], lire_termes(S, Ls1)
    ;   lire_termes(S, Ls)
    ).

lot2_raison(R) :- functor(R, F, _), memberchk(F, [negation_de_modificateur, genitif_lu_comme_identite, absolue_lue_comme_apposition, repere_temporel_perdu, adversaire_mal_rattache]).
detecteur_de(negation_de_modificateur(_), c15).
detecteur_de(genitif_lu_comme_identite(_, _), c16).
detecteur_de(absolue_lue_comme_apposition(_, _), c17).
detecteur_de(repere_temporel_perdu(_), c18).
detecteur_de(adversaire_mal_rattache(_, _), c19).

en_parallele([A|As], [B|Bs], P) :- ( P = A-B ; en_parallele(As, Bs, P) ).

% lot 3 : le verdict d'une ligne (défini ci-dessous, hors du groupe index_avant, pour être testé sans base ni index) : cas positifs et négatifs de l'isolation du lot 3
:- begin_tests(verdict_isolation_lot3).
% positif : une compilee qui devient partielle avec la seule raison du lot 3 est une transition du lot 3 ; avec une raison du lot 2 en plus, une transition du lot 2
test(compilee_vers_partielle_par_le_lot3_seul) :-
    verdict(k-en, f, k-en, f, compilee, [], partielle, [relation_generalisee(in, lieu)], V), assertion(V == compilee_vers_partielle_lot3).
test(compilee_vers_partielle_par_le_lot2_et_le_lot3) :-
    verdict(k-en, f, k-en, f, compilee, [], partielle, [negation_de_modificateur(x), relation_generalisee(with, instrument)], V), assertion(V == compilee_vers_partielle).
test(partielle_qui_recoit_la_raison_du_lot3_est_inchangee) :-
    verdict(k-en, f, k-en, f, partielle, [a], partielle, [a, relation_generalisee(in, lieu)], V), assertion(V == inchangee(partielle)).
% négatif : rien n'est relâché pour le lot 2
test(compilee_vers_partielle_sans_aucune_raison_reste_interdit) :-
    verdict(k-en, f, k-en, f, compilee, [], partielle, [], V), assertion(V == interdit(statut_change_sans_raison(k-en))).
test(raison_etrangere_reste_interdite) :-
    verdict(k-en, f, k-en, f, compilee, [], partielle, [foo(x)], V), assertion(V == interdit(raison_etrangere(k-en))).
test(raison_du_lot3_mal_formee_reste_etrangere) :-
    verdict(k-en, f, k-en, f, partielle, [a], partielle, [a, relation_generalisee(in, temps)], V), assertion(V == interdit(raison_etrangere(k-en))).
test(raison_du_lot3_sur_une_compilee_est_interdite) :-
    verdict(k-en, f, k-en, f, compilee, [], compilee, [relation_generalisee(in, lieu)], V), assertion(V == interdit(raison_du_lot3_sur_compilee(k-en))).
test(partielle_vers_compilee_reste_interdite) :-
    verdict(k-en, f, k-en, f, partielle, [a], compilee, [a], V), assertion(V == interdit(partielle_vers(compilee, k-en))).
% cas limite : les deux lignes du § 3 du lot 3 (Q_s changée), et elles seules
test(gerondif_73C72216_en_du_lot3) :-
    verdict('73C72216'-en, t-a-b-c, '73C72216'-en, t-d-e-g, partielle, [gerondif_reecrit(preaching, preach)], partielle, [gerondif_non_reecrit(perte([in])), non_lie([v(e_1_2)])], V),
    assertion(V == gerondif_lot3('73C72216'-en)).
test(autre_ligne_dont_la_q_s_change_reste_interdite) :-
    verdict(x-en, t-a-b-c, x-en, t-d-e-g, partielle, [gerondif_reecrit(a, b)], partielle, [gerondif_non_reecrit(perte([in]))], V), assertion(V == interdit(i1(x-en))).
test(les_deux_lignes_du_lot3_avec_une_autre_preposition_restent_interdites) :-
    verdict('43C734'-en, t-a-b-c, '43C734'-en, t-d-e-g, partielle, [gerondif_reecrit(a, b)], partielle, [gerondif_non_reecrit(perte([near]))], V), assertion(V == interdit(i1('43C734'-en))).
:- end_tests(verdict_isolation_lot3).

% lot 3 suite : l'isolation de l'effet de la suite (C22, C23, L3-14, fusion M1) : positifs, négatifs, cas limites ; rien n'est relâché pour le lot 2
:- begin_tests(verdict_isolation_suite).
% positif : une compilee que la seule suite fait passer en partielle est, pour le lot 2, inchangée (et le compte le dit : suite(...))
test(compilee_vers_partielle_par_c22_seule) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [genitif_de_nom_d_action(e_1_2, e_1_1)], V), assertion(V == suite(inchangee(compilee))).
test(compilee_vers_partielle_par_identite_hors_domaine_et_renforcement) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [identite_hors_domaine(e_1_1, e_1_3), renforcement_non_inscrit(variantes_virgule)], V), assertion(V == suite(inchangee(compilee))).
test(la_fusion_avec_note_restitue_q_s_et_la_famille) :-
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), meme(v(a), v(b))])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], compilee, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == suite(inchangee(compilee))).
test(partielle_qui_recoit_une_raison_de_la_suite_est_inchangee) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [a], partielle, [a, suffisante_insatisfiable(e_1_1, e_1_2)], V), assertion(V == suite(inchangee(partielle))).
test(la_raison_du_lot_2_en_plus_de_la_suite_reste_une_transition_du_lot_2) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [negation_de_modificateur(x), genitif_de_nom_d_action(e_1_2, e_1_1)], V), assertion(V == suite(compilee_vers_partielle)).
% négatif : aucune transition interdite n'est relâchée
test(compilee_vers_partielle_sans_aucune_raison_reste_interdite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [], V), assertion(V == interdit(statut_change_sans_raison(k-fr))).
test(compilee_vers_partielle_avec_seulement_une_note_de_fusion_reste_interdite) :-       % une note ne change jamais le statut : elle n'explique pas la perte de compilee
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), meme(v(a), v(b))])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], partielle, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == interdit(statut_change_sans_raison(k-fr))).
test(raison_etrangere_reste_interdite_meme_avec_une_raison_de_la_suite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [foo(x), genitif_de_nom_d_action(e_1_2, e_1_1)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(raison_de_la_suite_mal_formee_est_etrangere) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [genitif_de_nom_d_action(e_1_2)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(erreur_d_un_detecteur_hors_de_la_suite_reste_etrangere) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [detecteur_en_erreur(c20, x)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(partielle_vers_compilee_reste_interdite_malgre_la_suite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [a], compilee, [a, identite_hors_domaine(e_1_1, e_1_2)], V), assertion(V == interdit(partielle_vers(compilee, k-fr))).
test(q_s_changee_sans_note_reste_interdite) :-
    verdict(k-fr, t-q0-n-f, k-fr, t-q1-n-f, compilee, [], compilee, [], V), assertion(V == interdit(i1(k-fr))).
test(q_n_changee_avec_une_note_est_une_fusion_incoherente) :-
    verdict(k-fr, t-q0-n0-f0, k-fr, t-q1-n1-f1, compilee, [], compilee, [apposition_fusionnee(e_1_1, e_1_2, [])], V), assertion(V == interdit(fusion_incoherente(k-fr))).
test(la_fusion_qui_perd_une_variable_autre_que_le_r_de_la_note_est_incoherente) :-
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), nom(v(c), [y])])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], compilee, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == interdit(fusion_incoherente(k-fr))).
% cas limite : la fusion qui ne perd que le R de la note est cohérente
test(la_fusion_qui_ne_perd_que_le_r_de_la_note_est_coherente) :-
    Q0 = requete(r, et([type(v(a), t), nom(v(b), [x]), meme(v(a), v(b))])), Q1 = requete(r, et([type(v(a), t), nom(v(a), [x])])),
    verdict(k-fr, t-Q0-n-f0, k-fr, t-Q1-n-f1, compilee, [], compilee, [apposition_fusionnee(a, b, [nom(v(b), [x])])], V), assertion(V == suite(inchangee(compilee))).
test(une_raison_de_la_suite_deja_presente_avant_n_est_pas_un_effet_de_la_suite) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, partielle, [suffisante_insatisfiable(e_1_1, e_1_2)], partielle, [suffisante_insatisfiable(e_1_1, e_1_2)], V), assertion(V == inchangee(partielle)).
% lot 3 suite v4.2 : D5, C9 quotient et L-16 (SPEC_LOT3_DETECTEURS.md § 2 amendé le 17/12 ; SPEC_FUSION_M1.md v4.2 §§ 2.10 et 4.4)
test(d5_preposition_introuvable_est_une_raison_du_lot_3_la_compilee_devient_partielle) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [preposition_introuvable(lieu)], V), assertion(V == compilee_vers_partielle_lot3).
test(d5_preposition_introuvable_mal_formee_est_etrangere) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [preposition_introuvable(temps)], V), assertion(V == interdit(raison_etrangere(k-fr))).
test(c9_quotient_est_un_effet_de_la_suite_la_compilee_redevient_compilee_pour_le_lot_2) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [divergence_des_langues_apres_fusion], V), assertion(V == suite(inchangee(compilee))).
test(c9_quotient_sans_raison_de_la_suite_reste_interdite_si_une_raison_etrangere_l_accompagne) :-
    verdict(k-fr, t-q-n-f, k-fr, t-q-n-f, compilee, [], partielle, [divergence_des_langues_apres_fusion, foo(x)], V), assertion(V == interdit(raison_etrangere(k-fr))).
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

% une ligne : clé, I1 (type, Q_s, Q_n, famille), jamais partielle -> compilee, les raisons d'avant intactes et en tête (hors la note recuperee(_), retirée d'une ligne qui
% devient partielle), seules des raisons C15 à C19 ajoutées
%
% lot 3 : (SPEC_LOT3_DETECTEURS.md §§ 1 à 4) quand l'index « après » est celui du lot 3 (et non celui du lot 2), il porte en plus l'effet du lot 3. Ce groupe continue de
% garantir ce que le lot 2 garantit, en isolant le lot 3 : (a) les raisons relation_generalisee(Prep, lieu|instrument) (C20, C21) sont retirées des raisons « après » AVANT
% le contrôle « seules des raisons C15 à C19 ajoutées » (une autre raison étrangère, ou une relation_generalisee mal formée, reste interdite) ; (b) une ligne compilee qui
% devient partielle sans autre raison ajoutée que celles du lot 3 est une transition du lot 3 (compilee_vers_partielle_lot3), non une transition « sans raison » du lot 2 ;
% (c) une raison du lot 3 sur une ligne restée compilee est interdite ; (d) les deux lignes du § 3 du lot 3 (73C72216 en, 43C734 en), les SEULES dont la Q_s change, sont
% reconnues par leur clé et vérifiées de près (gerondif_reecrit -> gerondif_non_reecrit(perte([Prep])), même type, partielle avant et après). Sur un index « après » du lot 2,
% (a) à (d) ne s'appliquent à aucune ligne : le verdict est celui d'avant. Rien n'est relâché pour les lignes du lot 2.
%
% lot 3 suite : (SPEC_LOT3_DETECTEURS.md § 7, SPEC_FUSION_M1.md v4.1) quand l'index « après » est celui de la suite du lot 3, il porte en plus l'effet de la suite : raisons C22
% genitif_de_nom_d_action/2, C23 suffisante_insatisfiable/2, L3-14 identite_hors_domaine/2 et renforcement_non_inscrit/1, erreurs de leurs détecteurs (c22, c23, d_m1), note
% apposition_fusionnee/3 (la fusion M1 change Q_s et la famille, jamais Q_n ni le type). Le verdict du lot 2 se rend sur la LIGNE ISOLÉE (isole_suite/10) : (a) les raisons de la suite
% absentes d'avant sont retirées (sous leur forme exacte : toute autre est étrangère et reste) ; (b) avec une note de fusion, Q_s et la famille d'avant sont restituées APRÈS le
% contrôle fusion_ok/4 (sans note Q_s est inchangée ; avec des notes, les seules variables perdues sont les R des notes) ; (c) une compilee devenue partielle qui n'a plus de raison
% nouvelle une fois ce retrait fait n'a quitté compilee que par la suite : son statut est compilee. Un verdict non interdit rendu sur une ligne qu'a touchée la suite s'écrit
% suite(Verdict), pour que le compte le dise. Rien n'est relâché pour les lignes du lot 2 : les transitions interdites restent interdites.
verdict(K, Fond, K2, Fond2, St0, Rs0, St1, Rs1x, V) :-
    (   gerondif_du_lot3(K, K2, Fond, Fond2, St0, Rs0, St1, Rs1x)
    ->  V = gerondif_lot3(K)
    ;   \+ fusion_ok(Fond, Fond2, Rs1x) -> V = interdit(fusion_incoherente(K))
    ;   isole_suite(Fond, Fond2, St0, Rs0, St1, Rs1x, Fond2i, St1i, Rs1y, Eff),
        raisons_du_lot3(Rs1y, Lot3, Rs1),
        verdict_lot2(K, Fond, K2, Fond2i, St0, Rs0, St1i, Rs1, Lot3, V0),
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
% fusion_ok(+Fond, +Fond2, +Raisons) : sans note, rien à contrôler ici (Fond \== Fond2 reste interdit par verdict_lot2/10) ; avec des notes, le type et Q_n sont inchangés et les seules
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
    (   St0 == compilee, St1 == partielle, member(Xs, Rs1x), raison_bloquante_de_la_suite(Xs), \+ memberchk(Xs, Rs0),      % la suite a posé au moins une raison bloquante...
        \+ ( member(X, Rs1y), \+ memberchk(X, Rs0) )                                                                       % ...et il ne reste aucune autre raison nouvelle
    ->  St1i = compilee ; St1i = St1 ),
    (   ( Rs1y \== Rs1x ; St1i \== St1 ; Fond2i \== Fond2 ) -> Eff = oui ; Eff = non ).

% lot 3 : les raisons C20/C21 bien formées de la liste « après », et le reste, dans l'ordre
raisons_du_lot3(Rs, Lot3, Reste) :-
    % lot 3 suite v4.2 : D5 : preposition_introuvable(Role) (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) est une raison du lot 3, comme relation_generalisee/2
    partition([R]>>( ( R = relation_generalisee(Prep, Role), atom(Prep), memberchk(Role, [lieu, instrument]) ) ; ( R = preposition_introuvable(Role2), memberchk(Role2, [lieu, instrument]) ) ), Rs, Lot3, Reste).

% lot 3 : § 3 de la spécification du lot 3, les deux lignes dont la Q_s change par le masquage de remplace/2 : déjà partielles avec gerondif_reecrit(_, _) comme seule raison,
% elles restent partielles, de même type, et portent gerondif_non_reecrit(perte([in|with])) (la préposition perdue est celle de lieu_case/1 ou d'instrument_case/1)
gerondif_du_lot3(K, K, Ty-_-_-_, Ty-_-_-_, partielle, Rs0, partielle, Rs1) :-
    memberchk(K, [('73C72216'-en), ('43C734'-en)]),
    Rs0 = [gerondif_reecrit(_, _)],
    memberchk(gerondif_non_reecrit(perte([Prep])), Rs1), memberchk(Prep, [in, with]),
    \+ memberchk(gerondif_reecrit(_, _), Rs1).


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

verdict_lot2(K, Fond, K2, Fond2, St0, Rs0, St1, Rs1, Lot3, V) :-
    (   St1 \== compilee -> exclude([R]>>( R = recuperee(_) ), Rs0, Rs0b) ; Rs0b = Rs0 ),
    (   K \== K2 -> V = interdit(cle(K))
    ;   Fond \== Fond2 -> V = interdit(i1(K))
    ;   St0 == partielle, St1 \== partielle -> V = interdit(partielle_vers(St1, K))
    ;   \+ raisons_d_avant_gardees(Rs0b, Rs1, _) -> V = interdit(raisons_d_avant_modifiees(K))         % lot 3 suite v4.2 : L-16, modulo le préfixe d'aspect pour les raisons à variable
    ;   raisons_d_avant_gardees(Rs0b, Rs1, Ajoutes), member(R, Ajoutes), \+ lot2_raison(R) -> V = interdit(raison_etrangere(K))
    ;   St1 == compilee, Lot3 \== [] -> V = interdit(raison_du_lot3_sur_compilee(K))            % lot 3 : (c)
    ;   raisons_d_avant_gardees(Rs0b, Rs1, [])
    ->  (   St0 == St1 -> V = inchangee(St0)
        ;   St0 == compilee, St1 == partielle, Lot3 \== [] -> V = compilee_vers_partielle_lot3       % lot 3 : (b)
        ;   V = interdit(statut_change_sans_raison(K))
        )
    ;   St0 == compilee, St1 == partielle -> V = compilee_vers_partielle
    ;   St0 == St1 -> V = raison_ajoutee(St0)
    ;   V = interdit(statut(K, St0, St1))
    ).

:- begin_tests(index_avant, [condition(comparaison_disponible)]).

test(i1_aucune_regression_et_seules_les_raisons_du_lot_2) :-
    index_avant_lot2(A), index_apres_lot2(P), lire_index(A, Av), lire_index(P, Ap),
    length(Av, NAv), length(Ap, NAp), assertion(NAv =:= NAp), assertion(NAv > 0),
    findall(V, ( en_parallele(Av, Ap, lig(N, L, Ty, Su, Ne, St0, Rs0, Fa)-lig(N2, L2, Ty2, Su2, Ne2, St1, Rs1, Fa2)), verdict(N-L, Ty-Su-Ne-Fa, N2-L2, Ty2-Su2-Ne2-Fa2, St0, Rs0, St1, Rs1, V) ), Vs),
    msort(Vs, V1), clumped(V1, Comptes),
    format(user_error, "test_lot2_detecteurs_impl : transitions ~q~n", [Comptes]),
    assertion(\+ memberchk(interdit(_)-_, Comptes)).

% les comptes de la spécification (§ 2, « Attendu ») : lignes compilee d'avant retenues, par détecteur et par langue
test(comptes_de_la_specification) :-
    index_avant_lot2(A), index_apres_lot2(P), lire_index(A, Av), lire_index(P, Ap),
    findall(D-L-N, ( en_parallele(Av, Ap, lig(N, L, _, _, _, compilee, _, _)-lig(N, L, _, _, _, _, Rs1, _)), member(R, Rs1), detecteur_de(R, D) ), Ps0),
    sort(Ps0, Ps),
    forall(member(D, [c15, c16, c17, c18, c19]), ( findall(L-N, member(D-L-N, Ps), Ls ), length(Ls, K), format(user_error, "test_lot2_detecteurs_impl : ~w : ~d lignes compilee d'avant~n", [D, K]) )),
    compte(Ps, c15, fr, N15fr), compte(Ps, c15, en, N15en), assertion(N15fr =:= 90), assertion(N15en =:= 0),
    compte(Ps, c16, fr, N16fr), compte(Ps, c16, en, N16en), assertion(N16fr =:= 76), assertion(N16en =:= 0),
    compte(Ps, c17, fr, N17fr), compte(Ps, c17, en, N17en), assertion(N17fr =:= 2), assertion(N17en =:= 0),
    compte(Ps, c18, fr, N18fr), compte(Ps, c18, en, N18en), assertion(N18fr =:= 5), assertion(N18en =:= 5),
    compte(Ps, c19, fr, N19fr), compte(Ps, c19, en, N19en), assertion(N19fr =:= 1), assertion(N19en =:= 4),
    findall(L-N, member(_-L-N, Ps), Us0), sort(Us0, Us), length(Us, U),
    assertion(U >= 175), assertion(U =< 183).        % « union environ 180 »
compte(Ps, D, L, K) :- findall(N, member(D-L-N, Ps), Ns), length(Ns, K).

% C-1 : les lignes déjà partielles avant le lot reçoivent aussi les raisons (les détecteurs passent sur toutes les lignes)
test(c1_les_lignes_deja_partielles_recoivent_les_raisons) :-
    index_apres_lot2(P), lire_index(P, Ap), index_avant_lot2(A), lire_index(A, Av),
    findall(N-L, ( en_parallele(Av, Ap, lig(N, L, _, _, _, partielle, _, _)-lig(N, L, _, _, _, partielle, Rs1, _)), member(R, Rs1), lot2_raison(R) ), Ls0),
    sort(Ls0, Ls), length(Ls, K), format(user_error, "test_lot2_detecteurs_impl : ~d lignes partielles portent une raison du lot 2~n", [K]),
    assertion(K > 0).

:- end_tests(index_avant).
