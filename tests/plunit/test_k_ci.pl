/*  K construit depuis les EXTRAITS REDISTRIBUABLES de tests/donnees_ci/ (oedipamaas/k/configs/ci.pl), jamais depuis les ressources
    intégrales : la chaîne importer (WordNet 3.0, WOLF, DBnary, AAT), transformer, qualifier, valider, compiler, puis le chargeur du
    noyau (docs/SPECIFICATION_K.md, §§ 6 et 7). Aucun prérequis hors du dépôt (ni UDPipe, ni /home/user/donnees) : ce fichier court
    dans le job de la CI qui n'a pas les ressources, et dans la CI ordinaire. Il ne se saute jamais.

    La commande est celle de la spécification (§ 6.3), lancée depuis la racine du dépôt (la configuration lit ses chemins tels
    qu'écrits, relatifs à cette racine) :
        swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/ci.pl --sortie DOSSIER

    CE QUE CE TEST ÉTABLIT : la chaîne tourne sur de vraies lignes de ces quatre ressources, le K produit est chargeable, il porte
    usage(tests) (ses jugements sont des essais `fixture_*`), les empreintes des fichiers lus sont celles que la configuration
    déclare (INV-R2), deux constructions donnent les mêmes octets.
    CE QU'IL NE DIT PAS : que les connaissances sont justes, ni que K est complet (ce sont des extraits).

    L'ÉTAT DU FRANÇAIS, DIT TEL QUEL (§ 7.1, règle 2, mode intérimaire `attestees_seules`) : aujourd'hui, AUCUN mot français n'est
    visible du noyau. Un mot n'est visible que si tout son inventaire de sens (toutes les lexicalisations de sa clé, toutes ressources
    et toutes langues, hormis les rejetées) est attesté ; or les lexicalisations françaises (WOLF, DBnary) ne sont que proposées sans
    jugement, et les extraits gardent l'inventaire complet des mots lus (les sens « ouverts » hors du sous-arbre). Le test le CONSTATE :
    s'il échoue un jour parce qu'un mot français devient visible, c'est que l'état du français a changé, et le test se révise avec la
    spécification ; on ne l'affaiblit pas et on ne le masque pas.  */
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module('../../oedipamaas/k/lire_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(filesex)).
:- encoding(utf8).

% --- la racine du dépôt, la commande, les dossiers de sortie -------------------------------------------------------------------
racine(R) :- source_file(connaissances_k:charger(_), F), file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).
construire_pl(P) :- racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P).
config_ci('oedipamaas/k/configs/ci.pl').

:- dynamic dossier_construit/2.

% construire(+Nom, -Dossier, -Code) : construit K dans un dossier temporaire neuf ; Code est le code de sortie de la commande
construire(Nom, Dossier, Code) :-
    (   dossier_construit(Nom, D0) -> Dossier = D0, dossier_code(Nom, Code)
    ;   tmp_file(k_ci, D1), make_directory_path(D1), Dossier = D1,
        racine(R), construire_pl(P), config_ci(C),
        process_create(path(swipl), [P, '--config', C, '--sortie', Dossier],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut),
        (   Statut = exit(Code) -> true ; Code = Statut ),
        (   Code == 0 -> true ; format(user_error, "construction de K (CI) : ~w~n~s~n", [Statut, Err]) ),
        assertz(dossier_construit(Nom, Dossier)), assertz(dossier_code(Nom, Code))
    ).
:- dynamic dossier_code/2.

preparer :-
    construire(a, D, Code),
    (   Code == 0 -> true ; throw(error(construction_de_k_ci_en_echec(Code), _)) ),
    connaissances_k:charger(D).

dossier(D) :- dossier_construit(a, D).
termes_k(Ts) :- dossier(D), directory_file_path(D, 'k.pl', F), lire_termes(F, k, Ts).
manifeste_k(M) :- dossier(D), directory_file_path(D, 'manifeste.pl', F), lire_termes(F, manifeste, M).

% une description écrite à la main : un mot, et ce qu'il faut pour que le noyau la lise
graphe(Fs, G) :-
    findall(A, ( member(F, Fs), arg(1, F, A), F = entite(_, _, _) ), As),
    findall(Q, ( member(A, As), member(Q, [polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0), sort(Ps0, Ps),
    append([[texte("x"), doc(fr, inconnu)], Fs, Qs, Ps], G).

sha_file_hex(F, Hex) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]), atom_string(Hex, H).

:- begin_tests(k_ci, [setup(preparer)]).

% --- la construction ----------------------------------------------------------------------------------------------------------
test(la_construction_rend_0_sans_violation_primaire_ni_derivee) :-
    dossier_code(a, 0),
    dossier(D), directory_file_path(D, 'violations.pl', FV), lire_termes(FV, violations, Vs),
    forall(member(violation(R, N, _, _), Vs),
           ( N == signalement, memberchk(R, ['INV-N1', 'INV-N2', 'INV-N3', 'INV-ID3']) )).

test(le_k_porte_le_mode_et_l_usage_des_tests) :-
    manifeste_k(M),
    memberchk(mode(attestees_seules), M), memberchk(usage(tests), M),
    connaissances_k:mode(attestees_seules),
    connaissances_k:version(V), sub_atom(V, _, _, _, 'usage(tests)'), sub_atom(V, _, _, _, 'mode(attestees_seules)'),
    memberchk(empreinte_k(H), M), sub_atom(V, _, _, _, H), !.

% INV-R2 : les empreintes que le manifeste a LUES sont celles que la configuration déclare, et celles des extraits
test(les_fichiers_lus_sont_ceux_que_la_configuration_declare) :-
    manifeste_k(M), racine(R),
    config_ci(C), directory_file_path(R, C, CP), lire_termes(CP, config, Cfg),
    findall(Ch-Sha, member(config(empreinte_declaree, d(Ch, Sha)), Cfg), Declarees),
    length(Declarees, 6),
    forall(member(Ch-Sha, Declarees),
           ( directory_file_path(R, Ch, Abs), exists_file(Abs), sha_file_hex(Abs, Sha),
             file_base_name(Ch, Base), memberchk(fichier(_, _, Base, ShaLue, _), M),
             % une archive lue en flux porte l'empreinte de l'archive ; un fichier, celle de ses octets
             ShaLue == Sha )).

test(deux_constructions_donnent_les_memes_octets) :-
    construire(b, D2, 0), dossier(D1),
    forall(member(F, ['k.pl', 'manifeste.pl', 'violations.pl', 'jugements.pl']),
           ( directory_file_path(D1, F, P1), directory_file_path(D2, F, P2),
             read_file_to_string(P1, S1, []), read_file_to_string(P2, S2, []), S1 == S2 )).

% --- ce que K sait de WordNet et de l'AAT --------------------------------------------------------------------------------------------
% la règle de passage fait de l'hyperonymie « lion ⊑ félin » une inclusion, avec la provenance de chaque lien
test(lion_est_un_felin_par_la_regle_de_passage) :-
    connaissances_k:inclus(102129165, 102127808),
    connaissances_k:provenance_de_inclusion(102129165, 102127808, Regle, _-prov(F, _, IdO)),
    Regle == 'regle:hyperonymie_vers_inclusion_0_1', atom(F), IdO \== ''.
test(l_instance_n_est_pas_une_inclusion) :-
    termes_k(Ts),
    findall(A-B, member(relation(_, instance, [A, B], _, _, _), Ts), Is),
    forall(member(A-B, Is), \+ memberchk(inclusion_k(A, B, _, _, _), Ts)).
test(la_hierarchie_aat_seule_n_etablit_rien) :-
    once(connaissances_k:hierarchie_documentaire('aat:300375726', 'aat:300375725')),     % dragons, broader : legendary beings
    \+ connaissances_k:inclus('aat:300375726', 'aat:300375725'),
    \+ connaissances_k:sous('aat:300375726', 'aat:300375725').
% un lemme de WordNet dont tout l'inventaire est attesté (« feline » : un synset, aucune ligne de WOLF, aucune entrée de DBnary) est
% visible : « un feline » est établi, sans hypothèse
test(un_mot_dont_tout_l_inventaire_est_atteste_est_etabli_sans_hypothese) :-
    termes_k(Ts), \+ member(mot_retenu_k(n, feline, _, _), Ts),
    graphe([entite(e1, feline, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 102120997)), resultat(S, Ps, _)),
    S == etablie, Ps = [preuve(_, _, _, _, _, Hs)|_], Hs == [].
% § 7.1, règle 2 : « dragon » a des sens attestés (WordNet) et des sens seulement proposés (DBnary, WOLF) : il n'est PAS visible
test(un_mot_dont_l_inventaire_n_est_pas_tout_atteste_n_est_pas_visible) :-
    termes_k(Ts), once(member(mot_retenu_k(n, dragon, Att, NonAtt), Ts)), Att \== [], NonAtt \== [],
    \+ ( connaissances_k:sens(n, dragon, S), S \== dragon ).

% --- LE FRANÇAIS : l'état actuel, dit tel quel ----------------------------------------------------------------------------------------
% Aucun mot français lu de WOLF n'est visible du noyau : K:sens(n, Mot, S) ne rend que le mot lui-même (égalité), jamais un concept.
test(aucun_mot_francais_n_est_visible_du_noyau_en_mode_attestees_seules) :-
    termes_k(Ts),
    findall(F, ( member(entree(wolf, _, _, F, _, _), Ts) ), Fs0), sort(Fs0, Fs),
    length(Fs, N), N >= 100,                                         % l'extrait contient bien des formes françaises à constater
    findall(F-S, ( member(F, Fs), connaissances_k:sens(n, F, S), S \== F ), Visibles),
    assertion(Visibles == []).
% et les mots français des cinq textes français de la CI qui sont des formes de WOLF dans K : même constat
test(les_noms_francais_des_textes_de_la_ci_ne_sont_pas_visibles) :-
    forall(member(F, [lion, licorne, dragon, agneau, aigle, serpent]),
           \+ ( connaissances_k:sens(n, F, S), S \== F )).
% un jugement d'attestation ne rend pas le mot visible : « lion » (jugé deux fois, concordant) a d'autres sens non attestés
test(un_jugement_d_attestation_ne_rend_pas_le_mot_visible) :-
    termes_k(Ts),
    once(member(mot_retenu_k(n, lion, Att, NonAtt), Ts)), memberchk('wn30:02129165-n', Att), NonAtt \== [].

% --- la qualification : contestée, rejetée, autre périmètre, adjudiquée ------------------------------------------------------------------------
test(une_relation_contestee_n_appuie_rien) :-
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/aigle'), 'wn30:01613294-n'],
                                       proposee, contestee, connaissance_contestee)).
test(le_rejet_retire_la_relation_et_n_etablit_aucune_disjonction) :-
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/ai'), 'wn30:01613294-n'], rejetee, normal, rejet)).
test(le_jugement_d_un_autre_perimetre_ne_s_applique_pas) :-
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01726692-n/serpent'), _], proposee, normal, _)).
test(l_adjudication_rend_la_relation_attestee_et_cite_ses_jugements) :-
    termes_k(Ts),
    member(relation(Rel, lexicalisation, [e(wolf, _, '02412440-n/agneau'), _], _, _, _), Ts),
    member(qualification(Rel, attestee, normal, Eff, _), Ts),
    member(jugement(IdAdj, Rel, attestee, personne(fixture_adjudicateur), adjudication, _, _, _, _, Cites), Ts),
    Eff == [IdAdj], length(Cites, 2), !.

:- end_tests(k_ci).
