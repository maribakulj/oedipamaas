/*  Le test de bout en bout de la verticale 0.4 de K (docs/NOYAU_0_4.md, § 1 ; docs/SPECIFICATION_K.md, § 7), dans les DEUX modes.

    La chaîne : importer (WordNet 3.0, WOLF, DBnary français, AAT), transformer, qualifier, valider, compiler ; puis les assertions portent sur l'INTERFACE K 0.4
    (sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1) et sur les termes compilés. K est construit par la commande
    `swipl oedipamaas/k/construire.pl --config ... --sortie ...` ; si la sortie existe et que son manifeste correspond à la configuration, aux jugements et au code
    courants, elle est relue sans reconstruire. Les ressources sont des données non fiables hors du dépôt (/home/user/donnees/). Sans elles, l'unité ÉCHOUE (son setup lève
    une erreur qui nomme les fichiers absents) : une unité sautée ne compte jamais comme réussie. Seule la variable d'environnement OEDIPAMAAS_K_SAUTER la saute,
    explicitement, avec un message « SAUTÉ, NON RÉUSSI » sur la sortie d'erreur.

    ADAPTATION 0.4 (justifiée dans SYNTHESE.md) : en 0.3, ce fichier consommait K par le noyau (`satisfaire(connaissances_k, ...)`, `coder`), c'est-à-dire sens/3, et l'inventaire
    d'un mot était l'union des langues. En 0.4 le noyau change (tranche 1, autre branche) et l'inventaire est PAR LANGUE (E1) : chaque assertion « le noyau n'établit rien » devient
    l'assertion équivalente sur l'interface de K : un mot retenu n'a aucun sens/4 dans sa langue (mode attestees_seules), un sens hypothétique est visible avec son fondement
    (mode complet), un sens ouvert est `ouvert(Id)`. Les preuves du noyau (statuts, hypothèses de connaissance) sont celles du banc du noyau, pas de K.  */
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module('../../oedipamaas/k/construire', [empreintes_courantes/4]).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/commun_k', [controler_interface/3]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- encoding(utf8).

dossier_k(attestees_seules, '/home/user/donnees/k/verticale_04_attestees').
dossier_k(complet, '/home/user/donnees/k/verticale_04_complet').
config_k(attestees_seules, C) :- source_file(construire:main, F), file_directory_name(F, D), directory_file_path(D, 'configs/verticale_04_attestees.pl', C).
config_k(complet, C) :- source_file(construire:main, F), file_directory_name(F, D), directory_file_path(D, 'configs/verticale_04_complet.pl', C).
construire_pl(P) :- source_file(construire:main, P).

% --- la sortie : relue si son manifeste correspond, sinon construite -----------------------------------------------------
sortie_a_jour(Mode, Dossier) :-
    directory_file_path(Dossier, 'manifeste.pl', FM), directory_file_path(Dossier, 'k.pl', FK),
    exists_file(FM), exists_file(FK),
    config_k(Mode, C), empreintes_courantes(C, HCfg, HJug, HCode),
    catch(lire_termes(FM, manifeste, M), _, fail),
    memberchk(empreinte_configuration(HCfg), M), memberchk(empreinte_jugements(HJug), M), memberchk(empreinte_code(HCode), M).

preparer_k(Mode) :-
    dossier_k(Mode, D),
    (   sortie_a_jour(Mode, D) -> true
    ;   config_k(Mode, C), construire_pl(P),
        process_create(path(swipl), [P, '--config', C, '--sortie', D],
                       [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut),
        (   memberchk(Statut, [exit(0), exit(1)]) -> true      % 1 : des violations rapportées (les signalements du § 6.4)
        ;   format(user_error, "construction de K : ~w~n~s~n", [Statut, Err]), fail
        )
    ),
    connaissances_k:charger(D).

% sans les ressources (données non fiables, hors du dépôt), l'unité échoue : elle n'est jamais passée en silence. OEDIPAMAAS_K_SAUTER la
% saute explicitement (avec un message), pour une machine qui n'a pas les données.
ressources_k_presentes :-
    exists_file('/home/user/donnees/ressources/aat/explicit.zip'),
    exists_file('/home/user/donnees/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2'),
    exists_file('/home/user/donnees/WordNet-3.0/dict/data.noun'),
    exists_file('/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab').
unite_a_executer :-
    (   ressources_k_presentes -> true
    ;   getenv('OEDIPAMAAS_K_SAUTER', _)
    ->  format(user_error, "test_k_verticale : ressources absentes de /home/user/donnees : SAUTÉ, NON RÉUSSI (OEDIPAMAAS_K_SAUTER)~n", []), fail
    ;   true      % l'unité s'exécute, et son setup échoue
    ).
preparer_unite(Mode) :-
    (   ressources_k_presentes -> preparer_k(Mode)
    ;   throw(error(ressources_absentes('/home/user/donnees : AAT, DBnary, WordNet 3.0, WOLF (OMW 1.4)'), _))
    ).
preparer_attestees :- preparer_unite(attestees_seules).
preparer_complet :- preparer_unite(complet).

termes_de(Mode, Ts) :- dossier_k(Mode, D), directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts).
manifeste_de(Mode, M) :- dossier_k(Mode, D), directory_file_path(D, 'manifeste.pl', FM), lire_termes(FM, manifeste, M).
sens_de(L, W, Ss) :- findall(S, connaissances_k:sens(L, n, W, S), Ss0), sort(Ss0, Ss).

% =====================================================================================================================
% MODE attestees_seules : seuls les faits certains ; un (langue, clé) dont un sens n'est pas certain n'a aucun sens/4 (par langue : E1)
% =====================================================================================================================
:- begin_tests(k_verticale_attestees, [condition(unite_a_executer), setup(preparer_attestees)]).

test(charge_le_k_attestees_seules_et_l_interface_tient) :-
    dossier_k(attestees_seules, D), connaissances_k:charger(D),
    connaissances_k:mode(attestees_seules), connaissances_k:perimetre(iconographie_fr),
    findall(L-Cat-Cle, ( connaissances_k:mot_retenu(L, Cat, Cle, _, _) ), Ms),
    controler_interface(connaissances_k, Ms, Vs), Vs == [].
% lion ⊑ félin : un fait de K, de fondement attestee, qui cite la règle de passage
test(lion_est_un_felin_par_la_regle_de_passage) :-
    connaissances_k:inclus(102129165, 102127808), connaissances_k:sous(102129165, 102127808),
    connaissances_k:fondement(inclus(102129165, 102127808), attestee(prov_k(Items, _))), Items = [rel(_)|_],
    connaissances_k:provenance_de_inclusion(102129165, 102127808, Regle, _-prov(F, _, IdO)),
    Regle == 'regle:hyperonymie_vers_inclusion_0_1', atom(F), IdO \== ''.
% « dragon » (en) a des sens attestés (09494388, le dragon des bestiaires) et un sens hors de l'extrait : retenu, aucun sens/4 ; « dragon » (fr) aussi (E1 : par langue)
test(un_mot_a_un_sens_atteste_et_d_autres_non_certains_n_a_aucun_sens) :-
    sens_de(en, dragon, []), sens_de(fr, dragon, []),
    connaissances_k:mot_retenu(en, n, dragon, Att, Non), memberchk('wn30:09494388-n', Att), Non \== [],
    connaissances_k:mot_retenu(fr, n, dragon, Att2, Non2), memberchk('wn30:09494388-n', Att2), Non2 \== [].
% « lion » est polysémique (sens hors de l'extrait) : retenu dans les deux langues, aucune certitude
test(un_lion_n_a_aucun_sens_visible) :-
    sens_de(en, lion, []), sens_de(fr, lion, []),
    connaissances_k:mot_retenu(en, n, lion, Att, Non), memberchk('wn30:02129165-n', Att), Non \== [].
% « animal skin » : un seul sens, attesté : visible, de fondement attestee ; aucune hypothèse
test(un_lemme_de_wordnet_a_un_seul_sens_est_visible_et_atteste) :-
    sens_de(en, 'animal skin', [114758842]), \+ connaissances_k:mot_retenu(_, n, 'animal skin', _, _),
    connaissances_k:fondement(sens(en, n, 'animal skin', 114758842), attestee(_)),
    \+ ( connaissances_k:fondement(sens(en, n, 'animal skin', 114758842), hypothese(_, _, _)) ).
% le cas « agneau » : le sens 102412440 est attesté (adjudication), les autres sens de la clé sont seulement proposés : retenu, ni établi ni écarté
test(agneau_un_sens_atteste_les_autres_proposes_est_retenu) :-
    sens_de(fr, agneau, []), connaissances_k:mot_retenu(fr, n, agneau, Att, _), memberchk('wn30:02412440-n', Att).
% une preuve existe pour un mot visible : « dragons », libellé anglais de l'AAT
test(le_libelle_aat_visible_a_un_fondement_et_la_version_distingue_ce_k) :-
    sens_de(en, dragons, ['aat:300375726']),
    connaissances_k:fondement(sens(en, n, dragons, 'aat:300375726'), attestee(_)),
    connaissances_k:version(V), sub_atom(V, 0, _, _, 'k_verticale 0.4'), \+ sub_atom(V, 0, _, _, 'wordnet').
test(l_instance_n_est_pas_une_inclusion) :-
    termes_de(attestees_seules, Ts),
    findall(A-B, member(relation(_, instance, [A, B], _, _, _), Ts), Is),
    forall(member(A-B, Is), \+ memberchk(inclusion_k(A, B, _, _, _), Ts)),
    forall(( member(inclusion_k(_, _, Regle, Rel, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ),
           memberchk(relation(Rel, hyperonymie, _, lecture, ressource_externe, _), Ts)).
test(une_lexicalisation_proposee_n_est_pas_visible_et_reste_connue) :-
    sens_de(fr, serpent, []),
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01726692-n/serpent'), 'wn30:01726692-n'], proposee, normal, connaissance_non_attestee)),
    \+ connaissances_k:sens(fr, n, serpent, 101726692).
test(le_jugement_d_un_autre_perimetre_ne_s_applique_pas) :-
    \+ connaissances_k:sens(fr, n, serpent, 101726692),
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01726692-n/serpent'), _], proposee, normal, _)).
test(une_relation_contestee_n_est_pas_visible) :-
    \+ connaissances_k:sens(fr, n, aigle, 101613294),
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/aigle'), 'wn30:01613294-n'], proposee, contestee, connaissance_contestee)).
test(l_adjudication_rend_la_relation_attestee_sans_rendre_le_mot_visible) :-
    termes_de(attestees_seules, Ts),
    member(relation(Rel2, lexicalisation, [e(wolf, _, '02412440-n/agneau'), _], _, _, _), Ts),
    member(qualification(Rel2, attestee, normal, Eff, _), Ts),
    member(jugement(IdAdj, Rel2, attestee, personne(fixture_adjudicateur), adjudication, _, _, _, _, Cites), Ts),
    Eff == [IdAdj], length(Cites, 2),
    forall(member(C, Cites), member(jugement(C, Rel2, _, _, _, _, _, _, _, _), Ts)), !.
test(le_rejet_n_est_pas_une_disjonction) :-
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/ai'), 'wn30:01613294-n'], rejetee, normal, rejet)),
    \+ connaissances_k:sens(fr, n, ai, _), \+ connaissances_k:inclus(102129165, 101613294).
test(la_hierarchie_aat_seule_n_est_pas_une_inclusion) :-
    connaissances_k:hierarchie_documentaire('aat:300375726', 'aat:300375725'),
    \+ connaissances_k:inclus('aat:300375726', 'aat:300375725'), \+ connaissances_k:sous('aat:300375726', 'aat:300375725').
test(l_espace_aat_est_garde) :-
    connaissances_k:sens(en, n, dragons, 'aat:300375726'), \+ ( connaissances_k:sens(en, n, dragons, S), integer(S) ),
    connaissances_k:concept('aat:300375726').
test(une_egalite_de_cles_ne_cree_aucun_alias) :-
    connaissances_k:cle_de_nom('Pâris', C1), connaissances_k:cle_de_nom('Paris', C2), C1 == C2,
    \+ connaissances_k:alias(C1, _), \+ connaissances_k:alias(_, C1),
    \+ connaissances_k:distincts_documentes(C1, _, _), \+ connaissances_k:distincts_documentes(_, C1, _),
    connaissances_k:cle_ambigue(C1, Is), msort(Is, ['k:paris_berger', 'k:paris_ville']),
    once(connaissances_k:distinction_individus('k:paris_berger', 'k:paris_ville', _, _, _)).
test(un_alias_et_une_distinction_sur_des_identifiants) :-
    connaissances_k:cle_de_nom('Jérôme', J), connaissances_k:cle_de_nom('Hieronymus', H),
    connaissances_k:alias(J, H),
    connaissances_k:cle_de_nom('Jérôme de Prague', P),
    connaissances_k:distincts_documentes(J, P, _),
    \+ connaissances_k:alias(J, P).
test(la_version_porte_l_empreinte_du_manifeste_le_mode_et_le_perimetre) :-
    manifeste_de(attestees_seules, M), memberchk(empreinte_k(H), M),
    connaissances_k:version(V), sub_atom(V, _, _, _, H),
    sub_atom(V, _, _, _, 'mode(attestees_seules)'), sub_atom(V, _, _, _, 'perimetre(iconographie_fr)'),
    connaissances_k:mode(attestees_seules), memberchk(mode(attestees_seules), M), !.
test(un_k_a_relecteur_d_essai_porte_usage_tests) :-
    manifeste_de(attestees_seules, M),
    member(T, M), sub_term(usage, T), sub_term(tests, T), !,
    connaissances_k:version(V), sub_atom(V, _, _, _, 'usage(tests)').
test(le_manifeste_resout_chaque_fait_compile_jusqu_au_fichier_lu) :-
    manifeste_de(attestees_seules, M), termes_de(attestees_seules, Ts),
    findall(P, ( member(F, Ts), F =.. [N|As], memberchk(N, [inclusion_k, postulat_k, lexicalisation_k, hierarchie_documentaire_k, alias_k, distincts_k]),
                 last(As, P) ), Ps),
    Ps = [_|_],
    forall(member(prov(IdF, Loc, IdO), Ps),
           ( memberchk(fichier(IdF, _, _, Sha, _), M), atom_length(Sha, 64), Loc \== rien, IdO \== '' )).
test(un_postulat_de_reference_vaut_dans_le_k_nomme_qui_le_declare) :-
    connaissances_k:inclus(tenir, avec), connaissances_k:inclus(bercer, tenir),
    connaissances_k:fondement(inclus(tenir, avec), postulat(tenir_implique_avec, _)),
    \+ connaissances_k:inclus(avec, tenir), \+ connaissances_k:inclus(tenir, bercer),
    termes_de(attestees_seules, Ts),
    forall(member(postulat(_, _, _, _, _, Contre), Ts), Contre = [_|_]),
    \+ ( member(relation(Rel, _, _, _, postulat_reference, _), Ts), member(qualification(Rel, _, _, _, _), Ts) ),
    \+ ( member(relation(Rel, _, _, _, postulat_reference, _), Ts), member(jugement(_, Rel, _, _, _, _, _, _, _, _), Ts) ).
% aucune hypothèse de connaissance, aucun sens ouvert, aucun exhaustif : le mode conservateur de référence
test(aucune_hypothese_aucun_ouvert_aucun_exhaustif) :-
    termes_de(attestees_seules, Ts),
    \+ member(fondement_k(_, hypothese(_, _, _)), Ts), \+ member(ouvert_k(_, _, _, _, _, _), Ts), \+ member(exhaustif_k(_, _, _, _), Ts),
    \+ connaissances_k:exhaustif(_).
% E1 : des (langue, clé) sont libérés de l'union des langues de 0.3 ; l'anglais garde des sens visibles, le français aucun (WOLF n'est que proposé)
test(e1_des_inventaires_par_langue_sont_liberes) :-
    manifeste_de(attestees_seules, M), memberchk(comptes(compiler_e1_langue_cle_liberes, N), M), N > 0,
    termes_de(attestees_seules, Ts),
    once(member(lexicalisation_k(_, _, _, _, en, _, _), Ts)), \+ member(lexicalisation_k(_, _, _, _, fr, _, _), Ts).
test(la_sortie_ne_contient_que_les_signalements_attendus) :-
    dossier_k(attestees_seules, D), directory_file_path(D, 'violations.pl', FV), lire_termes(FV, violations, Vs),
    forall(member(violation(R, _, _, _), Vs), memberchk(R, ['INV-N1', 'INV-N2', 'INV-N3', 'INV-ID3'])).

:- end_tests(k_verticale_attestees).

% =====================================================================================================================
% MODE complet : toutes les relations non rejetées, avec leur fondement ; un sens ouvert est ouvert(Id)
% =====================================================================================================================
:- begin_tests(k_verticale_complet, [condition(unite_a_executer), setup(preparer_complet)]).

test(charge_le_k_complet_et_l_interface_tient) :-
    dossier_k(complet, D), connaissances_k:charger(D),
    connaissances_k:mode(complet),
    connaissances_k:version(V), sub_atom(V, _, _, _, 'mode(complet)'),
    Ms = [en-n-dragon, fr-n-serpent, fr-n-aigle, en-n-lion, fr-n-lion, fr-n-agneau, en-n-'animal skin', en-n-dragons],
    controler_interface(connaissances_k, Ms, Vs), Vs == [].
% aucun mot n'est retenu ; un sens attesté garde son fondement attestee, un sens proposé est visible avec connaissance_non_attestee
test(un_sens_propose_est_visible_avec_son_fondement) :-
    connaissances_k:sens(fr, n, serpent, 101726692),
    connaissances_k:fondement(sens(fr, n, serpent, 101726692), hypothese(connaissance_non_attestee, prov_k(_, _), conditions(fr, iconographie_fr))),
    connaissances_k:sens(fr, n, agneau, 102412440), connaissances_k:fondement(sens(fr, n, agneau, 102412440), attestee(_)),
    \+ connaissances_k:mot_retenu(_, _, _, _, _).
% une relation contestée est visible, avec la nature connaissance_contestee ; elle cite les jugements qui se contredisent
test(une_relation_contestee_est_visible_comme_connaissance_contestee) :-
    connaissances_k:sens(fr, n, aigle, 101613294),
    connaissances_k:fondement(sens(fr, n, aigle, 101613294), hypothese(connaissance_contestee, prov_k(_, Jugs), _)), Jugs \== [].
% le rejet n'est qu'une trace : « ai » n'a plus aucun sens conceptuel, seulement des sens ouverts
test(un_rejet_n_est_pas_compile_comme_sens) :-
    \+ connaissances_k:sens(fr, n, ai, 101613294),
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/ai'), _], rejetee, normal, rejet)).
% un sens ouvert : le nœud ouvert(Id), sans aucun pas, jamais attesté, qui compte dans l'inventaire
test(un_sens_ouvert_est_un_noeud_sans_pas_et_non_atteste) :-
    connaissances_k:sens(en, n, lion, ouvert('wn30:08686821-n')), connaissances_k:concept(ouvert('wn30:08686821-n')),
    \+ connaissances_k:sous(ouvert('wn30:08686821-n'), _), \+ connaissances_k:inclus(ouvert('wn30:08686821-n'), _),
    connaissances_k:fondement(sens(en, n, lion, ouvert('wn30:08686821-n')), hypothese(connaissance_non_attestee, _, conditions(en, _))),
    connaissances_k:fondement(sens(en, n, lion, 102129165), attestee(_)).
% le mode complet voit ce que le mode conservateur cache : « dragon » (en) a ses sens attestés ET son sens ouvert
test(dragon_a_tous_ses_sens_en_complet) :-
    sens_de(en, dragon, Ss), memberchk(109494388, Ss), memberchk('aat:300375726', Ss), memberchk(ouvert('wn30:09269717-n'), Ss).
test(les_inclusions_sont_celles_du_mode_attestees_seules) :-
    termes_de(complet, Tc), termes_de(attestees_seules, Ta),
    findall(A-B, member(inclusion_k(A, B, _, _, _), Tc), Ic0), sort(Ic0, Ic),
    findall(A-B, member(inclusion_k(A, B, _, _, _), Ta), Ia0), sort(Ia0, Ia),
    Ic == Ia, Ic \== [].
% le mode complet ne rend d'hypothèse que dans fondement/2 : aucun exhaustif sans déclaration
test(aucun_exhaustif_sans_declaration) :-
    \+ connaissances_k:exhaustif(_), termes_de(complet, Ts), \+ member(exhaustif_k(_, _, _, _), Ts),
    % la règle d'exhaustivité par ressource existe mais n'est pas attestée : elle ne fonde rien
    once(member(regle_exhaustivite(_, _, _, _, wolf, fr, _), Ts)).
test(le_fondement_est_unique_pour_chaque_fait_compile) :-
    termes_de(complet, Ts),
    forall(( member(lexicalisation_k(C, Cat, Cle, _, L, _, _), Ts) ),
           ( findall(F, member(fondement_k(sens(L, Cat, Cle, C), F), Ts), [_]) )),
    forall(member(ouvert_k(L, Cat, Cle, Id, _, _), Ts),
           ( findall(F, member(fondement_k(sens(L, Cat, Cle, ouvert(Id)), F), Ts), [_]) )).
test(la_sortie_ne_contient_que_les_signalements_attendus) :-
    dossier_k(complet, D), directory_file_path(D, 'violations.pl', FV), lire_termes(FV, violations, Vs),
    forall(member(violation(R, _, _, _), Vs), memberchk(R, ['INV-N1', 'INV-N2', 'INV-N3', 'INV-ID3'])).

:- end_tests(k_verticale_complet).
