/*  cm_audit.pl : contre-exemples de la revue Opus ciblée de PREUVE_VARIANTES_VIRGULE.md (F-34). Rôle : semantic-auditor.
    Code : extraction de 068e367 (git archive) dans ../src. K jouet des tests (connaissances_gen). Aucun K Iconclass.
    Prédicats de D et de Q_n^D : ceux de l'auteur (scripts/domaine_predicats.pl, scripts/qn_d.pl), inclus en lecture seule.
        cd ../src/tests/plunit && swipl -q -f none ../../../cm/cm_audit.pl */
:- encoding(utf8).
% Les prédicats de l'auteur (et leurs lambdas) sont chargés AVANT les modules du socle : chargé plus tôt, library(yall) les compile en
% prédicats auxiliaires qui ne reçoivent pas les variables globales Ts et P (récursion sans fin dans descendants/4).
:- include('/home/user/donnees/etudes/compilation_A_1412/lot3_mesures/variantes_virgule/scripts/domaine_predicats.pl').
:- initialization(main, main).

% ------------------------------------------------------------------ les prédicats de qn_d.pl (copiés sans changement : appliquer/4 et ses auxiliaires)
appliquer(Ts, X-Y, F0-C0, F-C) :-
    pos(X, P, I), pos(Y, P, J), descendants(Ts, P, J, Ds0), Sub = [J|Ds0],
    elements(F0, Es),
    partition([A]>>( var_de(A, V), pos(V, P, K), K == I ), Es, Gx0, R1),
    partition([A]>>( var_de(A, V), pos(V, P, K), memberchk(K, Sub) ), R1, Gy0, R0),
    aplatir(Gx0, Gx), aplatir(Gy0, Gy),
    (   Gx == [] -> C1 = ['GX_VIDE'|C0] ; C1 = C0 ),
    (   Gy == [] -> C2 = ['GY_VIDE'|C1] ; C2 = C1 ),
    (   member(nom(_, _), Gx) -> C3 = ['GX_NOM'|C2] ; C3 = C2 ),
    (   member(A, R0), var_de(A, V), pos(V, P, _) -> C = ['ATOME_DE_LA_PHRASE_HORS_GROUPES'|C3] ; C = C3 ),
    un(Gx, Fx), un(Gy, Fy), Ou = ou([Fx, Fy]),
    ( R0 == [] -> F = Ou ; F = et([Ou|R0]) ).
elements(et(Es0), Es) :- !, foldl([E, A0, A]>>( E = ou([_, _]) -> elements(E, Ee), append(A0, Ee, A) ; append(A0, [E], A) ), Es0, [], Es).
elements(ou([Fx, Fy]), Es) :- !, conj(Fx, Ex), conj(Fy, Ey), append(Ex, Ey, Es).
elements(A, [A]).
conj(et(Es), Es) :- !.
conj(A, [A]).
aplatir(Es, Es).
un([A], A) :- !.
un(As, et(As)).
var_de(A, V) :- arg(1, A, v(V)), !.
atomes(et(Es), As) :- !, foldl([E, A0, A]>>( atomes(E, Ae), append(A0, Ae, A) ), Es, [], As).
atomes(ou(Es), As) :- !, foldl([E, A0, A]>>( atomes(E, Ae), append(A0, Ae, A) ), Es, [], As).
atomes(A, [A]).
vrai(et(Es), Vs) :- !, forall(member(E, Es), vrai(E, Vs)).
vrai(ou(Es), Vs) :- !, member(E, Es), vrai(E, Vs), !.
vrai(A, Vs) :- memberchk(A-1, Vs).
implique(F, G) :- atomes(F, A1), atomes(G, A2), append(A1, A2, A0), sort(A0, As), length(As, K), K =< 16,
    forall(valuation(As, Vs), ( vrai(F, Vs) -> vrai(G, Vs) ; true )).
valuation([], []).
valuation([A|As], [A-B|Vs]) :- member(B, [0, 1]), valuation(As, Vs).

% ------------------------------------------------------------------ lecture écrite à la main pour affiner_formule (format mot/9 de test_necessaire_separee.pl)
lecture(Specs, Phrases) :- ( Specs = [P|_], is_list(P) -> Ps = Specs ; Ps = [Specs] ), lire_phrases(Ps, 0, Phrases).
lire_phrases([], _, []).
lire_phrases([P|Ps], D0, [phrase(Ms)|Rs]) :- lire_mots(P, 1, D0, nouveau, Ms, D1), lire_phrases(Ps, D1, Rs).
lire_mots([], _, D, _, [], D).
lire_mots([J|Js], I, Prec, Etat, [mot(I, F, L, U, Tr, 0, dep, Deb, Fin)|Ms], D) :-
    jeton_(J, F, U, L, Tr),
    (   Etat == nouveau, Prec == 0 -> Deb = 0 ; memberchk(F, [',', ';', ':', '.']) -> Deb = Prec ; Deb is Prec + 1 ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1, lire_mots(Js, I1, Fin, suite, Ms, D).
jeton_(J, J, 'PUNCT', J, []) :- atom(J), memberchk(J, [',', ';', ':', '.']), !.
jeton_(F-U-L, F, UU, L, []) :- !, upcase_atom(U, UU).
jeton_(F-U, F, UU, L, []) :- !, upcase_atom(U, UU), ( U == propn -> L = F ; downcase_atom(F, L) ).

:- use_module('../src/oedipamaas/socle/requetes', []).
:- use_module('../src/oedipamaas/socle/necessaire_separee', []).
:- use_module('../src/oedipamaas/socle/fidelite', []).
:- use_module('../src/tests/plunit/adaptation_04', []).
:- use_module('../src/tests/plunit/connaissances_gen', []).

% ------------------------------------------------------------------ outils
c(Id, Nom, Q1, Q2, Attendu) :-
    forall(member(Q-N, [Q1-'Q1', Q2-'Q2']), ( requetes:bien_formee(requete(x, Q), Es), ( Es == [] -> true ; format("  ~w mal formée : ~q~n", [N, Es]) ) )),
    catch(adaptation_04:comparer(connaissances_gen, aucune, requete(a, Q1), requete(b, Q2), V), E, V = erreur(E)),
    ( V = incomparables(_, _) -> V0 = incomparables ; V0 = V ),
    ( V0 == Attendu -> Ok = ok ; Ok = 'ÉCART' ),
    format("~w\t~w\t~q\tattendu ~w\t~w~n", [Id, Nom, V, Attendu, Ok]).
dire(Id, Nom, Valeur, Attendu) :- ( Valeur == Attendu -> Ok = ok ; Ok = 'ÉCART' ), format("~w\t~w\t~q\tattendu ~q\t~w~n", [Id, Nom, Valeur, Attendu, Ok]).
dans_d(L, Qs, Ts, Parts, Ty, Rs, X-Y, R) :- b_setval(participes, Parts), b_setval(ligne, ctx(Ty, Rs)), condition_d(L, Qs, Ts, X-Y, R).
bf(Id, F) :- requetes:bien_formee(requete(x, F), Es), dire(Id, 'Q_n^D bien formée (requetes:bien_formee/2)', Es, []).

main :-
    % ============ A. Q_n^D des exemples de la preuve : bonne forme
    bf(a1, ou([type(v(e_1_1),souffrance), et([type(v(e_1_3),mésaventure), nom(v(e_1_5),['SOCRATE','SOCRATES'])])])),
    bf(a2, ou([type(v(e_1_1),potion), et([type(v(e_1_3),philtre), type(v(e_1_5),amour)])])),
    bf(a3, ou([type(v(e_1_1),death), et([type(v(e_1_3),deathbed), type(v(e_1_6),saint), nom(v(e_1_6),['KILIAN'])])])),
    bf(a4, et([ou([type(v(e_1_1),souffrance), et([type(v(e_1_3),mésaventure), nom(v(e_1_5),['SOCRATE'])])]), nom(v(e_2_1),['PLATON'])])),

    % ============ B. Lemme 1, la condition du jumeau : sans `meme` dans Q1, une classe à une variable n'implique pas un `meme` de Q2
    S = type(v(x), souffrance), M = type(v(y), mesaventure),
    % b1 : attendu écrit d'abord « incomparables », faux : Φ_app² ⊑ Φ_app par le lemme 1 (h(v) = a ≡ b) ; la valeur juste est « contient »
    % (Φ_app ⋢ Φ_app² : le jumeau). Corrigé avant la dernière exécution ; la conclusion (la condition de chaîne non vide est nécessaire) est la même.
    c(b1, 'Φ_app (une variable) / Φ_app² (meme) : le jumeau', et([type(v(v), souffrance), type(v(v), mesaventure)]), et([type(v(a), souffrance), type(v(b), mesaventure), meme(v(a), v(b))]), contient),
    c(b2, 'Q_s (meme) / Φ_app² (meme) : la chaîne non vide', et([S, M, meme(v(x), v(y))]), et([type(v(a), souffrance), type(v(b), mesaventure), meme(v(a), v(b))]), equivalentes),

    % ============ C. d10 : « aucune note limite_necessaire » n'implique pas N1 = N0
    %  C1. F-5 (a), règle A-libre 5 (« a or b of x », of : sans note), change Nec SANS note dans une autre phrase de la ligne (Ψ_0)
    Specs = [['death'-noun, ',', 'deathbed'-noun, 'of'-adp, 'Kilian'-propn],
             ['cross'-noun, 'with'-adp, 'head'-noun, 'or'-cconj, 'bust'-noun, 'of'-adp, 'Christ'-propn]],
    lecture(Specs, Ph),
    N0 = et([type(v(e_1_1), death), type(v(e_1_3), deathbed), nom(v(e_1_5), ['KILIAN']),
             type(v(e_2_1), cross), type(v(e_2_3), head), type(v(e_2_5), bust), nom(v(e_2_7), ['CHRIST'])]),
    necessaire_separee:affiner_formule(en, Ph, [], N0, N1, Lims),
    format("c1\tF-5 (a) sur « death, deathbed of Kilian. cross with head or bust of Christ » : N1 = ~q ; notes = ~q~n", [N1, Lims]),
    ( N1 \== N0, Lims == [] -> format("c1\tN1 ≠ N0 sans aucune note limite_necessaire : d10 (« aucune note : N1 = N0 ») est réfuté\tok~n") ; format("c1\tpas de changement sans note\tÉCART~n") ),
    %  C2. la paire de la phrase 1 est dans D (prédicats de l'auteur ; d10 ne lit que les notes)
    Ts1 = [t(1,1,death,death,'NOUN',0,root), t(1,2,',',',','PUNCT',3,punct), t(1,3,deathbed,deathbed,'NOUN',1,appos),
           t(1,4,of,of,'ADP',5,case), t(1,5,'Kilian','Kilian','PROPN',3,nmod),
           t(2,1,cross,cross,'NOUN',0,root), t(2,2,with,with,'ADP',3,case), t(2,3,head,head,'NOUN',1,nmod), t(2,4,or,or,'CCONJ',5,cc),
           t(2,5,bust,bust,'NOUN',3,conj), t(2,6,of,of,'ADP',7,case), t(2,7,'Christ','Christ','PROPN',5,nmod)],
    Qs1 = et([type(v(e_1_1), death), type(v(e_1_3), deathbed), nom(v(e_1_5), ['KILIAN']), relation(v(e_1_3), of, v(e_1_5)), meme(v(e_1_1), v(e_1_3)),
              type(v(e_2_1), cross), type(v(e_2_3), head), type(v(e_2_5), bust), nom(v(e_2_7), ['CHRIST']),
              relation(v(e_2_1), with, v(e_2_3)), relation(v(e_2_1), with, v(e_2_5)), relation(v(e_2_5), of, v(e_2_7))]),
    dans_d(en, Qs1, Ts1, [], scene, [], e_1_1-e_1_3, R1), dire(c2, 'condition_d (d1 à d12) sur la ligne sans note', R1, dans_d),
    %  C3. Q_n^D construite par qn_d.pl à partir de N1 (non plate) : le ou de F-5 (a) est rouvert, renforcement
    foldl(appliquer(Ts1), [e_1_1-e_1_3], N1-[], QnC-_), format("c3\tQ_n^D (qn_d.pl) à partir de N1 : ~q~n", [QnC]),
    ( implique(N1, QnC) -> Imp = oui ; Imp = non ), dire(c3, 'N1 ⇒ Q_n^D (propositionnel)', Imp, non),
    PhiC = et([ou([type(v(v), death), et([type(v(v), deathbed), nom(v(z), ['KILIAN']), relation(v(v), of, v(z))])]),
               type(v(c), cross), ou([et([type(v(h), head), relation(v(c), with, v(h))]),
                                      et([type(v(b), bust), relation(v(c), with, v(b)), nom(v(k), ['CHRIST']), relation(v(b), of, v(k))])])]),
    c(c4, 'Φ (variantes étroit ; head ou bust of Christ) / Q_n^D de qn_d.pl', PhiC, QnC, incomparables),
    QnSure = et([ou([type(v(e_1_1), death), et([type(v(e_1_3), deathbed), nom(v(e_1_5), ['KILIAN'])])]),
                 type(v(e_2_1), cross), ou([type(v(e_2_3), head), et([type(v(e_2_5), bust), nom(v(e_2_7), ['CHRIST'])])])]),
    c(c5, 'Φ / Q_n^D qui garde le ou de N1 dans R0 (témoin)', PhiC, QnSure, incluse),

    % ============ D. deux paires de D (deux phrases) : qn_d.pl rouvre le ou de la première paire
    Ts2 = [t(1,1,souffrance,souffrance,'NOUN',0,root), t(1,2,',',',','PUNCT',3,punct), t(1,3,'mésaventures','mésaventure','NOUN',1,appos),
           t(1,4,de,de,'ADP',5,case), t(1,5,'Socrate','Socrate','PROPN',3,nmod),
           t(2,1,potion,potion,'NOUN',0,root), t(2,2,',',',','PUNCT',3,punct), t(2,3,philtre,philtre,'NOUN',1,appos),
           t(2,4,'d\'','de','ADP',5,case), t(2,5,amour,amour,'NOUN',3,nmod)],
    Qs2 = et([type(v(e_1_1), souffrance), type(v(e_1_3), mésaventure), nom(v(e_1_5), ['SOCRATE']), relation(v(e_1_3), de, v(e_1_5)), meme(v(e_1_1), v(e_1_3)),
              type(v(e_2_1), potion), type(v(e_2_3), philtre), type(v(e_2_5), amour), relation(v(e_2_3), de, v(e_2_5)), meme(v(e_2_1), v(e_2_3))]),
    N02 = et([type(v(e_1_1), souffrance), type(v(e_1_3), mésaventure), nom(v(e_1_5), ['SOCRATE']), type(v(e_2_1), potion), type(v(e_2_3), philtre), type(v(e_2_5), amour)]),
    dans_d(fr, Qs2, Ts2, [], scene, [], e_1_1-e_1_3, Rd1), dans_d(fr, Qs2, Ts2, [], scene, [], e_2_1-e_2_3, Rd2),
    dire(d1, 'les deux paires sont dans D', [Rd1, Rd2], [dans_d, dans_d]),
    foldl(appliquer(Ts2), [e_1_1-e_1_3, e_2_1-e_2_3], N02-[], Qn2-_), format("d2\tQ_n^D (qn_d.pl, deux paires) : ~q~n", [Qn2]),
    Phi2 = et([ou([type(v(v), souffrance), et([type(v(v), mésaventure), nom(v(z), ['SOCRATE']), relation(v(v), de, v(z))])]),
               ou([type(v(p), potion), et([type(v(p), philtre), type(v(q), amour), relation(v(p), de, v(q))])])]),
    c(d3, 'Φ_var^étr des deux paires / Q_n^D de qn_d.pl', Phi2, Qn2, incomparables),
    Qn2Sure = et([ou([type(v(e_1_1), souffrance), et([type(v(e_1_3), mésaventure), nom(v(e_1_5), ['SOCRATE'])])]),
                  ou([type(v(e_2_1), potion), et([type(v(e_2_3), philtre), type(v(e_2_5), amour)])])]),
    c(d4, 'Φ_var^étr des deux paires / Q_n^D partagée une fois en cinq groupes (témoin)', Phi2, Qn2Sure, incluse),

    % ============ E. d6 ne borne pas les descendants d'un det ou d'une ponctuation de X : un atome de la phrase hors de G_X et G_Y
    Ts3 = [t(1,1,'(','(','PUNCT',4,punct), t(1,2,'Pierre','Pierre','PROPN',1,nmod), t(1,3,')',')','PUNCT',1,punct),
           t(1,4,souffrance,souffrance,'NOUN',0,root), t(1,5,',',',','PUNCT',6,punct), t(1,6,'mésaventures','mésaventure','NOUN',4,appos),
           t(1,7,de,de,'ADP',8,case), t(1,8,'Socrate','Socrate','PROPN',6,nmod)],
    Qs3 = et([nom(v(e_1_2), ['PIERRE']), type(v(e_1_4), souffrance), type(v(e_1_6), mésaventure), nom(v(e_1_8), ['SOCRATE']),
              relation(v(e_1_6), de, v(e_1_8)), meme(v(e_1_4), v(e_1_6))]),
    dans_d(fr, Qs3, Ts3, [], scene, [], e_1_4-e_1_6, R3), dire(e1, 'condition_d : un nom propre sous une ponctuation de X', R3, dans_d),
    N03 = et([nom(v(e_1_2), ['PIERRE']), type(v(e_1_4), souffrance), type(v(e_1_6), mésaventure), nom(v(e_1_8), ['SOCRATE'])]),
    foldl(appliquer(Ts3), [e_1_4-e_1_6], N03-[], Qn3-Ctl3), format("e2\tQ_n^D : ~q ; contrôles : ~q~n", [Qn3, Ctl3]),
    Phi3 = ou([et([type(v(v), souffrance), nom(v(p), ['PIERRE']), relation(v(v), de, v(p))]), et([type(v(v), mésaventure), nom(v(z), ['SOCRATE']), relation(v(v), de, v(z))])]),
    c(e3, 'Φ_var^étr (Pierre rattaché au premier terme) / Q_n^D', Phi3, Qn3, incomparables),

    % ============ F. D et C17 ne sont pas disjoints : un `compound` (ou `flat`) de Y, introduit par « au », partie du corps
    Ts4 = [t(1,1,homme,homme,'NOUN',0,root), t(1,2,',',',','PUNCT',4,punct), t(1,3,une,un,'DET',4,det), t(1,4,corde,corde,'NOUN',1,appos),
           t(1,5,au,au,'ADP',6,case), t(1,6,cou,cou,'NOUN',4,compound)],
    Qs4 = et([type(v(e_1_1), homme), type(v(e_1_4), corde), type(v(e_1_6), cou), relation(v(e_1_4), au, v(e_1_6)), meme(v(e_1_1), v(e_1_4))]),
    dans_d(fr, Qs4, Ts4, [], scene, [], e_1_1-e_1_4, R4), dire(f1, 'condition_d : « homme, une corde au cou », cou en compound', R4, dans_d),
    fidelite:absolue_lue_comme_apposition_sur(Ts4, [type(v(e_1_1), homme), type(v(e_1_4), corde), type(v(e_1_6), cou), relation(v(e_1_4), au, v(e_1_6)), meme(v(e_1_1), v(e_1_4))], C17),
    dire(f2, 'C17 sur la même lecture', C17, [absolue_lue_comme_apposition(e_1_1, e_1_4)]),
    Ts5 = [t(1,1,homme,homme,'NOUN',0,root), t(1,2,',',',','PUNCT',4,punct), t(1,3,une,un,'DET',4,det), t(1,4,corde,corde,'NOUN',1,appos),
           t(1,5,au,au,'ADP',6,case), t(1,6,cou,cou,'NOUN',4,flat)],
    dans_d(fr, Qs4, Ts5, [], scene, [], e_1_1-e_1_4, R5), dire(f3, 'condition_d : la même, cou en flat', R5, dans_d),
    fidelite:absolue_lue_comme_apposition_sur(Ts5, [meme(v(e_1_1), v(e_1_4))], C17b),
    dire(f4, 'C17 sur la lecture flat', C17b, [absolue_lue_comme_apposition(e_1_1, e_1_4)]),
    % témoin : en nmod, d7 exclut (la preuve § 3.6)
    Ts6 = [t(1,1,homme,homme,'NOUN',0,root), t(1,2,',',',','PUNCT',4,punct), t(1,3,une,un,'DET',4,det), t(1,4,corde,corde,'NOUN',1,appos),
           t(1,5,au,au,'ADP',6,case), t(1,6,cou,cou,'NOUN',4,nmod)],
    dans_d(fr, Qs4, Ts6, [], scene, [], e_1_1-e_1_4, R6), dire(f5, 'témoin : cou en nmod, d7 exclut', R6, d7_second_terme),
    true.
