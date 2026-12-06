:- encoding(utf8).
/*  La clé du noyau pour un nom propre (docs/NOYAU.md, § 2 ; docs/SPECIFICATION_K.md, § 4) : la normalisation historique,
    `normaliser_nom` de oedipamaas/socle/noms_propres.pl, figée pour T1/T2. Ce module la charge avec l'option
    `encoding(utf8)` : la table des accents de ce fichier du socle ne dépend ainsi pas de la locale du processus (aucun
    drapeau global n'est changé). Si le socle l'a déjà chargé, son chargement est celui qui sert.  */
:- module(cle_noyau, [ cle_de_nom/2 ]).
:- prolog_load_context(directory, D), directory_file_path(D, '../socle/noms_propres', F),
   load_files(F, [encoding(utf8), if(not_loaded), imports([normaliser_nom/2])]).

%!  cle_de_nom(+Nom, -Cle)
cle_de_nom(Nom, Cle) :- atom(Nom), noms_propres:normaliser_nom(Nom, Cle).
