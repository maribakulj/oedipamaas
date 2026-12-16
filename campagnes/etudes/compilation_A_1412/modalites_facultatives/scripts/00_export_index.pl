% Exporte l'index des requêtes compilées en TSV (lecture seule ; ne charge ni K ni le noyau).
% Usage : swipl -q -g main -t halt 00_export_index.pl -- INDEX.pl SORTIE.tsv
:- initialization(main, main).
main(Argv) :-
    Argv = [In, Out],
    open(In, read, S, [encoding(utf8)]),
    open(Out, write, O, [encoding(utf8)]),
    read_term(S, T0, [module(user)]),   % :- module
    ( T0 = (:- _) -> true ; true ),
    loop(S, O),
    close(S), close(O).
loop(S, O) :-
    catch(read_term(S, T, [module(user)]), E, (print_message(error, E), T = erreur)),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Ra, Fa)
    ->  format(O, "~q\t~q\t~q\t", [N, L, Ty]),
        wc(O, Su), format(O, "\t", []), wc(O, Ne), format(O, "\t~q\t", [St]),
        wc(O, Ra), format(O, "\t", []), wc(O, Fa), format(O, "~n", []),
        loop(S, O)
    ;   loop(S, O)
    ).
wc(O, T) :- write_term(O, T, [quoted(true), ignore_ops(true), spacing(next_argument)]).
