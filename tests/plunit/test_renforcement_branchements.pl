/*  F-28, Q1 : les tests de BRANCHEMENT (après la revue du 15/12 : D1, D2, D3, D5 ; mutations vivantes m1, m2, m3, m8, m9), sans donnée.

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md : § 2 R1, R3, R3 bis, R4, R4 bis, R6, R7 ; § 5 bis ; § 6. Les attendus viennent de ce document
    (et, pour ce que R6 dit inchangé, du comportement de HEAD : git show HEAD:oedipamaas/socle/requetes_iconclass.pl) ; jamais des sorties du
    code testé. Les interfaces lues pour écrire les tests (noms, signatures, formes d'exception) sont celles que la livraison nomme :
      codage:plafond_de_renforcement(+Raisons, +Statut0, -Statut)          codage:statut_plafonne/11 (K, G, L, Q, St, Fa, Ss, Els, Raisons, Statut, Detail)
      renforcement:raison_renforcee/1                                       renforcement:relancer_si_hors_registre/1
      requetes_iconclass:decision_de_statut(+Ef, +Rs0, -Decision)          requetes_iconclass:statut_apres_corrections(+Nv, +Rs0, -Statut, -Raisons)
      error(renforcement(regle_hors_registre(R)), _)                       error(renforcement(preuve_hors_depot(Regle, Preuve)), _)

    LES TESTS PAR RÈGLE (le nom du groupe plunit dit la règle).
      r4bis_plafond          R4 bis  codage:plafond_de_renforcement/3 (pur) : seul etabli est plafonné, par une note renforcee(_) en terme ou en chaîne,
                                     où qu'elle soit ; des raisons qui ne sont pas une liste sont une erreur de type, même quand rien n'est plafonné.
      r4bis_statut           R4 bis  codage:statut_plafonne/11, la règle que croiser.pl et mesurer_moteur.pl appellent : compilee + note + famille
                                     justifiée donne etablissable ; le témoin (sans note) donne etabli ; une chaîne de la sortie JSON est lue comme un terme.
      r4bis_propriete        R4 bis  propriété générale à graine : la table du plafond sur des raisons tirées (termes et chaînes).
      r4bis_statique         R4 bis  TEST STATIQUE (lecture des sources) : outils/croise/croiser.pl et outils/bancs/mesurer_moteur.pl n'appellent plus
                                     codage:statut/10 mais codage:statut_plafonne/11 avec les raisons de la compilation ; aucun autre fichier de
                                     outils/ ni de oedipamaas/ (hors codage.pl) n'appelle codage:statut/10.
      r1_decision            R1, R6  requetes_iconclass:decision_de_statut/3 et statut_apres_corrections/4 sur des raisons écrites à la main : renforcee(r)
                                     est une note (ne rend pas partielle) ; elle ne masque aucune raison bloquante ; les notes sont gardées (C7 : sans ses
                                     notes, comme R6 le dit) ; propriété générale à graine.
      r3_compiler            R3      compiler/3 lève error(renforcement(regle_hors_registre(R)), _) pour une raison renforcee(R) hors registre, quel que soit
                                     le statut ; laisse passer la note inscrite et les autres raisons. TEST COMPORTEMENTAL, par enveloppement
                                     (wrap_predicate/4) de requetes_iconclass:compiler_brute/3, qui produit les raisons (sans base).
      r3_compiler_statique   R3, R1  TEST STATIQUE : compiler/3 appelle controler_raisons ; compiler_brute (fermeture sur les appels du fichier,
                                     fusion lot 1) atteint decision_de_statut et statut_apres_corrections.
      r3_l11s, r3_l11s_statique  R3, R1  fusion lot 1 : le chemin de compiler_sans_garde_l11s/3 (interne) : même contrôle R3 (comportemental, par enveloppement de
                                     compiler_brute/4 ; statique : l'appel à controler_raisons sur les raisons finales, les appels atteignables) ; note inscrite gardée.
      r3_scene               R3, R1  adaptateur_scene:compiler_definition/4 : même contrôle ; renforcee(r) est une note du statut de scène (compilee) ;
                                     elle ne masque aucune raison bloquante. Par enveloppement de scene_/7 et des appuis du prétraitement.
      r3bis_registre         R3 bis  une preuve absolue ou à segment « .. » est refusée (preuve_hors_depot) ; un chemin voisin ne l'est pas.
      r3bis_relance          R3 bis  relancer_si_hors_registre/1 relance l'erreur hors registre, laisse passer les autres ; l'extrait de compiler_un/2
                                     (lu dans le source de compiler_tout.pl) relance l'erreur hors registre et garde le traitement des autres.
      r3bis_compiler_tout    R3, R3 bis, R7  compiler_tout.pl : TEST STATIQUE des appels de main/0 (controler_registre, comptes_de_compilee et
                                     afficher_comptes_de_compilee sur la sortie d'erreur) ; TEST DE PROCESSUS : un registre d'essai mal formé arrête
                                     le lot avant toute charge de la base.

    CE QUI EST STATIQUE ET POURQUOI. outils/requetes/compiler_tout.pl, outils/croise/croiser.pl et outils/bancs/mesurer_moteur.pl lancent main à la
    consultation (initialization(main, main)) : ils ne se chargent pas. Leurs tests lisent le source avec library(prolog_source) (les termes, pas le
    texte : les commentaires ne comptent pas). Un test statique ne prouve pas que l'appel est atteint : il tue la mutation « appel retiré », pas la
    mutation « appel rendu mort ». Là où un comportement est observable sans base (compiler/3, scène, compiler_un/2, le contrôle du registre en
    processus), il est testé en plus.

    GÉNÉRATEURS. Deux propriétés (r4bis_propriete, r1_decision) à graine : OEDIPAMAAS_GRAINE_RENFORCEMENT (défaut 20261215), écrite sur la sortie
    d'erreur à chaque tirage ; un échec la rappelle.

    MUTATIONS que ces tests tuent : voir, avant chaque groupe, la ligne « Mutations tuées ».  */
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../outils/bancs/adaptateur_scene', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(error)).
:- use_module(library(prolog_wrap)).
:- use_module(library(prolog_source)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(solution_sequences)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ================================================================================================================================
% Aides communes
% ================================================================================================================================

racine_du_depot(R) :- dossier_des_tests(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).
fichier_du_depot(Rel, Abs) :- racine_du_depot(R), directory_file_path(R, Rel, Abs).

graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_RENFORCEMENT', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20261215 ).
graine_annoncee(G) :-
    graine(G), format(user_error, "test_renforcement_branchements : graine ~d (OEDIPAMAAS_GRAINE_RENFORCEMENT)~n", [G]).

% un registre d'essai injecté pour la durée du but (regle_de_renforcement/3 est dynamique : § 5 bis) ; l'état d'avant est restauré
:- meta_predicate avec_registre(+, 0).
avec_registre(Faits, But) :-
    findall(regle_de_renforcement(A, B, C), clause(renforcement:regle_de_renforcement(A, B, C), true), Avant),
    setup_call_cleanup(
        ( retractall(renforcement:regle_de_renforcement(_, _, _)), forall(member(F, Faits), assertz(renforcement:F)) ),
        call(But),
        ( retractall(renforcement:regle_de_renforcement(_, _, _)), forall(member(F, Avant), assertz(renforcement:F)) )).

regle_ok(regle_de_renforcement(r_essai, 'docs/RENFORCEMENT_SUFFISANTE.md', 'docs/BILAN_NOYAU_0_4.md')).

% verdict(:But, -V) : ok | echec | exception(E)
:- meta_predicate verdict(0, -).
verdict(But, V) :-
    (   catch(But, E, true) -> ( var(E) -> V = ok ; V = exception(E) ) ; V = echec ).

% --- les notes et les raisons bloquantes, écrites ici d'après la spécification (R1 ; requetes_iconclass.pl, en tête : « notes », « raisons ») ---
% les notes d'analyse corrigée : lemme_corrige/3, gerondif_non_reecrit/1 (R6 : inchangées) ; la note de renforcement : renforcee/1 (R1)
note_ecrite(lemme_corrige(avant, a, b)).
note_ecrite(gerondif_non_reecrit(patient_possible)).
note_ecrite(gerondif_non_reecrit(perte([x]))).
note_ecrite(renforcee(r_essai)).
note_ecrite(renforcee(autre_regle)).
% des raisons qui rendent la compilation partielle (hors constructions négatives et modales, qui la rendent non prise en charge)
bloquante_ecrite(personne_heritee_non_liee).
bloquante_ecrite(non_couvert(mot)).
bloquante_ecrite(difference_non_lue).
bloquante_ecrite(coordination_non_resolue([a, b])).
bloquante_ecrite(possessif_non_lie(son)).
bloquante_ecrite(defaut_de_ressource(id_1)).
bloquante_ecrite(gerondif_reecrit(reading, read)).
% non prise en charge (requetes_iconclass.pl : construction_negative(_), construction_modale(_))
exclue_ecrite(construction_negative(non)).
exclue_ecrite(construction_modale(possible)).
exclue_ecrite(construction_modale(obligation)).

% ================================================================================================================================
% R4 bis : le plafond dans la règle de statut
%   Mutations tuées : le plafond absent de statut_plafonne ; is_list au lieu de must_be (D2 : l'erreur de type remplacée par le silence) ; le plafond
%   qui ignore la forme chaîne (sorties JSON : COMPILEES.json) ; qui n'examine que la première raison ; qui plafonne un autre statut que etabli ;
%   qui abaisse plus bas qu'etablissable ; une note imbriquée ou voisine prise pour la note.
% ================================================================================================================================

% les statuts de codage.pl (en tête : la liste des statuts) hors etabli
statut_hors_etabli(etablissable). statut_hors_etabli(candidat). statut_hors_etabli(conditionnel).
statut_hors_etabli(conditionnel_par_derivation). statut_hors_etabli(rejete_par_le_verificateur). statut_hors_etabli(contradictoire).
statut_hors_etabli(non_certifie). statut_hors_etabli(suffisante_ecartee). statut_hors_etabli(incomplet). statut_hors_etabli(sans_suffisante).
statut_hors_etabli(suffisante_mal_formee).

:- begin_tests(r4bis_plafond).

test(etabli_avec_note_terme_donne_etablissable, [forall(member(Rs, [[renforcee(r_essai)], [renforcee(x), renforcee(y)],
                                                                      [lemme_corrige(a, b, c), renforcee(r_essai)],
                                                                      [renforcee(r_essai), personne_heritee_non_liee]]))]) :-
    codage:plafond_de_renforcement(Rs, etabli, S), assertion(S == etablissable).
test(etabli_avec_note_chaine_donne_etablissable, [forall(member(Rs, [["renforcee(r_essai)"], ["renforcee(r_essai_2)"],
                                                                       ["lemme_corrige(a,b,c)", "renforcee(r_essai)"],
                                                                       ["renforcee(r_essai)", "personne_heritee_non_liee"]]))]) :-
    % sorties JSON : « ~q » du terme ; la reconnaissance est celle de R5 (protocole.pl) : la chaîne commence par « renforcee( »
    codage:plafond_de_renforcement(Rs, etabli, S), assertion(S == etablissable).
test(temoin_etabli_sans_note_reste_etabli, [forall(member(Rs, [[], [lemme_corrige(a, b, c)], [gerondif_non_reecrit(patient_possible)],
                                                                 ["lemme_corrige(a,b,c)"], [personne_heritee_non_liee]]))]) :-
    codage:plafond_de_renforcement(Rs, etabli, S), assertion(S == etabli).
test(les_autres_statuts_ne_changent_pas, [forall(( statut_hors_etabli(St), member(Rs, [[], [renforcee(r_essai)], ["renforcee(r_essai)"]]) ))]) :-
    % R4 : « les autres statuts suivent les règles actuelles, inchangées »
    codage:plafond_de_renforcement(Rs, St, S), assertion(S == St).
test(des_formes_voisines_ne_sont_pas_la_note, [forall(member(Rs, [["non_renforcee(x)"], ["renforcee_seule"], ["renforceee(x)"],
                                                                    [non_renforcee(x)]]))]) :-
    % limite : un AUTRE foncteur (ou un autre nom de chaîne) n'est pas la note ; rien de plus large (R5) : le plafond laisse etabli
    codage:plafond_de_renforcement(Rs, etabli, S), assertion(S == etabli).
test(des_formes_mal_formees_de_la_famille_renforcee_levent_une_erreur,
     [forall(member(Rs, [[renforcee], [renforcee(a, b)], [renforcee(_)], [renforcee(f(x))], ["renforcee()"], ["renforcee(r1)x)"], ["renforcee(a,b)"],
                        [renforcee(+)], [renforcee('R1')], [renforcee('a b')], ["renforcee('r1')"],
                        ["renforcee('r essai')"], ["renforcee('r b')"], [renforcee('r essai')], [renforcee('r b')]])),
      error(domain_error(note_renforcee, _))]) :-
    % § 5 ter, « Note mal formée » : toute raison de foncteur (ou de préfixe de chaîne) renforcee qui n'est pas renforcee(R), R atome non
    % vide, lève une erreur, jamais etabli ni un silence ; ce qui était ici « reste etabli » pour renforcee et renforcee(a, b) est précisé
    codage:plafond_de_renforcement(Rs, etabli, _).
test(raisons_non_liste_est_une_erreur_de_type, [forall(member(Rs, [foo, renforcee(r_essai), "renforcee(r_essai)", 1, f(x)])),
                                                 error(type_error(list, _))]) :-
    % R4 bis : « Des raisons qui ne sont pas une liste sont une erreur » ; ici, un statut etabli (le cas qui laisserait passer un code)
    codage:plafond_de_renforcement(Rs, etabli, _).
test(raisons_non_liste_est_une_erreur_meme_sans_rien_a_plafonner,
     [forall(( statut_hors_etabli(St), member(Rs, [foo, "renforcee(r_essai)", renforcee(r_essai)] ))),
      error(type_error(list, _))]) :-
    % pas de plafond qui « s'abstient en silence » (D2) : l'erreur ne dépend pas du statut
    codage:plafond_de_renforcement(Rs, St, _).
test(raisons_non_instanciees_ou_partielles_sont_une_erreur, [forall(member(Rs, [_, [renforcee(r_essai)|_], [a|_]])),
                                                              error(instantiation_error)]) :-
    % limite : une liste partielle n'est pas une liste (must_be/2 : erreur d'instanciation)
    codage:plafond_de_renforcement(Rs, etabli, _).
test(la_raison_renforcee_reconnait_terme_et_chaine, [forall(member(R, [renforcee(r_essai), renforcee(x), "renforcee(r_essai)",
                                                                         "renforcee('r essai')"]))]) :-
    renforcement:raison_renforcee(R).
test(la_raison_renforcee_ne_reconnait_pas_le_reste, [forall(member(R, [lemme_corrige(a, b, c), personne_heritee_non_liee, "non_renforcee(x)",
                                                                         "renforcee_seule", "lemme_corrige(a,b,c)", "", [], renforcee,
                                                                         renforcee(a, b), 'renforcee(x)', autre(renforcee(x))])), fail]) :-
    % limite : « 'renforcee(x)' » (un atome entier) est un atome, pas une note ; une note imbriquée n'est pas une note au sens de R1
    renforcement:raison_renforcee(R).

:- end_tests(r4bis_plafond).

% --- R4 bis : la règle de statut complète (statut_plafonne/11), avec un K d'essai -----------------------------------------------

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

% « une lionne » : la suffisante type(v(x), lion) est établie (la lionne est sous le lion dans le K d'essai)
entrees_lionne(K, G, Su, Ss, Els) :-
    k04(connaissances_essai, [fr, essai], K),
    graphe_simple([entite(e1, lionne, p_1)], G),
    Su = requete('RA', type(v(x), lion)),
    satisfaction:satisfaire(K, G, Su, [langue_requete(essai)], resultat(Ss, Els, _)).

avec_familles(Fs, But) :-
    setup_call_cleanup(( retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees(Fs)) ),
                       call(But),
                       retractall(codage:familles_justifiees(_))).
:- meta_predicate avec_familles(+, 0).

% plafonne(+Statut, +Famille, +Raisons, -S, -Detail) : codage:statut_plafonne/11 sur la lionne, famille f justifiée
% protocole 1.9 : la famille justifiée est la signature exacte de la suffisante, type du libellé compris ; g est la même formule sous un
% libellé « scene », une autre famille, non approuvée
type_de_la_famille(f, classe).
type_de_la_famille(g, scene).
plafonne(St, Fa, Rs, S, Detail) :-
    entrees_lionne(K, G, Su, Ss, Els), assertion(Ss == etablie),     % le cas : la suffisante est établie (sinon le test ne dirait rien)
    type_de_la_famille(Fa, Ty), familles_d_essai:famille_de_l_index(Ty, Su, Famille),
    familles_d_essai:entree_de_politique(classe, Su, essai, Entree),
    libelle_d_essai('RA', essai),
    setup_call_cleanup(
        assertz(requetes_index:requete_compilee('RA', essai, Ty, Su, aucune, compilee, [], Famille), Ligne),
        avec_familles([Entree], codage:statut_plafonne(K, G, essai, Su, St, Famille, Ss, Els, Rs, S, Detail)),
        erase(Ligne)).

:- begin_tests(r4bis_statut).

test(temoin_compilee_famille_justifiee_sans_note_donne_etabli) :-
    plafonne(compilee, f, [], S, _), assertion(S == etabli).
test(compilee_note_terme_famille_justifiee_donne_etablissable_jamais_etabli) :-
    plafonne(compilee, f, [renforcee(r_essai)], S, _), assertion(S == etablissable), assertion(S \== etabli).
test(compilee_note_chaine_famille_justifiee_donne_etablissable) :-
    % les raisons d'une compilation lue dans COMPILEES.json sont des chaînes (R4 bis, avec la reconnaissance de R5)
    plafonne(compilee, f, ["renforcee(r_essai)"], S, _), assertion(S == etablissable).
test(note_en_deuxieme_position_plafonne, [forall(member(Rs, [[lemme_corrige(a, b, c), renforcee(r_essai)],
                                                              ["lemme_corrige(a,b,c)", "renforcee(r_essai)"]]))]) :-
    plafonne(compilee, f, Rs, S, _), assertion(S == etablissable).
test(une_autre_note_ne_plafonne_pas, [forall(member(Rs, [[lemme_corrige(a, b, c)], [gerondif_non_reecrit(patient_possible)]]))]) :-
    plafonne(compilee, f, Rs, S, _), assertion(S == etabli).
test(famille_non_justifiee_avec_note_reste_etablissable) :-    % limite : le plafond n'abaisse pas plus bas
    plafonne(compilee, g, [renforcee(r_essai)], S, _), assertion(S == etablissable).
test(famille_non_justifiee_sans_note_donne_etablissable) :-    % témoin du précédent
    plafonne(compilee, g, [], S, _), assertion(S == etablissable).
test(partielle_avec_note_reste_candidat_comme_sans_la_note) :-  % R4 : les autres statuts suivent les règles actuelles
    plafonne(partielle, f, [renforcee(r_essai)], S1, _), plafonne(partielle, f, [], S2, _),
    assertion(S1 == candidat), assertion(S2 == candidat).
test(le_plafond_ne_change_pas_le_detail) :-                     % R4 : « au plus etablissable », rien d'autre (les preuves restent)
    plafonne(compilee, f, [renforcee(r_essai)], _, D1), plafonne(compilee, f, [], _, D2),
    assertion(D1 = [_|_]), assertion(D1 == D2).
test(raisons_non_liste_est_une_erreur_de_type, [forall(member(Rs, [foo, "renforcee(r_essai)", renforcee(r_essai)])),
                                                 error(type_error(list, _))]) :-
    plafonne(compilee, f, Rs, _, _).
test(raisons_non_liste_est_une_erreur_meme_quand_le_statut_n_est_pas_etabli, [error(type_error(list, _))]) :-
    plafonne(partielle, f, foo, _, _).

test(raisons_non_liste_est_une_erreur_avant_tout_calcul_de_statut, [forall(member(Ss, [zzz_inconnu, inconnue, incomplet])), error(type_error(list, _))]) :-
    % R4 bis : l'erreur ne dépend pas du reste de l'appel : même un résultat du noyau que la règle de statut ne reconnaît pas (le statut n'existerait
    % pas) laisse l'erreur de type, pas un échec ni un autre statut. Mutation tuée : statut_plafonne sans son propre contrôle des raisons
    k04(connaissances_essai, [fr, essai], K), graphe_simple([entite(e1, lionne, p_1)], G),
    codage:statut_plafonne(K, G, essai, requete('RA', type(v(x), lion)), compilee, f, Ss, [], foo, _, _).

:- end_tests(r4bis_statut).

% --- R4 bis, propriété générale : la table du plafond sur des raisons tirées (graine) ------------------------------------------
% Attendu écrit ici d'après R4 : etabli + (une note renforcee(_), terme ou chaîne) -> etablissable ; tout autre cas : le statut d'entrée.

un_terme_de_raison(T) :-
    random_member(T, [renforcee(r_a), renforcee(r_b), lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), personne_heritee_non_liee,
                      non_couvert(mot), "renforcee(r_a)", "renforcee(r_b)", "lemme_corrige(a,b,c)", "personne_heritee_non_liee",
                      "non_renforcee(x)", autre(renforcee(x))]).

est_note_renforcee_ecrite(R) :- compound(R), R = renforcee(_), !.
est_note_renforcee_ecrite(R) :- string(R), string_concat("renforcee(", _, R).

attendu_plafond(Rs, Statut0, S) :-
    (   Statut0 == etabli, member(R, Rs), est_note_renforcee_ecrite(R) -> S = etablissable ; S = Statut0 ).

:- begin_tests(r4bis_propriete).

test(la_table_du_plafond_sur_des_raisons_tirees) :-
    graine_annoncee(Graine), set_random(seed(Graine)),
    findall(St, ( St = etabli ; statut_hors_etabli(St) ), Sts),
    findall(c(Rs, St),
            ( between(1, 400, _), random_member(St, [etabli, etabli, etabli|Sts]), random_between(0, 4, Lg),
              length(Rs, Lg), maplist(un_terme_de_raison, Rs) ),
            Cas),
    forall(member(c(Rs, St), Cas),
           (   attendu_plafond(Rs, St, Att), codage:plafond_de_renforcement(Rs, St, Obtenu),
               (   Obtenu == Att -> true
               ;   format(user_error, "r4bis_propriete : graine ~w, ~q + ~q : attendu ~w, obtenu ~w~n", [Graine, St, Rs, Att, Obtenu]), fail
               ) )),
    % non vacueux : les deux issues ont été tirées
    assertion(( member(c(Rs1, etabli), Cas), attendu_plafond(Rs1, etabli, etablissable) )),
    assertion(( member(c(Rs2, etabli), Cas), attendu_plafond(Rs2, etabli, etabli) )).

:- end_tests(r4bis_propriete).

% --- R4 bis : TEST STATIQUE (lecture des sources) -------------------------------------------------------------------------------

% termes_du_source(+Fichier, -Termes) : les termes (clauses et directives) du source, sans commentaires
termes_du_source(Rel, Termes) :-
    fichier_du_depot(Rel, Abs),
    setup_call_cleanup(prolog_open_source(Abs, In), lire_termes(In, Termes), prolog_close_source(In)).
lire_termes(In, Termes) :-
    prolog_read_source_term(In, T, _, [syntax_errors(error)]),
    (   T == end_of_file -> Termes = [] ; Termes = [T|R], lire_termes(In, R) ).

% appelle(+Nom/Arite, +Terme) : un sous-terme est un appel (qualifié ou non) de Nom/Arite
appelle(Nom/Arite, Terme) :- sub_term(S, Terme), compound(S), compound_name_arity(S, Nom, Arite), !.

% contient(+Motif, +Terme) : un sous-terme NON VARIABLE du terme s'unifie au motif (sans lier le terme) ; un motif nu ne s'unifie pas à une variable
contient(Motif, Terme) :- \+ \+ ( sub_term(S, Terme), nonvar(S), S = Motif ).

% les clauses (Tete :- Corps) d'un prédicat Nom/Arite du source
clauses_de(Termes, Nom/Arite, Clauses) :-
    findall((H :- B), ( member(T, Termes), ( T = (H :- B) -> true ; H = T, B = true ), \+ H = (:- _),
                        nonvar(H), functor(H, Nom, Arite) ), Clauses).

% fusion lot 1 : atteignables(+Termes, +Depart, -Ens) : les prédicats Nom/Arite DU MÊME FICHIER atteignables depuis Depart en suivant, dans les corps des clauses, les
% appels (qualifiés ou non) à un prédicat défini dans ce fichier ; Depart compris. Approximation par excès (tout sous-terme composé ou atome d'un corps dont le foncteur
% est un prédicat du fichier compte comme un appel, y compris une donnée de même nom) ; un appel absent du corps ne peut donc pas être « trouvé » ailleurs que
% dans un prédicat atteignable. Ne suit ni les appels dynamiques (call/N sur un nom construit) ni les prédicats d'autres fichiers.
predicats_definis(Termes, Defs) :-
    findall(N/A, ( member(T, Termes), ( T = (H :- _) -> true ; H = T ), nonvar(H), H \= (:- _), H \= (_ --> _), H \= (_ : _),
                   callable(H), functor(H, N, A) ), Defs0),
    sort(Defs0, Defs).
atteignables(Termes, Depart, Ens) :-
    predicats_definis(Termes, Defs), fermeture_des_appels(Termes, Defs, [Depart], [Depart], Ens0), sort(Ens0, Ens).
fermeture_des_appels(_, _, [], Vus, Vus) :- !.
fermeture_des_appels(Termes, Defs, [P|Reste], Vus, Ens) :-
    clauses_de(Termes, P, Cs),
    findall(Q, ( member((_ :- Corps), Cs), sub_term(S, Corps), nonvar(S), callable(S), \+ is_list(S), functor(S, N, A), Q = N/A,
                 memberchk(Q, Defs), \+ memberchk(Q, Vus) ), Qs0),
    sort(Qs0, Qs), append(Vus, Qs, Vus1), append(Reste, Qs, Reste1),
    fermeture_des_appels(Termes, Defs, Reste1, Vus1, Ens).
% atteint(+Termes, +Depart, +Cible) : Cible est atteignable depuis Depart (Cible \== Depart : un appel récursif ne compte pas)
atteint(Termes, Depart, Cible) :- Cible \== Depart, atteignables(Termes, Depart, Ens), memberchk(Cible, Ens).

% le terme est-il une variable partagée : apparaît au moins deux fois dans la clause
variable_partagee(V, Clause) :- var(V), aggregate_all(count, ( sub_term(S, Clause), S == V ), N), N >= 2.

:- begin_tests(r4bis_statique).

% Mutations tuées : croiser.pl ou mesurer_moteur.pl revenu à codage:statut/10 (D1) ; statut_plafonne sans les raisons de la compilation ([]).
test(croiser_et_mesurer_n_appellent_plus_statut_10, [forall(member(F, ['outils/croise/croiser.pl', 'outils/bancs/mesurer_moteur.pl']))]) :-
    % TEST STATIQUE. R4 bis : « tout outil qui calcule un statut de code à partir d'une compilation applique le même plafond, par le même prédicat »
    termes_du_source(F, Ts),
    assertion(\+ ( member(T, Ts), appelle(statut/10, T) )).
test(croiser_et_mesurer_appellent_statut_plafonne_11, [forall(member(F, ['outils/croise/croiser.pl', 'outils/bancs/mesurer_moteur.pl']))]) :-
    % TEST STATIQUE. Le prédicat est codage:statut_plafonne/11 (qualifié : ces outils ne l'importent pas)
    termes_du_source(F, Ts),
    assertion(( member(T, Ts), sub_term(S, T), nonvar(S), S = (codage:Appel), compound(Appel),
                compound_name_arity(Appel, statut_plafonne, 11) )).
test(les_raisons_passees_sont_celles_de_la_compilation, [forall(member(F, ['outils/croise/croiser.pl', 'outils/bancs/mesurer_moteur.pl']))]) :-
    % TEST STATIQUE. Le 9e argument (les raisons) n'est ni anonyme ni la liste vide en dur : c'est une variable que la clause lit ailleurs
    % (mesurer_moteur : le champ de la compilation passé à evaluer/11 ; croiser : le champ « raisons » de COMPILEES.json). Une variable
    % partagée n'est pas une preuve que ce sont les bonnes raisons : le test tue le contournement le plus simple (raisons absentes ou vides).
    termes_du_source(F, Ts),
    forall(( member(T, Ts), T = (_ :- _), sub_term(S, T), nonvar(S), S = (codage:Appel), compound(Appel),
             compound_name_arity(Appel, statut_plafonne, 11), arg(9, Appel, Rs) ),
           assertion(( variable_partagee(Rs, T) ))).
test(aucun_autre_outil_n_appelle_codage_statut_10) :-
    % TEST STATIQUE, sur le texte des fichiers .pl de outils/ et de oedipamaas/ : « codage:statut( » n'y apparaît qu'en commentaire (le motif de
    % l'appel est exclu des lignes de commentaire). R4 bis : « tout outil ». Le code de codage.pl lui-même (la définition) est exclu.
    racine_du_depot(R),
    findall(Abs, ( member(D, [outils, oedipamaas]), directory_file_path(R, D, DA), directory_member(DA, Abs, [recursive(true), extensions([pl])]) ),
            Fs),
    assertion(Fs \== []),
    findall(Abs-N, ( member(Abs, Fs), \+ sub_atom(Abs, _, _, 0, 'socle/codage.pl'),
                     read_file_to_string(Abs, Str, []), split_string(Str, "\n", "", Lignes), nth1(N, Lignes, Ligne),
                     sub_string(Ligne, _, _, _, "codage:statut("),
                     \+ ( split_string(Ligne, "", " \t", [L1]), sub_string(L1, 0, 1, _, "%") ) ),
            Appels),
    assertion(Appels == []).

:- end_tests(r4bis_statique).

% ================================================================================================================================
% R1, R6 au compilateur : decision_de_statut/3 et statut_apres_corrections/4 (purs)
%   Mutations tuées : la décision de statut qui n'excepte plus la note renforcee (la ligne renforcée devient partielle : m3 revenu à
%   analyse_corrigee:note) ; qui range une raison bloquante parmi les notes ; qui perd l'ordre (mal formée, puis non prise en charge, puis note) ;
%   statut_apres_corrections qui perd les notes (R6), qui ne rend pas partielle une correction, qui garde les notes avec C7.
% ================================================================================================================================

% Ef : les erreurs de bonne formation (requetes:bien_formee/2) ; [] : la requête est bien formée
:- begin_tests(r1_decision).

test(la_note_renforcee_seule_ne_rend_pas_partielle) :-
    requetes_iconclass:decision_de_statut([], [renforcee(r_essai)], D), assertion(D == corriger).
test(les_notes_seules_laissent_a_corriger, [forall(member(Rs, [[], [lemme_corrige(a, b, c)], [gerondif_non_reecrit(patient_possible)],
                                                                 [renforcee(r_essai), lemme_corrige(a, b, c)],
                                                                 [lemme_corrige(a, b, c), renforcee(r_essai), renforcee(autre)]]))]) :-
    requetes_iconclass:decision_de_statut([], Rs, D), assertion(D == corriger).
test(la_note_renforcee_ne_masque_pas_une_raison_bloquante, [forall(( bloquante_ecrite(B), member(Rs, [[renforcee(r_essai), B], [B, renforcee(r_essai)]]) ))]) :-
    requetes_iconclass:decision_de_statut([], Rs, D), assertion(D == partielle).
test(une_raison_bloquante_seule_est_partielle, [forall(bloquante_ecrite(B))]) :-
    requetes_iconclass:decision_de_statut([], [B], D), assertion(D == partielle).
test(construction_negative_ou_modale_est_non_prise_en_charge, [forall(( exclue_ecrite(X), member(Rs, [[X], [renforcee(r_essai), X], [X, renforcee(r_essai)]]) ))]) :-
    requetes_iconclass:decision_de_statut([], Rs, D), assertion(D == non_prise_en_charge).
test(une_requete_mal_formee_est_invalide_quelles_que_soient_les_raisons, [forall(member(Rs, [[], [renforcee(r_essai)], [personne_heritee_non_liee],
                                                                                              [construction_modale(possible)]]))]) :-
    % comportement de HEAD (R6 : « ne change pas ») : la bonne formation passe avant tout
    requetes_iconclass:decision_de_statut([forme(x)], Rs, D), assertion(D == invalide).
test(renforcee_d_une_autre_forme_n_est_pas_une_note, [forall(member(R, [renforcee, renforcee(a, b)]))]) :-    % R1 : la note est renforcee/1
    requetes_iconclass:decision_de_statut([], [R], D), assertion(D == partielle).

% statut_apres_corrections(+Nouvelles, +Raisons, -Statut, -RaisonsFinales) : les corrections C6, C7, C10, C11 (« nouvelle(_) ») passées sur une
% compilation « compilee » jusqu'ici. R6 : une ligne renforcée que les corrections attrapent devient partielle et GARDE sa note, ou non prise
% en charge (C7, sans ses notes) ; sans correction, elle reste compilee avec sa note.
test(sans_correction_la_ligne_renforcee_reste_compilee_avec_sa_note) :-
    requetes_iconclass:statut_apres_corrections([], [renforcee(r_essai)], S, Rs), assertion(S == compilee), assertion(Rs == [renforcee(r_essai)]).
test(une_correction_rend_partielle_et_garde_la_note) :-
    requetes_iconclass:statut_apres_corrections([nouvelle(pluriel_en_collectif)], [renforcee(r_essai), lemme_corrige(a, b, c)], S, Rs),
    assertion(S == partielle), assertion(Rs == [renforcee(r_essai), lemme_corrige(a, b, c), pluriel_en_collectif]).
test(les_corrections_s_ajoutent_apres_les_raisons_triees_sans_doublon) :-
    % comportement de HEAD (R6 : les corrections conservatrices s'appliquent comme avant) : sort/2 des nouvelles, ajoutées en fin
    requetes_iconclass:statut_apres_corrections([nouvelle(z_c), nouvelle(a_c), nouvelle(z_c)], [renforcee(r_essai)], S, Rs),
    assertion(S == partielle), assertion(Rs == [renforcee(r_essai), a_c, z_c]).
test(c7_donne_non_prise_en_charge_sans_les_notes) :-
    requetes_iconclass:statut_apres_corrections([nouvelle(reference_textuelle)], [renforcee(r_essai), lemme_corrige(a, b, c)], S, Rs),
    assertion(S == non_prise_en_charge), assertion(Rs == [reference_textuelle]).
test(c7_l_emporte_sur_les_autres_corrections) :-
    requetes_iconclass:statut_apres_corrections([nouvelle(z_c), nouvelle(reference_textuelle)], [renforcee(r_essai)], S, Rs),
    assertion(S == non_prise_en_charge), assertion(Rs == [reference_textuelle]).
test(sans_correction_ni_note_les_raisons_sont_gardees) :-
    requetes_iconclass:statut_apres_corrections([], [lemme_corrige(a, b, c)], S, Rs), assertion(S == compilee), assertion(Rs == [lemme_corrige(a, b, c)]).

:- end_tests(r1_decision).

% --- R1, R6 : propriété générale (graine) : decision_de_statut et statut_apres_corrections sur des raisons tirées -----------------

attendu_decision(Ef, Rs, D) :-
    (   Ef \== [] -> D = invalide
    ;   member(R, Rs), memberchk(R, [construction_negative(_), construction_modale(_)]) -> D = non_prise_en_charge
    ;   forall(member(R, Rs), note_ecrite(R)) -> D = corriger
    ;   D = partielle
    ).
tirer_raisons(Rs) :-
    findall(R, ( ( note_ecrite(R) ; bloquante_ecrite(R) ; exclue_ecrite(R) ), maybe(0.25) ), Rs0), random_permutation(Rs0, Rs).
tirer_nouvelles(Nv) :-
    findall(nouvelle(N), ( member(N, [a_c, b_c, reference_textuelle, z_c]), maybe(0.3) ), Nv0), random_permutation(Nv0, Nv1),
    ( maybe(0.3) -> append(Nv1, Nv1, Nv) ; Nv = Nv1 ).
attendu_apres_corrections(Nv, Rs0, S, Rs) :-
    (   memberchk(nouvelle(reference_textuelle), Nv) -> S = non_prise_en_charge, Rs = [reference_textuelle]
    ;   Nv == [] -> S = compilee, Rs = Rs0
    ;   S = partielle, findall(N, member(nouvelle(N), Nv), Ns0), sort(Ns0, Ns), append(Rs0, Ns, Rs)
    ).

:- begin_tests(r1_decision_propriete).

test(la_decision_sur_des_raisons_tirees) :-
    graine_annoncee(Graine), set_random(seed(Graine)),
    findall(Ef-Rs, ( between(1, 300, _), tirer_raisons(Rs), ( maybe(0.1) -> Ef = [forme(x)] ; Ef = [] ) ), Cas),
    forall(member(Ef-Rs, Cas),
           (   attendu_decision(Ef, Rs, Att), requetes_iconclass:decision_de_statut(Ef, Rs, Obtenu),
               (   Obtenu == Att -> true
               ;   format(user_error, "r1_decision_propriete : graine ~w, ~q ~q : attendu ~w, obtenu ~w~n", [Graine, Ef, Rs, Att, Obtenu]), fail
               ) )),
    forall(member(D, [invalide, non_prise_en_charge, corriger, partielle]),
           assertion(( member(Ef1-Rs1, Cas), attendu_decision(Ef1, Rs1, D) ))).
test(les_corrections_sur_des_nouvelles_tirees) :-
    graine_annoncee(Graine), set_random(seed(Graine)),
    findall(Nv-Rs, ( between(1, 300, _), tirer_nouvelles(Nv), tirer_raisons(Rs) ), Cas),
    forall(member(Nv-Rs, Cas),
           (   attendu_apres_corrections(Nv, Rs, AS, ARs), requetes_iconclass:statut_apres_corrections(Nv, Rs, S, Rs1),
               (   S == AS, Rs1 == ARs -> true
               ;   format(user_error, "r1_decision_propriete : graine ~w, ~q ~q : attendu ~w ~q, obtenu ~w ~q~n", [Graine, Nv, Rs, AS, ARs, S, Rs1]), fail
               ) )),
    forall(member(D, [compilee, partielle, non_prise_en_charge]),
           assertion(( member(Nv1-Rs1, Cas), attendu_apres_corrections(Nv1, Rs1, D, _) ))).

:- end_tests(r1_decision_propriete).

% ================================================================================================================================
% R3 : compiler/3 appelle le contrôle des raisons. Comportemental (compiler_brute/3 enveloppé : les raisons sont imposées, sans base) puis statique.
%   Mutations tuées : m1 (compiler/3 sans controler_raisons) ; un contrôle limité à la compilee ; une exception avalée (échec ou succès muets).
% ================================================================================================================================

% avec_compiler_brute(+Statut, +Raisons, :But) : requetes_iconclass:compiler_brute/3 rend, pour toute notation, une compilation de ce statut avec ces raisons
:- meta_predicate avec_compiler_brute(+, +, 0), avec_scene(+, +, 0).
avec_compiler_brute(Statut, Raisons, But) :-
    setup_call_cleanup(
        wrap_predicate(requetes_iconclass:compiler_brute(N, L, C), essai_f28, _,
                       C = compilation(N, L, classe, aucune, aucune, Statut, Raisons, f)),
        call(But),
        unwrap_predicate(requetes_iconclass:compiler_brute/3, essai_f28)).

est_hors_registre(R, error(renforcement(regle_hors_registre(R)), _)).

:- begin_tests(r3_compiler).

test(raison_hors_registre_leve_une_exception_nommee, [forall(( member(St, [compilee, partielle, non_prise_en_charge, invalide]),
                                                                member(R, [absente_f28, r_essai]) ))]) :-
    % registre vide : toute note est hors registre ; R3 : « une erreur du compilateur, une exception nommée » ; pas selon le statut
    avec_compiler_brute(St, [renforcee(R)], verdict(requetes_iconclass:compiler('X', en, _), V)),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(R, E)).
test(la_note_hors_registre_parmi_d_autres_raisons_leve, [forall(member(Rs, [[lemme_corrige(a, b, c), renforcee(absente_f28)],
                                                                             [renforcee(absente_f28), personne_heritee_non_liee],
                                                                             [personne_heritee_non_liee, renforcee(absente_f28)]]))]) :-
    avec_compiler_brute(partielle, Rs, verdict(requetes_iconclass:compiler('X', en, _), V)),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(absente_f28, E)).
test(la_note_inscrite_passe_et_la_compilation_est_rendue_telle_quelle) :-
    regle_ok(R),
    avec_registre([R], avec_compiler_brute(compilee, [renforcee(r_essai)], requetes_iconclass:compiler('X', en, C))),
    assertion(C = compilation('X', en, _, _, _, compilee, [renforcee(r_essai)], _)).
test(une_note_inscrite_et_une_hors_registre_leve) :-
    regle_ok(R),
    avec_registre([R], avec_compiler_brute(compilee, [renforcee(r_essai), renforcee(absente_f28)],
                                            verdict(requetes_iconclass:compiler('X', en, _), V))),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(absente_f28, E)).
test(sans_note_renforcee_rien_n_est_leve, [forall(member(Rs, [[], [lemme_corrige(a, b, c)], [personne_heritee_non_liee],
                                                                [construction_modale(possible)], ["renforcee(x)"]]))]) :-
    % R6/limite : le contrôle ne regarde que la note renforcee/1 en terme (une chaîne n'est pas une raison de l'index)
    avec_compiler_brute(partielle, Rs, requetes_iconclass:compiler('X', en, C)), assertion(C = compilation('X', en, _, _, _, partielle, Rs, _)).
test(l_exception_n_est_pas_un_repli_silencieux) :-
    % R3 : « elle ne devient ni compilee ni partielle en silence » : ni succès, ni échec
    avec_compiler_brute(compilee, [renforcee(absente_f28)], verdict(requetes_iconclass:compiler('X', en, _), V)),
    assertion(V \== ok), assertion(V \== echec).

:- end_tests(r3_compiler).

:- begin_tests(r3_compiler_statique).

test(compiler_3_appelle_controler_raisons) :-
    % TEST STATIQUE. Mutation tuée : m1 (compiler/3 sans controler_raisons). L'appel est dans compiler/3 (hors du catch de compiler_brute)
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts), clauses_de(Ts, compiler/3, [(_ :- Corps)]),
    assertion(contient((renforcement:controler_raisons(_)), Corps)).
test(compiler_brute_emploie_la_decision_et_les_corrections_de_statut) :-
    % TEST STATIQUE. compiler_brute/3 passe par decision_de_statut/3 (R1 : la note renforcee ne rend pas partielle) et statut_apres_corrections/4.
    % fusion lot 1 : compiler_brute/3 délègue à compiler_brute/4, qui appelle compiler_brute_/4 (le corps) ; le test suit donc les appels internes au
    % fichier depuis compiler_brute/3 (fermeture) et exige que les deux prédicats de décision y soient atteignables. Un appel retiré du corps le fait échouer.
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts), clauses_de(Ts, compiler_brute/3, Cs),
    assertion(Cs = [_|_]),
    assertion(atteint(Ts, compiler_brute/3, decision_de_statut/3)),
    assertion(atteint(Ts, compiler_brute/3, statut_apres_corrections/4)).
test(la_fermeture_suit_la_delegation_de_compiler_brute) :-
    % fusion lot 1 : garde du test précédent (la fermeture est bien celle qu'on croit : elle traverse compiler_brute/4 puis compiler_brute_/4)
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts),
    assertion(atteint(Ts, compiler_brute/3, compiler_brute/4)),
    assertion(atteint(Ts, compiler_brute/4, compiler_brute_/4)),
    assertion(atteint(Ts, compiler_brute_/4, decision_de_statut/3)),
    % négatif : la décision n'appelle pas la compilation (aucune fermeture parasite par excès vers l'amont)
    assertion(\+ atteint(Ts, decision_de_statut/3, compiler_brute_/4)),
    assertion(\+ atteint(Ts, statut_apres_corrections/4, decision_de_statut/3)).
test(decision_de_statut_emploie_note_de_compilation) :-
    % TEST STATIQUE. Mutation tuée : m3 revenu à analyse_corrigee:note dans la décision (la note renforcee rendrait partielle) : en plus du test
    % comportemental de r1_decision
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts), clauses_de(Ts, decision_de_statut/3, [(_ :- Corps)]),
    assertion(contient((renforcement:note_de_compilation), Corps)),
    assertion(\+ contient((analyse_corrigee:note), Corps)).

:- end_tests(r3_compiler_statique).

% fusion lot 1 : R3 sur le chemin de compiler_sans_garde_l11s/3 (interne, non exporté ; appelé par fidelite:lever_verbes_seuls/3). Il passe par
% compiler_brute/4 (Levees = [l11s]) puis necessaire_separee:affiner_compilation/2 puis renforcement:controler_raisons/1. Comportemental : compiler_brute/4 est
% enveloppé (wrap_predicate/4, sans base) pour imposer le statut et les raisons ET exiger Levees = [l11s] (sinon le chemin n'est pas celui de L11s : échec).
% R1 sur ce chemin : la décision de statut est dans le corps de compiler_brute/4 (enveloppé ici) ; elle est testée en pur (r1_decision) et, ci-dessous,
% par la fermeture des appels depuis compiler_sans_garde_l11s/3. Le test comportemental d'une note inscrite montre que ce chemin garde la note et
% ne rend pas le statut partiel après le corps (affiner_compilation, contrôle).
%   Mutations tuées : compiler_sans_garde_l11s/3 sans controler_raisons ; un contrôle sur les raisons de C0 (avant affiner_compilation) au lieu de celles de la
%   compilation rendue ; une exception avalée ; un chemin L11s qui n'appelle plus compiler_brute/4 avec [l11s].
:- meta_predicate avec_compiler_brute4(+, +, +, 0).
avec_compiler_brute4(Levees, Statut, Raisons, But) :-
    setup_call_cleanup(
        wrap_predicate(requetes_iconclass:compiler_brute(N, L, Lev, C), essai_f28_l11s, _,
                       ( Lev == Levees, C = compilation(N, L, classe, aucune, aucune, Statut, Raisons, f) )),
        call(But),
        unwrap_predicate(requetes_iconclass:compiler_brute/4, essai_f28_l11s)).

:- begin_tests(r3_l11s).

test(le_cadre_enveloppe_impose_la_garde_levee_l11s) :-
    % témoin du cadre : compiler_sans_garde_l11s/3 appelle bien compiler_brute/4 avec [l11s] ; compiler/3, avec []
    regle_ok(R),
    avec_registre([R], avec_compiler_brute4([l11s], compilee, [renforcee(r_essai)],
                                            verdict(requetes_iconclass:compiler_sans_garde_l11s('X', en, _), V1))),
    assertion(V1 == ok),
    avec_registre([R], avec_compiler_brute4([l11s], compilee, [renforcee(r_essai)], verdict(requetes_iconclass:compiler('X', en, _), V2))),
    assertion(V2 == echec).
test(raison_hors_registre_leve_une_exception_nommee, [forall(( member(St, [compilee, partielle, non_prise_en_charge, invalide]),
                                                                member(R, [absente_f28, r_essai]) ))]) :-
    % registre vide : toute note est hors registre ; R3 : une exception nommée, quel que soit le statut, sur le chemin L11s aussi
    avec_compiler_brute4([l11s], St, [renforcee(R)], verdict(requetes_iconclass:compiler_sans_garde_l11s('X', en, _), V)),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(R, E)).
test(la_note_hors_registre_parmi_d_autres_raisons_leve, [forall(member(Rs, [[lemme_corrige(a, b, c), renforcee(absente_f28)],
                                                                             [renforcee(absente_f28), personne_heritee_non_liee],
                                                                             [personne_heritee_non_liee, renforcee(absente_f28)]]))]) :-
    avec_compiler_brute4([l11s], partielle, Rs, verdict(requetes_iconclass:compiler_sans_garde_l11s('X', en, _), V)),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(absente_f28, E)).
test(une_note_inscrite_et_une_hors_registre_leve) :-
    regle_ok(R),
    avec_registre([R], avec_compiler_brute4([l11s], compilee, [renforcee(r_essai), renforcee(absente_f28)],
                                            verdict(requetes_iconclass:compiler_sans_garde_l11s('X', en, _), V))),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(absente_f28, E)).
test(l_exception_n_est_pas_un_repli_silencieux) :-
    % R3 : ni succès ni échec
    avec_compiler_brute4([l11s], compilee, [renforcee(absente_f28)], verdict(requetes_iconclass:compiler_sans_garde_l11s('X', en, _), V)),
    assertion(V \== ok), assertion(V \== echec).
test(la_note_inscrite_est_gardee_et_le_statut_n_est_pas_rendu_partiel) :-
    % R1, R3 : la note d'une règle inscrite passe le contrôle ; la compilation est rendue compilee, avec sa note
    regle_ok(R),
    avec_registre([R], avec_compiler_brute4([l11s], compilee, [renforcee(r_essai)],
                                            requetes_iconclass:compiler_sans_garde_l11s('X', en, C))),
    assertion(C = compilation('X', en, _, _, _, compilee, [renforcee(r_essai)], _)).
test(la_note_inscrite_ne_masque_pas_le_statut_partiel_impose) :-
    % négatif : le chemin ne change pas un statut partiel imposé par ailleurs (la note inscrite est gardée, le statut reste partielle)
    regle_ok(R),
    avec_registre([R], avec_compiler_brute4([l11s], partielle, [renforcee(r_essai), personne_heritee_non_liee],
                                            requetes_iconclass:compiler_sans_garde_l11s('X', en, C))),
    assertion(C = compilation('X', en, _, _, _, partielle, [renforcee(r_essai), personne_heritee_non_liee], _)).
test(sans_note_renforcee_rien_n_est_leve, [forall(member(Rs, [[], [lemme_corrige(a, b, c)], [personne_heritee_non_liee],
                                                                [construction_modale(possible)], ["renforcee(x)"]]))]) :-
    avec_compiler_brute4([l11s], partielle, Rs, requetes_iconclass:compiler_sans_garde_l11s('X', en, C)),
    assertion(C = compilation('X', en, _, _, _, partielle, Rs, _)).

:- end_tests(r3_l11s).

:- begin_tests(r3_l11s_statique).

test(compiler_sans_garde_l11s_appelle_controler_raisons) :-
    % TEST STATIQUE. Mutation tuée : le chemin L11s sans controler_raisons (R3 : « vaut aussi pour ce chemin »). Appel dans le corps même de compiler_sans_garde_l11s/3
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts), clauses_de(Ts, compiler_sans_garde_l11s/3, [(_ :- Corps)]),
    assertion(contient((renforcement:controler_raisons(_)), Corps)).
test(le_controle_porte_sur_les_raisons_de_la_compilation_finale) :-
    % TEST STATIQUE. La variable des raisons contrôlées est celle de la compilation rendue (pas celle de C0, d'avant affiner_compilation)
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts), clauses_de(Ts, compiler_sans_garde_l11s/3, [(compiler_sans_garde_l11s(_, _, Sortie) :- Corps)]),
    assertion(( sub_term(S, Corps), nonvar(S), S = (Lg = compilation(_, _, _, _, _, _, Rs, _)), Lg == Sortie,
                sub_term(Ctl, Corps), nonvar(Ctl), Ctl = renforcement:controler_raisons(Rs2), Rs2 == Rs )).
test(compiler_sans_garde_l11s_atteint_les_gardes_de_l_etat_par_compiler_brute_4) :-
    % TEST STATIQUE. Le chemin L11s passe par compiler_brute/4 (donc la décision de statut et les corrections) et par affiner_compilation/2
    termes_du_source('oedipamaas/socle/requetes_iconclass.pl', Ts),
    assertion(atteint(Ts, compiler_sans_garde_l11s/3, compiler_brute/4)),
    assertion(atteint(Ts, compiler_sans_garde_l11s/3, decision_de_statut/3)),
    assertion(atteint(Ts, compiler_sans_garde_l11s/3, statut_apres_corrections/4)),
    clauses_de(Ts, compiler_sans_garde_l11s/3, [(_ :- Corps)]),
    assertion(contient((necessaire_separee:affiner_compilation(_, _)), Corps)),
    assertion(contient((compiler_brute(_, _, [l11s], _)), Corps)).

:- end_tests(r3_l11s_statique).

% ================================================================================================================================
% R3, R1 : adaptateur_scene:compiler_definition/4. Les appuis du prétraitement et scene_/7 sont enveloppés (sans base) ; compiler_scene/6, qui
% décide du statut (note_de_compilation), et le contrôle des raisons sont ceux du code.
%   Mutations tuées : m2 (adaptateur_scene sans controler_raisons) ; le statut de scène qui range renforcee(_) parmi les raisons bloquantes
%   (retour à analyse_corrigee:note) ; une raison bloquante rangée parmi les notes.
% ================================================================================================================================

avec_scene(Raisons, Fs, But) :-
    setup_call_cleanup(
        (   wrap_predicate(adaptateur_scene:pretraiter_definition(T, Net, Ms, Au), essai_f28, _, ( Net = T, Ms = [], Au = [] )),
            wrap_predicate(adaptateur_scene:chemin_reel(_, _, Tp), essai_f28, _, Tp = scene),
            wrap_predicate(adaptateur_scene:scene_(_, _, _, F, Fn, Rs, Fs1), essai_f28, _,
                           ( F = type(v(x), lion), Fn = type(v(x), lion), Rs = Raisons, Fs1 = Fs )) ),
        call(But),
        (   unwrap_predicate(adaptateur_scene:scene_/7, essai_f28),
            unwrap_predicate(adaptateur_scene:chemin_reel/3, essai_f28),
            unwrap_predicate(adaptateur_scene:pretraiter_definition/4, essai_f28) )).

% scene_verdict(+Raisons, -Verdict) : Verdict = compilation(Statut, Raisons) | exception(E) | echec
scene_verdict(Raisons, V) :-
    avec_scene(Raisons, [],
               verdict(adaptateur_scene:compiler_definition(sc, texte, [], adaptation(compilation(_, _, _, _, _, St, Rs, _), _, _, _)), V0)),
    (   V0 == ok -> V = compilation(St, Rs) ; V = V0 ).

:- begin_tests(r3_scene).

test(le_cadre_enveloppe_donne_une_compilation_sans_raison_particuliere) :-
    % témoin du cadre : sans raison, la scène est compilee (statut « compilee sans raison » : adaptateur_scene.pl, 5.) avec les raisons imposées
    scene_verdict([], V), assertion(V == compilation(compilee, [])).
test(raison_hors_registre_leve_une_exception_nommee, [forall(member(R, [absente_f28, r_essai]))]) :-
    scene_verdict([renforcee(R)], V), assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(R, E)).
test(la_note_hors_registre_parmi_d_autres_raisons_leve) :-
    scene_verdict([lemme_corrige(a, b, c), personne_heritee_non_liee, renforcee(absente_f28)], V),
    assertion(V = exception(_)), V = exception(E), assertion(est_hors_registre(absente_f28, E)).
test(la_note_inscrite_est_une_note_du_statut_de_scene) :-
    % R1 : la note ne rend pas la compilation partielle (ici : compilee, comme compiler/3)
    regle_ok(R), avec_registre([R], scene_verdict([renforcee(r_essai)], V)),
    assertion(V == compilation(compilee, [renforcee(r_essai)])).
test(la_note_ne_masque_pas_une_raison_bloquante, [forall(member(B, [personne_heritee_non_liee, non_couvert(mot), difference_non_lue]))]) :-
    regle_ok(R), avec_registre([R], scene_verdict([renforcee(r_essai), B], V)),
    assertion(V == compilation(partielle, [renforcee(r_essai), B])).
test(les_notes_existantes_restent_des_notes, [forall(member(N, [lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible)]))]) :-
    scene_verdict([N], V), assertion(V == compilation(compilee, [N])).
test(une_raison_bloquante_seule_rend_partielle, [forall(bloquante_ecrite(B))]) :-
    scene_verdict([B], V), assertion(V == compilation(partielle, [B])).
test(construction_modale_ou_negative_est_non_prise_en_charge, [forall(exclue_ecrite(X))]) :-
    scene_verdict([X], V), assertion(V == compilation(non_prise_en_charge, [X])).
test(la_scene_appelle_note_de_compilation_et_controler_raisons) :-
    % TEST STATIQUE. Mutations tuées : m2 et le retour à analyse_corrigee:note dans le statut de scène (en plus des tests comportementaux)
    termes_du_source('outils/bancs/adaptateur_scene.pl', Ts),
    clauses_de(Ts, compiler_definition/4, [(_ :- Corps)]),
    assertion(contient((renforcement:controler_raisons(_)), Corps)),
    clauses_de(Ts, compiler_scene/6, [(_ :- Corps2)]),
    assertion(contient((renforcement:note_de_compilation), Corps2)),
    assertion(\+ contient((analyse_corrigee:note), Corps2)).

:- end_tests(r3_scene).

% ================================================================================================================================
% R3 bis : le contrôle du registre refuse une preuve absolue ou à segment « .. »
%   Mutations tuées : le contrôle sans le refus (D5 : /etc/hostname, ../../../../etc/hostname acceptés) ; seulement le chemin absolu, ou seulement
%   « .. » en tête ; le refus d'un nom voisin (« a..b », « ..x ») ; une preuve relative bien formée refusée à tort.
% ================================================================================================================================

controle_du_registre(Faits, V) :- avec_registre(Faits, verdict(renforcement:controler_registre, V)).
une_regle(Preuve, regle_de_renforcement(r_hors_f28, Preuve, 'docs/BILAN_NOYAU_0_4.md')).

:- begin_tests(r3bis_registre).

test(le_temoin_une_preuve_relative_existante_est_acceptee) :-
    regle_ok(R), controle_du_registre([R], V), assertion(V == ok).
test(une_preuve_absolue_est_refusee_meme_dans_le_depot) :-
    % R3 bis : « un chemin absolu … est refusé » : même si le fichier existe, et même sous la racine du dépôt
    fichier_du_depot('docs/RENFORCEMENT_SUFFISANTE.md', Abs), assertion(exists_file(Abs)),
    une_regle(Abs, R), controle_du_registre([R], V),
    assertion(V = exception(_)), V = exception(E), assertion(E = error(renforcement(preuve_hors_depot(r_hors_f28, Abs)), _)).
test(une_preuve_absolue_hors_du_depot_est_refusee, [forall(member(P, ['/etc/hostname', '/etc/passwd', '/', '/nulle/part.md']))]) :-
    une_regle(P, R), controle_du_registre([R], V),
    assertion(V = exception(_)), V = exception(E), assertion(E = error(renforcement(preuve_hors_depot(r_hors_f28, P)), _)).
test(une_preuve_a_segment_point_point_est_refusee,
     [forall(member(P, ['../oedipamaas/docs/RENFORCEMENT_SUFFISANTE.md', 'docs/../docs/RENFORCEMENT_SUFFISANTE.md',
                        '../../../../etc/hostname', '..', 'docs/..', 'docs/../../x.md', 'docs/../RENFORCEMENT_SUFFISANTE.md']))]) :-
    % R3 bis : « un segment .. est refusé » : en tête, au milieu ou en fin, même quand le chemin résolu reste dans le dépôt
    une_regle(P, R), controle_du_registre([R], V),
    assertion(V = exception(_)), V = exception(E), assertion(E = error(renforcement(preuve_hors_depot(r_hors_f28, P)), _)).
test(un_nom_voisin_de_point_point_n_est_pas_un_segment_point_point, [forall(member(P, ['docs/a..b.md', 'docs/..x.md', 'docs/x...md', 'docs/...']))]) :-
    % limite : seul le segment « .. » entier sort du dépôt ; ces chemins sont relatifs sous la racine : le refus est « preuve absente » (fichier inexistant)
    une_regle(P, R), controle_du_registre([R], V),
    assertion(V = exception(_)), V = exception(E), assertion(E = error(renforcement(preuve_absente(r_hors_f28, P)), _)).
test(la_deuxieme_regle_est_aussi_controlee) :-
    regle_ok(R1), une_regle('/etc/hostname', R2), controle_du_registre([R1, R2], V),
    assertion(V = exception(_)), V = exception(E), assertion(E = error(renforcement(preuve_hors_depot(r_hors_f28, '/etc/hostname')), _)).
test(la_premiere_regle_est_aussi_controlee) :-
    regle_ok(R1), une_regle('docs/../docs/RENFORCEMENT_SUFFISANTE.md', R2), controle_du_registre([R2, R1], V),
    assertion(V = exception(_)).
test(le_registre_reel_reste_accepte) :- controle_du_registre_reel(V), assertion(V == ok).

controle_du_registre_reel(V) :- verdict(renforcement:controler_registre, V).

:- end_tests(r3bis_registre).

% ================================================================================================================================
% R3 bis : relancer_si_hors_registre/1 ; compiler_un/2 de compiler_tout.pl ; main/0 de compiler_tout.pl
%   Mutations tuées : relancer_si_hors_registre qui ne relance pas, ou relance tout ; compiler_tout.pl sans l'appel de relancer_si_hors_registre
%   (l'exception hors registre devient une ligne « invalide » : D4 ; test sur l'extrait de compiler_un/2) ; m8 (sans l'affichage R7) ; m9 (sans
%   controler_registre ; test de processus).
% ================================================================================================================================

:- begin_tests(r3bis_relance).

test(l_erreur_hors_registre_est_relancee, [forall(member(E, [error(renforcement(regle_hors_registre(r_x)), context(c, _)),
                                                              error(renforcement(regle_hors_registre(f(y))), _),
                                                              error(renforcement(regle_hors_registre(_)), foo)]))]) :-
    catch(renforcement:relancer_si_hors_registre(E), E2, true), assertion(nonvar(E2)), assertion(E2 =@= E).
test(les_autres_erreurs_passent, [forall(member(E, [error(type_error(list, foo), _), error(renforcement(preuve_absente(r, p)), _),
                                                     error(renforcement(revue_vide(r)), _), error(renforcement(preuve_hors_depot(r, '/x')), _),
                                                     error(renforcement(regle_en_double(r)), _), error(existence_error(file, f), _),
                                                     error(instantiation_error, _), erreur_quelconque, time_limit_exceeded]))]) :-
    % R3 bis : seule l'erreur hors registre arrête le lot ; les autres gardent leur traitement (la ligne « invalide »)
    renforcement:relancer_si_hors_registre(E).
test(le_motif_de_l_exception_doit_etre_exact, [forall(member(E, [error(regle_hors_registre(r_x), _), regle_hors_registre(r_x),
                                                                  error(renforcement(regle_hors_registre), _)]))]) :-
    % limite : un terme voisin n'est pas l'erreur nommée
    renforcement:relancer_si_hors_registre(E).

:- end_tests(r3bis_relance).

% compiler_un/2, lu dans le source de compiler_tout.pl et installé dans un module d'essai (le fichier ne se charge pas : il lance main).
% Le module d'essai appelle requetes_iconclass:compiler/3 et renforcement:relancer_si_hors_registre/1 tels qu'écrits dans le source.
installer_compiler_un :-
    termes_du_source('outils/requetes/compiler_tout.pl', Ts), clauses_de(Ts, compiler_un/2, Cs),
    assertion(Cs = [_|_]),
    retractall(ct_essai:compiler_un(_, _)),
    forall(member((H :- B), Cs), assertz(ct_essai:(H :- B))).
% requetes_iconclass:compiler/3 enveloppé : lève E (ou réussit avec une compilation)
:- meta_predicate avec_compiler_qui(+, 0).
avec_compiler_qui(Comportement, But) :-
    setup_call_cleanup(
        wrap_predicate(requetes_iconclass:compiler(_, _, C), essai_f28_ct, _,
                       (   Comportement = leve(E) -> throw(E) ; Comportement = rend(Cx) -> C = Cx ; Comportement == echoue -> fail )),
        call(But),
        unwrap_predicate(requetes_iconclass:compiler/3, essai_f28_ct)).

:- begin_tests(r3bis_compiler_un).

test(l_erreur_hors_registre_arrete_le_lot_elle_ne_devient_pas_une_ligne_invalide) :-
    installer_compiler_un,
    E = error(renforcement(regle_hors_registre(absente_f28)), context(renforcement:controler_raisons/1, _)),
    avec_compiler_qui(leve(E), verdict(ct_essai:compiler_un('N'-en, _), V)),
    assertion(V = exception(_)), V = exception(E2), assertion(E2 =@= E).
test(les_autres_exceptions_deviennent_une_ligne_invalide, [forall(member(E, [error(type_error(list, foo), _), erreur_quelconque,
                                                                              error(renforcement(preuve_absente(r, p)), _)]))]) :-
    % comportement de HEAD, inchangé hors R3 bis : la ligne est invalide avec la raison exception(E)
    installer_compiler_un,
    avec_compiler_qui(leve(E), ct_essai:compiler_un('N'-en, C)),
    assertion(C = compilation('N', en, inconnu, aucune, aucune, invalide, [exception(_)], aucune)).
test(un_echec_du_compilateur_est_une_ligne_invalide_echec) :-
    installer_compiler_un,
    avec_compiler_qui(echoue, ct_essai:compiler_un('N'-en, C)),
    assertion(C = compilation('N', en, inconnu, aucune, aucune, invalide, [echec], aucune)).
test(une_compilation_rendue_est_gardee_telle_quelle) :-
    installer_compiler_un,
    avec_compiler_qui(rend(compilation('N', en, classe, aucune, aucune, compilee, [renforcee(r_essai)], f)), ct_essai:compiler_un('N'-en, C)),
    assertion(C == compilation('N', en, classe, aucune, aucune, compilee, [renforcee(r_essai)], f)).

:- end_tests(r3bis_compiler_un).

% --- compiler_tout.pl : main/0 (TEST STATIQUE) et le contrôle du registre en processus --------------------------------------------

:- begin_tests(r3bis_compiler_tout).

test(main_appelle_controler_registre) :-
    % TEST STATIQUE. R3 : « un contrôle mécanique vérifie … » ; compiler_tout.pl le lance. Mutation tuée : m9
    termes_du_source('outils/requetes/compiler_tout.pl', Ts), clauses_de(Ts, main/0, [(_ :- Corps)]),
    assertion(contient((renforcement:controler_registre), Corps)).
test(main_calcule_et_affiche_les_comptes_de_compilee_sur_la_sortie_d_erreur) :-
    % TEST STATIQUE. R7 : « le premier outil concerné est outils/requetes/compiler_tout.pl (comptes par statut sur la sortie d'erreur) ; la part
    % renforcée nulle doit être affichée ». Mutation tuée : m8
    termes_du_source('outils/requetes/compiler_tout.pl', Ts), clauses_de(Ts, main/0, [(_ :- Corps)]),
    assertion(contient((renforcement:comptes_de_compilee(_, _)), Corps)),
    assertion(contient((renforcement:afficher_comptes_de_compilee(user_error, _)), Corps)).
test(les_comptes_affiches_sont_ceux_calcules_sur_les_compilations_ecrites_dans_l_index) :-
    % TEST STATIQUE. R7 : les comptes portent sur les compilations finales, celles que main écrit dans l'index (forall(member(C, Cs), … requete_compilee …)) ;
    % ce qui est affiché est ce qui a été calculé (la même variable)
    termes_du_source('outils/requetes/compiler_tout.pl', Ts), clauses_de(Ts, main/0, [(_ :- Corps)]),
    sub_term(S1, Corps), nonvar(S1), S1 = (renforcement:comptes_de_compilee(Cs, Comptes)), !,
    sub_term(S2, Corps), nonvar(S2), S2 = (renforcement:afficher_comptes_de_compilee(user_error, Comptes2)), !,
    assertion(Comptes == Comptes2),
    assertion(( sub_term(S3, Corps), nonvar(S3), S3 = forall(member(_, Cs3), _), Cs3 == Cs )).
test(un_registre_mal_forme_arrete_le_lot_avant_toute_charge_de_la_base) :-
    % TEST DE PROCESSUS. Un registre d'essai (preuve absente) est injecté dans un swipl qui charge compiler_tout.pl SANS lancer main (-l), puis appelle
    % main : sur une base factice (seulement defauts_ressource.pl), le lot s'arrête par l'erreur du registre, avant de lire la base (R3 : pas de
    % repli silencieux). Sans le contrôle (m9), main ne s'arrête que plus tard, à la charge de la base (source_sink iconclass.qlf).
    fichier_du_depot('outils/requetes/compiler_tout.pl', Outil),
    tmp_file(f28_base, Base), make_directory(Base),
    directory_file_path(Base, 'defauts_ressource.pl', Reg), setup_call_cleanup(open(Reg, write, S), true, close(S)),
    current_prolog_flag(executable, Swipl),
    Goal = "assertz(renforcement:regle_de_renforcement(r_f28, 'docs/PREUVE_QUI_N_EXISTE_PAS_F28.md', rev)), main",
    process_create(Swipl, ['-l', Outil, '-g', Goal, '-t', halt, '--', Base],
                   [stdout(null), stderr(pipe(Err)), process(Pid), environment(['LANG'='C.UTF-8'])]),
    read_string(Err, _, Texte), close(Err), process_wait(Pid, Statut),
    delete_directory_and_contents(Base),
    assertion(Statut \== exit(0)),
    assertion(sub_string(Texte, _, _, _, "preuve_absente(r_f28")),
    assertion(\+ sub_string(Texte, _, _, _, "iconclass.qlf")).
test(un_registre_vide_laisse_main_aller_jusqu_a_la_charge_de_la_base) :-
    % TEST DE PROCESSUS, témoin du précédent : sans règle injectée, le contrôle réussit (registre vide) et main s'arrête plus loin (base factice
    % sans iconclass.qlf) : le contrôle du registre ne bloque rien quand le registre est vide
    fichier_du_depot('outils/requetes/compiler_tout.pl', Outil),
    tmp_file(f28_base, Base), make_directory(Base),
    directory_file_path(Base, 'defauts_ressource.pl', Reg), setup_call_cleanup(open(Reg, write, S), true, close(S)),
    current_prolog_flag(executable, Swipl),
    process_create(Swipl, ['-l', Outil, '-g', main, '-t', halt, '--', Base],
                   [stdout(null), stderr(pipe(Err)), process(Pid), environment(['LANG'='C.UTF-8'])]),
    read_string(Err, _, Texte), close(Err), process_wait(Pid, Statut),
    delete_directory_and_contents(Base),
    assertion(Statut \== exit(0)),
    assertion(sub_string(Texte, _, _, _, "iconclass.qlf")),
    assertion(\+ sub_string(Texte, _, _, _, "preuve_absente")).

:- end_tests(r3bis_compiler_tout).
