/*  Le renforcement de la condition suffisante (F-28, Q1 ; docs/RENFORCEMENT_SUFFISANTE.md, § 2, R1 à R7).

    Une compilation « compilee » dont la suffisante exige plus que le libellé peut le dire par la note renforcee(Regle) :
    la note ne rend pas la compilation partielle (R1), mais elle plafonne le code à « etablissable » (R4, codage.pl) et le
    validateur refuse un code « etabli » qui la porte (R5, protocole.pl). Il n'y a pas de nouveau statut (R6).

    Le registre (R2). regle_de_renforcement(Regle, Preuve, Revue) : la liste des règles de renforcement.
        Regle   un atome, le nom de la règle (le seul argument de la note renforcee/1)
        Preuve  le chemin, relatif à la racine du dépôt, du document qui écrit la preuve de Q_s ⊑ Φ pour toute lecture
                admissible du libellé, et celle que la nécessaire n'exige rien de plus que Φ (INV-NEC)
        Revue   la référence non vide de la revue ciblée de cette preuve (document ou section)
    LE REGISTRE EST VIDE : aucune règle de renforcement n'existe encore. Choix : le prédicat est déclaré dynamic, sans
    aucune clause. Une règle s'ajoute en écrivant un fait ici, sous les conditions de F-4 (docs/RENFORCEMENT_SUFFISANTE.md,
    § 2, R2) ; un test injecte un registre d'essai avec assertz/1 et le retire avec retractall/1 (renforcement:
    regle_de_renforcement/3), sans rien recharger. Aucun autre code n'y écrit. Le contrôle de la liste fermée est
    controler_registre/0,1, que la CI et les tests appellent.

    note_de_renforcement(?Raison)     Raison est une note renforcee(Regle) (la forme ; le nom n'est pas contrôlé ici)
    raison_renforcee(+Raison)         Raison est une note renforcee(_), sous forme de terme ou, dans les sorties JSON (index relu,
                                      COMPILEES.json, sortie du noyau), de chaîne « ~q » qui commence par « renforcee( » (la
                                      reconnaissance de protocole.pl, R5). R4 bis : le plafond de codage.pl l'emploie
    note_de_compilation(?Raison)      une note de compilation : une note d'analyse (analyse_corrigee:note/1, la liste fermée de
                                      l'analyse corrigée, inchangée) ou une note de renforcement. C'est le prédicat que
                                      requetes_iconclass.pl et outils/bancs/adaptateur_scene.pl appliquent pour décider qu'une raison
                                      ne rend pas la compilation partielle
    controler_raisons(+Raisons)       R3 : lève error(renforcement(regle_hors_registre(R)), context(renforcement:controler_raisons/1, _))
                                      si une raison est renforcee(R) avec R hors registre (R non atome compris) ; réussit sinon
    controler_compilations(+Compilations)  R3 : controler_raisons/1 sur les raisons de CHAQUE compilation(_, _, _, _, _, _, Raisons, _) d'une liste. Les
                                      étapes d'ensemble (C8/C9, C14, lot 2 : fidelite:corriger_voisinage/3, corriger_defauts/2,
                                      corriger_lot2/2) peuvent ajouter des raisons que compiler/3 n'a pas vues : la liste FINALE est contrôlée avant
                                      toute écriture (compiler_tout.pl, avant l'ouverture de l'index) et avant de rendre une compilation
                                      (requetes_iconclass:compiler_avec_voisins/3). Un terme qui n'est pas une compilation est une erreur de type
    relancer_si_hors_registre(+E)     R3 bis : relance E si c'est error(renforcement(regle_hors_registre(_)), _), réussit sinon. Le
                                      traitement par lot (outils/requetes/compiler_tout.pl) l'appelle sur toute exception de compiler/3 :
                                      cette erreur arrête le lot, elle ne devient pas une ligne « invalide »
    controler_registre                R3 : lève une exception nommée si le registre est mal formé :
    controler_registre(+Racine)         error(renforcement(preuve_absente(Regle, Preuve)), _)   le fichier Racine/Preuve n'existe pas
                                        error(renforcement(revue_vide(Regle)), _)               la revue est vide
                                        error(renforcement(regle_mal_formee(Regle, Preuve, Revue)), _)  un type faux, ou un nom de règle hors [a-z][a-z0-9_]*
                                        error(renforcement(preuve_hors_depot(Regle, Preuve)), _)  la preuve est un chemin absolu ou a un
                                                                                              segment « .. » (R3 bis)
                                        error(renforcement(regle_en_double(Regle)), _)
                                      Racine : la racine du dépôt ; sans elle, celle de ce fichier (deux niveaux au-dessus de socle/)
    part_compilee(+Raisons, -Part)    R7 étendu (L2, § 5 ter) : LE prédicat qui classe une compilation « compilee » d'après ses raisons : Part vaut
                                      equivalente (aucune note renforcee) ou renforcee(Regles) (Regles : les règles des notes renforcee(_),
                                      triées, sans doublon). Raisons : des termes (index) ou des chaînes « ~q » (sorties JSON) ; ce n'est
                                      pas une liste : erreur de type. comptes_de_compilee/2 et la raison d'exploitabilité
                                      (sortie_noyau.pl, L1) l'emploient ; les outils en Python appliquent la même règle (note présente ⇒ renforcée)
    comptes_de_compilee(+Compilations, -Comptes)    R7 : Comptes = comptes(Equivalentes, Renforcees, ParRegle). Equivalentes et
                                      Renforcees : des paires Langue-Nombre (en et fr toujours présentes, 0 compris) ; ParRegle : des
                                      triplets Regle-Langue-Nombre. Une compilation « compilee » est renforcée si une de ses raisons est
                                      renforcee(_) ; les autres statuts ne sont pas comptés
    afficher_comptes_de_compilee(+Flux, +Comptes)   les écrit avec le total (équivalentes + renforcées), la part renforcée toujours affichée,
                                      même nulle
*/
:- module(renforcement, [ regle_de_renforcement/3, note_de_renforcement/1, raison_renforcee/1, note_de_compilation/1,
                          controler_raisons/1, controler_compilations/1, relancer_si_hors_registre/1, controler_registre/0, controler_registre/1,
                          part_compilee/2, comptes_de_compilee/2, afficher_comptes_de_compilee/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(aggregate)).
:- use_module(analyse_corrigee, []).

:- dynamic regle_de_renforcement/3.
:- discontiguous regle_de_renforcement/3.

% Première règle inscrite (26/12) : la conjonction d'une coordination « and/et/& » d'un libellé de classe ou de genre
% implique la lecture de langue et la convention d'union (hypothèse Q-A) ; domaine et exclusions dans la preuve.
regle_de_renforcement(coordination_de_classe, 'docs/preuves/COORDINATION_DE_CLASSE.md', 'docs/revues/COORDINATION_DE_CLASSE.md').

% la racine du dépôt : deux niveaux au-dessus de oedipamaas/socle/ (fixée au chargement)
:- dynamic racine_du_depot/1.
:- prolog_load_context(directory, D),
   absolute_file_name('../..', R, [relative_to(D), file_type(directory)]),
   asserta(racine_du_depot(R)).

% --- R1 : la note ----------------------------------------------------------------------------------------------------

note_de_renforcement(renforcee(_)).

% une note sous forme de terme, ou de chaîne (sorties JSON : « ~q » du terme, qui commence par « renforcee( » ; protocole.pl, R5)
raison_renforcee(R) :- nonvar(R), note_de_renforcement(R), !.
raison_renforcee(R) :- string(R), sub_string(R, 0, _, _, "renforcee("), !.

% une note d'analyse corrigée, ou de renforcement : jamais une raison de statut
note_de_compilation(R) :- analyse_corrigee:note(R).
note_de_compilation(R) :- note_de_renforcement(R).

% --- R3 : pas de repli silencieux -------------------------------------------------------------------------------------

controler_raisons(Raisons) :-
    must_be(list, Raisons),
    (   member(R, Raisons), nonvar(R), R = renforcee(Regle), \+ ( atom(Regle), regle_de_renforcement(Regle, _, _) )
    ->  throw(error(renforcement(regle_hors_registre(Regle)), context(renforcement:controler_raisons/1, _)))
    ;   true
    ).

controler_compilations(Compilations) :-
    must_be(list, Compilations),
    forall(member(C, Compilations),
           (   nonvar(C), C = compilation(_, _, _, _, _, _, Raisons, _)
           ->  controler_raisons(Raisons)
           ;   type_error(compilation, C)
           )).

relancer_si_hors_registre(E) :-
    (   nonvar(E), E = error(renforcement(regle_hors_registre(_)), _) -> throw(E) ; true ).

controler_registre :- racine_du_depot(R), !, controler_registre(R).

controler_registre(Racine) :-
    must_be(atom, Racine),
    findall(r(Regle, Preuve, Revue), regle_de_renforcement(Regle, Preuve, Revue), Regles),
    forall(member(r(Regle, Preuve, Revue), Regles), controler_regle(Racine, Regle, Preuve, Revue)),
    findall(Regle, member(r(Regle, _, _), Regles), Noms), msort(Noms, Tries),
    (   append(_, [X, X|_], Tries) -> erreur_de_registre(regle_en_double(X)) ; true ).

controler_regle(Racine, Regle, Preuve, Revue) :-
    (   nom_de_regle(Regle), atom(Preuve), ( atom(Revue) ; string(Revue) ) -> true     % le nom : [a-z][a-z0-9_]* (§ 5 ter)
    ;   erreur_de_registre(regle_mal_formee(Regle, Preuve, Revue))
    ),
    (   vide(Revue) -> erreur_de_registre(revue_vide(Regle)) ; true ),
    (   vide(Preuve) -> erreur_de_registre(preuve_absente(Regle, Preuve)) ; true ),
    (   preuve_hors_depot(Preuve) -> erreur_de_registre(preuve_hors_depot(Regle, Preuve)) ; true ),   % R3 bis
    directory_file_path(Racine, Preuve, F),
    (   exists_file(F) -> true ; erreur_de_registre(preuve_absente(Regle, Preuve)) ).

% R3 bis : un chemin absolu, ou qui a un segment « .. », sort du dépôt
preuve_hors_depot(Preuve) :-
    (   is_absolute_file_name(Preuve) -> true
    ;   atomic_list_concat(Segments, '/', Preuve), memberchk('..', Segments)
    ), !.

vide(X) :- ( atom(X) -> atom_length(X, 0) ; string(X) -> string_length(X, 0) ; X == [] ), !.
vide(X) :- ( atom(X) ; string(X) ), split_string(X, "", " \t\n\r", [""]).

erreur_de_registre(Terme) :- throw(error(renforcement(Terme), context(renforcement:controler_registre/1, _))).

% --- R7 : les mesures -------------------------------------------------------------------------------------------------

% part_compilee(+Raisons, -Part) : L2 (docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter), la part d'une compilation « compilee » d'après ses raisons.
% equivalente : aucune note renforcee(_) ; renforcee(Regles) : au moins une, Regles = les règles de ces notes, triées (sort/2 : sans doublon).
% Une note bien formée est renforcee(R), d'arité 1, R un atome dont le nom s'écrit [a-z][a-z0-9_]* (nom_de_regle/1) ; sa forme chaîne (sorties JSON) est exactement « ~q » de ce terme. Toute
% autre raison dont le foncteur (terme) ou le préfixe (chaîne : « renforcee » seul, ou « renforcee( ») est renforcee est MAL FORMÉE : elle lève
% domain_error(note_renforcee, Raison), sous ses deux formes, jamais « equivalente » ni ignorée (§ 5 ter, « Note mal formée »). Des raisons qui
% ne sont pas une liste sont une erreur de type (must_be/2).
part_compilee(Raisons, Part) :-
    must_be(list, Raisons),
    findall(Regle, ( member(R, Raisons), regle_de_la_note(R, Regle) ), Regles0),
    (   Regles0 == [] -> Part = equivalente
    ;   sort(Regles0, Regles), Part = renforcee(Regles)
    ).

% regle_de_la_note(+Raison, -Regle) : Raison est une note renforcee(Regle) bien formée (terme ou chaîne) ; échoue pour toute raison qui n'est pas
% de la famille renforcee ; lève domain_error(note_renforcee, Raison) pour une raison de cette famille qui est mal formée
regle_de_la_note(R, Regle) :-
    nonvar(R),
    famille_renforcee(R), !,
    (   string(R) -> note_en_chaine(R, T) ; T = R ),
    (   T = renforcee(Regle), nom_de_regle(Regle) -> true
    ;   note_mal_formee(R)
    ).

% nom_de_regle(+X) : X est un atome dont le nom s'écrit [a-z][a-z0-9_]* (le motif du nom d'une règle, § 5 ter ; Python applique le même)
nom_de_regle(X) :-
    atom(X), atom_codes(X, [C|Cs]), code_type(C, lower), C < 128,
    forall(member(D, Cs), ( ( between(0'a, 0'z, D) ; between(0'0, 0'9, D) ; D =:= 0'_ ) )).

% famille_renforcee(+Raison) : le foncteur est renforcee (tout arité, atome seul compris), ou la chaîne est « renforcee » ou commence par « renforcee( »
famille_renforcee(R) :- atom(R), !, R == renforcee.
famille_renforcee(R) :- compound(R), !, compound_name_arity(R, renforcee, _).
famille_renforcee(R) :- string(R), ( R == "renforcee" -> true ; sub_string(R, 0, _, _, "renforcee(") ).

% note_en_chaine(+Chaine, -Terme) : la chaîne se relit en un terme, et s'écrit « ~q » exactement comme elle est ; sinon, mal formée
note_en_chaine(S, T) :-
    (   catch(term_string(T0, S), _, fail), format(string(S2), "~q", [T0]), S2 == S -> T = T0
    ;   note_mal_formee(S)
    ).

note_mal_formee(R) :- throw(error(domain_error(note_renforcee, R), context(renforcement:part_compilee/2, _))).

% comptes_de_compilee(+Compilations, -comptes(Equivalentes, Renforcees, ParRegle)) : les compilations « compilee » seules ;
% Equivalentes et Renforcees : des paires Langue-Nombre (en et fr toujours présentes, 0 compris) ; ParRegle : des triplets
% Regle-Langue-Nombre, une règle comptant une fois par ligne qui la porte. La part de chaque ligne est part_compilee/2 (L2).
comptes_de_compilee(Cs, comptes(Equivalentes, Renforcees, ParRegle)) :-
    must_be(list, Cs),
    findall(L-P, ( member(compilation(_, L, _, _, _, compilee, Rs, _), Cs), part_compilee(Rs, P) ), Compilees),
    findall(L, member(L-_, Compilees), Ls0), append([en, fr], Ls0, Ls1), sort(Ls1, Langues),
    findall(L-N, ( member(L, Langues), aggregate_all(count, member(L-equivalente, Compilees), N) ), Equivalentes),
    findall(L-N, ( member(L, Langues), aggregate_all(count, member(L-renforcee(_), Compilees), N) ), Renforcees),
    findall(Regle, ( member(_-renforcee(Rg), Compilees), member(Regle, Rg) ), Regles0), sort(Regles0, Regles),
    findall(Regle-L-N, ( member(Regle, Regles), member(L, Langues),
                         aggregate_all(count, ( member(L-renforcee(Rg), Compilees), memberchk(Regle, Rg) ), N) ),
            ParRegle).

% afficher_comptes_de_compilee(+Flux, +Comptes) : une ligne par langue, avec le total, les deux parts et la part renforcée toujours affichée (0 compris), puis les
% renforcées par règle (« aucune » si le registre est vide ou si aucune ligne ne porte de règle)
afficher_comptes_de_compilee(S, comptes(Equivalentes, Renforcees, ParRegle)) :-
    forall(member(L-Ne, Equivalentes),
           (   memberchk(L-Nr, Renforcees), T is Ne + Nr,
               (   T =:= 0 -> Part = 0.0 ; Part is 100.0 * Nr / T ),
               format(S, "compilee (~w) : ~d au total, ~d equivalentes, ~d renforcees (part renforcee : ~1f %)~n", [L, T, Ne, Nr, Part]) )),
    (   ParRegle == []
    ->  format(S, "compilee renforcees, par regle : aucune~n", [])
    ;   forall(member(Regle-L-N, ParRegle), format(S, "compilee renforcees, par regle : ~w (~w) : ~d~n", [Regle, L, N]))
    ).
