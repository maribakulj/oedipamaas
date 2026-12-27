/*  F-28, Q1 (le renforcement de la condition suffisante) et Q2 (la personne héritée) : les tests du contrat, sans donnée.

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md : § 2 (R1 à R7), § 3 (Q2, invariant), § 6 (tests attendus). Les attendus viennent de
    ce document et de rien d'autre : ni du code testé, ni de ses sorties. Les formats lus pour écrire les tests sont ceux des
    interfaces existantes : codage:coder/5 (code/4, requete_compilee/8), protocole:valider_sortie/2 (documents), requetes_iconclass
    (liens_apres_heritage/3), analyse_corrigee:note/1 (la notion de « note » : requetes_iconclass.pl, en tête).

    LES TESTS PAR RÈGLE (le nom du groupe plunit dit la règle).
      r1_note              R1, R6  renforcee(Regle) est une note, une raison bloquante n'en est pas une ; les notes existantes le restent.
      r2_registre          R2      le registre est vide à l'introduction ; le contrôle mécanique accepte un registre bien formé (chemin relatif
                                   à la RACINE du dépôt, pas au dossier courant) et refuse une preuve absente ou une revue vide.
      r3_pas_de_repli      R3      une note renforcee(R) dont R est hors du registre lève une exception nommée ; jamais un succès ni un échec muets.
      r4_plafond           R4, R6  codage:coder/5 : compilee + renforcee(_) donne au plus etablissable, même famille justifiée ; la même
                                   ligne sans la note donne etabli (témoin) ; les autres statuts suivent les règles actuelles.
      r5_validateur        R5      protocole:valider_sortie/2 refuse un code etabli dont les raisons de compilation contiennent renforcee(...).
      r7_comptes           R7      les comptes séparent compilee équivalentes et renforcées, par langue et par règle ; la part nulle s'affiche.
      q2_personne_heritee  Q2      une personne héritée que la lecture ne relie à rien ne laisse jamais la ligne compilee.

    ADAPTATEURS. La spécification ne fixe pas : le nom du contrôle de R3, le nom du contrôle du registre (R2/R3), l'injection d'un registre
    d'essai, le nom de l'outil de comptes (R7). Chacun est isolé dans un prédicat adaptateur marqué « ADAPTATEUR » ci-dessous (adp_*) :
    on l'ajuste au nom réel SANS toucher aux attendus des tests. Un adaptateur dont la cible n'existe pas lève
    adaptateur_non_branche(...) : un test ne passe jamais, ni n'échoue en silence, faute d'un branchement.
    Les attendus de R7 sont posés sur une structure canonique, comptes(Langue, Equivalentes, Renforcees, ParRegle) : si l'outil réel écrit
    un texte (sortie d'erreur de compiler_tout.pl), c'est l'adaptateur qui l'analyse.

    GÉNÉRATEURS. Deux propriétés générales (R4 : la table du statut sur des lignes tirées ; Q2 : la propriété sur des graphes connexes tirés),
    à graine : OEDIPAMAAS_GRAINE_RENFORCEMENT (défaut 20261215), écrite sur la sortie d'erreur à chaque tirage ; un échec la rappelle.

    LA BASE. Ce qui demande la base (11H(KILIAN)682 en, le compte de compiler_tout.pl sur une base réelle) est dans test_renforcement_base.pl,
    sauté sans OEDIPAMAAS_BASE.

    MUTATIONS que ces tests tuent : voir, avant chaque groupe, la ligne « Mutations tuées ».  */
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(familles_d_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic requetes_index:requete_compilee/8.

% ================================================================================================================================
% ADAPTATEURS : le seul endroit qui connaît les noms que la spécification ne fixe pas. À AJUSTER au nom réel, sans toucher aux attendus.
% ================================================================================================================================

% la racine du dépôt : les chemins du registre (Preuve) lui sont relatifs (R2)
racine_du_depot(R) :- dossier_des_tests(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

% ADAPTATEUR 1 : « renforcee(x) est une note » (R1) : la notion de note de compilation, celle qui ne rend pas la compilation partielle
%   (requetes_iconclass.pl, en tête : analyse_corrigee:note/1 pour les notes d'analyse, plus la note de renforcement). Nom branché :
%   renforcement:note_de_compilation/1 (nom lu dans le commentaire de requetes_iconclass.pl, pas dans le code de renforcement.pl).
adp_note(T) :-
    (   predicate_property(renforcement:note_de_compilation(_), defined) -> true
    ;   throw(adaptateur_non_branche(note_de_compilation/1, 'ajuster adp_note/1 au nom réel de la notion de note'))
    ),
    once(renforcement:note_de_compilation(T)).

% ADAPTATEUR 2 : le contrôle mécanique du registre (R2, R3 : « chaque Preuve existe dans le dépôt, chaque Revue est non vide »).
%   adp_controle_registre(+Registre, -Verdict) : Registre = reel (le registre du module) | une liste de regle_de_renforcement(R, P, V)
%   d'essai, INJECTÉE pour la durée du contrôle ; Verdict = ok (le contrôle réussit) | refuse(Cause) (il échoue ou lève une exception).
%   Nom supposé du contrôle : renforcement:controler_registre/0. Nom supposé de l'injection : regle_de_renforcement/3 dynamique.
adp_controle_registre(Reg, Verdict) :-
    adp_avec_registre(Reg, adp_verdict(renforcement:controler_registre, [], Verdict)).

% ADAPTATEUR 3 : le contrôle des raisons d'une compilation (R3 : une note renforcee(R) avec R hors du registre lève une exception nommée).
%   adp_controle_raisons(+Registre, +Raisons, -Verdict) : Verdict = ok | echec | exception(E).
%   Nom supposé : renforcement:controler_raisons/1 (la liste des raisons de la compilation).
adp_controle_raisons(Reg, Raisons, Verdict) :-
    adp_avec_registre(Reg, adp_verdict_complet(renforcement:controler_raisons, [Raisons], Verdict)).

% ADAPTATEUR 4 : l'injection d'un registre d'essai (§ 6 : « registre d'essai injecté dans le test »). Suppose regle_de_renforcement/3
%   dynamique dans le module renforcement ; sinon adaptateur_non_branche.
:- meta_predicate adp_avec_registre(+, 0).
adp_avec_registre(reel, But) :- !, call(But).
adp_avec_registre(Faits, But) :-
    (   predicate_property(renforcement:regle_de_renforcement(_, _, _), dynamic) -> true
    ;   throw(adaptateur_non_branche(injection_du_registre, 'renforcement:regle_de_renforcement/3 n''est pas dynamique : ajuster adp_avec_registre/2'))
    ),
    findall(regle_de_renforcement(A, B, C), clause(renforcement:regle_de_renforcement(A, B, C), true), Avant),
    setup_call_cleanup(
        ( retractall(renforcement:regle_de_renforcement(_, _, _)), forall(member(F, Faits), assertz(renforcement:F)) ),
        call(But),
        ( retractall(renforcement:regle_de_renforcement(_, _, _)), forall(member(F, Avant), assertz(renforcement:F)) )).

% adp_verdict(:Cible, +Args, -Verdict) : ok | refuse(Cause)
adp_verdict(Cible, Args, Verdict) :-
    adp_verdict_complet(Cible, Args, V0),
    (   V0 == ok -> Verdict = ok ; V0 == echec -> Verdict = refuse(echec) ; V0 = exception(E) -> Verdict = refuse(E) ).
% adp_verdict_complet(:Cible, +Args, -Verdict) : ok | echec | exception(E). Un prédicat cible inexistant n'est ni un refus ni un succès.
adp_verdict_complet(M:Nom, Args, Verdict) :-
    length(Args, N), functor(Tete, Nom, N),
    (   predicate_property(M:Tete, defined) -> true
    ;   throw(adaptateur_non_branche(M:Nom/N, 'prédicat absent : ajuster l''adaptateur au nom réel'))
    ),
    Tete =.. [_|Args0], Args0 = Args,
    (   catch(M:Tete, E, true)
    ->  ( var(E) -> Verdict = ok ; Verdict = exception(E) )
    ;   Verdict = echec
    ).

% ADAPTATEUR 5 : les comptes de compilee en deux parts (R7), sur une liste de compilation/8 (le format de l'index et de
%   requetes_iconclass:compiler/3). Rend, en forme canonique de ces tests, [comptes(Langue, Equivalentes, Renforcees, ParRegle)] trié par
%   langue, ParRegle = [Regle-N, ...] trié, les règles à N > 0. Cible : renforcement:comptes_de_compilee/2, dont la forme est
%   comptes(EquivalentesParLangue, RenforceesParLangue, ParRegle) avec EquivalentesParLangue = [Langue-N], ParRegle = [Regle-Langue-N].
adp_comptes(Compilations, Comptes) :-
    (   predicate_property(renforcement:comptes_de_compilee(_, _), defined) -> true
    ;   throw(adaptateur_non_branche(comptes_de_compilee/2, 'ajuster adp_comptes/2 au nom réel de l''outil de comptes de R7'))
    ),
    renforcement:comptes_de_compilee(Compilations, comptes(Eqs, Res, PRs)),
    findall(L, ( member(L-_, Eqs) ; member(L-_, Res) ; member(_-L-_, PRs) ), Ls0), sort(Ls0, Ls),
    findall(comptes(L, Eq, Re, PR),
            ( member(L, Ls), ( memberchk(L-Eq, Eqs) -> true ; Eq = 0 ), ( memberchk(L-Re, Res) -> true ; Re = 0 ),
              findall(R-N, ( member(R-L-N, PRs), N > 0 ), PR0), msort(PR0, PR) ),
            Comptes).

% ADAPTATEUR 5 bis : l'affichage des comptes (R7 : « la part renforcée nulle … doit être affichée comme telle »), en texte. Cible :
%   renforcement:afficher_comptes_de_compilee(+Flux, +Comptes) sur renforcement:comptes_de_compilee/2.
adp_affichage(Compilations, Texte) :-
    (   predicate_property(renforcement:afficher_comptes_de_compilee(_, _), defined) -> true
    ;   throw(adaptateur_non_branche(afficher_comptes_de_compilee/2, 'ajuster adp_affichage/2'))
    ),
    renforcement:comptes_de_compilee(Compilations, Comptes),
    with_output_to(string(Texte), renforcement:afficher_comptes_de_compilee(current_output, Comptes)).

% ADAPTATEUR 6 : le validateur de la sortie (nom fixé par la spécification, isolé pour symétrie avec test_protocole.pl)
valide(Doc, Erreurs) :- protocole:valider_sortie(Doc, Erreurs).
refuse(Doc, Erreurs) :- valide(Doc, Erreurs), Erreurs \== [].

% ================================================================================================================================
% Graine
% ================================================================================================================================

graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_RENFORCEMENT', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20261215 ).
graine_annoncee(G) :-
    graine(G), format(user_error, "test_renforcement : graine ~d (OEDIPAMAAS_GRAINE_RENFORCEMENT)~n", [G]).

% ================================================================================================================================
% R1, R6 : renforcee(Regle) est une note ; une raison bloquante n'en est pas une
%   Mutations tuées : note/1 sans la clause renforcee (rend tout renforcement partielle) ; note/1 trop large (renforcee/2, renforcee
%   atome nu, ou « toute raison est une note ») ; une raison bloquante classée en note (Q2 : personne_heritee_non_liee) ; une note
%   existante retirée (R6 : lemme_corrige, gerondif_non_reecrit).
% ================================================================================================================================

raison_bloquante(personne_heritee_non_liee).
raison_bloquante(construction_modale(possible)).
raison_bloquante(construction_negative(non)).
raison_bloquante(non_couvert(mot)).
raison_bloquante(coordination_non_resolue([a, b])).
raison_bloquante(sujet_du_genre_non_representable).
raison_bloquante(difference_non_lue).
raison_bloquante(contexte_coupe).
raison_bloquante(exclusion_non_representee).
raison_bloquante(residuel_non_represente).
raison_bloquante(reference_textuelle).
raison_bloquante(possessif_non_lie(son)).
raison_bloquante(groupe_lu_comme_union).
raison_bloquante(defaut_de_ressource(id_1)).
raison_bloquante(collision_de_soeurs('25F23')).
raison_bloquante(divergence_des_langues).
raison_bloquante(gerondif_reecrit(reading, read)).
raison_bloquante(aspect_non_lie_a_la_personne).
raison_bloquante(mal_formee([forme(x)])).

:- begin_tests(r1_note).

test(renforcee_est_une_note, [forall(member(R, [r_essai, x, modale_possible, 'Règle avec espace']))]) :-
    adp_note(renforcee(R)).
test(renforcee_n_est_pas_une_raison_bloquante_du_statut, [forall(member(R, [r_essai, x]))]) :-
    % R1 : « elle ne rend pas la compilation partielle » : une liste de raisons réduite à la note n'a aucune raison bloquante
    exclude(adp_note, [renforcee(R)], Bloquantes), assertion(Bloquantes == []).
test(raison_bloquante_n_est_pas_une_note, [forall(raison_bloquante(R)), fail]) :-
    adp_note(R).
test(la_note_ne_masque_pas_une_raison_bloquante) :-    % R6 : une ligne renforcée que C1 à C14 attrapent garde sa note ET sa raison
    exclude(adp_note, [renforcee(r_essai), personne_heritee_non_liee, lemme_corrige(a, b, c)], Bloquantes),
    assertion(Bloquantes == [personne_heritee_non_liee]).
test(notes_existantes_inchangees, [forall(member(N, [lemme_corrige(avant, a, b), gerondif_non_reecrit(patient_possible),
                                                      gerondif_non_reecrit(perte([x]))]))]) :-    % R6
    adp_note(N).
test(renforcee_atome_nu_n_est_pas_une_note, [fail]) :-     % limite : la note est renforcee(Regle), d'arité 1
    adp_note(renforcee).
test(renforcee_d_arite_2_n_est_pas_une_note, [fail]) :-
    adp_note(renforcee(a, b)).
test(renforcee_sans_regle_nommee_comme_prefixe_n_est_pas_une_note, [fail]) :-   % limite : un nom voisin
    adp_note(non_renforcee(r_essai)).

:- end_tests(r1_note).

% ================================================================================================================================
% R2 : le registre. R3 (second volet) : le contrôle mécanique
%   Mutations tuées : un registre non vide à l'introduction ; un contrôle qui accepte tout (preuve absente, revue vide) ; un contrôle qui
%   refuse tout (le témoin d'un registre bien formé) ; un chemin résolu depuis le dossier courant (les tests tournent depuis tests/plunit)
%   au lieu de la racine du dépôt ; un contrôle qui ne regarde que la première ou que la dernière règle ; une revue '' ou "" acceptée.
% ================================================================================================================================

regle_ok(regle_de_renforcement(r_essai, 'docs/RENFORCEMENT_SUFFISANTE.md', 'docs/BILAN_NOYAU_0_4.md')).
regle_ok2(regle_de_renforcement(r_essai_2, 'docs/BILAN_NOYAU_0_4.md', 'docs/RENFORCEMENT_SUFFISANTE.md § 2')).
regle_preuve_absente(regle_de_renforcement(r_sans_preuve, 'docs/PREUVE_QUI_N_EXISTE_PAS_F28.md', 'docs/BILAN_NOYAU_0_4.md')).
regle_revue_vide(regle_de_renforcement(r_sans_revue, 'docs/RENFORCEMENT_SUFFISANTE.md', '')).
regle_revue_vide_chaine(regle_de_renforcement(r_sans_revue_c, 'docs/RENFORCEMENT_SUFFISANTE.md', "")).

:- begin_tests(r2_registre).

test(le_registre_porte_exactement_les_regles_inscrites) :-
    % Remplace « le_registre_est_vide_a_l_introduction » à la première inscription (coordination_de_classe, 26/12), comme ce test
    % le prévoyait ; décision de la revue de l'inscription (docs/revues/COORDINATION_DE_CLASSE.md). Toute nouvelle règle change cette
    % liste à la main, avec sa revue.
    findall(R, renforcement:regle_de_renforcement(R, _, _), Rs), assertion(Rs == [coordination_de_classe]),
    renforcement:regle_de_renforcement(coordination_de_classe, P, V),
    assertion(P == 'docs/preuves/COORDINATION_DE_CLASSE.md'), assertion(( atom(V), V \== '' )).
test(regle_de_renforcement_3_est_defini_par_le_module) :-
    % la spécification fixe l'interface : le module renforcement porte regle_de_renforcement/3 (un registre vide l'est quand même)
    assertion(predicate_property(renforcement:regle_de_renforcement(_, _, _), defined)).
test(chaque_regle_du_registre_reel_est_bien_formee) :-
    % R2 : Regle atome ; Preuve : chemin relatif à la racine qui existe ; Revue non vide. Écrit ici SANS le contrôle, pour ne pas le
    % valider par lui-même (vide aujourd'hui : vacueux jusqu'à la première inscription).
    racine_du_depot(Racine),
    forall(renforcement:regle_de_renforcement(R, P, V),
           ( assertion(atom(R)),
             assertion(( atom_string(P, PS), \+ sub_atom(PS, 0, _, _, '/'), directory_file_path(Racine, P, F), exists_file(F) )),
             assertion(( atomic(V), V \== '', V \== "" )) )).
test(les_regles_du_registre_reel_sont_distinctes) :-     % limite : « liste fermée » : pas deux fois le même nom
    findall(R, renforcement:regle_de_renforcement(R, _, _), Rs), sort(Rs, S), length(Rs, N), length(S, N).
test(le_controle_accepte_le_registre_reel) :-
    adp_controle_registre(reel, V), assertion(V == ok).
test(le_controle_accepte_le_registre_vide) :-            % limite : vide = bien formé
    adp_controle_registre([], V), assertion(V == ok).
test(le_controle_accepte_une_regle_bien_formee) :-       % témoin positif (tue le contrôle qui refuse tout)
    regle_ok(R), adp_controle_registre([R], V), assertion(V == ok).
test(le_controle_accepte_deux_regles_bien_formees) :-
    regle_ok(R1), regle_ok2(R2), adp_controle_registre([R1, R2], V), assertion(V == ok).
test(chemin_relatif_a_la_racine_pas_au_dossier_courant) :-
    % le contrôle tourne depuis tests/plunit : docs/... n'y existe pas ; la racine du dépôt, si
    working_directory(Cwd, Cwd), racine_du_depot(Racine),
    assertion(\+ same_file(Cwd, Racine)),
    regle_ok(R), adp_controle_registre([R], V), assertion(V == ok).
test(le_controle_refuse_une_preuve_absente) :-
    regle_preuve_absente(R), adp_controle_registre([R], V), assertion(V = refuse(_)).
test(le_controle_refuse_une_revue_vide_atome) :-
    regle_revue_vide(R), adp_controle_registre([R], V), assertion(V = refuse(_)).
test(le_controle_refuse_une_revue_vide_chaine) :-
    regle_revue_vide_chaine(R), adp_controle_registre([R], V), assertion(V = refuse(_)).
test(le_controle_refuse_si_une_seule_regle_est_mauvaise_en_dernier) :-    % tue « ne regarde que la première »
    regle_ok(R1), regle_preuve_absente(R2), adp_controle_registre([R1, R2], V), assertion(V = refuse(_)).
test(le_controle_refuse_si_une_seule_regle_est_mauvaise_en_premier) :-    % tue « ne regarde que la dernière »
    regle_ok(R1), regle_revue_vide(R2), adp_controle_registre([R2, R1], V), assertion(V = refuse(_)).
test(le_controle_refuse_une_preuve_vide) :-              % limite : Preuve '' n'est le chemin d'aucun document
    adp_controle_registre([regle_de_renforcement(r_vide, '', 'docs/BILAN_NOYAU_0_4.md')], V), assertion(V = refuse(_)).
test(le_controle_refuse_un_repertoire_comme_preuve) :-   % limite : « d'un document » : docs (un dossier) n'est pas une preuve écrite
    adp_controle_registre([regle_de_renforcement(r_dossier, 'docs', 'docs/BILAN_NOYAU_0_4.md')], V), assertion(V = refuse(_)).

:- end_tests(r2_registre).

% ================================================================================================================================
% R3 : pas de repli silencieux
%   Mutations tuées : la note hors registre acceptée (succès muet) ou transformée en échec (la compilation « devient » autre chose en
%   silence) ; le contrôle qui accepte toute note renforcee ; qui ne regarde que la première note ou la première raison ; qui compare mal
%   (casse, sous-terme) ; qui lève sur une liste sans note renforcee ; qui lève sur une note inscrite ; une exception anonyme.
% ================================================================================================================================

est_exception_anonyme(error(existence_error(procedure, _), _)).

:- begin_tests(r3_pas_de_repli).

test(note_hors_du_registre_vide_leve_une_exception, [forall(member(R, [inconnue_f28, modale_possible, r_essai]))]) :-
    adp_controle_raisons(reel, [renforcee(R)], V),
    assertion(V = exception(_)).
test(l_exception_est_nommee_pas_une_erreur_generique) :-
    adp_controle_raisons(reel, [renforcee(inconnue_f28)], V),
    assertion(V = exception(_)), V = exception(E),
    assertion(\+ est_exception_anonyme(E)), assertion(nonvar(E)),
    assertion(E \= error(type_error(_, _), _)), assertion(E \= error(instantiation_error, _)).
test(l_exception_dit_quelle_regle_est_hors_registre) :-
    % DOUTE de spécification : « exception nommée » est lue ainsi (le terme de l'exception contient le nom de la règle fautive) ;
    % isolé dans ce test pour qu'un autre sens du mot (par exemple, seulement un nom d'exception propre) n'invalide pas les autres.
    adp_controle_raisons(reel, [renforcee(inconnue_f28)], exception(E)),
    assertion(sub_term(inconnue_f28, E)).
test(note_inscrite_est_acceptee) :-
    regle_ok(R), adp_controle_raisons([R], [renforcee(r_essai)], V), assertion(V == ok).
test(note_inscrite_parmi_d_autres_raisons_est_acceptee) :-    % R6 : le contrôle ne regarde que la note renforcee
    regle_ok(R),
    adp_controle_raisons([R], [lemme_corrige(a, b, c), renforcee(r_essai), personne_heritee_non_liee], V), assertion(V == ok).
test(liste_sans_note_renforcee_ne_leve_rien, [forall(member(Rs, [[], [lemme_corrige(a, b, c)], [personne_heritee_non_liee],
                                                                    [construction_modale(possible)]]))]) :-
    adp_controle_raisons(reel, Rs, V), assertion(V == ok).
test(une_note_hors_registre_parmi_des_notes_inscrites_leve, [forall(member(Rs, [[renforcee(r_essai), renforcee(absente_f28)],
                                                                                 [renforcee(absente_f28), renforcee(r_essai)],
                                                                                 [lemme_corrige(a, b, c), renforcee(absente_f28)]]))]) :-
    regle_ok(R), adp_controle_raisons([R], Rs, V), assertion(V = exception(_)).
test(la_comparaison_du_nom_est_exacte, [forall(member(N, ['R_essai', r_essai_, r_ess, 'r essai']))]) :-
    regle_ok(R), adp_controle_raisons([R], [renforcee(N)], V), assertion(V = exception(_)).
test(la_regle_d_une_note_est_un_atome_inscrit, [forall(member(N, [f(r_essai), 1, "r_essai", [r_essai]]))]) :-
    % limite : « Regle est un atome qui nomme une règle inscrite » : un terme composé, un entier, une chaîne ne sont aucune règle inscrite
    regle_ok(R), adp_controle_raisons([R], [renforcee(N)], V), assertion(V = exception(_)).
test(inscrire_une_autre_regle_ne_valide_pas_la_note) :-   % le registre d'essai porte r_essai_2 : renforcee(r_essai) reste hors registre
    regle_ok2(R), adp_controle_raisons([R], [renforcee(r_essai)], V), assertion(V = exception(_)).

:- end_tests(r3_pas_de_repli).

% ================================================================================================================================
% Un index d'essai pour le codage (R4, Q2) : écrit ici, avec le K de test (comme tests/plunit/test_codage.pl). La famille f est
% déclarée justifiée pendant les tests (codage:familles_justifiees/1, dynamique), la famille g ne l'est pas. Protocole 1.9 : la famille
% est la signature exacte, type du libellé compris ; les lignes f sont des libellés « classe », les lignes g des libellés « scene » : la
% même formule y est une autre famille, qui n'est pas approuvée.
% ================================================================================================================================

% graphe_simple(+Faits, -G) : un graphe du noyau écrit à la main (positif, « represente », auteur), comme test_noyau_semantique.pl
graphe_simple(Fs0, G) :-
    exclude([F]>>( F = neg(_) ), Fs0, Fs1), include([F]>>( F = neg(_) ), Fs0, Ms),
    findall(A, ( member(F, Fs1), identifiant_(F, A) ), As),
    findall(Q, ( member(A, As), qualif_(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs1), identifiant_(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(fr, inconnu)], Fs1, Qs, Ps], G).
identifiant_(entite(A, _, _), A). identifiant_(nom(A, _, _, _), A). identifiant_(propriete(A, _, _, _), A).
identifiant_(evenement(A, _, _), A). identifiant_(relation(A, _, _, _, _), A).
qualif_(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualif_(A, _, modalite(A, affirme)).
qualif_(A, _, portee(A, represente)).
qualif_(A, _, enonciateur(A, auteur)).

% « une lionne » : la requête type(v(x), lion) est établie (la lionne est sous le lion dans le K de test)
graphe_lionne(G) :- graphe_simple([entite(e1, lionne, p_1)], G).
% « pas d'homme PIERRE » : la requête et([homme, nom PIERRE]) est réfutée (suffisante_ecartee)
graphe_pierre_nie(G) :-
    graphe_simple([entite(e2, homme, p_2), nom(n1, e2, pierre, p_3), neg(n1)], G).

q_lion(N, requete(N, type(v(x), lion))).

:- dynamic index_pret/0.
:- discontiguous ligne/6.

% ligne(Nom, Famille, Statut, Raisons, Kind, Suffisante) ; l'index entre dans requete_compilee/8 (format inchangé, R6)
type_de_la_famille(f, classe).
type_de_la_famille(g, scene).
% poser une ligne de la famille Fa dans l'index
poser_ligne(N, Fa, Su, Ne, St, Rs) :-
    type_de_la_famille(Fa, Ty), familles_d_essai:famille_de_l_index(Ty, Su, Famille),
    assertz(requetes_index:requete_compilee(N, essai, Ty, Su, Ne, St, Rs, Famille)).
% la politique du test : les signatures des lignes de la famille f (libellés « classe ») réellement posées, dans leur langue
approuver_la_famille_f :-
    findall(E, ( requetes_index:requete_compilee(_, L, classe, Q, _, _, _, _), Q \== aucune,
                 familles_d_essai:entree_de_politique(classe, Q, L, E) ), Es0),
    sort(Es0, Es), must_be(list, Es), Es \== [],
    retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees(Es)).
ligne('RA', f, compilee, [renforcee(r_essai)], lion, _).
ligne('TA', f, compilee, [], lion, _).
ligne('RB', g, compilee, [renforcee(r_essai)], lion, _).
ligne('TB', g, compilee, [], lion, _).
ligne('RC', f, partielle, [renforcee(r_essai), personne_heritee_non_liee], lion, _).
ligne('TC', f, partielle, [personne_heritee_non_liee], lion, _).
ligne('RD', f, compilee, [renforcee(r_essai)], pierre, _).
ligne('TD', f, compilee, [], pierre, _).
ligne('RF', f, compilee, [renforcee(r_essai)], tigre, _).
ligne('TF', f, compilee, [], tigre, _).
ligne('NA', f, compilee, [lemme_corrige(a, b, c)], lion, _).                              % une AUTRE note : pas de plafond
ligne('NB', f, compilee, [gerondif_non_reecrit(patient_possible)], lion, _).
ligne('RM', f, compilee, [lemme_corrige(a, b, c), renforcee(r_essai)], lion, _).          % la note n'est pas en tête
ligne('RN', f, compilee, [renforcee(r_essai), lemme_corrige(a, b, c)], lion, _).
ligne('RO', f, compilee, [renforcee(autre_regle)], lion, _).                              % renforcee(_), quelle que soit la règle
ligne('RP', f, compilee, [renforcee(r_essai), renforcee(autre_regle)], lion, _).          % deux notes
ligne('QA', f, partielle, [personne_heritee_non_liee], lion, _).                          % Q2 : l'index actuel, sans renforcement

suffisante_de(lion, N, requete(N, type(v(x), lion))).
suffisante_de(tigre, N, requete(N, type(v(x), tigre))).
suffisante_de(pierre, N, requete(N, et([type(v(x), homme), nom(v(x), ['PIERRE'])]))).
% la nécessaire : « tigre » n'a de code que par sa nécessaire (félin, établie sur la lionne) : sans_suffisante ; les autres : aucune
necessaire_de(tigre, N, requete(N, type(v(x), felin))) :- !.
necessaire_de(_, _, aucune).

index_d_essai :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(ligne(N, Fa, St, Rs, K, _),
           ( suffisante_de(K, N, Su), necessaire_de(K, N, Ne),
             poser_ligne(N, Fa, Su, Ne, St, Rs) )),
    approuver_la_famille_f,
    codage:reindexer.
fin_index_d_essai :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    retractall(codage:familles_justifiees(_)),
    codage:reindexer.

% codes_de(+Graphe, -Resultats) : tout l'index, en mode exhaustif (une ligne par notation de l'index d'essai)
codes_de(G, R) :-
    k04(connaissances_essai, [fr, essai], K), codage:coder(essai, G, exhaustif, [k(K), normaliser(non)], R).
statut_de(N, R, S) :- memberchk(code(N, S, _, _), R).

% ================================================================================================================================
% R4 : le plafond au codage
%   Mutations tuées : le plafond absent (etabli avec la note) ; le plafond sur toute note (NA, NB : etablissable à tort) ; le plafond
%   seulement quand la note est en tête (RM, RN), quand elle est seule (RP), ou pour une règle précise (RO) ; le plafond qui abaisse
%   plus bas que etablissable (candidat, sans_suffisante) ; le plafond qui touche les autres statuts (RC, RD, RF) ; le plafond qui
%   ignore la famille non justifiée (RB : doit rester etablissable) ; le témoin (TA) qui ne donne plus etabli (plafond universel).
% ================================================================================================================================

:- begin_tests(r4_plafond, [setup(index_d_essai), cleanup(fin_index_d_essai)]).

test(temoin_sans_note_famille_justifiee_donne_etabli) :-         % le témoin : sans la note, la même ligne est etabli
    graphe_lionne(G), codes_de(G, R), statut_de('TA', R, S), assertion(S == etabli).
test(renforcee_famille_justifiee_donne_etablissable_jamais_etabli) :-
    graphe_lionne(G), codes_de(G, R), statut_de('RA', R, S),
    assertion(S == etablissable), assertion(S \== etabli).
test(renforcee_famille_non_justifiee_reste_etablissable) :-      % limite : le plafond n'abaisse pas plus bas
    graphe_lionne(G), codes_de(G, R), statut_de('RB', R, S), assertion(S == etablissable).
test(sans_note_famille_non_justifiee_donne_etablissable) :-      % témoin de RB
    graphe_lionne(G), codes_de(G, R), statut_de('TB', R, S), assertion(S == etablissable).
test(le_plafond_ne_change_ni_le_detail_ni_la_completude) :-       % R4 : « au plus etablissable », rien d'autre (preuves, annexe)
    graphe_lionne(G), codes_de(G, R),
    memberchk(code('RA', _, DRA, annexe(CRA, NRA)), R), memberchk(code('TA', _, DTA, annexe(CTA, NTA)), R),
    assertion(DRA = [_|_]), assertion(length(DRA, _)), length(DRA, L1), length(DTA, L2),
    assertion(L1 == L2), assertion(CRA == CTA), assertion(NRA == NTA).
test(une_autre_note_ne_plafonne_pas, [forall(member(N, ['NA', 'NB']))]) :-
    graphe_lionne(G), codes_de(G, R), statut_de(N, R, S), assertion(S == etabli).
test(la_note_renforcee_plafonne_quelle_que_soit_sa_position, [forall(member(N, ['RM', 'RN', 'RP']))]) :-
    graphe_lionne(G), codes_de(G, R), statut_de(N, R, S), assertion(S == etablissable).
test(la_note_renforcee_plafonne_quelle_que_soit_la_regle) :-
    graphe_lionne(G), codes_de(G, R), statut_de('RO', R, S), assertion(S == etablissable).
test(partielle_renforcee_reste_candidat_comme_sans_la_note) :-   % R4/R6 : les autres statuts suivent les règles actuelles
    graphe_lionne(G), codes_de(G, R), statut_de('RC', R, S1), statut_de('TC', R, S2),
    assertion(S1 == candidat), assertion(S2 == candidat).
test(suffisante_ecartee_reste_ecartee_avec_la_note) :-           % R4 : un rejet ou un écart n'est pas relevé ni abaissé
    graphe_pierre_nie(G), codes_de(G, R), statut_de('RD', R, S1), statut_de('TD', R, S2),
    assertion(S1 == S2), assertion(S1 == suffisante_ecartee).
test(sans_suffisante_reste_sans_suffisante_avec_la_note) :-
    graphe_lionne(G), codes_de(G, R), statut_de('RF', R, S1), statut_de('TF', R, S2),
    assertion(S1 == S2), assertion(S1 == sans_suffisante).
test(le_plafond_ne_depend_pas_du_registre) :-
    % R4 est au codage et ne lit pas le registre : la même ligne donne etablissable que la règle soit inscrite ou non
    regle_ok(Regle),
    adp_avec_registre([Regle], ( graphe_lionne(G), codes_de(G, R), statut_de('RA', R, S) )),
    assertion(S == etablissable).
test(plafond_et_temoin_en_meme_temps_dans_un_meme_lot) :-         % la note d'une ligne ne contamine pas la ligne voisine
    graphe_lionne(G), codes_de(G, R), statut_de('RA', R, S1), statut_de('TA', R, S2),
    assertion(S1 == etablissable), assertion(S2 == etabli).

:- end_tests(r4_plafond).

% --- R4, propriété générale : la table du statut, sur des lignes tirées (graine) ----------------------------------------------
% La table attendue vient de § 2, R4 et de la définition actuelle du statut (codage.pl, en tête : « etabli : la suffisante est établie,
% la compilation est compilee, sa famille justifiée »), jamais de la sortie : compilee + renforcee -> etablissable ; compilee sans
% note renforcee -> etabli si la famille est justifiée, etablissable sinon ; partielle -> candidat.

notes_possibles([lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), renforcee(r_a), renforcee(r_b)]).
raisons_bloquantes_possibles([personne_heritee_non_liee, non_couvert(mot), difference_non_lue]).

tirer_ligne(I, ligne(N, Fa, St, Rs)) :-
    format(atom(N), 'G~d', [I]),
    random_member(Fa, [f, g]), random_member(St, [compilee, partielle]),
    notes_possibles(Ns), raisons_bloquantes_possibles(Bs),
    findall(X, ( member(X, Ns), maybe(0.4) ), Nt0), random_permutation(Nt0, Nt),
    (   St == partielle -> random_member(B, Bs), random_permutation([B|Nt], Rs) ; Rs = Nt ).

attendu(ligne(_, Fa, compilee, Rs), S) :- !,
    (   member(renforcee(_), Rs) -> S = etablissable
    ;   Fa == f -> S = etabli
    ;   S = etablissable
    ).
attendu(ligne(_, _, partielle, _), candidat).

:- begin_tests(r4_propriete, [cleanup(fin_index_d_essai)]).

test(table_du_statut_sur_des_lignes_tirees) :-
    graine_annoncee(Graine), set_random(seed(Graine)),
    numlist(1, 60, Is), maplist(tirer_ligne, Is, Lignes),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(ligne(N, Fa, St, Rs), Lignes),
           ( q_lion(N, Su), poser_ligne(N, Fa, Su, aucune, St, Rs) )),
    approuver_la_famille_f, codage:reindexer,
    graphe_lionne(G), codes_de(G, R),
    forall(member(L, Lignes),
           (   L = ligne(N, _, _, _), attendu(L, Att), statut_de(N, R, Obtenu),
               (   Obtenu == Att -> true
               ;   format(user_error, "r4_propriete : graine ~w, ligne ~q : attendu ~w, obtenu ~w~n", [Graine, L, Att, Obtenu]), fail
               ) )),
    % la propriété n'est pas vacueuse : les trois cas (renforcée, témoin, partielle) ont été tirés
    assertion(( member(ligne(_, _, compilee, Rs1), Lignes), member(renforcee(_), Rs1) )),
    assertion(( member(ligne(_, f, compilee, Rs2), Lignes), \+ member(renforcee(_), Rs2) )),
    assertion(member(ligne(_, _, partielle, _), Lignes)).

:- end_tests(r4_propriete).

% ================================================================================================================================
% R5 : la défense au validateur (une seconde barrière, indépendante de R4)
%   Mutations tuées : le validateur qui n'a pas la règle (etabli + note accepté) ; qui refuse tout etabli ; qui refuse toute note (etablissable
%   + note, ou conditionnel + note, doivent passer) ; qui ne lit que la première raison ou le premier code ; qui reconnaît la note par
%   sous-chaîne (non_renforcee(...)) ; qui ne reconnaît pas l'atome entre quotes (~q) ; qui accepte l'etabli avec une AUTRE note.
% ================================================================================================================================

% le document conforme, écrit à la main d'après docs/INTEGRATION_NOYAU.md § 3 (comme tests/plunit/test_protocole.pl)
code_etablissable(_{ notation: "25F23(LION)",
                     satisfaction: _{ statut: "etablissable",
                                      preuves: [ _{ referents: _{x: "e_1"}, belnap: "V",
                                                    derivation: _{positive: true, negative: false},
                                                    certification: _{positive: true, negative: false},
                                                    verificateur: "accepte",
                                                    hypotheses: [],
                                                    terme: "chose_decrite(e_1)" } ],
                                      necessaire: true },
                     compilation: _{statut: "compilee", raisons: []},
                     qualification: _{k: "k-1", famille_justifiee: false, connaissances_non_attestees: null, connaissances_contestees: null},
                     exploitabilite: _{exploitable: false, raison: "établissable, non établi"},
                     hypotheses: [],
                     complet: true,
                     raisons_non_etablissement:
                         [ _{code: "appui_manquant", disponible: true, detail: _{atomes: ["entite(e_1, lion)"]}},
                           _{code: "modalite", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "alternative", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "portee", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "ambigu", disponible: false, detail: "non fournie par le noyau 0.3"} ] }).

code_conditionnel(_{ notation: "41A711",
                     satisfaction: _{ statut: "conditionnel",
                                      preuves: [ _{ referents: _{x: "e_2"}, belnap: "V",
                                                    derivation: _{positive: true, negative: false},
                                                    certification: _{positive: false, negative: false},
                                                    verificateur: "accepte",
                                                    hypotheses: [ _{nature: "sens_suppose", contenu: "table est un meuble"} ],
                                                    terme: "hypothese(e_2)" } ],
                                      necessaire: null },
                     compilation: _{statut: "compilee", raisons: []},
                     qualification: _{k: "k-1", famille_justifiee: false,
                                      connaissances_non_attestees: null, connaissances_contestees: null},
                     exploitabilite: _{exploitable: false, raison: "conditionnel"},
                     hypotheses: [ _{nature: "sens_suppose", contenu: "table est un meuble"} ],
                     complet: true,
                     raisons_non_etablissement:
                         [ _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["sens_suppose : table est un meuble"]}},
                           _{code: "modalite", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "alternative", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "portee", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "ambigu", disponible: false, detail: "non fournie par le noyau 0.3"} ] }).

ecart(_{notation: "25F23(LION)", portee: "substitution", referents: _{x: "e_3"}, fondements: ["fondement-1"]}).
versions(_{ moteur: "1.1.0", noyau: "0.3", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-1",
            analyseur: "udpipe 1.4",
            reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000, delai_doux: "noyau"} }).
couts(_{lecture: 12, compilation: 3, indexation: 4, raisonnement: 50, verification: 7}).

doc_conforme(Doc) :-
    code_etablissable(C1), code_conditionnel(C2), ecart(E), versions(V), couts(Cs),
    Doc = _{ protocole: "1.0", document: "d1", raisonneur: "noyau-0.3",
             qualification: "noyau 0.3, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: true, codes: [C1, C2], ecartes: [E], diagnostic: null, couts_ms: Cs, interruption: null, erreur: null }.

% un code etabli conforme (preuve certifiée, aucune hypothèse, famille justifiée, compilation compilee, aucune raison de non-établissement)
etabli(C) :-
    code_etablissable(C0), C1 = C0.put(raisons_non_etablissement, []),
    C2 = C1.put(satisfaction, C1.satisfaction.put(statut, "etabli")),
    C3 = C2.put(qualification, C2.qualification.put(famille_justifiee, true)),
    C = C3.put(exploitabilite, _{exploitable: true, raison: "établi, complet, compilé"}).

avec_raisons(Code0, Raisons, Code) :- Code = Code0.put(compilation, Code0.compilation.put(raisons, Raisons)).

% doc_avec(+Place, +Code, -Doc) : le code remplace le code d'index Place (0 ou 1) du document conforme ; qualification du document : § 3
doc_avec(Place, Code, Doc) :-
    doc_conforme(D0), D0.codes = [C1, C2],
    ( Place == 0 -> Cs = [Code, C2] ; Cs = [C1, Code] ),
    Doc = D0.put(_{codes: Cs, qualification: "noyau 0.3, non qualifié pour la production"}).

:- begin_tests(r5_validateur).

test(temoin_le_document_conforme_est_accepte) :-
    doc_conforme(D), valide(D, Es), assertion(Es == []).
test(temoin_etabli_sans_note_est_accepte) :-             % le témoin : sans la note, le même etabli est conforme
    etabli(E), doc_avec(0, E, D), valide(D, Es), assertion(Es == []).
test(etabli_avec_la_note_est_refuse) :-
    etabli(E0), avec_raisons(E0, ["renforcee(r_essai)"], E), doc_avec(0, E, D),
    refuse(D, Es), assertion(Es = [_|_]).
test(la_note_en_etabli_est_refusee_pour_toute_regle, [forall(member(N, ["renforcee(r_a)", "renforcee(x)", "renforcee(modale_possible)"]))]) :-
    etabli(E0), avec_raisons(E0, [N], E), doc_avec(0, E, D), refuse(D, _).
test(le_refus_nomme_un_champ_du_code_en_cause) :-
    % DOUTE de spécification : § 2, R5 ne dit pas quel champ l'erreur nomme ; on exige seulement qu'elle désigne le PREMIER code (chemin
    % codes/1/...), pas un champ du document sans rapport
    etabli(E0), avec_raisons(E0, ["renforcee(r_essai)"], E), doc_avec(0, E, D), refuse(D, Es),
    assertion(( member(erreur(C, _), Es), format(atom(CA), "~w", [C]), sub_atom(CA, 0, _, _, 'codes/1') )).
test(le_meme_code_etablissable_avec_la_note_est_accepte) :-    % § 6 : « il accepte le même code etablissable »
    code_etablissable(C0), avec_raisons(C0, ["renforcee(r_essai)"], C), doc_avec(0, C, D),
    valide(D, Es), assertion(Es == []).
test(un_conditionnel_avec_la_note_est_accepte) :-         % R5 ne vise que le code etabli
    code_conditionnel(C0), avec_raisons(C0, ["renforcee(r_essai)"], C), doc_avec(1, C, D),
    valide(D, Es), assertion(Es == []).
test(etabli_avec_une_autre_note_est_accepte, [forall(member(N, ["lemme_corrige(a, b, c)", "gerondif_non_reecrit(patient_possible)"]))]) :-
    etabli(E0), avec_raisons(E0, [N], E), doc_avec(0, E, D), valide(D, Es), assertion(Es == []).
test(la_note_en_seconde_position_est_vue) :-
    etabli(E0), avec_raisons(E0, ["lemme_corrige(a, b, c)", "renforcee(r_essai)"], E), doc_avec(0, E, D),
    refuse(D, _).
test(la_note_en_premiere_position_avec_d_autres_raisons_est_vue) :-
    etabli(E0), avec_raisons(E0, ["renforcee(r_essai)", "lemme_corrige(a, b, c)"], E), doc_avec(0, E, D),
    refuse(D, _).
test(le_second_code_etabli_avec_la_note_est_refuse) :-    % le refus ne s'arrête pas au premier code
    etabli(E0), avec_raisons(E0, ["renforcee(r_essai)"], E), doc_avec(1, E, D),
    refuse(D, Es), assertion(( member(erreur(C, _), Es), format(atom(CA), "~w", [C]), sub_atom(CA, 0, _, _, 'codes/2') )).
test(la_note_avec_un_atome_entre_quotes_est_vue) :-       % les raisons sont publiées en ~q (sortie_noyau) : un nom de règle peut être quoté
    etabli(E0), avec_raisons(E0, ["renforcee('r essai')"], E), doc_avec(0, E, D), refuse(D, _).
test(un_nom_voisin_n_est_pas_la_note, [forall(member(N, ["non_renforcee(r_essai)", "renforcee_seule", "renforceee(x)",
                                                         "autre(renforcee(r_essai))"]))]) :-
    % limite : seule une raison qui EST renforcee(...) est la note (pas une sous-chaîne d'un autre nom ni d'un terme voisin)
    etabli(E0), avec_raisons(E0, [N], E), doc_avec(0, E, D), valide(D, Es), assertion(Es == []).

:- end_tests(r5_validateur).

% ================================================================================================================================
% R7 : les comptes en deux parts
%   Mutations tuées : un compte unique de compilee (les deux parts mêlées) ; une note autre que renforcee classée « renforcée » ; une
%   partielle porteuse de la note comptée comme compilee renforcée ; le compte par règle absent ou mélangé entre langues ; la part
%   renforcée nulle omise au lieu d'être affichée (0) ; une langue sans renforcée absente.
% ================================================================================================================================

c(N, L, St, Rs) :- C = compilation(N, L, classe, aucune, aucune, St, Rs, f), assertz(compilation_d_essai(C)).
:- dynamic compilation_d_essai/1.

compilations_r7(Cs) :-
    retractall(compilation_d_essai(_)),
    c('E1', en, compilee, []),
    c('E2', en, compilee, [lemme_corrige(a, b, c)]),                    % une autre note : équivalente
    c('E3', en, compilee, []),
    c('R1', en, compilee, [renforcee(r1)]),
    c('R2', en, compilee, [lemme_corrige(a, b, c), renforcee(r1)]),
    c('R3', en, compilee, [renforcee(r2)]),
    c('P1', en, partielle, [renforcee(r1), personne_heritee_non_liee]), % partielle : ni équivalente ni renforcée (pas compilee)
    c('N1', en, non_prise_en_charge, [construction_modale(possible)]),
    c('F1', fr, compilee, []),
    c('F2', fr, partielle, [personne_heritee_non_liee]),
    findall(C, compilation_d_essai(C), Cs).
compilations_r7_registre_vide(Cs) :-       % tant que le registre est vide : aucune note renforcee ; la part vaut 0
    retractall(compilation_d_essai(_)),
    c('E1', en, compilee, []), c('E2', en, compilee, [lemme_corrige(a, b, c)]), c('F1', fr, compilee, []),
    findall(C, compilation_d_essai(C), Cs).

:- begin_tests(r7_comptes).

test(les_comptes_separent_equivalentes_et_renforcees_par_langue_et_par_regle) :-
    compilations_r7(Cs), adp_comptes(Cs, Comptes),
    assertion(memberchk(comptes(en, 3, 3, [r1-2, r2-1]), Comptes)),
    assertion(memberchk(comptes(fr, 1, 0, []), Comptes)).
test(la_part_renforcee_nulle_s_affiche_registre_vide) :-
    compilations_r7_registre_vide(Cs), adp_comptes(Cs, Comptes),
    assertion(memberchk(comptes(en, 2, 0, []), Comptes)),
    assertion(memberchk(comptes(fr, 1, 0, []), Comptes)).
test(une_ligne_par_langue_presente_seulement) :-          % limite : ni langue inventée, ni langue absente
    compilations_r7(Cs), adp_comptes(Cs, Comptes),
    findall(L, member(comptes(L, _, _, _), Comptes), Ls), msort(Ls, S), assertion(S == [en, fr]).
test(equivalentes_plus_renforcees_egalent_les_compilee) :-   % la somme des deux parts est le compte de compilee, par langue
    compilations_r7(Cs), adp_comptes(Cs, Comptes),
    forall(member(comptes(L, Eq, Re, _), Comptes),
           ( aggregate_all(count, member(compilation(_, L, _, _, _, compilee, _, _), Cs), N), assertion(Eq + Re =:= N) )).
test(le_compte_par_regle_somme_la_part_renforcee) :-
    compilations_r7(Cs), adp_comptes(Cs, Comptes),
    forall(member(comptes(_, _, Re, PR), Comptes),
           ( findall(N, member(_-N, PR), Ns), sum_list(Ns, T), assertion(T =:= Re) )).
test(aucune_compilation_ne_donne_aucun_compte_invente) :-    % limite : liste vide ; une ligne par langue à zéro est permise (la part nulle s'affiche), un compte non nul ne l'est pas
    adp_comptes([], Comptes),
    forall(member(comptes(_, Eq, Re, PR), Comptes), ( assertion(Eq =:= 0), assertion(Re =:= 0), assertion(PR == []) )).
test(le_compte_renforcee_compte_les_lignes_pas_les_regles) :-    % limite : trois lignes de la même règle donnent 3, pas 1
    findall(C, ( member(N, ['A1', 'A2', 'A3']), C = compilation(N, en, classe, aucune, aucune, compilee, [renforcee(r1)], f) ), Cs),
    adp_comptes(Cs, Comptes), assertion(memberchk(comptes(en, 0, 3, [r1-3]), Comptes)).
test(une_ligne_renforcee_est_comptee_une_fois_malgre_deux_notes) :-    % limite : deux notes renforcee sur une ligne : une compilation
    adp_comptes([compilation('A1', en, classe, aucune, aucune, compilee, [renforcee(r1), renforcee(r2)], f)], Comptes),
    memberchk(comptes(en, 0, Re, _), Comptes), assertion(Re == 1).
test(la_part_renforcee_nulle_est_ecrite_dans_l_affichage) :-
    compilations_r7_registre_vide(Cs), adp_affichage(Cs, Texte),
    split_string(Texte, "\n", "", Lignes),
    forall(member(L, [en, fr]),
           ( atom_string(L, LS),
             assertion(( member(Ligne, Lignes), string_lower(Ligne, M), sub_string(M, _, _, _, "renforc"),
                         jetons(Ligne, Js), memberchk(LS, Js), memberchk("0", Js) )) )).
test(l_affichage_dit_les_deux_parts) :-
    compilations_r7(Cs), adp_affichage(Cs, Texte), string_lower(Texte, M),
    assertion(sub_string(M, _, _, _, "equivalent")), assertion(sub_string(M, _, _, _, "renforc")).

jetons(Ligne, Js) :- split_string(Ligne, " \t:=,;()[]{}-><%.", "", Js).

:- end_tests(r7_comptes).

% ================================================================================================================================
% Q2 : une personne héritée que la lecture ne relie à rien ne laisse jamais la ligne compilee (§ 3)
%   Cas synthétiques, sans base. Le même invariant sur 11H(KILIAN)682 en et sur un échantillon de la base : test_renforcement_base.pl.
%   Mutations tuées : la raison personne_heritee_non_liee absente (graphe non connexe accepté) ; rangée parmi les notes (elle ne rendrait plus
%   la ligne partielle) ; émise quand la personne est reliée (rôle, relation, meme, nom fusionné sur une variable existante) ; émise
%   sans héritage (Cs0 == Cs1) ; qui ne regarde que le cas de la personne au bout de la liste ; un codage qui élève une partielle
%   à etabli/etablissable à cause de la raison.
% ================================================================================================================================

% un récit « 11H(KILIAN) » : « their corpses are buried » (le contre-exemple de référence de l'option (b)) écrit directement en requête
cs_corps([type(v(x), corpse), evenement(v(e), bury), role(v(e), patient, v(x))]).
personne_kilian(nom(v(personne), ['KILIAN'])).

:- begin_tests(q2_personne_heritee).

test(personne_heritee_sans_lien_donne_la_raison) :-
    cs_corps(Cs0), personne_kilian(P), append(Cs0, [P], Cs1),
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == [personne_heritee_non_liee]).
test(la_raison_de_q2_n_est_pas_une_note) :-          % donc la ligne n'est pas compilee : seules des notes laissent compilee
    \+ adp_note(personne_heritee_non_liee).
test(une_ligne_avec_cette_raison_ne_reste_pas_compilee) :-
    cs_corps(Cs0), personne_kilian(P), append(Cs0, [P], Cs1),
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs),
    exclude(adp_note, Rs, Bloquantes), assertion(Bloquantes \== []).       % de quoi la rendre partielle (requetes_iconclass.pl, compiler/3)
test(personne_reliee_par_un_role_ne_donne_pas_la_raison) :-
    cs_corps(Cs0), Cs1 = [nom(v(personne), ['KILIAN']), role(v(e), agent, v(personne))|Cs0],
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == []).
test(personne_reliee_par_une_relation_ne_donne_pas_la_raison) :-
    cs_corps(Cs0), Cs1 = [nom(v(personne), ['KILIAN']), relation(v(x), de, v(personne))|Cs0],
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == []).
test(personne_reliee_par_meme_ne_donne_pas_la_raison) :-
    cs_corps(Cs0), Cs1 = [nom(v(personne), ['KILIAN']), meme(v(personne), v(x))|Cs0],
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == []).
test(nom_fusionne_sur_une_variable_existante_ne_donne_pas_la_raison) :-   % l'héritage met le nom sur la variable qui porte déjà un nom
    Cs0 = [type(v(x), homme), nom(v(x), ['KILIAN'])], Cs1 = [type(v(x), homme), nom(v(x), ['KILIAN', 'CILLIAN'])],
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == []).
test(sans_heritage_pas_de_raison_de_q2) :-               % limite : Cs0 == Cs1, même non connexe, relève d'autres raisons (non_lie), pas de Q2
    Cs = [type(v(x), homme), type(v(y), femme)],
    requetes_iconclass:liens_apres_heritage(Cs, Cs, Rs), assertion(Rs == []).
test(personne_heritee_dans_un_graphe_reduit_a_elle) :-   % limite : Cs0 vide, la personne seule forme une seule composante
    requetes_iconclass:liens_apres_heritage([], [nom(v(personne), ['KILIAN'])], Rs), assertion(Rs == []).
test(personne_heritee_non_liee_a_un_evenement_seul) :-   % « ni à aucune entité ni à aucun événement »
    Cs0 = [evenement(v(e), bury)], Cs1 = [evenement(v(e), bury), nom(v(personne), ['KILIAN'])],
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == [personne_heritee_non_liee]).
test(personne_reliee_au_second_maillon_d_une_chaine) :-    % limite : liée par un chemin, pas directement
    Cs0 = [type(v(x), homme), evenement(v(e), tuer), role(v(e), patient, v(x)), type(v(y), femme), role(v(e), agent, v(y))],
    Cs1 = [nom(v(personne), ['KILIAN']), relation(v(y), de, v(personne))|Cs0],
    requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs), assertion(Rs == []).

% le codage ne relève pas une ligne partielle portant la raison de Q2 (index actuel : QA)
test(la_ligne_partielle_de_q2_n_est_ni_etabli_ni_etablissable, [setup(index_d_essai), cleanup(fin_index_d_essai)]) :-
    graphe_lionne(G), codes_de(G, R), statut_de('QA', R, S),
    assertion(\+ memberchk(S, [etabli, etablissable])), assertion(S == candidat).

:- end_tests(q2_personne_heritee).

% --- Q2, propriété générale : un graphe connexe tiré, plus une personne non reliée, donne toujours la raison ; reliée, jamais ---------

% un graphe connexe tiré : K entités typées, reliées en arbre par des relations, M événements dont chacun a un participant
graphe_connexe(Cs) :-
    random_between(1, 5, K), random_between(0, 3, M),
    numlist(1, K, Ks),
    findall(type(v(X), t), ( member(I, Ks), atom_concat(x, I, X) ), Ts),
    findall(relation(v(Xi), rel, v(Xj)),
            ( member(I, Ks), I > 1, J0 is I - 1, random_between(1, J0, J), atom_concat(x, I, Xi), atom_concat(x, J, Xj) ), Rels),
    findall(Fs, ( between(1, M, E), random_between(1, K, I), atom_concat(x, I, Xi), atom_concat(e, E, Ev),
                  random_member(Ro, [agent, patient, theme]), Fs = [evenement(v(Ev), agit), role(v(Ev), Ro, v(Xi))] ), Evs0),
    append(Evs0, Evs), append([Ts, Rels, Evs], Cs0), random_permutation(Cs0, Cs).

variable_au_hasard(Cs, V) :- findall(X, ( member(A, Cs), A =.. [_|Args], member(v(X0), Args), X = v(X0) ), Xs0), sort(Xs0, Xs), random_member(V, Xs).

:- begin_tests(q2_propriete).

test(personne_non_reliee_donne_toujours_la_raison_et_reliee_jamais) :-
    graine_annoncee(Graine), set_random(seed(Graine)),
    forall(between(1, 80, I),
           (   graphe_connexe(Cs0), variable_au_hasard(Cs0, V),
               Nom = ['PERSONNE'],
               append(Cs0, [nom(v(personne), Nom)], CsNon),                               % non reliée : variable de plus
               random_member(Lien, [role_agent, relation, meme]),
               lier(Lien, V, LienAtomes), append([Cs0, [nom(v(personne), Nom)], LienAtomes], CsLie),
               requetes_iconclass:liens_apres_heritage(Cs0, CsNon, R1),
               requetes_iconclass:liens_apres_heritage(Cs0, CsLie, R2),
               (   R1 == [personne_heritee_non_liee], R2 == [] -> true
               ;   format(user_error, "q2_propriete : graine ~w, tirage ~w, graphe ~q : non reliee ~q, reliee (~w) ~q~n",
                          [Graine, I, Cs0, R1, Lien, R2]), fail ) )).

% lier(+Lien, +Variable, -Atomes) : la personne reliée à une variable du graphe, par un événement qui les a pour agent et patient,
% par une relation, ou par meme
lier(role_agent, V, [evenement(v(e_pers), agit), role(v(e_pers), agent, v(personne)), role(v(e_pers), patient, V)]).
lier(relation, V, [relation(V, de, v(personne))]).
lier(meme, V, [meme(V, v(personne))]).

:- end_tests(q2_propriete).
