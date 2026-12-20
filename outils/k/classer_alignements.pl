:- encoding(utf8).
/*  Le classement des alignements nominaux français de K (chantier B, prototypes O1, O2, O3-A, O3-A+) : lit les intermédiaires de K, WordNet
    et WOLF, appelle oedipamaas/k/alignement_sens.pl, écrit des VUES de mesure. Rien n'entre dans K, dans la chaîne de la base ni dans le moteur.

        swipl outils/k/classer_alignements.pl --sortie /home/user/donnees/etudes/chantier_B_prototypes_1612/sorties

    Options (les défauts sont ceux du K Iconclass 0.4) :
      --k DOSSIER          /home/user/donnees/k/iconclass_04        (intermediaires/dbnary_{ent,lien,enh}.trie et manifeste.pl)
      --wordnet DOSSIER    /home/user/donnees/WordNet-3.0/dict      (data.noun, index.sense)
      --wolf FICHIER       /home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab
      --synsets FICHIER    <sortie>/entrees/synsets_nominaux_k0.txt : les synsets nominaux que K a lus (un `wn30:OFFSET-n` par ligne). Il est
                           extrait de k.pl SANS LE CHARGER, par une lecture en flux (grep) ; la commande est dans MANIFESTE.json.
      --date AAAA-MM-JJ    la date du manifeste (défaut : le jour)

    Les entrées de K : les intermédiaires de la construction (entrées nominales retenues, traductions retenues, liens traduction -> sens) ; leur
    empreinte est comparée à celle que le manifeste de K déclare (index/4) : une différence est une erreur. Le K Iconclass 0.4 est un extrait
    (périmètre par graines) : ses couples nominaux sont ceux de ses entrées DBnary retenues et de ses concepts WordNet nominaux.

    Sorties, dans le dossier --sortie (triées, déterministes ; deux exécutions le même jour donnent les mêmes octets) :
      appuis.tsv           une ligne par appui (entrée DBnary, traduction, synset)
      couples.tsv          une ligne par couple (clé du lemme français, synset), O1, et pour chaque variante : retenu 0/1 et classe de couple
      comptes.tsv          un compte par variante : couples retenus, lemmes sans sens
      comptes_classes.tsv  les classes d'appui et de couple, avec leurs raisons
      --seuils FICHIER     outils/k/seuils_o3a_0_1.pl : le fichier versionné des seuils (n2 >= 2), empreint dans MANIFESTE.json
      MANIFESTE.json       empreintes des entrées, du code et des sorties, version de la règle, date, comptes, lectures retenues  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(ordsets)).
:- use_module('../../oedipamaas/k/alignement_sens').
:- use_module('../../oedipamaas/k/cles', [cle_recherche/2]).
:- use_module('../../oedipamaas/k/flux', [empreinte_fichier/2]).
:- use_module('../../oedipamaas/k/lire_k', [lire_termes_texte/4]).
:- use_module('../../oedipamaas/k/commun_k', [forme_blanche/1]).
:- use_module('../../oedipamaas/k/importer_wordnet', [lemmes_de_synsets/3, numeros_de_sens/2]).

% Chargé comme bibliothèque par outils/k/classer_alignements_s.pl (qui fixe le drapeau avant le chargement), le programme ne démarre pas.
:- if(\+ current_prolog_flag(classer_alignements_bibliotheque, true)).
:- initialization(main, main).
:- endif.

:- dynamic e_ent/6, e_trad/3, e_lien_sens/2, e_wolf/2.

main :-
    current_prolog_flag(argv, Argv),
    (   catch(options(Argv, Opts), E0, ( print_message(error, E0), fail ))
    ->  true
    ;   format(user_error, 'usage : swipl classer_alignements.pl --sortie DOSSIER [--k D] [--wordnet D] [--wolf F] [--synsets F] [--date AAAA-MM-JJ]~n', []),
        halt(2)
    ),
    (   catch_with_backtrace(classer(Opts), E, ( print_message(error, E), fail )) -> halt(0) ; halt(1) ).

% la durée et la mémoire de chaque phase, sur la sortie d'erreur (VmRSS et VmHWM : /proc/self/status)
phase(Nom) :-
    statistics(cputime, T), get_time(Now),
    (   nb_current(debut_mur, D0) -> true ; D0 = Now, nb_setval(debut_mur, Now) ),
    W is Now - D0, mem_ko(Rss, Pic), Mo is Rss // 1000, MoP is Pic // 1000,
    format(user_error, '[~2f s CPU, ~1f s ecoules, ~d Mo, pic ~d Mo] ~w~n', [T, W, Mo, MoP, Nom]).
mem_ko(Rss, Pic) :-
    (   catch(read_file_to_string('/proc/self/status', S, []), _, fail),
        split_string(S, "\n", "", Ls),
        findall(K-V, ( member(L, Ls), split_string(L, ":", " \t", [K, V0|_]), member(K, ["VmRSS", "VmHWM"]),
                       split_string(V0, " ", "", [N|_]), number_string(V, N) ), Ps),
        memberchk("VmRSS"-Rss, Ps), memberchk("VmHWM"-Pic, Ps) -> true
    ;   Rss = 0, Pic = 0
    ).

options(Argv, o(Sortie, K, Wn, Wolf, Synsets, Date, Seuils)) :-
    opt(Argv, '--sortie', Sortie0), absolute_file_name(Sortie0, Sortie),
    opt_ou(Argv, '--k', '/home/user/donnees/k/iconclass_04', K),
    opt_ou(Argv, '--wordnet', '/home/user/donnees/WordNet-3.0/dict', Wn),
    opt_ou(Argv, '--wolf', '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab', Wolf),
    directory_file_path(Sortie, 'entrees/synsets_nominaux_k0.txt', SynDef),
    opt_ou(Argv, '--synsets', SynDef, Synsets),
    ( racine_du_depot(R0) -> directory_file_path(R0, 'outils/k/seuils_o3a_0_1.pl', SeuilsDef) ; SeuilsDef = 'outils/k/seuils_o3a_0_1.pl' ),
    opt_ou(Argv, '--seuils', SeuilsDef, Seuils),
    (   opt(Argv, '--date', Date) -> true ; get_time(T), format_time(atom(Date), '%F', T) ).
opt(Argv, Nom, V) :- append(_, [Nom, V|_], Argv), !.
opt_ou(Argv, Nom, Defaut, V) :- ( opt(Argv, Nom, V0) -> V = V0 ; V = Defaut ).

racine_du_depot(R) :-
    source_file(user:classer(_), F), !,
    file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).

% --- le traitement -------------------------------------------------------------------------------------------------------------
classer(o(Sortie, K, DWn, Wolf, FSyn, Date, FSeuils)) :-
    statistics(cputime, T0), phase(debut),
    make_directory_path(Sortie),
    racine_du_depot(Racine),
    directory_file_path(K, 'intermediaires', Interm),
    maplist([N, P]>>directory_file_path(Interm, N, P), ['dbnary_ent.trie', 'dbnary_lien.trie', 'dbnary_enh.trie'], [FEnt, FLien, FEnh]),
    directory_file_path(K, 'manifeste.pl', FMan),
    directory_file_path(DWn, 'data.noun', FData), directory_file_path(DWn, 'index.sense', FSense),
    lire_termes_prolog(FSeuils, TSeuils), seuils_valides(TSeuils, Seuils),
    lire_termes_prolog(FMan, TMan),
    versions(TMan, v(VD, VW, VWolf)),
    controler_intermediaires(TMan, [FEnt, FLien, FEnh]),
    % --- WordNet, WOLF, synsets de K ---------------------------------------------------------------------------------------------
    phase(manifeste_lu),
    lemmes_de_synsets(n, FData, Lemmes0),
    findall(lemme(S, M), ( member(lemme(O, M), Lemmes0), id_synset(O, S) ), Lemmes),
    phase(wordnet_lu),
    indexer_wordnet(Lemmes, Wn),
    phase(wordnet_indexe),
    numeros_de_sens(FSense, Sens),
    findall(rang(L, S, N), ( member(sens(L, 1, O, N, _), Sens), id_synset(O, S) ), Rangs),
    lire_synsets(FSyn, SynsetsK),
    lire_wolf(Wolf, SynsetsK, WolfK),
    phase(wolf_lu),
    % --- DBnary -------------------------------------------------------------------------------------------------------------------
    lire_dbnary(FEnt, FLien, FEnh, Entrees, Trads),
    phase(dbnary_lu),
    length(Entrees, NEnt), length(Trads, NTr), length(Lemmes, NLem), length(SynsetsK, NSyn), length(WolfK, NWo),
    format(user_error, 'lu : ~d entrees DBnary, ~d traductions, ~d lemmes WordNet nominaux, ~d synsets de K, ~d liens WOLF~n',
           [NEnt, NTr, NLem, NSyn, NWo]),
    preparer_contexte(Wn, Entrees, Trads, WolfK, v(VD, VW, VWolf), Seuils, Ctx),
    phase(contexte_prepare),
    appuis_k0(Wn, Entrees, Trads, SynsetsK, Appuis, SansCandidat),
    phase(appuis_calcules),
    classer_k0(Ctx, Appuis, WolfK, Rangs, res(AppuisCl, Couples)),
    phase(classement_fait),
    % --- les sorties --------------------------------------------------------------------------------------------------------------
    maplist([N, P]>>directory_file_path(Sortie, N, P), ['appuis.tsv', 'couples.tsv', 'comptes.tsv', 'comptes_classes.tsv', 'MANIFESTE.json'],
            [FAppuis, FCouples, FComptes, FClasses, FManif]),
    ecrire_appuis(FAppuis, AppuisCl, Ctx),
    ecrire_couples(FCouples, Couples),
    comptes_variantes(Couples, Comptes),
    ecrire_comptes(FComptes, Comptes),
    comptes_classes(AppuisCl, Couples, Classes),
    ecrire_classes(FClasses, Classes),
    length(Appuis, NAp), length(Couples, NCo),
    ecrire_manifeste(FManif, Racine, Date,
                     [FEnt, FLien, FEnh, FData, FSense, Wolf, FSyn, FMan, FSeuils],
                     [FAppuis, FCouples, FComptes, FClasses],
                     fait(NEnt, NTr, NAp, NCo, NWo, NSyn, SansCandidat), Seuils, Comptes, Classes),
    statistics(cputime, T1), Tps is T1 - T0,
    format(user_error, 'ecrit : ~d appuis, ~d couples, ~d traductions sans candidat, ~2f s CPU~n', [NAp, NCo, SansCandidat, Tps]).

id_synset(O, S) :- format(atom(S), 'wn30:~|~`0t~d~8+-n', [O]).

% --- les versions et le contrôle des intermédiaires ----------------------------------------------------------------------------------
lire_termes_prolog(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_tous(S, Ts), close(S)).
lire_tous(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = [] ; Ts = [T|R], lire_tous(S, R) ).

versions(Ts, v(VD, VW, VWolf)) :-
    (   memberchk(ressource(dbnary_fr, VD, _, _, _, _), Ts), memberchk(ressource(wordnet30, VW, _, _, _, _), Ts),
        memberchk(ressource(wolf, VWolf, _, _, _, _), Ts) -> true
    ;   domain_error(manifeste_de_k, ressources_attendues)
    ).

% l'empreinte des intermédiaires lus doit être celle que K déclare (index/4 du manifeste)
controler_intermediaires(Ts, Fichiers) :-
    forall(member(F, Fichiers),
           (   file_base_name(F, Nom), atom_string(NomA, Nom),
               (   member(index(NomA, _, ShaK, _), Ts) -> true ; existence_error(index_du_manifeste, NomA) ),
               empreinte_fichier(F, Sha),
               (   atom_string(Sha, S1), atom_string(ShaK, S2), S1 == S2 -> true
               ;   domain_error(empreinte_conforme_au_manifeste_de_k, NomA-Sha-ShaK)
               ) )).

% --- DBnary : les intermédiaires de K ---------------------------------------------------------------------------------------------
%  ent/5 ou ent/6 (entrées nominales ou non, retenues) ; tr_lien/3 (traductions retenues, forme non blanche) ; tr_sens/1 (lien traduction -> sens)
lire_dbnary(FEnt, FLien, FEnh, Entrees, Trads) :-
    retractall(e_ent(_, _, _, _, _, _)), retractall(e_trad(_, _, _)), retractall(e_lien_sens(_, _)),
    parcourir(FEnt, ligne_ent),
    parcourir(FLien, ligne_lien),
    findall(T-x, e_trad(T, _, _), TP0), sort(TP0, TP1), list_to_assoc(TP1, TA),
    nb_setval(trad_assoc, TA),
    parcourir(FEnh, ligne_enh),
    findall(entree(E, Iri, Etiq, Cat, DbCat, Sens), e_ent(E, Iri, Etiq, Cat, DbCat, Sens), Es0), sort(Es0, Entrees),
    findall(T-S, e_lien_sens(T, S), LS0), sort(LS0, LS1), group_pairs_by_key(LS1, LS2), list_to_assoc(LS2, LA),
    findall(trad(T, Iri, F, LT), ( e_trad(T, Iri, F), ( get_assoc(T, LA, LT0) -> LT = LT0 ; LT = [] ) ), Ts0), sort(Ts0, Trads),
    retractall(e_ent(_, _, _, _, _, _)), retractall(e_trad(_, _, _)), retractall(e_lien_sens(_, _)),
    nb_setval(trad_assoc, []).

% le fichier : lignes `CLE TAB terme.` ; call(Pred, Cle, TexteDuTerme)
parcourir(Fichier, Pred) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), parcourir_(S, Fichier, Pred, 0), close(S)).
parcourir_(S, Fichier, Pred, N) :-
    read_string(S, "\n", "", Sep, Str),
    (   Sep == -1
    ->  (   Str == "" -> true ; throw(error(k_lecture('INV-R3', Fichier, 'ligne sans fin'), _)) )
    ;   (   sub_string(Str, Av, 1, Ap, "\t") -> true ; throw(error(k_lecture('INV-R3', Fichier, 'ligne sans tabulation'), _)) ),
        sub_string(Str, 0, Av, _, Cle), sub_string(Str, _, Ap, 0, T),
        call(Pred, Cle, T),
        N1 is N + 1,
        (   N1 mod 50000 =:= 0 -> garbage_collect ; true ),
        parcourir_(S, Fichier, Pred, N1)
    ).

terme_de(T, Terme) :- lire_termes_texte(T, intermediaire, interm, [Terme]).

ligne_ent(_, T) :-
    terme_de(T, Terme),
    (   Terme = ent(Iri, Lab, Cat, DbCat, Sens) -> E = Iri
    ;   Terme = ent(Iri, Lab, Cat, DbCat, Sens, E)
    ),
    assertz(e_ent(E, Iri, Lab, Cat, DbCat, Sens)).
ligne_lien(_, T) :-
    terme_de(T, tr_lien(Tr, Ent, Forme)),
    assertz(e_trad(Tr, Ent, Forme)).
ligne_enh(Cle, T) :-
    nb_getval(trad_assoc, TA), atom_string(CleA, Cle),
    (   get_assoc(CleA, TA, _) -> terme_de(T, tr_sens(S)), assertz(e_lien_sens(CleA, S)) ; true ).

% --- les synsets de K, WOLF --------------------------------------------------------------------------------------------------------
lire_synsets(F, Synsets) :-
    read_file_to_string(F, Str, [encoding(utf8)]),
    split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, A]>>atom_string(A, L), Ls, As0), sort(As0, Synsets),
    (   Synsets == [] -> throw(error(k_lecture('INV-E1', F, ensemble_vide), _)) ; true ).

% les lignes de WOLF dont le synset est un synset nominal de K : `offset-n TAB fra:lemma TAB forme` ; une autre arité ou un autre type est une erreur
lire_wolf(F, SynsetsK, WolfK) :-
    findall(S-t, member(S, SynsetsK), SP), list_to_assoc(SP, SA),
    retractall(e_wolf(_, _)),
    setup_call_cleanup(open(F, read, In, [encoding(utf8)]), wolf_lignes(In, F, SA, 0), close(In)),
    findall(wolf(S, Forme), e_wolf(S, Forme), W0), sort(W0, WolfK),
    retractall(e_wolf(_, _)),
    (   WolfK == [] -> throw(error(k_lecture('INV-E1', F, aucun_lien_wolf), _)) ; true ).
wolf_lignes(In, F, SA, N0) :-
    read_string(In, "\n", "", Sep, Str),
    (   Sep == -1 -> true
    ;   N is N0 + 1,
        (   N =:= 1
        ->  (   sub_string(Str, 0, 1, _, "#") -> true ; throw(error(k_lecture('INV-R3', F, entete_attendu), _)) )
        ;   split_string(Str, "\t", "", Cs),
            (   Cs = [Syn, Type, Lemme] -> true ; throw(error(k_lecture('INV-R3', F, ligne(N, arite)), _)) ),
            (   Type == "fra:lemma" -> true ; throw(error(k_lecture('INV-R3', F, ligne(N, type)), _)) ),
            atom_concat('wn30:', Syn, S),
            (   get_assoc(S, SA, _), atom_string(Forme, Lemme), \+ forme_blanche(Forme) -> assertz(e_wolf(S, Forme)) ; true )
        ),
        wolf_lignes(In, F, SA, N)
    ).

% --- les sorties ----------------------------------------------------------------------------------------------------------------------
% un champ TSV : ni tabulation, ni fin de ligne
champ(X, A) :-
    format(atom(A0), '~w', [X]),
    atomic_list_concat(P1, '\t', A0), atomic_list_concat(P1, ' ', A1),
    atomic_list_concat(P2, '\n', A1), atomic_list_concat(P2, ' ', A2),
    atomic_list_concat(P3, '\r', A2), atomic_list_concat(P3, ' ', A).

ligne_tsv(S, Champs) :-
    maplist(champ, Champs, As), atomic_list_concat(As, '\t', L), format(S, '~w~n', [L]).

ecrire_appuis(F, AppuisCl, Ctx) :-
    Ctx = ctx(_, _, _, Wolf, _, _),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ecrire_appuis_(S, AppuisCl, Wolf), close(S)).
ecrire_appuis_(S, AppuisCl, Wolf) :-
    ligne_tsv(S, [lemme_fr, cle, entree_dbnary, forme_anglaise, synset, source, classe_o3a, raison_o3a, classe_o3aplus, raison_o3aplus,
                  certificat_o3a, certificat_o3aplus, traduction_dbnary, n2, s1, s7]),
    forall(member(appui_cl(E, Cle, Etiq, T, Forme, Syn, ClA, ClAp), AppuisCl),
           (   ClA = cl(CA, RA, CertA, sig(S1, N2, _, S7)), ClAp = cl(CAp, RAp, CertAp, _),
               certificat_texte(CertA, TA), certificat_texte(CertAp, TAp),
               _ = Wolf,
               ligne_tsv(S, [Etiq, Cle, E, Forme, Syn, dbnary_fr, CA, RA, CAp, RAp, TA, TAp, T, N2, S1, S7])
           )).

ecrire_couples(F, Couples) :-
    variantes(Vs),
    findall(C, ( member(V, Vs), atom_concat(V, '_retenu', R), atom_concat(V, '_classe', K), member(C, [R, K]) ), ColsV),
    Cols = [lemme_fr, cle, synset, classe_preuve_o1, rang_o1, source, n_synsets_cle_repliee, n_synsets_casse_exacte, rang_wordnet, casse,
            n_convergentes, n_familles|ColsV],
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ( ligne_tsv(S, Cols), forall(member(C, Couples), ecrire_couple(S, C)) ), close(S)).
ecrire_couple(S, couple(Cle, Lemme, Syn, o1(Classe, Rang, Src, NR, NE, Rg, Ca, NC, NF), Vars)) :-
    findall(X, ( member(_-v(Ret, Cl), Vars), member(X, [Ret, Cl]) ), VCols),
    maplist(vide_si_none, [NR, NE, Rg, Ca], [NR1, NE1, Rg1, Ca1]),
    ligne_tsv(S, [Lemme, Cle, Syn, Classe, Rang, Src, NR1, NE1, Rg1, Ca1, NC, NF|VCols]).
vide_si_none(none, '') :- !.
vide_si_none(X, X).

% les comptes d'une variante : couples retenus, lemmes (clés) sans aucun sens retenu
comptes_variantes(Couples, Comptes) :-
    variantes(Vs),
    length(Couples, NC),
    findall(Cle, member(couple(Cle, _, _, _, _), Couples), Ks0), sort(Ks0, Ks), length(Ks, NK),
    findall(V-c(NC, Ret, NK, Sans),
            ( member(V, Vs),
              findall(Cle, ( member(couple(Cle, _, _, _, Vars), Couples), memberchk(V-v(1, _), Vars) ), Rs),
              length(Rs, Ret), sort(Rs, RsU), length(RsU, NAvec), Sans is NK - NAvec ),
            Comptes).

ecrire_comptes(F, Comptes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       ( ligne_tsv(S, [variante, couples_k0, couples_retenus, lemmes_k0, lemmes_sans_sens]),
                         forall(member(V-c(NC, Ret, NK, Sans), Comptes), ligne_tsv(S, [V, NC, Ret, NK, Sans])) ),
                       close(S)).

% les classes d'appui et de couple, avec leurs raisons : [classe(Variante, Niveau, Classe, Raison, Effectif)]
comptes_classes(AppuisCl, Couples, Lignes) :-
    findall(o3a-appui-C-R, member(appui_cl(_, _, _, _, _, _, cl(C, R, _, _), _), AppuisCl), A1),
    findall('o3a+'-appui-C-R, member(appui_cl(_, _, _, _, _, _, _, cl(C, R, _, _)), AppuisCl), A2),
    findall(o3a-couple-C-'-', ( member(couple(_, _, _, _, Vars), Couples), memberchk('O3-A-R1'-v(_, C), Vars) ), C1),
    findall('o3a+'-couple-C-'-', ( member(couple(_, _, _, _, Vars), Couples), memberchk('O3-A+-R1'-v(_, C), Vars) ), C2),
    findall(o1-couple-C-'-', member(couple(_, _, _, o1(C, _, _, _, _, _, _, _, _), _), Couples), C3),
    findall(source-couple-Src-'-', member(couple(_, _, _, o1(_, _, Src, _, _, _, _, _, _), _), Couples), C4),
    append([A1, A2, C1, C2, C3, C4], Tous0), msort(Tous0, Tous),
    regrouper(Tous, Lignes).
regrouper([], []).
regrouper([X|T], [classe(V, Niv, C, R, N)|Reste]) :-
    X = V-Niv-C-R,
    egaux(T, X, 1, N, T1),
    regrouper(T1, Reste).
egaux([Y|T], X, N0, N, R) :- Y == X, !, N1 is N0 + 1, egaux(T, X, N1, N, R).
egaux(T, _, N, N, T).

ecrire_classes(F, Lignes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       ( ligne_tsv(S, [variante, niveau, classe, raison, effectif]),
                         forall(member(classe(V, Niv, C, R, N), Lignes), ligne_tsv(S, [V, Niv, C, R, N])) ),
                       close(S)).

% --- le manifeste ------------------------------------------------------------------------------------------------------------------
ecrire_manifeste(F, Racine, Date, Entrees0, Sorties0, fait(NEnt, NTr, NAp, NCo, NWo, NSyn, SansCand), seuils(Seuil), Comptes, Classes) :-
    version_regle(Regle),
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
    Doc = o([ version_regle-str(Regle),
              date-str(Date),
              specification-str('SPEC_PROTOTYPES.md (SHA-256 8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8), ETUDE_O3_copie.md § 3.2 à 3.8 et § 5.A'),
              entrees-a(Entrees),
              code-a(Code),
              sorties-a(Sorties),
              extraction_des_synsets_de_k-str(Commande),
              population-o([ entrees_dbnary_lues-NEnt, traductions_lues-NTr, synsets_nominaux_de_k-NSyn, liens_wolf_de_k-NWo,
                             appuis-NAp, couples-NCo, traductions_sans_candidat_wordnet-SansCand ]),
              seuils-o([n2_convergence-Seuil, fichier-str('outils/k/seuils_o3a_0_1.pl (empreinte dans entrees)')]),
              comptes_par_variante-CompteJ,
              comptes_par_classe-ClasseJ,
              lectures-a([ str('N1 : NFC, _ lu comme une espace, blancs réduits ; ni articles, ni to, ni parenthèses retirés'),
                           str('S2 : intersection des lemmes du synset et des formes anglaises de l entrée (O3-A) ou du sens lié (O3-A+, maximum), casse exacte'),
                           str('R-F3 : sans S5 (définitions non lues), la condition S5 = 0 est remplacée par n2 < 2 pour tout sens lié'),
                           str('S1 (famille M) n est pas comptée indépendante de S7 (famille W) tant que l indépendance n est pas mesurée (mesure actuelle sur 7 erreurs, non concluante) : S1 + S7 sans S2 est incertain, raison deux_signaux_non_independants (décision de l orchestrateur, 16/12)'),
                           str('signal_unique : une seule famille parmi M, T, W'),
                           str('le seuil n2 >= 2 est dans le fichier des seuils, validé par seuils_valides/2'),
                           str('couple_corrobore : un appui corrobore ; le lien WOLF avec une famille indépendante s y ramène'),
                           str('conflit et lacune_cible : jamais émis au niveau de l appui ; lacune_cible est compté par traduction sans candidat'),
                           str('O1 : source DW < W < D_exact_mono < D_autre ; familles M, T, W décroissantes ; rang WordNet croissant (absent à la fin) ; synset') ])
            ]),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ( json(S, Doc, 0), nl(S) ), close(S)).

json_texte(X, str(A)) :- format(atom(A), '~w', [X]).

descr_fichier(Racine, F, o([chemin-str(Rel), sha256-str(Sha), octets-Octets])) :-
    empreinte_fichier(F, Sha), size_file(F, Octets),
    (   atom_concat(Racine, Suite, F), atom_concat('/', Rel0, Suite) -> Rel = Rel0 ; Rel = F ).

% un écrivain JSON minimal, à ordre de clés fixe : o([Cle-Valeur]), a([Valeur]), str(Atome), nombre
json(S, o(Ps), I) :- !, I1 is I + 2, format(S, '{', []), json_paires(Ps, S, I1), nl(S), indent(S, I), format(S, '}', []).
json(S, a(Vs), I) :- !, I1 is I + 2, format(S, '[', []), json_valeurs(Vs, S, I1), nl(S), indent(S, I), format(S, ']', []).
json(S, str(A), _) :- !, json_chaine(S, A).
json(S, N, _) :- number(N), !, format(S, '~d', [N]).
json(S, L, I) :- is_list(L), !, json(S, a(L), I).
json(_, X, _) :- type_error(valeur_json, X).

json_paires([], _, _).
json_paires([K-V|T], S, I) :-
    nl(S), indent(S, I), json_chaine(S, K), format(S, ': ', []), json(S, V, I),
    (   T == [] -> true ; format(S, ',', []) ),
    json_paires(T, S, I).
json_valeurs([], _, _).
json_valeurs([V|T], S, I) :-
    nl(S), indent(S, I), json(S, V, I),
    (   T == [] -> true ; format(S, ',', []) ),
    json_valeurs(T, S, I).
indent(S, N) :- forall(between(1, N, _), put_char(S, ' ')).
json_chaine(S, A) :-
    format(atom(T), '~w', [A]), atom_codes(T, Cs),
    put_char(S, '"'), forall(member(C, Cs), json_code(S, C)), put_char(S, '"').
json_code(S, 0'") :- !, format(S, '\\"', []).
json_code(S, 0'\\) :- !, format(S, '\\\\', []).
json_code(S, 0'\n) :- !, format(S, '\\n', []).
json_code(S, 0'\t) :- !, format(S, '\\t', []).
json_code(S, C) :- C < 0x20, !, format(S, '\\u~|~`0t~16r~4+', [C]).
json_code(S, C) :- put_char(S, C).
