:- encoding(utf8).
/*  Chantier R, R4a, version 2 : esquisses corrigées après l'étude contradictoire (R4_contradiction/CONTRADICTION.md).
    NON chargé par le moteur. Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt esquisses_v2.pl

    1. D0 : invariant D-R1 vérifié pour chaque option de Q-R2 sur TOUS les couples (champ, genre) du protocole (O5, O25).
    2. B1 : hypothèse de restriction nommée ; vérificateur indépendant qui recalcule l'ensemble admissible SANS la
       restriction, à partir des seules données (O15) ; il détecte le mutant cm_B_mutant_b1.
    3. C : relation figure/récit fonctionnelle (O20) ; valeur figurée complète, sans verdict d'aspect (O19).
*/
:- module(esquisses_v2, [principal/0]).

% =====================================================================================================================
% 1. D0 : routage, sous S0 (titre et sujet analysés à part, jamais dans le graphe figuré)
% =====================================================================================================================
genre(G) :- member(G, [description, cartel, notice, savant, inconnu, titre]).
champ(C) :- member(C, [texte, description, titre, sujet]).

% lecture(Option, Champ, Genre, Resultat). Resultat :
%   fig(affirme_represente)                 : graphe figuré, défaut du lecteur ;
%   fig(sous_hypothese(figuration_supposee)) : graphe figuré, chaque appui porte une hypothèse (Q-R2 (c)) ;
%   fig(non_ancre)                          : graphe figuré, portée non_ancre (aucun appui) ;
%   hors_fig(doc)                           : analyse séparée (S0), monde documentaire ;
%   refus                                   : erreur structurée (Q-R2 (e)).
lecture(_, description, _, fig(affirme_represente)).
lecture(_, texte, description, fig(affirme_represente)).
lecture(_, titre, _, hors_fig(doc)).                                   % S0
lecture(_, sujet, _, hors_fig(doc)).                                   % S0 et nouveau champ (Q-R2 (a))
lecture(Opt, texte, G, R) :- G \== description, lecture_genre(Opt, G, R).

% texte + genre titre : Q-R1 ; les autres genres non descriptifs : Q-R2 ; `inconnu` (défaut du protocole) : Q-R2 (i)/(ii).
lecture_genre(Opt, titre, R)  :- !, ( Opt = statu_quo -> R = fig(affirme_represente) ; Opt = refus -> R = refus ; R = hors_fig(doc) ).
lecture_genre(Opt, inconnu, R) :- !, ( Opt = refus -> R = refus ; R = fig(affirme_represente) ).   % (i) : inconnu = description
lecture_genre(statu_quo, _, fig(affirme_represente)).
lecture_genre(non_ancre, _, fig(non_ancre)).
lecture_genre(hypothese, _, fig(sous_hypothese(figuration_supposee))).
lecture_genre(refus, _, refus).

option(statu_quo). option(non_ancre). option(hypothese). option(refus).

% D-R1 (forte) : hors de la description déclarée, rien n'entre dans le graphe figuré avec un appui possible.
% D-R1 (faible) : hors de la description déclarée, rien n'entre sans hypothèse (n'empêche pas un code conditionnel :
%                 contraire au critère T2 du protocole R3 pour un texte sans description).
viole_forte(Opt, C, G) :- champ(C), genre(G), \+ (C == description), \+ (C == texte, G == description),
    lecture(Opt, C, G, R), R = fig(X), X \== non_ancre.
viole_faible(Opt, C, G) :- champ(C), genre(G), \+ (C == description), \+ (C == texte, G == description),
    lecture(Opt, C, G, fig(affirme_represente)).

d0 :-
    format("1. D0, invariant D-R1 par option de Q-R2 (inconnu lu comme description, sous-option (i))~n"),
    forall(option(O),
      ( findall(C-G, viole_forte(O, C, G), F0), sort(F0, F), findall(C-G, viole_faible(O, C, G), W0), sort(W0, W),
        format("  ~w~t~14| forte : ~w~n~t~16|faible : ~w~n", [O, F, W]) )),
    format("  => seul « refus » tient D-R1 forte sur tous les genres ; « non_ancre » la tient hors `inconnu` ;~n"),
    format("     « hypothese » ne tient que la forme faible (codes conditionnels sans description : T2).~n").

% =====================================================================================================================
% 2. B1 : restriction nommée et vérificateur indépendant
% =====================================================================================================================
% Données (les mêmes que l'esquisse B et le mutant de l'étude contradictoire).
observation(d6, o1). observation(d6, o2). observation(d6, o3). observation(d6, o4).
schema_couvre(e_crucifixion,    [o4]).
schema_couvre(e_erection_croix, [o1, o2, o3, o4]).
episode_designe(d6, e_crucifixion).                        % sortie de A⁻ (titre « La Crucifixion »)
meme_recit(e_crucifixion, passion). meme_recit(e_erection_croix, passion_ou_legende_a_verifier).

% Producteur B1 : restreint aux épisodes du récit désigné ; DOIT nommer la restriction et lister les non-examinés.
b1(Doc, sortie(Rendus, NonExamines, Hyps)) :-
    findall(E, ( schema_couvre(E, X), X \== [], episode_designe(Doc, D), meme_recit(D, R), meme_recit(E, R) ), R0), sort(R0, Rendus),
    findall(E, ( schema_couvre(E, X), X \== [], \+ memberchk(E, Rendus) ), N0), sort(N0, NonExamines),
    ( NonExamines == [] -> Hyps = [] ; Hyps = [h(candidats_restreints, recit_designe(Doc))] ).
% Mutant de l'étude contradictoire : même restriction, rien de nommé, rien de listé.
b1_mutant(Doc, sortie(Rendus, [], [])) :- b1(Doc, sortie(Rendus, _, _)).

% Vérificateur indépendant : il ne lit que les données (observations, schémas), jamais le producteur.
admissibles_independants(Doc, A) :-
    findall(E, ( schema_couvre(E, X), X \== [], forall(member(O, X), observation(Doc, O)) ), A0), sort(A0, A).
verifier_b(Doc, sortie(Rendus, NonEx, Hyps), Verdict) :-
    admissibles_independants(Doc, A),
    append(Rendus, NonEx, U0), sort(U0, U),
    (   U \== A -> Verdict = rejet(ensemble_different(attendu(A), obtenu(U)))
    ;   NonEx \== [], \+ memberchk(h(candidats_restreints, _), Hyps) -> Verdict = rejet(restriction_non_nommee)
    ;   Verdict = accepte ).

b :-
    format("2. B1 et vérificateur indépendant~n"),
    b1(d6, S), verifier_b(d6, S, V), format("  B1 v2     : ~w -> ~w~n", [S, V]),
    b1_mutant(d6, M), verifier_b(d6, M, Vm), format("  mutant B1 : ~w -> ~w~n", [M, Vm]).

% =====================================================================================================================
% 3. C : relation fonctionnelle ; valeur figurée complète
% =====================================================================================================================
% Côté figure, sans ancrage/2 : on ne rend pas un verdict d'aspect, mais la valeur complète du noyau pour
% « événement affirmé au moment figuré » (Belnap, certification par signe, hypothèses). Côté récit : par variante.
valeur_fig(v). valeur_fig(f). valeur_fig(n). valeur_fig(b).
valeur_rec(v). valeur_rec(f). valeur_rec(n). valeur_rec(b).

% Priorité déclarée (première clause qui s'applique) : contradictions d'abord, puis absence, puis comparaison.
relation(b, _, figure_contradictoire) :- !.
relation(_, b, recit_contradictoire) :- !.
relation(_, n, sans_objet) :- !.
relation(n, _, non_departage) :- !.
relation(F, R, concorde) :- F == R, !.
relation(f, v, ecart_figure_recit) :- !.          % f exige une réfutation GLOBALE certifiée (D1 du 29/11), comme en A
relation(v, f, ecart_figure_recit) :- !.

fonctionnelle :- forall(( valeur_fig(F), valeur_rec(R) ), ( findall(X, relation(F, R, X), Xs), Xs = [_] )).

enregistrement(Doc, Ev, Var, cmp(Doc, Ev, Var,
        figure(evenement_affirme_au_moment_figure, belnap(F), certification(C), hypotheses(H)),
        recit(R, HR), relation(Rel))) :-
    F = v, C = cert(pos(false), neg(false)), H = [h(lecture_sens, egorger), h(connaissance_non_attestee, wolf)],
    R = f, HR = [h(connaissance_non_attestee, redaction)],
    relation(F, R, Rel).

c :-
    ( fonctionnelle -> Fo = oui ; Fo = non ), format("3. C : relation fonctionnelle sur les 16 couples : ~w~n", [Fo]),
    enregistrement(d_o_c2, ev_egorger, v_gn22, E), format("  O-C2 refait : ~w~n", [E]),
    format("  (aucun verdict « accompli » sans ancrage/2 ; hypothèses de la figure conservées ; non certifié positivement)~n").

principal :- d0, b, c.
