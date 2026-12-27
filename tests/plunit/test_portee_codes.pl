/*  La portée, parties I et III, sur les CODES : la commande publique, avec le K de production, passe 1.
    docs/PORTEE_NEGATION_MODALITE.md 0.10, § « Mise en œuvre de I et III » (« Tests prescrits », « Conditions des tests »,
    « Propriétés », « Non-régression ») et « Décisions de l'implémentation ». « Au premier rang » veut dire usage.rang 1.
    Les phrases sont celles de donnees_portee/arbres.pl et arbres_012.pl (mêmes textes).

    SANS OBJET (0.6 : « un cas dont la précondition ne tient pas est déclaré "sans objet" et ne compte pas comme
    réussi »). La précondition (le code sort sans l'option) est évaluée au CHARGEMENT, à chaque exécution, sur la sortie
    sans option : le test d'un cas qui ne la remplit pas est déclaré blocked('sans objet : …'). plunit le compte à part
    (« N tests are blocked », détail avec run_tests(all, [show_blocked(true)])), jamais parmi les réussis, et la liste est
    écrite sur la sortie d'erreur. Rien n'est désactivé à la main : si la précondition tient, le test s'exécute.

    Demande : OEDIPAMAAS_BASE (base compilée avec requetes_index.pl), OEDIPAMAAS_K_PRODUCTION (dossier du K de
    production, passe 1 : k.pl, manifeste.pl ; restauration :
    cat /mnt/project-files/k_production_2612/passe1.tar.xz.part* | tar -xJf -), OEDIPAMAAS_UDPIPE et
    OEDIPAMAAS_MODELES. Sinon tout est SAUTÉ avec un message (la CI n'a ni le K ni la base).

    La commande est lancée au plus quatre fois par exécution de ce fichier pour le noyau, une à la fois (une
    configuration d'options par lot, à la première demande ; le lot sans option l'est au chargement, pour les
    préconditions), et quatre fois pour le chemin historique, qui ne demande pas le K.

    Non-régression des sorties : donnees_portee/sorties_sans_option.pl porte, pour chaque phrase, une empreinte de la
    ligne de sortie de main (343dbcee, protocole 1.9) hors « versions » et « couts_ms », avec le K et la base ci-dessus nommés par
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
        rubens_en, statue_en, peint_fr, painted_en, arme_fr, armed_en, quiarme_fr, whoarmed_en,
        ndr_fr, ndrd_fr, npder_fr, npdev_fr, ndr_en, ndrd_en,
        % 0.12 : propositions coordonnées, témoins, conjoint nié, sujet à déterminant négatif
        coord_virg_fr, coord_et_fr, coord_mais_fr, coord_neg2_fr, coord_et_en, coord_et2_en, coord_mais_en, virg3_en,
        coord_aff_fr, coord_aff_en, marg_seule_fr, marg_seule_en, michel_seul_fr, michel_seul_en,
        either_en, either2_en, nonplus_fr, nonplus2_fr, aucunp_fr, aucunp_en ]).
ids_iii([ autre_en, autre_fr, nodep_en, nodepfr, anylion_en, partitif_fr, droite_fr, droite2_en, droite3_en, vieux_en,
          vieux_fr, mur_en, mur_fr, gravure_fr, engr_en, figure_en, figure_fr, model_en, aucun_en, femmep_fr, rel_en,
          gau1_fr, gau2_fr, gau3_fr, gau4_fr, gau5_fr, arr1_fr, arr2_fr, arr3_fr, arr4_fr, arr5_fr,
          plan3_fr, plan4_fr, pla5_fr, dro1_fr, dro2_fr, dro3_fr,
          dest_en, dest_her_en, dest3_fr, dest_lui_fr, dest_femme_fr,
          femme_dest_fr, woman_dest_en, seul_dro_fr, seul_roi_fr,
          coords3_fr, coords3_en, coords4_fr, coords4_en ]).                      % 0.12 : sujets coordonnés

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
    ;   re_replace("v\\([A-Za-z0-9_]+\\)"/g, "v", P.terme, T, []),     % /g : « global(true) » est ignoré par library(pcre)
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

% « ni … ni », « neither … nor » : les deux sont absents ; la lecture actuelle nie déjà, la précondition ne tient pas
% (0.6 : sans objet)
nie(ni_fr, M) :- michel(M).
nie(ni_en, M) :- george(M).
nie(ni_en, M) :- michel(M).
% 0.12 : Georges nié dans la première proposition ; le conjoint qui porte sa négation ; le sujet à déterminant négatif
nie(coord_virg_fr, M) :- george(M).   nie(coord_et_fr, M) :- george(M).    nie(coord_mais_fr, M) :- george(M).
nie(coord_neg2_fr, M) :- george(M).   nie(coord_neg2_fr, M) :- michel(M).
nie(coord_et_en, M) :- george(M).     nie(coord_et2_en, M) :- george(M).   nie(coord_mais_en, M) :- george(M).
nie(virg3_en, M) :- george(M).
nie(either_en, M) :- george(M).       nie(either_en, M) :- michel(M).
nie(either2_en, M) :- george(M).      nie(either2_en, M) :- michel(M).
nie(nonplus_fr, M) :- george(M).      nie(nonplus_fr, M) :- michel(M).
nie(nonplus2_fr, M) :- george(M).     nie(nonplus2_fr, M) :- michel(M).
nie(aucunp_fr, M) :- george(M).       nie(aucunp_en, M) :- george(M).

present(aff_fr).  present(aff_en).
present(seul_fr). present(seul_en). present(uniq_fr). present(just_en). present(merely_en).
present(puis_fr). present(puis_en). present(second2_fr). present(second2_en).

saint_apres_preposition(derriere_fr, contient("(GEORGE)")).  saint_apres_preposition(behind_en, contient("(GEORGE)")).
saint_apres_preposition(devant_fr, contient("(GEORGE)")).    saint_apres_preposition(near_en, contient("(GEORGE)")).
saint_apres_preposition(avec_fr, contient("(GEORGE)")).      saint_apres_preposition(with_en, contient("(GEORGE)")).
saint_apres_preposition(jerome_fr, contient("(JEROME)")).    saint_apres_preposition(jerome_en, contient("(JEROME)")).
saint_apres_preposition(luc_fr, contient("(LUKE)")).
% 0.7 : la préposition ou l'adverbe de lieu hors de P, sous la négation
saint_apres_preposition(ndr_fr, contient("(GEORGE)")).       saint_apres_preposition(ndrd_fr, contient("(GEORGE)")).
saint_apres_preposition(npder_fr, contient("(JEROME)")).     saint_apres_preposition(npdev_fr, contient("(JEROME)")).
saint_apres_preposition(ndr_en, contient("(GEORGE)")).       saint_apres_preposition(ndrd_en, contient("(GEORGE)")).

sortie_inchangee(unsaint_fr).  sortie_inchangee(asaint_en).                                    % I-d
sortie_inchangee(rubens_fr).   sortie_inchangee(rubens_en).   sortie_inchangee(statue_en).     % hors de I
sortie_inchangee(peint_fr).    sortie_inchangee(painted_en).                                   % passif
sortie_inchangee(quiarme_fr).  sortie_inchangee(whoarmed_en).                                  % propriété niée
% « saint Georges n'est pas armé » (arme_fr, armed_en) est hors de I : 0.8, aucun test ne fige sa lecture

% les codes dont une preuve cite l'objet SANS citer le sujet : l'appui propre du contenu montré. Une preuve qui conjoint
% le sujet et l'objet tombe avec l'appui du sujet. § III, puce « La règle » : « l'entité du sujet, son nom et ses
% propriétés non niées passent de « represente » à « non_ancre » » ; et « La relation de représentation est récursive » :
% « Un atome de contenu ne tire son appui que d'un référent figuré ». Exemple : 47G6 (« instruments et machines ~
% construction ») sur « Le tableau montre … un navire », prouvé sans l'option par le tableau (machine) ET le navire
% (construction) : sa perte est conforme. Un code qui garde une preuve sans le sujet doit rester.
codes_du_contenu(Config, Id, O, S, N) :-
    findall(X,
            ( code_de(Config, Id, contient(""), C), member(P, C.satisfaction.preuves),
              preuve_cite(P, O), \+ preuve_cite(P, S), atom_string(X, C.notation) ), N0),
    sort(N0, N).
sujet_de(Id, S) :- cas_de(sujet_cite_nulle_part, c(Id, Su, oeuvre)), !, entite_du_mot(Id, Su, S).

% --- les cas à précondition -------------------------------------------------------------------------------------------
% cas_de(Test, Cas) ; precondition(Test, Cas) : ce que la sortie SANS l'option doit montrer ; corps(Test, Cas)

c48(egal('48C514')).

% le nom du motif d'un cas nié, pour le titre du test (ni … ni : deux individus)
individu(M, georges) :- george(M), !.
individu(M, david) :- david(M), !.
individu(_, michel).

cas_de(individu_absent, c(Id, Qui, M, C)) :- nie(Id, M), individu(M, Qui), member(C, [identites, deux]).
cas_de(michel_present, c(mais_fr, C)) :- member(C, [identites, deux]).
cas_de(saint_apres_preposition, c(Id, M)) :- saint_apres_preposition(Id, M).
cas_de(autre_tableau, c(Id, Su, Obj, C)) :-
    member(Id-Su-Obj, [autre_en-painting-5, autre_fr-tableau-6]), member(C, [oeuvre, deux]).
cas_de(nie_plus_de_48c514, c(Id, C)) :- member(Id, [nodep_en, nodepfr, anylion_en]), member(C, [oeuvre, deux]).
cas_de(sujet_cite_nulle_part, c(Id, Su, C)) :-
    member(Id-Su, [droite_fr-tableau, droite2_en-painting, droite3_en-painting, vieux_en-painting, mur_en-painting,
                   mur_fr-tableau, gravure_fr-gravure, engr_en-engraving,
                   % 0.7 : « à gauche », « à l'arrière-plan », « au premier plan », « à droite » ; puis les destinataires
                   gau1_fr-tableau, gau2_fr-tableau, gau3_fr-tableau, gau4_fr-tableau, gau5_fr-gravure,
                   arr1_fr-tableau, arr2_fr-tableau, arr3_fr-tableau, arr4_fr-tableau, arr5_fr-gravure,
                   plan3_fr-tableau, plan4_fr-tableau, pla5_fr-tableau,
                   dro1_fr-tableau, dro2_fr-tableau, dro3_fr-tableau,
                   dest_en-painting, dest_her_en-painting, dest3_fr-tableau, dest_lui_fr-tableau,
                   dest_femme_fr-gravure]),
    member(C, [oeuvre, deux]).
cas_de(contenu_appuie_encore, c(Id, Obj)) :-
    member(Id-Obj, [droite_fr-lion, mur_en-ship, mur_fr-navire, engr_en-ship, gau1_fr-lion, gau2_fr-lion, arr2_fr-navire,
                    pla5_fr-navire, dro1_fr-navire, dest_femme_fr-navire]).
cas_de(figure_fr_perte_declaree, c(figure_fr)).
% 0.12 : la seconde proposition garde ses codes ; second(Id, LaMêmePropositionÉcriteSeule)
cas_de(second_conserve, c(Id, Seule, C)) :- second(Id, Seule), member(C, [identites, deux]).
cas_de(temoin_personnage, c(Id, Qui, M, C)) :- temoin_012(Id, M), individu(M, Qui), member(C, [identites, deux]).
cas_de(sujet_cite_nulle_part, c(Id, Su, C)) :- sujet_coordonne(Id, Su), member(C, [oeuvre, deux]).
cas_de(contenu_des_sujets_coordonnes, c(Id, C)) :- member(Id, [coords3_fr, coords3_en, coords4_fr, coords4_en]),
    member(C, [oeuvre, deux]).

second(coord_virg_fr, michel_seul_fr).    second(coord_et_fr, marg_seule_fr).    second(coord_mais_fr, marg_seule_fr).
second(coord_et_en, marg_seule_en).       second(coord_et2_en, marg_seule_en).   second(coord_mais_en, marg_seule_en).
second(virg3_en, michel_seul_en).

% témoins affirmés qui ont, sans l'option, un code portant le nom (avec ce K, aucun pour Margaret ni pour « Michael »)
temoin_012(michel_seul_fr, M) :- michel(M).
temoin_012(coord_aff_fr, M) :- george(M).         temoin_012(coord_aff_fr, M) :- michel(M).
temoin_012(coord_aff_en, M) :- george(M).

sujet_coordonne(coords3_fr, gravure).      sujet_coordonne(coords3_fr, dessin).
sujet_coordonne(coords3_en, engraving).    sujet_coordonne(coords3_en, drawing).
sujet_coordonne(coords4_fr, tableau).      sujet_coordonne(coords4_fr, gravure).
sujet_coordonne(coords4_en, painting).     sujet_coordonne(coords4_en, engraving).

% les codes proposés à la fois par la phrase coordonnée et par sa seconde proposition écrite seule
communs(Config, Id, Seule, N) :-
    propose(Config, Id, contient(""), N1), propose(Config, Seule, contient(""), N2), ord_intersection(N1, N2, N).
% les codes dont une preuve cite un jeton de Des et aucun jeton de Sans
codes_des_jetons(Config, Id, Des, Sans, N) :-
    findall(X,
            ( code_de(Config, Id, contient(""), C), member(P, C.satisfaction.preuves),
              once(( member(E, Des), preuve_cite(P, E) )), \+ ( member(F, Sans), preuve_cite(P, F) ),
              atom_string(X, C.notation) ), N0),
    sort(N0, N).

precondition(individu_absent, c(Id, _, M, _)) :- rang1(sans, Id, M, N), N \== [].
precondition(michel_present, c(Id, _)) :- michel(M), rang1(sans, Id, M, N), N \== [].
precondition(saint_apres_preposition, c(Id, M)) :- rang1(sans, Id, M, N), N \== [].
precondition(autre_tableau, c(Id, Su, _, _)) :-
    entite_du_mot(Id, Su, S), c48(M), codes_citant(sans, Id, M, S, N), N \== [].
precondition(nie_plus_de_48c514, c(Id, _)) :- c48(M), propose(sans, Id, M, N), N \== [].
precondition(sujet_cite_nulle_part, c(Id, Su, _)) :-
    entite_du_mot(Id, Su, S), codes_citant(sans, Id, contient(""), S, N), N \== [].
precondition(contenu_appuie_encore, c(Id, Obj)) :-
    entite_du_mot(Id, Obj, O), sujet_de(Id, S), codes_du_contenu(sans, Id, O, S, N), N \== [].
precondition(figure_fr_perte_declaree, c(Id)) :- codes_citant(sans, Id, contient(""), e_1_2, N), N \== [].
precondition(second_conserve, c(Id, Seule, _)) :- communs(sans, Id, Seule, N), N \== [].
precondition(temoin_personnage, c(Id, _, M, _)) :- rang1(sans, Id, M, N), N \== [].
precondition(contenu_des_sujets_coordonnes, c(Id, _)) :- contenu_hors_sujets(sans, Id, N), N \== [].

% les codes prouvés par le contenu montré (« lion ») sans aucun des sujets coordonnés
contenu_hors_sujets(Config, Id, N) :-
    entite_du_mot(Id, lion, O), findall(S, ( sujet_coordonne(Id, Su), entite_du_mot(Id, Su, S) ), Ss),
    codes_des_jetons(Config, Id, [O], Ss, N).

corps(individu_absent, c(Id, _, M, C)) :- rang1(C, Id, M, N), assertion(Id-C-N == Id-C-[]).
% « … n'est pas saint Georges mais saint Michel » : Michel présent (seul le français propose sans l'option un code qui
% cite Michel : le groupe des trois archanges)
corps(michel_present, c(Id, C)) :- michel(M), rang1(sans, Id, M, N0), rang1(C, Id, M, N), assertion(N == N0).
% prépositions : le saint reste affirmé
corps(saint_apres_preposition, c(Id, M)) :- rang1(sans, Id, M, N0), rang1(identites, Id, M, N), assertion(Id-N == Id-N0).
% « The painting depicts another painting » : aucune preuve de 48C514 ne cite l'œuvre, l'objet l'appuie encore
corps(autre_tableau, c(Id, Su, Obj, C)) :-
    entite_du_mot(Id, Su, S), atomic_list_concat([e_1, Obj], '_', O), c48(M),
    codes_citant(C, Id, M, S, NS), assertion(Id-C-sujet-NS == Id-C-sujet-[]),
    codes_citant(C, Id, M, O, NO), assertion(Id-C-objet-NO == Id-C-objet-['48C514']).
% « does not depict a lion » : plus aucun 48C514
corps(nie_plus_de_48c514, c(Id, C)) :-
    c48(M), propose(C, Id, M, N), ecartes(C, Id, M, E), assertion(Id-C-N-E == Id-C-[]-[]).
% « représente à droite un lion » et les autres sujets : l'œuvre n'est citée dans aucune preuve
corps(sujet_cite_nulle_part, c(Id, Su, C)) :-
    entite_du_mot(Id, Su, S), codes_citant(C, Id, contient(""), S, N), assertion(Id-C-N == Id-C-[]).
% le contenu montré garde son appui
corps(contenu_appuie_encore, c(Id, Obj)) :-
    entite_du_mot(Id, Obj, O), sujet_de(Id, S), codes_du_contenu(sans, Id, O, S, N0),
    codes_citant(oeuvre, Id, contient(""), O, N), assertion(Id-N == Id-N0).
% figures : en français la perte est déclarée
corps(figure_fr_perte_declaree, c(Id)) :- codes_citant(oeuvre, Id, contient(""), e_1_2, N), assertion(N == []).
% 0.12, § « Le sujet et les conjoints » : la proposition coordonnée « est lu[e] comme un prédicat à part, avec son propre
% sujet ». Ce qu'elle donnait avec la phrase écrite seule, et que la phrase seule donne encore sous l'option, la phrase
% coordonnée le donne encore : au premier rang comme avant, et sans être écarté
corps(second_conserve, c(Id, Seule, C)) :-
    communs(sans, Id, Seule, K), propose(C, Seule, contient(""), NS), ord_intersection(K, NS, Attendus),
    assertion(Id-C-attendus-Attendus \== Id-C-attendus-[]),
    propose(C, Id, contient(""), N), ord_subtract(Attendus, N, Perdus), assertion(Id-C-perdus-Perdus == Id-C-perdus-[]),
    rang1(sans, Id, contient(""), R0), ord_intersection(Attendus, R0, A1),
    rang1(C, Id, contient(""), R), ord_subtract(A1, R, P1), assertion(Id-C-rang1-P1 == Id-C-rang1-[]),
    ecartes(C, Id, contient(""), E), ord_intersection(E, Attendus, E1), assertion(Id-C-ecartes-E1 == Id-C-ecartes-[]).
% témoins positifs : le code qui porte le nom est au premier rang sous l'option comme sans elle
corps(temoin_personnage, c(Id, _, M, C)) :-
    rang1(sans, Id, M, N0), rang1(C, Id, M, N), ord_subtract(N0, N, Perdus), assertion(Id-C-Perdus == Id-C-[]).
corps(contenu_des_sujets_coordonnes, c(Id, C)) :-
    contenu_hors_sujets(sans, Id, N0), contenu_hors_sujets(C, Id, N), ord_subtract(N0, N, Perdus),
    assertion(Id-C-Perdus == Id-C-[]).

% au chargement : la précondition, évaluée sur la sortie sans option. Une erreur ne bloque pas le test : il s'exécute et
% échoue (pas de repli silencieux)
sans_objet(T, Cas) :-
    prerequis,
    catch(\+ precondition(T, Cas), E, ( print_message(warning, E), fail )).

% le titre d'un test est un atome (plunit refuse un terme composé) : le nom du groupe et le cas, sans le motif des codes
titre_du_cas(T, Cas, Titre) :-
    Cas =.. [c|Args0], exclude(motif, Args0, Args), atomic_list_concat([T|Args], ' ', Titre).
motif(M) :- compound(M).

test_du_cas(T, Cas, (test(Titre, Options) :- corps(T, Cas))) :-
    titre_du_cas(T, Cas, Titre),
    (   sans_objet(T, Cas)
    ->  format(string(R), "sans objet : sans l'option, la précondition de ~w ne tient pas", [Titre]),
        atom_string(A, R), Options = [blocked(A)],
        format(user_error, "test_portee_codes : SANS OBJET : ~w~n", [Titre])
    ;   Options = [] ).

% remplace « tests_a_precondition(T). » par un test par cas
term_expansion(tests_a_precondition(T), Tests) :-
    findall(Test, ( cas_de(T, Cas), test_du_cas(T, Cas, Test) ), Tests).

% l'outil lui-même (sans prérequis) : TOUS les noms de variables de définition sont ignorés, pas seulement le premier
:- begin_tests(portee_codes_outils).

preuve_type(_{terme:"preuve(c,[v(e_1_2)-e_1_7],[type(v(e_1_2),objet),appui(e_1_7,n_e_1_9)])", referents:_{e_1_2:"e_1_7"}}).

test(entite_citee, [forall(member(E, [e_1_7, e_1_9]))]) :- preuve_type(P), preuve_cite(P, E).
test(variable_de_definition_non_citee, [fail]) :- preuve_type(P), preuve_cite(P, e_1_2).
test(entite_voisine_non_citee, [fail]) :- preuve_type(P), preuve_cite(P, e_1_70).

:- end_tests(portee_codes_outils).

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
% § « Les tests » (0.10) : « … but Saint Michael » garde l'attente prescrite, qui veut Michel présent (au premier rang) ;
% l'échec en anglais, dû à l'analyse, est une limite déclarée : « échec connu » (fixme), aux deux niveaux (assertions :
% test_portee_identite.pl), et le but échoue vraiment quand l'attente n'est pas tenue.
% Buts simples, sans assertion/1 : sous fixme, plunit compte « passed » un test dont seule une assertion échoue
test(michel_present_en,
     [forall(member(C, [identites, deux])),
      fixme('limite déclarée, portée § « Les tests » : « … but Saint Michael » mal analysé en anglais ; Michel présent reste attendu')]) :-
    michel(M), rang1(C, mais_en, M, N), N \== [].
% les cas à précondition (« sans objet » quand le code ne sort pas sans l'option)
tests_a_precondition(michel_present).
tests_a_precondition(individu_absent).
tests_a_precondition(second_conserve).
tests_a_precondition(temoin_personnage).

% « serait saint Georges » : la lecture actuelle reste
test(serait_inchange, [forall(member(Id, [serait_fr, serait_en]))]) :-
    findall(N-R, ( code_de(sans, Id, contient(""), K), N = K.notation, R = K.usage.rang ), L0),
    findall(N-R, ( code_de(identites, Id, contient(""), K), N = K.notation, R = K.usage.rang ), L),
    assertion(Id-L == Id-L0).

tests_a_precondition(saint_apres_preposition).

test(sortie_inchangee, [forall(sortie_inchangee(Id))]) :-
    sortie(sans, Id, D0), sortie(identites, Id, D), empreinte(D0, H0), empreinte(D, H), assertion(Id-H == Id-H0).

:- end_tests(portee_codes_identite).

% =====================================================================================================================
% Partie III
% =====================================================================================================================

:- begin_tests(portee_codes_oeuvre, [condition(prerequis)]).

tests_a_precondition(autre_tableau).
tests_a_precondition(nie_plus_de_48c514).
% le partitif (0.6 : « s'écrit sur ce qui se voit : le tableau n'est pas nié, et 48C514 est absent ») : ici les codes ;
% « le tableau n'est pas nié » se voit sur les assertions (test_portee_oeuvre.pl). La lecture actuelle ne propose déjà
% pas 48C514 : ce test garde que la correction n'en fait apparaître aucun
test(partitif_aucun_48c514, [forall(member(C, [oeuvre, deux]))]) :-
    c48(M), propose(C, partitif_fr, M, N), ecartes(C, partitif_fr, M, E), assertion(N-E == []-[]).
tests_a_precondition(sujet_cite_nulle_part).
tests_a_precondition(contenu_appuie_encore).
tests_a_precondition(contenu_des_sujets_coordonnes).
% figures : en anglais la figure garde son appui ; en français la perte est déclarée
test(figure_en_inchangee) :-
    sortie(sans, figure_en, D0), sortie(oeuvre, figure_en, D), empreinte(D0, H0), empreinte(D, H), assertion(H == H0),
    codes_citant(oeuvre, figure_en, contient(""), e_1_2, N), assertion(N \== []).
tests_a_precondition(figure_fr_perte_declaree).
test(sortie_inchangee, [forall(member(Id, [model_en, aucun_en, femmep_fr, rel_en,
                                            femme_dest_fr, woman_dest_en, seul_dro_fr, seul_roi_fr]))]) :-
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

% cas exceptés : le sujet d'un partitif nié corrigé, et lui seul (0.8 : I-e ne touche pas une assertion niée, l'inclusion
% des réfutations vaut pour elle)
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

% --- le chemin historique ----------------------------------------------------------------------------------------------
% 0.7 : « les deux options ne valent que sur le chemin du noyau. Sur le chemin historique, elles sont sans effet.
% versions.reglages.surete reporte la valeur d'OEDIPAMAAS_SURETE comme aujourd'hui, et le protocole ne change pas :
% aucun champ nouveau, et protocole.pl n'est pas touché. La présente spécification et l'aide de la commande le disent. »

prerequis_historique :-
    base(_), env('OEDIPAMAAS_UDPIPE', U), access_file(U, execute), env('OEDIPAMAAS_MODELES', Mo), exists_directory(Mo).

ids_historique([aff_fr, neg_fr, neg_en, this_en, nolonger_en, partitif_fr, nodep_en, autre_fr, derriere_fr, rep_fr,
                gau2_fr, arr2_fr, dest_lui_fr, ndrd_fr, npdev_fr]).

% les réglages que main écrit (protocole.pl de main, c_reglages : les sept obligatoires ; puis ancrage, sans_sens et
% sens_en, toujours écrits par la commande). index_perime, experience et figuration n'ont pas lieu d'être ici
reglages_de_main([ancrage, budget, delai_doux, delai_ms, garde_ms, genre_par_defaut, refonte, sans_sens, sens_en, surete]).

% --- un générateur de textes (graine fixée et variable) : « sans effet » est une propriété générale --------------------
gabarit(fr, "Ce personnage n'est pas ~w ~w.").       gabarit(fr, "Ce personnage est ~w ~w.").
gabarit(fr, "Le dragon n'est pas derrière ~w ~w.").  gabarit(fr, "Le dragon n'est pas avec ~w ~w.").
gabarit(en, "This figure is not ~w ~w.").            gabarit(en, "This figure is no longer ~w ~w.").
gabarit(en, "The dragon is not behind ~w ~w.").
gabarit_oeuvre(fr, "~w ne représente pas de ~w.", ['Le tableau', 'La gravure'], [lion, navire, cheval]).
gabarit_oeuvre(fr, "~w montre à gauche un ~w.", ['Le tableau', 'La gravure'], [lion, navire, cheval]).
gabarit_oeuvre(fr, "~w montre au roi un ~w.", ['Le tableau', 'La gravure'], [lion, navire, cheval]).
gabarit_oeuvre(en, "~w does not depict a ~w.", ['The painting', 'The engraving'], [lion, ship, horse]).
gabarit_oeuvre(en, "~w shows him a ~w.", ['The painting', 'The engraving'], [lion, ship, horse]).
saint(fr, saint, 'Georges'). saint(fr, saint, 'Michel'). saint(fr, saint, 'Jérôme').
saint(en, 'Saint', 'George'). saint(en, 'Saint', 'Michael'). saint(en, 'Saint', 'Jerome').

tirer_texte(La, T) :-
    random_member(La, [fr, en]),
    (   random(P), P < 0.5
    ->  findall(G, gabarit(La, G), Gs), random_member(G, Gs),
        findall(Ti-N, saint(La, Ti, N), Ss), random_member(Titre-Nom, Ss), format(string(T), G, [Titre, Nom])
    ;   findall(o(G1, Su, Ob), gabarit_oeuvre(La, G1, Su, Ob), Os), random_member(o(G2, Sus, Obs), Os),
        random_member(S, Sus), random_member(O, Obs), format(string(T), G2, [S, O]) ).

docs_generes(Docs) :-
    findall(Id-La-T,
            ( member(Nom-Graine, [fixee-G1, variable-G2]), graine_fixee(G1), graine_variable(G2),
              set_random(seed(Graine)), between(1, 20, I), tirer_texte(La, T), atomic_list_concat([gen, Nom, I], '_', Id) ),
            Docs).

:- dynamic ligne_h/3, lot_h/1.
lot_historique(Config) :- lot_h(Config), !.
lot_historique(Config) :-
    ids_historique(Ids), options_de_nom(Config, Os), atomic_list_concat(Os, ',', Surete),
    base(B), dossier_du_test(Dir), directory_file_path(Dir, '../../oedipamaas/socle/commande.pl', Cmd),
    tmp_file(portee_hist, Tmp), make_directory(Tmp),
    directory_file_path(Tmp, 'e.jsonl', E), directory_file_path(Tmp, 's.jsonl', S),
    docs_generes(Generes),
    setup_call_cleanup(open(E, write, W, [encoding(utf8)]),
                       ( forall(member(Id, Ids), ( document(Id, J), json_write_dict(W, J, [width(0)]), nl(W) )),
                         forall(member(Id2-La-T, Generes),
                                ( json_write_dict(W, _{id: Id2, description: T, langue: La, genre: description}, [width(0)]),
                                  nl(W) )) ),
                       close(W)),
    process_create(path(swipl), [Cmd, '--base', B, '--raisonneur', 'historique-t1t2', '--delai-ms', '600000',
                                 '--entree', E, '--sortie', S],
                   [stdout(null), stderr(pipe(Err)), process(P),
                    environment(['OEDIPAMAAS_SURETE'=Surete, 'OEDIPAMAAS_REFONTE'='', 'OEDIPAMAAS_ANCRAGE'='',
                                 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    set_stream(Err, encoding(utf8)), read_string(Err, _, Msg), close(Err), process_wait(P, Statut),
    (   exists_file(S) -> true ; throw(error(commande_en_echec(historique, Config, Statut, Msg), _)) ),
    setup_call_cleanup(open(S, read, R, [encoding(utf8)]), lire_h(R, Config), close(R)),
    assertz(lot_h(Config)).

lire_h(R, Config) :-
    read_line_to_string(R, L),
    (   L == end_of_file -> true
    ;   atom_string(A, L), atom_json_dict(A, D, []), atom_string(Id, D.document),
        assertz(ligne_h(Config, Id, D)), lire_h(R, Config) ).

historique(Config, Id, D) :- lot_historique(Config), ligne_h(Config, Id, D), !.

:- begin_tests(portee_codes_historique, [condition(prerequis_historique)]).

% les options ne mettent aucun document en erreur
test(sans_erreur, [forall(( member(C, [sans, deux, identites, oeuvre]), ids_historique(Ids), member(Id, Ids) ))]) :-
    historique(C, Id, D), assertion(Id-C-D.erreur == Id-C-null).
% sans effet : la ligne, hors versions et coûts, est celle sans option
test(sans_effet, [forall(( member(C, [deux, identites, oeuvre]), ids_historique(Ids), member(Id, Ids) ))]) :-
    historique(sans, Id, D0), historique(C, Id, D), empreinte(D0, H0), empreinte(D, H), assertion(Id-C-H == Id-C-H0).
% la même propriété sur des textes tirés (graines 20261226 et OEDIPAMAAS_GRAINE_PORTEE)
test(sans_effet_genere, [forall(member(C, [deux, identites, oeuvre]))]) :-
    docs_generes(Docs), assertion(Docs \== []),
    findall(Id-T,
            ( member(Id-_-T, Docs), historique(sans, Id, D0), historique(C, Id, D), empreinte(D0, H0), empreinte(D, H),
              H \== H0 ),
            Differents),
    assertion(C-Differents == C-[]).
% « versions.reglages.surete reporte la valeur d'OEDIPAMAAS_SURETE » : exactement les options demandées, dans l'ordre
test(surete_reporte_la_variable, [forall(( member(C, [sans, deux, identites, oeuvre]), member(Id, [neg_fr, autre_fr]) ))]) :-
    historique(C, Id, D), options_de_nom(C, Os), findall(S, ( member(O, Os), atom_string(O, S) ), Attendu),
    assertion(C-Id-D.versions.reglages.surete == C-Id-Attendu).
% « rien de plus », « aucun champ nouveau » : les réglages sont ceux de main, sous chaque configuration
test(aucun_champ_nouveau, [forall(( member(C, [sans, deux, identites, oeuvre]), member(Id, [neg_fr, autre_fr]) ))]) :-
    historique(C, Id, D), dict_keys(D.versions.reglages, K0), sort(K0, K), reglages_de_main(Attendu),
    assertion(C-K == C-Attendu).
% aucun champ « surete_sans_effet » ou analogue, nulle part dans la ligne
test(aucun_champ_sans_effet, [forall(( member(C, [deux, identites, oeuvre]), ids_historique(Ids), member(Id, Ids) ))]) :-
    historique(C, Id, D),
    findall(Cle, ( cle_profonde(D, Cle), atom(Cle), downcase_atom(Cle, Bas),
                   ( sub_atom(Bas, _, _, _, sans_effet) ; sub_atom(Bas, _, _, _, ignore) ; sub_atom(Bas, _, _, _, inactive) ) ),
            Cles),
    assertion(Id-C-Cles == Id-C-[]).
% le reste de versions et les autres réglages ne bougent pas ; les champs de la ligne sont les mêmes
test(versions_inchangees_hors_surete, [forall(( member(C, [deux, identites, oeuvre]), member(Id, [neg_fr, autre_fr]) ))]) :-
    historique(sans, Id, D0), historique(C, Id, D), dict_keys(D, K), dict_keys(D0, K0), assertion(K == K0),
    del_dict(reglages, D.versions, R, V), del_dict(reglages, D0.versions, R0, V0),
    canon(V, Cv), canon(V0, Cv0), assertion(C-Cv == C-Cv0),
    del_dict(surete, R, _, Reste), del_dict(surete, R0, _, Reste0), canon(Reste, Cr), canon(Reste0, Cr0),
    assertion(C-Cr == C-Cr0).
% limite : c'est bien le chemin historique qui a tourné (pas de noyau, pas de K)
test(chemin_historique) :-
    historique(deux, neg_fr, D), assertion(D.versions.noyau == null), assertion(D.versions.k == null).

:- end_tests(portee_codes_historique).

cle_profonde(D, C) :- is_dict(D), !, dict_pairs(D, _, Ps), member(K-V, Ps), ( C = K ; cle_profonde(V, C) ).
cle_profonde(L, C) :- is_list(L), member(X, L), cle_profonde(X, C).

% « La présente spécification et l'aide de la commande le disent » : l'aide nomme les deux options et dit qu'elles sont
% sans effet sur le chemin historique. Aucune base : ce groupe ne demande que swipl
aide(Texte) :-
    dossier_du_test(Dir), directory_file_path(Dir, '../../oedipamaas/socle/commande.pl', Cmd),
    process_create(path(swipl), [Cmd, '--aide'],
                   [stdout(pipe(Out)), stderr(null), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    set_stream(Out, encoding(utf8)), read_string(Out, _, Texte), close(Out), process_wait(P, _).

:- begin_tests(portee_codes_aide).
test(aide_non_vide) :- aide(T), assertion(sub_string(T, _, _, _, "historique-t1t2")).
test(aide_nomme_les_options, [forall(member(Mot, ["OEDIPAMAAS_SURETE", "identites", "oeuvre_sujet"]))]) :-
    aide(T), assertion(sub_string(T, _, _, _, Mot)).
% la mention se lit à côté des noms d'options (400 caractères avant et après « oeuvre_sujet ») : un « sans effet » dit
% ailleurs de l'aide, à propos d'une autre option, ne compte pas
test(aide_dit_sans_effet_sur_le_chemin_historique) :-
    aide(T), re_replace("\\s+"/g, " ", T, U, []),
    assertion(sub_string(U, _, _, _, "oeuvre_sujet")),
    once(sub_string(U, I, _, _, "oeuvre_sujet")),
    D is max(0, I - 400), string_length(U, N), L is min(N - D, 800), sub_string(U, D, L, _, Voisinage),
    assertion(re_match("historique", Voisinage, [caseless(true)])),
    assertion(re_match("(sans effet|aucun effet|pas d.effet|ne valent que|ne vaut que)", Voisinage, [caseless(true)])).
:- end_tests(portee_codes_aide).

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
