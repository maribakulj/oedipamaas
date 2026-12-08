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

    L'ÉTAT DU FRANÇAIS, DIT TEL QUEL (NOYAU_0_4.md, E1 et point 10, mode `attestees_seules`) : les inventaires sont PAR LANGUE (E1), et un mot retenu (un
    sens non attesté, contesté ou ouvert dans sa langue) garde ses seuls sens attestés (point 10, INV-K4). Les lexicalisations françaises (WOLF, DBnary) ne sont que
    proposées sans jugement : un mot français n'a donc de sens visible que ceux qu'un jugement d'essai atteste (lion, félin, licorne, agneau par adjudication) ; tout
    autre mot français (dragon, aigle, serpent…) est retenu sans aucun sens visible. Le test le CONSTATE à partir des jugements de configs/jugements_ci.pl (jamais de la
    sortie de K) : s'il échoue un jour parce qu'un autre sens français devient visible, c'est que l'état du français a changé, et le test se révise avec la
    spécification ; on ne l'affaiblit pas et on ne le masque pas. ADAPTATION 0.4 : en 0.3 aucun mot français n'était visible (inventaire = union des langues, point 10
    absent) ; ces unités sont celles de tests/plunit/test_k_verticale.pl, sur l'interface de K (sens/4, mot_retenu/5, retenu/3, fondement/2) et non plus sur
    `satisfaire/4` du noyau 0.3 : les preuves du noyau 0.4 sont celles de son banc et de la chaîne complète (tests/test_chaine_ci.py).  */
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
graphe(Fs, G) :- graphe(fr, Fs, G).
graphe(L, Fs, G) :-
    findall(A, ( member(F, Fs), arg(1, F, A), F = entite(_, _, _) ), As),
    findall(Q, ( member(A, As), member(Q, [polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0), sort(Ps0, Ps),
    append([[texte("x"), doc(L, inconnu)], Fs, Qs, Ps], G).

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
% un lemme de WordNet dont tout l'inventaire est attesté (« feline » : un synset, aucune ligne de WOLF, aucune entrée de DBnary) est visible et attesté :
% « un feline » est établi, sans hypothèse (son fondement est attestee, jamais hypothese ; il n'est pas retenu)
test(un_mot_dont_tout_l_inventaire_est_atteste_est_visible_sans_hypothese) :-
    termes_k(Ts), \+ member(mot_retenu_k(en, n, feline, _, _), Ts),
    findall(S, connaissances_k:sens(en, n, feline, S), Ss), Ss == [102120997],
    connaissances_k:fondement(sens(en, n, feline, 102120997), attestee(_)),
    \+ connaissances_k:fondement(sens(en, n, feline, 102120997), hypothese(_, _, _)),
    \+ connaissances_k:retenu(en, n, feline).
% NOYAU_0_4.md, point 10 : « dragon » (en) a des sens attestés (WordNet, AAT) et un sens hors de l'extrait : il est retenu, GARDE ses sens attestés (tous de
% fondement attestee), perd le sens non attesté, et n'a aucun exhaustif/1. (En 0.3 il n'était pas visible du tout.)
test(un_mot_dont_l_inventaire_n_est_pas_tout_atteste_est_retenu_et_garde_ses_sens_attestes) :-
    termes_k(Ts), once(member(mot_retenu_k(en, n, dragon, Att, NonAtt), Ts)), Att \== [], NonAtt \== [],
    connaissances_k:retenu(en, n, dragon),
    findall(S, connaissances_k:sens(en, n, dragon, S), Ss), Ss \== [],
    forall(member(S, Ss), connaissances_k:fondement(sens(en, n, dragon, S), attestee(_))),
    memberchk(109494388, Ss), \+ memberchk(ouvert(_), Ss),
    forall(member(Id, NonAtt), ( noeud_de_identifiant(Id, N), \+ memberchk(N, Ss) )),
    \+ connaissances_k:exhaustif(sens(en, n, dragon)).

% PAR LE NOYAU 0.4 (satisfaction:satisfaire/5, option obligatoire langue_requete/1) : « un feline » est établi contre type(v(x), 102120997), sans AUCUNE hypothèse de
% connaissance : le sens de « feline » est un fait attesté et le chemin est vide (R1, NOYAU_0_4.md § 3.2). Mais le K de la CI ne déclare aucune exhaustivité
% (aucune relation `exhaustivite`, § 1.3) : « sans déclaration, un lien positif devient conditionnel » (E6, § 0 ; § 3.2, R1 : `sens_inventorie(O, W)`). Le statut est donc
% `etablie_sous_hypotheses`, avec pour SEULE hypothèse l'inventaire non exhaustif (§ 3.4 : `etablie` exige aucune hypothèse, connaissance comprise).
test(le_noyau_etablit_un_feline_sans_hypothese_de_connaissance) :-
    graphe(en, [entite(e1, feline, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 102120997)), [langue_requete(en)], resultat(S, Ps, _)),
    S == etablie_sous_hypotheses, Ps = [preuve(_, _, _, _, _, Hs)|_],
    Hs == [hyp(inventaire_non_exhaustif, sens_inventorie(e1, feline))].
% « lion » (fr) : mot retenu (sens non attestés : INV-K4, § 1.4), dont seul le sens attesté 102129165 est visible (point 10). Son sens est un fait attesté (aucune hypothèse de
% connaissance) ; n'ayant aucun exhaustif/1 (INV-K4), l'inventaire reste non exhaustif : R1 donne `sens_inventorie`, donc `etablie_sous_hypotheses`, avec cette seule hypothèse.
test(le_noyau_etablit_un_lion_francais_sous_la_seule_hypothese_d_inventaire) :-
    connaissances_k:retenu(fr, n, lion),
    graphe(fr, [entite(e1, lion, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 102129165)), [langue_requete(fr)], resultat(S, Ps, _)),
    S == etablie_sous_hypotheses, Ps = [preuve(_, _, _, _, _, Hs)|_],
    Hs == [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))].

% --- ce que la 0.4 demande de K lui-même -----------------------------------------------------------------------------------------------
% NOYAU_0_4.md, point 13 (INV-K6) : un K d'EXTRAITS déclare son périmètre restreint et un lexique partiel pour chacune des langues du noyau
test(le_k_d_extraits_declare_un_perimetre_restreint_et_un_lexique_partiel) :-
    termes_k(Ts),
    memberchk(perimetre_restreint_k(true), Ts),
    forall(member(L, [fr, en]), ( memberchk(lexique_partiel_k(L), Ts), connaissances_k:lexique_partiel(L) )),
    findall(L, member(lexique_partiel_k(L), Ts), Ls), msort(Ls, [en, fr]).
% la version de K : sept champs, dans l'ordre (K nommé ; noyau ; spécification ; mode ; périmètre ; usage ; empreinte du manifeste)
test(la_version_de_k_a_sept_champs) :-
    connaissances_k:version(V), atomic_list_concat(Champs, ' ; ', V), length(Champs, 7),
    Champs = [Nom, Noyau, _Spec, Mode, Perimetre, Usage, Emp],
    Nom == k_ci_0_1, Noyau == 'noyau 0.4', Mode == 'mode(attestees_seules)', Perimetre == 'perimetre(iconographie_fr)', Usage == 'usage(tests)',
    manifeste_k(M), memberchk(empreinte_k(H), M), format(atom(Attendue), 'empreinte(~w)', [H]), Emp == Attendue.

noeud_de_identifiant(Id, N) :-       % 'wn30:09494388-n' -> 109494388 ; les autres identifiants (aat:...) sont des nœuds tels quels
    (   atom(Id), sub_atom(Id, 0, 5, _, 'wn30:'), sub_atom(Id, 5, 8, _, Chiffres), atom_number(Chiffres, Num) -> N is 100000000 + Num
    ;   N = Id ).

% --- LE FRANÇAIS : l'état actuel, dit tel quel ----------------------------------------------------------------------------------------
% Les sens français visibles sont EXACTEMENT ceux que les jugements d'essai attestent (configs/jugements_ci.pl : lion → 02129165, félin → 02127808, licorne → 10737964
% et agneau → 02412440 par adjudication) : toute proposition de WOLF ou de DBnary reste invisible (NOYAU_0_4.md, E1 et point 10). Les nœuds attendus viennent des
% jugements, jamais de la sortie de K.
test(les_seuls_sens_francais_visibles_sont_ceux_que_les_jugements_attestent) :-
    termes_k(Ts),
    findall(F, ( member(entree(wolf, _, _, F, _, _), Ts) ), Fs0), sort(Fs0, Fs),
    length(Fs, N), N >= 100,                                         % l'extrait contient bien des formes françaises à constater
    findall(F-S, ( member(F, Fs), connaissances_k:sens(fr, n, F, S) ), Visibles),
    Visibles \== [],
    forall(member(F-S, Visibles),
           ( memberchk(S, [102129165, 102127808, 110737964, 102412440]), connaissances_k:fondement(sens(fr, n, F, S), attestee(_)) )),
    assertion(forall(member(S, [102129165, 102127808, 110737964, 102412440]), memberchk(_-S, Visibles))).
% et les noms français des textes de la CI : dragon, aigle (contesté) et serpent (jugement d'un autre périmètre) n'ont AUCUN sens visible ; lion, licorne et agneau
% n'ont que le sens attesté par un jugement
test(les_noms_francais_des_textes_de_la_ci_n_ont_que_leurs_sens_attestes) :-
    forall(member(F, [dragon, aigle, serpent]), \+ connaissances_k:sens(fr, n, F, _)),
    forall(member(F-Sens, [lion-102129165, licorne-110737964, agneau-102412440]),
           ( findall(S, connaissances_k:sens(fr, n, F, S), Ss), Ss == [Sens],
             connaissances_k:fondement(sens(fr, n, F, Sens), attestee(_)) )).
% un jugement d'attestation ne rend pas le mot « établi » en entier : « lion » (jugé deux fois, concordant) a d'autres sens non attestés ; le mot est retenu
% (par langue), garde son sens attesté (point 10) et n'a aucun exhaustif/1
test(un_jugement_d_attestation_ne_rend_pas_l_inventaire_certain) :-
    termes_k(Ts),
    once(member(mot_retenu_k(fr, n, lion, Att, NonAtt), Ts)), memberchk('wn30:02129165-n', Att), NonAtt \== [],
    connaissances_k:retenu(fr, n, lion), \+ connaissances_k:exhaustif(sens(fr, n, lion)).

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
