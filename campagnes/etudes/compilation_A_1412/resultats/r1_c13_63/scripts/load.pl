% usage: swipl load.pl BASE GOALFILE
:- initialization(main, main).
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-compil-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
main :-
    current_prolog_flag(argv, [Base, Goal|_]),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(requetes_iconclass)),
    use_module(socle(fidelite)),
    consult(Goal),
    user:go.
