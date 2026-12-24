% Sonde en lecture : charge Iconclass, WordNet, WOLF et definitions_index de la base E11 (aucune écriture dans la base).
:- B = '/home/user/donnees/campagnes_2012/c5_suivante/etats/E11/base',
   forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
          ( atomic_list_concat([B, '/', F], C), load_files(C, [silent(true)]) )),
   atomic_list_concat([B, '/definitions_index.pl'], D), load_files(D, [silent(true)]).
:- prolog_load_context(directory, _),
   load_files('/home/user/oedipamaas/oedipamaas/socle/arbre.pl', [silent(true)]),
   load_files('/home/user/oedipamaas/oedipamaas/socle/compilation.pl', [silent(true)]).
