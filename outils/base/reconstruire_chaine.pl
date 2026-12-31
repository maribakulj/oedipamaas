/*  Reconstruit, dans un dossier de base donné, la chaîne des fichiers qui dépendent du code du dépôt, dans l'ordre :
        libelles_lus.pl  ->  definitions_index.pl  ->  requetes_index.pl
          (outils/definitions/lire_libelles.pl, outils/definitions/compiler_definitions.pl, outils/requetes/compiler_tout.pl)
    puis vérifie que la chaîne obtenue est acceptée par le contrôle de la commande (socle/empreinte_code.pl).

    Avant eux, le lexique des noms joints, noms_joints_index.pl (outils/noms_joints/construire_noms_joints.pl), que definitions_index et
    requetes_index lisent : il est (re)construit s'il est périmé, s'il manque alors qu'un maillon est à refaire, ou avec --tout.

        swipl outils/base/reconstruire_chaine.pl BASE [--tout | --depuis=PRODUIT] [--udpipe --base-ci] [--stanza-hors-d18bis] [--analyses=FICHIER] [--sans-registre] [--controle] [--rangs] [--coordination-classes]

    BASE        le dossier de la base : il doit contenir iconclass.qlf, wordnet.qlf et ressources.qlf (compilés avant : docs/INSTALLATION.md,
                « Base compilée »). Un dossier de liens vers ceux d'une autre base convient : les fichiers de la chaîne y sont écrits
                en place, et un lien à reconstruire est d'abord supprimé (le fichier vers lequel il pointe n'est jamais écrit).
    (défaut)    reconstruit à partir du premier maillon périmé ou absent (le contrôle de la commande dit lequel) ; si la chaîne est à jour,
                ne fait rien. Un maillon amont reconstruit rend périmés tous ceux qui le suivent : ils sont reconstruits aussi.
    --tout      reconstruit les trois maillons.
    --depuis=P  reconstruit à partir de P (libelles_lus, definitions_index ou requetes_index).
    --udpipe    lit les libellés avec UDPipe 1 (OEDIPAMAAS_LIBELLES_UDPIPE=1) au lieu de Stanza (D18 bis) ; demande OEDIPAMAAS_UDPIPE
                et OEDIPAMAAS_MODELES. Ce n'est PAS une base de référence : --base-ci est exigé avec lui (la CI et les essais), et
                une variable OEDIPAMAAS_LIBELLES_UDPIPE héritée de l'environnement sans --udpipe est refusée.
    --base-ci   le second accord qu'exige --udpipe ; refusé sans lui.
    --stanza-hors-d18bis  EXPÉRIENCE : admet une version de Stanza autre que celle de D18 bis (1.10.1), refusée sinon avant toute
                suppression ; inscrit dans manifeste-libelles.json (stanza_hors_d18bis). Ce n'est pas une base de référence. Refusé
                avec --udpipe ; la variable OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS héritée de l'environnement est refusée sans lui.
    --analyses=F  réemploie les analyses d'un libelles_lus.pl antérieur F (OEDIPAMAAS_LIBELLES_ANALYSES : lire_libelles.pl) : seuls les textes
                nouveaux sont analysés. L'analyseur de F doit être connu et égal à celui qui lirait les textes nouveaux (version et
                modèles de Stanza compris : outils/definitions/analyseur_libelles.pl) ; sinon rien n'est reconstruit.
                L'analyseur est inscrit dans libelles_lus.pl, manifeste-libelles.json et libelles_lus.code.empreinte. Il est contrôlé
                avant toute reconstruction, de même que la présence de Stanza : aucun repli vers UDPipe.
    --sans-registre  compile requetes_index.pl SANS la correction C14 (défaut de la ressource) : l'absence du registre des défauts est alors
                déclarée (outils/requetes/compiler_tout.pl : paramètre sans_registre de requetes_index.code.empreinte). Sans cette option,
                requetes_index.pl exige BASE/defauts_ressource.pl (outils/requetes/defauts_ressource.pl) et la reconstruction s'arrête s'il manque.
    --controle  ne reconstruit rien : dit les maillons périmés et sort avec le code 1 s'il y en a.
    --rangs     ajoute à la chaîne, EN PLUS, l'index des rangs de sens (rangs_sens.pl : outils/preference/construire_rangs.pl ; docs/
                POLITIQUE_PREFERENCE.md, § 7.7), contrôlé et reconstruit comme un maillon s'il est absent ou périmé (ou avec --tout). Il n'est
                pas un maillon de la chaîne des requêtes : il ne lit aucun produit de la base, et la commande ne le contrôle que pour la
                politique de préférence qui le demande (--preference rang_traduction_cumule). Sans --rangs, rien ne change.

    --coordination-classes  l'option de la coordination des classes (socle/coordination_classes.pl), DÉSACTIVÉE PAR DÉFAUT : elle est passée à
                compiler_definitions.pl et à compiler_tout.pl, et le contrôle attend le paramètre coordination_classes dans l'empreinte de ces
                deux produits. Changer le réglage d'une base (avec ou sans) les reconstruit tous les deux.

    Avant de reconstruire un maillon, le script supprime ses fichiers dérivés (.code.empreinte, .qlf, .qlf.empreinte) et son .pl si c'est
    un lien. Pas de repli : une étape qui échoue arrête le script (code 1), et la chaîne n'est déclarée à jour qu'après un contrôle
    réussi. Durées indicatives (4 cœurs) : libelles_lus 30 à 90 minutes avec Stanza (139 000 libellés), definitions_index et
    requetes_index quelques minutes chacun ; mémoire : 4 à 6 Go.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(empreinte_code)).
:- use_module(socle(coordination_classes), []).
:- use_module('../definitions/analyseur_libelles').
:- use_module(library(main)).
:- use_module(library(process)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(lists)).
:- use_module(library(filesex)).

% le programme de chaque maillon, par rapport à la racine du dépôt
programme(libelles_lus, 'outils/definitions/lire_libelles.pl').
programme(definitions_index, 'outils/definitions/compiler_definitions.pl').
programme(requetes_index, 'outils/requetes/compiler_tout.pl').
programme(noms_joints_index, 'outils/noms_joints/construire_noms_joints.pl').
programme(rangs_sens, 'outils/preference/construire_rangs.pl').

main(Argv) :-
    argv_options(Argv, Positionnels, Opts),
    (   Positionnels = [Base0] -> true
    ;   throw(error(domain_error(arguments, Argv), context(main/1, 'usage : reconstruire_chaine.pl BASE [--tout | --depuis=PRODUIT] [--udpipe --base-ci] [--stanza-hors-d18bis] [--analyses=FICHIER] [--sans-registre] [--controle] [--rangs] [--coordination-classes]')))
    ),
    option(udpipe(Udpipe), Opts, false), option(base_ci(BaseCi), Opts, false),
    must_be(boolean, Udpipe), must_be(boolean, BaseCi),
    verifier_drapeaux_udpipe(Udpipe, BaseCi),
    option(stanza_hors_d18bis(HorsD18bis), Opts, false), must_be(boolean, HorsD18bis),
    verifier_drapeau_stanza(HorsD18bis, Udpipe),
    Lecture = lecture(Udpipe, HorsD18bis),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(Base, F, P),
             (   exists_file(P) -> true ; throw(error(existence_error(file, P), context(main/1, 'une entrée de la chaîne : docs/INSTALLATION.md, « Base compilée »'))) ) )),
    racine_du_depot(Racine),
    chaine_de_la_base(Chaine),
    option(tout(Tout), Opts, false), option(depuis(Depuis), Opts, auto),
    option(controle(Controle), Opts, false), option(analyses(Analyses0), Opts, aucune),
    option(sans_registre(SansRegistre), Opts, false), must_be(boolean, SansRegistre),
    option(rangs(Rangs), Opts, false), must_be(boolean, Rangs),
    option(coordination_classes(Coordination), Opts, false), must_be(boolean, Coordination),
    ( Coordination == true -> coordination_classes:activer_coordination_classes ; true ),   % avant tout contrôle de la chaîne
    must_be(boolean, Tout), must_be(boolean, Controle),
    (   Depuis \== auto -> must_be(oneof(Chaine), Depuis) ; true ),
    controler_chaine(Base, Racine, MaillonsAvant),
    % l'analyseur des libellés est contrôlé AVANT toute reconstruction (et toute suppression)
    % la variable OEDIPAMAAS_LIBELLES_ANALYSES n'est lue que si les libellés sont à relire ; --analyses=F est contrôlé toujours
    (   Controle \== true, libelles_a_relire(Base, Chaine, Tout, Depuis, MaillonsAvant)
    ->  source_des_analyses(Analyses0, Analyses),
        verifier_analyseur(Lecture, Analyses)
    ;   Analyses0 == aucune
    ->  Analyses = aucune
    ;   source_des_analyses(Analyses0, Analyses)
    ),
    (   Controle \== true, lexique_a_construire(Base, Chaine, Tout, Depuis, MaillonsAvant)
    ->  (   chaine_a_refaire(Base, Chaine, Tout, Depuis, MaillonsAvant) -> verifier_registre(Base, SansRegistre) ; true ),   % avant toute reconstruction
        reconstruire(noms_joints_index, Base, Racine, Lecture, Analyses, SansRegistre),
        controler_chaine(Base, Racine, Maillons0)                                         % un lexique changé périme ses avals
    ;   Maillons0 = MaillonsAvant
    ),
    rangs_perimes(Rangs, Base, Racine, RangsPerime),
    append(Maillons0, RangsPerime, Maillons),
    (   Tout == true -> Debut = libelles_lus
    ;   Depuis \== auto -> Debut = Depuis
    ;   premier_a_refaire(Base, Chaine, Maillons0, Debut0) -> Debut = Debut0
    ;   Debut = aucun
    ),
    (   Controle == true
    ->  (   Maillons == [] , Debut == aucun -> format(user_error, "chaîne à jour : ~w~n", [Base])
        ;   texte_ou_absent(Base, Chaine, Maillons0, T), rangs_en_texte(RangsPerime, TR),
            ( Debut == aucun, memberchk(noms_joints_index-_, Maillons0) -> Depart = noms_joints_index ; Depart = Debut ),
            format(user_error, "chaîne à refaire à partir de ~w : ~s~s~n", [Depart, T, TR]), halt(1)
        )
    ;   Debut == aucun, ( Rangs == false ; RangsPerime == [], Tout \== true )
    ->  format(user_error, "chaîne à jour : rien à reconstruire (~w)~n", [Base])
    ;   (   Debut == aucun -> A_refaire0 = []
        ;   append(_, [Debut|Suite], Chaine), A_refaire0 = [Debut|Suite]
        ),
        (   Rangs == true, ( Tout == true ; RangsPerime \== [] ) -> append(A_refaire0, [rangs_sens], A_refaire) ; A_refaire = A_refaire0 ),
        (   memberchk(requetes_index, A_refaire) -> verifier_registre(Base, SansRegistre) ; true ),   % avant toute reconstruction
        forall(member(P, A_refaire), reconstruire(P, Base, Racine, Lecture, Analyses, SansRegistre)),
        controler_chaine(Base, Racine, Apres0),
        rangs_perimes(Rangs, Base, Racine, RangsApres),
        append(Apres0, RangsApres, Apres),
        (   Apres == []
        ->  format(user_error, "chaîne reconstruite et acceptée par le contrôle : ~w~n", [Base])
        ;   texte_du_refus(Base, Apres0, T2),
            throw(error(chaine_non_acceptee(Apres), context(main/1, T2)))
        )
    ).

% le lexique des noms joints est à construire : --tout ; périmé ; ou absent alors qu'un maillon est à refaire
lexique_a_construire(Base, Chaine, Tout, Depuis, Maillons) :-
    (   Tout == true -> true
    ;   memberchk(noms_joints_index-_, Maillons) -> true
    ;   \+ present(Base, noms_joints_index), chaine_a_refaire(Base, Chaine, Tout, Depuis, Maillons)
    ).
chaine_a_refaire(Base, Chaine, Tout, Depuis, Maillons) :-
    (   Tout == true -> true
    ;   Depuis \== auto -> true
    ;   premier_a_refaire(Base, Chaine, Maillons, _)
    ).

% --udpipe exige --base-ci : une base de référence ne peut pas être lue par UDPipe 1 par inadvertance (D18 bis). La variable
% OEDIPAMAAS_LIBELLES_UDPIPE héritée de l'environnement est refusée sans --udpipe, pour la même raison.
verifier_drapeaux_udpipe(Udpipe, BaseCi) :-
    (   Udpipe == true, BaseCi \== true
    ->  refus_de_drapeau('--udpipe', '--udpipe lit les libellés avec UDPipe 1 et non avec Stanza (D18 bis) : ce n\'est pas une base de référence. Réservé à la CI et aux essais : ajouter --base-ci')
    ;   BaseCi == true, Udpipe \== true
    ->  refus_de_drapeau('--base-ci', '--base-ci n\'a de sens qu\'avec --udpipe')
    ;   Udpipe \== true, getenv('OEDIPAMAAS_LIBELLES_UDPIPE', V), V \== '', V \== '0'
    ->  refus_de_drapeau('OEDIPAMAAS_LIBELLES_UDPIPE', 'la variable OEDIPAMAAS_LIBELLES_UDPIPE est posée dans l\'environnement : la retirer (Stanza), ou le dire par --udpipe --base-ci (ce n\'est alors pas une base de référence)')
    ;   true
    ).
% la version de Stanza de D18 bis n'est levée que par le drapeau, jamais par une variable héritée ; sans objet avec UDPipe 1
verifier_drapeau_stanza(HorsD18bis, Udpipe) :-
    (   HorsD18bis == true, Udpipe == true
    ->  refus_de_drapeau('--stanza-hors-d18bis', '--stanza-hors-d18bis porte sur la version de Stanza : il n\'a pas de sens avec --udpipe')
    ;   HorsD18bis \== true, getenv('OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS', V), V \== '', V \== '0'
    ->  refus_de_drapeau('OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS', 'la variable OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS est posée dans l\'environnement : la retirer, ou, pour une lecture par Stanza seulement (jamais avec --udpipe), le dire par --stanza-hors-d18bis (ce n\'est alors pas une base de référence)')
    ;   true
    ).
refus_de_drapeau(Quoi, Message) :-
    throw(error(permission_error(employer, option, Quoi), context(main/1, Message))).

% le fichier d'analyses à réemployer : --analyses, sinon OEDIPAMAAS_LIBELLES_ANALYSES (contrôlé de même)
source_des_analyses(aucune, Source) :- !,
    (   getenv('OEDIPAMAAS_LIBELLES_ANALYSES', F), F \== '' -> source_des_analyses(F, Source) ; Source = aucune ).
source_des_analyses(F, Source) :-
    must_be(atom, F),
    (   exists_file(F) -> absolute_file_name(F, Source) ; existence_error(file, F) ).

libelles_a_relire(Base, Chaine, Tout, Depuis, Maillons) :-
    (   Tout == true -> true
    ;   Depuis \== auto -> Depuis == libelles_lus
    ;   premier_a_refaire(Base, Chaine, Maillons, libelles_lus)
    ).

% l'analyseur qui lirait les textes nouveaux doit être utilisable, et les analyses réemployées, les siennes
verifier_analyseur(lecture(Udpipe, HorsD18bis), Analyses) :-
    (   Udpipe == true -> Choix = udpipe ; Choix = stanza ),
    analyseur_courant(Choix, HorsD18bis, Analyseur),
    (   Analyses == aucune -> true ; exiger_meme_analyseur(Analyses, Analyseur) ).

% copie des analyses à réemployer, avec leur empreinte quand elle existe (elle dit l'analyseur d'un fichier antérieur)
copier_les_analyses(Source, Dossier, Copie) :-
    tmp_file(analyses, Dossier), make_directory(Dossier),
    file_base_name(Source, Nom), directory_file_path(Dossier, Nom, Copie),
    copy_file(Source, Copie),
    (   file_name_extension(Sans, pl, Source), file_name_extension(Sans, 'code.empreinte', E), exists_file(E)
    ->  file_base_name(E, NomE), directory_file_path(Dossier, NomE, CopieE), copy_file(E, CopieE)
    ;   true
    ).

% verifier_registre(+Base, +SansRegistre) : requetes_index.pl (compiler_tout.pl) exige BASE/defauts_ressource.pl, ou --sans-registre, et refuse
% les deux ensemble ; la chaîne le vérifie AVANT de lancer quoi que ce soit (les maillons amont durent des heures)
verifier_registre(Base, SansRegistre) :-
    directory_file_path(Base, 'defauts_ressource.pl', F),
    (   SansRegistre == true, exists_file(F)
    ->  throw(error(permission_error(declarer, sans_registre, F), context(main/1, 'BASE/defauts_ressource.pl existe : --sans-registre est refusé')))
    ;   SansRegistre \== true, \+ exists_file(F)
    ->  throw(error(existence_error(file, F),
                    context(main/1, 'le registre des défauts de la ressource manque : le produire (outils/requetes/defauts_ressource.pl REGISTRE.jsonl BASE ; docs/INSTALLATION.md) ou déclarer son absence (--sans-registre)')))
    ;   true
    ).

% l'index des rangs (avec --rangs seulement) : [rangs_sens-Raison] s'il est absent de la base ou périmé, [] sinon
rangs_perimes(false, _, _, []) :- !.
rangs_perimes(true, Base, Racine, Maillons) :-
    directory_file_path(Base, 'rangs_sens.pl', Src),
    (   \+ exists_file(Src) -> Maillons = [rangs_sens-absent_de_la_base]
    ;   controler_produit(Base, Racine, rangs_sens, Verdict),
        (   Verdict = perime(R) -> Maillons = [rangs_sens-R] ; Maillons = [] )
    ).
rangs_en_texte([], "") :- !.
rangs_en_texte(Ms, T) :- maillons_en_chaine(Ms, C), format(string(T), " ; ~s", [C]).

% le premier maillon, dans l'ordre, qui est absent de la base ou périmé
premier_a_refaire(Base, Chaine, Maillons, P) :-
    member(P, Chaine),
    (   \+ present(Base, P) -> true ; memberchk(P-_, Maillons) ),
    !.

present(Base, P) :- atom_concat(P, '.pl', N), directory_file_path(Base, N, F), exists_file(F).

texte_ou_absent(Base, Chaine, Maillons, T) :-
    findall(P-absent_de_la_base, ( member(P, Chaine), \+ present(Base, P) ), Abs),
    append(Maillons, Abs, M0), texte_du_refus(Base, M0, T0), T = T0.

reconstruire(P, Base, Racine, Lecture, Analyses, SansRegistre) :-
    format(user_error, "~n== ~w ==~n", [P]),
    % les analyses à réemployer sont copiées avant la suppression du maillon : le fichier peut être celui de BASE
    (   P == libelles_lus, Analyses \== aucune
    ->  copier_les_analyses(Analyses, DossierCopie, Copie)
    ;   Copie = aucune, DossierCopie = aucun
    ),
    supprimer_derives(P, Base),
    programme(P, Rel), directory_file_path(Racine, Rel, Prog),
    findall(E, ( P == libelles_lus, environnement_de_lecture(Lecture, Copie, E) ), Env),
    (   P == requetes_index, SansRegistre == true -> Args0 = [Prog, Base, '--sans-registre'] ; Args0 = [Prog, Base] ),
    (   memberchk(P, [definitions_index, requetes_index]), coordination_classes:coordination_classes_active
    ->  append(Args0, ['--coordination-classes'], Args)
    ;   Args = Args0
    ),
    get_time(T0),
    setup_call_cleanup(
        process_create(path(swipl), Args, [process(Pid), cwd(Racine), environment(Env)]),
        process_wait(Pid, Statut),
        ( ( DossierCopie == aucun -> true ; delete_directory_and_contents(DossierCopie) ) )),
    get_time(T1), Dt is T1 - T0,
    (   Statut == exit(0) -> format(user_error, "~w : fait en ~0f s~n", [P, Dt])
    ;   throw(error(echec_de_la_reconstruction(P, Statut), context(main/1, Prog)))
    ),
    atom_concat(P, '.pl', N), directory_file_path(Base, N, Src),
    (   exists_file(Src), size_file(Src, Taille), Taille > 0 -> true
    ;   throw(error(existence_error(file, Src), context(main/1, 'le programme n''a pas écrit son produit')))
    ).

environnement_de_lecture(lecture(true, _), _, 'OEDIPAMAAS_LIBELLES_UDPIPE'='1').
environnement_de_lecture(lecture(true, _), _, 'OEDIPAMAAS_LIBELLES_BASE_CI'='1').
environnement_de_lecture(lecture(_, true), _, 'OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS'='1').
environnement_de_lecture(_, Copie, 'OEDIPAMAAS_LIBELLES_ANALYSES'=Copie) :- Copie \== aucune.

% les fichiers dérivés du maillon ; son .pl seulement si c'est un lien (jamais le fichier vers lequel il pointe)
supprimer_derives(P, Base) :-
    forall(member(Ext, ['.code.empreinte', '.qlf', '.qlf.empreinte']),
           ( atom_concat(P, Ext, N), directory_file_path(Base, N, F), supprimer_si_present(F) )),
    (   P == libelles_lus -> directory_file_path(Base, 'manifeste-libelles.json', M), supprimer_si_present(M) ; true ),
    atom_concat(P, '.pl', N2), directory_file_path(Base, N2, Pl),
    (   read_link(Pl, _, _) -> delete_file(Pl) ; true ).

supprimer_si_present(F) :- ( ( exists_file(F) ; read_link(F, _, _) ) -> delete_file(F) ; true ).

