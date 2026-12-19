% une notation d'une section à lettres doublées : une lettre majuscule répétée après la division (« 31AA4631 »,
% « 25FF711(…) », « 11HH(BARBARA)32 »)
lettres_doublees(N) :- atom_codes(N, Cs), append(_, [A, A|_], Cs), code_type(A, upper), \+ code_type(A, digit(_)),
    append(Av, [A, A|_], Cs), \+ ( member(X, Av), X == 0'( ), !.

