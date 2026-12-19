/*  cm_f34.pl : comparaisons exécutées pour la preuve de renforcee(variantes_virgule) (F-34). Comparateur du noyau
    (inclusion.pl, par l'adaptateur des tests) et K jouet des tests (connaissances_gen : tout mot est son propre concept).
    Aucune connaissance K Iconclass. Code : extraction de 068e367 (worktree du lot 2) dans ../src.
        cd ../src/tests/plunit && swipl -q -f none ../../../cm/cm_f34.pl */
:- use_module('../src/oedipamaas/socle/requetes').
:- use_module('../src/tests/plunit/adaptation_04').
:- use_module('../src/tests/plunit/connaissances_gen', []).
:- encoding(utf8).
:- initialization(main, main).

c(Id, Nom, Q1, Q2, Attendu) :-
    G = connaissances_gen,
    forall(member(Q-N, [Q1-'Q1', Q2-'Q2']), ( requetes:bien_formee(requete(x, Q), Es), ( Es == [] -> true ; format("  ~w mal formée : ~q~n", [N, Es]) ) )),
    catch(( adaptation_04:comparer(G, aucune, requete(a, Q1), requete(b, Q2), V) ), E, V = erreur(E)),
    ( V = incomparables(_, _) -> V0 = incomparables ; V0 = V ),
    ( V0 == Attendu -> Ok = ok ; Ok = 'ÉCART' ),
    format("~w\t~w\t~q\tattendu ~w\t~w~n", [Id, Nom, V, Attendu, Ok]).

main :-
    S = type(v(x), souffrance), M = type(v(y), mesaventure), N = nom(v(z), ['SOCRATE', 'SOCRATES']), R = relation(v(y), de, v(z)),
    Sv = type(v(v), souffrance), Mv = type(v(v), mesaventure), Rv = relation(v(v), de, v(z)),
    Mw = type(v(w), mesaventure), Rw = relation(v(w), de, v(z)),
    Qs = et([S, M, N, R, meme(v(x), v(y))]),
    PhiVarPartage = et([ou([Sv, Mv]), N, Rv]),
    PhiVarEtroit = ou([Sv, et([Mv, N, Rv])]),
    PhiApp = et([Sv, Mv, N, Rv]),
    PhiApp2 = et([type(v(a), souffrance), type(v(b), mesaventure), meme(v(a), v(b)), N, relation(v(b), de, v(z))]),
    PhiEnum = et([Sv, Mw, N, Rw]),
    PhiEnumDist = et([Sv, Mw, N, Rw, distincts(v(v), v(w))]),
    Qn0 = et([S, M, N]),
    QnRempl = et([ou([S, M]), N]),
    QnD = ou([S, et([M, N])]),
    QsC = PhiVarPartage,
    % la suffisante (meme) contre chaque lecture
    c(s1, 'Q_s / Φ variantes, complément partagé', Qs, PhiVarPartage, incluse),
    c(s2, 'Q_s / Φ variantes, complément du second terme seul', Qs, PhiVarEtroit, incluse),
    c(s3, 'Q_s / Φ apposition, une variable (stricte : jumeau)', Qs, PhiApp, incluse),
    c(s4, 'Q_s / Φ apposition, deux variables et meme', Qs, PhiApp2, equivalentes),
    c(s5, 'Q_s / Φ énumération sans distinction', Qs, PhiEnum, incluse),
    c(s6, 'Q_s / Φ énumération avec distincts (hors des lectures sûres)', Qs, PhiEnumDist, incomparables),
    % la nécessaire
    c(n1, 'Φ variantes partagé / Q_n de D', PhiVarPartage, QnD, incluse),
    c(n2, 'Φ variantes étroit / Q_n de D', PhiVarEtroit, QnD, incluse),
    c(n3, 'Φ apposition / Q_n de D', PhiApp, QnD, incluse),
    c(n4, 'Φ apposition, deux variables / Q_n de D', PhiApp2, QnD, incluse),
    c(n5, 'Φ énumération / Q_n de D', PhiEnum, QnD, incluse),
    % n6 : l'attendu écrit d'abord était « incomparables » ; « contient » (N0 ⊆ Φ, Φ ⋢ N0) dit la même chose pour la nécessaire : Φ ⋢ N0.
    c(n6, 'Φ variantes étroit / Q_n tirée de Q_s (N0)', PhiVarEtroit, Qn0, contient),
    c(n7, 'Φ variantes étroit / Q_n par simple remplacement (ou des deux types)', PhiVarEtroit, QnRempl, incomparables),
    c(n8, 'Φ variantes partagé / Q_n par simple remplacement', PhiVarPartage, QnRempl, incluse),
    c(n9, 'N0 / Q_n de D (affaiblissement)', Qn0, QnD, incluse),
    c(n10, 'Q_s / Q_n de D', Qs, QnD, incluse),
    % l'option (c)
    c(u1, 'Q_s en union (c) / Φ apposition', QsC, PhiApp, contient),
    c(u2, 'Q_s en union (c) / Φ variantes étroit (renforcement)', QsC, PhiVarEtroit, incluse),
    % hors domaine : l'apposition mal rattachée et la tête de contexte
    % 71E11341 fr (développement), « naissance de Gershom, fils de Moïse » : l'apposition est rattachée à Gershom (hors de D : d4, d6)
    QsO = et([type(v(n), naissance), nom(v(o), ['GERSHOM']), relation(v(n), de, v(o)), type(v(f), fils), nom(v(l), ['MOISE']), relation(v(f), de, v(l)), meme(v(n), v(f))]),
    PhiO = et([type(v(n), naissance), nom(v(o), ['GERSHOM']), relation(v(n), de, v(o)), type(v(o), fils), nom(v(l), ['MOISE']), relation(v(o), de, v(l))]),
    c(h1, 'naissance de Gershom, fils de Moïse : Q_s / Φ', QsO, PhiO, incomparables),
    % un libellé synthétique « mariage, robe nuptiale » lu comme une tête de contexte suivie d'un objet
    QsB = et([type(v(b), mariage), type(v(g), robe), propriete(v(g), nuptial), meme(v(b), v(g))]),
    PhiB1 = et([type(v(g), robe), propriete(v(g), nuptial), type(v(b), mariage)]),
    PhiB2 = et([type(v(g), robe), propriete(v(g), nuptial), type(v(b), mariage), relation(v(g), pour, v(b))]),
    c(h2, 'mariage, robe nuptiale (synthétique) : Q_s / Φ contexte sans lien', QsB, PhiB1, incluse),
    c(h3, 'mariage, robe nuptiale (synthétique) : Q_s / Φ contexte avec lien', QsB, PhiB2, incomparables),
    % second exemple de Q_n (13D41 fr)
    QsP = et([type(v(e_1_1), potion), type(v(e_1_3), philtre), type(v(e_1_5), amour), relation(v(e_1_3), de, v(e_1_5)), meme(v(e_1_1), v(e_1_3))]),
    QnP = ou([type(v(e_1_1), potion), et([type(v(e_1_3), philtre), type(v(e_1_5), amour)])]),
    PhiP = ou([type(v(p), potion), et([type(v(p), philtre), type(v(q), amour), relation(v(p), de, v(q))])]),
    c(p1, '13D41 fr : Q_s / Φ variantes étroit', QsP, PhiP, incluse),
    c(p2, '13D41 fr : Φ variantes étroit / Q_n de D', PhiP, QnP, incluse),
    c(p3, '13D41 fr : Q_n tirée de Q_s / Q_n de D', et([type(v(e_1_1), potion), type(v(e_1_3), philtre), type(v(e_1_5), amour)]), QnP, incluse).
