% usage: swipl loadx.pl SOCLE BASE GOALFILE
:- initialization(main, main).
main :-
    current_prolog_flag(argv, [Socle, Base, Goal|_]),
    asserta(user:file_search_path(socle, Socle)),
    use_module(socle(oedipamaas)),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(requetes_iconclass)),
    consult(Goal),
    user:go.
