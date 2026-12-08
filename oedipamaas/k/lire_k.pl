:- encoding(utf8).
/*  La lecture sûre d'un fichier de K (docs/SPECIFICATION_K.md, § 6.3 ; INV-C2).

    Un fichier de K est une suite de termes Prolog, un par énoncé, écrits avec quotation. Le lecteur :
    - n'utilise jamais `consult` ni `load_files` : il lit avec `read_term/3` et rien ne s'exécute ;
    - lit dans un module sans aucun opérateur : une directive (`:- ...`), un opérateur infixe ou préfixe, une chaîne
      « ... » sont des erreurs de syntaxe ;
    - n'accepte que la liste de foncteurs, d'arités et de types déclarée par format_k.pl pour le fichier ; tout autre
      terme, toute variable, toute arité fausse est refusé ;
    - décode en utf8, sans dépendre de la locale, et ne lit pas une source dont l'empreinte a changé en route
      (lire_flux/3) ;
    - s'arrête à la première erreur : `error(k_lecture('INV-C2', fichier(F), Detail), _)`, code de sortie 2.

    lire_termes(+Fichier, +Schema, -Termes)  Schema : k | manifeste | violations | config | jugements  */
:- module(lire_k, [ lire_termes/3, lire_termes_texte/4, lire_fichier_k/3, fichier_egal_aux_termes/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(format_k).
:- use_module(flux).

:- dynamic sans_operateurs_pret/0.

% Le module de lecture : tous les opérateurs de `system` y sont mis à la priorité 0 (la virgule et la barre, que la
% syntaxe de base impose, restent des séparateurs : un terme `a,b` hors d'une liste ou d'un argument est refusé plus
% bas, faute de schéma).
preparer_module :-
    (   sans_operateurs_pret -> true
    ;   forall(( current_op(P, T, N), P > 0, N \== ',', N \== '|', N \== '[]', N \== '{}' ),
               catch(op(0, T, k_lecture_sans_operateurs:N), _, true)),
        assertz(sans_operateurs_pret)
    ).

lire_termes(Fichier, Schema, Termes) :-
    preparer_module,
    (   exists_file(Fichier) -> true
    ;   throw(error(k_lecture('INV-C2', fichier(Fichier), 'fichier introuvable'), _))
    ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8), eof_action(eof_code)]),
                       lire_flux_termes(S, Fichier, Schema, Termes),
                       close(S)).

%!  lire_termes_texte(+Texte, +Nom, +Schema, -Termes)  même contrôle sur un texte déjà en mémoire (tests)
lire_termes_texte(Texte, Nom, Schema, Termes) :-
    preparer_module,
    setup_call_cleanup(open_string(Texte, S), lire_flux_termes(S, Nom, Schema, Termes), close(S)).

lire_flux_termes(S, Nom, Schema, Termes) :-
    lire_suite(S, Nom, Schema, Termes).

lire_suite(S, Nom, Schema, Termes) :-
    sauter_blancs(S),
    (   peek_char(S, end_of_file)
    ->  Termes = []                         % la vraie fin du fichier
    ;   lire_un_terme(S, Nom, Schema, Termes)
    ).

% un terme `end_of_file.` au milieu d'un fichier n'est pas une fin de fichier : c'est une erreur (la suite serait perdue
% sans trace) ; la vraie fin est reconnue avant de lire, après les blancs et les commentaires
sauter_blancs(S) :-
    peek_char(S, C),
    (   C == end_of_file -> true
    ;   char_type(C, space) -> get_char(S, _), sauter_blancs(S)
    ;   C == '%' -> lire_jusqu_a_la_fin_de_ligne(S), sauter_blancs(S)
    ;   C == '/', peek_string(S, 2, "/*") -> get_char(S, _), get_char(S, _), sauter_commentaire(S), sauter_blancs(S)
    ;   true
    ).
lire_jusqu_a_la_fin_de_ligne(S) :- get_char(S, C), ( ( C == '\n' ; C == end_of_file ) -> true ; lire_jusqu_a_la_fin_de_ligne(S) ).
sauter_commentaire(S) :-
    get_char(S, C),
    (   C == end_of_file -> true
    ;   C == '*', peek_char(S, '/') -> get_char(S, _)
    ;   sauter_commentaire(S)
    ).

lire_un_terme(S, Nom, Schema, Termes) :-
    lire_terme_valide(S, Nom, Schema, T),
    Termes = [T|Reste],
    lire_suite(S, Nom, Schema, Reste).

% un terme du flux, lu et contrôlé (syntaxe, schéma) : les erreurs sont celles de la lecture du fichier entier
lire_terme_valide(S, Nom, Schema, T) :-
    catch(read_term(S, T, [module(k_lecture_sans_operateurs), syntax_errors(error), var_prefix(false)]),
          E, ( raison(E, R), throw(error(k_lecture('INV-C2', fichier(Nom), syntaxe(R)), _)) )),
    (   T == end_of_file
    ->  throw(error(k_lecture('INV-C2', fichier(Nom), end_of_file_au_milieu_du_fichier), _))
    ;   terme_valide(Schema, T, Err),
        (   Err == [] -> true
        ;   line_count(S, L),
            throw(error(k_lecture('INV-C2', fichier(Nom), refus(Err, vers_la_ligne(L))), _))
        )
    ).

%!  fichier_egal_aux_termes(+Fichier, +Schema, +Termes)
%   Réussit si les termes du fichier, lus et contrôlés comme par lire_termes/3, sont égaux (==), dans l'ordre, à Termes. C'est
%   `lire_termes(Fichier, Schema, Relus), Relus == Termes` sans garder les termes relus : un à un, comparés au terme attendu et
%   oubliés (la relecture d'un K de plusieurs millions de termes en liste en doublait la mémoire). Une erreur de lecture est
%   levée quel que soit l'endroit de la première différence : le fichier est lu jusqu'au bout.
fichier_egal_aux_termes(Fichier, Schema, Termes) :-
    preparer_module,
    (   exists_file(Fichier) -> true
    ;   throw(error(k_lecture('INV-C2', fichier(Fichier), 'fichier introuvable'), _))
    ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8), eof_action(eof_code)]),
                       comparer_suite(S, Fichier, Schema, Termes, vrai),
                       close(S)).

% (un ramasse-miettes tous les 100 000 termes : chaque terme lu reste dans la pile jusqu'au ramasse-miettes, et sur des millions de termes
% la pile, à sa taille maximale, déborde sans que le ramasse-miettes automatique soit passé)
comparer_suite(S, Nom, Schema, Attendus, Egal) :-
    sauter_blancs(S),
    (   flag(lire_k_comparer, N, N + 1), N mod 100000 =:= 99999 -> garbage_collect ; true ),
    (   peek_char(S, end_of_file)
    ->  Attendus == [], Egal == vrai
    ;   lire_terme_valide(S, Nom, Schema, T),
        (   Egal == vrai, Attendus = [A|Reste], T == A
        ->  comparer_suite(S, Nom, Schema, Reste, vrai)
        ;   comparer_suite(S, Nom, Schema, [], faux)
        )
    ).

raison(error(syntax_error(S), _), S) :- !.
raison(error(E, _), E) :- !.
raison(E, E).

%!  lire_fichier_k(+Fichier, +Schema, -Termes)
%   La lecture d'un fichier de K ou de configuration par le flux durci (flux.pl) : l'empreinte est calculée sur les octets
%   lus, les messages sont des erreurs rattachées au fichier, le décodage est utf8. L'empreinte est enregistrée
%   (fichiers_lus/1).
lire_fichier_k(Fichier, Schema, Termes) :-
    preparer_module,
    lire_flux(fichier(Fichier), [], lire_depuis_flux(Fichier, Schema, T)),
    nb_getval(lire_k_dernier, T0), Termes = T0, T = T0.

lire_depuis_flux(Fichier, Schema, _, S) :-
    lire_suite(S, Fichier, Schema, Termes),
    nb_setval(lire_k_dernier, Termes).
