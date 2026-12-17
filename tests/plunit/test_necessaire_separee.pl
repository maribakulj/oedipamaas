/*  Les tests de la compilation séparée de la condition nécessaire Q_n (F-5 (a), palier P1).

    SPÉCIFICATION. SPEC_F5A.md (données/etudes/compilation_A_1412/triage_1512/), citée par « § n » et par numéro de ligne ; TRI_F5A.md
    pour les arbitrages A-1 à A-10 ; fondement : INV-NEC (docs/FONDEMENTS_SEMANTIQUES.md, § 2.8) : Q_n compilée n'est jamais une raison de
    réfuter ; F-5 (a) ne fait que l'AFFAIBLIR (N0 ⊑ N), en séparant obligatoire / facultatif / alternative, avec des notes
    limite_necessaire(R). Les attendus viennent de cette spécification et de rien d'autre : ni du code testé, ni de ses sorties. Le code
    n'a servi qu'à lire les signatures (en-tête de socle/necessaire_separee.pl). Chaque attendu est dérivé en commentaire.

    CE QUE LE FICHIER TIENT
      unitaires   : affiner_formule/6 sur des lectures écrites à la main (mots, UPOS, traits, positions), un cas par règle de § 2 et § 3 :
                    fréquence (R-a, R-b, R-d, R-e, négation), options (O-1, O-2), alternatives (A-par, A-libre, « or others »), « etc. »,
                    simplification (§ 3.4), provenance (§ 1), frontières (§ 3.1), non-marqueurs et marqueurs du palier P2 (inactifs en P1).
      TM1 à TM8   : les relations métamorphiques de § 7 (l. 186-200). TM1 : voir le commentaire du groupe (écart signalé). TM7 : le noyau
                    (codage:coder/5 + sortie_noyau), mode exhaustif, K de test, graphes de test.
      § 5         : les neuf lignes de référence, compilées en direct (requetes_iconclass:compiler/3, base réelle OEDIPAMAAS_BASE), N et limites
                    attendues, Q_s / statut / type / famille / raisons propres égaux à ceux de l'index « avant » (palier vidé).
      générateur  : des lectures aléatoires (graine fixée 20261215, et une graine variable : OEDIPAMAAS_GRAINE, sinon tirée et écrite sur
                    la sortie d'erreur) ; propriétés : affaiblissement, idempotence, atomes externes jamais retirés, TM2, TM8, identité sans marqueur.
      index entier: OEDIPAMAAS_INDEX_AVANT_F5A = chemin d'un requetes_index.pl produit sans la règle (palier vidé) à la même base que
                    OEDIPAMAAS_BASE (dont requetes_index.pl est l'index « après ») : égalité de Q_s, statut, type, famille, raisons propres ;
                    Q_n après sans atome absent de Q_n avant ; N0 ⊑ N (DNF indépendant, puis inclusion.pl sur un échantillon) ; idempotence ;
                    identité hors marqueurs (détectés ici, d'après la table de § 2, sans lire le moteur) ; régions F et A-par recalculées ici.
                    Sans la variable, ces tests sont sautés avec un message (jamais de repli sur l'index de la base).

    Une entrée de la forme de lecture : mot(I, Forme, Lemme, UPOS, Traits, Tête, Dep, Début, Fin) (libelles_lus:partie/7). Ici Tête = 0 et
    Dep = dep : la spécification ne lit ni l'une ni l'autre.   */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/necessaire_separee', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/assertions', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(connaissances_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(rbtrees)).
:- use_module(library(ordsets)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- encoding(utf8).

:- dynamic requetes_index:requete_compilee/8.
:- dynamic base_chargee/0, compilation_memo/4.

% ================================================================================================================================
% Les lectures écrites à la main
%   jeton : Forme-Upos | Forme-Upos-Lemme | Forme-Upos-Lemme-Traits ; un atome « , » « ; » « : » « . » seul est un PUNCT
%   Upos en minuscules (noun, propn, verb, aux, adj, adv, det, adp, cconj, sconj, punct, num, pron, part, x) ; lemme par défaut : la forme
%   en minuscules (la forme elle-même pour propn).
%   lecture(+Specs, -Phrases) : Specs = liste de jetons (une phrase) ou liste de listes de jetons (plusieurs phrases) ;
%   les positions Début/Fin se suivent dans Net (une espace avant chaque mot, sauf avant « , ; : . »).
% ================================================================================================================================

lecture(Specs, Phrases) :-
    (   Specs = [P|_], is_list(P) -> Ps = Specs ; Ps = [Specs] ),
    lire_phrases(Ps, 0, Phrases).
lire_phrases([], _, []).
lire_phrases([P|Ps], D0, [phrase(Ms)|Rs]) :-
    lire_mots(P, 1, D0, nouveau, Ms, D1), lire_phrases(Ps, D1, Rs).
lire_mots([], _, D, _, [], D).
lire_mots([J|Js], I, Prec, Etat, [mot(I, F, L, U, Tr, 0, dep, Deb, Fin)|Ms], D) :-
    jeton(J, F, U, L, Tr),
    (   Etat == nouveau, Prec == 0 -> Deb = 0
    ;   memberchk(F, [',', ';', ':', '.']) -> Deb = Prec
    ;   Deb is Prec + 1
    ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    lire_mots(Js, I1, Fin, suite, Ms, D).
jeton(J, J, 'PUNCT', J, []) :- atom(J), memberchk(J, [',', ';', ':', '.']), !.
jeton(F-U-L-Tr, F, UU, L, Tr) :- !, upcase_atom(U, UU).
jeton(F-U-L, F, UU, L, []) :- !, upcase_atom(U, UU).
jeton(F-U, F, UU, L, []) :- !, upcase_atom(U, UU), ( U == propn -> L = F ; downcase_atom(F, L) ).

% les raccourcis de N0
t(I, L, A) :- t(1, I, L, A).
n(I, N, nom(v(V), Ns)) :- atomic_list_concat([e, 1, I], '_', V), ( is_list(N) -> Ns = N ; Ns = [N] ).
t(P, I, L, type(v(Nom), L)) :- atomic_list_concat([e, P, I], '_', Nom).

% la position de coupe d'une parenthèse alternative : la fin du mot I de la phrase 1 (comme coupes_des_marques : 7 pour « Madonna »)
alts_de(Phrases, Spec, Alts) :-
    Phrases = [phrase(Ms)|_],
    findall(alt(Pos, C), ( member(apres(I, C), Spec), nth1(I, Ms, mot(_, _, _, _, _, _, _, _, Pos)) ), Alts).

% affiner(+Langue, +Jetons, +Alts, +N0, -N, -Limites)
affiner(Lang, Specs, AltSpec, F0, F, Lims) :-
    lecture(Specs, Ph), alts_de(Ph, AltSpec, Alts),
    necessaire_separee:affiner_formule(Lang, Ph, Alts, F0, F, Lims).

% ================================================================================================================================
% Les formules : égalité à l'ordre des et près, DNF, implication (indépendants du moteur ; § 3.5 : N0 implique N)
% ================================================================================================================================

canon(F, aucune) :- F == aucune, !.
canon(et(Fs), et(Cs)) :- !, maplist(canon, Fs, Cs0), msort(Cs0, Cs).
canon(ou(Fs), ou(Cs)) :- !, maplist(canon, Fs, Cs).          % l'ordre d'un ou est celui de la spécification : [Aa, Ab]
canon(F, F).
meme_mod_ordre(F1, F2) :- canon(F1, C1), canon(F2, C2), C1 == C2.

% la DNF d'une formule monotone : liste de clauses (ensembles d'atomes triés) ; aucune = clause vide (toujours vraie)
dnf(aucune, [[]]) :- !.
dnf(et(Fs), D) :- !, foldl(produit, Fs, [[]], D).
dnf(ou(Fs), D) :- !, maplist(dnf, Fs, Ds), append(Ds, D0), sort(D0, D).
dnf(A, [[A]]).
produit(F, D0, D) :-
    dnf(F, DF), findall(C, ( member(C0, D0), member(C1, DF), ord_union(C0, C1, C) ), D1), sort(D1, D),
    length(D, K), ( K > 3000 -> throw(dnf_trop_grande) ; true ).
vraie_dans(C, F) :- F == aucune, !, C = C.
vraie_dans(C, et(Fs)) :- !, forall(member(F, Fs), vraie_dans(C, F)).
vraie_dans(C, ou(Fs)) :- !, member(F, Fs), vraie_dans(C, F), !.
vraie_dans(C, A) :- memberchk(A, C).

% F1 ⊑ F2 : toute clause minimale de F1 rend F2 vraie (atomes pris pour indépendants : une implication propositionnelle est une inclusion)
implique(F1, F2) :-
    (   F2 == aucune -> true
    ;   F1 == aucune -> fail
    ;   dnf(F1, D), forall(member(C, D), vraie_dans(C, F2))
    ).

% F1 ⊑ F2 par le comparateur du noyau (inclusion.pl), à un renommage des variables près
implique_noyau(F1, F2) :-
    (   F2 == aucune -> true
    ;   F1 == aucune -> fail
    ;   adaptation_04:inclusion(connaissances_essai, aucune, requete(a, F1), requete(b, F2), R),
        (   R == oui -> true ; format(user_error, "inclusion : ~q ⊑ ~q : ~q~n", [F1, F2, R]), fail )
    ).

atomes_de(aucune, []) :- !.
atomes_de(F, As) :- requetes:atomes(F, Cs), findall(A, member(_-A, Cs), As0), sort(As0, As).

% le simplifieur de § 3.4 (substitution par ⊤, ôter les ⊤ d'un et, un ou qui contient ⊤ est ⊤), recopié de la spécification :
% F0 avec les atomes de Tops remplacés par ⊤ ; le résultat est aucune si la racine est ⊤
sans_atomes(F, Tops, R) :- subst_top(F, Tops, G), ( G == top -> R = aucune ; R = G ).
subst_top(et(Fs), Ts, G) :- !, subst_liste(Fs, Ts, Hs0), exclude(==(top), Hs0, Hs),
    (   Hs == [] -> G = top ; Hs = [U] -> G = U ; G = et(Hs) ).
subst_top(ou(Fs), Ts, G) :- !, subst_liste(Fs, Ts, Hs),
    (   memberchk(top, Hs) -> G = top ; G = ou(Hs) ).
subst_top(A, Ts, G) :- ( memberchk(A, Ts) -> G = top ; G = A ).
subst_liste([], _, []).
subst_liste([F|Fs], Ts, [H|Hs]) :- subst_top(F, Ts, H), subst_liste(Fs, Ts, Hs).

limites_ok(Attendues, Obtenues) :- sort(Attendues, A), sort(Obtenues, O), A == O.

% un cas unitaire : N et limites attendus
verifier(Lang, Specs, AltSpec, F0, Attendu, LimAttendues) :-
    affiner(Lang, Specs, AltSpec, F0, F, Lims),
    (   F == Attendu -> true
    ;   format(user_error, "N obtenue ~q~n          attendue ~q~n", [F, Attendu]), fail ),
    (   limites_ok(LimAttendues, Lims) -> true
    ;   format(user_error, "limites obtenues ~q, attendues ~q~n", [Lims, LimAttendues]), fail ).
verifier_mod_ordre(Lang, Specs, AltSpec, F0, Attendu, LimAttendues) :-
    affiner(Lang, Specs, AltSpec, F0, F, Lims),
    (   meme_mod_ordre(F, Attendu) -> true
    ;   format(user_error, "N obtenue ~q~n          attendue ~q (à l'ordre des et près)~n", [F, Attendu]), fail ),
    (   limites_ok(LimAttendues, Lims) -> true
    ;   format(user_error, "limites obtenues ~q, attendues ~q~n", [Lims, LimAttendues]), fail ).
% N0 inchangée, aucune limite
identite(Lang, Specs, AltSpec, F0) :- verifier(Lang, Specs, AltSpec, F0, F0, []).

% ================================================================================================================================
% I. Les unitaires, d'après § 2 et § 3
% ================================================================================================================================

% --- 3.2 : fréquence (F), région R-a (tête), R-b (queue), R-e (prémodificateur), R-d (incertaine), négation --------------------
% R-a : « sometimes » est le premier mot non PUNCT de sa proposition : la région est la proposition (73D631, § 5 l. 140).
%   « the centurion confessing his belief in Christ ; sometimes the soldiers do the same » : « ; » sépare deux propositions ; les atomes de la
%   2e (soldier, mot 11) passent à ⊤ ; ceux de la 1re (centurion 2, belief 5, Christ 7) restent.
lec_73d631([the-det, centurion-noun, confessing-verb-confess-['VerbForm'='Ger'], his-pron, belief-noun, in-adp, 'Christ'-propn, ';',
            sometimes-adv, the-det, soldiers-noun-soldier, do-verb, the-det, same-adj]).
% R-b après « , » (CE22 sans la parenthèse) : « Madonna on the throne of Solomon , sometimes surrounded by virtues » : la région est
%   « sometimes surrounded by virtues » (de m à la fin, aucune « , » ne suit) ; virtue (11) ⊤ ; Madonna (1), throne (4), Solomon (6) restent.
lec_ce22([ 'Madonna'-propn, on-adp, the-det, throne-noun, of-adp, 'Solomon'-propn, ',', sometimes-adv,
           surrounded-verb-surround-['VerbForm'='Part'], by-adp, virtues-noun-virtue ]).

:- begin_tests(unit_frequence).
test(r_a_tete_de_proposition_73D631) :-
    lec_73d631(L), t(11, soldier, S), t(2, centurion, C), t(5, belief, B), n(7, 'CHRIST', Ch),
    verifier(en, L, [], et([S, C, B, Ch]), et([C, B, Ch]), []).
test(r_a_la_proposition_precedente_n_est_pas_touchee_symetrique) :-    % le marqueur avant « ; » ne retire rien après « ; » (§ 3.1, TM8)
    L = [the-det, king-noun, ',', sometimes-adv, with-adp, a-det, dog-noun, ';', the-det, angel-noun],
    t(2, king, K), t(7, dog, D), t(10, angel, A),
    verifier(en, L, [], et([K, D, A]), et([K, A]), []).
test(r_b_apres_virgule_sans_la_parenthese) :-
    lec_ce22(L), t(11, virtue, V), t(4, throne, Th), n(1, 'MADONNA', M), n(6, 'SOLOMON', So),
    verifier(en, L, [], et([V, Th, M, So]), et([Th, M, So]), []).
test(r_b_apres_conjonction_and) :-
    L = [the-det, king-noun, on-adp, the-det, throne-noun, and-cconj, sometimes-adv, with-adp, a-det, dog-noun],
    t(2, king, K), t(5, throne, Th), t(10, dog, D),
    verifier(en, L, [], et([K, Th, D]), et([K, Th]), []).
test(r_b_apres_relatif_who) :-
    L = [saint-noun, who-pron, sometimes-adv, holds-verb, a-det, book-noun],
    t(1, saint, S), t(6, book, B),
    verifier(en, L, [], et([S, B]), S, []).
test(r_b_apres_auxiliaire) :-
    L = [the-det, king-noun, is-aux, sometimes-adv, crowned-verb-crown-['VerbForm'='Part'], with-adp, a-det, laurel-noun],
    t(2, king, K), t(8, laurel, La),
    verifier(en, L, [], et([K, La]), K, []).
test(r_b_non_applicable_si_une_virgule_suit_donne_r_d) :-         % « , » après m dans la proposition : R-b ne vaut plus (§ 3.2)
    L = [the-det, angel-noun, ';', the-det, king-noun, ',', sometimes-adv, with-adp, a-det, dog-noun, ',', on-adp, the-det, throne-noun],
    t(2, angel, A), t(5, king, K), t(10, dog, D), t(14, throne, Th),
    verifier(en, L, [], et([A, K, D, Th]), A, [portee_modale_incertaine(sometimes)]).
test(r_e_premodificateur_adjectif_effet_nul_sans_limite) :-       % « a sometimes cruel king » : région = « cruel », aucun atome
    L = [a-det, sometimes-adv, cruel-adj, king-noun, on-adp, the-det, throne-noun],
    t(4, king, K), t(7, throne, Th),
    identite(en, L, [], et([K, Th])).
test(r_e_premodificateur_participe_suivi_d_un_nom) :-
    L = [a-det, sometimes-adv, broken-verb-break-['VerbForm'='Part'], column-noun, near-adp, a-det, tree-noun],
    t(4, column, C), t(7, tree, Tr),
    identite(en, L, [], et([C, Tr])).
test(r_d_virgule_apres_le_marqueur_73A52) :-                       % § 5 l. 146
    L = [the-det, 'Annunciation'-noun, ':', 'Mary'-propn, ',', usually-adv, reading-verb-read-['VerbForm'='Part'], ',',
         is-aux, visited-verb-visit-['VerbForm'='Part'], by-adp, the-det, angel-noun],
    t(13, angel, A), t(2, annunciation, An), n(4, 'MARY', M),
    verifier(en, L, [], et([A, An, M]), An, [portee_modale_incertaine(usually)]).
test(r_d_adverbe_apres_un_sujet) :-
    L = [the-det, angel-noun, ';', 'Mary'-propn, usually-adv, reads-verb-read, a-det, book-noun],
    t(2, angel, A), n(4, 'MARY', M), t(8, book, B),
    verifier(en, L, [], et([A, M, B]), A, [portee_modale_incertaine(usually)]).
test(negation_dans_la_region_prend_la_proposition) :-             % « without » dans la région : région = π, limite modalite_et_negation (§ 3.2)
    L = [the-det, king-noun, ';', the-det, queen-noun, ',', sometimes-adv, without-adp, a-det, crown-noun],
    t(2, king, K), t(5, queen, Q), t(10, crown, C),
    verifier(en, L, [], et([K, Q, C]), K, [modalite_et_negation(sometimes)]).
test(negation_temoin_sans_negation_ne_retire_que_la_region) :-    % le même, avec « with » : région R-b seule, aucune limite
    L = [the-det, king-noun, ';', the-det, queen-noun, ',', sometimes-adv, with-adp, a-det, crown-noun],
    t(2, king, K), t(5, queen, Q), t(10, crown, C),
    verifier(en, L, [], et([K, Q, C]), et([K, Q]), []).
test(negation_not_et_never) :-
    forall(member(Neg, [not, never, no]),
           (   L = [the-det, king-noun, ';', the-det, queen-noun, ',', sometimes-adv, Neg-adv, with-adp, a-det, crown-noun],
               t(2, king, K), t(5, queen, Q), t(11, crown, C),
               verifier(en, L, [], et([K, Q, C]), K, [modalite_et_negation(sometimes)]) )).
test(fr_parfois_r_b_73A14) :-                                      % § 5 l. 144
    L = [naissance-noun, de-adp, 'Jean'-propn, 'Baptiste'-propn, ',', parfois-adv, en-adp, présence-noun, de-adp, 'Marie'-propn],
    t(1, naissance, Na), t(8, présence, Pr), n(10, 'MARIE', Ma), n(3, 'JEAN BAPTISTE', Jb),
    verifier(fr, L, [], et([Na, Pr, Ma, Jb]), et([Na, Jb]), []).
test(fr_souvent_r_a) :-
    L = [le-det, roi-noun, ';', souvent-adv, un-det, chien-noun],
    t(2, roi, R), t(6, chien, C),
    verifier(fr, L, [], et([R, C]), R, []).
test(fr_negation_sans) :-
    L = [le-det, roi-noun, ';', la-det, reine-noun, ',', parfois-adv, sans-adp, un-det, chien-noun],
    t(2, roi, R), t(5, reine, Q), t(10, chien, C),
    verifier(fr, L, [], et([R, Q, C]), R, [modalite_et_negation(parfois)]).
test(les_sept_marqueurs_anglais_en_r_a) :-
    forall(member(M, [sometimes, occasionally, usually, often, generally, mostly, frequently]),
           (   L = [the-det, king-noun, ';', M-adv, a-det, dog-noun],
               t(2, king, K), t(6, dog, D),
               verifier(en, L, [], et([K, D]), K, []) )).
test(les_six_marqueurs_francais_en_r_a) :-
    forall(member(M, [parfois, occasionnellement, généralement, habituellement, souvent, éventuellement]),
           (   L = [le-det, roi-noun, ';', M-adv, un-det, chien-noun],
               t(2, roi, K), t(6, chien, D),
               verifier(fr, L, [], et([K, D]), K, []) )).
test(marqueur_en_majuscule_initiale) :-                            % formes lues en minuscules (§ 2)
    L = [the-det, king-noun, ';', 'Sometimes'-adv-sometimes, a-det, dog-noun],
    t(2, king, K), t(6, dog, D),
    verifier(en, L, [], et([K, D]), K, []).
test(meme_marqueur_dans_la_proposition_n_efface_pas_l_autre_proposition_phrase_suivante) :-
    L = [[the-det, king-noun, ',', sometimes-adv, with-adp, a-det, dog-noun, '.'], [the-det, angel-noun]],
    t(1, 2, king, K), t(1, 7, dog, D), t(2, 2, angel, A),
    verifier(en, L, [], et([K, D, A]), et([K, A]), []).
test(sans_marqueur_n_est_pas_modifiee) :-                          % TM5 : pas de marqueur, N = N0
    L = [the-det, king-noun, on-adp, the-det, throne-noun, near-adp, a-det, dog-noun],
    t(2, king, K), t(5, throne, Th), t(8, dog, D),
    identite(en, L, [], et([K, Th, D])).
:- end_tests(unit_frequence).

% --- § 2 exclusions : ce qui n'est PAS un marqueur, et le palier P2 (inactif : seul P1 est décidé) ---------------------------------
:- begin_tests(unit_non_marqueurs).
test(also_even_aussi_ne_sont_pas_des_marqueurs) :-
    forall(( member(M-Lg, [also-en, even-en, aussi-fr]) ),
           (   ( Lg == en -> Det = the, Nom = [king, dog] ; Det = le, Nom = [roi, chien] ),
               Nom = [N1, N2],
               L = [Det-det, N1-noun, ',', M-adv, with-adp, a-det, N2-noun],
               t(2, N1, A), t(7, N2, B),
               identite(Lg, L, [], et([A, B])) )).
test(instead_of_et_so_called) :-
    L = [the-det, king-noun, ',', instead-adv, of-adp, a-det, queen-noun],
    t(2, king, K), t(7, queen, Q), identite(en, L, [], et([K, Q])),
    L2 = [the-det, so-adv, '-'-punct, called-verb, king-noun, on-adp, a-det, throne-noun],
    t(5, king, K2), t(8, throne, Th), identite(en, L2, [], et([K2, Th])).
test(marqueurs_du_palier_p2_sans_effet_en_p1) :-                  % H, X (§ 2, palier P2) : le défaut n'active que P1
    necessaire_separee:paliers_actifs(Ps),
    forall(member(M, [possibly, perhaps, maybe, especially, including]),
           (   L = [the-det, king-noun, ';', M-adv, a-det, dog-noun],
               t(2, king, K), t(6, dog, D),
               (   memberchk(p2, Ps) -> true ; identite(en, L, [], et([K, D])) ) )).
test(marqueurs_francais_du_palier_p2_sans_effet_en_p1) :-
    necessaire_separee:paliers_actifs(Ps),
    forall(member(M, [notamment, principalement]),
           (   L = [le-det, roi-noun, ';', M-adv, un-det, chien-noun],
               t(2, roi, K), t(6, chien, D),
               (   memberchk(p2, Ps) -> true ; identite(fr, L, [], et([K, D])) ) )).
test(soit_subjonctif_n_est_pas_un_marqueur) :-                     % « soit » ailleurs qu'au début, après virgule ou parenthèse
    L = [le-det, roi-noun, qui-pron, soit-verb, sur-adp, le-det, trône-noun],
    t(2, roi, R), t(7, trône, Th),
    identite(fr, L, [], et([R, Th])).
test(parenthese_facultatif_n_est_jamais_une_marque_modale) :-     % § 2 : les marques facultatif(_) ne sont pas lues ; aucune alternative donnée
    L = [the-det, king-noun, on-adp, the-det, throne-noun],
    t(2, king, K), t(5, throne, Th), identite(en, L, [], et([K, Th])).
:- end_tests(unit_non_marqueurs).

% --- 3.3 O : options ------------------------------------------------------------------------------------------------------------
:- begin_tests(unit_options).
% O-1 (73D722, § 5 l. 145) : « Christ, either with or without crown of thorns, mourned by Mary » : X = « crown of thorns » (jusqu'à « , ») ;
% crown (19), thorn (21) passent à ⊤ ; « either with or without » n'est PAS lu comme une alternative (priorité) : aucun ou ; aucune limite.
lec_73d722(['\''-punct, 'Pietà'-x, '\''-punct, ',', '\''-punct, 'Vesperbild'-x, '\''-punct, ',', '\''-punct, 'Marienklage'-x, '\''-punct,
            ':', 'Christ'-propn, ',', either-cconj, with-adp, or-cconj, without-adp, crown-noun, of-adp, thorns-noun-thorn, ',',
            mourned-verb-mourn-['VerbForm'='Part'], by-adp, 'Mary'-propn]).
test(o1_with_or_without_73D722) :-
    lec_73d722(L), t(19, crown, C), t(21, thorn, T), n(13, 'CHRIST', Ch), n(25, 'MARY', M),
    verifier(en, L, [], et([C, T, Ch, M]), et([Ch, M]), []).
test(o1_pas_d_alternative_libre_sur_either_with_or_without) :-
    lec_73d722(L), t(19, crown, C), t(21, thorn, T), n(13, 'CHRIST', Ch), n(25, 'MARY', M),
    affiner(en, L, [], et([C, T, Ch, M]), F, Lims),
    assertion(\+ sub_term(ou(_), F)), assertion(Lims == []).
test(o1_jusqu_a_la_fin_de_la_proposition) :-
    L = ['Christ'-propn, with-adp, or-cconj, without-adp, a-det, crown-noun],
    n(1, 'CHRIST', Ch), t(6, crown, C),
    verifier(en, L, [], et([Ch, C]), Ch, []).
test(o1_ne_depasse_pas_la_virgule) :-
    L = ['Christ'-propn, with-adp, or-cconj, without-adp, a-det, crown-noun, ',', mourned-verb, by-adp, the-det, angel-noun],
    n(1, 'CHRIST', Ch), t(6, crown, C), t(11, angel, A),
    verifier(en, L, [], et([Ch, C, A]), et([Ch, A]), []).
test(o1_fr_avec_ou_sans) :-
    L = [le-det, 'Christ'-propn, ',', avec-adp, ou-cconj, sans-adp, couronne-noun, d-adp, épines-noun-épine, ',', pleuré-verb, par-adp, 'Marie'-propn],
    n(2, 'CHRIST', Ch), t(7, couronne, C), t(9, épine, E), n(13, 'MARIE', M),
    verifier(fr, L, [], et([Ch, C, E, M]), et([Ch, M]), []).
test(o2_or_not_retire_le_mot_precedent) :-                        % « saint or not » : région = « saint » ; or n'est pas une alternative
    L = [king-noun, ',', saint-noun, or-cconj, not-adv, ',', with-adp, a-det, crown-noun],
    t(1, king, K), t(3, saint, S), t(9, crown, C),
    verifier(en, L, [], et([K, S, C]), et([K, C]), []).
test(o2_not_necessarily_retire_le_mot_suivant) :-                 % « not necessarily gold » : région = « gold »
    L = [a-det, vessel-noun, ',', not-adv, necessarily-adv, gold-noun, ',', on-adp, a-det, (table)-noun],
    t(2, vessel, V), t(6, gold, G), t(10, table, Ta),
    verifier(en, L, [], et([V, G, Ta]), et([V, Ta]), []).
test(o2_at_will_region_vide) :-
    L = [the-det, king-noun, with-adp, a-det, crown-noun, at-adp, will-noun],
    t(2, king, K), t(5, crown, C),
    identite(en, L, [], et([K, C])).
test(o2_fr_ou_non) :-
    L = [le-det, roi-noun, ',', saint-noun, ou-cconj, non-adv, ',', sur-adp, le-det, trône-noun],
    t(2, roi, R), t(4, saint, S), t(10, trône, Th),
    verifier(fr, L, [], et([R, S, Th]), et([R, Th]), []).
:- end_tests(unit_options).

% --- 3.3 A-par : une alternative entre parenthèses (marque alternative(C) coupée à la position o) -------------------------------
:- begin_tests(unit_alternative_parenthesee).
test(antecedent_au_debut_de_proposition) :-                       % Madonna (or Mary alone) : atom nom(MADONNA) -> ⊤
    L = ['Madonna'-propn, on-adp, the-det, throne-noun, of-adp, 'Solomon'-propn],
    n(1, 'MADONNA', M), t(4, throne, Th), n(6, 'SOLOMON', So),
    verifier(en, L, [apres(1, 'or Mary alone')], et([M, Th, So]), et([Th, So]), []).
test(antecedent_apres_determinant_42B54) :-                       % § 5 l. 142
    L = [parricide-noun, ',', killing-verb-kill, a-det, parent-noun],
    t(1, parricide, Pa), t(5, parent, Pt),
    verifier(en, L, [apres(5, 'or another close relative')], et([Pa, Pt]), Pa, []).
test(antecedent_apres_preposition_11F4232) :-                     % § 5 l. 143
    L = ['Madonna'-propn, surrounded-verb-surround-['VerbForm'='Part'], by-adp, a-det, garland-noun, of-adp, flowers-noun-flower],
    t(5, garland, G), t(7, flower, Fl), n(1, 'MADONNA', M),
    verifier(en, L, [apres(7, 'or fruits')], et([G, Fl, M]), et([G, M]), []).
test(antecedent_apres_virgule) :-
    L = [king-noun, ',', queen-noun],
    t(1, king, K), t(3, queen, Q),
    verifier(en, L, [apres(3, 'or knight')], et([K, Q]), K, []).
test(antecedent_au_debut_de_la_proposition_apres_point_virgule) :-
    L = [the-det, king-noun, ';', 'Madonna'-propn, on-adp, the-det, throne-noun],
    t(2, king, K), n(4, 'MADONNA', M), t(7, throne, Th),
    verifier(en, L, [apres(4, 'or Mary')], et([K, M, Th]), et([K, Th]), []).
test(groupe_region_du_debut_a_o_limite_nommee) :-                  % t précédé d'un ADJ : groupe ; « on a throne », après o, reste
    L = [the-det, king-noun, in-adp, red-adj, gold-noun, on-adp, a-det, throne-noun],
    t(2, king, K), t(5, gold, G), t(8, throne, Th),
    verifier(en, L, [apres(5, 'or silver')], et([K, G, Th]), Th, [alternative_de_portee_incertaine]).
test(groupe_quand_t_est_un_verbe) :-
    L = [the-det, king-noun, wears-verb-wear, a-det, crown-noun],
    t(2, king, K), t(5, crown, C),
    verifier(en, L, [apres(3, 'or wore')], et([K, C]), C, [alternative_de_portee_incertaine]).
test(contenu_de_quantifieurs_seuls_aucun_effet) :-                 % alternance de nombre : « (or more) », « (or several) »
    L = [killing-verb-kill, a-det, parent-noun],
    t(3, parent, P),
    forall(member(C, ['or more', 'or several', 'or two']), identite(en, L, [apres(3, C)], P)).
test(contenu_de_quantifieurs_seuls_fr) :-
    L = [le-det, 'Christ'-propn, ',', un-det, saint-noun, ',', sur-adp, un-det, trône-noun],
    t(5, saint, S), t(9, trône, Th),
    forall(member(C, ['ou plusieurs', 'ou des', 'ou deux', 'ou les']),
           identite(fr, L, [apres(5, C)], et([S, Th]))).
test(fr_ce22_madone_ou_marie_seule_parfois) :-                     % § 5 l. 139 (lecture de libelles_lus, § 5)
    L = ['Madone'-propn, sur-adp, le-det, trône-noun, de-adp, 'Salomon'-propn, ',', parfois-adv, en-adp, compagnie-noun, des-det-un,
         'Vertus'-propn],
    t(10, compagnie, Co), t(4, trône, Tr), n(1, 'MADONE', M), n(12, 'VERTUS', V), n(6, 'SALOMON', S),
    verifier(fr, L, [apres(1, 'ou Marie seule')], et([Co, Tr, M, V, S]), et([Tr, S]), []).
test(en_ce22_madonna_or_mary_alone_sometimes_exact) :-             % § 5 l. 138 : variables comprises
    lec_ce22(L), t(11, virtue, V), t(4, throne, Th), n(1, 'MADONNA', M), n(6, 'SOLOMON', So),
    verifier(en, L, [apres(1, 'or Mary alone')], et([V, Th, M, So]), et([Th, So]), []).
:- end_tests(unit_alternative_parenthesee).

% --- 3.3 A-libre : « A or B » sans parenthèse ----------------------------------------------------------------------------------
:- begin_tests(unit_alternative_libre).
test(conjoints_d_un_mot_deux_atomes_donnent_un_ou) :-             % a = lion (précédé d'un DET), b = lamb (DET sauté) ; fin de π après b
    L = [a-det, lion-noun, or-cconj, a-det, lamb-noun],
    t(2, lion, A), t(5, lamb, B),
    verifier(en, L, [], et([A, B]), ou([A, B]), []).
% AVENANT_P1 (b) : b suivi d'une préposition autre que of/de : ou([a, et([b, x])]), note rattachement_incertain ; le « ou » prend la place
% du premier atome concerné de N0 (conventions des témoins, l. 10-11)
test(conjoints_d_un_mot_dans_un_et_plus_grand) :-
    % 1 the 2 king 3 on 4 a 5 lion 6 or 7 lamb 8 near 9 the 10 throne : a = lion (DET avant), b = lamb suivi de « near » : x = {the throne}
    L = [the-det, king-noun, on-adp, a-det, lion-noun, or-cconj, lamb-noun, near-adp, the-det, throne-noun],
    t(2, king, K), t(5, lion, A), t(7, lamb, B), t(10, throne, Th),
    verifier(en, L, [], et([K, A, B, Th]), et([K, ou([A, et([B, Th])])]), [rattachement_incertain]).
test(un_seul_conjoint_a_un_atome_il_devient_top) :-
    % AVENANT (b) témoin 3 : « a lion or an eagle near the throne » (eagle sans atome) : ou([lion, throne]), rattachement_incertain
    L = [a-det, lion-noun, or-cconj, an-det, eagle-noun, near-adp, the-det, throne-noun],
    t(2, lion, A), t(8, throne, Th),
    verifier(en, L, [], et([A, Th]), ou([A, Th]), [rattachement_incertain]).
test(un_seul_conjoint_a_un_atome_il_devient_top_en_fin_de_proposition) :-
    % § 3.3 (inchangé) : « si un seul a un atome, cet atome devient ⊤, sans limite » (b en fin de π : pas de groupe prépositionnel)
    L = [the-det, king-noun, on-adp, a-det, lion-noun, or-cconj, an-det, eagle-noun],
    t(2, king, K), t(5, lion, A),
    verifier(en, L, [], et([K, A]), K, []).
test(either_or_avec_determinants) :-
    L = [either-cconj, a-det, lion-noun, or-cconj, a-det, lamb-noun],
    t(3, lion, A), t(6, lamb, B),
    verifier(en, L, [], et([A, B]), ou([A, B]), []).
test(either_or_sans_determinant) :-
    L = [either-cconj, lion-noun, or-cconj, lamb-noun],
    t(2, lion, A), t(4, lamb, B),
    verifier(en, L, [], et([A, B]), ou([A, B]), []).
test(fr_ou) :-
    L = [un-det, lion-noun, ou-cconj, un-det, agneau-noun],
    t(2, lion, A), t(5, agneau, B),
    verifier(fr, L, [], et([A, B]), ou([A, B]), []).
% « soit … soit » : § 2 écrit « soit après début, virgule ou parenthèse » sans dire si la condition vaut pour chaque « soit » ou pour le
% premier ; § 3.3 ne dit pas non plus si, dans « soit un lion, soit un agneau », le mot avant la conjonction est la virgule ou « lion ».
% Aucune valeur exacte n'est donc écrite (ambiguïté de la spécification, rapportée) ; seules les propriétés valables dans toutes les
% lectures le sont : N0 ⊑ N, aucun atome nouveau.
test(fr_soit_soit_proprietes_sures_seulement) :-
    t(3, lion, A), t(6, agneau, B), t(7, agneau, B7),
    forall(member(L-F0, [ [soit-cconj, un-det, lion-noun, soit-cconj, un-det, agneau-noun]-et([A, B]),
                          [soit-cconj, un-det, lion-noun, ',', soit-cconj, un-det, agneau-noun]-et([A, B7]) ]),
           (   affiner(fr, L, [], F0, F, _),
               assertion(implique(F0, F)), atomes_de(F, As), atomes_de(F0, As0), assertion(ord_subset(As, As0)) )).
test(un_conjoint_a_plusieurs_atomes_ou_de_et) :-                  % Aa : « le et des atomes » du mot a
    L = [the-det, 'Christ'-propn, or-cconj, the-det, lamb-noun],
    t(2, christ, T1), n(2, 'CHRIST', N1), t(5, lamb, B),
    verifier(en, L, [], et([T1, N1, B]), ou([et([T1, N1]), B]), []).
test(liste_a_virgule_donne_la_liste_entiere_et_la_note_alternative_de_liste) :-     % AVENANT D5 : « A, B or C » : région = toute la liste
    % 1 king 2 , 3 queen 4 or 5 knight 6 ; 7 angel : a = queen (segment [3], virgule en 2), éléments de gauche [1], droite [5] : région {1,3,5}
    L = [king-noun, ',', queen-noun, or-cconj, knight-noun, ';', angel-noun],
    t(1, king, K), t(3, queen, Q), t(5, knight, Kn), t(7, angel, A),
    verifier(en, L, [], et([K, Q, Kn, A]), A, [alternative_de_liste]).
test(proposition_coordonnee_donne_groupe_et_limite) :-            % b est un VERB : pas deux conjoints d'un mot
    L = [the-det, king-noun, wears-verb, a-det, crown-noun, or-cconj, carries-verb, a-det, sword-noun, ';', angel-noun],
    t(2, king, K), t(5, crown, C), t(9, sword, Sw), t(11, angel, A),
    verifier(en, L, [], et([K, C, Sw, A]), A, [alternative_de_portee_incertaine]).
test(a_precede_d_un_adjectif_donne_groupe_et_limite) :-
    L = [red-adj, gold-noun, or-cconj, silver-noun, ';', angel-noun],
    t(2, gold, G), t(4, silver, S), t(6, angel, A),
    verifier(en, L, [], et([G, S, A]), A, [alternative_de_portee_incertaine]).
test(mot_apres_b_ni_fin_ni_ponctuation_ni_preposition_donne_groupe) :-
    L = [a-det, lion-noun, or-cconj, lamb-noun, crowned-verb, ';', angel-noun],
    t(2, lion, A), t(4, lamb, B), t(7, angel, An),
    verifier(en, L, [], et([A, B, An]), An, [alternative_de_portee_incertaine]).
test(or_others_l_atome_du_conjoint_devient_top) :-
    L = [a-det, lion-noun, or-cconj, others-pron, on-adp, the-det, throne-noun],
    t(2, lion, A), t(7, throne, Th),
    verifier(en, L, [], et([A, Th]), Th, []).
test(fr_ou_autres) :-
    L = [un-det, lion-noun, ou-cconj, autres-pron, sur-adp, le-det, trône-noun],
    t(2, lion, A), t(7, trône, Th),
    verifier(fr, L, [], et([A, Th]), Th, []).
test(union_deja_disjonctive_non_modifiee) :-                      % « sauf quand N0 est une union dont les deux côtés sont dans deux disjoints différents »
    L = [a-det, lion-noun, or-cconj, a-det, lamb-noun],
    t(2, lion, A), t(5, lamb, B),
    identite(en, L, [], ou([A, B])).
:- end_tests(unit_alternative_libre).

% ================================================================================================================================
% AVENANT_P1 (amende SPEC_F5A § 3.3, § 3.5 et § 4) : les témoins, avec les valeurs de l'avenant (jamais celles du moteur)
%   source : scratchpad/f5a_p1/AVENANT_P1.md (décisions de l'orchestratrice après la revue) ; les numéros de mot sont ceux de l'avenant.
%   D5 listes, D7 conjoints non nominaux, (a) déterminants, (b) groupe prépositionnel après b, (c) « soit », idempotence par construction.
% ================================================================================================================================

% --- D5 : les listes « A, B or C » ----------------------------------------------------------------------------------------------
:- begin_tests(avenant_d5_listes).
test(temoin_1_92B181_en_hebe_or_others) :-
    L = [the-det, eagle-noun, of-adp, 'Jupiter'-propn, is-aux, given-verb, a-det, drink-noun, by-adp, 'Ganymede'-propn, ',', 'Hebe'-propn,
         or-cconj, others-noun-other],
    t(14, other, O), t(2, eagle, E), t(8, drink, D), n(10, 'GANYMEDE', G), n(12, 'HEBE', H), n(4, ['JUPITER', 'ZEUS'], J),
    verifier(en, L, [], et([O, E, D, G, H, J]), et([E, D, J]), [alternative_de_liste]).
test(temoin_2_94P31_and_or_other_gods_hyperonyme_garde) :-
    L = ['Minerva'-propn, ',', 'Mercury'-propn, and-cconj, '/'-sym, or-cconj, other-adj, gods-noun-god],
    t(8, god, Go), n(1, ['MINERVA'], M), n(3, ['MERCURY'], Me),
    verifier(en, L, [], et([Go, M, Me]), Go, [alternative_de_liste]).
test(temoin_3_71A82_liste_de_trois_segments_with_arrete) :-
    L = ['Cain'-propn, slays-verb, with-adp, a-det, stone-noun, ',', a-det, club-noun, or-cconj, a-det, 'jaw-bone'-noun],
    n(1, ['CAIN'], C), t(5, stone, S), t(8, club, Cl), t(11, 'jaw-bone', J),
    verifier(en, L, [], et([C, S, Cl, J]), C, [alternative_de_liste]).
test(temoin_4_saint_peter_or_others_n_est_pas_une_liste) :-      % pas de virgule avant le segment de a : « or others » : région {2, 4}
    L = ['Saint'-propn, 'Peter'-propn, or-cconj, others-noun-other, pray-verb],
    t(4, other, O), n(2, ['PETER'], P),
    verifier(en, L, [], et([O, P]), aucune, [necessaire_vide]).
test(negatif_sans_virgule_pas_une_liste_pas_de_note) :-          % « a lion or a lamb » : conjoints d'un mot, jamais alternative_de_liste
    L = [a-det, lion-noun, or-cconj, a-det, lamb-noun],
    t(2, lion, A), t(5, lamb, B),
    affiner(en, L, [], et([A, B]), _, Lims), assertion(\+ memberchk(alternative_de_liste, Lims)).
test(limite_les_mots_hors_segment_restent_la_preposition_by_est_hors_region) :-       % « by » ne fait pas partie de la région (témoin 1)
    L = [saint-noun, by-adp, 'Hebe'-propn, ',', 'Iris'-propn, or-cconj, 'Juno'-propn],
    t(1, saint, S), n(3, ['HEBE'], H), n(5, ['IRIS'], I), n(7, ['JUNO'], J),
    affiner(en, L, [], et([S, H, I, J]), N, Lims),
    assertion(N == S), assertion(Lims == [alternative_de_liste]).
test(deja_disjonctive_aucun_effet) :-                           % exception inchangée : N0 est déjà ou() entre les éléments de gauche et la droite
    L = [saint-noun, ',', 'Iris'-propn, or-cconj, 'Juno'-propn],
    n(3, ['IRIS'], I), n(5, ['JUNO'], J),
    identite(en, L, [], ou([I, J])).
:- end_tests(avenant_d5_listes).

% --- D7 : conjoints d'un mot de même catégorie non nominale ------------------------------------------------------------------------
:- begin_tests(avenant_d7_conjoints_non_nominaux).
test(temoin_1_painting_or_drawing_deux_verbes_donnent_un_ou) :-
    L = ['Luke'-propn, painting-verb-paint, or-cconj, drawing-verb-draw, the-det, 'Madonna'-propn],
    n(1, ['LUKE'], Lu), t(2, paint, Pa), t(4, draw, Dr), n(6, ['MADONNA'], Ma),
    verifier(en, L, [], et([Lu, Pa, Dr, Ma]), et([Lu, ou([Pa, Dr]), Ma]), []).
test(temoin_2_deux_adp_sans_atome_aucun_effet) :-
    L = ['Christ'-propn, standing-verb, on-adp, or-cconj, near-adp, the-det, tomb-noun],
    n(1, ['CHRIST'], Ch), t(7, tomb, To),
    identite(en, L, [], et([Ch, To])).
test(negatif_noun_et_verb_ne_sont_pas_conjoints_d_un_mot_groupe_et_note) :-      % « painting » NOUN, « drawing » VERB : groupe (π)
    L = ['Luke'-propn, painting-noun-painting, or-cconj, drawing-verb-draw, the-det, 'Madonna'-propn, ';', angel-noun],
    n(1, ['LUKE'], Lu), t(2, painting, Pa), t(4, draw, Dr), n(6, ['MADONNA'], Ma), t(8, angel, An),
    verifier(en, L, [], et([Lu, Pa, Dr, Ma, An]), An, [alternative_de_portee_incertaine]).
test(cas_limite_deux_adjectifs_conjoints_un_mot_de_part_et_d_autre_de_la_conjonction) :-   % ADJ ADJ : même UPOS : conjoints ; aucun atome : aucun effet
    L = [a-det, red-adj, or-cconj, blue-adj, lion-noun],
    t(5, lion, Li),
    identite(en, L, [], Li).
test(fr_deux_verbes_conjoints) :-
    L = ['Luc'-propn, peignant-verb-peindre, ou-cconj, dessinant-verb-dessiner, la-det, 'Madone'-propn],
    n(1, ['LUC'], Lu), t(2, peindre, Pa), t(4, dessiner, Dr), n(6, ['MADONE'], Ma),
    verifier(fr, L, [], et([Lu, Pa, Dr, Ma]), et([Lu, ou([Pa, Dr]), Ma]), []).
:- end_tests(avenant_d7_conjoints_non_nominaux).

% --- (a) : l'alternance de nombre ou de déterminant d'une alternative libre est sans effet ----------------------------------------
:- begin_tests(avenant_a_determinants).
test(la_virgule_ou_les_croix) :-
    identite(fr, [la-det, ',', ou-cconj, les-det, croix-noun], [], type(v(e_1_5), croix)).
test(un_ou_des_chanteurs) :-
    identite(fr, [un-det, ou-cconj, des-det, chanteurs-noun-chanteur], [], type(v(e_1_4), chanteur)).
test(two_or_three_angels_num) :-
    identite(en, [two-num, or-cconj, three-num, angels-noun-angel], [], type(v(e_1_4), angel)).
test(negatif_le_nom_reste_exige_a_lion_or_a_lamb_est_encore_un_ou) :-
    L = [a-det, lion-noun, or-cconj, a-det, lamb-noun],
    t(2, lion, A), t(5, lamb, B),
    verifier(en, L, [], et([A, B]), ou([A, B]), []).
:- end_tests(avenant_a_determinants).

% --- (b) : le groupe prépositionnel après b -----------------------------------------------------------------------------------------
:- begin_tests(avenant_b_groupe_prepositionnel).
test(temoin_1_of_rattachement_sur_sans_note) :-
    L = [a-det, twig-noun, or-cconj, a-det, flask-noun, of-adp, oil-noun],
    t(2, twig, Tw), t(5, flask, Fl), t(7, oil, Oi),
    verifier(en, L, [], et([Tw, Fl, Oi]), ou([Tw, et([Fl, Oi])]), []).
test(temoin_2_near_rattachement_incertain) :-
    L = [the-det, lion-noun, or-cconj, the-det, lamb-noun, near-adp, the-det, throne-noun],
    t(2, lion, Li), t(5, lamb, La), t(8, throne, Th),
    verifier(en, L, [], et([Li, La, Th]), ou([Li, et([La, Th])]), [rattachement_incertain]).
test(temoin_3_b_sans_atome) :-
    L = [a-det, lion-noun, or-cconj, an-det, eagle-noun, near-adp, the-det, throne-noun],
    t(2, lion, Li), t(8, throne, Th),
    verifier(en, L, [], et([Li, Th]), ou([Li, Th]), [rattachement_incertain]).
test(temoin_4_11D1221_en_cross_with_head_or_bust_of_Christ) :-
    L = [cross-noun, with-adp, head-noun, or-cconj, bust-noun, of-adp, 'Christ'-propn],
    t(1, cross, Cr), t(3, head, He), t(5, bust, Bu), n(7, ['CHRIST'], Ch),
    verifier(en, L, [], et([Cr, He, Bu, Ch]), et([Cr, ou([He, et([Bu, Ch])])]), []).
test(fr_de_sur_sans_note) :-
    L = [un-det, rameau-noun, ou-cconj, une-det, fiole-noun, de-adp, huile-noun],
    t(2, rameau, R), t(5, fiole, F), t(7, huile, H),
    verifier(fr, L, [], et([R, F, H]), ou([R, et([F, H])]), []).
test(fr_pres_de_rattachement_incertain) :-
    L = [le-det, lion-noun, ou-cconj, le-det, agneau-noun, près-adp, du-det, trône-noun],
    t(2, lion, Li), t(5, agneau, Ag), t(8, trône, Th),
    verifier(fr, L, [], et([Li, Ag, Th]), ou([Li, et([Ag, Th])]), [rattachement_incertain]).
test(a_sans_atome_tout_passe_a_top) :-                           % « a sans atome : tout passe à ⊤ (a ∨ (b ∧ x) sans a testable) »
    L = [an-det, eagle-noun, or-cconj, a-det, lamb-noun, near-adp, the-det, throne-noun],
    t(5, lamb, La), t(8, throne, Th),
    affiner(en, L, [], et([La, Th]), N, Lims),
    assertion(N == aucune), assertion(memberchk(necessaire_vide, Lims)).
test(sans_nom_lisible_dans_x_la_fin_de_la_proposition_passe_a_top) :-       % x sans nom : fin de la proposition ⊤, note alternative_de_portee_incertaine
    % l'avenant ne dit pas ce qu'il advient de ou([a, b]) lui-même : seules les propriétés écrites sont testées
    L = [the-det, lion-noun, or-cconj, the-det, lamb-noun, near-adp, him-pron, ',', the-det, king-noun],
    t(2, lion, Li), t(5, lamb, La), t(10, king, Ki),
    affiner(en, L, [], et([Li, La, Ki]), N, Lims),
    assertion(memberchk(alternative_de_portee_incertaine, Lims)),
    atomes_de(N, As), assertion(\+ memberchk(Ki, As)), assertion(implique(et([Li, La, Ki]), N)).
:- end_tests(avenant_b_groupe_prepositionnel).

% --- (c) : « soit » ; idempotence par construction --------------------------------------------------------------------------------
:- begin_tests(avenant_c_soit_et_idempotence).
% AVENANT (c) et « Précisions finales » 1 : deux « soit » conjonctifs (CCONJ) dans la même proposition forment une alternative corrélative, avec ou
% sans virgule avant le second ; le second est la conjonction, a est le mot avant (une virgule est sautée) ; conjoints d'un mot : ou([a, b]), sans
% note ; sinon régions de plusieurs mots : toute la proposition à ⊤, note alternative_de_portee_incertaine. Un « soit » AUX (subjonctif) ou un
% « soit » conjonctif isolé : aucun effet.
test(soit_un_lion_virgule_soit_un_agneau_est_une_alternative) :-
    L = [soit-cconj, un-det, lion-noun, ',', soit-cconj, un-det, agneau-noun],
    t(3, lion, A), t(7, agneau, B),
    verifier(fr, L, [], et([A, B]), ou([A, B]), []).
test(precisions_1_temoin_i_il_voit_soit_un_chat_virgule_soit_un_chien) :-
    L = [il-pron, voit-verb, soit-cconj, un-det, chat-noun, ',', soit-cconj, un-det, chien-noun],
    t(5, chat, A), t(9, chien, B),
    verifier(fr, L, [], et([A, B]), ou([A, B]), []).
test(precisions_1_soit_un_lion_soit_un_agneau_sans_virgule) :-
    L = [soit-cconj, un-det, lion-noun, soit-cconj, un-det, agneau-noun],
    t(3, lion, A), t(6, agneau, B),
    verifier(fr, L, [], et([A, B]), ou([A, B]), []).
test(precisions_1_sans_virgule_apres_un_verbe_il_voit_soit_un_chat_soit_un_chien) :-
    L = [il-pron, voit-verb, soit-cconj, un-det, chat-noun, soit-cconj, un-det, chien-noun],
    t(5, chat, A), t(8, chien, B),
    verifier(fr, L, [], et([A, B]), ou([A, B]), []).
test(precisions_1_temoin_ii_la_trinite_soit_par_un_objet_soit_par_un_animal) :-
    L = [la-det, trinité-noun, est-aux, représentée-verb, soit-cconj, par-adp, un-det, objet-noun, ',', soit-cconj, par-adp, un-det, animal-noun],
    t(2, trinité, Tr), t(8, objet, Ob), t(13, animal, An),
    verifier(fr, L, [], et([Tr, Ob, An]), aucune, [alternative_de_portee_incertaine, necessaire_vide]).
test(precisions_1_temoin_iii_deux_soit_aux_aucun_effet) :-
    L = [que-sconj, 'Jésus'-propn, soit-aux, apprenti-noun, et-cconj, que-sconj, ce-pron, soit-aux, lui-pron],
    n(2, ['JESUS'], J), t(4, apprenti, Ap),
    identite(fr, L, [], et([J, Ap])).
test(precisions_1_temoin_iv_un_seul_soit_conjonctif_aucun_effet) :-
    L = [elle-pron, tient-verb, soit-cconj, un-det, livre-noun],
    t(5, livre, Li), n(1, ['ELLE'], El),
    identite(fr, L, [], et([El, Li])).
test(un_soit_seul_est_sans_effet) :-
    identite(fr, [soit-cconj, un-det, lion-noun], [], type(v(e_1_3), lion)).
test(idempotence_par_construction_cas_du_generateur_graine_20261215) :-
    L = [un-det, reine-noun, avec-adp, agneau-noun, ou-cconj, le-det, arbre-noun, près-adp, le-det, épée-noun, le-det, trône-noun, ou-cconj, le-det,
         chien-noun],
    t(2, reine, Re), t(4, agneau, Ag), t(7, arbre, Ar), t(10, épée, Ep), t(12, trône, Tr),
    N0 = et([Re, Ag, Ar, Ep, Tr]), Attendue = et([Re, ou([Ag, et([Ar, Ep])])]),
    verifier(fr, L, [], N0, Attendue, [rattachement_incertain]),
    verifier(fr, L, [], Attendue, Attendue, []).                  % stable : une 2e application ne change rien (aucune limite nouvelle)
:- end_tests(avenant_c_soit_et_idempotence).

% --- AVENANT « of/de en amont de a » : « N of a or b » : lecture étroite gardée, note rattachement_incertain ----------------------------
:- begin_tests(avenant_of_de_en_amont_de_a).
test(temoin_1_a_jug_of_wine_or_water) :-
    L = [a-det, jug-noun, of-adp, wine-noun, or-cconj, water-noun],
    t(2, jug, J), t(4, wine, Wi), t(6, water, Wa),
    verifier(en, L, [], et([J, Wi, Wa]), et([J, ou([Wi, Wa])]), [rattachement_incertain]).
test(temoin_2_with_au_lieu_de_of_meme_n_aucune_note) :-
    L = [a-det, jug-noun, with-adp, wine-noun, or-cconj, water-noun],
    t(2, jug, J), t(4, wine, Wi), t(6, water, Wa),
    verifier(en, L, [], et([J, Wi, Wa]), et([J, ou([Wi, Wa])]), []).
test(fr_de_en_amont) :-
    L = [une-det, cruche-noun, de-adp, vin-noun, ou-cconj, eau-noun],
    t(2, cruche, J), t(4, vin, Wi), t(6, eau, Wa),
    verifier(fr, L, [], et([J, Wi, Wa]), et([J, ou([Wi, Wa])]), [rattachement_incertain]).
test(and_ou_est_de_la_meme_famille_flowers_and_or_fruits) :-
    L = [paintings-noun-painting, of-adp, flowers-noun-flower, and-cconj, '/'-sym, or-cconj, fruits-noun-fruit],
    t(1, painting, P), t(3, flower, Fl), t(7, fruit, Fr),
    verifier(en, L, [], et([P, Fl, Fr]), et([P, ou([Fl, Fr])]), [rattachement_incertain]).
test(avec_un_groupe_prepositionnel_apres_b_une_seule_note) :-    % ou([Aa, et([Ab, Ax])]) et la note rattachement_incertain (une seule)
    L = [a-det, jug-noun, of-adp, wine-noun, or-cconj, water-noun, near-adp, the-det, (table)-noun],
    t(2, jug, J), t(4, wine, Wi), t(6, water, Wa), t(9, table, Ta),
    verifier(en, L, [], et([J, Wi, Wa, Ta]), et([J, ou([Wi, et([Wa, Ta])])]), [rattachement_incertain]).
test(negatif_un_determinant_avant_a_n_est_pas_concerne) :-       % « the wine or the water » : aucune note
    L = [the-det, jug-noun, with-adp, the-det, wine-noun, or-cconj, the-det, water-noun],
    t(2, jug, J), t(5, wine, Wi), t(8, water, Wa),
    verifier(en, L, [], et([J, Wi, Wa]), et([J, ou([Wi, Wa])]), []).
:- end_tests(avenant_of_de_en_amont_de_a).

% --- « Précisions finales » 2, 3 -------------------------------------------------------------------------------------------------
:- begin_tests(precisions_finales_2_3).
test(p2_of_de_en_amont_un_atome_a_top_la_note_est_ecrite_oil_sans_atome) :-
    L = [a-det, flask-noun, of-adp, oil-noun, or-cconj, water-noun],
    t(2, flask, F), t(6, water, Wa),
    verifier(en, L, [], et([F, Wa]), F, [rattachement_incertain]).
test(p2_of_de_en_amont_sans_atome_en_a_b_x_aucun_effet) :-
    L = [a-det, flask-noun, of-adp, oil-noun, or-cconj, water-noun],
    t(2, flask, F),
    verifier(en, L, [], F, F, []).
test(p3_x_sans_atome_ou_a_b_avec_rattachement_incertain) :-
    L = [a-det, lion-noun, or-cconj, a-det, lamb-noun, near-adp, the-det, sky-noun],
    t(2, lion, Li), t(5, lamb, La),
    verifier(en, L, [], et([Li, La]), ou([Li, La]), [rattachement_incertain]).
test(p3_avec_of_au_lieu_de_near_meme_n_aucune_note) :-
    L = [a-det, lion-noun, or-cconj, a-det, lamb-noun, of-adp, the-det, sky-noun],
    t(2, lion, Li), t(5, lamb, La),
    verifier(en, L, [], et([Li, La]), ou([Li, La]), []).
:- end_tests(precisions_finales_2_3).

% --- 3.3 E : « etc. » devenu atome ; 3.4 : la substitution par ⊤ puis la simplification (TM6) -------------------------------------
lec_11d334([adult-noun, 'Christ'-propn, together-adv, with-adp, apostles-noun-apostle, ',', evangelists-noun-evangelist, ',',
            saints-noun-saint, ',', etc-noun-etc-['Abbr'='Yes'], '.']).
:- begin_tests(unit_etc_et_simplification).
test(tm6_disjoint_a_etc_devient_l_autre_atome_11D334) :-          % § 5 l. 147 ; § 7 TM6 : ou([A, et([E, B])]) -> ou([A, B])
    lec_11d334(L), t(1, adult, Ad), t(5, apostle, Ap), n(2, 'CHRIST', Ch), t(7, evangelist, Ev), t(11, 'etc.', E), t(9, saint, Sa),
    verifier(en, L, [], ou([et([Ad, Ap, Ch]), et([Ad, Ev, Ch]), et([E, Sa])]), ou([et([Ad, Ap, Ch]), et([Ad, Ev, Ch]), Sa]), [liste_ouverte(etc)]).
test(tm6_ou_a_deux_branches_dont_etc_devient_aucune) :-            % ou([A, E]) -> aucune, jamais A (retirer un disjoint renforcerait le ou)
    L = [lions-noun-lion, ',', etc-noun-etc, '.'],
    t(1, lion, A), t(3, 'etc.', E),
    verifier(en, L, [], ou([A, E]), aucune, [liste_ouverte(etc), necessaire_vide]).
test(etc_dans_un_et_en_p1_les_autres_elements_restent) :-         % P1 : l'atome etc seul ; les éléments avant « etc. » sont du palier P2
    L = [lions-noun-lion, ',', etc-noun-etc, '.'],
    t(1, lion, A), t(3, 'etc.', E),
    verifier(en, L, [], et([A, E]), A, [liste_ouverte(etc)]).
test(etc_sans_point_meme_traitement) :-                            % « atome dont le terme est 'etc.' ou etc »
    L = [lions-noun-lion, ',', etc-noun-etc],
    t(1, lion, A), t(3, etc, E),
    verifier(en, L, [], et([A, E]), A, [liste_ouverte(etc)]).
test(etc_seul_la_racine_devient_aucune) :-
    L = [etc-noun-etc, '.'],
    t(1, 'etc.', E),
    verifier(en, L, [], E, aucune, [liste_ouverte(etc), necessaire_vide]).
test(racine_vide_par_un_marqueur_donne_aucune_et_necessaire_vide) :-   % § 3.4.3 : jamais invalide : le format aucune
    L = [sometimes-adv, a-det, dog-noun],
    t(3, dog, D),
    verifier(en, L, [], D, aucune, [necessaire_vide]).
test(et_ne_garde_qu_un_element_sans_et) :-                        % § 3.4.2 : « un seul élément : cet élément »
    L = [the-det, king-noun, ',', sometimes-adv, with-adp, a-det, dog-noun],
    t(2, king, K), t(7, dog, D),
    verifier(en, L, [], et([K, D]), K, []).
test(simplifieur_de_reference_tm6) :-                              % le simplifieur de ce fichier, contre § 3.4 et TM6 : garde-fou des attendus
    sans_atomes(ou([a, et([e, b])]), [e], R1), assertion(R1 == ou([a, b])),
    sans_atomes(ou([a, e]), [e], R2), assertion(R2 == aucune),
    sans_atomes(et([a, b]), [a, b], R3), assertion(R3 == aucune),
    sans_atomes(et([a, b, c]), [b], R4), assertion(R4 == et([a, c])).
:- end_tests(unit_etc_et_simplification).

% --- 1 : provenance ---------------------------------------------------------------------------------------------------------------
:- begin_tests(unit_provenance).
test(variable_externe_jamais_retiree) :-                           % v(p), v(a1_…), v(x) : héritage, gabarit, aspect : l'atome est exigé
    L = [the-det, king-noun, ';', sometimes-adv, with-adp, a-det, dog-noun],
    t(2, king, K), t(7, dog, D),
    forall(member(X, [v(p), v(x), v(a1_e_1_7), v(personne), v(z)]),
           verifier(en, L, [], et([type(X, dog), K, D]), et([type(X, dog), K]), [])).
test(variable_externe_meme_dans_la_region) :-                     % la variable externe porte le mot de la région : toujours exigée
    L = [the-det, king-noun, ';', sometimes-adv, a-det, dog-noun],
    t(2, king, K),
    verifier(en, L, [], et([K, type(v(a1_e_1_6), dog)]), et([K, type(v(a1_e_1_6), dog)]), []).
test(genre_provenance_les_mots_de_lemme_w) :-
    L = [the-det, king-noun, ',', sometimes-adv, with-adp, a-det, portrait-noun],
    t(2, king, K),
    verifier(en, L, [], et([K, genre(portrait)]), K, []).
test(genre_sans_mot_provenance_externe_reste) :-
    L = [the-det, king-noun, ',', sometimes-adv, with-adp, a-det, portrait-noun],
    t(2, king, K),
    verifier(en, L, [], et([K, genre(landscape)]), et([K, genre(landscape)]), []).
test(terme_a_plusieurs_mots_provenance_completee) :-              % 94N322 § 5 l. 141 : « the wild boar is killed , usually by Meleager »
    L = [the-det, wild-adj, boar-noun, is-aux, killed-verb-kill-['VerbForm'='Part'], ',', usually-adv, by-adp, 'Meleager'-propn],
    t(3, 'wild boar', Wb), n(9, ['MELEAGER', 'MELEAGRE'], Me),
    verifier(en, L, [], et([Wb, Me]), Wb, []).
test(terme_a_plusieurs_mots_non_completable_provenance_incertaine) :-
    L = ['Meleager'-propn, kills-verb-kill, ',', usually-adv, a-det, boar-noun],
    n(1, 'MELEAGER', Me), t(6, 'wild boar', Wb),
    verifier(en, L, [], et([Me, Wb]), Me, [provenance_incertaine]).
test(provenance_incertaine_hors_region_reste_sans_limite) :-
    L = [the-det, boar-noun, kills-verb-kill, 'Meleager'-propn, ',', usually-adv, near-adp, a-det, tree-noun],
    t(2, 'wild boar', Wb), n(4, 'MELEAGER', Me), t(9, tree, Tr),
    verifier(en, L, [], et([Wb, Me, Tr]), et([Wb, Me]), []).
test(nom_a_plusieurs_mots_dont_un_mot_hors_region_reste) :-       % « Jean Baptiste » : un mot (Baptiste) est dans la région : l'atome a un mot hors région ?
    % provenance {Jean, Baptiste} ; ici « Baptiste » seul est après « , sometimes » : l'atome a un mot hors région (Jean) : il reste (§ 3.4.1)
    L = ['Jean'-propn, ',', sometimes-adv, 'Baptiste'-propn],
    n(1, 'JEAN BAPTISTE', Jb),
    verifier(en, L, [], Jb, Jb, []).
:- end_tests(unit_provenance).

% ================================================================================================================================
% II. Les relations métamorphiques TM1 à TM8 (§ 7, l. 186-200)
% ================================================================================================================================

% --- TM1 : renforcer Q_s ne change pas Q_n -----------------------------------------------------------------------------------------
% Écart avec la spécification (à rapporter) : § 7 TM1 demande d'ajouter à la lecture de base un conjoint de provenance regle(test) ; la
% spécification écrit que N0 est « la nécessaire actuelle (necessaire/2 sur les conditions de la lecture de base) », que « un atome ajouté par
% une règle de récupération n'entre jamais dans N0 », mais elle ne donne aucun mécanisme pour la retrouver : l'entrée N0 est fournie par
% l'appelant. Le test est donc écrit au niveau où la spécification le permet : (a) la compilation d'une ligne réelle dont Q_s reçoit un
% conjoint type(v(z), dog) a la MÊME Nec que sans lui, octet pour octet ; Q_s, statut, raisons identiques à l'augmentation près ;
% (b) un atome du même conjoint présent dans N0 (variable v(z) : externe) n'est jamais retiré (§ 1). Ce qui reste non testable : que N0 ne
% contienne jamais d'atome de provenance regle(_) (c'est la construction de N0, hors de ce lot).
:- begin_tests(tm1_suffisante, [condition(base_disponible), setup(charger_la_base)]).
test(tm1_conjoint_ajoute_a_Q_s_nec_inchangee_octet_pour_octet) :-
    forall(member(N-L, ['11F42122'-en, '73D631'-en, '94N322'-en, '42B54'-en, '73A14'-fr]),
           (   compilation_sans_regle(N, L, C0),
               C0 = compilation(_, _, _, requete(Id, Q0), _, _, _, _),
               (   Q0 = et(Cs) -> Q1 = et([type(v(z), dog)|Cs]) ; Q1 = et([type(v(z), dog), Q0]) ),
               C0 = compilation(N, L, Ty, _, Ne, St, Rs, Fa),
               C1 = compilation(N, L, Ty, requete(Id, Q1), Ne, St, Rs, Fa),
               necessaire_separee:affiner_compilation(C0, Ca),
               necessaire_separee:affiner_compilation(C1, Cb),
               Ca = compilation(_, _, _, SuA, NeA, StA, RsA, FaA), Cb = compilation(_, _, _, SuB, NeB, StB, RsB, FaB),
               assertion(NeA == NeB),                                   % Q_n identique
               assertion(SuB == requete(Id, Q1)), assertion(SuA == requete(Id, Q0)),   % Q_s : ni lue ni écrite
               assertion(StA == StB), assertion(RsA == RsB), assertion(FaA == FaB) )).
test(tm1_atome_externe_dans_n0_jamais_retire) :-
    lec_ce22(L), t(11, virtue, V), t(4, throne, Th), n(1, 'MADONNA', M), n(6, 'SOLOMON', So),
    Z = type(v(z), dog),
    verifier(en, L, [], et([Z, V, Th, M, So]), et([Z, Th, M, So]), []).
:- end_tests(tm1_suffisante).

% --- TM2 : un marqueur facultatif ne renforce jamais Q_n ---------------------------------------------------------------------------
% L' = L suivie de « , sometimes with a dog » : N(L') = N(L) (mêmes numéros de mots : les nouveaux mots sont à la fin) SAUF si la dernière
% proposition de L a déjà un marqueur de fréquence en R-b : la virgule ajoutée la fait passer en R-d (§ 3.2 : « aucune , ne suit m »), et N(L')
% est strictement plus faible. La spécification écrit « N(L') = N(L) à un renommage près » sans cette réserve : écart signalé (§ 7 TM2) ;
% dans tous les cas N(L) ⊑ N(L') (« jamais N(L') strictement plus forte »), seule propriété sûre et testée pour ce cas.
queue_en([',', sometimes-adv, with-adp, a-det, dog-noun]).
queue_fr([',', parfois-adv, avec-adp, un-det, chien-noun]).
:- begin_tests(tm2_marqueur_facultatif).
test(tm2_ajout_en_queue_egalite_sur_une_lecture_sans_marqueur) :-
    L = [the-det, king-noun, on-adp, the-det, throne-noun],
    queue_en(Q), append(L, Q, L1),
    t(2, king, K), t(5, throne, Th), t(10, dog, D),
    affiner(en, L, [], et([K, Th]), N, Lims0),
    affiner(en, L1, [], et([K, Th, D]), N1, Lims1),
    assertion(N == et([K, Th])), assertion(N1 == N), assertion(Lims0 == []), assertion(Lims1 == []).
test(tm2_ajout_en_queue_egalite_fr) :-
    L = [le-det, roi-noun, sur-adp, le-det, trône-noun],
    queue_fr(Q), append(L, Q, L1),
    t(2, roi, K), t(5, trône, Th), t(10, chien, D),
    affiner(fr, L, [], et([K, Th]), N, _), affiner(fr, L1, [], et([K, Th, D]), N1, _),
    assertion(N1 == N).
test(tm2_ajout_en_queue_apres_ce22_avec_alternative_egalite) :-    % L porte déjà une alternative (parenthèse) mais aucun marqueur de fréquence en queue
    L = ['Madonna'-propn, on-adp, the-det, throne-noun, of-adp, 'Solomon'-propn],
    queue_en(Q), append(L, Q, L1),
    n(1, 'MADONNA', M), t(4, throne, Th), n(6, 'SOLOMON', So), t(11, dog, D),
    affiner(en, L, [apres(1, 'or Mary alone')], et([M, Th, So]), N, _),
    affiner(en, L1, [apres(1, 'or Mary alone')], et([M, Th, So, D]), N1, _),
    assertion(N1 == N).
test(tm2_apres_un_marqueur_en_queue_la_virgule_ajoutee_affaiblit_et_n_est_pas_egale) :-
    L = [the-det, king-noun, ',', sometimes-adv, crowned-verb-crown-['VerbForm'='Part'], with-adp, a-det, laurel-noun],
    queue_en(Q), append(L, Q, L1),
    t(2, king, K), t(8, laurel, La), t(13, dog, D),
    affiner(en, L, [], et([K, La]), N, _),
    affiner(en, L1, [], et([K, La, D]), N1, Lims1),
    assertion(N == K),                                              % R-b : seule la queue est retirée
    assertion(implique(N, N1)),                                     % jamais strictement plus forte
    assertion(N1 == aucune),                                        % R-d : toute la proposition, limite nommée
    assertion(memberchk(portee_modale_incertaine(sometimes), Lims1)).
test(tm2_position_incertaine_au_milieu_n_est_pas_plus_forte_et_la_limite_est_presente) :-
    % « X, sometimes with a dog, Y » : une autre virgule suit le marqueur : R-d : région = π ; limite portee_modale_incertaine(sometimes)
    L = [the-det, angel-noun, ';', the-det, king-noun, on-adp, the-det, throne-noun],
    L1 = [the-det, angel-noun, ';', the-det, king-noun, ',', sometimes-adv, with-adp, a-det, dog-noun, ',', on-adp, the-det, throne-noun],
    t(2, angel, A), t(5, king, K), t(8, throne, Th),
    affiner(en, L, [], et([A, K, Th]), N, _),
    t(2, angel, A1), t(5, king, K1), t(10, dog, D1), t(14, throne, Th1),
    affiner(en, L1, [], et([A1, K1, D1, Th1]), N1, Lims1),
    assertion(N == et([A, K, Th])), assertion(N1 == A1),
    assertion(implique_noyau(N, N1)),
    assertion(memberchk(portee_modale_incertaine(sometimes), Lims1)).
test(tm2_position_incertaine_fr) :-
    L1 = [le-det, ange-noun, ';', le-det, roi-noun, ',', parfois-adv, avec-adp, un-det, chien-noun, ',', sur-adp, le-det, trône-noun],
    t(2, ange, A), t(5, roi, K), t(10, chien, D), t(14, trône, Th),
    affiner(fr, L1, [], et([A, K, D, Th]), N1, Lims1),
    assertion(N1 == A), assertion(memberchk(portee_modale_incertaine(parfois), Lims1)).
:- end_tests(tm2_marqueur_facultatif).

% --- TM3 : alternative libre « a or b » -----------------------------------------------------------------------------------------
:- begin_tests(tm3_alternative).
test(tm3_remplacer_un_nom_par_a_or_b) :-
    % AVENANT (b) : b est suivi d'une préposition (near) : ou([a, et([b, x])]), rattachement_incertain ; N(L) ⊑ N(L') reste vrai
    L  = [the-det, king-noun, on-adp, a-det, lion-noun, near-adp, the-det, throne-noun],
    L1 = [the-det, king-noun, on-adp, a-det, lion-noun, or-cconj, lamb-noun, near-adp, the-det, throne-noun],
    t(2, king, K), t(5, lion, A), t(8, throne, Th),
    affiner(en, L, [], et([K, A, Th]), N, _),
    t(7, lamb, B), t(10, throne, Th1),
    affiner(en, L1, [], et([K, A, B, Th1]), N1, Lims1),
    assertion(N == et([K, A, Th])),
    assertion(N1 == et([K, ou([A, et([B, Th1])])])),
    assertion(Lims1 == [rattachement_incertain]),
    assertion(implique_noyau(N, N1)).
test(tm3_remplacer_un_nom_par_a_or_b_en_fin_de_proposition) :-     % § 3.3 conjoints d'un mot, b en fin de π : l'atome de a devient ou([a, b]), sans limite
    L  = [the-det, king-noun, on-adp, a-det, lion-noun],
    L1 = [the-det, king-noun, on-adp, a-det, lion-noun, or-cconj, lamb-noun],
    t(2, king, K), t(5, lion, A), t(7, lamb, B),
    affiner(en, L, [], et([K, A]), N, _), affiner(en, L1, [], et([K, A, B]), N1, Lims1),
    assertion(N == et([K, A])), assertion(N1 == et([K, ou([A, B])])), assertion(Lims1 == []), assertion(implique_noyau(N, N1)).
test(tm3_fr) :-
    L  = [le-det, roi-noun, sur-adp, un-det, lion-noun, près-adp, du-det, trône-noun],
    L1 = [le-det, roi-noun, sur-adp, un-det, lion-noun, ou-cconj, agneau-noun, près-adp, du-det, trône-noun],
    t(2, roi, K), t(5, lion, A), t(8, trône, Th), t(7, agneau, B), t(10, trône, Th1),
    affiner(fr, L, [], et([K, A, Th]), N, _), affiner(fr, L1, [], et([K, A, B, Th1]), N1, Lims1),
    assertion(N1 == et([K, ou([A, et([B, Th1])])])), assertion(Lims1 == [rattachement_incertain]), assertion(implique_noyau(N, N1)).
test(tm3_b_sans_atome_donne_une_N_plus_faible) :-
    L  = [the-det, king-noun, on-adp, a-det, lion-noun],
    L1 = [the-det, king-noun, on-adp, a-det, lion-noun, or-cconj, an-det, eagle-noun],
    t(2, king, K), t(5, lion, A),
    affiner(en, L, [], et([K, A]), N, _), affiner(en, L1, [], et([K, A]), N1, _),
    assertion(N == et([K, A])), assertion(N1 == K), assertion(implique(N, N1)).
:- end_tests(tm3_alternative).

% --- TM4 : l'incertitude est monotone ----------------------------------------------------------------------------------------------
:- begin_tests(tm4_incertitude_monotone).
test(tm4_virgule_apres_le_marqueur_r_b_vers_r_d) :-
    L_b = [the-det, angel-noun, ';', the-det, king-noun, ',', sometimes-adv, surrounded-verb-surround-['VerbForm'='Part'], by-adp, virtues-noun-virtue],
    L_d = [the-det, angel-noun, ';', the-det, king-noun, ',', sometimes-adv, ',', surrounded-verb-surround-['VerbForm'='Part'], by-adp, virtues-noun-virtue],
    t(2, angel, A), t(5, king, K), t(10, virtue, V),
    affiner(en, L_b, [], et([A, K, V]), Nb, Lb),
    t(11, virtue, V1),
    affiner(en, L_d, [], et([A, K, V1]), Nd, Ld),
    assertion(Nb == et([A, K])), assertion(Lb == []),
    assertion(Nd == A), assertion(memberchk(portee_modale_incertaine(sometimes), Ld)),
    assertion(implique_noyau(Nb, Nd)).
test(tm4_fr) :-
    L_b = [le-det, ange-noun, ';', le-det, roi-noun, ',', parfois-adv, avec-adp, un-det, chien-noun],
    L_d = [le-det, ange-noun, ';', le-det, roi-noun, ',', parfois-adv, ',', avec-adp, un-det, chien-noun],
    t(2, ange, A), t(5, roi, K), t(10, chien, D), t(11, chien, D1),
    affiner(fr, L_b, [], et([A, K, D]), Nb, _), affiner(fr, L_d, [], et([A, K, D1]), Nd, _),
    assertion(Nb == et([A, K])), assertion(Nd == A), assertion(implique_noyau(Nb, Nd)).
:- end_tests(tm4_incertitude_monotone).

% --- TM5 : retrait du marqueur : N = N0 ---------------------------------------------------------------------------------------------
:- begin_tests(tm5_retrait_du_marqueur).
test(tm5_retirer_le_marqueur_de_frequence) :-
    % CE22 sans « sometimes » : « Madonna on the throne of Solomon , surrounded by virtues » : aucun marqueur : N = N0 (virtue en 10)
    L = ['Madonna'-propn, on-adp, the-det, throne-noun, of-adp, 'Solomon'-propn, ',', surrounded-verb-surround-['VerbForm'='Part'],
         by-adp, virtues-noun-virtue],
    t(10, virtue, Vi), t(4, throne, Th), n(1, 'MADONNA', M), n(6, 'SOLOMON', So),
    identite(en, L, [], et([Vi, Th, M, So])).
test(tm5_retirer_la_parenthese_alternative) :-
    L = ['Madonna'-propn, on-adp, the-det, throne-noun],
    n(1, 'MADONNA', M), t(4, throne, Th),
    identite(en, L, [], et([M, Th])),                               % sans la marque : N = N0
    verifier(en, L, [apres(1, 'or Mary alone')], et([M, Th]), Th, []).   % avec : N change
test(tm5_retirer_option_et_alternative_libre) :-
    L = ['Christ'-propn, ',', with-adp, crown-noun],
    n(1, 'CHRIST', Ch), t(4, crown, C), identite(en, L, [], et([Ch, C])),
    L1 = ['Christ'-propn, ',', with-adp, or-cconj, without-adp, crown-noun],
    t(6, crown, C1), verifier(en, L1, [], et([Ch, C1]), Ch, []).
:- end_tests(tm5_retrait_du_marqueur).

% --- TM8 : frontières -----------------------------------------------------------------------------------------------------------------
% Une région ne franchit jamais une frontière : début, fin, « ; », « : », une phrase, une partie. La règle ne lit que la partie 1
% (les parties « ~ », « - » sont d'autres entrées de libelles_lus : leurs mots n'existent pas pour elle ; leurs atomes ont des variables
% externes a1_…).
:- begin_tests(tm8_frontieres).
test(tm8_point_virgule_apres_le_marqueur) :-
    L = [the-det, king-noun, ',', sometimes-adv, with-adp, a-det, dog-noun, ';', the-det, angel-noun],
    t(2, king, K), t(7, dog, D), t(10, angel, A),
    verifier(en, L, [], et([K, D, A]), et([K, A]), []).
test(tm8_deux_points) :-
    L = [the-det, 'Annunciation'-noun, ':', 'Mary'-propn, ',', usually-adv, reading-verb-read-['VerbForm'='Part'], ',', is-aux, visited-verb],
    t(2, annunciation, An), n(4, 'MARY', M),
    verifier(en, L, [], et([An, M]), An, [portee_modale_incertaine(usually)]).
test(tm8_marqueur_dans_une_autre_phrase) :-
    L = [[the-det, king-noun, '.'], [sometimes-adv, a-det, dog-noun]],
    t(1, 2, king, K), t(2, 3, dog, D),
    verifier(en, L, [], et([K, D]), K, []).
test(tm8_atome_d_aspect_variable_externe_jamais_touche) :-        % un marqueur de la partie 1 ne retire jamais un atome d'aspect (a1_…)
    L = [sometimes-adv, the-det, king-noun],
    Asp = type(v(a1_e_1_3), king), P = propriete(v(a1_e_1_3), crowned),
    verifier(en, L, [], et([type(v(e_1_3), king), Asp, P]), et([Asp, P]), []).
test(tm8_ajout_d_une_proposition_a_marqueur_en_fin_ne_change_pas_les_autres) :-
    L = [the-det, king-noun, on-adp, the-det, throne-noun, ',', with-adp, a-det, dog-noun],
    L1 = [the-det, king-noun, on-adp, the-det, throne-noun, ',', with-adp, a-det, dog-noun, ';', sometimes-adv, a-det, cat-noun],
    t(2, king, K), t(5, throne, Th), t(9, dog, D), t(13, cat, Ca),
    affiner(en, L, [], et([K, Th, D]), N, _), affiner(en, L1, [], et([K, Th, D, Ca]), N1, _),
    assertion(N1 == N).
:- end_tests(tm8_frontieres).

% --- § 4 : la note limite_necessaire(R) est une note de l'analyse corrigée : elle ne change pas le statut ------------------------------------
:- begin_tests(notes_limite_necessaire).
test(la_note_est_declaree) :-
    forall(member(R, [portee_modale_incertaine(sometimes), alternative_de_portee_incertaine, modalite_et_negation(not), provenance_incertaine,
                      liste_ouverte(etc), necessaire_vide]),
           assertion(analyse_corrigee:note(limite_necessaire(R)))).
test(une_autre_forme_n_est_pas_une_note) :- assertion(\+ analyse_corrigee:note(limite_necessaire_inconnue(x))).
:- end_tests(notes_limite_necessaire).

% ================================================================================================================================
% La base : chargement, compilation en direct
% ================================================================================================================================

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    ( directory_file_path(B, 'definitions_index.qlf', D1), exists_file(D1) ; directory_file_path(B, 'definitions_index.pl', D2), exists_file(D2) ),
    !.

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% la compilation en direct, avec la règle (le défaut) ou sans (le drapeau necessaire_paliers vidé : l'index « avant »)
compilation_avec_regle(N, L, C) :- compilation_paliers([p1], N, L, C).
compilation_sans_regle(N, L, C) :- compilation_paliers([], N, L, C).
compilation_paliers(Ps, N, L, C) :-
    (   compilation_memo(Ps, N, L, C) -> true
    ;   current_prolog_flag(necessaire_paliers, Old),
        setup_call_cleanup(set_prolog_flag(necessaire_paliers, Ps),
                           once(requetes_iconclass:compiler(N, L, C)),
                           set_prolog_flag(necessaire_paliers, Old)),
        assertz(compilation_memo(Ps, N, L, C))
    ).
nec_de(compilation(_, _, _, _, Ne, _, _, _), Ne).
formule_de(requete(_, F), F) :- !.
formule_de(aucune, aucune).
notes_de(compilation(_, _, _, _, _, _, Rs, _), Ls) :- findall(R, member(limite_necessaire(R), Rs), Ls).
est_note(limite_necessaire(_)).
propres_de(compilation(_, _, _, _, _, _, Rs, _), Ps) :- exclude(est_note, Rs, Ps).

% ================================================================================================================================
% § 5 : les lignes de référence, compilées en direct
%   cas_ref(Id, Notation, Langue, N0 (spec), N attendue (spec), limites attendues (spec), statut attendu ou _)
% ================================================================================================================================

% N0 et N, tels que le tableau du § 5 les écrit (l. 138-147) ; les variables sont celles du tableau
ref(ce22_en, '11F42122', en,
    et([type(v(e_1_11),virtue), type(v(e_1_4),throne), nom(v(e_1_1),['MADONNA']), nom(v(e_1_6),['SOLOMON'])]),
    et([type(v(e_1_4),throne), nom(v(e_1_6),['SOLOMON'])]), [], compilee).
ref(ce22_fr, '11F42122', fr,
    et([type(v(e_1_10),compagnie), type(v(e_1_4),trône), nom(v(e_1_1),['MADONE']), nom(v(e_1_12),['VERTUS']), nom(v(e_1_6),['SALOMON'])]),
    et([type(v(e_1_4),trône), nom(v(e_1_6),['SALOMON'])]), [], partielle).
ref(r73d631, '73D631', en,
    et([type(v(e_1_11),soldier), type(v(e_1_2),centurion), type(v(e_1_5),belief), nom(v(e_1_7),['CHRIST'])]),
    et([type(v(e_1_2),centurion), type(v(e_1_5),belief), nom(v(e_1_7),['CHRIST'])]), [], _).
ref(r94n322, '94N322', en,
    et([type(v(e_1_3),'wild boar'), nom(v(e_1_9),['MELEAGER','MELEAGRE'])]),
    type(v(e_1_3),'wild boar'), [], compilee).
ref(r42b54, '42B54', en,
    et([type(v(e_1_1),parricide), type(v(e_1_5),parent)]),
    type(v(e_1_1),parricide), [], compilee).
ref(r11f4232, '11F4232', en,
    et([type(v(e_1_5),garland), type(v(e_1_7),flower), nom(v(e_1_1),['MADONNA'])]),
    et([type(v(e_1_5),garland), nom(v(e_1_1),['MADONNA'])]), [], compilee).
ref(r73a14, '73A14', fr,
    et([type(v(e_1_1),naissance), type(v(e_1_8),présence), nom(v(e_1_10),['MARIE']), nom(v(e_1_3),['JEAN BAPTISTE'])]),
    et([type(v(e_1_1),naissance), nom(v(e_1_3),['JEAN BAPTISTE'])]), [], compilee).
ref(r73d722, '73D722', en,
    et([type(v(e_1_19),crown), type(v(e_1_21),thorn), nom(v(e_1_13),['CHRIST']), nom(v(e_1_25),['MARY'])]),
    et([nom(v(e_1_13),['CHRIST']), nom(v(e_1_25),['MARY'])]), [], _).
ref(r73a52, '73A52', en,
    et([type(v(e_1_13),angel), type(v(e_1_2),annunciation), nom(v(e_1_4),['MARY'])]),
    type(v(e_1_2),annunciation), [portee_modale_incertaine(usually)], _).
% 11D334 en : N0 n'est donné que partiellement par le tableau (« … ») ; ses deux premiers disjoints sont ceux de la compilation sans la règle
% (vérifiés ci-dessous contre la compilation à palier vidé) ; le 3e devient type(v(e_1_9), saint) (§ 5 l. 147, § 3.4)
ref(r11d334, '11D334', en,
    ou([et([type(v(e_1_1),adult), type(v(e_1_5),apostle), nom(v(e_1_2),['CHRIST'])]),
        et([type(v(e_1_1),adult), type(v(e_1_7),evangelist), nom(v(e_1_2),['CHRIST'])]),
        et([type(v(e_1_11),'etc.'), type(v(e_1_9),saint)])]),
    ou([et([type(v(e_1_1),adult), type(v(e_1_5),apostle), nom(v(e_1_2),['CHRIST'])]),
        et([type(v(e_1_1),adult), type(v(e_1_7),evangelist), nom(v(e_1_2),['CHRIST'])]),
        type(v(e_1_9),saint)]), [liste_ouverte(etc)], _).

ref_ids([ce22_en, ce22_fr, r73d631, r94n322, r42b54, r11f4232, r73a14, r73d722, r73a52, r11d334]).

:- begin_tests(cas_de_reference, [condition(base_disponible), setup(charger_la_base)]).

% la prémisse : la compilation sans la règle donne la N0 du tableau (si ce n'est pas le cas, l'écart est de lecture, pas de règle : § 5 l. 149)
test(n0_du_tableau_retrouvee_sans_la_regle) :-
    forall(( ref_ids(Ids), member(Id, Ids) ),
           (   ref(Id, N, L, F0, _, _, _), compilation_sans_regle(N, L, C), nec_de(C, Ne),
               (   Ne = requete(N, F0) -> true
               ;   format(user_error, "~w : N0 de la compilation sans règle ~q, attendue (§ 5) ~q~n", [Id, Ne, F0]), fail ) )).
test(ce22_en_n_exacte_variables_comprises) :-
    ref(ce22_en, N, L, _, FA, _, _), compilation_avec_regle(N, L, C), nec_de(C, Ne),
    assertion(Ne == requete('11F42122', FA)).
test(ce22_fr_n_exacte) :- ref_ok(ce22_fr).
test(r73d631_en) :- ref_ok(r73d631).
test(r94n322_en) :- ref_ok(r94n322).
test(r42b54_en) :- ref_ok(r42b54).
test(r11f4232_en) :- ref_ok(r11f4232).
test(r73a14_fr) :- ref_ok(r73a14).
test(r73d722_en) :- ref_ok(r73d722).
test(r73a52_en_limite_portee_modale_incertaine) :- ref_ok(r73a52).
test(r11d334_en_disjoint_a_etc) :- ref_ok(r11d334).
test(ce22_aucune_limite_et_aucune_note) :-
    compilation_avec_regle('11F42122', en, C), notes_de(C, Ns), assertion(Ns == []).
test(r73a52_la_note_est_dans_les_raisons) :-
    compilation_avec_regle('73A52', en, C), C = compilation(_, _, _, _, _, _, Rs, _),
    assertion(memberchk(limite_necessaire(portee_modale_incertaine(usually)), Rs)).
test(r11d334_la_note_liste_ouverte) :-
    compilation_avec_regle('11D334', en, C), C = compilation(_, _, _, _, _, _, Rs, _),
    assertion(memberchk(limite_necessaire(liste_ouverte(etc)), Rs)).
% Q_s, statut, type, famille, raisons propres : égaux (§ 5 en-tête : « Q_s, statut et raisons propres inchangés »)
test(q_s_statut_type_famille_raisons_propres_inchanges_sur_les_neuf) :-
    forall(( ref_ids(Ids), member(Id, Ids) ),
           (   ref(Id, N, L, _, _, _, _),
               compilation_sans_regle(N, L, C0), compilation_avec_regle(N, L, C1),
               C0 = compilation(_, _, T0, S0, _, St0, _, Fa0), C1 = compilation(_, _, T1, S1, _, St1, _, Fa1),
               propres_de(C0, P0), propres_de(C1, P1),
               assertion(T0 == T1), assertion(S0 == S1), assertion(St0 == St1), assertion(Fa0 == Fa1), assertion(P0 == P1) )).
test(statuts_du_tableau) :-
    forall(( ref_ids(Ids), member(Id, Ids), ref(Id, N, L, _, _, _, St), nonvar(St) ),
           (   compilation_avec_regle(N, L, compilation(_, _, _, _, _, S, _, _)), assertion(S == St) )).
test(la_parenthese_alternative_de_la_partie_2_ne_touche_pas_la_partie_1_11B11) :-   % TRI § 3.2 : « ~ » sépare des parties (TM8)
    compilation_sans_regle('11B11', en, C0), compilation_avec_regle('11B11', en, C1),
    nec_de(C0, N0), nec_de(C1, N1), assertion(N0 == N1), notes_de(C1, Ns), assertion(Ns == []).
:- end_tests(cas_de_reference).

ref_ok(Id) :-
    ref(Id, N, L, _, FA, LimA, _),
    compilation_avec_regle(N, L, C), nec_de(C, Ne), notes_de(C, Ns),
    (   Ne == requete(N, FA) -> true
    ;   format(user_error, "~w : Nec obtenue ~q~n          attendue ~q~n", [Id, Ne, requete(N, FA)]), fail ),
    (   limites_ok(LimA, Ns) -> true
    ;   format(user_error, "~w : limites obtenues ~q, attendues ~q~n", [Id, Ns, LimA]), fail ).

% ================================================================================================================================
% TM7 (INV-NEC) : remplacer N0 par N ne change, pour aucun code, ni le statut, ni `ecartes`, ni `exploitabilite`
%   Le noyau en mode exhaustif (codage:coder/5), le K de test (connaissances_essai : chaque mot est son propre type), un petit index construit
%   ici (aucune base), des graphes de test ; la sortie du protocole (sortie_noyau:codes_vers_json/5). Seuls satisfaction.necessaire et la liste
%   `sans_suffisante` (diagnostic) peuvent changer, et seulement par une N moins exigeante ou aucune. Les couples (N0, N) sont ceux de SPEC_F5A
%   § 5 et de TM6 (écrits à la main d'après le tableau), jamais une sortie de la règle.
% ================================================================================================================================

g_graphe(L, Items, G) :-
    exclude(g_marq, Items, Fs), include(g_marq, Items, Ms),
    findall(F, ( member(I, Fs), g_fait(I, F) ), Faits),
    findall(A, ( member(I, Fs), g_id(I, A) ), As),
    findall(Q, ( member(A, As), g_qual(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(A, As), atom_concat(p_, A, P) ), Ps),
    G = [texte("x"), doc(L, inconnu)|Reste], append([Faits, Qs, Ps], Reste),
    assertions:valider(G, Es),
    (   Es == [] -> true ; throw(error(graphe_de_test_invalide(Items, Es), _)) ).
g_marq(neg(_)). g_marq(por(_, _)).
g_id(e(A, _), A). g_id(n(A, _, _), A). g_id(pr(A, _, _), A). g_id(v(A, _), A). g_id(rel(A, _, _, _), A).
g_fait(e(A, T), entite(A, T, P)) :- atom_concat(p_, A, P).
g_fait(n(A, E, N), nom(A, E, N, P)) :- atom_concat(p_, A, P).
g_fait(pr(A, E, W), propriete(A, E, W, P)) :- atom_concat(p_, A, P).
g_fait(v(A, W), evenement(A, W, P)) :- atom_concat(p_, A, P).
g_fait(r(V, R, E), role(V, R, E)).
g_fait(rel(A, E1, W, E2), relation(A, E1, W, E2, P)) :- atom_concat(p_, A, P).
g_fait(nb(E, N), nombre(E, N)).
g_fait(dis(A, B), distinct(A, B)).
g_fait(cor(A, B), coref(A, B)).
g_qual(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
g_qual(A, _, modalite(A, affirme)).
g_qual(A, Ms, portee(A, P)) :- ( memberchk(por(A, P0), Ms) -> P = P0 ; P = represente ).
g_qual(A, _, enonciateur(A, auteur)).

% l'index de TM7 : tm7_entree(Notation, Langue, Type, Suffisante, N0, N, Statut) ; Suffisante, N0, N : formules ou aucune
tm7_entree('11F42122', en, scene, et([type(v(e_1_11),virtue), type(v(e_1_4),throne), nom(v(e_1_1),['MADONNA']), nom(v(e_1_6),['SOLOMON'])]),
           et([type(v(e_1_11),virtue), type(v(e_1_4),throne), nom(v(e_1_1),['MADONNA']), nom(v(e_1_6),['SOLOMON'])]),
           et([type(v(e_1_4),throne), nom(v(e_1_6),['SOLOMON'])]), compilee).                       % § 5 l. 138 (N0 et N du tableau)
tm7_entree('73D631', en, scene, et([type(v(e_1_11),soldier), type(v(e_1_2),centurion), type(v(e_1_5),belief), nom(v(e_1_7),['CHRIST'])]),
           et([type(v(e_1_11),soldier), type(v(e_1_2),centurion), type(v(e_1_5),belief), nom(v(e_1_7),['CHRIST'])]),
           et([type(v(e_1_2),centurion), type(v(e_1_5),belief), nom(v(e_1_7),['CHRIST'])]), partielle).       % l. 140
tm7_entree('94N322', en, scene, et([type(v(e_1_3),'wild boar'), nom(v(e_1_9),['MELEAGER','MELEAGRE'])]),
           et([type(v(e_1_3),'wild boar'), nom(v(e_1_9),['MELEAGER','MELEAGRE'])]),
           type(v(e_1_3),'wild boar'), compilee).                                                   % l. 141
tm7_entree('11D334', en, classe, aucune,                                                           % Q_s absente : sans_suffisante
           ou([et([type(v(e_1_1),adult), type(v(e_1_5),apostle), nom(v(e_1_2),['CHRIST'])]),
               et([type(v(e_1_1),adult), type(v(e_1_7),evangelist), nom(v(e_1_2),['CHRIST'])]),
               et([type(v(e_1_11),'etc.'), type(v(e_1_9),saint)])]),
           ou([et([type(v(e_1_1),adult), type(v(e_1_5),apostle), nom(v(e_1_2),['CHRIST'])]),
               et([type(v(e_1_1),adult), type(v(e_1_7),evangelist), nom(v(e_1_2),['CHRIST'])]),
               type(v(e_1_9),saint)]), non_prise_en_charge).                                      % l. 147 et TM6
tm7_entree('92A', en, classe, aucune,
           ou([nom(v(e_1_6),['JUPITER']), nom(v(e_1_8),['JUNO']), nom(v(e_1_28),['VESTA'])]),
           aucune, non_prise_en_charge).                                                            % ou qui contient ⊤ : aucune (§ 3.4)
tm7_entree('73A52', en, scene, aucune,
           et([type(v(e_1_13),angel), type(v(e_1_2),annunciation), nom(v(e_1_4),['MARY'])]),
           type(v(e_1_2),annunciation), non_prise_en_charge).                                       % l. 146
tm7_entree('73A14', fr, scene, et([type(v(e_1_1),naissance), type(v(e_1_8),présence), nom(v(e_1_10),['MARIE']), nom(v(e_1_3),['JEAN BAPTISTE'])]),
           et([type(v(e_1_1),naissance), type(v(e_1_8),présence), nom(v(e_1_10),['MARIE']), nom(v(e_1_3),['JEAN BAPTISTE'])]),
           et([type(v(e_1_1),naissance), nom(v(e_1_3),['JEAN BAPTISTE'])]), compilee).             % l. 144

% les graphes de test : (langue, nom, items)
tm7_graphe(en, ce22_pas_de_vertus, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                                    e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3), e(e4, virtue), neg(e4)]).
tm7_graphe(en, ce22_vertus, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                             e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3), e(e4, virtue)]).
tm7_graphe(en, ce22_silence, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                              e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3)]).
tm7_graphe(en, centurion_sans_soldat, [e(e1, centurion), e(e2, belief), e(e3, nom_propre), n(n1, e3, 'Christ')]).
tm7_graphe(en, centurion_avec_soldat, [e(e1, centurion), e(e2, belief), e(e3, nom_propre), n(n1, e3, 'Christ'), e(e4, soldier)]).
tm7_graphe(en, centurion_pas_de_soldat, [e(e1, centurion), e(e2, belief), e(e3, nom_propre), n(n1, e3, 'Christ'), e(e4, soldier), neg(e4)]).
tm7_graphe(en, sanglier, [e(e1, 'wild boar'), e(e2, nom_propre), n(n1, e2, 'Meleager')]).
tm7_graphe(en, sanglier_sans_nom, [e(e1, 'wild boar')]).
tm7_graphe(en, christ_adulte_saint, [e(e1, adult), e(e2, nom_propre), n(n1, e2, 'Christ'), e(e3, saint)]).
tm7_graphe(en, christ_adulte, [e(e1, adult), e(e2, nom_propre), n(n1, e2, 'Christ')]).
tm7_graphe(en, jupiter, [e(e1, nom_propre), n(n1, e1, 'Jupiter')]).
tm7_graphe(en, vesta, [e(e1, nom_propre), n(n1, e1, 'Vesta')]).
tm7_graphe(en, annonciation, [e(e1, angel), e(e2, annunciation), e(e3, nom_propre), n(n1, e3, 'Mary')]).
tm7_graphe(en, annonciation_sans_ange, [e(e1, annunciation), e(e3, nom_propre), n(n1, e3, 'Mary')]).
tm7_graphe(en, bruit, [e(e1, dog)]).
tm7_graphe(fr, naissance_complete, [e(e1, naissance), e(e2, nom_propre), n(n1, e2, 'Jean Baptiste'), e(e3, présence), e(e4, nom_propre), n(n2, e4, 'Marie')]).
tm7_graphe(fr, naissance_sans_marie, [e(e1, naissance), e(e2, nom_propre), n(n1, e2, 'Jean Baptiste')]).
tm7_graphe(fr, bruit, [e(e1, chien)]).

tm7_installer(Variante, Langue) :-       % Variante : avant (N0) | apres (N)
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(tm7_entree(N, Langue, Ty, Su, N0, N1, St),
           (   ( Variante == avant -> Ne = N0 ; Ne = N1 ),
               ( Su == aucune -> S = aucune ; S = requete(N, Su) ),
               ( Ne == aucune -> NeR = aucune ; NeR = requete(N, Ne) ),
               assertz(requetes_index:requete_compilee(N, Langue, Ty, S, NeR, St, [], f)) )),
    codage:reindexer.

% les codes en JSON pour une variante et un graphe : sortie(Js, Ecartes, SansSuffisante, Complet)
tm7_sortie(Variante, Langue, Items, Sortie) :-
    tm7_installer(Variante, Langue),
    g_graphe(Langue, Items, G),
    adaptation_04:k04(connaissances_essai, [en, fr], K),
    coder(Langue, G, exhaustif, [k(K), normaliser(non)], R),
    sortie_noyau:kctx_de(K, "normal", KCtx),
    sortie_noyau:codes_vers_json(Langue, reglage(300000, 30000, []), R, KCtx, Sortie).

% un terme sans étiquette de dict (les étiquettes de dict anonymes sont des variables fraîches) : d(Paires triées) récursivement
sans_etiquette(D, d(Ps)) :- is_dict(D), !, dict_pairs(D, _, Ps0), findall(K-V, ( member(K-V0, Ps0), sans_etiquette(V0, V) ), Ps1), msort(Ps1, Ps).
sans_etiquette(L, L1) :- is_list(L), !, maplist(sans_etiquette, L, L1).
sans_etiquette(T, T).

% un code JSON privé de satisfaction.necessaire
sans_necessaire(J, J1) :-
    get_dict(satisfaction, J, S), put_dict(necessaire, S, retire, S1), put_dict(satisfaction, J, S1, J1).
necessaire_de(J, V) :- get_dict(satisfaction, J, S), get_dict(necessaire, S, V).
notation_de(J, N) :- get_dict(notation, J, N0), en_atome(N0, N).
en_atome(X, A) :- ( atom(X) -> A = X ; atom_string(A, X) ).

:- begin_tests(tm7_inv_nec).
test(tm7_statut_ecartes_exploitabilite_inchanges) :-
    forall(( member(Lg, [en, fr]), tm7_graphe(Lg, Nom, Items) ),
           (   tm7_sortie(avant, Lg, Items, sortie(J0, E0, S0, C0)),
               tm7_sortie(apres, Lg, Items, sortie(J1, E1, S1, C1)),
               sans_etiquette(E0, EE0), sans_etiquette(E1, EE1), assertion(EE0 == EE1), assertion(C0 == C1),
               maplist(sans_necessaire, J0, K00), maplist(sans_necessaire, J1, K11),
               sans_etiquette(K00, K0), sans_etiquette(K11, K1),
               % les codes présents sont les mêmes, à statut et exploitabilité égaux (sauf notation devenue sans nécessaire : aucune)
               (   K0 == K1 -> true
               ;   format(user_error, "TM7 : ~w (~w) : les codes (hors satisfaction.necessaire) diffèrent~n  avant ~p~n  après ~p~n", [Nom, Lg, K0, K1]), fail ),
               % sans_suffisante : une notation ne peut disparaître que si sa nécessaire est devenue aucune ; une notation ne peut apparaître que
               % si N a changé pour elle (N moins exigeante)
               maplist(en_atome, S0, A0), maplist(en_atome, S1, A1),
               forall(( member(N, A0), \+ memberchk(N, A1) ), assertion(tm7_devenue_aucune(N, Lg))),
               forall(( member(N, A1), \+ memberchk(N, A0) ), assertion(tm7_modifiee(N, Lg))) )).
test(tm7_necessaire_vraie_reste_vraie_ou_devient_sans_objet) :-    % N0 ⊑ N : si N0 est établie, N l'est (ou n'existe plus : null)
    forall(( member(Lg, [en, fr]), tm7_graphe(Lg, Nom, Items) ),
           (   tm7_sortie(avant, Lg, Items, sortie(J0, _, _, _)), tm7_sortie(apres, Lg, Items, sortie(J1, _, _, _)),
               forall(( member(A, J0), necessaire_de(A, true), notation_de(A, N), member(B, J1), notation_de(B, N) ),
                      (   necessaire_de(B, V), memberchk(V, [true, null]) -> true
                      ;   format(user_error, "TM7 : ~w : ~w : N0 établie, N ~w~n", [Nom, N, V]), fail )) )).
test(tm7_ce22_pas_de_vertus_n_est_plus_ecartee) :-                % le contre-exemple CE22 : la nécessaire exigeait des vertus que le libellé ne donne que sous « sometimes »
    tm7_sortie(avant, en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                           e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3), e(e4, virtue), neg(e4)], sortie(J0, _, _, _)),
    tm7_sortie(apres, en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                           e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3), e(e4, virtue), neg(e4)], sortie(J1, _, _, _)),
    forall(( member(A, J0), notation_de(A, '11F42122'), member(B, J1), notation_de(B, '11F42122') ),
           (   necessaire_de(A, V0), necessaire_de(B, V1), assertion(V0 == false), assertion(V1 == true) )).
:- end_tests(tm7_inv_nec).

tm7_devenue_aucune(N, Lg) :- tm7_entree(N, Lg, _, _, _, aucune, _).
tm7_modifiee(N, Lg) :- tm7_entree(N, Lg, _, _, N0, N1, _), N0 \== N1.


% ================================================================================================================================
% AVENANT_P1 D2 : le palier est une valeur validée, et il entre dans la péremption de l'index
%   OEDIPAMAAS_NECESSAIRE_PALIERS : absente = [p1] ; vide = [] (règle désactivée) ; « p1 » ; toute autre valeur : domain_error(necessaire_paliers, V)
%   (empreinte_code:paliers_de_l_environnement/1), imprimée au chargement de necessaire_separee.pl et relevée à chaque appel de paliers_actifs/1.
%   Un index produit avec un autre palier que celui du code chargé est perime(parametre(paliers(Attendus))) ; un paramètre absent vaut [p1].
%   Les produits sont ici de petits produits fabriqués avec ecrire_empreinte_produit/6 (indépendants de la fraîcheur de la base).
% ================================================================================================================================

nom_env_paliers('OEDIPAMAAS_NECESSAIRE_PALIERS').
avec_env_paliers(Val, But) :-
    nom_env_paliers(Nom),
    (   getenv(Nom, Old) -> true ; Old = '$absent' ),
    setup_call_cleanup(( Val == '$absent' -> unsetenv(Nom) ; setenv(Nom, Val) ),
                       once(But),
                       ( Old == '$absent' -> unsetenv(Nom) ; setenv(Nom, Old) )).
avec_palier_courant(Ps, But) :-
    current_prolog_flag(necessaire_paliers, Old),
    setup_call_cleanup(set_prolog_flag(necessaire_paliers, Ps), once(But), set_prolog_flag(necessaire_paliers, Old)).

% un sous-processus swipl qui charge necessaire_separee.pl avec la valeur d'environnement donnée et exécute Goal ; sortie standard et d'erreur
sous_swipl(Val, Goal, Out, Err) :-
    module_property(necessaire_separee, file(F)),
    format(atom(G), "use_module('~w', []), ~w", [F, Goal]),
    avec_env_paliers(Val,
        (   process_create(path(swipl), ['-q', '-g', G, '-t', halt], [stdin(null), stdout(pipe(O)), stderr(pipe(E))]),
            read_string(O, _, Out), read_string(E, _, Err), close(O), close(E) )).

% un produit « requetes_index » fabriqué : Base, Racine, avec les paramètres donnés
mini_produit(Params, Dir, Base, Racine) :-
    tmp_file(f5a_mini, Dir), make_directory(Dir),
    directory_file_path(Dir, base, Base), make_directory(Base),
    directory_file_path(Dir, racine, Racine), make_directory(Racine),
    directory_file_path(Racine, 'a.pl', A), setup_call_cleanup(open(A, write, S), format(S, "a.~n", []), close(S)),
    directory_file_path(Base, 'requetes_index.pl', R), setup_call_cleanup(open(R, write, S2), format(S2, "requete_compilee(x).~n", []), close(S2)),
    empreinte_code:sha256_fichier(A, Sha),
    empreinte_code:ecrire_empreinte_produit(Base, requetes_index, Racine, ['a.pl'-Sha], [], Params).
verdict_mini(Params, PaliersCode, Verdict) :-
    mini_produit(Params, Dir, Base, Racine),
    setup_call_cleanup(true,
                       avec_palier_courant(PaliersCode, empreinte_code:controler_produit(Base, Racine, requetes_index, Verdict)),
                       delete_directory_and_contents(Dir)).

:- begin_tests(avenant_d2_paliers).
test(valeurs_admises_absente_p1_vide) :-
    avec_env_paliers('$absent', ( empreinte_code:paliers_de_l_environnement(P0), assertion(P0 == [p1]) )),
    avec_env_paliers(p1, ( empreinte_code:paliers_de_l_environnement(P1), assertion(P1 == [p1]) )),
    avec_env_paliers('', ( empreinte_code:paliers_de_l_environnement(P2), assertion(P2 == []) )).
test(valeur_inconnue_est_une_erreur_domain_error_jamais_une_regle_coupee_en_silence) :-
    forall(member(V, ['P1', p2, 'p1;p2', xyz]),
           (   avec_env_paliers(V, catch(( empreinte_code:paliers_de_l_environnement(P), Rep = ok(P) ), error(E, _), Rep = err(E))),
               (   Rep = err(domain_error(necessaire_paliers, V1)), format(atom(A1), "~w", [V1]), A1 == V -> true
               ;   format(user_error, "valeur ~q : réponse ~q (attendue : domain_error(necessaire_paliers, ~q))~n", [V, Rep, V]), fail ) )).
test(paliers_actifs_leve_l_erreur_a_chaque_appel_et_le_chargement_l_imprime, [condition(en_ligne_swipl)]) :-
    G = "forall(between(1, 2, _), catch(( necessaire_separee:paliers_actifs(P), format(\"ok(~q)~n\", [P]) ), error(E, _), format(\"err(~q)~n\", [E])))",
    sous_swipl(xyz, G, Out, Err),
    split_string(Out, "\n", " ", Ls0), exclude(==(""), Ls0, Ls),
    assertion(Ls == ["err(domain_error(necessaire_paliers,xyz))", "err(domain_error(necessaire_paliers,xyz))"]),
    assertion(sub_string(Err, _, _, _, "necessaire_paliers")).
test(paliers_actifs_valeur_vide_et_absente, [condition(en_ligne_swipl)]) :-
    G = "necessaire_separee:paliers_actifs(P), format(\"~q~n\", [P])",
    sous_swipl('', G, O1, _), assertion(string_concat("[]", _, O1)),
    sous_swipl('$absent', G, O2, _), assertion(string_concat("[p1]", _, O2)).
% la péremption : les quatre combinaisons de l'avenant et leur raison en texte
test(index_compile_avec_la_valeur_vide_controle_avec_le_defaut_est_perime) :-
    verdict_mini([paliers([])], [p1], V), assertion(V == perime(parametre(paliers([p1])))).
test(index_compile_avec_la_valeur_vide_controle_avec_la_valeur_vide_est_accepte) :-
    verdict_mini([paliers([])], [], V), assertion(V == ok).
test(index_par_defaut_sans_parametre_controle_avec_la_valeur_vide_est_perime) :-
    verdict_mini([], [], V), assertion(V == perime(parametre(paliers([])))).
test(index_par_defaut_sans_parametre_controle_avec_le_defaut_est_accepte_parametre_absent_vaut_p1) :-
    verdict_mini([], [p1], V), assertion(V == ok).
test(la_raison_en_texte_dit_un_autre_reglage) :-
    empreinte_code:texte_du_refus('/base', [requetes_index-parametre(paliers([p1]))], T),
    assertion(sub_string(T, _, _, _, "produit avec un autre réglage que celui du code chargé")).
:- end_tests(avenant_d2_paliers).
en_ligne_swipl :- catch(( process_create(path(swipl), ['--version'], [stdout(null), stderr(null)]) ), _, fail).

% ================================================================================================================================
% AVENANT_P1 D4 : le garde d'affaiblissement N0 ⇒ N est dans le code (necessaire_separee:garde/2, non exporté)
%   contrôle propositionnel sur la DNF de N0 ; atomes type/nom/genre/evenement ; aucune est toujours impliquée ; refus : formule non propositionnelle
%   ou DNF de N0 de plus de 4096 clauses ; l'échec ou le refus gardent N0 et ajoutent limite_necessaire(garde_echoue) ; N0 mal formée : nec_mal_formee.
% ================================================================================================================================
ga(A) :- A = type(v(e_1_1), a).
gb(B) :- B = type(v(e_1_2), b).
gc(C) :- C = type(v(e_1_3), c).
garde_ok(N0, N) :- catch(necessaire_separee:garde(N0, N), _, fail).
paires(K, Ps) :- findall(ou([type(v(Va), Ta), type(v(Vb), Tb)]),
                         ( between(1, K, I), J is 2 * I, J1 is J + 1, format(atom(Va), "e_1_~d", [J]), format(atom(Vb), "e_1_~d", [J1]),
                           format(atom(Ta), "a~d", [I]), format(atom(Tb), "b~d", [I]) ), Ps).

:- begin_tests(avenant_d4_garde).
test(garde_existe) :- assertion(current_predicate(necessaire_separee:garde/2)).
test(et_A_B_implique_A) :- ga(A), gb(B), assertion(garde_ok(et([A, B]), A)).
test(et_A_B_implique_ou_A_C) :- ga(A), gb(B), gc(C), assertion(garde_ok(et([A, B]), ou([A, C]))).
test(a_implique_aucune) :- ga(A), assertion(garde_ok(A, aucune)).
test(negatif_A_n_implique_pas_et_A_B) :- ga(A), gb(B), assertion(\+ garde_ok(A, et([A, B]))).
test(negatif_ou_A_B_n_implique_pas_A) :- ga(A), gb(B), assertion(\+ garde_ok(ou([A, B]), A)).
test(ou_A_B_implique_ou_A_B_C) :- ga(A), gb(B), gc(C), assertion(garde_ok(ou([A, B]), ou([A, B, C]))).
test(ou_de_et_implique_ou_A_C) :- ga(A), gb(B), gc(C), assertion(garde_ok(ou([et([A, B]), C]), ou([A, C]))).
% « Précisions finales » 4 : un et/ou unaire est bien formé pour le garde (46A21 en : N0 = ou([type])) ; et([]) et ou([]) restent refusés
test(precisions_4_ou_unaire_accepte) :- ga(A), assertion(garde_ok(ou([A]), A)), assertion(garde_ok(ou([A]), ou([A]))).
test(precisions_4_et_unaire_accepte) :- ga(A), gb(B), assertion(garde_ok(et([A]), A)), assertion(garde_ok(et([A, B]), et([A]))).
test(precisions_4_et_vide_refuse) :- ga(A), assertion(\+ garde_ok(et([]), aucune)), assertion(\+ garde_ok(et([]), A)).
test(precisions_4_ou_vide_refuse) :- ga(A), assertion(\+ garde_ok(ou([]), aucune)), assertion(\+ garde_ok(ou([]), A)).
test(negation_est_refusee_meme_vers_aucune) :-             % « garde(et([not(A)]), aucune) est refusée (négation) »
    ga(A), assertion(\+ garde_ok(et([not(A)]), aucune)).
test(atome_d_un_autre_genre_est_refuse) :-                 % propriete/2 n'est pas dans la liste type, nom, genre, evenement
    gb(B), assertion(\+ garde_ok(et([propriete(v(e_1_1), red), B]), B)).
test(les_quatre_genres_d_atomes_sont_acceptes) :-
    As = [type(v(e_1_1), a), nom(v(e_1_2), ['X']), genre(w), evenement(v(e_1_3), run)],
    forall(member(X, As), assertion(garde_ok(et([X, type(v(e_1_9), z)]), X))).
test(cas_limite_dnf_de_4096_clauses_acceptee) :-
    paires(12, Ps), Ps = [P1|_], assertion(garde_ok(et(Ps), P1)).
test(cas_limite_dnf_de_plus_de_4096_clauses_refusee) :-
    paires(13, Ps), Ps = [P1|_], assertion(\+ garde_ok(et(Ps), P1)).
:- end_tests(avenant_d4_garde).

% le garde dans affiner_compilation/2 : Q_n gardée, note garde_echoue, message sur la sortie d'erreur ; N0 mal formée signalée, ligne inchangée
capturer_erreur(But, Texte) :-
    tmp_file(f5a_err, F), stream_property(Old, alias(user_error)),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       setup_call_cleanup(set_stream(S, alias(user_error)), once(But), set_stream(Old, alias(user_error))),
                       close(S)),
    read_file_to_string(F, Texte, []), delete_file(F).
:- begin_tests(avenant_d4_compilation, [condition(base_disponible), setup(charger_la_base)]).
test(n0_non_propositionnelle_est_gardee_avec_la_note_garde_echoue_et_un_message) :-
    compilation_sans_regle('11F42122', en, C0), C0 = compilation(N, L, Ty, Su, requete(Id, F0), St, Rs0, Fa),
    F0 = et(Cs), C1 = compilation(N, L, Ty, Su, requete(Id, et([propriete(v(e_1_11), red)|Cs])), St, Rs0, Fa),
    capturer_erreur(necessaire_separee:affiner_compilation(C1, C2), Err),
    C2 = compilation(N2, L2, Ty2, Su2, Ne2, St2, Rs2, Fa2),
    assertion(Ne2 == requete(Id, et([propriete(v(e_1_11), red)|Cs]))),                    % N0 gardée
    assertion(memberchk(limite_necessaire(garde_echoue), Rs2)),
    exclude(est_note, Rs2, P2), assertion(P2 == Rs0),
    assertion(\+ ( member(limite_necessaire(R), Rs2), R \== garde_echoue )),             % la seule note d'une ligne dont Q_n n'a pas changé
    assertion(( N2 == N, L2 == L, Ty2 == Ty, Su2 == Su, St2 == St, Fa2 == Fa )),
    assertion(sub_string(Err, _, _, _, "garde")).
test(n0_mal_formee_est_signalee_et_la_ligne_reste_telle_quelle) :-
    compilation_sans_regle('11F42122', en, C0), C0 = compilation(N, L, Ty, Su, requete(Id, _), St, Rs0, Fa),
    C1 = compilation(N, L, Ty, Su, requete(Id, et([])), St, Rs0, Fa),
    capturer_erreur(necessaire_separee:affiner_compilation(C1, C2), Err),
    assertion(C2 == C1), assertion(sub_string(Err, _, _, _, "nec_mal_formee")).
test(n0_ou_vide_est_signalee_et_la_ligne_reste_telle_quelle) :-
    compilation_sans_regle('11F42122', en, C0), C0 = compilation(N, L, Ty, Su, requete(Id, _), St, Rs0, Fa),
    C1 = compilation(N, L, Ty, Su, requete(Id, ou([])), St, Rs0, Fa),
    capturer_erreur(necessaire_separee:affiner_compilation(C1, C2), Err),
    assertion(C2 == C1), assertion(sub_string(Err, _, _, _, "nec_mal_formee")).
test(precisions_4_46A21_en_ou_unaire_compilation_inchangee_sans_anomalie) :-
    compilation_sans_regle('46A21', en, C0),
    C0 = compilation(_, _, _, _, requete(_, F0), _, _, _), assertion(F0 = ou([_])),
    capturer_erreur(necessaire_separee:affiner_compilation(C0, C1), Err),
    assertion(C1 == C0), assertion(Err == "").
test(negatif_une_ligne_ordinaire_n_a_ni_message_ni_garde_echoue) :-
    compilation_sans_regle('11F42122', en, C0),
    capturer_erreur(necessaire_separee:affiner_compilation(C0, C1), Err),
    C1 = compilation(_, _, _, _, _, _, Rs, _),
    assertion(\+ memberchk(limite_necessaire(garde_echoue), Rs)), assertion(Err == "").
test(les_notes_declarees_comprennent_les_trois_nouvelles) :-
    forall(member(R, [alternative_de_liste, rattachement_incertain, garde_echoue]), assertion(analyse_corrigee:note(limite_necessaire(R)))).
:- end_tests(avenant_d4_compilation).

% ================================================================================================================================
% Le générateur : des lectures aléatoires, des propriétés qui valent quelles que soient les valeurs exactes de la spécification
%   graine fixée : 20261215 ; graine variable : OEDIPAMAAS_GRAINE (entier), sinon tirée de l'horloge ; toujours écrite sur la sortie d'erreur.
%   Nombre de lectures : OEDIPAMAAS_LECTURES (défaut 400).
% Propriétés (§ 3.5, § 7) : N0 ⊑ N ; aucun atome nouveau ; N bien formée (pas de et/ou dégénéré) ; idempotence ; un atome de variable
% externe n'est jamais retiré (§ 1) ; necessaire_vide ⟺ N = aucune ; TM8 (une proposition ajoutée en fin ne change pas les autres) ;
% TM2 (N(L) ⊑ N(L'), égalité si la dernière proposition n'a pas de marqueur de fréquence) ; sans marqueur : N = N0 (TM5).
% ================================================================================================================================

voc(en, noms, [king, queen, lion, lamb, throne, crown, book, sword, tree, angel, saint, dog, cat]).
voc(en, dets, [the, a]).
voc(en, preps, [on, near, with, by]).
voc(en, verbes, [holds, wears]).
voc(en, marqueurs, [sometimes, usually, often, generally, occasionally]).
voc(en, ou, [or]).
voc(en, sans, [without]).
voc(en, non, [not]).
voc(en, alts, ['or more', 'or fruits', 'or Mary alone', 'or others']).
voc(fr, noms, [roi, reine, lion, agneau, trône, couronne, livre, épée, arbre, ange, saint, chien, chat]).
voc(fr, dets, [le, un]).
voc(fr, preps, [sur, près, avec, par]).
voc(fr, verbes, [tient, porte]).
voc(fr, marqueurs, [parfois, souvent, généralement, habituellement]).
voc(fr, ou, [ou]).
voc(fr, sans, [sans]).
voc(fr, non, [non]).
voc(fr, alts, ['ou plusieurs', 'ou fruits', 'ou Marie seule', 'ou autres']).

choisir(Lg, Cle, X) :- voc(Lg, Cle, Xs), random_member(X, Xs).

% un segment : liste de jetons (Forme-Upos) ; Sans/Marq : pour le générateur sans marqueur
segment(Lg, Marqueurs, Seg) :-
    (   Marqueurs == oui
    ->  random_member(Type, [np, np, prep_np, prep_np, verbe_np, virgule, virgule, pvirgule, marq, marq, ou_np, avec_ou_sans, ou_non])
    ;   random_member(Type, [np, np, prep_np, prep_np, verbe_np, virgule, pvirgule])
    ),
    segment_de(Type, Lg, Seg).
segment_de(np, Lg, Seg) :- gn(Lg, Seg).
segment_de(prep_np, Lg, [P-adp|Ns]) :- choisir(Lg, preps, P), gn(Lg, Ns).
segment_de(verbe_np, Lg, [V-verb|Ns]) :- choisir(Lg, verbes, V), gn(Lg, Ns).
segment_de(virgule, _, [',']).
segment_de(pvirgule, _, [';']).
segment_de(marq, Lg, [M-adv]) :- choisir(Lg, marqueurs, M).
segment_de(ou_np, Lg, [O-cconj|Ns]) :- choisir(Lg, ou, O), gn(Lg, Ns).
segment_de(avec_ou_sans, Lg, [P-adp, O-cconj, S-adp|Ns]) :- ( Lg == en -> P = with ; P = avec ), choisir(Lg, ou, O), choisir(Lg, sans, S), gn(Lg, Ns).
segment_de(ou_non, Lg, [O-cconj, N-adv]) :- choisir(Lg, ou, O), choisir(Lg, non, N).
gn(Lg, Seg) :- choisir(Lg, noms, N), (   random(X), X < 0.7 -> choisir(Lg, dets, D), Seg = [D-det, N-noun] ; Seg = [N-noun] ).

% une lecture : jetons, alternatives (liste de apres(I, C)), N0 (liste d'atomes)
lecture_aleatoire(Lg, Marqueurs, Toks, Alts, Atomes) :-
    random_between(2, 7, K),
    findall(S, ( between(1, K, _), segment(Lg, Marqueurs, S) ), Ss), append(Ss, Toks),
    findall(I-L, ( nth1(I, Toks, L0-noun), L = L0 ), Ns),
    Ns \== [],
    findall(A, ( member(I-L, Ns), t(I, L, A) ), Atomes),
    (   Marqueurs == oui, random(Y), Y < 0.25
    ->  random_member(I-_, Ns), choisir(Lg, alts, C), Alts = [apres(I, C)]
    ;   Alts = []
    ).
n0_de([A], A) :- !.
n0_de(As, et(As)).

bien_formee_forme(aucune) :- !.
bien_formee_forme(et(Fs)) :- !, Fs = [_, _|_], forall(member(F, Fs), bien_formee_forme(F)).
bien_formee_forme(ou(Fs)) :- !, Fs = [_, _|_], forall(member(F, Fs), bien_formee_forme(F)).
bien_formee_forme(_).

% marqueurs de fréquence présents dans la dernière proposition
dernier_pi(Toks, Pi) :- ( append(_, [';'|Reste], Toks), \+ memberchk(';', Reste) -> Pi = Reste ; Pi = Toks ).
a_marqueur_f(Lg, Pi) :- voc(Lg, marqueurs, Ms), member(M-_, Pi), memberchk(M, Ms), !.

% la propriété : un échec est écrit avec la lecture
verifier_lecture(Lg, Marqueurs) :-
    (   catch(verifier_lecture_(Lg, Marqueurs), E, ( echec(exception, Lg, [], [], E, E), true ))
    ->  true
    ;   echec(calcul_echoue, Lg, [], [], Marqueurs, Marqueurs)
    ).
verifier_lecture_(Lg, Marqueurs) :-
    repeat, lecture_aleatoire(Lg, Marqueurs, Toks, Alts, Atomes), !,
    n0_de(Atomes, N0),
    affiner(Lg, Toks, Alts, N0, N, Lims),
    (   Marqueurs == non, \+ N == N0 -> echec(sans_marqueur_n_egale_n0, Lg, Toks, Alts, N0, N)
    ;   true ),
    (   implique(N0, N) -> true ; echec(n0_n_implique_pas_n, Lg, Toks, Alts, N0, N) ),
    atomes_de(N, As), atomes_de(N0, As0),
    (   ord_subset(As, As0) -> true ; echec(atome_nouveau, Lg, Toks, Alts, N0, N) ),
    (   bien_formee_forme(N) -> true ; echec(forme_degeneree, Lg, Toks, Alts, N0, N) ),
    (   N == aucune, memberchk(necessaire_vide, Lims) -> true
    ;   N \== aucune, \+ memberchk(necessaire_vide, Lims) -> true
    ;   echec(necessaire_vide_ssi_aucune, Lg, Toks, Alts, N0, N-Lims) ),
    (   N == aucune -> true
    ;   lecture(Toks, Ph), alts_de(Ph, Alts, As1),
        necessaire_separee:affiner_formule(Lg, Ph, As1, N, N2, _),
        (   N2 == N -> true ; echec(idempotence, Lg, Toks, Alts, N, N2) ) ),
    % un atome de variable externe n'est jamais retiré, l'ordre et le reste ne dépendent pas de lui
    Ext1 = type(v(z), dog), Ext2 = nom(v(a1_e_1_1), ['X']),
    N0e = et([Ext1, Ext2|Atomes]),
    affiner(Lg, Toks, Alts, N0e, Ne, _),
    atomes_de(Ne, Ae),
    (   memberchk(Ext1, Ae), memberchk(Ext2, Ae) -> true ; echec(externe_retire, Lg, Toks, Alts, N0e, Ne) ),
    sans_atomes(Ne, [Ext1, Ext2], Ne1),
    (   Ne1 == N -> true ; echec(externe_change_le_reste, Lg, Toks, Alts, N0e, Ne1-N) ),
    % TM8 : une proposition ajoutée en fin, avec son marqueur, ne change pas N (ni les limites)
    nouveau_n(Atomes, Toks, T1),
    append(Toks, [';', M-adv, a-det, dog-noun], Toks1), voc(Lg, marqueurs, [M|_]),
    atomes_plus(Atomes, T1, Atomes1),
    n0_de(Atomes1, N01), affiner(Lg, Toks1, Alts, N01, N1, Lims1),
    (   N1 == N, limites_ok(Lims, Lims1) -> true ; echec(tm8_proposition_ajoutee, Lg, Toks1, Alts, N01, N1-Lims1-(N-Lims)) ),
    % TM2 : « , sometimes with a dog » en queue
    ( Lg == en -> Q = [',', sometimes-adv, with-adp, a-det, dog-noun] ; Q = [',', parfois-adv, avec-adp, un-det, chien-noun] ),
    append(Toks, Q, Toks2), length(Toks, Lt), Id is Lt + 5, ( Lg == en -> Dg = dog ; Dg = chien ),
    t(Id, Dg, Dog),
    append(Atomes, [Dog], Atomes2), n0_de(Atomes2, N02), affiner(Lg, Toks2, Alts, N02, N2b, _),
    (   implique(N, N2b) -> true ; echec(tm2_plus_forte, Lg, Toks2, Alts, N02, N2b-N) ),
    dernier_pi(Toks, Pi),
    (   a_marqueur_f(Lg, Pi) -> true
    ;   N2b == N -> true
    ;   echec(tm2_egalite, Lg, Toks2, Alts, N02, N2b-N) ).

nouveau_n(_, Toks, I) :- length(Toks, L), I is L + 4.            % le mot « dog » ajouté par TM8 : [';', M, a, dog]
atomes_plus(Atomes, I, Atomes1) :- t(I, dog, A), append(Atomes, [A], Atomes1).

:- dynamic echec_note/1.
echec(Prop, Lg, Toks, Alts, N0, N) :-
    assertz(echec_note(f(Prop, Lg, Toks, Alts, N0, N))).

sonder(Graine, Nb) :-
    retractall(echec_note(_)),
    set_random(seed(Graine)),
    format(user_error, "test_necessaire_separee : générateur, graine ~d, ~d lectures~n", [Graine, Nb]),
    forall(between(1, Nb, I),
           (   ( 0 =:= I mod 3 -> Lg = fr ; Lg = en ), ( 0 =:= I mod 4 -> Marq = non ; Marq = oui ),
               verifier_lecture(Lg, Marq) )),
    findall(F, echec_note(F), Fs),
    (   Fs == [] -> true
    ;   length(Fs, K), format(user_error, "~d propriété(s) violée(s) ; les premières :~n", [K]),
        forall(( nth1(J, Fs, F), J =< 6 ), format(user_error, "  ~q~n", [F])),
        fail ).

nb_lectures(N) :- ( getenv('OEDIPAMAAS_LECTURES', A), atom_number(A, N0), integer(N0) -> N = N0 ; N = 400 ).
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G0), integer(G0) -> G = G0
    ;   get_time(T), G is truncate(T * 1000) mod 1000000 ).

:- begin_tests(generateur).
test(proprietes_graine_fixee_20261215) :- nb_lectures(Nb), sonder(20261215, Nb).
test(proprietes_graine_variable_OEDIPAMAAS_GRAINE) :- graine_variable(G), nb_lectures(Nb), sonder(G, Nb).
:- end_tests(generateur).

% ================================================================================================================================
% L'index entier (81 394 lignes) : § 0, § 3.5, § 6.5
%   OEDIPAMAAS_INDEX_AVANT_F5A : un requetes_index.pl compilé SANS la règle (palier vidé), de la même base que OEDIPAMAAS_BASE (dont le
%   requetes_index.pl est l'index « après »). Une seule passe (sondage_index/0, mémorisée) range les violations par propriété ; chaque
%   test en lit une. Les régions de fréquence (F) et d'alternative parenthésée (A-par) sont recalculées ICI d'après § 2 et § 3.2-3.3, sur les
%   lignes que cette recomputation sait décider (une seule marque, pas d'ambiguïté de précédence, termes d'un seul mot) ; l'attendu est
%   alors le résultat du simplifieur de § 3.4 écrit dans ce fichier. Les lignes que le test ne sait pas décider sont comptées, pas jugées.
% ================================================================================================================================

empreinte_params(Base, Ps) :-
    empreinte_code:fichier_empreinte_produit(Base, requetes_index, F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)),
    T = code_produit(_, _, _, _, _, _, Ps).

lignes_de_l_index(Fichier, N, L, Ls) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lignes_de(S, N, L, Ls), close(S)).
lignes_de(S, N, L, Ls) :-
    read_term(S, X, []),
    (   X == end_of_file -> Ls = []
    ;   X = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> Ls = [l(Ty, Su, Ne, St, Rs, Fa)|Ls1], lignes_de(S, N, L, Ls1)
    ;   lignes_de(S, N, L, Ls) ).

index_avant_f5a(P) :- getenv('OEDIPAMAAS_INDEX_AVANT_F5A', P0), P0 \== '', P = P0.
index_apres(P) :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', P).
sondage_disponible :- base_disponible, index_avant_f5a(P), exists_file(P), index_apres(Q), exists_file(Q).

% plunit saute un groupe dont la condition est fausse SANS le dire : on le dit ici, à la fin du chargement (jamais de saut silencieux)
:- initialization(avertir_des_groupes_sautes).
avertir_des_groupes_sautes :-
    (   base_disponible -> true
    ;   format(user_error, "test_necessaire_separee : ATTENTION : OEDIPAMAAS_BASE absente ou incomplète : les groupes tm1_suffisante, cas_de_reference, avenant_d4_compilation, index_entier sont SAUTÉS~n", []) ),
    (   sondage_disponible -> true
    ;   format(user_error, "test_necessaire_separee : ATTENTION : OEDIPAMAAS_INDEX_AVANT_F5A (requetes_index.pl produit sans la règle) absente : le groupe index_entier est SAUTÉ~n", []) ).

:- dynamic sondage_fait/0, compte/2, viol/4, occ/2.

source_courante(S) :- ( nb_current(source_sondage, S0) -> S = S0 ; S = index ).
sous_source(S, But) :- nb_setval(source_sondage, S), ( catch(But, E, ( nb_setval(source_sondage, index), throw(E) )) -> true ; true ), nb_setval(source_sondage, index).
marquer(Cle, Cle1) :- ( source_courante(moteur), Cle \= lignes, Cle \= modifiees -> Cle1 = moteur(Cle) ; Cle1 = Cle ).
compter(Cle0) :- marquer(Cle0, Cle), ( retract(compte(Cle, K)) -> K1 is K + 1 ; K1 = 1 ), assertz(compte(Cle, K1)).
nb(Cle, K) :- ( compte(Cle, K0) -> K = K0 ; K = 0 ).
violer(Prop0, N, L, Detail) :-
    marquer(Prop0, Prop), compter(viol(Prop0)), ( viol_de(Prop, K), K >= 8 -> true ; assertz(viol(Prop, N, L, Detail)) ).
viol_de(Prop, K) :- aggregate_all(count, viol(Prop, _, _, _), K).
aucune_viol(Prop) :-
    (   nb(viol(Prop), 0) -> true
    ;   nb(viol(Prop), K), format(user_error, "~w : ~d ligne(s) en violation ; les premières :~n", [Prop, K]),
        forall(viol(Prop, N, L, D), format(user_error, "  ~w ~w : ~q~n", [N, L, D])), fail ).

lire_index(Fichier, T) :-
    rb_new(T0),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, T0, T), close(S)).
lire_termes(S, T0, T) :-
    read_term(S, X, []),
    (   X == end_of_file -> T = T0
    ;   X = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)          % des clés peuvent se répéter dans l'index : une liste de lignes par clé
    ->  V = l(Ty, Su, Ne, St, Rs, Fa),
        (   rb_lookup(N-L, Vs, T0) -> append(Vs, [V], Vs1), rb_update(T0, N-L, Vs1, T1) ; rb_insert(T0, N-L, [V], T1) ),
        lire_termes(S, T1, T)
    ;   lire_termes(S, T0, T) ).

sondage_index :-
    (   sondage_fait -> true
    ;   retractall(compte(_, _)), retractall(viol(_, _, _, _)), retractall(occ(_, _)), nb_setval(source_sondage, index),
        index_avant_f5a(Pav), index_apres(Pap),
        lire_index(Pav, Avant),
        setup_call_cleanup(open(Pap, read, S, [encoding(utf8)]), parcourir(S, Avant), close(S)),
        rb_visit(Avant, Paires), aggregate_all(sum(K), ( member(_-Vs, Paires), length(Vs, K) ), NAvant), nb(lignes, NApres),
        (   NAvant =:= NApres -> true ; violer(clefs_differentes, avant, NAvant, apres(NApres)) ),
        assertz(sondage_fait),
        findall(C-K, ( compte(C, K), C \= viol(_) ), Cs0), msort(Cs0, Cs), format(user_error, "test_necessaire_separee : sondage de l'index : ~q~n", [Cs]),
        (   getenv('OEDIPAMAAS_SONDAGE_SORTIE', Fich)       % les comptes, pour le rapport (jamais un critère)
        ->  setup_call_cleanup(open(Fich, write, Out, [encoding(utf8)]), forall(member(C-K, Cs), format(Out, "~q ~d~n", [C, K])), close(Out))
        ;   true )
    ).
parcourir(S, Avant) :-
    read_term(S, X, []),
    (   X == end_of_file -> true
    ;   X = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)
    ->  compter(lignes),
        (   rb_lookup(N-L, Avs, Avant), ( retract(occ(N-L, I0)) -> I is I0 + 1 ; I = 0 ), assertz(occ(N-L, I)), nth0(I, Avs, Av)
        ->  catch(controle(N, L, Av, l(Ty, Su, Ne, St, Rs, Fa)), E, violer(exception, N, L, E))
        ;   violer(clefs_differentes, N, L, absente_de_l_index_avant) ),
        parcourir(S, Avant)
    ;   parcourir(S, Avant) ).

notes_valides([]).
notes_valides([limite_necessaire(R)|Ns]) :- limite_valide(R), notes_valides(Ns).
limite_valide(portee_modale_incertaine(M)) :- atom(M).
limite_valide(alternative_de_portee_incertaine).
limite_valide(modalite_et_negation(M)) :- atom(M).
limite_valide(provenance_incertaine).
limite_valide(liste_ouverte(etc)).
limite_valide(necessaire_vide).
% AVENANT_P1 § 4 amendé : alternative_de_liste (D5), rattachement_incertain ((b)), garde_echoue (D4)
limite_valide(alternative_de_liste).
limite_valide(rattachement_incertain).
limite_valide(garde_echoue).
% (modal_de_capacite_ou_possibilite(_) est du palier P2 : une note de ce nom, à P1, est une violation)

formule_nec(aucune, aucune) :- !.
formule_nec(requete(_, F), F).

controle(N, L, l(Ty, Su, Ne0, St, Rs0, Fa), l(Ty1, Su1, Ne1, St1, Rs1, Fa1)) :-
    % § 3.5 : Q_s, statut, type, famille égaux
    (   Ty == Ty1, Su == Su1, St == St1, Fa == Fa1 -> true ; violer(qs_statut_type_famille, N, L, (Ty-St)/(Ty1-St1)) ),
    exclude(est_note, Rs1, Propres1), partition(est_note, Rs1, Notes, _),
    (   Propres1 == Rs0 -> true ; violer(raisons_propres, N, L, Rs0/Rs1) ),
    (   notes_valides(Notes) -> true ; violer(note_hors_liste, N, L, Notes) ),
    findall(R, member(limite_necessaire(R), Notes), Lims),
    % AVENANT D4 : 0 échec de garde sur l'index ; garde_echoue est la seule note d'une ligne dont Q_n n'a pas changé (limite effective, § 4)
    (   memberchk(garde_echoue, Lims) -> violer(garde_echoue_dans_l_index, N, L, Lims) ; true ),
    (   Ne1 == Ne0, Lims \== [], Lims \== [garde_echoue] -> violer(note_sans_changement_de_q_n, N, L, Lims) ; true ),
    (   Ne1 == Ne0
    ->  true
    ;   memberchk(Ty, [scene, classe, gabarit, genre]), Ne0 = requete(_, _) -> true
    ;   violer(ligne_non_visee_modifiee, N, L, Ty/Ne0/Ne1) ),
    (   Ne1 == Ne0 -> true ; compter(modifiees) ),
    (   Ne1 == Ne0 -> true
    ;   formule_nec(Ne0, F0), formule_nec(Ne1, F1), controle_modifiee(N, L, F0, F1, Lims) ),
    (   memberchk(Ty, [scene, classe, gabarit, genre]), Ne0 = requete(_, F0b)
    ->  controle_visee(N, L, F0b, Ne1, Lims)
    ;   Lims == [] -> true ; violer(notes_sur_ligne_non_visee, N, L, Lims) ).

% une ligne dont Nec a changé
controle_modifiee(N, L, F0, F1, Lims) :-
    (   Ne1 = F1, ( Ne1 == aucune ; requetes:bien_formee(requete(N, Ne1), []) ) -> true ; violer(mal_formee, N, L, F1) ),
    (   bien_formee_forme(F1) -> true ; violer(forme_degeneree, N, L, F1) ),
    atomes_de(F0, A0), atomes_de(F1, A1),
    (   ord_subset(A1, A0) -> true ; ord_subtract(A1, A0, Nouveaux), violer(atome_nouveau, N, L, Nouveaux) ),
    % N0 ⊑ N : l'implication propositionnelle (DNF) ; abandon compté si la DNF est trop grosse
    (   catch(dnf(F0, D0), dnf_trop_grande, fail)
    ->  (   forall(member(C, D0), vraie_dans(C, F1)) -> true ; violer(n0_n_implique_pas_n, N, L, F0/F1) )
    ;   compter(dnf_trop_grande) ),
    (   F1 == aucune -> ( memberchk(necessaire_vide, Lims) -> true ; violer(aucune_sans_necessaire_vide, N, L, Lims) )
    ;   ( memberchk(necessaire_vide, Lims) -> violer(necessaire_vide_sans_aucune, N, L, Lims) ; true ) ),
    % l'inclusion du noyau (inclusion.pl) sur un échantillon
    (   nb(echantillon_inclusion, K), K < 120, random(X), X < 0.15
    ->  compter(echantillon_inclusion),
        (   catch(inclusion_verdict(F0, F1, V), _, V = erreur)
        ->  (   V == oui -> compter(inclusion_oui)
            ;   V = non(_) -> violer(inclusion_non, N, L, F0/F1)
            ;   compter(inclusion_indeterminee) )
        ;   compter(inclusion_indeterminee) )
    ;   true ).

inclusion_verdict(F0, F1, V) :-
    (   F1 == aucune -> V = oui
    ;   adaptation_04:inclusion(connaissances_essai, aucune, requete(a, F0), requete(b, F1), V) ).

% une ligne visée (modifiée ou non)
controle_visee(N, L, F0, Ne1, Lims) :-
    formule_nec(Ne1, F1),
    (   libelles_lus:partie(N, L, 1, _, Net, Ms, Ph) -> true ; Ph = aucune ),
    (   Ph == aucune -> compter(sans_lecture)
    ;   mots_de(Ph, Ws),
        atomes_de(F0, A0),
        (   marqueur_p1(Ms, Ws, A0) -> compter(avec_marqueur), controle_moteur(N, L, F0, F1, Lims)
        ;   % identité sans marqueur actif (§ 3.5) : Nec octet pour octet, aucune note
            compter(sans_marqueur),
            (   F1 == F0, Lims == [] -> true ; violer(identite_sans_marqueur, N, L, F0/F1/Lims) ) ),
        oracles(N, L, F0, F1, Lims, Net, Ms, Ph, Ws, A0),
        (   marqueur_p1(Ms, Ws, A0)
        ->  (   catch(necessaire_separee:affiner_ligne(N, L, F0, Fc, Limc, _), _, fail)
            ->  sous_source(moteur, oracles(N, L, F0, Fc, Limc, Net, Ms, Ph, Ws, A0))
            ;   true )
        ;   true ),
        (   F1 \== F0 -> atomes_retires_dans_une_proposition_a_marqueur(N, L, F0, F1, Net, Ms, Ph, Ws, A0) ; true ) ).

oracles(N, L, F0, F1, Lims, Net, Ms, Ph, Ws, A0) :-
    oracle_f(N, L, F0, F1, Lims, Ms, Ws, A0),
    oracle_apar(N, L, F0, F1, Lims, Net, Ms, Ph, Ws, A0),
    oracle_etc(N, L, F0, F1, Lims, Ms, Ws, A0),
    oracle_liste(N, L, F0, F1, Lims, Ws).

% --- l'invariant « pas de note = portée sûre » (AVENANT D5) ---------------------------------------------------------------------
% « aucune ligne dont Q_n a changé sans note ne contient dans son libellé une alternative en forme de liste » : une liste « A, B or C » (D5 :
% le conjoint de gauche a appartient à un segment précédé d'une virgule ; segment : voir fits/2) est détectée ICI d'après l'avenant, de façon
% CONSERVATRICE (une liste douteuse n'est pas comptée). Une violation : Q_n a changé, aucune note, et un atome retiré a un mot dans la région d'une liste.
oracle_liste(N, L, F0, F1, Lims, Ws) :-
    (   F1 == F0 -> true
    ;   atomes_de(F0, A0), atomes_de(F1, A1), ord_subtract(A0, A1, Retires), Retires \== []
    ->  findall(Reg, liste_alt(Ws, Reg), Regs),
        (   Regs == [] -> true
        ;   compter(avec_liste),
            (   member(Reg, Regs), member(A, Retires), atome_mot(A, P, T), memberchk(P-T, Reg)
            ->  (   Lims == [] -> violer(pas_de_note_portee_non_sure, N, L, Retires/Reg)
                ;   memberchk(alternative_de_liste, Lims) -> compter(liste_avec_sa_note)
                ;   compter(liste_avec_une_autre_note_seulement) )
            ;   true ) )
    ;   true ),
    (   memberchk(alternative_de_liste, Lims), \+ liste_alt(Ws, _) -> compter(note_liste_sans_liste_reconnue) ; true ).

liste_alt(Ws, Reg) :-
    member(w(P, J, F, 'CCONJ', _, _, _), Ws), memberchk(F, [or, ou]),
    findall(m(F1, U1), member(w(P, _, F1, U1, _, _, _), Ws), Ph),
    liste_de_la_phrase(Ph, J, Reg0),
    findall(P-I, member(I, Reg0), Reg).
liste_de_la_phrase(Ph, J, Reg) :-
    K0 is J - 1, K0 >= 1,
    (   nth1(K0, Ph, m('/', _)), K1 is K0 - 1, nth1(K1, Ph, m(AO, _)), memberchk(AO, [and, et]) -> K is K1 - 1 ; K = K0 ),
    K >= 1, nth1(K, Ph, m(_, UA)),
    (   memberchk(UA, ['NOUN', 'PROPN']) -> Cat = nominal ; memberchk(UA, ['ADJ', 'VERB', 'ADV']) -> Cat = UA ),
    segment_gauche(Ph, K, Cat, S0),
    S0 > 1, S1 is S0 - 1, nth1(S1, Ph, m(',', _)),
    gauches(Ph, S1, Cat, [S0-K], Segs),
    (   Cat == nominal -> true ; length(Segs, NS), NS >= 2 ),
    droite(Ph, J, Cat, Droite),
    findall(I, ( member(B-E, Segs), between(B, E, I) ), Gs),
    append(Gs, Droite, Reg).
fits(nominal, m(F, U)) :- !,
    (   memberchk(U, ['DET', 'ADJ', 'NOUN', 'PROPN', 'NUM']) -> true
    ;   U == 'CCONJ', memberchk(F, [and, et, '&']) -> true
    ;   U == 'ADP', memberchk(F, [of, de, du, des, d, 'd\'']) ).
fits(Cat, m(_, U)) :- U == Cat.
segment_gauche(Ph, K, Cat, S) :-
    (   K > 1, K1 is K - 1, nth1(K1, Ph, M), fits(Cat, M) -> segment_gauche(Ph, K1, Cat, S) ; S = K ).
gauches(Ph, C, Cat, Acc, Segs) :-
    E is C - 1,
    (   E >= 1, nth1(E, Ph, M), fits(Cat, M)
    ->  segment_gauche(Ph, E, Cat, B), Acc1 = [B-E|Acc],
        (   B > 1, B1 is B - 1, nth1(B1, Ph, m(',', _)) -> gauches(Ph, B1, Cat, Acc1, Segs) ; Segs = Acc1 )
    ;   Segs = Acc ).
droite(Ph, J, Cat, Reg) :-
    J1 is J + 1,
    (   nth1(J1, Ph, m(F, _)), memberchk(F, [other, others, autre, autres])
    ->  J2 is J1 + 1,
        (   nth1(J2, Ph, m(_, U2)), memberchk(U2, ['NOUN', 'PROPN', 'ADJ']) -> Reg = [] ; Reg = [J1] )
    ;   segment_droite(Ph, J1, Cat, Reg) ).
segment_droite(Ph, I, Cat, Reg) :-
    (   nth1(I, Ph, M), fits(Cat, M) -> I1 is I + 1, Reg = [I|R1], segment_droite(Ph, I1, Cat, R1) ; Reg = [] ).

% le moteur courant sur la ligne : (1) l'index « après » est-il celui que le code actuel produit (fraîcheur) ? (2) la règle est-elle idempotente ?
% (3) le moteur ne produit pas une N qui n'est pas un affaiblissement de N0 (déjà vu par la DNF sur l'index ; ici sur le moteur courant)
controle_moteur(N, L, F0, F1, Lims) :-
    (   catch(necessaire_separee:affiner_ligne(N, L, F0, Fc, Limc, _), _, fail)
    ->  msort(Lims, LimsS), msort(Limc, LimcS),
        (   Fc == F1, LimsS == LimcS -> true ; violer(index_perime_par_rapport_au_code, N, L, F1-Lims/Fc-Limc) ),
        (   implique(F0, Fc) -> true ; violer(moteur_courant_n0_n_implique_pas_n, N, L, F0/Fc) ),
        (   Fc == aucune -> true
        ;   compter(idempotence_testee),
            (   catch(necessaire_separee:affiner_ligne(N, L, Fc, Fc2, _, _), _, fail)
            ->  ( Fc2 == Fc -> true ; violer(idempotence, N, L, Fc/Fc2) )
            ;   violer(idempotence_echec, N, L, Fc) ) )
    ;   violer(moteur_echoue, N, L, F0) ).

% --- les marqueurs (table de § 2), détection indépendante ----------------------------------------------------------------
marq_f([sometimes, occasionally, usually, often, generally, mostly, frequently,
        parfois, occasionnellement, généralement, habituellement, souvent, éventuellement]).
marq_alt([or, ou, either, soit]).

mots_de(Ph, Ws) :-
    findall(w(P, I, F, U, Tr, D, E), ( nth1(P, Ph, phrase(Ms)), member(mot(I, F0, _, U, Tr, _, _, D, E), Ms), downcase_atom(F0, F) ), Ws).
formes(Ws, Fs) :- findall(F, member(w(_, _, F, _, _, _, _), Ws), Fs).

atome_etc(A) :- ( A = type(_, T) ; A = nom(_, [T|_]) ), memberchk(T, ['etc.', etc]).
a_etc(As) :- member(A, As), atome_etc(A), !.
marqueur_p1(Ms, Ws, As) :-
    (   member(alternative(_), Ms) -> true
    ;   formes(Ws, Fs), marq_f(MF), marq_alt(MA), ( member(F, Fs), ( memberchk(F, MF) ; memberchk(F, MA) ) ) -> true
    ;   formes(Ws, Fs), ( append(_, [at, will|_], Fs) ; append(_, [not, necessarily|_], Fs) ) -> true
    ;   a_etc(As) ).
% les familles, une à une, pour isoler un cas
a_marque_alt(Ms) :- member(alternative(_), Ms), !.
a_mot_alt(Ws) :-
    formes(Ws, Fs), marq_alt(MA),
    (   member(F, Fs), memberchk(F, MA) -> true
    ;   append(_, [at, will|_], Fs) -> true
    ;   append(_, [not, necessarily|_], Fs) ).
nb_f(Ws, K) :- formes(Ws, Fs), marq_f(MF), include(est_dans(MF), Fs, Ms), length(Ms, K).
est_dans(L, X) :- memberchk(X, L).

% --- la proposition d'un mot (§ 3.1) ---------------------------------------------------------------------------------------------
frontiere(w(_, _, F, 'PUNCT', _, _, _)) :- memberchk(F, [';', ':']).
pi_de(P, I, Ws, Pi) :-
    findall(W, ( member(W, Ws), W = w(P, _, _, _, _, _, _) ), Ph1),
    append(Avant, [W0|Apres], Ph1), W0 = w(P, I, _, _, _, _, _), !,
    reverse(Avant, RA), jusqu_a_frontiere(RA, A1), reverse(A1, A2),
    jusqu_a_frontiere(Apres, B), append(A2, [W0|B], Pi).
jusqu_a_frontiere([], []).
jusqu_a_frontiere([W|Ws], R) :- ( frontiere(W) -> R = [] ; R = [W|R1], jusqu_a_frontiere(Ws, R1) ).

% --- les atomes et leurs mots (§ 1) ----------------------------------------------------------------------------------------------
% atome_mot(+A, -P, -T) : la variable v(e_P_T) ou v(v_P_T) ; échoue sinon (provenance externe)
atome_mot(A, P, T) :-
    A =.. [_, v(Nom)|_], atomic_list_concat([K, P0, T0], '_', Nom), memberchk(K, [e, v]),
    atom_number(P0, P), atom_number(T0, T).
% les atomes que ce test sait juger : un terme d'un seul mot, sans genre
atomes_simples(As) :-
    forall(member(A, As), atome_simple(A)).
atome_simple(A) :-
    (   A = type(_, T) -> atom(T), \+ sub_atom(T, _, _, _, ' ')
    ;   A = nom(_, Ns) -> forall(member(N, Ns), ( atom(N), \+ sub_atom(N, _, _, _, ' ') ))
    ;   A = genre(_) -> fail
    ;   true ).

negations([not, 'n\'t', no, never, without, ne, pas, jamais, sans, ni, aucun]).
prev_conj([',', and, or, et, ou, who, which, that, qui, que, dont]).

% --- l'oracle F (§ 3.2) : exactement une fréquence, aucun autre marqueur, N0 d'atomes simples ----------------------------------
oracle_f(N, L, F0, F1, Lims, Ms, Ws, As) :-
    (   \+ a_marque_alt(Ms), \+ a_mot_alt(Ws), nb_f(Ws, 1), \+ a_etc(As), atomes_simples(As), marq_f(MF),
        member(Wm, Ws), Wm = w(P, Im, M, _, _, _, _), memberchk(M, MF)
    ->  pi_de(P, Im, Ws, Pi),
        (   region_f(Wm, Pi, Region, LimsAttendues, Classe)
        ->  compter(oracle_f(Classe)),
            findall(A, ( member(A, As), atome_mot(A, P, T), memberchk(T, Region) ), Retires),
            sans_atomes(F0, Retires, Attendu),
            (   Attendu == F1 -> true ; violer(oracle_f, N, L, Classe/Region/F0/Attendu/F1) ),
            verifier_limites(oracle_f, N, L, Retires, Attendu, LimsAttendues, Lims, Classe)
        ;   compter(oracle_f(indecidable)) )
    ;   true ).
% region_f(+Wm, +Pi, -Region (indices), -Limites, -Classe) ; échoue si la précédence n'est pas décidée par § 3.2 (R-e avec R-a ou R-b)
region_f(w(P, Im, M, _, _, _, _), Pi, Region, Lims, Classe) :-
    findall(I, member(w(P, I, _, _, _, _, _), Pi), PiIs),
    (   member(w(_, I1, _, U1, _, _, _), Pi), U1 \== 'PUNCT' -> ( I1 =:= Im -> A = oui ; A = non ) ; A = non ),
    I0 is Im - 1, prev_conj(PC),
    (   member(w(P, I0, F0, U0, _, _, _), Pi), ( memberchk(F0, PC) ; U0 == 'AUX' ),
        \+ ( member(w(P, J, ',', _, _, _, _), Pi), J > Im )
    ->  B = oui ; B = non ),
    Ia is Im + 1, Ib is Im + 2,
    (   member(w(P, Ia, _, Ua, Tra, _, _), Pi), member(w(P, Ib, _, 'NOUN', _, _, _), Pi),
        ( Ua == 'ADJ' ; Ua == 'VERB', memberchk('VerbForm'='Part', Tra) )
    ->  Ee = oui ; Ee = non ),
    \+ ( Ee == oui, ( A == oui ; B == oui ) ),               % la précédence entre R-e et R-a/R-b n'est pas écrite : non jugée
    (   A == oui -> R0 = PiIs, L0 = [], C0 = r_a
    ;   B == oui -> findall(I, ( member(I, PiIs), I >= Im ), R0), L0 = [], C0 = r_b
    ;   Ee == oui -> R0 = [Ia], L0 = [], C0 = r_e
    ;   R0 = PiIs, L0 = [portee_modale_incertaine(M)], C0 = r_d ),
    % négation (§ 3.2) : la région contient not, n't, no, never, without, ne, pas, jamais, sans, ni, aucun : région = π, limite
    negations(Negs),
    (   C0 \== r_e, member(w(P, I, Fn, _, _, _, _), Pi), memberchk(I, R0), memberchk(Fn, Negs)
    ->  Classe = neg(C0), Lims = [modalite_et_negation(M)|L0], Region = PiIs
    ;   Classe = C0, Lims = L0, Region = R0 ).

% comparaison des limites : les notes ne contiennent que des limites permises ; chaque limite exigée y est quand un atome a été retiré
% (sous négation, la combinaison exacte des limites n'est pas écrite : § 3.2 ne dit pas si portee_modale_incertaine s'ajoute : seules les
% limites de {modalite_et_negation(m), portee_modale_incertaine(m)} sont permises)
verifier_limites(Quoi, N, L, Retires, Attendu, LimsAttendues, Lims) :- verifier_limites(Quoi, N, L, Retires, Attendu, LimsAttendues, Lims, sans_negation).
verifier_limites(Quoi, N, L, Retires, Attendu, LimsAttendues, Lims, Classe) :-
    exclude(==(necessaire_vide), Lims, Lims1),
    (   Classe = neg(_)
    ->  (   forall(member(R, Lims1), ( R = modalite_et_negation(_) ; R = portee_modale_incertaine(_) )) -> true
        ;   violer(limite_hors_attendu(Quoi), N, L, Lims1/LimsAttendues) ),
        (   Retires == [] -> true
        ;   memberchk(modalite_et_negation(_), Lims1) -> true
        ;   violer(limite_manquante(Quoi), N, L, Lims1/LimsAttendues) )
    ;   (   forall(member(R, Lims1), memberchk(R, LimsAttendues)) -> true ; violer(limite_hors_attendu(Quoi), N, L, Lims1/LimsAttendues) ),
        (   Retires == [] -> true
        ;   forall(member(R, LimsAttendues), memberchk(R, Lims1)) -> true
        ;   violer(limite_manquante(Quoi), N, L, Lims1/LimsAttendues) ) ),
    (   Attendu == aucune
    ->  ( memberchk(necessaire_vide, Lims) -> true ; violer(limite_manquante(Quoi), N, L, necessaire_vide) )
    ;   ( memberchk(necessaire_vide, Lims) -> violer(limite_hors_attendu(Quoi), N, L, necessaire_vide) ; true ) ).

% --- l'oracle A-par (§ 3.3) : une seule alternative parenthésée, aucun autre marqueur -----------------------------------------
% § 3.3 A-par : « que des DET, NUM ou quantifieurs (des, les, more, plusieurs, several, deux…) » ; la liste est celle de ce test (déterminants et nombres)
quantifieurs([more, several, many, plusieurs, one, two, three, four, five, six, seven, ten, twelve, un, une, deux, trois, quatre, cinq, sept, dix,
              des, les, le, la, the, a, an, 'l\'', du, de]).
ambigus([others, other, autres, autre]).
oracle_apar(N, L, F0, F1, Lims, Net, Ms, Ph, Ws, As) :-
    (   findall(C, member(alternative(C), Ms), [C0]), \+ a_mot_alt(Ws), nb_f(Ws, 0), \+ a_etc(As), atomes_simples(As)
    ->  (   catch(necessaire_separee:coupes_des_marques(N, L, Net, Ms, [alt(Pos, _)]), _, fail)
        ->  oracle_apar_(N, L, F0, F1, Lims, C0, Pos, Ph, Ws, As)
        ;   compter(oracle_apar(coupe_indisponible)) )
    ;   true ).
oracle_apar_(N, L, F0, F1, Lims, C0, Pos, _Ph, Ws, As) :-
    text_to_string(C0, S0), split_string(S0, " ", ".,;:()", Pieces0), exclude(==(""), Pieces0, Pieces),
    maplist([P, Q]>>downcase_atom(P, Q), Pieces, Mots),
    (   Mots = [Conj|Contenu], memberchk(Conj, [or, ou]), Contenu \== []
    ->  quantifieurs(Qs), ambigus(Amb),
        (   forall(member(X, Contenu), memberchk(X, Qs))
        ->  compter(oracle_apar(quantifieurs)),
            (   F1 == F0, Lims == [] -> true ; violer(oracle_apar_quantifieurs, N, L, C0/F0/F1/Lims) )
        ;   member(X, Contenu), memberchk(X, Amb) -> compter(oracle_apar(ambigu))
        ;   decider_apar(N, L, F0, F1, Lims, Pos, Ws, As) )
    ;   compter(oracle_apar(contenu_non_lu)) ).
decider_apar(N, L, F0, F1, Lims, Pos, Ws, As) :-
    findall(E-w(P, I, F, U, Tr, D, E), ( member(w(P, I, F, U, Tr, D, E), Ws), E =< Pos ), Cs), Cs \== [],
    keysort(Cs, Sorted), last(Sorted, _-Wt), Wt = w(P, It, _, Ut, _, _, _),
    pi_de(P, It, Ws, Pi),
    (   memberchk(Ut, ['NOUN', 'PROPN'])
    ->  (   \+ ( member(w(P, J, _, _, _, _, _), Pi), J < It ) -> Ant = oui
        ;   Jp is It - 1, member(w(P, Jp, Fp, Up, _, _, _), Pi)
        ->  (   ( Up == 'DET' ; Up == 'ADP' ; Fp == ',' ) -> Ant = oui
            ;   Up == 'PUNCT' -> Ant = indecis
            ;   Ant = non )
        ;   Ant = non )
    ;   Ant = non ),
    (   Ant == indecis -> compter(oracle_apar(indecidable))
    ;   Ant == oui -> Region = [It], LimsA = [], compter(oracle_apar(antecedent))
    ;   findall(I, ( member(w(P, I, _, _, _, _, _), Pi), I =< It ), Region), LimsA = [alternative_de_portee_incertaine], compter(oracle_apar(groupe)) ),
    (   var(Ant) -> true ; true ),
    (   Ant == indecis -> true
    ;   findall(A, ( member(A, As), atome_mot(A, P, T), memberchk(T, Region) ), Retires),
        sans_atomes(F0, Retires, Attendu),
        (   Attendu == F1 -> true ; violer(oracle_apar, N, L, Ant/Region/F0/Attendu/F1) ),
        verifier_limites(oracle_apar, N, L, Retires, Attendu, LimsA, Lims) ).

% --- l'oracle E (§ 3.3) : « etc. » devenu atome, aucun autre marqueur ------------------------------------------------------------
oracle_etc(N, L, F0, F1, Lims, Ms, Ws, As) :-
    (   a_etc(As), \+ a_marque_alt(Ms), \+ a_mot_alt(Ws), nb_f(Ws, 0)
    ->  compter(oracle_etc),
        findall(A, ( member(A, As), atome_etc(A) ), Etcs),
        sans_atomes(F0, Etcs, Attendu),
        (   Attendu == F1 -> true ; violer(oracle_etc, N, L, F0/Attendu/F1) ),
        (   memberchk(liste_ouverte(etc), Lims) -> true ; violer(oracle_etc_limite_manquante, N, L, Lims) ),
        verifier_limites(oracle_etc, N, L, Etcs, Attendu, [liste_ouverte(etc)], Lims)
    ;   true ).

% --- § 3.5 « aucun atome retiré qui a un mot hors région » : un atome retiré (N0 sans ou) est dans une proposition qui contient un marqueur --
atomes_retires_dans_une_proposition_a_marqueur(N, L, F0, F1, Net, Ms, _Ph, Ws, As) :-
    (   \+ sous_ou(F0), atomes_de(F0, A0), atomes_de(F1, A1), ord_subtract(A0, A1, Retires), Retires \== []
    ->  (   catch(necessaire_separee:coupes_des_marques(N, L, Net, Ms, Alts), _, Alts = []) -> true ; Alts = [] ),
        forall(( member(A, Retires), \+ atome_etc(A), atome_mot(A, P, T), member(w(P, T, _, _, _, _, _), Ws) ),
               (   pi_de(P, T, Ws, Pi),
                   (   pi_avec_marqueur(Pi, Ws, Alts) -> true ; violer(retrait_hors_proposition_a_marqueur, N, L, A) ) ))
    ;   true ),
    ignore(As = As).
sous_ou(F) :- sub_term(ou(_), F).
pi_avec_marqueur(Pi, Ws, Alts) :-
    (   member(w(_, _, F, _, _, _, _), Pi), ( marq_f(MF), memberchk(F, MF) ; marq_alt(MA), memberchk(F, MA) ; F == necessarily ) -> true
    ;   member(alt(Pos, _), Alts), member(w(P, I, _, _, _, _, E), Pi), E =< Pos, \+ ( member(w(P, J, _, _, _, _, E2), Ws), J > I, E2 =< Pos, memberchk(w(P, J, _, _, _, _, E2), Pi) ) -> true
    ;   member(w(_, _, at, _, _, _, _), Pi) ).

:- begin_tests(index_entier, [condition(sondage_disponible), setup(charger_la_base)]).
test(sondage_de_l_index_fait_et_non_vacu) :-
    set_random(seed(20261215)), sondage_index,
    nb(lignes, K), nb(modifiees, M),
    assertion(K > 1000), assertion(M > 100),
    forall(member(Cl, [r_a, r_b, r_d, neg(r_b)]), ( nb(oracle_f(Cl), C), format(user_error, "oracle_f(~w) : ~d lignes~n", [Cl, C]) )),
    nb(oracle_apar(antecedent), A1), nb(oracle_apar(groupe), A2), nb(oracle_etc, A3),
    assertion(A1 > 5), assertion(A2 > 0), assertion(A3 > 5),
    nb(oracle_f(r_b), Rb), nb(oracle_f(r_a), Ra), assertion(Rb > 5), assertion(Ra > 5).
test(q_s_statut_type_famille_inchanges) :- sondage_index, aucune_viol(qs_statut_type_famille).
test(memes_lignes_dans_les_deux_index) :- sondage_index, aucune_viol(clefs_differentes).
test(raisons_propres_inchangees_notes_seules_ajoutees) :- sondage_index, aucune_viol(raisons_propres), aucune_viol(note_hors_liste).
test(lignes_non_visees_inchangees_octet_pour_octet) :-
    sondage_index, aucune_viol(ligne_non_visee_modifiee), aucune_viol(notes_sur_ligne_non_visee).
test(identite_sans_marqueur_actif) :- sondage_index, aucune_viol(identite_sans_marqueur).
test(aucun_atome_nouveau_et_forme_bien_formee) :-
    sondage_index, aucune_viol(atome_nouveau), aucune_viol(mal_formee), aucune_viol(forme_degeneree).
test(affaiblissement_n0_implique_n_dnf) :- sondage_index, aucune_viol(n0_n_implique_pas_n).
test(affaiblissement_inclusion_pl_sur_un_echantillon) :-
    sondage_index, aucune_viol(inclusion_non),
    nb(echantillon_inclusion, K), nb(inclusion_oui, Oui), nb(inclusion_indeterminee, Ind),
    format(user_error, "inclusion.pl : ~d lignes, ~d oui, ~d indéterminées (K de test)~n", [K, Oui, Ind]),
    assertion(K > 20).
test(idempotence_de_la_regle_sur_le_moteur_courant) :-
    sondage_index, aucune_viol(idempotence), aucune_viol(idempotence_echec), aucune_viol(moteur_courant_n0_n_implique_pas_n), aucune_viol(moteur_echoue).
test(l_index_apres_est_celui_que_produit_le_code_actuel) :- sondage_index, aucune_viol(index_perime_par_rapport_au_code).
test(necessaire_vide_si_et_seulement_si_aucune) :-
    sondage_index, aucune_viol(aucune_sans_necessaire_vide), aucune_viol(necessaire_vide_sans_aucune).
test(retrait_seulement_dans_une_proposition_a_marqueur) :- sondage_index, aucune_viol(retrait_hors_proposition_a_marqueur).
test(oracle_frequence_regions_et_limites) :-
    sondage_index, aucune_viol(oracle_f),
    aucune_viol(limite_hors_attendu(oracle_f)), aucune_viol(limite_manquante(oracle_f)).
test(oracle_alternative_parenthesee_regions_et_limites) :-
    sondage_index, aucune_viol(oracle_apar), aucune_viol(oracle_apar_quantifieurs),
    aucune_viol(limite_hors_attendu(oracle_apar)), aucune_viol(limite_manquante(oracle_apar)).
test(oracle_etc_atome_devenu_top) :-
    sondage_index, aucune_viol(oracle_etc), aucune_viol(oracle_etc_limite_manquante),
    aucune_viol(limite_hors_attendu(oracle_etc)), aucune_viol(limite_manquante(oracle_etc)).
% les mêmes oracles, sur la sortie du moteur COURANT (indépendamment de la fraîcheur de l'index)
test(moteur_courant_oracle_frequence) :-
    sondage_index, aucune_viol(moteur(oracle_f)), aucune_viol(moteur(limite_hors_attendu(oracle_f))), aucune_viol(moteur(limite_manquante(oracle_f))).
test(moteur_courant_oracle_alternative_parenthesee) :-
    sondage_index, aucune_viol(moteur(oracle_apar)), aucune_viol(moteur(oracle_apar_quantifieurs)),
    aucune_viol(moteur(limite_hors_attendu(oracle_apar))), aucune_viol(moteur(limite_manquante(oracle_apar))).
test(moteur_courant_oracle_etc) :-
    sondage_index, aucune_viol(moteur(oracle_etc)), aucune_viol(moteur(oracle_etc_limite_manquante)),
    aucune_viol(moteur(limite_hors_attendu(oracle_etc))), aucune_viol(moteur(limite_manquante(oracle_etc))).
test(aucune_exception) :- sondage_index, aucune_viol(exception).
% AVENANT D4 : « sur l'index entier : 0 échec de garde » ; garde_echoue seule note d'une ligne sans changement de Q_n (limite effective)
test(avenant_d4_zero_garde_echoue_sur_l_index) :- sondage_index, aucune_viol(garde_echoue_dans_l_index).
test(avenant_notes_seulement_sur_une_ligne_dont_q_n_a_change) :- sondage_index, aucune_viol(note_sans_changement_de_q_n).
% AVENANT D5 : l'invariant « pas de note = portée sûre » (sur l'index stocké, puis sur le moteur courant)
test(avenant_d5_pas_de_note_implique_portee_sure_aucune_liste_sans_note) :-
    sondage_index, aucune_viol(pas_de_note_portee_non_sure),
    nb(avec_liste, K), nb(liste_avec_sa_note, Kn), nb(liste_avec_une_autre_note_seulement, Ka), nb(note_liste_sans_liste_reconnue, Ks),
    format(user_error, "listes : ~d lignes modifiées avec liste, ~d avec la note alternative_de_liste, ~d avec une autre note seulement, ~d notes sans liste reconnue~n", [K, Kn, Ka, Ks]),
    assertion(K > 5).
test(avenant_d5_pas_de_note_implique_portee_sure_moteur_courant) :-
    sondage_index, aucune_viol(moteur(pas_de_note_portee_non_sure)).
% AVENANT « of/de en amont de a » (témoin 3) : les cinq lignes annoncées reçoivent la note rattachement_incertain
test(avenant_of_de_les_cinq_lignes_annoncees_ont_la_note) :-
    index_apres(Pap),
    Cles = ['11H(GALL)51'-en, '45K31'-en, '46E65'-fr, '49G912'-fr, '71D12411'-en],
    forall(member(N-L, Cles),
           (   lignes_de_l_index(Pap, N, L, Ls), assertion(Ls \== []),
               forall(member(l(_, _, _, _, Rs, _), Ls),
                      (   memberchk(limite_necessaire(rattachement_incertain), Rs) -> true
                      ;   format(user_error, "~w ~w : raisons ~q : pas de rattachement_incertain~n", [N, L, Rs]), fail )) )).
% « Précisions finales » 1 : les sept lignes fr annoncées ont une nécessaire modifiée par rapport à l'index « avant » ; 46A21 en : inchangée, sans note
test(precisions_1_les_sept_lignes_annoncees_ont_une_necessaire_modifiee) :-
    index_apres(Pap), index_avant_f5a(Pav),
    forall(member(N, ['11B2', '11H(ANTONY ABBOT)351', '11H(HIPPOLYTUS)62', '42B76', '92L12112', '92L1712', '96C(ROMULUS)323']),
           (   lignes_de_l_index(Pap, N, fr, [l(_, _, Ne1, _, _, _)|_]), lignes_de_l_index(Pav, N, fr, [l(_, _, Ne0, _, _, _)|_]),
               (   Ne1 \== Ne0 -> true ; format(user_error, "~w fr : nécessaire inchangée ~q~n", [N, Ne1]), fail ) )).
test(precisions_4_46A21_en_inchangee_et_sans_note) :-
    index_apres(Pap), index_avant_f5a(Pav),
    lignes_de_l_index(Pap, '46A21', en, [l(_, _, Ne1, _, Rs1, _)|_]), lignes_de_l_index(Pav, '46A21', en, [l(_, _, Ne0, _, Rs0, _)|_]),
    assertion(Ne1 == Ne0), assertion(Rs1 == Rs0).
% AVENANT D2 : l'empreinte de l'index « après » (palier par défaut : aucun paramètre paliers) et de l'index « avant » (paliers([]))
test(avenant_d2_empreinte_des_deux_index) :-
    index_avant_f5a(Pav), file_directory_name(Pav, Dav), index_apres(Pap), file_directory_name(Pap, Dap),
    empreinte_params(Dav, Ps1), empreinte_params(Dap, Ps2),
    assertion(memberchk(paliers([]), Ps1)),
    assertion(\+ memberchk(paliers(_), Ps2)).
test(avenant_d2_les_deux_index_sont_a_jour_pour_leur_palier) :-
    index_avant_f5a(Pav), file_directory_name(Pav, Dav), index_apres(Pap), file_directory_name(Pap, Dap),
    empreinte_code:racine_du_depot(Racine),
    avec_palier_courant([], empreinte_code:controler_produit(Dav, Racine, requetes_index, V1)),
    avec_palier_courant([p1], empreinte_code:controler_produit(Dap, Racine, requetes_index, V2)),
    (   V1 == ok -> true ; format(user_error, "index avant : ~q~n", [V1]) ),
    (   V2 == ok -> true ; format(user_error, "index après : ~q~n", [V2]) ),
    assertion(V1 == ok), assertion(V2 == ok).
:- end_tests(index_entier).
