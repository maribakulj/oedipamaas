/*  Les tests d'IMPLÉMENTATION du lot 1 de récupération constructive (chantier A ; SPEC_LOT1.md, SHA-256 08dfacd8…8ad7) : F1 (renvoi biblique sans
    verset) et L11s (verbe seul). Les tests de SPÉCIFICATION sont dans test_lot1_recuperation_spec.pl, écrits par un autre agent ; ceux-ci
    vérifient les prédicats que le code ajoute (fidelite:renvoi_biblique_sans_verset/1, verbe_seul/3, lever_verbes_seuls/3 ; requetes_iconclass:
    parentheses_non_lues/3, compiler_sans_garde_l11s/3 (interne), compiler_avec_voisins/3) d'après les critères écrits de la spécification (§ 1), les cas du § 4
    et les invariants du § 3. Aucun attendu n'est tiré d'une sortie du code.

    GROUPES
      critere_f1       F1-a, sans base : l'expression de § 1.1 sur des contenus écrits à la main (livres de la liste fermée, forme composée,
                       verset, nombre seul, livre hors liste, « 11 novembre »).
      note             C-2 : recuperee(_) est une note (analyse_corrigee:note/1).
      verbe_seul_synth B1, B2 sur des lectures écrites à la main (libelles_lus:partie/7 dynamique : seulement SANS OEDIPAMAAS_BASE).
      cas_f1, cas_l11  les cas du § 4 sur la base réelle (OEDIPAMAAS_BASE) : compiler/3, compiler_avec_voisins/3.
      collision_b4     B4 sur l'ensemble : une compilation voisine de même suffisante garde la garde (liste d'ensemble construite ici).
      index_avant      OEDIPAMAAS_INDEX_AVANT_LOT1 = un requetes_index.pl produit AVANT le lot (même base, même palier F-5 (a), registre compris) :
                       I1 (Q_s, Q_n, type, famille), I2 et I3 (sur les 81 394 lignes) contre l'index de OEDIPAMAAS_BASE (« après »), I7.
                       Sans la variable, le groupe est sauté avec un message.   */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- if(\+ getenv('OEDIPAMAAS_BASE', _)).
:- dynamic libelles_lus:partie/7.
:- endif.
:- dynamic base_chargee/0, compilation_memo/3, voisine_memo/3.

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    ( directory_file_path(B, 'definitions_index.qlf', D1), exists_file(D1) ; directory_file_path(B, 'definitions_index.pl', D2), exists_file(D2) ),
    !.

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        fidelite:charger_registre_de_la_base(Base),
        (   directory_file_path(Base, 'requetes_index.pl', Ix), exists_file(Ix) -> load_files(Ix, [silent(true)]) ; true ),   % l'univers de B4 (PRECISIONS_1612, A1)
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% compiler/3 seul (ni C8, ni C9, ni C14, ni L11s), gardée ; et compiler_avec_voisins/3 (L11s, C8, C9, C14)
seule(N, L, C) :-
    (   compilation_memo(N, L, C) -> true
    ;   requetes_iconclass:compiler(N, L, C), assertz(compilation_memo(N, L, C))
    ).
avec_voisins(N, L, C) :-
    (   voisine_memo(N, L, C) -> true
    ;   requetes_iconclass:compiler_avec_voisins(N, L, C), assertz(voisine_memo(N, L, C))
    ).

statut(compilation(_, _, _, _, _, S, _, _), S).
raisons(compilation(_, _, _, _, _, _, R, _), R).
sans_notes(Rs, Ps) :- exclude(analyse_corrigee:note, Rs, Ps).

% ================================================================================================================================
% F1-a : l'expression de § 1.1, sans base
% ================================================================================================================================

:- begin_tests(critere_f1).

test(livres_anglais_et_francais_sans_verset, [forall(member(C, ["Genesis 15", "Numbers 13-14", "1 Samuel 24", "Daniel 10-12", "Lévitique 13-14",
                                                                "Genèse 15", "Ézéchiel 1-3", "Nombres 13-14", "Exode 3", "2 Kings 2", "1Kings 2",
                                                                "Psalm 23", "Matthieu 5-7", "Isaïe 6"]))]) :-
    fidelite:renvoi_biblique_sans_verset(C).
test(atome_comme_chaine) :- fidelite:renvoi_biblique_sans_verset('Genesis 15').
test(espaces_normalises) :- fidelite:renvoi_biblique_sans_verset("  Genesis    15 "), fidelite:renvoi_biblique_sans_verset("Nombres\t13-14").
test(point_apres_le_livre) :- fidelite:renvoi_biblique_sans_verset("Judges. 6-8").
test(plusieurs_traits_d_union) :- fidelite:renvoi_biblique_sans_verset("Genesis 1-2-3").

% § 1.1 : « Un contenu qui a « : », « , » ou « . » entre deux chiffres est déjà renvoi ; il n'est pas touché » ; la forme composée avec
% espace n'est pas visée ; F1-c : un nombre seul, un livre hors liste, une date, un nom propre ne sont pas visés
test(non_vise, [forall(member(C, ["Genesis 22:1-3", "Genesis 22,1", "Genesis 22.1", "Judges 6-8, 12", "Genesis 15 and 16", "Genesis", "11",
                                  "11 novembre", "Hesiod 3", "Ripa", "Ovid Metamorphoses 3", "Genesis15", "Genesis 15-", "Genesis -15",
                                  "genesis 15", "4 Samuel 24", "Genesis 15a", "the Twelve Labours: (11)", ""]))]) :-
    \+ fidelite:renvoi_biblique_sans_verset(C).
test(pas_une_chaine, [fail]) :- fidelite:renvoi_biblique_sans_verset(15).
test(deterministe) :- call_cleanup(fidelite:renvoi_biblique_sans_verset("Genesis 15"), Det = true), assertion(Det == true).

:- end_tests(critere_f1).

:- begin_tests(note).
test(recuperee_est_une_note, [forall(member(R, [f1_renvoi, l11_verbe_seul]))]) :- analyse_corrigee:note(recuperee(R)).
test(les_autres_notes_restent) :-
    analyse_corrigee:note(lemme_corrige(a, b, c)), analyse_corrigee:note(gerondif_non_reecrit(x)), analyse_corrigee:note(limite_necessaire(x)).
test(une_raison_n_est_pas_une_note) :-
    \+ analyse_corrigee:note(parenthese_non_lue("Genesis 15")), \+ analyse_corrigee:note(evenement_sans_participant(v_1_1)).
:- end_tests(note).

% ================================================================================================================================
% B1, B2 sur des lectures écrites à la main (sans base : libelles_lus:partie/7 est alors dynamique)
% ================================================================================================================================

synthese_disponible :- \+ getenv('OEDIPAMAAS_BASE', _), predicate_property(libelles_lus:partie(_, _, _, _, _, _, _), dynamic).

lire_synth(N, L, Parties) :-
    forall(member(R-Origine-Net-Ms-Ph, Parties), assertz(libelles_lus:partie(N, L, R, Origine, Net, Ms, Ph))).
oublier_synth(N) :- retractall(libelles_lus:partie(N, _, _, _, _, _, _)).
mot_v(F, Lm, Tr, mot(1, F, Lm, 'VERB', Tr, 0, root, 0, 9)).
phrase1(M, [phrase([M])]).

:- begin_tests(verbe_seul_synth, [condition(synthese_disponible)]).

test(en_gerondif) :-
    mot_v(laughing, laugh, ['Tense'='Pres', 'VerbForm'='Part'], M), phrase1(M, Ph),
    lire_synth('ZZ1', en, [1-propre-laughing-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ1', en, laugh), oublier_synth('ZZ1')).
test(fr_infinitif) :-
    mot_v(uriner, uriner, ['VerbForm'='Inf'], M), phrase1(M, Ph),
    lire_synth('ZZ2', fr, [1-propre-uriner-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ2', fr, uriner), oublier_synth('ZZ2')).
test(en_forme_de_base, [fail]) :-               % TM4
    mot_v(laugh, laugh, ['VerbForm'='Inf'], M), phrase1(M, Ph),
    lire_synth('ZZ3', en, [1-propre-laugh-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ3', en, _), oublier_synth('ZZ3')).
test(en_participe_passe, [fail]) :-
    mot_v(laughed, laugh, ['Tense'='Past', 'VerbForm'='Part'], M), phrase1(M, Ph),
    lire_synth('ZZ4', en, [1-propre-laughed-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ4', en, _), oublier_synth('ZZ4')).
test(en_gerondif_sans_ing, [fail]) :-           % F doit finir par « ing »
    mot_v(laught, laugh, ['Tense'='Pres', 'VerbForm'='Part'], M), phrase1(M, Ph),
    lire_synth('ZZ5', en, [1-propre-laught-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ5', en, _), oublier_synth('ZZ5')).
test(majuscule, [fail]) :-                      % 92G6 « Ate »
    mot_v('Laughing', laugh, ['Tense'='Pres', 'VerbForm'='Part'], M), phrase1(M, Ph),
    lire_synth('ZZ6', en, [1-propre-'Laughing'-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ6', en, _), oublier_synth('ZZ6')).
test(voix_presente, [fail]) :-
    mot_v(laughing, laugh, ['Tense'='Pres', 'VerbForm'='Part', 'Voice'='Pass'], M), phrase1(M, Ph),
    lire_synth('ZZ7', en, [1-propre-laughing-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ7', en, _), oublier_synth('ZZ7')).
test(une_marque, [fail]) :-                     % « prêcher (en général) » : B1, aucune marque
    mot_v(prêcher, prêcher, ['VerbForm'='Inf'], M), phrase1(M, Ph),
    lire_synth('ZZ8', fr, [1-propre-prêcher-[qualificatif("en général")]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ8', fr, _), oublier_synth('ZZ8')).
test(deux_mots, [fail]) :-                      % TM3
    Ph = [phrase([mot(1, laughing, laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root, 0, 8),
                  mot(2, loudly, loudly, 'ADV', [], 1, advmod, 9, 15)])],
    lire_synth('ZZ9', en, [1-propre-'laughing loudly'-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ9', en, _), oublier_synth('ZZ9')).
test(deux_phrases, [fail]) :-
    mot_v(laughing, laugh, ['Tense'='Pres', 'VerbForm'='Part'], M),
    lire_synth('ZZ10', en, [1-propre-laughing-[]-[phrase([M]), phrase([M])]]), call_cleanup(fidelite:verbe_seul('ZZ10', en, _), oublier_synth('ZZ10')).
test(une_autre_partie, [fail]) :-               % B1 : aucune autre partie
    mot_v(laughing, laugh, ['Tense'='Pres', 'VerbForm'='Part'], M), phrase1(M, Ph),
    lire_synth('ZZ11', en, [1-propre-laughing-[]-Ph, 2-gabarit-'~ happy'-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ11', en, _), oublier_synth('ZZ11')).
test(pas_un_verbe, [fail]) :-
    M = mot(1, parallelepiped, parallelepiped, 'NOUN', ['Number'='Sing'], 0, root, 0, 14),
    lire_synth('ZZ12', en, [1-propre-parallelepiped-[]-[phrase([M])]]), call_cleanup(fidelite:verbe_seul('ZZ12', en, _), oublier_synth('ZZ12')).
test(fr_participe, [fail]) :-                   % 47A211 « établi »
    mot_v(établi, établir, ['Tense'='Past', 'VerbForm'='Part'], M), phrase1(M, Ph),
    lire_synth('ZZ13', fr, [1-propre-établi-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ13', fr, _), oublier_synth('ZZ13')).
test(pas_la_racine, [fail]) :-
    M = mot(1, laughing, laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 2, acl, 0, 8),
    lire_synth('ZZ14', en, [1-propre-laughing-[]-[phrase([M])]]), call_cleanup(fidelite:verbe_seul('ZZ14', en, _), oublier_synth('ZZ14')).
test(en_avec_traits_francais_infinitif, [fail]) :-    % la forme de la langue : un infinitif en anglais ne passe pas
    mot_v(uriner, uriner, ['VerbForm'='Inf'], M), phrase1(M, Ph),
    lire_synth('ZZ15', en, [1-propre-uriner-[]-Ph]), call_cleanup(fidelite:verbe_seul('ZZ15', en, _), oublier_synth('ZZ15')).

:- end_tests(verbe_seul_synth).

% ================================================================================================================================
% Les cas du § 4, sur la base réelle
% ================================================================================================================================

:- begin_tests(cas_f1, [condition(base_disponible), setup(charger_la_base)]).

% la raison est levée : plus aucune parenthese_non_lue du renvoi, et la note n'est portée que par une ligne compilee (C-2)
test(raison_levee, [forall(member(N-L, ['71C118'-en, '71C118'-fr, '12A221'-fr, '71H23'-en, '71O91'-fr, '71P54'-fr]))]) :-
    seule(N, L, C), raisons(C, Rs),
    assertion(\+ memberchk(parenthese_non_lue(_), Rs)),
    (   statut(C, compilee) -> assertion(memberchk(recuperee(f1_renvoi), Rs))
    ;   assertion(\+ memberchk(recuperee(_), Rs)) ).

test(compilee_sans_autre_raison_que_des_notes, [forall(member(N-L, ['71C118'-en, '71C118'-fr, '12A221'-fr, '71H23'-en, '71O91'-fr, '71P54'-fr]))]) :-
    seule(N, L, C), raisons(C, Rs),
    (   statut(C, compilee) -> assertion(sans_notes(Rs, [])) ; true ).

% la ligne reste partielle : la garde qui la rendait partielle reste
test(non_lie_reste) :-
    seule('71C115', en, C), assertion(statut(C, partielle)), raisons(C, Rs), assertion(\+ memberchk(parenthese_non_lue(_), Rs)),
    assertion(memberchk(non_lie(_), Rs)), assertion(\+ memberchk(recuperee(_), Rs)).
test(jour_de_fete_pas_un_livre) :-                      % « fête de la Saint-Martin (11 novembre) »
    seule('43A1453', fr, C), assertion(statut(C, partielle)), raisons(C, Rs), assertion(memberchk(parenthese_non_lue("11 novembre"), Rs)).
test(divergence_maintenue_71E315, [forall(member(L, [en, fr]))]) :-
    avec_voisins('71E315', L, C), assertion(statut(C, partielle)), raisons(C, Rs),
    assertion(memberchk(divergence_des_langues, Rs)), assertion(\+ memberchk(parenthese_non_lue(_), Rs)).
test(divergence_12A222_fr) :-
    avec_voisins('12A222', fr, C), assertion(statut(C, partielle)), raisons(C, Rs), assertion(memberchk(divergence_des_langues, Rs)).

:- end_tests(cas_f1).

:- begin_tests(cas_l11, [condition(base_disponible), setup(charger_la_base)]).

% la garde est levée (compiler_avec_voisins/3 : B4 sur l'ensemble)
test(garde_levee, [forall(member(N-L, ['31B62321'-en, '31A61'-fr, '43B141'-en, '43B141'-fr, '46B411'-en, '46B411'-fr, '47I131'-fr, '31E1'-en, '31E1'-fr,
                                                                      '31A2723'-fr, '33A1'-fr, '47I144'-fr]))]) :-    % les trois derniers : type classe
    avec_voisins(N, L, C), raisons(C, Rs),
    assertion(\+ memberchk(evenement_sans_participant(_), Rs)),
    (   statut(C, compilee) -> assertion(memberchk(recuperee(l11_verbe_seul), Rs)) ; assertion(\+ memberchk(recuperee(_), Rs)) ).

% la requête est celle de la spécification (§ 2) : Q_s et Q_n égales
test(requete_46B411_fr) :-
    avec_voisins('46B411', fr, compilation(_, _, _, S, Nec, _, _, _)),
    assertion(S == requete('46B411', evenement(v(v_1_1), acheter))), assertion(Nec == requete('46B411', evenement(v(v_1_1), acheter))).

% compiler/3 seul n'applique pas la levée : B4 est une décision d'ensemble
test(compiler_seul_garde_la_garde, [forall(member(N-L, ['31B62321'-en, '31A61'-fr, '46B411'-fr, '31E1'-en]))]) :-
    seule(N, L, C), assertion(statut(C, partielle)), raisons(C, Rs), assertion(memberchk(evenement_sans_participant(_), Rs)),
    assertion(\+ memberchk(recuperee(_), Rs)).

% la garde reste : B1 ou B2 (aucun des verbes seuls), B4 (collision globale)
test(garde_reste_b1_b2, [forall(member(N-L, ['92G6'-en, '49D433'-en, '47A211'-fr, '41D4261'-en, '31A2734'-fr, '31E231312'-en, '11Q733'-fr]))]) :-
    avec_voisins(N, L, C), assertion(statut(C, partielle)), raisons(C, Rs), assertion(\+ memberchk(recuperee(_), Rs)),
    (   memberchk(evenement_sans_participant(_), Rs) -> true
    ;   assertion(\+ fidelite:verbe_seul(N, L, _)) ).
test(garde_reste_b4, [forall(member(N-L, ['47I131'-en, '41C11'-en, '33B32'-en, '31A2714'-fr, '31A2721'-fr]))]) :-
    avec_voisins(N, L, C), assertion(statut(C, partielle)), raisons(C, Rs),
    assertion(memberchk(evenement_sans_participant(_), Rs)), assertion(\+ memberchk(recuperee(_), Rs)).

% B1 et B2 sur la lecture réelle
test(verbe_seul_reel_oui, [forall(member(N-L-Lm, ['31B62321'-en-laugh, '31A61'-fr-uriner, '46B411'-en-buy, '46B411'-fr-acheter, '47I131'-en-sow, '31E1'-fr-mourir]))]) :-
    fidelite:verbe_seul(N, L, Lm).
test(verbe_seul_reel_non, [forall(member(N-L, ['92G6'-en, '49D433'-en, '47A211'-fr, '41D4261'-en, '31A2734'-fr, '31E231312'-en, '11Q733'-fr]))]) :-
    \+ fidelite:verbe_seul(N, L, _).

:- end_tests(cas_l11).

% ================================================================================================================================
% B4 sur l'ensemble : une liste de compilations construite ici (la compilation réelle de la ligne, plus une voisine écrite à la main)
% ================================================================================================================================

voisine(N, L, Lemme, compilation(N, L, scene, requete(N, evenement(v(v_9_9), Lemme)), requete(N, evenement(v(v_9_9), Lemme)), St, [], scene/1/[evenement])) :-
    memberchk(St, [compilee, partielle]).

:- begin_tests(collision_b4, [condition(base_disponible), setup(charger_la_base)]).

test(sans_collision_la_garde_est_levee, [true(Raisons \== Avant)]) :-
    seule('31B62321', en, C0), C0 = compilation(_, _, _, _, _, _, Avant, _),
    fidelite:lever_verbes_seuls([C0], [], [compilation(_, _, _, _, _, _, Raisons, _)]),
    assertion(\+ memberchk(evenement_sans_participant(_), Raisons)).

test(collision_dans_la_liste, [forall(member(St, [compilee, partielle]))]) :-
    seule('31B62321', en, C0), voisine('ZZ', en, laugh, V),
    V = compilation(N, L, T, S, Ne, _, R, F), V1 = compilation(N, L, T, S, Ne, St, R, F),
    fidelite:lever_verbes_seuls([C0, V1], [], [C1, V2]),
    assertion(C1 == C0), assertion(V2 == V1).
test(collision_dans_autres, [forall(member(St, [compilee, partielle]))]) :-
    seule('31B62321', en, C0), voisine('ZZ', en, laugh, V),
    V = compilation(N, L, T, S, Ne, _, R, F), V1 = compilation(N, L, T, S, Ne, St, R, F),
    fidelite:lever_verbes_seuls([C0], [V1], [C1]),
    assertion(C1 == C0).
test(univers_indisponible_la_garde_reste, [forall(member(U, [indisponible]))]) :-    % PRECISIONS_1612, A1 : aucune levée sans B4 vérifié
    seule('31B62321', en, C0),
    fidelite:lever_verbes_seuls([C0], U, [C1]), assertion(C1 == C0).
test(univers_global_non_soeurs) :-                        % 47I131 en et 47I2122 ne sont pas sœurs : la collision se voit par l'univers
    seule('47I131', en, C0), seule('47I2122', en, V),
    fidelite:lever_verbes_seuls([C0], [V], [C1]), assertion(C1 == C0).
test(la_voisine_retiree_la_levee_revient) :-          % TM5
    seule('31B62321', en, C0), voisine('ZZ', en, laugh, V),
    fidelite:lever_verbes_seuls([C0, V], [], [C1, _]), assertion(C1 == C0),
    fidelite:lever_verbes_seuls([C0], [], [C2]), assertion(C2 \== C0).
test(autre_langue_pas_une_collision) :-
    seule('31B62321', en, C0), voisine('ZZ', fr, laugh, V),
    fidelite:lever_verbes_seuls([C0, V], [], [C1, _]), assertion(C1 \== C0).
test(autre_lemme_pas_une_collision) :-
    seule('31B62321', en, C0), voisine('ZZ', en, giggle, V),
    fidelite:lever_verbes_seuls([C0, V], [], [C1, _]), assertion(C1 \== C0).
test(voisine_non_prise_en_charge_pas_une_collision) :-  % B4 : seules les lignes qui ont une suffisante, compilee ou partielle, comptent
    seule('31B62321', en, C0),
    V = compilation('ZZ', en, scene, requete('ZZ', evenement(v(v_9_9), laugh)), aucune, invalide, [], scene/1/[evenement]),
    fidelite:lever_verbes_seuls([C0, V], [], [C1, _]), assertion(C1 \== C0).
test(deterministe) :-                                  % le même ensemble, deux fois : le même résultat, sans point de choix
    seule('31B62321', en, C0), voisine('ZZ', en, giggle, V),
    call_cleanup(fidelite:lever_verbes_seuls([C0, V], [], R1), Det = true), assertion(Det == true),
    fidelite:lever_verbes_seuls([C0, V], [], R2), assertion(R1 == R2).
test(la_ligne_ne_se_heurte_pas_a_elle_meme, [true(C1 \== C0)]) :-   % l'index a des lignes en double (même N, même langue)
    seule('31B62321', en, C0),
    fidelite:lever_verbes_seuls([C0, C0], [], [C1, C1b]), assertion(C1 == C1b).
test(requete_necessaire_type_famille_inchanges) :-
    seule('31B62321', en, C0), C0 = compilation(N, L, T, S, Ne, _, _, F),
    fidelite:lever_verbes_seuls([C0], [], [compilation(N, L, T, S, Ne, _, _, F)]).
test(une_compilee_voisine_passe_inchangee) :-          % TM6
    seule('31B62321', en, C0),
    V = compilation('ZZ', en, scene, requete('ZZ', et([type(v(a), dog), type(v(b), cat)])), aucune, compilee, [], scene/1/[type]),
    fidelite:lever_verbes_seuls([C0, V], [], [_, V1]), assertion(V1 == V).
% corriger_voisinage/2 (C8 et C9 seuls) ne lève JAMAIS L11s : B4 exige l'univers global, qu'une liste quelconque ne garantit pas (revue C-M1)
test(corriger_voisinage_2_ne_leve_jamais) :-
    seule('31B62321', en, C0),
    fidelite:corriger_voisinage([C0], [C1]), assertion(C1 == C0).
test(corriger_voisinage_3_univers_complet_leve) :-
    seule('31B62321', en, C0),
    fidelite:corriger_voisinage([C0], [], [C1]), raisons(C1, Rs), assertion(\+ memberchk(evenement_sans_participant(_), Rs)).
test(corriger_voisinage_3_et_une_collision) :-
    seule('31B62321', en, C0), voisine('ZZ', en, laugh, V),
    fidelite:corriger_voisinage([C0, V], [], [C1, _]), assertion(C1 == C0).
test(corriger_voisinage_3_univers_indisponible) :-
    seule('31B62321', en, C0),
    fidelite:corriger_voisinage([C0], indisponible, [C1]), assertion(C1 == C0).
test(candidats_l11s) :-
    seule('31B62321', en, C0), seule('92G6', en, C1),
    fidelite:candidats_l11s([C0, C1], Cs), assertion(Cs == [en-laugh-'31B62321']).

:- end_tests(collision_b4).

% ================================================================================================================================
% compiler_tout.pl : la levée L11s sur l'index complet seulement (revue C-M1). Une base réduite à 22E12 (libelles_lus.pl : les deux lignes de 22E12 ;
% 22E12 fr est un verbe seul, « brûler », dont aucune autre notation de la base réduite n'a la suffisante), les autres fichiers liés à la base réelle.
% ================================================================================================================================

base_reduite(Dossier) :-
    getenv('OEDIPAMAAS_BASE', Base), absolute_file_name(Base, BaseAbs),
    tmp_file(lot1_base, Dossier), make_directory_path(Dossier),
    directory_files(BaseAbs, Fs),
    forall(( member(F, Fs), F \== '.', F \== '..', F \== 'libelles_lus.pl', \+ sub_atom(F, 0, _, _, requetes_index), \+ sub_atom(F, 0, _, _, libelles_lus),
             directory_file_path(BaseAbs, F, Src), exists_file(Src) ),
           ( directory_file_path(Dossier, F, Dst), link_file(Src, Dst, symbolic) )),
    directory_file_path(BaseAbs, 'libelles_lus.pl', Lus), directory_file_path(Dossier, 'libelles_lus.pl', Red),
    read_file_to_string(Lus, Str, [encoding(utf8)]), split_string(Str, "\n", "", Ls),
    include([L]>>( sub_string(L, 0, _, _, ":- module(libelles_lus") ; sub_string(L, 0, _, _, ":- encoding") ; sub_string(L, 0, _, _, "partie('22E12', ") ), Ls, Gardees),
    setup_call_cleanup(open(Red, write, S, [encoding(utf8)]), forall(member(L, Gardees), format(S, "~s~n", [L])), close(S)).

compiler_tout_sur(Dossier, Args, Err) :-
    source_file(fidelite:corriger_voisinage(_, _, _), Fid), file_directory_name(Fid, Socle),
    directory_file_path(Socle, '../../outils/requetes/compiler_tout.pl', Prog0), absolute_file_name(Prog0, Prog),
    process_create(path(swipl), [Prog, Dossier|Args], [stdout(null), stderr(pipe(E)), process(Pid)]),
    read_string(E, _, Err), close(E), process_wait(Pid, exit(0)).

ligne_de_l_index(Dossier, N, L, Statut, Rs) :-
    directory_file_path(Dossier, 'requetes_index.pl', F), lire_index(F, Ls),
    member(lig(N, L, _, _, _, Statut, Rs, _), Ls), !.

:- begin_tests(compiler_tout_limite, [condition(base_disponible), setup(charger_la_base)]).

test(index_complet_leve_la_garde, [setup(base_reduite(D)), cleanup(delete_directory_and_contents(D))]) :-
    compiler_tout_sur(D, [], _),
    ligne_de_l_index(D, '22E12', fr, St, Rs),
    assertion(\+ memberchk(evenement_sans_participant(_), Rs)),
    (   St == compilee -> assertion(memberchk(recuperee(l11_verbe_seul), Rs)) ; assertion(\+ memberchk(recuperee(_), Rs)) ).

test(limite_pas_de_levee_et_message, [setup(base_reduite(D)), cleanup(delete_directory_and_contents(D))]) :-
    compiler_tout_sur(D, ['2'], Err),
    ligne_de_l_index(D, '22E12', fr, St, Rs),
    assertion(St == partielle), assertion(memberchk(evenement_sans_participant(_), Rs)), assertion(\+ memberchk(recuperee(_), Rs)),
    assertion(sub_string(Err, _, _, _, "LIMITE donnée")).

:- end_tests(compiler_tout_limite).

% ================================================================================================================================
% L'index d'avant (sans le lot), contre l'index de la base (avec le lot) : I1 à I3, I7
% ================================================================================================================================

index_avant_lot1(P) :- getenv('OEDIPAMAAS_INDEX_AVANT_LOT1', P0), P0 \== '', P = P0.
index_apres_lot1(P) :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', P).
comparaison_disponible :-
    base_disponible, index_avant_lot1(A), exists_file(A), index_apres_lot1(P), exists_file(P).

:- if(\+ ( getenv('OEDIPAMAAS_INDEX_AVANT_LOT1', _) )).
:- initialization(format(user_error, "test_lot1_recuperation_impl : OEDIPAMAAS_INDEX_AVANT_LOT1 (requetes_index.pl produit avant le lot) absente : le groupe index_avant est SAUTÉ~n", [])).
:- endif.

lire_index(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Lignes), close(S)).
lire_termes(S, Ls) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ls = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> Ls = [lig(N, L, Ty, Su, Ne, St, Rs, Fa)|Ls1], lire_termes(S, Ls1)
    ;   lire_termes(S, Ls)
    ).

index_en_paires(Ls, Ps) :- findall((N-L)-X, ( nth1(I, Ls, X), X = lig(N, L, _, _, _, _, _, _), I > 0 ), Ps).

:- begin_tests(index_avant, [condition(comparaison_disponible)]).

test(i1_i3_i7_sur_tout_l_index) :-
    index_avant_lot1(A), index_apres_lot1(P), lire_index(A, Av), lire_index(P, Ap),
    length(Av, NAv), length(Ap, NAp), assertion(NAv =:= NAp),
    maplist(ligne_a_ligne, Av, Ap, Verdicts),
    msort(Verdicts, V1), clumped(V1, Comptes),
    format(user_error, "test_lot1_recuperation_impl : transitions ~q~n", [Comptes]),
    assertion(\+ memberchk(interdit(_)-_, Comptes)),
    % A4 : sur tout l'index après, une note recuperee(_) n'est portée que par une ligne compilee
    assertion(\+ ( member(lig(_, _, _, _, _, St, Rs, _), Ap), St \== compilee, memberchk(recuperee(_), Rs) )).

ligne_a_ligne(lig(N, L, Ty, Su, Ne, St0, Rs0, Fa), lig(N2, L2, Ty2, Su2, Ne2, St1, Rs1, Fa2), V) :-
    (   N-L \== N2-L2 -> V = interdit(cle(N-L))
    ;   (Ty, Su, Ne, Fa) \== (Ty2, Su2, Ne2, Fa2) -> V = interdit(i1(N-L))                          % I1
    ;   St1 \== compilee, memberchk(recuperee(_), Rs1) -> V = interdit(note_sur_ligne_non_compilee(N-L))   % PRECISIONS_1612, A4
    ;   St0 == St1, Rs0 == Rs1 -> V = inchangee(St0)
    ;   memberchk(St0, [compilee, non_prise_en_charge, invalide]) -> V = interdit(i3(N-L, St0))   % I3
    ;   St0 \== partielle -> V = interdit(statut(N-L))
    ;   memberchk(St1, [compilee, partielle]),
        findall(C, ( member(parenthese_non_lue(C), Rs0), fidelite:renvoi_biblique_sans_verset(C) ), Cs),
        findall(x, member(evenement_sans_participant(_), Rs0), Gs),
        (   Cs \== [] ; Gs \== [] ),                                                                % I2 : seules ces deux raisons
        \+ ( member(R, Rs1), memberchk(R, [detecteur_en_erreur(_, _), detecteur_en_echec(_)]) ),     % I7
        \+ ( member(parenthese_non_lue(C2), Rs1), fidelite:renvoi_biblique_sans_verset(C2) )
    ->  V = transition(St0-St1)
    ;   V = interdit(i2(N-L))
    ).

% les bornes de § 5 : toute ligne devenue compilee figure dans la liste de son composant (OEDIPAMAAS_LOT1_BORNES : le dossier des deux listes
% LOT1_candidats_F1.tsv et LOT1_candidats_L11.tsv) ; une ligne hors liste est une anomalie à expliquer, jamais un ajustement de la liste
bornes_disponibles :- comparaison_disponible, getenv('OEDIPAMAAS_LOT1_BORNES', D), D \== '',
    directory_file_path(D, 'LOT1_candidats_F1.tsv', F1), exists_file(F1), directory_file_path(D, 'LOT1_candidats_L11.tsv', F2), exists_file(F2).

% les deux index ligne à ligne (même ordre : la clé est vérifiée par l'unification de N et de L)
en_parallele([A|_], [B|_], A, B).
en_parallele([_|As], [_|Bs], A, B) :- en_parallele(As, Bs, A, B).

lire_liste_bornes(Fichier, Ps) :-
    read_file_to_string(Fichier, Str, []), split_string(Str, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    findall(N-L, ( member(Ln, Ls), split_string(Ln, "\t", " ", [Ns, Lg|_]), atom_string(N, Ns), atom_string(L, Lg), memberchk(L, [en, fr]) ), Ps0), sort(Ps0, Ps).

:- if(\+ getenv('OEDIPAMAAS_LOT1_BORNES', _)).
:- initialization(format(user_error, "test_lot1_recuperation_impl : OEDIPAMAAS_LOT1_BORNES (dossier des listes LOT1_candidats_*.tsv) absente : le test des bornes est SAUTÉ~n", [])).
:- endif.

test(bornes_du_par_5, [condition(bornes_disponibles)]) :-
    getenv('OEDIPAMAAS_LOT1_BORNES', D),
    directory_file_path(D, 'LOT1_candidats_F1.tsv', F1), directory_file_path(D, 'LOT1_candidats_L11.tsv', F2),
    lire_liste_bornes(F1, BF1), lire_liste_bornes(F2, BL11),
    index_avant_lot1(A), index_apres_lot1(P), lire_index(A, Av), lire_index(P, Ap),
    findall(N-L-Comp, ( en_parallele(Av, Ap, lig(N, L, _, _, _, St0, _, _), lig(N, L, _, _, _, compilee, Rs, _)), St0 \== compilee,
                        member(recuperee(Comp), Rs) ), Rec),
    assertion(Rec \== []),
    forall(member(N-L-Comp, Rec),
           (   Comp == f1_renvoi -> assertion(memberchk(N-L, BF1))
           ;   Comp == l11_verbe_seul -> assertion(memberchk(N-L, BL11))
           ;   assertion(fail) )),
    findall(N-L, ( member(N-L-f1_renvoi, Rec) ), RF1), findall(N-L, member(N-L-l11_verbe_seul, Rec), RL11),
    length(RF1, KF1), length(RL11, KL11), length(Rec, K),
    assertion(KF1 =< 129), assertion(KL11 =< 63), assertion(K =< 192),
    % toute ligne devenue compilee est dans Rec : aucune compilee nouvelle sans note
    findall(N-L, ( en_parallele(Av, Ap, lig(N, L, _, _, _, St0, _, _), lig(N, L, _, _, _, compilee, _, _)), St0 \== compilee ), Nouvelles),
    length(Nouvelles, KN), assertion(KN =:= K).

:- end_tests(index_avant).
