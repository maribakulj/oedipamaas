/*  Les déchets d'un gros document ne font échouer ni la validation de sa ligne ni le hachage de la sortie
    (spécification du 28/12 ; docs/MEMOIRE_COMMANDE.md). Sans base, sans K, sans donnée privée.

    C1 : valider_ligne/4 ramasse les déchets avant l'écriture-relecture JSON de la ligne.
    C2 : sha256_du_fichier/2 les ramasse avant le hachage.
    C3 : la ligne est rendue inchangée ; une ligne qui ne tient pas, même après ramassage, reste une erreur_interne.
    C5, C7 (amendement 1) : le hachage lit par blocs et ramasse les blocs déjà hachés tous les 16 Mio lus.
    C8 (amendement 2) : valider_ligne/4 ramasse aussi à la fin, pour que la copie relue par la validation soit reprise avant
    l'écriture de la ligne (série et --texte : ecrire_ligne/2 ; fils du lot parallèle : lot_parallele:ecrire_la_ligne/2).

    LES CAS DES AMENDEMENTS (préfixes c2_, c7_, c8_) distinguent chacun un ramassage que les cas du 28/12 ne voyaient plus :
    c2_ le ramassage initial du hachage (32 et 64 Mio derrière 75 et 80 % de déchets) ; c7_ le ramassage périodique (128 Mio,
    la moitié de la limite vivante) ; c8_ le ramassage final de la validation (ligne aux milliers d'objets imbriqués, écrite
    juste après sa validation). Leurs témoins n'emploient pas le prédicat éprouvé : boucle de hachage écrite ici d'après C5 et
    C7, relecture JSON nue.

    COMMENT LES DÉCHETS SONT FABRIQUÉS (dechets_morts/1). Comme dans le calcul d'un gros document : de grandes structures
    sont VIVANTES au moment d'un passage du ramasse-miettes (garbage_collect/0 en tient lieu), puis meurent. Observé
    (SWI-Prolog 11.0.0 et 11.0.3) : la relecture JSON ou le hachage qui alloue ensuite beaucoup atteint la limite de pile et
    lève resource_error sans que ces morts aient été ramassés ; un ramassage juste avant l'appel l'évite. Aucun drapeau gc
    n'est changé.
    Tout se passe dans un fil à pile de 128 Mio (limite/1), le même procédé à l'échelle réduite que sous 1 Gio.

    TÉMOINS. Le scénario dépend de la politique du ramasse-miettes de SWI-Prolog : les tests « temoin_... » et « cN_temoin_... »
    vérifient, sans passer par le prédicat éprouvé, que le même scénario fait bien échouer la relecture, le hachage ou
    l'écriture nus. S'ils échouent (autre
    version de SWI-Prolog), les tests de non-régression ne prouvent plus rien : il faut les recalibrer, pas les retirer.

    Graine des propriétés : 2812 ; variable : OEDIPAMAAS_GRAINE_RAMASSAGE=N swipl -g run_tests -t halt <ce fichier>. */
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/lot_parallele', []).
:- use_module('../../oedipamaas/socle/json_fixe').     % les octets attendus : l'écrivain de la commande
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

% --- amendements : le hachage (C5, C7) ------------------------------------------------------------------------------------

mio(M, Octets) :- Octets is M * 1048576.

% fabriquer(+Octets, -F) : un fichier temporaire ; chaque Mio commence par son numéro (des blocs permutés changent le condensat)
fabriquer(Octets, F) :-
    length(Cs, 1048576), maplist(=(0'a), Cs), string_codes(Base, Cs),
    sub_string(Base, 0, 1048568, _, Corps),
    Entiers is Octets // 1048576, Reste is Octets mod 1048576,
    tmp_file_stream(binary, F, S),
    forall(between(1, Entiers, I), ( format(string(Numero), "~|~`0t~d~8+", [I]), write(S, Numero), write(S, Corps) )),
    ( Reste > 0 -> sub_string(Base, 0, Reste, _, Fin), write(S, Fin) ; true ),
    close(S).

% sur_un_fichier(+Octets, :But) : call(But, F, H), H condensat attendu (sha256sum) ; le fichier est supprimé quoi qu'il arrive
sur_un_fichier(Octets, But) :-
    setup_call_cleanup(fabriquer(Octets, F), ( sha256sum(F, H), call(But, F, H) ), delete_file(F)).

% sous_charge(+V, +P, :But) : But est appelé avec V % de la limite vivants pendant tout l'appel, après P % de déchets
sous_charge(V, P, But) :-
    limite(Lim), N is Lim * V // 100 // 65600,
    length(Cs, 65536), maplist(=(0'x), Cs), string_codes(Bloc, Cs),
    blocs(N, Bloc, Vivant),
    dechets_morts(P),
    call(But),
    length(Vivant, N).

hacher_sous_charge(F, V, P, R) :-
    sous_charge(V, P, catch(( oedipamaas:sha256_du_fichier(F, H), R = condensat(H) ), error(E, _), R = erreur(E))).

% la boucle de C5 et C7 écrite ici, chaque ramassage débrayable : le témoin, sans le prédicat éprouvé
temoin_sous_charge(F, V, P, Initial, Periodique, R) :-
    sous_charge(V, P, catch(( hacher_temoin(F, Initial, Periodique, H), R = condensat(H) ),
                            error(resource_error(X), _), R = epuise(X))).

hacher_temoin(F, Initial, Periodique, H) :-
    ( Initial == oui -> garbage_collect ; true ),
    crypto_context_new(C0, [algorithm(sha256), encoding(octet)]),
    setup_call_cleanup(open(F, read, In, [type(binary)]), boucle_temoin(In, Periodique, C0, C, 0), close(In)),
    crypto_context_hash(C, H).

boucle_temoin(In, Periodique, C0, C, N0) :-
    read_string(In, 65536, Bloc),
    (   Bloc == "" -> C = C0
    ;   string_length(Bloc, L), N1 is N0 + L, crypto_data_context(Bloc, C0, C1),
        ( Periodique == oui, N1 // 16777216 =\= N0 // 16777216 -> garbage_collect ; true ),
        boucle_temoin(In, Periodique, C1, C, N1)
    ).

eprouver_hachage(V, P, F, H) :-
    dans_un_fil(hacher_sous_charge(F, V, P), R),
    assertion(R == condensat(H)).

eprouver_temoin(V, P, Initial, Periodique, Attendu, F, H) :-
    dans_un_fil(temoin_sous_charge(F, V, P, Initial, Periodique), R),
    (   Attendu == condensat -> assertion(R == condensat(H))
    ;   assertion(R = epuise(_))
    ).

% deux tirages, un par régime : déchets (C2) et données vivantes (C7) ; taille non multiple du bloc
cas_gros(dechets, cas(Octets, 0, P)) :-
    random_between(32, 64, M), random_between(1, 65535, X), mio(M, O), Octets is O + X, random_between(75, 80, P).
cas_gros(vivant, cas(Octets, V, 0)) :-
    random_between(64, 128, M), random_between(1, 65535, X), mio(M, O), Octets is O + X, random_between(45, 55, V).

% --- amendement 2 : la validation puis l'écriture (C8) ---------------------------------------------------------------------

ctx_historique(_{raisonneur: historique}).

% les versions d'une ligne de la baseline (raisonneur historique : ni noyau, ni K, ni marqueurs du récit)
versions_historiques(Vs) :-
    versions_de_reference(V0), del_dict(marqueurs_recit, V0, _, V1),
    Vs = V1.put(k_mode, null).put(k_rangs, null).put(politique, null).put(langues, null).put(noyau, null).

% une ligne erreur_historique conforme dont `historique` porte N objets imbriqués : sa relecture par la validation alloue des
% dizaines de Mio, et son écriture alloue beaucoup à son tour (le contre-exemple de la revue du 30/12)
ligne_imbriquee(Vs, N, L) :-
    objets(1, N, ch("x", "lien", "un mot"), Cs),
    ctx_historique(Ctx),
    oedipamaas:ligne_en_erreur(Ctx, Vs, "d1", erreur_historique, null, "erreur de la baseline", L1),
    L = L1.put(historique, _{erreur: "e", etablis: Cs}).

% les chaînes constantes sont partagées par tous les objets : la ligne en mémoire est ainsi petite devant sa copie relue
objets(I, N, _, []) :- I > N, !.
objets(I, N, Ch, [_{code: S, preuve: _{chemin: [I, X, _{a: A, b: 1.5}], texte: T}}|Cs]) :-
    Ch = ch(X, A, T),
    format(string(S), "c~d", [I]), I1 is I + 1,
    objets(I1, N, Ch, Cs).

% les deux écritures de la commande : le lot en série (--texte emploie le même ecrire_ligne/2) et le fils du lot parallèle
ecrire_par(serie, F, L) :-
    oedipamaas:compte_initial(C0),
    setup_call_cleanup(open(F, write, Out, [encoding(utf8)]),
                       oedipamaas:ecrire_et_compter(Out, L-m(erreur), C0, _), close(Out)).
ecrire_par(fils, F, L) :- lot_parallele:ecrire_la_ligne(F, L).

valider_puis_ecrire(Vs, N, Variante, V, Chemin, F, r(Verdict, Ecriture)) :-
    ligne_imbriquee(Vs, N, L1),
    ( Variante == hors_schema -> L0 = L1.put(champ_hors_schema, 1) ; L0 = L1 ),
    sous_charge(V, 0, valider_et_ecrire(Vs, L0, Chemin, F, Verdict, Ecriture)).

valider_et_ecrire(Vs, L0, Chemin, F, Verdict, Ecriture) :-
    ctx_historique(Ctx),
    oedipamaas:valider_ligne(Ctx, Vs, L0, L),
    verdict(L0, L, Verdict),
    catch(( ecrire_par(Chemin, F, L), Ecriture = ecrite ), error(resource_error(X), _), Ecriture = epuise(X)).

% le témoin : relecture nue puis écriture nue (width(0), une ligne), sans le code éprouvé ; ramassé avant la relecture, comme
% le demande C1
relire_puis_ecrire(Vs, N, Ramasser, F, R) :-
    ligne_imbriquee(Vs, N, L),
    garbage_collect,
    relire(L, _),
    ( Ramasser == oui -> garbage_collect ; true ),
    catch(( ecrire_nu(F, L), R = ecrite ), error(resource_error(X), _), R = epuise(X)).

ecrire_nu(F, L) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), ( json_fixe_ecrire(O, L, [width(0)]), nl(O) ), close(O)).

% les octets attendus : la ligne donnée, inchangée, écrite par le test dans le fil principal (pile non limitée à 128 Mio)
meme_octets_que_la_ligne(Vs, N, F) :-
    tmp_file(c8_attendu, A),
    setup_call_cleanup(( ligne_imbriquee(Vs, N, L), ecrire_nu(A, L) ),
                       ( sha256sum(A, H), sha256sum(F, H1), assertion(H1 == H) ),
                       delete_file(A)).

supprimer_si_present(F) :- ( exists_file(F) -> delete_file(F) ; true ).

% la ligne conforme est rendue inchangée ET écrite, octet pour octet
eprouver_ecriture(Vs, N, V, Chemin) :-
    tmp_file(c8, F),
    call_cleanup(
        ( dans_un_fil(valider_puis_ecrire(Vs, N, conforme, V, Chemin, F), R),
          assertion(R == r(inchangee, ecrite)),
          ( R == r(inchangee, ecrite) -> meme_octets_que_la_ligne(Vs, N, F) ; true ) ),
        supprimer_si_present(F)).

% la ligne de remplacement (refus) est écrite entière : une seule ligne JSON, avec le code attendu
eprouver_remplacement(Vs, N, Variante, Chemin, Code) :-
    tmp_file(c8, F),
    call_cleanup(
        ( dans_un_fil(valider_puis_ecrire(Vs, N, Variante, 0, Chemin, F), R),
          assertion(R = r(remplacee("d1", Code, _), ecrite)),
          setup_call_cleanup(open(F, read, In, [encoding(utf8)]),
                             ( json_read_dict(In, J, []), read_string(In, _, Suite) ), close(In)),
          assertion(J.erreur.code == Code),
          assertion(Suite == "\n") ),
        supprimer_si_present(F)).

% deux tirages : une ligne quelconque, puis une dans la zone où l'écriture non ramassée échoue (58 000 à 62 000 objets)
cas_ecriture(Min-Max, cas(N, Chemin)) :- random_between(Min, Max, N), random_member(Chemin, [serie, fils]).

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

% C2, témoin : sans ramassage initial (la boucle ramasse pourtant tous les 16 Mio), 32 Mio derrière 75 % de déchets échouent
test(c2_temoin_sans_ramassage_initial_la_pile_est_epuisee) :-
    mio(32, O), sur_un_fichier(O, eprouver_temoin(0, 75, non, oui, epuisee)).

% C2, témoin : la même boucle avec le ramassage initial aboutit
test(c2_temoin_avec_ramassage_initial_le_condensat_sort) :-
    mio(32, O), sur_un_fichier(O, eprouver_temoin(0, 75, oui, oui, condensat)).

% C2, non-régression : gros fichiers derrière les déchets du calcul
test(c2_gros_fichier_derriere_les_dechets, forall(member(Mio-P, [32-75, 64-80]))) :-
    mio(Mio, O), sur_un_fichier(O, eprouver_hachage(0, P)).

% C7, témoin : sans ramassage périodique (ramassé pourtant au début), 128 Mio avec la moitié de la limite vivante échouent
test(c7_temoin_sans_ramassage_periodique_la_pile_est_epuisee) :-
    mio(128, O), sur_un_fichier(O, eprouver_temoin(50, 0, oui, non, epuisee)).

% C7, témoin : la même boucle avec le ramassage périodique aboutit
test(c7_temoin_avec_ramassage_periodique_le_condensat_sort) :-
    mio(128, O), sur_un_fichier(O, eprouver_temoin(50, 0, oui, oui, condensat)).

% C7, non-régression
test(c7_gros_fichier_avec_la_moitie_vivante) :-
    mio(128, O), sur_un_fichier(O, eprouver_hachage(50, 0)).

% C7, cas limites : la période de 16 Mio, à un octet près
test(c7_limites_de_la_periode, forall(member(O, [16777215, 16777216, 16777217]))) :-
    sur_un_fichier(O, eprouver_hachage(50, 0)).

% C7, négatif : un octet de plus après la période change le condensat (jamais celui d'un préfixe)
test(c7_un_octet_de_plus_change_le_condensat) :-
    sur_un_fichier(16777216, {R1}/[F1, _]>>dans_un_fil(hacher_sous_charge(F1, 50, 0), R1)),
    sur_un_fichier(16777217, {R2}/[F2, _]>>dans_un_fil(hacher_sous_charge(F2, 50, 0), R2)),
    assertion(R1 = condensat(_)), assertion(R2 = condensat(_)), assertion(R1 \== R2).

% C2, C7, propriété : tailles, déchets et vivant tirés (graine)
test(c2_c7_propriete_gros_fichiers) :-
    graine(G), set_random(seed(G)),
    cas_gros(dechets, C1), cas_gros(vivant, C2),
    forall(member(cas(Octets, V, P), [C1, C2]),
           ( format(user_error, "graine ~w : cas(~d octets, ~d % vivant, ~d % déchets)~n", [G, Octets, V, P]),
             sur_un_fichier(Octets, eprouver_hachage(V, P)) )).

% C8, témoin : la relecture puis l'écriture, sans ramassage entre les deux, épuisent la pile à l'écriture
test(c8_temoin_l_ecriture_apres_la_relecture_epuise_la_pile) :-
    versions_historiques(Vs), tmp_file(c8_temoin, F),
    call_cleanup(dans_un_fil(relire_puis_ecrire(Vs, 60000, non, F), R), supprimer_si_present(F)),
    assertion(R = epuise(_)).

% C8, témoin : la relecture, un ramassage, l'écriture : la ligne sort
test(c8_temoin_ramassee_la_ligne_s_ecrit) :-
    versions_historiques(Vs), tmp_file(c8_temoin, F),
    call_cleanup(dans_un_fil(relire_puis_ecrire(Vs, 60000, oui, F), R), supprimer_si_present(F)),
    assertion(R == ecrite).

% C8, non-régression : la ligne validée s'écrit, en série comme dans un fil du lot parallèle
test(c8_ligne_validee_puis_ecrite, forall(member(Chemin-N, [serie-60000, fils-60000, serie-62000, fils-62000]))) :-
    versions_historiques(Vs),
    eprouver_ecriture(Vs, N, 0, Chemin).

% C8, non-régression en série avec des données encore vivantes (les descriptions et les analyses du lot), dans la proportion du
% constat
test(c8_ligne_validee_puis_ecrite_avec_vivant) :-
    versions_historiques(Vs), vivant_du_constat(V),
    eprouver_ecriture(Vs, 35000, V, serie).

% C8, négatif : une grande ligne hors du schéma reste refusée, et la ligne de refus s'écrit
test(c8_ligne_non_conforme_refusee_puis_ecrite) :-
    versions_historiques(Vs),
    eprouver_remplacement(Vs, 60000, hors_schema, serie, "sortie_non_conforme").

% C8 et C3, négatif : une ligne qui ne tient pas, même ramassée, reste une erreur_interne, écrite
test(c8_ligne_trop_grande_reste_signalee_et_ecrite) :-
    versions_historiques(Vs),
    eprouver_remplacement(Vs, 70000, conforme, fils, "erreur_interne").

% C8, cas limites : aucun objet, un seul
test(c8_limites_de_la_ligne, forall(member(Chemin-N, [serie-0, fils-1]))) :-
    versions_historiques(Vs),
    eprouver_ecriture(Vs, N, 0, Chemin).

% C8, propriété : toute ligne conforme rendue inchangée s'écrit, octet pour octet
test(c8_propriete_ligne_validee_puis_ecrite) :-
    versions_historiques(Vs), graine(G), set_random(seed(G)),
    cas_ecriture(1-40000, C1), cas_ecriture(58000-62000, C2),
    forall(member(cas(N, Chemin), [C1, C2]),
           ( format(user_error, "graine ~w : cas(~d objets, ~w)~n", [G, N, Chemin]),
             eprouver_ecriture(Vs, N, 0, Chemin) )).

:- end_tests(ramassage_ligne).

non_conforme_apres_dechets(Vs, Kio, P, R) :-
    ligne(Vs, Kio, 1, L0), L1 = L0.put(champ_hors_schema, 1),
    dechets_morts(P),
    ctx(Ctx),
    oedipamaas:valider_ligne(Ctx, Vs, L1, L),
    verdict(L1, L, R).
