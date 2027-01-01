:- encoding(utf8).
/*  Tests indépendants de « Mots français sans sens : lemme du singulier et variantes d'orthographe » (spécification 0.1 du
    1er janvier 2027, parties A et B). Les valeurs attendues viennent de la spécification et des règles du français, jamais du
    code testé ni de ses sorties. Les données sont inventées (synsets 9xxxxxxx, mots « zorg ») ; aucune ressource externe hors
    des extraits du dépôt que la configuration CI de K relit (DBnary, AAT).

    A : corriger_analyse/3 sur des analyses mot/9 construites ; ressources:wolf/2 est simulé ici.
    B : k_cles:variantes_fr/2 (pur), puis l'interface de K (sens/4, fondement/2, retenu/3, exhaustif/1) sur un petit K construit
        par construire.pl (configuration CI dont WordNet, WOLF et les jugements sont remplacés), interrogé dans des processus
        fils : l'option est « lue une fois », chaque réglage a donc son processus.

    Réglages du test :
      OEDIPAMAAS_GRAINE            graine variable des générateurs (entier ; défaut 7), en plus de la graine fixée 2027 ;
      OEDIPAMAAS_VALEUR_VARIANTES  la valeur de OEDIPAMAAS_VARIANTES_FR qui ACTIVE l'option (défaut « 1 »). La spécification ne
                                   la nomme pas : à ajuster ici, et nulle part ailleurs, quand elle sera fixée.

    Lectures retenues là où la spécification ne fixe pas un détail :
      L1  la combinaison V1 puis V2 dans une même variante est admise, non exigée ;
      L2  après la consonne qui suit le « e », une voyelle accentuée, y, œ ou æ : admis, non exigé ; un digramme (ch, ph, th,
          gn) après le « e » : admis, non exigé ;
      L3  le repli ne rend aucun mot exhaustif (« le repli ne doit pas le rendre complet à tort : arrêt et question ») ;
      L4  un mot servi par le repli est « retenu » quand la clé qui le sert l'est (inventaire du mot ; « aucun non nouveau ») ;
      L5  pour un mot dont la clé propre est retenue SANS sens visible et dont une variante a un sens visible, rien n'est
          exigé sur sens/4 (ambigu) ; seul est exigé qu'il reste retenu ;
      L6  preference.pl (cité par la spécification parmi les lecteurs par clé) : un sens servi par le repli a le rang de la
          graphie de K sous laquelle il a été trouvé ; sans l'option, rien ne change.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(random)).
:- use_module(library(unicode)).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/k/cles', []).

:- dynamic ressources:wolf/2, wordnet:s/6, wordnet:lexfile/2, wordnet:exc/3, wordnet:fr/3.
:- dynamic ici_/1, dossier_k/3, resultats_/2, racine_tmp_/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(forall(retract(racine_tmp_(D)), catch(delete_directory_and_contents(D), _, true))).

racine(R) :- ici_(D), file_directory_name(D, D1), file_directory_name(D1, R).

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G), integer(G) -> true ; G = 7 ).
graines([2027, G]) :- graine_variable(G).
valeur_active(V) :- ( getenv('OEDIPAMAAS_VALEUR_VARIANTES', V), V \== '' -> true ; V = '1' ).

% =================================================================================================================================
% A. Le lemme d'un nom français au singulier
% =================================================================================================================================

% un petit WOLF : n = 1xxxxxxxx, v = 2xxxxxxxx, a = 3xxxxxxxx
wolf_a([ 100000001-stratus, 100000002-cubitus, 100000003-remords, 100000004-croix, 100000005-nez, 100000006-troupes,
         100000007-armoiries, 100000008-cours, 100000009-cour, 100000010-pas, 300000011-croi, 200000012-vas, 300000013-gros,
         100000014-chat, 100000015-chevaux, 100000016-bras, 100000017-camping, 100000018-lys ]).

avec_wolf(Faits, But) :-
    setup_call_cleanup(forall(member(S-W, Faits), assertz(ressources:wolf(S, W))),
                       once(But),
                       retractall(ressources:wolf(_, _))).

% un mot d'analyse ; Nombre : 'Sing', 'Plur' ou aucun
m(I, Forme, Lemme, Cat, Nombre, mot(I, Forme, Lemme, Cat, Traits, 0, root, D, F)) :-
    ( Nombre == aucun -> Traits = ['Gender'='Masc'] ; Traits = ['Gender'='Masc', 'Number'=Nombre] ),
    D is I * 20, atom_length(Forme, N), F is D + N.

corriger(L, Ms0, Ms) :-
    analyse_corrigee:corriger_analyse(L, [phrase(Ms0)], Ph), !, Ph = [phrase(Ms)].

corrige_un(Forme, Lemme, Cat, Nombre, M0, M) :-
    m(1, Forme, Lemme, Cat, Nombre, M0),
    wolf_a(W), avec_wolf(W, corriger(fr, [M0], [M])).

% corrigé : lemme := F, trait LemmeOrigine=L ajouté, tous les autres champs et traits inchangés
est_corrige(mot(I, Forme, _, C, Tr0, H, R, D, Fi), mot(I2, Forme2, L2, C2, Tr, H2, R2, D2, Fi2), F, L) :-
    I2-Forme2-C2-H2-R2-D2-Fi2 == I-Forme-C-H-R-D-Fi,
    L2 == F,
    memberchk('LemmeOrigine'=L, Tr),
    selectchk('LemmeOrigine'=L, Tr, Tr1), msort(Tr1, S1), msort(Tr0, S0), S1 == S0.

:- begin_tests(mots_fr_a).

test(positif_stratus, [forall(member(Forme-Lemme, [stratus-stratu, cubitus-cubitu, remords-remord, croix-croi, nez-ne]))]) :-
    corrige_un(Forme, Lemme, 'NOUN', 'Sing', M0, M),
    est_corrige(M0, M, Forme, Lemme),
    analyse_corrigee:reecritures([phrase([M])], all, Rs),
    assertion(Rs == [lemme_corrige(Forme, Lemme, Forme)]).

test(positif_la_note_ne_change_pas_le_statut) :-
    assertion(analyse_corrigee:note(lemme_corrige(stratus, stratu, stratus))).

test(limite_majuscule_initiale) :-
    corrige_un('Cubitus', cubitu, 'NOUN', 'Sing', M0, M),
    est_corrige(M0, M, cubitus, cubitu),
    analyse_corrigee:reecritures([phrase([M])], all, Rs),
    assertion(Rs == [lemme_corrige('Cubitus', cubitu, cubitus)]).

% « L ne l'est pas » : un nom ; L présent dans WOLF comme adjectif seulement n'est pas un nom de WOLF
test(limite_lemme_adjectif_dans_wolf_corrige_quand_meme) :-
    m(1, croix, croi, 'NOUN', 'Sing', M0), wolf_a(W), assertion(memberchk(300000011-croi, W)),
    avec_wolf(W, corriger(fr, [M0], [M])), est_corrige(M0, M, croix, croi).

test(negatif_pluriel, [forall(member(Forme-Lemme, [troupes-troupe, armoiries-armoirie]))]) :-
    corrige_un(Forme, Lemme, 'NOUN', 'Plur', M0, M), assertion(M == M0).

test(negatif_sans_trait_de_nombre) :-
    corrige_un(stratus, stratu, 'NOUN', aucun, M0, M), assertion(M == M0).

test(negatif_categorie, [forall(member(Cat, ['PROPN', 'VERB', 'ADJ', 'ADV', 'X']))]) :-
    corrige_un(stratus, stratu, Cat, 'Sing', M0, M), assertion(M == M0).

test(negatif_le_lemme_est_deja_un_nom_de_wolf) :-
    corrige_un(cours, cour, 'NOUN', 'Sing', M0, M), assertion(M == M0).

test(negatif_la_forme_n_est_pas_un_nom_de_wolf, [forall(member(Forme-Lemme, [gros-gro, vas-va, zorgus-zorgu]))]) :-
    corrige_un(Forme, Lemme, 'NOUN', 'Sing', M0, M), assertion(M == M0).

test(negatif_fin_autre_que_s_x_z, [forall(member(Forme-Lemme, [chat-cha, camping-campin]))]) :-
    corrige_un(Forme, Lemme, 'NOUN', 'Sing', M0, M), assertion(M == M0).

test(negatif_le_lemme_n_est_pas_la_forme_moins_une_lettre, [forall(member(Forme-Lemme, [chevaux-cheval, bras-br, stratus-strate]))]) :-
    corrige_un(Forme, Lemme, 'NOUN', 'Sing', M0, M), assertion(M == M0).

test(limite_lemme_deja_juste) :-
    corrige_un(stratus, stratus, 'NOUN', 'Sing', M0, M), assertion(M == M0).

test(positif_seul_le_mot_concerne_change) :-
    m(1, le, le, 'DET', 'Sing', A), m(2, stratus, stratu, 'NOUN', 'Sing', B), m(3, troupes, troupe, 'NOUN', 'Plur', C),
    m(4, lys, ly, 'NOUN', 'Sing', E),
    wolf_a(W),
    avec_wolf(W, analyse_corrigee:corriger_analyse(fr, [phrase([A, B]), phrase([C, E])], Ph)),
    Ph = [phrase([A1, B1]), phrase([C1, E1])],
    assertion(A1-C1 == A-C), est_corrige(B, B1, stratus, stratu), est_corrige(E, E1, lys, ly).

test(limite_idempotence) :-
    m(1, stratus, stratu, 'NOUN', 'Sing', M0), wolf_a(W),
    avec_wolf(W, ( corriger(fr, [M0], Ms1), corriger(fr, Ms1, Ms2) )),
    assertion(Ms2 == Ms1).

% l'anglais est inchangé, même quand toutes les conditions françaises seraient réunies
test(anglais_inchange) :-
    m(1, stratus, stratu, 'NOUN', 'Sing', M0), wolf_a(W),
    avec_wolf(W, corriger(en, [M0], [M])),
    assertion(M == M0).

% un verbe français ne passe par aucune règle anglaise (S2) ni par S3
test(francais_verbe_inchange) :-
    m(1, cloches, clocher, 'VERB', 'Sing', M0), wolf_a(W),
    avec_wolf(W, corriger(fr, [M0], [M])), assertion(M == M0).

test(wolf_declare_sans_clause_aucune_correction) :-
    retractall(ressources:wolf(_, _)),
    m(1, stratus, stratu, 'NOUN', 'Sing', M0),
    corriger(fr, [M0], [M]), assertion(M == M0).

% WOLF non chargé du tout (aucun module ressources) : ni correction, ni erreur, ni avertissement
test(wolf_absent_du_processus_ni_correction_ni_erreur) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/analyse_corrigee', Mod),
    format(atom(But), "use_module(~q, []), M = mot(1,stratus,stratu,'NOUN',['Number'='Sing'],0,root,0,7), analyse_corrigee:corriger_analyse(fr, [phrase([M])], P), (P == [phrase([M])] -> write(inchange) ; write(P)), halt", [Mod]),
    process_create(path(swipl), ['-g', But, '-t', 'halt(3)'],
                   [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, Out), read_string(E, _, Err), close(O), close(E), process_wait(Pid, St),
    assertion(St == exit(0)), assertion(Out == "inchange"), assertion(Err == "").

% propriété générale : le mot change si et seulement si TOUTES les conditions de la spécification tiennent
test(generateur_toutes_les_conditions, [forall((graines(Gs), member(G, Gs)))]) :-
    set_random(seed(G)),
    forall(between(1, 600, K), cas_aleatoire_a(G, K)).

:- end_tests(mots_fr_a).

cas_aleatoire_a(Graine, K) :-
    random_between(1, 5, N), length(Cs, N), maplist([C]>>random_member(C, [a, b, e, i, o, r, t, u, 'é']), Cs),
    random_member(Der, [s, s, x, z, t, e, a]),
    append(Cs, [Der], CsF), atomic_list_concat(CsF, F), atomic_list_concat(Cs, Tronc),
    ( maybe(0.3) -> majuscule(F, Forme) ; Forme = F ),
    atom_concat(Tronc, a, Autre),
    random_member(Lemme, [Tronc, Tronc, Tronc, Tronc, F, Autre]),
    random_member(Cat, ['NOUN', 'NOUN', 'NOUN', 'NOUN', 'PROPN', 'VERB', 'ADJ']),
    random_member(Nb, ['Sing', 'Sing', 'Sing', 'Plur', aucun]),
    ( maybe(0.7) -> FN = [100000001-F] ; FN = [] ),
    ( maybe(0.2) -> FA = [300000002-F] ; FA = [] ),
    ( maybe(0.25) -> LN = [100000003-Tronc] ; LN = [] ),
    ( maybe(0.2) -> LA = [300000004-Tronc] ; LA = [] ),
    append([FN, FA, LN, LA], W0), sort(W0, W),
    (   Cat == 'NOUN', Nb == 'Sing', memberchk(Der, [s, x, z]), Lemme == Tronc, memberchk(_-F, FN), \+ memberchk(100000003-Lemme, W)
    ->  Attendu = corrige ; Attendu = inchange ),
    m(1, Forme, Lemme, Cat, Nb, M0),
    avec_wolf(W, corriger(fr, [M0], [M])),
    (   Attendu == corrige, est_corrige(M0, M, F, Lemme) -> true
    ;   Attendu == inchange, M == M0 -> true
    ;   format(user_error, "~nA, graine ~w, cas ~w : wolf=~q mot=~q attendu=~w obtenu=~q~n", [Graine, K, W, M0, Attendu, M]),
        fail
    ).
majuscule(A, B) :- sub_atom(A, 0, 1, _, P), sub_atom(A, 1, _, 0, R), upcase_atom(P, Pm), atom_concat(Pm, R, B).

% =================================================================================================================================
% B.1 k_cles:variantes_fr/2
% =================================================================================================================================

variantes(K, Vs) :- k_cles:variantes_fr(K, Vs).

:- begin_tests(mots_fr_variantes).

% V1 : ligatures, dans les deux sens, toutes les occurrences à la fois
test(v1_ligatures, [forall(member(K-V, [soeur-'sœur', 'sœur'-soeur, noeud-'nœud', 'cœur'-coeur, boeuf-'bœuf',
                                        naevus-'nævus', 'nævus'-naevus, 'ex aequo'-'ex æquo']))]) :-
    variantes(K, Vs), assertion(Vs == [V]).

test(v1_toutes_les_occurrences_a_la_fois) :-
    variantes('coeur de soeur', Vs), assertion(Vs == ['cœur de sœur']),
    variantes('cœur de sœur', Ws), assertion(Ws == ['coeur de soeur']).

test(v1_negatif_tremas_et_accents, [forall(member(K, ['noël', 'aérien', 'coéquipier', 'poêle', 'oè', 'eo', 'ea', 'chat', '']))]) :-
    variantes(K, Vs), assertion(Vs == []).

% V2 : les rectifications de 1990, é devant consonne(s) puis « e » muet
test(v2_rectifications, [forall(member(K-V, ['sécheresse'-'sècheresse', 'événement'-'évènement', 'réglementaire'-'règlementaire',
                                            'réglementation'-'règlementation', 'crémerie'-'crèmerie', 'allégement'-'allègement',
                                            'cédera'-'cèdera', 'abrégement'-'abrègement', 'empiétement'-'empiètement',
                                            'céleri'-'cèleri', 'hébétement'-'hébètement', 'afféterie'-'affèterie',
                                            'vénerie'-'vènerie']))]) :-
    variantes(K, Vs), assertion(memberchk(V, Vs)),
    variantes(V, Ws), assertion(memberchk(K, Ws)).

test(v2_une_seule_variante_pour_une_seule_position, [forall(member(K-V, ['sécheresse'-'sècheresse', 'événement'-'évènement',
                                                                         'évènement'-'événement']))]) :-
    variantes(K, Vs), assertion(Vs == [V]).

% chaque groupe de la liste, en fin de mot ; puis s final, consonne simple + voyelle, ss + voyelle
test(v2_groupes, [forall(member(G, [bl, br, ch, cl, cr, dr, fl, fr, gl, gn, gr, pl, pr, qu, gu, tr, vr, th, ph, b, d, l, m, r, t]))]) :-
    atomic_list_concat(['zé', G, e], K), atomic_list_concat(['zè', G, e], V),
    variantes(K, Vs), assertion(Vs == [V]).

test(v2_suites_admises, [forall(member(K-V, ['zébes'-'zèbes', 'zébema'-'zèbema', 'zébessa'-'zèbessa', 'zébe noir'-'zèbe noir',
                                            'noir zébe'-'noir zèbe', 'détresse'-'dètresse']))]) :-
    variantes(K, Vs), assertion(Vs == [V]).

% négatifs tirés des règles de la langue : pas de « e » muet derrière, é final, é devant voyelle, groupe non listé
test(v2_negatifs, [forall(member(K, ['côté', 'marché', 'près', 'prés', 'dès', 'dés', 'élément', 'présence', 'préserver',
                                     'désert', 'pécheur', 'pécher', 'dépens', 'réel', 'éléphant', 'zéste', 'zérme', 'zétte',
                                     'zésse', 'zébemma', 'zébemt', 'zébest', 'zébé', 'zéa', 'zé', 'é', 'eme', 'été']))]) :-
    variantes(K, Vs), assertion(Vs == []).

% jamais « ê », jamais de suppression de diacritique
test(jamais_e_circonflexe, [forall(member(K, ['grêle', 'prêteur', 'rêverie', 'bêlement', 'pêcheresse']))]) :-
    variantes(K, Vs), assertion(Vs == []).

test(grele_n_est_pas_une_variante_de_grele_circonflexe) :-
    variantes('grèle', Vs), assertion(\+ memberchk('grêle', Vs)), assertion(\+ memberchk(grele, Vs)).

% ni la clé elle-même, liste triée sans doublon
test(ni_la_cle_ni_doublon, [forall(member(K, [soeur, 'sécheresse', 'événement', 'céleréde', 'coeur cœur', chat]))]) :-
    variantes(K, Vs), assertion(\+ memberchk(K, Vs)), sort(Vs, S), assertion(S == Vs).

test(limite_deux_positions_une_a_la_fois) :-
    variantes('céleréde', Vs),
    assertion(memberchk('cèleréde', Vs)), assertion(memberchk('célerède', Vs)), assertion(\+ memberchk('cèlerède', Vs)).

test(limite_cle_a_ligatures_melees) :-
    variantes('soeur cœur', Vs),
    assertion(memberchk('sœur cœur', Vs)), assertion(memberchk('soeur coeur', Vs)).

% propriété : exigé ⊆ variantes ⊆ permis (oracle écrit d'après la spécification), symétrie, pas la clé elle-même
test(generateur_oracle_et_symetrie, [forall((graines(Gs), member(G, Gs)))]) :-
    set_random(seed(G)),
    forall(between(1, 1500, N), cas_aleatoire_b(G, N)).

:- end_tests(mots_fr_variantes).

cas_aleatoire_b(Graine, N) :-
    random_between(1, 8, L), length(Ps, L),
    maplist([P]>>random_member(P, ['é', 'é', 'è', 'ê', e, e, e, e, a, i, o, u, b, c, d, l, m, n, r, r, s, s, t, br, ch, qu, st, ss,
                                   mm, ' ', '-', oe, ae, 'œ', 'æ']), Ps),
    atomic_list_concat(Ps, K0),
    ( sans_melange(K0) -> K = K0 ; cas_aleatoire_b_defaut(K) ),
    atom_chars(K, Cs),
    oracle(Cs, Exige, Permis),
    (   variantes(K, Vs),
        sort(Vs, Vs), \+ memberchk(K, Vs),
        forall(member(E, Exige), memberchk(E, Vs)),
        forall(member(V, Vs), memberchk(V, Permis)),
        forall(member(V, Vs), ( variantes(V, Ws), memberchk(K, Ws) ))
    ->  true
    ;   ( variantes(K, Obtenu) -> true ; Obtenu = echec ),
        format(user_error, "~nB, graine ~w, cas ~w : cle=~q exige=~q permis=~q obtenu=~q~n", [Graine, N, K, Exige, Permis, Obtenu]),
        fail
    ).
cas_aleatoire_b_defaut('sécheresse de soeur').
% « ↔ » n'est symétrique que sur une clé qui ne mêle pas les deux graphies d'une même ligature
sans_melange(K) :-
    \+ ( sub_atom(K, _, _, _, oe), sub_atom(K, _, _, _, 'œ') ),
    \+ ( sub_atom(K, _, _, _, ae), sub_atom(K, _, _, _, 'æ') ).

% l'oracle : V1 (les deux paires, les deux sens, toutes les occurrences), V2 (une position), compositions permises (L1, L2)
oracle(Cs, Exige, Permis) :-
    atom_chars(K, Cs),
    findall(V, v1(K, V), V1s),
    findall(V, ( v2(Cs, exige, Ds), atom_chars(V, Ds) ), V2e),
    findall(V, ( v2(Cs, permis, Ds), atom_chars(V, Ds) ), V2p),
    append(V1s, V2e, E0), sort(E0, E1), delete(E1, K, Exige),
    findall(W, ( member(U, [K|V2p]), v1s(U, W) ), C1),
    findall(W, ( member(U, V1s), atom_chars(U, Us), v2(Us, permis, Ds), atom_chars(W, Ds) ), C2),
    append([V1s, V2p, C1, C2], P0), sort(P0, P1), delete(P1, K, Permis).
v1(K, V) :- member(A-B, [oe-'œ', 'œ'-oe, ae-'æ', 'æ'-ae]), remplacer(K, A, B, V), V \== K.
v1s(K, W) :- v1(K, U), ( W = U ; v1(U, W) ).
remplacer(K, A, B, V) :- atomic_list_concat(Ps, A, K), atomic_list_concat(Ps, B, V).

v2(Cs, Niveau, Ds) :-
    append(Avant, [E|Apres], Cs), echange(E, F), apres_e_muet(Apres, Niveau), append(Avant, [F|Apres], Ds).
echange('é', 'è'). echange('è', 'é').
apres_e_muet(S, Niveau) :- attaque(S, [e|R]), suite(R, Niveau).
attaque([C|R], R) :- consonne(C).
attaque([A, B|R], R) :-
    atom_concat(A, B, G), memberchk(G, [bl, br, ch, cl, cr, dr, fl, fr, gl, gn, gr, pl, pr, qu, gu, tr, vr, th, ph]).
suite(R, _) :- fin_de_mot(R), !.
suite([s|R], _) :- fin_de_mot(R), !.
suite([s, s, V|_], Niveau) :- !, voyelle(V, Niveau).
suite([C, V|_], Niveau) :- consonne(C), voyelle(V, Niveau), !.
suite([A, h, V|_], permis) :- memberchk(A, [c, p, t]), voyelle(V, permis), !.
suite([g, n, V|_], permis) :- voyelle(V, permis).
fin_de_mot([]).
fin_de_mot([C|_]) :- memberchk(C, [' ', '-', '\'', '’']).
consonne(C) :- memberchk(C, [b, c, d, f, g, h, j, k, l, m, n, p, q, r, s, t, v, w, x, z, 'ç']).
voyelle(V, _) :- memberchk(V, [a, e, i, o, u]), !.
voyelle(V, permis) :- memberchk(V, ['é', 'è', 'ê', y, 'œ', 'æ', 'à', 'â', 'î', 'ô', 'û', 'ë', 'ï']).

% =================================================================================================================================
% B.2 L'interface de K
% =================================================================================================================================

% les synsets du petit K : décalage-formes WordNet (anglais), formes de WOLF (français)
synset_n(2, [e02], ['sœur']).              synset_n(3, [e03], ['sècheresse']).
synset_n(4, [e04], ['cœur']).              synset_n(5, [e05], [noeud]).
synset_n(6, [e06], ['évènement']).         synset_n(7, [e07], ['vènerie']).
synset_n(8, [e08], ['vénerie']).           synset_n(9, [e09], ['grêle']).
synset_n(10, [e10], ['nævus']).            synset_n(11, [e11], ['belle-sœur']).
synset_n(12, [e12], ['oeil de zorg']).     synset_n(13, [e13], ['œil-de-zorg']).
synset_n(14, [e14], ['zœrk']).             synset_n(15, [zoerk], []).
synset_n(16, ['zorgœn'], []).              synset_n(17, [e17], ['mœurs']).
synset_n(18, [e18], ['cèleréde']).         synset_n(19, [e19], ['célerède']).
synset_n(20, [e20], ['vœu']).              synset_n(21, [e21], [voeu]).
synset_n(22, [e22], ['zœuvrer']).          synset_n(23, [e23], [foetus]).
synset_n(24, [e24], ['fœtus']).            synset_n(25, [e25], ['bœuf']).
synset_n(26, [e26], ['prêteur']).          synset_n(27, [e27], ['préteur']).
synset_n(28, [e28], ['œuf']).              synset_n(29, [e29], ['œuf']).
synset_n(30, [e30], ['petite sœur']).
synset_v(1, [v01], [zoeuvrer]).            synset_v(2, [v02], ['nœuzer']).

n(N, S) :- S is 190000000 + N.
v(N, S) :- S is 290000000 + N.

% lexicalisations attestées par un jugement d'essai ; « mœurs » est contestée ; le reste est non attesté
attestee_(4, 'cœur'). attestee_(24, 'fœtus'). attestee_(25, 'bœuf'). attestee_(28, 'œuf').

dossier_tmp(D) :-
    (   racine_tmp_(D) -> true
    ;   tmp_file(mots_fr, D), make_directory_path(D), assertz(racine_tmp_(D)) ).

ecrire(Fichier, Texte) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

donnees_synthetiques(D, FN, FV, FW, FJ) :-
    atom_concat(D, '/wordnet', DN), atom_concat(D, '/wolf', DW), make_directory_path(DN), make_directory_path(DW),
    atom_concat(DN, '/data.noun', FN), atom_concat(DN, '/data.verb', FV), atom_concat(DW, '/wn-data-fra.tab', FW),
    atom_concat(D, '/jugements_mots.pl', FJ),
    findall(L, ( synset_n(N, En, _), length(En, C), findall(T, ( member(E, En), format(atom(T), '~w 0', [E]) ), Ts),
                 atomic_list_concat(Ts, ' ', Mots),
                 format(atom(L), '~|~`0t~d~8+ 03 n ~|~`0t~d~2+ ~w 000 | synset invente ~d\n', [90000000 + N, C, Mots, N]) ), Ln),
    atomic_list_concat(Ln, TN), ecrire(FN, TN),
    findall(L, ( synset_v(N, [E], _),
                 format(atom(L), '~|~`0t~d~8+ 29 v 01 ~w 0 000 01 + 02 00 | verbe invente ~d\n', [90000000 + N, E, N]) ), Lv),
    atomic_list_concat(Lv, TV), ecrire(FV, TV),
    findall(L, ( ( synset_n(N, _, Fr), P = n ; synset_v(N, _, Fr), P = v ), member(F, Fr),
                 format(atom(L), '~|~`0t~d~8+-~w\tfra:lemma\t~w\n', [90000000 + N, P, F]) ), Lw0),
    list_to_set(Lw0, Lw), atomic_list_concat(['# synthetique\tfra\thttps://example.invalid/s\tCeCILL-C\n'|Lw], TW), ecrire(FW, TW),
    findall(J, jugement_ligne(J), Js), atomic_list_concat(Js, TJ), ecrire(FJ, TJ).

jugement_ligne(L) :-
    attestee_(N, F), jugement_lex(N, F, attestee, fixture_a, j_att, L).
jugement_ligne(L) :-
    member(St-S-P, [attestee-fixture_a-j_cont_a, rejetee-fixture_b-j_cont_r]), jugement_lex(17, 'mœurs', St, S, P, L).
jugement_ligne(L) :-
    jugement_texte(j_x_coeur, exhaustivite(fr, n, 'cœur'), attestee, fixture_a, L).
jugement_lex(N, F, Statut, Src, Pre, L) :-
    format(atom(C), 'wn30:~|~`0t~d~8+-n', [90000000 + N]),
    format(atom(I), '~|~`0t~d~8+-n/~w', [90000000 + N, F]),
    atomic_list_concat([Pre, '_', N], Etiq),
    jugement_texte(Etiq, lexicalisation(wolf, I, C), Statut, Src, L).
jugement_texte(Etiq, Sel, Statut, Src, L) :-
    format(atom(L), "jugement(~q, ~q, ~q, personne(~q), relecture_de_test, iconographie_fr, guide_0_1, '2026-12-06', 'essai', []).~n",
           [Etiq, Sel, Statut, Src]).

remplacer_une(A, B, T0, T) :-
    atomic_list_concat(Ps, A, T0), Ps = [_, _], atomic_list_concat(Ps, B, T).

% la configuration CI, dont WordNet, WOLF et les jugements sont ceux du test
configuration(Mode, D, FCfg) :-
    donnees_synthetiques(D, FN, FV, FW, _),
    racine(R), directory_file_path(R, 'oedipamaas/k/configs/ci.pl', F0),
    read_file_to_string(F0, S0, [encoding(utf8)]), split_string(S0, "\n", "", Lignes0),
    exclude(ligne_retiree, Lignes0, Lignes), atomic_list_concat(Lignes, '\n', T0),
    remplacer_une('\'jugements_ci.pl\'', '\'jugements_mots.pl\'', T0, T1),
    atomic_list_concat(['iconographie_fr, ', Mode, ').'], Mode1),
    remplacer_une('iconographie_fr, attestees_seules).', Mode1, T1, T2),
    file_directory_name(FN, DN), file_directory_name(FW, DW),
    format(atom(Ajout),
           "~nconfig(chemins_ressource, r(wordnet30, ~q)).~nconfig(chemins_ressource, r(wolf, ~q)).~nconfig(wordnet_fichier, ~q).~nconfig(wordnet_extraction, tout).~nconfig(wordnet_autres_fichiers, [f(v, ~q)]).~nconfig(sens_ouverts_categories, [n, v]).~nconfig(wolf_fichier, ~q).~nconfig(relation_exhaustivite, rx(x_coeur, fr, n, 'cœur', ['wn30:90000004-n'])).~n",
           [DN, DW, FN, FV, FW]),
    atom_concat(T2, Ajout, T),
    atom_concat(D, '/ci.pl', FCfg), ecrire(FCfg, T).

ligne_retiree(L) :-
    member(P, ["config(chemins_ressource, r(wordnet30", "config(chemins_ressource, r(wolf", "config(wordnet_fichier",
               "config(wordnet_graines", "config(wolf_fichier", "config(empreinte_declaree, d('tests/donnees_ci/wordnet",
               "config(empreinte_declaree, d('tests/donnees_ci/wolf"]),
    sub_string(L, 0, _, _, P), !.

construire(Mode, Sortie) :-
    (   dossier_k(Mode, Sortie, Code) -> true
    ;   dossier_tmp(Base), atomic_list_concat([Base, '/', Mode], D), make_directory_path(D),
        configuration(Mode, D, Cfg),
        atom_concat(D, '/sortie', Sortie), make_directory_path(Sortie),
        racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
        process_create(path(swipl), [P, '--config', Cfg, '--sortie', Sortie],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        set_stream(O, encoding(utf8)), set_stream(E, encoding(utf8)),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, St), ( St = exit(Code) -> true ; Code = St ),
        ( Code == 0 -> true ; format(user_error, "construction du K (~w) : ~w~n~s~n", [Mode, St, Err]) ),
        assertz(dossier_k(Mode, Sortie, Code))
    ),
    (   Code == 0 -> true ; throw(error(construction_du_k_de_test_en_echec(Mode, Code), _)) ).

% --- le processus fils : charge le K, répond à des requêtes q(Id, Gabarit, But) --------------------------------------------------
script_fils("
:- initialization(main, main).
main([Module, K, FQ]) :-
    set_stream(user_output, encoding(utf8)),
    use_module(Module, []),
    catch((connaissances_k:charger(K), C = ok), Ec, C = erreur(Ec)),
    emettre(charger, C),
    setup_call_cleanup(open(FQ, read, S, [encoding(utf8)]), read_term(S, Qs, []), close(S)),
    forall(member(q(Id, T, B), Qs),
           ( catch(( findall(T, connaissances_k:B, Sols), R = ok(Sols) ), E, R = erreur(E)), emettre(Id, R) )).
emettre(Id, R) :- writeq(r(Id, R)), write('.'), nl.
").

% lancer(+K, +Valeur (absente | atome), +Requetes, -Resultats, -Erreurs)
lancer(K, Valeur, Qs, Rs, Err) :-
    dossier_tmp(D), atom_concat(D, '/fils.pl', FS), atom_concat(D, '/requetes.pl', FQ),
    script_fils(Txt), ecrire(FS, Txt),
    setup_call_cleanup(open(FQ, write, SQ, [encoding(utf8)]), format(SQ, "~q.~n", [Qs]), close(SQ)),
    racine(R), directory_file_path(R, 'oedipamaas/k/connaissances_k', Mod),
    ( getenv('OEDIPAMAAS_VARIANTES_FR', Ancien) -> true ; Ancien = absente ),
    regler(Valeur),
    setup_call_cleanup(
        process_create(path(swipl), [FS, Mod, K, FQ],
                       [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        ( set_stream(O, encoding(utf8)), set_stream(E, encoding(utf8)),
          read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, _) ),
        ( close(O), close(E), regler(Ancien) )),
    split_string(Out, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, Id-Res]>>term_string(r(Id, Res), L), Ls, Rs).
regler(absente) :- !, unsetenv('OEDIPAMAAS_VARIANTES_FR').
regler(V) :- setenv('OEDIPAMAAS_VARIANTES_FR', V).

% --- les mots interrogés : cas(Id, Langue, Categorie, Mot, SensSansOption, SensAvecOption), en mode complet ----------------------
nfd(A, B) :- unicode_nfd(A, B).
cas(soeur, fr, n, soeur, [], [2]).
cas(soeur_direct, fr, n, 'sœur', [2], [2]).
cas(soeur_majuscule, fr, n, 'Soeur', [], [2]).
cas(secheresse, fr, n, 'sécheresse', [], [3]).
cas(secheresse_nfd, fr, n, W, [], [3]) :- nfd('sécheresse', W).
cas(secheresse_direct, fr, n, 'sècheresse', [3], [3]).
cas(coeur, fr, n, coeur, [], [4]).
cas(noeud_inverse, fr, n, 'nœud', [], [5]).
cas(evenement, fr, n, 'événement', [], [6]).
cas(repli_jamais_addition_e_aigu, fr, n, 'vénerie', [8], [8]).
cas(repli_jamais_addition_e_grave, fr, n, 'vènerie', [7], [7]).
cas(grele_grave, fr, n, 'grèle', [], []).
cas(grele_sans_accent, fr, n, grele, [], []).
cas(grele_direct, fr, n, 'grêle', [9], [9]).
cas(naevus, fr, n, naevus, [], [10]).
cas(belle_soeur, fr, n, 'belle-soeur', [], [11]).
% « _ » et « - » sont lus comme des ESPACES, jamais l'un comme l'autre : « belle_soeur » n'atteint pas « belle-sœur »
cas(souligne_n_est_pas_trait_d_union, fr, n, belle_soeur, [], []).
cas(petite_soeur_souligne, fr, n, petite_soeur, [], [30]).
cas(petite_soeur_trait_d_union, fr, n, 'petite-soeur', [], [30]).
cas(une_cle_actuelle_a_un_sens, fr, n, 'oeil-de-zorg', [12], [12]).
cas(zoerk_fr, fr, n, zoerk, [], [14]).
cas(zoerk_en, en, n, zoerk, [15], [15]).
cas(anglais_ligature_jamais_touche, en, n, 'zœrk', [], []).
cas(anglais_zorgoen_jamais_touche, en, n, zorgoen, [], []).
cas(repli_reste_dans_la_langue, fr, n, zorgoen, [], []).
cas(moeurs_contestee, fr, n, moeurs, [], [17]).
cas(deux_positions, fr, n, 'céleréde', [], [18, 19]).
cas(voeu, fr, n, voeu, [21], [21]).
cas(voeu_ligature, fr, n, 'vœu', [20], [20]).
cas(categorie_nom, fr, n, zoeuvrer, [], [22]).
cas(categorie_verbe, fr, v, zoeuvrer, [v(1)], [v(1)]).
cas(variante_d_une_autre_categorie, fr, n, noeuzer, [], []).
cas(variante_verbe, fr, v, noeuzer, [], [v(2)]).
cas(boeuf, fr, n, boeuf, [], [25]).
cas(preteur_circonflexe, fr, n, 'prêteur', [26], [26]).
cas(preteur_aigu, fr, n, 'préteur', [27], [27]).
cas(oeuf, fr, n, oeuf, [], [28, 29]).
cas(foetus_, fr, n, foetus, [23], [23]).

noeud_(v(N), S) :- !, v(N, S).
noeud_(N, S) :- n(N, S).
noeuds(L, Ns) :- maplist(noeud_, L, Ns0), sort(Ns0, Ns).

% en attestees_seules, seuls les sens attestés sont visibles : WordNet (ressource éditoriale, lu) et les sens français jugés
en_mode(complet, _, L, L).
en_mode(attestees_seules, en, L, L).
en_mode(attestees_seules, fr, L0, L) :- include([X]>>( integer(X), attestee_(X, _) ), L0, L).

% le mot écrit comme dans K, pour chaque mot que le repli sert
graphie_k(soeur, 'sœur').            graphie_k(soeur_majuscule, 'sœur').  graphie_k(secheresse, 'sècheresse').
graphie_k(coeur, 'cœur').            graphie_k(noeud_inverse, noeud).     graphie_k(evenement, 'évènement').
graphie_k(naevus, 'nævus').          graphie_k(belle_soeur, 'belle-sœur'). graphie_k(zoerk_fr, 'zœrk').
graphie_k(moeurs_contestee, 'mœurs'). graphie_k(categorie_nom, 'zœuvrer'). graphie_k(variante_verbe, 'nœuzer').
graphie_k(boeuf, 'bœuf').            graphie_k(oeuf, 'œuf').
graphie_k(petite_soeur_souligne, 'petite sœur'). graphie_k(petite_soeur_trait_d_union, 'petite sœur').

requetes(Qs) :-
    findall(q(sens(Id), S, sens(L, C, W, S)), cas(Id, L, C, W, _, _), Q1),
    findall(q(fond(Id, N), F, fondement(sens(L, C, W, N), F)),
            ( cas(Id, L, C, W, _, On), member(X, On), noeud_(X, N) ), Q2),
    findall(q(fond_k(Id, N), F, fondement(sens(L, C, Wk, N), F)),
            ( cas(Id, L, C, _, _, On), graphie_k(Id, Wk), member(X, On), noeud_(X, N) ), Q3),
    findall(q(retenu(Id), x, retenu(L, C, W)), cas(Id, L, C, W, _, _), Q4),
    findall(q(exh(Id), x, exhaustif(sens(L, C, W))), cas(Id, L, C, W, _, _), Q5),
    n(7, S7), n(14, S14), n(4, S4),
    Q6 = [ q(libre(soeur), L1-C1-S1, sens(L1, C1, soeur, S1)),
           q(libre(zoerk), L2-C2-S2, sens(L2, C2, zoerk, S2)),
           q(libre(zoeuvrer), L3-C3-S3, sens(L3, C3, zoeuvrer, S3)),
           q(fond_absent(venerie), F4, fondement(sens(fr, n, 'vénerie', S7), F4)),
           q(fond_absent(anglais), F5, fondement(sens(en, n, zoerk, S14), F5)),
           q(exh_direct, x, exhaustif(sens(fr, n, 'cœur'))),
           q(fond_exh_variante, F6, fondement(exhaustif(sens(fr, n, coeur)), F6)),
           q(sens_coeur_direct, S4, sens(fr, n, 'cœur', S4)),
           q(cles_du_mot(soeur), K1, cles_du_mot(soeur, K1)),
           q(cles_du_mot(seche), K2, cles_du_mot('sécheresse', K2)),
           q(cles_du_lemme(soeur), K3, k_cles:cles_du_lemme('belle-soeur', K3)) ],
    append([Q1, Q2, Q3, Q4, Q5, Q6], Qs).

% resultat(+Mode, +Option (sans | avec), +Id, -Solutions) : une seule exécution par couple ; une erreur fait échouer le test
resultat(Mode, Option, Id, Sols) :-
    (   resultats_(Mode-Option, Rs) -> true
    ;   construire(Mode, K), requetes(Qs),
        ( Option == sans -> V = absente ; valeur_active(V) ),
        lancer(K, V, Qs, Rs, Err),
        ( Err == "" -> true ; format(user_error, "fils ~w ~w : ~s~n", [Mode, Option, Err]) ),
        assertz(resultats_(Mode-Option, Rs))
    ),
    (   memberchk(charger-ok, Rs) -> true ; memberchk(charger-C, Rs), throw(error(chargement_du_k(C), _)) ),
    (   member(I-R, Rs), I == Id -> true ; throw(error(pas_de_reponse(Id), _)) ),
    (   R = ok(Sols) -> true ; throw(error(erreur_du_fils(Id, R), _)) ).

ids_cas(Ids) :- findall(Id, cas(Id, _, _, _, _, _), Ids).
sens_attendus(Mode, Option, Id, Ns) :-
    once(( cas(Id, Lg, _, _, Off, On), ( Option == sans -> L0 = Off ; L0 = On ), en_mode(Mode, Lg, L0, L), noeuds(L, Ns) )).
un_cas(Id) :- ids_cas(Ids), member(Id, Ids).

% en attestees_seules, « foetus » a sa clé propre retenue et sans sens visible, une variante attestée : ambigu (L5)
ambigu(attestees_seules, avec, foetus_).

:- begin_tests(mots_fr_k_sans_option).

test(sens_inchanges_sans_option, [forall(( member(Mode, [complet, attestees_seules]), un_cas(Id) ))]) :-
    resultat(Mode, sans, sens(Id), S0), sort(S0, S), sens_attendus(Mode, sans, Id, A),
    assertion(S == A).

test(fondement_absent_pour_un_mot_sans_sens, [forall(member(Id-N, [soeur-2, secheresse-3, coeur-4]))]) :-
    n(N, X), resultat(complet, sans, fond(Id, X), F), assertion(F == []).

test(enumeration_libre_sans_option) :-
    n(15, E), v(1, V1),
    resultat(complet, sans, libre(soeur), A), assertion(A == []),
    resultat(complet, sans, libre(zoerk), B), assertion(B == [en-n-E]),
    resultat(complet, sans, libre(zoeuvrer), C), assertion(C == [fr-v-V1]).

test(retenu_sans_option) :-
    resultat(attestees_seules, sans, retenu(soeur_direct), A), assertion(A \== []),
    resultat(attestees_seules, sans, retenu(soeur), B), assertion(B == []),
    resultat(attestees_seules, sans, retenu(oeuf), C), assertion(C == []).

% le K de test dit bien ce que le test suppose : le mot exhaustif, écrit comme dans K, l'est
test(temoin_le_mot_ecrit_comme_dans_k_est_exhaustif, [forall(member(Mode-Option, [complet-sans, complet-avec, attestees_seules-sans]))]) :-
    resultat(Mode, Option, exh_direct, E), assertion(E \== []).

test(cles_inchangees, [forall(member(Option, [sans, avec]))]) :-
    resultat(complet, Option, cles_du_mot(soeur), A), assertion(A == [[soeur]]),
    resultat(complet, Option, cles_du_mot(seche), B), assertion(B == [['sécheresse']]),
    resultat(complet, Option, cles_du_lemme(soeur), C), assertion(C == [['belle soeur', 'belle-soeur']]).

:- end_tests(mots_fr_k_sans_option).

:- begin_tests(mots_fr_k_avec_option).

% repli seulement si aucune clé actuelle n'a de sens ; catégorie et langue respectées ; anglais jamais touché
test(sens_avec_option, [forall(( member(Mode, [complet, attestees_seules]), un_cas(Id), \+ ambigu(Mode, avec, Id) ))]) :-
    resultat(Mode, avec, sens(Id), S0), sort(S0, S), sens_attendus(Mode, avec, Id, A),
    assertion(S == A).

% chaque solution une seule fois
test(sens_sans_doublon, [forall(un_cas(Id))]) :-
    resultat(complet, avec, sens(Id), S), msort(S, M), sort(S, U), assertion(M == U).

test(enumeration_libre_avec_option) :-
    n(2, S2), n(14, F), n(15, E), n(22, N22), v(1, V1),
    resultat(complet, avec, libre(soeur), A), assertion(A == [fr-n-S2]),
    resultat(complet, avec, libre(zoerk), B0), msort(B0, B), assertion(B == [en-n-E, fr-n-F]),
    resultat(complet, avec, libre(zoeuvrer), C0), msort(C0, C), assertion(C == [fr-n-N22, fr-v-V1]).

% INV-K1 : exactement un fondement par sens visible, celui du lien trouvé
test(fondement_un_seul_et_celui_du_lien_trouve, [forall(( member(Mode, [complet, attestees_seules]), graphie_k(Id, _),
                                                         cas(Id, Lg, _, _, _, On), en_mode(Mode, Lg, On, Vis), member(X, Vis),
                                                         noeud_(X, N) ))]) :-
    resultat(Mode, avec, fond(Id, N), F),
    resultat(Mode, avec, fond_k(Id, N), Fk),
    assertion(Fk = [_]), assertion(F == Fk).

% aucun statut ne monte : non attesté reste non attesté, contesté reste contesté, attesté reste attesté
test(statut_non_atteste) :-
    n(2, N), resultat(complet, avec, fond(soeur, N), F),
    assertion(F = [hypothese(connaissance_non_attestee, _, _)]).
test(statut_conteste) :-
    n(17, N), resultat(complet, avec, fond(moeurs_contestee, N), F),
    assertion(F = [hypothese(connaissance_contestee, _, _)]).
test(statut_atteste) :-
    n(4, N), resultat(complet, avec, fond(coeur, N), F), assertion(F = [attestee(_)]).

test(fondement_coherent_avec_sens_quand_sens_est_vide, [forall(member(Id-N, [venerie-7, anglais-14]))]) :-
    resultat(complet, avec, fond_absent(Id), F), assertion(F == []), assertion(integer(N)).

test(aucun_fondement_en_attestees_seules_pour_un_sens_cache, [forall(member(Id-N, [soeur-2, secheresse-3, moeurs_contestee-17]))]) :-
    n(N, X), resultat(attestees_seules, avec, fond(Id, X), F), assertion(F == []).

% le repli ne rend aucun mot exhaustif (L3)
test(le_repli_ne_rend_pas_exhaustif, [forall(member(Mode, [complet, attestees_seules]))]) :-
    resultat(Mode, avec, exh(coeur), E), assertion(E == []),
    resultat(Mode, avec, fond_exh_variante, F), assertion(F == []).

% l'inventaire du mot (L4) : le mot servi par une clé retenue est retenu
test(retenu_quand_la_cle_du_repli_est_retenue, [forall(member(Id, [soeur, secheresse, oeuf]))]) :-
    resultat(attestees_seules, avec, retenu(Id), R), assertion(R \== []).

test(pas_retenu_quand_la_cle_du_repli_ne_l_est_pas, [forall(member(Id, [coeur, boeuf, grele_grave, grele_sans_accent]))]) :-
    resultat(attestees_seules, avec, retenu(Id), R), assertion(R == []).

% la clé propre retenue le reste (L5)
test(cle_propre_retenue_le_reste) :-
    construire(attestees_seules, K), valeur_active(V),
    lancer(K, V, [q(r, x, retenu(fr, n, foetus))], Rs, _),
    memberchk(r-R, Rs), assertion(R = ok([_|_])).

:- end_tests(mots_fr_k_avec_option).

% preference.pl : l'index des rangs est simulé (rang_sens/6), dans le fils ; Mot : le mot du texte, S : le sens témoin
rang_du_candidat(Valeur, Mot, S, Cle) :-
    construire(complet, K), racine(R), directory_file_path(R, 'oedipamaas/socle/preference', P),
    n(4, S4), n(8, S8),
    Qs = [ q(charge, x, use_module(P, [])),
           q(index, x, ( assertz(rangs_sens:rang_sens(fr, n, 'cœur', S4, 3, t)),
                         assertz(rangs_sens:rang_sens(fr, n, 'vénerie', S8, 2, t)),
                         assertz(rangs_sens:rang_sens(fr, n, 'vènerie', S8, 1, t)),
                         assertz(preference:index_pret(rang_traduction_cumule, t)) )),
           q(rang, C, preference:cle_candidat(rang_traduction_cumule, ctx(fr, x),
                                              candidat(type(v, Mot), appui(a, b, c, couverture(Mot, S, t)), d, e), C)) ],
    lancer(K, Valeur, Qs, Rs, _),
    memberchk(rang-Res, Rs), ( Res = ok([Cle|_]) -> true ; throw(error(rang_sans_reponse(Res), _)) ).

:- begin_tests(mots_fr_preference).

test(rang_du_sens_servi_par_le_repli) :-
    valeur_active(V), n(4, S), rang_du_candidat(V, coeur, S, C), assertion(C == r(0, 3)).

test(rang_inchange_sans_option) :-
    n(4, S), rang_du_candidat(absente, coeur, S, C), assertion(C == r(1, 0)).

% le repli n'ajoute pas un rang meilleur à un mot servi par sa propre clé
test(rang_d_un_mot_servi_directement_inchange) :-
    valeur_active(V), n(8, S), rang_du_candidat(V, 'vénerie', S, C), assertion(C == r(0, 2)).

:- end_tests(mots_fr_preference).

:- begin_tests(mots_fr_option).

% « lue une fois » : un changement de l'environnement après la première lecture ne change rien
test(lue_une_fois, [forall(member(Debut-Attendu, [absente-sans, active-avec]))]) :-
    construire(complet, K), valeur_active(V),
    ( Debut == absente -> Val = absente, Changer = setenv('OEDIPAMAAS_VARIANTES_FR', V)
    ; Val = V, Changer = unsetenv('OEDIPAMAAS_VARIANTES_FR') ),
    lancer(K, Val, [q(a, S, sens(fr, n, soeur, S)), q(chg, x, Changer), q(b, S2, sens(fr, n, coeur, S2))], Rs, _),
    memberchk(a-A, Rs), memberchk(b-B, Rs),
    n(2, N2), n(4, N4),
    (   Attendu == sans -> assertion(A == ok([])), assertion(B == ok([]))
    ;   assertion(A == ok([N2])), assertion(B == ok([N4])) ).

% une valeur inconnue est une erreur (option_fermee:parmi/2), jamais un repli silencieux sur « désactivée »
test(valeur_inconnue_erreur) :-
    construire(complet, K),
    lancer(K, valeur_inconnue_zz, [q(a, S, sens(fr, n, soeur, S))], Rs, Err),
    (   member(_-erreur(error(type_error(oneof(_), _), _)), Rs) -> true
    ;   sub_string(Err, _, _, _, "oneof") -> true
    ;   format(user_error, "aucune erreur pour une valeur inconnue : ~q~n", [Rs]), fail
    ).

:- end_tests(mots_fr_option).
