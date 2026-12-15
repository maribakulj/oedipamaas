% Sonde de développement de S1 (clés importées) : swipl helen_dev.pl RACINE BASE NOTATION... ; une ligne par (notation, langue) :
% ligne(N, L, Statut, Raisons). Charge la base comme test_compilation_fidelite.pl (charger_base, puis les trois fichiers).
:- initialization(main, main).
cf(Base, F) :- ( atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, []) ; atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, []) ).
main([Racine, Base|Ns]) :-
    atom_concat(Racine, '/oedipamaas/socle', Socle), asserta(user:file_search_path(socle, Socle)),
    use_module(socle(oedipamaas)),
    oedipamaas:charger_base(Base), forall(member(F, [ressources, libelles_lus, definitions_index]), cf(Base, F)),
    use_module(socle(requetes_iconclass)),
    fidelite:charger_registre_de_la_base(Base),
    forall(( member(N, Ns), member(L, [en, fr]) ),
           ( requetes_iconclass:compiler_avec_voisins(N, L, compilation(_, _, _, _, _, St, Rs, _)),
             write_term(ligne(N, L, St, Rs), [quoted(true)]), write('.'), nl )).
