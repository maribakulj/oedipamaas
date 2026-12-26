/*  La portée, parties I et III, sur les CODES : la commande publique, avec le K de production, passe 1.
    docs/PORTEE_NEGATION_MODALITE.md 0.5, § « Mise en œuvre de I et III » (« Tests prescrits », « Conditions des tests »,
    « Propriétés », « Non-régression »). « Au premier rang » veut dire usage.rang 1. Chaque cas nié vérifie d'abord que
    la phrase propose le code SANS l'option, pour ne pas passer à vide ; quand c'est impossible (la lecture actuelle nie
    déjà), le test le dit. Les phrases sont celles de donnees_portee/arbres.pl (mêmes textes).

    Demande : OEDIPAMAAS_BASE (base compilée avec requetes_index.pl), OEDIPAMAAS_K_PRODUCTION (dossier du K de
    production, passe 1 : k.pl, manifeste.pl ; restauration :
    cat /mnt/project-files/k_production_2612/passe1.tar.xz.part* | tar -xJf -), OEDIPAMAAS_UDPIPE et
    OEDIPAMAAS_MODELES. Sinon tout est SAUTÉ avec un message (la CI n'a ni le K ni la base).

    La commande est lancée au plus quatre fois par exécution de ce fichier, une à la fois (une configuration d'options
    par lot, à la première demande).

    Non-régression des sorties : donnees_portee/sorties_sans_option.pl porte, pour chaque phrase, une empreinte de la
    ligne de sortie de main (4149b221) hors « versions » et « couts_ms », avec le K et la base ci-dessus nommés par
    leurs empreintes ; avec un autre K ou une autre base, ce groupe est sauté.  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(pcre)).
:- use_module(library(crypto)).
:- encoding(utf8).

:- dynamic lot_lu/2, ligne/3, dossier_du_test/1, empreinte_main/2, reference_de/2.
:- prolog_load_context(directory, D), assertz(dossier_du_test(D)).

% --- les prérequis ----------------------------------------------------------------------------------------------------

env(N, V) :- getenv(N, V), V \== ''.
base(B) :- env('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', F), exists_file(F).
k_prod(K) :- env('OEDIPAMAAS_K_PRODUCTION', K), directory_file_path(K, 'k.pl', F), exists_file(F),
    directory_file_path(K, 'manifeste.pl', M), exists_file(M).
prerequis :-
    base(_), k_prod(_),
    env('OEDIPAMAAS_UDPIPE', U), access_file(U, execute),
    env('OEDIPAMAAS_MODELES', Mo), exists_directory(Mo).

annoncer :-
    (   prerequis -> true
    ;   format(user_error, "test_portee_codes : SAUTÉ (il faut OEDIPAMAAS_BASE avec requetes_index.pl, OEDIPAMAAS_K_PRODUCTION, OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES)~n", [])
    ).
:- initialization(annoncer).

% --- les phrases et les lots --------------------------------------------------------------------------------------------

ids_i([ aff_fr, aff_en, rep_fr, rep_en, seul_fr, uniq_fr, seul_en, just_en, merely_en, mais_fr, mais_en,
        puis_fr, puis_en, second2_fr, second2_en, neg_fr, neg_en, this_fr, this_en, il_fr, he_en, david_fr, david_en,
        david2_en, davida_fr, davida2_en, ni_fr, ni_en, plus_fr, nolonger_en, vraiment_fr, really_en, reell_fr, actually_en,
        certes_fr, certainly_en, seulfin_fr, onlyfin_en, serait_fr, serait_en, derriere_fr, behind_en, devant_fr,
        near_en, avec_fr, with_en, jerome_fr, jerome_en, luc_fr, luke_en, unsaint_fr, asaint_en, rubens_fr,
        rubens_en, statue_en, peint_fr, painted_en, arme_fr, armed_en, quiarme_fr, whoarmed_en ]).
ids_iii([ autre_en, autre_fr, nodep_en, nodepfr, anylion_en, partitif_fr, droite_fr, droite2_en, droite3_en, vieux_en,
          vieux_fr, mur_en, mur_fr, gravure_fr, engr_en, figure_en, figure_fr, model_en, aucun_en, femmep_fr, rel_en ]).

% des phrases à plusieurs énoncés, pour que la propriété sur les hypothèses de doute ne soit pas vide
doute(doute1, en, "No lion is visible. The painting depicts a lion.").
doute(doute2, en, "A lion. No lion.").
doute(doute3, en, "A woman with a book. A woman without a book.").
doute(doute4, fr, "Le tableau ne représente pas de lion. Un lion dort.").
doute(doute5, en, "This figure is not Saint George. Saint George kills a dragon.").

document(Id, J) :-
    (   cas_de_portee(Id, La, T, _) -> true ; doute(Id, La, T) ),
    ( memberchk(Id, [rep_fr, rep_en]) -> G = notice ; G = description ),
    J = _{id: Id, description: T, langue: La, genre: G}.

ids_du_lot(sans, Ids) :- ids_i(I), ids_iii(III), findall(D, doute(D, _, _), Ds), append([I, III, Ds], Ids).
ids_du_lot(deux, Ids) :- ids_du_lot(sans, Ids).
ids_du_lot(identites, Ids) :- ids_i(Ids).
ids_du_lot(oeuvre, Ids) :- ids_iii(Ids).

lot(Config) :- lot_lu(Config, ok), !.
lot(Config) :-
    ids_du_lot(Config, Ids), options_de_nom(Config, Os), atomic_list_concat(Os, ',', Surete),
    base(B), k_prod(K), dossier_du_test(Dir), directory_file_path(Dir, '../..', Racine),
    directory_file_path(Racine, 'oedipamaas/socle/commande.pl', Cmd),
    tmp_file(portee_codes, Tmp), make_directory(Tmp),
    directory_file_path(Tmp, 'e.jsonl', E), directory_file_path(Tmp, 's.jsonl', S),
    setup_call_cleanup(open(E, write, W, [encoding(utf8)]),
                       forall(member(Id, Ids), ( document(Id, J), json_write_dict(W, J, [width(0)]), nl(W) )),
                       close(W)),
    process_create(path(swipl), [Cmd, '--base', B, '--k', K, '--delai-ms', '600000', '--entree', E, '--sortie', S],
                   [stdout(null), stderr(pipe(Err)), process(P),
                    environment(['OEDIPAMAAS_SURETE'=Surete, 'OEDIPAMAAS_REFONTE'='', 'OEDIPAMAAS_ANCRAGE'='',
                                 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    set_stream(Err, encoding(utf8)), read_string(Err, _, Msg), close(Err), process_wait(P, Statut),
    (   Statut == exit(0), exists_file(S) -> true ; throw(error(commande_en_echec(Config, Statut, Msg), _)) ),
    setup_call_cleanup(open(S, read, R, [encoding(utf8)]), lire_lignes(R, Config), close(R)),
    forall(member(Id, Ids),
           ( ligne(Config, Id, D), D.erreur == null -> true ; throw(error(document_en_erreur(Config, Id), _)) )),
    assertz(lot_lu(Config, ok)).

lire_lignes(R, Config) :-
    read_line_to_string(R, L),
    (   L == end_of_file -> true
    ;   atom_string(A, L), atom_json_dict(A, D, []), atom_string(Id, D.document),
        assertz(ligne(Config, Id, D)), lire_lignes(R, Config) ).

sortie(Config, Id, D) :- lot(Config), ligne(Config, Id, D), !.

% les notations rendues par les prédicats ci-dessous sont des atomes
% --- accès aux codes ----------------------------------------------------------------------------------------------------

% Motif : contient(S) ou egal(S)
filtre(contient(S), N) :- sub_string(N, _, _, _, S), !.
filtre(egal(S), N) :- atom_string(S, N).
filtre(l(Ms), N) :- member(M, Ms), filtre(M, N), !.

code_de(Config, Id, Motif, C) :- sortie(Config, Id, D), member(C, D.codes), filtre(Motif, C.notation).
rang1(Config, Id, Motif, N) :- findall(X, ( code_de(Config, Id, Motif, C), C.usage.rang == 1, atom_string(X, C.notation) ), N0), sort(N0, N).
propose(Config, Id, Motif, N) :- findall(X, ( code_de(Config, Id, Motif, C), atom_string(X, C.notation) ), N0), sort(N0, N).
ecartes(Config, Id, Motif, N) :-
    sortie(Config, Id, D), findall(X, ( member(C, D.ecartes), filtre(Motif, C.notation), atom_string(X, C.notation) ), N0), sort(N0, N).

statut(C, S) :- atom_string(S, C.satisfaction.statut).

% le jeton de l'entité d'un mot (e_S_I, docs/ASSERTIONS.md : identifiants stables d'une lecture), tiré de l'arbre
entite_du_mot(Id, Mot, E) :-
    cas_de_portee(Id, _, _, Ps), nth1(S, Ps, phrase(Ms)), member(mot(I, Mot, _, _, _, _, _, _, _), Ms), !,
    atomic_list_concat([e, S, I], '_', E).

% une preuve cite l'entité E : E, ou son nom n_E, dans le terme de la preuve ou parmi ses référents. Les noms de variables
% des définitions, v(e_1_1), ne sont pas des entités : ils sont retirés du terme avant la recherche.
preuve_cite(P, E) :-
    (   dict_pairs(P.referents, _, Ps), member(_-V, Ps), atom_string(E, V) -> true
    ;   re_replace("v\\([A-Za-z0-9_]+\\)", "v", P.terme, T, [global(true)]),
        format(string(Motif), "(?<![A-Za-z0-9_])(n_)?~w(?![A-Za-z0-9_])", [E]),
        re_match(Motif, T)
    ), !.

codes_citant(Config, Id, Motif, E, N) :-
    findall(X,
            ( code_de(Config, Id, Motif, C), member(P, C.satisfaction.preuves), preuve_cite(P, E), atom_string(X, C.notation) ), N0),
    sort(N0, N).

% --- empreinte d'une ligne hors « versions » et « couts_ms » -------------------------------------------------------------

canon(D, d(Ps)) :- is_dict(D), !, dict_pairs(D, _, Ps0), maplist([K-V, K-W]>>canon(V, W), Ps0, Ps).
canon(L, Cs) :- is_list(L), !, maplist(canon, L, Cs).
canon(X, X).

empreinte(D0, H) :-
    ( del_dict(versions, D0, _, D1) -> true ; D1 = D0 ), ( del_dict(couts_ms, D1, _, D2) -> true ; D2 = D1 ),
    canon(D2, C), variant_sha1(C, H).

% =====================================================================================================================
% Partie I
% =====================================================================================================================

george(contient("(GEORGE)")).
michel(l([contient("MICHAEL"), egal('11G182'), contient("11G183")])).
david(contient("(DAVID)")).

% cas niés : Id, motif du code de l'individu
nie(neg_fr, M) :- george(M).          nie(neg_en, M) :- george(M).
nie(this_fr, M) :- george(M).         nie(this_en, M) :- george(M).
nie(il_fr, M) :- george(M).           nie(he_en, M) :- george(M).
nie(david_fr, M) :- david(M).         nie(david2_en, M) :- david(M).
nie(plus_fr, M) :- george(M).         nie(nolonger_en, M) :- george(M).
nie(vraiment_fr, M) :- george(M).     nie(really_en, M) :- george(M).
nie(reell_fr, M) :- george(M).        nie(actually_en, M) :- george(M).
nie(certes_fr, M) :- george(M).       nie(certainly_en, M) :- george(M).
nie(seulfin_fr, M) :- george(M).      nie(onlyfin_en, M) :- george(M).
nie(ni_fr, M) :- george(M).
nie(mais_fr, M) :- george(M).         nie(mais_en, M) :- george(M).

% la lecture actuelle nie déjà (cc « ni », « neither … nor ») : la précondition « le code sort sans l'option » est
% impossible ; on ne fixe que l'absence
nie_sans_precondition(ni_fr, M) :- michel(M).
nie_sans_precondition(ni_en, M) :- george(M).
nie_sans_precondition(ni_en, M) :- michel(M).

present(aff_fr).  present(aff_en).
present(seul_fr). present(seul_en). present(uniq_fr). present(just_en). present(merely_en).
present(puis_fr). present(puis_en). present(second2_fr). present(second2_en).

saint_apres_preposition(derriere_fr, contient("(GEORGE)")).  saint_apres_preposition(behind_en, contient("(GEORGE)")).
saint_apres_preposition(devant_fr, contient("(GEORGE)")).    saint_apres_preposition(near_en, contient("(GEORGE)")).
saint_apres_preposition(avec_fr, contient("(GEORGE)")).      saint_apres_preposition(with_en, contient("(GEORGE)")).
saint_apres_preposition(jerome_fr, contient("(JEROME)")).    saint_apres_preposition(jerome_en, contient("(JEROME)")).
saint_apres_preposition(luc_fr, contient("(LUKE)")).

sortie_inchangee(unsaint_fr).  sortie_inchangee(asaint_en).                                    % I-d
sortie_inchangee(rubens_fr).   sortie_inchangee(rubens_en).   sortie_inchangee(statue_en).     % hors de I
sortie_inchangee(peint_fr).    sortie_inchangee(painted_en).  sortie_inchangee(arme_fr).       % passif, propriété
sortie_inchangee(armed_en).    sortie_inchangee(quiarme_fr).  sortie_inchangee(whoarmed_en).

:- begin_tests(portee_codes_identite, [condition(prerequis)]).

% témoins : « Ce personnage est saint Georges » : 11H(GEORGE) au premier rang, avec et sans
test(temoin, [forall(( member(Id, [aff_fr, aff_en]), member(C, [sans, identites, deux]) ))]) :-
    rang1(C, Id, egal('11H(GEORGE)'), N), assertion(Id-C-N == Id-C-['11H(GEORGE)']).
test(georges_present, [forall(( present(Id), member(C, [identites, deux]) ))]) :-
    george(M), rang1(C, Id, M, N), assertion(Id-C-N \== Id-C-[]),
    ecartes(C, Id, M, E), assertion(Id-E == Id-[]),
    forall(( code_de(C, Id, M, K), statut(K, S) ),
           assertion(\+ memberchk(S, [contradictoire, suffisante_ecartee]))).
% notice : « Le personnage représenté est saint Georges » : Georges proposé avec l'option, dans les deux langues
test(notice_proposee, [forall(( member(Id, [rep_fr, rep_en]), member(C, [identites, deux]) ))]) :-
    george(M), propose(C, Id, M, N), assertion(Id-C-N \== Id-C-[]).
test(notice_fr_sans_option_lecture_actuelle) :- george(M), propose(sans, rep_fr, M, N), assertion(N == []).
test(notice_en_sans_option_lecture_actuelle) :- george(M), propose(sans, rep_en, M, N), assertion(N \== []).
% « … n'est pas saint Georges mais saint Michel » : Michel présent (seul le français propose sans l'option un code qui
% cite Michel : le groupe des trois archanges)
test(michel_present, [forall(member(C, [identites, deux]))]) :-
    michel(M), rang1(sans, mais_fr, M, N0), assertion(N0 \== []),
    rang1(C, mais_fr, M, N), assertion(N == N0).

% cas niés : précondition sans l'option, puis absence au premier rang
test(individu_absent, [forall(( nie(Id, M), member(C, [identites, deux]) ))]) :-
    rang1(sans, Id, M, Sans), assertion(Id-precondition-Sans \== Id-precondition-[]),
    rang1(C, Id, M, Avec), assertion(Id-C-Avec == Id-C-[]).
test(individu_absent_sans_precondition, [forall(( nie_sans_precondition(Id, M), member(C, [sans, identites, deux]) ))]) :-
    rang1(C, Id, M, N), assertion(Id-C-N == Id-C-[]).

% « serait saint Georges » : la lecture actuelle reste
test(serait_inchange, [forall(member(Id, [serait_fr, serait_en]))]) :-
    findall(N-R, ( code_de(sans, Id, contient(""), K), N = K.notation, R = K.usage.rang ), L0),
    findall(N-R, ( code_de(identites, Id, contient(""), K), N = K.notation, R = K.usage.rang ), L),
    assertion(Id-L == Id-L0).

% prépositions : le saint reste affirmé
test(saint_apres_preposition, [forall(saint_apres_preposition(Id, M))]) :-
    rang1(sans, Id, M, N0), assertion(Id-precondition-N0 \== Id-precondition-[]),
    rang1(identites, Id, M, N), assertion(Id-N == Id-N0).

test(sortie_inchangee, [forall(sortie_inchangee(Id))]) :-
    sortie(sans, Id, D0), sortie(identites, Id, D), empreinte(D0, H0), empreinte(D, H), assertion(Id-H == Id-H0).

:- end_tests(portee_codes_identite).

% =====================================================================================================================
% Partie III
% =====================================================================================================================

c48(egal('48C514')).

:- begin_tests(portee_codes_oeuvre, [condition(prerequis)]).

% « The painting depicts another painting » : aucune preuve de 48C514 ne cite l'œuvre, l'objet l'appuie encore
test(autre_tableau, [forall(( member(Id-Su-Obj, [autre_en-painting-5, autre_fr-tableau-6]),
                              member(C, [oeuvre, deux]) ))]) :-
    entite_du_mot(Id, Su, S), atomic_list_concat([e_1, Obj], '_', O), c48(M),
    codes_citant(sans, Id, M, S, N0), assertion(Id-precondition-N0 == Id-precondition-['48C514']),
    codes_citant(C, Id, M, S, NS), assertion(Id-C-sujet-NS == Id-C-sujet-[]),
    codes_citant(C, Id, M, O, NO), assertion(Id-C-objet-NO == Id-C-objet-['48C514']).
% « does not depict a lion » : plus aucun 48C514
test(nie_plus_de_48c514, [forall(( member(Id, [nodep_en, nodepfr, anylion_en]), member(C, [oeuvre, deux]) ))]) :-
    c48(M), propose(sans, Id, M, N0), assertion(Id-precondition-N0 == Id-precondition-['48C514']),
    propose(C, Id, M, N), ecartes(C, Id, M, E), assertion(Id-C-N-E == Id-C-[]-[]).
% le partitif : la lecture actuelle ne propose déjà rien (aucune précondition possible)
test(partitif_aucun_48c514, [forall(member(C, [oeuvre, deux]))]) :-
    c48(M), propose(C, partitif_fr, M, N), ecartes(C, partitif_fr, M, E), assertion(N-E == []-[]).
% « représente à droite un lion » et les autres sujets : l'œuvre n'est citée dans aucune preuve
test(sujet_cite_nulle_part,
     [forall(( member(Id-Su, [droite_fr-tableau, droite2_en-painting, droite3_en-painting, vieux_en-painting,
                              mur_en-painting, mur_fr-tableau, gravure_fr-gravure, engr_en-engraving]),
               member(C, [oeuvre, deux]) ))]) :-
    entite_du_mot(Id, Su, S),
    codes_citant(sans, Id, contient(""), S, N0), assertion(Id-precondition-N0 \== Id-precondition-[]),
    codes_citant(C, Id, contient(""), S, N), assertion(Id-C-N == Id-C-[]).
% le contenu montré garde son appui
test(contenu_appuie_encore, [forall(member(Id-Obj, [droite_fr-lion, mur_en-ship, mur_fr-navire, engr_en-ship]))]) :-
    entite_du_mot(Id, Obj, O),
    codes_citant(sans, Id, contient(""), O, N0), assertion(Id-precondition-N0 \== Id-precondition-[]),
    codes_citant(oeuvre, Id, contient(""), O, N), assertion(Id-N == Id-N0).
% figures : en anglais la figure garde son appui ; en français la perte est déclarée
test(figure_en_inchangee) :-
    sortie(sans, figure_en, D0), sortie(oeuvre, figure_en, D), empreinte(D0, H0), empreinte(D, H), assertion(H == H0),
    codes_citant(oeuvre, figure_en, contient(""), e_1_2, N), assertion(N \== []).
test(figure_fr_perte_declaree) :-
    codes_citant(sans, figure_fr, contient(""), e_1_2, N0), assertion(N0 \== []),
    codes_citant(oeuvre, figure_fr, contient(""), e_1_2, N), assertion(N == []).
test(sortie_inchangee, [forall(member(Id, [model_en, aucun_en, femmep_fr, rel_en]))]) :-
    sortie(sans, Id, D0), sortie(oeuvre, Id, D), empreinte(D0, H0), empreinte(D, H), assertion(Id-H == Id-H0).

:- end_tests(portee_codes_oeuvre).

% =====================================================================================================================
% Versions, propriétés sur la sortie, non-régression
% =====================================================================================================================

:- begin_tests(portee_codes_versions, [condition(prerequis)]).

% les options figurent dans versions.reglages, et aucune trace n'est ajoutée
test(reglages, [forall(member(C-Id, [identites-neg_fr, oeuvre-autre_en, deux-neg_fr]))]) :-
    options_de_nom(C, Os), sortie(C, Id, D), sortie(sans, Id, D0),
    findall(S, ( member(O, Os), atom_string(O, S) ), Attendu),
    assertion(D.versions.reglages.surete == Attendu), assertion(D0.versions.reglages.surete == []),
    dict_keys(D, K), dict_keys(D0, K0), assertion(K == K0),
    dict_keys(D.versions.reglages, R), dict_keys(D0.versions.reglages, R0), assertion(R == R0).

:- end_tests(portee_codes_versions).

dict_keys(D, Ks) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks).

% réfutations : codes écartés, contradictoires, ou à raison de non-établissement « contradiction » / « refutation_locale »
refutations(D, Rs) :-
    findall(X,
            (   member(C, D.ecartes), X = C.notation
            ;   member(C, D.codes),
                (   memberchk(C.satisfaction.statut, ["contradictoire", "suffisante_ecartee"]) -> true
                ;   member(R, C.raisons_non_etablissement), memberchk(R.code, ["contradiction", "refutation_locale"]),
                    R.disponible == true ),
                X = C.notation
            ), Rs0),
    sort(Rs0, Rs).
% hypothèses de doute : negation_autre_designation, negation_autre_sens (nature designation ou lecture)
doutes(D, Hs) :-
    findall(N-H, ( member(C, D.codes), N = C.notation, member(Y, C.hypotheses), H = Y.contenu,
                   sub_string(H, 0, _, _, "negation_autre") ), Hs0),
    sort(Hs0, Hs).

% le seul cas excepté : le sujet d'un partitif nié corrigé
excepte(partitif_fr).
excepte(doute4).

:- begin_tests(portee_codes_proprietes, [condition(prerequis)]).

test(refutations_incluses, [forall(( ids_du_lot(sans, Ids), member(Id, Ids), \+ excepte(Id) ))]) :-
    sortie(sans, Id, D0), sortie(deux, Id, D), refutations(D0, R0), refutations(D, R),
    subtract(R0, R, Levees), assertion(Id-Levees == Id-[]).
% les doutes d'avant restent sur tout code encore présent
test(doutes_inclus, [forall(( ids_du_lot(sans, Ids), member(Id, Ids), \+ excepte(Id) ))]) :-
    sortie(sans, Id, D0), sortie(deux, Id, D), doutes(D0, H0), doutes(D, H),
    findall(N-X, ( member(N-X, H0), \+ memberchk(N-X, H), member(C, D.codes), C.notation == N ), Perdus),
    assertion(Id-Perdus == Id-[]).
% la propriété n'est pas vide : des doutes existent sans les options
test(des_doutes_sans_option) :-
    findall(Id, ( doute(Id, _, _), sortie(sans, Id, D), doutes(D, H), H \== [] ), Ids), assertion(Ids \== []).

:- end_tests(portee_codes_proprietes).

% --- non-régression ------------------------------------------------------------------------------------------------------

:- dossier_du_test(D), directory_file_path(D, 'donnees_portee/sorties_sans_option.pl', F),
   (   exists_file(F)
   ->  setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                          ( repeat, read_term(S, T, []),
                            ( T == end_of_file -> !
                            ; T = sortie_main(I, H) -> assertz(empreinte_main(I, H)), fail
                            ; T = reference(N, H2) -> assertz(reference_de(N, H2)), fail
                            ; fail ) ),
                          close(S))
   ;   true ).

sha_du_fichier(F, Hex) :- crypto_file_hash(F, Hex, [algorithm(sha256)]).

memes_donnees :-
    prerequis, k_prod(K), base(B),
    directory_file_path(K, 'k.pl', Kf), directory_file_path(B, 'requetes_index.pl', Rf),
    sha_du_fichier(Kf, HK), reference_de(k, HK), sha_du_fichier(Rf, HR), reference_de(requetes_index, HR).

:- begin_tests(portee_codes_non_regression, [condition(memes_donnees)]).

test(sans_les_options_comme_main, [forall(( ids_du_lot(sans, Ids), member(Id, Ids) ))]) :-
    sortie(sans, Id, D), empreinte(D, H), assertion(empreinte_main(Id, _)), empreinte_main(Id, H0),
    assertion(Id-H == Id-H0).

:- end_tests(portee_codes_non_regression).
