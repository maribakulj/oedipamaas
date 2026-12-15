:- encoding(utf8).
/*  Les BLANCS DE BORD des formes de traduction dans le constructeur de l'index des rangs de sens
    (outils/preference/rangs_construction.pl : calculer_rangs/5).

    Spécification (le contrat de la tâche, dérivé de docs/POLITIQUE_PREFERENCE.md, § 7.3 : « un lemme e est EXACTEMENT (casse comprise,
    « _ » lu comme une espace) la forme anglaise d'une traduction de Mot ») :
      (S1) les formes de traduction sont rognées de leurs blancs de bord, y compris U+00A0 et les autres espaces Unicode, AVANT
           l'appariement aux lemmes de WordNet ;
      (S2) une forme qui ne contient que des blancs reste écartée (aucun rang, aucune erreur) ;
      (S3) rien d'autre ne change : la casse reste exacte, les blancs INTERNES sont gardés, une forme sans blanc est inchangée.

    Les valeurs attendues viennent de cette spécification, jamais de la sortie du constructeur. Des faits minuscules inventés
    (lemmes, numéros de sens, traductions) ; aucune ressource.

    Ce que le test ne tranche pas (la spécification ne le dit pas) : le sort des caractères qui ne sont pas des espaces au sens d'Unicode
    (U+200B, espace de largeur nulle, n'est PAS White_Space : on ne l'éprouve pas) ; les comptes `traductions` et
    `traductions_dans_les_categories` pour une forme vide.

    La propriété générée (graine fixée ; OEDIPAMAAS_GRAINE_BLANCS pour une graine variable, reproductible : la graine est imprimée)
    tire des lemmes, des blancs de bord et des changements de casse.  */
:- use_module('../../outils/preference/rangs_construction').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

% --- le matériel -----------------------------------------------------------------------------------------------------------------------

% Un nœud de nom : 100000000 * préfixe + décalage (docs/POLITIQUE_PREFERENCE.md, § 7.7)
noeud(n, O, N) :- N is 100000000 + O.

% WordNet minuscule : flibber (synsets 100 et 200, au rang 2 puis 1), Flob (100, casse), New_York (300), flop (400)
lemmes([lemme(n, 100, 'Flob'), lemme(n, 100, flibber), lemme(n, 200, flibber), lemme(n, 300, 'New_York'), lemme(n, 400, flop)]).
sens([sens(flob, 1, 100, 1, 0), sens(flibber, 1, 100, 2, 0), sens(flibber, 1, 200, 1, 0), sens(new_york, 1, 300, 1, 0),
      sens(flop, 1, 400, 1, 0)]).

% les rangs français d'une liste de traductions : [rang_sens(fr, ...)] seuls
rangs_fr(Trads, Fr) :-
    lemmes(Ls), sens(Ss),
    rangs_construction:calculer_rangs(Ls, Ss, Trads, Rangs, _),
    findall(R, ( member(R, Rangs), R = rang_sens(fr, _, _, _, _, _) ), Fr).
rangs_en(Rangs, En) :- findall(R, ( member(R, Rangs), R = rang_sens(en, _, _, _, _, _) ), En).
comptes_de(Trads, Comptes) :-
    lemmes(Ls), sens(Ss),
    rangs_construction:calculer_rangs(Ls, Ss, Trads, _, Comptes).

% une forme : Avant + Coeur + Apres, où Avant et Apres sont des listes de codes
forme(Avant, Coeur, Apres, Forme) :-
    atom_codes(Coeur, Cs), append([Avant, Cs, Apres], Tous), atom_codes(Forme, Tous).

% les espaces Unicode de la catégorie Zs (et la tabulation) : tous « blancs »
espaces_zs([0x0020, 0x00A0, 0x1680, 0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A,
            0x202F, 0x205F, 0x3000, 0x0009]).
% les autres blancs de la propriété White_Space (sauts de ligne, séparateurs de ligne et de paragraphe)
autres_blancs([0x000A, 0x000B, 0x000C, 0x000D, 0x0085, 0x2028, 0x2029]).

% --- les cas de la spécification ---------------------------------------------------------------------------------------------------

:- begin_tests(rangs_blancs_de_bord).

% référence de lecture : « flibber » (sans blanc) rend flibber au nœud 200 (rang 1) et au nœud 100 (rang 2)
test(forme_sans_blanc_inchangee) :-
    rangs_fr([trad(machin, noun, flibber)], Fr),
    noeud(n, 100, N1), noeud(n, 200, N2),
    msort(Fr, S),
    msort([rang_sens(fr, n, machin, N2, 1, trad(flibber)), rang_sens(fr, n, machin, N1, 2, trad(flibber))], Attendu),
    assertion(S == Attendu).

% S1 : U+00A0 en tête
test(u00a0_en_tete_est_rogne) :-
    forme([0x00A0], flibber, [], F), atom_length(F, 8),
    rangs_fr([trad(machin, noun, F)], Fr),
    noeud(n, 100, N1), noeud(n, 200, N2),
    assertion(memberchk(rang_sens(fr, n, machin, N2, 1, trad(flibber)), Fr)),
    assertion(memberchk(rang_sens(fr, n, machin, N1, 2, trad(flibber)), Fr)).

% S1 : une espace ordinaire en fin
test(espace_ordinaire_en_fin_est_rognee) :-
    rangs_fr([trad(machin, noun, 'flibber ')], Fr),
    noeud(n, 200, N2),
    assertion(memberchk(rang_sens(fr, n, machin, N2, 1, trad(flibber)), Fr)).

% S1 : en tête ET en fin, et le résultat est celui de la forme nue
test(blancs_des_deux_bords_equivalent_a_la_forme_nue) :-
    forme([0x00A0, 0x0020], flibber, [0x0020, 0x00A0, 0x00A0], F),
    rangs_fr([trad(machin, noun, F)], Avec),
    rangs_fr([trad(machin, noun, flibber)], Sans),
    assertion(Avec == Sans),
    assertion(Avec \== []).

% S1 : chaque espace Unicode (Zs) et la tabulation, seule, à gauche, puis à droite
test(chaque_espace_unicode_est_rogne, [forall(( espaces_zs(Es), member(C, Es) ))]) :-
    forme([C], flibber, [], G), forme([], flibber, [C], D), forme([C, C], flibber, [C], GD),
    rangs_fr([trad(machin, noun, flibber)], Nue),
    Nue \== [],
    forall(member(F, [G, D, GD]),
           ( rangs_fr([trad(machin, noun, F)], R), assertion(R == Nue) )).

% S1 : les sauts de ligne et séparateurs Unicode (White_Space) sont des blancs aussi
test(sauts_de_ligne_et_separateurs_sont_rognes, [forall(( autres_blancs(Es), member(C, Es) ))]) :-
    forme([C], flibber, [C], F),
    rangs_fr([trad(machin, noun, flibber)], Nue),
    rangs_fr([trad(machin, noun, F)], R),
    assertion(R == Nue).

% S1 : la forme rognée n'est plus « sans lemme WordNet exact »
test(forme_rognee_n_est_plus_comptee_sans_lemme_exact) :-
    forme([0x00A0], flibber, [], F),
    comptes_de([trad(machin, noun, F)], C),
    memberchk(traductions_sans_lemme_wordnet_exact-Sans, C),
    assertion(Sans == 0).

% S3 : les blancs INTERNES sont gardés (« New York » = lemme New_York ; deux espaces, ou U+00A0 au milieu, ne l'égalent pas)
test(blanc_interne_garde_et_forme_rognee_apparie) :-
    noeud(n, 300, N3),
    forme([0x00A0], 'New York', [0x0020], F),
    rangs_fr([trad(machin, noun, F)], Fr),
    assertion(Fr == [rang_sens(fr, n, machin, N3, 1, trad('New York'))]).
test(blanc_interne_double_n_est_pas_reduit) :-
    forme([0x00A0], 'New  York', [0x0020], F),                   % deux espaces au milieu
    rangs_fr([trad(machin, noun, F)], Fr),
    assertion(Fr == []).
test(u00a0_interne_n_est_pas_une_espace_ordinaire) :-
    forme([0x0020], 'New York', [0x0020], F),               % U+00A0 au milieu
    rangs_fr([trad(machin, noun, F)], Fr),
    assertion(Fr == []).
test(forme_a_blanc_interne_sans_blanc_de_bord_inchangee) :-
    rangs_fr([trad(machin, noun, 'New York')], Fr),
    noeud(n, 300, N3),
    assertion(Fr == [rang_sens(fr, n, machin, N3, 1, trad('New York'))]).

% S2 : une forme vide ou faite de blancs reste écartée, sans erreur, et ne change aucun rang
test(forme_vide_est_ecartee) :-
    rangs_fr([trad(machin, noun, flibber)], Ref),
    rangs_fr([trad(machin, noun, flibber), trad(machin, noun, '')], Avec),
    assertion(Avec == Ref).
test(forme_de_blancs_seulement_est_ecartee) :-
    rangs_fr([trad(machin, noun, flibber)], Ref),
    forme([0x00A0, 0x0020, 0x3000, 0x0009], '', [0x2003], B),
    rangs_fr([trad(machin, noun, flibber), trad(machin, noun, '   '), trad(machin, noun, ' '), trad(autre, noun, B)], Avec),
    assertion(Avec == Ref).
test(forme_de_blancs_seule_ne_donne_aucun_rang_fr) :-
    forme([0x00A0], '', [0x0020], B),
    rangs_fr([trad(machin, noun, B)], Fr),
    assertion(Fr == []).

% S3 : la casse reste exacte (« Flob » existe, « flob » non ; « flibber » existe, « Flibber » non), avec ou sans blanc de bord
test(casse_differente_n_est_pas_appariee) :-
    rangs_fr([trad(machin, noun, flob)], A), assertion(A == []),
    rangs_fr([trad(machin, noun, 'Flibber')], B), assertion(B == []),
    rangs_fr([trad(machin, noun, 'FLIBBER')], C), assertion(C == []).
test(casse_differente_avec_blancs_de_bord_n_est_pas_appariee) :-
    forme([0x00A0], flob, [0x0020], F1), forme([0x0020], 'Flibber', [0x00A0], F2),
    rangs_fr([trad(machin, noun, F1), trad(machin, noun, F2)], Fr),
    assertion(Fr == []).
test(casse_exacte_avec_blancs_de_bord_est_appariee) :-
    noeud(n, 100, N1),
    forme([0x00A0], 'Flob', [0x0020], F),
    rangs_fr([trad(machin, noun, F)], Fr),
    assertion(Fr == [rang_sens(fr, n, machin, N1, 1, trad('Flob'))]).

% S3 : rien d'autre ne change : la forme rognée donne les mêmes faits qu'une forme déjà nue, doublons compris (un ensemble)
test(forme_nue_et_forme_rognee_ne_font_qu_un_seul_fait) :-
    rangs_fr([trad(machin, noun, flibber)], Nue),
    rangs_fr([trad(machin, noun, flibber), trad(machin, noun, ' flibber'), trad(machin, noun, ' flibber ')], Mel),
    assertion(Mel == Nue).
test(les_rangs_anglais_ne_dependent_pas_des_traductions) :-
    lemmes(Ls), sens(Ss),
    rangs_construction:calculer_rangs(Ls, Ss, [trad(machin, noun, flibber)], R1, _),
    rangs_construction:calculer_rangs(Ls, Ss, [trad(machin, noun, ' flibber'), trad(m, noun, '  ')], R2, _),
    rangs_en(R1, En1), rangs_en(R2, En2),
    assertion(En1 == En2), assertion(En1 \== []).

:- end_tests(rangs_blancs_de_bord).

% --- la propriété générée ------------------------------------------------------------------------------------------------------------
%
%  Pour des lemmes minuscules tirés, des blancs de bord tirés (espaces Unicode, tabulation), une même étiquette :
%    P1  l'ensemble des rangs fr de formes bordées de blancs est celui des formes nues (S1) ;
%    P2  avec un changement de casse d'une lettre (le lemme n'a que des minuscules : la forme changée n'est aucun lemme), aucun rang
%        n'est rendu, bordée ou non (S3) ;
%    P3  une forme de blancs seuls, quelle qu'elle soit, ne change rien (S2) ;
%    P4  un blanc interne inséré dans le lemme (deux mots) casse l'appariement avec le lemme non séparé, bordé ou non (S3).

graine(S) :-
    (   getenv('OEDIPAMAAS_GRAINE_BLANCS', T), T \== '' -> atom_number(T, S) ; S = 20261215 ).

mot_aleatoire(Mot) :-
    random_between(4, 7, N), length(Cs, N),
    maplist(lettre_aleatoire, Cs), atom_codes(Mot, Cs).
lettre_aleatoire(C) :- random_between(0'a, 0'z, C).

mots_distincts(N, Mots) :-
    length(Mots, N), mots_distincts_(Mots, []).
mots_distincts_([], _).
mots_distincts_([M|Ms], Vus) :- repeat, mot_aleatoire(M), \+ memberchk(M, Vus), !, mots_distincts_(Ms, [M|Vus]).

bord_aleatoire(Bord) :-
    random_between(0, 3, N), length(Bord, N), maplist(blanc_aleatoire, Bord).
blanc_aleatoire(C) :- espaces_zs(Zs), random_member(C, Zs).

un_cas(Cas) :-
    random_between(2, 6, N), mots_distincts(N, Mots),
    findall(lemme(n, O, M), ( nth1(I, Mots, M), O is 1000 + I ), Ls),
    findall(sens(M, 1, O, 1, 0), ( nth1(I, Mots, M), O is 1000 + I ), Ss),
    Cas = Ls-Ss-Mots.

rangs_fr_de(Ls, Ss, Trads, Fr) :-
    rangs_construction:calculer_rangs(Ls, Ss, Trads, Rangs, _),
    findall(R, ( member(R, Rangs), R = rang_sens(fr, _, _, _, _, _) ), Fr).

propriete(Graine, NCas) :-
    set_random(seed(Graine)),
    forall(between(1, NCas, _), verifier_un_cas).

verifier_un_cas :-
    un_cas(Ls-Ss-Mots),
    % P1 : nues, puis bordées de blancs tirés
    findall(trad(machin, noun, M), member(M, Mots), Nues),
    findall(trad(machin, noun, F),
            ( member(M, Mots), bord_aleatoire(A), bord_aleatoire(D), forme(A, M, D, F) ), Bordees),
    rangs_fr_de(Ls, Ss, Nues, FrNues), rangs_fr_de(Ls, Ss, Bordees, FrBordees),
    length(Mots, NM), length(FrNues, NR),
    (   NR == NM -> true ; throw(propriete_p1_nues(Mots, FrNues)) ),          % la référence : un fait fr par lemme
    (   FrBordees == FrNues -> true ; throw(propriete_p1(Bordees, FrBordees, FrNues)) ),
    % P2 : la première lettre en majuscule (aucun lemme n'en a) : jamais apparié
    findall(trad(machin, noun, F),
            ( member(M, Mots), atom_codes(M, [C0|Cr]), C1 is C0 - 32, atom_codes(Maj, [C1|Cr]),
              bord_aleatoire(A), bord_aleatoire(D), forme(A, Maj, D, F) ),
            Casses),
    rangs_fr_de(Ls, Ss, Casses, FrCasses),
    (   FrCasses == [] -> true ; throw(propriete_p2(Casses, FrCasses)) ),
    % P3 : des blancs seuls ne changent rien
    bord_aleatoire(B1), bord_aleatoire(B2), append(B1, B2, Bs), atom_codes(Blanc, Bs),
    rangs_fr_de(Ls, Ss, [trad(machin, noun, Blanc)|Nues], FrAvecBlanc),
    (   FrAvecBlanc == FrNues -> true ; throw(propriete_p3(Blanc, FrAvecBlanc, FrNues)) ),
    % P4 : un blanc interne : « ab cd » ne s'apparie pas au lemme « abcd », bordé ou non
    findall(trad(machin, noun, F),
            ( member(M, Mots), sub_atom(M, 0, 2, _, X), sub_atom(M, 2, _, 0, Y), atomic_list_concat([X, ' ', Y], Sep),
              bord_aleatoire(A), bord_aleatoire(D), forme(A, Sep, D, F) ),
            Internes),
    rangs_fr_de(Ls, Ss, Internes, FrInternes),
    (   FrInternes == [] -> true ; throw(propriete_p4(Internes, FrInternes)) ).

:- begin_tests(rangs_blancs_de_bord_propriete).

test(graine_fixee_200_cas) :-
    propriete(20261215, 200).
test(graine_variable_reproductible) :-
    graine(S),
    format(user_error, "rangs blancs de bord : graine ~w (OEDIPAMAAS_GRAINE_BLANCS)~n", [S]),
    propriete(S, 200).

:- end_tests(rangs_blancs_de_bord_propriete).
