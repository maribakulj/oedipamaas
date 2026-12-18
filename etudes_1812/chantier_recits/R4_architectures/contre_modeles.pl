:- encoding(utf8).
/*  Chantier R, phase R4a : contre-modèles minimaux exécutables (PROPOSITIONS.md, § 2.4). NON chargé par le moteur.

    Un modèle jouet, volontairement petit : une base par monde, des faits signés pos/neg, la valeur de Belnap d'un
    atome clos (v, f, b, n). Il ne reproduit pas le noyau ; il montre, pour chaque mutant, la valeur qui change.

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt contre_modeles.pl
*/
:- module(contre_modeles, [principal/0]).

% belnap(+Base, +Atome, -Valeur). Base : liste de pos(A) / neg(A). Monde ouvert : rien n'entre par absence.
belnap(Base, A, V) :-
    ( memberchk(pos(A), Base) -> P = 1 ; P = 0 ),
    ( memberchk(neg(A), Base) -> N = 1 ; N = 0 ),
    valeur(P, N, V).
valeur(1, 0, v). valeur(0, 1, f). valeur(1, 1, b). valeur(0, 0, n).

% -------------------------------------------------------------------------------------------------------------------
% CM1. Le récit versé dans K (connaissance sans index de monde) rend contradictoire un fait figuré certain.
% Description (fig) : « un vieillard égorge un garçon étendu, mort » ; titre : « Le Sacrifice d'Isaac ».
fig_cm1([pos(accompli(tuer(x, y))), pos(personne(x)), pos(personne(y))]).
% Récit Gn 22 (monde recit(gn22)) : l'immolation d'Isaac n'est pas accomplie (Gn 22, 11-13).
recit_cm1(gn22, [neg(accompli(tuer(abraham, isaac)))]).
% Affectation des rôles proposée par le titre (hypothèse) : x = abraham, y = isaac.
affectation_cm1([x-abraham, y-isaac]).

renomme(Sigma, pos(A), pos(B)) :- renomme_t(Sigma, A, B).
renomme(Sigma, neg(A), neg(B)) :- renomme_t(Sigma, A, B).
renomme_t(Sigma, T, U) :- atom(T), !, ( memberchk(U-T, Sigma) -> true ; U = T ).
renomme_t(Sigma, T, U) :- T =.. [F|As], maplist(renomme_t(Sigma), As, Bs), U =.. [F|Bs].

cm1 :-
    fig_cm1(F), recit_cm1(gn22, R), affectation_cm1(S),
    belnap(F, accompli(tuer(x, y)), V0),
    % Mutant : le fait du récit, ramené aux référents figurés par l'affectation, entre dans la base figurée.
    maplist(renomme(S), R, R1), append(F, R1, Fmut),
    belnap(Fmut, accompli(tuer(x, y)), V1),
    % Architecture C : le récit reste dans son monde ; la comparaison est un enregistrement à part.
    belnap(R, accompli(tuer(abraham, isaac)), Vr),
    format("CM1  figure seule : ~w ; mutant (récit dans K) : ~w ; C : figure ~w, récit(gn22) ~w, comparaison = ecart(figure ~w, recit ~w, sous ~w)~n",
           [V0, V1, V0, Vr, V0, Vr, S]).

% -------------------------------------------------------------------------------------------------------------------
% CM9. La clôture des mentions d'un texte fini (P1 du guide) convertie en négation figurée.
titre_cm9("Le Sacrifice d'Isaac", [sacrifice, isaac]).        % mentions du titre (domaine fini, clos par postulat)
fig_cm9([pos(vieillard(x)), pos(couteau(k)), pos(garcon(y))]).  % description sans ange (S04)

non_mentionne(Titre, Mot) :- titre_cm9(Titre, Ms), \+ memberchk(Mot, Ms).   % clôture légitime, monde « lettre »

cm9 :-
    fig_cm9(F),
    belnap(F, ange(_), V0),
    titre_cm9(T, _),
    ( non_mentionne(T, ange) -> Nm = vrai ; Nm = faux ),
    % Mutant : « le titre ne mentionne pas d'ange » devient ¬ange dans le monde figuré.
    belnap([neg(ange(_))|F], ange(_), V1),
    format("CM9  lettre : non_mentionne(titre, ange) = ~w ; figure : ange = ~w ; mutant : ange = ~w (réfutation tirée du silence)~n",
           [Nm, V0, V1]).

% -------------------------------------------------------------------------------------------------------------------
% CM3 (garantie 7). Une identification classée garde ses concurrentes ; un filtre par le rang les perd.
% Titre « La Crucifixion » ; la description montre des bourreaux qui dressent la croix avec des cordes.
observations_cm3([bourreaux, croix_dressee, cordes, christ_cloue]).
explication(e_crucifixion,    explique([christ_cloue]),                               indice(titre)).
explication(e_erection_croix, explique([bourreaux, croix_dressee, cordes, christ_cloue]), indice(aucun)).

% Préférence (ordre seulement) : l'ancrage par le titre d'abord, puis la couverture. Elle ne retire rien.
cle(E, k(A, NegC)) :- explication(E, explique(Xs), indice(I)), ( I == titre -> A = 0 ; A = 1 ), length(Xs, C), NegC is -C.
classement(L) :- findall(K-E, cle(E, K), KEs), keysort(KEs, S), pairs_values(S, L).

cm3 :-
    classement(L),
    L = [Premier|_],
    format("CM3  sortie B (toutes, ordonnées) : ~w ; mutant (meilleure seule) : [~w] : e_erection_croix perdue par son rang (garantie 7)~n",
           [L, Premier]).

% -------------------------------------------------------------------------------------------------------------------
% CM4 (garantie 1). Une seule identification survivante n'est pas une identification inconditionnelle.
cm4 :-
    Hyps = [hyp(identification_iconographique, episode(e_sacrifice_isaac)),
            hyp(inventaire_non_exhaustif, episodes(table_v1))],
    format("CM4  B, candidat unique : statut conditionnel, hypothèses ~w ; mutant : statut etabli, hypothèses [] (conditionnel devenu inconditionnel)~n",
           [Hyps]).

% -------------------------------------------------------------------------------------------------------------------
% CM5. L'inertie (négation par l'échec) dans le monde du récit invente un fait.
recit_cm5([pos(t(9, lie(isaac)))]).            % Gn 22, 9 : Abraham lie Isaac. Le texte ne dit pas quand il est délié.
tient_naf(Base, F, T) :-                       % mutant : F tient en T s'il a tenu avant et qu'aucune fin n'est dite
    member(pos(t(T0, F)), Base), T0 =< T, \+ member(pos(t(_, fin(F))), Base).
cm5 :-
    recit_cm5(R),
    ( tient_naf(R, lie(isaac), 19) -> Vm = v ; Vm = n ),
    belnap(R, t(19, lie(isaac)), Vc),
    format("CM5  « Isaac est encore lié au v. 19 » : mutant (inertie) ~w ; C (monde ouvert dans le récit) ~w~n", [Vm, Vc]).

% -------------------------------------------------------------------------------------------------------------------
% CM6. La quantification sur les variantes inventoriées prise pour une quantification sur la tradition.
variante(gn22,          [pos(fils_designe(isaac))]).
variante(coran37_trad_b, [pos(fils_designe(ismael))]).
valeurs_par_variante(Inv, A, Vs) :- findall(V-X, ( member(V, Inv), variante(V, B), belnap(B, A, X) ), Vs).
% Postulat de modèle narratif, déclaré (LANGAGE_REFERENCE § 3.13, D5) : dans une variante, un seul fils est désigné.
% Sans lui, la variante coranique donne n (non dit) pour « le fils est Isaac », et non f.
clot_unicite(B, B2) :- findall(neg(fils_designe(Y)), ( member(pos(fils_designe(X)), B), member(Y, [isaac, ismael]), Y \== X ), Ns), append(B, Ns, B2).
valeurs_par_variante_u(Inv, A, Vs) :- findall(V-X, ( member(V, Inv), variante(V, B), clot_unicite(B, B2), belnap(B2, A, X) ), Vs).
agrege(Vs, Ag) :- pairs_values(Vs, Xs), sort(Xs, S), ( S = [v] -> Ag = vrai_dans_l_inventaire ; Ag = selon_variante ).
cm6 :-
    valeurs_par_variante([gn22], fils_designe(isaac), V1), agrege(V1, A1),
    valeurs_par_variante([gn22, coran37_trad_b], fils_designe(isaac), V2), agrege(V2, A2),
    format("CM6  inventaire [gn22] : ~w ~w + hyp(inventaire_non_exhaustif) (mutant : « vrai ») ; inventaire complété : ~w ~w~n",
           [V1, A1, V2, A2]),
    valeurs_par_variante_u([gn22, coran37_trad_b], fils_designe(isaac), V3), agrege(V3, A3),
    format("     avec le postulat d'unicité déclaré : ~w ~w~n", [V3, A3]).

principal :- cm1, cm9, cm3, cm4, cm5, cm6.
