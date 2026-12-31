:- encoding(utf8).
/*  K1, le périmètre « par graines de lemmes » (le périmètre P1 de l'étude /home/user/donnees/k/etude_perimetre_fr/ETUDE.md, § 2.4).

    Les graines sont les lemmes (langue, catégorie, lemme) d'un fichier de données (`config(graines_fichier, F)` ; outils/k/graines_iconclass.pl :
    les libellés et les définitions de toutes les notations Iconclass), lu par le flux durci (son empreinte est celle que la configuration déclare,
    INV-R2). Une graine est indifférente à sa catégorie : elle vaut par ses CLÉS de recherche, par langue (cles_du_lemme/2).

    G1 est l'ensemble des concepts visés par une lexicalisation dont l'entrée a la langue et l'une des clés d'une graine :
      - WordNet (entrées anglaises, les trois fichiers : noms, verbes, adjectifs) : les synsets dont un lemme a la clé d'une graine anglaise ;
      - WOLF (entrées françaises) : les synsets d'une forme dont la clé est une graine française ;
      - DBnary (entrées françaises nominales) : les concepts que le pivot de la traduction anglaise (transformer.pl, alignements_dbnary/4, la même
        règle) donne aux entrées dont la clé est une graine française ; une lecture de DBnary à blanc (ses entrées de clé graine et leurs
        traductions), dont les comptes ne sont pas ajoutés à ceux de la lecture de l'extrait ;
      - l'AAT : les concepts typés qui portent un libellé fr ou en dont la clé est une graine de cette langue.
    S est G1 et ses ANCÊTRES : l'hyperonymie (@) et l'instance (@i) de WordNet (noms, et hyperonymie des verbes), la hiérarchie documentaire de
    l'AAT. Rien ne descend. Les importeurs (`wordnet_extraction` et `aat_extraction` valant `selection`) lisent alors S ; WOLF, par les concepts de
    WordNet ; DBnary, par les clés des entrées de l'extrait (`dbnary_entrees` = `cles`, importer_tout/4).

    selection_par_graines(+Cfg, +DossierIntermediaires, -selection(SynsetsWordNet, ConceptsAAT))  : deux listes triées d'identifiants.
    Les comptes (G1 par ressource, S par ressource) sont rapportés (compter/2).  */
:- module(perimetre_graines, [ selection_par_graines/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(filesex)).
:- use_module(flux).
:- use_module(commun_k).
:- use_module(cles).
:- use_module(lire_k).
:- use_module(importer_wordnet).
:- use_module(importer_wolf).
:- use_module(importer_aat).
:- use_module(importer_dbnary).
:- use_module(transformer).

selection_par_graines(Cfg, Interm, selection(Wn, Aat)) :-
    cfg_typee(Cfg, graines_fichier, atom, FichierGraines),
    cfg_typee(Cfg, pivot, atom, Pivot),
    cfg_typee(Cfg, wordnet_version, atom, VPivot),
    lire_fichier_k(FichierGraines, graines, Gs),
    length(Gs, NGraines), compter(graines_lues, NGraines),
    exiger_non_vide('INV-E1', graines, NGraines),
    cles_par_langue(Gs, ClesFr, ClesEn),
    length(ClesFr, NCf), length(ClesEn, NCe), compter(graines_cles_fr, NCf), compter(graines_cles_en, NCe),
    (   NCf > 0, NCe > 0 -> true ; erreur_config(graines_fichier, une_langue_sans_graine) ),
    % --- DBnary, à blanc : les entrées dont la clé est une graine française, et leurs traductions ------------------------------------
    directory_file_path(Interm, graines_dbnary, IntermDb), make_directory_path(IntermDb),
    comptes(ComptesAvant),
    importer_dbnary([config(dbnary_entrees, cles)|Cfg], ClesFr, IntermDb, TDb),
    restaurer_comptes(ComptesAvant),
    include(est_entree_dbnary, TDb, EDb),
    length(EDb, NEDb), compter(graines_dbnary_entrees_lues_a_blanc, NEDb),
    findall(K, ( member(entree(dbnary_fr, _, _, F, _, A), EDb), memberchk(traduction_de-_, A), memberchk(langue-en, A), atom(F),
                 cle_recherche(F, K) ), Kt0),
    sort(Kt0, ClesTrad),
    % --- WordNet : les synsets des graines anglaises, les lemmes du pivot, les arêtes ---------------------------------------------------
    graines_wordnet(Cfg, ClesEn, ClesTrad, GWn, EntreesPivot, Aretes, Existants),
    length(GWn, NGWn), compter(graines_g1_wordnet, NGWn),
    append(EDb, EntreesPivot, EntreesAlign),
    transformer:alignements_dbnary(EntreesAlign, Pivot, VPivot, Als),
    findall(C, member(alignement(_, dbnary_fr, _, _, _, _, C, _, _, _), Als), GDb0), sort(GDb0, GDb),
    length(GDb, NGDb), compter(graines_g1_dbnary, NGDb),
    % --- WOLF ----------------------------------------------------------------------------------------------------------------------
    graines_wolf(Cfg, ClesFr, GWolf0),
    ord_intersection(GWolf0, Existants, GWolf),
    length(GWolf, NGWolf), compter(graines_g1_wolf, NGWolf), length(GWolf0, NGWolf0), compter(graines_wolf_synsets_lus, NGWolf0),
    % --- l'AAT : les concepts de G1 et leurs ancêtres ----------------------------------------------------------------------------------------
    graines_aat(Cfg, ClesFr, ClesEn, Aat),
    % --- G1 (toutes ressources) et la clôture vers les hyperonymes de WordNet ----------------------------------------------------------------------
    ord_union([GWn, GDb, GWolf], GWnTous), ord_intersection(GWnTous, Existants, DepartWn),
    length(DepartWn, NDepart), compter(graines_g1_wordnet_toutes_ressources, NDepart),
    cloture_wordnet(DepartWn, Aretes, Wn),
    length(Wn, NS), compter(graines_s_wordnet, NS),
    exiger_non_vide('INV-E1', graines_s_wordnet, NS).

est_entree_dbnary(entree(dbnary_fr, _, _, _, _, _)).

% les clés des graines, par langue : des listes ordonnées de clés de recherche (cles_du_lemme/2)
cles_par_langue(Gs, ClesFr, ClesEn) :-
    forall(member(G, Gs), ( G = graine(L, _, _), memberchk(L, [fr, en]) -> true ; erreur_config(graines_fichier, graine_mal_formee(G)) )),
    findall(K, ( member(graine(fr, _, W), Gs), cles_du_lemme(W, Ks), member(K, Ks) ), Kf0), sort(Kf0, ClesFr),
    findall(K, ( member(graine(en, _, W), Gs), cles_du_lemme(W, Ks), member(K, Ks) ), Ke0), sort(Ke0, ClesEn).

% les ancêtres par l'hyperonymie et l'instance : Aretes est une liste triée de Enfant-Parent
cloture_wordnet(Depart, Aretes, Selection) :-
    keysort(Aretes, A1), group_pairs_by_key(A1, A2), list_to_assoc(A2, Parents),
    cloture_(Depart, Depart, Parents, Selection0), sort(Selection0, Selection).
cloture_([], Vus, _, Vus).
cloture_([C|Reste], Vus, Parents, Sel) :-
    (   get_assoc(C, Parents, Ps) -> true ; Ps = [] ),
    exclude({Vus}/[P]>>memberchk(P, Vus), Ps, Nouveaux0), sort(Nouveaux0, Nouveaux),
    append(Vus, Nouveaux, Vus1), append(Reste, Nouveaux, Reste1),
    cloture_(Reste1, Vus1, Parents, Sel).
