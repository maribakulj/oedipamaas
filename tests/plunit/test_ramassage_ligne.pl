/*  Les déchets d'un gros document ne font échouer ni la validation de sa ligne ni le hachage de la sortie
    (spécification du 28/12 ; docs/MEMOIRE_COMMANDE.md). Sans base, sans K, sans donnée privée.

    C1 : valider_ligne/4 ramasse les déchets avant l'écriture-relecture JSON de la ligne.
    C2 : sha256_du_fichier/2 les ramasse avant le hachage.
    C3 : la ligne est rendue inchangée ; une ligne qui ne tient pas, même après ramassage, reste une erreur_interne.

    COMMENT LES DÉCHETS SONT FABRIQUÉS (dechets_morts/1). Comme dans le calcul d'un gros document : de grandes structures
    sont VIVANTES au moment d'un passage du ramasse-miettes (garbage_collect/0 en tient lieu), puis meurent. Observé
    (SWI-Prolog 11.0.0 et 11.0.3) : la relecture JSON ou le hachage qui alloue ensuite beaucoup atteint la limite de pile et
    lève resource_error sans que ces morts aient été ramassés ; un ramassage juste avant l'appel l'évite. Aucun drapeau gc
    n'est changé.
    Tout se passe dans un fil à pile de 128 Mio (limite/1), le même procédé à l'échelle réduite que sous 1 Gio.

    TÉMOINS. Le scénario dépend de la politique du ramasse-miettes de SWI-Prolog : les tests « temoin_... » vérifient, sans
    passer par le code testé, que les mêmes déchets font bien échouer la relecture et le hachage nus. S'ils échouent (autre
    version de SWI-Prolog), les tests de non-régression ne prouvent plus rien : il faut les recalibrer, pas les retirer.

    Graine des propriétés : 2812 ; variable : OEDIPAMAAS_GRAINE_RAMASSAGE=N swipl -g run_tests -t halt <ce fichier>. */
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(zlib)).
:- use_module(library(crypto)).
:- use_module(library(memfile)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(random)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

limite(134217728).                  % la pile du fil : 128 Mio
dechets_ligne(75).                  % % de la limite en déchets avant la validation d'une ligne de 1 Mio
dechets_hachage(60).                % % de la limite en déchets avant le hachage d'un fichier de 4 Mio
vivant_du_constat(14).              % % de la limite encore vivants pendant la validation (145 Mo sous 1 Gio au constat)

ici(D) :- source_file(ici(_), F), file_directory_name(F, D).

% comme test_memoire_commande.pl : les versions d'une ligne de la référence du flux, complétées
versions_de_reference(Vs) :-
    ici(D), atom_concat(D, '/../donnees_flux/sortie_reference_texte.jsonl.gz', F),
    setup_call_cleanup(gzopen(F, read, S, [encoding(utf8)]), read_line_to_string(S, L), close(S)),
    atom_json_dict(L, J, []), marqueurs_recit:descripteur_m(Mr), sortie_noyau:politique_du_noyau(Politique),
    Vs = J.versions.put(marqueurs_recit, Mr).put(k_rangs, "absents").put(second_rang, "sans_objet").put(politique, Politique).

ctx(_{raisonneur: noyau}).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_RAMASSAGE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 2812 ).

% --- les déchets ---------------------------------------------------------------------------------------------------------

% dechets_morts(+P) : P % de la limite en chaînes de 64 Kio, vivantes pendant un ramassage, mortes au retour
dechets_morts(P) :-
    limite(Lim), N is Lim * P // 100 // 65600,
    length(Cs, 65536), maplist(=(0'x), Cs), string_codes(Bloc, Cs),
    blocs(N, Bloc, Ss),
    garbage_collect,
    length(Ss, N).                  % Ss est encore vivante au ramassage ci-dessus

blocs(0, _, []) :- !.
blocs(N, Bloc, [S|Ss]) :- string_concat(Bloc, "y", S), N1 is N - 1, blocs(N1, Bloc, Ss).

% la validation après P % de déchets, V % de la limite restant vivants pendant tout l'appel
valider_avec_vivant(Vs, Kio, V, P, R) :-
    ligne(Vs, Kio, 1, L0),
    limite(Lim), N is Lim * V // 100 // 65600,
    length(Cs, 65536), maplist(=(0'x), Cs), string_codes(Bloc, Cs),
    blocs(N, Bloc, Vivant),
    dechets_morts(P),
    ctx(Ctx),
    oedipamaas:valider_ligne(Ctx, Vs, L0, L),
    verdict(L0, L, R),
    length(Vivant, N).

% dans_un_fil(:But, -R) : call(But, R) dans un fil à la pile limitée ; R est ce que le fil a rendu
dans_un_fil(But, R) :-
    limite(Lim),
    thread_create(rendre(But), Id, [stack_limit(Lim)]),
    thread_join(Id, Etat),
    ( Etat = exited(R0) -> R = R0 ; R = fil(Etat) ).

rendre(But) :- call(But, R), thread_exit(R).

% --- la ligne ------------------------------------------------------------------------------------------------------------

motif(1, "0123456789abcdef").
motif(2, "é « a » \"b\" \\ \n\t ").
motif(3, "œuvre : Ζεύς, 神話 🙂 ; ").

% ligne(+Vs, +Kio, +Motif, -L0) : une ligne conforme (une erreur_interne) dont le message fait environ Kio Kio ; au moins un
% motif (Kio = 0 : la plus petite ligne ; le protocole veut un message non vide)
ligne(Vs, Kio, Motif, L0) :-
    motif(Motif, M), string_length(M, Lm), N is max(1, Kio * 1024 // Lm),
    length(Ms, N), maplist(=(M), Ms), atomics_to_string(Ms, Msg),
    ctx(Ctx),
    oedipamaas:ligne_en_erreur(Ctx, Vs, "d1", erreur_interne, null, Msg, L0).

% la validation après P % de déchets ; Ramasser = oui : le témoin, ramassé avant l'appel par le test lui-même
valider_apres_dechets(Vs, Kio, Motif, P, Ramasser, R) :-
    ligne(Vs, Kio, Motif, L0),
    dechets_morts(P),
    ( Ramasser == oui -> garbage_collect ; true ),
    ctx(Ctx),
    oedipamaas:valider_ligne(Ctx, Vs, L0, L),
    verdict(L0, L, R).

verdict(L0, L, inchangee) :- L == L0, !.
verdict(_, L, remplacee(D, C, Debut)) :-
    D = L.document, C = L.erreur.code, M = L.erreur.message,
    ( sub_string(M, 0, 120, _, Debut) -> true ; Debut = M ).

% l'écriture-relecture JSON nue d'une ligne (sans le code testé), pour le témoin
relire(D, D1) :-
    setup_call_cleanup(new_memory_file(MF),
        ( setup_call_cleanup(open_memory_file(MF, write, O, [encoding(utf8)]), json_write_dict(O, D, [width(0)]), close(O)),
          setup_call_cleanup(open_memory_file(MF, read, I, [encoding(utf8)]), json_read_dict(I, D1, []), close(I)) ),
        free_memory_file(MF)).

relecture_nue(Vs, Kio, P, R) :-
    ligne(Vs, Kio, 1, L0),
    dechets_morts(P),
    catch(( relire(L0, _), R = reussie ), error(resource_error(X), _), R = epuisee(X)).

% --- les fichiers --------------------------------------------------------------------------------------------------------

% fichier(+Octets, -F) : un fichier temporaire des octets donnés (liste de morceaux, chacun une chaîne d'octets)
fichier(Morceaux, F) :-
    tmp_file_stream(binary, F, S), forall(member(M, Morceaux), write(S, M)), close(S).

gros_fichier(Kio, F) :-
    length(Cs, 1024), maplist(=(0'a), Cs), string_codes(Bloc, Cs),
    length(Ms, Kio), maplist(=(Bloc), Ms),
    fichier(Ms, F).

% le condensat attendu vient d'un autre programme que celui qu'on teste
sha256sum(F, H) :-
    setup_call_cleanup(process_create(path(sha256sum), ['--', file(F)], [stdout(pipe(O))]),
                       read_string(O, _, S), close(O)),
    sub_string(S, 0, 64, _, H0), atom_string(H, H0).

hacher_apres_dechets(F, P, Ramasser, R) :-
    dechets_morts(P),
    ( Ramasser == oui -> garbage_collect ; true ),
    catch(( oedipamaas:sha256_du_fichier(F, H), R = condensat(H) ), error(E, _), R = erreur(E)).

hachage_nu(F, P, R) :-
    dechets_morts(P),
    catch(( crypto_file_hash(F, _, [algorithm(sha256), encoding(octet)]), R = reussi ),
          error(resource_error(X), _), R = epuise(X)).

% --- les tirages -----------------------------------------------------------------------------------------------------------

cas_ligne(cas(Kio, Motif, P)) :- random_between(1, 1024, Kio), random_between(1, 3, Motif), random_between(0, 75, P).
cas_hachage(cas(N, P)) :- random_between(0, 200000, N), random_between(0, 75, P).

octets(N, S) :- length(Cs, N), maplist([C]>>random_between(0, 255, C), Cs), string_codes(S, Cs).

:- begin_tests(ramassage_ligne).

% C1, témoin : ces déchets font échouer la relecture nue d'une ligne de 1 Mio
test(temoin_la_relecture_nue_epuise_la_pile) :-
    versions_de_reference(Vs), dechets_ligne(P),
    dans_un_fil(relecture_nue(Vs, 1024, P), R),
    assertion(R = epuisee(_)).

% C1, témoin : la même ligne, avec les mêmes déchets ramassés, tient dans la limite
test(temoin_la_ligne_ramassee_tient, forall(member(Motif, [1, 2, 3]))) :-
    versions_de_reference(Vs), dechets_ligne(P),
    dans_un_fil(valider_apres_dechets(Vs, 1024, Motif, P, oui), R),
    assertion(R == inchangee).

% C1 et C3, non-régression : la grande ligne conforme est rendue inchangée
test(grande_ligne_apres_dechets_inchangee, forall(member(Motif, [1, 2, 3]))) :-
    versions_de_reference(Vs), dechets_ligne(P),
    dans_un_fil(valider_apres_dechets(Vs, 1024, Motif, P, non), R),
    assertion(R == inchangee).

% C1, non-régression, avec des données encore vivantes pendant la validation, dans la proportion du constat
test(grande_ligne_apres_dechets_avec_vivant_inchangee) :-
    versions_de_reference(Vs), dechets_ligne(P0), vivant_du_constat(V), P is P0 - V,
    dans_un_fil(valider_avec_vivant(Vs, 1024, V, P), R),
    assertion(R == inchangee).

% C1, négatif : une ligne non conforme (champ hors du schéma fermé) reste refusée, et pour ce motif, pas pour la mémoire
test(ligne_non_conforme_apres_dechets_refusee) :-
    versions_de_reference(Vs), dechets_ligne(P),
    dans_un_fil(non_conforme_apres_dechets(Vs, 1024, P), R),
    assertion(R = remplacee("d1", "sortie_non_conforme", _)).

% C1, cas limites : ni grand message ni déchets, l'un sans l'autre
test(cas_limites_de_la_ligne, forall(member(Kio-P, [0-0, 0-75, 1024-0]))) :-
    versions_de_reference(Vs),
    dans_un_fil(valider_apres_dechets(Vs, Kio, 1, P, non), R),
    assertion(R == inchangee).

% C3 : une ligne de 4 Mio ne tient pas dans 128 Mio, même ramassée : elle reste signalée (avec ou sans déchets)
test(ligne_qui_ne_tient_pas_reste_signalee, forall(member(P, [0, 75]))) :-
    versions_de_reference(Vs),
    dans_un_fil(valider_apres_dechets(Vs, 4096, 1, P, non), R),
    assertion(R = remplacee("d1", "erreur_interne", _)),
    ( R = remplacee(_, _, M) -> assertion(sub_string(M, _, _, _, "ressources épuisées")) ; true ).

% C1 et C3, propriété : quels que soient la taille (jusqu'à 1 Mio), le texte et les déchets, la ligne conforme est inchangée
test(propriete_ligne_inchangee) :-
    versions_de_reference(Vs), graine(G), set_random(seed(G)),
    length(Cas, 12), maplist(cas_ligne, Cas),
    findall(C-R, ( member(C, Cas), C = cas(Kio, Motif, P),
                   dans_un_fil(valider_apres_dechets(Vs, Kio, Motif, P, non), R), R \== inchangee ), Ecarts),
    ( Ecarts == [] -> true ; format(user_error, "graine ~w, écarts cas(Kio, Motif, %dechets) : ~q~n", [G, Ecarts]) ),
    assertion(Ecarts == []).

% C2, témoin : ces déchets font échouer le hachage nu d'un fichier de 4 Mio
test(temoin_le_hachage_nu_epuise_la_pile) :-
    gros_fichier(4096, F), dechets_hachage(P),
    call_cleanup(dans_un_fil(hachage_nu(F, P), R), delete_file(F)),
    assertion(R = epuise(_)).

% C2, témoin : le même hachage, déchets ramassés, aboutit
test(temoin_le_hachage_ramasse_aboutit) :-
    gros_fichier(4096, F), dechets_hachage(P), sha256sum(F, H),
    call_cleanup(dans_un_fil(hacher_apres_dechets(F, P, oui), R), delete_file(F)),
    assertion(R == condensat(H)).

% C2, non-régression : le bon condensat
test(gros_fichier_apres_dechets_bien_hache) :-
    gros_fichier(4096, F), dechets_hachage(P), sha256sum(F, H),
    call_cleanup(dans_un_fil(hacher_apres_dechets(F, P, non), R), delete_file(F)),
    assertion(R == condensat(H)).

% C2, négatif : un fichier absent reste une erreur, jamais un condensat
test(fichier_absent_apres_dechets) :-
    fichier([], F), delete_file(F), dechets_hachage(P),
    dans_un_fil(hacher_apres_dechets(F, P, non), R),
    assertion(R = erreur(existence_error(_, _))).

% C2, cas limites : fichier vide et « abc » (vecteurs de FIPS 180-2)
test(cas_limites_du_hachage,
     forall(member(Contenu-H, [ ""-e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855,
                                "abc"-ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad ]))) :-
    fichier([Contenu], F), dechets_hachage(P),
    call_cleanup(dans_un_fil(hacher_apres_dechets(F, P, non), R), delete_file(F)),
    assertion(R == condensat(H)).

% C2, propriété : quels que soient les octets et les déchets, le condensat est celui des octets du fichier
test(propriete_condensat) :-
    graine(G), set_random(seed(G)),
    length(Cas, 8), maplist(cas_hachage, Cas),
    forall(member(cas(N, P), Cas),
           ( octets(N, S), fichier([S], F), sha256sum(F, H),
             call_cleanup(dans_un_fil(hacher_apres_dechets(F, P, non), R), delete_file(F)),
             assertion(R == condensat(H)) )).

:- end_tests(ramassage_ligne).

non_conforme_apres_dechets(Vs, Kio, P, R) :-
    ligne(Vs, Kio, 1, L0), L1 = L0.put(champ_hors_schema, 1),
    dechets_morts(P),
    ctx(Ctx),
    oedipamaas:valider_ligne(Ctx, Vs, L1, L),
    verdict(L1, L, R).
