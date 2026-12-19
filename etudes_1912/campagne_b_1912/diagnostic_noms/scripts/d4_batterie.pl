% D4 : batterie d'entrées de normaliser_nom/2 (cas du dossier de la campagne B et variantes typographiques). swipl d4_batterie.pl
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(noms_propres)).
main(_) :-
    forall(member(N, ['Pâris', 'Paris', 'PÂRIS', 'Jean-Baptiste', 'Jean Baptiste', 'Jean–Baptiste', 'Jean‑Baptiste', 'Joseph d\'Arimathie', 'Joseph d’Arimathie',
                      'Jean\u00a0Baptiste', 'Jean  Baptiste', 'Œdipe', 'Oedipe', 'Ève', 'Eve', 'Île', 'Ile', 'Zoé', 'ZOÉ', 'Müller', 'Ʃ', 'St. Jérôme', 'Jérôme;', 'JÉRÔME', 'Hiéronymus',
                      'Charles-Quint', 'Saül', 'SAÜL', 'Sauṅ']),
           ( noms_propres:normaliser_nom(N, K), format("~q\t~q~n", [N, K]) )).
