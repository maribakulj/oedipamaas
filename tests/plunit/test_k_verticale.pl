/*  Le test de bout en bout de la première implémentation verticale de K (docs/SPECIFICATION_K.md, § 7).

    La chaîne : importer (WordNet 3.0, WOLF, DBnary français, AAT), transformer, qualifier, valider, compiler, puis le noyau
    consomme le module compilé par codage:coder avec k(connaissances_k). K est construit par la commande
    `swipl oedipamaas/k/construire.pl --config ... --sortie ...` ; si la sortie existe et que son manifeste correspond à la
    configuration, aux jugements et au code courants, elle est relue sans reconstruire. Les ressources sont des données non
    fiables hors du dépôt (/home/user/donnees/). Sans elles, l'unité ÉCHOUE (son setup lève une erreur qui nomme les fichiers
    absents) : une unité sautée ne compte jamais comme réussie. Seule la variable d'environnement OEDIPAMAAS_K_SAUTER la saute,
    explicitement, avec un message « SAUTÉ, NON RÉUSSI » sur la sortie d'erreur.

    MODE INTÉRIMAIRE `attestees_seules` (écart déclaré au § 3.4) : l'interface K du noyau (sens/3, sous/2, inclus/2...) ne
    sait pas porter une hypothèse de connaissance. Seules les relations attestées sont donc visibles du noyau. Ce fichier
    vérifie qu'une relation proposée ou contestée n'appuie RIEN ; il ne vérifie pas, et ne doit pas vérifier, qu'une
    connaissance proposée fonde une hypothèse `connaissance_non_attestee` : ce test viendra avec l'extension du noyau.

    SPÉCIFICATION § 7.1, RÈGLE 2 : un mot n'est visible du noyau que si TOUT son inventaire de sens (toutes les lexicalisations de sa clé,
    toutes ressources et toutes langues, hormis les rejetées) est attesté. « dragon » et « agneau » (un sens attesté, d'autres proposés) ne sont donc
    ni établis ni écartés : un seul sens attesté ne suffit pas. « lion », polysémique pour le noyau, est établi sous
    hypothèses (`sens_suppose`), jamais avec certitude ; « pas de lion » est inconnue.  */
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module('../../oedipamaas/k/construire', [empreintes_courantes/4]).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- dynamic requetes_index:requete_compilee/8.

dossier_k('/home/user/donnees/k/verticale').
config_k(C) :- source_file(construire:main, F), file_directory_name(F, D), directory_file_path(D, 'configs/verticale.pl', C).
construire_pl(P) :- source_file(construire:main, P).

% --- la sortie : relue si son manifeste correspond, sinon construite -----------------------------------------------------
sortie_a_jour(Dossier) :-
    directory_file_path(Dossier, 'manifeste.pl', FM), directory_file_path(Dossier, 'k.pl', FK),
    exists_file(FM), exists_file(FK),
    config_k(C), empreintes_courantes(C, HCfg, HJug, HCode),
    catch(lire_termes(FM, manifeste, M), _, fail),
    memberchk(empreinte_configuration(HCfg), M), memberchk(empreinte_jugements(HJug), M), memberchk(empreinte_code(HCode), M).

preparer_k :-
    dossier_k(D),
    (   sortie_a_jour(D) -> true
    ;   config_k(C), construire_pl(P),
        process_create(path(swipl), [P, '--config', C, '--sortie', D],
                       [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut),
        (   memberchk(Statut, [exit(0), exit(1)]) -> true      % 1 : des violations rapportées (les signalements du § 6.4)
        ;   format(user_error, "construction de K : ~w~n~s~n", [Statut, Err]), fail
        )
    ),
    connaissances_k:charger(D).

% --- les descriptions de test (des graphes écrits à la main) -----------------------------------------------------------------
graphe(Fs0, G) :-
    exclude(marqueur, Fs0, Fs1), include(marqueur, Fs0, Ms),
    findall(A, ( member(F, Fs1), identifiant(F, A) ), As),
    findall(Q, ( member(A, As), qualificatif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs1), identifiant(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(fr, inconnu)], Fs1, Qs, Ps], G).
marqueur(neg(_)).
identifiant(entite(A, _, _), A). identifiant(nom(A, _, _, _), A).
qualificatif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif(A, _, modalite(A, affirme)).
qualificatif(A, _, portee(A, represente)).
qualificatif(A, _, enonciateur(A, auteur)).

% les types sont des identifiants de concepts (l'entier de l'édition Prolog de WordNet, 1 + le décalage) ou des mots
requetes([ q_lion_felin_concept-type(v(x), 102127808),        % le concept « félin » (big_cat)
           q_lion_felin_mot-type(v(x), 'félin'),
           q_serpent_concept-type(v(x), 101726692),           % le synset de serpent, dont la lexicalisation n'est que proposée
           q_aigle_concept-type(v(x), 101613294),             % contesté, non adjudiqué
           q_agneau_concept-type(v(x), 102412440),            % contesté, puis adjudiqué : attesté
           q_dragon_personne-type(v(x), 110029729),           % rejeté
           q_aat_legendary-type(v(x), 'aat:300375725'),       % le parent AAT (hiérarchie documentaire)
           q_dragon_mythe-type(v(x), 109494388),              % le dragon des bestiaires : sens attesté, autres sens proposés
           q_lion_concept-type(v(x), 102129165),
           q_paris_meme-et([type(v(x), homme), type(v(y), ville), nom(v(x), ['PARIS']), nom(v(y), ['PARIS']), meme(v(x), v(y))]),
           q_paris_distincts-et([type(v(x), homme), type(v(y), ville), nom(v(x), ['PARIS']), nom(v(y), ['PARIS']),
                                 distincts(v(x), v(y))])
         ]).

index_k :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    requetes(Qs),
    forall(member(N-F, Qs),
           assertz(requetes_index:requete_compilee(N, k, classe, requete(N, F), aucune, compilee, [], f))),
    codage:reindexer.

coder_k(Fs, R) :- graphe(Fs, G), coder(k, G, exhaustif, [k(connaissances_k), normaliser(non)], R).

positif(R, N) :- memberchk(code(N, S, _, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]).
statut(R, N, S) :- memberchk(code(N, S, _, _), R).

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
preparer_unite :-
    (   ressources_k_presentes -> preparer_k, index_k
    ;   throw(error(ressources_absentes('/home/user/donnees : AAT, DBnary, WordNet 3.0, WOLF (OMW 1.4)'), _))
    ).

:- begin_tests(k_verticale, [condition(unite_a_executer), setup(preparer_unite)]).

% --- 1. un lien « lion ⊑ félin », attesté par la règle de passage ; la visibilité d'un mot (§ 7.1, règle 2) --------------------------
% Le lien entre les CONCEPTS est un fait de K : il ne dépend pas de la visibilité d'un mot.
test(lion_est_un_felin_par_la_regle_de_passage) :-
    connaissances_k:inclus(102129165, 102127808),
    % la règle qui a fait passer l'hyperonymie vers l'inclusion est citée par le fait compilé
    connaissances_k:provenance_de_inclusion(102129165, 102127808, Regle, _-prov(F, _, IdO)),
    Regle == 'regle:hyperonymie_vers_inclusion_0_1', atom(F), IdO \== ''.
% § 7.1, règle 2 : « dragon » a un sens attesté (09494388, le dragon des bestiaires) mais d'autres lexicalisations de sa clé sont seulement
% proposées (01688589 ; celles de DBnary) : son inventaire n'est pas entièrement attesté, il n'est PAS visible du noyau. Une description
% qui contient « dragon » n'établit rien, et ne fonde aucune hypothèse non plus. Il est compilé comme fait de qualification.
test(un_mot_a_un_seul_sens_atteste_et_d_autres_proposes_n_etablit_rien) :-
    coder_k([entite(e1, dragon, p_1)], R),
    \+ positif(R, q_dragon_mythe),
    \+ ( connaissances_k:sens(n, dragon, S), S \== dragon ),
    dossier_k(D), directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts),
    member(mot_retenu_k(n, dragon, Att, NonAtt), Ts), memberchk('wn30:09494388-n', Att), memberchk('wn30:01688589-n', NonAtt), !.
% § 7.1, règle 2 (précision du 29/11) : l'inventaire se calcule sur les ressources lues en entier ; « lion » a des sens hors de l'extrait et des
% entrées sans lexicalisation (le signe, la constellation, la personne née sous le signe) : il peut être retenu. Le test ne fixe donc
% JAMAIS une certitude sur « lion » : « un lion » n'est pas `etablie` (au mieux `etablie_sous_hypotheses`, ou `inconnue` si le mot est
% retenu), et « pas de lion » n'écarte rien.
test(un_lion_n_est_jamais_etabli_avec_certitude) :-
    graphe([entite(e1, lion, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 102129165)), resultat(S, Ps, _)),
    memberchk(S, [etablie_sous_hypotheses, inconnue]),
    forall(member(preuve(_, _, _, _, _, Hs), Ps), forall(member(H, Hs), H = sens_suppose(_, lion, _))).
% « La preuve ne porte aucune hypothèse de CONNAISSANCE » : si elle a des hypothèses, ce sont des sens supposés par le noyau (le mot est
% polysémique), jamais une relation de K proposée ou contestée (connaissance_non_attestee, connaissance_contestee).
test(la_preuve_ne_porte_aucune_hypothese_de_connaissance) :-
    graphe([entite(e1, lion, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 102127808)), resultat(S, Ps, _)),
    S \== etablie,
    forall(( member(preuve(_, _, _, _, _, Hs), Ps), member(H, Hs) ),
           ( H = sens_suppose(_, _, _), \+ ( sub_term(T, H), memberchk(T, [connaissance_non_attestee, connaissance_contestee]) ) )),
    connaissances_k:version(_).
% § 7.1, règle 2 (l'exemple positif, pris de la sortie et vérifié contre les ressources) : « animal skin » est un lemme de WordNet 3.0 pour le seul
% synset 14758842 (data.noun, « animal_skin », une seule occurrence) ; WOLF n'en a aucune ligne, DBnary aucune entrée de cette clé. Son inventaire
% est donc entièrement attesté (WordNet est une ressource éditoriale, § 3.1) : le mot est visible, « un animal skin » est établi sans hypothèse.
test(un_lemme_de_wordnet_a_un_seul_sens_est_etabli_sans_hypothese) :-
    dossier_k(D), directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts),
    \+ member(mot_retenu_k(n, 'animal skin', _, _), Ts),
    graphe([entite(e1, 'animal skin', p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 114758842)), resultat(S, Ps, _)),
    S == etablie, Ps = [preuve(_, _, _, _, _, Hs)|_], Hs == [].
% § 7.1, règle 2 : et la preuve d'un mot non visible (« dragon ») n'a ni preuve ni hypothèse
test(un_mot_non_visible_n_a_pas_de_preuve_ni_d_hypothese) :-
    graphe([entite(e1, dragon, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 109494388)), resultat(S, Ps, _)),
    S \== etablie,
    forall(member(preuve(_, _, _, _, _, Hs), Ps), Hs == []).
% § 7.1, règle 2, le cas « agneau » : le sens 102412440 est attesté (adjudication), les autres sens de la clé (viande, personne) sont
% seulement proposés : le mot n'est ni établi ni écarté par le lexique.
test(agneau_un_sens_atteste_les_autres_proposes_n_est_ni_etabli_ni_ecarte) :-
    coder_k([entite(e1, agneau, p_1)], R1),
    \+ positif(R1, q_agneau_concept),
    coder_k([entite(e1, agneau, p_1), neg(e1)], R2),
    \+ memberchk(code(q_agneau_concept, suffisante_ecartee, _, _), R2),
    \+ memberchk(code(q_agneau_concept, contradictoire, _, _), R2),
    \+ ( connaissances_k:sens(n, agneau, S), S \== agneau ).
% Une preuve existe pour un mot visible : « dragons », libellé anglais de l'AAT (aat:300375726), lu de AATOut_2Terms.nt (terme 1000520541-en,
% `skos-xl:literalForm "dragons"@en`, vérifié dans l'archive), et sans autre sens dans les ressources lues. (« lion » n'a plus de preuve : retenu.)
test(le_noyau_distingue_ce_k_du_k_historique) :-
    graphe([entite(e1, dragons, p_1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 'aat:300375726')), resultat(_, [preuve(_, Vs, _, _, _, _)|_], _)),
    memberchk(connaissances(Vk), Vs), connaissances_fr:version(Vh), Vk \== Vh, connaissances_k:version(Vk).
test(l_instance_n_est_pas_une_inclusion) :-
    % la règle admet l'hyperonymie « hors instances » : aucun fait d'instance de WordNet n'est une inclusion compilée
    dossier_k(D), directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts),
    findall(A-B, member(relation(_, instance, [A, B], _, _, _), Ts), Is),
    forall(member(A-B, Is), \+ memberchk(inclusion_k(A, B, _, _, _), Ts)),
    forall(( member(inclusion_k(_, _, Regle, Rel, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ),
           memberchk(relation(Rel, hyperonymie, _, lecture, ressource_externe, _), Ts)).

% --- 2. une lexicalisation française proposée n'appuie rien (écart intérimaire au § 3.4 : pas encore une hypothèse) ---------------
test(une_lexicalisation_proposee_n_appuie_rien) :-
    coder_k([entite(e1, serpent, p_1)], R),
    \+ positif(R, q_serpent_concept),
    % elle reste connue de K comme fait de qualification : proposée, de nature connaissance_non_attestee
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01726692-n/serpent'), 'wn30:01726692-n'],
                                       proposee, normal, connaissance_non_attestee)),
    \+ connaissances_k:sens(n, serpent, 101726692).
test(le_jugement_d_un_autre_perimetre_ne_s_applique_pas) :-
    % « serpent » a un jugement d'attestation, mais d'un autre périmètre : il reste proposé
    \+ connaissances_k:sens(n, serpent, 101726692),
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01726692-n/serpent'), _], proposee, normal, _)).

% --- 3. une relation contestée n'appuie rien et n'élimine rien ------------------------------------------------------------------
test(une_relation_contestee_n_appuie_rien) :-
    coder_k([entite(e1, aigle, p_1)], R),
    \+ positif(R, q_aigle_concept),
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/aigle'), 'wn30:01613294-n'],
                                       proposee, contestee, connaissance_contestee)).
% § 3.3, règle 3 : une relation contestée « ne sert jamais à éliminer une interprétation ». « pas d'aigle » ne réfute rien.
% § 7.1, règle 2 : « pas de dragon » n'écarte rien non plus, car « dragon » a des sens seulement proposés : il n'est pas visible, donc il ne
% fonde aucun appui négatif. « pas de lion » est `inconnue` : « lion » reste polysémique (règle des jugements d'essai), et un mot
% polysémique ne fonde pas d'élimination. (Ce test fixait « pas de lion écarte un lion » : un renforcement que la règle 2 interdit.)
test(une_relation_contestee_n_elimine_rien) :-
    coder_k([entite(e1, aigle, p_1), neg(e1)], R),
    \+ memberchk(code(q_aigle_concept, suffisante_ecartee, _, _), R),
    \+ memberchk(code(q_aigle_concept, contradictoire, _, _), R),
    coder_k([entite(e1, dragon, p_1), neg(e1)], R2),
    \+ statut(R2, q_dragon_mythe, suffisante_ecartee),
    \+ memberchk(code(q_dragon_mythe, contradictoire, _, _), R2),
    % « pas de lion » : rien n'est écarté
    graphe([entite(e1, lion, p_1), neg(e1)], G),
    satisfaire(connaissances_k, G, requete(q, type(v(x), 102129165)), resultat(S3, _, _)),
    S3 \== ecartee,
    coder_k([entite(e1, lion, p_1), neg(e1)], R3),
    \+ statut(R3, q_lion_concept, suffisante_ecartee).
test(l_adjudication_ne_remplace_rien_et_rend_la_relation_attestee) :-
    % l'adjudication rend la RELATION attestée (fait de qualification) ; elle ne rend pas le MOT visible : « agneau » a d'autres sens proposés
    dossier_k(D), directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts),
    member(relation(Rel2, lexicalisation, [e(wolf, _, '02412440-n/agneau'), _], _, _, _), Ts),
    member(qualification(Rel2, attestee, normal, Eff, _), Ts),
    member(jugement(IdAdj, Rel2, attestee, personne(fixture_adjudicateur), adjudication, _, _, _, _, Cites), Ts),
    Eff == [IdAdj], length(Cites, 2),
    % l'historique est complet : les jugements contredits restent, et sont cités
    forall(member(C, Cites), member(jugement(C, Rel2, _, _, _, _, _, _, _, _), Ts)), !.
% § 3.1 : « Le rejet d'une inclusion n'est pas une preuve de disjonction » ; le rejet retire la relation et ne crée aucun appui négatif.
% (Le rejet d'essai porte sur une lexicalisation FAUSSE de WOLF, « ai » -> aigle, § 7.1 : jamais sur un sens réel ; « dragon » personne est
% un sens réel, attesté.)
test(le_rejet_n_est_pas_une_disjonction) :-
    once(connaissances_k:qualification(_, lexicalisation, [e(wolf, _, '01613294-n/ai'), 'wn30:01613294-n'], rejetee, normal, rejet)),
    coder_k([entite(e1, ai, p_1)], R),
    \+ positif(R, q_aigle_concept),
    % rien n'est écarté pour autant : rejeter une lexicalisation n'établit aucune incompatibilité
    \+ memberchk(code(q_aigle_concept, suffisante_ecartee, _, _), R),
    \+ memberchk(code(q_aigle_concept, contradictoire, _, _), R),
    coder_k([entite(e1, ai, p_1), neg(e1)], R2),
    \+ memberchk(code(q_aigle_concept, suffisante_ecartee, _, _), R2).

% --- 4. la hiérarchie documentaire (AAT) seule n'établit rien ---------------------------------------------------------------------
test(la_hierarchie_aat_seule_n_etablit_rien) :-
    connaissances_k:hierarchie_documentaire('aat:300375726', 'aat:300375725'),         % dragons, broader : legendary beings
    \+ connaissances_k:inclus('aat:300375726', 'aat:300375725'),
    \+ connaissances_k:sous('aat:300375726', 'aat:300375725'),
    coder_k([entite(e1, dragons, p_1)], R),
    \+ positif(R, q_aat_legendary), !.
test(l_espace_aat_est_garde) :-
    connaissances_k:sens(n, dragons, 'aat:300375726'),                                  % le libellé de son propre concept
    \+ ( connaissances_k:sens(n, dragons, S), integer(S) ).

% --- 5. une égalité de clés ne crée aucun alias --------------------------------------------------------------------------------------
test(une_egalite_de_cles_ne_cree_aucun_alias) :-
    connaissances_k:cle_de_nom('Pâris', C1), connaissances_k:cle_de_nom('Paris', C2), C1 == C2,
    \+ connaissances_k:alias(C1, _), \+ connaissances_k:alias(_, C1),
    \+ connaissances_k:distincts_documentes(C1, _, _), \+ connaissances_k:distincts_documentes(_, C1, _),
    connaissances_k:cle_ambigue(C1, Is), msort(Is, ['k:paris_berger', 'k:paris_ville']),
    % la distinction est sur les identifiants d'individus
    once(connaissances_k:distinction_individus('k:paris_berger', 'k:paris_ville', _, _, _)),
    % le noyau ne les identifie pas : deux mentions de même clé ne sont pas « la même »
    coder_k([entite(e1, homme, p_1), nom(n1, e1, 'Pâris', p_2), entite(e2, ville, p_3), nom(n2, e2, 'Paris', p_4)], R),
    \+ positif(R, q_paris_meme),
    % ni identité, ni distinction par les seules clés : la distinction vit sur les identifiants, hors de l'interface du noyau
    \+ positif(R, q_paris_distincts).
test(un_alias_et_une_distinction_sur_des_identifiants) :-
    connaissances_k:cle_de_nom('Jérôme', J), connaissances_k:cle_de_nom('Hieronymus', H),
    connaissances_k:alias(J, H),
    connaissances_k:cle_de_nom('Jérôme de Prague', P),
    connaissances_k:distincts_documentes(J, P, _),
    \+ connaissances_k:alias(J, P).

% --- 6. la version porte l'empreinte du manifeste ----------------------------------------------------------------------------------
test(la_version_porte_l_empreinte_du_manifeste) :-
    dossier_k(D), directory_file_path(D, 'manifeste.pl', FM), lire_termes(FM, manifeste, M),
    memberchk(empreinte_k(H), M),
    connaissances_k:version(V), sub_atom(V, _, _, _, H),
    sub_atom(V, _, _, _, 'mode(attestees_seules)'),
    connaissances_k:mode(attestees_seules), memberchk(mode(attestees_seules), M), !.
% § 7.1, règle 6 : un jugement vient d'un relecteur d'essai (fixture_*) : le manifeste et K:version/1 portent usage(tests)
test(un_k_a_relecteur_d_essai_porte_usage_tests) :-
    dossier_k(D), directory_file_path(D, 'manifeste.pl', FM), lire_termes(FM, manifeste, M),
    member(T, M), sub_term(usage, T), sub_term(tests, T), !,
    connaissances_k:version(V), sub_atom(V, _, _, _, 'usage(tests)').
test(le_manifeste_resout_chaque_fait_compile_jusqu_au_fichier_lu) :-
    dossier_k(D), directory_file_path(D, 'manifeste.pl', FM), lire_termes(FM, manifeste, M),
    directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts),
    findall(P, ( member(F, Ts), F =.. [N|As], memberchk(N, [inclusion_k, postulat_k, lexicalisation_k, hierarchie_documentaire_k, alias_k, distincts_k]),
                 last(As, P) ), Ps),
    Ps = [_|_],
    forall(member(prov(IdF, Loc, IdO), Ps),
           ( memberchk(fichier(IdF, _, _, Sha, _), M), atom_length(Sha, 64), Loc \== rien, IdO \== '' )).

% --- les postulats de référence et leurs contre-exemples ----------------------------------------------------------------------------
test(un_postulat_de_reference_vaut_dans_le_k_nomme_qui_le_declare) :-
    connaissances_k:inclus(tenir, avec), connaissances_k:inclus(bercer, tenir),
    \+ connaissances_k:inclus(avec, tenir),                                  % contre-exemple : avec n'implique pas tenir
    \+ connaissances_k:inclus(tenir, bercer),                                % contre-exemple : tenir n'implique pas bercer
    dossier_k(D), directory_file_path(D, 'k.pl', FK), lire_termes(FK, k, Ts),
    forall(member(postulat(_, _, _, _, _, Contre), Ts), Contre = [_|_]),
    \+ ( member(relation(Rel, _, _, _, postulat_reference, _), Ts), member(qualification(Rel, _, _, _, _), Ts) ),
    \+ ( member(relation(Rel, _, _, _, postulat_reference, _), Ts), member(jugement(_, Rel, _, _, _, _, _, _, _, _), Ts) ).

% --- la sortie : ce que la construction a trouvé ----------------------------------------------------------------------------------------
test(la_sortie_ne_contient_que_les_signalements_attendus) :-
    dossier_k(D), directory_file_path(D, 'violations.pl', FV), lire_termes(FV, violations, Vs),
    % les seules violations d'une construction sur les données réelles sont des signalements de données
    % (collisions de clés, formes suspectes, doublons de la ressource) ; jamais un défaut de la chaîne
    forall(member(violation(R, _, _, _), Vs), memberchk(R, ['INV-N1', 'INV-N2', 'INV-N3', 'INV-ID3'])).

:- end_tests(k_verticale).
