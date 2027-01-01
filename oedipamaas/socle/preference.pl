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
        Domaine (G1, § 4.1 point 6, décision F-26 (b), 15/12) : le noyau n'appelle JAMAIS cle_candidat/4 pour un candidat
        d'atome nom(_, _) ; l'ordre de ces candidats est toujours l'ordre historique, quelle que soit la politique. Une
        politique ne range ni les noms ni les individus ; ses clés ne portent que sur les atomes type, propriete,
        evenement, role, relation et genre.

    Les politiques sont déclarées ici : historique v1 (§ 7.1) et rang_traduction_cumule v1 (§ 7.2 à 7.6). Les prédicats
    politique/3 et cle_candidat/4 sont multifile et dynamiques : les tests enregistrent des politiques adverses (inverse,
    hache(Graine), constante : § 8.2, T3) sans jamais en déclarer dans le code de production.

    L'index des rangs (§ 7.7) : BASE/rangs_sens.pl, produit à part de la chaîne des requêtes (outils/preference/
    construire_rangs.pl). Il contient rang_sens(Langue, Cat, Mot, Noeud, Rang, Base) et l'en-tête index_rangs/5. Mot est
    une clé de recherche de K (cles.pl : la même fonction que celle de K) ; la recherche applique à W les mêmes clés que K
    (cles_du_lemme/2 : celles de connaissances_k:cles_du_mot/2 ; avec OEDIPAMAAS_VARIANTES_FR=1 et un K compilé chargé,
    connaissances_k:cles_de_recherche/4, le repli des variantes d'orthographe compris) et retient le plus petit rang.  */
:- module(preference, [ politique/3,
                        politique_connue/1,
                        preparer_politique/3,
                        cle_candidat/4,
                        politique_de_l_index/1,
                        convention_noeuds/1,
                        definition_de_l_index/1,
                        texte_du_refus_rangs/3,
                        texte_du_refus_d_en_tete/2,
                        controler_registre/0
                      ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(aggregate)).
:- use_module(library(readutil)).
:- use_module(library(yall)).
:- use_module(empreinte_code).
:- use_module('../k/cles', [cles_du_lemme/2, variantes_fr_actives/0]).

:- multifile politique/3, cle_candidat/4.
:- dynamic politique/3, cle_candidat/4.

% --- le registre -------------------------------------------------------------------------------------------------------------

politique(historique,             1, aucune).
politique(rang_traduction_cumule, 1, index(rangs_sens)).

politique_connue(Nom) :- politique(Nom, _, _), !.

% le registre de production, figé : la commande le contrôle à son démarrage (controler_registre/0). Les tests enregistrent des politiques
% adverses (multifile) ; une commande, jamais : un registre ou une clé de plus, ou de moins, est une erreur, pas une politique servie.
politiques_de_production([historique-1-aucune, rang_traduction_cumule-1-index(rangs_sens)]).
controler_registre :-
    politiques_de_production(Attendues),
    findall(N-V-D, politique(N, V, D), Registre), findall(N, clause(cle_candidat(N, _, _, _), _), Cs0), sort(Cs0, Cs),
    findall(N, member(N-_-_, Attendues), NomsAttendus0), sort(NomsAttendus0, NomsAttendus),
    (   Registre == Attendues, Cs == NomsAttendus -> true
    ;   throw(error(registre_de_politiques_modifie(Registre, Cs), context(controler_registre/0, 'le registre de production est figé : noms, versions et données de historique et de rang_traduction_cumule')))
    ).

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
    cles_du_rang(LT, Cat, W, Cles),
    aggregate_all(min(R0), ( member(Cle, Cles), rangs_sens:rang_sens(LT, Cat, Cle, S0, R0, _) ), R).

% les clés sous lesquelles K lit les sens de W : le repli des variantes françaises (option) est celui de K, jamais le nôtre
cles_du_rang(LT, Cat, W, Cles) :-
    (   LT == fr, variantes_fr_actives,
        current_predicate(connaissances_k:cles_de_recherche/4), connaissances_k:dossier_charge(_)
    ->  connaissances_k:cles_de_recherche(LT, Cat, W, Cles)
    ;   cles_du_lemme(W, Cles)
    ).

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

% le texte d'un refus d'en-tête de l'index (définition, convention, illisible) : la commande le rend sous un code nommé, comme index_perime
texte_du_refus_d_en_tete(index_rangs_illisible(Base), T) :-
    format(string(T), "l'index des rangs de sens de la base (~w) est illisible : en-tête index_rangs/5 ou rang_sens/6 absent ou mal formé. Le reconstruire : swipl outils/preference/construire_rangs.pl ~w", [Base, Base]).
texte_du_refus_d_en_tete(index_rangs_definition(Def, Attendue), T) :-
    format(string(T), "l'index des rangs de sens est de la définition ~w ; ce moteur lit la définition ~w. Le reconstruire avec le code chargé : swipl outils/preference/construire_rangs.pl BASE", [Def, Attendue]).
texte_du_refus_d_en_tete(index_rangs_convention_noeuds(Conv, Attendue), T) :-
    format(string(T), "l'index des rangs de sens a la convention de nœuds ~w ; celle de K est ~w. Le reconstruire avec le code chargé : swipl outils/preference/construire_rangs.pl BASE", [Conv, Attendue]).

% le texte d'un refus de l'index des rangs : les maillons (ici rangs_sens seul), la raison et la commande de reconstruction
texte_du_refus_rangs(Base, Maillons, Texte) :-
    must_be(list, Maillons),
    maillons_en_chaine(Maillons, Chaine),
    format(string(Texte),
           "l'index des rangs de sens de la base (~w) n'a pas été produit par le code chargé : ~w. Le reconstruire : swipl outils/preference/construire_rangs.pl ~w (docs/POLITIQUE_PREFERENCE.md, § 13 ; les ressources lexicales sont lues hors de la base ; quelques minutes). Pour une expérience seulement, OEDIPAMAAS_INDEX_PERIME=accepter la laisse servir ; la sortie le dit alors (versions.preference.index.perime). Aucun repli sur la politique historique.",
           [Base, Chaine, Base]).

% le chargement. Un .qlf n'est utilisé que s'il est établi qu'il est celui de la source contrôlée (comme requetes_index.qlf,
% oedipamaas.pl, charger_requetes/3) : son empreinte (rangs_sens.qlf.empreinte : qlf_rangs(1, Sha256Source, Sha256Qlf, VersionSwi))
% porte le sha256 des octets de la source que preparer_politique/3 vient de contrôler (celui qui s'affiche dans versions.preference),
% celui des octets du .qlf, et la version de SWI-Prolog ; JAMAIS la date. Sinon la source est chargée (c'est elle que
% l'empreinte du code a contrôlée), la raison est dite sur la sortie d'erreur, et le .qlf est régénéré à côté avec son empreinte
% (un dossier en lecture seule : la source seule, avec un avertissement). Un .qlf sans empreinte, d'une autre source, altéré ou
% d'une autre version de SWI-Prolog n'est donc jamais servi.
charger_index(Nom, Base, Src) :-
    file_name_extension(Rac, pl, Src), file_name_extension(Rac, qlf, Qlf),
    atom_concat(Qlf, '.empreinte', Emp),
    sha256_fichier(Src, Sha), Cle = Src-Sha,
    (   index_pret(Nom, Cle0), Cle0 == Cle -> true
    ;   retractall(index_pret(Nom, _)),
        decharger_index,          % le module rangs_sens d'une autre base (ou d'un autre état du fichier) est remplacé, jamais mêlé
        (   qlf_de_la_source(Src, Sha, Qlf, Emp, Raison)
        ->  (   Raison == ok
            ->  catch(load_files(Qlf, [redefine_module(true)]), error(E, _),
                      ( format(user_error, "avertissement : rangs_sens.qlf illisible (~q) : source chargée~n", [E]),
                        decharger_index, load_files(Src, [redefine_module(true)]) ))
            ;   format(user_error, "avertissement : rangs_sens.qlf non utilisé (~w) : la source contrôlée est chargée~n", [Raison]),
                regenerer_qlf(Src, Sha, Qlf, Emp)
            )
        ),
        controler_en_tete(Base),
        assertz(index_pret(Nom, Cle))
    ).

% qlf_de_la_source(+Src, +ShaSrc, +Qlf, +Emp, -Raison) : Raison vaut ok, ou le motif pour lequel le .qlf n'est pas celui de la source
qlf_de_la_source(_, ShaSrc, Qlf, Emp, Raison) :-
    (   \+ exists_file(Qlf) -> Raison = absent
    ;   \+ exists_file(Emp) -> Raison = sans_empreinte
    ;   catch(lire_terme(Emp, T), error(_, _), T = illisible), T \= illisible,
        T = qlf_rangs(1, ShaEmp, ShaQlfEmp, VerEmp), atom(ShaEmp), atom(ShaQlfEmp)
    ->  current_prolog_flag(version, Ver),
        (   ShaEmp \== ShaSrc -> Raison = autre_source
        ;   VerEmp \== Ver -> Raison = version_de_swi_prolog(VerEmp, Ver)
        ;   sha256_fichier(Qlf, ShaQlf), ShaQlf \== ShaQlfEmp -> Raison = qlf_altere
        ;   Raison = ok
        )
    ;   Raison = empreinte_illisible
    ).

% la source est chargée (par qcompile/1, qui écrit le .qlf à côté, sous un nom temporaire qu'il renomme : l'API ne permet pas une autre
% destination) et le .qlf n'est certifié que s'il est celui que CETTE exécution vient de produire :
%   1. l'ancienne empreinte puis l'ancien .qlf sont supprimés, et leur absence est vérifiée ; si le .qlf ne peut pas l'être (fichier
%      immuable, d'un autre utilisateur dans un dossier à bit sticky...), rien n'est écrit : la source seule est chargée, avec un
%      avertissement nommé ;
%   2. après qcompile, le .qlf doit exister et avoir été écrit depuis le début de cette exécution (date de modification, qu'un
%      .qlf resté en place ne peut avoir : il a été supprimé) ; son sha256 est calculé, puis recalculé juste avant l'écriture de
%      l'empreinte : s'il a changé, aucune empreinte n'est écrite ;
%   3. l'empreinte (nom temporaire puis renommée) porte le sha256 de la source contrôlée et celui de ce fichier.
% Dans tous les autres cas : un avertissement, la source contrôlée chargée, aucune empreinte (donc aucun .qlf servi).
regenerer_qlf(Src, Sha, Qlf, Emp) :-
    (   retirer_ancien_qlf(Emp, Qlf)
    ->  get_time(T0),
        compiler_dans(Src, Qlf, T0, Resultat),
        (   Resultat = ok(ShaQlf)
        ->  (   exists_file(Qlf), sha256_fichier(Qlf, ShaQlf2), ShaQlf2 == ShaQlf
            ->  catch(ecrire_empreinte_qlf(Sha, ShaQlf, Emp), error(E2, _),
                      format(user_error, "avertissement : rangs_sens.qlf.empreinte non écrite (~q) : le .qlf ne sera pas servi~n", [E2]))
            ;   format(user_error, "avertissement : rangs_sens.qlf a changé pendant la régénération : la source est chargée seule, aucune empreinte écrite~n", [])
            )
        ;   Resultat = erreur(E)
        ->  format(user_error, "avertissement : rangs_sens.qlf non régénéré (~q) : la source est chargée seule, aucune empreinte écrite~n", [E])
        ;   format(user_error, "avertissement : rangs_sens.qlf non régénéré (~w) : la source est chargée seule, aucune empreinte écrite~n", [Resultat])
        )
    ;   true                       % l'ancien .qlf n'a pas pu être retiré : l'avertissement est dit, rien n'est écrit
    ),
    (   module_property(rangs_sens, file(_)) -> true ; load_files(Src, [redefine_module(true)]) ).

% la compilation : ok(Sha256 du .qlf produit) | erreur(E) | un motif (atome)
compiler_dans(Src, Qlf, T0, Resultat) :-
    catch(( qcompile(Src)
          ->  (   exists_file(Qlf), time_file(Qlf, TQ), TQ >= T0 - 2
              ->  sha256_fichier(Qlf, Sha), Resultat = ok(Sha)
              ;   Resultat = qlf_non_produit_par_cette_execution
              )
          ;   Resultat = qcompile_a_echoue ),
          Err, ( Err = error(E, _) -> Resultat = erreur(E) ; Resultat = erreur(Err) )).

% l'ancienne empreinte puis l'ancien .qlf : réussit seulement s'ils n'existent plus
retirer_ancien_qlf(Emp, Qlf) :-
    catch(( supprimer_si_present(Emp), supprimer_si_present(Qlf), Etat = supprime ), error(E, _), Etat = erreur(E)),
    (   Etat == supprime, \+ exists_file(Qlf), \+ read_link(Qlf, _, _)
    ->  true
    ;   format(user_error, "avertissement : rangs_sens.qlf ancien non supprimable (~w) : la source est chargée seule, aucune empreinte écrite~n", [Etat]),
        fail
    ).

ecrire_empreinte_qlf(Sha, ShaQlf, Emp) :-
    current_prolog_flag(version, Ver),
    current_prolog_flag(pid, Pid), format(atom(Tmp), "~w.~w.tmp", [Emp, Pid]),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]), format(S, "~q.~n", [qlf_rangs(1, Sha, ShaQlf, Ver)]), close(S)),
    rename_file(Tmp, Emp).
supprimer_si_present(F) :- ( ( exists_file(F) ; read_link(F, _, _) ) -> delete_file(F) ; true ).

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
