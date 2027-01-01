:- encoding(utf8).
/*  Les usages de la sortie (protocole 1.2). Tests écrits d'après la spécification seule, indépendamment de l'implémentation :
      - docs/USAGES_SORTIE.md (§ 1 invariant, § 2 le lien lexical, § 3 l'usage d'un code, § 4 le protocole 1.2, § 5 hors périmètre),
        dans l'état du commit 0634ef5 (la classe d'usage `plausible` y est devenue `appui_lexical_direct`).
    Les valeurs attendues viennent de la spécification. Les preuves et les codes sont synthétiques (preuve/6 et code/4 du noyau,
    écrits à la main), le K est un module d'essai vide : ni K Iconclass, ni UDPipe, ni la base.

    Interface employée : sortie_noyau:codes_vers_json/5 (publique), protocole:valider_sortie/2 et protocole:lire_entree/3.
    Aucun prédicat interne n'est supposé. Les noms de champs JSON sont ceux du § 4 : par code `usage: {classe, appui_lexical,
    raison, nature}` ; par preuve `appui_lexical` ; au niveau du document `usages_filtres: {retenus, omis}`.

    Groupes :
      classe_appui        § 2 : classe d'un appui (un nœud, deux nœuds ou plus, W et T, langues, couverture, cinq formes d'atome) ;
      classe_preuve       § 2 : la pire des appuis lexicaux ; les liens non lexicaux sont ignorés ; sans appui : mot_egal_type ;
      classe_code         § 2 : la meilleure des preuves acceptées ; null sans preuve acceptée ;
      usage_regles        § 3 : chaque règle, son ordre, chaque condition rendue fausse séparément, chaque statut ;
      invariants          § 1 : la sortie privée de `usage` et des `appui_lexical` égale celle de la version de référence
                          (la référence 1.1 est FIGÉE dans le dépôt : tests/plunit/references/sortie_noyau_1_1.pl.ref, copie exacte
                          de oedipamaas/socle/sortie_noyau.pl au commit e53ed50, la version précédant 624a87d, sha256
                          50b31e0689837c053a58545e6f1a6cbc5b01cbaf465f8f5c2d424faf099662dc, contrôlé au chargement ;
                          absente ou altérée, le groupe ÉCHOUE bruyamment, il n'est jamais sauté ; plus de surcharge par
                          variable d'environnement : la référence ne dépend ni de git ni de origin/main) ; l'ordre ; `nature` ;
                          le mot « plausible » n'est dans aucune valeur ; sans option, les quatre classes sont écrites ;
      validateur          § 4 : documents 1.0, 1.1, 1.2 ; schéma fermé ; règles de cohérence ; usages_filtres ;
      option_usages       § 4 : l'option d'entrée `usages` (protocole:lire_entree/3) ;
      generatif           § 2 et § 3 : cas tirés au hasard, calcul de référence écrit ici d'après la spécification.
    Amendements du 14/12 (commit d98c530 de docs/USAGES_SORTIE.md) :
      option_usages (fin)            une classe répétée (adjacente ou non) : champ_invalide, options.usages ;
      raison_sans_appui_lexical      la raison d'un usage appui_lexical_direct dit l'absence d'appui lexical quand aucune preuve
                                     acceptée n'en a (critère de mention, sans phrase figée) ; générateur à graine ;
      omis_de_bout_en_bout           par la commande (base, UDPipe et modèles requis, sinon sauté) : la somme des omis est le nombre
                                     de codes non écrits (contrôle que le validateur ne peut pas faire), le manifeste du lot
                                     (codes_omis_par_usage, codes_appui_lexical_direct_sans_appui_lexical, comptes de statuts des
                                     codes écrits), une ligne en erreur ne porte pas usages_filtres.
    Graine : OEDIPAMAAS_GRAINE_USAGES (défaut 20261214) ; nombre de cas : OEDIPAMAAS_CAS_USAGES (défaut 300).

    Points que la spécification laisse ouverts (voir le rapport) : le contrôle « la somme des omis est le nombre de codes non
    écrits » n'est décidable, d'après le seul document, que dans certains cas (voir `usages_filtres`) ; la place de `usages_filtres`
    (racine du document) ; la forme de l'option `usages` dans options après lecture ; l'acceptation de « 1.2 » en entrée.  */
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module(library(plunit)).
:- use_module(library(crypto)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(yall)).

:- prolog_load_context(directory, D), asserta(dossier_usages(D)).

% ------------------------------------------------------------------------------------------------------------------
% L'environnement synthétique : l'index des requêtes compilées (une notation par code) et un K d'essai sans aucun fait

:- dynamic requetes_index:requete_compilee/8.
:- dynamic k_usages:sens/4, k_usages:exhaustif/1, k_usages:inclus/2, k_usages:fondement/2.
k_usages:version(usages_essai).

kc(normal, kctx(k_usages, "usages-essai", "normal")).
kc(tests, kctx(k_usages, "usages-essai", "tests")).

notation_u(I, N) :- format(atom(N), 'u_~w', [I]).

inscrire(N) :-
    (   requetes_index:requete_compilee(N, fr, _, _, _, _, _, _) -> true
    ;   assertz(requetes_index:requete_compilee(N, fr, classe, requete(N, type(v(x), a)), aucune, compilee, [], f))
    ),
    libelle_d_essai(N, fr).

% traduire(+Codes, +Verdicts, +KC, -Js[, -Res]) : sortie_noyau:codes_vers_json/5 sur des codes du noyau fabriqués
traduire(Codes, Vds, KC, Js) :- traduire(Codes, Vds, KC, Js, _).
traduire(Codes, Vds, KC, Js, Res) :-
    forall(member(code(N, _, _, _), Codes), inscrire(N)),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], Vds), Codes, KC, Res),
    Res = sortie(Js, _, _, _).

% ------------------------------------------------------------------------------------------------------------------
% Les preuves du noyau : preuve(Id, Versions, Regle, Sigma, Jugements, Hypotheses), Jugements : j(C, Atome, appui(_, _, _, Lien))

preuve_u(Id, LT-LQ, Js, Hs,
         preuve(Id, [noyau(n), connaissances(c), graphe(g), langues(LT, LQ)], r, [v(x)-Id], Js, Hs)).

jug(A, Lien, j(c, A, appui(e, e, p, Lien))).

% les cinq formes d'atome ; Au : l'argument qui n'est pas le type
atome_forme(type, T, Au, type(Au, T)).
atome_forme(genre, T, _, genre(T)).
atome_forme(propriete, T, Au, propriete(Au, T)).
atome_forme(evenement, T, Au, evenement(Au, T)).
atome_forme(relation, T, Au, relation(Au, T, Au)).
formes([type, genre, propriete, evenement, relation]).

% un appui de la classe voulue (langues fr-fr), sur le type a
jug_classe(mot_egal_type, j(c, type(r, a), appui(e, e, p, chemin(a, [s1])))).
jug_classe(direct,        j(c, type(r, b), appui(e, e, p, chemin(a, [s1])))).
jug_classe(inclusion,     j(c, type(r, a), appui(e, e, p, chemin(a, [s1, s2])))).

% les liens non lexicaux (§ 2) : cle/1, alias/2, egal, negation/6, contrainte/1 (deux formes de jugement)
jug_non_lexical(cle,        j(c, type(r, a), appui(e, e, p, cle(k)))).
jug_non_lexical(alias,      j(c, type(r, a), appui(e, e, p, alias(k, k2)))).
jug_non_lexical(egal,       j(c, type(r, a), appui(e, e, p, egal))).
jug_non_lexical(negation,   j(c, type(r, a), appui(e, e, p, negation(neg, [], n, a, a, fr)))).
jug_non_lexical(contrainte_dans_appui, j(c, type(r, a), appui(e, e, p, contrainte(hypothese)))).
jug_non_lexical(contrainte, j(c, co, contrainte(hypothese))).
non_lexicaux(Ns) :- findall(N, jug_non_lexical(N, _), Ns).

% preuve_de_classe(+Id, +Classe, -Preuve) : Classe : mot_egal_type, direct, inclusion, ou aucun (aucun appui lexical)
preuve_de_classe(Id, aucun, P) :- !, preuve_u(Id, fr-fr, [], [], P).
preuve_de_classe(Id, Cl, P) :- jug_classe(Cl, J), preuve_u(Id, fr-fr, [J], [], P).

verdict_note(P, V, H-V) :- variant_sha1(P, H).

% ------------------------------------------------------------------------------------------------------------------
% Les codes du noyau : code(Notation, Statut, Detail, annexe(Complet, Necessaire))

code_u(I, St, Ps, Co, code(N, St, Det, annexe(Co, Ne))) :-
    notation_u(I, N), detail_u(St, Ps, Det),
    % F-27 (protocole 1.3) : la nécessaire d'un calcul interrompu sans conclusion s'écrit interrompue(incomplet) (l'ancien `incomplet` de l'annexe
    % n'existe plus : la valeur est refusée par la traduction)
    ( Co == complet -> Ne = etablie ; Ne = interrompue(incomplet) ).

detail_u(St, Ps, Ps) :- memberchk(St, [etabli, conditionnel, etablissable, candidat, rejete_par_le_verificateur]), !.
detail_u(incomplet, _, [temps_depasse]) :- !.
detail_u(suffisante_ecartee, _, [refutation([v(x)-e], substitution, [f])]) :- !.
detail_u(contradictoire, _, [contradictoire([v(x)-e], essai, [])]) :- !.
detail_u(non_certifie, _, [[v(x)-e]]) :- !.
detail_u(suffisante_mal_formee, _, [erreur_essai]) :- !.
detail_u(_, _, []).

% specs_preuves(+I, +Specs, +Hyp, -Preuves, -Verdicts) : Specs = [Classe-Verdict] (Verdict : accepte, rejete, non_verifie, absent)
specs_preuves(I, Specs, Hyp, Ps, Vds) :-
    length(Specs, N), ( N =:= 0 -> Ks = [] ; numlist(1, N, Ks) ),
    maplist(spec_preuve(I, Hyp), Ks, Specs, Ps, VdLs), append(VdLs, Vds).
spec_preuve(I, Hyp, K, Cl-Vd, P, Vds) :-
    format(atom(Id), 'p~w_~w', [I, K]), preuve_de_classe(Id, Cl, P0),
    (   Hyp == avec_hyp -> P0 = preuve(A, B, C, D, E, _), P = preuve(A, B, C, D, E, [hyp(lecture_sens, x(1))]) ; P = P0 ),
    (   Vd == absent -> Vds = [] ; atom_string(Vd, VS), verdict_note(P, VS, V), Vds = [V] ).

% un code et ses verdicts d'après la description
code_de(I, St, Specs, Co, Hyp, Code, Vds) :-
    specs_preuves(I, Specs, Hyp, Ps, Vds), code_u(I, St, Ps, Co, Code).

% usage_de(+I, +Statut, +Specs, +Complet, +Hyp, +Usage_de_K, -J) : un code traduit seul (le document est complet ssi le code l'est)
usage_de(I, St, Specs, Co, Hyp, KCu, J) :-
    code_de(I, St, Specs, Co, Hyp, C, Vds), kc(KCu, KC), traduire([C], Vds, KC, [J]).

% ------------------------------------------------------------------------------------------------------------------
% la lecture de la sortie

lire(D, [], D) :- !.
lire(D, [K|Ks], V) :- is_dict(D), get_dict(K, D, X), lire(X, Ks, V).

% txt : le texte d'une valeur JSON (chaîne ou atome), null reste null
txt(X, S) :- ( X == null -> S = null ; format(atom(S), "~w", [X]) ).

classe_usage(J, C) :- lire(J, [usage, classe], C0), txt(C0, C).
al_usage(J, A) :- lire(J, [usage, appui_lexical], A0), txt(A0, A).
al_preuves(J, As) :- lire(J, [satisfaction, preuves], Ps), maplist([P, A]>>( lire(P, [appui_lexical], A0), txt(A0, A) ), Ps, As).

erreur_domaine(Goal) :- catch(( call(Goal), fail ), error(domain_error(_, _), _), true).

% ------------------------------------------------------------------------------------------------------------------
% § 2 : la classe d'un appui

% cas_appui(Nom, Langues, Atome, Lien, Classe)
cas_appui(Nom, LL, A, Lien, Att) :-
    formes(Fs), member(Forme, Fs),
    cas_forme(Cas, LL, W, T, Au, Att),
    atome_forme(Forme, T, Au, A), Lien = chemin(W, [s1]),
    format(atom(Nom), "~w_~w", [Forme, Cas]).
% cas_forme(Nom, Langues, W, T, AutreArgument, Classe) : un seul nœud
cas_forme(egal,                    fr-fr, lion, lion,  autre, mot_egal_type).
cas_forme(egal_en,                 en-en, lion, lion,  autre, mot_egal_type).
cas_forme(egal_autre_argument_egal, fr-fr, lion, lion, lion,  mot_egal_type).
cas_forme(homographe_fr_en,        fr-en, lion, lion,  autre, direct).
cas_forme(homographe_en_fr,        en-fr, lion, lion,  autre, direct).
cas_forme(w_different,             fr-fr, lion, felin, autre, direct).
cas_forme(w_different_autre_egal_w, fr-fr, lion, felin, lion, direct).
cas_forme(w_different_et_langues,  fr-en, lion, felin, autre, direct).
% deux nœuds ou plus : inclusion, quels que soient W, T et les langues
cas_inclusion(Nom, LL, W, T, Ch) :-
    member(Nom-(LL-W-T-Ch), [ deux_noeuds_w_egal_t-(fr-fr-lion-lion-[s1, s2]),
                              deux_noeuds_w_different-(fr-fr-lion-felin-[s1, s2]),
                              deux_noeuds_langues_differentes-(fr-en-lion-lion-[s1, s2]),
                              trois_noeuds-(fr-fr-lion-lion-[s1, s2, s3]),
                              quatre_noeuds_en-(en-en-lion-felin-[s1, s2, s3, s4]) ]).

cas_couverture(Nom, LL, W, T, S0, Chs, Att) :-
    member(Nom-(LL-W-T-S0-Chs-Att),
           [ un_seul_chemin_egal-(fr-fr-lion-lion-s1-[[s1]]-mot_egal_type),
             chaine_de_tete_s0_et_autre_courte-(fr-fr-lion-lion-s1-[[s1], [s2]]-mot_egal_type),
             ordre_des_chaines_indifferent-(fr-fr-lion-lion-s1-[[s2], [s1]]-mot_egal_type),
             autre_chaine_plus_longue-(fr-fr-lion-lion-s2-[[s1, x], [s2]]-mot_egal_type),
             chaine_de_tete_longue_et_autre_courte-(fr-fr-lion-lion-s1-[[s1, x], [s2]]-inclusion),
             chaine_de_tete_longue_en_deuxieme-(fr-fr-lion-lion-s2-[[s1], [s2, x]]-inclusion),
             s0_present_mais_pas_en_tete-(fr-fr-lion-lion-s1-[[s2, s1], [s1]]-mot_egal_type),
             w_different-(fr-fr-lion-felin-s1-[[s1], [s2]]-direct),
             langues_differentes-(fr-en-lion-lion-s1-[[s1], [s2]]-direct),
             langues_differentes_mais_chaine_longue-(fr-en-lion-lion-s1-[[s1, x]]-inclusion),
             trois_chaines-(fr-fr-lion-lion-s3-[[s1, x], [s2, y], [s3]]-mot_egal_type) ]).

% couvertures fautives : zéro ou plusieurs chaînes de tête S0
cas_couverture_fautive(Nom, S0, Chs) :-
    member(Nom-(S0-Chs), [ aucune_chaine_de_tete-(s3-[[s1], [s2]]),
                            liste_vide-(s1-[]),
                            deux_chaines_de_meme_tete-(s1-[[s1], [s1, x]]),
                            s0_present_mais_pas_en_tete_seulement-(s1-[[s2, s1]]) ]).

:- begin_tests(classe_appui).

% l'appui est le seul de la preuve, et la preuve est la seule acceptée du code : la classe de l'appui est celle de la preuve et du code
test(un_noeud_selon_w_t_et_langues, [forall(cas_appui(_, LL, A, Lien, Att))]) :-
    jug(A, Lien, Jg), preuve_u(p1, LL, [Jg], [], P), verdict_note(P, "accepte", V),
    code_u(1, etabli, [P], complet, C), kc(normal, KC), traduire([C], [V], KC, [J]),
    al_preuves(J, As), assertion(As == [Att]), al_usage(J, Au), assertion(Au == Att).

test(deux_noeuds_ou_plus_donnent_inclusion, [forall(cas_inclusion(_, LL, W, T, Ch))]) :-
    jug(type(r, T), chemin(W, Ch), Jg), preuve_u(p1, LL, [Jg], [], P), verdict_note(P, "accepte", V),
    code_u(1, etabli, [P], complet, C), kc(normal, KC), traduire([C], [V], KC, [J]),
    al_preuves(J, As), assertion(As == [inclusion]).

test(inclusion_aux_cinq_formes_d_atome, [forall(( formes(Fs), member(F, Fs) ))]) :-
    atome_forme(F, a, a, A), jug(A, chemin(a, [s1, s2]), Jg), preuve_u(p1, fr-fr, [Jg], [], P),
    verdict_note(P, "accepte", V), code_u(1, etabli, [P], complet, C), kc(normal, KC), traduire([C], [V], KC, [J]),
    al_preuves(J, As), assertion(As == [inclusion]).

test(couverture_la_chaine_de_tete_s0, [forall(cas_couverture(_, LL, W, T, S0, Chs, Att))]) :-
    jug(type(r, T), couverture(W, S0, Chs), Jg), preuve_u(p1, LL, [Jg], [], P), verdict_note(P, "accepte", V),
    code_u(1, etabli, [P], complet, C), kc(normal, KC), traduire([C], [V], KC, [J]),
    al_preuves(J, As), assertion(As == [Att]), al_usage(J, Au), assertion(Au == Att).

test(couverture_sans_chaine_de_tete_s0_ou_avec_plusieurs_leve_domain_error,
     [forall(cas_couverture_fautive(_, S0, Chs))]) :-
    jug(type(r, a), couverture(a, S0, Chs), Jg), preuve_u(p1, fr-fr, [Jg], [], P), verdict_note(P, "accepte", V),
    code_u(1, etabli, [P], complet, C), kc(normal, KC),
    assertion(erreur_domaine(traduire([C], [V], KC, _))).

test(couverture_fautive_leve_meme_si_la_preuve_n_est_pas_acceptee, [forall(cas_couverture_fautive(_, S0, Chs))]) :-
    % le champ appui_lexical est écrit pour chaque preuve : l'erreur ne dépend pas du verdict, et il n'y a aucun repli
    jug(type(r, a), couverture(a, S0, Chs), Jg), preuve_u(p1, fr-fr, [Jg], [], P), verdict_note(P, "rejete", V),
    code_u(1, conditionnel, [P], complet, C), kc(normal, KC),
    assertion(erreur_domaine(traduire([C], [V], KC, _))).

test(couverture_fautive_parmi_des_appuis_corrects_leve_aussi) :-
    jug_classe(mot_egal_type, J1), jug(type(r, a), couverture(a, s9, [[s1]]), J2),
    preuve_u(p1, fr-fr, [J1, J2], [], P), verdict_note(P, "accepte", V),
    code_u(1, etabli, [P], complet, C), kc(normal, KC), assertion(erreur_domaine(traduire([C], [V], KC, _))).

test(couverture_correcte_n_est_pas_une_erreur) :-            % contre-épreuve des tests d'erreur : un seul chemin de tête s1
    jug(type(r, a), couverture(a, s1, [[s1], [s2, x]]), Jg), preuve_u(p1, fr-fr, [Jg], [], P),
    verdict_note(P, "accepte", V), code_u(1, etabli, [P], complet, C), kc(normal, KC),
    traduire([C], [V], KC, [J]), al_preuves(J, As), assertion(As == [mot_egal_type]).

:- end_tests(classe_appui).

% ------------------------------------------------------------------------------------------------------------------
% § 2 : la classe d'une preuve : la pire de ses appuis lexicaux (mot_egal_type > direct > inclusion) ; les liens non lexicaux
% n'entrent pas ; sans appui lexical : mot_egal_type

classes(Cs) :- Cs = [mot_egal_type, direct, inclusion].

cas_preuve(Cls, Att) :-
    member(Cls-Att, [ [mot_egal_type]-mot_egal_type, [direct]-direct, [inclusion]-inclusion,
                      [mot_egal_type, mot_egal_type]-mot_egal_type,
                      [direct, direct]-direct,
                      [mot_egal_type, direct]-direct, [direct, mot_egal_type]-direct,
                      [mot_egal_type, inclusion]-inclusion, [inclusion, mot_egal_type]-inclusion,
                      [direct, inclusion]-inclusion, [inclusion, direct]-inclusion,
                      [inclusion, inclusion, mot_egal_type]-inclusion,
                      [mot_egal_type, direct, inclusion]-inclusion, [inclusion, direct, mot_egal_type]-inclusion,
                      [direct, inclusion, mot_egal_type]-inclusion, [mot_egal_type, inclusion, direct]-inclusion,
                      [mot_egal_type, direct, mot_egal_type]-direct ]).

preuve_a_appuis(Cls, Extra, P) :-
    maplist([Cl, J]>>jug_classe(Cl, J), Cls, Js0), append(Js0, Extra, Js), preuve_u(p1, fr-fr, Js, [], P).

classe_preuve_de(Js, Cl) :-
    preuve_u(p1, fr-fr, Js, [], P), verdict_note(P, "accepte", V), code_u(1, etabli, [P], complet, C),
    kc(normal, KC), traduire([C], [V], KC, [J]), al_preuves(J, [Cl]).

:- begin_tests(classe_preuve).

test(la_pire_des_appuis, [forall(cas_preuve(Cls, Att))]) :-
    preuve_a_appuis(Cls, [], P), verdict_note(P, "accepte", V), code_u(1, etabli, [P], complet, C),
    kc(normal, KC), traduire([C], [V], KC, [J]), al_preuves(J, As), assertion(As == [Att]).

test(les_liens_non_lexicaux_n_ameliorent_pas_et_n_aggravent_pas, [forall(( cas_preuve(Cls, Att), Cls \== [] ))]) :-
    non_lexicaux(Ns), findall(Jn, ( member(N, Ns), jug_non_lexical(N, Jn) ), Extra),
    preuve_a_appuis(Cls, Extra, P), verdict_note(P, "accepte", V), code_u(1, etabli, [P], complet, C),
    kc(normal, KC), traduire([C], [V], KC, [J]), al_preuves(J, As), assertion(As == [Att]).

test(chaque_lien_non_lexical_seul_est_ignore, [forall(non_lexicaux_membre(N))]) :-
    jug_non_lexical(N, Jn), classe_preuve_de([Jn], Cl), assertion(Cl == mot_egal_type).

test(un_lien_non_lexical_avec_un_appui_direct_laisse_direct, [forall(non_lexicaux_membre(N))]) :-
    jug_non_lexical(N, Jn), jug_classe(direct, Jd), classe_preuve_de([Jn, Jd], Cl), assertion(Cl == direct).

test(un_lien_non_lexical_avec_un_appui_inclusion_laisse_inclusion, [forall(non_lexicaux_membre(N))]) :-
    jug_non_lexical(N, Jn), jug_classe(inclusion, Ji), classe_preuve_de([Ji, Jn], Cl), assertion(Cl == inclusion).

test(tous_les_non_lexicaux_ensemble_donnent_mot_egal_type) :-
    non_lexicaux(Ns), findall(Jn, ( member(N, Ns), jug_non_lexical(N, Jn) ), Js),
    classe_preuve_de(Js, Cl), assertion(Cl == mot_egal_type).

test(une_preuve_sans_appui_lexical_est_mot_egal_type) :-     % limite : la liste vide
    classe_preuve_de([], Cl), assertion(Cl == mot_egal_type).

test(la_classe_d_une_preuve_ne_depend_pas_du_verdict) :-     % chaque preuve porte sa classe, acceptée ou non
    preuve_de_classe(q1, inclusion, Q1), preuve_de_classe(q2, aucun, Q2), preuve_de_classe(q3, direct, Q3),
    verdict_note(Q1, "rejete", W1), verdict_note(Q3, "accepte", W3),
    code_u(1, conditionnel, [Q1, Q2, Q3], complet, C), kc(normal, KC),
    traduire([C], [W1, W3], KC, [J]), al_preuves(J, As), assertion(As == [inclusion, mot_egal_type, direct]).

test(les_langues_de_la_preuve_servent_a_chaque_appui) :-     % deux preuves d'un même code, de langues différentes
    jug(type(r, a), chemin(a, [s1]), Jg), preuve_u(p1, fr-fr, [Jg], [], P1), preuve_u(p2, fr-en, [Jg], [], P2),
    code_u(1, conditionnel, [P1, P2], complet, C), kc(normal, KC), traduire([C], [], KC, [J]),
    al_preuves(J, As), assertion(As == [mot_egal_type, direct]).

:- end_tests(classe_preuve).

non_lexicaux_membre(N) :- non_lexicaux(Ns), member(N, Ns).

% ------------------------------------------------------------------------------------------------------------------
% § 2 : la classe d'un code : la meilleure de ses preuves acceptées ; null sans preuve acceptée

% cas_code(Nom, Specs, Attendu) : Specs = [Classe-Verdict] ; statut conditionnel, avec hypothèses
cas_code(Nom, Specs, Att) :-
    member(Nom-(Specs-Att),
      [ inclusion_et_direct_acceptes-([inclusion-accepte, direct-accepte]-direct),
        direct_et_inclusion_acceptes-([direct-accepte, inclusion-accepte]-direct),
        mot_et_inclusion_acceptes-([mot_egal_type-accepte, inclusion-accepte]-mot_egal_type),
        inclusion_et_mot_rejete-([inclusion-accepte, mot_egal_type-rejete]-inclusion),
        mot_sans_verdict_et_direct_accepte-([mot_egal_type-absent, direct-accepte]-direct),
        mot_non_verifie_et_inclusion_acceptee-([mot_egal_type-non_verifie, inclusion-accepte]-inclusion),
        mot_rejete_et_direct_accepte-([mot_egal_type-rejete, direct-accepte]-direct),
        trois_preuves-([inclusion-accepte, direct-rejete, direct-accepte]-direct),
        une_preuve_acceptee_inclusion-([inclusion-accepte]-inclusion),
        une_preuve_acceptee_direct-([direct-accepte]-direct),
        une_preuve_acceptee_mot-([mot_egal_type-accepte]-mot_egal_type),
        sans_appui_lexical_et_inclusion-([aucun-accepte, inclusion-accepte]-mot_egal_type),
        sans_appui_lexical_seule-([aucun-accepte]-mot_egal_type),
        sans_appui_lexical_rejetee_et_direct-([aucun-rejete, direct-accepte]-direct),
        mot_rejete_seul-([mot_egal_type-rejete]-null),
        mot_sans_verdict_seul-([mot_egal_type-absent]-null),
        inclusion_non_verifiee_seule-([inclusion-non_verifie]-null),
        deux_rejetees-([mot_egal_type-rejete, direct-rejete]-null),
        aucune_preuve-([]-null) ]).

:- begin_tests(classe_code).

test(la_meilleure_des_preuves_acceptees, [forall(cas_code(_, Specs, Att))]) :-
    usage_de(1, conditionnel, Specs, complet, avec_hyp, normal, J), al_usage(J, A), assertion(A == Att).

test(la_classe_du_code_ne_depend_pas_du_statut, [forall(( member(St, [etabli, etablissable, candidat, conditionnel]),
                                                          cas_code(_, Specs, Att) ))]) :-
    usage_de(1, St, Specs, complet, avec_hyp, tests, J), al_usage(J, A), assertion(A == Att).

test(null_est_la_valeur_json_nulle_sans_preuve_acceptee) :-
    usage_de(1, conditionnel, [mot_egal_type-rejete], complet, avec_hyp, normal, J),
    lire(J, [usage, appui_lexical], A), assertion(A == null).

test(une_classe_de_code_est_une_valeur_du_vocabulaire, [forall(cas_code(_, Specs, _))]) :-
    usage_de(1, conditionnel, Specs, complet, avec_hyp, normal, J), al_usage(J, A),
    assertion(memberchk(A, [mot_egal_type, direct, inclusion, null])).

test(les_statuts_sans_preuve_ont_une_classe_nulle, [forall(member(St, [incomplet, suffisante_ecartee, contradictoire,
                                                                       non_certifie, suffisante_mal_formee]))]) :-
    usage_de(1, St, [], complet, sans_hyp, normal, J), al_usage(J, A), assertion(A == null).

test(un_code_rejete_garde_la_classe_de_sa_meilleure_preuve_acceptee) :-
    usage_de(1, rejete_par_le_verificateur, [mot_egal_type-accepte, inclusion-rejete], complet, sans_hyp, normal, J),
    lire(J, [satisfaction, statut], St), txt(St, S), assertion(S == rejete_par_le_verificateur),
    al_usage(J, A), assertion(A == mot_egal_type).

:- end_tests(classe_code).

% ------------------------------------------------------------------------------------------------------------------
% § 3 : l'usage d'un code. cas_usage(Nom, Statut, Specs, Complet, Hyp, K, Usage)
%   K : normal (un code établi, complet, sans hypothèse, compilé est exploitable) ou tests (aucun code exploitable)

mot(S) :- S = [mot_egal_type-accepte].

cas_usage(Nom, St, Specs, Co, Hyp, K, Att) :-
    member(Nom-(St-Specs-Co-Hyp-K-Att),
      [ % règle 1 : certifie, quelle que soit la classe
        certifie_mot-(etabli-[mot_egal_type-accepte]-complet-sans_hyp-normal-certifie),
        certifie_direct-(etabli-[direct-accepte]-complet-sans_hyp-normal-certifie),
        certifie_inclusion-(etabli-[inclusion-accepte]-complet-sans_hyp-normal-certifie),
        certifie_deux_preuves-(etabli-[inclusion-accepte, direct-accepte]-complet-sans_hyp-normal-certifie),
        % règle 1 : pas exploitable (hypothèse, K d'essai, code incomplet) : on passe à la règle suivante
        etabli_avec_hypothese_et_mot-(etabli-[mot_egal_type-accepte]-complet-avec_hyp-normal-appui_lexical_direct),
        etabli_k_d_essai_et_mot-(etabli-[mot_egal_type-accepte]-complet-sans_hyp-tests-appui_lexical_direct),
        etabli_avec_hypothese_et_direct-(etabli-[direct-accepte]-complet-avec_hyp-normal-exploratoire),
        etabli_k_d_essai_et_inclusion-(etabli-[inclusion-accepte]-complet-sans_hyp-tests-exploratoire),
        % règle 2 : chaque condition rendue fausse séparément
        direct_mot_conditionnel-(conditionnel-[mot_egal_type-accepte]-complet-avec_hyp-normal-appui_lexical_direct),
        direct_mot_conditionnel_deux_preuves-(conditionnel-[mot_egal_type-accepte, mot_egal_type-accepte]-complet-avec_hyp-normal-appui_lexical_direct),
        direct_mot_et_inclusion-(conditionnel-[inclusion-accepte, mot_egal_type-accepte]-complet-avec_hyp-normal-appui_lexical_direct),
        direct_mot_et_rejetee-(conditionnel-[mot_egal_type-accepte, direct-rejete]-complet-avec_hyp-normal-appui_lexical_direct),
        statut_etablissable_mot-(etablissable-[mot_egal_type-accepte]-complet-sans_hyp-normal-exploratoire),
        statut_candidat_mot-(candidat-[mot_egal_type-accepte]-complet-sans_hyp-normal-exploratoire),
        incomplet_conditionnel_mot-(conditionnel-[mot_egal_type-accepte]-incomplet-avec_hyp-normal-exploratoire),
        incomplet_etabli_k_d_essai_mot-(etabli-[mot_egal_type-accepte]-incomplet-sans_hyp-tests-exploratoire),
        classe_direct-(conditionnel-[direct-accepte]-complet-avec_hyp-normal-exploratoire),
        classe_inclusion-(conditionnel-[inclusion-accepte]-complet-avec_hyp-normal-exploratoire),
        classe_direct_car_mot_rejete-(conditionnel-[mot_egal_type-rejete, direct-accepte]-complet-avec_hyp-normal-exploratoire),
        classe_inclusion_car_mot_sans_verdict-(conditionnel-[mot_egal_type-absent, inclusion-accepte]-complet-avec_hyp-normal-exploratoire),
        classe_direct_etabli_k_d_essai-(etabli-[direct-accepte]-complet-sans_hyp-tests-exploratoire),
        % règle 2 : sans preuve acceptée, ni règle 2 ni règle 3
        conditionnel_mot_rejetee-(conditionnel-[mot_egal_type-rejete]-complet-avec_hyp-normal-hors_usage),
        conditionnel_mot_sans_verdict-(conditionnel-[mot_egal_type-absent]-complet-avec_hyp-normal-hors_usage),
        conditionnel_sans_preuve-(conditionnel-[]-complet-avec_hyp-normal-hors_usage),
        % règle 3 : les quatre statuts
        exploratoire_etabli-(etabli-[direct-accepte]-complet-avec_hyp-normal-exploratoire),
        exploratoire_conditionnel-(conditionnel-[direct-accepte]-complet-avec_hyp-normal-exploratoire),
        exploratoire_etablissable-(etablissable-[direct-accepte]-complet-sans_hyp-normal-exploratoire),
        exploratoire_candidat-(candidat-[direct-accepte]-complet-sans_hyp-normal-exploratoire),
        exploratoire_etablissable_inclusion-(etablissable-[inclusion-accepte]-complet-sans_hyp-normal-exploratoire),
        exploratoire_candidat_inclusion-(candidat-[inclusion-accepte]-complet-sans_hyp-normal-exploratoire),
        exploratoire_conditionnel_incomplet_inclusion-(conditionnel-[inclusion-accepte]-incomplet-avec_hyp-normal-exploratoire),
        exploratoire_etablissable_incomplet-(etablissable-[direct-accepte]-incomplet-sans_hyp-normal-exploratoire),
        exploratoire_candidat_incomplet-(candidat-[direct-accepte]-incomplet-sans_hyp-normal-exploratoire),
        % règle 3 négative : les quatre statuts sans preuve acceptée
        hors_etabli_sans_preuve_acceptee-(etabli-[direct-rejete]-complet-avec_hyp-normal-hors_usage),
        hors_etablissable_sans_preuve_acceptee-(etablissable-[direct-rejete]-complet-sans_hyp-normal-hors_usage),
        hors_candidat_sans_preuve_acceptee-(candidat-[inclusion-absent]-complet-sans_hyp-normal-hors_usage),
        hors_etablissable_sans_preuve-(etablissable-[]-complet-sans_hyp-normal-hors_usage),
        hors_candidat_sans_preuve-(candidat-[]-complet-sans_hyp-normal-hors_usage),
        % règle 4 : les autres statuts, même avec une preuve acceptée de classe mot_egal_type
        hors_rejete_avec_preuve_acceptee-(rejete_par_le_verificateur-[mot_egal_type-accepte, direct-rejete]-complet-sans_hyp-normal-hors_usage),
        hors_rejete_inclusion-(rejete_par_le_verificateur-[inclusion-rejete]-complet-sans_hyp-normal-hors_usage),
        hors_incomplet-(incomplet-[]-incomplet-sans_hyp-normal-hors_usage),
        hors_suffisante_ecartee-(suffisante_ecartee-[]-complet-sans_hyp-normal-hors_usage),
        hors_contradictoire-(contradictoire-[]-complet-sans_hyp-normal-hors_usage),
        hors_non_certifie-(non_certifie-[]-complet-sans_hyp-normal-hors_usage),
        hors_suffisante_mal_formee-(suffisante_mal_formee-[]-complet-sans_hyp-normal-hors_usage) ]).

:- begin_tests(usage_regles).

test(chaque_regle_et_son_ordre, [forall(cas_usage(_, St, Specs, Co, Hyp, K, Att))]) :-
    usage_de(1, St, Specs, Co, Hyp, K, J), classe_usage(J, C), assertion(C == Att).

test(exploitable_donne_certifie_meme_en_inclusion) :-
    usage_de(1, etabli, [inclusion-accepte], complet, sans_hyp, normal, J),
    lire(J, [exploitabilite, exploitable], E), assertion(E == true),
    classe_usage(J, C), assertion(C == certifie), al_usage(J, A), assertion(A == inclusion).

test(certifie_si_et_seulement_si_exploitable, [forall(cas_usage(_, St, Specs, Co, Hyp, K, _))]) :-
    usage_de(1, St, Specs, Co, Hyp, K, J), classe_usage(J, C), lire(J, [exploitabilite, exploitable], E),
    (   E == true -> assertion(C == certifie) ; assertion(C \== certifie) ).

test(un_statut_inconnu_leve_domain_error) :-
    code_de(1, statut_inconnu_xyz, [direct-accepte], complet, avec_hyp, C, Vds), kc(normal, KC),
    assertion(erreur_domaine(traduire([C], Vds, KC, _))).

test(un_statut_inconnu_sans_preuve_leve_aussi) :-
    code_de(1, statut_inconnu_xyz, [], complet, sans_hyp, C, Vds), kc(normal, KC),
    assertion(erreur_domaine(traduire([C], Vds, KC, _))).

test(conditionnel_par_derivation_n_est_dans_aucune_liste) :-   % statut du protocole, absent des listes du § 3
    code_de(1, conditionnel_par_derivation, [mot_egal_type-accepte], complet, avec_hyp, C, Vds), kc(normal, KC),
    assertion(erreur_domaine(traduire([C], Vds, KC, _))).

test(la_raison_est_un_texte_non_vide_et_depend_de_la_regle) :-
    findall(Cl-R, ( member(Nom, [certifie_mot, direct_mot_conditionnel, exploratoire_candidat, hors_contradictoire]),
                    cas_usage(Nom, St, Specs, Co, Hyp, K, _), usage_de(1, St, Specs, Co, Hyp, K, J),
                    classe_usage(J, Cl), lire(J, [usage, raison], R0), txt(R0, R) ), Rs),
    assertion(length(Rs, 4)),
    forall(member(_-R, Rs), assertion(( R \== null, R \== '' ))),
    findall(R, member(_-R, Rs), Rtxt), sort(Rtxt, Rsort), assertion(length(Rsort, 4)).

test(la_raison_est_une_chaine_de_caracteres) :-
    usage_de(1, candidat, [direct-accepte], complet, sans_hyp, normal, J), lire(J, [usage, raison], R), assertion(string(R)).

test(l_usage_a_exactement_quatre_champs_et_le_rang_de_la_1_7) :-
    usage_de(1, candidat, [direct-accepte], complet, sans_hyp, normal, J), lire(J, [usage], U),
    dict_keys(U, Ks), msort(Ks, S), assertion(S == [appui_lexical, classe, nature, raison, rang]).

test(un_code_a_appui_lexical_direct_reste_conditionnel_avec_ses_hypotheses) :-    % § 1
    usage_de(1, conditionnel, [mot_egal_type-accepte], complet, avec_hyp, normal, J),
    classe_usage(J, C), assertion(C == appui_lexical_direct),
    lire(J, [satisfaction, statut], St), txt(St, S), assertion(S == conditionnel),
    lire(J, [exploitabilite, exploitable], E), assertion(E == false),
    lire(J, [hypotheses], Hs), assertion(length(Hs, 1)).

:- end_tests(usage_regles).

dict_keys(D, Ks) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks).

% ------------------------------------------------------------------------------------------------------------------
% § 1 : les invariants. Le lot : un code de chaque statut, avec des preuves de toutes classes ; les classes d'usage sont mélangées
% pour que l'ordre se voie.

% lot_complet : tous les codes sont complets (les exploitables le restent) ; lot_incomplet : un code incomplet rend le document incomplet
lot_complet(Codes, Vds) :-
    Descr = [ 1-(etabli-[mot_egal_type-accepte]-sans_hyp), 2-(conditionnel-[mot_egal_type-accepte]-avec_hyp),
              3-(candidat-[inclusion-accepte]-sans_hyp), 4-(etablissable-[direct-accepte]-sans_hyp),
              5-(rejete_par_le_verificateur-[mot_egal_type-accepte, direct-rejete]-sans_hyp),
              6-(suffisante_ecartee-[]-sans_hyp), 7-(etabli-[inclusion-accepte]-sans_hyp),
              8-(conditionnel-[direct-accepte, inclusion-accepte]-avec_hyp), 9-(contradictoire-[]-sans_hyp),
              10-(non_certifie-[]-sans_hyp), 11-(suffisante_mal_formee-[]-sans_hyp),
              12-(conditionnel-[mot_egal_type-rejete]-avec_hyp), 13-(etabli-[direct-accepte]-sans_hyp),
              14-(candidat-[mot_egal_type-accepte]-sans_hyp), 15-(sans_suffisante-[]-sans_hyp) ],
    lot_de(Descr, complet, Codes, Vds).
lot_incomplet(Codes, Vds) :-
    Descr = [ 1-(etabli-[mot_egal_type-accepte]-sans_hyp), 2-(conditionnel-[mot_egal_type-accepte]-avec_hyp),
              3-(incomplet-[]-sans_hyp), 4-(etablissable-[direct-accepte]-sans_hyp),
              5-(rejete_par_le_verificateur-[mot_egal_type-accepte, mot_egal_type-non_verifie]-sans_hyp),
              6-(etabli-[inclusion-accepte]-sans_hyp) ],
    lot_de(Descr, incomplet, Codes, Vds).
% si Co == incomplet, le dernier code est incomplet (annexe incomplet)
lot_de(Descr, Co, Codes, Vds) :-
    findall(C-Vs, ( member(I-(St-Specs-Hyp), Descr),
                    ( Co == incomplet, I == 2 -> Co1 = incomplet ; Co1 = complet ),
                    code_de(I, St, Specs, Co1, Hyp, C, Vs) ), CVs),
    pairs_keys(CVs, Codes), pairs_values(CVs, Vss), append(Vss, Vds).

lots([lot_complet, lot_incomplet]).
un_lot(Nom, Codes, Vds) :- lots(Ns), member(Nom, Ns), call(Nom, Codes, Vds).

notations_des_codes_gardes(Codes, Ns) :-
    findall(N, ( member(code(N0, St, _, _), Codes), St \== sans_suffisante, format(string(N), "~w", [N0]) ), Ns).

% la sortie de référence (ancienne version du module de traduction, protocole 1.1), chargée sous un autre nom de module.
% Source : le fichier figé tests/plunit/references/sortie_noyau_1_1.pl.ref (extension .ref : jamais découvert comme test ni comme
% module). Origine : `git show e53ed50:oedipamaas/socle/sortie_noyau.pl` (identique à 624a87d^). L'empreinte est contrôlée à chaque
% chargement ; un fichier absent ou différent lève une erreur (le groupe échoue : pas de saut, pas de repli).
:- dynamic ref_chargee/0.
empreinte_ref_1_1('50b31e0689837c053a58545e6f1a6cbc5b01cbaf465f8f5c2d424faf099662dc').

fichier_ref(F) :-
    dossier_usages(D),
    absolute_file_name('references/sortie_noyau_1_1.pl.ref', F, [relative_to(D)]).

% la référence figée est présente et conforme à son empreinte, sinon erreur
controler_ref(F) :-
    fichier_ref(F),
    (   exists_file(F) -> true
    ;   throw(error(existence_error(file, F), context(controler_ref/1, 'référence 1.1 figée absente : le groupe invariants ne peut pas être sauté')))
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
    ;   controler_ref(F), dossier_usages(D),
        read_file_to_string(F, S0, [encoding(utf8)]),
        absolute_file_name('../../oedipamaas/socle/protocole', Prot, [relative_to(D), file_type(prolog), access(read)]),
        remplacer(S0, ":- module(sortie_noyau,", ":- module(sortie_noyau_ref_usages,", S1),
        format(string(NouvProt), ":- use_module('~w').", [Prot]),
        remplacer(S1, ":- use_module(protocole).", NouvProt, S2),
        tmp_file(sortie_noyau_ref_usages, Base), atom_concat(Base, '.pl', Tmp),
        setup_call_cleanup(open(Tmp, write, O, [encoding(utf8)]), write(O, S2), close(O)),
        load_files(Tmp, [encoding(utf8), silent(true), imports([])]),
        delete_file(Tmp), assertz(ref_chargee)
    ).
remplacer(S0, Old, New, S) :-
    atomic_list_concat(Parts, Old, S0), atomic_list_concat(Parts, New, S).

sortie_ref(Codes0, Vds, KC, Js, Res) :-
    maplist(ancienne_annexe, Codes0, Codes),
    sortie_noyau_ref_usages:codes_vers_json(fr, reglage(300000, 30000, [], Vds), Codes, KC, Res), Res = sortie(Js, _, _, _).

% F-27 : la référence figée est celle de la 1.1, dont l'annexe dit `incomplet` pour une nécessaire interrompue sans conclusion (la 1.3 : interrompue(incomplet))
ancienne_annexe(code(N, S, D, annexe(C, interrompue(incomplet))), code(N, S, D, annexe(C, incomplet))) :- !.
ancienne_annexe(C, C).

% retire de la sortie les champs ajoutés par la 1.2 (s'ils y sont), et ceux de la 1.3 (F-27) : complet_diagnostic, satisfaction.necessaire_etat ;
% et, pour un code de statut incomplet, satisfaction.necessaire : la 1.1 le disait null, la 1.3 le dit d'après son propre calcul (la nécessaire
% est un calcul séparé : sa valeur ne dépend plus du statut de la suffisante)
sans_ajouts(J0, J) :-
    ( del_dict(usage, J0, _, J1a) -> true ; J1a = J0 ),
    ( del_dict(complet_diagnostic, J1a, _, J1) -> true ; J1 = J1a ),
    lire(J1, [satisfaction, preuves], Ps0), maplist(sans_al_preuve, Ps0, Ps),
    lire(J1, [satisfaction], S0a), put_dict(preuves, S0a, Ps, S0b),
    ( del_dict(necessaire_etat, S0b, _, S0c) -> true ; S0c = S0b ),
    (   get_dict(statut, S0c, "incomplet") -> put_dict(necessaire, S0c, null, S) ; S = S0c ),
    put_dict(satisfaction, J1, S, J).
sans_al_preuve(P0, P) :- ( del_dict(appui_lexical, P0, _, P1) -> true ; P1 = P0 ), ( del_dict(rang, P1, _, P) -> true ; P = P1 ).   % 1.7 : rang

% L1 (docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter) : la référence 1.1 ne connaît pas la note renforcee(_) ; elle n'est pas régénérée. La sortie courante
% peut s'en écarter, et SEULEMENT par le champ exploitabilite.raison, pour un code qui porte la note dans ses raisons de compilation. L'exception est
% écrite d'après le § 5 ter, non d'après la sortie : le code porte une note renforcee(_) (compilation.raisons) ET son statut est « etablissable » (seul
% statut dont la raison L1 corrige) ; la référence garde le texte inchangé ; la sortie courante dit l'un des deux textes du tableau qui portent la note
% (selon la famille) ; tout le reste du code (tous les autres champs, `exploitable` compris) est identique. Pas de note : égalité stricte.
egales_a_la_reference_1_1(Js, JsR) :-
    length(Js, N), length(JsR, N),
    maplist(egal_a_la_reference_1_1, Js, JsR).

egal_a_la_reference_1_1(J, JR) :-
    (   code_qui_porte_la_note(J), lire(J, [satisfaction, statut], "etablissable")
    ->  lire(JR, [exploitabilite, raison], "etablissable : la famille de constructions n'est pas justifiée"),
        lire(J, [exploitabilite, raison], Raison), lire(J, [qualification, famille_justifiee], FJ),
        regles_des_notes(J, R),                       % R est recalculé d'après les raisons de compilation, non lu dans la sortie
        raison_l1_exacte(FJ, R, Texte), Raison == Texte,
        lire(J, [exploitabilite], E), lire(JR, [exploitabilite], ER),
        put_dict(raison, E, "-", E1), put_dict(raison, ER, "-", E1R),
        put_dict(exploitabilite, J, E1, J1), put_dict(exploitabilite, JR, E1R, J1R),
        J1 =@= J1R
    ;   J =@= JR
    ).

% les deux seuls textes que L1 donne à un code etablissable qui porte la note (le tableau du § 5 ter), selon que sa famille est justifiée : EXACTS
raison_l1_exacte(false, R, Texte) :-
    format(string(Texte), "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (~s)", [R]).
raison_l1_exacte(true, R, Texte) :-
    format(string(Texte), "etablissable : suffisante renforcée (~s), plafond F-28", [R]).

% regles_des_notes(+J, -R) : les règles des notes renforcee(Regle) des raisons de compilation (chaînes « ~q »), triées, sans doublon, séparées par « , » ;
% écrit ici d'après le § 5 ter, sans appeler renforcement:part_compilee/2. Une note qui n'est pas renforcee(atome) fait échouer (et donc refuser) le code.
regles_des_notes(J, R) :-
    lire(J, [compilation, raisons], Rs),
    findall(A, ( member(X, Rs), string(X), sub_string(X, 0, _, _, "renforcee("), term_string(T, X), T = renforcee(A), atom(A) ), As0),
    findall(X, ( member(X, Rs), string(X), sub_string(X, 0, _, _, "renforcee(") ), Notes),
    length(Notes, NN), length(As0, NN),
    sort(As0, As), As \== [],
    atomic_list_concat(As, ', ', R0), atom_string(R0, R).

code_qui_porte_la_note(J) :-
    lire(J, [compilation, raisons], Rs), is_list(Rs),
    member(R, Rs), string(R), sub_string(R, 0, _, _, "renforcee(").

:- begin_tests(invariants, [setup(charger_ref)]).

test(la_sortie_privee_de_usage_est_celle_de_la_reference, [forall(un_lot(Nom, Codes, Vds))]) :-
    forall(( member(Usage, [normal, tests]) ),
           ( kc(Usage, KC), forall(member(code(N, _, _, _), Codes), inscrire(N)),
             traduire(Codes, Vds, KC, Js, sortie(_, Ec, SS, Co)),
             sortie_ref(Codes, Vds, KC, JsR, sortie(_, EcR, SSR, CoR)),
             maplist(sans_ajouts, Js, Js1),
             (   egales_a_la_reference_1_1(Js1, JsR), Ec =@= EcR, SS == SSR, Co == CoR -> true
             ;   format(user_error, "lot ~w, K ~w : sortie différente de la référence~n", [Nom, Usage]), fail ) )).

test(chaque_code_a_un_usage_et_chaque_preuve_un_appui_lexical, [forall(un_lot(_, Codes, Vds))]) :-
    kc(normal, KC), traduire(Codes, Vds, KC, Js),
    forall(member(J, Js),
           ( assertion(get_dict(usage, J, _)),
             lire(J, [satisfaction, preuves], Ps),
             forall(member(P, Ps), assertion(get_dict(appui_lexical, P, _))) )).

test(les_champs_ajoutes_sont_les_seuls, [forall(un_lot(_, Codes, Vds))]) :-
    kc(normal, KC), traduire(Codes, Vds, KC, Js), sortie_ref(Codes, Vds, KC, JsR, _),
    length(Js, N), length(JsR, NR), assertion(N == NR),
    forall(nth1(I, Js, J), ( nth1(I, JsR, JR), dict_keys(J, K), dict_keys(JR, KR), msort(K, KS), msort(KR, KRS),
                             append(KRS, [usage, complet_diagnostic], K1), msort(K1, K1S), assertion(KS == K1S) )).    % F-27 : et complet_diagnostic (1.3)

:- end_tests(invariants).

% L'exception exercée sur un code qui porte la note (les lots d'`invariants` n'en ont aucune) : le témoin passe, les mutants de la raison et des autres champs
% sont refusés. Un code etablissable (sans preuve) dont l'index d'essai porte deux notes renforcee(r1) et renforcee(r2) ; famille justifiée ou non.
:- dynamic requetes_index:requete_compilee/8.

% la famille de la ligne est celle que l'index porte (protocole 1.9) ; justifiée ou non selon que la politique l'approuve (FJ)
note_famille(FJ, N, Famille) :-
    note_notation(FJ, N), familles_d_essai:famille_de_l_index(classe, type(v(x), a), Famille).
note_notation(false, 'u_note_f').
note_notation(true, 'u_note_t').

un_code_note(FJ, J, JR) :-
    note_famille(FJ, N, Fam),
    retractall(requetes_index:requete_compilee(N, fr, _, _, _, _, _, _)),
    Q = requete(N, type(v(x), a)),
    assertz(requetes_index:requete_compilee(N, fr, classe, Q, aucune, compilee, [renforcee(r2), renforcee(r1)], Fam)),
    libelle_d_essai(N, fr),
    retractall(codage:familles_justifiees(_)),
    ( FJ == true -> familles_d_essai:entree_de_politique(classe, Q, fr, Entree), assertz(codage:familles_justifiees([Entree])) ; true ),
    Code = code(N, etablissable, [], annexe(complet, etablie)), kc(normal, KC),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], []), [Code], KC, sortie([J0], _, _, _)),
    sortie_noyau_ref_usages:codes_vers_json(fr, reglage(300000, 30000, [], []), [Code], KC, sortie([JR], _, _, _)),
    retractall(codage:familles_justifiees(_)), retractall(requetes_index:requete_compilee(N, fr, _, _, _, _, _, _)),
    sans_ajouts(J0, J).

avec_raison(J0, Texte, J) :- lire(J0, [exploitabilite], E0), put_dict(raison, E0, Texte, E), put_dict(exploitabilite, J0, E, J).

% les six mutants de R (règle fausse, vide, omise, ordre, séparateur, ajout parasite) pour la famille FJ
mutant_de_r(false, M, Texte) :- mutant_r(M, R), format(string(Texte), "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (~s)", [R]).
mutant_de_r(true, M, Texte) :- mutant_r(M, R), format(string(Texte), "etablissable : suffisante renforcée (~s), plafond F-28", [R]).
mutant_r(regle_fausse, "zzz, r2").
mutant_r(regle_vide, "").
mutant_r(regle_omise, "r1").
mutant_r(ordre_non_trie, "r2, r1").
mutant_r(separateur_faux, "r1;r2").
mutant_r(ajout_parasite, "r1, r2), plafond F-28 ; etabli").

:- begin_tests(exception_1_1_code_note, [setup(charger_ref), cleanup(retractall(codage:familles_justifiees(_)))]).

test(le_temoin_est_admis, [forall(member(FJ, [false, true]))]) :-
    un_code_note(FJ, J, JR), assertion(J \=@= JR), assertion(egal_a_la_reference_1_1(J, JR)).
test(le_texte_exact_de_la_famille_non_justifiee, [true(T == "etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (r1, r2)")]) :-
    un_code_note(false, J, _), lire(J, [exploitabilite, raison], T).
test(le_texte_exact_de_la_famille_justifiee, [true(T == "etablissable : suffisante renforcée (r1, r2), plafond F-28")]) :-
    un_code_note(true, J, _), lire(J, [exploitabilite, raison], T).
test(un_mutant_de_r_est_refuse, [forall(( member(FJ, [false, true]), mutant_r(M, _) ))]) :-
    un_code_note(FJ, J, JR), mutant_de_r(FJ, M, Texte), avec_raison(J, Texte, Jm),
    (   egal_a_la_reference_1_1(Jm, JR) -> format(user_error, "mutant ~w admis (famille justifiee ~w)~n", [M, FJ]), fail ; true ).
test(le_texte_de_l_autre_famille_est_refuse, [forall(member(FJ, [false, true]))]) :-
    un_code_note(FJ, J, JR), ( FJ == true -> Autre = false ; Autre = true ), raison_l1_exacte(Autre, "r1, r2", T), avec_raison(J, T, Jm),
    \+ egal_a_la_reference_1_1(Jm, JR).
test(l_ancien_texte_garde_malgre_la_note_est_refuse, [forall(member(FJ, [false, true]))]) :-
    un_code_note(FJ, J, JR), lire(JR, [exploitabilite, raison], Ancien), avec_raison(J, Ancien, Jm), \+ egal_a_la_reference_1_1(Jm, JR).
test(exploitable_promu_est_refuse, [forall(member(FJ, [false, true]))]) :-
    un_code_note(FJ, J, JR), lire(J, [exploitabilite], E0), put_dict(exploitable, E0, true, E), put_dict(exploitabilite, J, E, Jm),
    \+ egal_a_la_reference_1_1(Jm, JR).
test(un_autre_champ_change_est_refuse, [forall(member(FJ, [false, true]))]) :-
    un_code_note(FJ, J, JR), put_dict(complet, J, false, Jm), \+ egal_a_la_reference_1_1(Jm, JR).
test(un_statut_autre_qu_etablissable_exige_l_egalite_stricte) :-
    un_code_note(false, J, JR), lire(J, [satisfaction], S0), put_dict(statut, S0, "etabli", S), put_dict(satisfaction, J, S, Jm),
    \+ egal_a_la_reference_1_1(Jm, JR).
test(sans_la_note_l_egalite_est_stricte) :-
    un_code_note(false, J, JR), lire(J, [compilation], C0), put_dict(raisons, C0, [], C), put_dict(compilation, J, C, Jm),
    \+ egal_a_la_reference_1_1(Jm, JR).

:- end_tests(exception_1_1_code_note).

:- begin_tests(invariants_sans_reference).

test(exploitable_n_est_jamais_promu, [forall(un_lot(_, Codes, Vds))]) :-
    % § 1 : seul un code établi, complet, d'un document complet (K normal) est exploitable ; les usages n'y changent rien
    kc(normal, KC), traduire(Codes, Vds, KC, Js, sortie(_, _, _, DocComplet)),
    forall(member(J, Js),
           ( lire(J, [exploitabilite, exploitable], E), lire(J, [satisfaction, statut], St0), txt(St0, St),
             lire(J, [complet], Cc),
             (   E == true -> assertion(St == etabli), assertion(Cc == true), assertion(DocComplet == true) ; true ) )).

test(aucun_exploitable_avec_un_k_d_essai, [forall(un_lot(_, Codes, Vds))]) :-
    kc(tests, KC), traduire(Codes, Vds, KC, Js),
    forall(member(J, Js), ( lire(J, [exploitabilite, exploitable], E), assertion(E == false), classe_usage(J, C), assertion(C \== certifie) )).

test(un_document_incomplet_n_a_aucun_certifie) :-
    lot_incomplet(Codes, Vds), kc(normal, KC), traduire(Codes, Vds, KC, Js),
    forall(member(J, Js), ( classe_usage(J, C), assertion(C \== certifie) )).

test(l_ordre_des_codes_est_conserve, [forall(un_lot(_, Codes, Vds))]) :-
    kc(normal, KC), traduire(Codes, Vds, KC, Js), notations_des_codes_gardes(Codes, Attendues),
    findall(N, ( member(J, Js), lire(J, [notation], N0), format(string(N), "~w", [N0]) ), Ns), assertion(Ns == Attendues).

test(le_lot_melange_toutes_les_classes) :-               % contrôle du lot : l'ordre n'est pas trivialement celui d'une classe
    lot_complet(Codes, Vds), kc(normal, KC), traduire(Codes, Vds, KC, Js),
    findall(C, ( member(J, Js), classe_usage(J, C) ), Cs), sort(Cs, S),
    assertion(S == [appui_lexical_direct, certifie, exploratoire, hors_usage]).

test(nature_vaut_toujours_presentation, [forall(un_lot(_, Codes, Vds))]) :-
    forall(member(Usage, [normal, tests]),
           ( kc(Usage, KC), traduire(Codes, Vds, KC, Js),
             forall(member(J, Js), ( lire(J, [usage, nature], N0), txt(N0, N), assertion(N == presentation) )) )).

% le mot « plausible » est réservé à une future méthode : il n'est dans aucune valeur de la sortie
valeurs_json(X, V) :- ( is_dict(X) -> get_dict(_, X, Y), valeurs_json(Y, V)
                      ; is_list(X) -> member(Y, X), valeurs_json(Y, V)
                      ; V = X ).
contient_plausible(Js) :-
    member(J, Js), valeurs_json(J, V), ( string(V) ; atom(V) ), V \== null, format(string(S), "~w", [V]),
    sub_string(S, _, _, _, "plausible"), !.
contient_plausible_dans_une_cle(Js) :-
    member(J, Js), cles_json(J, K), format(string(S), "~w", [K]), sub_string(S, _, _, _, "plausible"), !.
cles_json(X, K) :- is_dict(X), ( get_dict(K, X, _) ; get_dict(_, X, Y), cles_json(Y, K) ).
cles_json(X, K) :- is_list(X), member(Y, X), cles_json(Y, K).

test(le_mot_plausible_n_est_dans_aucune_valeur, [forall(un_lot(_, Codes, Vds))]) :-
    forall(member(Usage, [normal, tests]),
           ( kc(Usage, KC), traduire(Codes, Vds, KC, Js),
             assertion(\+ contient_plausible(Js)), assertion(\+ contient_plausible_dans_une_cle(Js)) )).

test(le_mot_plausible_n_est_pas_dans_les_valeurs_d_un_code_a_appui_lexical_direct) :-
    usage_de(1, conditionnel, [mot_egal_type-accepte], complet, avec_hyp, normal, J),
    classe_usage(J, C), assertion(C == appui_lexical_direct), assertion(\+ contient_plausible([J])).

% § 1 : par défaut, les quatre classes sont écrites ; un code exploratoire de classe inclusion est présent
test(sans_option_usages_les_codes_des_quatre_classes_sont_ecrits) :-
    lot_complet(Codes, Vds), kc(normal, KC), traduire(Codes, Vds, KC, Js),
    notations_des_codes_gardes(Codes, Attendues), findall(N, ( member(J, Js), lire(J, [notation], N0), format(string(N), "~w", [N0]) ), Ns),
    assertion(Ns == Attendues),
    forall(member(Cl, [certifie, appui_lexical_direct, exploratoire, hors_usage]),
           assertion(( member(J, Js), classe_usage(J, Cl) ))).

test(un_code_exploratoire_de_classe_inclusion_est_present) :-
    lot_complet(Codes, Vds), kc(normal, KC), traduire(Codes, Vds, KC, Js),
    assertion(( member(J, Js), classe_usage(J, exploratoire), al_usage(J, inclusion) )),
    % le code 3 du lot : candidat, une preuve acceptée d'inclusion
    nth1(3, Js, J3), classe_usage(J3, C3), al_usage(J3, A3), assertion(C3 == exploratoire), assertion(A3 == inclusion).

test(aucun_reglage_par_defaut_ne_retire_un_code, [forall(un_lot(_, Codes, Vds))]) :-
    kc(normal, KC), traduire(Codes, Vds, KC, Js), length(Js, N), notations_des_codes_gardes(Codes, Ns), length(Ns, NA),
    assertion(N == NA).

:- end_tests(invariants_sans_reference).

% ------------------------------------------------------------------------------------------------------------------
% § 4 : le validateur. Les documents sont écrits à la main (d'après les fixtures de test_protocole.pl pour 1.0 et 1.1 : la
% forme de l'existant), la 1.2 y ajoute les champs du § 4.

fx_preuve(_{ referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
             certification: _{positive: true, negative: false}, verificateur: "accepte", hypotheses: [],
             terme: "chose_decrite(e_1)" }).
fx_hyp(_{nature: "lecture_sens", contenu: "sens_suppose(o,w,t)"}).

fx_t1t2([ _{code: "modalite", disponible: false, detail: "non fournie par le noyau 0.3"},
          _{code: "alternative", disponible: false, detail: "non fournie par le noyau 0.3"},
          _{code: "portee", disponible: false, detail: "non fournie par le noyau 0.3"},
          _{code: "ambigu", disponible: false, detail: "non fournie par le noyau 0.3"} ]).

% le code établissable de la 1.0
fx_etablissable_1_0(C) :-
    fx_preuve(P), fx_t1t2(T),
    C = _{ notation: "25F23(LION)",
           satisfaction: _{statut: "etablissable", preuves: [P], necessaire: true},
           compilation: _{statut: "compilee", raisons: []},
           qualification: _{k: "k-1", famille_justifiee: false, connaissances_non_attestees: null, connaissances_contestees: null},
           exploitabilite: _{exploitable: false, raison: "établissable, non établi"},
           hypotheses: [], complet: true,
           raisons_non_etablissement: [ _{code: "appui_manquant", disponible: true, detail: _{atomes: ["entite(e_1, lion)"]}} | T ] }.
% le code conditionnel de la 1.0
fx_conditionnel_1_0(C) :-
    fx_preuve(P0), fx_t1t2(T),
    H = _{nature: "sens_suppose", contenu: "table est un meuble"},
    P = P0.put(_{certification: _{positive: false, negative: false}, hypotheses: [H], terme: "hypothese(e_2)"}),
    C = _{ notation: "41A711",
           satisfaction: _{statut: "conditionnel", preuves: [P], necessaire: null},
           compilation: _{statut: "compilee", raisons: []},
           qualification: _{k: "k-1", famille_justifiee: false, connaissances_non_attestees: null, connaissances_contestees: null},
           exploitabilite: _{exploitable: false, raison: "conditionnel"},
           hypotheses: [H], complet: true,
           raisons_non_etablissement: [ _{code: "hypothese_requise", disponible: true,
                                          detail: _{hypotheses: ["sens_suppose : table est un meuble"]}} | T ] }.
fx_versions(_{ moteur: "1.1.0", noyau: "0.3", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-1", analyseur: "udpipe 1.4",
               reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                           delai_doux: "noyau"} }).
fx_couts(_{lecture: 12, compilation: 3, indexation: 4, raisonnement: 50, verification: 7}).
fx_ecart(_{notation: "25F23(LION)", portee: "substitution", referents: _{x: "e_3"}, fondements: ["fondement-1"]}).

% le document 1.0
fx_doc_1_0(Doc) :-
    fx_etablissable_1_0(C1), fx_conditionnel_1_0(C2), fx_ecart(E), fx_versions(V), fx_couts(Cs),
    Doc = _{ protocole: "1.0", document: "d1", raisonneur: "noyau-0.3",
             qualification: "noyau 0.3, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: true, codes: [C1, C2], ecartes: [E], diagnostic: null, couts_ms: Cs, interruption: null, erreur: null }.

% la qualification et les hypothèses de la 1.1
fx_q11(C0, C) :-
    Q = C0.qualification.put(_{connaissances_non_attestees: [], connaissances_contestees: [], postulats: []}),
    C = C0.put(qualification, Q).
fx_conditionnel_1_1(C) :-
    fx_conditionnel_1_0(C0), fx_q11(C0, C1), fx_hyp(H),
    S1 = C1.satisfaction, nth0(0, S1.preuves, P0), P1 = P0.put(hypotheses, [H]),
    S2 = S1.put(preuves, [P1]), C = C1.put(_{satisfaction: S2, hypotheses: [H]}).
fx_etablissable_1_1(C) :- fx_etablissable_1_0(C0), fx_q11(C0, C).
% un code établi, exploitable
fx_etabli_1_1(C) :-
    fx_etablissable_1_1(C0),
    C1 = C0.put(_{satisfaction: C0.satisfaction.put(statut, "etabli"), raisons_non_etablissement: [],
                  exploitabilite: _{exploitable: true, raison: "établi, complet, sans hypothèse, compilation complète"}}),
    C = C1.put(qualification, C1.qualification.put(famille_justifiee, true)).
% un code rejeté par le vérificateur (une preuve rejetée, C+ faux)
fx_rejete_1_1(C) :-
    fx_etablissable_1_1(C0), nth0(0, C0.satisfaction.preuves, P0),
    P = P0.put(_{verificateur: "rejete", certification: _{positive: false, negative: false}}),
    S = C0.satisfaction.put(_{statut: "rejete_par_le_verificateur", preuves: [P]}),
    fx_t1t2(T), C = C0.put(_{satisfaction: S, notation: "25F23(CHAT)",
                              raisons_non_etablissement: [ _{code: "appui_manquant", disponible: true, detail: _{atomes: ["entite(e_1, lion)"]}} | T ]}).

fx_versions_1_1(V) :-
    fx_versions(V0),
    V = V0.put(_{noyau: "0.4", k: "k-04", k_mode: _{mode: "attestees_seules", options: [], usage: "normal"},
                 langues: _{texte: "fr", requete: "fr"}}).

fx_doc_1_1(Doc) :-
    fx_etablissable_1_1(C1), fx_conditionnel_1_1(C2), fx_ecart(E), fx_couts(Cs), fx_versions_1_1(V),
    Doc = _{ protocole: "1.1", document: "d1", raisonneur: "noyau-0.4",
             qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: true, codes: [C1, C2], ecartes: [E], diagnostic: null, couts_ms: Cs, interruption: null, erreur: null }.

% --- la 1.2 : usage par code, appui_lexical par preuve ---
fx_usage(Classe, AL, Raison, _{classe: Classe, appui_lexical: AL, raison: Raison, nature: "presentation"}).

% avec_usage(+C0, +ClasseUsage, +ClasseDuCode, +ClassesDesPreuves, -C)
avec_usage(C0, Cl, AL, ALs, C) :-
    fx_usage(Cl, AL, "règle du § 3", U),
    lire(C0, [satisfaction, preuves], Ps0), length(Ps0, N), length(ALs, N),
    maplist([P0, A, P]>>put_dict(appui_lexical, P0, A, P), Ps0, ALs, Ps),
    S = C0.satisfaction.put(preuves, Ps), C = C0.put(_{satisfaction: S, usage: U}).

fx_a_1_2(C) :- fx_etabli_1_1(C00), C0 = C00.put(notation, "25F23(TIGRE)"), avec_usage(C0, "certifie", "inclusion", ["inclusion"], C).                   % exploitable
fx_b_1_2(C) :- fx_conditionnel_1_1(C0), avec_usage(C0, "appui_lexical_direct", "mot_egal_type", ["mot_egal_type"], C).
fx_c_1_2(C) :- fx_etablissable_1_1(C0), avec_usage(C0, "exploratoire", "direct", ["direct"], C).
fx_d_1_2(C) :- fx_rejete_1_1(C0), avec_usage(C0, "hors_usage", null, ["direct"], C).                           % sans preuve acceptée

fx_doc_1_2(Doc) :-
    fx_a_1_2(A), fx_b_1_2(B), fx_c_1_2(C), fx_d_1_2(D), fx_ecart(E), fx_couts(Cs), fx_versions_1_1(V),
    Doc = _{ protocole: "1.2", document: "d1", raisonneur: "noyau-0.4",
             qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: true, codes: [A, B, C, D], ecartes: [E], diagnostic: null, couts_ms: Cs, interruption: null, erreur: null }.
% indices des codes du document 1.2 : 0 A (certifie), 1 B (appui_lexical_direct), 2 C (exploratoire), 3 D (hors_usage)

% un document 1.2 interrompu : codes C (0) et B (1), complet faux partout, B exploratoire
fx_doc_1_2_interrompu(Doc) :-
    fx_c_1_2(C), fx_b_1_2(B0), avec_usage(B0, "exploratoire", "mot_egal_type", ["mot_egal_type"], B), fx_couts(Cs), fx_versions_1_1(V),
    Interr = _{code: "budget_interrompu", disponible: true, detail: _{delai_ms: 1}}, fx_t1t2(T),
    fx_conditionnel_1_1(Cn), nth0(0, Cn.raisons_non_etablissement, HypReq),
    C1 = C.put(_{complet: false, exploitabilite: _{exploitable: false, raison: "document interrompu"},
                 raisons_non_etablissement: [Interr|T]}),
    B1 = B.put(_{complet: false, exploitabilite: _{exploitable: false, raison: "document interrompu"},
                 raisons_non_etablissement: [Interr, HypReq|T]}),
    Doc = _{ protocole: "1.2", document: "d1", raisonneur: "noyau-0.4",
             qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: false, codes: [C1, B1], ecartes: null, diagnostic: null, couts_ms: Cs,
             interruption: _{cause: "delai", phase: "satisfaction"}, erreur: null }.

% les mutations : chemins avec index de liste à partir de 0 ; chemin des erreurs du validateur : index à partir de 1
maj([K], V, D0, D) :- !, ( is_dict(D0) -> put_dict(K, D0, V, D) ; set_nth(K, D0, V, D) ).
maj([K|Ks], V, D0, D) :- get_in(K, D0, X0), maj(Ks, V, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
sup([K], D0, D) :- !, del_dict(K, D0, _, D).
sup([K|Ks], D0, D) :- get_in(K, D0, X0), sup(Ks, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
get_in(K, D, X) :- ( is_dict(D) -> get_dict(K, D, X) ; nth0(K, D, X) ).
set_nth(I, L0, X, L) :- length(P, I), append(P, [_|S], L0), append(P, [X|S], L).

valide(Doc, Es) :- protocole:valider_sortie(Doc, Es).
refuse(Doc, Es) :- valide(Doc, Es), Es \== [].
chemin_val(L, A) :- maplist([X, Y]>>( integer(X) -> Y is X + 1 ; Y = X ), L, L1), atomic_list_concat(L1, '/', A).
nomme(Es, Chemin) :-
    ( is_list(Chemin) -> chemin_val(Chemin, A) ; A = Chemin ),
    member(erreur(C, _), Es), format(atom(CA), "~w", [C]), CA == A, !.
nomme_un_de(Es, Chemins) :- member(C, Chemins), nomme(Es, C), !.

mut(Op, Doc) :- fx_doc_1_2(D0), appliquer(Op, D0, Doc).
appliquer(maj(P, V), D0, D) :- maj(P, V, D0, D).
appliquer(sup(P), D0, D) :- sup(P, D0, D).
appliquer([Op|Ops], D0, D) :- !, appliquer(Op, D0, D1), appliquer(Ops, D1, D).
appliquer([], D, D).

:- begin_tests(validateur).

% --- les versions : chacune avec sa forme ---
test(un_document_1_0_conforme_est_accepte) :- fx_doc_1_0(D), valide(D, Es), assertion(Es == []).
test(un_document_1_1_conforme_est_accepte) :- fx_doc_1_1(D), valide(D, Es), assertion(Es == []).
test(un_document_1_2_conforme_est_accepte) :- fx_doc_1_2(D), valide(D, Es), assertion(Es == []).
test(un_document_1_2_interrompu_conforme_est_accepte) :- fx_doc_1_2_interrompu(D), valide(D, Es), assertion(Es == []).

test(un_document_1_2_sans_code_est_accepte) :-               % limite
    mut([maj([codes], []), maj([ecartes], [])], D), valide(D, Es), assertion(Es == []).

% la 1.9 est une version connue (la liste des inconnues commence à la 2.0)
test(une_version_inconnue_est_refusee, [forall(member(V, ["2.0", "1.12", "1"]))]) :-
    mut(maj([protocole], V), D), refuse(D, Es), assertion(nomme(Es, [protocole])).

test(usage_dans_un_document_1_1_est_refuse) :-               % 1.1 : sa forme n'a pas `usage` (schéma fermé)
    fx_doc_1_1(D0), fx_usage("exploratoire", "direct", "x", U), maj([codes, 1, usage], U, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, usage])).

test(usage_dans_un_document_1_0_est_refuse) :-
    fx_doc_1_0(D0), fx_usage("exploratoire", "direct", "x", U), maj([codes, 1, usage], U, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, usage])).

test(appui_lexical_dans_une_preuve_1_1_est_refuse) :-
    fx_doc_1_1(D0), maj([codes, 1, satisfaction, preuves, 0, appui_lexical], "direct", D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, preuves, 0, appui_lexical])).

test(un_code_1_2_sans_usage_est_refuse, [forall(member(I, [0, 1, 2, 3]))]) :-
    mut(sup([codes, I, usage]), D), refuse(D, Es), assertion(nomme(Es, [codes, I, usage])).

test(une_preuve_1_2_sans_appui_lexical_est_refusee, [forall(member(I, [0, 1, 2, 3]))]) :-
    mut(sup([codes, I, satisfaction, preuves, 0, appui_lexical]), D), refuse(D, Es),
    assertion(nomme(Es, [codes, I, satisfaction, preuves, 0, appui_lexical])).

% --- le schéma fermé de usage ---
test(un_champ_inconnu_dans_usage_est_refuse) :-
    mut(maj([codes, 1, usage, confiance], 0.9), D), refuse(D, Es), assertion(nomme(Es, [codes, 1, usage, confiance])).

test(un_champ_manquant_dans_usage_est_refuse, [forall(member(K, [classe, appui_lexical, raison, nature]))]) :-
    mut(sup([codes, 1, usage, K]), D), refuse(D, Es), assertion(nomme(Es, [codes, 1, usage, K])).

test(une_classe_d_usage_hors_vocabulaire_est_refusee, [forall(member(V, ["plausible", "probable", "", "Certifie", 1, null]))]) :-
    mut(maj([codes, 1, usage, classe], V), D), refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 1, usage, classe]])).

test(un_appui_lexical_de_code_hors_vocabulaire_est_refuse, [forall(member(V, ["indirect", "", "Direct", 1, true]))]) :-
    mut(maj([codes, 2, usage, appui_lexical], V), D), refuse(D, Es), assertion(nomme(Es, [codes, 2, usage, appui_lexical])).

test(un_appui_lexical_de_preuve_hors_vocabulaire_est_refuse, [forall(member(V, ["indirect", "", 1, null]))]) :-
    % la classe d'une preuve n'est jamais nulle (§ 2 : sans appui lexical, mot_egal_type)
    mut(maj([codes, 2, satisfaction, preuves, 0, appui_lexical], V), D), refuse(D, Es),
    assertion(nomme(Es, [codes, 2, satisfaction, preuves, 0, appui_lexical])).

test(nature_autre_que_presentation_est_refusee, [forall(member(V, ["verite", "", "Presentation", null]))]) :-
    mut(maj([codes, 1, usage, nature], V), D), refuse(D, Es), assertion(nomme(Es, [codes, 1, usage, nature])).

test(raison_non_chaine_est_refusee, [forall(member(V, [1, null, true]))]) :-
    mut(maj([codes, 1, usage, raison], V), D), refuse(D, Es), assertion(nomme(Es, [codes, 1, usage, raison])).

% --- la cohérence ---
test(certifie_sans_exploitable_est_refuse) :-                % C : exploitable faux, usage certifie
    mut([maj([codes, 2, usage, classe], "certifie")], D), refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 2, usage, classe], [codes, 2, exploitabilite, exploitable]])).

test(exploitable_sans_certifie_est_refuse, [forall(member(Cl, ["exploratoire", "appui_lexical_direct", "hors_usage"]))]) :-
    mut(maj([codes, 0, usage, classe], Cl), D), refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 0, usage, classe], [codes, 0, exploitabilite, exploitable]])).

test(certifie_exploitable_en_classe_inclusion_est_accepte) :- % contre-épreuve : le code A du document conforme (certifie, inclusion)
    fx_doc_1_2(D), nth0(0, D.codes, A), assertion(A.usage.appui_lexical == "inclusion"), valide(D, Es), assertion(Es == []).

test(appui_lexical_direct_sur_un_statut_interdit_est_refuse) :-
    % C : etablissable ; ses preuves et sa classe sont mises à mot_egal_type, complet vrai : seul le statut est en cause
    mut([maj([codes, 2, usage, classe], "appui_lexical_direct"), maj([codes, 2, usage, appui_lexical], "mot_egal_type"),
         maj([codes, 2, satisfaction, preuves, 0, appui_lexical], "mot_egal_type")], D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 2, usage, classe], [codes, 2, satisfaction, statut]])).

test(appui_lexical_direct_sur_un_code_incomplet_est_refuse) :-
    fx_doc_1_2_interrompu(D0), maj([codes, 1, usage, classe], "appui_lexical_direct", D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, usage, classe], [codes, 1, complet]])).

test(appui_lexical_direct_de_classe_direct_est_refuse, [forall(member(AL, ["direct", "inclusion"]))]) :-
    % B : conditionnel, complet ; la classe du code et celle de sa preuve sont mises à AL : seule la classe exclut la règle 2
    mut([maj([codes, 1, usage, appui_lexical], AL), maj([codes, 1, satisfaction, preuves, 0, appui_lexical], AL)], D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, usage, classe], [codes, 1, usage, appui_lexical]])).

test(appui_lexical_direct_sans_classe_est_refuse) :-
    mut(maj([codes, 3, usage, classe], "appui_lexical_direct"), D), refuse(D, Es),
    assertion(Es \== []).

test(la_classe_d_un_code_n_est_pas_celle_de_sa_preuve_acceptee, [forall(member(AL, ["mot_egal_type", "inclusion", null]))]) :-
    % C : une preuve acceptée de classe direct ; le code dit autre chose (les autres règles restent satisfaites : classe exploratoire)
    mut(maj([codes, 2, usage, appui_lexical], AL), D), refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 2, usage, appui_lexical], [codes, 2, satisfaction, preuves, 0, appui_lexical]])).

test(un_code_sans_preuve_acceptee_a_une_classe_nulle) :-      % D : preuve rejetée ; classe non nulle refusée
    mut(maj([codes, 3, usage, appui_lexical], "direct"), D), refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 3, usage, appui_lexical]])).

test(la_classe_du_code_est_la_meilleure_des_preuves_acceptees) :-
    % C avec deux preuves acceptées, de classes direct et inclusion : le code vaut direct (la meilleure), non inclusion (la pire)
    fx_c_1_2(C0), nth0(0, C0.satisfaction.preuves, P0), P1 = P0.put(_{appui_lexical: "direct"}),
    P2 = P0.put(_{appui_lexical: "inclusion", referents: _{x: "e_9"}, terme: "chose_decrite(e_9)"}),
    S = C0.satisfaction.put(preuves, [P1, P2]), C = C0.put(satisfaction, S),
    fx_doc_1_2(D0), maj([codes, 2], C, D0, D),
    valide(D, Es), assertion(Es == []),
    maj([codes, 2, usage, appui_lexical], "inclusion", D, Dm), refuse(Dm, Esm),
    assertion(nomme_un_de(Esm, [[codes, 2, usage, appui_lexical], [codes, 2, satisfaction, preuves, 1, appui_lexical]])),
    maj([codes, 2, usage, appui_lexical], "mot_egal_type", D, Dn), refuse(Dn, Esn), assertion(Esn \== []).

% --- usages_filtres ---
fx_filtres(Retenus, Omis, _{retenus: Retenus, omis: Omis}).

% un document dont les codes sont certifie et exploratoire seulement (A, C), avec une option usages = [certifie, exploratoire]
fx_doc_filtre(Doc) :-
    fx_doc_1_2(D0), fx_a_1_2(A), fx_c_1_2(C), maj([codes], [A, C], D0, D1),
    fx_filtres(["certifie", "exploratoire"], _{appui_lexical_direct: 1, hors_usage: 1}, F),
    maj([usages_filtres], F, D1, Doc).

test(un_document_filtre_conforme_est_accepte) :-
    fx_doc_filtre(D), valide(D, Es), assertion(Es == []).

test(un_document_sans_filtre_n_a_pas_besoin_de_usages_filtres) :-
    fx_doc_1_2(D), assertion(\+ get_dict(usages_filtres, D, _)), valide(D, Es), assertion(Es == []).

test(usages_filtres_avec_les_quatre_classes_et_rien_d_omis_est_accepte) :-
    fx_doc_1_2(D0), fx_filtres(["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"], _{}, F),
    maj([usages_filtres], F, D0, D), valide(D, Es), assertion(Es == []).

test(un_code_d_une_classe_non_retenue_est_refuse) :-         % « les codes d'une classe absente de la liste ne sont pas écrits »
    fx_doc_filtre(D0), fx_filtres(["certifie"], _{appui_lexical_direct: 1, exploratoire: 1, hors_usage: 1}, F),
    maj([usages_filtres], F, D0, D), refuse(D, Es), assertion(Es \== []).

test(des_codes_omis_alors_que_les_quatre_classes_sont_retenues_est_refuse) :-   % la somme des omis est fausse : rien n'est omis
    fx_doc_1_2(D0), fx_filtres(["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"], _{hors_usage: 2}, F),
    maj([usages_filtres], F, D0, D), refuse(D, Es), assertion(Es \== []).

test(une_classe_a_la_fois_retenue_et_omise_est_refusee) :-
    fx_doc_filtre(D0), fx_filtres(["certifie", "exploratoire"], _{exploratoire: 1, hors_usage: 1}, F),
    maj([usages_filtres], F, D0, D), refuse(D, Es), assertion(Es \== []).

test(un_nombre_omis_negatif_ou_non_entier_est_refuse, [forall(member(N, [-1, 1.5, "2", null]))]) :-
    fx_doc_filtre(D0), fx_filtres(["certifie", "exploratoire"], _{appui_lexical_direct: N, hors_usage: 1}, F),
    maj([usages_filtres], F, D0, D), refuse(D, Es), assertion(Es \== []).

test(une_classe_inconnue_dans_retenus_ou_omis_est_refusee) :-
    fx_doc_filtre(D0), fx_filtres(["certifie", "exploratoire", "probable"], _{appui_lexical_direct: 1, hors_usage: 1}, F1),
    maj([usages_filtres], F1, D0, D1), refuse(D1, Es1), assertion(Es1 \== []),
    fx_filtres(["certifie", "exploratoire"], _{appui_lexical_direct: 1, hors_usage: 1, probable: 1}, F2),
    maj([usages_filtres], F2, D0, D2), refuse(D2, Es2), assertion(Es2 \== []).

test(retenus_vide_est_refuse) :-                             % l'option est une liste non vide
    fx_doc_1_2(D0), fx_filtres([], _{certifie: 1, appui_lexical_direct: 1, exploratoire: 1, hors_usage: 1}, F),
    maj([usages_filtres], F, D0, D), refuse(D, Es), assertion(Es \== []).

test(un_champ_inconnu_dans_usages_filtres_est_refuse) :-
    fx_doc_filtre(D0), maj([usages_filtres, extra], 1, D0, D), refuse(D, Es), assertion(Es \== []).

test(usages_filtres_sans_omis_ou_sans_retenus_est_refuse, [forall(member(K, [retenus, omis]))]) :-
    fx_doc_filtre(D0), sup([usages_filtres, K], D0, D), refuse(D, Es), assertion(Es \== []).

test(usages_filtres_dans_un_document_1_1_est_refuse) :-
    fx_doc_1_1(D0), fx_filtres(["certifie"], _{}, F), maj([usages_filtres], F, D0, D), refuse(D, Es), assertion(Es \== []).

:- end_tests(validateur).

% ------------------------------------------------------------------------------------------------------------------
% § 4 : l'option d'entrée `usages`

entree_avec(Usages, D) :- D = _{id: "o1", texte: "Un lion.", langue: "fr", options: _{usages: Usages}}.

:- begin_tests(option_usages).

test(une_liste_de_classes_connues_est_acceptee,
     [forall(member(L, [["certifie"], ["appui_lexical_direct"], ["exploratoire"], ["hors_usage"],
                        ["certifie", "appui_lexical_direct"], ["hors_usage", "certifie"],
                        ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]]))]) :-
    entree_avec(L, D), protocole:lire_entree(D, R, description), assertion(R = ok(_)),
    R = ok(Doc), assertion(get_dict(usages, Doc.options, _)).

test(une_classe_inconnue_donne_champ_invalide_options_usages,
     [forall(member(L, [["certifie", "probable"], ["zzz"], ["plausible"], ["Certifie"], ["exploratoire", ""]]))]) :-
    entree_avec(L, D), protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usages', _)).

test(plausible_n_est_plus_une_classe_de_l_option) :-
    entree_avec(["plausible"], D), protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, _, _)).

test(une_liste_vide_est_refusee) :-
    entree_avec([], D), protocole:lire_entree(D, R, description), assertion(R = erreur(_, _, _)),
    R = erreur(Code, Champ, _), assertion(Code == champ_invalide), assertion(Champ == 'options.usages').

test(une_valeur_qui_n_est_pas_une_liste_est_refusee, [forall(member(V, ["certifie", 1, true, _{certifie: true}]))]) :-
    entree_avec(V, D), protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usages', _)).

test(un_element_qui_n_est_pas_une_chaine_est_refuse, [forall(member(V, [[1], [null], [["certifie"]], [true]]))]) :-
    entree_avec(V, D), protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usages', _)).

test(sans_option_usages_l_entree_reste_acceptee) :-
    D = _{id: "o1", texte: "Un lion.", langue: "fr"}, protocole:lire_entree(D, R, description), assertion(R = ok(_)).

test(les_options_existantes_restent_acceptees_avec_usages) :-
    D = _{id: "o1", texte: "Un lion.", langue: "fr", options: _{budget: 100, delai_ms: 50, diagnostic: true, usages: ["certifie"]}},
    protocole:lire_entree(D, R, description), assertion(R = ok(_)).

test(une_option_inconnue_est_toujours_refusee) :-
    D = _{id: "o1", texte: "Un lion.", langue: "fr", options: _{usagez: ["certifie"]}},
    protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usagez', _)).

test(une_option_budget_fautive_reste_refusee_avec_usages_valide) :-
    D = _{id: "o1", texte: "Un lion.", langue: "fr", options: _{budget: 0, usages: ["certifie"]}},
    protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.budget', _)).

% --- amendement du 14/12 (§ 4) : une classe répétée rend champ_invalide (options.usages) ; pas de dédoublonnage implicite ---

test(une_classe_repetee_est_refusee_repetition_simple,
     [forall(member(L, [["certifie", "certifie"], ["exploratoire", "exploratoire"], ["hors_usage", "hors_usage"],
                        ["appui_lexical_direct", "appui_lexical_direct"],
                        ["exploratoire", "exploratoire", "exploratoire"]]))]) :-
    entree_avec(L, D), protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usages', _)).

test(une_classe_repetee_est_refusee_repetition_non_adjacente,
     [forall(member(L, [["certifie", "exploratoire", "certifie"],
                        ["hors_usage", "certifie", "appui_lexical_direct", "hors_usage"],
                        ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage", "certifie"],
                        ["exploratoire", "certifie", "exploratoire", "hors_usage"]]))]) :-
    entree_avec(L, D), protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usages', _)).

test(la_repetition_est_refusee_avec_d_autres_options_valides) :-
    D = _{id: "o1", texte: "Un lion.", langue: "fr", options: _{budget: 100, diagnostic: true, usages: ["certifie", "certifie"]}},
    protocole:lire_entree(D, R, description), assertion(R = erreur(champ_invalide, 'options.usages', _)).

test(contre_epreuve_les_quatre_classes_distinctes_dans_tous_les_ordres_sont_acceptees,
     [forall(member(L, [["hors_usage", "exploratoire", "appui_lexical_direct", "certifie"],
                        ["exploratoire", "certifie", "hors_usage", "appui_lexical_direct"],
                        ["appui_lexical_direct", "hors_usage", "certifie", "exploratoire"]]))]) :-
    entree_avec(L, D), protocole:lire_entree(D, R, description), assertion(R = ok(_)).

:- end_tests(option_usages).

% ------------------------------------------------------------------------------------------------------------------
% § 2 et § 4 (amendement du 14/12, après revue) : la `raison` d'un usage `appui_lexical_direct` dit l'absence d'appui lexical quand
% aucune preuve acceptée du code n'a d'appui lexical (par exemple une preuve par la seule clé d'un nom).
%
% Critère retenu (la spécification ne fige pas la phrase) : la raison, mise en minuscules, sans accents et sans « _ », contient
% « appui lexical » avec, dans les 40 caractères qui précèdent ou qui suivent, un marqueur de négation ou d'absence : aucun
% (aucun, aucune), sans, absen (absence, absent), « pas d » (pas d'appui, pas de), « n'a pas ». Il est robuste aux tournures
% (« aucun appui lexical », « sans appui lexical », « absence d'appui lexical », « aucune preuve acceptée n'a d'appui lexical »,
% « appui lexical : aucun »), et il ne se déclenche pas sur la raison ordinaire (« règle 2 : …, appui lexical mot_egal_type »),
% ce que la contre-épreuve vérifie. La présence de la mention est donc testée, jamais le texte exact.

sans_accent(C0, C) :- ( sub_atom('éèêëàâäîïôöûùüç’', I, 1, _, A), char_code(A, C0) -> sub_atom('eeeeaaaiioouuuc''', I, 1, _, B), char_code(B, C) ; C = C0 ).

normalise(T, N) :-
    text_to_string(T, S0), string_lower(S0, S1), string_codes(S1, Cs0), maplist(sans_accent, Cs0, Cs1),
    maplist([C0, C]>>( C0 == 0'_ -> C = 0'\s ; C = C0 ), Cs1, Cs), atom_codes(N, Cs).

marqueur_d_absence(M) :- member(M, [aucun, sans, absen, 'pas d', 'n''a pas']).

% dit_absence_d_appui_lexical(+Raison) : réussit si la raison mentionne l'absence d'appui lexical (critère ci-dessus)
dit_absence_d_appui_lexical(Raison) :-
    normalise(Raison, N), atom_length(N, Len),
    sub_atom(N, B, 13, _, 'appui lexical'),
    B0 is max(0, B - 40), LB is B - B0, sub_atom(N, B0, LB, _, Avant),
    Ap is B + 13, LA is min(40, Len - Ap), sub_atom(N, Ap, LA, _, Apres),
    marqueur_d_absence(M), ( sub_atom(Avant, _, _, _, M) ; sub_atom(Apres, _, _, _, M) ), !.

% la préparation : des preuves avec leur verdict -> le code traduit
preuve_de(Id, Classe, P) :- ( Classe == aucun ; memberchk(Classe, [mot_egal_type, direct, inclusion]) ), !, preuve_de_classe(Id, Classe, P).
preuve_de(Id, Nom, P) :- jug_non_lexical(Nom, J), preuve_u(Id, fr-fr, [J], [], P).

% usage_des(+PVs, +Statut, +KCu, -J) : PVs : [Id-Classe-Verdict] ; le code est complet
usage_des(PVs, St, KCu, J) :-
    findall(P-V, ( member(Id-Cl-Vd, PVs), preuve_de(Id, Cl, P),
                   ( Vd == absent -> V = none ; atom_string(Vd, VS), verdict_note(P, VS, V) ) ), PVl),
    pairs_keys(PVl, Ps), pairs_values(PVl, Vs0), exclude(==(none), Vs0, Vds),
    code_u(1, St, Ps, complet, C), kc(KCu, KC), traduire([C], Vds, KC, [J]).

sans_appui_lexical_cas([aucun | Ns]) :- non_lexicaux(Ns).

:- begin_tests(raison_sans_appui_lexical).

test(le_critere_reconnait_les_tournures_d_absence,
     [forall(member(R, ["aucun appui lexical", "règle 2 : sans appui lexical", "Absence d'appui lexical",
                        "règle 2 : statut conditionnel, code complet, aucune preuve acceptée n'a d'appui lexical",
                        "règle 2 : appui_lexical : aucun", "règle 2 : pas d'appui lexical (preuve par la clé d'un nom)",
                        "règle 2 : l'appui lexical est absent"]))]) :-
    assertion(dit_absence_d_appui_lexical(R)).

test(le_critere_ne_reconnait_pas_la_raison_ordinaire,
     [forall(member(R, ["règle 2 : statut conditionnel, code complet, appui lexical mot_egal_type",
                        "règle 2 : statut etabli, code complet, appui lexical mot_egal_type",
                        "règle 3 : statut conditionnel, au moins une preuve acceptée", ""]))]) :-
    assertion(\+ dit_absence_d_appui_lexical(R)).

% un code sans aucun appui lexical (preuve vide, ou par une clé, un alias, une égalité, une négation, une contrainte)
test(la_raison_dit_l_absence_d_appui_lexical,
     [forall(( member(St, [conditionnel, etabli]), sans_appui_lexical_cas(Ns), member(N, Ns) ))]) :-
    usage_des([p1-N-accepte], St, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    al_usage(J, A), assertion(A == mot_egal_type),
    lire(J, [usage, raison], R), assertion(dit_absence_d_appui_lexical(R)).

% la contre-épreuve : avec un appui lexical, la raison ne dit rien de tel
test(la_raison_ne_dit_pas_l_absence_quand_une_preuve_acceptee_a_un_appui_lexical, [forall(member(St, [conditionnel, etabli]))]) :-
    usage_des([p1-mot_egal_type-accepte], St, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    lire(J, [usage, raison], R), assertion(\+ dit_absence_d_appui_lexical(R)).

test(la_raison_differe_selon_la_presence_d_un_appui_lexical) :-
    usage_des([p1-aucun-accepte], conditionnel, tests, J0), usage_des([p1-mot_egal_type-accepte], conditionnel, tests, J1),
    lire(J0, [usage, raison], R0), lire(J1, [usage, raison], R1), assertion(R0 \== R1).

% limite : plusieurs preuves acceptées, l'une avec un appui lexical, l'autre sans : « aucune preuve acceptée n'a d'appui » est faux
test(une_seule_preuve_acceptee_avec_appui_lexical_suffit_a_ne_rien_dire,
     [forall(member(PVs, [ [p1-aucun-accepte, p2-mot_egal_type-accepte], [p1-mot_egal_type-accepte, p2-aucun-accepte],
                           [p1-cle-accepte, p2-mot_egal_type-accepte], [p1-aucun-accepte, p2-cle-accepte, p3-mot_egal_type-accepte] ]))]) :-
    usage_des(PVs, conditionnel, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    lire(J, [usage, raison], R), assertion(\+ dit_absence_d_appui_lexical(R)).

% limite : plusieurs preuves acceptées, aucune avec un appui lexical
test(plusieurs_preuves_acceptees_sans_appui_lexical_la_raison_le_dit,
     [forall(member(PVs, [ [p1-aucun-accepte, p2-aucun-accepte], [p1-cle-accepte, p2-alias-accepte],
                           [p1-aucun-accepte, p2-egal-accepte, p3-negation-accepte] ]))]) :-
    usage_des(PVs, conditionnel, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    lire(J, [usage, raison], R), assertion(dit_absence_d_appui_lexical(R)).

% seules les preuves acceptées comptent : « aucune preuve acceptée du code n'a d'appui lexical »
test(une_preuve_rejetee_avec_appui_lexical_ne_compte_pas) :-
    usage_des([p1-aucun-accepte, p2-mot_egal_type-rejete], conditionnel, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    lire(J, [usage, raison], R), assertion(dit_absence_d_appui_lexical(R)).

test(une_preuve_non_verifiee_avec_appui_lexical_ne_compte_pas) :-
    usage_des([p1-cle-accepte, p2-mot_egal_type-non_verifie], conditionnel, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    lire(J, [usage, raison], R), assertion(dit_absence_d_appui_lexical(R)).

test(une_preuve_rejetee_sans_appui_lexical_ne_change_rien) :-
    usage_des([p1-mot_egal_type-accepte, p2-aucun-rejete], conditionnel, tests, J),
    classe_usage(J, U), assertion(U == appui_lexical_direct),
    lire(J, [usage, raison], R), assertion(\+ dit_absence_d_appui_lexical(R)).

% l'invariant du § 1 : dire l'absence ne change ni le statut, ni les hypothèses, ni l'exploitabilité, ni la classe
test(dire_l_absence_ne_change_ni_le_statut_ni_l_exploitabilite) :-
    usage_des([p1-cle-accepte], conditionnel, tests, J),
    lire(J, [satisfaction, statut], S0), txt(S0, S), assertion(S == conditionnel),
    lire(J, [exploitabilite, exploitable], Ex), assertion(Ex == false),
    lire(J, [usage, nature], Na), txt(Na, Nat), assertion(Nat == presentation),
    al_preuves(J, As), assertion(As == [mot_egal_type]).

% le validateur ne distingue pas la raison : une raison libre reste conforme (§ 4 : « en clair »)
test(la_raison_est_un_texte_non_vide_meme_sans_appui_lexical) :-
    usage_des([p1-aucun-accepte], conditionnel, tests, J),
    lire(J, [usage, raison], R), assertion(( string(R) ; atom(R) )), assertion(R \== ""), assertion(R \== '').

% généralisation : sur des codes tirés au hasard (graine OEDIPAMAAS_GRAINE_USAGES), la raison d'un appui_lexical_direct dit
% l'absence si et seulement si aucune preuve acceptée n'a de jugement lexical (chemin ou couverture) ; la référence est écrite ici
test(general_la_raison_dit_l_absence_si_et_seulement_si_aucune_preuve_acceptee_n_a_d_appui_lexical) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N), kc(tests, KC), nb_setval(usages_vus, 0),
    forall(between(1, N, I), verifie_raison_alea(G, I, KC)),
    nb_getval(usages_vus, Vus),
    assertion(Vus > 0).                       % contrôle du générateur : des codes appui_lexical_direct ont bien été tirés

verifie_raison_alea(G, I, KC) :-
    code_alea(I, Code, Vds), Code = code(_, St0, Det, _),
    ( memberchk(St0, [etabli, conditionnel, etablissable, candidat, rejete_par_le_verificateur]) -> Ps = Det ; Ps = [] ),
    traduire([Code], Vds, KC, [J]),
    (   classe_usage(J, appui_lexical_direct)
    ->  nb_getval(usages_vus, V0), V1 is V0 + 1, nb_setval(usages_vus, V1),
        findall(P, ( member(P, Ps), variant_sha1(P, H), memberchk(H-"accepte", Vds) ), Acc),
        % AbsenceAttendue : aucune preuve acceptée n'a de jugement lexical
        ( member(preuve(_, _, _, _, Js, _), Acc), member(Jg, Js), lexical_ref(Jg) -> Attendue = false ; Attendue = true ),
        lire(J, [usage, raison], R),
        ( dit_absence_d_appui_lexical(R) -> Dite = true ; Dite = false ),
        (   Dite == Attendue -> true
        ;   format(user_error, "graine ~w, cas ~w : la raison ~q (absence dite : ~w, attendue : ~w)~n~q~n", [G, I, R, Dite, Attendue, Code]),
            fail )
    ;   true ).

:- end_tests(raison_sans_appui_lexical).

% ------------------------------------------------------------------------------------------------------------------
% Générateur : des codes de petite taille, tirés au hasard. Le calcul de référence est écrit ici d'après § 2 et § 3.

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_USAGES', A), atom_number(A, G) -> true ; G = 20261214 ).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_USAGES', A), atom_number(A, N) -> true ; N = 300 ).

un_de(L, X) :- length(L, N), random_between(1, N, I), nth1(I, L, X).

% une chaîne : une liste de nœuds de longueur 1 à 3, de tête H
chaine_alea(H, Ch) :- random_between(0, 2, K), length(Q, K), maplist([X]>>un_de([x1, x2, x3], X), Q), Ch = [H|Q].

% un jugement lexical aléatoire : chemin ou couverture ; atome de l'une des cinq formes ; W et T dans {a, b}
jug_lexical_alea(J) :-
    un_de([a, b], W), un_de([a, b], T), un_de([type, genre, propriete, evenement, relation], Forme),
    un_de([a, b, r1], Au), atome_forme(Forme, T, Au, A),
    (   random_between(0, 1, 0)
    ->  chaine_alea(s1, Ch), Lien = chemin(W, Ch)
    ;   un_de([s1, s2], S0), chaine_alea(S0, Ch0),
        random_between(0, 2, K), length(Autres, K),
        maplist([Ch1]>>( un_de([s3, s4, s5], H), chaine_alea(H, Ch1) ), Autres),
        random_permutation([Ch0|Autres], Chs), Lien = couverture(W, S0, Chs)
    ),
    jug(A, Lien, J).
jug_alea(J) :-
    (   random_between(0, 3, 0) -> non_lexicaux(Ns), un_de(Ns, N), jug_non_lexical(N, J)
    ;   jug_lexical_alea(J) ).

preuve_alea(Id, P) :-
    un_de([fr-fr, en-en, fr-en, en-fr], LL), random_between(0, 4, K), length(Js, K), maplist(jug_alea, Js),
    ( random_between(0, 2, 0) -> Hs = [hyp(lecture_sens, x(1))] ; Hs = [] ),
    preuve_u(Id, LL, Js, Hs, P).

statuts([etabli, conditionnel, etablissable, candidat, rejete_par_le_verificateur, incomplet, suffisante_ecartee,
         contradictoire, non_certifie, suffisante_mal_formee]).

code_alea(I, Code, Vds) :-
    statuts(Ss), un_de(Ss, St), random_between(0, 3, K), length(Ids, K),
    findall(P-V, ( nth1(M, Ids, _), format(atom(Id), 'g~w_~w', [I, M]), preuve_alea(Id, P),
                   un_de([accepte, accepte, rejete, absent], Vd),
                   ( Vd == absent -> V = [] ; atom_string(Vd, VS), verdict_note(P, VS, V1), V = [V1] ) ), PVs),
    pairs_keys(PVs, Ps), pairs_values(PVs, Vss), append(Vss, Vds),
    un_de([complet, complet, complet, incomplet], Co), code_u(I, St, Ps, Co, Code).

% --- la référence : § 2 et § 3, écrite d'après le texte seul ---
rang(mot_egal_type, 0). rang(direct, 1). rang(inclusion, 2).

% la chaîne d'un lien lexical
chaine_ref(chemin(_, Ch), Ch).
chaine_ref(couverture(_, S0, Chs), Ch) :- findall(C, ( member(C, Chs), C = [S0|_] ), [Ch]).   % exactement une, sinon l'appel échoue
mot_ref(chemin(W, _), W).
mot_ref(couverture(W, _, _), W).
type_ref(type(_, T), T).
type_ref(genre(T), T).
type_ref(propriete(_, T), T).
type_ref(evenement(_, T), T).
type_ref(relation(_, T, _), T).

classe_appui_ref(LT, LQ, j(_, A, appui(_, _, _, Lien)), Cl) :-
    chaine_ref(Lien, Ch), mot_ref(Lien, W), type_ref(A, T),
    length(Ch, Len),
    (   Len >= 2 -> Cl = inclusion
    ;   LT == LQ, W == T -> Cl = mot_egal_type
    ;   Cl = direct ).

lexical_ref(j(_, _, appui(_, _, _, Lien))) :- functor(Lien, F, N), memberchk(F/N, [chemin/2, couverture/3]).

classe_preuve_ref(preuve(_, Vs, _, _, Js, _), Cl) :-
    memberchk(langues(LT, LQ), Vs),
    findall(R, ( member(J, Js), lexical_ref(J), classe_appui_ref(LT, LQ, J, C), rang(C, R) ), Rs),
    (   Rs == [] -> Cl = mot_egal_type
    ;   max_list(Rs, M), rang(Cl, M) ).

% classe_code_ref(+Preuves, +Verdicts, -Classe) : Verdicts : [Hash-"accepte"|...]
classe_code_ref(Ps, Vds, Cl) :-
    findall(R, ( member(P, Ps), variant_sha1(P, H), memberchk(H-"accepte", Vds), classe_preuve_ref(P, C), rang(C, R) ), Rs),
    (   Rs == [] -> Cl = null ; min_list(Rs, M), rang(Cl, M) ).

nb_acceptees_ref(Ps, Vds, N) :- aggregate_all(count, ( member(P, Ps), variant_sha1(P, H), memberchk(H-"accepte", Vds) ), N).

usage_ref(St, Complet, Exploitable, Classe, NbAcc, U) :-
    (   Exploitable == true -> U = certifie
    ;   memberchk(St, [etabli, conditionnel]), Complet == true, Classe == mot_egal_type -> U = appui_lexical_direct
    ;   memberchk(St, [etabli, conditionnel, etablissable, candidat]), NbAcc >= 1 -> U = exploratoire
    ;   U = hors_usage ).

:- begin_tests(generatif).

% le code est la meilleure (preuves acceptées) de la pire (appuis lexicaux) : la propriété du § 2
test(general_la_classe_du_code_est_la_meilleure_des_pires) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N), kc(normal, KC),
    forall(between(1, N, I),
           ( code_alea(I, Code, Vds), Code = code(_, _, Det, _),
             (   is_list(Det), Det = [preuve(_, _, _, _, _, _)|_] -> Ps = Det
             ;   Ps = [] ),
             % les couvertures du générateur ont toujours exactement une chaîne de tête S0 : aucune erreur n'est attendue
             classe_code_ref(Ps, Vds, Att),
             (   catch(traduire([Code], Vds, KC, [J]), E, ( print_message(error, E), fail ))
             ->  al_usage(J, A), al_preuves(J, As), maplist(classe_preuve_ref, Ps, AttPs),
                 (   A == Att, ( Ps == [] -> As == [] ; As == AttPs ) -> true
                 ;   format(user_error, "graine ~w, cas ~w : classe du code ~w (attendu ~w), preuves ~w (attendu ~w)~n~q~n",
                            [G, I, A, Att, As, AttPs, Code]), fail )
             ;   format(user_error, "graine ~w, cas ~w : la traduction a échoué~n~q~n", [G, I, Code]), fail ) )).

% l'usage est la fonction du § 3 du statut, de complet, d'exploitable, de la classe et du nombre de preuves acceptées
test(general_l_usage_suit_les_regles_du_paragraphe_3) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N),
    forall(between(1, N, I),
           ( code_alea(I, Code, Vds), Code = code(_, St0, Det, _), un_de([normal, tests], KU), kc(KU, KC),
             ( memberchk(St0, [etabli, conditionnel, etablissable, candidat, rejete_par_le_verificateur]) -> Ps = Det ; Ps = [] ),
             classe_code_ref(Ps, Vds, Cl), nb_acceptees_ref(Ps, Vds, NA),
             (   traduire([Code], Vds, KC, [J]),
                 lire(J, [satisfaction, statut], St1), txt(St1, St),
                 lire(J, [complet], Co), lire(J, [exploitabilite, exploitable], Ex),
                 usage_ref(St, Co, Ex, Cl, NA, Att), classe_usage(J, U), lire(J, [usage, nature], Na), txt(Na, Nat),
                 (   Ex == true -> ( St == etabli, KU == normal ) ; true ),
                 U == Att, Nat == presentation
             ->  true
             ;   format(user_error, "graine ~w, cas ~w, K ~w : usage différent de la référence (attendu ~w)~n~q~n", [G, I, KU, Att, Code]),
                 fail ) )).

% l'ordre et le nombre : des lots tirés au hasard (un code complet à la fois n'est pas exigé : l'ordre est celui de l'entrée)
test(general_l_ordre_est_conserve_sur_des_lots_aleatoires) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(10, N0 // 10), kc(normal, KC),
    forall(between(1, N, I),
           ( random_between(1, 6, K), numlist(1, K, Is),
             findall(C-V, ( member(M, Is), Idx is I * 10 + M, code_alea(Idx, C, V) ), CVs),
             pairs_keys(CVs, Codes), pairs_values(CVs, Vss), append(Vss, Vds),
             traduire(Codes, Vds, KC, Js), notations_des_codes_gardes(Codes, Att),
             findall(Nt, ( member(J, Js), lire(J, [notation], N0x), format(string(Nt), "~w", [N0x]) ), Ns),
             (   Ns == Att -> true ; format(user_error, "graine ~w, lot ~w : ordre ~w, attendu ~w~n", [G, I, Ns, Att]), fail ) )).

:- end_tests(generatif).

% ------------------------------------------------------------------------------------------------------------------
% § 4 de bout en bout (amendements du 14/12, après revue) : par la commande publique (--entree, --sortie ; le manifeste est
% SORTIE.manifeste.json). Ces tests demandent la base, UDPipe et ses modèles (OEDIPAMAAS_BASE, OEDIPAMAAS_UDPIPE,
% OEDIPAMAAS_MODELES) ; sinon ils sont sautés, comme ceux de test_usages.pl. Ils portent trois propriétés :
%   (a) la règle « la somme des omis est le nombre de codes non écrits » : le validateur ne peut pas la décider d'après le seul
%       document (§ 4), elle est donc contrôlée ici en comparant chaque document filtré au même document sans option (même texte,
%       même langue : le calcul est déterministe), c'est-à-dire d'après le calcul sans filtre, pas d'après les `omis` écrits ;
%   (b) le manifeste du lot : `codes_omis_par_usage` est la somme des `omis` des documents du lot, `codes` reste le compte des
%       statuts des codes écrits, `codes_appui_lexical_direct_sans_appui_lexical` est un entier ;
%   (c) une ligne en erreur ne porte pas `usages_filtres`.

usages_classes([certifie, appui_lexical_direct, exploratoire, hors_usage]).    % l'ordre fixe de `retenus` (§ 4)

racine_u(R) :- dossier_usages(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).

commande_u(Args, Exit, Err) :-
    racine_u(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(O, _, _), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

configure_u :- getenv('OEDIPAMAAS_BASE', _), getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _).
base_u(B) :- ( getenv('OEDIPAMAAS_BASE', B) -> true ; B = '/nonexistent' ).

lignes_de(F, Ds) :-
    read_file_to_string(F, S, [encoding(utf8)]), split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>atom_json_dict(L, D, []), Ls, Ds).

:- dynamic lot_u/2.     % lot_u(Nom, _{exit, lignes, manifeste, erreurs_manifeste})

% lancer_lot_u(+Nom, +Entrees) : écrit l'entrée, lance la commande, relit les lignes et le manifeste
lancer_lot_u(Nom, Es) :-
    retractall(lot_u(Nom, _)),
    tmp_file(usages_spec, Tmp), atom_concat(Tmp, '.entree.jsonl', E), atom_concat(Tmp, '.sortie.jsonl', S),
    atom_concat(Tmp, '.sortie.manifeste.json', FM),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]), forall(member(X, Es), ( json_write_dict(O, X, [width(0)]), nl(O) )), close(O)),
    base_u(B), commande_u(['--base', B, '--entree', E, '--sortie', S], Exit, Err),
    (   Exit == 0 -> true ; format(user_error, "la commande a rendu ~w :~n~w~n", [Exit, Err]) ),
    lignes_de(S, Ds),
    setup_call_cleanup(open(FM, read, In, [encoding(utf8)]), json_read_dict(In, M), close(In)),
    protocole:valider_manifeste(M, EsM),
    assertz(lot_u(Nom, _{exit: Exit, lignes: Ds, manifeste: M, erreurs_manifeste: EsM})).

ligne_u(Nom, Id, D) :- lot_u(Nom, R), member(D, R.lignes), D.document == Id, !.

texte_a("Un lion couché près d'une table.").
texte_c("A woman holding a child sits near a window; a dog sleeps on the floor.").
texte_d("Le Christ en croix entre la Vierge et saint Jean, sous un ciel d'orage.").

% e(Id, Jumeau, Texte, Langue, Usages) : le jumeau est le document sans option de même texte (none pour les documents sans option)
entrees_u([ e(a, none, A, fr, none), e(c, none, C, en, none), e(d, none, D, fr, none),
            e(a_ret, a, A, fr, [certifie, exploratoire]), e(c_ret, c, C, en, [certifie, exploratoire]),
            e(d_ret, d, D, fr, [certifie, exploratoire]),
            e(c_hors, c, C, en, [hors_usage]), e(d_aucun, d, D, fr, [certifie]),
            e(a_ordre, a, A, fr, [exploratoire, appui_lexical_direct]),       % ordre d'entrée différent de l'ordre fixe
            e(d_quatre, d, D, fr, [hors_usage, exploratoire, appui_lexical_direct, certifie]) ]) :-
    texte_a(A), texte_c(C), texte_d(D).

entree_json(e(Id, _, T, L, U), J) :-
    atom_string(Id, IdS), atom_string(L, LS),
    ( U == none -> Os = _{} ; Os = _{options: _{usages: U1}}, maplist([X, Y]>>atom_string(X, Y), U, U1) ),
    J = Os.put(_{id: IdS, texte: T, langue: LS}).

% les lignes en erreur : une langue inconnue, un texte absent, une classe répétée, une liste vide (usages valides ou non)
entrees_erreur_u([ _{id: "e_langue", texte: "Un lion.", langue: "zz", options: _{usages: ["certifie"]}},
                   _{id: "e_texte", langue: "fr", options: _{usages: ["certifie", "exploratoire"]}},
                   _{id: "e_repete", texte: "Un lion.", langue: "fr", options: _{usages: ["certifie", "exploratoire", "certifie"]}},
                   _{id: "e_vide", texte: "Un lion.", langue: "fr", options: _{usages: []}} ]).

preparer_lots_u :-
    entrees_u(Es), maplist(entree_json, Es, Js0), entrees_erreur_u(Ee), append(Js0, Ee, Js),
    lancer_lot_u(avec_options, Js),
    texte_a(A), lancer_lot_u(sans_option, [_{id: "seul", texte: A, langue: "fr"}]).

classe_de_code(C, Cl) :- atom_string(Cl, C.usage.classe).
compte_classe(Cs, Cl, N) :- aggregate_all(count, ( member(C, Cs), classe_de_code(C, Cl) ), N).
valeur_ou_zero(Dict, K, N) :- ( is_dict(Dict), get_dict(K, Dict, N0) -> N = N0 ; N = 0 ).

% un document filtré, son jumeau : [Id, Retenus, Ecrits, Omis, Codes du jumeau]
filtres_u(Docs) :-
    entrees_u(Es),
    findall(d(Id, Ret, D, T), ( member(e(Id, Tw, _, _, Us), Es), Tw \== none, atom_string(Id, IdS), atom_string(Tw, TwS),
                                ligne_u(avec_options, IdS, D), ligne_u(avec_options, TwS, T), Ret = Us ), Docs).

:- begin_tests(omis_de_bout_en_bout, [condition(configure_u), setup(preparer_lots_u)]).

test(le_lot_est_bien_forme_et_les_lignes_sont_valides) :-
    lot_u(avec_options, R), assertion(R.exit == 0),
    forall(member(D, R.lignes), ( protocole:valider_sortie(D, Es), assertion(Es == []) )),
    assertion(R.erreurs_manifeste == []).

% contrôle du lot : les omissions de chaque classe omissible sont non vides, sinon les tests suivants seraient vides
test(le_lot_omet_au_moins_un_code_de_chaque_classe_non_certifiee) :-
    filtres_u(Docs), usages_classes(Cls),
    forall(member(Cl, [appui_lexical_direct, exploratoire, hors_usage]),
           ( findall(N, ( member(d(_, Ret, _, T), Docs), \+ memberchk(Cl, Ret), compte_classe(T.codes, Cl, N) ), Ns),
             sum_list(Ns, S), assertion(S > 0) )),
    assertion(Cls == [certifie, appui_lexical_direct, exploratoire, hors_usage]).

% (a) la somme des omis est le nombre de codes non écrits, d'après le calcul sans filtre (et non d'après les `omis` écrits)
test(la_somme_des_omis_est_le_nombre_de_codes_non_ecrits) :-
    filtres_u(Docs),
    forall(member(d(Id, _, D, T), Docs),
           ( assertion(D.erreur == null), length(T.codes, Nt), length(D.codes, Ne),
             dict_pairs(D.usages_filtres.omis, _, Ps), pairs_values(Ps, Vs), sum_list(Vs, S),
             (   S =:= Nt - Ne -> true ; format(user_error, "document ~w : somme des omis ~w, codes non écrits ~w~n", [Id, S, Nt - Ne]), fail ) )).

% (a) classe par classe : omis[c] est le nombre de codes de la classe c du document sans filtre, pour chaque classe non retenue
test(chaque_omis_est_le_nombre_de_codes_de_cette_classe_du_calcul_sans_filtre) :-
    filtres_u(Docs), usages_classes(Cls),
    forall(( member(d(Id, Ret, D, T), Docs), member(Cl, Cls) ),
           (   memberchk(Cl, Ret)
           ->  assertion(\+ get_dict(Cl, D.usages_filtres.omis, _))
           ;   compte_classe(T.codes, Cl, N), Omis = D.usages_filtres.omis,
               (   get_dict(Cl, Omis, N0) -> true ; format(user_error, "document ~w : pas d'entrée omis pour la classe ~w~n", [Id, Cl]), fail ),
               (   N0 == N -> true ; format(user_error, "document ~w, classe ~w : omis ~w, calcul sans filtre ~w~n", [Id, Cl, N0, N]), fail ) )).

% (a) les codes écrits sont ceux du calcul sans filtre dont la classe est retenue, dans le même ordre, inchangés
test(les_codes_ecrits_sont_ceux_du_calcul_sans_filtre_de_classe_retenue) :-
    filtres_u(Docs),
    forall(member(d(Id, Ret, D, T), Docs),
           ( findall(C, ( member(C, T.codes), classe_de_code(C, Cl), memberchk(Cl, Ret) ), Att),
             (   D.codes =@= Att -> true ; format(user_error, "document ~w : codes écrits différents du calcul sans filtre filtré~n", [Id]), fail ) )).

test(retenus_suit_l_ordre_fixe_quel_que_soit_l_ordre_de_l_option) :-
    filtres_u(Docs), usages_classes(Cls),
    forall(member(d(_, Ret, D, _), Docs),
           ( findall(S, ( member(Cl, Cls), memberchk(Cl, Ret), atom_string(Cl, S) ), Att), assertion(D.usages_filtres.retenus == Att) )).

% limites : tout retenu (rien d'omis), presque rien retenu
test(les_quatre_classes_retenues_n_omettent_rien) :-
    ligne_u(avec_options, "d_quatre", D), ligne_u(avec_options, "d", T), assertion(D.codes =@= T.codes),
    dict_pairs(D.usages_filtres.omis, _, Ps), assertion(Ps == []).

test(une_seule_classe_retenue_les_omis_couvrent_les_trois_autres) :-
    ligne_u(avec_options, "d_aucun", D), ligne_u(avec_options, "d", T),
    assertion(D.codes == []), length(T.codes, Nt), assertion(Nt > 0),
    dict_pairs(D.usages_filtres.omis, _, Ps), pairs_keys(Ps, Ks), msort(Ks, KsS),
    assertion(KsS == [appui_lexical_direct, exploratoire, hors_usage]),
    pairs_values(Ps, Vs), sum_list(Vs, S), assertion(S =:= Nt).

% (b) le manifeste du lot
test(le_manifeste_est_conforme_au_validateur_avec_les_champs_ajoutes) :-
    lot_u(avec_options, R), M = R.manifeste, assertion(R.erreurs_manifeste == []),
    assertion(get_dict(codes_omis_par_usage, M, _)),
    assertion(get_dict(codes_appui_lexical_direct_sans_appui_lexical, M, _)).

test(codes_omis_par_usage_est_la_somme_des_omis_des_documents_du_lot) :-
    lot_u(avec_options, R), usages_classes(Cls), Cm = R.manifeste.codes_omis_par_usage, assertion(is_dict(Cm)),
    forall(member(Cl, Cls),
           ( findall(N, ( member(D, R.lignes), get_dict(usages_filtres, D, F), valeur_ou_zero(F.omis, Cl, N) ), Ns), sum_list(Ns, S),
             valeur_ou_zero(Cm, Cl, V),
             (   V =:= S -> true ; format(user_error, "classe ~w : manifeste ~w, somme des omis des lignes ~w~n", [Cl, V, S]), fail ) )),
    % aucune clé hors des quatre classes, des entiers positifs ou nuls
    dict_pairs(Cm, _, Ps), forall(member(K-V, Ps), ( assertion(memberchk(K, Cls)), assertion(integer(V)), assertion(V >= 0) )).

test(codes_omis_par_usage_est_la_somme_des_codes_non_ecrits_du_lot) :-       % (a) et (b) ensemble, d'après le calcul sans filtre
    lot_u(avec_options, R), Cm = R.manifeste.codes_omis_par_usage, filtres_u(Docs),
    findall(N, ( member(d(_, _, D, T), Docs), length(T.codes, Nt), length(D.codes, Ne), N is Nt - Ne ), Ns), sum_list(Ns, Att),
    dict_pairs(Cm, _, Ps), pairs_values(Ps, Vs), sum_list(Vs, S), assertion(Att > 0), assertion(S =:= Att).

test(les_comptes_de_statuts_du_manifeste_sont_ceux_des_codes_ecrits) :-
    lot_u(avec_options, R), Cs = R.manifeste.codes,
    findall(S, ( member(D, R.lignes), is_list(D.codes), member(C, D.codes), atom_string(S, C.satisfaction.statut) ), Ss0),
    msort(Ss0, Ss), clumped(Ss, Att), dict_pairs(Cs, _, Ps),
    assertion(Ps == Att),
    % les codes omis ne sont pas comptés : le total des statuts est celui des codes écrits, strictement moins que le calcul sans filtre
    pairs_values(Ps, Vs), sum_list(Vs, Tot), length(Ss0, Ecrits), assertion(Tot =:= Ecrits),
    findall(N, ( member(D, R.lignes), get_dict(usages_filtres, D, F), dict_pairs(F.omis, _, Os), pairs_values(Os, Ns0), sum_list(Ns0, N) ), Omis),
    sum_list(Omis, TotOmis), assertion(TotOmis > 0).

test(codes_appui_lexical_direct_sans_appui_lexical_est_un_entier_borne) :-
    lot_u(avec_options, R), V = R.manifeste.codes_appui_lexical_direct_sans_appui_lexical,
    assertion(integer(V)), assertion(V >= 0),
    % borne inférieure : les codes écrits dont la raison dit l'absence d'appui lexical (au moins ceux-là, que le comptage porte ou non
    % aussi sur les codes omis) ; borne supérieure : tous les codes appui_lexical_direct du calcul, écrits ou omis
    findall(x, ( member(D, R.lignes), is_list(D.codes), member(C, D.codes), C.usage.classe == "appui_lexical_direct",
                 dit_absence_d_appui_lexical(C.usage.raison) ), Bas), length(Bas, B),
    findall(x, ( member(D, R.lignes), \+ get_dict(usages_filtres, D, _), is_list(D.codes), member(C, D.codes),
                 C.usage.classe == "appui_lexical_direct" ), Haut), length(Haut, H),
    assertion(V >= B), assertion(V =< H).

% (c) une ligne en erreur ne porte pas usages_filtres (aucun code, donc rien d'omis)
test(une_ligne_en_erreur_ne_porte_pas_usages_filtres,
     [forall(member(Id, ["e_langue", "e_texte", "e_repete", "e_vide"]))]) :-
    ligne_u(avec_options, Id, D), assertion(D.erreur \== null), assertion(\+ get_dict(usages_filtres, D, _)),
    assertion(memberchk(D.codes, [null, []])), protocole:valider_sortie(D, Es), assertion(Es == []).

test(les_erreurs_d_usages_sont_champ_invalide_options_usages_de_bout_en_bout,
     [forall(member(Id, ["e_repete", "e_vide"]))]) :-
    ligne_u(avec_options, Id, D), assertion(D.erreur.code == "champ_invalide"), assertion(D.erreur.champ == "options.usages").

test(les_lignes_en_erreur_n_ajoutent_rien_aux_omis_du_manifeste) :-
    lot_u(avec_options, R), assertion(R.manifeste.erreurs == 4),
    findall(D, ( member(D, R.lignes), D.erreur \== null ), Es), length(Es, N), assertion(N == 4),
    forall(member(D, Es), assertion(memberchk(D.codes, [null, []]))).

% contre-épreuve (c) : une ligne écrite avec ses codes, avec l'option, porte bien usages_filtres
test(une_ligne_sans_erreur_avec_l_option_porte_usages_filtres) :-
    forall(member(Id, ["a_ret", "c_ret", "d_aucun"]), ( ligne_u(avec_options, Id, D), assertion(D.erreur == null), assertion(get_dict(usages_filtres, D, _)) )).

% limite : un lot sans aucune option usages
test(un_lot_sans_option_n_omet_rien) :-
    lot_u(sans_option, R), assertion(R.exit == 0), assertion(R.erreurs_manifeste == []),
    forall(member(D, R.lignes), assertion(\+ get_dict(usages_filtres, D, _))),
    M = R.manifeste, ( get_dict(codes_omis_par_usage, M, Cm) -> true ; Cm = _{} ),
    dict_pairs(Cm, _, Ps), pairs_values(Ps, Vs), sum_list(Vs, S), assertion(S =:= 0),
    assertion(integer(M.codes_appui_lexical_direct_sans_appui_lexical)).

% POINT À DÉCIDER (spécification) : « le manifeste ajoute codes_omis_par_usage » : le champ est-il présent aussi quand aucun document du
% lot n'a l'option (somme vide : {} ou des zéros), ou seulement quand une omission est possible ? La lecture littérale (le manifeste
% « ajoute » ce champ, comme codes_appui_lexical_direct_sans_appui_lexical, qui est toujours là) est qu'il est toujours présent, ce
% que ce test exige ; un schéma de manifeste à clés stables en dépend.
test(un_lot_sans_option_porte_quand_meme_codes_omis_par_usage) :-
    lot_u(sans_option, R), M = R.manifeste, assertion(get_dict(codes_omis_par_usage, M, _)).

:- end_tests(omis_de_bout_en_bout).
