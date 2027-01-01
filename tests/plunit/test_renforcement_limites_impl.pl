:- encoding(utf8).
/*  F-28, Q1 : les tests d'IMPLÉMENTATION de la correction des deux limites (docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter : L1 et L2).
    Ils vérifient ce que le code a écrit ; la spécification a ses propres tests (test_renforcement_limites_spec.pl, écrits à part).
    Aucun K d'Iconclass, aucune base : un index d'essai (requetes_index:requete_compilee/8, dynamique) et un K d'essai sans fait.

      l1_exploitabilite   L1  les quatre cas du tableau, par exploitabilite/9 puis par codes_vers_json/5 : les seuls textes admis ; plusieurs notes
                              (triées, séparées par « , », sans doublon) ; le cas « famille justifiée sans note » lève une erreur, sans texte ;
                              `exploitable` reste faux ; les autres statuts et exploitabilite/7 (forme 1.1) inchangés.
      l1_champs           L1  « aucun autre champ ne change » : la sortie d'un code avec la note et celle du même code sans la note ne diffèrent que
                              par exploitabilite.raison et compilation.raisons ; et la sortie courante ne diffère de la référence figée 1.1 que par
                              exploitabilite.raison (la référence est chargée sous un autre nom de module, comme test_usages_spec.pl).
      l2_part             L2  renforcement:part_compilee/2 : equivalente, renforcee(Regles) triées sans doublon ; termes et chaînes JSON ; une
                              non-liste est une erreur de type ; une chaîne « renforcee(… » qui n'est pas une note est une erreur.
      l2_comptes          L2  comptes_de_compilee/2 et son affichage : les deux parts et le total, par langue, la part renforcée nulle écrite.
      l2_python           L2  outils/bancs/mesurer_moteur.py applique la même règle (note présente => renforcée), vérifié contre le prédicat.  */
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(json)).

:- prolog_load_context(directory, D), asserta(dossier_limites(D)).

% ------------------------------------------------------------------------------------------------------------------
% L'environnement d'essai

:- dynamic requetes_index:requete_compilee/8.
:- dynamic k_limites:fondement/2.
k_limites:version(limites_essai).
kc(kctx(k_limites, "limites-essai", "normal")).

% inscrire(+N, +Raisons, +Famille) : la ligne fr de l'index d'essai (compilee). Protocole 1.9 : la famille est la signature exacte, type
% du libellé compris : f est un libellé « classe », g la même formule sous un libellé « scene », une autre famille
type_de_la_famille(f, classe).
type_de_la_famille(g, scene).
inscrire(N, Raisons, Fa) :-
    retractall(requetes_index:requete_compilee(N, fr, _, _, _, _, _, _)),
    type_de_la_famille(Fa, Ty), familles_d_essai:famille_de_l_index(Ty, type(v(x), a), Famille),
    assertz(requetes_index:requete_compilee(N, fr, Ty, requete(N, type(v(x), a)), aucune, compilee, Raisons, Famille)),
    libelle_d_essai(N, fr).

justifier(Fs) :-
    maplist([Fa, E]>>( type_de_la_famille(Fa, Ty), familles_d_essai:entree_de_politique(Ty, requete(n, type(v(x), a)), fr, E) ), Fs, Es),
    retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees(Es)).
oublier_justification :- retractall(codage:familles_justifiees(_)).

code_etablissable(N, code(N, etablissable, [], annexe(complet, etablie))).

% json(+N, +Statut, -J) : le code du noyau de statut Statut (sans preuve) traduit en JSON 1.2
json(N, Statut, J) :-
    kc(KC),
    (   Statut == etablissable -> code_etablissable(N, C) ; C = code(N, Statut, [], annexe(complet, etablie)) ),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], []), [C], KC, sortie([J], _, _, _)).

raison_de(J, R) :- get_dict(exploitabilite, J, E), get_dict(raison, E, R).

nettoyer :- retractall(requetes_index:requete_compilee(_, fr, classe, _, aucune, compilee, _, _)), oublier_justification.

% ------------------------------------------------------------------------------------------------------------------
% L1

:- begin_tests(l1_exploitabilite, [cleanup(nettoyer)]).

% le tableau du § 5 ter, cas par cas, par la sortie complète (la famille se lit par codage:famille_justifiee/1, les notes dans l'index)
test(famille_non_justifiee_sans_note_texte_inchange) :-
    oublier_justification, inscrire(l1_a, [], f), json(l1_a, etablissable, J),
    assertion(raison_de(J, "etablissable : la famille de constructions n'est pas justifiée")),
    assertion(J.exploitabilite.exploitable == false).
test(famille_non_justifiee_avec_note) :-
    oublier_justification, inscrire(l1_b, [renforcee(r1)], f), json(l1_b, etablissable, J),
    assertion(raison_de(J, "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (r1)")),
    assertion(J.exploitabilite.exploitable == false).
test(famille_justifiee_avec_note) :-
    justifier([f]), inscrire(l1_c, [renforcee(r1)], f), json(l1_c, etablissable, J),
    assertion(raison_de(J, "etablissable : suffisante renforcée (r1), plafond F-28")),
    assertion(J.exploitabilite.exploitable == false).
test(famille_justifiee_sans_note_est_une_erreur_pas_un_texte) :-
    justifier([f]), inscrire(l1_d, [], f),
    catch(( json(l1_d, etablissable, J), E = pas_d_erreur(J) ), E, true),
    assertion(E = error(domain_error(cause_du_plafond_etablissable, _), _)).
test(la_famille_se_lit_par_famille) :-       % la famille justifiée est celle du code, pas une autre
    justifier([g]), inscrire(l1_e, [renforcee(r1)], f), json(l1_e, etablissable, J),
    assertion(raison_de(J, "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (r1)")).

% plusieurs notes : la liste de leurs règles, triées, séparées par « , », sans doublon
test(plusieurs_notes_triees_et_separees) :-
    oublier_justification, inscrire(l1_f, [renforcee(r2), lemme_corrige(a, b, c), renforcee(r1)], f), json(l1_f, etablissable, J),
    assertion(raison_de(J, "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (r1, r2)")).
test(plusieurs_notes_famille_justifiee) :-
    justifier([f]), inscrire(l1_g, [renforcee(r3), renforcee(r1), renforcee(r2)], f), json(l1_g, etablissable, J),
    assertion(raison_de(J, "etablissable : suffisante renforcée (r1, r2, r3), plafond F-28")).
test(une_regle_notee_deux_fois_compte_une_fois) :-
    oublier_justification, inscrire(l1_h, [renforcee(r1), renforcee(r1)], f), json(l1_h, etablissable, J),
    assertion(raison_de(J, "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (r1)")).

% exploitabilite/9 directement (les raisons de compilation comme la sortie les publie : des chaînes)
test(exploitabilite_9_les_quatre_cas) :-
    sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", false, [], X1),
    sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", false, ["renforcee(r1)"], X2),
    sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", true, ["renforcee(r1)"], X3),
    assertion(X1 =@= _{exploitable: false, raison: "etablissable : la famille de constructions n'est pas justifiée"}),
    assertion(X2 =@= _{exploitable: false, raison: "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (r1)"}),
    assertion(X3 =@= _{exploitable: false, raison: "etablissable : suffisante renforcée (r1), plafond F-28"}),
    catch(( sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", true, [], X4), E = pas_d_erreur(X4) ), E, true),
    assertion(E = error(domain_error(cause_du_plafond_etablissable, _), _)).
test(exploitabilite_9_famille_non_booleenne_est_une_erreur) :-
    catch(( sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", oui, [], X), E = pas_d_erreur(X) ), E, true),
    assertion(E = error(type_error(boolean, oui), _)).
test(exploitabilite_9_raisons_qui_ne_sont_pas_une_liste_est_une_erreur) :-
    catch(( sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", false, pas_une_liste, X), E = pas_d_erreur(X) ), E, true),
    assertion(E = error(type_error(list, pas_une_liste), _)).

% ce que L1 ne touche pas : les autres statuts, même avec la note ou la famille justifiée ; exploitabilite/7 (forme 1.1)
test(les_autres_statuts_ne_lisent_ni_la_famille_ni_la_note, [forall(member(St, [candidat, conditionnel, rejete_par_le_verificateur, incomplet,
                                                                               suffisante_ecartee, contradictoire, non_certifie, suffisante_mal_formee]))]) :-
    sortie_noyau:exploitabilite(St, [], compilee, true, true, "normal", false, [], X0),
    sortie_noyau:exploitabilite(St, [], compilee, true, true, "normal", true, ["renforcee(r1)"], X1),
    assertion(X0 =@= X1), assertion(X0.exploitable == false).
test(un_etabli_exploitable_reste_exploitable) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "normal", true, [], X),
    assertion(X.exploitable == true).
test(exploitabilite_7_leve_pour_un_code_etablissable) :-    % M4 : l'ancienne interface ne peut pas dire la cause du plafond
    catch(( sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", X), E = pas_d_erreur(X) ), E, true),
    assertion(E = error(domain_error(statut_sans_cause_du_plafond, etablissable), _)).
test(exploitabilite_7_reste_la_forme_1_1_pour_les_autres_statuts) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "tests", Xt), assertion(Xt.exploitable == false),
    sortie_noyau:exploitabilite(candidat, [], compilee, true, true, "normal", Xc), assertion(Xc =@= _{exploitable: false, raison: "candidat"}).

% une note mal formée (§ 5 ter) lève une erreur dans la raison d'exploitabilité, sous ses deux formes
test(une_note_mal_formee_dans_la_raison_d_exploitabilite_est_une_erreur,
     [forall(( member(Rs, [[renforcee(a, b)], [renforcee], [renforcee(_)], [renforcee(f(x))], ["renforcee(a,b)"], ["renforcee()"], ["renforcee(r1)x)"],
                           ["renforcee"], [renforcee(r1), renforcee(a, b)]]),
               member(FJ, [false, true]) ))]) :-
    catch(( sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, "normal", FJ, Rs, X), E = pas_d_erreur(X) ), E, true),
    assertion(E = error(domain_error(note_renforcee, _), _)).
test(une_note_mal_formee_dans_la_sortie_est_une_erreur, [forall(member(Rs, [[renforcee(a, b)], [renforcee(_)], [renforcee]]))]) :-
    oublier_justification, retractall(requetes_index:requete_compilee(l1_mal, fr, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee(l1_mal, fr, classe, requete(l1_mal, type(v(x), a)), aucune, compilee, Rs, f)),
    catch(( json(l1_mal, etablissable, J), E = pas_d_erreur(J) ), E, true),
    assertion(E = error(domain_error(note_renforcee, _), _)).

:- end_tests(l1_exploitabilite).

% « Aucun autre champ de la sortie ne change » : deux lectures. (1) le même code, avec et sans la note dans l'index : la sortie ne diffère que par
% exploitabilite.raison et compilation.raisons. (2) la sortie courante contre la référence figée 1.1, chargée sous un autre nom de module : elle ne diffère
% que par exploitabilite.raison (la 1.2 y ajoute `usage` et `appui_lexical` : retirés avant la comparaison, comme test_usages_spec.pl).
:- dynamic ref_chargee/0.
empreinte_ref_1_1('50b31e0689837c053a58545e6f1a6cbc5b01cbaf465f8f5c2d424faf099662dc').

% la copie figée appelle codage:famille_justifiee/1 (la famille de l'index), qui n'existe plus depuis la 1.9 : un adaptateur explicite la
% pose (familles_d_essai.pl) ; le fichier figé et son empreinte sont inchangés
charger_ref :-
    familles_d_essai:adaptateur_des_copies_figees,
    (   ref_chargee -> true
    ;   dossier_limites(D), absolute_file_name('references/sortie_noyau_1_1.pl.ref', F, [relative_to(D), access(read)]),
        crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]), empreinte_ref_1_1(Attendue),
        (   atom_string(HA, H), HA == Attendue -> true
        ;   throw(error(domain_error(empreinte_attendue(Attendue), H), context(charger_ref/0, 'référence 1.1 figée altérée')))
        ),
        read_file_to_string(F, S0, [encoding(utf8)]),
        absolute_file_name('../../oedipamaas/socle/protocole', Prot, [relative_to(D), file_type(prolog), access(read)]),
        remplacer(S0, ":- module(sortie_noyau,", ":- module(sortie_noyau_ref_limites,", S1),
        format(string(NouvProt), ":- use_module('~w').", [Prot]),
        remplacer(S1, ":- use_module(protocole).", NouvProt, S2),
        tmp_file(sortie_noyau_ref_limites, Base), atom_concat(Base, '.pl', Tmp),
        setup_call_cleanup(open(Tmp, write, O, [encoding(utf8)]), write(O, S2), close(O)),
        load_files(Tmp, [encoding(utf8), silent(true), imports([])]),
        delete_file(Tmp), assertz(ref_chargee)
    ).
remplacer(S0, Old, New, S) :- atomic_list_concat(Parts, Old, S0), atomic_list_concat(Parts, New, S).

% retire aussi les champs ajoutés par la 1.3 (F-27, découplage de Q_n) : complet_diagnostic et satisfaction.necessaire_etat ;
% hors interruption d'un lot de nécessaires, ils valent true et "calculee" ou "absente", et le reste de la sortie est inchangé.
sans_ajouts(J0, J) :-
    ( del_dict(usage, J0, _, J1a) -> true ; J1a = J0 ),
    sans_ajouts_1_3(J1a, J1),
    get_dict(satisfaction, J1, S0), get_dict(preuves, S0, Ps0), maplist(sans_al, Ps0, Ps),
    put_dict(preuves, S0, Ps, S), put_dict(satisfaction, J1, S, J).
sans_ajouts_1_3(J0, J) :-
    del_dict(complet_diagnostic, J0, CD, J1), CD == true,
    get_dict(satisfaction, J1, S0), del_dict(necessaire_etat, S0, NE, S1), memberchk(NE, ["calculee", "absente"]),
    put_dict(satisfaction, J1, S1, J).
sans_al(P0, P) :- ( del_dict(appui_lexical, P0, _, P) -> true ; P = P0 ).

sans_raison(J0, J) :- get_dict(exploitabilite, J0, E0), put_dict(raison, E0, "-", E), put_dict(exploitabilite, J0, E, J).
sans_raisons_de_compilation(J0, J) :- get_dict(compilation, J0, C0), put_dict(raisons, C0, [], C), put_dict(compilation, J0, C, J).

:- begin_tests(l1_champs, [setup(charger_ref), cleanup(nettoyer)]).

test(seuls_la_raison_d_exploitabilite_et_les_raisons_de_compilation_different_famille_non_justifiee) :-
    oublier_justification,
    inscrire(l1_champs_avec, [renforcee(r1)], f), inscrire(l1_champs_sans, [], f),
    json(l1_champs_avec, etablissable, JA), json(l1_champs_sans, etablissable, JS),
    assertion(JA \== JS),
    put_dict(notation, JA, "x", JA0), put_dict(notation, JS, "x", JS0),
    sans_raison(JA0, JA1), sans_raison(JS0, JS1), sans_raisons_de_compilation(JA1, JA2), sans_raisons_de_compilation(JS1, JS2),
    assertion(JA2 =@= JS2),
    assertion(JA.compilation.raisons == ["renforcee(r1)"]).
test(la_sortie_courante_ne_differe_de_la_reference_1_1_que_par_la_raison_pour_un_code_qui_porte_la_note,
     [forall(member(Fam, [injustifiee, justifiee]))]) :-
    ( Fam == justifiee -> justifier([f]) ; oublier_justification ),
    inscrire(l1_ref, [renforcee(r1)], f), kc(KC), code_etablissable(l1_ref, C),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], []), [C], KC, sortie([J0], E, SS, Co)),
    sortie_noyau_ref_limites:codes_vers_json(fr, reglage(300000, 30000, [], []), [C], KC, sortie([JR], ER, SSR, CoR)),
    sans_ajouts(J0, J), assertion(J \=@= JR),
    sans_raison(J, J1), sans_raison(JR, JR1), assertion(J1 =@= JR1),
    assertion(JR.exploitabilite.raison == "etablissable : la famille de constructions n'est pas justifiée"),
    assertion(E =@= ER), assertion(SS == SSR), assertion(Co == CoR).
test(sans_la_note_la_sortie_courante_est_celle_de_la_reference_1_1) :-
    oublier_justification, inscrire(l1_ref_sans, [], f), kc(KC), code_etablissable(l1_ref_sans, C),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], []), [C], KC, sortie([J0], _, _, _)),
    sortie_noyau_ref_limites:codes_vers_json(fr, reglage(300000, 30000, [], []), [C], KC, sortie([JR], _, _, _)),
    sans_ajouts(J0, J), assertion(J =@= JR).

:- end_tests(l1_champs).

% ------------------------------------------------------------------------------------------------------------------
% L2

:- begin_tests(l2_part).

test(sans_note_equivalente) :- renforcement:part_compilee([], P), assertion(P == equivalente).
test(une_autre_note_ou_une_raison_n_est_pas_une_part_renforcee) :-
    renforcement:part_compilee([lemme_corrige(a, b, c), personne_heritee_non_liee], P), assertion(P == equivalente).
test(une_note_renforcee) :- renforcement:part_compilee([renforcee(r1)], P), assertion(P == renforcee([r1])).
test(les_regles_sont_triees_sans_doublon) :-
    renforcement:part_compilee([renforcee(r2), x, renforcee(r1), renforcee(r2)], P), assertion(P == renforcee([r1, r2])).
test(la_note_en_chaine_de_la_sortie_json) :-
    renforcement:part_compilee(["lemme_corrige(a,b,c)", "renforcee(r2)", "renforcee(r1)"], P), assertion(P == renforcee([r1, r2])).
test(termes_et_chaines_donnent_la_meme_part) :-
    renforcement:part_compilee([renforcee(r1)], P1), renforcement:part_compilee(["renforcee(r1)"], P2), assertion(P1 == P2).
test(des_raisons_qui_ne_sont_pas_une_liste_sont_une_erreur_de_type, [forall(member(X, [pas_une_liste, "chaine", 3, f(x), [a|b]]))]) :-
    catch(( renforcement:part_compilee(X, P), E = pas_d_erreur(P) ), E, true),
    assertion(E = error(type_error(_, _), _)).
test(des_raisons_non_instanciees_sont_une_erreur) :-
    catch(( renforcement:part_compilee(_, P), E = pas_d_erreur(P) ), E, true),
    assertion(E = error(instantiation_error, _)).
test(une_note_mal_formee_est_une_erreur_sous_ses_deux_formes,
     [forall(member(R, [renforcee(a, b), renforcee, renforcee(), renforcee(_), renforcee(f(x)), renforcee(''), renforcee([]), renforcee(1),
                        "renforcee(a,b)", "renforcee", "renforcee()", "renforcee(r1)x)", "renforcee(_G1)", "renforcee( r1)", "renforcee('')",
                        "renforcee(f(x))", "renforcee(1)"]))]) :-
    forall(member(Rs, [[R], [renforcee(r1), R], [R, lemme_corrige(a, b, c)]]),
           (   catch(( renforcement:part_compilee(Rs, P), E = pas_d_erreur(P) ), E, true),
               assertion(E = error(domain_error(note_renforcee, _), _)) )).
test(une_raison_d_un_autre_nom_n_est_pas_une_note, [forall(member(R, [non_renforcee(a, b), "non_renforcee(x)", "renforcee_seule", renforcee_seule(x), 'renforcee(x)',
                                                                      autre(renforcee(a, b))]))]) :-
    renforcement:part_compilee([R], P), assertion(P == equivalente).
test(un_nom_hors_du_motif_est_une_note_mal_formee, [forall(member(A, ['Regle x', 'R1', '+', '!', ';', '{}', 'a''b', 'r1 ', '1r', '_r', 'é', [], 'r-1', 'r.1']))]) :-
    format(string(Chaine), "~q", [renforcee(A)]),
    forall(member(R, [renforcee(A), Chaine]),
           (   catch(( renforcement:part_compilee([R], P), E = pas_d_erreur(P) ), E, true),
               assertion(E = error(domain_error(note_renforcee, _), _)) )).
test(une_chaine_a_atome_entre_guillemets_est_mal_formee, [forall(member(C, ["renforcee('r1')", "renforcee('a''b')", "renforcee('R1')"]))]) :-
    catch(( renforcement:part_compilee([C], P), E = pas_d_erreur(P) ), E, true),
    assertion(E = error(domain_error(note_renforcee, _), _)).
test(les_noms_du_motif_sont_des_notes, [forall(member(A, [r1, a, r_essai, a_b_2, regle_x9]))]) :-
    renforcement:part_compilee([renforcee(A)], P1), format(string(C), "~q", [renforcee(A)]), renforcement:part_compilee([C], P2),
    assertion(P1 == renforcee([A])), assertion(P2 == P1).
test(le_plafond_leve_pour_une_note_mal_formee_sous_ses_deux_formes,
     [forall(( member(R, [renforcee(a, b), renforcee, renforcee(_), "renforcee(a,b)", "renforcee()", "renforcee(r1)x)"]),
               member(St, [etabli, candidat, etablissable]) ))]) :-     % quel que soit le statut : jamais un plafond qui s'abstient
    catch(( codage:plafond_de_renforcement([R], St, S), E = pas_d_erreur(S) ), E, true),
    assertion(E = error(domain_error(note_renforcee, _), _)).
test(le_plafond_inchange_pour_les_notes_bien_formees) :-
    codage:plafond_de_renforcement([renforcee(r1)], etabli, S1), codage:plafond_de_renforcement(["renforcee(r1)"], etabli, S2),
    codage:plafond_de_renforcement([renforcee(r1)], candidat, S3), codage:plafond_de_renforcement([lemme_corrige(a, b, c)], etabli, S4),
    assertion(S1 == etablissable), assertion(S2 == etablissable), assertion(S3 == candidat), assertion(S4 == etabli).

:- end_tests(l2_part).

c(N, L, St, Rs, compilation(N, L, classe, aucune, aucune, St, Rs, f)).

compilations_l2([C1, C2, C3, C4, C5, C6, C7, C8, C9]) :-
    c(e1, en, compilee, [], C1), c(e2, en, compilee, [lemme_corrige(a, b, c)], C2),
    c(r1, en, compilee, [renforcee(r1)], C3), c(r2, en, compilee, [renforcee(r1), renforcee(r2)], C4),
    c(r3, en, compilee, ["renforcee(r2)"], C5),
    c(p1, en, partielle, [renforcee(r1), personne_heritee_non_liee], C6),
    c(f1, fr, compilee, [], C7), c(f2, fr, compilee, [], C8), c(f3, fr, non_prise_en_charge, [construction_modale(possible)], C9).

% le registre refuse un nom de règle hors [a-z][a-z0-9_]* (§ 5 ter) : registre d'essai injecté, retiré ensuite
:- begin_tests(registre_nom_de_regle, [cleanup(retractall(renforcement:regle_de_renforcement(_, _, _)))]).

test(le_registre_est_vide_et_son_controle_reussit) :-
    retractall(renforcement:regle_de_renforcement(_, _, _)), renforcement:controler_registre.
test(un_nom_hors_du_motif_est_refuse, [forall(member(N, ['R1', 'Regle x', '+', 'a''b', '1r', '_r', 'é', 'r-1']))]) :-
    retractall(renforcement:regle_de_renforcement(_, _, _)),
    assertz(renforcement:regle_de_renforcement(N, 'docs/RENFORCEMENT_SUFFISANTE.md', "revue d'essai")),
    catch(( renforcement:controler_registre, E = pas_d_erreur ), E, true),
    retractall(renforcement:regle_de_renforcement(_, _, _)),
    assertion(E = error(renforcement(regle_mal_formee(N, _, _)), _)).
test(un_nom_du_motif_est_accepte, [forall(member(N, [r1, a, r_essai, regle_x9]))]) :-
    retractall(renforcement:regle_de_renforcement(_, _, _)),
    assertz(renforcement:regle_de_renforcement(N, 'docs/RENFORCEMENT_SUFFISANTE.md', "revue d'essai")),
    catch(( renforcement:controler_registre, E = ok ), E, true),
    retractall(renforcement:regle_de_renforcement(_, _, _)),
    assertion(E == ok).

:- end_tests(registre_nom_de_regle).

:- begin_tests(l2_comptes).

test(les_deux_parts_par_langue_et_par_regle) :-
    compilations_l2(Cs), renforcement:comptes_de_compilee(Cs, comptes(Eq, Re, PR)),
    assertion(Eq == [en-2, fr-2]), assertion(Re == [en-3, fr-0]),
    assertion(PR == [r1-en-2, r1-fr-0, r2-en-2, r2-fr-0]).
test(les_comptes_lisent_les_notes_en_chaine) :-    % les raisons d'un index relu ou d'une sortie JSON
    compilations_l2(Cs), renforcement:comptes_de_compilee(Cs, comptes(_, Re, _)), assertion(memberchk(en-3, Re)).
test(raisons_qui_ne_sont_pas_une_liste_dans_une_compilee_est_une_erreur) :-
    catch(( renforcement:comptes_de_compilee([compilation(a, en, classe, aucune, aucune, compilee, pas_une_liste, f)], C), E = pas_d_erreur(C) ), E, true),
    assertion(E = error(type_error(list, pas_une_liste), _)).
test(raisons_d_une_ligne_non_compilee_ne_sont_pas_lues) :-    % seules les compilee sont comptées (le statut partielle garde sa note sans compte)
    renforcement:comptes_de_compilee([compilation(a, en, classe, aucune, aucune, partielle, pas_une_liste, f)], comptes(Eq, Re, _)),
    assertion(Eq == [en-0, fr-0]), assertion(Re == [en-0, fr-0]).
test(l_affichage_dit_le_total_et_les_deux_parts) :-
    compilations_l2(Cs), renforcement:comptes_de_compilee(Cs, Comptes),
    with_output_to(string(T), renforcement:afficher_comptes_de_compilee(current_output, Comptes)),
    split_string(T, "\n", "", Ls),
    assertion(( member(L, Ls), sub_string(L, _, _, _, "(en)"), sub_string(L, _, _, _, "5 au total"),
                sub_string(L, _, _, _, "2 equivalentes"), sub_string(L, _, _, _, "3 renforcees") )),
    assertion(( member(L, Ls), sub_string(L, _, _, _, "(fr)"), sub_string(L, _, _, _, "2 au total"), sub_string(L, _, _, _, "0 renforcees") )),
    assertion(( member(L, Ls), sub_string(L, _, _, _, "r2 (en) : 2") )).
test(la_part_renforcee_nulle_et_le_total_nul_s_affichent) :-
    renforcement:comptes_de_compilee([], Comptes),
    with_output_to(string(T), renforcement:afficher_comptes_de_compilee(current_output, Comptes)),
    assertion(sub_string(T, _, _, _, "(en) : 0 au total, 0 equivalentes, 0 renforcees")),
    assertion(sub_string(T, _, _, _, "par regle : aucune")).

:- end_tests(l2_comptes).

% Les outils en Python appliquent la même règle : le prédicat et la fonction de mesurer_moteur.py rendent la même part sur les mêmes raisons publiées
cas_python([[], ["lemme_corrige(a,b,c)"], ["renforcee(r1)"], ["renforcee(r2)", "x", "renforcee(r1)", "renforcee(r2)"], ["personne_heritee_non_liee"],
            ["renforcee('Regle x')"], ["non_renforcee(x)"], ["renforcee_seule"],
            ["renforcee(a,b)"], ["renforcee()"], ["renforcee(r1)x)"], ["renforcee(_G1)"], ["renforcee"], ["renforcee('')"], ["renforcee( r1)"],
            ["renforcee(+)"], ["renforcee(!)"], ["renforcee(;)"], ["renforcee({})"], ["renforcee('r1')"], ["renforcee('a''b')"], ["renforcee(R1)"],
            ["renforcee(1r)"], ["renforcee(r-1)"], ["renforcee(a_b_2)"], ["renforcee(r1 )"], ["renforcee(r1)", "renforcee(a_b_2)"],
            ["renforcee(r1)", "renforcee(a,b)"]]).

% part_python(+Cas, -Parts) : pour chaque liste de raisons, [Genre, Regles] ou "erreur"
part_python(Cas, Parts) :-
    dossier_limites(D), absolute_file_name('../../outils/bancs/mesurer_moteur.py', Script, [relative_to(D)]),
    atom_json_dict(CasJ, Cas, [width(0)]),
    Prog = "import importlib.util, json, sys\nspec = importlib.util.spec_from_file_location('mm', sys.argv[1])\nm = importlib.util.module_from_spec(spec)\nspec.loader.exec_module(m)\nout = []\nfor r in json.loads(sys.argv[2]):\n    try:\n        out.append(m.part_compilee(r))\n    except ValueError:\n        out.append('erreur')\nprint(json.dumps(out))\n",
    process_create(path(python3), ['-I', '-c', Prog, Script, CasJ], [stdout(pipe(Out)), stderr(pipe(Err)), process(Pid)]),
    read_string(Out, _, S), read_string(Err, _, ErrT), close(Out), close(Err), process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(system_error(python, ErrT), _)) ),
    atom_json_dict(S, Parts, []).

sortie_python(Cas, R) :-
    dossier_limites(D), absolute_file_name('../../outils/bancs/mesurer_moteur.py', Script, [relative_to(D)]),
    atom_json_dict(CasJ, Cas, [width(0)]),
    Prog = "import importlib.util, json, sys\nspec = importlib.util.spec_from_file_location('mm', sys.argv[1])\nm = importlib.util.module_from_spec(spec)\nspec.loader.exec_module(m)\nprint(json.dumps(m.compilee_en_deux_parts(json.loads(sys.argv[2]))))\n",
    process_create(path(python3), ['-I', '-c', Prog, Script, CasJ], [stdout(pipe(Out)), stderr(pipe(Err)), process(Pid)]),
    read_string(Out, _, S), read_string(Err, _, ErrT), close(Out), close(Err), process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(system_error(python, ErrT), _)) ),
    atom_json_dict(S, R, []).

cas_du_banc(Id, Lang, Raisons, Cas) :-
    A0 = _{statut_compilation: "compilee", raisons: Raisons, chemin_reel: "scene"},
    (   Lang == aucune -> A = A0 ; A = A0.put(langue_requete, Lang) ),
    Cas = _{id: Id, adaptateur: A, defauts_de_la_requete: _{mots_non_controles_perdus: []}, representabilite: null}.
sortie_python_sans_langue(R) :- cas_du_banc("c1", aucune, [], C), sortie_python([C], R).
sortie_python_avec_langue(R) :-
    cas_du_banc("c1", "en", [], C1), cas_du_banc("c2", "en", ["renforcee(r1)"], C2), sortie_python([C1, C2], R).

:- begin_tests(l2_python).

test(la_fonction_python_rend_la_part_du_predicat_ou_l_erreur_du_predicat) :-
    cas_python(Cas), part_python(Cas, Parts),
    length(Cas, N), length(Parts, N),
    forall(( nth1(I, Cas, Rs), nth1(I, Parts, PP) ),
           (   catch(renforcement:part_compilee(Rs, P), error(domain_error(note_renforcee, _), _), P = erreur),
               (   P == erreur -> assertion(PP == "erreur")
               ;   P == equivalente -> assertion(PP == ["equivalente", []])
               ;   P = renforcee(Rg), maplist([A, S]>>atom_string(A, S), Rg, RgS), assertion(PP == ["renforcee", RgS])
               ) )).
test(le_cas_python_contient_des_erreurs_et_des_noms_valides) :-     % témoin : le contrôle croisé n'est pas vide de cas durs
    cas_python(Cas), part_python(Cas, Parts), assertion(memberchk("erreur", Parts)), assertion(memberchk(["renforcee", ["a_b_2"]], Parts)).
test(une_sortie_brute_sans_langue_de_requete_ecrit_par_langue_null) :-     % D2 : le rejeu --brut d'anciennes mesures ne lève pas d'erreur
    sortie_python_sans_langue(R), assertion(R.par_langue == null), assertion(string(R.par_langue_raison)),
    T = R.total, assertion(T.total == 1), assertion(T.equivalentes == 1), assertion(T.renforcees == 0), assertion(dict_pairs(T.renforcees_par_regle, _, [])).
test(une_sortie_avec_langue_de_requete_donne_les_parts_par_langue) :-
    sortie_python_avec_langue(R), assertion(R.par_langue.en.total.total == 2), assertion(R.par_langue.en.total.renforcees == 1),
    dict_pairs(R.par_langue.en.total.renforcees_par_regle, _, Pr), assertion(Pr == [r1-1]), assertion(\+ get_dict(fr, R.par_langue, _)).

:- end_tests(l2_python).
