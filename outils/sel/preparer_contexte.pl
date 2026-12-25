:- encoding(utf8).
/*  Les tables des politiques contextuelles de sens pour un jeu au format SEL (X7.3 domaines, X7.4 Lesk étendu ;
    définitions des signatures, du contexte et des domaines : docs/mesures/SEL_X7_3_X7_4.md, § 2).

        swipl --stack-limit=6g preparer_contexte.pl extraire CONFIG.pl SORTIE
        swipl --stack-limit=6g preparer_contexte.pl tables   CONFIG.pl SORTIE

    CONFIG.pl : un terme chemin(Nom, Fichier) par ressource ; Nom dans chemins_attendus/2. Aucun défaut.
    SORTIE : un dossier existant ; aucun fichier de sortie ne doit déjà y être (pas d'écrasement).

    extraire  : definitions.tsv (toutes les définitions françaises de DBnary), alignements.pl (entrées et alignements de K),
                liens.pl (traduction -> sens, pour les seules traductions qui fondent un alignement).
    tables    : lemmes_wn.tsv, lemmes_dbnary.tsv (lemmatisation), puis signatures.pl, idf.pl, contextes.pl, domaines.pl,
                stats.pl.

    Lit la feuille des candidats (sel_noeuds.tsv), les candidats de K des mots des textes (candidats_k.tsv), les mots pleins
    (occurrences_candidates.tsv), les textes (textes_sel.jsonl) et les occurrences (sel_occurrences.tsv). Ne lit aucune
    annotation.  */
:- initialization(main, main).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).
:- use_module(library(json)).
:- use_module(library(yall)).
:- use_module(library(thread)).
:- use_module(ressources_contexte).
:- use_module('../../oedipamaas/socle/contexte_lesk', [signature_etendue/4, idf_micro/3]).
:- use_module('../../oedipamaas/k/cles', [cle_recherche/2]).

:- dynamic lemmes_wn/2, lemmes_def/2, lien/2, df/3, alias_chemin/2.

chemins_attendus(extraire, [k, ontolex, enhancement]).
chemins_attendus(tables, [noeuds, candidats_k, mots, textes, occurrences, wordnet, wolf, udpipe, modele_en, modele_fr]).

main(Argv) :-
    (   Argv = [Cmd0, Config, Sortie], memberchk(Cmd0, [extraire, tables])
    ->  true
    ;   throw(error(syntax_error(usage_incorrect), context(preparer_contexte, 'preparer_contexte.pl extraire|tables CONFIG.pl SORTIE')))
    ),
    lire_config(Config, Cmd0),
    must_be(atom, Sortie),
    (   exists_directory(Sortie) -> true ; existence_error(directory, Sortie) ),
    ( Cmd0 == extraire -> extraire(Sortie) ; tables(Sortie) ).

lire_config(Fichier, Cmd) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Ts), close(S)),
    forall(member(T, Ts),
           (   T = chemin(N, C), atom(N), atom(C) -> assertz(alias_chemin(N, C)) ; domain_error(configuration, T) )),
    chemins_attendus(Cmd, Noms),
    forall(member(N, Noms), ( alias_chemin(N, _) -> true ; existence_error(chemin, N) )).

lire_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes(S, R) ).

chemin(N, C) :- alias_chemin(N, C).

sortie_neuve(Dossier, Nom, Chemin) :-
    directory_file_path(Dossier, Nom, Chemin),
    (   exists_file(Chemin) -> permission_error(ecraser, fichier_de_sortie, Chemin) ; true ).

ecrire_faits(Fichier, Faits) :-
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8)]),
        forall(member(F, Faits), ( write_term(S, F, [quoted(true), dotlists(false)]), write(S, ' .\n') )),
        close(S)).

lire_faits(Fichier, Faits) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Faits), close(S)),
    (   Faits \== [] -> true ; domain_error(faits_non_vides, Fichier) ).

% =====================================================================================================================
% extraire
% =====================================================================================================================

extraire(Sortie) :-
    sortie_neuve(Sortie, 'alignements.pl', FAl), sortie_neuve(Sortie, 'liens.pl', FLi), sortie_neuve(Sortie, 'definitions.tsv', FDef),
    chemin(k, K), lire_alignements_k(K),
    findall(entree(E, L), k_entree(E, L), Es), findall(alignement(E, C, V), k_alignement(E, C, V), As),
    length(Es, NE), length(As, NA), format("entrees francaises: ~d ; alignements dbnary-wordnet: ~d~n", [NE, NA]),
    append(Es, As, Faits), ecrire_faits(FAl, Faits),
    findall(Tr, ( k_alignement(_, _, Via), member(Tr, Via) ), Trs0), sort(Trs0, Trs),
    length(Trs, NT), format("traductions qui fondent un alignement: ~d~n", [NT]),
    pairs_keys_values(PTr, Trs, Trs), list_to_assoc(PTr, Voulues),
    chemin(enhancement, Enh), lire_liens_traduction_sens(Enh, Voulues-Paires),
    length(Paires, NP), format("liens traduction-sens: ~d~n", [NP]),
    findall(lien(Tr, S), member(Tr-S, Paires), Ls), ecrire_faits(FLi, Ls),
    chemin(ontolex, Onto), lire_definitions_dbnary(Onto, FDef),
    format("definitions ecrites~n").

% =====================================================================================================================
% tables
% =====================================================================================================================

tables(Sortie) :-
    maplist(sortie_neuve(Sortie), ['lemmes_wn.tsv', 'lemmes_dbnary.tsv', 'signatures.pl', 'idf.pl', 'contextes.pl', 'domaines.pl', 'stats.pl'],
            [FLWn, FLDef, FSig, FIdf, FCtx, FDom, FStats]),
    directory_file_path(Sortie, 'alignements.pl', FAl), directory_file_path(Sortie, 'liens.pl', FLi),
    directory_file_path(Sortie, 'definitions.tsv', FDef),
    lire_faits(FAl, Als), lire_faits(FLi, Liens),
    forall(member(lien(Tr, S), Liens), assertz(lien(Tr, S))),
    charger_alignements(Als, ParSynset),
    chemin(wordnet, DWn), lire_wordnet(DWn),
    chemin(wolf, Wolf), lire_wolf(Wolf),
    chemin(udpipe, Udpipe), chemin(modele_en, MEn), chemin(modele_fr, MFr),
    % --- lemmatisation des gloses (anglais) et des définitions (français)
    findall(Id-G, wn_glose(Id, G), Gloses), pairs_keys_values(Gloses, Ids, Textes),
    format("gloses WordNet a lemmatiser: ~w~n", [ok]),
    lemmatiser_lignes(Udpipe, MEn, Textes, LsWn),
    maplist([I, Ls]>>assertz(lemmes_wn(I, Ls)), Ids, LsWn),
    ecrire_lemmes(FLWn, Ids, LsWn),
    format("definitions DBnary a lemmatiser~n"),
    lemmatiser_definitions(FDef, Udpipe, MFr, FLDef, NDefs),
    format("definitions lemmatisees: ~d~n", [NDefs]),
    % --- les candidats du jeu
    chemin(noeuds, FN), lire_tsv(FN, [occurrence, sens_fiche, langue, cat, lemme, identifiant, nature], Noeuds),
    findall(c(L, W, I, Nat), ( member([_, _, LS, _, WS, IS, NS], Noeuds), maplist(atom_string, [L, W, I, Nat], [LS, WS, IS, NS]) ), C0),
    sort(C0, Candidats),
    length(Candidats, NC), format("candidats distincts (langue, lemme, sens): ~d~n", [NC]),
    maplist(signatures_du_candidat(ParSynset), Candidats, Paires),
    findall(signature(L, W, I, S), member(p(L, W, I, S, _, _), Paires), Sigs),
    findall(signature_sans_propre(L, W, I, S2), member(p(L, W, I, _, S2, _), Paires), Sigs2),
    append(Sigs, Sigs2, TousSigs), ecrire_faits(FSig, TousSigs),
    findall(source_base(L, Src), member(p(L, _, _, _, _, Src), Paires), SrcS),
    % --- les contextes et les mots de domaine
    lemmes_d_occurrence(Noeuds, LemmeDe),
    contextes(Udpipe, MEn, MFr, LemmeDe, Contextes, Controle),
    findall(contexte(O, L, W, P, T), member(ctx(O, L, W, P, T), Contextes), FCs), ecrire_faits(FCtx, FCs),
    domaines(Contextes, Candidats, FaitsDom), ecrire_faits(FDom, FaitsDom),
    % --- les idf des seuls lemmes de contexte
    mots_de_contexte(Contextes, Mots),
    compter_df(Mots),
    idfs(Mots, FaitsIdf), ecrire_faits(FIdf, FaitsIdf),
    % --- les comptes
    stats(SrcS, Controle, Candidats, Contextes, Stats), ecrire_faits(FStats, Stats).

ecrire_lemmes(Fichier, Ids, Listes) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
        maplist(ecrire_ligne_lemmes(S), Ids, Listes),
        close(S)).

ecrire_ligne_lemmes(S, Id, Lemmes) :-
    atomic_list_concat(Lemmes, ' ', T), format(S, "~w\t~w~n", [Id, T]).

memoriser_definition(Out, Sens, Lemmes) :-
    assertz(lemmes_def(Sens, Lemmes)), ecrire_ligne_lemmes(Out, Sens, Lemmes).

% les définitions sont lemmatisées par blocs (mémoire), quatre blocs à la fois : concurrent_maplist garde l'ordre, la sortie
% ne dépend pas du parallélisme
taille_bloc(25000).
blocs_paralleles(4).
lemmatiser_definitions(FDef, Udpipe, Modele, FSortie, N) :-
    setup_call_cleanup(open(FDef, read, In, [encoding(utf8)]),
        setup_call_cleanup(open(FSortie, write, Out, [encoding(utf8)]),
            blocs(In, Udpipe, Modele, Out, 0, N),
            close(Out)),
        close(In)),
    (   N > 0 -> true ; domain_error(definitions_non_vides, FDef) ).

blocs(In, Udpipe, Modele, Out, N0, N) :-
    blocs_paralleles(P), lire_blocs(In, P, Blocs),
    (   Blocs == [] -> N = N0
    ;   concurrent_maplist(lemmatiser_bloc(Udpipe, Modele), Blocs, Sens, Lemmes),
        foldl(ecrire_bloc(Out), Sens, Lemmes, N0, N1),
        garbage_collect,
        format(user_error, "  ~d definitions lemmatisees~n", [N1]),
        blocs(In, Udpipe, Modele, Out, N1, N)
    ).

lire_blocs(_, 0, []) :- !.
lire_blocs(In, P, Blocs) :-
    taille_bloc(Max), lire_bloc(In, Max, Lignes),
    (   Lignes == [] -> Blocs = []
    ;   P1 is P - 1, Blocs = [Lignes|R], lire_blocs(In, P1, R) ).

lemmatiser_bloc(Udpipe, Modele, Lignes, Sens, Lemmes) :-
    maplist(separer_definition, Lignes, Sens, Textes),
    lemmatiser_lignes(Udpipe, Modele, Textes, Lemmes).

ecrire_bloc(Out, Sens, Lemmes, N0, N) :-
    maplist(memoriser_definition(Out), Sens, Lemmes),
    length(Sens, K), N is N0 + K.

lire_bloc(_, 0, []) :- !.
lire_bloc(In, K, Ls) :-
    read_line_to_string(In, L),
    (   L == end_of_file -> Ls = []
    ;   K1 is K - 1, Ls = [L|R], lire_bloc(In, K1, R) ).

separer_definition(Ligne, Sens, Texte) :-
    (   once(sub_string(Ligne, Av, 1, Ap, "\t")) -> true ; domain_error(ligne_de_definition, Ligne) ),
    sub_string(Ligne, 0, Av, _, S0), sub_string(Ligne, _, Ap, 0, Texte), atom_string(Sens, S0).

% ParSynset : assoc Synset -> liste ordonnée des paires Entree-Traductions ; les libellés restent dans un assoc
charger_alignements(Als, ParSynset-Libelles) :-
    findall(E-L, member(entree(E, L), Als), ELs0), sort(1, @<, ELs0, ELs), list_to_assoc(ELs, Libelles),
    findall(C-(E-V), member(alignement(E, C, V), Als), P0), msort(P0, P1),
    group_pairs_by_key(P1, G), list_to_assoc(G, ParSynset).

% --- les signatures ---------------------------------------------------------------------------------------------------
% p(Langue, Lemme, Ident, Signature, SignatureSansPropre, SourceDeLaBase)
signatures_du_candidat(PS, c(L, W, I, Nat), p(L, W, I, Sig, Sans, Source)) :-
    (   memberchk(Nat, [wordnet, ouvert_wordnet])
    ->  (   wn_glose(I, _) -> true ; existence_error(synset_wordnet, I) ),
        findall(C, wn_voisin(I, C), Vs0), sort(Vs0, Vs),
        base_candidat(L, W, PS, I, Base, Source),
        maplist(base_voisin(L, PS), Vs, BVs),
        ord_union([Base|BVs], Sig),
        ord_union([[]|BVs], Sans)
    ;   Nat == ouvert_dbnary
    ->  (   lemmes_def(I, _) -> findall(Ls, lemmes_def(I, Ls), Lss), ord_union(Lss, Sig), Source = definition_du_sens_dbnary
        ;   Sig = [], Source = sens_dbnary_sans_definition ),
        Sans = []
    ;   memberchk(Nat, [aat, ouvert_autre])
    ->  Sig = [], Sans = [], Source = sans_glose
    ;   domain_error(nature_de_candidat, Nat)
    ).

base_candidat(en, _, _, I, Base, glose_wordnet) :- !, lemmes_wn(I, Base).
base_candidat(fr, W, PS, I, Base, Source) :-
    cle_recherche(W, Cle),
    sens_lies(PS, I, libelle_de_cle(Cle), Sens),
    definitions_des(Sens, Defs),
    (   Defs \== [] -> Base = Defs, Source = definition_dbnary_liee
    ;   glose_et_lemmes_fr(I, Base), Source = glose_et_lemmes_fr
    ).

base_voisin(en, _, I, Base) :- !, lemmes_wn(I, Base).
base_voisin(fr, PS, I, Base) :-
    sens_lies(PS, I, tout_libelle, Sens),
    definitions_des(Sens, Defs),
    (   Defs \== [] -> Base = Defs ; glose_et_lemmes_fr(I, Base) ).

% les sens DBnary liés au synset I, par les traductions des alignements des entrées dont le libellé satisfait Filtre
sens_lies(ParSynset-Libelles, I, Filtre, Sens) :-
    (   get_assoc(I, ParSynset, Als) -> true ; Als = [] ),
    findall(S, ( member(E-Via, Als),
                 ( get_assoc(E, Libelles, Lab) -> true ; existence_error(libelle_d_entree, E) ),
                 call(Filtre, Lab), member(Tr, Via), lien(Tr, S) ), S0),
    sort(S0, Sens).

libelle_de_cle(Cle, Libelle) :- cle_recherche(Libelle, Cle).
tout_libelle(_).

definitions_des(Sens, Defs) :-
    findall(Ls, ( member(S, Sens), lemmes_def(S, Ls) ), Lss), ord_union([[]|Lss], Defs).

glose_et_lemmes_fr(I, Base) :-
    lemmes_wn(I, G),
    findall(M, ( wolf_lemme(I, F), mots_du_lemme(F, Ms), member(M, Ms) ), Ms0),
    sort(Ms0, W), ord_union(G, W, Base).
mots_du_lemme(F, Ms) :-
    downcase_atom(F, B), atomic_list_concat(Parts, ' ', B), maplist([P, Q]>>atomic_list_concat(Q, '_', P), Parts, Qss),
    append(Qss, Ms0), exclude(==(''), Ms0, Ms).

% --- les contextes ----------------------------------------------------------------------------------------------------
% ctx(Occurrence, Langue, Lemme, LemmesDeLaPhrase, LemmesDuTexte)
% le lemme d'une occurrence est celui sous lequel ses candidats ont été tirés (un seul par occurrence)
lemmes_d_occurrence(Noeuds, LemmeDe) :-
    findall(O-W, ( member([OS, _, _, _, WS, _, _], Noeuds), atom_string(O, OS), atom_string(W, WS) ), P0),
    sort(P0, P), pairs_keys(P, Os),
    (   sort(Os, Distinctes), same_length(Os, Distinctes) -> true ; domain_error(un_lemme_par_occurrence, P) ),
    list_to_assoc(P, LemmeDe).

% le même lemme est lu dans la liste des mots du tirage, à la même position : tout écart arrête l'outil
occurrence_situee(LemmeDe, DesMots, [OS, Src, IdS, LS], o(O, Id, D, F, L, W)) :-
    maplist(atom_string, [O, Id, L, S], [OS, IdS, LS, Src]),
    positions(Src, D, F),
    (   get_assoc(O, LemmeDe, W) -> true ; existence_error(candidats_de_l_occurrence, O) ),
    (   get_assoc(S, DesMots, W1) -> true ; existence_error(mot_du_tirage, S) ),
    (   W1 == W -> true ; domain_error(lemme_du_tirage(W), W1-O) ).

contextes(Udpipe, MEn, MFr, LemmeDe, Contextes, controle(NbDiff)) :-
    chemin(textes, FT), lire_textes(FT, Textes),
    chemin(mots, FM), lire_tsv(FM, [occurrence, lemme], LM),
    findall(S-W, ( member([SS, WS], LM), atom_string(S, SS), atom_string(W, WS) ), SW0), sort(SW0, SW), list_to_assoc(SW, DesMots),
    chemin(occurrences, FO), lire_tsv(FO, [occurrence, occurrence_source, texte, langue], Occs),
    maplist(occurrence_situee(LemmeDe, DesMots), Occs, Os),
    findall(Id-L, member(o(_, Id, _, _, L, _), Os), IdL0), sort(IdL0, IdL),
    maplist(analyser_un(Udpipe, MEn, MFr, Textes), IdL, Analyses),
    pairs_keys_values(PA, IdL, Analyses), list_to_assoc(PA, Ass),
    maplist(contexte_de(Ass), Os, Contextes, Diffs),
    sum_list(Diffs, NbDiff).

analyser_un(Udpipe, MEn, MFr, Textes, Id-L, Phrases) :-
    (   get_assoc(Id, Textes, t(L, T)) -> true ; existence_error(texte, Id-L) ),
    ( L == en -> M = MEn ; M = MFr ),
    analyser_texte(Udpipe, M, T, Phrases).

contexte_de(Ass, o(O, Id, D, F, L, W), ctx(O, L, W, Phrase, Texte), Diff) :-
    get_assoc(Id-L, Ass, Phrases),
    (   member(P, Phrases), phrase_contient(P, D) -> true ; existence_error(phrase_de_l_occurrence, O) ),
    mots_pleins_conllu(P, Phrase),
    findall(Ms, ( member(Q, Phrases), mots_pleins_conllu(Q, Ms) ), Mss), append(Mss, Texte),
    % contrôle : le jeton qui commence à D a le lemme de l'occurrence (les écarts sont comptés, jamais corrigés)
    (   member(jeton(_, _, Lm, _, D-F), P), string_lower(Lm, B), atom_string(W, B) -> Diff = 0 ; Diff = 1 ).

phrase_contient(P, D) :-
    findall(A-B, member(jeton(_, _, _, _, A-B), P), Plages),
    Plages \== [],
    pairs_keys(Plages, As), pairs_values(Plages, Bs),
    min_list(As, Min), max_list(Bs, Max),
    D >= Min, D < Max.

positions(Src, D, F) :-
    split_string(Src, "#", "", Parts), last(Parts, R),
    split_string(R, "-", "", [DS, FS]), number_string(D, DS), number_string(F, FS).

lire_textes(Fichier, Assoc) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_jsonl(S, Ds), close(S)),
    findall(Id-t(L, T), ( member(D, Ds), atom_string(Id, D.id), atom_string(L, D.langue), T = D.texte ), P0),
    sort(1, @<, P0, P), length(Ds, N), length(P, N),
    list_to_assoc(P, Assoc).
lire_jsonl(S, Ds) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ds = []
    ;   L == "" -> lire_jsonl(S, Ds)
    ;   atom_json_dict(L, D, []), Ds = [D|R], lire_jsonl(S, R)
    ).

% --- les domaines -----------------------------------------------------------------------------------------------------
domaines(Contextes, Candidats, Faits) :-
    findall(I, member(c(_, _, I, _), Candidats), Is0), sort(Is0, Is),
    findall(domaines(I, Ds), ( member(I, Is), domaines_de(I, Ds) ), F1),
    chemin(candidats_k, FK), lire_tsv(FK, [langue, cat, lemme, nature, identifiant], Ks),
    findall((L-C-W)-I, ( member([LS, CS, WS, NS, IS], Ks), memberchk(NS, ["wordnet", "ouvert_wordnet"]),
                         maplist(atom_string, [L, C, W, I], [LS, CS, WS, IS]) ), SW0),
    sort(SW0, SW), group_pairs_by_key(SW, SWG), list_to_assoc(SWG, SensDe),
    chemin(mots, FM), lire_tsv(FM, [texte, langue, cat, lemme], Ms),
    findall(T-m(L, C, W), ( member([TS, LS, CS, WS], Ms), maplist(atom_string, [T, L, C, W], [TS, LS, CS, WS]) ), TM0),
    keysort(TM0, TM1), group_pairs_by_key(TM1, TMG), list_to_assoc(TMG, MotsDe),
    chemin(occurrences, FO), lire_tsv(FO, [occurrence, texte], Occs),
    findall(O-Id, ( member([OS, IdS], Occs), atom_string(O, OS), atom_string(Id, IdS) ), OIs),
    findall(mots_domaines(O, Mots),
            ( member(ctx(O, _, W, _, _), Contextes),
              ( memberchk(O-Id, OIs) -> true ; existence_error(occurrence, O) ),
              ( get_assoc(Id, MotsDe, L0) -> true ; existence_error(mots_du_texte, Id) ),
              findall(Doms, ( member(m(L, C, V), L0), downcase_atom(V, V1), V1 \== W,
                              ( get_assoc(L-C-V, SensDe, Ss) -> true ; Ss = [] ),
                              maplist(domaines_de, Ss, Doms) ), Mots) ),
            F2),
    append(F1, F2, Faits).

domaines_de(I, Ds) :-
    (   sub_atom(I, 0, _, _, 'wn30:') -> findall(D, wn_domaine(I, D), D0), sort(D0, Ds) ; Ds = [] ).

% --- les idf ----------------------------------------------------------------------------------------------------------
mots_de_contexte(Contextes, Mots) :-
    findall(L-M, ( member(ctx(_, L, _, P, T), Contextes), ( member(M, P) ; member(M, T) ) ), M0),
    sort(M0, Mots).

compter_df(Mots) :-
    list_to_assoc_mots(Mots, Voulus),
    forall(lemmes_wn(_, Ls), compter_doc(en, Voulus, Ls)),
    forall(lemmes_def(_, Ls), compter_doc(fr, Voulus, Ls)).
list_to_assoc_mots(Mots, A) :- pairs_keys_values(P, Mots, Mots), list_to_assoc(P, A).
compter_doc(L, Voulus, Ls) :-
    forall(( member(M, Ls), get_assoc(L-M, Voulus, _) ),
           (   retract(df(L, M, N0)) -> N is N0 + 1, assertz(df(L, M, N)) ; assertz(df(L, M, 1)) )).

idfs(Mots, Faits) :-
    aggregate_all(count, lemmes_wn(_, _), NEn), aggregate_all(count, lemmes_def(_, _), NFr),
    findall(idf(L, M, V), ( member(L-M, Mots), ( L == en -> N = NEn ; N = NFr ), ( df(L, M, D) -> true ; D = 0 ), idf_micro(N, D, V) ), Faits0),
    append([documents(en, NEn), documents(fr, NFr)], Faits0, Faits).

% --- les comptes ------------------------------------------------------------------------------------------------------
stats(Sources, controle(Diff), Candidats, Contextes, Stats) :-
    msort(Sources, S1), clumped(S1, S2),
    findall(stat(base(L, Src), N), member(source_base(L, Src)-N, S2), A),
    length(Candidats, NC), length(Contextes, NO),
    findall(stat(Nom, V), member(Nom-V, [candidats-NC, occurrences-NO, lemme_d_occurrence_different_a_la_position-Diff]), B),
    append(B, A, Stats).

% --- TSV --------------------------------------------------------------------------------------------------------------
% lire_tsv(+Fichier, +Colonnes, -Lignes) : chaque ligne, la liste des chaînes des colonnes demandées (par en-tête)
lire_tsv(Fichier, Colonnes, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    split_string(Texte, "\n", "", L0),
    (   append(L1, [""], L0) -> true ; domain_error(tsv_avec_fin_de_ligne, Fichier) ),
    (   L1 = [Entete|Corps], Corps \== [] -> true ; domain_error(tsv_non_vide, Fichier) ),
    split_string(Entete, "\t", "", Noms0), maplist([S0, A]>>atom_string(A, S0), Noms0, Noms),
    maplist(position(Fichier, Noms), Colonnes, Pos),
    length(Noms, NN),
    maplist(ligne_tsv(Fichier, NN, Pos), Corps, Lignes).
position(F, Noms, N, I) :- ( nth1(I, Noms, N) -> true ; existence_error(colonne, F-N) ).
ligne_tsv(F, NN, Pos, L, V) :-
    split_string(L, "\t", "", C),
    (   length(C, NN) -> true ; domain_error(nombre_de_champs(NN), F-L) ),
    maplist(champ(C), Pos, V).
champ(Champs, I, V) :- nth1(I, Champs, V).
