/*  Construit la table des sujets (docs/CANAL_SUJETS.md, § 3 et § 7 bis ; mise en œuvre : § 9 du même document).
        swipl oedipamaas/sujets/construire_table.pl --sortie DOSSIER --extrait-l2 FICHIER.jsonl [--iconclass DOSSIER]
              [--commit-iconclass SHA] [--date-extrait AAAA-MM-JJ] [--requete-extrait FICHIER]
              [--classes-oeuvre FICHIER.json] [--classes-sujet FICHIER.json] [--defauts defauts_ressource.pl]
              [--variantes-l1v FICHIER.tsv]
    `--wikidata FICHIER.jsonl` est un synonyme de `--extrait-l2` (les deux ensemble sont refusés).
    Écrit DOSSIER/table_sujets.pl et DOSSIER/table_sujets.manifeste.json (DOSSIER sous /home/user/donnees/, jamais dans le dépôt).
    --classes-oeuvre (§ 7 ter, D6) : le fichier figé des classes d'œuvre (objet JSON à clé `classes`, liste d'objets dont seule la clé `qid`
    est lue) ; le manifeste écrit son chemin, son sha256, le nombre de classes et les comptes d'exclusion par classe ; sans l'option, la liste
    intégrée de 17 QID (P31 direct) s'applique et le manifeste l'écrit. --classes-sujet (§ 7 ter, D14) : même format ; avec l'option, L2 ne garde
    qu'un élément dont une classe P31 est dans le fichier (un élément sans P31 est exclu), l'exclusion des œuvres (D6) s'appliquant en plus ; le
    manifeste écrit le fichier, son sha256, le nombre de classes et les comptes ; sans l'option, aucune règle positive (le manifeste le dit).
    --variantes-l1v (§ 7 ter, D18) : la ressource déclarée des variantes de nom attestées par Iconclass ; sa version_iconclass doit être celle de
    L1 ; absente, mal formée ou d'une autre version : erreur (code 2) ; le manifeste publie son sha256 et les lignes ignorées.
    --requete-extrait (D11) : le FICHIER de la requête de l'extrait ; le
    manifeste écrit son chemin absolu et son sha256 ; un fichier absent est une erreur (code 2).
    Une sortie qui serait un des fichiers d'entrée est refusée (D8, code 2) avant toute écriture.
    --iconclass : par défaut /home/user/donnees/iconclass-data. --date-extrait, --requete-extrait, --defauts sont facultatives : leur
    absence est écrite explicitement au manifeste (`null`, « aucune liste d'exclusion »), jamais remplacée par une valeur.
    Code de sortie 0 ; 2 si une option manque ou si la construction échoue. */
:- initialization(main, main).
:- use_module(construction_table).
:- use_module(commun).
:- use_module(library(lists)).

main :-
    current_prolog_flag(argv, Argv),
    catch(run(Argv), E, ( print_message(error, E), halt(2) )),
    halt(0).

run(Argv) :-
    lire_options(Argv, [sortie, extrait_l2, wikidata, date_extrait, requete_extrait, classes_oeuvre, classes_sujet, defauts, variantes_l1v, iconclass, commit_iconclass], Opts0),
    synonyme_extrait(Opts0, Opts1),
    forall(member(K, [sortie, extrait_l2]), exiger(Opts1, K)),
    (   memberchk(iconclass(Ic), Opts1) -> true ; Ic = '/home/user/donnees/iconclass-data' ),
    exclude([O]>>( functor(O, iconclass, 1) ), Opts1, Autres),
    construire_table([iconclass(Ic)|Autres]).

% --wikidata = --extrait-l2
synonyme_extrait(Opts0, Opts) :-
    (   memberchk(wikidata(_), Opts0), memberchk(extrait_l2(_), Opts0)
    ->  throw(error(domain_error(option_unique, '--wikidata/--extrait-l2'), context(main/0, 'synonymes : un seul des deux')))
    ;   select(wikidata(F), Opts0, Reste) -> Opts = [extrait_l2(F)|Reste]
    ;   Opts = Opts0
    ).

exiger(Opts, Cle) :-
    T =.. [Cle, _],
    (   memberchk(T, Opts) -> true
    ;   throw(error(existence_error(option, Cle), context(main/0, 'option obligatoire (voir l''en-tête de construire_table.pl)')))
    ).
