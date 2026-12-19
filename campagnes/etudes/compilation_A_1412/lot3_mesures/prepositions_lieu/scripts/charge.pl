% charge ce qu'il faut pour lecture_corrigee/3, sans K Iconclass (iconclass.qlf n'est PAS chargé)
:- encoding(utf8).
:- use_module('/home/user/oedipamaas-lot2-wt/oedipamaas/socle/requetes_iconclass', []).
:- use_module('/home/user/oedipamaas-lot2-wt/oedipamaas/socle/fidelite', []).
:- use_module(library(filesex)).
charger :-
  B = '/home/user/scratch/prolog-engineer_lot2/base_apres',
  load_files('/home/user/donnees/base/wordnet.qlf', [redefine_module(true)]),
  load_files(B/'ressources.qlf', [redefine_module(true)]),
  load_files(B/'libelles_lus.pl', []),
  use_module('/home/user/oedipamaas-lot2-wt/oedipamaas/socle/morphologie'),
  morphologie:indexer,
  ( current_predicate(iconclass:n/1) -> throw(iconclass_charge) ; true ).
