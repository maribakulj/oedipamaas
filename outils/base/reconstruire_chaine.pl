/*  Reconstruit, dans un dossier de base donné, la chaîne des fichiers qui dépendent du code du dépôt, dans l'ordre :
        libelles_lus.pl  ->  definitions_index.pl  ->  requetes_index.pl
          (outils/definitions/lire_libelles.pl, outils/definitions/compiler_definitions.pl, outils/requetes/compiler_tout.pl)
    puis vérifie que la chaîne obtenue est acceptée par le contrôle de la commande (socle/empreinte_code.pl).

    Avant eux, le lexique des noms joints, noms_joints_index.pl (outils/noms_joints/construire_noms_joints.pl), que definitions_index et
    requetes_index lisent : il est (re)construit s'il est périmé, s'il manque alors qu'un maillon est à refaire, ou avec --tout.

        swipl outils/base/reconstruire_chaine.pl BASE [--tout | --depuis=PRODUIT] [--udpipe] [--analyses=FICHIER] [--sans-registre] [--controle] [--rangs] [--coordination-classes]

    BASE        le dossier de la base : il doit contenir iconclass.qlf, wordnet.qlf et ressources.qlf (compilés avant : docs/INSTALLATION.md,
                « Base compilée »). Un dossier de liens vers ceux d'une autre base convient : les fichiers de la chaîne y sont écrits
                en place, et un lien à reconstruire est d'abord supprimé (le fichier vers lequel il pointe n'est jamais écrit).
    (défaut)    reconstruit à partir du premier maillon périmé ou absent (le contrôle de la commande dit lequel) ; si la chaîne est à jour,
                ne fait rien. Un maillon amont reconstruit rend périmés tous ceux qui le suivent : ils sont reconstruits aussi.
    --tout      reconstruit les trois maillons.
    --depuis=P  reconstruit à partir de P (libelles_lus, definitions_index ou requetes_index).
    --udpipe    lit les libellés avec UDPipe 1 (OEDIPAMAAS_LIBELLES_UDPIPE=1 ; la CI) au lieu de Stanza (la base intégrale, D18) ;
                demande OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES. L'analyseur est enregistré dans libelles_lus.code.empreinte.
    --analyses=F  réemploie les analyses d'un libelles_lus.pl antérieur F (OEDIPAMAAS_LIBELLES_ANALYSES : lire_libelles.pl) : seuls les textes
                nouveaux sont analysés. Même analyseur que celui de F, sinon les analyses réemployées sont fausses : il n'est pas vérifié.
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
    ;   throw(error(domain_error(arguments, Argv), context(main/1, 'usage : reconstruire_chaine.pl BASE [--tout | --depuis=PRODUIT] [--udpipe] [--analyses=FICHIER] [--sans-registre] [--controle] [--coordination-classes]')))
    ),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(Base, F, P),
             (   exists_file(P) -> true ; throw(error(existence_error(file, P), context(main/1, 'une entrée de la chaîne : docs/INSTALLATION.md, « Base compilée »'))) ) )),
    racine_du_depot(Racine),
    chaine_de_la_base(Chaine),
    option(tout(Tout), Opts, false), option(depuis(Depuis), Opts, auto),
    option(controle(Controle), Opts, false), option(udpipe(Udpipe), Opts, false), option(analyses(Analyses), Opts, aucune),
    option(sans_registre(SansRegistre), Opts, false), must_be(boolean, SansRegistre),
    option(rangs(Rangs), Opts, false), must_be(boolean, Rangs),
    option(coordination_classes(Coordination), Opts, false), must_be(boolean, Coordination),
    ( Coordination == true -> coordination_classes:activer_coordination_classes ; true ),   % avant tout contrôle de la chaîne
    (   Analyses == aucune -> true ; must_be(atom, Analyses), ( exists_file(Analyses) -> true ; existence_error(file, Analyses) ) ),
    must_be(boolean, Tout), must_be(boolean, Controle), must_be(boolean, Udpipe),
    (   Depuis \== auto -> must_be(oneof(Chaine), Depuis) ; true ),
    controler_chaine(Base, Racine, MaillonsAvant),
    (   Controle \== true, lexique_a_construire(Base, Chaine, Tout, Depuis, MaillonsAvant)
    ->  (   chaine_a_refaire(Base, Chaine, Tout, Depuis, MaillonsAvant) -> verifier_registre(Base, SansRegistre) ; true ),   % avant toute reconstruction
        reconstruire(noms_joints_index, Base, Racine, Udpipe, Analyses, SansRegistre),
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
        forall(member(P, A_refaire), reconstruire(P, Base, Racine, Udpipe, Analyses, SansRegistre)),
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

reconstruire(P, Base, Racine, Udpipe, Analyses, SansRegistre) :-
    format(user_error, "~n== ~w ==~n", [P]),
    % les analyses à réemployer sont copiées avant la suppression du maillon : le fichier peut être celui de BASE
    (   P == libelles_lus, Analyses \== aucune
    ->  absolute_file_name(Analyses, AnalysesAbs), tmp_file(analyses, Copie), copy_file(AnalysesAbs, Copie)
    ;   Copie = aucune
    ),
    supprimer_derives(P, Base),
    programme(P, Rel), directory_file_path(Racine, Rel, Prog),
    findall(E, ( P == libelles_lus, (   Udpipe == true, E = ('OEDIPAMAAS_LIBELLES_UDPIPE'='1')
                                      ;   Analyses \== aucune, E = ('OEDIPAMAAS_LIBELLES_ANALYSES'=Copie) ) ), Env),
    (   P == requetes_index, SansRegistre == true -> Args0 = [Prog, Base, '--sans-registre'] ; Args0 = [Prog, Base] ),
    (   memberchk(P, [definitions_index, requetes_index]), coordination_classes:coordination_classes_active
    ->  append(Args0, ['--coordination-classes'], Args)
    ;   Args = Args0
    ),
    get_time(T0),
    setup_call_cleanup(
        process_create(path(swipl), Args, [process(Pid), cwd(Racine), environment(Env)]),
        process_wait(Pid, Statut),
        ( ( Copie == aucune -> true ; delete_file(Copie) ) )),
    get_time(T1), Dt is T1 - T0,
    (   Statut == exit(0) -> format(user_error, "~w : fait en ~0f s~n", [P, Dt])
    ;   throw(error(echec_de_la_reconstruction(P, Statut), context(main/1, Prog)))
    ),
    atom_concat(P, '.pl', N), directory_file_path(Base, N, Src),
    (   exists_file(Src), size_file(Src, Taille), Taille > 0 -> true
    ;   throw(error(existence_error(file, Src), context(main/1, 'le programme n''a pas écrit son produit')))
    ).

% les fichiers dérivés du maillon ; son .pl seulement si c'est un lien (jamais le fichier vers lequel il pointe)
supprimer_derives(P, Base) :-
    forall(member(Ext, ['.code.empreinte', '.qlf', '.qlf.empreinte']),
           ( atom_concat(P, Ext, N), directory_file_path(Base, N, F), supprimer_si_present(F) )),
    atom_concat(P, '.pl', N2), directory_file_path(Base, N2, Pl),
    (   read_link(Pl, _, _) -> delete_file(Pl) ; true ).

supprimer_si_present(F) :- ( ( exists_file(F) ; read_link(F, _, _) ) -> delete_file(F) ; true ).

