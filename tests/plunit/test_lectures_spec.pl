/*  TESTS DE SPÉCIFICATION de l'étape 1 de la V1 : lectures multiples (module général lectures.pl et compilation des formes
    factorisées), sans aucune donnée ni base.

    SPÉCIFICATION. /home/user/donnees/etudes/etape1_2412/SPEC_ETAPE1.md v0.4 (le § 13 prime sur tout ; puis les § 11, A1 à A7, et
    § 12) ; REVUE_FORMELLE.md (même dossier : § 1 notations ; T1, T2 ; CM1, CM2, CM3, CM3 bis, CM4 ; § 3.5 ; § 6) ;
    docs/PRINCIPES_INTERPRETATION.md § 2 et § 3.1. Les attendus viennent de ces textes et de rien d'autre.

    L'INTERFACE est toute dans lectures_interface.pl.

    LES FORMULES, recopiées de la revue (§ 1, § 2) et des amendements (A1, A2, A3, A5, § 13) :
      lecture grammaticale r   une valeur pour chaque site ouvert sous r, et lui seul ; R_gram
      admissible               r ne satisfait le contexte d'aucune exclusion (prefere/2 n'entre pas, § 13) ; R_adm
      Q_r                      et([α : r satisfait c(α)])
      Suff                     et des atomes des lectures de R, R = R_adm, ou R_gram si R_adm est vide (A2)
      N(c)                     les atomes de contexte exactement c ET, pour chaque site s ouvert sous c, ou_{v dans Rem_c(s)} N(c, s=v)
      Rem_c(s)                 les v tels qu'une lecture de R satisfait c et s=v ; Nec = N(vide) (A1, D4)
      compilee                 R_adm non vide ET, pour chaque site ouvert en un noeud admissible c, tous les N(c, s=v) identiques
                               après aplatissement, tri, dédoublonnage et renommage des seules variables locales au site (A3) ET
                               (§ 13) tout fait dont le contexte cite plusieurs sites est sur un seul chemin de l'arbre des
                               contextes, sauf si chacun de ces sites n'a qu'une option restante
      site imbriqué vidé       vider un site sous c équivaut à exclu(c) ; A2 ne s'applique que si R_adm est vide (§ 13)
      borne                    produit des arités des « ou » de la suffisante <= 4096, et celui de la nécessaire <= 4096,
                               chacun à part ; au-delà, partielle, trop_de_lectures(Produit) (A5 ; § 13, E6)

    La comparaison de Suff et de Nec avec l'attendu est l'ÉQUIVALENCE PROPOSITIONNELLE (table de vérité sur les atomes) : le
    fragment est positif et les atomes sont des termes à variables partagées ; elle ne dépend d'aucune forme canonique choisie par
    l'implémentation.

    NON DÉCIDÉ (aucun attendu de statut) : un fait de contexte multiple hors chemin qu'aucune lecture admissible ne satisfait
    (le § 13 dit « tout fait », sans dire s'il compte quand aucune lecture ne le porte).

    GRAINES : fixe 20261224 ; variable OEDIPAMAAS_GRAINE (défaut : tirée de l'horloge et écrite sur la sortie d'erreur).  */
:- encoding(utf8).
:- use_module(lectures_interface).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(connaissances_essai, []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(time)).

% ================================================================================================================================
% Outils : formules (t = vrai, et, ou), équivalence propositionnelle, forme canonique de référence
% ================================================================================================================================

atomes_de(F, As) :- atomes_de_(F, As0, []), sort(As0, As).
atomes_de_(t, A, A) :- !.
atomes_de_(et(Fs), A, Z) :- !, foldl([F, X0, X1]>>atomes_de_(F, X0, X1), Fs, A, Z).
atomes_de_(ou(Fs), A, Z) :- !, foldl([F, X0, X1]>>atomes_de_(F, X0, X1), Fs, A, Z).
atomes_de_(F, [F|Z], Z).

vrai(t, _) :- !.
vrai(et(Fs), V) :- !, forall(member(F, Fs), vrai(F, V)).
vrai(ou(Fs), V) :- !, member(F, Fs), vrai(F, V), !.
vrai(F, V) :- ord_memberchk(F, V).

sous_ensemble([], []).
sous_ensemble([X|Xs], [X|S]) :- sous_ensemble(Xs, S).
sous_ensemble([_|Xs], S) :- sous_ensemble(Xs, S).

% implique(F, G) : toute valuation qui rend F vraie rend G vraie
implique(F, G) :-
    atomes_de(et([F, G]), As), length(As, N), ( N =< 16 -> true ; throw(error(trop_d_atomes(N), _)) ),
    forall(( sous_ensemble(As, V), vrai(F, V) ), vrai(G, V)).
equivalent(F, G) :- implique(F, G), implique(G, F).

% A3 : aplatir, trier, dédoublonner (et une branche vide vaut t ; un ou avec une branche t vaut t)
canon(et(Fs), C) :- !, maplist(canon, Fs, Cs0), maplist([X, L]>>( X = et(L0) -> L = L0 ; X == t -> L = [] ; L = [X] ), Cs0, Ls),
    append(Ls, Cs1), sort(Cs1, Cs), ( Cs == [] -> C = t ; Cs = [C] -> true ; C = et(Cs) ).
canon(ou(Fs), C) :- !, maplist(canon, Fs, Cs0),
    ( memberchk(t, Cs0) -> C = t
    ; maplist([X, L]>>( X = ou(L0) -> L = L0 ; L = [X] ), Cs0, Ls), append(Ls, Cs1), sort(Cs1, Cs),
      ( Cs = [C] -> true ; C = ou(Cs) ) ).
canon(F, F).

% variables locales renommées (seul le nom l_..._K disparaît : A3)
sans_locales(v(N), v('$locale')) :- atom(N), sub_atom(N, 0, 2, _, 'l_'), !.
sans_locales(T, T1) :- compound(T), !, T =.. [F|As], maplist(sans_locales, As, As1), T1 =.. [F|As1].
sans_locales(T, T).

formule_bien_formee(F) :- requetes:bien_formee(requete(essai, F), Es), ( Es == [] -> true ; format(user_error, "mal formee ~q : ~q~n", [F, Es]), fail ).

% ================================================================================================================================
% L'oracle de la spécification : forme(Sites, Atomes, Exclusions), Sites = s(Site, Ctx, Valeurs), Atomes = a(Ctx, F), x(Ctx)
% ================================================================================================================================

justif(justif(identite_dite, texte, essai)).

faits_de(forme(Ss, As, Xs), Faits) :-
    maplist([S, F]>>( S = s(Id, C, Vs), msort(C, Cs), site_sous(Cs, Id, structure, Vs, F) ), Ss, F1),
    maplist([A, F]>>( A = a(C, At), msort(C, Cs), F = fait_en(Cs, At) ), As, F2),
    maplist([X, F]>>( X = x(C), msort(C, Cs), justif(J), F = exclu(Cs, J) ), Xs, F3),
    append([F1, F2, F3], Faits).

satisfait(R, C) :- forall(member(X, C), memberchk(X, R)).

gram(forme(Ss0, _, _), Rs) :-
    predsort([O, s(A, CA, _), s(B, CB, _)]>>( length(CA, NA), length(CB, NB), compare(O, NA-A, NB-B) ), Ss0, Ss),
    findall(R, ( foldl(ouvrir, Ss, [], R0), msort(R0, R) ), Rs1), sort(Rs1, Rs).
ouvrir(s(Id, C, Vs), R0, R) :- ( satisfait(R0, C) -> member(V, Vs), R = [Id=V|R0] ; R = R0 ).

adm(Forme, Rs) :-
    Forme = forme(_, _, Xs), gram(Forme, G),
    exclude({Xs}/[R]>>( member(x(C), Xs), satisfait(R, C) ), G, Rs).

faits_ref(forme(_, As, _), R, Fs) :- findall(F, ( member(a(C, F), As), satisfait(R, C) ), Fs0), sort(Fs0, Fs).

base_ref(Forme, R) :- adm(Forme, A), ( A == [] -> gram(Forme, R) ; R = A ).

suff_ref(Forme, et(Fs)) :-
    base_ref(Forme, Rs), findall(F, ( member(R, Rs), faits_ref(Forme, R, L), member(F, L) ), F0), sort(F0, Fs).

nec_ref(Forme, N) :- base_ref(Forme, Rs), noeud(Forme, Rs, [], N0), canon(N0, N).
noeud(Forme, Rs, C, et(Conj)) :-
    Forme = forme(Ss, As, _),
    findall(F, ( member(a(C0, F), As), msort(C0, C) ), Ats),
    findall(ou(Brs), ( member(s(Id, Cs0, _), Ss), msort(Cs0, C), rem(Rs, C, Id, Vs), Vs \== [],
                        findall(N, ( member(V, Vs), msort([Id=V|C], C1), noeud(Forme, Rs, C1, N) ), Brs) ), Ous),
    append(Ats, Ous, Conj).
rem(Rs, C, Id, Vs) :- findall(V, ( member(R, Rs), satisfait(R, C), memberchk(Id=V, R) ), L), sort(L, Vs).

% sites en désaccord : sous-arbres admissibles différents (A3), ou fait de contexte multiple hors chemin (§ 13)
desaccords(Forme, Sites) :-
    adm(Forme, Rs), Forme = forme(Ss, _, _),
    findall(Id, ( member(s(Id, C0, _), Ss), msort(C0, C), member(R, Rs), satisfait(R, C), !,
                  rem(Rs, C, Id, Vs),
                  findall(K, ( member(V, Vs), msort([Id=V|C], C1), noeud(Forme, Rs, C1, N), sans_locales(N, N1), canon(N1, K) ), Ks0),
                  sort(Ks0, Ks), Ks = [_, _|_] ), L0),
    findall(Id, ( hors_chemin(Forme, _, Cites), \+ une_option_chacun(Rs, Cites), member(Id, Cites) ), L1),
    append(L0, L1, L2), sort(L2, Sites).

% les faits dont le contexte cite des sites qui ne sont pas sur un même chemin de l'arbre des contextes
hors_chemin(forme(Ss, As, _), C, Cites) :-
    member(a(C0, _), As), msort(C0, C), findall(S, member(S=_, C), Cites),
    member(A, Cites), member(B, Cites), A @< B, \+ ouvre(Ss, A, B), \+ ouvre(Ss, B, A), !.
ouvre(Ss, A, B) :- member(s(B, CB, _), Ss), memberchk(A=_, CB).
une_option_chacun(Rs, Cites) :-
    forall(member(S, Cites), ( findall(V, ( member(R, Rs), memberchk(S=V, R) ), L), sort(L, [_]) )).

% la classe laissée non décidée : un fait hors chemin qu'aucune lecture admissible ne satisfait
non_decidee(Forme) :-
    adm(Forme, Rs), Rs \== [], hors_chemin(Forme, C, _), \+ ( member(R, Rs), satisfait(R, C) ), !.

compiler(Forme, Suff, Nec, Statut, Raisons) :- faits_de(Forme, F), compiler_forme(F, Suff, Nec, Statut, Raisons).

sans_lectures(Raisons) :-
    \+ memberchk(aucune_lecture_admissible(_), Raisons), \+ memberchk(lectures_en_desaccord(_), Raisons),
    \+ memberchk(trop_de_lectures(_), Raisons).

% ================================================================================================================================
% Les atomes et les sites des cas construits
% ================================================================================================================================

s1(site(1, 1, 2)).  s2(site(1, 1, 4)).  s3(site(1, 1, 6)).

k(type(v(x), homme)).
a(type(v(y), chien)).   b(type(v(y), cheval)).
c(type(v(z), chat)).    d(type(v(z), vache)).
e(type(v(w), oiseau)).  f(type(v(w), poisson)).

% un site binaire {a, b} : a sous a, b sous b
binaire(S, FA, FB, s(S, [], [a, b]), [a([S=a], FA), a([S=b], FB)]).

% CM1 (et CM3 bis) : s2 n'est ouvert que sous s1=a
cm1(forme([s(S1, [], [a, b]), s(S2, [S1=a], [c, d])],
          [a([], K), a([S1=a], A), a([S1=b], B), a([S1=a, S2=c], C), a([S1=a, S2=d], D)], [])) :-
    s1(S1), s2(S2), k(K), a(A), b(B), c(C), d(D).

% CM3 : deux sites indépendants, exclusions conjointes qui vident R_adm sans vider aucun site pris seul
cm3(forme([s(S1, [], [a, a2]), s(S2, [], [c, c2])],
          [a([], K), a([S1=a], A), a([S1=a2], B), a([S2=c], C), a([S2=c2], D)],
          [x([S1=a2]), x([S2=c2]), x([S1=a, S2=c])])) :-
    s1(S1), s2(S2), k(K), a(A), b(B), c(C), d(D).

cm3bis(forme([s(S1, [], [a, b]), s(S2, [S1=a], [c, d])],
             [a([], K), a([S1=a], A), a([S1=b], A), a([S1=a, S2=c], C), a([S1=a, S2=d], C)], [])) :-
    s1(S1), s2(S2), k(K), a(A), c(C).

% CM2 : la voix, agent et patient échangés, variables partagées avec le noyau commun
cm2(forme([s(S1, [], [o1, o2])],
          [a([], evenement(v(ev), frapper)), a([], type(v(x), homme)), a([], type(v(y), homme)),
           a([S1=o1], et([role(v(ev), agent, v(x)), role(v(ev), patient, v(y))])),
           a([S1=o2], et([role(v(ev), agent, v(y)), role(v(ev), patient, v(x))]))], [])) :- s1(S1).

% k sites binaires, aux options distinctes (la suffisante n'a aucun « ou » : le produit des arités est celui de la nécessaire)
binaires(K, forme(Ss, [a([], type(v(x), homme))|As], Xs), Xs) :-
    findall(S-L, ( between(1, K, I), R is 2 * I, S0 = site(1, 1, R), format(atom(Va), "y~w", [I]),
                   binaire(S0, type(v(Va), chien), type(v(Va), cheval), S, L) ), Ps),
    pairs_keys_values(Ps, Ss, Ass), append(Ass, As).

% un site d'arité N, aux options toutes différentes
large(S, N, s(S, [], Vs), As) :-
    S = site(_, _, R), findall(V-a([S=V], type(v(Y), W)), ( between(1, N, I), format(atom(V), "v~|~`0t~d~4+", [I]),
                                    format(atom(Y), "y~w", [R]), format(atom(W), "mot~w_~w", [R, I]) ), Ps),
    pairs_keys_values(Ps, Vs, As).

% ================================================================================================================================
% 1. lectures_admissibles/2
% ================================================================================================================================

:- begin_tests(lectures_admissibles_spec).

test(positif_un_site) :-
    s1(S), admissibles([choix(S, structure, [a, b])], As), msort(As, L), assertion(L == [[S=a], [S=b]]).

test(negatif_l_exclusion_retire_la_lecture) :-
    s1(S), justif(J), admissibles([choix(S, structure, [a, b]), exclu([S=a], J)], As), assertion(As == [[S=b]]).

test(limite_sans_site_une_lecture_vide) :-
    admissibles([fait_en([], type(v(x), homme))], As), assertion(As == [[]]).

test(limite_exclusion_du_contexte_vide_vide_tout) :-
    s1(S), justif(J), admissibles([choix(S, structure, [a, b]), exclu([], J)], As), assertion(As == []).

test(site_imbrique_n_est_ouvert_que_sous_son_contexte) :-           % CM1
    cm1(Forme), faits_de(Forme, F), admissibles(F, As0), msort(As0, As),
    s1(S1), s2(S2), assertion(As == [[S1=a, S2=c], [S1=a, S2=d], [S1=b]]).

test(exclusion_conjointe_ne_retire_que_la_conjonction) :-
    s1(S1), s2(S2), justif(J),
    admissibles([choix(S1, structure, [a, b]), choix(S2, structure, [c, d]), exclu([S1=a, S2=c], J)], As0), msort(As0, As),
    assertion(As == [[S1=a, S2=d], [S1=b, S2=c], [S1=b, S2=d]]).

test(cm3_aucune_lecture_bien_que_chaque_site_garde_une_option) :-
    cm3(Forme), faits_de(Forme, F), admissibles(F, As), assertion(As == []).

test(ordre_canonique_site_puis_valeur) :-
    s1(S1), s2(S2), justif(J),
    admissibles([choix(S2, structure, [d, c]), exclu([S1=b, S2=d], J), choix(S1, structure, [b, a])], As),
    assertion(As == [[S1=a, S2=c], [S1=a, S2=d], [S1=b, S2=c]]).

test(determinisme_permutation_des_faits) :-
    cm1(Forme), faits_de(Forme, F), admissibles(F, As),
    reverse(F, R), admissibles(R, As2), assertion(As2 == As),
    forall(between(1, 20, _), ( random_permutation(F, P), admissibles(P, A3), assertion(A3 == As) )).

:- end_tests(lectures_admissibles_spec).

% ================================================================================================================================
% 2. faits_de_la_lecture/3
% ================================================================================================================================

:- begin_tests(lectures_faits_spec).

test(positif_noyau_et_options_choisies) :-
    cm1(Forme), faits_de(Forme, F), s1(S1), s2(S2), faits_lecture(F, [S1=a, S2=c], L0), sort(L0, L),
    k(K), a(A), c(C), sort([K, A, C], Att), assertion(L == Att).

test(negatif_les_autres_options_sont_absentes) :-
    cm1(Forme), faits_de(Forme, F), s1(S1), faits_lecture(F, [S1=b], L0), sort(L0, L),
    k(K), b(B), sort([K, B], Att), assertion(L == Att).

test(limite_atome_de_contexte_conjoint) :-
    s1(S1), s3(S3), k(K), a(A), c(C), e(E),
    Forme = forme([s(S1, [], [a, b]), s(S3, [], [e, f])], [a([], K), a([S1=a], A), a([S3=e], C), a([S1=a, S3=e], E)], []),
    faits_de(Forme, F),
    faits_lecture(F, [S1=a, S3=e], L1), assertion(memberchk(E, L1)),
    faits_lecture(F, [S1=a, S3=f], L2), assertion(\+ memberchk(E, L2)),
    faits_lecture(F, [S1=b, S3=e], L3), assertion(\+ memberchk(E, L3)).

:- end_tests(lectures_faits_spec).

% ================================================================================================================================
% 3. La suffisante (T1) et le témoin d'admissibilité (A3 i, B3)
% ================================================================================================================================

:- begin_tests(lectures_suffisante_temoin_spec).

test(suffisante_conjonction_des_options_restantes) :-
    s1(S), k(K), a(A), b(B), binaire(S, A, B, Site, As),
    compiler(forme([Site], [a([], K)|As], []), Suff, _, Statut, Rs),
    assertion(equivalent(Suff, et([K, A, B]))), assertion(Statut == partielle),
    assertion(memberchk(lectures_en_desaccord(S), Rs)).

test(sans_site_compilee_sans_raison) :-
    k(K), a(A), compiler(forme([], [a([], K), a([], A)], []), Suff, Nec, Statut, Rs),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, A]))), assertion(equivalent(Nec, et([K, A]))).

test(exclusion_qui_laisse_une_seule_lecture_compilee) :-
    s1(S), k(K), a(A), b(B), binaire(S, A, B, Site, As),
    compiler(forme([Site], [a([], K)|As], [x([S=a])]), Suff, Nec, Statut, Rs),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, B]))), assertion(equivalent(Nec, et([K, B]))),
    assertion(formule_bien_formee(Suff)), assertion(formule_bien_formee(Nec)).

test(temoin_positif) :-
    cm3(forme(Ss, As, _)), s1(S1), s2(S2),
    compiler(forme(Ss, As, [x([S1=a2]), x([S2=c2])]), Suff, _, Statut, Rs),
    k(K), a(A), c(C),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)), assertion(equivalent(Suff, et([K, A, C]))).

test(cm3_pas_compilee_sans_temoin) :-
    cm3(Forme), compiler(Forme, Suff, Nec, Statut, Rs), s1(S1), s2(S2), k(K), a(A), b(B), c(C), d(D),
    assertion(Statut == partielle),
    assertion(( memberchk(aucune_lecture_admissible(S), Rs), ( S == S1 ; S == S2 ) )),
    % A2 : la suffisante et la nécessaire sont alors calculées sur R_gram
    assertion(equivalent(Suff, et([K, A, B, C, D]))),
    assertion(equivalent(Nec, et([K, ou([A, B]), ou([C, D])]))).

test(limite_trois_exclusions_conjointes_une_seule_lecture) :-
    s1(S1), s2(S2), k(K), a(A), b(B), c(C), d(D),
    binaire(S1, A, B, Si1, As1), As2 = [a([S2=c], C), a([S2=d], D)],
    append([[a([], K)], As1, As2], As),
    Forme = forme([Si1, s(S2, [], [c, d])], As, [x([S1=a, S2=c]), x([S1=a, S2=d]), x([S1=b, S2=d])]),
    compiler(Forme, Suff, Nec, Statut, Rs),
    % « option restante » : présente dans une lecture admissible (Rem) ; a et d ne sont dans aucune
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, B, C]))), assertion(equivalent(Nec, et([K, B, C]))).

:- end_tests(lectures_suffisante_temoin_spec).

% ================================================================================================================================
% 4. La nécessaire à contextes imbriqués (A1, T2 ; CM1, CM3 bis)
% ================================================================================================================================

:- begin_tests(lectures_necessaire_spec).

test(cm1_necessaire_imbriquee) :-
    cm1(Forme), compiler(Forme, Suff, Nec, Statut, Rs), k(K), a(A), b(B), c(C), d(D), s1(S1),
    assertion(equivalent(Nec, et([K, ou([et([A, ou([C, D])]), B])]))),
    assertion(equivalent(Suff, et([K, A, B, C, D]))),
    assertion(Statut == partielle), assertion(memberchk(lectures_en_desaccord(S1), Rs)),
    assertion(formule_bien_formee(Nec)), assertion(formule_bien_formee(Suff)).

test(cm1_chaque_lecture_implique_la_necessaire) :-      % la nécessaire plate échoue sur la lecture b (contre-modèle exécuté)
    cm1(Forme), compiler(Forme, _, Nec, _, _), adm(Forme, Rs),
    forall(member(R, Rs), ( faits_ref(Forme, R, Fs), assertion(implique(et(Fs), Nec)) )),
    % et avec inclusion.pl, sur la lecture b ; indetermine est un échec
    k(K), b(B), once(k04(connaissances_essai, [fr], Kn)),
    once(inclusion:inclusion(Kn, aucune, requete(b, et([K, B])), requete(nec, Nec), [langue_requete(fr)], V)),
    assertion(V == oui).

test(cm3bis_options_identiques_sites_dependants) :-
    cm3bis(Forme), compiler(Forme, Suff, Nec, Statut, Rs), k(K), a(A), c(C), s1(S1), s2(S2),
    assertion(Statut == partielle),
    assertion(memberchk(lectures_en_desaccord(S1), Rs)),
    assertion(\+ memberchk(lectures_en_desaccord(S2), Rs)),
    assertion(equivalent(Suff, et([K, A, C]))),
    assertion(equivalent(Nec, et([K, A]))),             % la nécessaire plate donnerait A et C : faux
    assertion(\+ implique(Nec, C)).

test(temoin_positif_sites_imbriques_identiques) :-
    % deux branches qui ouvrent chacune un site différent, de même contenu : sous-arbres identiques, compilee
    s1(S1), s2(S2), s3(S3), k(K), a(A), c(C),
    Forme = forme([s(S1, [], [a, b]), s(S2, [S1=a], [c, d]), s(S3, [S1=b], [e, f])],
                  [a([], K), a([S1=a], A), a([S1=b], A),
                   a([S1=a, S2=c], C), a([S1=a, S2=d], C), a([S1=b, S3=e], C), a([S1=b, S3=f], C)], []),
    compiler(Forme, Suff, Nec, Statut, Rs),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, A, C]))), assertion(equivalent(Nec, et([K, A, C]))).

test(limite_atome_conjoint_dans_la_suffisante_absent_de_la_necessaire) :-
    s1(S1), s3(S3), k(K), a(A), b(B), c(C), d(D), e(E),
    Forme = forme([s(S1, [], [a, b]), s(S3, [], [e, f])],
                  [a([], K), a([S1=a], A), a([S1=b], B), a([S3=e], C), a([S3=f], D), a([S1=a, S3=e], E)], []),
    compiler(Forme, Suff, Nec, _, _),
    assertion(equivalent(Suff, et([K, A, B, C, D, E]))),
    assertion(equivalent(Nec, et([K, ou([A, B]), ou([C, D])]))).

test(limite_option_vide_la_branche_vaut_vrai) :-
    s1(S1), k(K), a(A),
    compiler(forme([s(S1, [], [a, b])], [a([], K), a([S1=a], A)], []), Suff, Nec, Statut, Rs),
    assertion(equivalent(Nec, K)), assertion(equivalent(Suff, et([K, A]))),
    assertion(Statut == partielle), assertion(memberchk(lectures_en_desaccord(S1), Rs)),
    assertion(formule_bien_formee(Nec)).

:- end_tests(lectures_necessaire_spec).

% ================================================================================================================================
% 5. Identité syntaxique des sous-arbres (A3 ; CM2)
% ================================================================================================================================

:- begin_tests(lectures_identite_syntaxique_spec).

% deux options d'un site {a, b}, données comme listes de faits
deux_options(FsA, FsB, Statut, Rs, S) :-
    s1(S), k(K),
    findall(a([S=a], F), member(F, FsA), AsA), findall(a([S=b], F), member(F, FsB), AsB),
    append([[a([], K)], AsA, AsB], As),
    compiler(forme([s(S, [], [a, b])], As, []), _, _, Statut, Rs).

test(cm2_echange_agent_patient) :-
    cm2(Forme), compiler(Forme, Suff, _, Statut, Rs), s1(S1),
    assertion(Statut == partielle), assertion(memberchk(lectures_en_desaccord(S1), Rs)),
    assertion(implique(Suff, et([role(v(ev), agent, v(x)), role(v(ev), agent, v(y))]))).

test(positif_meme_contenu_apres_tri_aplatissement_dedoublonnage) :-
    R1 = relation(v(x), avec, v(y)), R2 = type(v(y), chien),
    deux_options([et([R1, R2])], [R2, R1, R1], St1, Rs1, _),
    assertion(St1 == compilee), assertion(sans_lectures(Rs1)),
    deux_options([et([R1, R2])], [et([R2, et([R1, R1])])], St2, Rs2, _),
    assertion(St2 == compilee), assertion(sans_lectures(Rs2)).

test(positif_ou_interne_trie) :-
    a(A), b(B), deux_options([ou([A, B])], [ou([B, A])], St, Rs, _),
    assertion(St == compilee), assertion(sans_lectures(Rs)).

test(negatif_equivalence_semantique_sans_identite_syntaxique) :-   % pas de normalisation, pas d'inclusion.pl (A3)
    deux_options([type(v(y), lionne)], [type(v(y), lionne), type(v(y), lion)], St, Rs, S),
    assertion(St == partielle), assertion(memberchk(lectures_en_desaccord(S), Rs)).

test(negatif_les_variables_de_mots_ne_se_renomment_pas) :-
    deux_options([type(v(e_1_1), chien)], [type(v(e_1_3), chien)], St, Rs, S),
    assertion(St == partielle), assertion(memberchk(lectures_en_desaccord(S), Rs)).

test(limite_variables_locales_au_site_renommees) :-              % hypothèse I5 sur le nom des variables locales
    s1(S), variable_locale(S, 1, L1), variable_locale(S, 2, L2),
    deux_options([type(L1, chien), relation(v(x), avec, L1)], [type(L2, chien), relation(v(x), avec, L2)], St, Rs, _),
    assertion(St == compilee), assertion(sans_lectures(Rs)).

test(inclusion_stricte_des_options_reste_partielle) :-          % § 3.4 et A3 : F-28/D3 non retenu dans cet incrément
    a(A), deux_options([A, relation(v(x), avec, v(y))], [A], St, Rs, S),
    assertion(St == partielle), assertion(memberchk(lectures_en_desaccord(S), Rs)).

:- end_tests(lectures_identite_syntaxique_spec).

% ================================================================================================================================
% 6. Site vidé (A2 ; CM4)
% ================================================================================================================================

:- begin_tests(lectures_site_vide_spec).

test(cm4_site_vide_calcul_sur_r_gram) :-
    s1(S), k(K), a(A), b(B), binaire(S, A, B, Site, As),
    compiler(forme([Site], [a([], K)|As], [x([S=a]), x([S=b])]), Suff, Nec, Statut, Rs),
    assertion(Statut == partielle),                             % jamais « invalide » par ou([])
    assertion(memberchk(aucune_lecture_admissible(S), Rs)),
    assertion(equivalent(Suff, et([K, A, B]))),                 % jamais K seul (plus permissif que toute lecture)
    assertion(equivalent(Nec, et([K, ou([A, B])]))),
    assertion(formule_bien_formee(Suff)), assertion(formule_bien_formee(Nec)).

test(temoin_une_option_gardee) :-
    s1(S), k(K), a(A), b(B), binaire(S, A, B, Site, As),
    compiler(forme([Site], [a([], K)|As], [x([S=b])]), Suff, _, Statut, Rs),
    assertion(Statut == compilee), assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)),
    assertion(equivalent(Suff, et([K, A]))).

test(limite_site_a_une_seule_valeur_exclue) :-
    s1(S), k(K), a(A),
    compiler(forme([s(S, [], [a])], [a([], K), a([S=a], A)], [x([S=a])]), Suff, Nec, Statut, Rs),
    assertion(Statut == partielle), assertion(memberchk(aucune_lecture_admissible(S), Rs)),
    assertion(equivalent(Suff, et([K, A]))), assertion(equivalent(Nec, et([K, A]))),
    assertion(formule_bien_formee(Suff)), assertion(formule_bien_formee(Nec)).

:- end_tests(lectures_site_vide_spec).

% ================================================================================================================================
% 7. La borne 4 096 (A5)
% ================================================================================================================================

produit(Rs, P) :- memberchk(trop_de_lectures(P), Rs).

% K « ou » binaires dans le noyau commun, à atomes tous différents
noyau_de_ou(K, As) :-
    findall(a([], ou([type(v(V), chien), type(v(V), cheval)])), ( between(1, K, I), format(atom(V), "y~w", [I]) ), As).

:- begin_tests(lectures_borne_spec).

test(positif_4096_accepte) :-
    binaires(12, Forme, []), compiler(Forme, _, _, _, Rs), assertion(\+ produit(Rs, _)).

test(negatif_8192_refuse) :-
    binaires(13, Forme, []), compiler(Forme, _, _, Statut, Rs),
    assertion(Statut == partielle), assertion(( produit(Rs, P), P =:= 8192 )).

test(limite_4097_un_de_trop) :-
    large(site(1, 1, 2), 17, S1, A1), large(site(1, 1, 4), 241, S2, A2), append([[a([], type(v(x), homme))], A1, A2], As),
    compiler(forme([S1, S2], As, []), _, _, Statut, Rs),
    assertion(Statut == partielle), assertion(( produit(Rs, P), P =:= 4097 )).

test(la_borne_porte_sur_les_options_restantes) :-
    binaires(13, forme(Ss, As, _), _),
    compiler(forme(Ss, As, [x([site(1, 1, 2)=a])]), _, _, _, Rs), assertion(\+ produit(Rs, _)).

% § 13, E6 : un produit pour la suffisante et un pour la nécessaire, chacun <= 4096 (leur cumul n'est pas borné)
test(limite_deux_produits_separes) :-          % des « ou » du noyau : suffisante 2^12, nécessaire 2^12
    noyau_de_ou(12, F), compiler(forme([], F, []), _, _, Statut, Rs),
    assertion(\+ produit(Rs, _)), assertion(Statut == compilee).

test(negatif_noyau_de_ou_au_dela) :-
    noyau_de_ou(13, F), compiler(forme([], F, []), _, _, Statut, Rs),
    assertion(Statut == partielle), assertion(( produit(Rs, P), P =:= 8192 )).

test(jamais_d_enumeration_des_lectures) :-                  % 2^40 lectures : linéaire (A3), ou le test échoue
    binaires(40, Forme, []), faits_de(Forme, F),
    call_with_time_limit(30, compiler_forme(F, _, _, Statut, Rs)),
    assertion(Statut == partielle), assertion(( produit(Rs, P), P =:= 2 ** 40 )).

:- end_tests(lectures_borne_spec).

% ================================================================================================================================
% 8. Ordre canonique et déterminisme (A6, § 7)
% ================================================================================================================================

position(F, As, I) :- nth0(I, As, _-F), !.

ou_de(et(Fs), O) :- !, member(F, Fs), ou_de(F, O).
ou_de(ou(Bs), ou(Bs)).

permutation_des_faits(Forme, forme(Ss, As, Xs)) :-
    Forme = forme(Ss0, As0, Xs0),
    random_permutation(Ss0, Ss1), maplist([s(I, C, V), s(I, C, P)]>>random_permutation(V, P), Ss1, Ss),
    random_permutation(As0, As), random_permutation(Xs0, Xs).

:- begin_tests(lectures_determinisme_spec).

test(positif_meme_resultat_apres_permutation) :-
    forall(member(G, [cm1, cm2, cm3, cm3bis]),
           ( call(G, Forme), compiler(Forme, S, N, St, Rs),
             forall(between(1, 10, _),
                    ( permutation_des_faits(Forme, P), compiler(P, S2, N2, St2, Rs2),
                      assertion(( G-S2-N2-St2-Rs2 == G-S-N-St-Rs )) )) )).

test(ordre_des_options_par_site_puis_valeur) :-
    s1(S1), s2(S2), k(K), a(A), b(B), c(C), d(D),
    Forme = forme([s(S2, [], [d, c]), s(S1, [], [b, a])],
                  [a([S2=d], D), a([S1=b], B), a([S2=c], C), a([S1=a], A), a([], K)], []),
    compiler(Forme, Suff, Nec, _, _),
    requetes:atomes(Suff, As), position(A, As, IA), position(B, As, IB), position(C, As, IC), position(D, As, ID),
    assertion(( IA < IB, IB < IC, IC < ID )),
    findall(O, ou_de(Nec, O), Ous),
    assertion(memberchk(ou([A, B]), Ous)), assertion(memberchk(ou([C, D]), Ous)).

test(limite_aucun_fait_ne_depend_de_l_environnement) :-
    cm1(Forme), compiler(Forme, S, N, St, Rs),
    setup_call_cleanup(
        ( setenv('OEDIPAMAAS_SURETE', '1'), setenv('OEDIPAMAAS_REFONTE', '1') ),
        compiler(Forme, S2, N2, St2, Rs2),
        ( unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE') )),
    assertion(S2-N2-St2-Rs2 == S-N-St-Rs).

:- end_tests(lectures_determinisme_spec).

% ================================================================================================================================
% 9. Propriété générale : formes factorisées tirées au hasard, contre l'oracle de la spécification écrit ci-dessus
% ================================================================================================================================

graine_fixe(20261224).
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G0), integer(G0) -> G = G0
    ;   get_time(T), G is truncate(T * 1000) mod 1000000007 ).
:- dynamic graine_tiree/1.
:- initialization(( graine_variable(G), retractall(graine_tiree(_)), assertz(graine_tiree(G)),
                    format(user_error, "test_lectures_spec : graines 20261224 (fixe) et ~d (OEDIPAMAAS_GRAINE)~n", [G]) )).

reservoir([type(v(y), chien), type(v(y), cheval), type(v(z), chat), type(v(z), vache), type(v(w), oiseau), type(v(w), poisson)]).

forme_aleatoire(forme(Sites, [a([], type(v(x), homme))|Atomes], Excl)) :-
    random_between(1, 4, N),
    sites_aleatoires(1, N, [], Sites),
    maplist(atomes_du_site, Sites, Ass), append(Ass, Atomes0),
    ( maybe(0.3), fait_conjoint(Sites, Conjoint) -> append(Atomes0, [Conjoint], Atomes) ; Atomes = Atomes0 ),
    random_between(0, 2, Ne), length(Excl, Ne), maplist(exclusion_aleatoire(Sites), Excl).

sites_aleatoires(I, N, Acc, Sites) :- I > N, !, reverse(Acc, Sites).
sites_aleatoires(I, N, Acc, Sites) :-
    R is 2 * I, Id = site(1, 1, R),
    (   Acc \== [], maybe(0.35)
    ->  random_member(s(P, CP, VP), Acc), random_member(V, VP), msort([P=V|CP], Ctx)
    ;   Ctx = [] ),
    ( maybe(0.3) -> Vals = [a, b, c] ; Vals = [a, b] ),
    I1 is I + 1, sites_aleatoires(I1, N, [s(Id, Ctx, Vals)|Acc], Sites).

atomes_du_site(s(Id, Ctx, Vals), As) :-
    option_aleatoire(Commune),
    ( maybe(0.45) -> Identiques = true ; Identiques = false ),
    findall(Os, ( member(_, Vals), ( Identiques == true -> Os = Commune ; option_aleatoire(Os) ) ), Oss),
    findall(a(C, F), ( nth0(I, Vals, V), nth0(I, Oss, Os), msort([Id=V|Ctx], C), member(F, Os) ), As).
option_aleatoire(Os) :-
    reservoir(R), random_between(0, 2, N), length(Os, N), maplist({R}/[X]>>random_member(X, R), Os).

% un atome de contexte conjoint de deux sites qui ne sont pas sur un même chemin (contexte non contradictoire)
fait_conjoint(Sites, a(C, type(v(u), renard))) :-
    findall(C0, ( member(s(A, CA, VA), Sites), member(s(B, CB, VB), Sites), A @< B,
                  \+ memberchk(A=_, CB), \+ memberchk(B=_, CA),
                  member(V, VA), member(W, VB), append([[A=V, B=W], CA, CB], L), sort(L, C0),
                  findall(S, member(S=_, C0), Ids), sort(Ids, Ids1), same_length(Ids, Ids1) ), Cs),
    Cs \== [], random_member(C, Cs).

exclusion_aleatoire(Sites, x(C)) :-
    random_member(s(Id, Ctx, Vs), Sites), random_member(V, Vs), msort([Id=V|Ctx], C0),
    (   maybe(0.4), random_member(s(Id2, Ctx2, Vs2), Sites), Id2 \== Id, Ctx2 == [], \+ memberchk(Id2=_, C0)
    ->  random_member(V2, Vs2), msort([Id2=V2|C0], C)
    ;   C = C0 ).

verifier_forme(Forme, Categorie) :-
    faits_de(Forme, F), adm(Forme, Adm),
    admissibles(F, A0), msort(A0, A1),
    ( A1 == Adm -> true ; throw(ecart(lectures_admissibles, Forme, attendu(Adm), obtenu(A1))) ),
    forall(member(R, Adm),
           ( faits_ref(Forme, R, FR), faits_lecture(F, R, L0), sort(L0, L),
             ( L == FR -> true ; throw(ecart(faits_de_la_lecture, Forme, R, attendu(FR), obtenu(L))) ) )),
    (   non_decidee(Forme) -> Categorie = non_decidee
    ;   compiler_forme(F, Suff, Nec, Statut, Raisons),
        % § 13 : A2 ne s'applique que si R_adm est vide (un site imbriqué vidé ne fait qu'exclure son contexte)
        ( Adm \== [], memberchk(aucune_lecture_admissible(_), Raisons)
          -> throw(ecart(aucune_lecture_avec_r_adm_non_vide, Forme, Raisons)) ; true ),
        suff_ref(Forme, SR), nec_ref(Forme, NR),
        ( equivalent(Suff, SR) -> true ; throw(ecart(suffisante, Forme, attendu(SR), obtenu(Suff))) ),
        ( equivalent(Nec, NR) -> true ; throw(ecart(necessaire, Forme, attendu(NR), obtenu(Nec))) ),
        ( formule_bien_formee(Suff), formule_bien_formee(Nec) -> true ; throw(ecart(mal_formee, Forme, Suff, Nec)) ),
        base_ref(Forme, Base),
        forall(member(R2, Base),
               ( faits_ref(Forme, R2, Q), ( implique(Suff, et(Q)), implique(et(Q), Nec) -> true
                                          ; throw(ecart(surete, Forme, R2, Suff, Nec)) ) )),
        desaccords(Forme, Des),
        (   Adm == []
        ->  Categorie = vide,
            ( Statut == partielle, memberchk(aucune_lecture_admissible(_), Raisons) -> true
            ; throw(ecart(statut_vide, Forme, Statut, Raisons)) )
        ;   Des == []
        ->  Categorie = compilee,
            ( Statut == compilee, sans_lectures(Raisons) -> true ; throw(ecart(statut_compilee, Forme, Statut, Raisons)) )
        ;   Categorie = desaccord,
            ( Statut == partielle, member(lectures_en_desaccord(X), Raisons), memberchk(X, Des),
              forall(member(lectures_en_desaccord(Y), Raisons), memberchk(Y, Des))
            -> true ; throw(ecart(statut_desaccord, Forme, attendus(Des), Statut, Raisons)) )
        )
    ).

tirer(Graine, N, Categories) :-
    set_random(seed(Graine)),
    findall(C, ( between(1, N, I), forme_aleatoire(Forme),
                 catch(( verifier_forme(Forme, C) -> true ; C = echec ), E,
                       ( format(user_error, "cas ~d, graine ~d : ~q~n", [I, Graine, E]), C = echec )),
                 ( C == echec -> !, true ; true ) ), Categories).

% un site ouvert dans une lecture grammaticale mais dans aucune lecture admissible
site_vide(Forme) :-
    adm(Forme, A), gram(Forme, G), Forme = forme(Ss, _, _),
    member(s(Id, _, _), Ss), member(Rg, G), memberchk(Id=_, Rg), \+ ( member(Ra, A), memberchk(Id=_, Ra) ), !.

:- begin_tests(lectures_generateur_spec).

test(formes_aleatoires_graine_fixe) :-
    graine_fixe(G), tirer(G, 300, Cs),
    assertion(\+ memberchk(echec, Cs)),
    % le générateur n'est pas vide : chaque classe de la spécification est tirée
    forall(member(C, [compilee, desaccord, vide]), assertion(memberchk(C, Cs))).

test(formes_aleatoires_graine_variable) :-
    graine_tiree(G), tirer(G, 300, Cs), assertion(\+ memberchk(echec, Cs)).

test(le_generateur_couvre_les_classes_du_paragraphe_13) :-
    graine_fixe(G), set_random(seed(G)),
    findall(Fm, ( between(1, 300, _), forme_aleatoire(Fm) ), Fms),
    assertion(( member(F1, Fms), adm(F1, R1), R1 \== [], site_vide(F1) )),          % site imbriqué vidé, R_adm non vide
    assertion(( member(F2, Fms), adm(F2, R2), R2 \== [], hors_chemin(F2, C2, Ci), \+ une_option_chacun(R2, Ci),
                member(R, R2), satisfait(R, C2) )).

:- end_tests(lectures_generateur_spec).

% ================================================================================================================================
% 10. § 13 : un fait dont le contexte joint deux sites (le contre-exemple à A3)
% ================================================================================================================================

% deux sites indépendants aux options identiques, et un atome E du seul contexte [s1=a, s3=e]
joint(Excl, forme([s(S1, [], [a, b]), s(S3, [], [e, f])],
                  [a([], K), a([S1=a], A), a([S1=b], A), a([S3=e], C), a([S3=f], C), a([S1=a, S3=e], E)], Excl)) :-
    s1(S1), s3(S3), k(K), a(A), c(C), e(E).

:- begin_tests(lectures_contexte_joint_spec).

test(negatif_sites_independants_sous_arbres_identiques_mais_fait_joint) :-
    joint([], Forme), compiler(Forme, Suff, Nec, Statut, Rs), s1(S1), s3(S3), k(K), a(A), c(C), e(E),
    assertion(Statut == partielle),
    assertion(( member(lectures_en_desaccord(X), Rs), ( X == S1 ; X == S3 ) )),
    assertion(forall(member(lectures_en_desaccord(Y), Rs), ( Y == S1 ; Y == S3 ))),
    assertion(equivalent(Suff, et([K, A, C, E]))), assertion(equivalent(Nec, et([K, A, C]))).

test(positif_une_seule_option_restante_a_chacun_des_sites) :-
    s1(S1), s3(S3), joint([x([S1=b]), x([S3=f])], Forme), compiler(Forme, Suff, Nec, Statut, Rs), k(K), a(A), c(C), e(E),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, A, C, E]))), assertion(equivalent(Nec, et([K, A, C]))).

test(limite_une_seule_option_a_un_des_deux_sites_seulement) :-
    s1(S1), s3(S3), joint([x([S1=b])], Forme), compiler(Forme, _, _, Statut, Rs),
    assertion(Statut == partielle),
    assertion(( member(lectures_en_desaccord(X), Rs), ( X == S1 ; X == S3 ) )).

% un contexte à plusieurs sites sur un seul chemin (site imbriqué) n'est pas concerné
test(limite_contexte_multiple_sur_un_seul_chemin) :-
    s1(S1), s2(S2), k(K), a(A), c(C),
    Forme = forme([s(S1, [], [a, b]), s(S2, [S1=a], [c, d])],
                  [a([], K), a([S1=b], A), a([S1=b], C), a([S1=a], A), a([S1=a, S2=c], C), a([S1=a, S2=d], C)], []),
    compiler(Forme, Suff, _, _, Rs),
    assertion(\+ memberchk(lectures_en_desaccord(S2), Rs)), assertion(equivalent(Suff, et([K, A, C]))).

:- end_tests(lectures_contexte_joint_spec).

% ================================================================================================================================
% 11. § 13 : un site imbriqué vidé avec R_adm non vide vaut exclu(c)
% ================================================================================================================================

imbrique_vide(Excl, forme([s(S1, [], [a, b]), s(S2, [S1=a], [c, d])],
                          [a([], K), a([S1=a], A), a([S1=b], B), a([S1=a, S2=c], C), a([S1=a, S2=d], D)], Excl)) :-
    s1(S1), s2(S2), k(K), a(A), b(B), c(C), d(D).

:- begin_tests(lectures_imbrique_vide_spec).

test(positif_vider_le_site_imbrique_exclut_son_contexte) :-
    s1(S1), s2(S2), imbrique_vide([x([S1=a, S2=c]), x([S1=a, S2=d])], Forme),
    compiler(Forme, Suff, Nec, Statut, Rs), k(K), b(B),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, B]))), assertion(equivalent(Nec, et([K, B]))),
    % comme exclu([s1=a])
    imbrique_vide([x([S1=a])], F2), compiler(F2, Suff2, Nec2, Statut2, _),
    assertion(Suff-Nec-Statut == Suff2-Nec2-Statut2).

test(negatif_r_adm_vide_la_contrainte_est_declaree_inoperante) :-
    s1(S1), s2(S2), imbrique_vide([x([S1=a, S2=c]), x([S1=a, S2=d]), x([S1=b])], Forme),
    compiler(Forme, Suff, Nec, Statut, Rs), k(K), a(A), b(B), c(C), d(D),
    assertion(Statut == partielle), assertion(memberchk(aucune_lecture_admissible(_), Rs)),
    assertion(equivalent(Suff, et([K, A, B, C, D]))),
    assertion(equivalent(Nec, et([K, ou([et([A, ou([C, D])]), B])]))).

test(limite_une_option_imbriquee_gardee) :-
    s1(S1), s2(S2), imbrique_vide([x([S1=a, S2=c]), x([S1=b])], Forme),
    compiler(Forme, Suff, Nec, Statut, Rs), k(K), a(A), d(D),
    assertion(Statut == compilee), assertion(sans_lectures(Rs)),
    assertion(equivalent(Suff, et([K, A, D]))), assertion(equivalent(Nec, et([K, A, D]))).

:- end_tests(lectures_imbrique_vide_spec).

% ================================================================================================================================
% 12. § 13 : prefere/2 est hors du calcul de la suffisante, de la nécessaire et du statut
% ================================================================================================================================

preference(C0, prefere(C, justif(accord, texte, essai))) :- msort(C0, C).

raisons_de_lecture(Rs, L) :-
    include([R]>>( R = lectures_en_desaccord(_) ; R = aucune_lecture_admissible(_) ; R = trop_de_lectures(_) ), Rs, L0),
    msort(L0, L).

% sans_effet(+Faits, +Preferences) : mêmes lectures, mêmes faits par lecture, même suffisante, même nécessaire, même statut
sans_effet(F, Ps) :-
    append(Ps, F, F1), append(F, Ps, F2),
    admissibles(F, As), compiler_forme(F, S, N, St, Rs), raisons_de_lecture(Rs, L),
    forall(member(G, [F1, F2]),
           ( admissibles(G, As1), compiler_forme(G, S1, N1, St1, Rs1), raisons_de_lecture(Rs1, L1),
             assertion(As1 == As), assertion(S1-N1-St1-L1 == S-N-St-L),
             forall(limit(20, member(A, As)),
                    ( faits_lecture(F, A, X0), sort(X0, X), faits_lecture(G, A, Y0),
                      exclude([Z]>>( Z = prefere(_, _) ), Y0, Y1), sort(Y1, Y), assertion(Y == X) )) )).

:- begin_tests(lectures_preference_spec).

test(positif_preferer_une_option_ne_change_rien) :-
    s1(S1), s2(S2), cm1(Forme), faits_de(Forme, F),
    preference([S1=a], P1), preference([S1=b], P2), preference([S1=a, S2=c], P3),
    forall(member(P, [P1, P2, P3]), sans_effet(F, [P])),
    compiler_forme(F, _, _, St, _), assertion(St == partielle).      % la préférence ne tranche pas un désaccord

test(negatif_prefere_n_est_pas_exclu) :-
    s1(S), k(K), a(A), b(B), binaire(S, A, B, Site, As),
    faits_de(forme([Site], [a([], K)|As], []), F), preference([S=a], P),
    admissibles([P|F], Adm0), msort(Adm0, Adm), assertion(Adm == [[S=a], [S=b]]),
    compiler_forme([P|F], Suff, Nec, Statut, _),
    assertion(Statut == partielle), assertion(equivalent(Suff, et([K, A, B]))), assertion(equivalent(Nec, et([K, ou([A, B])]))).

test(limite_toutes_les_options_preferees_et_contexte_vide) :-     % jamais aucune_lecture_admissible
    s1(S1), s2(S2), cm1(Forme), faits_de(Forme, F),
    preference([], P0), preference([S1=a], Pa), preference([S1=b], Pb), preference([S1=a, S2=c], Pc), preference([S1=a, S2=d], Pd),
    sans_effet(F, [P0, Pa, Pb, Pc, Pd]).

test(limite_preference_contraire_a_la_seule_lecture_restante) :-
    s1(S), k(K), a(A), b(B), binaire(S, A, B, Site, As),
    faits_de(forme([Site], [a([], K)|As], [x([S=a])]), F), preference([S=a], P), sans_effet(F, [P]),
    compiler_forme([P|F], Suff, _, Statut, _), assertion(Statut == compilee), assertion(equivalent(Suff, et([K, B]))).

test(preference_sur_un_contexte_joint) :-
    s1(S1), s3(S3), preference([S1=a, S3=e], P),
    forall(( member(X, [[], [x([S1=b]), x([S3=f])]]), joint(X, Forme) ), ( faits_de(Forme, F), sans_effet(F, [P]) )).

test(formes_aleatoires_graines_fixe_et_variable) :-
    graine_fixe(G1), graine_tiree(G2),
    forall(member(G, [G1, G2]),
           ( set_random(seed(G)),
             forall(between(1, 150, _),
                    ( forme_aleatoire(Forme), faits_de(Forme, F), preferences_aleatoires(Forme, Ps), sans_effet(F, Ps) )) )).

:- end_tests(lectures_preference_spec).

preferences_aleatoires(forme(Ss, _, _), Ps) :-
    random_between(1, 3, N), length(Ps0, N), maplist(preference_aleatoire(Ss), Ps0),
    % une fois sur trois : toutes les options d'un site sont préférées
    (   maybe(0.33), random_member(s(Id, C, Vs), Ss)
    ->  findall(P, ( member(V, Vs), preference([Id=V|C], P) ), Toutes), append(Ps0, Toutes, Ps)
    ;   Ps = Ps0 ).
preference_aleatoire(Ss, P) :-
    random_member(s(Id, C, Vs), Ss), random_member(V, Vs), ( maybe(0.15) -> preference([], P) ; preference([Id=V|C], P) ).
