/*  Contrefactuel de l'étude de la compilation (lecture seule du dépôt) : pour chaque paire, le statut du noyau sur
    plusieurs variantes de la requête compilée de la définition (la suffisante telle que compilée, la nécessaire), contre le
    même graphe de texte et le même K que la mesure 73f4d38 (c4). Mêmes limites que l'outil. Rien n'est écrit hors de SORTIE.

        swipl contrefactuel.pl BASE ENTREE.json SORTIE.json --k DOSSIER --k-essai   */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-n04-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('/home/user/oedipamaas-n04-wt/outils/noyau/choix_k').

main :-
    current_prolog_flag(argv, [Base, Entree, Sortie|Args]),
    options_k(Args, Opts, Rest),
    ( Rest == [] -> true ; throw(error(usage_incorrect(arguments_inconnus(Rest)), _)) ),
    sortie_neuve(Sortie, Opts),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(codage)), use_module(socle(satisfaction)), use_module(socle(verificateur)),
    use_module(socle(conllu)), use_module(socle(udpipe)), use_module(socle(assertions)),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K),
    lire(Entree, Paires),
    Imax = 1000000000, Tmax = 120,
    findall(La, ( member(P, Paires), atom_string(La, P.langue) ), Ls0), sort(Ls0, Ls),
    findall(J, ( member(La, Ls), findall(P, ( member(P, Paires), atom_string(La, P.langue) ), Ps),
                 lot(La, Ps, K, Imax, Tmax, Js), member(J, Js) ), Js),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), json_write_dict(S, Js, [width(0)]), close(S)),
    length(Js, N), format(user_error, "~d paires~n", [N]).

lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

lot(La, Ps, K, Imax, Tmax, Js) :-
    findall(T, ( member(P, Ps), T = P.description ), Textes),
    length(Textes, NT), format(user_error, "~w : ~d textes~n", [La, NT]),
    udpipe:analyser_lot(Textes, La, Phs),
    findall(J, ( nth1(I, Ps, P), nth1(I, Phs, Phrases),
                 (   catch(paire(K, La, P, Phrases, Imax, Tmax, J0), E, ( print_message(error, E), fail ))
                 ->  J = J0
                 ;   J = _{id: P.id, n: P.n, langue: La, echec: mesure}
                 ),
                 ( I mod 100 =:= 0 -> format(user_error, "~w ~d/~d~n", [La, I, NT]) ; true ) ), Js).

paire(K, La, P, Phrases, Imax, Tmax, J) :-
    atom_string(Lq, P.langue_requete),
    interpretation:interpreter(P.description, La, description, 0, Phrases, Fs),
    dict_pairs(P.variantes, _, Vs),
    findall(Nom-R, ( member(Nom-Str, Vs), term_string(Su, Str), variante(K, La, Lq, Fs, Su, Imax, Tmax, R) ), Rs),
    dict_pairs(Rd, v, Rs),
    J = _{id: P.id, n: P.n, langue: La, langue_requete: Lq, variantes: Rd}.

variante(_, _, _, _, aucune, _, _, _{statut: sans_requete}) :- !.
variante(K, La, Lq, Fs, Su, Imax, Tmax, R) :-
    catch(call_with_inference_limit(satisfaction:satisfaire(K, Fs, Su, [langue_requete(Lq), temps(Tmax)], R0), Imax, I), E, I = erreur(E)),
    (   I == inference_limit_exceeded -> R = _{statut: incomplet}
    ;   I = erreur(E1) -> format(string(Es), "~q", [E1]), R = _{statut: erreur, detail: Es}
    ;   R0 = resultat(Ss, Els, _),
        (   Els = [partiel(Sat, Manq)], memberchk(Ss, [inconnue, incomplet])
        ->  length(Sat, NS), length(Manq, NM),
            findall(Sx, ( member(_-At, Manq), format(string(Sx), "~q", [At]) ), Ms),
            R = _{statut: Ss, satisfaits: NS, manquants: NM, atomes_manquants: Ms}
        ;   R = _{statut: Ss}
        )
    ).
