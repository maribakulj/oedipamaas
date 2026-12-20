/*  Construit la table des sujets (docs/CANAL_SUJETS.md, § 3 ; mise en œuvre : § 9 du même document).
        swipl oedipamaas/sujets/construire_table.pl --sortie DOSSIER --extrait-l2 FICHIER.jsonl --date-extrait AAAA-MM-JJ
              --requete-extrait TEXTE --defauts defauts_ressource.pl [--iconclass DOSSIER] [--commit-iconclass SHA]
    Écrit DOSSIER/table_sujets.pl et DOSSIER/table_sujets.manifeste.json (DOSSIER sous /home/user/donnees/, jamais dans le dépôt).
    --iconclass : par défaut /home/user/donnees/iconclass-data. Code de sortie 0 ; 2 si une option manque ou si la construction échoue. */
:- initialization(main, main).
:- use_module(construction_table).
:- use_module(commun).
:- use_module(library(lists)).

main :-
    current_prolog_flag(argv, Argv),
    catch(run(Argv), E, ( print_message(error, E), halt(2) )),
    halt(0).

run(Argv) :-
    lire_options(Argv, [sortie, extrait_l2, date_extrait, requete_extrait, defauts, iconclass, commit_iconclass], Opts),
    forall(member(K, [sortie, extrait_l2, date_extrait, requete_extrait, defauts]), exiger(Opts, K)),
    (   memberchk(iconclass(Ic), Opts) -> true ; Ic = '/home/user/donnees/iconclass-data' ),
    exclude([O]>>( functor(O, iconclass, 1) ), Opts, Autres),
    construire_table([iconclass(Ic)|Autres]).

exiger(Opts, Cle) :-
    T =.. [Cle, _],
    (   memberchk(T, Opts) -> true
    ;   throw(error(existence_error(option, Cle), context(main/0, 'option obligatoire (voir l''en-tête de construire_table.pl)')))
    ).
