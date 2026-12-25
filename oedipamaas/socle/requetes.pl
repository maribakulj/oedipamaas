/*  Le langage des requêtes du noyau (docs/NOYAU.md, § 3) : forme et parcours.

    bien_formee(+Requete, -Erreurs)     Erreurs = [] si la requête est bien formée
    atomes(+Formule, -Atomes)           [Chemin-Atome] de tous les atomes et contraintes, dans l'ordre de la formule
    sous_formule(+Formule, +Chemin, -F) la sous-formule à cette position (indices à partir de 1)
    variables(+Terme, -Vs)              les variables v(_) d'un terme, sans doublon
    sorte(+Formule, +V, -Sorte)         referent | evenement
    L'atome complement(E, L, X) (NOYAU, § 3) relie l'événement E à X par la préposition L : E est de sorte événement, X
    de sorte référent, L un atome non vide comparé par égalité (ni hiérarchie, ni traversée des langues).
*/
:- module(requetes, [ bien_formee/2, atomes/2, sous_formule/3, variables/2, sorte/3, atome/1, contrainte/1, roles/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

atome(type(_, _)).
atome(nom(_, _)).
atome(propriete(_, _)).
atome(evenement(_, _)).
atome(role(_, _, _)).
atome(relation(_, _, _)).
atome(complement(_, _, _)).
atome(genre(_)).
contrainte(meme(_, _)).
contrainte(distincts(_, _)).
contrainte(nombre(_, _)).

% le vocabulaire fermé des rôles (NOYAU, § 1) ; les cinq derniers viennent de la diathèse des compléments (SPEC P3 v0.3, D-R1 (b))
roles([agent, patient, theme, instrument, destinataire, lieu, destination, source, accompagnement, beneficiaire, sujet]).

atomes(F, As) :- atomes(F, [], As0), reverse(As0, As1), As = As1.
atomes(F, Ch, As) :- atomes_(F, Ch, [], As).
atomes_(et(Fs), Ch, A0, A) :- !, enfants(Fs, Ch, 1, A0, A).
atomes_(ou(Fs), Ch, A0, A) :- !, enfants(Fs, Ch, 1, A0, A).
atomes_(F, Ch, A0, [C-F|A0]) :- reverse(Ch, C).
enfants([], _, _, A, A).
enfants([F|Fs], Ch, I, A0, A) :- atomes_(F, [I|Ch], A0, A1), I1 is I + 1, enfants(Fs, Ch, I1, A1, A).

sous_formule(F, [], F) :- !.
sous_formule(et(Fs), [I|Is], G) :- !, nth1(I, Fs, F), sous_formule(F, Is, G).
sous_formule(ou(Fs), [I|Is], G) :- nth1(I, Fs, F), sous_formule(F, Is, G).

variables(T, Vs) :- findall(V, sous_terme_variable(T, V), Vs0), list_to_set(Vs0, Vs).
sous_terme_variable(v(N), v(N)) :- !.
sous_terme_variable(T, V) :- compound(T), T \= v(_), T =.. [_|As], member(A, As), sous_terme_variable(A, V).

sorte(F, V, evenement) :- atomes(F, As), position_d_evenement(As, V), !.
sorte(_, _, referent).
% les positions de chaque sorte : un argument a une sorte fixe, sa bonne forme se vérifie atome par atome
position_d_evenement(As, V) :-
    ( member(_-evenement(V, _), As) ; member(_-role(V, _, _), As) ; member(_-complement(V, _, _), As) ).
position_de_referent(As, V) :-
    ( member(_-type(V, _), As) ; member(_-nom(V, _), As) ; member(_-propriete(V, _), As)
    ; member(_-role(_, _, V), As) ; member(_-relation(V, _, _), As) ; member(_-relation(_, _, V), As)
    ; member(_-complement(_, _, V), As) ).

bien_formee(requete(_, F), Es) :- \+ acyclic_term(F), !, Es = [cyclique].
bien_formee(requete(_, F), Es) :- \+ ground(F), !, Es = [non_close].       % une variable libre unifierait avec tout
bien_formee(requete(Id, F), Es) :- !,
    findall(E, erreur(F, E), Es0),
    ( atom(Id) -> Es = Es0 ; Es = [identifiant(Id)|Es0] ).
bien_formee(R, [pas_une_requete(R)]).

erreur(F, forme(G)) :- sous_terme_formule(F, G), \+ forme_connue(G).
erreur(F, ou_a_une_branche(G)) :- sous_terme_formule(F, G), G = ou(Fs), length(Fs, L), L < 2.
erreur(F, et_vide) :- sous_terme_formule(F, et([])).
erreur(F, variable_sans_atome(V)) :-
    atomes(F, As), variables(F, Vs), member(V, Vs),
    \+ ( member(_-A, As), atome(A), variables(A, Va), memberchk(V, Va) ).
erreur(F, deux_sortes(V)) :-
    atomes(F, As), variables(F, Vs), member(V, Vs),
    position_d_evenement(As, V), position_de_referent(As, V).
erreur(F, variable(V)) :- variables(F, Vs), member(V, Vs), V = v(N), \+ atom(N).
% une contrainte ne lie aucune variable : dans chaque sélection qui la contient, ses variables sont celles d'atomes
% de la même sélection (docs/NOYAU.md, § 3). Sans énumérer les sélections (leur nombre est exponentiel dans celui des
% « ou », D44) : une contrainte est liée si chacune de ses variables est garantie par un frère d'un « et » sur le
% chemin qui y mène ; un sous-arbre garantit une variable si toutes ses sélections la contiennent
erreur(F, contrainte_non_liee(Co)) :- once(mal_liee(F, [], Co)).
% une contrainte ne porte que sur des référents : les événements n'ont ni coréférence, ni distinction, ni nombre (D35)
erreur(F, contrainte_sur_evenement(V)) :-
    atomes(F, As), member(_-Co, As), contrainte(Co), Co =.. [_|Args], member(V, Args), V = v(_), sorte(F, V, evenement).
% `distincts(X, X)` ne peut être vrai d'aucune substitution : une requête qui l'exige est mal formée
erreur(F, distincts_reflexive(X)) :- atomes(F, As), member(_-distincts(X, Y), As), X == Y.
erreur(F, role_inconnu(R)) :- atomes(F, As), member(_-role(_, R, _), As), roles(Rs), \+ memberchk(R, Rs).
erreur(F, argument(A)) :- atomes(F, As), member(_-A, As), \+ arguments_valides(A).

forme_connue(et(L)) :- is_list(L).
forme_connue(ou(L)) :- is_list(L).
forme_connue(A) :- atome(A).
forme_connue(C) :- contrainte(C).

mal_liee(et(Fs), Ctx, Co) :- !,
    nth1(I, Fs, Fi), findall(V, ( nth1(J, Fs, Fj), J \== I, garanties(Fj, Gs), member(V, Gs) ), Vs),
    append(Ctx, Vs, Ctx1), mal_liee(Fi, Ctx1, Co).
mal_liee(ou(Fs), Ctx, Co) :- !, member(Fi, Fs), mal_liee(Fi, Ctx, Co).
mal_liee(Co, Ctx, Co) :- contrainte(Co), variables(Co, Vc), member(V, Vc), \+ memberchk(V, Ctx).
garanties(et(Fs), Vs) :- !, findall(V, ( member(Fi, Fs), garanties(Fi, Gi), member(V, Gi) ), Vs0), sort(Vs0, Vs).
garanties(ou([F|Fs]), Vs) :- !,
    garanties(F, V0), foldl(garanties_communes, Fs, V0, Vs).
garanties(A, Vs) :- atome(A), !, variables(A, Vs).
garanties(_, []).
garanties_communes(Fi, A0, A) :- garanties(Fi, Gi), intersection(A0, Gi, A).

sous_terme_formule(F, F).
sous_terme_formule(et(Fs), G) :- is_list(Fs), member(F, Fs), sous_terme_formule(F, G).
sous_terme_formule(ou(Fs), G) :- is_list(Fs), member(F, Fs), sous_terme_formule(F, G).

% un type, un prédicat, une propriété, une relation : un lemme (atome) ou un identifiant de concept de K (entier)
arguments_valides(type(v(_), T)) :- type_valide(T).
arguments_valides(nom(v(_), Ks)) :- is_list(Ks), Ks \== [], maplist(atom, Ks).
arguments_valides(propriete(v(_), P)) :- type_valide(P).
arguments_valides(evenement(v(_), P)) :- type_valide(P).
arguments_valides(role(v(_), R, v(_))) :- atom(R).
arguments_valides(relation(v(_), R, v(_))) :- type_valide(R).
arguments_valides(complement(v(_), L, v(_))) :- atom(L), L \== ''.
arguments_valides(genre(T)) :- type_valide(T).
arguments_valides(meme(v(_), v(_))).
arguments_valides(distincts(v(_), v(_))).
arguments_valides(nombre(v(_), K)) :- integer(K), K >= 1.
type_valide(T) :- ( atom(T) ; integer(T) ), !.

% les sélections d'une formule : tous les enfants d'un « et », un enfant d'un « ou »
selection(et(Fs), Sel) :- !, is_list(Fs), maplist(selection, Fs, Ss), append(Ss, Sel).
selection(ou(Fs), Sel) :- !, is_list(Fs), member(F, Fs), selection(F, Sel).
selection(A, [A]).
