/*  Tests d'implémentation des « mots français sans sens » : A, S3, le lemme d'un nom français au singulier
    (analyse_corrigee.pl) ; B, les variantes d'orthographe françaises dans la recherche d'un mot dans K (k/cles.pl,
    connaissances_k.pl), sous OEDIPAMAAS_VARIANTES_FR=1. Aucune base : un petit WOLF et un petit K écrits ici (les faits de
    connaissances_k sont posés directement). Les comptes et le déterminisme sont vérifiés.  */
:- use_module('../../oedipamaas/socle/analyse_corrigee').
:- use_module('../../oedipamaas/k/cles').
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

:- dynamic ressources:wolf/2.

% noms (1xxxxxxxx) : stratus, remords, cours, pouls, « bois » et « boi » ; « vu » n'est qu'un verbe, « vus » un nom
wolf_essai([100000001-stratus, 100000002-remords, 100000003-pouls, 100000004-bois, 100000005-boi,
            200000001-vu, 100000006-vus, 100000007-prix, 100000008-nez, 100000009-troupes, 300000001-gris]).

avec_wolf :- retractall(ressources:wolf(_, _)), wolf_essai(W), forall(member(S-M, W), assertz(ressources:wolf(S, M))).
sans_wolf :- retractall(ressources:wolf(_, _)).

un_mot(F, L, C, Tr, mot(1, F, L, C, Tr, 0, root, 0, 5)).

corrige(F, L, C, Tr, Mot) :-
    un_mot(F, L, C, Tr, M0),
    findall(P, corriger_analyse(fr, [phrase([M0])], P), [[phrase([Mot])]]).          % une seule solution

:- begin_tests(s3, [setup(avec_wolf), cleanup(sans_wolf)]).

test(corrige, [forall(member(F-L-Fm, ['Stratus'-stratu-stratus, remords-remord-remords, pouls-'Poul'-pouls, prix-pri-prix, nez-ne-nez,
                                      vus-vu-vus]))]) :-
    corrige(F, L, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], mot(1, F, Fm, 'NOUN', Tr, 0, root, 0, 5)),
    downcase_atom(L, Lm),
    assertion(Tr == ['LemmeOrigine'=Lm, 'Gender'='Masc', 'Number'='Sing']).

test(trace_dite_une_fois) :-
    corrige('Stratus', stratu, 'NOUN', ['Number'='Sing'], M),
    findall(R, reecritures([phrase([M])], all, R), Rs),
    assertion(Rs == [[lemme_corrige('Stratus', stratu, stratus)]]).

% les abstentions, une par condition ; le mot est rendu tel quel
test(inchange, [forall(member(F-L-C-Tr, [
        stratus-stratu-'NOUN'-['Number'='Plur'],          % pluriel
        stratus-stratu-'NOUN'-[],                         % pas de nombre
        stratus-stratu-'PROPN'-['Number'='Sing'],         % nom propre
        stratus-stratu-'ADJ'-['Number'='Sing'],           % pas un nom
        bois-boi-'NOUN'-['Number'='Sing'],                % le lemme est un nom de WOLF
        stratus-stratus-'NOUN'-['Number'='Sing'],         % lemme déjà entier
        stratus-strat-'NOUN'-['Number'='Sing'],           % deux lettres retirées
        stratus-stratx-'NOUN'-['Number'='Sing'],          % pas un préfixe
        stratum-stratu-'NOUN'-['Number'='Sing'],          % la forme ne finit pas par s, x, z
        flots-flot-'NOUN'-['Number'='Sing'],              % la forme n'est pas dans WOLF
        gris-gri-'NOUN'-['Number'='Sing']]))]) :-         % la forme n'est pas un NOM de WOLF
    un_mot(F, L, C, Tr, M0),
    corrige(F, L, C, Tr, M),
    assertion(M == M0).

test(l_anglais_n_est_pas_touche) :-
    un_mot(stratus, stratu, 'NOUN', ['Number'='Sing'], M0),
    corriger_analyse(en, [phrase([M0])], P),
    assertion(P == [phrase([M0])]).

test(plusieurs_phrases_et_mots) :-
    un_mot(stratus, stratu, 'NOUN', ['Number'='Sing'], A), un_mot(ciel, ciel, 'NOUN', ['Number'='Sing'], B),
    corriger_analyse(fr, [phrase([A, B]), phrase([B, A])], [phrase([A1, B1]), phrase([B2, A2])]),
    assertion(B1 == B), assertion(B2 == B), assertion(A1 == A2), assertion(A1 \== A).

test(sans_wolf_aucune_correction, [setup(sans_wolf), cleanup(avec_wolf)]) :-
    un_mot(stratus, stratu, 'NOUN', ['Number'='Sing'], M0),
    corrige(stratus, stratu, 'NOUN', ['Number'='Sing'], M),
    assertion(M == M0).

:- end_tests(s3).

% --- B : les variantes, le prédicat pur ---------------------------------------------------------------------------------------

:- begin_tests(variantes_fr).

test(variantes, [forall(member(Cle-Attendu, [
        soeur-['sœur'], 'sœur'-[soeur], choeur-['chœur'], 'belle-soeur'-['belle-sœur'], 'noeud coulant'-['nœud coulant'],
        'oeil de boeuf'-['œil de bœuf'],                                  % toutes les occurrences à la fois
        'et caetera'-['et cætera'], 'et cætera'-['et caetera'],
        'sécheresse'-['sècheresse'], 'sècheresse'-['sécheresse'],
        'événement'-['évènement'],                                        % « é » devant v é : non ; devant n e + m e : oui
        'crémerie'-['crèmerie'], 'céleri'-['cèleri'], 'collège'-['collége'], 'collèges'-['colléges'],
        'allégrement'-['allègrement'],                                    % un groupe (gr)
        'sèchement'-['séchement'], 'dérèglement'-['déréglement'],          % une position à la fois, seul « è » devant gl + e
        'grèle'-['gréle'],                                                % jamais « ê »
        'empiècement'-['empiécement'], 'le collège de france'-['le collége de france'] ]))]) :-
    variantes_fr(Cle, V),
    assertion(V == Attendu).

test(aucune_variante, [forall(member(Cle, ['prêteur', stratus, 'cité', 'métrer', 'élégant', 'été', 'café crème brulé x', mer,
                                           'rêve', 'noël', 'chose', 'géant', 'préface', 'clé', a]))]) :-
    variantes_fr(Cle, V),
    (   Cle == 'café crème brulé x' -> assertion(V == ['café créme brulé x']) ; assertion(V == []) ).

% deux positions : une variante par position, liste triée, jamais la clé, jamais les deux à la fois
test(une_position_a_la_fois) :-
    findall(V, variantes_fr('pèlerinage sèchement', V), [V]),
    assertion(V == ['pèlerinage séchement', 'pélerinage sèchement']).

test(cle_non_atome, [error(type_error(atom, "soeur"))]) :- variantes_fr("soeur", _).

:- end_tests(variantes_fr).

% --- l'option ---------------------------------------------------------------------------------------------------------------

avec_env(V, But) :-
    ( getenv('OEDIPAMAAS_VARIANTES_FR', Avant) -> true ; Avant = '' ),
    setup_call_cleanup((setenv('OEDIPAMAAS_VARIANTES_FR', V), oublier_option_variantes_fr),
                       But,
                       (setenv('OEDIPAMAAS_VARIANTES_FR', Avant), oublier_option_variantes_fr)).

:- begin_tests(option_variantes_fr).

test(desactivee_par_defaut) :- avec_env('', \+ variantes_fr_actives).
test(active) :- avec_env('1', variantes_fr_actives).
test(valeur_inconnue, [forall(member(V, ['0', oui, '2', actif])), error(type_error(oneof(['1']), V))]) :-
    avec_env(V, variantes_fr_actives).
test(lue_une_fois) :-
    avec_env('1', ( variantes_fr_actives, setenv('OEDIPAMAAS_VARIANTES_FR', ''), variantes_fr_actives )).

:- end_tests(option_variantes_fr).

% --- B : le repli dans K -------------------------------------------------------------------------------------------------------

vider_k :-
    forall(member(H, [n_sens(_, _, _, _), n_fond(_, _), n_retenu(_, _, _, _, _), n_exh(_, _, _), dossier_charge(_)]),
           retractall(connaissances_k:H)).

% un sens attesté ou non, posé comme le chargeur le pose
poser_sens(L, Cat, Cle, N, F) :-
    assertz(connaissances_k:n_sens(L, Cat, Cle, N)),
    assertz(connaissances_k:n_fond(sens(L, Cat, Cle, N), F)).
non_atteste(R, hypothese(connaissance_non_attestee, prov_k([rel(R)], []), conditions(fr, x))).
atteste(R, attestee(prov_k([rel(R)], []))).

k_essai :-
    vider_k,
    assertz(connaissances_k:dossier_charge(essai)),
    non_atteste(r1, F1), poser_sens(fr, n, 'sœur', 100, F1),
    non_atteste(r2, F2), poser_sens(fr, n, 'sœur', ouvert('dbnary:sœur_2'), F2),
    atteste(r3, F3), poser_sens(fr, n, 'sècheresse', 101, F3),
    % un mot qui a un sens sous sa propre clé, et une variante qui en a un autre
    non_atteste(r4, F4), poser_sens(fr, n, 'céleri', 102, F4),
    non_atteste(r5, F5), poser_sens(fr, n, 'cèleri', 103, F5),
    % « choeur » : un sens de verbe sous sa propre clé, un sens de nom sous la variante
    non_atteste(r6, F6), poser_sens(fr, v, choeur, 200, F6),
    non_atteste(r7, F7), poser_sens(fr, n, 'chœur', 104, F7),
    % l'anglais n'a pas de repli
    non_atteste(r8, F8), poser_sens(en, n, 'œil', 105, F8),
    % une variante déclarée exhaustive ; un mot retenu sous sa clé ; une variante retenue seulement ; une clé exhaustive vide
    assertz(connaissances_k:n_exh(fr, n, 'sœur')),
    assertz(connaissances_k:n_retenu(fr, n, noeud, [], [x])),
    non_atteste(r9, F9), poser_sens(fr, n, 'nœud', 106, F9),
    assertz(connaissances_k:n_retenu(fr, n, 'vœu', [], [y])),
    assertz(connaissances_k:n_exh(fr, n, moeurs)),
    non_atteste(r10, F10), poser_sens(fr, n, 'mœurs', 107, F10).

sens_de(L, Cat, W, Ss) :- findall(S, connaissances_k:sens(L, Cat, W, S), Ss).

:- begin_tests(repli_variantes, [setup(k_essai), cleanup(vider_k)]).

test(sans_l_option_rien_ne_change, [forall(member(W, [soeur, 'sécheresse', choeur, noeud, voeu, moeurs]))]) :-
    avec_env('', ( sens_de(fr, n, W, Ss), \+ connaissances_k:retenu(fr, n, voeu) )),
    assertion(Ss == []),
    avec_env('', connaissances_k:cles_de_recherche(fr, n, W, Cs)),
    avec_env('', connaissances_k:cles_du_mot(W, C0)),
    assertion(Cs == C0).

test(avec_l_option, [forall(member(W-Attendu, [
        soeur-[100, ouvert('dbnary:sœur_2')], 'Soeur'-[100, ouvert('dbnary:sœur_2')], 'sécheresse'-[101], choeur-[104],
        'céleri'-[102],                     % un mot qui a un sens n'acquiert rien
        'cèleri'-[103], 'sœur'-[100, ouvert('dbnary:sœur_2')],
        noeud-[],                           % retenu sous sa propre clé : il a des sens, pas de repli
        moeurs-[],                          % inventaire déclaré complet sous sa clé : pas de repli
        stratus-[] ]))]) :-
    avec_env('1', sens_de(fr, n, W, Ss)),
    assertion(Ss == Attendu).

test(repli_par_categorie) :-
    avec_env('1', ( sens_de(fr, v, choeur, V), sens_de(fr, n, choeur, N) )),
    assertion(V == [200]), assertion(N == [104]).

test(categorie_et_langue_libres) :-
    avec_env('1', findall(L-C-S, connaissances_k:sens(L, C, soeur, S), Ss)),
    assertion(Ss == [fr-n-100, fr-n-ouvert('dbnary:sœur_2')]).

test(francais_seulement) :-
    avec_env('1', sens_de(en, n, oeil, Ss)),
    assertion(Ss == []).

% le fondement est celui du lien trouvé : un lien non attesté le reste, un lien attesté aussi ; une seule solution
test(meme_fondement, [forall(member(W-V-N, [soeur-'sœur'-100, 'sécheresse'-'sècheresse'-101, choeur-'chœur'-104]))]) :-
    avec_env('1', ( findall(F, connaissances_k:fondement(sens(fr, n, W, N), F), Fs),
                    findall(G, connaissances_k:fondement(sens(fr, n, V, N), G), Gs) )),
    assertion(Fs = [_]), assertion(Fs == Gs).

test(sens_et_fondement_d_accord, [forall(member(W, [soeur, 'Soeur', 'sécheresse', choeur, 'céleri', noeud, moeurs, stratus]))]) :-
    forall(member(V, ['', '1']),
           avec_env(V, forall(connaissances_k:sens(fr, n, W, N), findall(x, connaissances_k:fondement(sens(fr, n, W, N), _), [x])))).

test(sans_l_option_pas_de_fondement, [fail]) :- avec_env('', connaissances_k:fondement(sens(fr, n, soeur, 100), _)).

test(un_sens_trouve_par_le_repli_n_est_jamais_complet) :-
    avec_env('1', ( \+ connaissances_k:exhaustif(sens(fr, n, soeur)), connaissances_k:exhaustif(sens(fr, n, 'sœur')) )).

test(retenu_de_la_variante) :-
    avec_env('1', ( connaissances_k:retenu(fr, n, voeu), connaissances_k:retenu(fr, n, noeud), \+ connaissances_k:retenu(fr, n, soeur) )).

test(retenu_sans_l_option) :-
    avec_env('', ( \+ connaissances_k:retenu(fr, n, voeu), connaissances_k:retenu(fr, n, noeud) )).

% la politique de préférence cherche le rang sous les clés que K lit
test(cles_du_rang) :-
    avec_env('1', ( preference:cles_du_rang(fr, n, soeur, A), preference:cles_du_rang(fr, n, 'céleri', B),
                    preference:cles_du_rang(en, n, oeil, C) )),
    avec_env('', preference:cles_du_rang(fr, n, soeur, D)),
    assertion(A == ['sœur']), assertion(B == ['céleri']), assertion(C == [oeil]), assertion(D == [soeur]).

:- end_tests(repli_variantes).

% --- le protocole : le réglage n'est admis que comme booléen -------------------------------------------------------------------

:- begin_tests(reglage_variantes_fr).

reglages_avec(Extra, Es) :-
    R0 = _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 1, delai_ms: 1, garde_ms: 5002, delai_doux: "noyau"},
    dict_pairs(R0, Tag, P0), append(P0, Extra, P), dict_pairs(R, Tag, P),
    findall(E, protocole:c_reglages(reglages, R, E), Es).

test(absent_ou_booleen, [forall(member(Extra, [[], [variantes_fr-true]]))]) :-
    reglages_avec(Extra, Es), assertion(Es == []).
test(autre_type_refuse) :-
    reglages_avec([variantes_fr-"1"], Es), assertion(Es = [_|_]).

:- end_tests(reglage_variantes_fr).
