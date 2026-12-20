:- encoding(utf8).
/*  Le classement O3-S des alignements nominaux français de K contre les erreurs structurelles (chantier B, variantes expérimentales
    o3s_casse, o3s_pivot, o3s_sens_source (avec et sans F-17), o3s_faux, o3s_rang, o3s_tout (avec et sans F-17)) : lit les intermédiaires de K,
    WordNet et WOLF, appelle oedipamaas/k/alignement_sens.pl (O1, O2, O3-A, O3-A+ de la PR #50) puis oedipamaas/k/alignement_sens_s.pl, et écrit des
    VUES de mesure. Rien n'entre dans K, dans la chaîne de la base ni dans le moteur. Aucune sortie n'emploie le mot réservé à la propriétaire.

        swipl outils/k/classer_alignements_s.pl --sortie /home/user/donnees/etudes/o3s_2012/sorties

    Ce programme charge outils/k/classer_alignements.pl comme bibliothèque (lectures de K, de WordNet et de WOLF, écrivain TSV et JSON, comptes) ; il
    ne le modifie pas. Options (les défauts sont ceux du K Iconclass 0.4 avec AAT, construit le 17/12) :
      --k DOSSIER          /home/user/donnees/k/iconclass_04_aat202612  (intermediaires/dbnary_{ent,lien,enh}.trie et manifeste.pl)
      --wordnet DOSSIER    /home/user/donnees/WordNet-3.0/dict
      --wolf FICHIER       /home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab
      --synsets FICHIER    <sortie>/entrees/synsets_nominaux_k0.txt (les synsets nominaux de K, extraits de k.pl sans le charger ; commande dans MANIFESTE.json)
      --seuils-o3a FICHIER outils/k/seuils_o3a_0_1.pl (le seuil n2 de O3-A, inchangé)
      --seuils DOSSIER     outils/k : les fichiers seuils_o3s_<nom>_0_1.pl, un par variante
      --empreintes FICHIER <sortie>/EMPREINTES_SEUILS_AVANT_MESURE.txt : les SHA-256 des fichiers de seuils, écrits AVANT tout calcul (format de
                           sha256sum). Un fichier de seuils absent de la liste, ou d'empreinte différente, est une erreur : on ne mesure pas.
      --date AAAA-MM-JJ    la date du manifeste (défaut : le jour)

    Les sorties sont triées et déterministes (deux exécutions le même jour donnent les mêmes octets). Elles ont le FORMAT DE LA PR #50
    (appuis.tsv, couples.tsv, comptes_classes.tsv, MANIFESTE.json : mêmes colonnes pour K0, O1, O2, O3-A, O3-A+, que l'évaluateur lit), suivies des
    colonnes O3-S. Pour chaque variante d'identifiant Id (o3s_<nom>_0_1) :
      appuis.tsv   <Id>_classe, <Id>_raison, <Id>_type, <Id>_strate (casse, pivot, sens_source, sens_source_sans_f17, faux, tout, tout_sans_f17) ;
                   certificat_<Id de tout> (le certificat de la classe de o3s_tout)
      couples.tsv  <Id>_retenu (0 ou 1 : seules faux, tout et tout_sans_f17 retirent couple_non_soutenu, comme projection de mesure),
                   <Id>_classe (couple_corrobore, couple_non_soutenu, couple_incertain), <Id>_raison, <Id>_type, <Id>_strate ;
                   pour o3s_rang : o3s_rang_0_1_retenu (toujours 1), o3s_rang_0_1_rang (1..n dans le lemme), o3s_rang_0_1_palier
      ordre_par_lemme.tsv   les couples dans l'ordre de o3s_rang : lemme_fr, cle, rang_o3s_rang, synset, palier, rang_o1
      comptes.tsv  comptes en format long : variante, niveau (appui ou couple), dimension (retenus, lemmes_sans_sens, classe, raison, type, type_generique,
                   strate, classe_x_type_generique, palier), valeur, effectif
      comptes_classes.tsv  les classes et raisons, comme à la PR #50, pour toutes les variantes
      MANIFESTE.json  empreintes des entrées, du code, des seuils et des sorties, versions, comptes, lectures retenues.  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(ordsets)).

% les lectures, l'écriture TSV et JSON et les comptes de classer_alignements.pl : chargé comme bibliothèque, il ne démarre pas
:- create_prolog_flag(classer_alignements_bibliotheque, true, [type(boolean), keep(false)]).
:- consult(classer_alignements).
:- use_module('../../oedipamaas/k/alignement_sens_s').

:- initialization(main_s, main).

main_s :-
    % K0 et les classes de toutes les variantes tiennent en mémoire (pic d'environ 1,5 Go) : la limite de pile par défaut (1 Go) ne suffit pas
    set_prolog_flag(stack_limit, 6_000_000_000),
    current_prolog_flag(argv, Argv),
    (   catch(options_s(Argv, Opts), E0, ( print_message(error, E0), fail ))
    ->  true
    ;   format(user_error, 'usage : swipl classer_alignements_s.pl --sortie DOSSIER [--k D] [--wordnet D] [--wolf F] [--synsets F] [--seuils-o3a F] [--seuils D] [--empreintes F] [--date AAAA-MM-JJ]~n', []),
        halt(2)
    ),
    (   catch_with_backtrace(classer_s(Opts), E, ( print_message(error, E), fail )) -> halt(0) ; halt(1) ).

options_s(Argv, o(Sortie, K, Wn, Wolf, Synsets, Date, SeuilsA, DSeuils, Empr)) :-
    opt(Argv, '--sortie', Sortie0), absolute_file_name(Sortie0, Sortie),
    opt_ou(Argv, '--k', '/home/user/donnees/k/iconclass_04_aat202612', K),
    opt_ou(Argv, '--wordnet', '/home/user/donnees/WordNet-3.0/dict', Wn),
    opt_ou(Argv, '--wolf', '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab', Wolf),
    directory_file_path(Sortie, 'entrees/synsets_nominaux_k0.txt', SynDef),
    opt_ou(Argv, '--synsets', SynDef, Synsets),
    racine_du_depot(R0),
    directory_file_path(R0, 'outils/k/seuils_o3a_0_1.pl', SADef), opt_ou(Argv, '--seuils-o3a', SADef, SeuilsA),
    directory_file_path(R0, 'outils/k', DSDef), opt_ou(Argv, '--seuils', DSDef, DSeuils),
    directory_file_path(Sortie, 'EMPREINTES_SEUILS_AVANT_MESURE.txt', EmprDef), opt_ou(Argv, '--empreintes', EmprDef, Empr),
    (   opt(Argv, '--date', Date) -> true ; get_time(T), format_time(atom(Date), '%F', T) ).

% --- le traitement -----------------------------------------------------------------------------------------------------------------
classer_s(o(Sortie, K, DWn, Wolf, FSyn, Date, FSeuilsA, DSeuils, FEmpr)) :-
    statistics(cputime, T0), phase(debut),
    make_directory_path(Sortie),
    racine_du_depot(Racine),
    directory_file_path(K, 'intermediaires', Interm),
    maplist([N, P]>>directory_file_path(Interm, N, P), ['dbnary_ent.trie', 'dbnary_lien.trie', 'dbnary_enh.trie'], [FEnt, FLien, FEnh]),
    directory_file_path(K, 'manifeste.pl', FMan),
    directory_file_path(DWn, 'data.noun', FData), directory_file_path(DWn, 'index.sense', FSense),
    % --- les seuils : figés et empreints avant toute mesure ----------------------------------------------------------------------------
    lire_termes_prolog(FSeuilsA, TSeuilsA), seuils_valides(TSeuilsA, SeuilsA),
    noms_variantes_s(Noms),
    findall(Nom-F, ( member(Nom, Noms), id_variante_s(Nom, Id), format(atom(Base), 'seuils_~w.pl', [Id]), directory_file_path(DSeuils, Base, F) ), FSeuilsS),
    controler_empreintes_figees(FEmpr, Racine, FSeuilsS),
    findall(Nom-Ss, ( member(Nom-F, FSeuilsS), lire_termes_prolog(F, Ts), seuils_s_valides(Nom, Ts, Ss) ), SeuilsS),
    phase(seuils_controles),
    lire_termes_prolog(FMan, TMan),
    versions(TMan, v(VD, VW, VWolf)),
    controler_intermediaires(TMan, [FEnt, FLien, FEnh]),
    phase(manifeste_lu),
    lemmes_de_synsets(n, FData, Lemmes0),
    findall(lemme(S, M), ( member(lemme(O, M), Lemmes0), id_synset(O, S) ), Lemmes),
    indexer_wordnet(Lemmes, Wn),
    phase(wordnet_indexe),
    numeros_de_sens(FSense, Sens),
    findall(rang(L, S, N), ( member(sens(L, 1, O, N, _), Sens), id_synset(O, S) ), Rangs),
    lire_synsets(FSyn, SynsetsK),
    lire_wolf(Wolf, SynsetsK, WolfK),
    phase(wolf_lu),
    lire_dbnary(FEnt, FLien, FEnh, Entrees, Trads),
    phase(dbnary_lu),
    length(Entrees, NEnt), length(Trads, NTr), length(SynsetsK, NSyn), length(WolfK, NWo),
    format(user_error, 'lu : ~d entrees DBnary, ~d traductions, ~d synsets de K, ~d liens WOLF~n', [NEnt, NTr, NSyn, NWo]),
    preparer_contexte(Wn, Entrees, Trads, WolfK, v(VD, VW, VWolf), SeuilsA, Ctx),
    appuis_k0(Wn, Entrees, Trads, SynsetsK, Appuis, SansCandidat),
    phase(appuis_calcules),
    classer_k0(Ctx, Appuis, WolfK, Rangs, res(AppuisCl, Couples)),
    phase(classement_o3a_fait),
    % --- O3-S ----------------------------------------------------------------------------------------------------------------------
    preparer_contexte_s(Ctx, Entrees, Appuis, SeuilsS, CtxS),
    findall(appui_cl(E, Cle, Etiq, T, F, S, ClA, ClAp)-ap(Cle, S, E, T, Classes),
            ( member(appui_cl(E, Cle, Etiq, T, F, S, ClA, ClAp), AppuisCl), classes_appui_s(CtxS, appui(E, T, S), ClA, Classes) ),
            Paires),
    pairs_keys_values(Paires, AppuisCl, AppuisS),
    classer_couples_s(CtxS, AppuisS, Couples, CouplesS),
    length(Couples, NCo0), length(CouplesS, NCo1),
    (   NCo0 =:= NCo1 -> true ; domain_error(autant_de_couples_s_que_de_couples, NCo0-NCo1) ),
    phase(classement_o3s_fait),
    % --- les sorties ---------------------------------------------------------------------------------------------------------------
    maplist([N, P]>>directory_file_path(Sortie, N, P),
            ['appuis.tsv', 'couples.tsv', 'ordre_par_lemme.tsv', 'comptes.tsv', 'comptes_classes.tsv', 'MANIFESTE.json'],
            [FAppuis, FCouples, FOrdre, FComptes, FClasses, FManif]),
    ecrire_appuis_s(FAppuis, Paires),
    ecrire_couples_s(FCouples, Couples, CouplesS),
    ecrire_ordre(FOrdre, Couples, CouplesS),
    comptes_variantes(Couples, ComptesO3a),
    comptes_variantes_s(CouplesS, ComptesS),
    append(ComptesO3a, ComptesS, ComptesV),
    comptes_s(ComptesV, CouplesS, AppuisS, Comptes),
    ecrire_comptes_s(FComptes, Comptes),
    comptes_classes(AppuisCl, Couples, ClassesO3a),
    comptes_classes_s(AppuisS, CouplesS, ClassesS),
    append(ClassesO3a, ClassesS, Classes),
    ecrire_classes(FClasses, Classes),
    length(Appuis, NAp), length(Couples, NCo),
    ecrire_manifeste_s(FManif, Racine, Date,
                       [FEnt, FLien, FEnh, FData, FSense, Wolf, FSyn, FMan, FSeuilsA, FEmpr],
                       FSeuilsS,
                       [FAppuis, FCouples, FOrdre, FComptes, FClasses],
                       fait(NEnt, NTr, NAp, NCo, NWo, NSyn, SansCandidat), SeuilsA, SeuilsS, ComptesV, Classes),
    statistics(cputime, T1), Tps is T1 - T0,
    format(user_error, 'ecrit : ~d appuis, ~d couples, ~2f s CPU~n', [NAp, NCo, Tps]).

% --- les empreintes figées des seuils --------------------------------------------------------------------------------------------------
%  FEmpr : lignes « SHA-256, deux espaces, chemin » (sha256sum), écrites avant tout calcul. Un fichier de seuils absent ou différent : erreur.
controler_empreintes_figees(FEmpr, Racine, FSeuilsS) :-
    (   exists_file(FEmpr) -> true ; existence_error(fichier_des_empreintes_figees, FEmpr) ),
    read_file_to_string(FEmpr, Str, [encoding(utf8)]),
    split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    findall(P-Sha, ( member(L, Ls), sub_string(L, 0, 64, _, Sha0), sub_string(L, 66, _, 0, P0), atom_string(Sha, Sha0), atom_string(P, P0) ), Liste),
    forall(member(_-F, FSeuilsS),
           (   empreinte_fichier(F, Sha), format(atom(ShaA), '~w', [Sha]),
               (   atom_concat(Racine, Suite, F), atom_concat('/', Rel, Suite) -> true ; Rel = F ),
               (   memberchk(Rel-ShaF, Liste) -> true ; existence_error(empreinte_figee_des_seuils, Rel) ),
               (   ShaA == ShaF -> true ; domain_error(seuils_conformes_a_l_empreinte_figee, Rel-ShaA-ShaF) ) )).

% --- appuis.tsv ----------------------------------------------------------------------------------------------------------------------------
cols_appui_s(Cols) :-
    noms_appui_s(Ns),
    findall(C, ( member(N, Ns), id_variante_s(N, Id), member(Suf, [classe, raison, type, strate]), atomic_list_concat([Id, Suf], '_', C) ), Cs),
    id_variante_s(tout, IdT), atomic_list_concat([certificat, IdT], '_', CertT),
    append(Cs, [CertT], Cols).

ecrire_appuis_s(F, Paires) :-
    cols_appui_s(NouvCols),
    Old = [lemme_fr, cle, entree_dbnary, forme_anglaise, synset, source, classe_o3a, raison_o3a, classe_o3aplus, raison_o3aplus,
           certificat_o3a, certificat_o3aplus, traduction_dbnary, n2, s1, s7],
    append(Old, NouvCols, Cols),
    noms_appui_s(Noms),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       (   ligne_tsv(S, Cols),
                           forall(member(appui_cl(E, Cle, Etiq, T, Forme, Syn, ClA, ClAp)-ap(_, _, _, _, Classes), Paires),
                                  (   ClA = cl(CA, RA, CertA, sig(S1, N2, _, S7)), ClAp = cl(CAp, RAp, CertAp, _),
                                      certificat_texte(CertA, TA), certificat_texte(CertAp, TAp),
                                      findall(X, ( member(Nom, Noms), memberchk(Nom-cs(C, R, Ty, St, _), Classes), member(X, [C, R, Ty, St]) ), Nouv),
                                      memberchk(tout-cs(_, _, _, _, CertTout), Classes), certificat_texte(CertTout, TT),
                                      append([[Etiq, Cle, E, Forme, Syn, dbnary_fr, CA, RA, CAp, RAp, TA, TAp, T, N2, S1, S7], Nouv, [TT]], Ligne),
                                      ligne_tsv(S, Ligne) ))),
                       close(S)).

% --- couples.tsv ----------------------------------------------------------------------------------------------------------------------------
cols_couple_s(Cols) :-
    noms_variantes_s(Ns),
    findall(C, ( member(N, Ns), id_variante_s(N, Id), cols_variante_couple(N, Id, Cs), member(C, Cs) ), Cols).
cols_variante_couple(rang, Id, Cs) :- !, findall(C, ( member(Suf, [retenu, rang, palier]), atomic_list_concat([Id, Suf], '_', C) ), Cs).
cols_variante_couple(_, Id, Cs) :- findall(C, ( member(Suf, [retenu, classe, raison, type, strate]), atomic_list_concat([Id, Suf], '_', C) ), Cs).

ecrire_couples_s(F, Couples, CouplesS) :-
    variantes(Vs),
    findall(C, ( member(V, Vs), atom_concat(V, '_retenu', R), atom_concat(V, '_classe', K), member(C, [R, K]) ), ColsV),
    Old = [lemme_fr, cle, synset, classe_preuve_o1, rang_o1, source, n_synsets_cle_repliee, n_synsets_casse_exacte, rang_wordnet, casse,
           n_convergentes, n_familles|ColsV],
    cols_couple_s(Nouv), append(Old, Nouv, Cols),
    noms_variantes_s(Noms),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       (   ligne_tsv(S, Cols),
                           ecrire_couples_(Couples, CouplesS, S, Noms) ),
                       close(S)).

ecrire_couples_([], [], _, _) :- !.
ecrire_couples_([C|Cs], [CS|CSs], S, Noms) :- !, ecrire_couple_s(S, C, CS, Noms), ecrire_couples_(Cs, CSs, S, Noms).
ecrire_couples_(Cs, CSs, _, _) :- length(Cs, N1), length(CSs, N2), domain_error(autant_de_couples_s_que_de_couples, N1-N2).

ecrire_couple_s(S, couple(Cle, Lemme, Syn, o1(Classe, Rang, Src, NR, NE, Rg, Ca, NC, NF), Vars),
                couple_s(Cle1, Syn1, VarsS, RangS, Palier), Noms) :-
    (   Cle == Cle1, Syn == Syn1 -> true ; domain_error(couple_s_accorde_au_couple, Cle-Cle1-Syn-Syn1) ),
    findall(X, ( member(_-v(Ret, Cl), Vars), member(X, [Ret, Cl]) ), VCols),
    maplist(vide_si_none, [NR, NE, Rg, Ca], [NR1, NE1, Rg1, Ca1]),
    findall(X, ( member(Nom, Noms), colonnes_variante(Nom, VarsS, RangS, Palier, Xs), member(X, Xs) ), Nouv),
    append([[Lemme, Cle, Syn, Classe, Rang, Src, NR1, NE1, Rg1, Ca1, NC, NF], VCols, Nouv], Ligne),
    ligne_tsv(S, Ligne).
colonnes_variante(rang, _, RangS, Palier, [1, RangS, Palier]) :- !.
colonnes_variante(Nom, VarsS, _, _, [Ret, C, R, Ty, St]) :- memberchk(Nom-v(Ret, C, R, Ty, St), VarsS).

% --- ordre_par_lemme.tsv --------------------------------------------------------------------------------------------------------------------
ecrire_ordre(F, Couples, CouplesS) :-
    findall((Cle-RangS)-[Lemme, Cle, RangS, Syn, Palier, Rang1],
            (   couples_zip(Couples, CouplesS, Zip), member(couple(Cle, Lemme, Syn, o1(_, Rang1, _, _, _, _, _, _, _), _)-couple_s(_, _, _, RangS, Palier), Zip) ),
            P0),
    keysort(P0, P1), pairs_values(P1, Lignes),
    id_variante_s(rang, Id), atomic_list_concat([rang, Id], '_', ColRang),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       ( ligne_tsv(S, [lemme_fr, cle, ColRang, synset, palier, rang_o1]), forall(member(L, Lignes), ligne_tsv(S, L)) ),
                       close(S)).

couples_zip(Cs, CSs, Zip) :- pairs_keys_values(Zip, Cs, CSs).

% --- les comptes ---------------------------------------------------------------------------------------------------------------------------
% les comptes d'une variante (lemmes sans sens retenu) : comme comptes_variantes/2, sur les couples O3-S
comptes_variantes_s(CouplesS, Comptes) :-
    noms_variantes_s(Ns),
    length(CouplesS, NC),
    findall(Cle, member(couple_s(Cle, _, _, _, _), CouplesS), Ks0), sort(Ks0, Ks), length(Ks, NK),
    findall(Id-c(NC, Ret, NK, Sans),
            ( member(N, Ns), id_variante_s(N, Id),
              findall(Cle, ( member(couple_s(Cle, _, Vars, _, _), CouplesS), retenu_de(N, Vars) ), Rs),
              length(Rs, Ret), sort(Rs, RsU), length(RsU, NAvec), Sans is NK - NAvec ),
            Comptes).
retenu_de(rang, _) :- !.
retenu_de(N, Vars) :- memberchk(N-v(1, _, _, _, _), Vars).

compter(Ts, Paires) :-
    msort(Ts, S), compter_(S, Paires).
compter_([], []).
compter_([X|T], [X-N|R]) :- egaux_(T, X, 1, N, T1), compter_(T1, R).
egaux_([Y|T], X, N0, N, R) :- Y == X, !, N1 is N0 + 1, egaux_(T, X, N1, N, R).
egaux_(T, _, N, N, T).

% le comptes.tsv : [c(Variante, Niveau, Dimension, Valeur, Effectif)], les variantes de la PR #50 d'abord
comptes_s(ComptesV, CouplesS, AppuisS, Lignes) :-
    findall(c(V, couple, D, '-', N), ( member(V-c(_, Ret, _, Sans), ComptesV), member(D-N, [retenus-Ret, lemmes_sans_sens-Sans]) ), L1),
    noms_variantes_s(Ns),
    findall(c(Id, couple, D, Val, N),
            ( member(Nom, Ns), id_variante_s(Nom, Id),
              Nom \== rang,
              findall(Tm, ( member(couple_s(_, _, Vars, _, _), CouplesS), memberchk(Nom-v(_, C, R, Ty, St), Vars), dims(C, R, Ty, St, Tm) ), Ts),
              compter(Ts, Ps), member((D-Val)-N, Ps) ),
            L2),
    findall(c(Id, couple, palier, P, N),
            ( id_variante_s(rang, Id), findall(P, member(couple_s(_, _, _, _, P), CouplesS), Pa), compter(Pa, Ps), member(P-N, Ps) ),
            L3),
    noms_appui_s(NAs),
    findall(c(Id, appui, D, Val, N),
            ( member(Nom, NAs), id_variante_s(Nom, Id),
              findall(Tm, ( member(ap(_, _, _, _, Cls), AppuisS), memberchk(Nom-cs(C, R, Ty, St, _), Cls), dims(C, R, Ty, St, Tm) ), Ts),
              compter(Ts, Ps), member((D-Val)-N, Ps) ),
            L4),
    append([L1, L2, L3, L4], Lignes).
% les dimensions d'un enregistrement : la classe, la raison, le type, la strate, et le croisement classe x type
dims(C, R, Ty, St, Tm) :-
    generique(Ty, G),
    format(atom(CT), '~w|~w', [C, G]),
    member(Tm, [(classe-C), (raison-R), (type-Ty), (type_generique-G), (strate-St), (classe_x_type_generique-CT)]).
% le type sans son argument (pivot_polyseme(N) -> pivot_polyseme)
generique(Ty, G) :- ( compound(Ty) -> functor(Ty, G, _) ; G = Ty ).

ecrire_comptes_s(F, Lignes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       ( ligne_tsv(S, [variante, niveau, dimension, valeur, effectif]),
                         forall(member(c(V, Niv, D, Val, N), Lignes), ligne_tsv(S, [V, Niv, D, Val, N])) ),
                       close(S)).

% classes et raisons, comme comptes_classes/3 : [classe(Variante, Niveau, Classe, Raison, Effectif)]
comptes_classes_s(AppuisS, CouplesS, Lignes) :-
    noms_appui_s(NAs),
    findall(Id-appui-C-R, ( member(Nom, NAs), id_variante_s(Nom, Id), member(ap(_, _, _, _, Cls), AppuisS), memberchk(Nom-cs(C, R, _, _, _), Cls) ), A),
    findall(Id-couple-C-R, ( member(Nom, NAs), id_variante_s(Nom, Id), member(couple_s(_, _, Vars, _, _), CouplesS), memberchk(Nom-v(_, C, R, _, _), Vars) ), B),
    append(A, B, Tous0), msort(Tous0, Tous),
    regrouper(Tous, Lignes).

% --- le manifeste ------------------------------------------------------------------------------------------------------------------------------
ecrire_manifeste_s(F, Racine, Date, Entrees0, FSeuilsS, Sorties0, fait(NEnt, NTr, NAp, NCo, NWo, NSyn, SansCand), seuils(Seuil), SeuilsS, Comptes, Classes) :-
    version_regle(RegleO3a),
    findall(File, ( source_file(File), sub_atom(File, 0, _, _, Racine), file_name_extension(_, pl, File) ), Fs0),
    sort(Fs0, Fs),
    maplist(descr_fichier(Racine), Fs, Code),
    maplist(descr_fichier(Racine), Entrees0, Entrees),
    maplist(descr_fichier(Racine), Sorties0, Sorties),
    Commande = 'grep -o "^concept(\'wn30:[0-9]*-n\',wordnet30," k.pl | sed -E "s/^concept\\(\'(wn30:[0-9]+-n)\'.*/\\1/" | LC_ALL=C sort -u',
    findall(o([nom-J1, couples_retenus-C1, lemmes_sans_sens-C2]),
            ( member(V-c(_, C1, _, C2), Comptes), json_texte(V, J1) ), CompteJ),
    findall(o([variante-JV, niveau-JN, classe-JC, raison-JR, effectif-N]),
            ( member(classe(V, Niv, C, R, N), Classes), json_texte(V, JV), json_texte(Niv, JN), json_texte(C, JC), json_texte(R, JR) ),
            ClasseJ),
    findall(o([id-str(Id), seuils-Fichier, composants-a(Cs1), seuils_numeriques-o(Ns1)]),
            ( member(Nom-F1, FSeuilsS), memberchk(Nom-ss(Id, Ns, Cs, _), SeuilsS), descr_fichier(Racine, F1, Fichier),
              findall(str(Cc), member(Cc, Cs), Cs1), findall(K-Vv, member(K-Vv, Ns), Ns1) ),
            VariantesJ),
    Doc = o([ version_o3s-str('0_1'),
              version_o3a-str(RegleO3a),
              date-str(Date),
              commande-str('swipl outils/k/classer_alignements_s.pl --sortie <sortie> --date <date> (défauts : K iconclass_04_aat202612, WordNet 3.0, OMW 1.4 fra ; synsets extraits de k.pl par la commande ci-dessous)'),
              specification-a([ str('SPEC_VARIANTES_STRUCTURELLES.md (SHA-256 1c366da31cf6a039ebb57716b5769a114e1dec6cb24d770796c9d82f8c55d058)'),
                                str('SPEC_PROTOTYPES.md (SHA-256 8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8)'),
                                str('ETUDE_O3, § 3 et § 5.A') ]),
              entrees-a(Entrees),
              code-a(Code),
              sorties-a(Sorties),
              extraction_des_synsets_de_k-str(Commande),
              population-o([ entrees_dbnary_lues-NEnt, traductions_lues-NTr, synsets_nominaux_de_k-NSyn, liens_wolf_de_k-NWo,
                             appuis-NAp, couples-NCo, traductions_sans_candidat_wordnet-SansCand ]),
              seuils_o3a-o([n2_convergence-Seuil, fichier-str('outils/k/seuils_o3a_0_1.pl (empreinte dans entrees)')]),
              variantes_o3s-VariantesJ,
              seuils_figes-str('les empreintes SHA-256 des fichiers de seuils o3s sont dans EMPREINTES_SEUILS_AVANT_MESURE.txt (entrees), écrit avant le premier calcul ; l outil refuse un fichier de seuils différent'),
              comptes_par_variante-CompteJ,
              comptes_par_classe-ClasseJ,
              lectures-a([ str('K0 : le K Iconclass 0.4 avec AAT (k_iconclass_0_4_aat202612) ; les mêmes comptes de population que le K de la PR #50 (82 000 appuis, 74 013 couples)'),
                           str('casse : refute(casse) = Σ(w) non vide et le synset hors de Σ(w) ; c est la règle R-F1 de O3-A ; incertain(casse_seule) si Σ(w) est vide ; type casse_repliee pour les deux ; casse exacte : incertain(casse_exacte), type aucun'),
                           str('pivot : N = |Σ(w)| en casse exacte ; corrobore si n2 >= 2 (formes distinctes de l entrée parmi les lemmes du synset) ou lien WOLF, quelle que soit N ; sinon incertain(pivot_polyseme(N)) si N >= 2, incertain(pivot_monoseme) si N = 1 ; un appui hors de Σ(w) est incertain(pivot_hors_casse_exacte), type aucun'),
                           str('sens_source : entrée à au moins 2 sens DBnary ; les traductions qui atteignent le synset sont les appuis de K ; corrobore si 2 formes distinctes portent un même sens source ; sens_source_inconnu si une traduction n a pas de lien ; sens_source_disperse(K) si K >= 2 sens sources et 2 formes ; sinon sens_source_unique'),
                           str('sens_source_sans_f17 : ablation, les liens de sens ne sont pas lus ; corrobore si 2 formes distinctes de l entrée atteignent le synset'),
                           str('faux : refute de O3-A (R-F1, R-F2) et de casse ; pivot et sens_source n ont aucun certificat de refus ; vue avec retrait : couple_non_soutenu retiré (même rétention que O3-A-R2)'),
                           str('rang : paliers autres 0, pivot_polyseme 1 (type de couple pivot), refute 2 (couple_non_soutenu de faux), puis rang_o1 ; casse_repliee incertain et sens_source_disperse sont dans le palier autres'),
                           str('tout : refute (faux) > avertissement structurel (casse_repliee > pivot_polyseme > sens_source_disperse) > corrobore (pivot ou sens_source) > incertain(aucun_signal_structurel)'),
                           str('couple : classe selon le § 3.6 ; raison, type et strate de l appui représentant (classe la plus favorable, puis type le moins grave) ; couple sans appui DBnary : incertain(appui_dbnary_absent), type aucun'),
                           str('retenu : seules faux, tout et tout_sans_f17 retirent couple_non_soutenu ; casse, pivot, sens_source et rang ne retirent rien') ])
            ]),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ( json(S, Doc, 0), nl(S) ), close(S)).
