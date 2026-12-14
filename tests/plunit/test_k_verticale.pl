/*  Le test de bout en bout de la verticale 0.4 de K (docs/NOYAU_0_4.md, § 1 ; docs/SPECIFICATION_K.md, § 7), dans les DEUX modes.

    La chaîne : importer (WordNet 3.0, WOLF, DBnary français, AAT), transformer, qualifier, valider, compiler ; puis les assertions portent sur l'INTERFACE K 0.4
    (sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1) et sur les termes compilés. K est construit par la commande
    `swipl oedipamaas/k/construire.pl --config ... --sortie ...`, MAIS CE TEST NE LE CONSTRUIT JAMAIS ET N'ÉCRIT JAMAIS SOUS /home/user/donnees/ (deux incidents en
    sont venus : une reconstruction lancée par un test, sous les données, quand le code de K avait changé). Il LIT le K déjà construit :
        - par défaut dans /home/user/donnees/k/{verticale_04_attestees, verticale_04_complet} ;
        - dans $OEDIPAMAAS_K_VERTICALE_DIR/{verticale_04_attestees, verticale_04_complet} si cette variable est définie (un K construit ailleurs).
    Si le K lu est absent, ou périmé (le manifeste ne correspond plus à la configuration, aux jugements et au code courants), l'unité ÉCHOUE, avec un message
    qui donne la commande de reconstruction à lancer À LA MAIN, et le dossier de sortie : jamais de repli silencieux, jamais de reconstruction.
    Les ressources sont des données non fiables hors du dépôt (/home/user/donnees/). Seule la variable d'environnement OEDIPAMAAS_K_SAUTER saute l'unité,
    explicitement, avec un message « SAUTÉ, NON RÉUSSI » sur la sortie d'erreur (une unité sautée ne compte jamais comme réussie).

    ADAPTATION 0.4 (justifiée dans SYNTHESE.md) : en 0.3, ce fichier consommait K par le noyau (`satisfaire(connaissances_k, ...)`, `coder`), c'est-à-dire sens/3, et l'inventaire
    d'un mot était l'union des langues. En 0.4 le noyau change (tranche 1, autre branche) et l'inventaire est PAR LANGUE (E1) : chaque assertion « le noyau n'établit rien » devient
    l'assertion équivalente sur l'interface de K : un mot retenu n'a aucun sens/4 dans sa langue (mode attestees_seules), un sens hypothétique est visible avec son fondement
    (mode complet), un sens ouvert est `ouvert(Id)`.
    POINT 10 : un mot retenu garde ses sens attestés (visibles, de fondement attestee), perd ses sens non certains, n'a aucun exhaustif/1 et est déclaré retenu/3 ;
    la phrase ci-dessus « un mot retenu n'a aucun sens/4 » vaut seulement pour un mot dont aucun sens n'est attesté. Les preuves du noyau (statuts, hypothèses de connaissance) sont celles du banc du noyau, pas de K.  */
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module('../../oedipamaas/k/construire', [empreintes_courantes/4]).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/commun_k', [controler_interface/3]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- encoding(utf8).

% la racine des K lus : $OEDIPAMAAS_K_VERTICALE_DIR, sinon /home/user/donnees/k (lecture seule)
racine_k(R) :-
    (   getenv('OEDIPAMAAS_K_VERTICALE_DIR', R0), R0 \== '' -> R = R0 ; R = '/home/user/donnees/k' ).
nom_sortie_k(attestees_seules, verticale_04_attestees).
nom_sortie_k(complet, verticale_04_complet).
dossier_k(Mode, D) :- racine_k(R), nom_sortie_k(Mode, N), directory_file_path(R, N, D).
config_k(attestees_seules, C) :- source_file(construire:main, F), file_directory_name(F, D), directory_file_path(D, 'configs/verticale_04_attestees.pl', C).
config_k(complet, C) :- source_file(construire:main, F), file_directory_name(F, D), directory_file_path(D, 'configs/verticale_04_complet.pl', C).
construire_pl(P) :- source_file(construire:main, P).

% --- la sortie : relue si son manifeste correspond ; sinon l'unité échoue (JAMAIS de construction ici) ------------------------
sortie_a_jour(Mode, Dossier) :-
    directory_file_path(Dossier, 'manifeste.pl', FM), directory_file_path(Dossier, 'k.pl', FK),
    exists_file(FM), exists_file(FK),
    config_k(Mode, C), empreintes_courantes(C, HCfg, HJug, HCode),
    catch(lire_termes(FM, manifeste, M), _, fail),
    memberchk(empreinte_configuration(HCfg), M), memberchk(empreinte_jugements(HJug), M), memberchk(empreinte_code(HCode), M).

% la commande de reconstruction, à lancer à la main (le test ne la lance jamais)
commande_de_reconstruction(Mode, Dossier, Commande) :-
    config_k(Mode, C), construire_pl(P),
    format(atom(Commande), 'LC_ALL=C.UTF-8 swipl ~w --config ~w --sortie ~w', [P, C, Dossier]).

% le message de l'échec : une erreur nommée, imprimée en clair par plunit (prolog:error_message//1), avec la commande à lancer à la main
:- multifile prolog:error_message//1.
prolog:error_message(k_verticale_perime(Mode, Dossier, Etat, commande(Commande))) -->
    [ 'test_k_verticale : le K ~w (~w) est ~w.'-[Mode, Dossier, Etat], nl,
      '  Ce test ne reconstruit JAMAIS K et n\'écrit jamais sous /home/user/donnees/.', nl,
      '  À LANCER À LA MAIN, puis relancer le test :', nl,
      '    ~w'-[Commande], nl,
      '  (dossier de sortie : ~w ; pour un K construit ailleurs, le construire dans <D>/<nom du dossier de sortie> et lancer le test avec OEDIPAMAAS_K_VERTICALE_DIR=<D>)'-[Dossier] ].

k_perime(Mode, Dossier) :-
    (   exists_directory(Dossier) -> Etat = 'périmé (son manifeste ne correspond plus à la configuration, aux jugements ou au code courants) ou incomplet'
    ;   Etat = 'absent' ),
    commande_de_reconstruction(Mode, Dossier, Commande),
    throw(error(k_verticale_perime(Mode, Dossier, Etat, commande(Commande)), _)).

preparer_k(Mode) :-
    dossier_k(Mode, D),
    (   sortie_a_jour(Mode, D) -> true ; k_perime(Mode, D) ),
    connaissances_k:charger(D).

% sans K à jour, l'unité échoue : elle n'est jamais passée en silence. OEDIPAMAAS_K_SAUTER la saute explicitement (avec un message), pour une
% machine qui n'a pas ces données.
k_a_jour_pour_tous :- forall(member(Mode, [attestees_seules, complet]), ( dossier_k(Mode, D), sortie_a_jour(Mode, D) )).
unite_a_executer :-
    (   k_a_jour_pour_tous -> true
    ;   getenv('OEDIPAMAAS_K_SAUTER', _)
    ->  format(user_error, "test_k_verticale : K absent ou périmé : SAUTÉ, NON RÉUSSI (OEDIPAMAAS_K_SAUTER)~n", []), fail
    ;   true      % l'unité s'exécute, et son setup échoue avec la commande de reconstruction
    ).
preparer_attestees :- preparer_k(attestees_seules).
preparer_complet :- preparer_k(complet).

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
% POINT 10 (docs/NOYAU_0_4.md, § 1.4, INV-K4) : un mot retenu GARDE ses sens attestés et perd ses sens non attestés, contestés ou ouverts ; il est
% déclaré retenu/3 et n'a aucun exhaustif/1. « dragon » (en) a des sens attestés (09494388, le dragon des bestiaires) et un sens hors de l'extrait : retenu,
% visible seulement par ses sens attestés ; « dragon » (fr) aussi (E1 : par langue).
noeud_de_identifiant(Id, N) :-       % 'wn30:09494388-n' -> 109494388 ; les autres identifiants (aat:...) sont des nœuds tels quels
    (   atom(Id), sub_atom(Id, 0, 5, _, 'wn30:'), sub_atom(Id, 5, 8, _, Chiffres), atom_number(Chiffres, Num) -> N is 100000000 + Num
    ;   N = Id ).
% un mot retenu : ses sens attestés sont visibles, aucun de ses sens non attestés ne l'est, aucun exhaustif
mot_retenu_garde_ses_sens_attestes(L, Cle) :-
    connaissances_k:mot_retenu(L, n, Cle, Att, Non), Att \== [], Non \== [],
    connaissances_k:retenu(L, n, Cle),
    sens_de(L, Cle, Ss),
    forall(member(Id, Att), ( noeud_de_identifiant(Id, N), memberchk(N, Ss) )),
    forall(member(Id, Non), ( noeud_de_identifiant(Id, N), \+ memberchk(N, Ss), \+ memberchk(ouvert(Id), Ss) )),
    forall(member(S, Ss), connaissances_k:fondement(sens(L, n, Cle, S), attestee(_))),
    \+ connaissances_k:exhaustif(sens(L, n, Cle)).
test(un_mot_a_un_sens_atteste_et_d_autres_non_certains_garde_le_sens_atteste) :-
    mot_retenu_garde_ses_sens_attestes(en, dragon), mot_retenu_garde_ses_sens_attestes(fr, dragon),
    connaissances_k:mot_retenu(en, n, dragon, Att, _), memberchk('wn30:09494388-n', Att), connaissances_k:sens(en, n, dragon, 109494388),
    connaissances_k:mot_retenu(fr, n, dragon, Att2, _), memberchk('wn30:09494388-n', Att2), connaissances_k:sens(fr, n, dragon, 109494388).
% « lion » est polysémique (sens hors de l'extrait) : retenu dans les deux langues ; il garde ses sens attestés
test(un_lion_garde_ses_sens_attestes) :-
    mot_retenu_garde_ses_sens_attestes(en, lion),
    connaissances_k:mot_retenu(en, n, lion, Att, _), memberchk('wn30:02129165-n', Att), connaissances_k:sens(en, n, lion, 102129165),
    % en français, les sens de lion viennent de WOLF et de DBnary (non attestés) : retenu sans sens certain, il n'a aucun sens visible (point 10)
    (   connaissances_k:mot_retenu(fr, n, lion, AttFr, _)
    ->  (   AttFr == [] -> connaissances_k:retenu(fr, n, lion), sens_de(fr, lion, []), \+ connaissances_k:exhaustif(sens(fr, n, lion))
        ;   mot_retenu_garde_ses_sens_attestes(fr, lion) )
    ;   true ).
% INV-K4 sur tout K lu : un mot retenu n'a aucun exhaustif/1, et ses sens/4 visibles sont tous certains
test(inv_k4_tout_mot_retenu_n_a_aucun_exhaustif_et_que_des_sens_certains) :-
    findall(L-Cat-Cle, connaissances_k:mot_retenu(L, Cat, Cle, _, _), Ms), Ms \== [],
    forall(member(L-Cat-Cle, Ms),
           ( \+ connaissances_k:exhaustif(sens(L, Cat, Cle)),
             forall(connaissances_k:sens(L, Cat, Cle, S), connaissances_k:fondement(sens(L, Cat, Cle, S), attestee(_))) )).
% « animal skin » : un seul sens, attesté : visible, de fondement attestee ; aucune hypothèse
test(un_lemme_de_wordnet_a_un_seul_sens_est_visible_et_atteste) :-
    sens_de(en, 'animal skin', [114758842]), \+ connaissances_k:mot_retenu(_, n, 'animal skin', _, _),
    connaissances_k:fondement(sens(en, n, 'animal skin', 114758842), attestee(_)),
    \+ ( connaissances_k:fondement(sens(en, n, 'animal skin', 114758842), hypothese(_, _, _)) ).
% le cas « agneau » : le sens 102412440 est attesté (adjudication), les autres sens de la clé sont seulement proposés : retenu (point 10 : il garde le sens attesté)
test(agneau_un_sens_atteste_les_autres_proposes_est_retenu_et_garde_le_sens_atteste) :-
    mot_retenu_garde_ses_sens_attestes(fr, agneau),
    connaissances_k:mot_retenu(fr, n, agneau, Att, _), memberchk('wn30:02412440-n', Att), connaissances_k:sens(fr, n, agneau, 102412440).
% une preuve existe pour un mot visible : « dragons », libellé anglais de l'AAT
test(le_libelle_aat_visible_a_un_fondement_et_la_version_distingue_ce_k) :-
    sens_de(en, dragons, ['aat:300375726']),
    connaissances_k:fondement(sens(en, n, dragons, 'aat:300375726'), attestee(_)),
    % attendu corrigé : la version nommait tout K « k_verticale » (revue de sûreté du 07/12, C2) ; elle nomme maintenant le K nommé du manifeste
    connaissances_k:version(V), sub_atom(V, 0, _, _, 'k_verticale_0_4_attestees ; noyau 0.4'), \+ sub_atom(V, 0, _, _, 'wordnet').
test(l_instance_n_est_pas_une_inclusion) :-
    termes_de(attestees_seules, Ts),
    findall(A-B, member(relation(_, instance, [A, B], _, _, _), Ts), Is),
    forall(member(A-B, Is), \+ memberchk(inclusion_k(A, B, _, _, _), Ts)),
    forall(( member(inclusion_k(_, _, Regle, Rel, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ),
           memberchk(relation(Rel, hyperonymie, _, lecture, ressource_externe, _), Ts)).
test(une_lexicalisation_proposee_n_est_pas_visible_et_reste_connue) :-
    \+ connaissances_k:sens(fr, n, serpent, 101726692),
    \+ ( connaissances_k:sens(fr, n, serpent, S), \+ connaissances_k:fondement(sens(fr, n, serpent, S), attestee(_)) ),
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
% TRANCHE 2 (NOYAU_0_4.md, § 1 et § 6 ; E8) : K:alias/2 et K:distincts/3 portent sur des IDENTIFIANTS d'individus (ils remplacent alias/2 et distincts_documentes/3 sur des clés) ;
% K:designe/3 dit quels noms désignent quels individus (pour chaque langue) ; la clé ambiguë n'est plus qu'un rapport : l'alias et la distinction qu'elle touche sont émis.
test(une_egalite_de_cles_ne_cree_aucun_alias_ni_identite) :-
    connaissances_k:cle_de_nom('Pâris', C1), connaissances_k:cle_de_nom('Paris', C2), C1 == C2,
    \+ connaissances_k:alias(C1, _), \+ connaissances_k:alias(_, C1),
    \+ connaissances_k:distincts(C1, _, _), \+ connaissances_k:distincts(_, C1, _),
    connaissances_k:cle_ambigue(C1, Is), msort(Is, ['k:paris_berger', 'k:paris_ville']),
    findall(I, connaissances_k:designe(fr, C1, I), Ds0), msort(Ds0, ['k:paris_berger', 'k:paris_ville']),     % la clé désigne deux individus
    once(connaissances_k:distinction_individus('k:paris_berger', 'k:paris_ville', _, _, _)),
    connaissances_k:distincts('k:paris_berger', 'k:paris_ville', _),                                           % la distinction est émise sur les identifiants
    \+ connaissances_k:alias('k:paris_berger', 'k:paris_ville').
test(un_alias_et_une_distinction_sur_des_identifiants) :-
    connaissances_k:alias('k:jerome', 'k:hieronymus'),
    connaissances_k:cle_de_nom('Jérôme', J), connaissances_k:cle_de_nom('Hieronymus', H),
    connaissances_k:designe(fr, J, 'k:jerome'), connaissances_k:designe(en, H, 'k:hieronymus'),
    connaissances_k:distincts('k:jerome', 'k:jerome_de_prague', _),
    \+ connaissances_k:alias('k:jerome', 'k:jerome_de_prague'),
    \+ connaissances_k:alias(J, H),                                                                         % jamais sur des clés
    findall(F, connaissances_k:fondement(alias('k:jerome', 'k:hieronymus'), F), [attestee(_)]),
    findall(F, connaissances_k:fondement(designe(fr, J, 'k:jerome'), F), [attestee(_)]).
% un alias que l'ancienne règle bloquait (une extrémité de clé ambiguë : « Pâris » ~ « Alexandros ») est émis : plus aucun filtre par clé ambiguë (§ 6)
test(un_alias_dont_une_extremite_a_une_cle_ambigue_est_emis) :-
    connaissances_k:alias('k:paris_berger', 'k:alexandros').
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
% E1 : des (langue, clé) sont libérés de l'union des langues de 0.3 ; l'anglais garde des sens visibles ; en français (WOLF n'est que proposé), tout sens
% visible est attesté (point 10 : un mot retenu garde ses sens attestés, par exemple agneau par adjudication)
test(e1_des_inventaires_par_langue_sont_liberes) :-
    manifeste_de(attestees_seules, M), memberchk(comptes(compiler_e1_langue_cle_liberes, N), M), N > 0,
    termes_de(attestees_seules, Ts),
    once(member(lexicalisation_k(_, _, _, _, en, _, _), Ts)),
    forall(connaissances_k:sens(fr, n, W, S), connaissances_k:fondement(sens(fr, n, W, S), attestee(_))).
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
