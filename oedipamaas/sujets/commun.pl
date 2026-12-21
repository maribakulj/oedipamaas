/*  Canal A⁻ des sujets déclarés (docs/CANAL_SUJETS.md) : outils communs.

    Le canal est un processus distinct de la commande de figure (S1) : aucun module de oedipamaas/socle/ ne charge un fichier de ce
    dossier, et ce dossier ne charge ni le noyau, ni le lecteur, ni l'analyseur. Seules dépendances : les bibliothèques de SWI-Prolog.

    - empreintes sha256 (fichier, texte) ;
    - l'écriture JSON à ordre de clés fixé (déterminisme à l'octet, X8) : un objet est obj([Cle-Valeur, ...]), une liste est une
      liste, une chaîne est une chaîne, null, true, false sont des atomes ;
    - la lecture JSONL (une valeur JSON par ligne, lignes vides ignorées) ;
    - le dossier du code et l'empreinte du code du canal (« regles » de versions) ;
    - la protection des entrées (§ 7 ter, D8) : refuser_sorties_sur_entrees/2.
    Pas de repli silencieux : une ligne JSON illisible, un fichier absent, un résultat vide attendu sont des erreurs. */
:- module(canal_sujets_commun,
          [ sha256_fichier/2, sha256_texte/2,
            ecrire_json/2, json_en_chaine/2,
            lire_jsonl/2,
            dossier_du_canal/1, empreinte_du_code/1,
            ecrire_fichier_atomique/2,
            refuser_sorties_sur_entrees/2, sorties_de_commande/2,
            protocole_sujets/1, lire_options/3 ]).
:- encoding(utf8).
:- use_module(library(crypto)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).

:- prolog_load_context(directory, D), assertz(dossier_du_canal_(D)).

dossier_du_canal(D) :- dossier_du_canal_(D).

protocole_sujets("1.0").

sha256_fichier(F, H) :-
    must_be(atom, F),
    (   exists_file(F) -> true ; existence_error(file, F) ),
    crypto_file_hash(F, H0, [algorithm(sha256), encoding(octet)]), atom_string(H0, H).

sha256_texte(T, H) :-
    crypto_data_hash(T, H0, [algorithm(sha256), encoding(utf8)]), atom_string(H0, H).

% empreinte_du_code(-Sha) : la liste « chemin relatif <tab> sha256 » des fichiers du canal chargés dans ce processus
% (le dossier oedipamaas/sujets/), triée, puis son sha256. Vide : erreur (une empreinte du vide ne protège de rien).
empreinte_du_code(Sha) :-
    dossier_du_canal(D), atom_concat(D, '/', Prefixe),
    findall(Rel-H,
            ( source_file(F), atom_concat(Prefixe, Rel, F), \+ sub_atom(Rel, _, _, _, '/'),
              file_name_extension(_, pl, Rel), sha256_fichier(F, H) ),
            Ps0),
    sort(Ps0, Ps),
    (   Ps == [] -> throw(error(existence_error(fichiers_du_canal, D), context(empreinte_du_code/1, 'aucun fichier du canal chargé'))) ; true ),
    foldl([R-H, A0, A]>>format(string(A), "~s~w\t~w~n", [A0, R, H]), Ps, "", Texte),
    sha256_texte(Texte, Sha).

% --- JSON à ordre fixé ---------------------------------------------------------------------------------------------------

ecrire_json(Out, T) :- json_ecrire(T, Out).

json_en_chaine(T, S) :- with_output_to(string(S), json_ecrire(T, current_output)).

json_ecrire(V, _) :- var(V), !, throw(error(instantiation_error, context(ecrire_json/2, 'valeur JSON non instanciée'))).
json_ecrire(obj(Ps), O) :- !, put_char(O, '{'), json_paires(Ps, O, true), put_char(O, '}').
json_ecrire(L, O) :- is_list(L), !, put_char(O, '['), json_elements(L, O, true), put_char(O, ']').
json_ecrire(S, O) :- string(S), !, json_chaine(S, O).
json_ecrire(N, O) :- integer(N), !, write(O, N).
json_ecrire(null, O) :- !, write(O, null).
json_ecrire(true, O) :- !, write(O, true).
json_ecrire(false, O) :- !, write(O, false).
json_ecrire(A, O) :- atom(A), !, atom_string(A, S), json_chaine(S, O).
json_ecrire(T, _) :- throw(error(type_error(valeur_json, T), context(ecrire_json/2, _))).

json_paires([], _, _).
json_paires([K-V|T], O, Premier) :-
    ( Premier == true -> true ; put_char(O, ',') ),
    ( atom(K) ; string(K) ), !,
    json_chaine_texte(K, O), put_char(O, ':'), json_ecrire(V, O),
    json_paires(T, O, false).

json_elements([], _, _).
json_elements([X|T], O, Premier) :-
    ( Premier == true -> true ; put_char(O, ',') ),
    json_ecrire(X, O), json_elements(T, O, false).

json_chaine_texte(K, O) :- ( atom(K) -> atom_string(K, S) ; S = K ), json_chaine(S, O).

json_chaine(S, O) :-
    string_codes(S, Cs), put_char(O, '"'), forall(member(C, Cs), json_code(C, O)), put_char(O, '"').

json_code(0'", O) :- !, write(O, '\\"').
json_code(0'\\, O) :- !, write(O, '\\\\').
json_code(0'\n, O) :- !, write(O, '\\n').
json_code(0'\r, O) :- !, write(O, '\\r').
json_code(0'\t, O) :- !, write(O, '\\t').
json_code(C, O) :- C < 0x20, !, format(O, "\\u~|~`0t~16r~4+", [C]).
json_code(C, O) :- put_code(O, C).

% --- Lecture JSONL ----------------------------------------------------------------------------------------------------------

% lire_jsonl(+Fichier, -Lignes) : Lignes = [ligne(N, Valeur) | ...] (N : numéro de ligne du fichier, à partir de 1) ; une ligne vide
% est ignorée ; une ligne illisible lève error(syntax_error(ligne_json(N)), _).
lire_jsonl(F, Lignes) :-
    must_be(atom, F),
    (   exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes(S, 1, Lignes), close(S)).

lire_lignes(S, N, Ls) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ls = []
    ;   split_string(L, "", " \t\r", [T]),
        N1 is N + 1,
        (   T == "" -> lire_lignes(S, N1, Ls)
        ;   catch(( open_string(T, SL), json_read_dict(SL, V, []), lire_reste(SL), close(SL) ), Err,
                  throw(error(syntax_error(ligne_json(N)), context(lire_jsonl/2, Err)))),
            Ls = [ligne(N, V)|Ls1], lire_lignes(S, N1, Ls1)
        )
    ).

lire_reste(S) :-
    read_string(S, _, R),
    (   split_string(R, "", " \t\r\n", [""]) -> true ; throw(octets_apres_la_valeur_json) ).

% ecrire_fichier_atomique(+Fichier, :Corps) : Corps(Flux) écrit dans Fichier.partiel, puis renommé. Aucun fichier .partiel n'est laissé après
% un échec (§ 7 ter, D16) : si Corps échoue, lève une erreur ou si le renommage échoue, le fichier temporaire est supprimé, puis l'échec ou
% l'erreur est rendu tel quel (jamais masqué). Fichier lui-même n'est touché qu'au renommage.
:- meta_predicate ecrire_fichier_atomique(+, 1).
ecrire_fichier_atomique(F, Corps) :-
    atom_concat(F, '.partiel', Tmp),
    (   catch(ecrire_puis_renommer(F, Tmp, Corps), E, ( supprimer_partiel(Tmp), throw(E) ))
    ->  true
    ;   supprimer_partiel(Tmp), fail
    ).

ecrire_puis_renommer(F, Tmp, Corps) :-
    setup_call_cleanup(open(Tmp, write, O, [encoding(utf8)]), once(call(Corps, O)), close(O)),
    rename_file(Tmp, F).

supprimer_partiel(Tmp) :- ( exists_file(Tmp) -> delete_file(Tmp) ; true ).

% --- Entrées protégées (§ 7 ter, D8) ---------------------------------------------------------------------------------------------

% sorties_de_commande(+Sortie, -Fichiers) : le fichier de sortie d'une commande à manifeste de même nom, leurs fichiers temporaires
% (« .partiel », voir ecrire_fichier_atomique/2 et les commandes) : tout ce que la commande peut écrire ou renommer.
sorties_de_commande(Sortie, [Sortie, P1, M, P2]) :-
    atom_concat(Sortie, '.partiel', P1),
    atom_concat(Sortie, '.manifeste.json', M),
    atom_concat(M, '.partiel', P2).

% refuser_sorties_sur_entrees(+Entrees, +Sorties) : une sortie dont le chemin réel (same_file/2 : chemins absolus, liens symboliques,
% liens physiques) est celui d'une entrée est refusée : error(permission_error(ecrire, entree, Sortie), _), avant toute écriture
% (code de sortie 2 des commandes). Une entrée absente n'est pas ce contrôle : sa lecture échoue plus loin avec son propre message.
refuser_sorties_sur_entrees(Entrees, Sorties) :-
    forall(( member(Sortie, Sorties), member(Entree, Entrees) ),
           (   sortie_est_entree(Sortie, Entree)
           ->  throw(error(permission_error(ecrire, entree, Sortie),
                           context(refuser_sorties_sur_entrees/2, 'une sortie ne peut pas être une entrée (même fichier)')))
           ;   true
           )).

sortie_est_entree(Sortie, Entree) :-
    (   exists_file(Entree) -> same_file(Sortie, Entree) ; fail ).

% --- Options de la ligne de commande ------------------------------------------------------------------------------------------

% lire_options(+Argv, +Cles, -Opts) : chaque option est `--cle valeur` ou `--cle=valeur` (les tirets de la clé deviennent des
% soulignés : --extrait-l2 -> extrait_l2) ; Cles : les clés connues (atomes) ; Opts : [cle(ValeurAtome), ...] dans l'ordre. Une clé
% inconnue, une valeur manquante, une clé répétée, un argument positionnel sont des erreurs (domain_error(...)).
lire_options(Argv, Cles, Opts) :-
    lire_options_(Argv, Cles, [], Opts).

lire_options_([], _, Acc, Opts) :- reverse(Acc, Opts).
lire_options_([A|T], Cles, Acc, Opts) :-
    (   atom_concat('--', Reste, A), Reste \== ''
    ->  (   sub_atom(Reste, Av, _, Ap, '='), Av > 0
        ->  sub_atom(Reste, 0, Av, _, K0), B is Av + 1, sub_atom(Reste, B, Ap, 0, V), T1 = T
        ;   K0 = Reste, ( T = [V|T1] -> true ; throw(error(domain_error(valeur_de_l_option, A), context(lire_options/3, 'valeur manquante'))) )
        ),
        atomic_list_concat(Parts, '-', K0), atomic_list_concat(Parts, '_', K),
        (   memberchk(K, Cles) -> true ; throw(error(domain_error(option_connue, A), context(lire_options/3, Cles))) ),
        Opt =.. [K, V],
        (   member(O, Acc), functor(O, K, 1) -> throw(error(domain_error(option_unique, A), context(lire_options/3, _))) ; true ),
        lire_options_(T1, Cles, [Opt|Acc], Opts)
    ;   throw(error(domain_error(argument_positionnel, A), context(lire_options/3, 'seules les options --cle valeur sont connues')))
    ).
