/*  Lecture du moteur sur des textes : produit les faits `nom(Porteur, Entité, Nom, Passage)` du lecteur C7 et la clé du moteur
    (normaliser_nom/2). Même chemin que la commande (udpipe:analyser_lot, interpretation:interpreter/6, dit_par_le_titre exclu : sans titre).

      (OEDIPAMAAS_DEPOT : la racine du dépôt, par défaut /home/user/oedipamaas)
      export LC_ALL=C.UTF-8 OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
      swipl lire_noms.pl BASE --texte="Saint Jean-Baptiste dans le désert." --langue=fr [--genre=inconnu] [--faits]   (--faits : tous les faits du lecteur sur la sortie d'erreur)
      swipl lire_noms.pl BASE --entree=ENTREE.tsv        # lignes  ID<TAB>LANGUE<TAB>TEXTE  (langue fr|en)

    Sortie (stdout, TSV) : id, langue, entite(tete), nom_brut, cle, dans_une_description_du_noyau(nom/4 complet)
    Aucun repli : une langue autre que fr/en, un texte vide, un lecteur en échec lèvent une erreur.            */
:- initialization(lecture_depart, main).
lecture_depart :- current_prolog_flag(argv, A), lecture_principale(A).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(udpipe)).
:- use_module(socle(interpretation)).
:- use_module(socle(noms_propres)).
:- use_module(library(main)).
:- use_module(library(readutil)).
:- use_module(library(error)).

lecture_principale(Argv) :-
    argv_options(Argv, [Base0|_], Opts),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    oedipamaas:charger_base(Base),
    (   memberchk(entree(F), Opts)
    ->  read_file_to_string(F, Str, []), split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
        forall(member(L, Ls), ( split_string(L, "\t", "", [Id, Lg, Tx]), lire(Id, Lg, Tx, Opts) ))
    ;   memberchk(texte(T), Opts), memberchk(langue(Lg), Opts) -> lire(texte, Lg, T, Opts)
    ;   throw(error(existence_error(option, texte_ou_entree), context(main/1, 'usage : voir l''en-tête')))
    ).

lire(Id, Lg0, Texte0, Opts) :-
    atom_string(Lg, Lg0), must_be(oneof([fr, en]), Lg),
    atom_string(Texte, Texte0), must_be(atom, Texte), Texte \== '',
    ( memberchk(genre(G), Opts) -> true ; G = inconnu ),
    udpipe:analyser_lot([Texte], Lg, [Phrases]),
    (   interpretation:interpreter(Texte, Lg, G, 0, Phrases, Fs) -> true
    ;   throw(error(lecteur_en_echec(Id), _)) ),
    ( memberchk(faits(true), Opts) -> forall(member(F, Fs), format(user_error, "~q~n", [F])) ; true ),
    forall(( member(nom(A, E, Nom, _), Fs), ( memberchk(entite(E, Tete, _), Fs) -> true ; Tete = '-' ) ),
           ( noms_propres:normaliser_nom(Nom, K), format("~w\t~w\t~w\t~w\t~w\t~w~n", [Id, Lg, Tete, Nom, K, A]) )).
