/*  La construction de l'index des rangs de sens (docs/POLITIQUE_PREFERENCE.md, §§ 7.3 et 7.7), en Prolog, avec les lecteurs de K
    (oedipamaas/k/importer_dbnary.pl : les traductions fr -> en de DBnary ; oedipamaas/k/importer_wordnet.pl : les lemmes de WordNet 3.0 et
    ses numéros de sens ; flux.pl : la lecture en flux, avec l'empreinte des octets lus).

    L'index est fait des ressources SEULES, sur tout le vocabulaire qu'elles couvrent : il ne dépend d'aucun K. Il rend des faits
        rang_sens(Langue, Cat, Mot, Noeud, Rang, Base)
    Langue fr : Mot est la clé de recherche (cles.pl : la fonction de K) de l'étiquette de l'entrée française d'une traduction ; Noeud est
    un synset de WordNet 3.0 dont un lemme e est EXACTEMENT (casse comprise, « _ » lu comme une espace) la forme anglaise d'une traduction
    de Mot, de partie du discours Cat (n : noun et properNoun, v : verb, a : adjective, r : adverb) ; Rang est le plus petit numéro de sens
    WordNet (index.sense) d'un tel lemme dans ce synset ; Base vaut trad(E), E le lemme (le plus petit dans l'ordre standard à rang égal).
    Langue en : Mot est la clé de recherche du lemme (« _ » lu comme une espace : cle_de_l_entree/2 de K), Rang son numéro de sens
    dans le synset (la casse est ignorée : les clés de WordNet sont en minuscules) ; Base vaut lemme. Noeud suit la convention de K :
    PREFIXE * 100000000 + décalage (commun_k:noeud_wn/2), préfixe 1 nom, 2 verbe, 3 adjectif (et satellite), 4 adverbe.

    construire_index(+Cfg, +Base, +Options)       lit les ressources de Cfg, écrit BASE/rangs_sens.pl, son empreinte du code
                                                  (rangs_sens.code.empreinte) ; rend les comptes (Options : comptes(-C))
    calculer_rangs(+Lemmes, +Sens, +Traductions, -Rangs, -Comptes)   le calcul seul, sur des listes (les tests)
    ecrire_index(+Base, +Rangs, +Entete, +Params)  l'écriture seule
    lire_configuration(+Fichier, -Cfg)

    Pas de repli : une ressource absente, un fichier dont l'empreinte n'est pas celle qui est déclarée, un lemme de WordNet sans numéro de sens,
    un résultat vide arrêtent la construction (une erreur, code 1 du script).  */
:- module(rangs_construction, [ construire_index/3,
                                calculer_rangs/5,
                                ecrire_index/4,
                                lire_configuration/2,
                                definition_construite/1,
                                convention_construite/1,
                                parametres_de_construction/1
                              ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(pairs)).
:- use_module(library(filesex)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module('../../oedipamaas/k/importer_dbnary', [traductions_fr_en/4]).
:- use_module('../../oedipamaas/k/importer_wordnet', [lemmes_de_synsets/3, numeros_de_sens/2]).
:- use_module('../../oedipamaas/k/flux', [fichiers_lus/1, oublier_fichiers_lus/0, raz_comptes/0, comptes/1, violations_notees/1,
                                          erreur_lecture/3]).
:- use_module('../../oedipamaas/k/commun_k', [cfg_typee/4, id_wn/3, noeud_wn/2, erreur_config/2]).
:- use_module('../../oedipamaas/k/cles', [cle_de_l_entree/2]).
:- use_module('../../oedipamaas/socle/empreinte_code', [ecrire_empreinte_du_programme/4, empreinte_globale/2]).

% la définition de l'index que ce code écrit, et la convention de ses nœuds (docs/POLITIQUE_PREFERENCE.md, § 7.7 ; preference.pl lit les mêmes ;
% un test compare les deux déclarations)
definition_construite(1).
convention_construite(wn30_pos_offset).

% la correspondance des parties du discours de DBnary (lexinfo:partOfSpeech, sans son espace de noms) avec les catégories du noyau
pos_dbnary([n-[noun, properNoun], v-[verb], a-[adjective], r-[adverb]]).

% les paramètres de la construction, écrits dans l'en-tête et dans l'empreinte du code
parametres_de_construction([ casse(exacte),                                % fr : le lemme anglais d'une traduction est comparé tel quel (blancs de bord rognés)
                             correspondance_anglaise(minuscules),         % en : la clé de recherche (pliage de casse) du lemme
                             cle(cle_recherche),                          % la fonction de K : cles.pl
                             pos_dbnary(Pos),
                             rang(numero_de_sens_wordnet30),
                             minimum(plus_petit_numero_puis_lemme) ]) :- pos_dbnary(Pos).

% --- la configuration ------------------------------------------------------------------------------------------------------------

lire_configuration(Fichier, Cfg) :-
    must_be(atom, Fichier),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Cfg), close(S)),
    (   Cfg == [] -> erreur_config(configuration, vide(Fichier)) ; true ).
lire_termes(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = []
    ;   T = config(_, _) -> Ts = [T|R], lire_termes(S, R)
    ;   throw(error(domain_error(terme_de_configuration, T), _))
    ).

% --- la construction ---------------------------------------------------------------------------------------------------------------

construire_index(Cfg, Base, Options) :-
    must_be(list, Cfg), must_be(atom, Base), must_be(list, Options),
    (   exists_directory(Base) -> true ; existence_error(directory, Base) ),
    raz_comptes, oublier_fichiers_lus,
    directory_file_path(Base, 'rangs_sens.interm', Interm),
    (   exists_directory(Interm) -> delete_directory_and_contents(Interm) ; true ),
    make_directory(Interm),
    setup_call_cleanup(true, construire_(Cfg, Base, Interm, Options),
                       ignore(catch(delete_directory_and_contents(Interm), _, true))).

construire_(Cfg, Base, Interm, Options) :-
    get_time(T0),
    % --- WordNet : les lemmes (casse d'origine) et les numéros de sens
    cfg_typee(Cfg, wordnet_dossier, atom, DossierWn),
    cfg_typee(Cfg, wordnet_version, atom, VersionWn),
    cfg_typee(Cfg, wordnet_index_sense, atom, NomIndexSense),
    cfg_typee(Cfg, wordnet_fichiers, list, Fichiers),
    cfg_typee(Cfg, dbnary_dossier, atom, DossierDb),
    findall(lemme(Pos, O, M),
            ( member(f(Pos, Nom), Fichiers), directory_file_path(DossierWn, Nom, F),
              lemmes_de_synsets(Pos, F, Ls), member(lemme(O, M), Ls) ),
            Lemmes),
    directory_file_path(DossierWn, NomIndexSense, FIndex),
    numeros_de_sens(FIndex, Sens),
    get_time(T1), Dwn is T1 - T0,
    length(Lemmes, NL), length(Sens, NS),
    format(user_error, "WordNet : ~d lemmes, ~d numéros de sens (~1f s)~n", [NL, NS, Dwn]),
    % --- DBnary : les traductions vers l'anglais de toutes les entrées françaises
    retractall(trad_lue(_, _, _)),
    traductions_fr_en(Cfg, Interm, rangs_construction:recueillir, VersionDb),
    findall(trad(L, C, F), trad_lue(L, C, F), Ts0), retractall(trad_lue(_, _, _)), sort(Ts0, Traductions),
    get_time(T2), Ddb is T2 - T1,
    length(Traductions, NT),
    format(user_error, "DBnary : ~d traductions distinctes (~1f s)~n", [NT, Ddb]),
    % --- les ressources lues : leurs empreintes sont celles qui sont déclarées (et celles du manifeste des ressources, s'il est donné)
    fichiers_lus(Lus),
    controler_empreintes(Cfg, Lus),
    ressources_lues(DossierWn, VersionWn, DossierDb, VersionDb, Lus, Ressources),
    % --- le calcul
    calculer_rangs(Lemmes, Sens, Traductions, Rangs, Comptes),
    get_time(T3), Dcalc is T3 - T2,
    length(Rangs, NR),
    format(user_error, "rangs : ~d faits (~1f s)~n  ~w~n", [NR, Dcalc, Comptes]),
    % --- l'écriture
    parametres_de_construction(Params),
    couverture(Rangs, Couv),
    findall(ressource(N, V, Sh), member(ressource(N, V, Sh, _), Ressources), RsEmp),
    ecrire_index(Base, Rangs, entete(Params, Ressources, Couv), [definition(1), parametres(Params)|RsEmp]),
    get_time(T4), D is T4 - T0,
    format(user_error, "index écrit : ~w/rangs_sens.pl (~1f s)~n", [Base, D]),
    (   option(comptes(Cs), Options) -> Cs = [rangs-NR, traductions-NT, lemmes-NL, couverture-Couv, duree_s-D|Comptes] ; true ).

:- dynamic trad_lue/3.
recueillir(Lab, Cat, _DbCat, Forme) :- assertz(trad_lue(Lab, Cat, Forme)).

% les empreintes lues sont celles qui sont déclarées (config(empreinte_declaree, d(Chemin, Sha256))), toutes, sans reste dans un sens
% ni dans l'autre ; et, pour un manifeste de ressources donné (config(manifeste_ressources, Fichier) : MANIFESTE.json), celles du manifeste
controler_empreintes(Cfg, Lus) :-
    findall(P-S, member(config(empreinte_declaree, d(P, S)), Cfg), Decl),
    (   Decl == [] -> erreur_config(empreinte_declaree, aucune_empreinte_declaree) ; true ),
    forall(member(fichier_lu(Nom, Sha, _), Lus),
           (   memberchk(Nom-Decl0, Decl)
           ->  (   atom_string(Decl0, S0), atom_string(Sha, S1), S0 == S1 -> true
               ;   erreur_lecture('INV-R2', Nom, empreinte_differente_de_la_declaree(Sha, Decl0)) )
           ;   erreur_lecture('INV-R2', Nom, empreinte_non_declaree(Sha))
           )),
    forall(member(P-_, Decl),
           (   memberchk(fichier_lu(P, _, _), Lus) -> true ; erreur_lecture('INV-R2', P, declaree_mais_non_lue) )),
    forall(member(config(manifeste_ressources, M), Cfg), controler_manifeste(M, Lus)).

controler_manifeste(M, Lus) :-
    setup_call_cleanup(open(M, read, S, [encoding(utf8)]), json_read_dict(S, D), close(S)),
    file_directory_name(M, Dir),
    forall(( member(fichier_lu(Nom, Sha, _), Lus), file_directory_name(Nom, Dir) ),
           (   file_base_name(Nom, B), atom_string(Cle, B),
               (   get_dict(fichiers, D, Fs), get_dict(Cle, Fs, E), get_dict(sha256, E, Sh)
               ->  (   atom_string(Sha, S0), atom_string(Sh, S1), S0 == S1 -> true
                   ;   erreur_lecture('INV-R2', Nom, empreinte_differente_du_manifeste(Sha, Sh)) )
               ;   erreur_lecture('INV-R2', Nom, absent_du_manifeste(M))
               ) )).

% les ressources lues, pour l'en-tête : un sha256 par ressource (celui de ses fichiers, nommés, triés)
ressources_lues(DossierWn, VersionWn, DossierDb, VersionDb, Lus, [ressource(wordnet30, VersionWn, ShaWn, FsWn),
                                                                  ressource(dbnary_fr, VersionDb, ShaDb, FsDb)]) :-
    fichiers_de(DossierWn, Lus, FsWn), fichiers_de(DossierDb, Lus, FsDb),
    (   FsWn \== [], FsDb \== [] -> true ; erreur_config(ressources, ressource_sans_fichier_lu) ),
    sha_de_la_ressource(FsWn, ShaWn), sha_de_la_ressource(FsDb, ShaDb).
fichiers_de(Dossier, Lus, Fs) :-
    findall(B-Sha, ( member(fichier_lu(Nom, Sha0, _), Lus), file_directory_name(Nom, Dossier), file_base_name(Nom, B0),
                     atom_string(B, B0), atom_string(Sha, Sha0) ),
            Fs0),
    sort(Fs0, Fs1), maplist([B-S, fichier(B, S)]>>true, Fs1, Fs).
sha_de_la_ressource(Fs, Sha) :-
    findall(B-S, member(fichier(B, S), Fs), Ps), empreinte_globale(Ps, Sha0), atom_string(Sha, Sha0).

% --- le calcul ----------------------------------------------------------------------------------------------------------------------
%
%  Lemmes        [lemme(Pos, Offset, Mot)]            les lemmes de chaque synset (Pos : n, v, a, r), tels que lus
%  Sens          [sens(Lemme, SsType, Offset, Numero, Annotations)]   index.sense
%  Traductions   [trad(Etiquette, PosDbnary, Forme)]  une traduction vers l'anglais d'une entrée française (PosDbnary : noun, verb…)
%  Rangs         [rang_sens(Langue, Cat, Mot, Noeud, Rang, Base)], triés, sans doublon
%  Comptes       [Nom-Valeur] : ce que le calcul a lu, retenu et écarté (rapportés, jamais silencieux)

:- dynamic sens_num/4, wn_exact/4, en_brut/4.

calculer_rangs(Lemmes, Sens, Traductions, Rangs, Comptes) :-
    must_be(list, Lemmes), must_be(list, Sens), must_be(list, Traductions),
    nettoyer,
    setup_call_cleanup(true, calculer_(Lemmes, Sens, Traductions, Rangs, Comptes), nettoyer).

nettoyer :- retractall(sens_num(_, _, _, _)), retractall(wn_exact(_, _, _, _)), retractall(en_brut(_, _, _, _)).

calculer_(Lemmes, Sens, Traductions, Rangs, Comptes) :-
    % les numéros de sens, par (lemme en minuscules, préfixe, décalage)
    forall(member(sens(L, T, O, N, _), Sens),
           (   prefixe_de_type(T, P),
               (   sens_num(L, P, O, N0) -> ( N0 == N -> true ; throw(error(index_sense_incoherent(L, P, O, N0, N), _)) )
               ;   assertz(sens_num(L, P, O, N))
               ) )),
    % les entrées de WordNet : l'exacte (casse, espaces) et la clé de recherche
    forall(member(lemme(Pos, O, M), Lemmes),
           (   prefixe_de_pos(Pos, P), downcase_atom(M, Bas),
               (   sens_num(Bas, P, O, N) -> true ; throw(error(wordnet_lemme_sans_numero_de_sens(M, Pos, O), _)) ),
               noeud_de(Pos, O, Noeud),
               atomic_list_concat(Parts, '_', M), atomic_list_concat(Parts, ' ', Exact),
               assertz(wn_exact(Exact, Pos, Noeud, N)),
               cle_de_l_entree(entree(wordnet30, '3.0', M, M, prov, [lex_id-0]), Cle),
               assertz(en_brut(Pos, Cle, Noeud, N)) )),
    % anglais : le plus petit numéro de sens du lemme (sous une même clé) dans le synset
    findall(x(Pos, Cle, Noeud, N), en_brut(Pos, Cle, Noeud, N), En0), msort(En0, En1),
    groupes_en(En1, RangsEn0),
    findall(rang_sens(en, Pos, Cle, Noeud, N, lemme), member(x(Pos, Cle, Noeud, N), RangsEn0), RangsEn),
    % français : le plus petit numéro de sens d'un lemme anglais qui traduit le mot
    pos_dbnary(Corr),
    findall(x(Cat, Cle, Noeud, N, E),
            ( member(trad(Lab, Lex, E0), Traductions), rogner_blancs(E0, E), member(Cat-Lexs, Corr), memberchk(Lex, Lexs),
              cle_de_l_entree(entree(dbnary_fr, v, Lab, Lab, prov, [categorie-Lex]), Cle),
              wn_exact(E, Cat, Noeud, N) ),
            Fr0),
    msort(Fr0, Fr1),
    groupes_fr(Fr1, Fr2),
    findall(rang_sens(fr, Cat, Cle, Noeud, N, trad(E)), member(x(Cat, Cle, Noeud, N, E), Fr2), RangsFr),
    append(RangsFr, RangsEn, Rs0), sort(Rs0, Rangs),
    (   Rangs == [] -> throw(error(existence_error(rangs, calcul), context(calculer_rangs/5, 'aucun rang calculé : un ensemble attendu vide'))) ; true ),
    % les comptes
    length(Lemmes, NLemmes), length(Sens, NSens), length(Traductions, NTrads),
    findall(x, ( member(trad(_, Lex, _), Traductions), pos_connue(Corr, Lex) ), Dans), length(Dans, NDans),
    findall(Lab-Lex-E, ( member(trad(Lab, Lex, E0), Traductions), rogner_blancs(E0, E), pos_connue(Corr, Lex), \+ ( member(Cat-Ls, Corr), memberchk(Lex, Ls), wn_exact(E, Cat, _, _) ) ), Sans),
    length(Sans, NSans), length(RangsFr, NFr), length(RangsEn, NEn),
    Comptes = [wordnet_lemmes-NLemmes, wordnet_numeros_de_sens-NSens, traductions-NTrads, traductions_dans_les_categories-NDans,
               traductions_sans_lemme_wordnet_exact-NSans, rangs_fr-NFr, rangs_en-NEn].

pos_connue(Corr, Lex) :- member(_-Ls, Corr), memberchk(Lex, Ls), !.

% les blancs de bord d'une forme de traduction sont rognés avant l'appariement aux lemmes de WordNet (les lemmes n'en portent pas) :
% tout caractère que code_type(C, space) reconnaît, c'est-à-dire la propriété Unicode White_Space (dont l'espace insécable U+00A0, U+2000
% à U+200A, U+202F, U+3000), indépendamment de la locale. Les blancs intérieurs sont gardés ; U+200B et U+FEFF, qui ne sont pas des blancs
% Unicode, ne sont pas rognés. Une forme de blancs seuls devient '' (le texte vide) : elle n'apparie aucun lemme, comme avant. Le type
% (atome ou chaîne) est gardé.
rogner_blancs(E0, E) :-
    (   atom(E0) -> atom_codes(E0, Cs0), rogner_codes(Cs0, Cs), atom_codes(E, Cs)
    ;   string(E0) -> string_codes(E0, Cs0), rogner_codes(Cs0, Cs), string_codes(E, Cs)
    ;   type_error(text, E0)
    ).
rogner_codes(Cs0, Cs) :-
    drop_blancs(Cs0, Cs1), reverse(Cs1, R1), drop_blancs(R1, R2), reverse(R2, Cs).
drop_blancs([C|Cs], R) :- code_type(C, space), !, drop_blancs(Cs, R).
drop_blancs(Cs, Cs).

% le premier x/4 de chaque groupe (Pos, Cle, Noeud) d'une liste triée (le plus petit numéro de sens)
groupes_en([], []).
groupes_en([X|Xs], [X|Ps]) :- X = x(Pos, Cle, Noeud, _), sauter(Xs, Pos, Cle, Noeud, Reste), groupes_en(Reste, Ps).
sauter([x(Pos, Cle, Noeud, _)|Xs], Pos, Cle, Noeud, R) :- !, sauter(Xs, Pos, Cle, Noeud, R).
sauter(Xs, _, _, _, Xs).

% le premier x/5 de chaque groupe (Cat, Cle, Noeud) d'une liste triée (le plus petit numéro, puis le plus petit lemme)
groupes_fr([], []).
groupes_fr([X|Xs], [X|Ps]) :- X = x(Cat, Cle, Noeud, _, _), sauter_fr(Xs, Cat, Cle, Noeud, Reste), groupes_fr(Reste, Ps).
sauter_fr([x(Cat, Cle, Noeud, _, _)|Xs], Cat, Cle, Noeud, R) :- !, sauter_fr(Xs, Cat, Cle, Noeud, R).
sauter_fr(Xs, _, _, _, Xs).

% la convention des nœuds de K : commun_k:noeud_wn/2 (préfixe 1, 2, 3, 4 devant le décalage à huit chiffres)
noeud_de(Pos, Offset, Noeud) :-
    format(atom(O8), '~|~`0t~d~8+', [Offset]), id_wn(O8, Pos, Id),
    (   noeud_wn(Id, Noeud) -> true ; throw(error(noeud_non_construit(Pos, Offset), _)) ).
prefixe_de_pos(n, 1). prefixe_de_pos(v, 2). prefixe_de_pos(a, 3). prefixe_de_pos(r, 4).
prefixe_de_type(1, 1). prefixe_de_type(2, 2). prefixe_de_type(3, 3). prefixe_de_type(4, 4). prefixe_de_type(5, 3).

% la couverture : le nombre de faits par langue et par catégorie
couverture(Rangs, Couv) :-
    findall(L-C, member(rang_sens(L, C, _, _, _, _), Rangs), Ps0), msort(Ps0, Ps), clumped(Ps, Cl),
    findall(couverture(L, C, N), member((L-C)-N, Cl), Couv).

% --- l'écriture -----------------------------------------------------------------------------------------------------------------------

%!  ecrire_index(+Base, +Rangs, +Entete, +ParamsEmpreinte)
%   Entete : entete(Parametres, Ressources, Couverture). BASE/rangs_sens.pl (écrit sous un nom temporaire puis renommé), son empreinte du
%   code (rangs_sens.code.empreinte : ecrire_empreinte_du_programme/4). Les dérivés d'un index précédent sont d'abord supprimés.
ecrire_index(Base, Rangs, entete(Params, Ressources, Couv), ParamsEmpreinte) :-
    must_be(atom, Base), must_be(list, Rangs), must_be(list, ParamsEmpreinte),
    (   Rangs == [] -> domain_error(rangs_non_vides, []) ; true ),
    definition_construite(Def), convention_construite(Conv),
    forall(member(Ext, ['.pl', '.code.empreinte', '.qlf', '.qlf.empreinte']),
           ( atom_concat(rangs_sens, Ext, N), directory_file_path(Base, N, F), supprimer_si_present(F) )),
    directory_file_path(Base, 'rangs_sens.pl', Pl),
    current_prolog_flag(pid, Pid), format(atom(Tmp), "~w.~w.tmp", [Pl, Pid]),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]),
                       ( format(S, ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).~n:- encoding(utf8).~n", []),
                         format(S, "index_rangs(~q, ~q, ~q, ~q, ~q).~n",
                                [definition(Def), parametres(Params), ressources(Ressources), convention_noeuds(Conv), couverture(Couv)]),
                         forall(member(rang_sens(L, C, M, N, R, B), Rangs),
                                format(S, "rang_sens(~q, ~q, ~q, ~q, ~q, ~q).~n", [L, C, M, N, R, B])) ),
                       close(S)),
    rename_file(Tmp, Pl),
    ecrire_empreinte_du_programme(Base, rangs_sens, [], ParamsEmpreinte),
    % Le .qlf n'est PAS écrit ici : le moteur le produit, avec l'empreinte qui le lie à la source contrôlée, la première fois qu'il
    % charge l'index (preference.pl, charger_index/3) ; un .qlf sans cette empreinte n'est jamais servi.
    true.

supprimer_si_present(F) :- ( ( exists_file(F) ; read_link(F, _, _) ) -> delete_file(F) ; true ).
