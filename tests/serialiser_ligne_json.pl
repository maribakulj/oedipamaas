/*  Auxiliaire de tests/projection_1_3_vers_1_2.py : réécrit, un par ligne, des objets JSON lus sur l'entrée standard EXACTEMENT comme la
    commande écrit une ligne de sortie (oedipamaas/socle/oedipamaas.pl, ecrire_ligne/2 : json_fixe_ecrire(Out, L, [width(0)]), nl), pour que la
    comparaison à une référence se fasse octet pour octet, et non sur des objets.

        swipl tests/serialiser_ligne_json.pl < lignes.jsonl > relues.jsonl

    L'écrivain est celui de la commande (socle/json_fixe.pl) : la mise en forme ne dépend pas de la version de SWI-Prolog.
    L'ordre des clés est celui de json_fixe_ecrire/3 (l'ordre standard des clés d'un dict) : celui de la commande, qui écrit des dicts.
    Aucun repli : une ligne qui n'est pas un objet JSON est une erreur (code de sortie non nul). */
:- use_module(library(json)).
:- use_module('../oedipamaas/socle/json_fixe').

:- initialization(principal, main).

principal :-
    set_stream(user_input, encoding(utf8)),
    set_stream(user_output, encoding(utf8)),
    repeat,
        read_line_to_string(user_input, Ligne),
        (   Ligne == end_of_file -> !
        ;   atom_json_dict(Ligne, D, []),
            is_dict(D),
            json_fixe_ecrire(user_output, D, [width(0)]), nl(user_output),
            fail
        ).
