/*  Le moteur de satisfaction des requêtes, optimisé (docs/NOYAU.md, version 0.2, § 4 et 5).

    satisfaire(+K, +Graphe, +Requete, -Resultat)
    satisfaire(+K, +Graphe, +Requete, +Options, -Resultat)      Options : [budget(N), temps(Secondes), echeance(T)]
        temps(S) : une limite de temps ; dépassée, le résultat est resultat(incomplet, [temps_depasse], incomplet),
                   même si une solution certifiable avait été trouvée (le calcul interrompu n'est pas mis en forme)
        echeance(T) : une échéance absolue (T, un nombre : l'instant de get_time/1, en secondes) ; contrôlée de façon
                   coopérative aux points où le budget est consommé (chaque appui examiné) et au début de chaque requête,
                   elle donne, dépassée, le même résultat que temps(S) : resultat(incomplet, [temps_depasse], incomplet),
                   même si une solution certifiable avait été trouvée. C'est l'option que satisfaire_lot/5 honore (le
                   délai d'un document est une échéance commune à toutes ses requêtes), et satisfaire/5 aussi ;
                   aucun call_with_time_limit : à échéance donnée, le calcul est déterministe. Sans elle, rien ne change.
                   Une requête mal formée reste une erreur (satisfaire/5) ou mal_formee(Erreurs) (satisfaire_lot/5),
                   même en retard.
        K        le module de connaissances (docs/NOYAU.md, § 2)
        Graphe   la liste des assertions d'un document, validée (assertions:valider/2) ; invalide : une erreur
                 graphe_invalide(Erreurs)
        Requete  requete(Id, Formule), bien formée ; sinon une erreur requete_mal_formee(Id, Erreurs)
        Resultat resultat(Statut, Elements, Complet)
          Statut   etablie | etablie_sous_hypotheses | contradictoire | non_certifiee | ecartee | inconnue | incomplet
          Elements etablie, etablie_sous_hypotheses : les preuves (preuve/6) ;
                   contradictoire, non_certifiee : les substitutions minimales, avec leur détail ;
                   ecartee : refutation(Sigma, substitution, Fondements) pour chaque substitution minimale fausse
                     (D31 : la portée est la substitution partielle, jamais la notation ni le document ; les
                     fondements : auteur, cite(Source), documentaire(Source de K), texte (une contrainte du graphe)) ;
                   inconnue, incomplet : partiel(Satisfaits, Manquants) (jamais une preuve)
          Complet  complet | incomplet (budget épuisé, ou échéance dépassée : Elements vaut alors [temps_depasse])

    solutions_classees(+K, +Graphe, +Requete, -Vue) : la vue que le moteur de référence doit reproduire exactement
        vue(Certifiables, Contradictoires, NonCertifiees, Fausses)
          Certifiables   [cert(Classe, Sigma, Selection)] ; Classe : vraie | sous_hypotheses(Hs)
          les trois autres : les substitutions minimales de chaque classe, triées

    Le graphe est chargé dans un module temporaire, propre à l'appel : deux documents ne se mêlent jamais.
*/
:- module(satisfaction, [ satisfaire/4, satisfaire/5, satisfaire_lot/4, satisfaire_lot/5, solutions_classees/4, version_noyau/1,
                          budget/1, empreinte/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(solution_sequences)).
:- use_module(library(yall)).
:- use_module(library(time)).
:- use_module(library(assoc)).
:- use_module(requetes).
:- use_module(assertions, [valider/2]).

version_noyau('noyau 0.3').
budget(300000).                  % appuis examinés par requête

satisfaire(K, G, Q, R) :- satisfaire(K, G, Q, [], R).
satisfaire(K, G, Q, Opts, R) :-
    ( nonvar(Q), Q = requete(Id, F) -> true ; throw(error(requete_mal_formee(inconnu, [pas_une_requete(Q)]), _)) ),
    options_valides(Opts),
    (   memberchk(temps(T), Opts)                 % la limite de temps couvre aussi la validation (D44)
    ->  catch(call_with_time_limit(T, ( controler(G, requete(Id, F)),
                                        in_temporary_module(M, charger(M, G), resoudre(K, M, Id, F, Opts, R)) )),
              time_limit_exceeded, R = resultat(incomplet, [temps_depasse], incomplet))
    ;   controler(G, requete(Id, F)),
        in_temporary_module(M, charger(M, G), resoudre(K, M, Id, F, Opts, R))
    ).

% les options : une liste close de budget(N), N entier >= 1 ou inf, temps(S), S nombre > 0, et echeance(T), T nombre ;
% sinon une erreur
options_valides(Opts) :-
    (   is_list(Opts), ground(Opts), forall(member(O, Opts), option_valide(O)) -> true
    ;   throw(error(options_invalides(Opts), _))
    ).
option_valide(budget(N)) :- ( N == inf -> true ; integer(N), N >= 1 ).
option_valide(temps(S)) :- number(S), S > 0.
option_valide(echeance(T)) :- number(T).

satisfaire_lot(K, G, Qs, Rs) :- satisfaire_lot(K, G, Qs, [], Rs).
% Options : [budget(N), echeance(T)] : le budget de chaque requête ; l'échéance (absolue) commune à toutes les requêtes
% du lot. temps(S), accepté comme avant, n'est pas honoré ici : une limite relative serait recalculée à chaque requête.
satisfaire_lot(K, G, Qs, Opts, Rs) :-
    ( is_list(Qs) -> true ; throw(error(requetes_pas_une_liste(Qs), _)) ),
    options_valides(Opts),
    controler(G, requete(r, genre(x))),
    in_temporary_module(M, charger(M, G), resoudre_toutes(K, M, Qs, Opts, Rs)).
resoudre_toutes(K, M, Qs, Opts, Rs) :- maplist(resoudre_une(K, M, Opts), Qs, Rs).
resoudre_une(K, M, Opts, Q, Id-R) :-
    (   nonvar(Q), Q = requete(Id, F)
    ->  requetes:bien_formee(requete(Id, F), Es),
        ( Es \== [] -> R = mal_formee(Es) ; resoudre(K, M, Id, F, Opts, R) )
    ;   Id = inconnu, R = mal_formee([pas_une_requete(Q)])
    ).

solutions_classees(K, G, requete(Id, F), Vue) :-
    controler(G, requete(Id, F)),
    in_temporary_module(M, charger(M, G), vue(K, M, F, [budget(inf)], Vue)).

controler(G, requete(Id, F)) :-
    requetes:bien_formee(requete(Id, F), Es),
    ( Es \== [] -> throw(error(requete_mal_formee(Id, Es), _)) ; true ),
    assertions:valider(G, Eg),
    ( Eg \== [] -> throw(error(graphe_invalide(Eg), _)) ; true ).

% l'empreinte d'un graphe : celle de ses assertions triées
empreinte(G, H) :- msort(G, Gs), variant_sha1(Gs, H).

% --- Le graphe -------------------------------------------------------------------------------------------------------

predicats([entite/3, nom/4, propriete/4, evenement/3, role/3, relation/5, coref/2, distinct/2, nombre/2, polarite/2,
           modalite/2, portee/2, enonciateur/2, alternative/2, passage/3, classe/2, empreinte/1, cert/1, compteur/1, limite/1, echeance/1]).

charger(M, G) :-
    predicats(Ps), forall(member(P, Ps), dynamic(M:P)),
    forall(( member(F, G), functor(F, N, A), memberchk(N/A, Ps) ), assertz(M:F)),
    forall(M:entite(E, _, _), ( representant(M, E, R), assertz(M:classe(E, R)) )),
    empreinte(G, H), assertz(M:empreinte(H)).

representant(M, E, R) :- composante(M, [E], [E], C), min_member(R, C).
composante(_, [], Vus, Vus).
composante(M, [X|Xs], Vus, C) :-
    findall(Y, ( ( M:coref(X, Y) ; M:coref(Y, X) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(Vus, Ys, Vus1), append(Xs, Ys, Xs1), composante(M, Xs1, Vus1, C).
classes(M, Rs) :- findall(R, M:classe(_, R), Rs0), sort(Rs0, Rs).

% --- Les états des appuis (§ 1) --------------------------------------------------------------------------------------

qualifie(M, A, Pol, Ctx, Q) :-
    M:polarite(A, Pol), M:modalite(A, affirme), M:portee(A, Ctx), M:enonciateur(A, Q),
    \+ ( M:alternative(_, As), memberchk(A, As) ).
present(M, E) :- qualifie(M, E, pos, represente, _), !.
present_auteur(M, E) :- qualifie(M, E, pos, represente, auteur), !.
% l'énonciateur d'un appui positif : celui de l'assertion, sauf si un porteur n'est présent que selon une autre source
% (D25 : « l'auteur dit qu'il s'appelle Pierre » d'un homme dont seul un catalogue dit qu'il est là n'est pas de l'auteur)
effectif(M, Q0, Es, Q) :-
    (   Q0 == auteur, member(E, Es), \+ present_auteur(M, E) -> once(qualifie(M, E, pos, represente, Q1)), Q = Q1
    ;   Q = Q0
    ).
% une entité niée nue : rien d'autre n'en est dit (ni nom, propriété, relation, rôle, nombre, distinction) ; niée, elle
% nie le type seul (« pas de lion ») ; restreinte (« pas de lion mort »), elle nie une description, qui ne se répartit
% pas sur ses atomes (§ 1, D23)
nue(M, E) :-
    \+ M:nom(_, E, _, _), \+ M:propriete(_, E, _, _), \+ M:relation(_, E, _, _, _), \+ M:relation(_, _, _, E, _),
    \+ M:role(_, _, E), \+ M:nombre(E, _), \+ M:distinct(E, _), \+ M:distinct(_, E).
% la classe a un membre présent : la négation y est prédicative (« ce personnage n'est pas un saint »)
predicative(M, R) :- M:classe(E, R), present(M, E), !.

% --- Les liens (§ 2) -------------------------------------------------------------------------------------------------

% D30 (décision du propriétaire, 27/11) : un mot polysémique n'établit pas tous ses sens à la fois. Les sens
% conceptuels d'un mot sont ses identifiants de concepts (entiers) s'il en a, sinon ses sens (le mot lui-même : D20).
% Un lien positif part d'un de ces sens ; il est certain si chacun atteint le type (une conclusion commune à toutes les
% lectures), sinon il ne fonde qu'une hypothèse (sens_suppose). Une négation est certaine si chaque nœud du type
% demandé est inclus dans chaque sens du mot nié ; sinon, possible, elle ne réfute rien mais fait de la conclusion
% positive une conclusion sous hypothèse (negation_autre_sens). La lexicalisation n'est jamais une inclusion.
sens_conceptuels(K, Cat, W, Ss) :-
    findall(S, K:sens(Cat, W, S), Ss0), sort(Ss0, Ss1), include(integer, Ss1, Is), ( Is \== [] -> Ss = Is ; Ss = Ss1 ).
noeuds_demandes(_, _, T, [T]) :- integer(T), !.
noeuds_demandes(K, Cat, T, Ns) :- sens_conceptuels(K, Cat, T, Ns).

lien_pos(K, Cat, W, T, chemin(W, Ch)) :- sens_conceptuels(K, Cat, W, Ss), member(S0, Ss), chemin_court(K, sous, S0, T, Ch).
lien_pos_certain(K, Cat, W, T) :-
    sens_conceptuels(K, Cat, W, Ss), Ss \== [], forall(member(S, Ss), once(chemin_court(K, sous, S, T, _))).
lien_neg(K, Cat, T, W, chemin_inclus(T, Ch, W)) :-
    noeuds_demandes(K, Cat, T, Ns), Ns \== [], sens_conceptuels(K, Cat, W, Ws), Ws \== [],
    forall(( member(N, Ns), member(Sw, Ws) ), once(chemin_court(K, inclus, N, Sw, _))),
    Ns = [N0|_], Ws = [Sw0|_], once(chemin_court(K, inclus, N0, Sw0, Ch)).
lien_neg_possible(K, Cat, T, W, chemin_inclus(T, Ch, W)) :-
    noeuds_demandes(K, Cat, T, Ns), sens_conceptuels(K, Cat, W, Ws),
    once(( member(N, Ns), member(Sw, Ws), chemin_court(K, inclus, N, Sw, Ch) )),
    \+ lien_neg(K, Cat, T, W, _).
lien_signe(neg, K, Cat, T, W, L) :- lien_neg(K, Cat, T, W, L).
lien_signe(negp, K, Cat, T, W, L) :- lien_neg_possible(K, Cat, T, W, L).
signe_negatif(neg). signe_negatif(negp).
% le type demandé comme nœud de départ : un identifiant de concept (entier) est lui-même son nœud (D27), un mot passe
% par ses sens
% un plus court chemin de S0 à T, par un parcours en largeur où chaque nœud n'est vu qu'une fois : le coût est celui du
% nombre de nœuds atteignables, pas celui du nombre de chemins simples (exponentiel dans une hiérarchie à héritage
% multiple, D43) ; T non lié : chaque nœud atteignable, avec un chemin
chemin_court(K, P, S0, T, Ch) :-
    atteignables(K, P, S0, Ns),
    (   nonvar(T) -> member(T0-Ch0, Ns), T0 == T, !, Ch = Ch0
    ;   member(T-Ch, Ns)
    ).
% mis en table : les connaissances K ne changent pas pendant une session ; le même nœud est atteint des centaines de
% milliers de fois quand chaque sens est vérifié (D30) ; la table ne change aucun résultat, seulement le temps
:- table atteignables/4.
atteignables(K, P, S0, Ns) :-
    list_to_assoc([S0-t], Vus), parcours(K, P, [S0-[S0]], Vus, Ns0), reverse(Ns0, Ns1),
    findall(N-Ch, ( member(N-R, Ns1), reverse(R, Ch) ), Ns).
parcours(_, _, [], _, []).
parcours(K, P, [N-R|File], Vus0, [N-R|Ns]) :-
    findall(S1, pas(K, P, N, S1), Ss0), list_to_set(Ss0, Ss),
    foldl(voir(R), Ss, Vus0-[], Vus-Nouveaux0), reverse(Nouveaux0, Nouveaux),
    append(File, Nouveaux, File1), parcours(K, P, File1, Vus, Ns).
voir(R, S1, Vus0-Acc, Vus-Acc1) :-
    (   get_assoc(S1, Vus0, _) -> Vus = Vus0, Acc1 = Acc
    ;   put_assoc(S1, Vus0, t, Vus), Acc1 = [S1-[S1|R]|Acc]
    ).
pas(K, sous, S, S1) :- K:sous(S, S1).
pas(K, inclus, S, S1) :- K:inclus(S, S1).

lien_de_nom(K, Nom, Ks, L) :-
    K:cle_de_nom(Nom, C),
    (   memberchk(C, Ks) -> L = cle(C)
    ;   member(Ka, Ks), alias_clos(K, C, Ka) -> L = alias(C, Ka)
    ).
% l'alias est clos par le noyau (réflexif, symétrique, transitif), quel que soit K (D33)
alias_clos(K, A, B) :- A \== B, alias_atteint(K, [A], [A], B).
alias_atteint(_, _, Vus, B) :- memberchk(B, Vus), !.
alias_atteint(K, Front, Vus, B) :-
    findall(Y, ( member(X, Front), ( K:alias(X, Y) ; K:alias(Y, X) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    Ys \== [], append(Vus, Ys, Vus1), alias_atteint(K, Ys, Vus1, B).
meme_nom(K, A, B) :- ( A == B -> true ; alias_clos(K, A, B) ).

% --- Les appuis d'un atome -------------------------------------------------------------------------------------------

% appui(+K, +M, ?AtomeInstancie, ?Signe, -Enonciateur, -Appui) ; compte les appuis examinés (le budget)
appui(K, M, A, S, Q, Ap) :- appui_(K, M, A, S, Q, Ap), compter(M).

appui_(K, M, type(R, T), pos, Q, appui(E, E, P, L)) :-
    M:entite(E, W, P), W \== nom_propre, M:classe(E, R), qualifie(M, E, pos, represente, Q), lien_pos(K, n, W, T, L).
% une entité niée (« pas de lion ») dit qu'aucun référent de ce type n'est figuré : elle appuie négativement le type
% de tout référent (docs/NOYAU.md, § 1)
% une entité niée nue : prédicative (sa classe a un membre présent), elle nie le type de sa classe ; seule dans sa
% classe, elle dit qu'aucun référent de ce type n'est figuré (« pas de lion ») et nie le type de tout référent (§ 1)
appui_(K, M, type(R, T), Sg, Q, appui(E, E, P, L)) :-
    signe_negatif(Sg),
    M:entite(E, W, P), W \== nom_propre, qualifie(M, E, neg, represente, Q), nue(M, E), lien_signe(Sg, K, n, T, W, L),
    M:classe(E, R0),
    (   predicative(M, R0) -> R = R0
    ;   \+ ( M:classe(E2, R0), E2 \== E )              % seule dans sa classe : existentielle
    ->  ( var(R) -> classes(M, Rs), member(R, Rs) ; true )
    ).                                                 % une classe d'autres membres, aucun présent : rien
appui_(K, M, nom(R, Ks), pos, Q, appui(A, E, P, L)) :-
    M:nom(A, E, Nom, P), M:classe(E, R), qualifie(M, A, pos, represente, Q0), present(M, E), lien_de_nom(K, Nom, Ks, L),
    effectif(M, Q0, [E], Q1), Q = Q1.
% une liste de noms est une disjonction : elle n'est niée que si chacun de ses noms l'est (D24)
appui_(K, M, nom(R, [K1|Kr]), neg, Q, Ap) :-
    nom_nie(K, M, R, K1, Q, Ap), forall(member(Ki, Kr), nom_nie(K, M, R, Ki, _, _)).
appui_(K, M, propriete(R, Pr), pos, Q, appui(A, E, P, L)) :-
    M:propriete(A, E, W, P), M:classe(E, R), qualifie(M, A, pos, represente, Q0), present(M, E), lien_pos(K, a, W, Pr, L),
    effectif(M, Q0, [E], Q1), Q = Q1.
appui_(K, M, propriete(R, Pr), Sg, Q, appui(A, E, P, L)) :-
    signe_negatif(Sg),
    M:propriete(A, E, W, P), M:classe(E, R), qualifie(M, A, neg, represente, Q), present(M, E),
    lien_signe(Sg, K, a, Pr, W, L).
appui_(K, M, evenement(V, Pr), pos, Q, appui(V, V, P, L)) :-
    M:evenement(V, W, P), qualifie(M, V, pos, represente, Q), lien_pos(K, v, W, Pr, L).
% un événement nié nie une description (son prédicat et ses rôles) : il nie le prédicat d'un événement présent qui a
% les mêmes rôles vers les mêmes référents, et rien d'autre ; ses rôles ne sont pas niés un à un (§ 1, D23)
appui_(K, M, evenement(V, Pr), Sg, Q, appui(N, N, P, L)) :-
    signe_negatif(Sg),
    M:evenement(N, W, P), qualifie(M, N, neg, represente, Q), lien_signe(Sg, K, v, Pr, W, L),
    M:evenement(V, _, _), V \== N, qualifie(M, V, pos, represente, _),
    forall(M:role(N, Ro, E), ( present(M, E), M:classe(E, C), M:role(V, Ro, E2), M:classe(E2, C) )).
appui_(_, M, role(V, Ro, R), pos, Q, appui(role(V, Ro, E), E, P, egal)) :-
    M:role(V, Ro, E), M:classe(E, R), M:evenement(V, _, P), qualifie(M, V, pos, represente, Q0), present(M, E),
    effectif(M, Q0, [E], Q1), Q = Q1.
appui_(K, M, relation(R1, Re, R2), pos, Q, appui(A, E1, P, L)) :-
    M:relation(A, E1, W, E2, P), M:classe(E1, R1), M:classe(E2, R2), qualifie(M, A, pos, represente, Q0),
    present(M, E1), present(M, E2), lien_pos(K, r, W, Re, L), effectif(M, Q0, [E1, E2], Q1), Q = Q1.
appui_(K, M, relation(R1, Re, R2), Sg, Q, appui(A, E1, P, L)) :-
    signe_negatif(Sg),
    M:relation(A, E1, W, E2, P), M:classe(E1, R1), M:classe(E2, R2), qualifie(M, A, neg, represente, Q),
    present(M, E1), present(M, E2), lien_signe(Sg, K, r, Re, W, L).
appui_(K, M, genre(T), pos, Q, appui(E, E, P, L)) :-
    M:entite(E, W, P), W \== nom_propre, qualifie(M, E, pos, oeuvre, Q), lien_pos(K, n, W, T, L).
appui_(K, M, genre(T), Sg, Q, appui(E, E, P, L)) :-                 % niée : nue seulement (§ 1.1)
    signe_negatif(Sg),
    M:entite(E, W, P), W \== nom_propre, qualifie(M, E, neg, oeuvre, Q), nue(M, E), lien_signe(Sg, K, n, T, W, L).

nom_nie(K, M, R, Ki, Q, appui(A, E, P, L)) :-
    M:nom(A, E, Nom, P), M:classe(E, R), qualifie(M, A, neg, represente, Q), present(M, E), lien_de_nom(K, Nom, [Ki], L).
compter(M) :-
    controler_echeance(M),
    ( M:limite(B) -> true ; B = inf ),        % le budget est celui du module de l'appel : un appel imbriqué a le sien
    (   B == inf -> true
    ;   M:compteur(C0) -> C is C0 + 1, retract(M:compteur(C0)), assertz(M:compteur(C)),
        ( C > B -> throw(budget_epuise) ; true )
    ;   assertz(M:compteur(1))
    ).

% l'échéance du module de l'appel (absolue, option echeance(T)) : passée, temps_depasse est levée ; sans échéance, rien
controler_echeance(M) :-
    (   M:echeance(T) -> get_time(Maintenant), ( Maintenant >= T -> throw(temps_depasse) ; true )
    ;   true
    ).

% --- Les valeurs sous une substitution partielle (§ 4.1, 4.2) ----------------------------------------------------

% valeur(+K, +M, +F, +Sigma, -P-N) : la paire de Belnap
valeur(K, M, et(Fs), S, P-N) :- !,
    valeurs(Fs, K, M, S, Vs), pairs_keys_values(Vs, Ps, Ns),
    ( memberchk(0, Ps) -> P = 0 ; P = 1 ), ( memberchk(1, Ns) -> N = 1 ; N = 0 ).
valeur(K, M, ou(Fs), S, P-N) :- !,
    valeurs(Fs, K, M, S, Vs), pairs_keys_values(Vs, Ps, Ns),
    ( memberchk(1, Ps) -> P = 1 ; P = 0 ), ( memberchk(0, Ns) -> N = 0 ; N = 1 ).
valeur(K, M, C, S, V) :- requetes:contrainte(C), !,
    ( contrainte_valeur(K, M, C, S, X) -> paire_contrainte(X, V) ; V = 0-0 ).
valeur(K, M, A, S, P-N) :-
    (   lie(A, S, Ai)
    ->  ( once(appui(K, M, Ai, pos, _, _)) -> P = 1 ; P = 0 ), ( once(appui(K, M, Ai, neg, _, _)) -> N = 1 ; N = 0 )
    ;   P = 0, N = 0
    ).

valeurs([], _, _, _, []).
valeurs([F|Fs], K, M, S, [V|Vs]) :- valeur(K, M, F, S, V), valeurs(Fs, K, M, S, Vs).
lies([], _, []).
lies([A|As], S, [B|Bs]) :- lie(A, S, B), lies(As, S, Bs).

% lie(+Atome, +Sigma, -AtomeInstancie) : toutes les variables de l'atome sont liées
lie(v(Nm), S, X) :- !, memberchk(v(Nm)-X, S).
lie(T, S, Ti) :- compound(T), !, T =.. [F|As], lies(As, S, Bs), Ti =.. [F|Bs].
lie(T, _, T).

% la valeur d'une contrainte, ses variables liées (§ 4.1, D29) :
%   v(Justification) vraie et certifiable | h(Hypothese) vraie sous hypothèse | p vraie, non certifiable (un nombre qu'une
%   source citée seule donne) | b contradictoire | f fausse | i inconnue
paire_contrainte(v(_), 1-0). paire_contrainte(h(_), 1-0). paire_contrainte(p, 1-0).
paire_contrainte(b, 1-1). paire_contrainte(f, 0-1). paire_contrainte(i, 0-0).
contrainte_valeur(K, M, meme(X, Y), S, V) :-
    memberchk(X-A, S), memberchk(Y-B, S),
    ( ( distinction(K, M, A, B, D), D \= supposee(_) ; A == B, documentee_dans(K, M, A) ) -> Neg = 1 ; Neg = 0 ),
    ( A == B -> ( Neg == 1 -> V = b ; V = v(egalite) ) ; Neg == 1 -> V = f ; V = i ).
contrainte_valeur(K, M, distincts(X, Y), S, V) :-
    memberchk(X-A, S), memberchk(Y-B, S),
    (   A == B -> V = i                    % une substitution invalide, pas une réfutation par le texte
    ;   etablie_saine(K, M, A, B, E1, E2) -> V = v(etablie(distinct(E1, E2)))
    ;   distinction_sans_etablie(K, M, A, B, D)
    ->  ( D = supposee(Ns1-Ns2) -> V = h(distinction_supposee(X, Y, Ns1, Ns2)) ; V = v(D) )
    ;   distinction(K, M, A, B, etablie(_)) -> V = p   % ses entités n'existent pas selon le texte : non certifiable
    ;   V = i
    ).
% le nombre d'une entité ne compte que si elle est présente (D28) ; il n'est certifiable que de l'auteur
contrainte_valeur(K, M, nombre(X, Nb), S, V) :-
    memberchk(X-R, S),
    (   nombre_sain(K, M, R, Nb, E) -> Pv = v(nombre(E))
    ;   M:classe(E, R), M:nombre(E, Nb), present(M, E) -> Pv = p
    ;   Pv = non
    ),
    ( M:classe(E2, R), M:nombre(E2, N2), N2 \== Nb, present(M, E2) -> Neg = 1 ; Neg = 0 ),
    ( Pv == non -> ( Neg == 1 -> V = f ; V = i ) ; Neg == 1 -> V = b ; V = Pv ).

% la documentaire, sinon la supposée (une établie dont l'existence est niée n'empêche pas l'une ou l'autre)
distinction_sans_etablie(K, M, A, B, D) :-
    ( D = documentaire(_, _, _) ; D = supposee(_) ), distinction(K, M, A, B, D), !.
% une distinction établie dont les deux entités existent selon le texte (cycle 7)
% (parmi plusieurs, celle qui demande le moins d'hypothèses sur l'existence de ses entités : D30, audit final B2)
etablie_saine(K, M, A, B, E1, E2) :-
    findall((L-Hs)-(F1-F2), ( M:classe(F1, A), M:classe(F2, B), ( M:distinct(F1, F2) ; M:distinct(F2, F1) ),
                              present_auteur(M, F1), present_auteur(M, F2), \+ porteur_nie(K, M, F1),
                              \+ porteur_nie(K, M, F2), existence_supposee(K, M, [F1, F2], Hs), length(Hs, L) ), Ps),
    Ps \== [], msort(Ps, [_-(E1-E2)|_]).
nombre_sain(K, M, R, Nb, E) :-
    findall((L-Hs)-F, ( M:classe(F, R), M:nombre(F, Nb), present_auteur(M, F), \+ porteur_nie(K, M, F),
                        existence_supposee(K, M, [F], Hs), length(Hs, L) ), Ps),
    Ps \== [], msort(Ps, [_-E|_]).
% les hypothèses d'existence : une négation seulement possible du type d'une entité (D30)
existence_supposee(K, M, Es, Hs) :-
    findall(negation_autre_sens(type(R, W)),
            ( member(E, Es), M:entite(E, W, _), W \== nom_propre, M:classe(E, R), once(appui_(K, M, type(R, W), negp, _, _)) ),
            Hs0), sort(Hs0, Hs).
hypotheses_de_contrainte(K, M, v(etablie(distinct(E1, E2))), Hs) :- !, existence_supposee(K, M, [E1, E2], Hs).
hypotheses_de_contrainte(K, M, v(nombre(E)), Hs) :- !, existence_supposee(K, M, [E], Hs).
hypotheses_de_contrainte(_, _, _, []).
% la distinction de deux classes (§ 1) : etablie(distinct(E1, E2)) | documentaire(C1, C2, Source) | supposee(Noms)
% établie : entre deux entités présentes selon l'auteur (une entité seulement possible ne distingue rien)
distinction(_, M, A, B, etablie(distinct(E1, E2))) :-
    M:classe(E1, A), M:classe(E2, B), ( M:distinct(E1, E2) ; M:distinct(E2, E1) ),
    present_auteur(M, E1), present_auteur(M, E2), !.
% documentaire : des noms admissibles (de l'auteur, porteur présent selon l'auteur, non contredits), et aucune des
% deux classes ne porte (à alias près) le nom de l'autre (D26)
distinction(K, M, A, B, documentaire(C1, C2, Src)) :-
    noms_admissibles(K, M, A, Ns1), noms_admissibles(K, M, B, Ns2), member(C1, Ns1), member(C2, Ns2),
    ( K:distincts_documentes(C1, C2, Src) ; K:distincts_documentes(C2, C1, Src) ),
    noms_portes(K, M, A, Ts1), noms_portes(K, M, B, Ts2),
    \+ ( member(T, Ts2), meme_nom(K, C1, T) ), \+ ( member(T, Ts1), meme_nom(K, C2, T) ), !.
distinction(K, M, A, B, supposee(Ns1-Ns2)) :-
    noms_de_classe(K, M, A, Ns1), Ns1 \== [], noms_de_classe(K, M, B, Ns2), Ns2 \== [],
    noms_portes(K, M, A, Ps1), noms_portes(K, M, B, Ps2),      % aucun nom, même possible ou contesté, en commun
    \+ ( member(C1, Ps1), member(C2, Ps2), meme_nom(K, C1, C2) ).
% une classe dont deux noms admissibles sont, selon K, deux individus : `meme` y est contredit (D12, cycle 7)
source_documentee_dans(K, M, R, Src) :-
    noms_admissibles(K, M, R, Ns), member(C1, Ns), member(C2, Ns), K:distincts_documentes(C1, C2, Src), !.
documentee_dans(K, M, R) :-
    noms_admissibles(K, M, R, Ns), member(C1, Ns), member(C2, Ns), K:distincts_documentes(C1, C2, _), !.
% les noms qu'une classe porte, pour exclure une distinction documentaire : tout nom affirmé positivement, quels que
% soient ses qualificatifs, contesté ou non (la lecture prudente)
noms_portes(K, M, R, Ns) :-
    findall(C, ( M:classe(E, R), M:nom(A, E, Nom, _), M:polarite(A, pos), K:cle_de_nom(Nom, C) ), Ns0), sort(Ns0, Ns).
noms_admissibles(K, M, R, Ns) :-
    findall(C, ( M:classe(E, R), M:nom(A, E, Nom, _), qualifie(M, A, pos, represente, auteur), present_auteur(M, E),
                 \+ porteur_nie(K, M, E),                % le porteur existe selon le texte (audit final, B1)
                 K:cle_de_nom(Nom, C), \+ nom_conteste(K, M, R, C) ), Ns0),
    sort(Ns0, Ns).
% un nom contesté : nié par une assertion admissible comme négation, de porteur présent (D50 : un nom nié d'un porteur
% seulement possible, absent ou d'un autre contexte n'est pas une contestation logique)
nom_conteste(K, M, R, C) :-
    M:classe(E, R), M:nom(A, E, Nom, _), qualifie(M, A, neg, represente, _), present(M, E), K:cle_de_nom(Nom, C2),
    meme_nom(K, C, C2), !.
noms_de_classe(K, M, R, Ns) :-
    findall(C, ( M:classe(E, R), M:nom(A, E, Nom, _), qualifie(M, A, pos, represente, _), present(M, E),
                 K:cle_de_nom(Nom, C), \+ nom_conteste(K, M, R, C) ), Ns0),
    sort(Ns0, Ns).

% --- Les arbres (§ 4.5) ----------------------------------------------------------------------------------------------

% arbre(+Signe, +K, +M, +F, +Chemin, +Sigma0, -Sigma, +Sel0, -Sel)
%   pos : tous les enfants d'un « et », un d'un « ou » ; chaque atome lié par un appui positif (d'un énonciateur Q :
%         auteur pour la certification, quelconque pour la valeur) ; chaque contrainte, ses variables déjà liées, vraie
%   neg : un enfant d'un « et », tous ceux d'un « ou » ; chaque atome lié par un appui négatif ; chaque contrainte
%         fausse, ses variables ancrées par un appui d'un atome de la formule qui les contient
arbre(Sg, K, M, F0, F, C, S0, S, Sel0, Sel) :-
    descendre(Sg, K, M, F0, [g(C, F)], S0, S, Sel0, Sel).

descendre(_, _, _, _, [], S, S, Sel, Sel) :- !.
descendre(Sg, K, M, F0, Gs, S0, S, Sel0, Sel) :-
    choisir(Sg, K, M, Gs, S0, G, Reste),
    developper(Sg, K, M, F0, G, Reste, S0, S, Sel0, Sel).

% l'ordre : les « et » et « ou » se déplient ; les contraintes prêtes ; puis l'atome le plus sélectif
choisir(_, _, _, Gs, _, g(C, X), Reste) :- select(g(C, X), Gs, Reste), ( X = et(_) ; X = ou(_) ), !.
choisir(pos, _, _, Gs, S, g(C, Co), Reste) :-
    select(g(C, Co), Gs, Reste), requetes:contrainte(Co), requetes:variables(Co, Vs),
    forall(member(V, Vs), memberchk(V-_, S)), !.
choisir(Sg, K, M, Gs, S, G, Reste) :-
    findall(N-g(C, A), ( member(g(C, A), Gs), requetes:atome(A), signe_appui(Sg, Sa), instancier(A, S, Ai, _),
                         aggregate_all(count, appui_(K, M, Ai, Sa, _, _), N) ), Ns), Ns \== [], !,
    keysort(Ns, [_-G|_]), selectchk(G, Gs, Reste).
choisir(_, _, _, [G|Reste], _, G, Reste).
signe_appui(pos(_), pos).
signe_appui(neg, neg).

developper(pos(Q), K, M, F0, g(C, et(Fs)), Reste, S0, S, Sel0, Sel) :- !,
    enfants(C, Fs, Gs), append(Gs, Reste, Gs1), descendre(pos(Q), K, M, F0, Gs1, S0, S, Sel0, Sel).
developper(pos(Q), K, M, F0, g(C, ou(Fs)), Reste, S0, S, Sel0, Sel) :- !,
    nth1(I, Fs, Fi), append(C, [I], C1), descendre(pos(Q), K, M, F0, [g(C1, Fi)|Reste], S0, S, Sel0, Sel).
developper(neg, K, M, F0, g(C, et(Fs)), Reste, S0, S, Sel0, Sel) :- !,
    nth1(I, Fs, Fi), append(C, [I], C1), descendre(neg, K, M, F0, [g(C1, Fi)|Reste], S0, S, Sel0, Sel).
developper(neg, K, M, F0, g(C, ou(Fs)), Reste, S0, S, Sel0, Sel) :- !,
    enfants(C, Fs, Gs), append(Gs, Reste, Gs1), descendre(neg, K, M, F0, Gs1, S0, S, Sel0, Sel).
developper(pos(Q), K, M, F0, g(C, Co), Reste, S0, S, Sel0, Sel) :- requetes:contrainte(Co), !,
    contrainte_valeur(K, M, Co, S0, X), ( Q == auteur -> memberchk(X, [v(_), h(_)]) ; memberchk(X, [v(_), h(_), p, b]) ),
    descendre(pos(Q), K, M, F0, Reste, S0, S, [C-Co|Sel0], Sel).
developper(neg, K, M, F0, g(C, Co), Reste, S0, S, Sel0, Sel) :- requetes:contrainte(Co), !,
    requetes:variables(Co, Vs), foldl(ancrer(K, M, F0), Vs, S0, S1),
    contrainte_valeur(K, M, Co, S1, X), memberchk(X, [f, b]),
    descendre(neg, K, M, F0, Reste, S1, S, [C-Co|Sel0], Sel).
developper(Sg, K, M, F0, g(C, A), Reste, S0, S, Sel0, Sel) :-
    instancier(A, S0, Ai, Ls), signe_appui(Sg, Sa),
    distinct(Ai, ( appui(K, M, Ai, Sa, Q, _), ( Sg = pos(Q0) -> ( Q0 == tout -> true ; Q == Q0 ) ; true ) )),
    lier(Ls, S0, S1),
    descendre(Sg, K, M, F0, Reste, S1, S, [C-A|Sel0], Sel).

enfants(C, Fs, Gs) :- findall(g(C1, Fi), ( nth1(I, Fs, Fi), append(C, [I], C1) ), Gs).

% ancrer une variable non liée : par un appui (de l'un ou l'autre signe) d'un atome de la formule qui la contient
ancrer(_, _, _, V, S, S) :- memberchk(V-_, S), !.
ancrer(K, M, F0, V, S0, S) :-
    requetes:atomes(F0, As), member(_-A, As), requetes:atome(A), requetes:variables(A, Va), memberchk(V, Va),
    instancier(A, S0, Ai, Ls), member(Sg, [pos, neg]), distinct(Ai, appui(K, M, Ai, Sg, _, _)), lier(Ls, S0, S).

instancier(v(N), S, X, L) :- !, ( memberchk(v(N)-X0, S) -> X = X0, L = [] ; L = [v(N)-X] ).
instancier(T, S, Ti, L) :-
    compound(T), !, T =.. [F|As], foldl(instancier_arg(S), As, Ais, [], L), Ti =.. [F|Ais].
instancier(T, _, T, []).
instancier_arg(S, A, Ai, L0, L) :- instancier(A, S, Ai, La), append(L0, La, L).
lier(Ls, S0, S) :- foldl([V-X, A0, A]>>( memberchk(V-Y, A0) -> Y == X, A = A0 ; A = [V-X|A0] ), Ls, S0, S).

% --- La vue : certifiables, et minimales de chaque classe (§ 4.3, 4.4) -------------------------------------------

vue(K, M, F, Opts, vue(Cert, Cmin, NCmin, Fmin)) :-
    ( memberchk(budget(B), Opts) -> true ; budget(B) ), retractall(M:limite(_)), assertz(M:limite(B)),
    retractall(M:compteur(_)), retractall(M:cert(_)),
    % les certifiables : un arbre positif de l'auteur, sans appui négatif sous lui
    forall(distinct(X, ( arbre(pos(auteur), K, M, F, F, [], [], S0, [], Sel0), sort(S0, S), sort(Sel0, Sel),
                         X = S-Sel )),
           ( X = S-Sel, certifiable(K, M, S, Sel, Cl) -> assertz(M:cert(cert(Cl, S, Sel))) ; true )),
    findall(C, M:cert(C), Cert0), sort(Cert0, Cert),
    % les candidates : arbres positifs (de tout énonciateur) et négatifs, et leurs unions
    findall(S, ( arbre(pos(tout), K, M, F, F, [], [], S0, [], _), sort(S0, S) ), Ps0), sort(Ps0, Ps),
    findall(S, ( arbre(neg, K, M, F, F, [], [], S0, [], _), sort(S0, S) ), Ns0), sort(Ns0, Ns),
    findall(S, ( member(P, Ps), member(N, Ns), union_coherente(P, N, S) ), PNs0), sort(PNs0, PNs),
    findall(S, ( member(S, PNs), valeur(K, M, F, S, 1-1) ), Cs), minimales(Cs, Cmin),
    findall(S, ( member(S, Ps), valeur(K, M, F, S, 1-0), \+ ( member(cert(_, S2, _), Cert), sous_ensemble(S2, S) ) ),
            NCs), minimales(NCs, NCmin),
    findall(S, ( member(S, Ns), valeur(K, M, F, S, 0-1) ), Fs), minimales(Fs, Fmin).

certifiable(K, M, S, Sel, Cl) :-
    findall(A, ( member(_-A, Sel), requetes:atome(A) ), As),
    retenus_conjoints(K, M, S, As, Choix),
    findall(H, ( member(r(_, _, Ha0), Choix), member(H, Ha0) ), Ha),
    findall(H, ( member(_-Co, Sel), requetes:contrainte(Co), contrainte_valeur(K, M, Co, S, h(H)) ), Hc),
    findall(H, ( member(_-Co, Sel), requetes:contrainte(Co), contrainte_valeur(K, M, Co, S, X),
                 hypotheses_de_contrainte(K, M, X, Hx), member(H, Hx) ), Hk),
    append([Hc, Hk, Ha], Hs0), sort(Hs0, Hs),
    ( Hs == [] -> Cl = vraie ; Cl = sous_hypotheses(Hs) ).

% Les appuis retenus d'une solution (lot 4, L1) : un par atome, choisis ensemble. Les candidats d'un atome sont ses
% appuis positifs de l'auteur dont l'assertion elle-même n'est pas niée (« une lionne » quand le texte dit aussi « pas
% de lionne » ne certifie pas « un lion » : la preuve ne repose que sur des prémisses non contredites, § 4.3), rangés
% par nombre d'hypothèses, puis dans l'ordre standard de (Hypothèses, Appui). La combinaison retenue est la première,
% dans l'ordre lexicographique des atomes de la sélection, dont les lectures sont conjointement possibles
% (lectures_conjointes/3) ; aucune : la substitution n'est pas certifiable. Les candidats sont calculés une fois par
% atome (le budget compte leurs appuis comme avant).
retenus_conjoints(K, M, S, As, Choix) :-
    maplist(candidats_d_atome(K, M, S), As, Css),
    once(choix_conjoint(K, M, Css, [], Choix)).
candidats_d_atome(K, M, S, A, Ai-Cs) :-
    lie(A, S, Ai), \+ appui(K, M, Ai, neg, _, _),
    findall((L-Hs)-Ap, ( appui_sain(K, M, Ai, Ap), hypotheses_d_appui(K, M, Ai, Ap, Hs), length(Hs, L) ), Cs0),
    Cs0 \== [], msort(Cs0, Cs).
choix_conjoint(_, _, [], Acc, Choix) :- reverse(Acc, Choix).
choix_conjoint(K, M, [Ai-Cs|Css], Acc, Choix) :-
    member((_-Hs)-Ap, Cs), Acc1 = [r(Ai, Ap, Hs)|Acc],
    lectures_conjointes(K, M, Acc1),
    choix_conjoint(K, M, Css, Acc1, Choix).

% Les lectures d'une solution sont conjointement possibles si, pour chaque occurrence (l'assertion d'un appui à lien
% lexical : une entité, une propriété, un événement, une relation), un même sens conceptuel de son mot atteint chacun
% des types que lui demandent les atomes qu'elle appuie, sans que l'assertion, prise en ce sens, soit niée de façon
% certaine. C'est la condition B3 (« une lecture au moins ») étendue à tous les atomes d'une même occurrence : « une
% pomme » ne s'établit pas à la fois comme végétal (le fruit) et comme objet (la pomme d'arrosoir).
lectures_conjointes(K, M, Choix) :-
    findall(O-l(Cat, W, T, B), ( member(r(Ai, Ap, _), Choix), lecture_d_appui(Ai, Ap, O, Cat, W, T, B) ), Ls0),
    msort(Ls0, Ls), findall(O, member(O-_, Ls), Os0), sort(Os0, Os),
    forall(member(O, Os), lecture_d_occurrence(K, M, O, Ls)).
lecture_d_appui(Ai, Ap, O, Cat, W, T, B) :-
    Ap = appui(O, _, _, chemin(W, _)), categorie(Ai, Cat, T), base(Ai, Ap, B).
lecture_d_occurrence(K, M, O, Ls) :-
    findall(l(Cat0, W0, T0, B0), member(O-l(Cat0, W0, T0, B0), Ls), Is), Is = [l(Cat, W, _, _)|_],
    sens_conceptuels(K, Cat, W, Ss), member(S, Ss),
    forall(member(l(_, _, T, _), Is), once(chemin_court(K, sous, S, T, _))),
    forall(member(l(_, _, _, B), Is), ( au_sens(B, S, Bs), \+ appui_(K, M, Bs, neg, _, _) )), !.

hypotheses_d_appui(K, M, Ai, Ap, Hs) :-
    findall(H, hypothese_d_appui(K, M, Ai, Ap, H), Hs0), sort(Hs0, Hs).
% sens_suppose(Occurrence, Mot, Type) : l'occurrence est l'assertion de l'appui (lot 4, L1)
hypothese_d_appui(K, _, Ai, appui(O, _, _, chemin(W, _)), sens_suppose(O, W, T)) :-
    categorie(Ai, Cat, T), \+ lien_pos_certain(K, Cat, W, T).
% negation_autre_sens(Atome) : l'atome (instancié) n'a qu'une négation possible, supposée viser un autre sens
hypothese_d_appui(K, M, Ai, _, negation_autre_sens(Ai)) :- once(appui_(K, M, Ai, negp, _, _)).
hypothese_d_appui(K, M, Ai, Ap, negation_autre_sens(B)) :- base(Ai, Ap, B), once(appui_(K, M, B, negp, _, _)).
hypothese_d_appui(K, M, Ai, Ap, negation_autre_sens(type(R, W))) :-
    porteur(M, Ai, Ap, E), M:entite(E, W, _), W \== nom_propre, M:classe(E, R), once(appui_(K, M, type(R, W), negp, _, _)).
hypothese_d_appui(K, M, role(V, _, _), _, negation_autre_sens(evenement(V, W))) :-
    M:evenement(V, W, _), once(appui_(K, M, evenement(V, W), negp, _, _)).
categorie(type(_, T), n, T). categorie(genre(T), n, T). categorie(propriete(_, T), a, T).
categorie(evenement(_, T), v, T). categorie(relation(_, T, _), r, T).
% (le réexamen d'un appui déjà compté par l'arbre ne l'est pas une seconde fois)
appui_sain(K, M, Ai, Ap) :- appui_(K, M, Ai, pos, auteur, Ap), \+ conteste(K, M, Ai, Ap), lecture_possible(K, M, Ai, Ap).
% une lecture du mot de l'appui au moins : un de ses sens conceptuels atteint le type demandé, et l'assertion prise en ce
% sens n'est pas niée de façon certaine (audit final, B3 : « une pomme ; pas de fruit ; pas d'objet » n'a aucune
% lecture, et « pomme » ne s'y établit pas, même sous hypothèse)
lecture_possible(K, M, Ai, Ap) :-
    (   base(Ai, Ap, B), Ap = appui(_, _, _, chemin(W, _)), categorie(Ai, Cat, T)
    ->  sens_conceptuels(K, Cat, W, Ss), member(S, Ss), once(chemin_court(K, sous, S, T, _)),
        au_sens(B, S, Bs), \+ appui_(K, M, Bs, neg, _, _), !
    ;   true
    ).
au_sens(type(R, _), S, type(R, S)). au_sens(propriete(R, _), S, propriete(R, S)).
au_sens(evenement(V, _), S, evenement(V, S)). au_sens(relation(R1, _, R2), S, relation(R1, S, R2)).
au_sens(genre(_), S, genre(S)).
% les prémisses d'un appui (cycle 7) : l'assertion avec son mot ; l'existence de chaque porteur (le type de son entité
% n'est pas nié : « un homme nommé Pierre ; il n'y a pas d'homme ») ; pour un rôle, son événement (« la femme ne tient
% pas l'enfant » contre le rôle de « la femme tient l'enfant »)
conteste(K, M, Ai, Ap) :- base(Ai, Ap, B), once(appui_(K, M, B, neg, _, _)), !.
conteste(K, M, Ai, Ap) :- porteur(M, Ai, Ap, E), porteur_nie(K, M, E), !.
conteste(K, M, role(V, _, _), _) :- M:evenement(V, W, _), once(appui_(K, M, evenement(V, W), neg, _, _)), !.
porteur(_, Ai, appui(_, E, _, _), E) :- Ai \= genre(_).     % le genre : sa prémisse est sa propre assertion
porteur(M, relation(_, _, _), appui(A, _, _, _), E2) :- M:relation(A, _, _, E2, _).
porteur_nie(K, M, E) :- M:entite(E, W, _), W \== nom_propre, M:classe(E, R), once(appui_(K, M, type(R, W), neg, _, _)).
base(type(R, _), appui(_, _, _, chemin(W, _)), type(R, W)).
base(nom(R, _), appui(_, _, _, cle(C)), nom(R, [C])).
base(nom(R, _), appui(_, _, _, alias(C, _)), nom(R, [C])).
base(propriete(R, _), appui(_, _, _, chemin(W, _)), propriete(R, W)).
base(evenement(V, _), appui(_, _, _, chemin(W, _)), evenement(V, W)).
base(relation(R1, _, R2), appui(_, _, _, chemin(W, _)), relation(R1, W, R2)).
base(genre(_), appui(_, _, _, chemin(W, _)), genre(W)).

union_coherente(P, N, S) :-
    forall(( member(V-X, P), memberchk(V-Y, N) ), X == Y), append(P, N, S0), sort(S0, S).
sous_ensemble(A, B) :- forall(member(X, A), memberchk(X, B)).
minimales(Ss0, Ms) :- sort(Ss0, Ss), findall(S, ( member(S, Ss), \+ ( member(T, Ss), T \== S, sous_ensemble(T, S) ) ), Ms).

% --- Le résultat -----------------------------------------------------------------------------------------------------

% L'échéance (option echeance(T)) couvre la requête entière, mise en forme comprise (comme le faisait temps(S)) ; dépassée,
% le résultat est celui de temps(S) dépassé, même si une solution certifiable vraie avait été trouvée (comportement de
% satisfaire/5 avec temps(S), gardé tel quel ; docs/NOYAU.md, § 4.5).
resoudre(K, M, Id, F, Opts, Resultat) :-
    retractall(M:echeance(_)),
    ( memberchk(echeance(T), Opts) -> assertz(M:echeance(T)) ; true ),
    catch(( controler_echeance(M), resoudre_(K, M, Id, F, Opts, Resultat) ),
          temps_depasse, Resultat = resultat(incomplet, [temps_depasse], incomplet)).

resoudre_(K, M, Id, F, Opts, resultat(Statut, Elements, Complet)) :-
    (   catch(( vue(K, M, F, Opts, Vue), Complet = complet ), budget_epuise, ( Complet = incomplet, Vue = epuise ))
    ->  true
    ;   throw(error(erreur_interne(vue_echouee(Id)), _))     % jamais un résultat de repli (L-S4)
    ),
    retractall(M:limite(_)),                      % la mise en forme du résultat (preuves) n'est pas comptée
    (   Vue == epuise
    ->  findall(C, M:cert(C), Cert0), sort(Cert0, Cert),
        % un calcul interrompu n'établit que ce qu'il a trouvé de vrai : « sous hypothèses » dirait « aucune vraie »,
        % une conclusion négative qu'il ne peut pas tirer (D32)
        (   memberchk(cert(vraie, _, _), Cert), statut_certifie(K, M, Id, F, Cert, Statut, Elements) -> true
        ;   Statut = incomplet, partiel(K, M, F, P), Elements = [P]
        )
    ;   Vue = vue(Cert, Cmin, NCmin, Fmin),
        (   statut_certifie(K, M, Id, F, Cert, Statut, Elements) -> true
        ;   Cmin \== [] -> Statut = contradictoire, maplist(contradiction(K, M, F), Cmin, Elements)
        ;   NCmin \== [] -> Statut = non_certifiee, Elements = NCmin
        ;   Fmin \== [] -> Statut = ecartee, maplist(refutation(K, M, F), Fmin, Elements)
        ;   Statut = inconnue, partiel(K, M, F, P), Elements = [P]
        )
    ).

statut_certifie(K, M, Id, F, Cert, Statut, Elements) :-
    (   include([cert(vraie, _, _)]>>true, Cert, Vs), Vs \== [] -> Statut = etablie
    ;   Cert \== [] -> Statut = etablie_sous_hypotheses, Vs = Cert
    ),
    regime(F, Rg), maplist(preuve(K, M, Id, Rg), Vs, Ps0), sort(Ps0, Elements).

% un contradictoire, avec sa nature : interne (un même énonciateur des deux côtés) ou documentaire
contradiction(K, M, F, S, contradictoire(S, Nature, Atomes)) :-
    requetes:atomes(F, As),
    findall(A-Qp-Qn, ( member(_-A, As), requetes:atome(A), lie(A, S, Ai),
                       setof(Q, Ap^appui(K, M, Ai, pos, Q, Ap), Qp), setof(Q, Ap^appui(K, M, Ai, neg, Q, Ap), Qn) ), Atomes),
    ( member(_-Qp-Qn, Atomes), member(Q, Qp), memberchk(Q, Qn) -> Nature = interne ; Nature = documentaire ).

% une réfutation (D31) : sa portée (la substitution partielle qu'elle réfute, jamais la notation ni le document) et ses
% fondements (l'énonciateur de chaque appui négatif d'un atome : auteur ou source citée ; une distinction documentaire
% de K, avec sa source, pour une contrainte)
refutation(K, M, F, S, refutation(S, substitution, Fondements)) :-
    requetes:atomes(F, As),
    findall(Q, ( member(_-A, As), requetes:atome(A), lie(A, S, Ai), appui(K, M, Ai, neg, Q, _) ), Qs),
    findall(documentaire(Src),
            ( member(_-Co, As), requetes:contrainte(Co), requetes:variables(Co, Vs), forall(member(V, Vs), memberchk(V-_, S)),
              contrainte_valeur(K, M, Co, S, X), memberchk(X, [f, b]), Co = meme(X1, Y1), memberchk(X1-A1, S),
              memberchk(Y1-B1, S),
              ( A1 == B1 -> source_documentee_dans(K, M, A1, Src) ; distinction(K, M, A1, B1, documentaire(_, _, Src)) ) ),
            Ds),
    findall(texte, ( member(_-Co, As), requetes:contrainte(Co), requetes:variables(Co, Vs), forall(member(V, Vs), memberchk(V-_, S)),
                     contrainte_valeur(K, M, Co, S, X), memberchk(X, [f, b]),
                     ( Co = meme(X1, Y1) -> memberchk(X1-A1, S), memberchk(Y1-B1, S), distinction(K, M, A1, B1, etablie(_))
                     ; true ) ), Ts),
    append([Qs, Ds, Ts], Fs0), sort(Fs0, Fondements).

regime(F, classement) :- requetes:atomes(F, As), forall(( member(_-A, As), requetes:atome(A) ), A = genre(_)), !.
regime(_, figuration).

preuve(K, M, Id, Rg, cert(Cl, S, Sel), preuve(Id, [noyau(V), connaissances(Vk), graphe(H)], Rg, S, Js, Hs)) :-
    version_noyau(V), K:version(Vk), M:empreinte(H),
    findall(C-A, ( member(C-A, Sel), requetes:atome(A) ), CAs), pairs_values(CAs, As),
    retenus_conjoints(K, M, S, As, Choix),                 % les mêmes appuis que la certification (lot 4)
    findall(j(C, A, Ap), ( nth1(I, CAs, C-A), nth1(I, Choix, r(_, Ap, _)) ), Ja),
    findall(j(C, Co, contrainte(J)), ( member(C-Co, Sel), requetes:contrainte(Co),
                                       contrainte_valeur(K, M, Co, S, X), justification(X, J) ), Jc),
    append(Ja, Jc, Js0), sort(Js0, Js),
    ( Cl = sous_hypotheses(Hs) -> true ; Hs = [] ).
justification(v(J), J).
justification(h(_), hypothese).

% une correspondance partielle : les atomes qui ont un appui positif quelque part
partiel(K, M, F, partiel(Sat, Manq)) :-
    retractall(M:limite(_)),
    requetes:atomes(F, As),
    findall(C-A, ( member(C-A, As), requetes:atome(A), instancier(A, [], Ai, _), once(appui_(K, M, Ai, pos, _, _)) ), Sat),
    findall(C-A, ( member(C-A, As), requetes:atome(A), \+ memberchk(C-A, Sat) ), Manq).
