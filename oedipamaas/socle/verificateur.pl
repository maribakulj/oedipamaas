/*  Le vérificateur des preuves (docs/NOYAU.md, version 0.3, § 6 ; docs/NOYAU_0_4.md, § 5, tranche 1). Écrit à part du
    moteur (satisfaction.pl) et du moteur de référence, dont il ne réutilise aucun prédicat : il ne partage que la
    spécification, le graphe, le contrat des assertions (assertions.pl) et les primitives de K.

    verifier(+K, +Graphe, +Requete, +LangueRequete, +Preuve, -Verdict)
        Verdict = accepte | rejete(Raisons)
    La langue de la requête est un argument : le vérificateur ne la lit pas dans la preuve (il vérifie que la preuve
    la porte). Il n'accepte qu'après avoir établi positivement chacun des points du § 6 de 0.3 et V1 à V7 du § 5 de
    NOYAU 0.4 ; une preuve dont la forme n'est pas celle du § 4 est rejetée avant tout examen. Il recalcule aussi K:retenu/3
    et K:lexique_partiel/1 (points 7 à 9 et 13 des corrections de l'orchestrateur : INC-4 selon le § 3.3 et sur les prémisses des
    contraintes ; le repli d'un mot retenu, ou d'un mot sans sens/4 d'une langue à lexique partiel, n'est pas exhaustif).
    Raisons de rejet (noms des contrôles) : requete, versions, langues, regime, chemins, selection, sigma, appuis,
    liens, fondements, contraintes, hypotheses, pas_d_appui_negatif, incompatibilites.

    Tranche 2 (§ 6, individus et noms propres) : nom(X, Ks) est un atome d'identité. V3 : un lien designation/3, designation_chaine/2 ou
    designation_par_cle/1 est valide contre K:designe/3 et K:alias/2 (des identifiants d'individus) ; V4 : les faits designe et alias
    des chaînes citées ; V5 : designation_supposee (sauf désignation certainement exhaustive), negation_autre_designation ;
    V6 : INC-5 et INC-6 ; la distinction documentaire certaine (contrainte(documentaire(I1, I2, Source, Cles1, Cles2)) : Cles1, Cles2 les clés des noms admissibles de chaque classe) est celle de K:distincts/3.
    Les lectures retenues pour ce que le § 6 laisse ouvert sont écrites à leur place.
    Arbitrage du 14/12 (§ 6 réécrit) : la négation d'un nom demande que chaque clé de Ks soit touchée (D24) ; la prémisse d'un appui de nom
    est l'atome nom(R, [Cle]) lu dans LT ; INC-5 et INC-6 se recalculent sur tous les appuis de nom de la preuve et sur K (Ret, jamais le lien cité) ; nom(X, Ks) est la disjonction de ses clés (un appui passe par une clé Kq, V3) ;
    INV-K5 est contrôlée (raison fondements) ; D26 oppose les noms portés aux noms admissibles ; pas d'alias, I0 et témoin documentaire
    sous leurs formes canoniques.

    La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 6 à 14) : le constructeur
    relationnelle(P, R, X, Atomes) se lit comme un « et » pour les chemins et la sélection. Avant les contrôles qui lisent les
    appuis, chaque appui d'un atome d'une branche est marqué br(Chemin, R, Appui) (marquer_preuve/3), ce qui lui donne les
    conditions de la branche (section « La désignation relationnelle »). V5 exige en plus, pour chaque branche que la preuve
    traverse, hyp(designation, designation_relationnelle_supposee(Oe, Tete, Ox, Ks)) : aucune preuve passant par la branche
    n'est acceptée sans elle, donc aucune n'est certifiée. Les négations restent celles des atomes ordinaires (N1), et la notation
    de la branche se traite comme la prémisse de nom(P, Ks) (§ 14, D-1) : niée certainement sur la classe de p, la preuve est
    refusée (V7, pas_d_appui_negatif) ; niée possiblement, elle exige negation_autre_designation(nom(R, Ks)) (V5).

    verifier(+K, +Graphe, +Requete, +Preuve, -Verdict)
        L'appel de 0.3 : lève une erreur verificateur_appel_obsolete. Aucune langue de requête n'est devinée ni lue dans
        la preuve ; aucun repli. Les appelants (codage.pl, la commande) passent à verifier/6 à l'intégration.
*/
:- module(verificateur, [ verifier/6, verifier/5, vider_memo_graphes/0, taille_memo_graphes/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error), [instantiation_error/1, type_error/2]).
:- use_module(assertions, [valider/2]).
:- use_module(ressources_designation, [marque_relation/2, mot_non_subsectif/3]).
:- use_module(library(aggregate)).

% la version du noyau pour laquelle ce vérificateur est écrit
version_attendue('noyau 0.4').
% la liste fermée des natures d'hypothèses (§ 2)
nature(lecture_sens). nature(inventaire_non_exhaustif). nature(connaissance_non_attestee).
nature(connaissance_contestee). nature(identite). nature(designation).

verifier(_, _, _, _, _) :-
    throw(error(verificateur_appel_obsolete(verifier/5),
                context(verificateur:verifier/5,
                        'NOYAU 0.4 : la langue de la requête est un argument ; appeler verifier(K, G, Q, LQ, P, Verdict)'))).

% le niveau est posé par b_setval/2 : une exception, un échec ou une limite d'inférences le rétablit d'eux-mêmes.
% La limite d'inférences (call_with_inference_limit/3), à la différence des signaux, n'est pas suspendue pendant un gestionnaire de
% nettoyage : elle peut interrompre celui de verifier_niveau/6 et laisser des mémos et des tries. Elle se désarme en levant son
% exception : le vidage est alors refait ici, au même niveau, puis l'exception est relancée.
verifier(K, G, Q, LQ, P, Verdict) :-
    niveau_courant(N0), N is N0+1, b_setval(verificateur_niveau, N),
    catch(verifier_niveau(K, G, Q, LQ, P, Verdict), E, ( vider_memo_recherche, throw(E) )),
    b_setval(verificateur_niveau, N0).

% les mémos de la recherche à ce niveau d'appel : vidés à l'entrée et à la sortie
verifier_niveau(K, G, Q, LQ, P, Verdict) :-
    setup_call_cleanup(vider_memo_recherche, verifier_(K, G, Q, LQ, P, Verdict), vider_memo_recherche).

verifier_(K, G, Q, LQ, P, Verdict) :-
    (   \+ acyclic_term(Q-P-LQ)                         -> Verdict = rejete([terme_cyclique])
    ;   \+ atom(LQ)                                     -> Verdict = rejete([langue_requete_invalide])
    ;   \+ graphe_valide(G)                             -> Verdict = rejete([graphe_invalide])
    ;   \+ langue_du_texte(G, _)                        -> Verdict = rejete([graphe_sans_langue])
    ;   \+ forme_requete(Q)                             -> Verdict = rejete([requete_mal_formee])
    ;   \+ forme_preuve(P)                              -> Verdict = rejete([preuve_mal_formee])
    ;   langue_du_texte(G, LT), C = c(K, G, LT, LQ, []),
        marquer_preuve(Q, P, Pm),
        findall(Nom, ( controle(Nom), preuve_du_controle(Nom, P, Pm, P1),
                       \+ catch(etabli(Nom, C, Q, P1), E, echec_ou_ressource(E)) ), Rs),
        ( Rs == [] -> Verdict = accepte ; Verdict = rejete(Rs) )
    ).

% les contrôles de la requête et de la forme lisent la preuve telle quelle ; ceux qui lisent les appuis, la preuve marquée
preuve_du_controle(Nom, P, Pm, P1) :-
    ( memberchk(Nom, [requete, versions, langues, regime, chemins, selection]) -> P1 = P ; P1 = Pm ).

% La validation du graphe (assertions:valider/2), mémorisée par empreinte du graphe. Le vérificateur la calcule lui-même, une fois par
% graphe : sa règle est celle de assertions.pl, que le vérificateur lit comme avant ; seul son résultat est gardé (le verdict est le même
% avec et sans mémo : tests/plunit/test_commande_04.pl). L'empreinte est celle du terme du graphe (variant_sha1/2, l'ordre compte : deux
% listes différentes n'ont pas la même empreinte) ; le résultat, valide ou non, est mémorisé après un calcul qui a abouti (une exception,
% par exemple une limite de ressource, ne mémorise rien). Les 16 derniers graphes sont gardés (un lot de documents ne fait pas grossir
% le mémo).
:- dynamic graphe_memo/2.            % graphe_memo(Empreinte, valide | invalide)
memo_max(16).

graphe_valide(G) :-
    variant_sha1(G, H),
    (   graphe_memo(H, R) -> true
    ;   ( assertions:valider(G, []) -> R = valide ; R = invalide ),
        assertz(graphe_memo(H, R)),
        aggregate_all(count, graphe_memo(_, _), N), memo_max(Max),
        ( N > Max -> once(retract(graphe_memo(_, _))) ; true )
    ),
    R == valide.

%!  vider_memo_graphes  oublie les validations mémorisées (les tests : un appel à froid)
vider_memo_graphes :- retractall(graphe_memo(_, _)).
%!  taille_memo_graphes(-N)  le nombre de graphes dont la validation est mémorisée
taille_memo_graphes(N) :- aggregate_all(count, graphe_memo(_, _), N).

% Les mémos de la recherche (piste P2 : docs/mesures/OPTIMISATION_PISTES_2212.md). Ils ne vivent que le temps d'un appel de verifier/6
% (vidés à l'entrée et à la sortie, exception comprise) : rien ne passe d'un document, d'un K ou d'un contenu de K à l'autre, et K
% ne change pas pendant un appel. Dans l'appel, les clés sont complètes :
%   fermeture_memo(N, Mode, Promus, K, Noeuds) : la fermeture des inclusions de N ne dépend que de K, de Mode et, en mode certain,
%       des faits tenus pour certains (le dernier argument de c/5 : certain/2 ne lit que lui et K) ; en mode tout, Promus = [] ;
%   pas_memo(Niveau-K, Etat) : les pas inclus(A, B) de K, tels que K:inclus(A, B) les énumère (Etat : voir pas_ranges/2).
% Appels imbriqués (une primitive de K qui appelle verifier/6) : chaque appel a son niveau (0 hors de verifier/6 ; variable globale
% verificateur_niveau, propre au fil) et ne détruit que les tries de son niveau ou d'un niveau plus profond (restes d'un nettoyage
% interrompu) : le trie de l'appel englobant lui reste. Les fermetures sont vidées à tous les niveaux : l'englobant en tient des copies et recalcule les autres.
% Fenêtres résiduelles (revue de la PR 114, R2) : il en reste seulement avec deux interruptions indépendantes dans le même appel
% (une limite d'inférences dans le nettoyage puis un signal pendant le gestionnaire du catch, qui n'est pas protégé des signaux ;
% ou une erreur dans le but de ranger_trie/3 puis la limite, encore armée, entre retractall et trie_destroy). Elles n'ont d'effet
% sur aucun verdict : le vidage d'entrée de l'appel suivant efface les clauses ; au plus un trie orphelin reste, que le ramasse-
% miettes des atomes récupère. Le niveau du vidage refait dans le gestionnaire est fixé par test_verificateur_interruption.pl.
:- thread_local fermeture_memo/5, pas_memo/2.
niveau_courant(N) :- ( nb_current(verificateur_niveau, N0), integer(N0) -> N = N0 ; N = 0 ).
vider_memo_recherche :-
    retractall(fermeture_memo(_, _, _, _, _)),
    niveau_courant(N),
    % le trie est détruit avant l'effacement de la clause qui le désigne : interrompu entre les deux, un nouveau vidage le retrouve
    forall(( clause(pas_memo(M-_, Etat), true, Ref), M >= N ),
           ( ( Etat = trie(T), is_trie(T) -> trie_destroy(T) ; true ), erase(Ref) )).

% LT : la langue de doc/2 (exactement une)
langue_du_texte(G, LT) :- findall(L, member(doc(L, _), G), [LT]).

% une erreur dans un contrôle est un contrôle non établi (une raison de rejet) ; une exception de ressource (un budget
% d'inférences, une limite de temps, la mémoire, un abandon) n'est pas un verdict sur la preuve : elle est relancée
echec_ou_ressource(E) :- ressource(E), !, throw(E).
echec_ou_ressource(_) :- fail.
ressource(time_limit_exceeded).
ressource(time_limit_exceeded(_)).
ressource(inference_limit_exceeded).
ressource('$aborted').
ressource(unwind(_)).
ressource(error(resource_error(_), _)).

controle(N) :- member(N, [requete, versions, langues, regime, chemins, selection, sigma, appuis, liens, fondements,
                          contraintes, hypotheses, pas_d_appui_negatif, incompatibilites]).

% --- La forme (§ 4) --------------------------------------------------------------------------------------------------

forme_requete(requete(Id, F)) :-
    atom(Id), formule(F), variables_de_branche_fraiches(F),
    \+ ( sous_formule(F, Co), contrainte(Co), vars(Co, Vc), member(V, Vc), evenementielle(F, V) ).  % D35
formule(relationnelle(P, R, X, As)) :- !, ground(P-R-X-As), branche_de_requete(P, R, X, As), maplist(formule, As).
formule(et(Fs)) :- !, is_list(Fs), Fs \== [], maplist(formule, Fs).
formule(ou(Fs)) :- !, is_list(Fs), Fs = [_, _|_], maplist(formule, Fs).
formule(F) :- ground(F), ( atome(F) ; contrainte(F) ).
type_valide(T) :- ( atom(T) ; integer(T) ), !.
atome(type(v(X), T)) :- atom(X), type_valide(T).
atome(nom(v(X), Ks)) :- atom(X), is_list(Ks), Ks \== [], maplist(atom, Ks).
atome(propriete(v(X), P)) :- atom(X), type_valide(P).
atome(evenement(v(X), P)) :- atom(X), type_valide(P).
atome(role(v(X), R, v(Y))) :- atom(X), atom(R), atom(Y).
atome(relation(v(X), R, v(Y))) :- atom(X), type_valide(R), atom(Y).
atome(genre(T)) :- type_valide(T).
contrainte(meme(v(X), v(Y))) :- atom(X), atom(Y).
contrainte(distincts(v(X), v(Y))) :- atom(X), atom(Y).
contrainte(nombre(v(X), N)) :- atom(X), integer(N), N >= 1.

forme_preuve(P) :-
    ground(P), P = preuve(Id, Vs, Rg, S, Js, Hs), atom(Id),
    is_list(Vs), atom(Rg), is_list(S), is_list(Js), Js \== [], is_list(Hs),
    forall(member(X, S), ( X = v(N)-Val, atom(N), atom(Val) )),
    forall(member(J, Js), ( J = j(C, A, Ap), is_list(C), forall(member(I, C), ( integer(I), I >= 1 )),
                            ( atome(A) ; contrainte(A) ), forme_appui(A, Ap) )),
    forall(member(H, Hs), forme_hypothese(H)).
% V1, la part de la forme : hyp(Nature, Contenu), de contenu connu ; la nature dictée par le contenu est un contrôle
% (hypotheses), pour que la raison de rejet soit celle de la faute
forme_hypothese(hyp(N, Ct)) :- atom(N), forme_contenu(Ct).
forme_contenu(sens_suppose(O, W, T)) :- atom(O), atom(W), type_valide(T).
forme_contenu(sens_inventorie(O, W)) :- atom(O), atom(W).
forme_contenu(negation_autre_sens(L, A)) :- atom(L), compound(A).
forme_contenu(negation_non_etablie(L, A, Fs)) :- atom(L), compound(A), is_list(Fs).
forme_contenu(connaissance(F, _, Cd)) :- compound(F), nonvar(Cd).
forme_contenu(distinction_supposee(X, Y, N1, N2)) :- X = v(_), Y = v(_), is_list(N1), is_list(N2).
forme_contenu(designation_supposee(O, Cl, Ks)) :- atom(O), atom(Cl), is_list(Ks), maplist(atom, Ks).
forme_contenu(negation_autre_designation(A)) :- compound(A).
forme_contenu(designation_relationnelle_supposee(Oe, Tete, Ox, Ks)) :-
    atom(Oe), atom(Tete), atom(Ox), is_list(Ks), Ks \== [], maplist(atom, Ks).
forme_appui(A, appui(_, E, P, _)) :- atome(A), atom(E), atom(P).
forme_appui(A, contrainte(_)) :- contrainte(A).

% --- Les contrôles, chacun établi positivement -----------------------------------------------------------------------

etabli(requete, _, requete(Id, _), preuve(Id2, _, _, _, _, _)) :- Id2 == Id.
% V2 : noyau 0.4, K:version (mode, périmètre et empreinte compris), l'empreinte du graphe
etabli(versions, c(K, G, _, _, _), _, preuve(_, Vs, _, _, _, _)) :-
    version_attendue(Vn), K:version(Vk), msort(G, Gs), variant_sha1(Gs, H),
    Vs = [noyau(Vn), connaissances(Vk), graphe(H), _].
% V2 : langues(LT, LQ), LT la langue de doc/2, LQ l'argument
etabli(langues, c(_, _, LT, LQ, _), _, preuve(_, Vs, _, _, _, _)) :-
    Vs = [_, _, _, L], L == langues(LT, LQ).
etabli(regime, _, requete(_, F), preuve(_, _, Rg, _, _, _)) :-
    findall(A, ( sous_formule(F, A), atome(A) ), As),
    ( forall(member(A, As), A = genre(_)) -> Rg == classement ; Rg == figuration ).
etabli(chemins, _, requete(_, F), preuve(_, _, _, _, Js, _)) :-
    findall(C, member(j(C, _, _), Js), Cs), msort(Cs, Ss), sort(Cs, Ss),        % chaque chemin une fois
    forall(member(j(C, A, _), Js), ( position(F, C, A0), A0 == A )).
etabli(selection, _, requete(_, F), preuve(_, _, _, _, Js, _)) :-
    findall(C, member(j(C, _, _), Js), Cs), satisfait(F, [], Cs),
    forall(member(C, Cs), dans_la_selection(F, [], C, Cs)).
etabli(sigma, c(_, G, _, _, _), requete(_, F), preuve(_, _, _, S, Js, _)) :-
    findall(V, member(V-_, S), Ks), msort(Ks, Ks1), sort(Ks, Ks1),            % chaque variable une fois
    findall(V, ( member(j(_, A, _), Js), atome(A), vars(A, Va), member(V, Va) ), Vs0), sort(Vs0, Vs),
    sort(Ks, Vs),                                                             % exactement celles des atomes
    forall(( member(j(_, A, _), Js), contrainte(A), vars(A, Va), member(V, Va) ), memberchk(V, Vs)),
    forall(member(V-X, S), bonne_sorte(G, F, V, X)).
% l'appui existe, de l'auteur, admissible, conforme à σ (son lien lexical est vérifié par « liens »)
etabli(appuis, C, _, preuve(_, _, _, S, Js, _)) :-
    forall(( member(j(_, A, Ap), Js), atome(A) ), appui_cite(C, S, A, Ap)).
% V3 : chaque lien cité est valide contre K ; pour nom(X, Ks), le lien est valable s'il existe une clé Kq de Ks pour laquelle le lien,
% Cibles = Dom(LQ, Kq) et les hypothèses conviennent (§ 5, V3 ; § 6 : nom(X, Ks) est la disjonction de ses clés)
etabli(liens, C, _, preuve(_, _, _, S, Js, Hs)) :- par_niveau(1, C, S, Js, Hs).
% V4 : pour chaque fait des chemins cités, et pour l'exhaustivité, un fondement unique ; une hypothèse de connaissance
% à l'identique, avec la langue du fait et le périmètre de K
etabli(fondements, C, _, preuve(_, _, _, S, Js, Hs)) :-
    inv_k5_respecte(C),                                      % INV-K5 (§ 6) : précondition de K, sinon le fondement ne vaut rien
    inv_x1_respecte(C),                                      % INV-X1 des désignations (§ 6) : idem
    par_niveau(2, C, S, Js, Hs).
etabli(contraintes, C, _, preuve(_, _, _, S, Js, Hs)) :-
    forall(( member(j(_, Co, contrainte(J)), Js) ), contrainte_justifiee(C, S, Hs, Co, J)).
% V1 (la nature dictée par le contenu) et V5 (les hypothèses sont exactement celles que demandent les liens cités, les
% négations possibles recalculées et les contraintes)
etabli(hypotheses, C, _, preuve(_, _, _, S, Js, Hs)) :-
    msort(Hs, Hm), sort(Hs, Hm),                                              % triées, sans doublon
    forall(member(hyp(N, Ct), Hs), ( nature(N), nature_dictee(C, Ct, N0), N == N0 )),
    par_niveau(3, C, S, Js, Hs).
% V7 : une négation certaine (§ 3.3) est celle de l'atome, de l'assertion citée, de l'existence d'un porteur, de
% l'événement d'un rôle : aucune
etabli(pas_d_appui_negatif, C, _, preuve(_, _, _, S, Js, Hs)) :- par_niveau(4, C, S, Js, Hs).
% V6 : INC-1 à INC-6. INC-4, INC-5 et INC-6 se lisent sur les appuis, pour une clé Kq de chaque appui de nom ; ils ne regardent pas le
% lien cité. Chaque incompatibilité violée est une raison, même si un autre contrôle échoue aussi.
etabli(incompatibilites, C, _, preuve(_, _, _, S, Js, Hs)) :-
    inc1(C, S, Js), inc2(C, S, Js), inc3(C, Hs),
    (   \+ a_un_nom(Js) -> inc4(C, S, Js, Hs), inc5(C, S, Js), inc6(C, S, Js)
    ;   findall(J2, ( affecte(Js, J2), niveaux_jusqua(4, C, S, Hs, J2) ), P4),
        (   P4 \== [] -> Pool = P4
        ;   findall(J2, ( affecte(Js, J2), niveau(1, C, S, Hs, J2) ), P1), P1 \== [] -> Pool = P1
        ;   findall(J2, affecte(Js, J2), Pool) ),
        member(J2, Pool), inc4(C, S, J2, Hs), inc5(C, S, J2), inc6(C, S, J2), !
    ).

% --- Les appuis de nom : un appui de nom(X, Ks) passe par une clé Kq de Ks ---------------------------------------------------
% Pour une preuve sans appui de nom, chaque niveau est le contrôle de 0.4 tel quel. Sinon, on énumère les affectations d'une clé Kq à
% chaque appui de nom dont le lien est valide (niveau 1) ; un contrôle de niveau 2 (fondements), 3 (hypothèses exactes) ou 4 (pas de
% négation certaine) est établi si une de ces affectations tient son niveau, et il n'a pas lieu d'être (la faute est déjà celle des liens)
% si aucune n'a de lien valide. Pour qu'un même Kq ne serve pas à un niveau et un autre Kq à un autre, le contrôle des hypothèses exige
% de plus, quand les niveaux 2 et 4 sont chacun tenus par une affectation, qu'une même affectation tienne 2, 3 et 4.
a_un_nom(Js) :- member(j(_, nom(_, _), _), Js), !.
affecte(Js, Js2) :- maplist(affecte_j, Js, Js2).
affecte_j(j(P, nom(X, Ks), Ap), j(P, nom(X, [Kq]), Ap)) :- !, member(Kq, Ks).
affecte_j(J, J).
niveaux_jusqua(0, _, _, _, _) :- !.
niveaux_jusqua(N, C, S, Hs, Js) :- N1 is N - 1, niveaux_jusqua(N1, C, S, Hs, Js), niveau(N, C, S, Hs, Js).
par_niveau(N, C, S, Js, Hs) :-
    (   \+ a_un_nom(Js) -> niveau(N, C, S, Hs, Js)
    ;   findall(J2, ( affecte(Js, J2), niveau(1, C, S, Hs, J2) ), Pool),
        (   N =:= 1 -> Pool \== []
        ;   Pool == [] -> true
        ;   member(J2, Pool), niveau(N, C, S, Hs, J2), conjoint(N, C, S, Hs, Pool), !
        )
    ).
% le contrôle des hypothèses : une affectation tient 2, 3 et 4 si 2 et 4 sont chacun tenus par une affectation
conjoint(3, C, S, Hs, Pool) :- !,
    (   member(J2, Pool), niveau(2, C, S, Hs, J2), member(J4, Pool), niveau(4, C, S, Hs, J4)
    ->  member(J, Pool), niveau(2, C, S, Hs, J), niveau(3, C, S, Hs, J), niveau(4, C, S, Hs, J), !
    ;   true ).
conjoint(_, _, _, _, _).
niveau(1, C, S, _, Js) :-
    forall(( member(j(_, A, Ap), Js), atome(A) ), lien_cite_valide(C, S, A, Ap)).
niveau(2, C, S, Hs, Js) :-
    forall(( member(j(_, A, Ap), Js), atome(A), faits_cites(C, S, A, Ap, Fs), member(F, Fs) ), fondement_conforme(C, F, Hs)),
    % § 6 : l'exhaustivité d'une désignation citée a un fondement unique (elle ne donne pas d'hypothèse de connaissance : sans
    % exhaustivité certaine, c'est designation_supposee)
    forall(( member(j(_, A, Ap), Js), A = nom(_, _), appui_nom(C, S, A, Ap, Cl, _, _, _, Lien), Lien = designation(_, _, _) ),
           (   C = c(K, _, LT, _, _), K:exhaustif(designe(LT, Cl)) -> fond_unique(K, exhaustif(designe(LT, Cl)), _) ; true )).
niveau(3, C, S, Hs, Js) :-
    findall(H, ( member(j(_, A, Ap), Js), atome(A), hyp_requise(C, S, A, Ap, H) ), Hr1),
    findall(H, ( member(j(_, Co, contrainte(J)), Js), hyp_de_contrainte(C, S, Co, J, H) ), Hr2),
    findall(H, hyp_de_branche(Js, H), Hr3),                                        % D-R1, D-R2
    findall(H, hyp_de_notation(C, S, Js, H), Hr4),                                 % D-1 (§ 14)
    append([Hr1, Hr2, Hr3, Hr4], Hr0), sort(Hr0, Hr),
    Hs == Hr.
niveau(4, C, S, _, Js) :-
    C = c(_, _, LT, LQ, _),
    \+ notation_de_branche_niee(C, S, Js),                                         % D-1 (§ 14)
    \+ ( member(j(_, A, Ap), Js), atome(A), premisse_citee(C, S, A, Ap, B, Es, Vs),
         (   instancie(A, S, Ag), nie_certain(C, LQ, Ag)
         ;   instancie(B, S, Bg), nie_certain(C, LT, Bg)
         ;   member(E, Es), inexistante(C, E)
         ;   member(V, Vs), evenement_nie(C, V) ) ).

% --- La nature dictée par le contenu d'une hypothèse (§ 2) --------------------------------------------------------------

nature_dictee(_, sens_suppose(_, _, _), lecture_sens).
nature_dictee(_, negation_autre_sens(_, _), lecture_sens).
nature_dictee(_, sens_inventorie(_, _), inventaire_non_exhaustif).
nature_dictee(c(K, _, _, _, _), connaissance(F, _, _), N) :- fond_unique(K, F, hypothese(N, _, _)).
nature_dictee(c(K, _, _, _, _), negation_non_etablie(_, _, Fs), N) :-
    (   member(F, Fs), fond_unique(K, F, hypothese(connaissance_contestee, _, _)) -> N = connaissance_contestee
    ;   N = connaissance_non_attestee ).
nature_dictee(_, distinction_supposee(_, _, _, _), identite).
nature_dictee(_, designation_supposee(_, _, _), designation).
nature_dictee(_, negation_autre_designation(_), designation).
nature_dictee(_, designation_relationnelle_supposee(_, _, _, _), designation).

% --- K : sens, nœuds, fondements --------------------------------------------------------------------------------------

% K:fondement/2 a exactement une solution pour un fait visible ; sinon le contrôle n'est pas établi
fond_unique(K, Fait, F) :- findall(F0, K:fondement(Fait, F0), [F1]), F = F1.
fondement_sur(attestee(_)).
fondement_sur(postulat(_, _)).
certain(c(_, _, _, _, Ex), Fait) :- memberchk(Fait, Ex), !.
certain(c(K, _, _, _, _), Fait) :- fond_unique(K, Fait, F), fondement_sur(F).

% les sens d'un mot dans une langue : ceux de K, sinon le mot lui-même (D20, dans la langue)
sens_du_mot(c(K, _, _, _, _), L, Cat, W, Ss) :-
    findall(N, K:sens(L, Cat, W, N), Ns), sort(Ns, S1), ( S1 == [] -> Ss = [mot(L, W)] ; Ss = S1 ).
sans_sens_k(c(K, _, _, _, _), L, Cat, W) :- \+ K:sens(L, Cat, W, _).
% K:retenu(L, Cat, W) : des sens de W existent dans les ressources mais ne sont pas visibles dans ce mode (NOYAU 0.4, point 9) ;
% un K qui ne définit pas retenu/3 (mode `complet`, adaptateur historique) vaut retenu/3 vide
retenu(K, L, Cat, W) :- predicate_property(K:retenu(_, _, _), defined), K:retenu(L, Cat, W).
% K:lexique_partiel(L) : dans la langue L, un mot sans sens/4 peut avoir des sens hors du périmètre de K (NOYAU 0.4, point 13) ; un K qui ne définit pas
% lexique_partiel/1 vaut lexique_partiel vide
lexique_partiel(K, L) :- predicate_property(K:lexique_partiel(_), defined), K:lexique_partiel(L).
% le repli mot(L, W) d'un mot sans sens/4 n'est pas un inventaire exhaustif : le mot est retenu (point 9), ou sa langue est un lexique partiel (point 13)
repli_ouvert(K, L, Cat, W) :- ( retenu(K, L, Cat, W) -> true ; lexique_partiel(K, L) ).
% les nœuds d'un type demandé : lui-même si K le déclare nœud (ou, en interne, noeud(N)), sinon ses sens
noeuds(C, L, Cat, T, Ns) :-
    C = c(K, _, _, _, _),
    (   T = noeud(N) -> Ns = [N]
    ;   K:concept(T) -> Ns = [T]
    ;   sens_du_mot(C, L, Cat, T, Ns)
    ).
% l'inventaire des nœuds de T est certainement complet : un nœud, un repli (sauf celui d'un mot retenu : des sens ont été
% retirés ; ou d'un mot d'une langue à lexique partiel : des sens peuvent être hors du périmètre de K ; l'inventaire n'est pas complet),
% ou un exhaustif certain
inventaire_complet(C, L, Cat, T) :-
    C = c(K, _, _, _, _),
    (   T = noeud(_) -> true
    ;   K:concept(T) -> true
    ;   sans_sens_k(C, L, Cat, T) -> \+ repli_ouvert(K, L, Cat, T)
    ;   K:exhaustif(sens(L, Cat, T)), certain(C, exhaustif(sens(L, Cat, T)))
    ).

% les pas de sous ; un pas se nomme inclus(A, B) si K:inclus(A, B), sinon sous(A, B)
pas_nomme(K, A, B, F) :- K:sous(A, B), ( K:inclus(A, B) -> F = inclus(A, B) ; F = sous(A, B) ).
% atteignable par sous (un chemin existe) : l'ensemble des nœuds atteints, chacun vu une fois
atteint_sous(K, S, Ns) :- ferme(K, sous, [S], [S], Vus), member(N, Ns), memberchk(N, Vus), !.
% l'inclusion : par des pas certains (Mode = certain) ou par tous (Mode = tout) ; réflexive
atteint_inclus(C, Mode, N, S) :- fermeture(C, Mode, N, Vus), memberchk(S, Vus).
% le mode, d'une liste fermée ; l'erreur est levée ici : must_be(oneof(...)) ne lève pas la même d'une version de SWI-Prolog à l'autre.
% Écrit dans ce fichier : le vérificateur n'importe du dépôt qu'assertions.pl (ses mutants de test le rechargent d'après sa source).
mode_admis(Mode) :-
    (   \+ ground(Mode) -> instantiation_error(Mode)
    ;   memberchk(Mode, [certain, tout]) -> true
    ;   type_error(oneof([certain, tout]), Mode)
    ).
% la fermeture de N (N compris), mémorisée (clé : voir fermeture_memo/5) après un calcul qui a abouti ; ni une clé non close ni un terme
% cyclique (assertz/1 le refuse) ne se mémorisent
fermeture(C, Mode, N, Vus) :-
    mode_admis(Mode),
    C = c(K, _, _, _, Ex),
    ( Mode == tout -> Promus = [] ; Promus = Ex ),
    (   \+ ( ground(N-Promus), acyclic_term(N-Promus) ) -> ferme_inclus(C, Mode, [N], [N], Vus)
    ;   fermeture_memo(N, Mode, Promus, K, Vus0) -> Vus = Vus0
    ;   ferme_inclus(C, Mode, [N], [N], Vus),
        ( acyclic_term(Vus) -> assertz(fermeture_memo(N, Mode, Promus, K, Vus)) ; true )
    ).
ferme(K, sous, Front, Vus, Fin) :-
    findall(Y, ( member(X, Front), K:sous(X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    ( Ys == [] -> Fin = Vus ; append(Vus, Ys, V1), ferme(K, sous, Ys, V1, Fin) ).
ferme_inclus(C, Mode, Front, Vus, Fin) :-
    C = c(K, _, _, _, _),
    findall(Y, ( member(X, Front), K:inclus(X, Y), ( Mode == tout -> true ; certain(C, inclus(X, Y)) ),
                 \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    ( Ys == [] -> Fin = Vus ; append(Vus, Ys, V1), ferme_inclus(C, Mode, Ys, V1, Fin) ).

% un chemin valide : une liste sans répétition de nœuds, de pas K:sous, de premier nœud un sens du mot, de dernier un nœud du type
chemin_valide(K, Ch, Ss, Ns) :-
    is_list(Ch), Ch = [S0|_], memberchk(S0, Ss), last(Ch, Sn), memberchk(Sn, Ns),
    sort(Ch, Cs), length(Ch, N), length(Cs, N),
    \+ ( append(_, [A, B|_], Ch), \+ K:sous(A, B) ).

% les faits d'un chemin : sens(LT, …, S0), sens(LQ, …, Sn) quand ce sont des faits de K, et ses pas nommés
faits_du_chemin(C, Cat, W, T, Ch, Fs) :-
    C = c(K, _, LT, LQ, _), Ch = [S0|_], last(Ch, Sn),
    findall(F, ( ( K:sens(LT, Cat, W, S0), F = sens(LT, Cat, W, S0)
                 ; T \= noeud(_), K:sens(LQ, Cat, T, Sn), F = sens(LQ, Cat, T, Sn)
                 ; append(_, [A, B|_], Ch), pas_nomme(K, A, B, F) ) ), Fs0),
    sort(Fs0, Fs).
langue_du_fait(sens(L, _, _, _), L) :- !.
langue_du_fait(exhaustif(sens(L, _, _)), L) :- !.
langue_du_fait(designe(L, _, _), L) :- !.
langue_du_fait(exhaustif(designe(L, _)), L) :- !.
langue_du_fait(_, toutes).

% une hypothèse de connaissance pour un fait non certain
hyp_de_fait(C, F, H) :-
    C = c(K, _, _, _, _), \+ certain(C, F), fond_unique(K, F, hypothese(N, P, Cd)), H = hyp(N, connaissance(F, P, Cd)).
fondement_conforme(C, F, Hs) :-
    C = c(K, _, _, _, _), fond_unique(K, F, Fd),
    (   fondement_sur(Fd) -> true
    ;   Fd = hypothese(N, P, Cd), memberchk(N, [connaissance_non_attestee, connaissance_contestee]),
        memberchk(hyp(N, connaissance(F, P, Cd)), Hs),
        Cd = conditions(Lg, Pm), langue_du_fait(F, Lg), K:perimetre(Per), Pm == Per
    ).

% --- Les appuis cités : ce que l'assertion du graphe dit, et le lien qu'elle porte -------------------------------------

% mot_cite(C, S, A, Ap, Cat, W, T, O, Lien) : l'appui cite une assertion de mot W (catégorie Cat), pour un atome de type T ;
% O est l'occurrence (l'assertion de l'appui) et Lien le lien cité
mot_cite(C, S, A, br(_, _, Ap), Cat, W, T, O, L) :- mot_cite(C, S, A, Ap, Cat, W, T, O, L).
mot_cite(c(_, G, _, _, _), _, type(_, T), appui(E, E, _, L), n, W, T, E, L) :- memberchk(entite(E, W, _), G).
mot_cite(c(_, G, _, _, _), _, propriete(_, T), appui(A, _, _, L), a, W, T, A, L) :- memberchk(propriete(A, _, W, _), G).
mot_cite(c(_, G, _, _, _), _, evenement(_, T), appui(V, V, _, L), v, W, T, V, L) :- memberchk(evenement(V, W, _), G).
mot_cite(c(_, G, _, _, _), _, relation(_, T, _), appui(A, _, _, L), r, W, T, A, L) :- memberchk(relation(A, _, W, _, _), G).
mot_cite(c(_, G, _, _, _), _, genre(T), appui(E, E, _, L), n, W, T, E, L) :- memberchk(entite(E, W, _), G).

lien_cite_valide(C, _, A, br(_, R, Ap)) :- !, lien_de_branche(C, R, A, Ap).
lien_cite_valide(C, S, A, Ap) :-
    (   mot_cite(C, S, A, Ap, Cat, W, T, _, Lien) -> lien_lexical_valide(C, Cat, W, T, Lien)
    ;   A = nom(_, Ks), Ap = appui(Ass, _, _, Lien) -> lien_de_nom(C, Ass, Ks, Lien)
    ;   A = role(_, _, _) -> Ap = appui(_, _, _, egal)
    ).
% un lien lexical : une couverture si chaque sens du mot atteint le type (recalculé), un chemin sinon
lien_lexical_valide(C, Cat, W, T, Lien) :-
    C = c(K, _, LT, LQ, _), sens_du_mot(C, LT, Cat, W, Ss), noeuds(C, LQ, Cat, T, Ns),
    findall(S, ( member(S, Ss), atteint_sous(K, S, Ns) ), Couv),
    (   Couv == Ss
    ->  Lien = couverture(W0, S0, Chs), W0 == W, memberchk(S0, Ss),
        length(Chs, N), length(Ss, N),
        forall(nth1(I, Ss, Si), ( nth1(I, Chs, Ch), Ch = [Si|_], chemin_valide(K, Ch, Ss, Ns) ))
    ;   Lien = chemin(W0, Ch), W0 == W, chemin_valide(K, Ch, Ss, Ns)
    ).
% un lien de nom (§ 6, V3) : designation/3 si chaque individu de Dom(LT, Cle) a une chaîne (recalculé), designation_chaine/2 sinon ;
% designation_par_cle/1 si Cle est la clé de Ks et qu'aucune des deux désignations de Cle n'est certainement exhaustive (vide ou non)
lien_de_nom(C, Ass, Ks, Lien) :-
    C = c(_, G, _, _, _), memberchk(nom(Ass, _, Nom, _), G),
    lien_de_la_forme(C, Nom, Ks, Lien).
lien_de_la_forme(C, Nom, Ks, Lien) :-
    C = c(K, _, LT, LQ, _), K:cle_de_nom(Nom, Cl),
    individus(C, LT, Cl, Dom), individus_de(C, LQ, Ks, Cibles),
    (   Lien = designation_par_cle(Cl0)
    ->  Cl0 == Cl, memberchk(Cl, Ks), \+ designation_certaine(C, LT, Cl), \+ designation_certaine(C, LQ, Cl)
    ;   Dom \== [], forall(member(I, Dom), rejoint(C, tout, I, Cibles))
    ->  Lien = designation(Cl0, I0, Chs), Cl0 == Cl, Dom = [I00|_], I0 == I00,                 % I0 : le plus petit de Dom
        length(Chs, N), length(Dom, N),
        forall(nth1(I, Dom, Di), ( nth1(I, Chs, Ch), Ch = [Di|_], chaine_valide(K, Ch, Dom, Cibles) ))
    ;   Lien = designation_chaine(Cl0, Ch), Cl0 == Cl, chaine_valide(K, Ch, Dom, Cibles)
    ).

% les faits que cite un appui : ceux de ses chemins, et l'exhaustivité du mot pour une couverture
faits_cites(C, S, A, br(_, _, Ap), Fs) :- A \= nom(_, _), !, faits_cites(C, S, A, Ap, Fs).
faits_cites(C, S, A, Ap, Fs) :-
    mot_cite(C, S, A, Ap, Cat, W, T, _, Lien), !, C = c(K, _, LT, _, _),
    (   Lien = couverture(_, _, Chs)
    ->  findall(F, ( member(Ch, Chs), faits_du_chemin(C, Cat, W, T, Ch, Fx), member(F, Fx) ), Fs0),
        (   \+ sans_sens_k(C, LT, Cat, W), K:exhaustif(sens(LT, Cat, W)) -> Fs1 = [exhaustif(sens(LT, Cat, W))|Fs0]
        ;   Fs1 = Fs0 ),
        sort(Fs1, Fs)
    ;   Lien = chemin(_, Ch), faits_du_chemin(C, Cat, W, T, Ch, Fs)
    ).
faits_cites(C, S, A, Ap, Fs) :-
    appui_nom(C, S, A, Ap, Cl, Ks, _, _, Lien), !,
    (   Lien = designation(_, _, Chs)
    ->  findall(F, ( member(Ch, Chs), faits_chaine(C, Cl, Ks, Ch, Fx), member(F, Fx) ), Fs0), sort(Fs0, Fs)
    ;   Lien = designation_chaine(_, Ch) -> faits_chaine(C, Cl, Ks, Ch, Fs)
    ;   Fs = [] ).
faits_cites(_, _, _, _, []).

% un mot dont l'inventaire n'est ni déclaré exhaustif ni un repli innocent : des sens dans K sans exhaustif, ou le repli d'un
% mot retenu (point 9), ou d'un mot sans sens/4 d'une langue à lexique partiel (point 13)
inventaire_non_exhaustif(C, L, Cat, W) :-
    C = c(K, _, _, _, _),
    (   sans_sens_k(C, L, Cat, W) -> repli_ouvert(K, L, Cat, W)
    ;   \+ K:exhaustif(sens(L, Cat, W))
    ).

% les hypothèses que demande un appui cité (V5) : celles du lien (R1, R2), celles des négations possibles
hyp_requise(C, S, A, Ap, H) :-
    mot_cite(C, S, A, Ap, Cat, W, T, O, Lien),
    C = c(_, _, LT, _, _),
    (   Lien = couverture(_, _, _), inventaire_non_exhaustif(C, LT, Cat, W),
        H = hyp(inventaire_non_exhaustif, sens_inventorie(O, W))
    ;   Lien = chemin(_, _), H = hyp(lecture_sens, sens_suppose(O, W, T))
    ;   faits_cites(C, S, A, Ap, Fs), member(F, Fs), hyp_de_fait(C, F, H)
    ).
hyp_requise(C, S, A, Ap, H) :-
    appui_nom(C, S, A, Ap, Cl, Ks, O, _, Lien), C = c(_, _, LT, _, _),
    (   Lien = designation_par_cle(_), H = hyp(designation, designation_supposee(O, Cl, Ks))
    ;   Lien = designation_chaine(_, _), H = hyp(designation, designation_supposee(O, Cl, Ks))
    ;   Lien = designation(_, _, _), \+ designation_certaine(C, LT, Cl), H = hyp(designation, designation_supposee(O, Cl, Ks))
    ;   faits_cites(C, S, A, Ap, Fs), member(F, Fs), hyp_de_fait(C, F, H) ).
hyp_requise(C, S, A, Ap, H) :-
    C = c(_, _, LT, LQ, _),
    premisse_citee(C, S, A, Ap, B, Es, Vs),
    (   instancie(A, S, Ag), nies_possibles(C, LQ, Ag, Hx), member(H, Hx)
    ;   instancie(B, S, Bg), nies_possibles(C, LT, Bg, Hx), member(H, Hx)
    ;   member(E, Es), existence_possible(C, E, H)
    ;   member(V, Vs), evenement_possible(C, V, H) ).

% les prémisses d'un appui cité : l'assertion reformée avec son propre mot, les entités et les événements cités
premisse_citee(C, S, A, Ap, B, Es, Vs) :- premisse_(C, S, A, Ap, B, Es, Vs).
premisse_(c(K, G, _, _, _), _, nom(X, _), br(_, _, appui(A, E, _, _)), nom_cite(X, Cl, Nom), [E], []) :- !,
    memberchk(nom(A, E, Nom0, _), G), nom_lu_par_la_branche(G, A, Nom0, Nom), K:cle_de_nom(Nom, Cl).
premisse_(C, S, A, br(_, _, Ap), B, Es, Vs) :- premisse_(C, S, A, Ap, B, Es, Vs).
premisse_(c(_, G, _, _, _), _, type(X, _), appui(E, E, _, _), type(X, W), [E], []) :- memberchk(entite(E, W, _), G).
premisse_(c(K, G, _, _, _), _, nom(X, _), appui(A, E, _, _), nom_cite(X, Cl, Nom), [E], []) :-
    memberchk(nom(A, E, Nom, _), G), K:cle_de_nom(Nom, Cl).
premisse_(c(_, G, _, _, _), _, propriete(X, _), appui(A, E, _, _), propriete(X, W), [E], []) :-
    memberchk(propriete(A, E, W, _), G).
premisse_(c(_, G, _, _, _), _, evenement(X, _), appui(V, V, _, _), evenement(X, W), [], []) :-
    memberchk(evenement(V, W, _), G).
premisse_(_, _, role(X, Ro, Y), appui(role(V, Ro, E), _, _, _), role(X, Ro, Y), [E], [V]).
premisse_(c(_, G, _, _, _), _, relation(X, _, Y), appui(A, _, _, _), relation(X, W, Y), [E1, E2], []) :-
    memberchk(relation(A, E1, W, E2, _), G).
premisse_(c(_, G, _, _, _), _, genre(_), appui(E, E, _, _), genre(W), [], []) :- memberchk(entite(E, W, _), G).

% l'existence d'une entité citée : le type de son mot, pour sa classe
existence_atome(c(_, G, _, _, _), E, type(R, W)) :-
    member(entite(E, W, _), G), W \== nom_propre, member(entite(R, _, _), G), meme_classe(G, E, R), representant(G, R), !.
inexistante(C, E) :- C = c(_, _, LT, _, _), existence_atome(C, E, Ag), nie_certain(C, LT, Ag).
existence_possible(C, E, H) :- C = c(_, _, LT, _, _), existence_atome(C, E, Ag), nies_possibles(C, LT, Ag, Hx), member(H, Hx).
evenement_nie(C, V) :- C = c(_, G, LT, _, _), memberchk(evenement(V, W, _), G), nie_certain(C, LT, evenement(V, W)).
evenement_possible(C, V, H) :-
    C = c(_, G, LT, _, _), memberchk(evenement(V, W, _), G), nies_possibles(C, LT, evenement(V, W), Hx), member(H, Hx).

% --- Les négations (§ 3.3) ---------------------------------------------------------------------------------------------

% cible(C, Ag, Cat, T, Id, W2) : l'assertion niée Id, de mot W2, nie l'atome fermé Ag (§ 1.1 de 0.3)
cible(c(_, G, _, _, _), type(R, T), n, T, E, W2) :-
    member(entite(E, W2, _), G), W2 \== nom_propre, qualifie(G, E, neg, represente, _), sans_autre_dit(G, E),
    (   member(entite(E2, _, _), G), meme_classe(G, E2, E), present(G, E2) -> meme_classe(G, E, R)
    ;   \+ ( member(entite(E2, _, _), G), E2 \== E, meme_classe(G, E2, E) )
    ).
cible(c(_, G, _, _, _), propriete(R, P), a, P, A, W2) :-
    member(propriete(A, E, W2, _), G), meme_classe(G, E, R), qualifie(G, A, neg, represente, _), present(G, E).
cible(c(_, G, _, _, _), evenement(V, P), v, P, N, W2) :-
    qualifie(G, V, pos, represente, _), member(evenement(N, W2, _), G), N \== V, qualifie(G, N, neg, represente, _),
    forall(member(role(N, Ro, E), G), ( present(G, E), member(role(V, Ro, E2), G), meme_classe(G, E2, E) )).
cible(c(_, G, _, _, _), relation(R1, Re, R2), r, Re, A, W2) :-
    member(relation(A, E1, W2, E2, _), G), meme_classe(G, E1, R1), meme_classe(G, E2, R2),
    qualifie(G, A, neg, represente, _), present(G, E1), present(G, E2).
cible(c(_, G, _, _, _), genre(T), n, T, E, W2) :-
    member(entite(E, W2, _), G), W2 \== nom_propre, qualifie(G, E, neg, oeuvre, _), sans_autre_dit(G, E).

% le statut d'une négation de l'atome (type T lu dans L) par une assertion niée de mot W2 (langue LT) :
% certaine | lecture | connaissance(Faits)
statut(C, L, Cat, T, W2, Stat) :-
    C = c(K, _, LT, _, _),
    noeuds(C, L, Cat, T, Ns), sens_du_mot(C, LT, Cat, W2, Ws),
    findall(N-sens(L, Cat, T, N), ( T \= noeud(_), member(N, Ns), K:sens(L, Cat, T, N) ), FN),
    findall(S-sens(LT, Cat, W2, S), ( member(S, Ws), K:sens(LT, Cat, W2, S) ), FS),
    (   inventaire_complet(C, L, Cat, T), inventaire_complet(C, LT, Cat, W2),
        \+ ( member(_-F, FN), \+ certain(C, F) ), \+ ( member(_-F, FS), \+ certain(C, F) ),
        \+ ( member(N, Ns), member(S, Ws), \+ atteint_inclus(C, certain, N, S) )
    ->  Stat = certaine
    ;   member(N, Ns), member(S, Ws), atteint_inclus(C, certain, N, S),
        \+ ( member(N-F, FN), \+ certain(C, F) ), \+ ( member(S-F, FS), \+ certain(C, F) )
    ->  Stat = lecture
    ;   findall(F, ( member(N, Ns), member(S, Ws), atteint_inclus(C, tout, N, S), fait_du_couple(C, FN, FS, N, S, F),
                     \+ certain(C, F) ), Fs0),
        Fs0 \== [], sort(Fs0, Fs), Stat = connaissance(Fs)
    ).
fait_du_couple(_, FN, _, N, _, F) :- member(N-F, FN).
fait_du_couple(_, _, FS, _, S, F) :- member(S-F, FS).
% les pas inclus(A, B) de K sur un chemin de N à S : A dans la fermeture de N, S dans celle de B
fait_du_couple(C, _, _, N, S, inclus(A, B)) :-
    C = c(K, _, _, _, _), pas_ranges(K, Etat), fermeture(C, tout, N, Depuis),
    pas_depuis(Etat, Depuis, A, B), atteint_inclus(C, tout, B, S).

% Les pas de K sont ceux que K:inclus(A, B) énumère, A et B libres, et non ceux de K:inclus(A, B) appelé avec A lié : un K peut
% n'en énumérer aucun (connaissances_commun exige integer(A)), et l'ensemble des faits rendus ne doit pas en dépendre. Ils sont
% énumérés une fois par appel et rangés dans un trie, lu par A (un trie se construit et se détruit en bien moins de temps que des
% clauses) ; des pas non clos ne se rangent pas, la liste est parcourue (liste(Pas)). Des pas cycliques ne passent ni par le trie ni
% par le mémo (trie_insert/2 et assertz/1 les refusent) : la liste est énumérée à chaque demande.
pas_ranges(K, Etat) :-
    niveau_courant(Niveau),
    (   pas_memo(Niveau-K, Etat0) -> Etat = Etat0
    ;   findall(A-B, K:inclus(A, B), Pas),
        (   \+ acyclic_term(Pas) -> Etat = liste(Pas)
        ;   ground(Pas) -> ranger_trie(Niveau-K, Pas, Etat)
        ;   Etat = liste(Pas), assertz(pas_memo(Niveau-K, Etat))
        )
    ).
% le trie n'est gardé qu'une fois rempli et inscrit au mémo (vider_memo_recherche/0 le détruit) ; toute autre issue le détruit ici
ranger_trie(Cle, Pas, trie(T)) :-
    setup_call_catcher_cleanup(
        trie_new(T),
        ( forall(member(P, Pas), ignore(trie_insert(T, P))),                  % un pas énuméré deux fois : une entrée
          assertz(pas_memo(Cle, trie(T))) ),
        Issue,
        ( Issue == exit -> true ; retractall(pas_memo(Cle, trie(T))), trie_destroy(T) )).
pas_depuis(trie(T), Depuis, A, B) :- member(A, Depuis), trie_gen(T, A-B).
pas_depuis(liste(Pas), Depuis, A, B) :- member(A-B, Pas), memberchk(A, Depuis).

% une négation certaine d'un atome fermé (§ 6 pour la négation d'un nom : une liste de clés est une disjonction, D24, niée si chaque
% clé est certainement touchée ; la prémisse d'un appui de nom est l'atome nom(R, [Cl]) lu dans LT)
nie_certain(C, L, nom(R, Ks)) :- !, nie_liste_niveau(C, L, R, Ks, certaine).
nie_certain(C, L, nom_cite(R, Cl, Nom)) :- !, prem_niee_niveau(C, L, R, Cl, Nom, certaine).
nie_certain(C, L, Ag) :- cible(C, Ag, Cat, T, _, W2), statut(C, L, Cat, T, W2, certaine), !.
% § 6 : les noms niés de la classe R (assertions niées, porteur présent) : n(Nom, Cle)
noms_nies_de(C, R, Ns) :-
    C = c(K, G, _, _, _),
    findall(n(Nom, Cl), ( member(nom(A, E, Nom, _), G), meme_classe(G, E, R), qualifie(G, A, neg, represente, _), present(G, E),
                          K:cle_de_nom(Nom, Cl) ), Ns0),
    sort(Ns0, Ns).
% § 6 : la négation de la clé Cp (lue dans LT) touche la clé Kq (lue dans L) certainement (Dom(LT, Cp) et Dom(L, Kq) certainement
% exhaustifs, non vides, de faits designe certains, chaque couple certainement alias), ou possiblement (Cp = Kq, ou un couple relié
% par des alias quelconques)
touche_certain(C, L, Cp, Kq) :-
    C = c(_, _, LT, _, _),
    designation_close_et_certaine(C, LT, Cp), designation_close_et_certaine(C, L, Kq),
    individus(C, LT, Cp, D1), individus(C, L, Kq, D2),
    \+ ( member(I, D1), member(J, D2), \+ rejoint(C, certain, I, [J]) ).
touche_possible(C, L, Cp, Kq) :-
    (   Cp == Kq -> true
    ;   C = c(_, _, LT, _, _), individus(C, LT, Cp, D1), individus(C, L, Kq, D2), member(I, D1), rejoint(C, tout, I, D2) ), !.
% le meilleur niveau auquel un des noms niés Ns touche la clé Kq
niveau_touche(C, L, Ns, Kq, Niv) :-
    findall(N, ( member(n(_, Cp), Ns),
                 (   touche_certain(C, L, Cp, Kq) -> N = certaine ; touche_possible(C, L, Cp, Kq) -> N = possible ) ), Nvs),
    Nvs \== [], ( memberchk(certaine, Nvs) -> Niv = certaine ; Niv = possible ).
% la négation de nom(R, Ks) lue dans L : certaine si chaque clé est certainement touchée ; possible si chaque clé est au moins
% possiblement touchée, sans que toutes le soient certainement
nie_liste_niveau(C, L, R, Ks, Niv) :-
    Ks = [_|_], noms_nies_de(C, R, Ns),
    findall(N, ( member(Ki, Ks), niveau_touche(C, L, Ns, Ki, N) ), Nvs),
    length(Ks, Len), length(Nvs, Len),
    (   \+ ( member(N, Nvs), N \== certaine ) -> Niv = certaine ; Niv = possible ).
% la prémisse nom(R, [Cl]) lue dans L = LT : niée certainement par un nom nié de même forme d'origine ou dont la clé touche
% certainement Cl ; possiblement par un nom nié dont la clé touche possiblement Cl
prem_niee_niveau(C, L, R, Cl, Nom, certaine) :-
    noms_nies_de(C, R, Ns),
    (   memberchk(n(Nom, _), Ns) -> true ; member(n(_, Cp), Ns), touche_certain(C, L, Cp, Cl) ), !.
prem_niee_niveau(C, L, R, Cl, _, possible) :-
    noms_nies_de(C, R, Ns), member(n(_, Cp), Ns), touche_possible(C, L, Cp, Cl), !.
% les hypothèses des négations seulement possibles d'un atome fermé
nies_possibles(C, L, nom(R, Ks), Hs) :- !,
    (   nie_liste_niveau(C, L, R, Ks, certaine) -> Hs = []
    ;   nie_liste_niveau(C, L, R, Ks, possible) -> Hs = [hyp(designation, negation_autre_designation(nom(R, Ks)))]
    ;   Hs = [] ).
nies_possibles(C, L, nom_cite(R, Cl, Nom), Hs) :- !,
    (   prem_niee_niveau(C, L, R, Cl, Nom, certaine) -> Hs = []
    ;   prem_niee_niveau(C, L, R, Cl, Nom, possible) -> Hs = [hyp(designation, negation_autre_designation(nom(R, [Cl])))]
    ;   Hs = [] ).
nies_possibles(C, L, Ag, Hs) :-
    findall(H, ( cible(C, Ag, Cat, T, _, W2), statut(C, L, Cat, T, W2, Stat), Stat \== certaine,
                 hyp_negation(C, L, Ag, Stat, H) ), Hs0), sort(Hs0, Hs).
hyp_negation(_, L, Ag, lecture, hyp(lecture_sens, negation_autre_sens(L, Ag))).
hyp_negation(c(K, _, _, _, _), L, Ag, connaissance(Fs), hyp(N, negation_non_etablie(L, Ag, Fs))) :-
    (   member(F, Fs), fond_unique(K, F, hypothese(connaissance_contestee, _, _)) -> N = connaissance_contestee
    ;   N = connaissance_non_attestee ).

instancie(v(N), S, X) :- !, memberchk(v(N)-X, S).
% la variable S (σ) est déclarée libre, {S} : sans cela, le sens de la lambda dépend de l'ordre de chargement de yall (S devenait une
% variable fraîche si yall était chargée avant ce module : codage.pl charge satisfaction avant lui)
instancie(T, S, Ti) :- compound(T), !, T =.. [F|As], maplist({S}/[A, B]>>instancie(A, S, B), As, Bs), Ti =.. [F|Bs].
instancie(T, _, T).

% --- Les incompatibilités (§ 2) ------------------------------------------------------------------------------------------

% les occurrences citées par un lien lexical : occ(O, Cat, W, S0, B)
occurrences(C, S, Js, Os) :-
    findall(occ(O, Cat, W, S0, B), ( member(j(_, A, Ap), Js), atome(A), mot_cite(C, S, A, Ap, Cat, W, _, O, Lien),
                                     sens_temoin(Lien, S0), premisse_citee(C, S, A, Ap, B, _, _) ), Os).
sens_temoin(couverture(_, S0, _), S0).
sens_temoin(chemin(_, [S0|_]), S0).
% INC-1 : une occurrence, un sens témoin
inc1(C, S, Js) :- occurrences(C, S, Js, Os), \+ ( member(occ(O, _, _, S1, _), Os), member(occ(O, _, _, S2, _), Os), S1 \== S2 ).
% INC-2 : l'assertion de chaque occurrence, prise au sens témoin, n'est pas niée de façon certaine
inc2(C, S, Js) :-
    C = c(_, _, LT, _, _), occurrences(C, S, Js, Os),
    \+ ( member(occ(_, _, _, S0, B), Os), en_ce_sens(B, S0, Bs), instancie(Bs, S, Bg), nie_certain(C, LT, Bg) ).
en_ce_sens(type(X, _), N, type(X, noeud(N))).
en_ce_sens(propriete(X, _), N, propriete(X, noeud(N))).
en_ce_sens(evenement(X, _), N, evenement(X, noeud(N))).
en_ce_sens(relation(X, _, Y), N, relation(X, noeud(N), Y)).
en_ce_sens(genre(_), N, genre(noeud(N))).
% INC-3 : deux négations d'autre sens qu'une même assertion niée, d'inventaire certainement complet, touche, et dont chaque
% sens inclut (par des pas quelconques) tous les nœuds du type de l'une ou tous ceux du type de l'autre
inc3(C, Hs) :-
    C = c(_, _, LT, _, _),
    findall(L-A, member(hyp(lecture_sens, negation_autre_sens(L, A)), Hs), Ps0), sort(Ps0, Ps),
    \+ ( member(L1-A1, Ps), member(L2-A2, Ps), L1-A1 @< L2-A2,
         cible(C, A1, Cat, T1, Id, W2), cible(C, A2, Cat, T2, Id, W2),
         statut(C, L1, Cat, T1, W2, lecture), statut(C, L2, Cat, T2, W2, lecture),
         inventaire_complet(C, LT, Cat, W2), sens_du_mot(C, LT, Cat, W2, Ws),
         noeuds(C, L1, Cat, T1, N1), noeuds(C, L2, Cat, T2, N2),
         \+ ( member(Sw, Ws), \+ inclut_tous(C, N1, Sw), \+ inclut_tous(C, N2, Sw) ) ).
inclut_tous(C, Ns, Sw) :- \+ ( member(N, Ns), \+ atteint_inclus(C, tout, N, Sw) ).
% INC-4 (NOYAU 0.4, point 7 : lecture B ; point 8) : en tenant pour certains les faits des hypothèses de connaissance de la
% preuve, (a) aucune prémisse citée ne devient niée de façon certaine : l'atome, l'assertion reformée, l'existence des
% entités et l'événement des rôles des appuis, et l'existence des entités que citent les justifications des contraintes
% (etablie(distinct(E1, E2)), nombre(E)) ; (b) aucune négation_non_etablie de la preuve ne devient certaine ni possible
% par lecture (§ 3.3 : des pas inclus certains et des faits de sens certains) ; (c) (B4, tranche 2) K, ces faits tenus pour certains, reste
% conforme à INV-K5 : aucun fait distincts certain n'a ses extrémités reliées par des alias certains (dont ceux que ces faits promeuvent)
inc4(C, S, Js, Hs) :-
    C = c(K, G, LT, LQ, Ex),
    findall(F, member(hyp(_, connaissance(F, _, _)), Hs), Fs0), append(Ex, Fs0, Fs1), sort(Fs1, Fs),
    C2 = c(K, G, LT, LQ, Fs),
    \+ ( Fs \== [], vis_distincts(K, A0, B0, Src0), certain(C2, distincts(A0, B0, Src0)), rejoint(C2, certain, A0, [B0]) ),
    \+ ( member(j(_, A, Ap), Js), atome(A), premisse_citee(C2, S, A, Ap, B, Es, Vs),
         (   instancie(A, S, Ag), nie_certain(C2, LQ, Ag)
         ;   instancie(B, S, Bg), nie_certain(C2, LT, Bg)
         ;   member(E, Es), inexistante(C2, E)
         ;   member(V, Vs), evenement_nie(C2, V) ) ),
    \+ notation_de_branche_niee(C2, S, Js),                                        % D-1 : prémisse de la branche
    \+ ( member(j(_, _, contrainte(J)), Js), entites_citees(J, Ec), member(E, Ec), inexistante(C2, E) ),
    \+ ( member(hyp(_, negation_non_etablie(L, Ag, Faits)), Hs),
         cible(C, Ag, Cat, T, _, W2), statut(C, L, Cat, T, W2, connaissance(Faits)),
         statut(C2, L, Cat, T, W2, St2), memberchk(St2, [certaine, lecture]) ).
% les entités dont l'existence est une prémisse citée d'une justification de contrainte
entites_citees(etablie(distinct(E1, E2)), [E1, E2]).
entites_citees(nombre(E), [E]).

% --- La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 6 à 11) ----------------------------

% la forme d'une branche : P et X deux variables distinctes, les atomes type(P, Tete), relation(P, M, X) (ou leur disjonction
% sur les marques), nom(X, ClesDuPossesseur)
branche_de_requete(v(Np), r(Nb, Tete, Tetes, Ks), v(Nx), [type(v(Np), Tete), D, nom(v(Nx), KsX)]) :-
    atom(Np), atom(Nx), Np \== Nx, memberchk(Nb, [singulier, pluriel]), atom(Tete),
    maplist([L]>>( is_list(L), L \== [], maplist(atom, L) ), [Tetes, Ks, KsX]),
    (   D = ou(Ds) -> is_list(Ds), Ds = [_, _|_], maplist(marque_de_requete(Np, Nx), Ds)
    ;   marque_de_requete(Np, Nx, D)
    ).
marque_de_requete(Np, Nx, relation(v(Np), M, v(Nx))) :- atom(M).
% N4 : la variable du possesseur d'une branche n'apparaît nulle part hors d'elle
variables_de_branche_fraiches(F) :-
    findall(Pos-L, feuille(F, [], Pos, L), Ls),
    findall(Ch-X, branche(F, [], Ch, _, X), Bs),
    \+ ( member(Ch-X, Bs), member(Pos-L, Ls), \+ append(Ch, _, Pos), vars(L, Vs), memberchk(X, Vs) ).
feuille(et(Fs), P, Pos, L) :- !, nth1(I, Fs, F), append(P, [I], P1), feuille(F, P1, Pos, L).
feuille(ou(Fs), P, Pos, L) :- !, nth1(I, Fs, F), append(P, [I], P1), feuille(F, P1, Pos, L).
feuille(relationnelle(_, _, _, Fs), P, Pos, L) :- !, feuille(et(Fs), P, Pos, L).
feuille(L, P, P, L).
branche(relationnelle(_, R, X, _), P, P, R, X).
branche(et(Fs), P, Ch, R, X) :- nth1(I, Fs, F), append(P, [I], P1), branche(F, P1, Ch, R, X).
branche(ou(Fs), P, Ch, R, X) :- nth1(I, Fs, F), append(P, [I], P1), branche(F, P1, Ch, R, X).

% la preuve marquée : l'appui d'un atome dont le chemin traverse une branche est br(CheminDeLaBranche, R, Appui)
marquer_preuve(requete(_, F), preuve(Id, Vs, Rg, S, Js, Hs), preuve(Id, Vs, Rg, S, Js1, Hs)) :-
    findall(Ch-R, branche(F, [], Ch, R, _), Bs),
    maplist(marquer_j(Bs), Js, Js1).
marquer_j(Bs, j(C, A, Ap), j(C, A, Ap1)) :-
    (   Ap = appui(_, _, _, _), member(Ch-R, Bs), append(Ch, [_|_], C) -> Ap1 = br(Ch, R, Ap) ; Ap1 = Ap ).

% le nom que la branche lit : sans titre de personne s'il y en a un (D-R7) ; au plus un (assertions.pl : graphe_invalide)
nom_lu_par_la_branche(G, A, Nom0, Nom) :- ( memberchk(nom_sans_titre(A, N), G) -> Nom = N ; Nom = Nom0 ).

% l'appui positif d'un atome de la branche, de l'auteur
appui_de_branche(C, S, R, type(X, _), appui(E, E, P, _)) :-
    C = c(_, G, _, _, _),
    member(entite(E, W, P), G), W \== nom_propre, val(S, X, Cl), meme_classe(G, E, Cl),
    porteur_admis(G, E),
    tete_de_branche(C, R, E, Cl).
appui_de_branche(C, S, R, relation(X, M, Y), appui(A, E1, P, _)) :-
    C = c(_, G, LT, LQ, _),
    LT == LQ, marque_relation(LT, M),                                      % P-2 : la langue du texte est celle de la requête
    member(relation(A, E1, M, E2, P), G), val(S, X, R1), val(S, Y, R2), meme_classe(G, E1, R1), meme_classe(G, E2, R2),
    qualifie(G, A, pos, represente, auteur), porteur_admis(G, E1),         % Q-2 : seule la tête doit être présente
    \+ memberchk(coordonne(E2), G),                                        % P-7
    \+ un_second_relatum(G, LT, R1, R2),                                   % P-7, c5 : deux relata de la même tête
    memberchk(entite(E1, W1, _), G), W1 \== nom_propre,
    tete_de_branche(C, R, E1, R1),
    meme_synset_que_la_tete(C, R, W1, _).
appui_de_branche(c(_, G, _, _, _), S, _, nom(X, _), appui(A, E, P, _)) :-
    member(nom(A, E, _, P), G), val(S, X, Cl), meme_classe(G, E, Cl),
    nomme_par_l_auteur(G, A), nomme_par_l_auteur(G, E),                    % D-R8, P-6 : porteur nommé, pas forcément présent
    \+ memberchk(nom_incomplet(A), G).
un_second_relatum(G, LT, Cl1, Cl2) :-
    member(relation(_, E, M, F, _), G), marque_relation(LT, M), meme_classe(G, E, Cl1), \+ meme_classe(G, F, Cl2), !.
nomme_par_l_auteur(G, A) :- once(qualifie(G, A, pos, _, auteur)).                        % § 9, H : toute portée

% le lien cité d'un atome de la branche (V3)
lien_de_branche(C, R, type(_, T), appui(E, E, _, Lien)) :-
    C = c(_, G, _, _, _), memberchk(entite(E, W, _), G),
    lien_lexical_valide(C, n, W, T, Lien),
    ( Lien = chemin(_, [S0]) -> true ; Lien = couverture(_, S0, Chs), memberchk([S0], Chs) ),     % aucun pas (D-R6)
    meme_synset_que_la_tete(C, R, W, S0).
lien_de_branche(C, _, relation(_, M, _), appui(A, _, _, Lien)) :-
    C = c(_, G, LT, LQ, _), LT == LQ, marque_relation(LT, M), memberchk(relation(A, _, M, _, _), G),
    lien_lexical_valide(C, r, M, M, Lien).                                 % § 9, A : les règles ordinaires des sens
lien_de_branche(C, _, nom(_, Ks), appui(Ass, _, _, Lien)) :-
    C = c(_, G, _, _, _), memberchk(nom(Ass, _, Nom0, _), G), nom_lu_par_la_branche(G, Ass, Nom0, Nom),
    lien_de_la_forme(C, Nom, Ks, Lien).

% un sens S0 du mot W est un nœud de la tête dans la langue de la requête et d'un des lemmes anglais (le même synset)
meme_synset_que_la_tete(C, r(_, Tete, Tetes, _), W, S0) :-
    C = c(_, _, LT, LQ, _),
    sens_du_mot(C, LT, n, W, Ss), member(S0, Ss),
    noeuds(C, LQ, n, Tete, Nq), memberchk(S0, Nq),
    member(T, Tetes), noeuds(C, en, n, T, Ne), memberchk(S0, Ne), !.

% la tête admise E, de classe Cl, pour une notation de nombre Nb et de clés Ks
tete_de_branche(C, r(Nb, _, _, Ks), E, Cl) :-
    C = c(_, G, _, _, _),
    findall(N, member(nombre_grammatical(E, N), G), Ns0), sort(Ns0, [Nb]),       % P-5 : ce nombre et lui seul
    memberchk(determination(E, _), G),                                            % défini ou génitif ; le numéral est admis (Q-1)
    \+ memberchk(quantification(E, partitif), G),                                 % P-7 : la partie ne désigne pas
    \+ ( member(modifieur_non_subsectif(E3), G), meme_classe(G, E3, Cl) ),        % D-R6, § 9, E : toute la classe
    \+ classe_non_subsective(C, Cl),                                              % D-R6, § 14, B-2
    \+ complement_d_une_personne(C, Cl),                                          % P-6 (§ 9) : la portée
    \+ nom_incompatible_porte(C, Cl, Ks).                                         % D-R2
% une propriété ou une mention de la classe dont le mot est un modifieur non subsectif (le test commun des ressources)
classe_non_subsective(c(_, G, LT, _, _), Cl) :-
    member(propriete(_, E, W, _), G), meme_classe(G, E, Cl), mot_non_subsectif(propriete, LT, W), !.
classe_non_subsective(c(_, G, LT, _, _), Cl) :-
    member(entite(E, W, _), G), meme_classe(G, E, Cl), mot_non_subsectif(nom, LT, W), !.
% la classe Cl est le complément d'une autre classe dont une mention, coréférentes comprises, est un nom de personne
% (tete_personne/1, § 11 : le critère lexical est celui du lecteur) ; ni la polarité de la relation ni la présence de cette
% classe ne comptent
complement_d_une_personne(c(_, G, LT, _, _), Cl) :-
    member(relation(_, Tr, M, Co, _), G), marque_relation(LT, M), meme_classe(G, Co, Cl),
    \+ meme_classe(G, Tr, Cl), meme_classe(G, Tr, Rtr),
    member(tete_personne(E), G), meme_classe(G, E, Rtr), !.
% un nom que la classe porte désigne des individus, tous certainement distincts de tous ceux des clés de la notation
nom_incompatible_porte(C, Cl, Ks) :-
    C = c(K, G, LT, LQ, _),
    member(nom(A, E, Nom0, _), G), meme_classe(G, E, Cl), memberchk(polarite(A, pos), G),
    nom_lu_par_la_branche(G, A, Nom0, Nom),                               % § 9, C : la forme sans titre
    K:cle_de_nom(Nom, Clef),
    individus(C, LT, Clef, Is), Is \== [], individus_de(C, LQ, Ks, Js), Js \== [],
    \+ ( member(I, Is), member(J, Js), \+ couple_certain(C, I, J, _) ), !.

% V5 : une hypothèse par branche que la preuve traverse ; Oe l'entité de l'appui de relation, Ox l'assertion de nom du possesseur
hyp_de_branche(Js, hyp(designation, designation_relationnelle_supposee(Oe, Tete, Ox, Ks))) :-
    findall(Ch-r(Tete0, Ks0), member(j(_, _, br(Ch, r(_, Tete0, _, Ks0), _)), Js), Bs0), sort(Bs0, Bs),
    member(Ch-r(Tete, Ks), Bs),
    memberchk(j(_, relation(_, _, _), br(Ch, _, appui(_, Oe, _, _))), Js),
    memberchk(j(_, nom(_, _), br(Ch, _, appui(Ox, _, _, _))), Js).

% § 14 (D-1, option (a)) : l'hypothèse relationnelle se traite comme la prémisse de nom(v(p), Ks), lue dans la langue de la
% requête. R est la classe de p, Ks les clés de la notation d'une branche que la preuve traverse.
notation_traversee(S, Js, R, Ks) :-
    member(j(_, type(X, _), br(_, r(_, _, _, Ks), _)), Js), val(S, X, R).
% une négation certaine exclut la branche : la preuve est refusée (V7)
notation_de_branche_niee(C, S, Js) :-
    C = c(_, _, _, LQ, _), notation_traversee(S, Js, R, Ks), nie_certain(C, LQ, nom(R, Ks)), !.
% une négation seulement possible demande negation_autre_designation (V5)
hyp_de_notation(C, S, Js, H) :-
    C = c(_, _, _, LQ, _), notation_traversee(S, Js, R, Ks), nies_possibles(C, LQ, nom(R, Ks), Hs), member(H, Hs).

% --- La formule ------------------------------------------------------------------------------------------------------

sous_formule(F, F).
sous_formule(relationnelle(_, _, _, Fs), A) :- member(F, Fs), sous_formule(F, A).
sous_formule(et(Fs), A) :- member(F, Fs), sous_formule(F, A).
sous_formule(ou(Fs), A) :- member(F, Fs), sous_formule(F, A).

position(F, [], F).
position(et(Fs), [I|Is], A) :- nth1(I, Fs, F), position(F, Is, A).
position(ou(Fs), [I|Is], A) :- nth1(I, Fs, F), position(F, Is, A).
position(relationnelle(_, _, _, Fs), [I|Is], A) :- nth1(I, Fs, F), position(F, Is, A).

satisfait(et(Fs), C, Cs) :- !, forall(nth1(I, Fs, F), ( append(C, [I], C1), satisfait(F, C1, Cs) )).
satisfait(ou(Fs), C, Cs) :- !, once(( nth1(I, Fs, F), append(C, [I], C1), satisfait(F, C1, Cs) )).
satisfait(relationnelle(_, _, _, Fs), C, Cs) :- !, satisfait(et(Fs), C, Cs).
satisfait(_, C, Cs) :- memberchk(C, Cs).

% un chemin justifié n'est pas dans une branche d'un « ou » autre que celle qui est justifiée
dans_la_selection(_, _, [], _) :- !.
dans_la_selection(et(Fs), P, [I|Is], Cs) :- !, nth1(I, Fs, F), append(P, [I], P1), dans_la_selection(F, P1, Is, Cs).
dans_la_selection(relationnelle(_, _, _, Fs), P, Is, Cs) :- !, dans_la_selection(et(Fs), P, Is, Cs).
dans_la_selection(ou(Fs), P, [I|Is], Cs) :-
    nth1(I, Fs, F), append(P, [I], P1),
    \+ ( member(C2, Cs), append(P, [J|_], C2), J \== I ),                   % une seule branche du « ou »
    dans_la_selection(F, P1, Is, Cs).

vars(v(N), [v(N)]) :- !.
vars(T, Vs) :- compound(T), !, T =.. [_|As], foldl([A, V0, V]>>( vars(A, Va), append(V0, Va, V) ), As, [], Vs).
vars(_, []).

evenementielle(F, V) :- sous_formule(F, A), ( A = evenement(V0, _) ; A = role(V0, _, _) ), V0 == V, !.
bonne_sorte(G, F, V, X) :-
    (   evenementielle(F, V) -> memberchk(evenement(X, _, _), G)
    ;   memberchk(entite(X, _, _), G), representant(G, X)
    ).

val(S, V, X) :- memberchk(V-X, S).

% --- Le graphe, relu ici ---------------------------------------------------------------------------------------------

meme_classe(G, E, R) :- atteint(G, [E], [E], R).
atteint(_, _, Vus, R) :- memberchk(R, Vus), !.
atteint(G, Front, Vus, R) :-
    findall(Y, ( member(X, Front), ( member(coref(X, Y), G) ; member(coref(Y, X), G) ), \+ memberchk(Y, Vus) ), Ys0),
    sort(Ys0, Ys), Ys \== [], append(Vus, Ys, Vus1), atteint(G, Ys, Vus1, R).
representant(G, R) :- \+ ( member(entite(E, _, _), G), E @< R, meme_classe(G, E, R) ).

qualifie(G, A, Pol, Ctx, Q) :-
    memberchk(polarite(A, Pol), G), memberchk(modalite(A, affirme), G), memberchk(portee(A, Ctx), G),
    memberchk(enonciateur(A, Q), G), \+ ( member(alternative(_, As), G), memberchk(A, As) ).
present(G, E) :- qualifie(G, E, pos, represente, _).
porteur_admis(G, E) :- qualifie(G, E, pos, represente, auteur).      % un porteur que l'auteur dit présent (§ 1)
sans_autre_dit(G, E) :-
    \+ member(nom(_, E, _, _), G), \+ member(propriete(_, E, _, _), G), \+ member(relation(_, E, _, _, _), G),
    \+ member(relation(_, _, _, E, _), G), \+ member(role(_, _, E), G), \+ member(nombre(E, _), G),
    \+ member(distinct(E, _), G), \+ member(distinct(_, E), G).

% un appui positif cité : il existe, de l'auteur, admissible, conforme à σ (le lien est contrôlé à part)
appui_cite(C, S, A, br(_, R, Ap)) :- appui_de_branche(C, S, R, A, Ap).
appui_cite(c(_, G, _, _, _), S, type(X, _), appui(E, E, P, _)) :-
    member(entite(E, W, P), G), W \== nom_propre, val(S, X, R), meme_classe(G, E, R),
    qualifie(G, E, pos, represente, auteur).
appui_cite(c(_, G, _, _, _), S, nom(X, _), appui(A, E, P, _)) :-
    member(nom(A, E, _, P), G), val(S, X, R), meme_classe(G, E, R),
    qualifie(G, A, pos, represente, auteur), porteur_admis(G, E).
appui_cite(c(_, G, _, _, _), S, propriete(X, _), appui(A, E, P, _)) :-
    member(propriete(A, E, _, P), G), val(S, X, R), meme_classe(G, E, R),
    qualifie(G, A, pos, represente, auteur), porteur_admis(G, E).
appui_cite(c(_, G, _, _, _), S, evenement(X, _), appui(V, V, P, _)) :-
    val(S, X, V), member(evenement(V, _, P), G), qualifie(G, V, pos, represente, auteur).
appui_cite(c(_, G, _, _, _), S, role(X, Ro, Y), appui(role(V, Ro, E), E, P, _)) :-
    val(S, X, V), val(S, Y, R), member(role(V, Ro, E), G), memberchk(evenement(V, _, P), G), meme_classe(G, E, R),
    qualifie(G, V, pos, represente, auteur), porteur_admis(G, E).
appui_cite(c(_, G, _, _, _), S, relation(X, _, Y), appui(A, E1, P, _)) :-
    member(relation(A, E1, _, E2, P), G), val(S, X, R1), val(S, Y, R2), meme_classe(G, E1, R1), meme_classe(G, E2, R2),
    qualifie(G, A, pos, represente, auteur), porteur_admis(G, E1), porteur_admis(G, E2).
appui_cite(c(_, G, _, _, _), _, genre(_), appui(E, E, P, _)) :-
    member(entite(E, W, P), G), W \== nom_propre, qualifie(G, E, pos, oeuvre, auteur).

% --- Les individus et les noms propres (NOYAU 0.4, § 6, tranche 2) ---------------------------------------------------------

% les primitives de K de la tranche 2 ; une primitive que K ne définit pas est vide
vis_designe(K, L, Cle, I) :- predicate_property(K:designe(_, _, _), defined), K:designe(L, Cle, I).
vis_alias(K, A, B) :- predicate_property(K:alias(_, _), defined), K:alias(A, B).
vis_distincts(K, A, B, Src) :- predicate_property(K:distincts(_, _, _), defined), K:distincts(A, B, Src).
% Dom(L, Cle) : les individus que Cle désigne dans L ; individus_de : ceux d'une liste de clés (Cibles)
individus(c(K, _, _, _, _), L, Cle, Is) :- findall(I, vis_designe(K, L, Cle, I), Is0), sort(Is0, Is).
individus_de(C, L, Cles, Is) :- findall(I, ( member(Cle, Cles), individus(C, L, Cle, Ds), member(I, Ds) ), Is0), sort(Is0, Is).
% la désignation de Cle dans L est certainement exhaustive ; « close » : de plus non vide ; « certaine » : ses faits designe aussi
designation_certaine(C, L, Cle) :- C = c(K, _, _, _, _), K:exhaustif(designe(L, Cle)), certain(C, exhaustif(designe(L, Cle))).
designation_close(C, L, Cle) :- designation_certaine(C, L, Cle), individus(C, L, Cle, [_|_]).
designation_close_et_certaine(C, L, Cle) :-
    designation_close(C, L, Cle), individus(C, L, Cle, Is), \+ ( member(I, Is), \+ certain(C, designe(L, Cle, I)) ).

% INV-K5 : aucun alias certain entre deux individus certainement distincts (un fait distincts certain entre eux)
inv_k5_respecte(C) :-
    C = c(K, _, _, _, _),
    \+ ( vis_distincts(K, A, B, Src), certain(C, distincts(A, B, Src)), rejoint(C, certain, A, [B]) ).

% INV-X1 des désignations : un exhaustif(designe(L, Cle)) visible de fondement attestee n'a que des designe(L, Cle, I) visibles de fondement attestee
% (le fondement est celui de K:fondement/2 : un postulat n'est pas attestee ; un designe sans fondement unique ne l'est pas non plus)
inv_x1_respecte(C) :-
    C = c(K, _, _, _, _),
    \+ ( predicate_property(K:exhaustif(_), defined), K:exhaustif(designe(L, Cle)), ground(L-Cle), fond_unique(K, exhaustif(designe(L, Cle)), attestee(_)),
         vis_designe(K, L, Cle, I), \+ fond_unique(K, designe(L, Cle, I), attestee(_)) ).

% un pas d'alias de X à Y, dans les deux sens (X \== Y) ; son fait se nomme alias(X, Y) s'il est certain, sinon alias(Y, X) s'il est
% certain, sinon celui des deux qui existe, en commençant par alias(X, Y) (§ 6)
pas_d_alias(C, X, Y, F) :-
    C = c(K, _, _, _, _), X \== Y, ( vis_alias(K, X, Y) ; vis_alias(K, Y, X) ), !,
    (   vis_alias(K, X, Y), certain(C, alias(X, Y)) -> F = alias(X, Y)
    ;   vis_alias(K, Y, X), certain(C, alias(Y, X)) -> F = alias(Y, X)
    ;   vis_alias(K, X, Y) -> F = alias(X, Y)
    ;   F = alias(Y, X) ).
% les individus atteints depuis I (compris), par tous les pas (Mode = tout) ou par les pas certains seulement (Mode = certain)
famille(C, Mode, I, Vs) :- famille_(C, Mode, [I], [I], Vs).
famille_(C, Mode, Front, Vus, Vs) :-
    C = c(K, _, _, _, _),
    findall(Y, ( member(X, Front), ( vis_alias(K, X, Y) ; vis_alias(K, Y, X) ), \+ memberchk(Y, Vus),
                 pas_d_alias(C, X, Y, F), ( Mode == tout -> true ; certain(C, F) ) ), Ys0),
    sort(Ys0, Ys),
    (   Ys == [] -> Vs = Vus ; append(Vus, Ys, Vus1), famille_(C, Mode, Ys, Vus1, Vs) ).
rejoint(C, Mode, I, Cibles) :- famille(C, Mode, I, Vs), member(J, Cibles), memberchk(J, Vs), !.
% deux individus sont reliés par des alias quelconques (réflexif)
relies(C, I, J) :- famille(C, tout, I, Vs), memberchk(J, Vs).

% une chaîne valide : sans répétition, de pas d'alias, de premier individu un de Dom, de dernier un de Cibles
chaine_valide(K, Ch, Dom, Cibles) :-
    is_list(Ch), Ch = [I|_], memberchk(I, Dom), last(Ch, J), memberchk(J, Cibles),
    sort(Ch, Cs), length(Ch, N), length(Cs, N),
    \+ ( append(_, [A, B|_], Ch), \+ ( vis_alias(K, A, B) ; vis_alias(K, B, A) ) ).
% les faits d'une chaîne : designe(LT, Cle, I), ses pas, et designe(LQ, Kq, J) (Kq une clé de Ks, de préférence certaine, puis la plus petite)
faits_chaine(C, Cle, Ks, Ch, Fs) :-
    C = c(K, _, LT, LQ, _), Ch = [I|_], last(Ch, J),
    findall(N-Kq0, ( member(Kq0, Ks), vis_designe(K, LQ, Kq0, J), ( certain(C, designe(LQ, Kq0, J)) -> N = 0 ; N = 1 ) ), L),
    msort(L, [_-Kq|_]),
    findall(F, (   F = designe(LT, Cle, I)
               ;   append(_, [A, B|_], Ch), pas_d_alias(C, A, B, F)
               ;   F = designe(LQ, Kq, J) ), Fs0),
    sort(Fs0, Fs).
% un appui de nom cité : sa clé, ses clés, l'assertion, son nom et son lien
appui_nom(c(K, G, _, _, _), _, nom(_, Ks), appui(Ass, _, _, Lien), Cl, Ks, Ass, Nom, Lien) :-
    memberchk(nom(Ass, _, Nom, _), G), K:cle_de_nom(Nom, Cl).
appui_nom(c(K, G, _, _, _), _, nom(_, Ks), br(_, _, appui(Ass, _, _, Lien)), Cl, Ks, Ass, Nom, Lien) :-
    memberchk(nom(Ass, _, Nom0, _), G), nom_lu_par_la_branche(G, Ass, Nom0, Nom), K:cle_de_nom(Nom, Cl).

% Ret(O, Cle, Ks) : les individus de Dom(LT, Cle) reliés, par des alias quelconques, à un individu de Cibles(LQ, Ks). Il ne dépend que de
% (Cle, Ks), jamais du lien cité.
retenus_de(C, Cle, Ks, Ret) :-
    C = c(_, _, LT, LQ, _), individus(C, LT, Cle, Dom), individus_de(C, LQ, Ks, Cibles),
    findall(I, ( member(I, Dom), rejoint(C, tout, I, Cibles) ), Ret0), sort(Ret0, Ret).
% les candidats de chaque appui de nom de la preuve (supposé ou non) : d(Classe, Ret(O, Cle, [Kq]))
appuis_de_nom(C, S, Js, Ds) :-
    findall(d(R, Ret), ( member(j(_, A, Ap), Js), A = nom(X, _), appui_nom(C, S, A, Ap, Cl, Ks, _, _, _), val(S, X, R),
                         retenus_de(C, Cl, Ks, Ret) ), Ds).
% INC-5 : deux appuis de nom d'une même classe (d'une même occurrence ou de deux), de candidats non vides sans couple relié (B5 : un couple dont les
% classes d'alias certains sont reliées par un distincts certain n'est pas relié)
inc5(C, S, Js) :-
    appuis_de_nom(C, S, Js, Ds),
    \+ ( select(d(R, R1), Ds, Ds1), member(d(R, R2), Ds1), R1 \== [], R2 \== [],
         \+ ( member(I, R1), member(J, R2), relies(C, I, J), \+ couple_certain(C, I, J, _) ) ).      % B5
% INC-6 : deux classes que la preuve tient pour distinctes (toute contrainte distincts, quel que soit son fondement) ; Comp(R) =
% l'intersection, sur les appuis de nom de R (supposés ou non), des composantes d'alias quelconques de leurs candidats Ret(O, Cle, [Kq])
% non vides ; incompatible si Comp(A) et Comp(B) ne forment ensemble qu'une composante
inc6(C, S, Js) :-
    appuis_de_nom(C, S, Js, Ds),
    \+ ( member(j(_, distincts(X, Y), contrainte(_)), Js),
         val(S, X, A), val(S, Y, B), A \== B,
         comp_de(C, Ds, A, [Cp]), comp_de(C, Ds, B, [Cq]), Cp == Cq ).
comp_de(C, Ds, R, Comp) :-
    findall(Cs, ( member(d(R, Ret), Ds), Ret \== [], composantes_de(C, Ret, Cs) ), [Cs1|Reste]),
    foldl([Cs, A0, A1]>>findall(X, ( member(X, A0), memberchk(X, Cs) ), A1), Reste, Cs1, Comp).
composantes_de(C, Is, Cs) :-
    findall(Rep, ( member(I, Is), famille(C, tout, I, Vs), msort(Vs, [Rep|_]) ), Cs0), sort(Cs0, Cs).

% deux clés sont liées : égales, ou des candidats reliés par des alias quelconques (la translation de « à alias près » de 0.3)
cles_liees(_, A, B) :- A == B, !.
cles_liees(C, A, B) :-
    C = c(_, _, LT, _, _), individus(C, LT, A, D1), individus(C, LT, B, D2), member(I, D1), rejoint(C, tout, I, D2), !.

% deux individus sont certainement distincts : un fait distincts certain entre des individus certainement alias de chacun
couple_certain(C, I, J, Src) :-
    C = c(K, _, _, _, _), famille(C, certain, I, FI), famille(C, certain, J, FJ), member(I1, FI), member(J1, FJ),
    (   vis_distincts(K, I1, J1, Src), certain(C, distincts(I1, J1, Src))
    ;   vis_distincts(K, J1, I1, Src), certain(C, distincts(J1, I1, Src)) ).
% un fait distincts visible, de tout fondement, entre des individus reliés par des alias quelconques à I et à J
couple_vu(C, I, J) :-
    C = c(K, _, _, _, _), famille(C, tout, I, FI), famille(C, tout, J, FJ), member(I1, FI), member(J1, FJ),
    ( vis_distincts(K, I1, J1, _) ; vis_distincts(K, J1, I1, _) ), !.

noms_admissibles(C, R, Ns) :- findall(Cl, nom_admissible(C, R, Cl), L), sort(L, Ns).
% La distinction documentaire certaine entre deux classes (§ 6) : leurs noms admissibles ont une désignation certainement exhaustive,
% non vide, de faits certains ; chaque couple de candidats est certainement distinct ; aucun nom porté par l'une n'a un candidat relié,
% par des alias quelconques, à un candidat d'un nom admissible de l'autre (D26). Ca, Cb : les candidats de chaque classe ; N1, N2 : les clés de leurs noms admissibles.
distinction_documentaire(C, A, B, Ca, Cb, N1, N2) :-
    C = c(_, _, LT, _, _),
    noms_admissibles(C, A, N1), N1 \== [], noms_admissibles(C, B, N2), N2 \== [],
    \+ ( member(N, N1), \+ designation_close_et_certaine(C, LT, N) ),
    \+ ( member(N, N2), \+ designation_close_et_certaine(C, LT, N) ),
    individus_de(C, LT, N1, Ca), individus_de(C, LT, N2, Cb),
    \+ ( member(I, Ca), member(J, Cb), \+ couple_certain(C, I, J, _) ),
    \+ d26_lie(C, A, N2), \+ d26_lie(C, B, N1).
% D26 : un nom porté par la classe R a un candidat relié, par des alias quelconques, à un candidat d'un nom admissible Ns de l'autre
d26_lie(C, R, Ns) :-
    C = c(_, _, LT, _, _), portes(C, R, P), individus_de(C, LT, P, Pa), individus_de(C, LT, Ns, Na),
    member(I, Pa), member(J, Na), relies(C, I, J), !.
% une classe dite une et deux par K : deux de ses noms admissibles, de désignations certainement exhaustives, dont chaque couple de
% candidats est certainement distinct
classe_dite_deux_par_k(C, A) :-
    C = c(_, _, LT, _, _), noms_admissibles(C, A, Ns), member(N1, Ns), member(N2, Ns), N1 @< N2,
    designation_close_et_certaine(C, LT, N1), designation_close_et_certaine(C, LT, N2),
    individus(C, LT, N1, D1), individus(C, LT, N2, D2),
    \+ ( member(I, D1), member(J, D2), \+ couple_certain(C, I, J, _) ), !.
% une distinction seulement possible dans une classe : deux de ses noms admissibles ont des candidats que K dit distincts, à des alias
% quelconques près
distinction_possible_dans(C, A) :-
    C = c(_, _, LT, _, _), noms_admissibles(C, A, Ns), member(N1, Ns), member(N2, Ns), N1 @< N2,
    individus(C, LT, N1, D1), individus(C, LT, N2, D2), member(I, D1), member(J, D2), couple_vu(C, I, J), !.

% --- Les contraintes (§ 4.1 de 0.3 ; la distinction documentaire de la tranche 2 : § 6) --------------------------------------

contrainte_justifiee(C0, S, _, meme(X, Y), egalite) :-
    C0 = c(_, G, _, _, _),
    val(S, X, A), val(S, Y, B), A == B,
    % la classe n'est pas dite deux : ni par le texte (entre entités que l'auteur dit là), ni par K (distinction documentaire certaine)
    \+ ( member(distinct(E1, E2), G), meme_classe(G, E1, A), meme_classe(G, E2, A), porteur_admis(G, E1),
         porteur_admis(G, E2) ),
    \+ classe_dite_deux_par_k(C0, A).
contrainte_justifiee(C, S, _, distincts(X, Y), etablie(distinct(E1, E2))) :-
    C = c(_, G, _, _, _),
    val(S, X, A), val(S, Y, B), A \== B, meme_classe(G, E1, A), meme_classe(G, E2, B),
    ( memberchk(distinct(E1, E2), G) ; memberchk(distinct(E2, E1), G) ),
    porteur_admis(G, E1), porteur_admis(G, E2),          % une distinction entre deux entités que l'auteur dit là,
    \+ inexistante(C, E1), \+ inexistante(C, E2).        % et dont le texte ne nie pas l'existence
contrainte_justifiee(C, S, _, distincts(X, Y), documentaire(I1, I2, Src, N1, N2)) :-
    val(S, X, A), val(S, Y, B), A \== B,
    distinction_documentaire(C, A, B, [I1|_], [I2|_], N1, N2),                       % les plus petits candidats des deux classes
    findall(S1, couple_certain(C, I1, I2, S1), Ss), msort(Ss, [Src|_]), !.   % la plus petite source
contrainte_justifiee(C, S, Hs, distincts(X, Y), hypothese) :-
    val(S, X, A), val(S, Y, B), A \== B, memberchk(hyp(identite, distinction_supposee(X, Y, N1, N2)), Hs),
    noms(C, A, N1), noms(C, B, N2), N1 \== [], N2 \== [],
    portes(C, A, P1), portes(C, B, P2), \+ ( member(C1, P1), member(C2, P2), cles_liees(C, C1, C2) ).
contrainte_justifiee(C, S, _, nombre(X, N), nombre(E)) :-
    C = c(_, G, _, _, _),
    val(S, X, R), memberchk(nombre(E, N), G), meme_classe(G, E, R), porteur_admis(G, E), \+ inexistante(C, E),
    \+ ( member(nombre(E2, N2), G), N2 \== N, meme_classe(G, E2, R), present(G, E2) ).   % aucun autre nombre

% les hypothèses d'une contrainte justifiée : l'existence seulement possiblement niée d'une entité citée, la
% distinction supposée, et (§ 6) un meme qu'une distinction seulement possible touche
hyp_de_contrainte(C, S, meme(X, Y), egalite, hyp(designation, negation_autre_designation(meme(X, Y)))) :-
    val(S, X, A), distinction_possible_dans(C, A).
hyp_de_contrainte(C, S, distincts(X, Y), hypothese, hyp(identite, distinction_supposee(X, Y, N1, N2))) :-
    val(S, X, A), val(S, Y, B), noms(C, A, N1), noms(C, B, N2).
hyp_de_contrainte(C, _, _, etablie(distinct(E1, E2)), H) :- member(E, [E1, E2]), existence_possible(C, E, H).
hyp_de_contrainte(C, _, _, nombre(E), H) :- existence_possible(C, E, H).

% un nom sur lequel une distinction documentaire repose : de l'auteur, porteur admis, non contredit dans la classe
nom_admissible(C, R, Cl) :-
    C = c(K, G, _, _, _),
    member(nom(A, E, Nom, _), G), meme_classe(G, E, R), qualifie(G, A, pos, represente, auteur), porteur_admis(G, E),
    \+ inexistante(C, E),                                  % le porteur existe selon le texte (audit final, B1)
    K:cle_de_nom(Nom, Cl), \+ nie_dans_la_classe(C, R, Cl).
noms(C, R, Ns) :-
    C = c(K, G, _, _, _),
    findall(Cl, ( member(nom(A, E, Nom, _), G), meme_classe(G, E, R), qualifie(G, A, pos, represente, _),
                  present(G, E), K:cle_de_nom(Nom, Cl), \+ nie_dans_la_classe(C, R, Cl) ), Ns0), sort(Ns0, Ns).
portes(c(K, G, _, _, _), R, Ns) :-
    findall(Cl, ( member(nom(A, E, Nom, _), G), meme_classe(G, E, R), memberchk(polarite(A, pos), G),
                  K:cle_de_nom(Nom, Cl) ), Ns0), sort(Ns0, Ns).
nie_dans_la_classe(C, R, Cl) :-
    C = c(K, G, _, _, _),
    member(nom(A2, E2, Nom2, _), G), meme_classe(G, E2, R), qualifie(G, A2, neg, represente, _), present(G, E2),
    K:cle_de_nom(Nom2, C2), cles_liees(C, Cl, C2), !.
