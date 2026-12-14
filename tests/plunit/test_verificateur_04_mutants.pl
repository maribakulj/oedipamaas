/*  Tests du vérificateur de NOYAU 0.4 contre les mutants qui survivaient à outils/noyau/injection.py (docs/NOYAU_0_4.md, § 2
    INC-4, § 3.3, § 5 V5 à V7 ; docs/NOYAU.md, § 6 points 2, 7 et 8 et banc de mutations).

    Chaque test forge une preuve : on part d'un graphe SANS le défaut, dont la preuve est celle du moteur de référence (elle est
    acceptée : le témoin) ; puis on altère le graphe (une assertion niée de façon certaine, une distinction dans une classe dite
    une, un porteur cité...), on recalcule l'empreinte pour que ce soit le contrôle visé qui rejette, et l'on garde les
    justifications. Les hypothèses sont celles que le contrat demande pour la preuve forgée (écrites ici à la main). Les K sont
    petits et propres à chaque test ; aucun attendu n'est tiré d'une sortie du vérificateur.

    Une négation certaine (§ 3.3) d'une prémisse citée (l'atome, l'assertion citée avec son propre mot, l'existence d'un porteur,
    l'événement d'un rôle) est un appui négatif : la preuve est rejetée. Le témoin de chaque test est la même preuve avec une
    négation qui ne touche rien : elle est acceptée.  */
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('donnees_noyau04/verif_harnais').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

% --- l'outillage -------------------------------------------------------------------------------------------------------------

% empreinte(+Graphe, -H) : celle du § 4 de NOYAU 0.3 (variant_sha1 des assertions triées)
empreinte(G, H) :- msort(G, Gs), variant_sha1(Gs, H).

% forger(+NomK, +FaitsK, +LT, +LQ, +Req, +FsBase, +FsForge, +Hyps, -K, -GBase, -PBase, -GForge, -PForge)
% PBase : la preuve du moteur de référence sur le graphe de base (sans défaut) ; PForge : ses justifications sur le graphe forgé,
% l'empreinte recalculée, les hypothèses remplacées par Hyps (écrites d'après le contrat par chaque test)
forger(NomK, FaitsK, LT, LQ, Req, FsBase, FsForge, Hyps, K, GB, PB, GF, PF) :-
    k_de_faits(NomK, complet, FaitsK, K),
    graphe_du_cas(LT, FsBase, GB), graphe_du_cas(LT, FsForge, GF),
    preuves_reference(K, GB, Req, [langue_requete(LQ)], [PB|_]),
    PB = preuve(I, [N, C, graphe(_), L], R, S, J, _),
    empreinte(GF, HF), sort(Hyps, HypsT),
    PF = preuve(I, [N, C, graphe(HF), L], R, S, J, HypsT).

ver(K, G, Q, LQ, P, V) :- verifier(K, G, Q, LQ, P, V).
rejetee_par_l_un_de(V, Ctls) :- V = rejete(Rs), member(C, Ctls), memberchk(C, Rs), !.

% la preuve de base est acceptée (le témoin d'un cas) ; une preuve forgée est rejetée par un contrôle de négation
temoin_accepte(K, G, Req, LQ, P) :-
    (   ver(K, G, Req, LQ, P, accepte) -> true
    ;   ver(K, G, Req, LQ, P, V), format(user_error, "temoin : verdict ~q~n", [V]), fail ).
rejete_pour_negation(K, G, Req, LQ, P) :-
    ver(K, G, Req, LQ, P, V),
    (   rejetee_par_l_un_de(V, [pas_d_appui_negatif, incompatibilites]) -> true
    ;   format(user_error, "verdict ~q : attendu un rejet par pas_d_appui_negatif ou incompatibilites~n", [V]), fail ).

:- begin_tests(verificateur_mutants_04).

% =====================================================================================================================
% V2 : l'empreinte du graphe (mutant « empreinte du graphe non contrôlée »)
% =====================================================================================================================
% une preuve établie pour un graphe est présentée avec un autre graphe : l'empreinte ne correspond plus
k_empreinte([att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness))), att(inclus(c_lionne, c_felin)),
             att(sens(en, n, feline, c_felin)), att(exhaustif(sens(en, n, feline)))]).

test(empreinte_temoin_accepte) :-
    k_empreinte(F), Req = requete(q, type(v(x), feline)),
    forger(k_emp, F, en, en, Req, [entite(e1, lioness, p_1)], [entite(e1, lioness, p_1)], [], K, GB, PB, _, _),
    temoin_accepte(K, GB, Req, en, PB).
% un graphe qui ne diffère que par une assertion de plus, la preuve restant celle du graphe d'origine
test(empreinte_d_un_autre_graphe_rejetee) :-
    k_empreinte(F), Req = requete(q, type(v(x), feline)),
    forger(k_emp, F, en, en, Req, [entite(e1, lioness, p_1)], [entite(e1, lioness, p_1), entite(e2, tigress, p_2)], [], K, GB, PB, GF, _),
    ver(K, GF, Req, en, PB, V), V = rejete(Rs), memberchk(versions, Rs), GF \== GB.
% l'empreinte d'un autre graphe, valide pour lui : même rejet (pas seulement une empreinte absurde)
test(empreinte_valide_d_un_autre_graphe_rejetee) :-
    k_empreinte(F), Req = requete(q, type(v(x), feline)),
    forger(k_emp, F, en, en, Req, [entite(e1, lioness, p_1)], [entite(e1, lioness, p_1), entite(e2, tigress, p_2)], [], K, GB, PB, GF, PF),
    PF = preuve(_, [_, _, graphe(HF), _], _, _, _, _), PB = preuve(_, [_, _, graphe(HB), _], _, _, _, _), HF \== HB,
    % la preuve du graphe de base, mais avec l'empreinte du graphe forgé : acceptée pour le graphe forgé (le contrôle porte sur l'empreinte)
    PB = preuve(I, [N, C, graphe(_), L], R, S, J, Hs), P2 = preuve(I, [N, C, graphe(HF), L], R, S, J, Hs),
    ver(K, GF, Req, en, P2, accepte),
    % et refusée pour le graphe d'origine
    ver(K, GB, Req, en, P2, V), V = rejete(Rs), memberchk(versions, Rs).
test(empreinte_nulle_rejetee, [forall(member(H, [0, zero, abc]))]) :-
    k_empreinte(F), Req = requete(q, type(v(x), feline)),
    forger(k_emp, F, en, en, Req, [entite(e1, lioness, p_1)], [entite(e1, lioness, p_1)], [], K, GB, PB, _, _),
    PB = preuve(I, [N, C, graphe(_), L], R, S, J, Hs), P2 = preuve(I, [N, C, graphe(H), L], R, S, J, Hs),
    ver(K, GB, Req, en, P2, V), V = rejete(Rs), memberchk(versions, Rs).

% =====================================================================================================================
% V7 et INC-4 (a), et les contraintes : une table de scénarios forgés
% =====================================================================================================================
% scenario(Nom, FaitsK, Base, Requete, Inoffensif, Nuisible, Controles)
%   Base       le graphe sans défaut (la preuve du moteur de référence y est acceptée)
%   Inoffensif des assertions de plus qui ne touchent aucune prémisse : la preuve forgée reste acceptée (le témoin)
%   Nuisible   des assertions de plus qui contredisent une prémisse citée : la preuve forgée est rejetée par l'un de Controles
% Les hypothèses de chaque preuve forgée sont celles du contrat : aucune (liens certains, inventaires exhaustifs, négations soit
% certaines, soit sans effet sur l'atome et ses prémisses).

% --- l'atome lui-même (mutant « appui négatif ignoré ») ----------------------------------------------------------------------
% Le lien cité va de « wheel » à « car » par un pas sous, non inclus (docs/NOYAU_0_4.md, § 3.1 : les chemins suivent K:sous ; § 3.3 :
% la négation ne suit que les pas inclus). Une assertion niée « pas de car » nie donc l'atome type(x, car) de façon certaine (même sens
% attesté, inventaires exhaustifs), sans toucher le mot cité (wheel n'atteint pas car par un pas inclus), ni l'existence de e1, ni
% la lecture de wheel au sens c_roue : seul l'atome est nié.
scenario(atome,
         [att(sens(en, n, wheel, c_roue)), att(exhaustif(sens(en, n, wheel))), att(sens(en, n, car, c_voiture)),
          att(exhaustif(sens(en, n, car))), att(sous(c_roue, c_voiture)), att(sens(en, n, boat, c_bateau)),
          att(exhaustif(sens(en, n, boat)))],
         [entite(e1, wheel, p_1)], requete(q, type(v(x), car)),
         [entite(e2, boat, p_2), neg(e2)], [entite(e2, car, p_2), neg(e2)],
         [pas_d_appui_negatif, incompatibilites]).

% --- l'existence du porteur d'une propriété (mutant « existence du porteur non contrôlée ») ---------------------------------
% e1, une lionne, est « fière » (a1). Un second énoncé, coréférent, dit « pas de lionne » : l'existence du porteur e1 est niée de
% façon certaine (lioness a un inventaire exhaustif, un sens attesté, atteint de lui-même). L'atome propriete(x, fierce) n'est
% pas nié ; aucune assertion de propriété niée n'existe : seule la prémisse « le porteur existe » est contredite.
scenario(porteur,
         [att(sens(en, a, fierce, c_fier)), att(exhaustif(sens(en, a, fierce))),
          att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness))), att(sens(en, n, cat, c_chat)),
          att(exhaustif(sens(en, n, cat)))],
         [entite(e1, lioness, p_1), propriete(a1, e1, fierce, p_2)], requete(q, propriete(v(x), fierce)),
         [entite(e2, cat, p_3), neg(e2), coref(e1, e2)], [entite(e2, lioness, p_3), neg(e2), coref(e1, e2)],
         [pas_d_appui_negatif, incompatibilites]).

% --- l'événement d'un rôle (mutant « événement d'un rôle non contrôlé ») -------------------------------------------------
% l'événement v1 (« kill », agent e1) est cité par le rôle ; une assertion niée du même événement (« kill », même agent) nie
% l'événement de façon certaine. L'atome role(x, agent, y) n'est pas un type : il ne se nie pas lui-même ; l'existence de e1 n'est
% pas niée.
scenario(evenement,
         [att(sens(en, v, kill, c_tuer)), att(exhaustif(sens(en, v, kill))), att(sens(en, v, walk, c_marcher)),
          att(exhaustif(sens(en, v, walk))), att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness)))],
         [entite(e1, lioness, p_1), evenement(v1, kill, p_2), role(v1, agent, e1)], requete(q, role(v(x), agent, v(y))),
         [evenement(n1, walk, p_3), neg(n1), role(n1, agent, e1)], [evenement(n1, kill, p_3), neg(n1), role(n1, agent, e1)],
         [pas_d_appui_negatif, incompatibilites]).

% --- l'assertion citée, avec son propre mot (mutant « prémisse contredite acceptée ») -------------------------------------------
% e1 a la propriété w (a1) ; la propriété p, que demande l'atome, n'a pas d'inventaire exhaustif ; w est inclus dans p et dans v
% (tous deux attestés). Une assertion niée de v (a2) nie la propriété w de façon certaine (w et v exhaustifs, w inclus dans v par un
% pas certain) mais ne nie pas p (p n'atteint pas v, et son inventaire n'est pas exhaustif) : l'atome n'est pas nié, seule la
% prémisse « a1, avec son propre mot » l'est.
scenario(premisse,
         [att(sens(en, a, w, c_w)), att(exhaustif(sens(en, a, w))), att(sens(en, a, p, c_p)),
          att(sens(en, a, v, c_v)), att(exhaustif(sens(en, a, v))), att(sens(en, a, u, c_u)), att(exhaustif(sens(en, a, u))),
          att(inclus(c_w, c_p)), att(inclus(c_w, c_v))],
         [entite(e1, thing, p_1), propriete(a1, e1, w, p_2)], requete(q, propriete(v(x), p)),
         [propriete(a2, e1, u, p_3), neg(a2)], [propriete(a2, e1, v, p_3), neg(a2)],
         [pas_d_appui_negatif, incompatibilites]).
% le même défaut, la négation portant sur le mot cité lui-même
scenario(premisse_meme_mot,
         [att(sens(en, a, w, c_w)), att(exhaustif(sens(en, a, w))), att(sens(en, a, p, c_p)),
          att(sens(en, a, u, c_u)), att(exhaustif(sens(en, a, u))), att(inclus(c_w, c_p))],
         [entite(e1, thing, p_1), propriete(a1, e1, w, p_2)], requete(q, propriete(v(x), p)),
         [propriete(a2, e1, u, p_3), neg(a2)], [propriete(a2, e1, w, p_3), neg(a2)],
         [pas_d_appui_negatif, incompatibilites]).

% --- une classe dite une et deux (mutant « contrainte contradictoire acceptée ») ----------------------------------------------
% meme(x, y) : x et y désignent la même classe, que le graphe dit à la fois une (coref) et deux (distinct entre ses membres, tous
% deux dits par l'auteur) : la contrainte n'est pas justifiée (docs/NOYAU.md, § 6 point 7 : « une classe dite une et deux »)
scenario(meme,
         [att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness)))],
         [entite(e1, lioness, p_1), entite(e2, lioness, p_2), coref(e1, e2)],
         requete(q, et([type(v(x), lioness), type(v(y), lioness), meme(v(x), v(y))])),
         [entite(e3, lioness, p_3), entite(e4, lioness, p_4), distinct(e3, e4)],      % une distinction dans une AUTRE classe
         [distinct(e1, e2)],
         [contraintes]).

% --- un nombre dont le porteur n'est pas admissible (mutant « nombre non admissible accepté ») -----------------------------------
% nombre(x, 2) : le nombre est porté par une entité de la classe de x ; si cette entité n'est que citée (autre énonciateur) ou
% seulement possible, le porteur n'est pas admissible (docs/NOYAU.md, § 1 ; « un nombre seulement possible ou cité » du banc
% de mutations)
scenario(nombre_cite,
         [att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness)))],
         [entite(e1, lioness, p_1), entite(e2, lioness, p_2), coref(e1, e2), nombre(e2, 2)],
         requete(q, et([type(v(x), lioness), nombre(v(x), 2)])),
         [], [enon(e2, cite(x))],
         [contraintes]).
scenario(nombre_possible,
         [att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness)))],
         [entite(e1, lioness, p_1), entite(e2, lioness, p_2), coref(e1, e2), nombre(e2, 2)],
         requete(q, et([type(v(x), lioness), nombre(v(x), 2)])),
         [], [mod(e2, possible)],
         [contraintes]).

nom_de_scenario(N) :- scenario(N, _, _, _, _, _, _).

% la preuve forgée d'un scénario, avec Plus des assertions de plus (Inoffensif ou Nuisible, éventuellement du bruit)
preuve_du_scenario(Nom, Plus, Bruit, K, Req, G, P) :-
    scenario(Nom, FaitsK, Base, Req, Inoffensif, Nuisible, _),
    ( Plus == inoffensif -> Ajout = Inoffensif ; Ajout = Nuisible ),
    append([Base, Ajout, Bruit], Fs),
    atomic_list_concat([k_sc, Nom], '_', NomK),
    forger(NomK, FaitsK, en, en, Req, Base, Fs, [], K, _, _, G, P).

% le témoin : la preuve de base est acceptée, et la preuve forgée avec un ajout inoffensif aussi
test(scenario_temoin_accepte, [forall(nom_de_scenario(Nom))]) :-
    scenario(Nom, FaitsK, Base, Req, _, _, _),
    atomic_list_concat([k_sc, Nom], '_', NomK),
    forger(NomK, FaitsK, en, en, Req, Base, Base, [], K, GB, PB, _, _),
    temoin_accepte(K, GB, Req, en, PB),
    preuve_du_scenario(Nom, inoffensif, [], K2, Req2, G2, P2), temoin_accepte(K2, G2, Req2, en, P2).
% le rejet : la preuve forgée avec l'ajout nuisible, rejetée par l'un des contrôles attendus (et par lui seul : aucun autre contrôle)
test(scenario_nuisible_rejete, [forall(nom_de_scenario(Nom))]) :-
    preuve_du_scenario(Nom, nuisible, [], K, Req, G, P),
    scenario(Nom, _, _, _, _, _, Ctls),
    ver(K, G, Req, en, P, V),
    (   V = rejete(Rs), Rs \== [], forall(member(R, Rs), memberchk(R, Ctls)) -> true
    ;   format(user_error, "scenario ~w : verdict ~q, attendu un rejet par ~q seulement~n", [Nom, V, Ctls]), fail ).

% GÉNÉRATIF : du bruit tiré au hasard (assertions positives d'un mot inconnu de K, sans coréférence) ajouté aux deux variantes de
% chaque scénario ne change aucun verdict. Graine fixe 20261206 ; OEDIPAMAAS_GRAINE_MUTANTS la remplace ; OEDIPAMAAS_MUTANTS_CAS
% fixe le nombre d'itérations (12 par défaut). Un échec écrit la graine et le bruit.
graine_mutants(S) :- ( getenv('OEDIPAMAAS_GRAINE_MUTANTS', A), atom_number(A, S0) -> S = S0 ; S = 20261206 ).
iterations_mutants(N) :- ( getenv('OEDIPAMAAS_MUTANTS_CAS', A), atom_number(A, N0) -> N = N0 ; N = 12 ).
bruit_au_hasard(Bruit) :-
    random_between(1, 3, N),
    findall(entite(Id, Mot, P),
            ( between(1, N, I), random_member(Mot, [fox, hare, owl, stoat]),
              atomic_list_concat([b, I], '_', Id), atomic_list_concat([p_b, I], '', P) ),
            Bruit).
test(bruit_sans_effet_sur_les_verdicts) :-
    graine_mutants(S), iterations_mutants(N), set_random(seed(S)),
    findall(Nom, nom_de_scenario(Nom), Noms),
    forall(between(1, N, I),
           (   random_member(Nom, Noms), bruit_au_hasard(Bruit),
               scenario(Nom, _, _, _, _, _, Ctls),
               preuve_du_scenario(Nom, inoffensif, Bruit, K1, Req1, G1, P1),
               preuve_du_scenario(Nom, nuisible, Bruit, K2, Req2, G2, P2),
               ver(K1, G1, Req1, en, P1, V1), ver(K2, G2, Req2, en, P2, V2),
               (   V1 == accepte, V2 = rejete(Rs), Rs \== [], forall(member(R, Rs), memberchk(R, Ctls)) -> true
               ;   format(user_error, "graine ~w, iteration ~w, scenario ~w, bruit ~q : verdicts ~q et ~q~n", [S, I, Nom, Bruit, V1, V2]), fail ) )).

:- end_tests(verificateur_mutants_04).
