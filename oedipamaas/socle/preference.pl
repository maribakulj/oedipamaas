/*  La politique de préférence entre preuves admissibles (docs/POLITIQUE_PREFERENCE.md, §§ 4, 5 et 7 ; NOYAU 0.4).

    Une politique est un ORDRE entre candidats de même coût L : elle ne rend qu'une clé, jamais une liste (§ 4.1). Elle ne
    crée ni ne retire aucun candidat, ne change pas L (la clé primaire, posée par le noyau) et n'entre pas dans la preuve.
    Le noyau l'appelle en un seul point : candidats_d_atome/5 (satisfaction.pl).

    politique(?Nom, ?Version, ?Donnees)     le registre : Nom, sa version (un entier), ses données (aucune | index(Produit))
    politique_connue(?Nom)
    preparer_politique(+Nom, +Base, -Description)
        prépare la politique pour le processus : charge et contrôle ses données (une fois), ou lève une erreur. Description :
        un dict, ce que la sortie affiche (versions.preference : politique, version, index). Sous `historique` (données :
        aucune), rien n'est lu ni contrôlé : l'absence d'index n'est pas une erreur (§ 7.1).
        Pour une politique à index : l'index doit exister (BASE/rangs_sens.pl), être celui que produit le code chargé
        (BASE/rangs_sens.code.empreinte, empreinte_code.pl), avoir la définition et la convention de nœuds du moteur ;
        sinon une erreur, jamais un repli sur `historique` : error(index_perime([rangs_sens-Raison], Texte), _) (la
        commande : code de sortie 2), sauf OEDIPAMAAS_INDEX_PERIME=accepter (la seule dérogation : l'index est servi, un
        avertissement est écrit sur la sortie d'erreur, et Description porte alors index.perime).
    cle_candidat(+Nom, +Contexte, +Candidat, -Cle)
        Contexte  ctx(LT, LQ) : les langues du texte et de la requête (extensible : un terme ctx(LT, LQ, …) est lu de même,
                  les champs inconnus sont ignorés) ;
        Candidat  candidat(Atome, Appui, Hyps, L) : l'atome instancié, l'appui (son lien, donc S0 et le chemin), ses
                  hypothèses triées, leur nombre ;
        Cle       un terme clos.
        Le contrat (§ 4.1) : totale et déterministe (exactement une solution), close, pure (aucun effet de bord ; elle
        n'appelle ni K, ni satisfaction, ni le graphe, ni le compteur du budget), sans retrait (une clé, jamais une liste),
        sans exception rattrapée. Le noyau en teste la totalité, le déterminisme et la clôture (satisfaction.pl).

    Les politiques sont déclarées ici : historique v1 (§ 7.1) et rang_traduction_cumule v1 (§ 7.2 à 7.6). Les prédicats
    politique/3 et cle_candidat/4 sont multifile et dynamiques : les tests enregistrent des politiques adverses (inverse,
    hache(Graine), constante : § 8.2, T3) sans jamais en déclarer dans le code de production.

    L'index des rangs (§ 7.7) : BASE/rangs_sens.pl, produit à part de la chaîne des requêtes (outils/preference/
    construire_rangs.pl). Il contient rang_sens(Langue, Cat, Mot, Noeud, Rang, Base) et l'en-tête index_rangs/5. Mot est
    une clé de recherche de K (cles.pl : la même fonction que celle de K) ; la recherche applique à W les mêmes clés que K
    (cles_du_lemme/2 : celles de connaissances_k:cles_du_mot/2) et retient le plus petit rang.  */
:- module(preference, [ politique/3,
                        politique_connue/1,
                        preparer_politique/3,
                        cle_candidat/4,
                        politique_de_l_index/1,
                        convention_noeuds/1,
                        definition_de_l_index/1,
                        texte_du_refus_rangs/3
                      ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(aggregate)).
:- use_module(library(readutil)).
:- use_module(library(yall)).
:- use_module(empreinte_code).
:- use_module('../k/cles', [cles_du_lemme/2]).

:- multifile politique/3, cle_candidat/4.
:- dynamic politique/3, cle_candidat/4.

% --- le registre -------------------------------------------------------------------------------------------------------------

politique(historique,             1, aucune).
politique(rang_traduction_cumule, 1, index(rangs_sens)).

politique_connue(Nom) :- politique(Nom, _, _), !.

% la définition de l'index que ce code lit, et la convention des nœuds (celle de K : le préfixe 1 nom, 2 verbe, 3 adjectif et
% satellite, 4 adverbe devant le décalage, commun_k:noeud_wn/2 ; adaptateur_historique, connaissances_k)
definition_de_l_index(1).
convention_noeuds(wn30_pos_offset).
politique_de_l_index(rang_traduction_cumule).

% --- les clés -----------------------------------------------------------------------------------------------------------------

% historique : la clé constante. Le noyau ne l'appelle jamais sous `historique` (il exécute le code historique tel quel) ; elle
% existe pour que l'interface soit totale sur le registre.
cle_candidat(historique, _, candidat(_, _, _, _), historique).

% rang_traduction_cumule, version 1 (§ 7.2). La clé du candidat d'un lien lexical : r(0, R) si l'index donne un rang au sens
% témoin S0 du mot W (langue du texte, catégorie de l'atome), r(1, 0) sinon (Q3 (a) : un sens sans rang vient après les sens
% rangés de même coût, et reste candidat). Un lien non lexical (cle, alias, egal) : r(0, 0), sans effet. Les témoins d'une
% couverture sont rangés comme ceux d'un chemin (Q8 (a)).
cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
    contexte_langues(Ctx, LT),
    index_prepare_ou_erreur(rang_traduction_cumule),
    (   lien_lexical(Lien, W, S0)
    ->  categorie_de_l_atome(Atome, Cat),
        (   rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
    ;   Cle = r(0, 0)
    ).

contexte_langues(Ctx, LT) :-
    (   compound(Ctx), compound_name_arguments(Ctx, ctx, [LT, _|_]) -> true
    ;   domain_error(contexte_de_preference, Ctx)
    ).

lien_lexical(couverture(W, S0, _), W, S0).
lien_lexical(chemin(W, [S0|_]), W, S0).

% la catégorie de l'atome : celle de satisfaction:categorie/3, qui ne peut être importée (le module ne dépend pas du noyau) ; un
% test compare les deux sur chaque forme d'atome
categorie_de_l_atome(type(_, _), n) :- !.
categorie_de_l_atome(genre(_), n) :- !.
categorie_de_l_atome(propriete(_, _), a) :- !.
categorie_de_l_atome(evenement(_, _), v) :- !.
categorie_de_l_atome(relation(_, _, _), r) :- !.
categorie_de_l_atome(Atome, _) :- domain_error(atome_lexical, Atome).

% le rang d'un sens témoin : le plus petit rang de l'index sous l'une des clés de W. Échoue : le sens n'a pas de rang.
rang_du_sens(LT, Cat, W, S0, R) :-
    must_be(atom, W),
    cles_du_lemme(W, Cles),
    aggregate_all(min(R0), ( member(Cle, Cles), rangs_sens:rang_sens(LT, Cat, Cle, S0, R0, _) ), R).

index_prepare_ou_erreur(Nom) :-
    (   index_pret(Nom, _) -> true
    ;   throw(error(politique_non_preparee(Nom), context(cle_candidat/4, 'preparer_politique/3 doit précéder l\'emploi d\'une politique à index')))
    ).

% --- la préparation -----------------------------------------------------------------------------------------------------------

:- dynamic index_pret/2.          % index_pret(Nom, Cle) : l'index de la politique Nom est chargé ; Cle : Fichier-Sha256

preparer_politique(Nom, Base, Description) :-
    must_be(atom, Nom), must_be(atom, Base),
    (   politique(Nom, Version, Donnees) -> true
    ;   throw(error(existence_error(politique_de_preference, Nom), context(preparer_politique/3, _)))
    ),
    atom_string(Nom, NomS),
    (   Donnees == aucune
    ->  Description = _{politique: NomS, version: Version, index: null}
    ;   Donnees = index(rangs_sens)
    ->  preparer_index_rangs(Nom, Base, Index),
        Description = _{politique: NomS, version: Version, index: Index}
    ;   domain_error(donnees_de_politique, Donnees)
    ).

preparer_index_rangs(Nom, Base, Index) :-
    directory_file_path(Base, 'rangs_sens.pl', Src),
    racine_du_depot(Racine),
    verdict_de_l_index(Base, Racine, Src, Verdict),
    (   Verdict == ok -> Marque = aucune
    ;   Verdict = perime(Raison)
    ->  Maillons = [rangs_sens-Raison],
        texte_du_refus_rangs(Base, Maillons, Texte),
        (   derogation_acceptee
        ->  maillons_en_chaine(Maillons, Chaine),
            format(string(Marque), "accepté malgré : ~w", [Chaine]),
            format(user_error, "avertissement : OEDIPAMAAS_INDEX_PERIME=accepter : ~s~n", [Texte])
        ;   throw(error(index_perime(Maillons, Texte), context(preparer_politique/3, Texte)))
        )
    ),
    (   Marque \== aucune, \+ exists_file(Src)
    ->  % la dérogation ne fait pas exister un index absent : rien à servir
        throw(error(existence_error(file, Src), context(preparer_politique/3, 'rangs_sens.pl de la base')))
    ;   true
    ),
    charger_index(Nom, Base, Src),
    description_de_l_index(Base, Src, Marque, Index).

% ok | perime(Raison) : l'index absent est un maillon périmé (absent_de_la_base), comme dans la chaîne
verdict_de_l_index(Base, Racine, Src, Verdict) :-
    (   \+ exists_file(Src) -> Verdict = perime(absent_de_la_base)
    ;   controler_produit(Base, Racine, rangs_sens, Verdict)
    ).

% OEDIPAMAAS_INDEX_PERIME : absente ou vide = refuser ; « accepter » = passer outre ; toute autre valeur est une erreur
derogation_acceptee :-
    getenv('OEDIPAMAAS_INDEX_PERIME', V), V \== '',
    (   V == accepter -> true
    ;   domain_error('OEDIPAMAAS_INDEX_PERIME : « accepter » (ou absente)', V)
    ).

% le texte d'un refus de l'index des rangs : les maillons (ici rangs_sens seul), la raison et la commande de reconstruction
texte_du_refus_rangs(Base, Maillons, Texte) :-
    must_be(list, Maillons),
    maillons_en_chaine(Maillons, Chaine),
    format(string(Texte),
           "l'index des rangs de sens de la base (~w) n'a pas été produit par le code chargé : ~w. Le reconstruire : swipl outils/preference/construire_rangs.pl ~w (docs/POLITIQUE_PREFERENCE.md, § 13 ; les ressources lexicales sont lues hors de la base ; quelques minutes). Pour une expérience seulement, OEDIPAMAAS_INDEX_PERIME=accepter la laisse servir ; la sortie le dit alors (versions.preference.index.perime). Aucun repli sur la politique historique.",
           [Base, Chaine, Base]).

% le chargement : le .qlf s'il existe et n'est pas plus ancien que le .pl, sinon le .pl. Un .qlf illisible est dit, jamais ignoré en
% silence : la source fait foi (elle est celle de l'empreinte).
charger_index(Nom, Base, Src) :-
    file_name_extension(Rac, pl, Src), file_name_extension(Rac, qlf, Qlf),
    sha256_fichier(Src, Sha), Cle = Src-Sha,
    (   index_pret(Nom, Cle0), Cle0 == Cle -> true
    ;   retractall(index_pret(Nom, _)),
        decharger_index,          % le module rangs_sens d'une autre base (ou d'un autre état du fichier) est remplacé, jamais mêlé
        (   exists_file(Qlf), time_file(Qlf, TQ), time_file(Src, TS), TQ >= TS
        ->  catch(load_files(Qlf, [redefine_module(true)]), error(E, _),
                  ( format(user_error, "avertissement : rangs_sens.qlf illisible (~q) : chargé depuis la source~n", [E]),
                    decharger_index, load_files(Src, [redefine_module(true)]) ))
        ;   load_files(Src, [redefine_module(true)])
        ),
        controler_en_tete(Base),
        assertz(index_pret(Nom, Cle))
    ).

decharger_index :- ( module_property(rangs_sens, file(F)) -> catch(unload_file(F), _, true) ; true ).

% l'en-tête : la définition et la convention de nœuds sont celles du moteur
controler_en_tete(Base) :-
    (   catch(rangs_sens:index_rangs(definition(Def), parametres(_), ressources(_), convention_noeuds(Conv), couverture(_)), error(_, _), fail)
    ->  true
    ;   throw(error(index_rangs_illisible(Base), context(preparer_politique/3, 'en-tête index_rangs/5 absent ou mal formé')))
    ),
    definition_de_l_index(DefAttendue),
    (   Def == DefAttendue -> true
    ;   throw(error(index_rangs_definition(Def, DefAttendue), context(preparer_politique/3, 'définition de l\'index inconnue de ce moteur')))
    ),
    convention_noeuds(ConvAttendue),
    (   Conv == ConvAttendue -> true
    ;   throw(error(index_rangs_convention_noeuds(Conv, ConvAttendue), context(preparer_politique/3, 'la convention des nœuds de l\'index n\'est pas celle de K')))
    ),
    (   predicate_property(rangs_sens:rang_sens(_, _, _, _, _, _), defined) -> true
    ;   throw(error(index_rangs_illisible(Base), context(preparer_politique/3, 'rang_sens/6 absent')))
    ).

% ce que la sortie affiche : le fichier, son sha256, la définition, le code (Global de rangs_sens.code.empreinte), les
% ressources (nom, version, sha256) et les paramètres de l'en-tête
description_de_l_index(Base, Src, Marque, Index) :-
    fichier_empreinte_produit(Base, rangs_sens, FE),
    (   exists_file(FE) -> lire_terme(FE, T) ; T = rien ),
    (   T = code_produit(2, rangs_sens, Sha, Global, _, _, _) -> true
    ;   sha256_fichier(Src, Sha), Global = null          % dérogation : l'empreinte manque ou est illisible : dit tel quel
    ),
    rangs_sens:index_rangs(definition(Def), parametres(Ps), ressources(Rs), convention_noeuds(Conv), couverture(_)),
    maplist(ressource_en_dict, Rs, Rds),
    parametres_en_dict(Ps, Pd),
    file_base_name(Src, Nom),
    en_chaine(Nom, NomS), en_chaine(Sha, ShaS), en_chaine(Conv, ConvS),
    (   Global == null -> GlobalS = null ; en_chaine(Global, GlobalS) ),
    I0 = _{fichier: NomS, sha256: ShaS, definition: Def, code: GlobalS, convention_noeuds: ConvS, ressources: Rds, parametres: Pd},
    (   Marque == aucune -> Index = I0 ; Index = I0.put(perime, Marque) ).

lire_terme(F, T) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)).

% les textes de la description sont des chaînes (le protocole : chaînes non vides)
en_chaine(X, S) :- ( string(X) -> S = X ; atom_string(X, S) ).

ressource_en_dict(ressource(Nom, Version, Sha, Fichiers), D) :-
    maplist([fichier(N, H), _{nom: NS, sha256: HS}]>>( en_chaine(N, NS), en_chaine(H, HS) ), Fichiers, Fds),
    en_chaine(Nom, NomS), en_chaine(Version, VS), en_chaine(Sha, ShaS),
    D = _{nom: NomS, version: VS, sha256: ShaS, fichiers: Fds}.

parametres_en_dict(Ps, D) :-
    findall(K-V, ( member(P, Ps), P =.. [K, V0], valeur_en_json(V0, V) ), Pairs),
    dict_pairs(D, p, Pairs).
valeur_en_json(V0, V) :-
    (   is_list(V0), V0 \== [], forall(member(X, V0), ( X = _-_ )) -> findall(K-W, ( member(K-W0, V0), valeur_en_json(W0, W) ), Pairs), dict_pairs(V, p, Pairs)
    ;   is_list(V0) -> maplist(valeur_en_json, V0, V)
    ;   V = V0
    ).
