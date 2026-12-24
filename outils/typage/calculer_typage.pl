/*  Calcule la ressource BASE/typage_libelles.pl (docs/ETAPE2_SENS_LIBELLES.md, § 6.2, § 9 point 5), hors ligne, sur les
    gabarits à en-tête hérité :
        swipl outils/typage/calculer_typage.pl BASE [--config=FICHIER]
    BASE doit contenir iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl et definitions_index.pl. K est le K
    historique de la base (WordNet et WOLF, adaptateur_historique, sans option).
    Écrit BASE/typage_libelles.pl, son rapport BASE/typage_libelles.rapport.txt et BASE/typage_libelles.code.empreinte (le code
    chargé, la table des sortes, la configuration et les fichiers de la base lus). Les comptes vont aussi sur la sortie d'erreur.
    --config  la configuration (défaut : oedipamaas/typage/config_defaut.pl). Aucun repli : une entrée absente ou mal formée
    arrête la commande.  */
:- encoding(utf8).
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas', R), asserta(user:file_search_path(moteur, R)).
:- use_module(moteur(socle/oedipamaas), []).
:- use_module(moteur(socle/empreinte_code)).
:- use_module(moteur(socle/definitions), []).
:- use_module(moteur(k/sortes)).
:- use_module(moteur(k/adaptateur_historique), []).
:- use_module(moteur(typage/contraintes)).
:- use_module(moteur(typage/adaptateur_iconclass)).
:- use_module(moteur(typage/ressource)).
:- use_module(library(main)).
:- use_module(library(option)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(pairs)).
:- use_module(library(filesex)).

main(Argv) :-
    argv_options(Argv, Positionnels, Opts),
    (   Positionnels = [Base0] -> true
    ;   throw(error(domain_error(arguments, Argv), context(main/1, 'usage : calculer_typage.pl BASE [--config=FICHIER]')))
    ),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    racine_du_depot(Racine),
    directory_file_path(Racine, 'oedipamaas/typage/config_defaut.pl', Defaut),
    option(config(Config0), Opts, Defaut),
    absolute_file_name(Config0, ConfigF, [access(read)]),
    adaptateur_historique:options_actives(Os),
    ( Os == [] -> true ; throw(error(domain_error(adaptateur_sans_option, Os), context(main/1, 'OEDIPAMAAS_ADAPTATEUR_OPTIONS'))) ),
    get_time(T0),
    charger_base(Base),
    lire_config(ConfigF, Config),
    charger_table_wordnet([fondement_paire(Config.paires)]),
    fichier_table_wordnet(TableF),
    extras(Racine, [TableF, ConfigF], Extras),
    empreintes(Base, Racine, TableF, Extras, Empreintes),
    calculer_typage(Config, Empreintes, Ressource, Stats),
    directory_file_path(Base, 'typage_libelles.pl', Sortie),
    ecrire_ressource(Sortie, Ressource),
    directory_file_path(Base, 'typage_libelles.rapport.txt', Rapport),
    ecrire_rapport(Rapport, Base, ConfigF, Ressource, Stats),
    ecrire_empreinte_du_programme(Base, typage_libelles, Extras, []),
    get_time(T1), Dt is T1 - T0,
    format(user_error, "typage_libelles : écrit en ~1f s : ~w (rapport : ~w)~n", [Dt, Sortie, Rapport]),
    setup_call_cleanup(open(Rapport, read, S, [encoding(utf8)]), copier_resume(S), close(S)).

charger_base(Base) :-
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
           ( directory_file_path(Base, F, C), ( exists_file(C) -> true ; existence_error(file, C) ) )),
    oedipamaas:charger_ressources(Base),
    oedipamaas:charger_morphologie,
    directory_file_path(Base, 'ressources.qlf', Res), load_files(Res, [redefine_module(true)]),
    directory_file_path(Base, libelles_lus, Lus), load_files(Lus, []),
    directory_file_path(Base, definitions_index, Defs), load_files(Defs, []).

% les fichiers non chargés comme code (table, configuration), relatifs à la racine du dépôt quand ils y sont
extras(Racine, Fs, Es) :-
    atom_concat(Racine, '/', Pre),
    maplist({Pre}/[F, E]>>( atom_concat(Pre, E0, F) -> E = E0 ; E = F ), Fs, Es0), sort(Es0, Es).

% [iconclass-H, wordnet-H, k-H, sortes-H, definitions_index-H, code-H] (§ 6.2) : k couvre WOLF (ressources.pl) et la version
% de K ; code, le code chargé et les extras
empreintes(Base, Racine, TableF, Extras, [iconclass-HI, wordnet-HW, k-HK, sortes-HS, definitions_index-HD, code-HC]) :-
    maplist({Base}/[F, H]>>( directory_file_path(Base, F, P), sha256_fichier(P, H) ),
            ['iconclass.pl', 'wordnet.pl', 'ressources.pl', 'definitions_index.pl'], [HI, HW, HR, HD]),
    adaptateur_historique:version(VK),
    empreinte_globale([ressources-HR, version_k-VK], HK),
    sha256_fichier(TableF, HS),
    fichiers_du_code(Racine, Extras, Fichiers),
    empreinte_globale(Fichiers, HC).

copier_resume(S) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   sub_string(L, 0, _, _, "== Détail") -> true
    ;   format(user_error, "~s~n", [L]), copier_resume(S)
    ).

% --- le rapport -----------------------------------------------------------------------------------------------------------------

ecrire_rapport(Fichier, Base, ConfigF, ressource(V, Points, _, Exclusions, Domaines, Memes, Apps, _, Prem, Contras, Sus),
               Stats) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       rapport(S, Base, ConfigF, V, Points, Exclusions, Domaines, Memes, Apps, Prem, Contras, Sus, Stats),
                       close(S)).

rapport(S, Base, ConfigF, V, Points, Exclusions, Domaines, Memes, Apps, Prem, Contras, Sus, Stats) :-
    format(S, "Typage des mots des libellés (docs/ETAPE2_SENS_LIBELLES.md)~nBase : ~w~nConfiguration : ~w~nVersion : ~q~n~n",
           [Base, ConfigF, V]),
    list_to_assoc_dom(Domaines, DomA),
    findall(P-C, member(exclusion(P, _, C, _), Exclusions), PC0), sort(PC0, PC1), group_pairs_by_key(PC1, PCg),
    list_to_assoc(PCg, PCgA),
    findall(P-Cos, ( member(point(P, _, _, _, _, _), Points), ( get_assoc(P, PCgA, Cos) -> true ; Cos = [] ) ), PCs),
    list_to_assoc(PCs, ExA),
    length(Points, NPt), length(Exclusions, NEx), length(Contras, NCo), length(Memes, NMe), length(Apps, NAp), length(Prem, NPr),
    format(S, "points : ~d ; variables distinctes (après identifications) : ", [NPt]),
    classes_de_points(Points, Memes, Classes), length(Classes, NCl), format(S, "~d~n", [NCl]),
    format(S, "identifications (meme_point) : ~d ; appariements (arêtes vitales) : ~d ; exclusions (faits) : ~d ; prémisses : ~d ; contradictions : ~d~n",
           [NMe, NAp, NEx, NPr, NCo]),
    format(S, "~nétats (vide, fixe, inchange, ouvert = réduit et encore ouvert) ; atomes neufs = points avec au moins une exclusion~n", []),
    forall(member(Titre-Filtre, ['tous les points'-tous, 'variables distinctes'-classes, 'clés anglaises'-cle(en),
                                  'clés françaises'-cle(fr), 'en-tête anglais'-entete(en), 'en-tête français'-entete(fr)]),
           ( sous_ensemble(Filtre, Points, Classes, Ps), comptes(Ps, DomA, ExA, C), format(S, "  ~w : ~w~n", [Titre, C]) )),
    sous_ensemble(cle(en), Points, Classes, ClesEn),
    format(S, "~nclés anglaises à au moins deux sens nominaux (comparaison avec les simulations des § 4.3-4.4)~n", []),
    include({Points}/[P]>>( adaptateur_sens(Points, P, N), N >= 2 ), ClesEn, Amb),
    comptes(Amb, DomA, ExA, CA), format(S, "  ~w~n", [CA]),
    format(S, "~nexclusions par contrainte (genre) : ", []),
    findall(G, ( member(exclusion(_, _, C, _), Exclusions), genre(C, G) ), Gs), msort(Gs, Gs1), clumped(Gs1, GC),
    format(S, "~w~n", [GC]),
    findall(P, ( member(exclusion(P, _, C, _), Exclusions), genre_trad(C) ), Tr0), sort(Tr0, Tr),
    length(Tr, NTr),
    format(S, "points transférés ou réduits par C-trad : ~d~n~n", [NTr]),
    memberchk(evitees_par_indices-EvInd, Stats), memberchk(evitees_par_suspensions-EvSus, Stats),
    memberchk(contraintes_suspendues-CSus, Stats), memberchk(verbes_sans_sens_dans_K-SansSens, Stats),
    memberchk(libelles_absents-Absents, Stats), memberchk(parentheses_non_analysees-Par, Stats),
    format(S, "indices (statut indice, sans effet) : exclusions évitées (ce qu'ils retireraient en plus, compté comme axiomes)~n", []),
    resume_evitees(S, EvInd, Points, Memes),
    findall(Pa, ( member(e(_, _, Ps), EvInd), member(Pa, Ps) ), Pas0), msort(Pas0, Pas1), clumped(Pas1, ParPaire),
    format(S, "  exclusions évitées par paire citée (une exclusion peut en citer plusieurs) : ~w~n~n", [ParPaire]),
    length(Sus, NSus), length(CSus, NCSus),
    findall(Pt, member(suspension(Pt, _, _), Sus), Pts0), sort(Pts0, PtsSus), length(PtsSus, NPtsSus),
    findall(N, ( member(compatible(p(N, _, _), _, _), CSus) ), Ns0), sort(Ns0, NsSus), length(NsSus, NNsSus),
    format(S, "suspensions par changement d'état : contraintes non posées : ~d (~d notations) ; faits suspension/3 : ~d ; points : ~d~n",
           [NCSus, NNsSus, NSus, NPtsSus]),
    resume_evitees(S, EvSus, Points, Memes),
    findall(L-W, ( member(suspension(_, _, Vs), Sus), member(verbe_de_changement(_, L, W, _), Vs) ), VS0),
    msort(VS0, VS1), clumped(VS1, VSus),
    format(S, "  verbes à l'origine des suspensions (faits qui les citent) : ~w~n", [VSus]),
    length(SansSens, NSS), length(Absents, NAb), length(Par, NPar),
    format(S, "  verbes de libellés sans sens dans K (ne suspendent rien) : ~d : ~w~n", [NSS, SansSens]),
    format(S, "  libellés absents (notation, langue) : ~d ; textes entre parenthèses non analysés : ~d~n~n", [NAb, NPar]),
    forall(( member(K-Vl, Stats), \+ memberchk(K, [entetes, classifieurs, appuis, evitees_par_indices, evitees_par_suspensions,
                                                   suspensions, contraintes_suspendues, verbes_sans_sens_dans_K,
                                                   libelles_absents, parentheses_non_analysees]) ),
           format(S, "~w : ~w~n", [K, Vl])),
    format(S, "~nsortes : ", []),
    findall(N, sorte(N, _), Ns), length(Ns, NNs), format(S, "~d ; ", [NNs]),
    findall(A-B, paire_disjointe(A, B, _), Ret), length(Ret, NRet),
    findall(A-B, paire_indice(A, B, _), Ind), length(Ind, NInd),
    findall(A-B-R, paire_rejetee(A, B, R), Rej), length(Rej, NRej),
    format(S, "paires axiomes : ~d ; indices : ~d ; rejetées : ~d~n", [NRet, NInd, NRej]),
    version_table(VT), findall(F, ( paire_disjointe(_, _, F) ; paire_indice(_, _, F) ), Fs0), sort(Fs0, Fs),
    format(S, "version de la table : ~w ; fondement des paires : ~q~n", [VT, Fs]),
    format(S, "~n== Détail~n~n-- axiomes de disjonction (INV-S1 : aucun synset sous les deux)~n", []),
    forall(member(A-B, Ret), format(S, "  ~w / ~w~n", [A, B])),
    format(S, "~n-- indices (INV-S1 vérifié, sans effet)~n", []),
    forall(member(A-B, Ind), format(S, "  ~w / ~w~n", [A, B])),
    format(S, "~n-- suspensions par changement d'état (point, contrainte, verbes)~n", []),
    forall(member(suspension(Pt2, Co2, Vs2), Sus), format(S, "  ~q ~q ~q~n", [Pt2, Co2, Vs2])),
    format(S, "~n-- textes entre parenthèses non analysés (langue, texte)~n", []),
    forall(member(L2-T3, Par), format(S, "  ~w ~q~n", [L2, T3])),
    format(S, "~n-- exclusions évitées par les indices (point, valeur, paires)~n", []),
    forall(member(e(Pt3, V3, Ps3), EvInd), ( nom_de_valeur(V3, Nom3), format(S, "  ~q ~w ~w ~w~n", [Pt3, V3, Nom3, Ps3]) )),
    format(S, "~n-- exclusions évitées par les suspensions (point, valeur)~n", []),
    forall(member(e(Pt4, V4, _), EvSus), ( nom_de_valeur(V4, Nom4), format(S, "  ~q ~w ~w~n", [Pt4, V4, Nom4]) )),
    format(S, "~n-- paires rejetées (nombre de synsets sous les deux, un exemple)~n", []),
    forall(member(A-B-communs(K, E, W), Rej), format(S, "  ~w / ~w : ~d synsets sous les deux, ex. ~w (~w)~n", [A, B, K, E, W])),
    memberchk(entetes-Entetes, Stats), memberchk(classifieurs-Cls, Stats),
    format(S, "~n-- classifieurs appliqués (P, langue, libellé, têtes)~n", []),
    forall(member(P-L-T-Ts, Cls), format(S, "  ~w ~w « ~w » ~q~n", [P, L, T, Ts])),
    format(S, "~n-- en-têtes sans classement (P, langue, raison)~n", []),
    forall(( member(P-L-abstention(R), Entetes), iconclass:libelle(P, L, T2) ), format(S, "  ~w ~w « ~w » ~q~n", [P, L, T2, R])),
    format(S, "~n-- exclusions (point, valeur, contrainte genre, contraintes du même genre qui la retiraient seules)~n", []),
    memberchk(appuis-Appuis, Stats),
    findall(P-V0-G, ( member(exclusion(P, V0, C, _), Exclusions), genre(C, G) ), Xs0), sort(Xs0, Xs),
    findall((P-V0-G)-NA, ( member(appui(P, V0, Co, NA), Appuis), genre(Co, G) ), As0), sort(As0, As1),
    group_pairs_by_key(As1, Ag), list_to_assoc(Ag, AA),
    forall(member(P-V0-G, Xs),
           ( ( get_assoc(P-V0-G, AA, [NA|_]) -> true ; NA = 0 ),
             nom_de_valeur(V0, Nom), format(S, "  ~q ~w ~w ~w (~d)~n", [P, V0, Nom, G, NA]) )),
    findall(P-V0, ( member(appui(P, V0, cls(_), 1), Appuis), P = p(_, _, A), A \= cle(_) ), Fragiles0), sort(Fragiles0, Fragiles),
    length(Fragiles, NFr),
    format(S, "~nvaleurs d'en-tête retirées par une seule sœur (points, hors de toute preuve) : ~d~n", [NFr]),
    format(S, "~n-- contradictions~n", []),
    forall(member(contradiction(Comp, Cos, _), Contras), format(S, "  ~q ~q~n", [Comp, Cos])).

% les exclusions évitées : par couple (point, valeur), et sur les variables distinctes
resume_evitees(S, Evitees, Points, Memes) :-
    length(Evitees, N),
    findall(P, member(e(P, _, _), Evitees), Ps0), sort(Ps0, Ps), length(Ps, NP),
    classes_de_points(Points, Memes, Classes),
    include({Classes}/[e(P, _, _)]>>ord_memberchk(P, Classes), Evitees, EvC), length(EvC, NC),
    format(S, "  exclusions évitées : ~d (sur les variables distinctes : ~d) ; points touchés : ~d~n", [N, NC, NP]).

adaptateur_sens(Points, P, N) :-
    memberchk(point(P, _, L, _, Cat, W), Points),
    findall(X, adaptateur_historique:sens(L, Cat, W, X), Xs0), sort(Xs0, Xs), length(Xs, N).

nom_de_valeur(bot, bot) :- !.
nom_de_valeur(S, W/Lf) :- ( wordnet:s(S, 1, W, _, _, _) -> true ; W = '?' ), ( wordnet:lexfile(S, Lf) -> true ; Lf = '?' ).

genre(trad(_), trad).
genre(cls(_), cls).
genre(cat, cat).
genre(ac(_, [C|_]), G) :- ( C == sans_temoin -> G = sans_temoin ; genre(C, G0), atom_concat(ac_, G0, G) ).
genre_trad(C) :- genre(C, G), memberchk(G, [trad, ac_trad]).

list_to_assoc_dom(Ds, A) :- maplist([domaine(P, R, E), P-(R-E)]>>true, Ds, L), list_to_assoc(L, A).

% les variables distinctes : un représentant par classe de meme_point
classes_de_points(Points, Memes, Reps) :-
    maplist([point(P, _, _, _, _, _), P-P]>>true, Points, L), list_to_assoc(L, A0),
    foldl([meme_point(P1, P2, _), Am, An]>>put_assoc(P1, Am, P2, An), Memes, A0, A),
    findall(R, ( member(point(P, _, _, _, _, _), Points), get_assoc(P, A, R) ), Rs0), sort(Rs0, Reps).

sous_ensemble(tous, Points, _, Ps) :- findall(P, member(point(P, _, _, _, _, _), Points), Ps).
sous_ensemble(classes, _, Classes, Classes).
sous_ensemble(cle(L), Points, _, Ps) :- findall(P, member(point(P, _, L, cle(_), _, _), Points), Ps).
sous_ensemble(entete(L), Points, Classes, Ps) :-
    findall(P, ( member(point(P, _, L, A, _, _), Points), A \= cle(_), ord_memberchk(P, Classes) ), Ps).

comptes(Ps, DomA, ExA, comptes(points-N, fixes-NF, dont_fixes_par_exclusion-NFx, reduits_ouverts-NO, inchanges-NI,
                                vides-NV, atomes_neufs-NA)) :-
    length(Ps, N),
    findall(E-X, ( member(P, Ps), get_assoc(P, DomA, _-E), get_assoc(P, ExA, Cs), ( Cs == [] -> X = non ; X = oui ) ), EX),
    aggregate_all(count, member(fixe-_, EX), NF),
    aggregate_all(count, member(fixe-oui, EX), NFx),
    aggregate_all(count, member(ouvert-_, EX), NO),
    aggregate_all(count, member(inchange-_, EX), NI),
    aggregate_all(count, member(vide-_, EX), NV),
    aggregate_all(count, member(_-oui, EX), NA).
