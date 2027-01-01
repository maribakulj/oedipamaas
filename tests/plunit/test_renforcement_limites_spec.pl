/*  F-28 : les tests de la CORRECTION DES DEUX LIMITES (L1 et L2), écrits d'après la spécification seule.

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter (« Correction des deux limites », décision du 16/12) : L1 (la raison
    d'exploitabilité d'un code `etablissable`, tableau des quatre cas), L2 (les comptes en deux parts, par le même prédicat
    renforcement:part_compilee/2). Contexte : § 2 R1, R4, R7 ; § 5 bis. Les attendus viennent de ce document, jamais du code testé ni de
    ses sorties. Pour ce que L1 dit « inchangé » (aucune note renforcee), la comparaison se fait à la référence 1.1 FIGÉE du dépôt
    (tests/plunit/references/sortie_noyau_1_1.pl.ref, empreinte contrôlée, comme tests/plunit/test_usages_spec.pl) : c'est la référence
    que le document nomme (« revue à part, jamais d'après la sortie »), non une sortie du code testé.

    Interfaces employées (publiques ou nommées par la spécification) :
      sortie_noyau:codes_vers_json/5          (en-tête du module) ; champs JSON : exploitabilite.{exploitable, raison}, compilation.raisons,
                                              satisfaction.statut, qualification.famille_justifiee
      codage:familles_justifiees/1            (dynamique : les tests l'emploient, comme test_renforcement.pl) et requetes_index:requete_compilee/8
      renforcement:part_compilee/2            (L2 : equivalente | renforcee(Regles), Regles triées ; des raisons qui ne sont pas une liste : erreur)
      renforcement:comptes_de_compilee/2      (en-tête du module : comptes(Equivalentes, Renforcees, ParRegle))
      outils/requetes/compiler_tout.pl        (comptes sur la sortie d'erreur ; processus, sur une copie de la base : OEDIPAMAAS_BASE)

    LES TESTS PAR GROUPE.
      l1_tableau         L1  les quatre cas du tableau (le cas « justifiée sans note » est une erreur levée) : raison EXACTE, exploitable faux.
      l1_notes           L1  plusieurs notes (règles triées, « , »), place de la note, autres notes sans effet, autres statuts sans effet.
      l1_autres_champs   L1  aucun autre champ ne change entre une sortie avec et sans note (hors raison et raisons de compilation).
      l1_invariance      L1  sans note renforcee : la sortie est celle de la référence figée 1.1 (la raison est l'ancienne), tous statuts.
      l1_propriete       L1  propriété générale à graine : la raison d'un code etablissable tiré (famille, notes, ordre, autres notes).
      l2_part            L2  renforcement:part_compilee/2 : valeurs, tri, notes voisines, erreurs de type, unicité de la solution ; propriété.
      l2_comptes         L2  renforcement:comptes_de_compilee/2 s'accorde avec part_compilee/2 (« le même prédicat ») sur des lignes tirées.
      l2_outils          L2  compiler_tout.pl affiche la part renforcée nulle, par langue, avec le total (processus, base requise) ;
                             inventaire des outils Prolog qui écrivent un compte de « compilee » (heuristique de source, déclarée).

    GÉNÉRATEURS. Trois propriétés à graine : OEDIPAMAAS_GRAINE_LIMITES (défaut 20261216), écrite sur la sortie d'erreur à chaque tirage ;
    nombre de tirages : OEDIPAMAAS_CAS_LIMITES (défaut 60). Un échec rappelle la graine.

    MUTATIONS que ces tests tuent : voir, avant chaque groupe, la ligne « Mutations tuées ».  */
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module(library(plunit)).
:- use_module(library(crypto)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(yall)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic requetes_index:requete_compilee/8.
:- dynamic k_limites:sens/4, k_limites:exhaustif/1, k_limites:inclus/2, k_limites:fondement/2.
k_limites:version(limites_essai).

% ================================================================================================================================
% Aides communes
% ================================================================================================================================

graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_LIMITES', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20261216 ).
nombre_de_cas(N) :-
    (   getenv('OEDIPAMAAS_CAS_LIMITES', T), atom_number(T, N0), integer(N0), N0 > 0 -> N = N0 ; N = 60 ).
graine_annoncee(G) :-
    graine(G), format(user_error, "test_renforcement_limites_spec : graine ~d (OEDIPAMAAS_GRAINE_LIMITES)~n", [G]).

lire(D, [], D) :- !.
lire(D, [K|Ks], V) :- is_dict(D), get_dict(K, D, X), lire(X, Ks, V).
texte(X, S) :- text_to_string(X, S).
raison_de(J, S) :- lire(J, [exploitabilite, raison], R), texte(R, S).
exploitable_de(J, E) :- lire(J, [exploitabilite, exploitable], E).

% verdict(:But, -V) : ok | echec | exception(E)
:- meta_predicate verdict(0, -).
verdict(But, V) :-
    (   catch(But, E, true) -> ( var(E) -> V = ok ; V = exception(E) ) ; V = echec ).

% ================================================================================================================================
% La sortie du noyau, sur des codes fabriqués (aucun K, aucune base)
% ================================================================================================================================

kc(kctx(k_limites, "limites-essai", "normal")).

preuve_l(Id, Hyps, preuve(Id, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-Id], [], Hyps)).

% detail_l(+Statut, +Notation, -Detail, -Verdicts) : le détail du code du noyau pour ce statut (codage.pl : code/4)
detail_l(St, N, [P], [H-"accepte"]) :-
    memberchk(St, [etabli, etablissable, candidat]), !,
    atom_concat(N, '_p', Id), preuve_l(Id, [], P), variant_sha1(P, H).
detail_l(conditionnel, N, [P], [H-"accepte"]) :- !,
    atom_concat(N, '_p', Id), preuve_l(Id, [hyp(lecture_sens, x(1))], P), variant_sha1(P, H).
detail_l(rejete_par_le_verificateur, N, [P1, P2], [H1-"accepte", H2-"rejete"]) :- !,
    atom_concat(N, '_p1', I1), atom_concat(N, '_p2', I2), preuve_l(I1, [], P1), preuve_l(I2, [], P2),
    variant_sha1(P1, H1), variant_sha1(P2, H2).
detail_l(suffisante_ecartee, _, [refutation([v(x)-e], substitution, [f])], []) :- !.
detail_l(contradictoire, _, [contradictoire([v(x)-e], essai, [])], []) :- !.
detail_l(non_certifie, _, [[v(x)-e]], []) :- !.
detail_l(suffisante_mal_formee, _, [erreur_essai], []) :- !.

% les statuts des codes que le protocole écrit, hors incomplet et sans_suffisante (qui ne sont pas des codes d'une même forme)
statut_de_code(etabli). statut_de_code(etablissable). statut_de_code(conditionnel). statut_de_code(candidat).
statut_de_code(rejete_par_le_verificateur). statut_de_code(suffisante_ecartee). statut_de_code(contradictoire).
statut_de_code(non_certifie). statut_de_code(suffisante_mal_formee).

% un état d'essai : l'index des requêtes compilées (une ligne par cas) et les familles justifiées ; l'état d'avant est restauré
:- meta_predicate avec_etat(+, +, 0).
avec_etat(Lignes, Familles, But) :-
    findall(requete_compilee(A, B, C, D, E, F, G, H),
            clause(requetes_index:requete_compilee(A, B, C, D, E, F, G, H), true), Index0),
    findall(familles_justifiees(Fs), clause(codage:familles_justifiees(Fs), true), Fams0),
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          forall(member(L, Lignes), assertz(requetes_index:L)),
          forall(member(requete_compilee(N, Lg, _, _, _, _, _, _), Lignes), libelle_d_essai(N, Lg)),
          retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees(Familles)) ),
        call(But),
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          forall(member(L, Index0), assertz(requetes_index:L)),
          retractall(codage:familles_justifiees(_)), forall(member(F, Fams0), assertz(codage:F)) )).

% un cas : cas(Notation, StatutDuCode, StatutDeCompilation, RaisonsDeCompilation, Famille)
% protocole 1.9 : la famille est la signature exacte, type du libellé compris : f est un libellé « classe » (approuvé), g la même formule
% sous un libellé « scene » (autre famille, non approuvée)
type_de_la_famille(f, classe).
type_de_la_famille(g, scene).
ligne_de_cas(cas(N, _, CS, Rs, Fa), requete_compilee(N, fr, Ty, requete(N, type(v(x), a)), aucune, CS, Rs, Famille)) :-
    type_de_la_famille(Fa, Ty), familles_d_essai:famille_de_l_index(Ty, type(v(x), a), Famille).
code_de_cas(cas(N, St, _, _, _), code(N, St, Det, annexe(complet, etablie)), Vds) :- detail_l(St, N, Det, Vds).

% sortie_de(+Module, +Cas, -Js) : la sortie JSON du module de traduction (sortie_noyau, ou la référence figée 1.1) ; la famille f est justifiée, g non
sortie_de(Mod, Cas, Js) :-
    maplist(ligne_de_cas, Cas, Lignes),
    findall(C-V, ( member(Ca, Cas), code_de_cas(Ca, C, V) ), CVs), pairs_keys_values(CVs, Codes, Vss), append(Vss, Vds),
    kc(KC),
    familles_d_essai:entree_de_politique(classe, requete(n, type(v(x), a)), fr, Entree),
    avec_etat(Lignes, [Entree],
              call(Mod:codes_vers_json, fr, reglage(300000, 30000, [], Vds), Codes, KC, sortie(Js, _, _, _))).
sortie_un(Mod, St, CS, Rs, Fa, J) :- sortie_de(Mod, [cas(n_1, St, CS, Rs, Fa)], [J]).
sortie_un(St, CS, Rs, Fa, J) :- sortie_un(sortie_noyau, St, CS, Rs, Fa, J).

% les trois textes admis (§ 5 ter, L1) ; Regles : le texte de la liste (R), déjà trié et séparé
texte_non_non("etablissable : la famille de constructions n'est pas justifiée").
texte_non_oui(R, T) :-
    format(string(T), "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (~s)", [R]).
texte_oui_oui(R, T) :- format(string(T), "etablissable : suffisante renforcée (~s), plafond F-28", [R]).

% le séparateur de la liste des règles : la spécification écrit « , » (§ 5 ter, L1) ; lecture : une virgule suivie d'une espace, ou la virgule seule
% (AMBIGUÏTÉ : le rapport la signale). Chaque lecture donne un texte de liste ; le test accepte exactement l'un des deux.
separateur(", ").
separateur(",").
liste_de_regles(Regles, Texte) :-
    separateur(S), atomic_list_concat(Regles, S, A), atom_string(A, Texte).

% ================================================================================================================================
% L1 : les quatre cas du tableau, au niveau de la sortie publiée
%   Mutations tuées : le texte inchangé pour un code renforcé (la limite § 5 bis elle-même) ; la famille ignorée (les deux cas oui/non
%   donnent le même texte) ; la note ignorée ; le texte « oui/oui » écrit avec la clause « famille non justifiée » ; un texte non listé
%   (accent, ponctuation, espace, « plafond F-28 » absent) ; exploitable rendu vrai ; le cas « justifiée sans note » rendu en texte
%   (l'ancien « la famille de constructions n'est pas justifiée », faux pour une famille justifiée) au lieu d'une erreur.
% ================================================================================================================================

% les notes mal formées (§ 5 ter, « Note mal formée »), sous leurs deux formes : terme et chaîne ; l'erreur exacte est
% error(domain_error(note_renforcee, _), _) (précision du coordinateur, D3)
note_mal_formee(renforcee).
note_mal_formee(renforcee(a, b)).
note_mal_formee(renforcee(_)).
note_mal_formee(renforcee(f(x))).
note_mal_formee(renforcee('')).
note_mal_formee(renforcee(1)).
note_mal_formee("renforcee").
note_mal_formee("renforcee()").
note_mal_formee("renforcee(r1)x)").
note_mal_formee("renforcee(a,b)").
note_mal_formee("renforcee(f(x))").
% un atome hors du motif [a-z][a-z0-9_]* (§ 5 ter) : mal formée, en terme comme en chaîne
note_mal_formee(renforcee(+)).
note_mal_formee(renforcee('R1')).
note_mal_formee(renforcee('a b')).
note_mal_formee("renforcee('r1')").

:- begin_tests(l1_tableau).

test(non_non_texte_inchange) :-
    sortie_un(etablissable, compilee, [], g, J),
    texte_non_non(T), raison_de(J, R), assertion(R == T).
test(non_oui_texte_avec_la_regle) :-
    sortie_un(etablissable, compilee, [renforcee(r_essai)], g, J),
    texte_non_oui("r_essai", T), raison_de(J, R), assertion(R == T).
test(oui_oui_texte_plafond_f28) :-
    sortie_un(etablissable, compilee, [renforcee(r_essai)], f, J),
    texte_oui_oui("r_essai", T), raison_de(J, R), assertion(R == T).
test(la_regle_citee_est_celle_de_la_note) :-             % la règle n'est pas figée : une autre note, un autre nom
    sortie_un(etablissable, compilee, [renforcee(autre_regle)], g, J1), texte_non_oui("autre_regle", T1),
    raison_de(J1, R1), assertion(R1 == T1),
    sortie_un(etablissable, compilee, [renforcee(autre_regle)], f, J2), texte_oui_oui("autre_regle", T2),
    raison_de(J2, R2), assertion(R2 == T2).
test(les_trois_textes_sont_deux_a_deux_distincts) :-
    sortie_un(etablissable, compilee, [], g, J1), sortie_un(etablissable, compilee, [renforcee(r_essai)], g, J2),
    sortie_un(etablissable, compilee, [renforcee(r_essai)], f, J3),
    raison_de(J1, R1), raison_de(J2, R2), raison_de(J3, R3),
    assertion(R1 \== R2), assertion(R2 \== R3), assertion(R1 \== R3).
test(exploitable_reste_faux_dans_les_trois_cas, [forall(member(Cas, [[g, []], [g, [renforcee(r_essai)]], [f, [renforcee(r_essai)]]]))]) :-
    Cas = [Fa, Rs], sortie_un(etablissable, compilee, Rs, Fa, J),
    exploitable_de(J, E), assertion(E == false).
test(le_statut_du_code_est_celui_du_noyau_etablissable, [forall(member(Fa, [f, g]))]) :-
    % la sortie n'ajoute aucun statut : le statut écrit est celui du code reçu
    sortie_un(etablissable, compilee, [renforcee(r_essai)], Fa, J), lire(J, [satisfaction, statut], S), texte(S, T),
    assertion(T == "etablissable").
test(la_note_reste_dans_les_raisons_de_compilation, [forall(member(Fa, [f, g]))]) :-
    sortie_un(etablissable, compilee, [renforcee(r_essai)], Fa, J), lire(J, [compilation, raisons], Rs),
    assertion(is_list(Rs)), maplist(texte, Rs, Ts), assertion(Ts == ["renforcee(r_essai)"]).
test(justifiee_sans_note_est_une_erreur_levee, [forall(member(Rs, [[], [lemme_corrige(a, b, c)]]))]) :-
    % « ne se produit pas : si le cas survient, c'est une erreur levée, pas un texte » ; atteint ici par un code fabriqué
    % (statut etablissable, ligne compilee, famille justifiée, aucune note renforcee)
    verdict(sortie_un(etablissable, compilee, Rs, f, _), V),
    assertion(V = exception(_)).
test(justifiee_sans_note_ne_rend_aucun_des_trois_textes) :-
    % si l'implémentation rendait un texte au lieu de lever, c'est cette assertion (et la précédente) qui le dit
    catch(( sortie_un(etablissable, compilee, [], f, J), raison_de(J, R) ), _, R = erreur),
    texte_non_non(T0), texte_non_oui("r_essai", T1), texte_oui_oui("r_essai", T2),
    assertion(R == erreur), assertion(R \== T0), assertion(R \== T1), assertion(R \== T2).

:- end_tests(l1_tableau).

% ================================================================================================================================
% L1 : plusieurs notes, place de la note, autres notes, autres statuts
%   Mutations tuées : les règles non triées (ordre de la liste des raisons) ; une seule règle citée (la première, la dernière) ; le séparateur
%   (« ; », « et », espace) ; les règles dédoublées ; la note lue seulement en tête de liste ; toute note (lemme_corrige, gerondif_non_reecrit)
%   prise pour une note renforcee ; le texte renforcé donné à un statut autre qu'etablissable (conditionnel, candidat…).
% ================================================================================================================================

:- begin_tests(l1_notes).

test(deux_notes_regles_triees_quel_que_soit_l_ordre, [forall(member(Ordre, [[b_regle, a_regle], [a_regle, b_regle]]))]) :-
    findall(renforcee(R), member(R, Ordre), Rs),
    sortie_un(etablissable, compilee, Rs, g, J),
    raison_de(J, Raison),
    findall(T, ( liste_de_regles([a_regle, b_regle], Li), texte_non_oui(Li, T) ), Admis), assertion(memberchk(Raison, Admis)).
test(deux_notes_famille_justifiee, [forall(member(Ordre, [[b_regle, a_regle], [a_regle, b_regle]]))]) :-
    findall(renforcee(R), member(R, Ordre), Rs),
    sortie_un(etablissable, compilee, Rs, f, J), raison_de(J, Raison),
    findall(T, ( liste_de_regles([a_regle, b_regle], Li), texte_oui_oui(Li, T) ), Admis), assertion(memberchk(Raison, Admis)).
test(trois_notes_triees, [forall(member(Ordre, [[c_regle, a_regle, b_regle], [b_regle, c_regle, a_regle], [a_regle, b_regle, c_regle]]))]) :-
    findall(renforcee(R), member(R, Ordre), Rs),
    sortie_un(etablissable, compilee, Rs, g, J), raison_de(J, Raison),
    findall(T, ( liste_de_regles([a_regle, b_regle, c_regle], Li), texte_non_oui(Li, T) ), Admis), assertion(memberchk(Raison, Admis)).
test(la_liste_cite_toutes_les_regles) :-
    sortie_un(etablissable, compilee, [renforcee(r_un), renforcee(r_deux)], f, J), raison_de(J, Raison),
    assertion(sub_string(Raison, _, _, _, "r_un")), assertion(sub_string(Raison, _, _, _, "r_deux")).
test(la_note_peut_etre_n_importe_ou_dans_les_raisons, [forall(member(Rs, [[renforcee(r_essai), lemme_corrige(a, b, c)],
                                                                         [lemme_corrige(a, b, c), renforcee(r_essai)],
                                                                         [lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), renforcee(r_essai)]]))]) :-
    sortie_un(etablissable, compilee, Rs, g, J1), texte_non_oui("r_essai", T1), raison_de(J1, R1), assertion(R1 == T1),
    sortie_un(etablissable, compilee, Rs, f, J2), texte_oui_oui("r_essai", T2), raison_de(J2, R2), assertion(R2 == T2).
test(une_autre_note_n_est_pas_une_note_renforcee, [forall(member(Rs, [[lemme_corrige(a, b, c)], [gerondif_non_reecrit(patient_possible)]]))]) :-
    sortie_un(etablissable, compilee, Rs, g, J), texte_non_non(T), raison_de(J, R), assertion(R == T).
test(une_raison_voisine_n_est_pas_la_note, [forall(member(Rs, [[non_renforcee(r_essai)], ["non_renforcee(r_essai)"], [f(renforcee(r_essai))]]))]) :-
    % limite : le nom ressemble à la note sans l'être (foncteur ou préfixe de chaîne différent) ; la sortie reste celle de la ligne sans note
    sortie_un(etablissable, compilee, Rs, g, J), texte_non_non(T), raison_de(J, R), assertion(R == T).
test(une_note_en_chaine_bien_formee_est_une_note, [forall(member(Fa, [f, g]))]) :-
    % § 5 ter, note mal formée : la forme chaîne d'une note bien formée est exactement « renforcee(R) »
    sortie_un(etablissable, compilee, ["renforcee(r_essai)"], Fa, J), raison_de(J, R),
    (   Fa == f -> texte_oui_oui("r_essai", T) ; texte_non_oui("r_essai", T) ), assertion(R == T).
test(une_note_mal_formee_leve_une_erreur_et_n_est_jamais_ignoree, [forall(( note_mal_formee(M), member(Fa, [f, g]) ))]) :-
    % § 5 ter : toute raison de foncteur ou de préfixe « renforcee » qui n'est pas renforcee(R), R atome non vide, lève une erreur ;
    % jamais un texte (ni celui de la ligne sans note, ni un texte renforcé). Seule ou parmi d'autres raisons, quelle que soit la place.
    forall(member(Rs, [[M], [renforcee(r_essai), M], [M, renforcee(r_essai)], [lemme_corrige(a, b, c), M]]),
           (   verdict(sortie_un(etablissable, compilee, Rs, Fa, _), V),
               (   V = exception(error(domain_error(note_renforcee, _), _)) -> true
               ;   format(user_error, "note mal formée ~q (famille ~w, raisons ~q) : pas d'erreur (~q)~n", [M, Fa, Rs, V]), fail ) )).
test(des_regles_en_double_ne_sont_citees_qu_une_fois, [forall(member(Fa, [f, g]))]) :-
    % § 5 ter : « triées, sans doublon »
    sortie_un(etablissable, compilee, [renforcee(a_regle), renforcee(a_regle)], Fa, J1), raison_de(J1, R1),
    (   Fa == f -> texte_oui_oui("a_regle", T1) ; texte_non_oui("a_regle", T1) ), assertion(R1 == T1),
    sortie_un(etablissable, compilee, [renforcee(b_regle), renforcee(a_regle), renforcee(b_regle), renforcee(a_regle)], Fa, J2),
    raison_de(J2, R2),
    findall(T, ( liste_de_regles([a_regle, b_regle], L), ( Fa == f -> texte_oui_oui(L, T) ; texte_non_oui(L, T) ) ), Admis),
    assertion(memberchk(R2, Admis)).
test(un_autre_statut_n_a_pas_le_texte_renforce, [forall(( member(St, [conditionnel, candidat, rejete_par_le_verificateur, suffisante_ecartee,
                                                                         contradictoire, non_certifie, suffisante_mal_formee]),
                                                         member(Fa, [f, g]) ))]) :-
    % L1 ne parle que d'un code etablissable ; pour les autres statuts la note ne change pas la raison (R4 : les autres statuts suivent les
    % règles actuelles, inchangées) : lecture de la spécification, voir « Ambiguïtés » du rapport
    sortie_un(St, compilee, [renforcee(r_essai)], Fa, J1), sortie_un(St, compilee, [], Fa, J0),
    raison_de(J1, R1), raison_de(J0, R0), assertion(R1 == R0),
    assertion(\+ sub_string(R1, _, _, _, "renforc")), assertion(\+ sub_string(R1, _, _, _, "F-28")).

:- end_tests(l1_notes).

% ================================================================================================================================
% L1 : exploitabilite/7, « l'ancienne interface sans les causes », lève une erreur pour un code etablissable (§ 5 ter, « Note mal formée »)
% Interface employée : sortie_noyau:exploitabilite(+Statut, +Hypotheses, +StatutDeCompilation, +CodeComplet, +DocumentComplet, +Usage, -Expl),
% nommée par la spécification (non exportée : appel qualifié). Le témoin (statut conditionnel, mêmes arguments) garde les arguments
% corrects : sans lui, une erreur de forme d'argument passerait pour l'erreur attendue.
%   Mutations tuées : exploitabilite/7 qui rend encore un texte pour etablissable (l'ancien « famille non justifiée », faux pour un code
%   renforcé d'une famille justifiée) ; qui échoue sans erreur ; qui lève pour tous les statuts.
% ================================================================================================================================

:- begin_tests(l1_exploitabilite7).

test(le_temoin_conditionnel_reste_calcule, [forall(member(Usage, ["normal", "tests"]))]) :-
    sortie_noyau:exploitabilite(conditionnel, [], compilee, true, true, Usage, E),
    lire(E, [exploitable], X), assertion(X == false).
test(le_temoin_etabli_reste_calcule) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "normal", E),
    lire(E, [exploitable], X), assertion(X == true).
test(etablissable_leve_une_erreur_sans_les_causes, [forall(member(Usage, ["normal", "tests"]))]) :-
    verdict(sortie_noyau:exploitabilite(etablissable, [], compilee, true, true, Usage, _), V),
    assertion(V = exception(_)).
test(etablissable_d_un_document_incomplet_leve_aussi, [forall(member(Cc-Dc, [(true-false), (false-true), (false-false)]))]) :-
    verdict(sortie_noyau:exploitabilite(etablissable, [], compilee, Cc, Dc, "normal", _), V),
    assertion(V = exception(_)).

:- end_tests(l1_exploitabilite7).

% ================================================================================================================================
% Le plafond du statut (codage:plafond_de_renforcement/3, R4 bis) lit la même note : une note mal formée lève une erreur sous ses deux formes
% (§ 5 ter : « partout où la note est lue »). Le témoin : une note bien formée plafonne.
% ================================================================================================================================

:- begin_tests(plafond_note_mal_formee).

test(le_temoin_note_bien_formee_plafonne) :-
    codage:plafond_de_renforcement([renforcee(r_essai)], etabli, S), assertion(S == etablissable),
    codage:plafond_de_renforcement(["renforcee(r_essai)"], etabli, S2), assertion(S2 == etablissable).
test(une_note_mal_formee_leve_une_erreur, [forall(note_mal_formee(M))]) :-
    forall(member(Rs, [[M], [renforcee(r_essai), M], [lemme_corrige(a, b, c), M]]),
           (   verdict(codage:plafond_de_renforcement(Rs, etabli, _), V),
               (   V = exception(error(domain_error(note_renforcee, _), _)) -> true
               ;   format(user_error, "plafond : note mal formée ~q (raisons ~q) : pas d'erreur (~q)~n", [M, Rs, V]), fail ) )).

:- end_tests(plafond_note_mal_formee).

% ================================================================================================================================
% L1 : aucun autre champ ne change
%   Mutations tuées : une raison de compilation réécrite ; un champ voisin touché (exploitable, qualification, preuves, usage, hypothèses,
%   raisons_non_etablissement, complet) ; la famille lue ailleurs que dans l'index ; le statut du code modifié par la sortie.
% ================================================================================================================================

hors_raisons(J0, J) :-
    del_dict(exploitabilite, J0, E0, J1), del_dict(raison, E0, _, E),
    del_dict(compilation, J1, C0, J2), del_dict(raisons, C0, _, C),
    J = J2.put(exploitabilite, E).put(compilation, C).

:- begin_tests(l1_autres_champs).

test(avec_et_sans_note_famille_non_justifiee_seules_les_raisons_different) :-
    sortie_un(etablissable, compilee, [], g, J0), sortie_un(etablissable, compilee, [renforcee(r_essai)], g, J1),
    hors_raisons(J0, A0), hors_raisons(J1, A1), assertion(A0 =@= A1),
    raison_de(J0, R0), raison_de(J1, R1), assertion(R0 \== R1).
test(les_cles_du_document_sont_les_memes, [forall(member(Fa, [f, g]))]) :-
    sortie_un(etablissable, compilee, [renforcee(r_essai)], Fa, J1), sortie_un(etablissable, compilee, [renforcee(autre)], g, J0),
    dict_pairs(J1, _, P1), dict_pairs(J0, _, P0), pairs_keys(P1, K1), pairs_keys(P0, K0), assertion(K1 == K0),
    lire(J1, [exploitabilite], E1), lire(J0, [exploitabilite], E0),
    dict_pairs(E1, _, EP1), dict_pairs(E0, _, EP0), pairs_keys(EP1, EK1), pairs_keys(EP0, EK0), assertion(EK1 == EK0).
test(famille_justifiee_ou_non_seuls_la_raison_et_la_famille_different) :-
    % les deux lignes sont renforcées : on ne compare pas à une ligne sans note (qui, famille justifiée, serait etabli)
    sortie_un(etablissable, compilee, [renforcee(r_essai)], g, J0), sortie_un(etablissable, compilee, [renforcee(r_essai)], f, J1),
    lire(J0, [qualification, famille_justifiee], F0), lire(J1, [qualification, famille_justifiee], F1),
    assertion(F0 == false), assertion(F1 == true),
    sans_famille_et_raison(J0, A0), sans_famille_et_raison(J1, A1), assertion(A0 =@= A1).
test(le_statut_de_compilation_est_publie_sans_changement, [forall(member(Fa, [f, g]))]) :-
    sortie_un(etablissable, compilee, [renforcee(r_essai)], Fa, J), lire(J, [compilation, statut], S), texte(S, T),
    assertion(T == "compilee").

sans_famille_et_raison(J0, J) :-
    del_dict(exploitabilite, J0, E0, J1), del_dict(raison, E0, _, E),
    del_dict(qualification, J1, Q0, J2), del_dict(famille_justifiee, Q0, _, Q),
    J = J2.put(exploitabilite, E).put(qualification, Q).

:- end_tests(l1_autres_champs).

% ================================================================================================================================
% L1 : invariance sans note. Sans note renforcee, la sortie est celle de la référence figée 1.1 (hors champs ajoutés par la 1.2 : usage,
% appui_lexical) : la raison d'exploitabilité est exactement l'ancienne, pour tous les statuts, familles et raisons de compilation.
% Le cas (etablissable, famille justifiée, sans note) est exclu : c'est l'erreur du tableau, non un texte (voir l1_tableau).
%   Mutations tuées : un texte « etablissable » réécrit pour toute ligne (même sans note) ; un autre statut dont la raison change ; un champ
%   voisin modifié ; la raison de compilation des lignes partielles ; une erreur levée à tort pour une famille justifiée non etablissable.
% ================================================================================================================================

:- dynamic ref_chargee/0.
empreinte_ref_1_1('50b31e0689837c053a58545e6f1a6cbc5b01cbaf465f8f5c2d424faf099662dc').

fichier_ref(F) :- dossier_des_tests(D), absolute_file_name('references/sortie_noyau_1_1.pl.ref', F, [relative_to(D)]).

controler_ref(F) :-
    fichier_ref(F),
    (   exists_file(F) -> true
    ;   throw(error(existence_error(file, F), context(controler_ref/1, 'référence 1.1 figée absente : le groupe ne peut pas être sauté')))
    ),
    crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]), empreinte_ref_1_1(Attendue),
    (   atom_string(HA, H), HA == Attendue -> true
    ;   throw(error(domain_error(empreinte_attendue(Attendue), H), context(controler_ref/1, 'référence 1.1 figée altérée')))
    ).

% la copie figée appelle codage:famille_justifiee/1 (la famille de l'index), qui n'existe plus depuis la 1.9 : un adaptateur explicite la
% pose (familles_d_essai.pl) ; le fichier figé et son empreinte sont inchangés
charger_ref :-
    familles_d_essai:adaptateur_des_copies_figees,
    (   ref_chargee -> true
    ;   controler_ref(F), dossier_des_tests(D),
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

% retire de la sortie les champs ajoutés par la 1.2 (usage, appui_lexical)
% et le `rang` des preuves ajouté par la 1.7 (usage.rang part avec usage)
% retire aussi les champs ajoutés par la 1.3 (F-27, découplage de Q_n) : complet_diagnostic et satisfaction.necessaire_etat ;
% hors interruption d'un lot de nécessaires, ils valent true et "calculee" ou "absente", et le reste de la sortie est inchangé.
sans_ajouts(J0, J) :-
    ( del_dict(usage, J0, _, J1a) -> true ; J1a = J0 ),
    sans_ajouts_1_3(J1a, J1),
    lire(J1, [satisfaction, preuves], Ps0), maplist(sans_al_preuve, Ps0, Ps),
    lire(J1, [satisfaction], S0), put_dict(preuves, S0, Ps, S), put_dict(satisfaction, J1, S, J).
sans_ajouts_1_3(J0, J) :-
    del_dict(complet_diagnostic, J0, CD, J1), CD == true,
    get_dict(satisfaction, J1, S0), del_dict(necessaire_etat, S0, NE, S1), memberchk(NE, ["calculee", "absente"]),
    put_dict(satisfaction, J1, S1, J).
sans_al_preuve(P0, P) :-
    ( del_dict(appui_lexical, P0, _, P1) -> true ; P1 = P0 ),
    ( del_dict(rang, P1, R, P) -> assertion(R == 1) ; P = P1 ).       % 1.7 (deux rangs) : ajouté aux preuves ; 1 sans second rang

compilation_sans_note(compilee, []).
compilation_sans_note(compilee, [lemme_corrige(a, b, c)]).
compilation_sans_note(compilee, [gerondif_non_reecrit(patient_possible)]).
compilation_sans_note(partielle, [personne_heritee_non_liee]).
compilation_sans_note(partielle, [non_couvert(mot), lemme_corrige(a, b, c)]).
compilation_sans_note(non_prise_en_charge, [construction_negative(non)]).

cas_sans_note(St, CS, Rs, Fa) :-
    statut_de_code(St), member(Fa, [f, g]), compilation_sans_note(CS, Rs),
    \+ ( St == etablissable, Fa == f ).

:- begin_tests(l1_invariance, [setup(charger_ref)]).

test(sans_note_la_sortie_est_celle_de_la_reference_1_1, [forall(cas_sans_note(St, CS, Rs, Fa))]) :-
    sortie_un(sortie_noyau, St, CS, Rs, Fa, J), sortie_un(sortie_noyau_ref_limites, St, CS, Rs, Fa, JR),
    sans_ajouts(J, J1),
    (   J1 =@= JR -> true
    ;   raison_de(J, R), raison_de(JR, RR),
        format(user_error, "cas ~w ~w ~w ~w : raison ~q, référence ~q~n", [St, CS, Rs, Fa, R, RR]), fail ).
test(la_raison_d_un_etablissable_sans_note_et_famille_non_justifiee_est_l_ancienne, [forall(compilation_sans_note(CS, Rs))]) :-
    sortie_un(etablissable, CS, Rs, g, J), raison_de(J, R),
    texte_non_non(T), assertion(R == T).
test(un_etabli_famille_justifiee_garde_sa_raison_sans_erreur) :-
    % le témoin du plafond : sans note, famille justifiée, statut etabli : aucune erreur, la raison de la référence
    sortie_un(etabli, compilee, [], f, J), sortie_un(sortie_noyau_ref_limites, etabli, compilee, [], f, JR),
    raison_de(J, R), raison_de(JR, RR), assertion(R == RR).
test(un_lot_melange_est_celui_de_la_reference) :-
    % plusieurs codes dans un même document : la note d'une ligne ne contamine pas la ligne sans note voisine
    Cas = [cas(n_1, etabli, compilee, [], f), cas(n_2, etablissable, compilee, [], g), cas(n_3, conditionnel, compilee, [], g),
           cas(n_4, candidat, partielle, [personne_heritee_non_liee], f), cas(n_5, etablissable, partielle, [non_couvert(mot)], g)],
    sortie_de(sortie_noyau, Cas, Js), sortie_de(sortie_noyau_ref_limites, Cas, JsR),
    maplist(sans_ajouts, Js, Js1), assertion(Js1 =@= JsR).
test(un_lot_melange_avec_une_note_ne_contamine_pas_les_voisins) :-
    Cas = [cas(n_1, etablissable, compilee, [renforcee(r_essai)], g), cas(n_2, etablissable, compilee, [], g),
           cas(n_3, etablissable, compilee, [renforcee(r_essai)], f), cas(n_4, etabli, compilee, [], f)],
    sortie_de(sortie_noyau, Cas, [J1, J2, J3, J4]), sortie_de(sortie_noyau_ref_limites, [cas(n_4, etabli, compilee, [], f)], [JR4]),
    raison_de(J1, R1), raison_de(J2, R2), raison_de(J3, R3),
    texte_non_oui("r_essai", T1), texte_non_non(T2), texte_oui_oui("r_essai", T3),
    assertion(R1 == T1), assertion(R2 == T2), assertion(R3 == T3),
    sans_ajouts(J4, J4s), assertion(J4s =@= JR4).

:- end_tests(l1_invariance).

% ================================================================================================================================
% L1 : propriété générale (graine). Le code tiré : famille f (justifiée) ou g, un sous-ensemble NON vide de règles (sans doublon), des notes
% d'analyse mêlées, dans un ordre quelconque ; le texte attendu vient du tableau et du tri des règles, calculés ici.
%   Mutations tuées : celles de l1_tableau et l1_notes, sur des entrées tirées (ordre, mélange, nombre de règles de 1 à 4).
% ================================================================================================================================

regles_pool([a_regle, b_regle, c_regle, d_regle]).
autres_notes([lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), gerondif_non_reecrit(perte([x]))]).

tirer_cas_l1(Fa, Rs, Regles) :-
    regles_pool(Pool), autres_notes(Ns),
    random_member(Fa, [f, g]),
    random_permutation(Pool, Perm), random_between(1, 4, K), length(Pre, K), append(Pre, _, Perm), Regles0 = Pre,
    sort(Regles0, Regles),                                 % l'ordre attendu
    findall(renforcee(R), member(R, Pre), Nr),
    random_between(0, 3, KN), length(PreN, KN), random_permutation(Ns, NsP), append(PreN, _, NsP),
    append(Nr, PreN, T0), random_permutation(T0, Rs).

:- begin_tests(l1_propriete).

test(la_raison_suit_le_tableau_sur_des_cas_tires) :-
    graine_annoncee(G), set_random(seed(G)), nombre_de_cas(N),
    forall(between(1, N, I),
           ( tirer_cas_l1(Fa, Rs, Regles),
             sortie_un(etablissable, compilee, Rs, Fa, J), raison_de(J, R), exploitable_de(J, E),
             findall(T, ( liste_de_regles(Regles, L), ( Fa == f -> texte_oui_oui(L, T) ; texte_non_oui(L, T) ) ), Admis),
             (   memberchk(R, Admis), E == false -> true
             ;   format(user_error, "cas ~d (graine ~d) : famille ~w, raisons ~q : raison ~q, attendu l'un de ~q, exploitable ~q~n",
                        [I, G, Fa, Rs, R, Admis, E]), fail ) )).
test(sans_note_sur_des_cas_tires_la_raison_est_l_ancienne) :-
    graine_annoncee(G), set_random(seed(G)), nombre_de_cas(N), autres_notes(Ns),
    forall(between(1, N, I),
           ( random_member(Fa, [g]), random_between(0, 3, K), length(Pre, K), random_permutation(Ns, NsP), append(Pre, _, NsP),
             sortie_un(etablissable, compilee, Pre, Fa, J), raison_de(J, R), texte_non_non(T),
             (   R == T -> true
             ;   format(user_error, "cas ~d (graine ~d) : notes ~q : raison ~q~n", [I, G, Pre, R]), fail ) )).

:- end_tests(l1_propriete).

% ================================================================================================================================
% L2 : renforcement:part_compilee/2
%   Mutations tuées : un prédicat absent ; la part renforcée rendue pour une autre note ; la règle seule rendue (sans liste) ; les règles non
%   triées (ordre des raisons, ordre de l'insertion) ; un doublon de règle ; l'erreur de type remplacée par un échec ou par « equivalente » ;
%   un choix résiduel (deux solutions : un compte double) ; une raison bloquante prise pour une note ; une note imbriquée ou voisine
%   (non_renforcee(x), renforcee/0, renforcee/2) prise pour la note.
% ================================================================================================================================

part(Raisons, Part) :- findall(P, renforcement:part_compilee(Raisons, P), Ps), Ps = [Part].

:- begin_tests(l2_part).

test(sans_raison_equivalente) :- part([], P), assertion(P == equivalente).
test(autres_notes_equivalente, [forall(member(Rs, [[lemme_corrige(a, b, c)], [gerondif_non_reecrit(patient_possible)],
                                                   [lemme_corrige(a, b, c), gerondif_non_reecrit(perte([x]))]]))]) :-
    part(Rs, P), assertion(P == equivalente).
test(une_raison_bloquante_n_est_pas_une_note, [forall(member(R, [personne_heritee_non_liee, non_couvert(mot), difference_non_lue,
                                                               construction_modale(possible), construction_negative(non)]))]) :-
    part([R], P), assertion(P == equivalente).
test(une_note_renforcee_donne_la_part_renforcee_avec_sa_regle, [forall(member(R, [r_essai, autre_regle, x]))]) :-
    part([renforcee(R)], P), assertion(P == renforcee([R])).
test(la_note_est_lue_parmi_d_autres_raisons) :-
    part([lemme_corrige(a, b, c), renforcee(r_essai), personne_heritee_non_liee], P), assertion(P == renforcee([r_essai])).
test(plusieurs_notes_regles_triees, [forall(member(Rs, [[renforcee(b_regle), renforcee(a_regle)], [renforcee(a_regle), renforcee(b_regle)]]))]) :-
    part(Rs, P), assertion(P == renforcee([a_regle, b_regle])).
test(trois_regles_triees_malgre_des_notes_intercalees) :-
    part([renforcee(c_regle), lemme_corrige(a, b, c), renforcee(a_regle), renforcee(b_regle)], P),
    assertion(P == renforcee([a_regle, b_regle, c_regle])).
test(une_raison_voisine_n_est_pas_la_note, [forall(member(Rs, [[non_renforcee(r_essai)], ["non_renforcee(r_essai)"], [[renforcee(r_essai)]],
                                                              [f(renforcee(r_essai))]]))]) :-
    part(Rs, P), assertion(P == equivalente).
test(une_note_en_chaine_bien_formee_est_une_note) :-
    part(["renforcee(r_essai)"], P1), assertion(P1 == renforcee([r_essai])),
    part([lemme_corrige(a, b, c), "renforcee(b_regle)", renforcee(a_regle)], P2), assertion(P2 == renforcee([a_regle, b_regle])).
test(une_note_mal_formee_leve_une_erreur_jamais_equivalente_ni_ignoree, [forall(note_mal_formee(M))]) :-
    % § 5 ter : seule, ou parmi des notes bien formées et d'autres raisons, quelle que soit la place
    forall(member(Rs, [[M], [renforcee(r_essai), M], [M, renforcee(r_essai)], [lemme_corrige(a, b, c), M, personne_heritee_non_liee]]),
           (   verdict(renforcement:part_compilee(Rs, _), V),
               (   V = exception(error(domain_error(note_renforcee, _), _)) -> true
               ;   format(user_error, "note mal formée ~q (raisons ~q) : pas d'erreur (~q)~n", [M, Rs, V]), fail ) )).
test(des_regles_en_double_donnent_une_regle, [forall(member(Rs-Att, [([renforcee(a_regle), renforcee(a_regle)], [a_regle]),
                                                                    ([renforcee(b_regle), renforcee(a_regle), renforcee(b_regle)], [a_regle, b_regle]),
                                                                    ([renforcee(a_regle), lemme_corrige(a, b, c), renforcee(a_regle), renforcee(a_regle)], [a_regle]),
                                                                    ([renforcee(a_regle), "renforcee(a_regle)"], [a_regle])]))]) :-
    part(Rs, P), assertion(P == renforcee(Att)).
test(une_seule_solution, [forall(member(Rs, [[], [renforcee(a_regle)], [renforcee(b_regle), renforcee(a_regle)], [lemme_corrige(a, b, c)]]))]) :-
    findall(P, renforcement:part_compilee(Rs, P), Ps), assertion(length(Ps, 1)).
test(des_raisons_qui_ne_sont_pas_une_liste_sont_une_erreur_de_type, [forall(member(X, [foo, 3, "chaine", f(x), renforcee(r_essai), [a|foo]]))]) :-
    verdict(renforcement:part_compilee(X, _), V),
    assertion(V = exception(error(type_error(list, _), _))).
test(des_raisons_non_instanciees_sont_une_erreur, [forall(member(X, [_, [renforcee(a)|_]]))]) :-
    % limite : une variable ou une liste partielle n'est pas une liste ; la nature de l'erreur (instanciation ou type) n'est pas fixée
    verdict(renforcement:part_compilee(X, _), V), assertion(V = exception(error(_, _))).
test(l_erreur_n_est_ni_un_echec_ni_une_part, [forall(member(X, [foo, 3, "chaine"]))]) :-
    verdict(renforcement:part_compilee(X, _), V), assertion(V \== echec), assertion(V \== ok).
test(la_part_donnee_est_verifiee, [forall(member(Rs-Faux, [([], renforcee([])), ([renforcee(a)], equivalente), ([lemme_corrige(a, b, c)], renforcee([a]))]))]) :-
    % la sortie est liée en entrée : une mauvaise part ne s'unifie pas (l'implémentation ne doit pas rendre un résultat quelconque)
    \+ renforcement:part_compilee(Rs, Faux).

% propriété générale (graine) : la part se calcule d'après les notes seules, ni l'ordre ni les raisons bloquantes n'y entrent
test(propriete_sur_des_raisons_tirees) :-
    graine_annoncee(G), set_random(seed(G)), nombre_de_cas(N),
    regles_pool(Pool), autres_notes(Ns),
    Bloquantes = [personne_heritee_non_liee, non_couvert(mot), difference_non_lue, coordination_non_resolue([a, b]), defaut_de_ressource(id_1)],
    forall(between(1, N, I),
           ( random_between(0, 4, K), random_permutation(Pool, Perm), length(Pre, K), append(Pre, _, Perm),
             findall(renforcee(R), member(R, Pre), Nr0), ( Pre = [D|_], random_between(0, 1, 1) -> Nr = [renforcee(D)|Nr0] ; Nr = Nr0 ),
             random_between(0, 3, KN), length(PreN, KN), random_permutation(Ns, NsP), append(PreN, _, NsP),
             random_between(0, 2, KB), length(PreB, KB), random_permutation(Bloquantes, BP), append(PreB, _, BP),
             append([Nr, PreN, PreB], T0), random_permutation(T0, Rs),
             (   Pre == [] -> Attendu = equivalente ; sort(Pre, Tries), Attendu = renforcee(Tries) ),
             (   part(Rs, Part), Part == Attendu -> true
             ;   format(user_error, "cas ~d (graine ~d) : raisons ~q : attendu ~q~n", [I, G, Rs, Attendu]), fail ) )).

:- end_tests(l2_part).

% ================================================================================================================================
% L2 : les comptes d'un outil (comptes_de_compilee/2) s'accordent avec la part de chaque ligne (« par le même prédicat »)
%   Mutations tuées : un compte qui lit les notes par un autre critère que part_compilee/2 (note seulement en tête ; note d'une autre
%   famille de raisons ; ligne non compilee comptée) ; un statut autre que compilee compté ; une langue inventée ou manquante ; le compte
%   par règle qui ne suit pas la part ; le total des deux parts différent du nombre de lignes compilee.
% ================================================================================================================================

compilation_tiree(I, Langue, Regles0, c(N, Langue, St, Rs, Regles0)) :-
    format(atom(N), 'n_~d', [I]),
    random_member(St, [compilee, compilee, compilee, partielle, non_prise_en_charge, invalide]),
    autres_notes(Ns), random_between(0, 2, KN), length(PreN, KN), random_permutation(Ns, NsP), append(PreN, _, NsP),
    findall(renforcee(R), member(R, Regles0), Nr), append(Nr, PreN, T0), random_permutation(T0, Rs).

compilation_de(c(N, L, St, Rs, _), compilation(N, L, classe, aucune, aucune, St, Rs, f)).

:- begin_tests(l2_comptes).

test(les_comptes_suivent_la_part_de_chaque_ligne_sur_des_lignes_tirees) :-
    graine_annoncee(G), set_random(seed(G)), nombre_de_cas(N0), N is max(10, N0 // 2),
    regles_pool(Pool),
    findall(C, ( between(1, N, I), random_member(L, [en, fr]), random_between(0, 1, K), length(Pre, K),
                 random_permutation(Pool, Perm), append(Pre, _, Perm), compilation_tiree(I, L, Pre, C) ), Cs),
    maplist(compilation_de, Cs, Compilations),
    renforcement:comptes_de_compilee(Compilations, comptes(Eqs, Res, PRs)),
    forall(member(L, [en, fr]),
           ( aggregate_all(count, ( member(compilation(_, L, _, _, _, compilee, Rs, _), Compilations),
                                    renforcement:part_compilee(Rs, equivalente) ), AttEq),
             aggregate_all(count, ( member(compilation(_, L, _, _, _, compilee, Rs, _), Compilations),
                                    renforcement:part_compilee(Rs, renforcee(_)) ), AttRe),
             ( memberchk(L-Eq, Eqs) -> true ; Eq = 0 ), ( memberchk(L-Re, Res) -> true ; Re = 0 ),
             (   Eq =:= AttEq, Re =:= AttRe -> true
             ;   format(user_error, "langue ~w (graine ~d) : comptes ~w/~w, part_compilee ~w/~w~n", [L, G, Eq, Re, AttEq, AttRe]), fail ),
             forall(member(R, Pool),
                    ( aggregate_all(count, ( member(compilation(_, L, _, _, _, compilee, Rs, _), Compilations),
                                             renforcement:part_compilee(Rs, renforcee(Rg)), memberchk(R, Rg) ), AttR),
                      ( memberchk(R-L-NR, PRs) -> true ; NR = 0 ),
                      (   NR =:= AttR -> true
                      ;   format(user_error, "règle ~w, langue ~w (graine ~d) : compte ~w, part_compilee ~w~n", [R, L, G, NR, AttR]), fail ) )) )).
test(une_ligne_a_deux_regles_est_une_seule_ligne_renforcee) :-
    renforcement:comptes_de_compilee([compilation('A1', en, classe, aucune, aucune, compilee, [renforcee(b_regle), renforcee(a_regle)], f)],
                                     comptes(Eqs, Res, _)),
    ( memberchk(en-Eq, Eqs) -> true ; Eq = 0 ), ( memberchk(en-Re, Res) -> true ; Re = 0 ),
    assertion(Eq == 0), assertion(Re == 1),
    renforcement:part_compilee([renforcee(b_regle), renforcee(a_regle)], P), assertion(P == renforcee([a_regle, b_regle])).
test(une_ligne_non_compilee_avec_la_note_n_est_pas_comptee_compilee) :-
    renforcement:comptes_de_compilee([compilation('A1', en, classe, aucune, aucune, partielle, [renforcee(a_regle), personne_heritee_non_liee], f)],
                                     comptes(Eqs, Res, PRs)),
    ( memberchk(en-Eq, Eqs) -> true ; Eq = 0 ), ( memberchk(en-Re, Res) -> true ; Re = 0 ),
    assertion(Eq == 0), assertion(Re == 0), assertion(\+ memberchk(a_regle-en-_, PRs) ; memberchk(a_regle-en-0, PRs)).

:- end_tests(l2_comptes).

% ================================================================================================================================
% L2 : les outils. compiler_tout.pl (processus sur une COPIE de la base : liens symboliques, la base n'est jamais écrite), puis un
% inventaire statique (heuristique de source, déclarée) des outils Prolog qui écrivent un compte de « compilee ».
%   Mutations tuées : un outil qui n'affiche pas la part renforcée quand elle est nulle ; qui ne distingue pas les langues ; qui ne donne
%   plus les comptes par statut (R6) ; dont les deux parts ne somment pas le compte « compilee » de la liste des statuts ; qui n'écrit
%   pas le total (L2 : « avec le total ») ; un nouvel outil de comptes qui compte « compilee » sans passer par renforcement.
% ================================================================================================================================

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    ( directory_file_path(B, 'definitions_index.qlf', D1), exists_file(D1) ; directory_file_path(B, 'definitions_index.pl', D2), exists_file(D2) ),
    !.
outil_disponible :- base_disponible, fichier_du_depot('outils/requetes/compiler_tout.pl', F), exists_file(F).

racine_du_depot(R) :- dossier_des_tests(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).
fichier_du_depot(Rel, Abs) :- racine_du_depot(R), directory_file_path(R, Rel, Abs).

copie_par_liens(Base, Copie) :-
    tmp_file(renforcement_limites, Copie), make_directory_path(Copie),
    directory_files(Base, Fs),
    forall(( member(F, Fs), F \== '.', F \== '..', \+ ecrit_par_l_outil(F) ),
           ( directory_file_path(Base, F, Src), directory_file_path(Copie, F, Dst), link_file(Src, Dst, symbolic) )).
ecrit_par_l_outil('requetes_index.pl').
ecrit_par_l_outil('requetes_index.qlf').
ecrit_par_l_outil('requetes_index.code.empreinte').
ecrit_par_l_outil('requetes_index.defauts.tsv').

lancer_compiler_tout(Copie, Limite, Err) :-
    fichier_du_depot('outils/requetes/compiler_tout.pl', F),
    directory_file_path(Copie, 'defauts_ressource.pl', Registre),
    (   exists_file(Registre) -> Opts = [] ; Opts = ['--sans-registre'] ),
    append([[F, Copie, Limite], Opts], Args),
    setup_call_cleanup(
        process_create(path(swipl), Args, [stdout(null), stderr(pipe(E)), process(Pid), environment(['LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, Exit) ),
        close(E)),
    (   Exit == exit(0) -> true ; throw(error(compiler_tout_a_echoue(Exit, Err), _)) ).

% les jetons d'une ligne ; l'entier qui PRÉCÈDE immédiatement un mot (« 3 equivalentes », « 0 renforcees ») : le format n'est pas fixé par
% la spécification, on lit les comptes par le mot qui les suit, jamais par leur rang
jetons_de(Ligne, Js) :-
    split_string(Ligne, " \t:;,()[]{}%=", "", Js0), exclude(==(""), Js0, Js).
entiers_de(Ligne, Ns) :-
    jetons_de(Ligne, Js), findall(N, ( member(J, Js), number_string(N, J), integer(N) ), Ns).
compte_avant(Ligne, Prefixe, N) :-
    jetons_de(Ligne, Js), string_lower(Prefixe, P),
    nth1(I, Js, J), number_string(N, J), integer(N), I1 is I + 1, nth1(I1, Js, Mot), string_lower(Mot, M), sub_string(M, 0, _, _, P), !.
ligne_de_langue(Lignes, L, Ligne) :-
    format(string(Marque), "(~w)", [L]),
    member(Ligne, Lignes), string_lower(Ligne, M), sub_string(M, _, _, _, "compilee"), sub_string(Ligne, _, _, _, Marque), !.
% le compte « compilee » de la ligne des statuts : « [compilee-6,non_prise_en_charge-12,…] »
compte_par_statut(Lignes, N) :-
    member(L, Lignes), sub_string(L, B, _, _, "compilee-"), B2 is B + 9, sub_string(L, B2, _, 0, Reste),
    split_string(Reste, ",]", "", [Chiffres|_]), number_string(N, Chiffres), !.

:- begin_tests(l2_outils).

test(compiler_tout_affiche_les_deux_parts_par_langue_avec_le_total_registre_vide, [condition(outil_disponible)]) :-
    getenv('OEDIPAMAAS_BASE', Base),
    findall(R, renforcement:regle_de_renforcement(R, _, _), Rs0), assertion(Rs0 == []),   % le registre vide : l'état de l'introduction
    copie_par_liens(Base, Copie),
    setup_call_cleanup(true, controler_sortie_de_l_outil(Copie), delete_directory_and_contents(Copie)).

controler_sortie_de_l_outil(Copie) :-
    lancer_compiler_tout(Copie, '40', Err),
    split_string(Err, "\n", "", Lignes),
    % R6 : les comptes par statut restent écrits ; L2 : une ligne par langue, avec les deux parts (la renforcée nulle comprise)
    assertion(compte_par_statut(Lignes, _)),
    compte_par_statut(Lignes, Total),
    forall(member(L, [en, fr]),
           ( ligne_de_langue(Lignes, L, Ligne),
             assertion(compte_avant(Ligne, "equivalent", _)),
             assertion(compte_avant(Ligne, "renforc", 0)) )),
    % les deux parts de chaque langue somment le compte « compilee » des statuts (aucune ligne n'est perdue ni comptée deux fois)
    findall(S, ( member(L, [en, fr]), ligne_de_langue(Lignes, L, Li), compte_avant(Li, "equivalent", Eq), compte_avant(Li, "renforc", Re),
                 S is Eq + Re ), Ss),
    sum_list(Ss, Somme), assertion(Somme =:= Total),
    % L2 : « avec le total » : le total est dit, par langue (le mot « total » sur la ligne de la langue, avec la somme des deux parts) ou
    % pour l'ensemble (une ligne « compilee » qui dit « total » avec le compte des statuts). Lecture de « avec le total » : voir « Ambiguïtés »
    forall(member(L, [en, fr]),
           ( ligne_de_langue(Lignes, L, Ligne), compte_avant(Ligne, "equivalent", Eq), compte_avant(Ligne, "renforc", Re), TL is Eq + Re,
             entiers_de(Ligne, Ns), string_lower(Ligne, M),
             (   sub_string(M, _, _, _, "total"), memberchk(TL, Ns) -> true
             ;   assertion(( member(LT, Lignes), string_lower(LT, MT), sub_string(MT, _, _, _, "compilee"), sub_string(MT, _, _, _, "total"),
                             entiers_de(LT, NT), memberchk(Total, NT) )) ) )).

:- end_tests(l2_outils).

% --- l'inventaire statique : outils/*.pl (hors tests) qui écrivent un compte de « compilee » -------------------------------------
% Heuristique, déclarée : une ligne de code (hors commentaire %) qui contient « format( » et « compilee » (hors « requete_compilee », le
% format de l'index) est un outil qui publie un compte de « compilee ». Un tel fichier doit passer par renforcement:part_compilee/2 ou
% renforcement:comptes_de_compilee/2. L'outil de comptes connu (compiler_tout.pl) doit y passer, quoi qu'il écrive.

fichiers_prolog_des_outils(Fs) :-
    fichier_du_depot('outils', Dir),
    findall(F, directory_member(Dir, F, [recursive(true), extensions([pl])]), Fs0), sort(Fs0, Fs).

ligne_de_compte(Ligne) :-
    split_string(Ligne, "", " \t", [L1]), \+ sub_string(L1, 0, _, _, "%"), sub_string(L1, _, _, _, "format("),
    sub_string(L1, B, _, _, "compilee"),
    \+ ( B >= 7, B7 is B - 7, sub_string(L1, B7, 7, _, "requete") ), !.

outil_qui_compte(F) :-
    read_file_to_string(F, S, [encoding(utf8)]), split_string(S, "\n", "", Ls), member(L, Ls), ligne_de_compte(L), !.
passe_par_renforcement(F) :-
    read_file_to_string(F, S, [encoding(utf8)]),
    (   sub_string(S, _, _, _, "part_compilee") ; sub_string(S, _, _, _, "comptes_de_compilee") ), !.

:- begin_tests(l2_inventaire).

test(compiler_tout_passe_par_renforcement) :-
    fichier_du_depot('outils/requetes/compiler_tout.pl', F), assertion(exists_file(F)), assertion(passe_par_renforcement(F)).
test(tout_outil_prolog_qui_ecrit_un_compte_de_compilee_passe_par_renforcement) :-
    fichiers_prolog_des_outils(Fs), assertion(Fs \== []),
    findall(F, ( member(F, Fs), outil_qui_compte(F), \+ passe_par_renforcement(F) ), Mauvais),
    (   Mauvais == [] -> true ; format(user_error, "outils qui comptent « compilee » sans renforcement : ~q~n", [Mauvais]), fail ).

:- end_tests(l2_inventaire).
