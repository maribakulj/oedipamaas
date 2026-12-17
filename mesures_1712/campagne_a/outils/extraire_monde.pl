:- encoding(utf8).
% Extrait ksa_monde/3 (valeurs sémantiques attendues pour O2, écrites par A1 avant toute exécution) de ksa_cas.pl, en JSONL. Lecture seule.
:- use_module(library(json)).

main :-
    current_prolog_flag(argv, [Fichier, Sortie]),
    load_files(Fichier, [encoding(utf8), silent(true)]),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        forall(user:ksa_monde(Id, Pi, V), ( json_write_dict(S, _{id: Id, pi: Pi, valeur: V}, [width(0)]), nl(S) )),
        close(S)).
