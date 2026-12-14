/*  Construit l'index des rangs de sens de la base : BASE/rangs_sens.pl, son .qlf et son empreinte du code (rangs_sens.code.empreinte)
    (docs/POLITIQUE_PREFERENCE.md, § 7.7 ; § 13).

        swipl outils/preference/construire_rangs.pl BASE [--config=FICHIER]

    BASE        le dossier de la base (il doit exister : l'index y est écrit ; il n'est pas lu).
    --config    la configuration des ressources lues (défaut : outils/preference/config_rangs.pl) : DBnary fr et WordNet 3.0, hors de la base,
                chaque fichier lu avec son empreinte déclarée.
    Sortie d'erreur : les comptes (lemmes, traductions, faits par langue et par catégorie), les durées, l'empreinte du code. Code de sortie 0,
    ou 1 sur toute erreur (aucun repli ; durée indicative : quelques minutes, la lecture de DBnary domine).
    Il est refait aussi par outils/base/reconstruire_chaine.pl BASE --rangs, avec la chaîne de la base.  */
:- initialization(main, main).
:- dynamic dossier_du_script/1.
:- prolog_load_context(directory, D), assertz(dossier_du_script(D)).
:- use_module(rangs_construction).
:- use_module(library(main)).
:- use_module(library(option)).
:- use_module(library(filesex)).

main(Argv) :-
    argv_options(Argv, Positionnels, Opts),
    (   Positionnels = [Base0] -> true
    ;   throw(error(domain_error(arguments, Argv), context(main/1, 'usage : construire_rangs.pl BASE [--config=FICHIER]')))
    ),
    absolute_file_name(Base0, Base, [file_type(directory), access(write)]),
    (   option(config(C0), Opts) -> absolute_file_name(C0, Config, [access(read)])
    ;   dossier_du_script(D), directory_file_path(D, 'config_rangs.pl', Config)
    ),
    lire_configuration(Config, Cfg),
    construire_index(Cfg, Base, [comptes(Comptes)]),
    format(user_error, "comptes : ~q~n", [Comptes]).
