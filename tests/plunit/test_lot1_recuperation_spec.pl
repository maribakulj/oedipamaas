/*  TESTS DE SPÉCIFICATION du lot 1 de récupération constructive (chantier A), VERSION APRÈS SCISSION (16/12) : le lot proposé à la fusion ne
    contient que L11s (`evenement_sans_participant` d'un libellé réduit à un verbe seul), sans changer Q_s ni Q_n. F1 (`parenthese_non_lue`
    d'un renvoi biblique sans verset, F1-a) est RETENU : il n'est pas appliqué.

    CONVERSION DES CAS F1 (SPEC_LOT1_SCISSION_1612.md, sha256 0c931b607357b1d734b94e0bd2d13e14afae1740e41a8f9f69256fb006dcd06e ; aucun cas F1 n'est
    supprimé, chacun est converti). Une ligne dont le seul obstacle était une parenthèse « (Livre N) » RESTE `partielle` avec
    `parenthese_non_lue(C)`, comme avant le lot, et AUCUNE note `recuperee(f1_renvoi)` n'est émise. L'oracle F1-a (f1_a/1) est gardé : il ne dit plus
    ce que le lot lève, il dit quelles marques F1-a AURAIT visées (la prémisse des cas convertis) ; une marque que F1-a ne vise pas (livre hors liste,
    « 4 Samuel », nombre seul, forme composée) reste ce qu'elle était, et le test le dit aussi. Cas convertis :
      f1_levee/3 (deviennent f1_reste/3), verifier_f1_levee -> verifier_f1_reste, levee_compiler3/levee_voisins -> reste_compiler3/reste_voisins,
      reste_partielle_71C115_en, reste_partielle_71E315_voisins, levee_71E315_compiler3 (-> 71E315_compiler3_reste), reste_partielle_12A222_fr_voisins,
      tm1_renvoi_sans_verset, tm8_possessif_non_lie, tm8_temoin_sans_possessif, tm7_un_seul_cote, tm7_les_deux_cotes, f1a_espaces_normalises,
      attendu_renvoi/borne_f1 (leve -> reste_f1a), les deux générateurs de renvois (cible `leve` -> `reste_f1a`), f1_dans_l_ensemble_raison_levee
      (-> raison_reste), tm8_dans_l_ensemble, l'oracle d'index synthétique (verifier_oracle_index), levable/3 et viol/4 de la comparaison avant/après (la
      part F1 de `levable` est retirée : une ligne F1 doit être IDENTIQUE à celle d'avant, I2), note_f1_declaree (-> note_parenthese_pas_une_note).
    Les attentes F1 d'origine restent sur la branche claude/a-lot1-recuperation (commit 4c9bce2) et seront rejouées quand F1 reviendra avec ses
    détecteurs. Compte attendu après scission : compilee 11 168 -> 11 231 (+63), exactement les 63 lignes de LOT1_candidats_L11.tsv
    (lot1_index_complet ; chemin du TSV : OEDIPAMAAS_LOT1_CANDIDATS_L11, par défaut sous /home/user/donnees/etudes/compilation_A_1412/triage_1512/).

    SPÉCIFICATION. SPEC_LOT1.md (architecte formel ; copie de travail : /home/user/scratch/test-engineer_lot1/SPEC_LOT1.md,
    SHA-256 08dfacd8640891e99a1bf2b24b3a5fcd02d2fee744c62427a6b37f2d8c8a3ad7), SPEC_LOT1_PRECISIONS_1612.md et SPEC_LOT1_SCISSION_1612.md,
    citées par « § n », « F1-a », « B1 » à « B4 »,
    « C-1 », « C-2 », « I1 » à « I7 », « TM1 » à « TM8 ». Les attendus viennent de cette spécification et de rien d'autre : ni du
    code testé, ni de ses sorties. Le code n'a servi qu'à lire des interfaces (en-têtes de modules, formes des lectures
    libelles_lus:partie/7, des raisons et des notes).

    CE QUE LE FICHIER TIENT
      lot1_notes            (sans base) C-2 : recuperee(f1_renvoi) et recuperee(l11_verbe_seul) sont des notes déclarées ; une raison n'en est pas une.
      lot1_spec_f1_reel     § 4, F1 (converti : F1 non appliqué) : les lignes de l'index réel (base OEDIPAMAAS_BASE) dont la parenthèse reste une raison, la ligne
                            restant partielle, sans note, sur compiler/3 puis compiler_avec_voisins/3 (statut, raisons, notes).
      lot1_spec_l11s_reel   § 4, L11s : la garde levée, la garde qui reste (B1, B2), la garde qui reste par collision (B4).
      lot1_tm_synthetiques  TM1 à TM4, TM7, TM8 sur des lectures écrites à la main (partie/7 remplacée le temps du test), et deux générateurs à
                            graine (marques de renvoi ; formes verbales), l'oracle étant l'expression de F1-a et les conditions B1 à B3 écrites ici.
      lot1_ensemble_synthetique  TM5, TM6, I1 à I3, I6, B4 dans les deux sens : un index synthétique (une base réduite, liens symboliques vers la vraie base, avec un
                            libelles_lus écrit ici) compilé par la VRAIE commande outils/requetes/compiler_tout.pl (--sans-registre) : c'est le
                            seul endroit qui décide « sur l'ensemble » (§ 1.2, B4), sans supposer quel prédicat l'implémente.
      lot1_avant_apres_reduit    (variable OEDIPAMAAS_INDEX_AVANT_LOT1) Q_s et Q_n des cas du § 4 égales à celles de l'index d'AVANT le lot.
      lot1_index_complet    (variables OEDIPAMAAS_INDEX_AVANT_LOT1 et OEDIPAMAAS_INDEX_APRES_LOT1) I1 à I3, I6 sur toutes les lignes de deux index ;
                            compilee +63 exactement (les 63 lignes de LOT1_candidats_L11.tsv), aucune note f1_renvoi.
      lot1_generateurs      deux générateurs à graine (marques de renvoi ; formes verbales) et les bornes de F1-a.
      lot1_tm1_marque_main_hors_f1a  une marque facultatif("… 22:1-3") écrite à la main : la ligne reste partielle (précisions du 16/12, A2 ; inchangé par la scission).
    Un groupe dont la condition est fausse est SAUTÉ AVEC UN AVERTISSEMENT sur la sortie d'erreur (jamais de saut silencieux).

    GRAINES. Les générateurs ont une graine fixée (20261216) ET une graine variable : OEDIPAMAAS_GRAINE (entier), sinon tirée de l'horloge ; elle est
    écrite sur la sortie d'erreur, et OEDIPAMAAS_GRAINE=<valeur écrite> la rejoue.

    LECTURE DES RÉSULTATS. Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster (rôle : ingénieur de tests).  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/libelles_iconclass', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(pcre)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(yall)).
:- encoding(utf8).

% libelles_lus:partie/7 est remplacée, le temps d'un test, par des lectures écrites à la main : le prédicat doit être dynamique AVANT que la
% base le charge (le fichier libelles_lus.pl en ajoute alors les clauses)
:- dynamic libelles_lus:partie/7.
:- dynamic base_chargee/0, memo_ensemble/2, memo_avant/3.

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ================================================================================================================================
% La base : conditions, avertissements (jamais de saut silencieux), chargement
% ================================================================================================================================

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    directory_file_path(B, 'libelles_lus.pl', FL), exists_file(FL),
    directory_file_path(B, 'definitions_index.pl', FD), exists_file(FD),
    !.

index_avant(P) :- getenv('OEDIPAMAAS_INDEX_AVANT_LOT1', P), P \== '', exists_file(P).
index_apres(P) :- getenv('OEDIPAMAAS_INDEX_APRES_LOT1', P), P \== '', exists_file(P).
avant_disponible :- base_disponible, index_avant(_).
deux_index_disponibles :- index_avant(_), index_apres(_).

:- initialization(avertir_des_groupes_sautes).
avertir_des_groupes_sautes :-
    (   base_disponible -> true
    ;   format(user_error, "test_lot1_recuperation_spec : ATTENTION : OEDIPAMAAS_BASE absente ou incomplete (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl, definitions_index.pl) : les groupes spec_f1_reel, spec_l11s_reel, tm_synthetiques, ensemble_synthetique sont SAUTES~n", []) ),
    (   avant_disponible -> true
    ;   format(user_error, "test_lot1_recuperation_spec : ATTENTION : OEDIPAMAAS_INDEX_AVANT_LOT1 (requetes_index.pl produit AVANT le lot, a la meme base) absente : le groupe lot1_avant_apres_reduit est SAUTE~n", []) ),
    (   deux_index_disponibles -> true
    ;   format(user_error, "test_lot1_recuperation_spec : ATTENTION : OEDIPAMAAS_INDEX_AVANT_LOT1 et OEDIPAMAAS_INDEX_APRES_LOT1 absentes : le groupe lot1_index_complet est SAUTE~n", []) ).

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        charger_fichier(Base, requetes_index),                      % l'index de la base : l'univers de B4 pour compiler_avec_voisins/3 (précisions du 16/12, A1)
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        base_declaree_sans_registre,                               % C14 est hors du lot : l'absence du registre est DÉCLARÉE (compiler_avec_voisins/3)
        graines,
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% une base « sans registre » déclarée : un dossier qui ne contient que l'empreinte déclarant sans_registre (fidelite:charger_registre_de_la_base/1)
base_declaree_sans_registre :-
    tmp_file(lot1_sans_registre, D), make_directory(D),
    directory_file_path(D, 'requetes_index.code.empreinte', E),
    setup_call_cleanup(open(E, write, S, [encoding(utf8)]),
                       format(S, "code_produit(2,requetes_index,a,b,[],[],[sans_registre]).~n", []), close(S)),
    fidelite:charger_registre_de_la_base(D),
    delete_directory_and_contents(D).

% ================================================================================================================================
% Les compilations en direct : compiler/3 puis compiler_avec_voisins/3 ; les lectures synthétiques
% ================================================================================================================================

compiler3(N, L, C) :- once(requetes_iconclass:compiler(N, L, C)).
voisins(N, L, C) :- once(requetes_iconclass:compiler_avec_voisins(N, L, C)).

% raisons : les propres (hors notes) et les notes
propres(Rs, Ps) :- exclude(analyse_corrigee:note, Rs, Ps).
notes_de(Rs, Ns) :- include(analyse_corrigee:note, Rs, Ns).
recuperees(Rs, Ns) :- findall(R, ( member(R, Rs), R = recuperee(_) ), Ns).

raison_nom(Rs, Nom) :- member(R, Rs), functor(R, Nom, _), !.
a_raison(Rs, Nom) :- member(R, Rs), functor(R, Nom, _), !.
a_parenthese(Rs, C) :- memberchk(parenthese_non_lue(C), Rs).
a_garde_verbe(Rs) :- member(evenement_sans_participant(_), Rs), !.
a_garde_verbe_de(C) :- c_raisons(C, Rs), a_garde_verbe(Rs).

% Les lectures synthétiques. Un mot : w(Forme, Lemme, Upos, Traits, Tete, Dep) ; positions calculées (une espace avant chaque mot,
% sauf avant la ponctuation).
mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F
    ;   memberchk(F, [',', ';', ':', '.', ')']) -> Deb = Prec, Txt = F
    ;   Deb is Prec + 1, atom_concat(' ', F, Txt)
    ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

% partie_synth(+N, +L, +Mots, +Marques, -Partie)
partie_synth(N, L, Ws, Marques, partie(N, L, 1, propre, Net, Marques, [phrase(Ms)])) :- mots_lus(Ws, Net, Ms).

% sous_lectures(+Parties, :But) : remplace les parties lues des lignes (N, L) des Parties par celles-ci, exécute But une fois, restaure (toujours)
sous_lectures(Parties, But) :-
    findall(N-L, ( member(P0, Parties), ( P0 = partie(N, L, _, _, _, _, _) ; P0 = sans(N, L) ) ), Ks0), sort(Ks0, Ks),
    findall(partie(N, L, A, B, C, D, E), ( member(N-L, Ks), libelles_lus:partie(N, L, A, B, C, D, E) ), Anciennes),
    setup_call_cleanup(
        ( forall(member(N-L, Ks), retractall(libelles_lus:partie(N, L, _, _, _, _, _))),
          forall(( member(P, Parties), P = partie(_, _, _, _, _, _, _) ), assertz(libelles_lus:P)) ),
        once(But),
        ( forall(member(N-L, Ks), retractall(libelles_lus:partie(N, L, _, _, _, _, _))),
          forall(member(P, Anciennes), assertz(libelles_lus:P)) )).

% les lectures de la base réelle d'une ligne (données lues, pas une sortie du moteur)
partie_reelle(N, L, partie(N, L, 1, O, Net, Ms, Ph)) :- libelles_lus:partie(N, L, 1, O, Net, Ms, Ph).

% ------------------------------------------------------------------------------------------------------------------------------
% Les graines
% ------------------------------------------------------------------------------------------------------------------------------

graine_fixee(20261216).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(lot1_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T) mod 100000000, nb_setval(lot1_graine_tiree, S)
    ).
graines :-
    graine_fixee(F), graine_variable(V),
    format(user_error, "test_lot1_recuperation_spec : graine fixee ~d ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [F, V, V]).
avec_graine(S, But) :- set_random(seed(S)), call(But).
:- meta_predicate avec_graine(+, 0), sous_lectures(+, 0).

% accesseurs d'une compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille)
c_type(compilation(_, _, T, _, _, _, _, _), T).
c_suff(compilation(_, _, _, S, _, _, _, _), S).
c_nec(compilation(_, _, _, _, Ne, _, _, _), Ne).
c_statut(compilation(_, _, _, _, _, St, _, _), St).
c_raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).
c_famille(compilation(_, _, _, _, _, _, _, Fa), Fa).
c_requetes(C, t(T, S, Ne, Fa)) :- c_type(C, T), c_suff(C, S), c_nec(C, Ne), c_famille(C, Fa).

% ================================================================================================================================
% Les oracles écrits ici, d'après la spécification
% ================================================================================================================================

% F1-a : C, espaces normalisés, vérifie en entier ^(?:[1-3] ?)?(?:Livres)\.? +[0-9]+(?:-[0-9]+)*$ ; Livres = fidelite:livres/1 (C7), sans ajout
normaliser_espaces(C, N) :-
    atom_string(A, C), atomic_list_concat(Ws0, ' ', A), exclude(==(''), Ws0, Ws), atomic_list_concat(Ws, ' ', N).
f1_a(C) :-
    normaliser_espaces(C, N),
    fidelite:livres(Ls), atomic_list_concat(Ls, '|', Alt),
    atomic_list_concat(['^(?:[1-3] ?)?(?:', Alt, ')\\.? +[0-9]+(?:-[0-9]+)*$'], Re),
    re_match(Re, N).
% la parenthèse « chapitre:verset » est déjà un renvoi ([F] § 3.3 ; spec § 0, F1 : `[0-9]+[:,.][0-9]`) : elle n'est jamais une raison
deja_renvoi(C) :- re_match("[0-9]+[:,.][0-9]", C).

% B2 pour un mot : en : VerbForm=Part, Tense=Pres, forme en « ing », minuscule ; fr : VerbForm=Inf ; Voice absent ; VERB, tête 0, root
b2(L, mot(1, F, _Lm, 'VERB', Traits, 0, root, _, _)) :-
    \+ memberchk('Voice'=_, Traits),
    atom_chars(F, [C0|_]), char_type(C0, lower),
    (   L == en -> memberchk('VerbForm'='Part', Traits), memberchk('Tense'='Pres', Traits), sub_atom(F, _, 3, 0, ing)
    ;   L == fr -> memberchk('VerbForm'='Inf', Traits)
    ).
% B1 + B2 sur une partie lue : une seule partie, sans marque, une phrase d'un seul mot
b1_b2(N, L) :-
    findall(p(R, O, Net, Ms, Ph), libelles_lus:partie(N, L, R, O, Net, Ms, Ph), [p(1, propre, _, [], [phrase([M])])]),
    b2(L, M).
lemme_unique(N, L, Lm) :- libelles_lus:partie(N, L, 1, propre, _, [], [phrase([mot(1, _, Lm, _, _, _, _, _, _)])]).

% la suffisante d'un verbe seul (B3), à un renommage des variables près : une seule variable
suffisante_verbe(N, Lm, requete(N, evenement(v(V), Lm))) :- atom(V).

% I7 : aucun détecteur en erreur ou en échec
sans_erreur_de_detecteur(C) :-
    c_raisons(C, Rs),
    \+ ( member(R, Rs), ( R = detecteur_en_erreur(_, _) ; R = detecteur_en_echec(_) ) ).

% les raisons que C-1 (C1 à C14, R1 à R5, C8, C9) peut ajouter : le vocabulaire fermé de la compilation ; les deux gardes levées n'en font pas partie
raison_de_detecteur(R) :-
    functor(R, F, _),
    memberchk(F, [ coordination_non_resolue, non_couvert, sujet_du_genre_non_representable, difference_non_lue, contexte_coupe,
                   exclusion_non_representee, residuel_non_represente, reference_textuelle, collision_de_soeurs, divergence_des_langues,
                   possessif_non_lie, groupe_lu_comme_union, defaut_de_ressource, defaut_de_ressource_importe ]).

% la cohérence d'une compilation après le lot (C-2) : statut compilee <=> aucune raison propre ; la note recuperee(Nom) seulement sur une compilee
% (lecture : « récupérée » ne se dit que d'une ligne devenue compilee) ; une seule note du lot au plus, jamais les deux
coherente_apres_lot(C) :-
    c_statut(C, St), c_raisons(C, Rs), propres(Rs, Ps), recuperees(Rs, Nt),
    sans_erreur_de_detecteur(C),
    (   St == compilee -> Ps == [] ; true ),
    (   Ps == [], St == partielle -> fail ; true ),                     % partielle sans raison propre : une compilation incohérente
    (   St \== compilee -> Nt == [] ; length(Nt, K), K =< 1 ).

% ligne compilee récupérée : propres vides, la note attendue une fois
recuperee_par(C, Note) :-
    c_statut(C, compilee), c_raisons(C, Rs), propres(Rs, []), recuperees(Rs, [Note]).

% ================================================================================================================================
% notes : C-2
% ================================================================================================================================

:- begin_tests(lot1_notes).
% positif : la note du lot est déclarée dans analyse_corrigee:note/1 (une note ne change pas le statut)
test(note_l11_declaree) :- assertion(analyse_corrigee:note(recuperee(l11_verbe_seul))).
% conversion de note_f1_declaree (F1 non appliqué) : la déclaration de recuperee(f1_renvoi) n'est ni exigée ni interdite ici (son ÉMISSION est interdite : spec_f1_reel,
% index_complet) ; ce qui reste vrai de F1 : la parenthèse non lue est une raison propre, jamais une note, F1-a-conforme ou non
test(note_parenthese_pas_une_note, [forall(member(C, ["Genesis 15", "Genèse 15", "1 Samuel 24", "Hesiod 3", "11 novembre"]))]) :-
    assertion(\+ analyse_corrigee:note(parenthese_non_lue(C))).
% négatif : une raison propre n'est pas une note (sinon la levée changerait ce que les outils de mesure comptent)
test(les_gardes_levees_ne_sont_pas_des_notes) :-
    assertion(\+ analyse_corrigee:note(parenthese_non_lue("Genesis 15"))),
    assertion(\+ analyse_corrigee:note(evenement_sans_participant(v_1_1))),
    assertion(\+ analyse_corrigee:note(divergence_des_langues)).
% cas limite : les deux notes sont distinctes, et sans argument ce n'est pas la note
test(les_deux_notes_sont_distinctes_et_ont_un_argument) :-
    assertion(recuperee(f1_renvoi) \== recuperee(l11_verbe_seul)),
    assertion(\+ analyse_corrigee:note(recuperee)).
:- end_tests(lot1_notes).

% ================================================================================================================================
% § 4, F1 : les lignes de l'index réel
% ================================================================================================================================

% f1_reste(Notation, Langue, Contenu de la marque) : les lignes que F1-a aurait levées (SPEC_LOT1.md § 4, cas « la raison est levée ») ; après scission, F1 n'étant pas
% appliqué, la parenthèse reste une raison, la ligne reste partielle, sans note
f1_reste('71C118', en, "Genesis 15").
f1_reste('71C118', fr, "Genèse 15").
f1_reste('12A221', fr, "Lévitique 13-14").
f1_reste('71H23', en, "1 Samuel 24").
f1_reste('71O91', fr, "Ézéchiel 1-3").
f1_reste('71P54', fr, "Daniel 10-12").

canal(compiler3, N, L, C) :- compiler3(N, L, C).
canal(voisins, N, L, C) :- voisins(N, L, C).

% la marque est bien dans la lecture de la base (la prémisse du cas, sans quoi le test serait vide)
marque_reelle(N, L, C) :- libelles_lus:partie(N, L, _, _, _, Ms, _), memberchk(facultatif(C), Ms), !.

% une parenthèse que F1-a aurait levée, F1 n'étant pas appliqué : la raison parenthese_non_lue(C) reste ; la ligne reste partielle ; aucune note du lot
verifier_f1_reste(Canal, N, L, Cont) :-
    assertion(marque_reelle(N, L, Cont)),
    assertion(f1_a(Cont)),                                     % prémisse : la marque vérifie F1-a (oracle écrit ici) ; F1 non appliqué, elle n'est pas levée
    canal(Canal, N, L, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, Cont)),
    assertion(coherente_apres_lot(C)),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])),
    assertion(\+ memberchk(recuperee(f1_renvoi), Rs)),
    assertion(\+ memberchk(recuperee(l11_verbe_seul), Rs)).

:- begin_tests(lot1_spec_f1_reel, [condition(base_disponible), setup(charger_la_base)]).
% positif (compiler/3) puis (compiler_avec_voisins/3)
test(reste_compiler3, [forall(f1_reste(N, L, C))]) :- verifier_f1_reste(compiler3, N, L, C).
test(reste_voisins, [forall(f1_reste(N, L, C))]) :- verifier_f1_reste(voisins, N, L, C).

% 71C115 en : la garde non_lie reste (et la scène) ; la parenthèse reste aussi (F1 non appliqué) ; le livre ne devient pas un type
test(reste_partielle_71C115_en, [forall(member(Canal, [compiler3, voisins]))]) :-
    canal(Canal, '71C115', en, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, "Genesis 13")),
    assertion(c_statut(C, partielle)),
    assertion(( member(non_lie(_), Rs) )),
    assertion(recuperees(Rs, [])),
    c_suff(C, S), term_to_atom(S, A),
    assertion(\+ sub_atom(A, _, _, _, 'enesis')),
    assertion(\+ sub_atom(A, _, _, _, 'ENESIS')).
% 71E315 en et fr : C9 monotone (compiler_avec_voisins/3) : la divergence retient les deux côtés ; la parenthèse de chaque côté reste (F1 non appliqué)
test(reste_partielle_71E315_voisins, [forall(member(L-Cont, [en-"Numbers 13-14", fr-"Nombres 13-14"]))]) :-
    voisins('71E315', L, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, Cont)),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(divergence_des_langues, Rs)),
    assertion(recuperees(Rs, [])).
test('71E315_compiler3_reste', [forall(member(L-Cont, [en-"Numbers 13-14", fr-"Nombres 13-14"]))]) :-
    compiler3('71E315', L, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, Cont)),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])),
    assertion(coherente_apres_lot(C)).
% 12A222 fr : « Lévitique 15 », divergence ; la parenthèse reste
test(reste_partielle_12A222_fr_voisins) :-
    voisins('12A222', fr, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, "Lévitique 15")),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(divergence_des_langues, Rs)),
    assertion(recuperees(Rs, [])).
% 43A1453 fr : « 11 novembre » n'est pas un livre : la raison reste, aucune note
test(reste_43A1453_fr_pas_un_livre, [forall(member(Canal, [compiler3, voisins]))]) :-
    assertion(marque_reelle('43A1453', fr, "11 novembre")),
    assertion(\+ f1_a("11 novembre")),
    canal(Canal, '43A1453', fr, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, "11 novembre")),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])).
:- end_tests(lot1_spec_f1_reel).

% ================================================================================================================================
% § 4, L11s : les lignes de l'index réel
% ================================================================================================================================

l11_levee('31B62321', en). l11_levee('31A61', fr). l11_levee('43B141', en). l11_levee('43B141', fr).
l11_levee('46B411', en). l11_levee('46B411', fr). l11_levee('47I131', fr). l11_levee('31E1', en). l11_levee('31E1', fr).

% la garde reste : B1 ou B2 (le verbe nu ne remplit pas les conditions de la lecture)
l11_reste_b1b2('92G6', en).        % B2 : VerbForm=Fin, majuscule
l11_reste_b1b2('49D433', en).      % B2 : « parallelepiped »
l11_reste_b1b2('47A211', fr).      % B2 : participe
l11_reste_b1b2('41D4261', en).     % B2 : forme de base
l11_reste_b1b2('31A2734', fr).     % B1, B2 : « être tiré »
l11_reste_b1b2('31E231312', en).   % B1 : deux mots
l11_reste_b1b2('11Q733', fr).      % B1 : la marque « (en général) »

% la garde reste : B4 (une autre notation de même langue a la même suffisante)
l11_reste_b4('47I131', en).        % 47I2122 « sow »
l11_reste_b4('41C11', en).         % 92G6, mal lu
l11_reste_b4('33B32', en).         % 31A2744, 46C13186
l11_reste_b4('31A2714', fr).
l11_reste_b4('31A2721', fr).

:- begin_tests(lot1_spec_l11s_reel, [condition(base_disponible), setup(charger_la_base)]).
% positif : la garde est levée (compiler_avec_voisins/3) ; la lecture remplit B1 et B2 (prémisse, oracle écrit ici)
test(garde_levee_voisins, [forall(l11_levee(N, L))]) :-
    assertion(b1_b2(N, L)),
    voisins(N, L, C), c_raisons(C, Rs), c_statut(C, St), propres(Rs, Ps),
    assertion(\+ a_garde_verbe(Rs)),
    assertion(coherente_apres_lot(C)),
    (   Ps == [] -> assertion(St == compilee), assertion(recuperee_par(C, recuperee(l11_verbe_seul)))
    ;   assertion(St == partielle), assertion(recuperees(Rs, []))
    ),
    assertion(\+ memberchk(recuperee(f1_renvoi), Rs)).
% Q_s : B3, exactement requete(N, evenement(v(V), Lemme)), le lemme du mot ; Q_n : la même condition (§ 2 : 46B411)
test(requetes_du_verbe_seul, [forall(l11_levee(N, L))]) :-
    lemme_unique(N, L, Lm),
    voisins(N, L, C), c_suff(C, S), c_nec(C, Ne), c_type(C, T),
    assertion(suffisante_verbe(N, Lm, S)),
    assertion(Ne == S),
    assertion(T == scene).
% la valeur absolue de § 2
test(requetes_46B411_fr_du_paragraphe_2) :-
    voisins('46B411', fr, C),
    assertion(c_suff(C, requete('46B411', evenement(v(v_1_1), acheter)))),
    assertion(c_nec(C, requete('46B411', evenement(v(v_1_1), acheter)))).
% compiler/3, seul, ne lève JAMAIS la garde L11s (B4 porte sur l'ensemble ; précisions du 16/12, A1) : pour une ligne B1 à B3, exactement le statut et les raisons
% d'avant : partielle, garde présente, aucune note ; Q_s et Q_n sont celles du verbe seul
test(compiler3_seul_garde_gardee, [forall(l11_levee(N, L))]) :-
    lemme_unique(N, L, Lm),
    compiler3(N, L, C), c_raisons(C, Rs),
    c_suff(C, S), assertion(suffisante_verbe(N, Lm, S)),
    assertion(c_statut(C, partielle)), assertion(a_garde_verbe(Rs)), assertion(Rs == [evenement_sans_participant(v_1_1)]),
    assertion(recuperees(Rs, [])).
% univers de B4 indisponible pour compiler_avec_voisins/3 (base sans index) : la garde reste avec ses raisons d'avant, aucune exception ne sort, et le cas est
% journalisé sur la sortie d'erreur (jamais silencieux). Un processus swipl, sur une base réduite SANS requetes_index.
test(univers_indisponible_la_garde_reste) :-
    base_sans_index(Dossier),
    lancer_sans_univers(Dossier, 'laughing', Sortie, Err),
    catch(delete_directory_and_contents(Dossier), _, true),
    assertion(sub_string(Sortie, _, _, _, "resultat(")),               % le but a réussi : pas d'exception
    assertion(\+ sub_string(Sortie, _, _, _, "exception")),
    assertion(sub_string(Sortie, _, _, _, "evenement_sans_participant")),
    assertion(\+ sub_string(Sortie, _, _, _, "recuperee")),
    assertion(sub_string(Sortie, _, _, _, "partielle")),
    sans_avertissements_de_chargement(Err, Utile),
    assertion(Utile \== "").                                            % journalisé : la sortie d'erreur dit quelque chose
% négatif B1, B2 : la garde reste, avec compiler/3 et avec compiler_avec_voisins/3 ; la lecture ne remplit pas B1 + B2 (prémisse)
test(garde_reste_b1_b2, [forall(( l11_reste_b1b2(N, L), member(Canal, [compiler3, voisins]) ))]) :-
    assertion(\+ b1_b2(N, L)),
    canal(Canal, N, L, C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])).
% négatif B4 (collision globale, d'après l'index entier) : la lecture remplit B1 et B2, mais la garde reste (compiler_avec_voisins/3)
test(garde_reste_b4, [forall(l11_reste_b4(N, L))]) :-
    assertion(b1_b2(N, L)),
    voisins(N, L, C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])).
% 47I131 : B4 dépend de la langue : la ligne fr est levée, la ligne en reste (47I2122 « sow » a la même suffisante en anglais)
test(b4_par_langue_47I131) :-
    assertion(lemme_unique('47I2122', en, sow)), assertion(lemme_unique('47I131', en, sow)), assertion(lemme_unique('47I131', fr, semer)),
    voisins('47I131', fr, Cfr), voisins('47I131', en, Cen),
    assertion(\+ a_garde_verbe_de(Cfr)), assertion(a_garde_verbe_de(Cen)).
:- end_tests(lot1_spec_l11s_reel).

% ================================================================================================================================
% Les lectures synthétiques (tests métamorphiques TM1 à TM4, TM7, TM8)
% ================================================================================================================================

% « Abraham praying » / « Abraham priant » : un participant, un événement ; la notation d'accueil est une scène réelle (type, contexte)
notation_abraham('71C115').
abraham_mots(en, [w('Abraham', 'Abraham', 'PROPN', ['Number'='Sing'], 2, nsubj), w(praying, pray, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)]).
abraham_mots(fr, [w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(priant, prier, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)]).

abraham_parties(MarqueEn, MarqueFr, [PEn, PFr]) :-
    notation_abraham(N),
    abraham_mots(en, WEn), abraham_mots(fr, WFr),
    partie_synth(N, en, WEn, MarqueEn, PEn), partie_synth(N, fr, WFr, MarqueFr, PFr).

% la compilation de la ligne (N, L) sous des lectures : compiler/3 ou compiler_avec_voisins/3
sous(Parties, Canal, N, L, C) :- sous_lectures(Parties, canal(Canal, N, L, C)).

% la même compilation sans marque (la base des tests métamorphiques)
base_abraham(Canal, L, C) :-
    abraham_parties([], [], Ps), notation_abraham(N), sous(Ps, Canal, N, L, C).
avec_marques_abraham(Canal, MEn, MFr, L, C) :-
    abraham_parties(MEn, MFr, Ps), notation_abraham(N), sous(Ps, Canal, N, L, C).

% les marques que le lecteur des libellés tire de « Abraham praying (P) » : pretraiter/3, jamais écrites à la main (un renvoi « 22:1-3 » y est la
% marque `renvoi`, et non un facultatif)
marques_de(Parenthese, Marques) :-
    format(string(T), "Abraham praying (~s)", [Parenthese]),
    libelles_iconclass:pretraiter(T, _Net, Marques).
avec_parentheses(Canal, PEn, PFr, L, C) :-
    marques_de(PEn, MEn), marques_de(PFr, MFr),
    avec_marques_abraham(Canal, MEn, MFr, L, C).

% ------------------------------------------------------------------------------------------------------------------------------
% Les verbes seuls (communs aux tests métamorphiques et aux générateurs)
% ------------------------------------------------------------------------------------------------------------------------------

notation_verbe('31B62321').
verbe_mot(F, Lm, Traits, w(F, Lm, 'VERB', Traits, 0, root)).
gerondif_en(Lm, F, w(F, Lm, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)).
verbe_parties(Ws, L, Marques, [P, sans(N, Autre)]) :-
    notation_verbe(N), ( L == en -> Autre = fr ; Autre = en ),
    partie_synth(N, L, Ws, Marques, P).
verbe_compile(Ws, L, Marques, C) :-
    verbe_parties(Ws, L, Marques, Ps), notation_verbe(N), sous(Ps, voisins, N, L, C).

marques_texte(Texte, Marques) :- libelles_iconclass:pretraiter(Texte, _, Marques).

:- begin_tests(lot1_tm_synthetiques, [condition(base_disponible), setup(charger_la_base)]).

% prémisse de TM1 (vraie avant comme après le lot) : « Abraham praying » est compilee, sans raison propre
test(tm1_base_compilee, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    base_abraham(Canal, L, C),
    assertion(c_statut(C, compilee)), c_raisons(C, Rs), assertion(propres(Rs, [])).

% TM1 (converti, F1 non appliqué) : la parenthèse « (Genesis 22) » (renvoi sans verset), lue comme le fait le lecteur des libellés
% (libelles_iconclass:pretraiter/3 : la marque est facultatif("Genesis 22")), rend la ligne partielle comme avant le lot : la seule raison propre est
% parenthese_non_lue(C), les requêtes sont inchangées, aucune note
test(tm1_renvoi_sans_verset, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    base_abraham(Canal, L, C0),
    ( L == en -> Cont = "Genesis 22" ; Cont = "Genèse 22" ),
    avec_parentheses(Canal, "Genesis 22", "Genèse 22", L, C),
    assertion(c_statut(C, partielle)),
    c_raisons(C, R), propres(R, P), assertion(P == [parenthese_non_lue(Cont)]),
    c_requetes(C0, Q0), c_requetes(C, Q), assertion(Q == Q0),
    assertion(recuperees(R, [])).
% TM1 : « (Genesis 22:1-3) » est déjà un renvoi (le lecteur en fait la marque `renvoi`, hors définition) : AUCUN changement, pas même une note
test(tm1_renvoi_avec_verset_inchange, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    base_abraham(Canal, L, C0),
    avec_parentheses(Canal, "Genesis 22:1-3", "Genèse 22:1-3", L, C),
    assertion(C == C0).
% TM1 : « (Genesis) » sans numéro rend la ligne partielle (parenthese_non_lue)
test(tm1_livre_sans_numero_partielle, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    base_abraham(Canal, L, C0),
    ( L == en -> M = "Genesis" ; M = "Genèse" ),
    avec_parentheses(Canal, "Genesis", "Genèse", L, C),
    assertion(c_statut(C, partielle)), c_raisons(C, R), assertion(a_parenthese(R, M)), assertion(recuperees(R, [])),
    c_requetes(C0, Q0), c_requetes(C, Q), assertion(Q == Q0).

% TM2 : un livre hors de fidelite:livres/1 : la raison reste
test(tm2_livre_hors_liste, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    fidelite:livres(Ls), assertion(\+ memberchk('Hesiod', Ls)), assertion(\+ memberchk('Hésiode', Ls)),
    ( L == en -> M = "Hesiod 3" ; M = "Hésiode 3" ),
    avec_parentheses(Canal, "Hesiod 3", "Hésiode 3", L, C),
    assertion(c_statut(C, partielle)), c_raisons(C, R), assertion(a_parenthese(R, M)), assertion(recuperees(R, [])).
% F1-c : un nombre seul n'est pas un renvoi : « (11) » est lue comme le numéro 11 ; la ligne n'est pas touchée par F1 (aucune note, même résultat que sans la parenthèse)
test(f1c_nombre_seul_non_vise, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    assertion(\+ f1_a("11")),
    base_abraham(Canal, L, C0),
    avec_parentheses(Canal, "11", "11", L, C),
    assertion(C == C0).
% F1-c, § 4 : « the Twelve Labours: (11) » (synthétique) reste partielle, sans note du lot
test(f1c_twelve_labours, [forall(member(Canal, [compiler3, voisins]))]) :-
    notation_abraham(N),
    libelles_iconclass:pretraiter('the Twelve Labours: (11)', Net, Ms),
    Ws = [ w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 3, det),
           w('Twelve', twelve, 'NUM', ['NumForm'='Word', 'NumType'='Card'], 3, nummod),
           w('Labours', 'Labours', 'PROPN', ['Number'='Plur'], 0, root),
           w(:, :, 'PUNCT', [], 3, punct) ],
    partie_synth(N, en, Ws, Ms, P), assertion(P = partie(_, _, _, _, Net, _, _)),
    sous_lectures([P, sans(N, fr)], canal(Canal, N, en, C)),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])).
% F1-a : une forme composée avec espace (« Judges 6-8, 12 ») n'est pas visée
test(f1a_forme_composee_non_visee, [forall(member(Canal, [compiler3, voisins]))]) :-
    assertion(\+ f1_a("Judges 6-8, 12")), assertion(\+ deja_renvoi("Judges 6-8, 12")),
    avec_parentheses(Canal, "Judges 6-8, 12", "Juges 6-8, 12", en, C),
    assertion(c_statut(C, partielle)), c_raisons(C, R), assertion(a_parenthese(R, "Judges 6-8, 12")), assertion(recuperees(R, [])).

% TM8 (converti) : le reste de la lecture porte un possessif non lié et la parenthèse « (Genesis 17) » : F1 non appliqué, la ligne reste partielle avec
% parenthese_non_lue(C), comme avant le lot ; aucune note. La spécification d'après scission n'exige PAS que C10 s'ajoute à la parenthèse (elle ne le dit
% pas : C10 est la raison de la ligne quand la parenthèse est levée, ce qui n'arrive plus) : la présence de possessif_non_lie(his) n'est ni exigée ni interdite ici ;
% le détecteur C10 lui-même est couvert par tm8_premisse_possessif_sans_parenthese (sans parenthèse)
test(tm8_possessif_non_lie, [forall(member(Canal, [compiler3, voisins]))]) :-
    notation_abraham(N),
    Ws = [ w(his, his, 'PRON', ['Case'='Gen', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss'),
           w(covenant, covenant, 'NOUN', ['Number'='Sing'], 0, root),
           w(with, with, 'ADP', [], 4, case),
           w('Abraham', 'Abraham', 'PROPN', ['Number'='Sing'], 2, nmod) ],
    marques_de("Genesis 17", Ms),
    partie_synth(N, en, Ws, Ms, PEn),
    sous_lectures([PEn, sans(N, fr)], canal(Canal, N, en, C)),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(a_parenthese(Rs, "Genesis 17")),
    assertion(recuperees(Rs, [])).
% TM8 (témoin, converti) : le même libellé sans possessif : la parenthèse non levée suffit à retenir la ligne : partielle, parenthese_non_lue seule, aucune note
test(tm8_temoin_sans_possessif, [forall(member(Canal, [compiler3, voisins]))]) :-
    avec_parentheses(Canal, "Genesis 17", "Genèse 17", en, C),
    c_raisons(C, Rs), propres(Rs, Ps),
    assertion(c_statut(C, partielle)),
    assertion(Ps == [parenthese_non_lue("Genesis 17")]),
    assertion(recuperees(Rs, [])).

% TM8 (prémisse, vraie avant et après le lot) : sans la parenthèse, le même libellé est partiel par C10
test(tm8_premisse_possessif_sans_parenthese, [forall(member(Canal, [compiler3, voisins]))]) :-
    possessif_parties([], Ps), notation_abraham(N),
    sous(Ps, Canal, N, en, C),
    c_raisons(C, Rs), assertion(c_statut(C, partielle)), assertion(memberchk(possessif_non_lie(his), Rs)).

% ------------------------------------------------------------------------------------------------------------------------------
% TM3, TM4 : L11s sur un verbe seul (« laughing » ; compiler_avec_voisins/3, qui décide B4)
% ------------------------------------------------------------------------------------------------------------------------------

% la base de TM3 et TM4 : « laughing » seul, sans autre notation concurrente dans l'index chargé (prémisse vérifiée sur la base)
test(tm3_premisse_aucune_concurrente_laugh) :-
    notation_verbe(N),
    assertion(\+ ( libelles_lus:partie(M, en, 1, propre, _, [], [phrase([mot(1, _, laugh, 'VERB', _, 0, root, _, _)])]), M \== N )).

test(tm3_verbe_seul_leve) :-
    gerondif_en(laugh, laughing, W), verbe_compile([W], en, [], C),
    notation_verbe(N),
    assertion(c_suff(C, requete(N, evenement(v(_), laugh)))),
    assertion(recuperee_par(C, recuperee(l11_verbe_seul))).
% TM3 : un deuxième mot (B1) : la garde revient
test(tm3_mot_ajoute_la_garde_revient, [forall(member(Autre, [loudly, child]))]) :-
    gerondif_en(laugh, laughing, W1),
    (   Autre == loudly -> W2 = w(loudly, loudly, 'ADV', [], 1, advmod)
    ;   W2 = w(child, child, 'NOUN', ['Number'='Sing'], 1, nmod) ),
    verbe_compile([W1, W2], en, [], C),
    c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])).
% B1 : une marque (« (in general) ») : la garde revient
test(b1_une_marque_la_garde_revient) :-
    gerondif_en(laugh, laughing, W), marques_texte("laughing (in general)", Ms),
    verbe_compile([W], en, Ms, C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)), assertion(recuperees(Rs, [])).
% TM4 : la forme de base, un participe passé, une majuscule, Voice, un gérondif étiqueté VerbForm=Ger : la garde revient
test(tm4_autre_forme_la_garde_revient, [forall(tm4_forme(_Nom, W))]) :-
    verbe_compile([W], en, [], C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])).
% B2 en français : l'infinitif seul est levé ; un participe présent, un participe passé, une majuscule : la garde revient
test(b2_fr_infinitif_leve_autres_non) :-
    notation_verbe(N),
    Inf = w(rire, rire, 'VERB', ['VerbForm'='Inf'], 0, root),
    verbe_compile([Inf], fr, [], C), assertion(recuperee_par(C, recuperee(l11_verbe_seul))),
    assertion(c_suff(C, requete(N, evenement(v(_), rire)))),
    forall(member(Autre, [ w(riant, rire, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root),
                           w(ri, rire, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root),
                           w('Rire', rire, 'VERB', ['VerbForm'='Inf'], 0, root),
                           w(rire, rire, 'VERB', ['VerbForm'='Inf', 'Voice'='Act'], 0, root) ]),
           ( verbe_compile([Autre], fr, [], C1), c_raisons(C1, R1), assertion(a_garde_verbe(R1)), assertion(c_statut(C1, partielle)) )).

tm4_forme(forme_de_base, w(laugh, laugh, 'VERB', ['VerbForm'='Inf'], 0, root)).
tm4_forme(forme_de_base_sans_trait, w(laugh, laugh, 'VERB', [], 0, root)).
tm4_forme(participe_passe, w(laughed, laugh, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root)).
tm4_forme(majuscule, w('Laughing', laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)).
tm4_forme(voice, w(laughing, laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part', 'Voice'='Act'], 0, root)).
tm4_forme(gerondif_ger, w(laughing, laugh, 'VERB', ['VerbForm'='Ger'], 0, root)).
tm4_forme(fini, w(laughs, laugh, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root)).
tm4_forme(temps_absent, w(laughing, laugh, 'VERB', ['VerbForm'='Part'], 0, root)).


possessif_parties(Marques, [PEn, sans(N, fr)]) :-
    notation_abraham(N),
    Ws = [ w(his, his, 'PRON', ['Case'='Gen', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss'),
           w(covenant, covenant, 'NOUN', ['Number'='Sing'], 0, root),
           w(with, with, 'ADP', [], 4, case),
           w('Abraham', 'Abraham', 'PROPN', ['Number'='Sing'], 2, nmod) ],
    partie_synth(N, en, Ws, Marques, PEn).

% ------------------------------------------------------------------------------------------------------------------------------
% TM7 : C9 monotone : lever F1 d'un seul côté d'une paire à suffisantes divergentes laisse les deux côtés partielle, avec divergence_des_langues
% ------------------------------------------------------------------------------------------------------------------------------

% fr : « Abraham priant pour Lot » (une relation que l'anglais n'a pas : « une relation d'un seul côté », C9)
parties_divergentes(PEn, PFr, [P1, P2]) :-
    notation_abraham(N),
    abraham_mots(en, WEn),
    WFr = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(priant, prier, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root),
            w(pour, pour, 'ADP', [], 4, case), w('Lot', 'Lot', 'PROPN', [], 2, obl) ],
    marques_de(PEn, MEn), marques_de(PFr, MFr),
    partie_synth(N, en, WEn, MEn, P1), partie_synth(N, fr, WFr, MFr, P2).

test(tm7_premisse_divergence_sans_parentheses, [forall(member(L, [en, fr]))]) :-
    notation_abraham(N),
    parties_divergentes("Hesiod 3", "Hésiode 3", Ps),
    sous(Ps, voisins, N, L, C), c_raisons(C, Rs),
    assertion(memberchk(divergence_des_langues, Rs)), assertion(c_statut(C, partielle)).
% (converti, F1 non appliqué) un côté F1-a-conforme (« Genesis 22 »), l'autre un livre hors liste : les deux côtés gardent leur parenthèse et la divergence
test(tm7_un_seul_cote, [forall(member(L-Cont, [en-"Genesis 22", fr-"Hésiode 3"]))]) :-
    notation_abraham(N),
    parties_divergentes("Genesis 22", "Hésiode 3", Ps),
    sous(Ps, voisins, N, L, C), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(divergence_des_langues, Rs)),
    assertion(a_parenthese(Rs, Cont)),
    assertion(recuperees(Rs, [])).
% (converti) les deux côtés F1-a-conformes : aucun n'est levé ; C9 retient les deux (la forme de 71E315)
test(tm7_les_deux_cotes, [forall(member(L-Cont, [en-"Genesis 22", fr-"Genèse 22"]))]) :-
    notation_abraham(N),
    parties_divergentes("Genesis 22", "Genèse 22", Ps),
    sous(Ps, voisins, N, L, C), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(divergence_des_langues, Rs)),
    assertion(a_parenthese(Rs, Cont)),
    assertion(recuperees(Rs, [])).


:- end_tests(lot1_tm_synthetiques).

% TM1, deuxième clause, pour une marque facultatif("Genesis 22:1-3") ÉCRITE À LA MAIN (précisions du 16/12, A2) : le lecteur n'en produit jamais ; F1-a s'applique
% tel quel, le contenu n'est pas visé : la ligne reste partielle avec parenthese_non_lue("Genesis 22:1-3"), requêtes inchangées, aucune note.
% (La lecture de TM1 par le lecteur, « (Genesis 22:1-3) » -> marque `renvoi`, rien ne change, est tm1_renvoi_avec_verset_inchange.)
:- begin_tests(lot1_tm1_marque_main_hors_f1a, [condition(base_disponible), setup(charger_la_base)]).
test(marque_facultatif_avec_verset_ecrite_a_la_main, [forall(( member(Canal, [compiler3, voisins]), member(L, [en, fr]) ))]) :-
    base_abraham(Canal, L, C0),
    ( L == en -> Cont = "Genesis 22:1-3" ; Cont = "Genèse 22:1-3" ),
    assertion(\+ f1_a(Cont)),
    avec_marques_abraham(Canal, [facultatif("Genesis 22:1-3")], [facultatif("Genèse 22:1-3")], L, C),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)), assertion(a_parenthese(Rs, Cont)), assertion(recuperees(Rs, [])),
    c_requetes(C0, Q0), c_requetes(C, Q), assertion(Q == Q0).
:- end_tests(lot1_tm1_marque_main_hors_f1a).

% ================================================================================================================================
% Les générateurs à graine : F1-a (marques de renvoi) et B1 à B3 (formes verbales), l'oracle étant écrit ici d'après la spécification
% ================================================================================================================================

% un renvoi aléatoire « [préfixe] Livre[.] <espaces> numéro[-numéro]* [suite] » : certains vérifient F1-a, d'autres non (4 Samuel, sans espace, numéro collé à
% une lettre, forme composée), certains sont déjà un renvoi (« 15:3 ») : le lecteur des libellés en fait la marque `renvoi`
aleatoire_renvoi(Texte) :-
    fidelite:livres(Ls), random_member(Livre, Ls),
    random_member(Pre, ['', '', '', '1 ', '2 ', '3 ', '4 ']),
    random_member(Point, ['', '', '.']),
    random_member(Esp, [' ', ' ', ' ', '  ', '']),
    random_member(Num, ['15', '13-14', '1-3', '6-8-12', '22:1-3', '15,3', '15.3', '15a', '15-', '', '6-8, 12', 'x']),
    atomic_list_concat([Pre, Livre, Point, Esp, Num], Texte0), atom_string(Texte0, Texte).

% l'attendu d'une marque (F1 non appliqué) : inchange (un renvoi déjà classé, aucun effet), reste_f1a (marque que F1-a aurait levée : la raison parenthese_non_lue(C) reste
% quand même), reste (marque que F1-a n'aurait pas levée : la raison reste) ou hors_champ (autre sorte de marque)
attendu_renvoi([renvoi], inchange) :- !.
attendu_renvoi([facultatif(C)], Att) :- !, ( f1_a(C) -> Att = reste_f1a ; Att = reste ).
attendu_renvoi(_, hors_champ).

% un texte de parenthèse dont l'attendu est la cible (tirage par rejet : la cible est atteinte, jamais une série vide)
renvoi_de_cible(Cible, Texte) :-
    repeat, aleatoire_renvoi(T), marques_de(T, Ms), attendu_renvoi(Ms, Att), Att == Cible, !, Texte = T.

verifier_renvoi_aleatoire(Canal, Texte) :-
    marques_de(Texte, Ms),
    attendu_renvoi(Ms, Att),
    (   Att == hors_champ -> true
    ;   base_abraham(Canal, en, C0),
        avec_marques_abraham(Canal, Ms, Ms, en, C),
        c_raisons(C, Rs),
        (   Att == inchange -> assertion(C == C0)
        ;   Ms = [facultatif(Cont)],
            assertion(a_parenthese(Rs, Cont)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])),
            assertion(\+ memberchk(recuperee(f1_renvoi), Rs)),
            c_requetes(C0, Q0), c_requetes(C, Q), assertion(Q == Q0)
        )
    ).

:- begin_tests(lot1_generateurs, [condition(base_disponible), setup(charger_la_base)]).

test(renvois_aleatoires_graine_fixee, [forall(member(Canal, [compiler3, voisins]))]) :-
    graine_fixee(S), avec_graine(S, serie_de_renvois(Canal, 36)).
test(renvois_aleatoires_graine_variable, [forall(member(Canal, [compiler3, voisins]))]) :-
    graine_variable(S), format(user_error, "generateurs:renvois_aleatoires_graine_variable graine ~d~n", [S]),
    avec_graine(S, serie_de_renvois(Canal, 36)).
% une série de N renvois, un tiers par cible (reste_f1a, reste, inchange) : le nombre de cas de chaque cible est connu, le test n'est jamais vide
serie_de_renvois(Canal, N) :-
    forall(( between(1, N, I), K is I mod 3, nth0(K, [reste_f1a, reste, inchange], Cible) ),
           ( renvoi_de_cible(Cible, T), verifier_renvoi_aleatoire(Canal, T) )),
    Tiers is N // 3, assertion(Tiers >= 10).
% cas limite (I3) : une parenthèse qui commence par un chiffre collé à une lettre (« 2Samuel 7 ») n'était déjà pas une raison : la ligne était compilee,
% elle ne change pas du tout (ni statut, ni raisons, pas même la note : elle n'a rien récupéré)
test(i3_marque_deja_ignoree_aucun_changement, [forall(( member(Canal, [compiler3, voisins]), member(T, ["2Samuel 7", "3Psalms. 15"]) ))]) :-
    marques_de(T, Ms),
    base_abraham(Canal, en, C0), avec_marques_abraham(Canal, Ms, Ms, en, C0b),
    assertion(c_statut(C0b, compilee)),                         % prémisse : la lecture n'avait pas de raison avant le lot
    assertion(C0b == C0).
% (converti) F1-a : « C, espaces normalisés » : une marque écrite à la main avec des espaces en trop : l'oracle F1-a la dit visée, F1 n'étant pas appliqué la ligne reste
% partielle avec parenthese_non_lue(C), sans note
test(f1a_espaces_normalises, [forall(( member(Canal, [compiler3, voisins]), member(Cont, ["Genesis  15", " Genesis 15 ", "1  Samuel   24"]) ))]) :-
    assertion(f1_a(Cont)),
    avec_marques_abraham(Canal, [facultatif(Cont)], [facultatif(Cont)], en, C),
    c_raisons(C, Rs),
    assertion(a_parenthese(Rs, Cont)),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])).
% un cas limite explicite pour chaque borne de F1-a, écrit à la main (pas de hasard)
test(bornes_de_f1_a, [forall(borne_f1(Texte, Att))]) :-
    verifier_renvoi_attendu(Texte, Att).
% reste_f1a : la marque vérifie F1-a (oracle), mais F1 n'est pas appliqué : la ligne reste partielle avec la raison ; reste : F1-a ne la visait pas non plus
borne_f1("Genesis 15", reste_f1a).
borne_f1("Genesis. 15", reste_f1a).
borne_f1("Genesis 15-17-19", reste_f1a).
borne_f1("1 Samuel 24", reste_f1a).
borne_f1("3 Rois 1-2", reste_f1a).
borne_f1("Ézéchiel 1-3", reste_f1a).
borne_f1("Psalms 22", reste_f1a).
borne_f1("4 Samuel 3", reste).        % [1-3] : un 4 n'est pas un préfixe
borne_f1("Genesis15", reste).          % l'espace est obligatoire
borne_f1("Genesis 15a", reste).
borne_f1("Genesis 15-", reste).
borne_f1("Genesis ", reste).
borne_f1("Hesiod 3", reste).
borne_f1("Judges 6-8, 12", reste).
borne_f1("Genesis 15:3", inchange).
borne_f1("Genesis 15,3", inchange).
verifier_renvoi_attendu(Texte, Att0) :-
    marques_de(Texte, Ms), attendu_renvoi(Ms, Att),
    assertion(Att == Att0),                                     % l'oracle de F1-a et la lecture des marques disent la même chose
    forall(member(Canal, [compiler3, voisins]), verifier_renvoi_aleatoire(Canal, Texte)).

% ------------------------------------------------------------------------------------------------------------------------------
% Formes verbales : B1 à B3, oracle b2/2 écrit ici
% ------------------------------------------------------------------------------------------------------------------------------

% les verbes candidats, puis ceux qu'aucune ligne de l'index chargé (l'univers de B4) n'a déjà pour suffisante : un tirage ne tombe jamais sur une collision réelle
verbes_candidats(en, [yawn, sneeze, snore, whistle, shiver, kneel, blush]).
verbes_candidats(fr, ['bâiller', 'éternuer', frissonner]).
lemme_libre(L, Lm) :-
    \+ ( requetes_index:requete_compilee(_, L, _, requete(_, evenement(v(_), Lm)), _, St, _, _), memberchk(St, [compilee, partielle]) ).
verbes_libres(L, Vs) :-
    verbes_candidats(L, Cs),
    include(lemme_libre(L), Cs, Vs),
    length(Vs, K), ( K >= 2 -> true ; throw(erreur_du_test(trop_peu_de_verbes_libres(L, Vs))) ).

% une forme verbale tirée au hasard dans un domaine large (formes, traits, majuscule, marque, nombre de mots)
aleatoire_verbe(L, Lm, Mot, Marques, NbMots) :-
    verbes_libres(L, Vs), random_member(Lm, Vs),
    (   L == en
    ->  random_member(Suf, [ing, ing, ing, '', ed, s, in]),
        random_member(Cap, [min, min, min, maj]),
        random_member(Traits, [ ['Tense'='Pres', 'VerbForm'='Part'], ['Tense'='Pres', 'VerbForm'='Part'], ['VerbForm'='Ger'], ['VerbForm'='Inf'],
                                ['Tense'='Past', 'VerbForm'='Part'], ['VerbForm'='Part'], ['Tense'='Pres', 'VerbForm'='Part', 'Voice'='Act'],
                                ['Tense'='Pres', 'VerbForm'='Part', 'Voice'='Pass'], ['Mood'='Ind', 'Tense'='Pres', 'VerbForm'='Fin'], [] ])
    ;   random_member(Suf, ['', '', er, nt]),
        random_member(Cap, [min, min, min, maj]),
        random_member(Traits, [ ['VerbForm'='Inf'], ['VerbForm'='Inf'], ['Tense'='Pres', 'VerbForm'='Part'], ['Tense'='Past', 'VerbForm'='Part'],
                                ['VerbForm'='Inf', 'Voice'='Act'], ['Mood'='Ind', 'VerbForm'='Fin'], [] ])
    ),
    atom_concat(Lm, Suf, F0),
    (   Cap == maj -> sub_atom(F0, 0, 1, _, A0), sub_atom(F0, 1, _, 0, Rest), upcase_atom(A0, A1), atom_concat(A1, Rest, F)
    ;   F = F0 ),
    Mot = w(F, Lm, 'VERB', Traits, 0, root),
    random_member(Marques, [[], [], [], [], [qualificatif("in general")]]),
    random_member(NbMots, [1, 1, 1, 2]).

% une forme qui remplit B1 et B2 (avec des traits sans rapport en plus : l'oracle ne doit pas être trop strict)
verbe_eligible(L, Lm, Mot, [], 1) :-
    verbes_libres(L, Vs), random_member(Lm, Vs),
    random_member(Extra, [[], [], ['Number'='Sing'], ['Mood'='Ind'], ['Gender'='Masc', 'Number'='Sing']]),
    (   L == en -> atom_concat(Lm, ing, F), Base = ['Tense'='Pres', 'VerbForm'='Part'] ; F = Lm, Base = ['VerbForm'='Inf'] ),
    append(Base, Extra, Traits),
    Mot = w(F, Lm, 'VERB', Traits, 0, root).

% l'attendu : levée (aucune garde) ssi B1 (un seul mot, aucune marque) et B2 ; B3 vaut par construction (une variable, le lemme)
attendu_verbe(L, w(F, Lm, U, Tr, H, Dp), Marques, NbMots, Att) :-
    Mot = mot(1, F, Lm, U, Tr, H, Dp, 0, 0),
    (   Marques == [], NbMots =:= 1, b2(L, Mot) -> Att = leve ; Att = reste ).

verifier_verbe_aleatoire(L, Cible) :-
    (   Cible == leve -> verbe_eligible(L, Lm, W, Marques0, NbMots)
    ;   repeat, aleatoire_verbe(L, Lm, W, Marques0, NbMots),
        ( Marques0 == [] -> Marques1 = [] ; marques_texte("x (in general)", Marques1) ),
        attendu_verbe(L, W, Marques1, NbMots, reste), !
    ),
    % la marque est celle que le lecteur ferait d'une parenthèse
    (   Marques0 == [] -> Marques = [] ; marques_texte("x (in general)", Marques) ),
    (   NbMots =:= 1 -> Ws = [W] ; Ws = [W, w(loudly, loudly, 'ADV', [], 1, advmod)] ),
    attendu_verbe(L, W, Marques, NbMots, Att), assertion(Att == Cible),
    verbe_compile(Ws, L, Marques, C), c_raisons(C, Rs),
    notation_verbe(N),
    (   Att == leve
    ->  assertion(\+ a_garde_verbe(Rs)), assertion(recuperee_par(C, recuperee(l11_verbe_seul))),
        assertion(c_suff(C, requete(N, evenement(v(_), Lm))))
    ;   assertion(a_garde_verbe(Rs)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, []))
    ).

serie_de_verbes(L, N) :-
    forall(( between(1, N, I), K is I mod 2, nth0(K, [leve, reste], Cible) ), verifier_verbe_aleatoire(L, Cible)),
    assertion(N >= 20).

test(formes_verbales_graine_fixee, [forall(member(L, [en, fr]))]) :-
    graine_fixee(S), avec_graine(S, serie_de_verbes(L, 30)).
test(formes_verbales_graine_variable, [forall(member(L, [en, fr]))]) :-
    graine_variable(S), format(user_error, "generateurs:formes_verbales_graine_variable graine ~d~n", [S]),
    avec_graine(S, serie_de_verbes(L, 30)).
:- end_tests(lot1_generateurs).

% ================================================================================================================================
% L'index synthétique : TM5 (collision), TM6 (non-interférence), I1 à I3, I6, B4 dans les deux sens
%   Une BASE RÉDUITE (dossier temporaire : liens symboliques vers les fichiers de la vraie base, sauf un libelles_lus.pl écrit ici qui ne
%   contient que les notations du scénario) est compilée par la commande outils/requetes/compiler_tout.pl --sans-registre ; l'index produit est
%   lu. B4 est décidé « sur l'ensemble » : ce que la commande fait de l'ensemble des lignes du scénario, sans que ce fichier suppose le prédicat.
% ================================================================================================================================

% une ligne du scénario : ligne(N, L, synth(Ws, Parentheses)) | ligne(N, L, reelle)
%   Parentheses : une liste de textes « (…) » passés au lecteur des libellés (pretraiter/3), ou [] ; les marques sont calculées

gerondif_ligne(N, Lm, F, ligne(N, en, synth([w(F, Lm, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)], []))).
infinitif_ligne(N, L, Lm, ligne(N, L, synth([w(Lm, Lm, 'VERB', ['VerbForm'='Inf'], 0, root)], []))).

% les lignes de référence : jamais touchées par le lot
lignes_reference([ ligne('71C115', en, synth(Wen, [])), ligne('71C115', fr, synth(Wfr, [])),
                   ligne('71P54', en, synth(Dan_en, ["Daniel 10:1"])), ligne('71P54', fr, synth(Dan_fr, ["Daniel 10:1"])),
                   ligne('1', en, synth([w(laughing, laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)], ["Genesis 15"])),
                   ligne('1', fr, synth([w(rire, rire, 'VERB', ['VerbForm'='Inf'], 0, root)], ["Genèse 15"])),
                   ligne('11F251', en, synth([], ["Genesis 15"])) ]) :-             % une lecture vide : invalide, jamais changée par le lot
    abraham_mots(en, Wen), abraham_mots(fr, Wfr),
    Dan_en = [w('Daniel', 'Daniel', 'PROPN', ['Number'='Sing'], 2, nsubj), w(praying, pray, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)],
    Dan_fr = [w('Daniel', 'Daniel', 'PROPN', [], 2, nsubj), w(priant, prier, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)].

% les lignes de récupération (F1 et L11s) qui ne dépendent d'aucune collision : lectures réelles de l'index, et deux lectures écrites ici
lignes_f1([ ligne('71O91', en, reelle), ligne('71O91', fr, reelle), ligne('12A221', fr, reelle), ligne('12A221', en, reelle),
            ligne('12A222', en, synth(Poss, ["Genesis 17"])) ]) :-
    Poss = [ w(his, his, 'PRON', ['Case'='Gen', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss'),
             w(covenant, covenant, 'NOUN', ['Number'='Sing'], 0, root),
             w(with, with, 'ADP', [], 4, case),
             w('Abraham', 'Abraham', 'PROPN', ['Number'='Sing'], 2, nmod) ].
lignes_l11_isolees([ ligne('43B141', en, reelle), ligne('43B141', fr, reelle) ]).

% le verbe « laughing » : le candidat v1 (en et fr), le même dans tous les scénarios
ligne_v1([ L1, L2 ]) :- gerondif_ligne('31B62321', laugh, laughing, L1), infinitif_ligne('31B62321', fr, rire, L2).

% les scénarios
scenario(s0_reference, Ls) :- lignes_reference(Ls).
scenario(s1_collision, Ls) :-
    lignes_reference(R), lignes_f1(F), lignes_l11_isolees(I), ligne_v1(V1), gerondif_ligne('46B411', laugh, laughing, V2),
    append([R, F, I, V1, [V2]], Ls).
scenario(s2_sans_la_seconde, Ls) :-
    lignes_reference(R), lignes_f1(F), lignes_l11_isolees(I), ligne_v1(V1),
    append([R, F, I, V1], Ls).
scenario(s3_autre_langue, Ls) :-                                % la seconde notation a la même suffisante, mais en FRANÇAIS
    lignes_reference(R), lignes_f1(F), lignes_l11_isolees(I), ligne_v1(V1), infinitif_ligne('46B411', fr, laugh, V2),
    append([R, F, I, V1, [V2]], Ls).
scenario(s4_seconde_partielle, Ls) :-                           % la seconde est une forme de base : partielle (garde), mais elle a une suffisante
    lignes_reference(R), lignes_f1(F), lignes_l11_isolees(I), ligne_v1(V1),
    V2 = ligne('46B411', en, synth([w(laugh, laugh, 'VERB', ['VerbForm'='Inf'], 0, root)], [])),
    append([R, F, I, V1, [V2]], Ls).

scenario(s5_renommage, Ls) :-                                   % la seconde a la même suffisante à un renommage des variables près (v_1_2 au lieu de v_1_1)
    lignes_reference(R), lignes_f1(F), lignes_l11_isolees(I), ligne_v1(V1),
    V2 = ligne('46B411', en, synth([w('Oh', oh, 'INTJ', [], 2, discourse), w(laughing, laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)], [])),
    append([R, F, I, V1, [V2]], Ls).

% ---- une base sans index, et un processus qui l'interroge --------------------------------------------------------------------

base_sans_index(Dossier) :-
    tmp_file(lot1_base_sans_index, Dossier), make_directory(Dossier),
    getenv('OEDIPAMAAS_BASE', Reel), directory_files(Reel, Fs),
    forall(( member(F, Fs), \+ memberchk(F, ['.', '..']), \+ sub_atom(F, 0, _, _, requetes_index),
             \+ sub_atom(F, 0, _, _, defauts_ressource),                % l'état « sans registre » est construit ici, quelle que soit la base de l'environnement
             \+ sub_atom(F, 0, _, _, avant), \+ sub_atom(F, 0, _, _, archive) ),
           ( directory_file_path(Reel, F, Src), directory_file_path(Dossier, F, Dst), link_file(Src, Dst, symbolic) )),
    exige_sans_registre(Dossier),
    directory_file_path(Dossier, 'requetes_index.code.empreinte', E),                      % seulement la déclaration « sans registre » (C14 est hors du lot)
    setup_call_cleanup(open(E, write, S, [encoding(utf8)]),
                       format(S, "code_produit(2,requetes_index,a,b,[],[],[sans_registre]).~n", []), close(S)).

% lancer_sans_univers(+Base, +Forme, -Sortie, -Err) : « laughing » sur 31B62321 en, par compiler_avec_voisins/3, dans une base sans index
lancer_sans_univers(Base, _Forme, Sortie, Err) :-
    dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, Racine),
    directory_file_path(Racine, 'oedipamaas/socle/oedipamaas', Oedi), directory_file_path(Racine, 'oedipamaas/socle/requetes_iconclass', Req),
    tmp_file(lot1_sans_univers, Prog),
    Lectures = "partie('31B62321', en, 1, propre, laughing, [], [phrase([mot(1, laughing, laugh, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root, 0, 8)])])",
    setup_call_cleanup(open(Prog, write, S, [encoding(utf8)]),
        (   format(S, ":- use_module(~q, []).~n", [Oedi]),
            format(S, ":- dynamic libelles_lus:partie/7.~n", []),
            format(S, "charger(B, F) :- ( atomic_list_concat([B, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, []) ; atomic_list_concat([B, '/', F, '.pl'], P), load_files(P, []) ).~n", []),
            format(S, "go :- B = ~q, oedipamaas:charger_base(B), forall(member(F, [ressources, libelles_lus, definitions_index]), charger(B, F)),~n", [Base]),
            format(S, "    use_module(~q), fidelite:charger_registre_de_la_base(B),~n", [Req]),
            format(S, "    retractall(libelles_lus:partie('31B62321', en, _, _, _, _, _)),~n    assertz(libelles_lus:~s),~n", [Lectures]),
            format(S, "    catch(( requetes_iconclass:compiler_avec_voisins('31B62321', en, compilation(_, _, _, _, _, St, Rs, _)), format(\"resultat(~~q, ~~q)~~n\", [St, Rs]) ),~n", []),
            format(S, "          E, format(\"exception(~~q)~~n\", [E])).~n", []),
            format(S, ":- initialization((go, halt)).~n", [])),
        close(S)),
    format(atom(Cmd), 'ulimit -v 7300000; LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_BASE=~q exec swipl -q ~q', [Base, Prog]),
    process_create(path(sh), ['-c', Cmd], [cwd(Racine), stdout(pipe(O)), stderr(pipe(E2)), process(Pid)]),
    read_string(O, _, Sortie), read_string(E2, _, Err), close(O), close(E2),
    process_wait(Pid, _),
    catch(delete_file(Prog), _, true).

% la sortie d'erreur sans les avertissements de chargement (« Warning: … ») : ce qui reste est ce que le compilateur journalise
sans_avertissements_de_chargement(Err, Utile) :-
    split_string(Err, "\n", "", Ls),
    exclude([L]>>( sub_string(L, 0, _, _, "Warning:") ; L == "" ), Ls, Us),
    atomic_list_concat(Us, '\n', A), atom_string(A, Utile).

% l'état voulu est vérifié, jamais supposé : aucun fichier du registre des défauts dans le dossier construit
exige_sans_registre(Dossier) :-
    directory_files(Dossier, Fs),
    (   member(F, Fs), sub_atom(F, 0, _, _, defauts_ressource)
    ->  throw(error(base_de_test_avec_registre(Dossier, F), context(lot1_spec/0, 'la base de test devait etre construite sans registre des defauts')))
    ;   true ).

% ---- la base réduite ---------------------------------------------------------------------------------------------------------

ligne_partie(ligne(N, L, reelle), Ps) :- !, findall(partie(N, L, A, B, C, D, E), libelles_lus:partie(N, L, A, B, C, D, E), Ps).
ligne_partie(ligne(N, L, synth(Ws, Parens)), [P]) :-
    findall(M, ( member(T, Parens), marques_texte_brut(T, Ms), member(M, Ms) ), Marques),
    partie_synth(N, L, Ws, Marques, P).
marques_texte_brut(Parenthese, Marques) :-
    format(string(T), "x (~s)", [Parenthese]), libelles_iconclass:pretraiter(T, _, Marques).

ecrire_base_reduite(Lignes, Dossier) :-
    tmp_file(lot1_base_reduite, Dossier), make_directory(Dossier),
    getenv('OEDIPAMAAS_BASE', Reel),
    directory_files(Reel, Fs),
    forall(( member(F, Fs), \+ memberchk(F, ['.', '..']),
             \+ sub_atom(F, 0, _, _, libelles_lus), \+ sub_atom(F, 0, _, _, requetes_index),
             \+ sub_atom(F, 0, _, _, defauts_ressource),                % la base réduite est TOUJOURS sans registre : compiler_tout.pl --sans-registre refuse une base qui en a un
             \+ sub_atom(F, 0, _, _, avant), \+ sub_atom(F, 0, _, _, archive) ),
           ( directory_file_path(Reel, F, Src), directory_file_path(Dossier, F, Dst), link_file(Src, Dst, symbolic) )),
    exige_sans_registre(Dossier),
    findall(N, member(ligne(N, _, _), Lignes), Ns0), sort(Ns0, Ns),
    findall(P, ( member(Li, Lignes), ligne_partie(Li, Ps), member(P, Ps) ), Parties),
    directory_file_path(Dossier, 'libelles_lus.pl', LL),
    setup_call_cleanup(
        open(LL, write, O, [encoding(utf8)]),
        ( format(O, ":- module(libelles_lus, [partie/7, type/2, aspect/3]).~n:- encoding(utf8).~n:- dynamic partie/7, type/2, aspect/3.~n", []),
          forall(member(N, Ns),
                 ( forall(libelles_lus:type(N, T), format(O, "~q.~n", [type(N, T)])),
                   forall(libelles_lus:aspect(N, A, B), format(O, "~q.~n", [aspect(N, A, B)])) )),
          forall(member(P, Parties), format(O, "~q.~n", [P])) ),
        close(O)).

% compiler_tout.pl --sans-registre sur la base réduite ; l'index lu : indexe(Dossier, Assoc) (N-L -> compilation/8)
lancer_compiler_tout(Dossier) :-
    dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, Racine),
    directory_file_path(Racine, 'outils/requetes/compiler_tout.pl', Prog),
    format(atom(Cmd), 'ulimit -v 7300000; LANG=C.UTF-8 LC_ALL=C.UTF-8 exec swipl ~q ~q --sans-registre', [Prog, Dossier]),
    process_create(path(sh), ['-c', Cmd], [cwd(Racine), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, S),
    (   S == exit(0) -> true ; throw(error(compiler_tout_en_echec(S, Err), _)) ).

lire_index(Dossier, Cs) :-
    directory_file_path(Dossier, 'requetes_index.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes_index(S, Cs), close(S)).
lire_termes_index(S, Cs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Cs = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> Cs = [compilation(N, L, Ty, Su, Ne, St, Rs, Fa)|Cs1], lire_termes_index(S, Cs1)
    ;   lire_termes_index(S, Cs)
    ).

% l'index d'un scénario, mémorisé (un processus swipl par scénario)
index_du_scenario(Nom, Cs) :-
    (   memo_ensemble(Nom, Cs0) -> Cs = Cs0
    ;   scenario(Nom, Lignes), ecrire_base_reduite(Lignes, Dossier),
        lancer_compiler_tout(Dossier), lire_index(Dossier, Cs),
        assertz(memo_ensemble(Nom, Cs)),
        catch(delete_directory_and_contents(Dossier), _, true)
    ).
ligne_de(Cs, N, L, C) :- member(C, Cs), C = compilation(N, L, _, _, _, _, _, _), !.

% l'oracle d'un index synthétique : ce que la spécification dit de chaque ligne, calculé ici, d'après les lectures du scénario et les
% suffisantes de l'index (B4 : les suffisantes des autres lignes de même langue, à un renommage près des variables)
partie_du_scenario(S, N, L, Marques, Phrases) :-
    scenario(S, Lignes), member(ligne(N, L, Src), Lignes),
    ligne_partie(ligne(N, L, Src), [partie(N, L, 1, _, _, Marques, Phrases)|_]).

f1_mark_dans(Marques) :- member(facultatif(C), Marques), f1_a(C), !.

un_mot_verbe(Phrases, M) :- Phrases = [phrase([M])], M = mot(1, _, _, 'VERB', _, 0, root, _, _).

% B4 : « une suffisante identique à un renommage des variables près » (les variables des requêtes sont les termes v(Nom) : v_1_1, v_1_2…). Pour une
% suffisante B3, evenement(v(V), Lemme), une autre est identique si c'est evenement(v(V2), Lemme), quels que soient V et V2
collision_b4(Cs, N, L, evenement(v(_), Lm)) :-
    member(compilation(N2, L, _, requete(_, F2), _, St, _, _), Cs), N2 \== N, memberchk(St, [compilee, partielle]),
    F2 = evenement(v(V2), Lm), atom(V2), !.

% I6, I2 (sûreté) : une note du lot n'est sur aucune ligne que la spécification n'autorise pas ; (complétude) toute ligne autorisée la porte
verifier_oracle_index(S, Cs) :-
    forall(member(C, Cs),
           (   C = compilation(N, L, _, Su, _, St, Rs, _),
               assertion(sans_erreur_de_detecteur(C)),
               (   partie_du_scenario(S, N, L, Ms, Ph) -> true ; throw(ligne_hors_scenario(N, L)) ),
               recuperees(Rs, Nt),
               % F1 (converti, non appliqué) : la note f1_renvoi n'est sur aucune ligne ; une ligne à marque F1-a qui a une lecture (ni non_prise_en_charge, ni invalide)
               % reste partielle avec la parenthèse comme raison, sans note
               assertion(\+ memberchk(recuperee(f1_renvoi), Nt)),
               (   f1_mark_dans(Ms), \+ memberchk(St, [non_prise_en_charge, invalide])
               ->  assertion(St == partielle), once(( member(facultatif(Cf), Ms), f1_a(Cf) )), assertion(a_parenthese(Rs, Cf)), assertion(Nt == [])
               ;   true ),
               % L11s : la note l11_verbe_seul est portée par une compilee B1 + B2 + B3, sans collision
               (   memberchk(recuperee(l11_verbe_seul), Nt)
               ->  assertion(St == compilee), assertion(Ms == []), assertion(un_mot_verbe(Ph, _)),
                   Ph = [phrase([M])], assertion(b2(L, M)),
                   assertion(Su = requete(N, evenement(v(_), _))),
                   Su = requete(_, F), assertion(\+ collision_b4(Cs, N, L, F))
               ;   true ),
               % complétude : une compilee B1-B3 sans collision => note l11
               (   Su = requete(N, evenement(v(_), Lm)), Ms == [], un_mot_verbe(Ph, M0), b2(L, M0), M0 = mot(_, _, Lm0, _, _, _, _, _, _), Lm0 == Lm
               ->  Su = requete(_, F0),
                   (   collision_b4(Cs, N, L, F0)
                   ->  assertion(a_garde_verbe(Rs))            % B4 : la garde garde sa place
                   ;   assertion(\+ a_garde_verbe(Rs)), assertion(St == compilee), assertion(memberchk(recuperee(l11_verbe_seul), Nt))
                   )
               ;   true )
           )).

:- begin_tests(lot1_ensemble_synthetique, [condition(base_disponible), setup(charger_la_base)]).

% les lignes de référence : compilee sans aucune raison (r1, r2) et non prise en charge (r3) dans TOUS les scénarios, identiques à S0 (TM6, I3)
ref_ligne('71C115', en). ref_ligne('71C115', fr). ref_ligne('71P54', en). ref_ligne('71P54', fr). ref_ligne('1', en). ref_ligne('1', fr). ref_ligne('11F251', en).
tous_scenarios([s0_reference, s1_collision, s2_sans_la_seconde, s3_autre_langue, s4_seconde_partielle, s5_renommage]).

test(reference_compilee_sans_raison_s0, [forall(member(N-L, ['71C115'-en, '71C115'-fr, '71P54'-en, '71P54'-fr]))]) :-
    index_du_scenario(s0_reference, Cs), ligne_de(Cs, N, L, C),
    assertion(c_statut(C, compilee)), assertion(c_raisons(C, [])).
test(reference_non_prise_en_charge_s0, [forall(member(L, [en, fr]))]) :-
    index_du_scenario(s0_reference, Cs), ligne_de(Cs, '1', L, C),
    assertion(c_statut(C, non_prise_en_charge)), assertion(c_suff(C, aucune)), assertion(c_nec(C, aucune)),
    c_raisons(C, Rs), assertion(recuperees(Rs, [])).
test(reference_invalide_s0) :-
    index_du_scenario(s0_reference, Cs), ligne_de(Cs, '11F251', en, C),
    assertion(c_statut(C, invalide)), assertion(c_suff(C, aucune)), c_raisons(C, Rs), assertion(recuperees(Rs, [])).
% TM6 : quelles que soient les autres lignes (F1 ou L11s, avec ou sans collision), les lignes de référence sont identiques à celles de S0
test(tm6_non_interference, [forall(( ref_ligne(N, L), tous_scenarios(Ss), member(S, Ss) ))]) :-
    index_du_scenario(s0_reference, Cs0), ligne_de(Cs0, N, L, C0),
    index_du_scenario(S, Cs), ligne_de(Cs, N, L, C),
    assertion(C == C0).

% TM5 : collision (S1) : les deux notations de même langue et de même suffisante gardent leur raison (B4)
test(tm5_collision_les_deux_gardent_la_garde, [forall(member(N, ['31B62321', '46B411']))]) :-
    index_du_scenario(s1_collision, Cs), ligne_de(Cs, N, en, C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])),
    assertion(c_suff(C, requete(N, evenement(v(_), laugh)))).
% TM5 : sans la seconde (S2) : la levée revient
test(tm5_sans_la_seconde_la_levee_revient) :-
    index_du_scenario(s2_sans_la_seconde, Cs), ligne_de(Cs, '31B62321', en, C),
    assertion(\+ a_garde_verbe_de(C)),
    assertion(recuperee_par(C, recuperee(l11_verbe_seul))),
    assertion(c_suff(C, requete('31B62321', evenement(v(_), laugh)))),
    assertion(c_nec(C, requete('31B62321', evenement(v(_), laugh)))).
% I1 : la levée ne change ni Q_s, ni Q_n, ni le type, ni la famille : la ligne de S1 (garde) et celle de S2 (levée) ont les mêmes requêtes
test(i1_requetes_identiques_avec_et_sans_collision, [forall(member(L, [en, fr]))]) :-
    index_du_scenario(s1_collision, Cs1), index_du_scenario(s2_sans_la_seconde, Cs2),
    ligne_de(Cs1, '31B62321', L, C1), ligne_de(Cs2, '31B62321', L, C2),
    c_requetes(C1, Q1), c_requetes(C2, Q2), assertion(Q1 == Q2).
% B4 ne compte que la même langue : une notation FRANÇAISE de même suffisante ne retient pas la ligne anglaise (S3) ; elle est elle-même levée en français
test(b4_autre_langue_ne_retient_pas, [forall(member(L-N, [en-'31B62321', fr-'46B411']))]) :-
    index_du_scenario(s3_autre_langue, Cs), ligne_de(Cs, N, L, C),
    assertion(\+ a_garde_verbe_de(C)), assertion(recuperee_par(C, recuperee(l11_verbe_seul))).
% B4 compte aussi une notation seulement `partielle` (S4 : « laugh » forme de base garde sa garde, mais a une suffisante) : les deux gardent la garde
test(b4_une_partielle_retient_aussi, [forall(member(N, ['31B62321', '46B411']))]) :-
    index_du_scenario(s4_seconde_partielle, Cs), ligne_de(Cs, N, en, C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])).
% B4 à un renommage des variables près (S5 : « Oh laughing » donne evenement(v(v_1_2), laugh), la première evenement(v(v_1_1), laugh))
test(b4_renommage_des_variables, [forall(member(N, ['31B62321', '46B411']))]) :-
    index_du_scenario(s5_renommage, Cs), ligne_de(Cs, N, en, C), c_raisons(C, Rs),
    assertion(a_garde_verbe(Rs)), assertion(c_statut(C, partielle)), assertion(recuperees(Rs, [])),
    ligne_de(Cs, '31B62321', en, A), ligne_de(Cs, '46B411', en, B), c_suff(A, requete(_, FA)), c_suff(B, requete(_, FB)),
    assertion(FA = evenement(v(VA), laugh)), assertion(FB = evenement(v(VB), laugh)),
    assertion(VA \== VB).                                             % le renommage est réel : v_1_1 et v_1_2
% B4 par langue dans le même scénario (S1) : la ligne française « rire » (unique en français) est levée quand l'anglaise est retenue
test(b4_par_langue_dans_un_meme_scenario) :-
    index_du_scenario(s1_collision, Cs), ligne_de(Cs, '31B62321', fr, C),
    assertion(\+ a_garde_verbe_de(C)), assertion(recuperee_par(C, recuperee(l11_verbe_seul))).
% une notation sans suffisante (non_prise_en_charge, « 1 » : « laughing ») ne retient personne : S2 contient « 1 » et la levée se fait
test(b4_sans_suffisante_ne_retient_pas) :-
    index_du_scenario(s2_sans_la_seconde, Cs), ligne_de(Cs, '1', en, R), assertion(c_statut(R, non_prise_en_charge)),
    ligne_de(Cs, '31B62321', en, C), assertion(\+ a_garde_verbe_de(C)).
% les verbes isolés (43B141) sont levés dans tous les scénarios sauf si une collision les concerne (aucune ici)
test(verbes_isoles_leves, [forall(( member(L, [en, fr]), tous_scenarios(Ss), member(S, Ss), S \== s0_reference ))]) :-
    index_du_scenario(S, Cs), ligne_de(Cs, '43B141', L, C),
    assertion(\+ a_garde_verbe_de(C)), assertion(recuperee_par(C, recuperee(l11_verbe_seul))).

% F1 dans l'ensemble : la raison levée ne dépend d'aucune collision L11s : mêmes lignes dans les quatre scénarios non vides (TM6, I3)
f1_ligne('71O91', en). f1_ligne('71O91', fr). f1_ligne('12A221', en). f1_ligne('12A221', fr). f1_ligne('12A222', en).
test(f1_dans_l_ensemble_independant_de_L11, [forall(( f1_ligne(N, L), member(S, [s2_sans_la_seconde, s3_autre_langue, s4_seconde_partielle]) ))]) :-
    index_du_scenario(s1_collision, Cs1), ligne_de(Cs1, N, L, C1),
    index_du_scenario(S, Cs), ligne_de(Cs, N, L, C),
    assertion(C == C1).
% (converti, F1 non appliqué) la parenthèse que F1-a aurait levée reste une raison dans l'ensemble : partielle, parenthese_non_lue(C), aucune note
test(f1_dans_l_ensemble_raison_reste, [forall(member(N-L-Cont, ['71O91'-fr-"Ézéchiel 1-3", '12A221'-fr-"Lévitique 13-14", '71O91'-en-"Ezekiel 1-3", '12A221'-en-"Leviticus 13-14"]))]) :-
    assertion(f1_a(Cont)),
    index_du_scenario(s1_collision, Cs), ligne_de(Cs, N, L, C), c_raisons(C, Rs),
    assertion(a_parenthese(Rs, Cont)),
    assertion(c_statut(C, partielle)),
    assertion(recuperees(Rs, [])).
% (TM8 converti) dans l'ensemble : la ligne à possessif non lié et à parenthèse reste partielle avec parenthese_non_lue(C), sans note (voir tm8_possessif_non_lie : C10 non exigé)
test(tm8_dans_l_ensemble) :-
    index_du_scenario(s1_collision, Cs), ligne_de(Cs, '12A222', en, C), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(a_parenthese(Rs, "Genesis 17")), assertion(recuperees(Rs, [])).

% I6, I2, I7 : l'oracle écrit ici, ligne par ligne, sur chaque scénario
test(oracle_de_l_index, [forall(( tous_scenarios(Ss), member(S, Ss) ))]) :-
    index_du_scenario(S, Cs), verifier_oracle_index(S, Cs).
:- end_tests(lot1_ensemble_synthetique).

% ================================================================================================================================
% La comparaison avant / après : une transition de ligne (I1 à I3, I6, I7), l'oracle écrit ici d'après § 3
% ================================================================================================================================

% la seule raison que le lot peut lever sur une ligne de l'index d'avant (après scission : F1 n'est pas appliqué, aucune parenthese_non_lue n'est levable) : la
% garde L11s du verbe seul quand B1 à B4 valent (la lecture : libelles_lus de la base ; B3 : la suffisante ; B4 : les suffisantes de l'index d'AVANT)
levable(Collisions, compilation(N, L, _, Su, _, _, Rs, _), Lv) :-
    (   l11_eligible(Collisions, N, L, Su), member(G, Rs), G = evenement_sans_participant(_) -> Lv = [G] ; Lv = [] ).

l11_eligible(Collisions, N, L, requete(N, F)) :-
    F = evenement(v(V), Lm), atom(V),
    b1_b2(N, L), lemme_unique(N, L, Lm0), Lm0 == Lm,
    \+ collision_dans(Collisions, N, L, F).

% Collisions : assoc (Langue-Lemme) -> la liste des notations de l'index d'avant dont la suffisante est evenement(v(_), Lemme) (compilee ou partielle) ;
% B4 « à un renommage des variables près » : le nom de la variable (v_1_1, v_1_2) est sans effet
table_des_collisions(Cs, Assoc) :-
    findall((L-Lm)-N, ( member(compilation(N, L, _, requete(_, evenement(v(V), Lm)), _, St, _, _), Cs), atom(V), memberchk(St, [compilee, partielle]) ), Ps0),
    sort(Ps0, Ps), keysort(Ps, Sorted), group_pairs_by_key(Sorted, Groups), list_to_assoc(Groups, Assoc).
collision_dans(Assoc, N, L, evenement(v(_), Lm)) :-
    get_assoc(L-Lm, Assoc, Ns), member(N2, Ns), N2 \== N, !.

% transition(+Collisions, +Avant, +Apres, -Genre, -Violations) : Genre = inchangee | devenue_compilee(Notes) | change ; Violations : la liste (vide si la
% transition respecte § 3) des violations v(Invariant, ...)
transition(Col, Avant, Apres, Genre, Viols) :-
    genre_reel(Avant, Apres, Genre),
    findall(V, viol(Col, Avant, Apres, V), Viols).

genre_reel(A, P, inchangee) :- A == P, !.
genre_reel(A, P, devenue_compilee(Nt)) :- c_statut(A, partielle), c_statut(P, compilee), !, c_raisons(P, Rs), recuperees(Rs, Nt0), msort(Nt0, Nt).
genre_reel(_, _, change).

viol(_, compilation(N, L, _, _, _, _, _, _), compilation(N2, L2, _, _, _, _, _, _), v(cle, N-L, N2-L2)) :- N-L \== N2-L2.
viol(_, A, P, v(i1, N-L)) :- A = compilation(N, L, _, _, _, _, _, _), c_requetes(A, QA), c_requetes(P, QP), QA \== QP.            % I1
viol(_, _, P, v(i7, N-L)) :- P = compilation(N, L, _, _, _, _, _, _), \+ sans_erreur_de_detecteur(P).                             % I7
viol(_, A, P, v(i3, N-L, StA)) :-                                                                                                  % I3
    A = compilation(N, L, _, _, _, StA, _, _), memberchk(StA, [non_prise_en_charge, invalide, compilee]), A \== P.
viol(_, _, P, v(f1_note_emise, N-L)) :-                                                                                            % F1 non appliqué : aucune note f1_renvoi, nulle part
    P = compilation(N, L, _, _, _, _, RsP, _), memberchk(recuperee(f1_renvoi), RsP).
viol(_, A, P, v(f1_parenthese_levee, N-L, R)) :-                                                                                   % F1 non appliqué : une parenthese_non_lue d'avant reste
    A = compilation(N, L, _, _, _, _, RsA, _), P = compilation(_, _, _, _, _, _, RsP, _),
    member(R, RsA), R = parenthese_non_lue(_), \+ memberchk(R, RsP).
viol(Col, A, P, V) :-
    A = compilation(N, L, _, _, _, partielle, RsA, _), P = compilation(_, _, _, _, _, StP, RsP, _),
    levable(Col, A, Lv),
    propres(RsA, PA), propres(RsP, PP), subtract(PA, Lv, Reste),
    (   Lv == [], A \== P, V = v(i2_changee_sans_raison_levable, N-L)                                                             % I2
    ;   Lv \== [],
        (   member(R, Lv), memberchk(R, PP), V = v(i2_raison_non_levee, N-L, R)
        ;   member(R, Reste), \+ memberchk(R, PP), V = v(i2_raison_perdue, N-L, R)
        ;   member(R, PP), \+ memberchk(R, Reste), \+ memberchk(R, Lv), \+ raison_de_detecteur(R), V = v(i2_raison_inattendue, N-L, R)
        ;   notes_de(RsA, NA), member(R, NA), \+ memberchk(R, RsP), V = v(i2_note_perdue, N-L, R)
        ;   PP == [], StP \== compilee, V = v(i2_statut, N-L, StP)
        ;   PP \== [], StP \== partielle, V = v(i2_statut, N-L, StP)
        ;   recuperees(RsP, Nt), PP \== [], Nt \== [], V = v(c2_note_sur_partielle, N-L, Nt)
        ;   recuperees(RsP, Nt), PP == [],
            Nms = [recuperee(l11_verbe_seul)],                                                                                      % la seule note du lot : celle de L11s
            msort(Nt, NtS), NtS \== Nms, V = v(c2_notes, N-L, attendu(Nms), obtenu(NtS))
        )
    ).

% lecture d'un fichier requetes_index.pl : la liste des compilation/8 dans l'ordre du fichier (ou seulement les lignes de Cles, si Cles \== tout)
lire_index_fichier(F, Cles, Cs) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_fichier_index(S, Cles, Cs), close(S)).
lire_fichier_index(S, Cles, Cs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Cs = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)
    ->  (   ( Cles == tout ; memberchk(N-L, Cles) )
        ->  Cs = [compilation(N, L, Ty, Su, Ne, St, Rs, Fa)|Cs1] ; Cs = Cs1 ),
        lire_fichier_index(S, Cles, Cs1)
    ;   lire_fichier_index(S, Cles, Cs)
    ).

:- begin_tests(lot1_avant_apres_reduit, [condition(avant_disponible), setup(charger_la_base)]).
% tous les cas du § 4 : la ligne compilée en direct (compiler_avec_voisins/3) comparée à celle de l'index d'avant : I1 (Q_s, Q_n, type, famille), I2, I3
cas_du_paragraphe_4(Cas) :-
    findall(N-L, f1_reste(N, L, _), A), findall(N-L, l11_levee(N, L), B), findall(N-L, l11_reste_b1b2(N, L), C), findall(N-L, l11_reste_b4(N, L), D),
    Extra = ['71C115'-en, '71E315'-en, '71E315'-fr, '12A222'-fr, '43A1453'-fr],
    append([A, B, C, D, Extra], Cas0), sort(Cas0, Cas), Cas \== [].

% les cas F1 (convertis) : leur ligne doit être IDENTIQUE à celle d'avant (F1 non appliqué)
cas_f1(N-L) :- f1_reste(N, L, _).
cas_f1('71C115'-en). cas_f1('71E315'-en). cas_f1('71E315'-fr). cas_f1('12A222'-fr). cas_f1('43A1453'-fr).

test(avant_apres_des_cas_du_paragraphe_4, [forall(( cas_du_paragraphe_4(Cas), member(N-L, Cas) ))]) :-
    index_avant(P), lire_index_fichier(P, [N-L], Avants),
    assertion(Avants \== []),
    Avants = [Avant|_],
    voisins(N, L, Apres),
    % B4 : la table des suffisantes de l'index d'avant ENTIER n'est pas disponible dans ce groupe réduit : on la suppose vide pour les cas L11s hors B4
    % (les cas B4 sont tranchés par spec_l11s_reel) ; la comparaison se fait sur I1 et sur l'identité de ce que le lot ne touche pas
    c_requetes(Avant, QA), c_requetes(Apres, QP), assertion(QA == QP),
    c_raisons(Avant, RA), c_raisons(Apres, RP), propres(RA, PA), propres(RP, PP),
    (   l11_reste_b1b2(N, L) -> assertion(Apres == Avant)
    ;   l11_reste_b4(N, L) -> assertion(Apres == Avant)
    ;   cas_f1(N-L) -> assertion(Apres == Avant),                    % F1 non appliqué : la ligne est celle d'avant, parenthèse comprise, sans note
        assertion(\+ memberchk(recuperee(f1_renvoi), RP))
    ;   true
    ),
    % ce qui n'est pas la garde du lot ne disparaît jamais (la parenthese_non_lue en fait partie : F1 n'est pas appliqué)
    forall(( member(R, PA), R \= evenement_sans_participant(_) ), assertion(memberchk(R, PP))),
    % les raisons ajoutées sont celles des détecteurs
    forall(( member(R, PP), \+ memberchk(R, PA) ), assertion(raison_de_detecteur(R))),
    assertion(sans_erreur_de_detecteur(Apres)).
:- end_tests(lot1_avant_apres_reduit).

:- begin_tests(lot1_index_complet, [condition(( base_disponible, deux_index_disponibles )), setup(charger_la_base)]).
% I1 à I3, I6, I7 sur TOUTES les lignes de l'index d'avant et de l'index d'après (même base, même ordre) ; le décompte des transitions va sur la sortie d'erreur
test(transitions_sur_tout_l_index) :-
    index_avant(PA), index_apres(PP),
    lire_index_fichier(PA, tout, As), lire_index_fichier(PP, tout, Ps),
    length(As, K), length(Ps, K1), assertion(K =:= K1),
    table_des_collisions(As, Col),
    findall(G-Vs, ( nth1(I, As, A), nth1(I, Ps, P), transition(Col, A, P, G, Vs) ), Rs),
    findall(Key, ( member(G-_, Rs), genre_cle(G, Key) ), Ks), msort(Ks, S), clumped(S, Cl),
    format(user_error, "index_complet : ~d lignes ; transitions (genre-nombre) : ~q~n", [K, Cl]),
    findall(V, ( member(_-Vs, Rs), member(V, Vs) ), Viols),
    length(Viols, NV), format(user_error, "index_complet : ~d violations~n", [NV]),
    findall(Inv-F, ( member(V, Viols), V =.. [Inv, _, R|_], ( compound(R) -> functor(R, F, _) ; F = R ) ), IFs0), msort(IFs0, IFs), clumped(IFs, ParKind),
    format(user_error, "index_complet : violations par invariant et raison : ~q~n", [ParKind]),
    findall(N-L, ( member(_-Vs, Rs), member(v(i2_raison_non_levee, N-L, R), Vs), R = evenement_sans_participant(_) ), L11L0), sort(L11L0, L11L), length(L11L, NL11),
    format(user_error, "index_complet : lignes à garde L11s non levée malgré B1 à B4 : ~d (F1 : non appliqué, aucune ligne F1 n'est levable)~n", [NL11]),
    forall(( member(V, Viols), nth1(Ix, Viols, V), Ix =< 12 ), format(user_error, "  violation : ~q~n", [V])),
    assertion(Viols == []),
    % la mesure attendue après scission (SPEC_LOT1_SCISSION_1612.md) : compilee 11 168 -> 11 231, soit +63 exactement
    aggregate_all(count, ( member(compilation(_, _, _, _, _, compilee, _, _), As) ), NCA),
    aggregate_all(count, ( member(compilation(_, _, _, _, _, compilee, _, _), Ps) ), NCP),
    format(user_error, "index_complet : compilee ~d -> ~d (attendu 11168 -> 11231, +63)~n", [NCA, NCP]),
    assertion(NCA == 11168), assertion(NCP == 11231), assertion(NCP - NCA =:= 63),
    findall(N-L, ( nth1(Ix2, As, compilation(N, L, _, _, _, SA, _, _)), SA \== compilee, nth1(Ix2, Ps, compilation(_, _, _, _, _, compilee, _, _)) ), Dev0),
    msort(Dev0, Dev), length(Dev, ND),
    assertion(ND =:= 63),
    % toute note émise par le lot est recuperee(l11_verbe_seul) : aucune f1_renvoi, aucune autre ; toute ligne devenue compilee la porte, une fois
    forall(member(G-_, Rs), ( G = devenue_compilee(Nt) -> assertion(Nt == [recuperee(l11_verbe_seul)]) ; true )),
    forall(member(compilation(_, _, _, _, _, _, RsP, _), Ps), assertion(\+ memberchk(recuperee(f1_renvoi), RsP))),
    % exactement les 63 lignes de LOT1_candidats_L11.tsv (le chemin : OEDIPAMAAS_LOT1_CANDIDATS_L11)
    candidats_l11(CandL11),
    (   CandL11 == absent
    ->  format(user_error, "test_lot1_recuperation_spec : ATTENTION : LOT1_candidats_L11.tsv introuvable (OEDIPAMAAS_LOT1_CANDIDATS_L11) : l'égalité des 63 lignes n'est PAS vérifiée (le compte +63 l'est)~n", [])
    ;   length(CandL11, NCand), assertion(NCand =:= 63),
        assertion(Dev == CandL11),
        subtract(Dev, CandL11, Hors), subtract(CandL11, Dev, Manque),
        format(user_error, "index_complet : lignes devenues compilee hors du TSV : ~q ; lignes du TSV non devenues compilee : ~q~n", [Hors, Manque])
    ).
% les 63 lignes (Notation-Langue) du fichier des candidats L11s, triées ; `absent` si le fichier n'existe pas
candidats_l11(Cands) :-
    (   getenv('OEDIPAMAAS_LOT1_CANDIDATS_L11', F), F \== '' -> true
    ;   F = '/home/user/donnees/etudes/compilation_A_1412/triage_1512/LOT1_candidats_L11.tsv' ),
    (   exists_file(F)
    ->  read_file_to_string(F, Str, [encoding(utf8)]),
        split_string(Str, "\n", "\r ", Ls0), exclude(==(""), Ls0, Ls),
        findall(N-L, ( member(Ln, Ls), split_string(Ln, "\t", " ", [Ns, Lg|_]), atom_string(N, Ns), atom_string(L, Lg) ), C0),
        msort(C0, Cands)
    ;   Cands = absent ).
genre_cle(inchangee, inchangee).
genre_cle(change, change).
genre_cle(devenue_compilee(N), devenue_compilee(N)).
:- end_tests(lot1_index_complet).
