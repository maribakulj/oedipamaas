/*  Calcule la ressource BASE/typage_libelles.pl (docs/ETAPE2_SENS_LIBELLES.md, § 4.8, § 6.2, § 9 point 5), hors ligne, sur les
    gabarits à en-tête hérité :
        swipl outils/typage/calculer_typage.pl BASE [--config=FICHIER] [--attestation=FICHIER] [--coordination-classes]
    BASE doit contenir iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl et definitions_index.pl. K est le K
    historique de la base (WordNet et WOLF, adaptateur_historique, sans option).
    Écrit BASE/typage_libelles.pl, son rapport BASE/typage_libelles.rapport.txt et BASE/typage_libelles.code.empreinte (le code
    chargé, la table des sortes, la configuration et les fichiers de la base lus). Les comptes vont aussi sur la sortie d'erreur.
    Écrit aussi BASE/typage_parentheses.pl : les analyses (UDPipe 1) des textes de parenthèses des libellés lus, que
    libelles_lus n'analyse pas ; parenthese(Notation, Langue, Rang, Marque, Texte, Phrases), les ancres mR_K_S_I des points.
    Ce fichier entre dans l'empreinte de la ressource (§ 4.7) : version_typage (parentheses-H) et, parmi les entrées, dans
    typage_libelles.code.empreinte : modifié, il périme la ressource.
    --config       la configuration (défaut : oedipamaas/typage/config_defaut.pl)
    --attestation  provenance_lexicale.pl de outils/k/attester_accord.pl (étape 3) : les liens français validés indépendamment
                   sont cités atteste(Regle, Temoins). Sans l'option (le défaut), aucun lien français n'est attesté.
    --coordination-classes  l'option de la coordination des classes (socle/coordination_classes.pl), désactivée par défaut : à donner si, et
                   seulement si, BASE/definitions_index.pl a été construit avec elle (son empreinte le dit : sinon la commande s'arrête).
    Toute autre option est une erreur. Aucun repli : une entrée absente ou mal formée arrête la commande.  */
:- encoding(utf8).
:- initialization(main, main).
% les lectures du § 4.8 retiennent plus que la limite par défaut (1 Go) : le calcul d'empreinte qui les suit débordait
:- set_prolog_flag(stack_limit, 4_294_967_296).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas', R), asserta(user:file_search_path(moteur, R)).
:- use_module(moteur(socle/oedipamaas), []).
:- use_module(moteur(socle/empreinte_code)).
:- use_module(moteur(socle/coordination_classes), []).
:- use_module(moteur(socle/definitions), []).
:- use_module(moteur(socle/udpipe), []).
:- use_module(moteur(k/sortes)).
:- use_module(moteur(k/adaptateur_historique), []).
:- use_module(moteur(typage/k_sans_casse), []).
:- use_module(moteur(typage/contraintes)).
:- use_module(moteur(typage/adaptateur_iconclass)).
:- use_module(moteur(typage/ressource)).
:- use_module(library(main)).
:- use_module(library(option)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(filesex)).

main(Argv) :-
    argv_options(Argv, Positionnels, Opts),
    (   Positionnels = [Base0],
        forall(member(O, Opts), ( O =.. [Cle, _], memberchk(Cle, [config, attestation, coordination_classes]) ))
    ->  true
    ;   throw(error(domain_error(arguments, Argv),
                    context(main/1, 'usage : calculer_typage.pl BASE [--config=FICHIER] [--attestation=FICHIER] [--coordination-classes]')))
    ),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    option(coordination_classes(Coordination), Opts, false), must_be(boolean, Coordination),
    ( Coordination == true -> coordination_classes:activer_coordination_classes ; true ),
    controler_coordination_du_produit(Base, definitions_index),
    racine_du_depot(Racine),
    directory_file_path(Racine, 'oedipamaas/typage/config_defaut.pl', Defaut),
    option(config(Config0), Opts, Defaut),
    absolute_file_name(Config0, ConfigF, [access(read)]),
    adaptateur_historique:options_actives(Os),
    ( Os == [] -> true ; throw(error(domain_error(adaptateur_sans_option, Os), context(main/1, 'OEDIPAMAAS_ADAPTATEUR_OPTIONS'))) ),
    get_time(T0),
    charger_base(Base),
    lire_config(ConfigF, Config0b),
    (   option(attestation(Att0), Opts)
    ->  absolute_file_name(Att0, AttF, [access(read)]),
        lire_attestation(AttF, Att), Config = Config0b.put(attestation, Att), AttFs = [AttF]
    ;   Config = Config0b, AttF = aucune, AttFs = []
    ),
    charger_table_wordnet([fondement_paire(Config.paires)]),
    fichier_table_wordnet(TableF),
    % les fichiers lus qui ne sont pas des sources chargées : table, configuration, attestation, analyseur des parenthèses
    fichiers_de_l_analyseur(Analyseur),
    append([[TableF, ConfigF], AttFs, Analyseur], Lus),
    extras(Racine, Lus, Extras),
    empreintes(Base, Racine, TableF, Extras, Empreintes),
    calculer_typage(Config, Empreintes, Ressource0, Stats),
    directory_file_path(Base, 'typage_parentheses.pl', SortieP),
    ecrire_parentheses(SortieP, Stats),
    sha256_fichier(SortieP, HP),
    avec_empreinte(parentheses-HP, Ressource0, Ressource),
    directory_file_path(Base, 'typage_libelles.pl', Sortie),
    ecrire_ressource(Sortie, Ressource),
    directory_file_path(Base, 'typage_libelles.rapport.txt', Rapport),
    ecrire_rapport(Rapport, Base, ConfigF, AttF, Config, Ressource, Stats),
    ecrire_empreinte_de_la_ressource(Base, Racine, Extras, ['typage_parentheses.pl'-HP]),
    get_time(T1), Dt is T1 - T0,
    format(user_error, "typage_libelles : écrit en ~1f s : ~w (rapport : ~w)~n", [Dt, Sortie, Rapport]),
    setup_call_cleanup(open(Rapport, read, S, [encoding(utf8)]), copier_resume(S), close(S)).

avec_empreinte(E, ressource(v(V, empreintes(Es0), B), Ps, Di, Ex, Ds, Ms, As, Ts, Prs, Cs, Sus),
               ressource(v(V, empreintes(Es), B), Ps, Di, Ex, Ds, Ms, As, Ts, Prs, Cs, Sus)) :-
    append(Es0, [E], Es).

% comme ecrire_empreinte_du_programme/4, avec en plus les fichiers de la base que la commande écrit et dont la ressource dépend
% (ils ne sont pas chargés : source_file/1 ne les voit pas)
ecrire_empreinte_de_la_ressource(Base, Racine, Extras, Autres) :-
    fichiers_du_code(Racine, Extras, Fichiers),
    entrees_de_base(Base, Entrees0),
    exclude({Autres}/[N-_]>>( N == 'typage_libelles.pl' ; memberchk(N-_, Autres) ), Entrees0, Entrees1),
    append(Entrees1, Autres, Entrees2), sort(Entrees2, Entrees),
    ecrire_empreinte_produit(Base, typage_libelles, Racine, Fichiers, Entrees, []),
    length(Fichiers, NF), length(Entrees, NE),
    directory_file_path(Base, 'typage_libelles.pl', Src), sha256_fichier(Src, Sha),
    format(user_error, "empreinte du code de typage_libelles : ~d fichiers, ~d entrées de la base ; produit ~w~n", [NF, NE, Sha]).

% le binaire et les modèles d'UDPipe 1 (analyse des parenthèses), pour l'empreinte ; leur absence arrête la commande
fichiers_de_l_analyseur([B|Modeles]) :-
    udpipe:binaire(B),
    findall(M, ( member(L, [en, fr]), udpipe:chemin_modele(L, M) ), Modeles).

ecrire_parentheses(Fichier, Stats) :-
    memberchk(parentheses_analysees-Faits, Stats),
    current_prolog_flag(pid, Pid), format(atom(Tmp), "~w.~w.tmp", [Fichier, Pid]),
    setup_call_cleanup(
        open(Tmp, write, S, [encoding(utf8)]),
        ( format(S, ":- module(typage_parentheses, [parenthese/6]).~n:- encoding(utf8).~n:- dynamic parenthese/6.~n", []),
          forall(member(F, Faits), format(S, "~q.~n", [F])) ),
        close(S)),
    rename_file(Tmp, Fichier).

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

ecrire_rapport(Fichier, Base, ConfigF, AttF, Config,
               ressource(V, Points, _, Exclusions, Domaines, Memes, Apps, _, Prem, Contras, Sus), Stats) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       rapport(S, Base, ConfigF, AttF, Config, V, Points, Exclusions, Domaines, Memes, Apps, Prem, Contras, Sus,
                               Stats),
                       close(S)).

rapport(S, Base, ConfigF, AttF, Config, V, Points, Exclusions, Domaines, Memes, Apps, Prem, Contras, Sus, Stats) :-
    format(S, "Typage des mots des libellés (docs/ETAPE2_SENS_LIBELLES.md)~nBase : ~w~nConfiguration : ~w~nVersion : ~q~n",
           [Base, ConfigF, V]),
    (   Config.attestation = att(Regle, AssocAtt)
    ->  assoc_to_keys(AssocAtt, KsAtt), length(KsAtt, NAtt),
        format(S, "Attestation : ~w (règle ~w ; ~d assertions validées indépendamment)~n~n", [AttF, Regle, NAtt])
    ;   format(S, "Attestation : aucune (les liens français sont des hypothèses)~n~n", [])
    ),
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
    resume_liens(S, Points, Exclusions, Prem),
    memberchk(evitees_par_indices-EvInd, Stats), memberchk(evitees_par_suspensions-EvSus, Stats),
    memberchk(contraintes_suspendues-CSus, Stats), memberchk(verbes_sans_sens_dans_K-SansSens, Stats),
    memberchk(libelles_absents-Absents, Stats), memberchk(suspensions_par_referent-ParRef, Stats),
    memberchk(parentheses_analysees-Par, Stats), memberchk(marques_sans_texte-SansTexte, Stats),
    format(S, "indices (statut indice, sans effet) : C-cls et C-sœurs n'excluent rien ; ce qu'ils retireraient, les indices comptés comme des axiomes~n", []),
    resume_evitees(S, EvInd, Points, Memes),
    findall(Pa, ( member(e(_, _, Ps), EvInd), member(Pa, Ps) ), Pas0), msort(Pas0, Pas1), clumped(Pas1, ParPaire),
    format(S, "  exclusions évitées par paire citée (une exclusion peut en citer plusieurs) : ~w~n~n", [ParPaire]),
    length(Sus, NSus), length(CSus, NCSus),
    findall(Pt, member(suspension(Pt, _, _), Sus), Pts0), sort(Pts0, PtsSus), length(PtsSus, NPtsSus),
    findall(N, ( member(compatible(p(N, _, _), _, _), CSus) ), Ns0), sort(Ns0, NsSus), length(NsSus, NNsSus),
    length(ParRef, NParRef),
    format(S, "suspensions par changement d'état : contraintes non posées : ~d (~d notations, dont ~d par référent) ; faits suspension/3 : ~d ; points : ~d~n",
           [NCSus, NNsSus, NParRef, NSus, NPtsSus]),
    resume_evitees(S, EvSus, Points, Memes),
    findall(L-W, ( member(suspension(_, _, Vs), Sus), member(verbe_de_changement(_, L, W, _), Vs) ), VS0),
    msort(VS0, VS1), clumped(VS1, VSus),
    format(S, "  verbes à l'origine des suspensions (faits qui les citent) : ~w~n", [VSus]),
    length(SansSens, NSS), length(Absents, NAb),
    format(S, "  verbes de libellés sans sens dans K (ne suspendent rien) : ~d : ~w~n", [NSS, SansSens]),
    format(S, "  libellés absents (notation, langue) : ~d~n~n", [NAb]),
    length(Par, NPar), findall(T, member(parenthese(_, _, _, _, T, _), Par), Ts0), sort(Ts0, Ts), length(Ts, NT),
    format(S, "parenthèses analysées (UDPipe 1) : ~d (textes distincts : ~d) ; marques sans texte, non lues : ~w~n~n",
           [NPar, NT, SansTexte]),
    forall(( member(K-Vl, Stats), \+ memberchk(K, [entetes, classifieurs, appuis, evitees_par_indices, evitees_par_suspensions,
                                                   suspensions, contraintes_suspendues, verbes_sans_sens_dans_K,
                                                   libelles_absents, contraintes_de_classement, parentheses_analysees,
                                                   suspensions_par_referent, marques_sans_texte]) ),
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
    format(S, "~n-- textes entre parenthèses analysés (langue, texte)~n", []),
    findall(L2-T3, member(parenthese(_, L2, _, _, T3, _), Par), LT0), sort(LT0, LT),
    forall(member(L2-T3, LT), format(S, "  ~w ~q~n", [L2, T3])),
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

% les liens cités par les exclusions de C-trad (les faits sens(Langue, Mot, Synset), § 4.7), leurs statuts ; les retraits de ⊥ du
% côté français ; les exclusions dont toutes les prémisses sont certaines
resume_liens(S, Points, Exclusions, Prem) :-
    maplist([premisse(K, F), K-F]>>true, Prem, PL), list_to_assoc(PL, Fonds),
    findall(Cles, ( member(exclusion(_, _, C, Cles), Exclusions), genre_trad(C) ), Trads), length(Trads, NT),
    findall(x, ( member(Cles, Trads), tous_liens(Cles, Fonds) ), Oui), length(Oui, NOui),
    findall(x, ( member(Cles, Trads), \+ un_lien(Cles) ), Sans), length(Sans, NSans),
    format(S, "exclusions de C-trad (trad et ac_trad) : ~d ; dont tous les liens cités sont attestés : ~d ; sans lien cité : ~d~n",
           [NT, NOui, NSans]),
    findall(x, ( member(exclusion(_, _, _, Cles), Exclusions), forall(member(K, Cles), certaine(K, Fonds)) ), Certaines),
    length(Certaines, NCert),
    format(S, "exclusions dont toutes les prémisses sont certaines : ~d~n", [NCert]),
    findall(sens(L, W, Sy), ( member(exclusion(_, _, _, Cles), Exclusions), member(sens(L, W, Sy), Cles) ), Ls0), sort(Ls0, Ls),
    findall(L-St, ( member(sens(L, W, Sy), Ls), get_assoc(sens(L, W, Sy), Fonds, F), statut_de_lien(F, St) ), LS0),
    msort(LS0, LS1), clumped(LS1, LS),
    format(S, "liens distincts cités, par langue et statut : ~w~n", [LS]),
    findall(P, ( member(exclusion(P, bot, _, _), Exclusions), P = p(_, fr, _) ), Bs), sort(Bs, BsU), length(BsU, NB),
    findall(P, ( member(point(P, _, fr, _, _, _), Points) ), Fr), length(Fr, NFr),
    format(S, "retraits de ⊥ côté français : ~d points (sur ~d points français)~n~n", [NB, NFr]).

% une clé sens/3 (un lien) ; les clés sens/4 sont des faits d'inventaire
tous_liens(Cles, Fonds) :-
    un_lien(Cles), forall(member(sens(L, W, S), Cles), ( get_assoc(sens(L, W, S), Fonds, F), F \= hypothese(_, _, _) )).
un_lien(Cles) :- memberchk(sens(_, _, _), Cles).
certaine(K, Fonds) :- get_assoc(K, Fonds, F), F \= hypothese(_, _, _).
statut_de_lien(attestee(_), attestee).
statut_de_lien(atteste(_, _), atteste_par_accord).
statut_de_lien(hypothese(_, _, _), hypothese).

% les exclusions évitées : par couple (point, valeur), et sur les variables distinctes
resume_evitees(S, Evitees, Points, Memes) :-
    length(Evitees, N),
    findall(P, member(e(P, _, _), Evitees), Ps0), sort(Ps0, Ps), length(Ps, NP),
    classes_de_points(Points, Memes, Classes),
    include({Classes}/[e(P, _, _)]>>ord_memberchk(P, Classes), Evitees, EvC), length(EvC, NC),
    format(S, "  exclusions évitées : ~d (sur les variables distinctes : ~d) ; points touchés : ~d~n", [N, NC, NP]).

adaptateur_sens(Points, P, N) :-
    memberchk(point(P, _, L, _, Cat, W), Points),
    findall(X, typage_k_sans_casse:sens(L, Cat, W, X), Xs0), sort(Xs0, Xs), length(Xs, N).

nom_de_valeur(bot, bot) :- !.
nom_de_valeur(S, W/Lf) :- ( wordnet:s(S, 1, W, _, _, _) -> true ; W = '?' ), ( wordnet:lexfile(S, Lf) -> true ; Lf = '?' ).

genre(trad(_), trad).
genre(cls(_), cls).
genre(cat, cat).
genre(ac(_, [C|_]), G) :- ( C == sans_temoin -> G = sans_temoin ; genre(C, G0), atom_concat(ac_, G0, G) ).
% des contraintes différentes selon les lectures (§ 4.8) : lectures_ puis les genres
genre(lectures(Cs), G) :- maplist(genre, Cs, Gs0), sort(Gs0, Gs), atomic_list_concat([lectures|Gs], '_', G).
genre_trad(lectures(Cs)) :- !, once(( member(C, Cs), genre_trad(C) )).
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
