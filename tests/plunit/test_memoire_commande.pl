/*  La commande ne perd pas un lot quand une ligne de sortie est trop grande pour la mémoire (docs/MEMOIRE_COMMANDE.md).

    Rejeu E11 (23/12) : sous --stack-limit=3g, six lots de 40 à 50 documents ont été perdus (code 2, aucune ligne publiée), soit en
    relisant le JSON d'une ligne de sortie pour la valider (valider_ligne/4 ; lignes jusqu'à 103 Mo), soit en hachant le fichier de
    sortie pour le manifeste (sha256_du_fichier/2, 601 Mo). Ces tests vérifient, sans base ni K :
      - le hachage est celui des octets du fichier, et ne grossit pas la pile avec le fichier ;
      - la relecture d'une ligne (atom_json_dict_ecrit/2) donne le même dict qu'avant (atom_json_dict/3 sur le texte écrit) ;
      - une ligne qui épuise la mémoire pendant sa validation devient une erreur_interne du document, qui le dit : rien n'est perdu
        en silence, et l'exception ne sort pas de valider_ligne/4.
    Les versions d'une ligne sont reprises de la première ligne de tests/donnees_flux/sortie_reference_texte.jsonl.gz (protocole 1.2),
    complétées de versions.marqueurs_recit (protocole 1.5), de versions.k_rangs (protocole 1.7), de versions.second_rang (1.8) et de
    versions.politique (1.9 : la politique chargée, son empreinte calculée). */
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(zlib)).
:- use_module(library(crypto)).
:- use_module(library(lists)).
:- encoding(utf8).

ici(D) :- source_file(ici(_), F), file_directory_name(F, D).

versions_de_reference(Vs) :-
    ici(D), atom_concat(D, '/../donnees_flux/sortie_reference_texte.jsonl.gz', F),
    setup_call_cleanup(gzopen(F, read, S, [encoding(utf8)]), read_line_to_string(S, L), close(S)),
    atom_json_dict(L, J, []), marqueurs_recit:descripteur_m(Mr), sortie_noyau:politique_du_noyau(Politique),
    Vs = J.versions.put(marqueurs_recit, Mr).put(k_rangs, "absents").put(second_rang, "sans_objet").put(politique, Politique).

ctx(_{raisonneur: noyau}).

% une chaîne de 2^N fois S, construite sans liste de codes
doubler(0, S, S) :- !.
doubler(N, S0, S) :- string_concat(S0, S0, S1), N1 is N - 1, doubler(N1, S1, S).

:- begin_tests(memoire_commande).

test(hachage_du_fichier) :-
    tmp_file_stream(binary, F, S), forall(between(1, 20000, I), format(S, "ligne ~d, é~n", [I])), close(S),
    oedipamaas:sha256_du_fichier(F, H),
    setup_call_cleanup(open(F, read, In, [type(binary)]), read_string(In, _, Octets), close(In)),
    crypto_data_hash(Octets, H0, [algorithm(sha256), encoding(octet)]),
    delete_file(F),
    assertion(H == H0).

% un fichier de 64 Mo haché dans un fil dont la pile est limitée à 32 Mo : la mémoire du hachage ne dépend pas de la taille du fichier.
% (L'ancien hachage, par blocs lus en Prolog, passe aussi ce test : son débordement du rejeu E11, à 17 780 cadres sous un global de
% 2 Go, n'a pas été reproduit seul ; la bibliothèque, en C, n'emploie pas les piles de Prolog.)
test(hachage_sans_pile) :-
    tmp_file_stream(binary, F, S), length(L, 65536), maplist(=(0'a), L), atom_codes(A, L),
    forall(between(1, 1024, _), write(S, A)), close(S),
    thread_create(oedipamaas:sha256_du_fichier(F, _), Id, [stack_limit(33554432)]), thread_join(Id, Etat),
    delete_file(F),
    assertion(Etat == true).

test(relecture_identique) :-
    versions_de_reference(Vs), ctx(Ctx),
    oedipamaas:ligne_en_erreur(Ctx, Vs, "d1", erreur_interne, null, "message « accentué » ; \"guillemets\" \\ et \u00e9", L),
    oedipamaas:atom_json_dict_ecrit(L, D1),
    with_output_to(string(T), json_write_dict(current_output, L, [width(0)])), atom_json_dict(T, D0, []),
    assertion(D1 == D0).

% une ligne de 16 Mo (un message d'erreur géant) validée dans un fil limité à 64 Mo : la relecture déborde ; la ligne rendue est une
% erreur_interne du même document, courte et conforme, et valider_ligne/4 réussit
test(ligne_trop_grande_signalee) :-
    versions_de_reference(Vs), ctx(Ctx),
    thread_create(( doubler(24, "x", Gros),
                    oedipamaas:ligne_en_erreur(Ctx, Vs, "d-gros", erreur_interne, null, Gros, L0),
                    oedipamaas:valider_ligne(Ctx, Vs, L0, L),
                    oedipamaas:atom_json_dict_ecrit(L, J), oedipamaas:valider_sortie(J, Es),
                    thread_exit(r(J.document, J.erreur.code, J.erreur.message, Es)) ),
                  Id, [stack_limit(67108864)]),
    thread_join(Id, Etat),
    assertion(Etat = exited(r(_, _, _, _))),
    Etat = exited(r(Doc, Code, Msg, Es)),
    assertion(Doc == "d-gros"), assertion(Code == "erreur_interne"), assertion(Es == []),
    assertion(sub_string(Msg, _, _, _, "ressources épuisées")),
    string_length(Msg, N), assertion(N < 1000).

:- end_tests(memoire_commande).
