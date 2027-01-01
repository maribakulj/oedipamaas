/*  Le moteur de satisfaction des requêtes, optimisé (docs/NOYAU.md, versions 0.2 et 0.3, § 4 et 5 ; docs/NOYAU_0_4.md,
    §§ 1 à 4, tranche 1).

    satisfaire(+K, +Graphe, +Requete, +Options, -Resultat)      Options : [langue_requete(LQ), budget(N), temps(Secondes),
                                                                 echeance(T), memo(oui|non), preference(Nom)]
        langue_requete(LQ) est OBLIGATOIRE (NOYAU 0.4, § 3.1) : absente, l'erreur options_invalides(Options). La langue du
                   texte LT est celle de doc(LT, _) du graphe. Il n'y a plus de satisfaire/4 : l'appel de 0.3 n'existe pas
                   pour 0.4 (aucune langue de requête n'est devinée).
        preference(Nom) : la politique de préférence entre preuves admissibles (docs/POLITIQUE_PREFERENCE.md ; preference.pl), Nom
                   enregistré dans preference:politique/3 (sinon l'erreur options_invalides). Facultative, une seule ; sans elle :
                   historique (le rangement d'avant, inchangé ; posé par resoudre/6 et solutions_classees_/6 : un module sans
                   fait preference/1 est une erreur nommée, politique_non_posee). Elle ne départage que les candidats de MÊME coût
                   L, au seul point candidats_d_atome/5, et jamais pour un atome nom (G1) ; elle ne crée ni ne retire aucun candidat et ne change ni le statut ni la classe d'une
                   solution (propositions 1 à 3) ni le budget (proposition 5) EN CALCUL COMPLET et SOUS BUDGET SEUL (ce que le vérificateur accepte et
                   l'exploitabilité ne changent pas non plus, sous réserve que le vérificateur accepte toute combinaison compatible : OBSERVÉ, T6, non démontré) ; SOUS DÉLAI (échéance,
                   temps(S) : la commande en a toujours un) rien n'est garanti : le coût de la clé et l'ordre des essais changent le moment
                   où l'échéance tombe, donc un code peut passer entre complet et incomplet (docs/POLITIQUE_PREFERENCE.md, § 6.3). Une politique à index demande que
                   preference:preparer_politique/3 ait chargé son index (la commande le fait une fois) ; sinon une erreur, jamais un repli.
        memo(non) : un diagnostic (jamais la production) : aucun mémo des appuis, aucune table de K ; la vue, les preuves et
                   les statuts sont les mêmes (un test le vérifie).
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
        K        le module de connaissances 0.4 (docs/NOYAU_0_4.md, § 1) : sens/4, concept/1, sous/2, inclus/2,
                 exhaustif/1, fondement/2, version/1, cle_de_nom/2 (candidats seulement), et, tranche 2 (docs/NOYAU_0_4.md, § 6) : designe/3,
                 alias/2 (sur des IDENTIFIANTS d'individus), distincts/3, exhaustif(designe(L, Cle)) ; chacun avec son fondement/2. Un K qui ne
                 définit pas designe/3 ou distincts/3 les a vides : aucun individu, donc aucune conclusion par nom sans hypothèse
                 (et, facultatif, retenu/3 : K:retenu(L, Cat, Mot), des sens existent mais ne sont pas visibles ; absent,
                 il se lit comme vide ; correction 9 : le repli mot(L, W) d'un mot retenu n'est pas exhaustif ;
                 et, facultatif, lexique_partiel/1 : K:lexique_partiel(L), dans la langue L un mot sans sens/4 peut avoir des
                 sens hors du périmètre de K, son repli est traité comme celui d'un mot retenu (correction 13) ; absent, vide)
        Graphe   la liste des assertions d'un document, validée (assertions:valider/2) ; invalide : une erreur
                 graphe_invalide(Erreurs)
        Requete  requete(Id, Formule), bien formée ; sinon une erreur requete_mal_formee(Id, Erreurs)
        Resultat resultat(Statut, Elements, Complet)
          Statut   etablie | etablie_sous_hypotheses | contradictoire | non_certifiee | ecartee | inconnue | incomplet
          Elements etablie, etablie_sous_hypotheses : les preuves (preuve/6, § 4 de NOYAU 0.4) ;
                   contradictoire, non_certifiee : les substitutions minimales, avec leur détail ;
                   ecartee : refutation(Sigma, substitution, Fondements) pour chaque substitution minimale fausse
                     (D31 : la portée est la substitution partielle, jamais la notation ni le document ; les
                     fondements : auteur, cite(Source), documentaire(Source de K), texte (une contrainte du graphe)) ;
                   inconnue, incomplet : partiel(Satisfaits, Manquants) (jamais une preuve)
          Complet  complet | incomplet (budget épuisé, ou échéance dépassée : Elements vaut alors [temps_depasse])

    satisfaire_lot(+K, +Graphe, +Requetes, +Options, -Resultats)   les requêtes d'un même document, une échéance commune

    preuves_interrompues(-Liste) : NOYAU 0.4, Q3. Pour le dernier appel de satisfaire/5 ou de satisfaire_lot/5, Liste =
        [Id-Preuves] : chaque requête que l'échéance ou le budget a interrompue sans conclusion (resultat(incomplet, …,
        incomplet)) et pour laquelle le calcul avait déjà certifié des solutions sous hypothèses ; Preuves : leurs preuves
        (preuve/6), COMPLÈTES (une solution certifiée entière, jamais une substitution partielle), non vérifiées. Elles ne
        changent ni le résultat ni le statut : le résultat de la requête reste resultat(incomplet, …, incomplet) (D32), et ces
        preuves n'en font jamais partie. Les solutions « vraies » trouvées avant une échéance restent perdues (§ 4.5 de
        NOYAU.md, gardé tel quel : Q3 ne parle que des conditionnelles). Chaque appel de satisfaire/5 ou de satisfaire_lot/5
        repart d'une liste vide : à lire avant l'appel suivant (état global, un fil à la fois).

    justifications_des_refutations(-Liste) : Q-A3 (a), 19/12 (docs/NOYAU_0_4.md, § 7). Pour le dernier appel de satisfaire/5 ou de
        satisfaire_lot/5, Liste = [Id-[S-Js]] : pour chaque requête Id de statut `ecartee` et chaque substitution réfutée S dont un
        fondement est documentaire(_), Js = [justif(LT, J)] triés : les justifications des contraintes `meme` réfutées documentairement,
        J = documentaire(I1, I2, Src, Cles1, Cles2) (celle de la distinction de deux classes, ou, pour une réfutation de `meme` sur
        UNE classe dont deux noms admissibles sont certainement distincts, la même forme avec les clés [C1] et [C2] de ces deux noms et
        le couple de candidats qui fonde la réfutation), LT la langue du texte. C'est un relevé : il ne change ni le résultat ni les
        fondements (le terme refutation/3 est inchangé) ; il sert à la qualification, qui en tire les postulats des faits dont dépend
        chaque réfutation documentaire (sortie_noyau.pl). Aucune justification pour les autres fondements (auteur, cite(S), texte,
        négation d'un atome). Même statut d'état global que preuves_interrompues/1.

    solutions_classees(+K, +Graphe, +Requete, +Options, -Vue) : la vue que le moteur de référence doit reproduire exactement
        vue(Certifiables, Contradictoires, NonCertifiees, Fausses)
          Certifiables   [cert(Classe, Sigma, Selection)] ; Classe : vraie | sous_hypotheses([hyp(Nature, Contenu), …])
          les trois autres : les substitutions minimales de chaque classe, triées
        Options : [langue_requete(LQ)] (obligatoire) ; memo(oui|non)

    Le graphe est chargé dans un module temporaire, propre à l'appel : deux documents ne se mêlent jamais.

    LA DÉSIGNATION RELATIONNELLE (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 6 et 7). La requête peut porter
    relationnelle(P, R, X, Atomes) (requetes.pl). Elle est évaluée comme la conjonction et(Atomes), chaque atome sous la forme
    interne dr(R, Atome) (interne/2), qui ne sort jamais du module : preuves, partiel, contradictions et vues rendent l'atome
    de la requête. Sous dr(R, _), l'appui POSITIF est restreint (« La désignation relationnelle : les appuis ») ; l'appui
    négatif est celui de l'atome, par les règles existantes (les restrictions ne nient ni ne réfutent jamais, N1). Toute
    preuve qui passe par la branche porte hyp(designation, designation_relationnelle_supposee(Oe, Tete, Ox, Ks)) : elle
    n'est jamais certifiée (D-R2). Le nom de la notation nié sur la tête suit les règles d'un nom nié (§ 14, D-1) : certain,
    la branche est exclue ; possible, la preuve porte en plus negation_autre_designation (premisse_relationnelle/6).

    LES MUTUALISATIONS (rapport de performance, §§ 6, 8, 9 : calculs identiques partagés, JAMAIS d'élagage) :
      - un mémo des appuis par document (appui_/7 : mêmes solutions, même ordre ; le budget compte chaque solution rendue
        comme sans mémo, donc ses dates d'épuisement ne changent pas) : dans le module du document, détruit avec lui ;
      - des tables de K partagées d'un document à l'autre (session), indexées par K : fondements, pas, chemins canoniques de
        Dijkstra, accessibilités (par relation et classe de certitude), sens et nœuds par langue, liens positifs, classes de
        négation. Une table n'est écrite qu'une fois COMPLÈTE (un résultat entier, ou un marqueur posé après tous ses
        faits) : une interruption (time_limit_exceeded, temps_depasse, budget_epuise) n'en laisse jamais d'incomplète
        (NOYAU 0.4, § 3.4 (b)). Elles sont invalidées quand K change (sa version, la génération de ses prédicats) ;
        oublier_tables/0 les vide.
      Question du rapport (§ 10, point 4) « pos(auteur) est-il inclus dans pos(tout) ? » : comme ensembles de
      (substitution, sélection), oui (tout appui de l'auteur est un appui, et une contrainte v/h est dans v/h/p/b) ; mais le
      dériver de pos(tout) changerait ce que le budget compte (NOYAU § 4.5 : « il compte les appuis examinés »), donc la
      date d'un statut incomplet : le contrat ne l'autorise pas, ce n'est pas implémenté.
*/
:- module(satisfaction, [ satisfaire/5, satisfaire_lot/5, solutions_classees/5, version_noyau/1,
                          budget/1, empreinte/2, oublier_tables/0, noeuds_de_type/5,
                          ouvrir_session/1, signature_de_k/2, preuves_interrompues/1,
                          justifications_des_refutations/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(solution_sequences)).
:- use_module(library(time)).
:- use_module(library(assoc)).
:- use_module(library(heaps)).
:- use_module(requetes).
:- use_module(assertions, [valider/2]).
:- use_module(preference, [politique/3]).
:- use_module(ressources_designation, []).
:- use_module(library(aggregate)).
:- use_module(library(modules)).

version_noyau('noyau 0.4').
budget(300000).                  % appuis examinés par requête

% NOYAU 0.4, Q3 : les preuves conditionnelles complètes trouvées avant une interruption, par requête (voir preuves_interrompues/1)
:- dynamic interrompue_/2.       % interrompue_(IdRequete, Preuves)
preuves_interrompues(Liste) :- findall(Id-Ps, interrompue_(Id, Ps), Liste).

% Q-A3 (a) : les justifications documentaires des réfutations, par requête et par substitution (voir justifications_des_refutations/1)
:- dynamic refutee_/3.           % refutee_(IdRequete, Substitution, [justif(LT, Justification)])
justifications_des_refutations(Liste) :-
    findall(Id, refutee_(Id, _, _), Ids0), sort(Ids0, Ids),
    findall(Id-Ss, ( member(Id, Ids), findall(S-Js, refutee_(Id, S, Js), Ss) ), Liste).

satisfaire(K, G, Q, Opts, R) :-
    retractall(interrompue_(_, _)), retractall(refutee_(_, _, _)),
    ( nonvar(Q), Q = requete(Id, F) -> true ; throw(error(requete_mal_formee(inconnu, [pas_une_requete(Q)]), _)) ),
    options_valides(Opts),
    avec_session(K, Opts, satisfaire_(K, G, Id, F, Opts, R)).

satisfaire_(K, G, Id, F, Opts, R) :-
    (   memberchk(temps(T), Opts)                 % la limite de temps couvre aussi la validation (D44)
    ->  catch(call_with_time_limit(T, ( controler(G, requete(Id, F)),
                                        in_temporary_module(M, charger(M, G), resoudre(K, M, Id, F, Opts, R)) )),
              time_limit_exceeded, R = resultat(incomplet, [temps_depasse], incomplet))
    ;   controler(G, requete(Id, F)),
        in_temporary_module(M, charger(M, G), resoudre(K, M, Id, F, Opts, R))
    ).

% les options : une liste close de langue_requete(L) (une, obligatoire), budget(N), N entier >= 1 ou inf, temps(S), S nombre
% > 0, echeance(T), T nombre, memo(oui|non) et preference(Nom) (au plus une ; Nom enregistré dans preference:politique/3) ;
% sinon une erreur
options_valides(Opts) :-
    (   is_list(Opts), ground(Opts), forall(member(O, Opts), option_valide(O)),
        aggregate_all(count, member(langue_requete(_), Opts), 1),
        aggregate_all(count, member(preference(_), Opts), NPref), NPref =< 1
    ->  true
    ;   throw(error(options_invalides(Opts), _))
    ).
option_valide(langue_requete(L)) :- atom(L).
option_valide(budget(N)) :- ( N == inf -> true ; integer(N), N >= 1 ).
option_valide(temps(S)) :- number(S), S > 0.
option_valide(echeance(T)) :- number(T).
option_valide(memo(X)) :- memberchk(X, [oui, non]).
option_valide(preference(Nom)) :- atom(Nom), politique(Nom, _, _), !.

% Options : [langue_requete(L), budget(N), echeance(T), memo(_)] : le budget de chaque requête ; l'échéance (absolue)
% commune à toutes les requêtes du lot. temps(S), accepté comme avant, n'est pas honoré ici : une limite relative serait
% recalculée à chaque requête.
satisfaire_lot(K, G, Qs, Opts, Rs) :-
    retractall(interrompue_(_, _)), retractall(refutee_(_, _, _)),
    ( is_list(Qs) -> true ; throw(error(requetes_pas_une_liste(Qs), _)) ),
    options_valides(Opts),
    avec_session(K, Opts, satisfaire_lot_(K, G, Qs, Opts, Rs)).
satisfaire_lot_(K, G, Qs, Opts, Rs) :-
    controler(G, requete(r, genre(x))),
    in_temporary_module(M, charger(M, G), resoudre_toutes(K, M, Qs, Opts, Rs)).
resoudre_toutes(K, M, Qs, Opts, Rs) :- maplist(resoudre_une(K, M, Opts), Qs, Rs).
resoudre_une(K, M, Opts, Q, Id-R) :-
    (   nonvar(Q), Q = requete(Id, F)
    ->  requetes:bien_formee(requete(Id, F), Es),
        ( Es \== [] -> R = mal_formee(Es) ; resoudre(K, M, Id, F, Opts, R) )
    ;   Id = inconnu, R = mal_formee([pas_une_requete(Q)])
    ).

solutions_classees(K, G, requete(Id, F), Opts, Vue) :-
    options_valides(Opts),
    avec_session(K, Opts, solutions_classees_(K, G, Id, F, Opts, Vue)).
solutions_classees_(K, G, Id, F, Opts, Vue) :-
    controler(G, requete(Id, F)),
    interne(F, Fi),
    in_temporary_module(M, charger(M, G), ( poser_langues(M, Opts), poser_preference(M, Opts), vue(K, M, Fi, [budget(inf)], Vue0) )),
    vue_externe(Vue0, Vue).

controler(G, requete(Id, F)) :-
    requetes:bien_formee(requete(Id, F), Es),
    ( Es \== [] -> throw(error(requete_mal_formee(Id, Es), _)) ; true ),
    assertions:valider(G, Eg),
    ( Eg \== [] -> throw(error(graphe_invalide(Eg), _)) ; true ).

% l'empreinte d'un graphe : celle de ses assertions triées
empreinte(G, H) :- msort(G, Gs), variant_sha1(Gs, H).

% --- Le graphe -------------------------------------------------------------------------------------------------------

predicats([entite/3, nom/4, propriete/4, evenement/3, role/3, relation/5, coref/2, distinct/2, nombre/2, polarite/2,
           modalite/2, portee/2, enonciateur/2, alternative/2, passage/3, doc/2, classe/2, empreinte/1, cert/1, compteur/1,
           limite/1, echeance/1, langues/2, memo_trie/1, preference/1,
           % la désignation relationnelle : les traits de la tête et du relatum (interpretation.pl)
           nombre_grammatical/2, determination/2, quantification/2, modifieur_non_subsectif/1, coordonne/1, nom_sans_titre/2,
           nom_incomplet/1, tete_personne/1]).

charger(M, G) :-
    predicats(Ps), forall(member(P, Ps), dynamic(M:P)),
    forall(( member(F, G), functor(F, N, A), memberchk(N/A, Ps) ), assertz(M:F)),
    forall(M:entite(E, _, _), ( representant(M, E, R), assertz(M:classe(E, R)) )),
    empreinte(G, H), assertz(M:empreinte(H)),
    trie_new(T), assertz(M:memo_trie(T)).

% les langues du document : celle du texte (doc/2) et celle de la requête (l'option obligatoire)
poser_langues(M, Opts) :-
    M:doc(LT, _), memberchk(langue_requete(LQ), Opts),
    retractall(M:langues(_, _)), assertz(M:langues(LT, LQ)).

% la politique de préférence de la requête (option preference(Nom), sinon historique) : fixée pour toute la requête, donc la même
% pour la certification (certifiable/5) et pour la preuve (preuve/6), qui doivent faire le même choix (docs/POLITIQUE_PREFERENCE.md, § 4.2)
poser_preference(M, Opts) :-
    (   memberchk(preference(Nom), Opts) -> true ; Nom = historique ),
    retractall(M:preference(_)), assertz(M:preference(Nom)).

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

% =================================================================================================================
% K : les lectures et leurs tables (NOYAU 0.4, §§ 1 et 3.1). Un fait est sens(L,Cat,Mot,N), sous(A,B), inclus(A,B),
% exhaustif(sens(L,Cat,Mot)) ; le fondement de chacun est celui de K:fondement/2, exactement un (sinon une erreur :
% jamais un repli). Une table est une mémoire de session (par K) ; chaque entrée n'est écrite qu'entière.
% =================================================================================================================

:- dynamic t_sig/2, t_fond/3, t_pas/3, t_dij/3, t_dij_ok/3, t_reach/3, t_reach_liste/3, t_reach_ok/3, t_sens/3, t_noeuds/3,
           t_exh/3, t_liens/3, t_classe/3, t_noms/3.

% oublier_tables : vide toutes les tables de session (tous les K)
oublier_tables :-
    forall(member(T, [t_sig(_, _), t_fond(_, _, _), t_pas(_, _, _), t_dij(_, _, _), t_dij_ok(_, _, _), t_reach(_, _, _),
                      t_reach_liste(_, _, _), t_reach_ok(_, _, _), t_sens(_, _, _), t_noeuds(_, _, _), t_exh(_, _, _),
                      t_liens(_, _, _), t_classe(_, _, _), t_noms(_, _, _)]),
           retractall(T)).

% une table n'a de sens que pour l'état de K où elle a été calculée : sa version et la génération de ses prédicats
avec_session(K, Opts, Goal) :-
    verifier_session(K),
    (   memberchk(memo(non), Opts)
    ->  ( nb_current(noyau_memo, V0) -> true ; V0 = oui ),
        setup_call_cleanup(nb_setval(noyau_memo, non), Goal, nb_setval(noyau_memo, V0))
    ;   call(Goal)
    ).
cache_actif :- \+ nb_current(noyau_memo, non).
% une table ne se lit ni ne s'écrit que pour une clé close : le hachage d'une clé non close reste libre, et l'entrée écrite
% s'unifierait ensuite avec toute clé (une catégorie libre servirait pour toutes les catégories). Sinon : le calcul seul.
table_cle(Cle) :- cache_actif, ground(Cle).

% pour les autres modules du noyau (codage.pl) : la session de K (ses tables, invalidées si K a changé) et sa signature
ouvrir_session(K) :- verifier_session(K).
signature_de_k(K, Sig) :- signature_k(K, Sig).

verifier_session(K) :-
    signature_k(K, Sig),
    (   t_sig(K, Sig0), Sig0 == Sig -> true
    ;   purger_k(K), retractall(t_sig(K, _)),
        controler_inv_k5(K),                               % une fois par signature de K ; une violation n'enregistre pas la signature : l'erreur se répète
        controler_inv_x1(K),                               % idem (INV-X1 des désignations)
        assertz(t_sig(K, Sig))
    ).

% INV-K5 (§ 6, arbitrage F) : aucun alias certain entre deux individus certainement distincts, précondition de K. Un K qui la viole n'est pas utilisé :
% error(k_invalide(inv_k5(I1, I2)), _), jamais un repli. Un fait distincts/3 certain dont les deux extrémités sont reliées par des alias certains
% Le témoin est la première paire (I1, I2) dans l'ordre standard des termes (§ 6), non la première dans l'ordre des clauses de K.
controler_inv_k5(K) :-
    findall(I1-I2, ( k_defini(K, distincts/3), K:distincts(I1, I2, S), fait_certain(K, [], distincts(I1, I2, S)), alias_mem(K, cert, [], I1, I2) ), Vs0),
    sort(Vs0, Vs),
    (   Vs = [A-B|_] -> throw(error(k_invalide(inv_k5(A, B)), _))
    ;   true
    ).
% INV-X1 des désignations (§ 6), précondition de K : un exhaustif(designe(L, Cle)) visible de fondement attestee dont un designe(L, Cle, I) visible n'est pas
% de fondement attestee rend K invalide : error(k_invalide(inv_x1(L, Cle, I)), _), jamais un repli. Le fondement est celui que K:fondement/2 donne (fondement_de/3,
% sans fait tenu pour certain : un postulat n'est pas attestee). Le témoin est le premier (L, Cle, I) dans l'ordre standard des termes.
controler_inv_x1(K) :-
    findall(t(L, Cle, I), inv_x1_viole(K, L, Cle, I), Vs0),
    sort(Vs0, Vs),
    (   Vs = [t(L1, Cle1, I1)|_] -> throw(error(k_invalide(inv_x1(L1, Cle1, I1)), _))
    ;   true
    ).
inv_x1_viole(K, L, Cle, I) :-
    k_defini(K, exhaustif/1), k_defini(K, designe/3),
    K:exhaustif(designe(L, Cle)), ground(L-Cle),                  % un schéma non clos (celui de K+, inclusion.pl : toute clé, attesté par construction) ne s'énumère pas
    fondement_de(K, exhaustif(designe(L, Cle)), attestee(_)),
    K:designe(L, Cle, I), fondement_de(K, designe(L, Cle, I), F), F \= attestee(_).
% La signature de K : sa version (lue d'abord : un K paresseux se charge à cet appel), la génération de chaque prédicat de
% l'interface, et l'ensemble de ses prédicats définis dans le module (nombre et génération la plus récente : toute
% assertion, toute rétractation, tout rechargement d'un prédicat de K, interface ou auxiliaire, la change ; un prédicat
% effacé ou ajouté aussi).
signature_k(K, sig(V, Gs, Tous)) :-
    K:version(V),
    findall(N/A-G, ( member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, retenu/3, lexique_partiel/1, cle_de_nom/2,
                                  alias/2, designe/3, distincts/3]),
                     functor(H, N, A),
                     ( predicate_property(K:H, last_modified_generation(G0)) -> G = G0 ; G = absent ) ), Gs),
    findall(G, ( current_predicate(_, K:H), \+ predicate_property(K:H, imported_from(_)),
                 predicate_property(K:H, last_modified_generation(G)) ), Gens),
    length(Gens, Nb), max_list([0|Gens], Max),
    Tous = predicats(Nb, Max).
% les clés des tables sont K-Fait, K-Rel-A, K-L-Cat-W, K-LT-LQ-Cat-W-T, … : des « - » emboîtés à gauche, K le plus à gauche
purger_k(K) :-
    forall(member(Tab, [t_fond, t_pas, t_dij, t_dij_ok, t_reach, t_reach_liste, t_reach_ok, t_sens, t_noeuds, t_exh,
                        t_liens, t_classe, t_noms]),
           (   Fait =.. [Tab, _, Cle, _],
               findall(Fait, ( call(Fait), cle_de_k(K, Cle) ), Fs),
               forall(member(F, Fs), retract(F)) )).
cle_de_k(K, Cle) :- ( nonvar(Cle), Cle = G-_ -> cle_de_k(K, G) ; Cle == K ).

% cache(+Table, +Cle, -Val, :Calcul) : la valeur de la table pour la clé (close), ou le calcul (déterministe), écrit entier
cache(Tab, Cle, Val, Calcul) :-
    (   table_cle(Cle)
    ->  term_hash(Cle, H), Lu =.. [Tab, H, Cle, V0],
        (   call(Lu) -> Val = V0
        ;   once(Calcul), Ecrit =.. [Tab, H, Cle, Val], assertz(Ecrit)
        )
    ;   once(Calcul)
    ).

% --- les fondements ---------------------------------------------------------------------------------------------------

fondement_de(K, Fait, F) :-
    cache(t_fond, K-Fait, F, fondement_calcul(K, Fait, F)).
fondement_calcul(K, Fait, F) :-
    findall(F1, K:fondement(Fait, F1), Fs),
    (   Fs = [F0] -> F = F0
    ;   Fs == [] -> throw(error(fondement_absent(Fait), _))
    ;   throw(error(fondement_multiple(Fait), _))
    ).
certain_fondement(attestee(_)).
certain_fondement(postulat(_, _)).
% un fait certain : son fondement l'est, ou il est tenu pour certain (P, la liste des faits promus de INC-4)
fait_certain(K, P, Fait) :- ( memberchk(Fait, P) -> true ; fondement_de(K, Fait, F), certain_fondement(F) ).
% l'hypothèse de connaissance d'un fait non certain
hyp_connaissance(K, Fait, hyp(Nat, connaissance(Fait, Prov, Cond))) :-
    fondement_de(K, Fait, F),
    (   F = hypothese(Nat, Prov, Cond) -> true
    ;   certain_fondement(F) -> fail
    ;   throw(error(fondement_inconnu(Fait, F), _))
    ).
hyps_faits(K, Faits, Hs) :- findall(H, ( member(F, Faits), hyp_connaissance(K, F, H) ), Hs0), sort(Hs0, Hs).
% la nature d'une négation connue par des faits : contestée si l'un d'eux l'est
nature_faits(K, Faits, Nat) :-
    (   member(F, Faits), fondement_de(K, F, hypothese(connaissance_contestee, _, _)) -> Nat = connaissance_contestee
    ;   Nat = connaissance_non_attestee
    ).

% --- les sens et les nœuds (§ 3.1) ---------------------------------------------------------------------------------------

% Sens(L, Cat, W) : les sens de K, sinon {mot(L, W)} (D20, dans la langue) ; SK : k | repli | retenu.
% retenu : le repli d'un mot que K dit RETENU (K:retenu(L, Cat, W) : des sens existent dans les ressources mais ne sont pas
% visibles dans ce mode ; NOYAU 0.4, correction 9). Le repli est encore {mot(L, W)}, mais il n'est PAS exhaustif : R1 y
% ajoute sens_inventorie(O, W), et une négation qui le touche n'est jamais certaine (au mieux negation_autre_sens). Un K sans
% retenu/3 se lit comme si retenu/3 était vide. Correction 13 : sous K:lexique_partiel(L), le repli de tout mot de la langue L
% sans sens/4 est lui aussi de nature retenu ; un K sans lexique_partiel/1 se lit comme si lexique_partiel/1 était vide.
sens_mot(K, L, Cat, W, Ss, SK) :-
    cache(t_sens, K-L-Cat-W, Ss-SK, sens_calcul(K, L, Cat, W, Ss, SK)).
sens_calcul(K, L, Cat, W, Ss, SK) :-
    findall(N, K:sens(L, Cat, W, N), Ns0), sort(Ns0, Ns),
    (   Ns \== [] -> Ss = Ns, SK = k
    ;   Ss = [mot(L, W)], ( mot_retenu(K, L, Cat, W) -> SK = retenu ; SK = repli )
    ).
mot_retenu(K, L, Cat, W) :-
    (   predicate_property(K:retenu(_, _, _), defined), once(K:retenu(L, Cat, W)) -> true
    ;   lexique_partiel_k(K, L)
    ).
% K:lexique_partiel(L) (NOYAU 0.4, correction 13) : dans la langue L, un mot sans sens/4 peut avoir des sens hors du périmètre
% de K. Son repli est alors traité comme celui d'un mot retenu sans sens visible (même chemin : SK = retenu). Un K qui ne la
% définit pas vaut lexique_partiel vide.
lexique_partiel_k(K, L) :-
    predicate_property(K:lexique_partiel(_), defined),
    once(K:lexique_partiel(L)).

% Noeuds(L, Cat, T) : {T} si K:concept(T), sinon Sens(L, Cat, T) ; NK : noeud | k | repli. Le nœud d'une lecture
% (au_sens) est noeud(S) : S lui-même, sans interroger K.
noeuds_type(_, _, _, noeud(S), [S], noeud) :- !.
noeuds_type(K, L, Cat, T, Ns, NK) :-
    cache(t_noeuds, K-L-Cat-T, Ns-NK, noeuds_calcul(K, L, Cat, T, Ns, NK)).
noeuds_calcul(K, L, Cat, T, Ns, NK) :-
    (   K:concept(T) -> Ns = [T], NK = noeud
    ;   sens_calcul(K, L, Cat, T, Ns, NK)
    ).
% pour les autres modules du noyau (inclusion.pl) : les nœuds d'un type
noeuds_de_type(K, L, Cat, T, Ns) :- noeuds_type(K, L, Cat, T, Ns, _).

% l'exhaustivité d'un inventaire : certain | hyp(Nature, Provenance, Conditions) | absent
exh_etat(K, L, Cat, W, Etat) :-
    cache(t_exh, K-L-Cat-W, Etat, exh_calcul(K, L, Cat, W, Etat)).
exh_calcul(K, L, Cat, W, Etat) :-
    Fait = exhaustif(sens(L, Cat, W)),
    (   K:exhaustif(sens(L, Cat, W))
    ->  fondement_de(K, Fait, F),
        (   certain_fondement(F) -> Etat = certain
        ;   F = hypothese(Nat, Prov, Cond) -> Etat = hyp(Nat, Prov, Cond)
        ;   throw(error(fondement_inconnu(Fait, F), _))
        )
    ;   Etat = absent
    ).
exh_certain(K, P, L, Cat, W) :-
    (   memberchk(exhaustif(sens(L, Cat, W)), P) -> true ; exh_etat(K, L, Cat, W, certain) ).

% un inventaire certainement complet, ou un repli (un mot sans sens : son seul sens est lui-même) ; jamais le repli d'un mot
% retenu (correction 9 : on sait que des sens ont été retirés)
inventaire_clos(_, _, _, _, _, noeud) :- !.
inventaire_clos(_, _, _, _, _, repli) :- !.
inventaire_clos(_, _, _, _, _, retenu) :- !, fail.
inventaire_clos(K, P, L, Cat, W, k) :- exh_certain(K, P, L, Cat, W).

% les faits sens des nœuds d'un côté (quand ce sont des faits de K) : ceux de la liste donnée
faits_sens(k, L, Cat, W, Ns, Fs) :- !, findall(sens(L, Cat, W, N), member(N, Ns), Fs).
faits_sens(_, _, _, _, _, []).

% --- les pas (§ 1.1 : un pas (A,B) se nomme inclus(A,B) si K:inclus(A,B), sinon sous(A,B)) ---------------------------------

% pas_de(K, Rel, A, Pas) : Pas = [p(B, Fait, c|nc)], c si le fait est certain (sans promotion)
pas_de(K, Rel, A, Pas) :-
    cache(t_pas, K-Rel-A, Pas, pas_calcul(K, Rel, A, Pas)).
pas_calcul(K, Rel, A, Pas) :-
    (   A = mot(_, _) -> Pas = []                       % un nœud de repli n'est connu d'aucun pas
    ;   findall(B, pas_k(K, Rel, A, B), Bs0), sort(Bs0, Bs),
        findall(p(B, F, C), ( member(B, Bs), nom_pas(K, Rel, A, B, F),
                              ( fait_certain(K, [], F) -> C = c ; C = nc ) ), Pas)
    ).
pas_k(K, sous, A, B) :- K:sous(A, B).
pas_k(K, inclus, A, B) :- K:inclus(A, B).
nom_pas(K, sous, A, B, F) :- !, ( K:inclus(A, B) -> F = inclus(A, B) ; F = sous(A, B) ).
nom_pas(_, inclus, A, B, inclus(A, B)).

% --- les chemins canoniques (§ 3.1) : Dijkstra, étiquette (nombre de faits non certains, longueur, liste des nœuds) ---------

% chemin_canon(+K, +S0, +SK, +LT, +W, +Ns, +NK, +LQ, +Cat, +T, -Chemin) : le chemin canonique de S0 vers un nœud de Ns. Les
% faits d'un chemin forment un ensemble (NOYAU 0.4, correction 9 point 12) : le fait sens(LT,Cat,W,S0) coûte la même chose
% pour tous les chemins de S0 (il est écarté de l'étiquette) ; le fait sens(LQ,Cat,T,Sn), quand Ns vient de K, s'y ajoute,
% sauf s'il est ce même fait (SK = NK = k, LT = LQ, W = T, Sn = S0 : le chemin est [S0]), déjà compté une fois. Échoue s'il
% n'y a pas de chemin.
chemin_canon(K, S0, SK, LT, W, Ns, NK, LQ, Cat, T, Ch) :-
    etiquettes_vers(K, S0, Ns, Cands),
    findall(c(C1, Len, P),
            ( member(N-c(C, Len, P), Cands), cout_fin(K, S0, SK, LT, W, NK, LQ, Cat, T, N, E), C1 is C + E ), Cs),
    Cs \== [], msort(Cs, [c(_, _, Ch)|_]).
cout_fin(_, S0, k, LT, W, k, LQ, _, T, S0, E) :- LT == LQ, W == T, !, E = 0.      % le même fait que sens(LT,Cat,W,S0)
cout_fin(K, _, _, _, _, k, LQ, Cat, T, N, E) :- !, ( fait_certain(K, [], sens(LQ, Cat, T, N)) -> E = 0 ; E = 1 ).
cout_fin(_, _, _, _, _, _, _, _, _, _, 0).

etiquettes_vers(K, S0, Ns, Cands) :-
    (   table_cle(K-S0-Ns)
    ->  ensure_dij(K, S0),
        findall(N-L, ( member(N, Ns), term_hash(K-S0-N, H), t_dij(H, K-S0-N, L) ), Cands)
    ;   dij_calcul(K, S0, Pairs),
        findall(N-L, ( member(N, Ns), memberchk(N-L, Pairs) ), Cands)
    ).
% la fermeture de S0 n'est écrite qu'entière : ses faits d'abord, le marqueur ensuite
ensure_dij(K, S0) :-
    term_hash(K-S0, H),
    (   t_dij_ok(H, K-S0, _) -> true
    ;   dij_calcul(K, S0, Pairs),
        ecrire_entiere(( forall(member(N-L, Pairs), ( term_hash(K-S0-N, Hn), assertz(t_dij(Hn, K-S0-N, L)) )),
                         assertz(t_dij_ok(H, K-S0, fini)) ))
    ).
% une écriture de table qui n'est jamais interrompue en son milieu : le but de setup de setup_call_cleanup/3 n'est pas
% interruptible (un signal de call_with_time_limit/2 y est différé) ; la table est écrite entière, ou pas du tout
ecrire_entiere(But) :- setup_call_cleanup(once(But), true, true).
dij_calcul(K, S0, Pairs) :- dij_calcul(K, sous, S0, Pairs).
% Rel : sous (les chemins de sens, § 3.1) | alias (les chaînes de désignation entre identifiants d'individus, § 6)
dij_calcul(K, Rel, S0, Pairs) :-
    singleton_heap(H0, c(0, 0, [S0]), S0),
    dij_boucle(K, Rel, H0, t, Vus), assoc_to_list(Vus, Pairs).
dij_boucle(K, Rel, H0, Vus0, Vus) :-
    (   get_from_heap(H0, c(C, Len, P), N, H1)
    ->  (   get_assoc(N, Vus0, _) -> dij_boucle(K, Rel, H1, Vus0, Vus)
        ;   put_assoc(N, Vus0, c(C, Len, P), Vus1),
            pas_dij(K, Rel, N, Pas),
            foldl(dij_pousser(Vus1, C, Len, P), Pas, H1, H2),
            dij_boucle(K, Rel, H2, Vus1, Vus)
        )
    ;   Vus = Vus0
    ).
pas_dij(K, sous, N, Pas) :- pas_de(K, sous, N, Pas).
pas_dij(K, alias, N, Pas) :- alias_pas(K, N, Pas).
dij_pousser(Vus, C, Len, P, p(B, _, Ct), H0, H) :-
    (   get_assoc(B, Vus, _) -> H = H0
    ;   ( Ct == c -> C1 = C ; C1 is C + 1 ), Len1 is Len + 1, append(P, [B], P1), add_to_heap(H0, c(C1, Len1, P1), B, H)
    ).

% --- l'accessibilité par `inclus` (§ 3.3) : Mode cert (pas certains, ou promus) | tout (pas quelconques) -------------------

% reach_mem(+K, +Mode, +P, +N, +S) : S est atteint depuis N (réflexivement)
reach_mem(K, Mode, P, N, S) :-
    (   N == S -> true
    ;   P == [], table_cle(K-Mode-N-S)
    ->  ensure_reach(K, Mode, N), term_hash(K-Mode-N-S, H), t_reach(H, K-Mode-N-S, _)
    ;   reach_calcul(K, Mode, P, N, Xs), memberchk(S, Xs)
    ).
% reach_liste(+K, +Mode, +P, +N, -Xs) : les nœuds atteints depuis N (N compris), triés
reach_liste(K, Mode, P, N, Xs) :-
    (   P == [], table_cle(K-Mode-N)
    ->  ensure_reach(K, Mode, N), term_hash(K-Mode-N, H), t_reach_liste(H, K-Mode-N, Xs)
    ;   reach_calcul(K, Mode, P, N, Xs)
    ).
ensure_reach(K, Mode, N) :-
    term_hash(K-Mode-N, H),
    (   t_reach_ok(H, K-Mode-N, _) -> true
    ;   reach_calcul(K, Mode, [], N, Xs),
        ecrire_entiere(( forall(member(X, Xs), ( term_hash(K-Mode-N-X, Hx), assertz(t_reach(Hx, K-Mode-N-X, v)) )),
                         assertz(t_reach_liste(H, K-Mode-N, Xs)),
                         assertz(t_reach_ok(H, K-Mode-N, fini)) ))
    ).
reach_calcul(K, Mode, P, N, Xs) :- reach_fermer(K, Mode, P, [N], [N], Vus), sort(Vus, Xs).
reach_fermer(_, _, _, [], Vus, Vus).
reach_fermer(K, Mode, P, [X|File], Vus0, Vus) :-
    pas_de(K, inclus, X, Pas),
    findall(B, ( member(p(B, F, C), Pas), pas_admis(Mode, P, F, C), \+ memberchk(B, Vus0) ), Bs0), sort(Bs0, Bs),
    append(Vus0, Bs, Vus1), append(File, Bs, File1),
    reach_fermer(K, Mode, P, File1, Vus1, Vus).
pas_admis(tout, _, _, _).
% un pas non certain n'est admis que si un des deux faits d'alias qui le portent est promu par P (§ 6 : le pas (A, B) se nomme alias(A, B) ou alias(B, A) ;
% sous P, l'un ou l'autre, comme la référence et le vérificateur) ; C == c : un des deux est certain
pas_admis(cert, P, F, C) :-
    (   C == c -> true
    ;   memberchk(F, P) -> true
    ;   F = alias(A, B), memberchk(alias(B, A), P)
    ).

% =================================================================================================================
% Les individus et les noms propres (NOYAU 0.4, § 6, tranche 2). nom(X, Ks) est un atome d'IDENTITÉ : « X est un individu
% que désignent ces clés ». K:cle_de_nom(Nom, C) ne sert qu'à trouver des candidats ; K:designe(L, Cle, I) (dans L, Cle est
% un nom de l'individu I), K:alias(I1, I2) (deux identifiants d'un même individu ; clos par le noyau : réflexif, symétrique,
% transitif, D33), K:distincts(I1, I2, Source), K:exhaustif(designe(L, Cle)) : chacun avec son fondement (K:fondement/2).
% Un K qui ne définit pas designe/3 (ou distincts/3) se lit comme si elle était vide : aucun individu. Une égalité de clés
% n'est jamais une preuve d'identité (P6), et le monde reste ouvert (P7) : designation_supposee est présente sauf si
% exhaustif(designe(LT, C)) est certain.
% =================================================================================================================

k_defini(K, N/A) :- functor(H, N, A), predicate_property(K:H, defined).
designe_k(K, L, C, I) :- k_defini(K, designe/3), K:designe(L, C, I).
distincts_k(K, I, J, S) :- k_defini(K, distincts/3), K:distincts(I, J, S).

% Dom(L, C) = {I : designe(L, C, I)} ; Cibles(L, Ks) = {J : designe(L, Kq, J), Kq dans Ks}
dom_designe(K, L, C, Dom) :- cache(t_noms, K-dom-L-C, Dom, dom_calcul(K, L, C, Dom)).
dom_calcul(K, L, C, Dom) :- findall(I, designe_k(K, L, C, I), Is), sort(Is, Dom).
cibles_designe(K, L, Ks, Cibles) :-
    findall(J, ( member(Kq, Ks), dom_designe(K, L, Kq, Ds), member(J, Ds) ), Js), sort(Js, Cibles).

% l'exhaustivité d'une désignation : certain | hyp(Nature, Provenance, Conditions) | absent
exh_des_etat(K, L, C, Etat) :- cache(t_noms, K-exh-L-C, Etat, exh_des_calcul(K, L, C, Etat)).
exh_des_calcul(K, L, C, Etat) :-
    Fait = exhaustif(designe(L, C)),
    (   K:exhaustif(designe(L, C))
    ->  fondement_de(K, Fait, F),
        (   certain_fondement(F) -> Etat = certain
        ;   F = hypothese(Nat, Prov, Cond) -> Etat = hyp(Nat, Prov, Cond)
        ;   throw(error(fondement_inconnu(Fait, F), _))
        )
    ;   Etat = absent
    ).
exh_des_certain(K, P, L, C) :-
    (   memberchk(exhaustif(designe(L, C)), P) -> true ; exh_des_etat(K, L, C, certain) ).
% la désignation de C dans L est certainement exhaustive et non vide (Dom : ses individus)
ferme_non_vide(K, P, L, C, Dom) :- exh_des_certain(K, P, L, C), dom_designe(K, L, C, Dom), Dom \== [].

% --- les pas alias, dans les deux sens (D33) : un pas (A, B) se nomme alias(A, B) si K:alias(A, B), sinon alias(B, A) ---------

% alias_pas(K, A, Pas) : Pas = [p(B, Fait, c|nc)], c si le fait est certain (sans promotion)
alias_pas(K, A, Pas) :- cache(t_pas, K-alias-A, Pas, alias_pas_calcul(K, A, Pas)).
alias_pas_calcul(K, A, Pas) :-
    findall(B, ( ( K:alias(A, B) ; K:alias(B, A) ), B \== A ), Bs0), sort(Bs0, Bs),
    findall(p(B, F, C), ( member(B, Bs), nom_pas_alias(K, A, B, F), ( fait_certain(K, [], F) -> C = c ; C = nc ) ), Pas).
nom_pas_alias(K, A, B, F) :-
    findall(F0, ( member(F0, [alias(A, B), alias(B, A)]), call(K:F0) ), Fs),
    (   member(F, Fs), fait_certain(K, [], F) -> true ; Fs = [F|_] ).

% alias_mem(K, Mode, P, A, B) : B est atteint depuis A par des pas alias (réflexivement) ; Mode : cert (pas certains, ou promus par P) | tout
alias_mem(K, Mode, P, A, B) :-
    (   A == B -> true ; alias_liste(K, Mode, P, A, Xs), memberchk(B, Xs) ).
alias_liste(K, Mode, P, A, Xs) :- alias_fermer(K, Mode, P, [A], [A], Vus), sort(Vus, Xs).
alias_fermer(_, _, _, [], Vus, Vus).
alias_fermer(K, Mode, P, [X|File], Vus0, Vus) :-
    alias_pas(K, X, Pas),
    findall(B, ( member(p(B, F, C), Pas), pas_admis(Mode, P, F, C), \+ memberchk(B, Vus0) ), Bs0), sort(Bs0, Bs),
    append(Vus0, Bs, Vus1), append(File, Bs, File1),
    alias_fermer(K, Mode, P, File1, Vus1, Vus).
% deux ensembles d'individus ont un individu relié (alias quelconques, ou le même)
lies_par_alias(K, Is, Js) :- member(I, Is), member(J, Js), alias_mem(K, tout, [], I, J), !.
% INC-5 (B5, § 6) : un couple (I, J) de candidats n'est « relié » que s'il est dans une même composante d'alias quelconques ET si les classes d'alias
% certains de I et de J ne sont reliées par aucun distincts certain (certainement_distincts/4). Deux ensembles sont reliés si un de leurs couples l'est.
lies_inc5(K, Is, Js) :-
    member(I, Is), member(J, Js), alias_mem(K, tout, [], I, J), \+ certainement_distincts(K, I, J, _), !.

% --- les chaînes de désignation (§ 6) : de I dans Dom(LT, C) à J dans Cibles(LQ, Ks) ---------------------------------------------
% Chaine : la liste [I, ..., J] des identifiants (sans répétition) ; chaque pas est un alias, dans un sens ou l'autre. Ses faits :
% designe(LT, C, I), designe(LQ, Kq, J) (Kq : la clé de Ks qui désigne J, la certaine si elle existe, sinon la plus petite) et ses pas
% alias, nommés comme ci-dessus. La chaîne canonique de I est la plus petite dans l'ordre (nombre de faits non certains hors
% designe(LT, C, I), longueur, ordre standard de la liste) : Dijkstra, comme les chemins de § 3.1.
cle_fin(K, LQ, Ks, J, Kq) :-
    findall(Kq0, ( member(Kq0, Ks), dom_designe(K, LQ, Kq0, Ds), memberchk(J, Ds) ), Kqs0), sort(Kqs0, Kqs),
    (   member(Kq, Kqs), fait_certain(K, [], designe(LQ, Kq, J)) -> true ; Kqs = [Kq|_] ).
chaine_canon(K, LT, C, LQ, Ks, Cibles, I, Ch) :-
    dij_calcul(K, alias, I, Pairs),
    findall(c(C1, Len, P),
            ( member(J, Cibles), memberchk(J-c(Cn, Len, P), Pairs), cout_fin_nom(K, LT, C, LQ, Ks, I, J, E), C1 is Cn + E ),
            Cs),
    Cs \== [], msort(Cs, [c(_, _, Ch)|_]).
cout_fin_nom(K, LT, C, LQ, Ks, I, J, E) :-
    cle_fin(K, LQ, Ks, J, Kq),
    (   LT == LQ, C == Kq, I == J -> E = 0                    % le même fait que designe(LT, C, I)
    ;   fait_certain(K, [], designe(LQ, Kq, J)) -> E = 0
    ;   E = 1
    ).
faits_chaine_nom(K, LT, C, LQ, Ks, Ch, Fs) :-
    Ch = [I0|_], last(Ch, In), cle_fin(K, LQ, Ks, In, Kq),
    findall(F, ( append(_, [A, B|_], Ch), alias_pas(K, A, Pas), memberchk(p(B, F, _), Pas) ), Fp),
    append([[designe(LT, C, I0), designe(LQ, Kq, In)], Fp], Fs0), sort(Fs0, Fs).

% --- les liens d'un nom vers les clés d'un atome (§ 6) -------------------------------------------------------------------------
% liens_nom(+K, +LT, +LQ, +C, +Ks, -Liens) : Liens = [l(I0, Lien, HypsK, Extra)] ; Lien : designation(C, I0, Chaines) (R1 : Dom non
% vide et une chaîne pour chaque I) | designation_chaine(C, Chaine) (R2 : une par individu qui a une chaîne) | designation_par_cle(C)
% (C dans Ks, et ni Dom(LT, C) ni Dom(LQ, C) certainement exhaustifs non vides) ; HypsK : les hypothèses de connaissance des faits non
% certains des chaînes citées ; Extra : none | supposee (designation_supposee(O, C, Ks) : toujours, sauf R1 sous
% exhaustif(designe(LT, C)) certain)
liens_nom(K, LT, LQ, C, Ks, Liens) :-
    cache(t_noms, K-liens-LT-LQ-C-Ks, Liens, liens_nom_calcul(K, LT, LQ, C, Ks, Liens)).
liens_nom_calcul(K, LT, LQ, C, Ks, Liens) :-
    dom_designe(K, LT, C, Dom), cibles_designe(K, LQ, Ks, Cibles),
    findall(I-Ch, ( member(I, Dom), chaine_canon(K, LT, C, LQ, Ks, Cibles, I, Ch) ), CPs),
    length(Dom, ND), length(CPs, NC),
    (   ND > 0, NC =:= ND
    ->  pairs_values(CPs, Chs),                                              % R1 : chaque individu a une chaîne
        findall(F, ( member(Ch, Chs), faits_chaine_nom(K, LT, C, LQ, Ks, Ch, Fs), member(F, Fs) ), Fs0), sort(Fs0, Fs1),
        hyps_faits(K, Fs1, Hs),
        (   exh_des_certain(K, [], LT, C) -> Extra = none ; Extra = supposee ),
        Dom = [I0|_],                                                          % I0 : le plus petit individu de Dom(LT, C) (§ 6)
        L1 = [l(I0, designation(C, I0, Chs), Hs, Extra)]
    ;   findall(l(I0, designation_chaine(C, Ch), Hs, supposee),              % R2 : la désignation supposée
                ( member(I0-Ch, CPs), faits_chaine_nom(K, LT, C, LQ, Ks, Ch, Fs), hyps_faits(K, Fs, Hs) ), L1)
    ),
    (   par_cle_possible(K, LT, LQ, C, Ks) -> L2 = [l(par_cle, designation_par_cle(C), [], supposee)] ; L2 = [] ),
    append(L1, L2, Liens).
par_cle_possible(K, LT, LQ, C, Ks) :-
    Ks = [C], \+ exh_des_certain(K, [], LT, C), \+ exh_des_certain(K, [], LQ, C).     % C = Kq ; exclu dès qu'une des deux désignations est certainement exhaustive (vide ou non)

% les individus qu'une désignation supposée retient : ceux de Dom(LT, C) qu'une chaîne (alias quelconques) relie à Cibles(LQ, Ks)
individus_retenus(K, LT, LQ, C, Ks, Is) :-
    dom_designe(K, LT, C, Dom), cibles_designe(K, LQ, Ks, Cibles),
    findall(I, ( member(I, Dom), member(J, Cibles), alias_mem(K, tout, [], I, J) ), Is0), sort(Is0, Is).

% --- la négation d'un nom (§ 6) -------------------------------------------------------------------------------------------------
% nom_classe(+K, +P, +LT, +LQ, +C2, +Kq, -Cl) : un nom nié de clé C2 (langue LT) nie la clé Kq (langue LQ) :
%   certain  si Dom(LT, C2) et Dom(LQ, Kq) sont certainement exhaustifs et non vides, leurs faits designe certains, et chaque couple
%            certainement alias (pas certains, ou promus par P)
%   possible si un couple est relié (alias quelconques), ou si C2 = Kq ; échoue sinon
nom_classe(K, P, LT, LQ, C2, Kq, Cl) :-
    (   nom_certain(K, P, LT, LQ, C2, Kq) -> Cl = certain
    ;   nom_possible(K, LT, LQ, C2, Kq) -> Cl = possible
    ).
nom_certain(K, P, LT, LQ, C2, Kq) :-
    ferme_non_vide(K, P, LT, C2, Dom), ferme_non_vide(K, P, LQ, Kq, Cib),
    forall(member(I, Dom), fait_certain(K, P, designe(LT, C2, I))),
    forall(member(J, Cib), fait_certain(K, P, designe(LQ, Kq, J))),
    forall(( member(I, Dom), member(J, Cib) ), alias_mem(K, cert, P, I, J)).
nom_possible(K, LT, LQ, C2, Kq) :-
    (   C2 == Kq -> true
    ;   dom_designe(K, LT, C2, Dom), dom_designe(K, LQ, Kq, Cib), lies_par_alias(K, Dom, Cib)
    ).

% --- les liens positifs d'un mot vers un type (§ 3.2) -------------------------------------------------------------------

% liens_pos(+K, +LT, +LQ, +Cat, +W, +T, -Liens) : Liens = [l(S0, Lien, HypsK, Extra)], un par sens témoin S0 (dans l'ordre
% standard des sens) ; Lien : couverture(W, S0, Chemins) | chemin(W, Chemin) ; HypsK : les hypothèses de connaissance
% (rangées au final, hyp/2) ; Extra : none | inventorie (R1 sans exhaustivité déclarée) | suppose (R2)
liens_pos(K, LT, LQ, Cat, W, T, Liens) :-
    cache(t_liens, K-LT-LQ-Cat-W-T, Liens, liens_pos_calcul(K, LT, LQ, Cat, W, T, Liens)).
liens_pos_calcul(K, LT, LQ, Cat, W, T, Liens) :-
    sens_mot(K, LT, Cat, W, Ss, SK), noeuds_type(K, LQ, Cat, T, Ns, NK),
    findall(S-Ch, ( member(S, Ss), chemin_canon(K, S, SK, LT, W, Ns, NK, LQ, Cat, T, Ch) ), Ps),
    length(Ss, NS), length(Ps, NP),
    (   NP =:= NS
    ->  pairs_values(Ps, Chs),                                         % R1 : chaque sens a un chemin
        findall(F, ( member(Ch, Chs), faits_chemin(K, SK, NK, LT, LQ, Cat, W, T, Ch, Fs), member(F, Fs) ), Fs0), sort(Fs0, Fs1),
        hyps_faits(K, Fs1, Hc),
        exh_hyps(K, SK, LT, Cat, W, Hx, Extra),
        append(Hc, Hx, Hs0), sort(Hs0, Hs),
        findall(l(S0, couverture(W, S0, Chs), Hs, Extra), member(S0, Ss), Liens)
    ;   findall(l(S0, chemin(W, Ch), Hs, suppose),                    % R2 : la lecture supposée
                ( member(S0-Ch, Ps), faits_chemin(K, SK, NK, LT, LQ, Cat, W, T, Ch, Fs),
                  hyps_faits(K, Fs, Hs) ), Liens)
    ).
% les faits d'un chemin [S0, …, Sn] : sens(LT,Cat,W,S0) et sens(LQ,Cat,T,Sn) quand ce sont des faits de K, et ses pas
% (chacun sous son nom : inclus(A,B) si K:inclus(A,B), sinon sous(A,B))
faits_chemin(K, SK, NK, LT, LQ, Cat, W, T, Ch, Fs) :-
    Ch = [S0|_], last(Ch, Sn),
    ( SK == k -> F0 = [sens(LT, Cat, W, S0)] ; F0 = [] ),
    ( NK == k -> F1 = [sens(LQ, Cat, T, Sn)] ; F1 = [] ),
    findall(F, ( append(_, [A, B|_], Ch), pas_de(K, sous, A, Pas), memberchk(p(B, F, _), Pas) ), F2),
    append([F0, F1, F2], Fs0), sort(Fs0, Fs).

exh_hyps(_, retenu, _, _, _, [], inventorie) :- !.         % le repli d'un mot retenu n'est pas exhaustif (correction 9)
exh_hyps(_, SK, _, _, _, [], none) :- SK \== k, !.
exh_hyps(K, k, LT, Cat, W, Hx, Extra) :-
    exh_etat(K, LT, Cat, W, Etat),
    (   Etat == certain -> Hx = [], Extra = none
    ;   Etat = hyp(Nat, Prov, Cond) -> Hx = [hyp(Nat, connaissance(exhaustif(sens(LT, Cat, W)), Prov, Cond))], Extra = none
    ;   Hx = [], Extra = inventorie
    ).

% --- la négation à travers une connaissance incertaine (§ 3.3) ----------------------------------------------------------

% classe_neg(+K, +P, +LT, +LA, +Cat, +T, +W, -Classe) : la négation d'un mot W (langue LT) sur un type T (langue LA)
%   certaine | lecture | connaissance(Faits) | aucune
% P : les faits tenus pour certains (INC-4) ; [] sinon (alors la classe est mise en table)
classe_neg(K, P, LT, LA, Cat, T, W, Classe) :-
    (   P == []
    ->  cache(t_classe, K-LT-LA-Cat-T-W, Classe, classe_neg_(K, [], LT, LA, Cat, T, W, Classe))
    ;   classe_neg_(K, P, LT, LA, Cat, T, W, Classe)
    ).
classe_neg_(K, P, LT, LA, Cat, T, W, Classe) :-
    noeuds_type(K, LA, Cat, T, Ns, NK), sens_mot(K, LT, Cat, W, Ws, WK),
    faits_sens(NK, LA, Cat, T, Ns, Fn), faits_sens(WK, LT, Cat, W, Ws, Fw),
    (   inventaire_clos(K, P, LA, Cat, T, NK), inventaire_clos(K, P, LT, Cat, W, WK),
        forall(member(F, Fn), fait_certain(K, P, F)), forall(member(F, Fw), fait_certain(K, P, F)),
        forall(( member(N, Ns), member(S, Ws) ), reach_mem(K, cert, P, N, S))
    ->  Classe = certaine
    ;   member(N, Ns), member(S, Ws), reach_mem(K, cert, P, N, S),
        sens_certain(K, P, NK, LA, Cat, T, N), sens_certain(K, P, WK, LT, Cat, W, S)
    ->  Classe = lecture
    ;   couples_relies(K, Ns, Ws, Rel), Rel \== []
    ->  faits_connaissance(K, P, NK, LA, Cat, T, WK, LT, W, Rel, Faits), Classe = connaissance(Faits)
    ;   Classe = aucune
    ), !.
sens_certain(K, P, k, L, Cat, W, N) :- !, fait_certain(K, P, sens(L, Cat, W, N)).
sens_certain(_, _, _, _, _, _, _).
% les couples (n, s) reliés par des pas quelconques
couples_relies(K, Ns, Ws, Rel) :-
    findall(N-S, ( member(N, Ns), member(S, Ws), reach_mem(K, tout, [], N, S) ), Rel).
% les faits non certains φ tels qu'un couple relié le soit par un chemin passant par φ : accessibilité (n atteint le début
% du pas, la fin du pas atteint s), indépendamment du chemin ; les faits sens du couple (quand ce sont des faits de K)
faits_connaissance(K, P, NK, LA, Cat, T, WK, LT, W, Rel, Faits) :-
    findall(F, ( member(N-S, Rel),
                 (   NK == k, F = sens(LA, Cat, T, N), \+ fait_certain(K, P, F)
                 ;   WK == k, F = sens(LT, Cat, W, S), \+ fait_certain(K, P, F)
                 ;   reach_liste(K, tout, [], N, Xs), member(A, Xs), pas_de(K, inclus, A, Pas),
                     member(p(B, F, _), Pas), \+ fait_certain(K, P, F), reach_mem(K, tout, [], B, S)
                 ) ), Fs0),
    sort(Fs0, Faits).

% --- les appuis d'un atome ---------------------------------------------------------------------------------------------

% appui(+K, +M, +AtomeInstancie, ?Signe, -Enonciateur, -Appui) ; compte les appuis examinés (le budget)
% Signe : pos | neg (négation certaine) ; négl, négc : les négations possibles (par lecture, par connaissance seulement)
appui(K, M, A, S, Q, Ap) :- M:langues(_, LQ), appui_(K, M, LQ, A, S, Q, Ap), compter(M).

% appui_(+K, +M, +L, +Atome, ?Signe, -Enonciateur, -Appui) : L est la langue de l'atome (LQ : un atome de la requête ; LT :
% une assertion reformée avec son propre mot, ou au sens). Mémoïsé par document : mêmes solutions, même ordre.
appui_(K, M, L, A, S, Q, Ap) :- appui_p(K, M, [], L, A, S, Q, Ap).
appui_p(K, M, P, L, A, S, Q, Ap) :-
    genre_de_signe(S, Genre),
    solutions_appui(K, M, P, L, A, Genre, Sols),
    member(s(A, Q, Ap), Sols), signe_du_lien(S, Ap).
genre_de_signe(pos, pos).
genre_de_signe(neg, neg).
genre_de_signe(negl, neg).
genre_de_signe(negc, neg).
% le signe d'un appui négatif : la classe que porte son lien (négation d'un nom : negation_nom(neg | negl), NOYAU_0_4.md § 6)
signe_du_lien(pos, _) :- !.
signe_du_lien(S, appui(_, _, _, Lien)) :-
    (   Lien = negation(Cl, _, _, _, _, _) -> S == Cl
    ;   Lien = negation_nom(Cl) -> S == Cl
    ;   S == neg
    ).

solutions_appui(K, M, P, L, A, Genre, Sols) :-
    (   P == [], cache_actif, M:memo_trie(T)
    ->  Cle = k(L, A, Genre),
        (   trie_lookup(T, Cle, Sols0) -> Sols = Sols0
        ;   findall(s(A, Q, Ap), appui_core(K, M, P, L, A, Genre, Q, Ap), Sols), trie_insert(T, Cle, Sols)
        )
    ;   findall(s(A, Q, Ap), appui_core(K, M, P, L, A, Genre, Q, Ap), Sols)
    ).

% le lien positif d'un mot du texte vers le type d'un atome
lien_pos(K, M, L, Cat, W, T, Lien) :-
    M:langues(LT, _), liens_pos(K, LT, L, Cat, W, T, Liens), member(l(_, Lien, _, _), Liens).
% le lien négatif : la classe de la négation du mot W' sur le type T, avec ce qu'il faut pour la relire
lien_neg(K, M, P, L, Cat, T, W, negation(Cl, Faits, Cat, T, W, L)) :-
    M:langues(LT, _), classe_neg(K, P, LT, L, Cat, T, W, Classe),
    (   Classe = certaine -> Cl = neg, Faits = []
    ;   Classe = lecture -> Cl = negl, Faits = []
    ;   Classe = connaissance(Faits) -> Cl = negc
    ).

% La désignation relationnelle : les appuis (§§ 6 et 7). L'atome dr(R, A) est un atome A d'une branche relationnelle ; R =
% r(Nombre, Tete, Tetes, Ks). L'appui positif :
%   type    une tête admise (tete_admise/6), son mot lu dans un sens qui est un nœud de Tete ET d'une tête anglaise de Tetes
%           (le même synset, D-R6), sans aucun pas ;
%   relation  le mot de l'assertion est la marque de l'atome (P-2 : la branche est inerte si la langue du texte n'est pas
%           celle de la requête), lue par les règles ordinaires des sens (§ 9, A : un sens de la marque que K inventorie sans
%           exhaustivité demande sens_inventorie) ; la tête E1 admise, de ce synset et présente ; le relatum E2 non coordonné
%           (P-7), qui peut n'être que mentionné : sa présence n'est pas demandée (P-6 amendé, § 8, Q-2) ;
%   nom     du possesseur : x doit être nommé, sa portée est quelconque (§ 9, H ; D-R8), celle de l'assertion de nom comme
%           celle du porteur, toutes deux positives, affirmées, hors alternative ; l'énonciateur suit la règle ordinaire (D) ;
%           le nom sans son titre (D-R7), et seulement s'il est lu en entier (nom_incomplet/1 : il ne continue ni avant ni
%           après ; §§ 7.2 à 7.4 de R-P).
% L'appui négatif est celui de A.
appui_core(K, M, _, L, dr(r(Nb, Tete, Tetes, Ks), type(R, Tete)), pos, Q, appui(E, E, P, Lien)) :-
    M:entite(E, W, P), W \== nom_propre, M:classe(E, R), qualifie(M, E, pos, represente, Q),
    tete_admise(K, M, E, R, Nb, Ks),
    lien_meme_synset(K, M, L, W, Tete, Tetes, Lien).
appui_core(K, M, _, L, dr(r(Nb, Tete, Tetes, Ks), relation(R1, Mq, R2)), pos, Q, appui(A, E1, P, Lien)) :-
    M:langues(LT, LQ), LT == LQ, L == LT,
    M:relation(A, E1, Mq, E2, P), M:classe(E1, R1), M:classe(E2, R2), \+ M:coordonne(E2),
    qualifie(M, A, pos, represente, Q0), present(M, E1),
    tete_admise(K, M, E1, R1, Nb, Ks),
    M:entite(E1, W1, _), W1 \== nom_propre, once(lien_meme_synset(K, M, L, W1, Tete, Tetes, _)),
    lien_pos(K, M, L, r, Mq, Mq, Lien),
    effectif(M, Q0, [E1], Q1), Q = Q1.
appui_core(K, M, _, _, dr(_, nom(R, Ks)), pos, Q, appui(A, E, P, Lien)) :-
    nom_de_relatum(M, A, E, Nom, P), \+ M:nom_incomplet(A), M:classe(E, R),
    qualifie(M, A, pos, _, Q0), once(qualifie(M, E, pos, _, _)), effectif_du_porteur(M, Q0, E, Q),
    member(Kq, Ks), lien_de_nom(K, M, Nom, [Kq], Lien).
appui_core(K, M, P0, L, dr(_, A), neg, Q, Ap) :- appui_core(K, M, P0, L, A, neg, Q, Ap).
appui_core(K, M, _, L, type(R, T), pos, Q, appui(E, E, P, Lien)) :-
    M:entite(E, W, P), W \== nom_propre, M:classe(E, R), qualifie(M, E, pos, represente, Q), lien_pos(K, M, L, n, W, T, Lien).
% une entité niée nue : prédicative (sa classe a un membre présent), elle nie le type de sa classe ; seule dans sa
% classe, elle dit qu'aucun référent de ce type n'est figuré (« pas de lion ») et nie le type de tout référent (§ 1)
appui_core(K, M, P0, L, type(R, T), neg, Q, appui(E, E, P, Lien)) :-
    M:entite(E, W, P), W \== nom_propre, qualifie(M, E, neg, represente, Q), nue(M, E), lien_neg(K, M, P0, L, n, T, W, Lien),
    M:classe(E, R0),
    (   predicative(M, R0) -> R = R0
    ;   \+ ( M:classe(E2, R0), E2 \== E )              % seule dans sa classe : existentielle
    ->  ( var(R) -> classes(M, Rs), member(R, Rs) ; true )
    ).                                                 % une classe d'autres membres, aucun présent : rien
% nom(X, Ks) est exactement la disjonction de ses clés (§ 6, arbitrage « suite ») : un appui passe par UNE clé Kq de Ks (Cibles = Dom(LQ, Kq))
appui_core(K, M, _, _, nom(R, Ks), pos, Q, appui(A, E, P, L)) :-
    M:nom(A, E, Nom, P), M:classe(E, R), qualifie(M, A, pos, represente, Q0), present(M, E), member(Kq, Ks), lien_de_nom(K, M, Nom, [Kq], L),
    effectif(M, Q0, [E], Q1), Q = Q1.
% la négation de nom(X, [Kq]) (L = LQ) est certaine (signe neg) si Kq est certainement touchée, possible (signe negl) si elle l'est possiblement ; l'appui négatif d'une
% LISTE demande que chaque clé soit certainement touchée (par un même nom nié de la classe ou par plusieurs). Une négation possible d'une liste n'existe pas : l'appui
% positif d'une liste passe par une clé, et c'est la négation de cette clé qui le rend conditionnel (§ 6, arbitrage « suite »)
appui_core(K, M, P0, _, nom(R, Ks), neg, Q, appui(A, E, P, negation_nom(Sg))) :-
    Ks = [K1|Reste], M:langues(LT, LQ),
    (   forall(member(Kq, Ks), nom_niee(K, M, P0, LT, LQ, R, Kq, _, _, _, _, certain))
    ->  Sg = neg, nom_niee(K, M, P0, LT, LQ, R, K1, Q, A, E, P, certain)
    ;   Reste == []
    ->  Sg = negl, nom_niee(K, M, P0, LT, LQ, R, K1, Q, A, E, P, _)
    ).
% la prémisse d'un appui de nom (l'assertion avec son propre nom) est l'atome nom(R, [C]) lu dans LT (§ 6, arbitrage B) : niée de façon certaine par un nom nié de la
% classe de MÊME FORME d'origine (le même Nom) ou dont la clé touche certainement C (la règle de la négation d'un nom, L = LT) ; possiblement (negl) par un nom nié dont la
% clé touche possiblement C (la même clé sous une autre forme, ou un couple relié)
% La forme d'origine d'un nom écrit avec un titre et lu sans lui par le lien (désignation relationnelle ; la prémisse est
% alors titre(Nom, SansTitre) et la clé C n'est pas celle de Nom) est la forme sans titre, des deux côtés (§ 9, F).
appui_core(K, M, P0, _, nom_prem(R, Forme, C), neg, Q, appui(A, E, P, negation_nom(Sg))) :-
    M:langues(LT, _),
    (   Forme = titre(Nom0, Court), \+ K:cle_de_nom(Nom0, C) -> Nom = Court, nom_de_relatum(M, A, E, Nom2, P)
    ;   ( Forme = titre(Nom, _) -> true ; Nom = Forme ), M:nom(A, E, Nom2, P)
    ),
    M:classe(E, R), qualifie(M, A, neg, represente, Q), present(M, E),
    (   Nom2 == Nom -> Sg = neg
    ;   K:cle_de_nom(Nom2, C2), nom_classe(K, P0, LT, LT, C2, C, Cl), ( Cl == certain -> Sg = neg ; Sg = negl )
    ).
appui_core(K, M, _, L, propriete(R, Pr), pos, Q, appui(A, E, P, Lien)) :-
    M:propriete(A, E, W, P), M:classe(E, R), qualifie(M, A, pos, represente, Q0), present(M, E),
    lien_pos(K, M, L, a, W, Pr, Lien), effectif(M, Q0, [E], Q1), Q = Q1.
appui_core(K, M, P0, L, propriete(R, Pr), neg, Q, appui(A, E, P, Lien)) :-
    M:propriete(A, E, W, P), M:classe(E, R), qualifie(M, A, neg, represente, Q), present(M, E),
    lien_neg(K, M, P0, L, a, Pr, W, Lien).
appui_core(K, M, _, L, evenement(V, Pr), pos, Q, appui(V, V, P, Lien)) :-
    M:evenement(V, W, P), qualifie(M, V, pos, represente, Q), lien_pos(K, M, L, v, W, Pr, Lien).
% un événement nié nie une description (son prédicat et ses rôles) : il nie le prédicat d'un événement présent qui a
% les mêmes rôles vers les mêmes référents, et rien d'autre ; ses rôles ne sont pas niés un à un (§ 1, D23)
appui_core(K, M, P0, L, evenement(V, Pr), neg, Q, appui(N, N, P, Lien)) :-
    M:evenement(N, W, P), qualifie(M, N, neg, represente, Q), lien_neg(K, M, P0, L, v, Pr, W, Lien),
    M:evenement(V, _, _), V \== N, qualifie(M, V, pos, represente, _),
    forall(M:role(N, Ro, E), ( present(M, E), M:classe(E, C), M:role(V, Ro, E2), M:classe(E2, C) )).
appui_core(_, M, _, _, role(V, Ro, R), pos, Q, appui(role(V, Ro, E), E, P, egal)) :-
    M:role(V, Ro, E), M:classe(E, R), M:evenement(V, _, P), qualifie(M, V, pos, represente, Q0), present(M, E),
    effectif(M, Q0, [E], Q1), Q = Q1.
appui_core(K, M, _, L, relation(R1, Re, R2), pos, Q, appui(A, E1, P, Lien)) :-
    M:relation(A, E1, W, E2, P), M:classe(E1, R1), M:classe(E2, R2), qualifie(M, A, pos, represente, Q0),
    present(M, E1), present(M, E2), lien_pos(K, M, L, r, W, Re, Lien), effectif(M, Q0, [E1, E2], Q1), Q = Q1.
appui_core(K, M, P0, L, relation(R1, Re, R2), neg, Q, appui(A, E1, P, Lien)) :-
    M:relation(A, E1, W, E2, P), M:classe(E1, R1), M:classe(E2, R2), qualifie(M, A, neg, represente, Q),
    present(M, E1), present(M, E2), lien_neg(K, M, P0, L, r, Re, W, Lien).
appui_core(K, M, _, L, genre(T), pos, Q, appui(E, E, P, Lien)) :-
    M:entite(E, W, P), W \== nom_propre, qualifie(M, E, pos, oeuvre, Q), lien_pos(K, M, L, n, W, T, Lien).
appui_core(K, M, P0, L, genre(T), neg, Q, appui(E, E, P, Lien)) :-                 % niée : nue seulement (§ 1.1)
    M:entite(E, W, P), W \== nom_propre, qualifie(M, E, neg, oeuvre, Q), nue(M, E), lien_neg(K, M, P0, L, n, T, W, Lien).

% la forme interne d'une requête (en-tête) : la branche relationnelle devient la conjonction de ses atomes marqués ; les
% chemins sont inchangés (relationnelle(…, Atomes) et et(Atomes) ont les mêmes indices)
interne(et(Fs), et(Is)) :- !, maplist(interne, Fs, Is).
interne(ou(Fs), ou(Is)) :- !, maplist(interne, Fs, Is).
interne(relationnelle(_, R, _, Fs), et(Is)) :- !, maplist(marquer_atome(R), Fs, Is).
interne(F, F).
marquer_atome(R, ou(Fs), ou(Is)) :- !, maplist(marquer_atome(R), Fs, Is).
marquer_atome(R, A, dr(R, A)).
externe(dr(_, A), A) :- !.
externe(A, A).
% un atome : un atome de requête, ou un atome marqué de la forme interne
atome_i(A) :- requetes:atome(A).
atome_i(dr(_, _)).

% l'énonciateur d'un appui de nom du possesseur (§ 9, D) : la règle ordinaire (effectif/4), le porteur pouvant n'avoir
% qu'une portée qui n'est pas l'image (§ 9, H)
effectif_du_porteur(M, Q0, E, Q) :-
    (   Q0 == auteur, \+ qualifie(M, E, pos, _, auteur) -> once(qualifie(M, E, pos, _, Q1)), Q = Q1
    ;   Q = Q0
    ).
% le nom du possesseur : sans son titre de personne quand le lecteur l'a lu (D-R7)
nom_de_relatum(M, A, E, Nom, P) :- M:nom(A, E, N0, P), ( M:nom_sans_titre(A, N1) -> Nom = N1 ; Nom = N0 ).
% le nom d'un appui de nom : celui de l'assertion, ou son nom sans titre quand la clé du lien est celle de ce dernier
nom_de_l_appui(K, M, O, Lien, Nom) :-
    M:nom(O, _, N0, _),
    (   M:nom_sans_titre(O, N1), lien_nom_cle(Lien, C), \+ K:cle_de_nom(N0, C), K:cle_de_nom(N1, C) -> Nom = N1 ; Nom = N0 ).

% tete_admise(+K, +M, +E, +Classe, +Nombre, +Ks) : la mention E peut être la tête d'une désignation relationnelle
%   - le nombre de la notation (P-5 amendé, § 8, Q-1) : le Number de la tête est celui de la notation, avec un déterminant
%     défini ou un génitif, sans partitif (la définitude décide : un numéral donne le cardinal de la somme) ; un trait absent
%     laisse le nombre inconnu : pas admise ;
%   - sans modifieur non subsectif (D-R6) : ni trait, ni propriété, ni nom préfixé « ex- », sur toute la classe ;
%   - sa classe n'est pas le complément, par une marque de P-2, d'une autre classe dont une mention, coréférentes
%     comprises, est un nom de personne (P-6 amendé, §§ 9 et 10), quelles que soient la polarité de la relation et la
%     présence de cette classe ;
%   - sa classe n'a pas, par une marque de P-2, deux compléments de classes différentes : c'est une coordination (§ 9, G) ;
%   - sa classe ne porte aucun nom dont les candidats sont certainement distincts de ceux des clés de la notation (D-R2),
%     le nom lu sans son titre (§ 9, C) ;
%   - le nom de la notation n'est pas nié de façon certaine sur sa classe (§ 14, D-1 (a) : premisse_relationnelle/6).
tete_admise(K, M, E, R, Nb, Ks) :-
    M:langues(LT, LQ),
    nombre_admis(M, E, Nb),
    \+ modifiee_non_subsectivement(M, LT, R),
    \+ complement_d_une_personne(M, LT, R),
    \+ deux_relata(M, LT, R),
    \+ nom_distinct_porte(K, M, LT, LQ, R, Ks),
    premisse_relationnelle(K, M, [], R, Ks, _).
nombre_admis(M, E, Nb) :-
    once(M:nombre_grammatical(E, Nb)), \+ ( M:nombre_grammatical(E, N2), N2 \== Nb ),
    once(M:determination(E, _)),
    \+ M:quantification(E, partitif).
% la classe fermée se lit sur la tête et ses coréférents (§ 9, E)
modifiee_non_subsectivement(M, LT, R) :-
    M:classe(E, R),
    (   M:modifieur_non_subsectif(E) -> true
    ;   M:entite(E, N, _), ressources_designation:mot_non_subsectif(nom, LT, N) -> true
    ;   M:propriete(_, E, W, _), ressources_designation:mot_non_subsectif(propriete, LT, W)
    ),
    !.
complement_d_une_personne(M, LT, R) :-
    M:classe(E2, R), M:relation(_, E1, Mq, E2, _), ressources_designation:marque_relation(LT, Mq),
    M:classe(E1, R1), R1 \== R, M:tete_personne(E3), M:classe(E3, R1), !.
deux_relata(M, LT, R) :-
    findall(R2,
            ( M:classe(E, R), M:relation(_, E, Mq, E2, _), ressources_designation:marque_relation(LT, Mq), M:classe(E2, R2) ),
            Rs0),
    sort(Rs0, [_, _|_]).
nom_distinct_porte(K, M, LT, LQ, R, Ks) :-
    cibles_designe(K, LQ, Ks, Cibles), Cibles \== [],
    M:classe(E, R), nom_de_relatum(M, A, E, Nom, _), M:polarite(A, pos), K:cle_de_nom(Nom, C),
    dom_designe(K, LT, C, Dom), Dom \== [],
    forall(( member(I, Dom), member(J, Cibles) ), certainement_distincts(K, I, J, _)), !.

% le même synset (D-R6) : un lien positif dont le sens témoin S0 est un nœud de la tête Tete (langue de la requête) et d'une
% tête anglaise de la notation, sans aucun pas
lien_meme_synset(K, M, L, W, Tete, Tetes, Lien) :-
    M:langues(LT, _), liens_pos(K, LT, L, n, W, Tete, Liens), member(l(S0, Lien, _, _), Liens),
    chemin_nul(Lien, S0), noeuds_type(K, L, n, Tete, Ns, _), memberchk(S0, Ns),
    once(( member(T, Tetes), noeuds_type(K, en, n, T, Es, _), memberchk(S0, Es) )).
chemin_nul(couverture(_, S0, Chs), S0) :- memberchk([S0], Chs).
chemin_nul(chemin(_, [S0]), S0).

% la désignation relationnelle : l'hypothèse obligatoire de chaque branche de la sélection (D-R1) : Oe la mention de la tête
% (celle qui porte le complément), Ox l'assertion de nom du possesseur, Ks les clés de la notation ; et, quand le nom de la
% notation est nié de façon seulement possible sur p, negation_autre_designation (§ 14, D-1 (a)). P : les faits tenus pour
% certains par les hypothèses de connaissance de la preuve
hypotheses_relationnelles(K, M, Hp, As, Choix, Hs) :-
    pairs_keys_values(Paires, As, Choix),
    findall(hyp(designation, designation_relationnelle_supposee(Oe, Tete, Ox, Ks)),
            ( member(dr(r(_, Tete, _, Ks), relation(_, _, X))-r(_, appui(_, Oe, _, _), _), Paires),
              member(dr(_, nom(X1, _))-r(_, appui(Ox, _, _, _), _), Paires), X1 == X ),
            Hs0),
    faits_tenus(Hp, P),
    findall(H, ( member(Br, Paires), branche_de_tete(Br, R, Ks), premisse_relationnelle(K, M, P, R, Ks, Hn),
                 member(H, Hn) ),
            Hs1),
    append(Hs0, Hs1, Hs2), sort(Hs2, Hs).
% l'atome « type » d'une branche de la sélection : p (la classe R de la tête) et les clés Ks de la notation
branche_de_tete(dr(r(_, _, _, Ks), type(_, _))-r(type(R, _), _, _), R, Ks).
faits_tenus(Hs, P) :- findall(F, member(hyp(_, connaissance(F, _, _)), Hs), Fs), sort(Fs, P).

% L'hypothèse relationnelle « p désigne Ks » se traite comme la prémisse de nom(v(p), Ks) (§ 14, D-1 (a)), par les règles de
% la négation d'un nom, clé par clé (la liste est la disjonction de ses clés) : une clé niée de façon certaine sur la classe R
% de p (sous les faits tenus P, INC-4) ne porte pas la prémisse ; aucune clé restante : échec, la branche est exclue. Hs = []
% si une clé restante n'est pas niée ; sinon negation_autre_designation(nom(R, Ks)), la prémisse entière, Ks telle que la
% branche la porte
premisse_relationnelle(K, M, P, R, Ks, Hs) :-
    M:langues(LT, LQ),
    exclude(cle_niee(K, M, P, LT, LQ, R, certain), Ks, Restantes),
    Restantes = [_|_],
    (   member(Kq, Restantes), \+ cle_niee(K, M, P, LT, LQ, R, _, Kq) -> Hs = []
    ;   Hs = [hyp(designation, negation_autre_designation(nom(R, Ks)))]
    ).
cle_niee(K, M, P, LT, LQ, R, Cl, Kq) :- nom_niee(K, M, P, LT, LQ, R, Kq, _, _, _, _, Cl), !.
% INC-4 pour la prémisse d'une branche : sous les faits des hypothèses de connaissance des appuis retenus, elle n'est pas
% niée de façon certaine
premisses_relationnelles_tenues(K, M, Hc, As, Choix) :-
    findall(H, ( member(r(_, _, Ha), Choix), member(H, Ha) ), Has),
    append(Hc, Has, Hp), faits_tenus(Hp, P),
    pairs_keys_values(Paires, As, Choix),
    forall(( member(Br, Paires), branche_de_tete(Br, R, Ks) ), premisse_relationnelle(K, M, P, R, Ks, _)).

% le lien d'un nom vers les clés de l'atome (§ 6) : designation/3, designation_chaine/2 ou designation_par_cle/1
lien_de_nom(K, M, Nom, Ks, Lien) :-
    M:langues(LT, LQ), K:cle_de_nom(Nom, C), liens_nom(K, LT, LQ, C, Ks, Liens), member(l(_, Lien, _, _), Liens).

% un nom nié (assertion niée, classe R, porteur présent) de clé C2 nie la clé Kq : sa classe (certain | possible)
nom_niee(K, M, P0, LT, LQ, R, Kq, Q, A, E, P, Cl) :-
    M:nom(A, E, Nom, P), M:classe(E, R), qualifie(M, A, neg, represente, Q), present(M, E),
    K:cle_de_nom(Nom, C2), nom_classe(K, P0, LT, LQ, C2, Kq, Cl).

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
% meme : seule une distinction documentaire CERTAINE (ou établie par le texte) réfute ; une distinction seulement possible ne réfute rien :
% un meme qu'elle touche (une classe, deux noms dont un couple de candidats est possiblement distinct) est vrai sous
% negation_autre_designation(meme(X, Y)) (§ 6)
contrainte_valeur(K, M, meme(X, Y), S, V) :-
    memberchk(X-A, S), memberchk(Y-B, S),
    ( ( distinction(K, M, A, B, D), D \= supposee(_) ; A == B, documentee_dans(K, M, A) ) -> Neg = 1 ; Neg = 0 ),
    (   A == B
    ->  (   Neg == 1 -> V = b
        ;   documentee_possible_dans(K, M, A) -> V = h(negation_autre_designation(meme(X, Y)))
        ;   V = v(egalite)
        )
    ;   Neg == 1 -> V = f
    ;   V = i
    ).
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
    ( D = documentaire(_, _, _, _, _) ; D = supposee(_) ), distinction(K, M, A, B, D), !.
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
% les hypothèses d'existence : une négation seulement possible du type d'une entité (D30), du type de son mot (langue LT)
existence_supposee(K, M, Es, Hs) :-
    M:langues(LT, _),
    findall(H, ( member(E, Es), M:entite(E, W, _), W \== nom_propre, M:classe(E, R), hyps_neg(K, M, LT, type(R, W), Hs1),
                 member(H, Hs1) ), Hs0),
    sort(Hs0, Hs).
hypotheses_de_contrainte(K, M, v(etablie(distinct(E1, E2))), Hs) :- !, existence_supposee(K, M, [E1, E2], Hs).
hypotheses_de_contrainte(K, M, v(nombre(E)), Hs) :- !, existence_supposee(K, M, [E], Hs).
hypotheses_de_contrainte(_, _, _, []).
% la distinction de deux classes (§ 1 ; NOYAU 0.4, § 6) : etablie(distinct(E1, E2)) | documentaire(I1, I2, Source) | supposee(Noms)
% établie : entre deux entités présentes selon l'auteur (une entité seulement possible ne distingue rien)
distinction(_, M, A, B, etablie(distinct(E1, E2))) :-
    M:classe(E1, A), M:classe(E2, B), ( M:distinct(E1, E2) ; M:distinct(E2, E1) ),
    present_auteur(M, E1), present_auteur(M, E2), !.
% documentaire CERTAINE (§ 6) : les noms admissibles (de l'auteur, porteur présent selon l'auteur, non contredits : D50) de chaque
% classe ont une désignation certainement exhaustive et non vide, aux faits designe certains, et chaque couple de candidats est
% certainement distinct (aux alias certains près) ; et D26 vaut sur les candidats : aucun nom porté par l'une n'a un candidat relié (alias
% quelconques) à un candidat des noms ADMISSIBLES de l'autre (arbitrage L). Seule elle réfute meme. Les identifiants cités sont les plus petits candidats de chaque
% classe, et la plus petite source d'un fait distincts/3 certain entre leurs classes d'alias certains ; Ns1 et Ns2 sont les clés des noms admissibles de chaque classe
% (B1 : les faits dont dépend la distinction sont ceux des désignations de ces clés ; la justification les porte, pour que la qualification les retrouve).
distinction(K, M, A, B, documentaire(I1, I2, Src, Ns1, Ns2)) :-
    M:langues(LT, _),
    noms_admissibles(K, M, A, Ns1), Ns1 \== [], noms_admissibles(K, M, B, Ns2), Ns2 \== [],
    candidats_certains(K, LT, Ns1, D1), candidats_certains(K, LT, Ns2, D2),
    tous_distincts(K, D1, D2, I1-I2-Src),
    noms_portes(K, M, A, Ts1), noms_portes(K, M, B, Ts2),
    aucun_porte_relie(K, LT, Ts1, D2), aucun_porte_relie(K, LT, Ts2, D1), !.
distinction(K, M, A, B, supposee(Ns1-Ns2)) :-
    M:langues(LT, _),
    noms_de_classe(K, M, A, Ns1), Ns1 \== [], noms_de_classe(K, M, B, Ns2), Ns2 \== [],
    noms_portes(K, M, A, Ps1), noms_portes(K, M, B, Ps2),      % aucune clé commune et aucun candidat relié, même possible ou contesté
    aucun_nom_commun(K, LT, Ps1, Ps2).
% D26 de la distinction documentaire (§ 6, arbitrage L ; 0.3 : « le nom documenté de l'autre ») : aucun candidat d'un nom PORTÉ par une classe n'est relié (alias
% quelconques, ou le même) à un candidat D des noms ADMISSIBLES de l'autre
aucun_porte_relie(K, LT, Portes, D) :-
    candidats_de(K, LT, Portes, T), \+ lies_par_alias(K, T, D).
% aucune clé commune, et aucun candidat (alias quelconques) d'une clé de l'une relié à un candidat d'une clé de l'autre
% (D26 vaut sur les candidats ; une clé commune sans individu connu ne distingue rien non plus : lecture prudente)
aucun_nom_commun(K, LT, Cs1, Cs2) :-
    \+ ( member(C, Cs1), memberchk(C, Cs2) ),
    candidats_de(K, LT, Cs1, T1), candidats_de(K, LT, Cs2, T2),
    \+ lies_par_alias(K, T1, T2).
candidats_de(K, L, Cs, Is) :- findall(I, ( member(C, Cs), dom_designe(K, L, C, Ds), member(I, Ds) ), Is0), sort(Is0, Is).
% les candidats de noms de désignation certainement exhaustive et non vide, tous aux faits designe certains
candidats_certains(K, L, Cs, Is) :-
    forall(member(C, Cs),
           ( ferme_non_vide(K, [], L, C, Dom), forall(member(I, Dom), fait_certain(K, [], designe(L, C, I))) )),
    candidats_de(K, L, Cs, Is).
% chaque couple (I, J) de D1 x D2 est certainement distinct ; T = I0-J0-Source : le plus petit couple de candidats (I0 dans D1, J0 dans
% D2) et la source du fait distincts/3 certain qui le distingue (aux alias certains près). Les identifiants cités par la contrainte
% documentaire sont ceux des candidats (§ 6 : « chaque couple de candidats est certainement distinct ») : lecture du vérificateur.
tous_distincts(K, D1, D2, I0-J0-Src) :-
    D1 = [_|_], D2 = [_|_],
    forall(( member(I, D1), member(J, D2) ), certainement_distincts(K, I, J, _)),
    D1 = [I0|_], D2 = [J0|_], certainement_distincts(K, I0, J0, Src).
% la plus petite source d'un fait distincts/3 certain entre les classes d'alias certains de I et de J (§ 6 : le témoin documentaire)
certainement_distincts(K, I, J, Src) :-
    alias_liste(K, cert, [], I, Xs), alias_liste(K, cert, [], J, Ys),
    findall(S0, ( member(X0, Xs), member(Y0, Ys), fait_distincts_certain(K, X0, Y0, S0) ), Ss0),
    sort(Ss0, [Src|_]).
fait_distincts_certain(K, X, Y, S) :-
    (   distincts_k(K, X, Y, S), fait_certain(K, [], distincts(X, Y, S))
    ;   distincts_k(K, Y, X, S), fait_certain(K, [], distincts(Y, X, S))
    ).
% distincts, mais seulement possiblement : un couple de candidats relié par des alias quelconques à un fait distincts/3 quelconque
possiblement_distincts(K, I, J) :-
    alias_liste(K, tout, [], I, Xs), alias_liste(K, tout, [], J, Ys),
    member(X, Xs), member(Y, Ys), ( distincts_k(K, X, Y, _) ; distincts_k(K, Y, X, _) ), !.
% une classe dont deux noms admissibles sont, selon K, deux individus certainement distincts : `meme` y est contredit (D12, cycle 7)
documentee_dans(K, M, R) :- documentee_dans(K, M, R, _).
documentee_dans(K, M, R, Src) :- documentee_dans_(K, M, R, Src, _).
% documentee_dans_/5 : le même calcul, avec la justification documentaire de la réfutation (Q-A3 (a) : les clés des deux noms et le couple de candidats)
documentee_dans_(K, M, R, Src, documentaire(I0, J0, Src, [C1], [C2])) :-
    M:langues(LT, _), noms_admissibles(K, M, R, Ns), member(C1, Ns), member(C2, Ns), C1 @< C2,
    candidats_certains(K, LT, [C1], D1), candidats_certains(K, LT, [C2], D2), tous_distincts(K, D1, D2, I0-J0-Src), !.
% la même classe, deux noms admissibles dont un couple de candidats est seulement possiblement distinct : `meme` y est vrai, sous
% negation_autre_designation(meme(X, Y)) (§ 6)
documentee_possible_dans(K, M, R) :-
    M:langues(LT, _), noms_admissibles(K, M, R, Ns), member(C1, Ns), member(C2, Ns), C1 @< C2,
    dom_designe(K, LT, C1, D1), dom_designe(K, LT, C2, D2), member(I, D1), member(J, D2), possiblement_distincts(K, I, J), !.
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
% seulement possible, absent ou d'un autre contexte n'est pas une contestation logique) ; de même clé, ou de clé dont un candidat est
% relié à un candidat de la sienne (alias quelconques) : la lecture prudente de 0.3, sur les individus
nom_conteste(K, M, R, C) :-
    M:classe(E, R), M:nom(A, E, Nom, _), qualifie(M, A, neg, represente, _), present(M, E), K:cle_de_nom(Nom, C2),
    cles_liees(K, M, C, C2), !.
cles_liees(K, M, C1, C2) :-
    (   C1 == C2 -> true
    ;   M:langues(LT, _), dom_designe(K, LT, C1, D1), dom_designe(K, LT, C2, D2), lies_par_alias(K, D1, D2)
    ).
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
    M:langues(_, LQ),
    findall(N-g(C, A), ( member(g(C, A), Gs), atome_i(A), signe_appui(Sg, Sa), instancier(A, S, Ai, _),
                         aggregate_all(count, appui_(K, M, LQ, Ai, Sa, _, _), N) ), Ns), Ns \== [], !,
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
    requetes:atomes(F0, As), member(_-A, As), atome_i(A), requetes:variables(A, Va), memberchk(V, Va),
    instancier(A, S0, Ai, Ls), member(Sg, [pos, neg]), distinct(Ai, appui(K, M, Ai, Sg, _, _)), lier(Ls, S0, S).

instancier(v(N), S, X, L) :- !, ( memberchk(v(N)-X0, S) -> X = X0, L = [] ; L = [v(N)-X] ).
instancier(T, S, Ti, L) :-
    compound(T), !, T =.. [F|As], foldl(instancier_arg(S), As, Ais, [], L), Ti =.. [F|Ais].
instancier(T, _, T, []).
instancier_arg(S, A, Ai, L0, L) :- instancier(A, S, Ai, La), append(L0, La, L).
lier(Ls, S0, S) :- foldl(lier_un, Ls, S0, S).
lier_un(V-X, A0, A) :- ( memberchk(V-Y, A0) -> Y == X, A = A0 ; A = [V-X|A0] ).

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
    findall(A, ( member(_-A, Sel), atome_i(A) ), As),
    hyps_contraintes(K, M, S, Sel, Hc), entites_citees(K, M, S, Sel, Es), classes_distinctes(K, M, S, Sel, Ds),
    retenus_conjoints(K, M, S, As, Hc, Es, Ds, Choix),
    findall(H, ( member(r(_, _, Ha0), Choix), member(H, Ha0) ), Ha),
    append(Hc, Ha, Hp),
    hypotheses_relationnelles(K, M, Hp, As, Choix, Hr),
    append([Hp, Hr], Hs0), sort(Hs0, Hs),
    ( Hs == [] -> Cl = vraie ; Cl = sous_hypotheses(Hs) ).

% les hypothèses des contraintes d'une sélection sous σ : les distinctions supposées (identité) et celles de l'existence de
% leurs entités (une négation seulement possible)
hyps_contraintes(K, M, S, Sel, Hs) :-
    findall(hyp(Nat, H), ( member(_-Co, Sel), requetes:contrainte(Co), contrainte_valeur(K, M, Co, S, h(H)), nature_h(H, Nat) ), Hh),
    findall(H, ( member(_-Co, Sel), requetes:contrainte(Co), contrainte_valeur(K, M, Co, S, X),
                 hypotheses_de_contrainte(K, M, X, Hx), member(H, Hx) ), Hk),
    append(Hh, Hk, Hs0), sort(Hs0, Hs).

% la nature de l'hypothèse d'une contrainte vraie sous hypothèse : l'identité (une distinction supposée) ou la désignation (§ 6)
nature_h(distinction_supposee(_, _, _, _), identite).
nature_h(negation_autre_designation(_), designation).

% Les appuis retenus d'une solution (lot 4, L1 ; NOYAU 0.4, § 3.2) : un par atome, choisis ensemble. Les candidats d'un
% atome sont ses appuis positifs de l'auteur (un couple (appui, S0) : le sens témoin S0 est dans le lien) dont l'assertion
% elle-même n'est pas niée (« une lionne » quand le texte dit aussi « pas de lionne » ne certifie pas « un lion » : la
% preuve ne repose que sur des prémisses non contredites, § 4.3), dont l'assertion prise en ce sens n'est pas niée de façon
% certaine (INC-2), rangés par nombre d'hypothèses, puis dans l'ordre standard de (Hypothèses, Appui). La combinaison
% retenue est la première, dans l'ordre lexicographique des atomes de la sélection, qui ne réunit aucune des
% incompatibilités INC-1 à INC-4 (avec les hypothèses des contraintes) ; aucune : la substitution n'est pas certifiable.
% Chaque incompatibilité ne fait que croître avec la combinaison : une combinaison partielle incompatible est abandonnée.
% Es : les entités citées par les justifications etablie(distinct(E1, E2)) et nombre(E) des contraintes (INC-4, correction 8)
retenus_conjoints(K, M, S, As, Hc, Es, Ds, Choix) :-
    maplist(candidats_d_atome(K, M, S), As, Css),
    once(( choix_conjoint(K, M, Css, [], Hc, Es, Choix), \+ inc6_violee(K, M, Choix, Hc, Ds),
           premisses_relationnelles_tenues(K, M, Hc, As, Choix) )).
% LE point d'appel de la politique de préférence (docs/POLITIQUE_PREFERENCE.md, § 4.2), et le seul : ni liens_pos/7, ni les tables, ni
% l'énumération des arbres, ni la négation ne la voient. Un atome nom(R, Ks) est la disjonction de ses clés : ses candidats sont ceux de nom(R, [Kq]) pour chaque Kq de Ks,
% rangés ensemble ; un appui par une clé certainement touchée par une négation ne certifie rien (le candidat est écarté), un appui par une clé possiblement touchée porte
% negation_autre_designation(nom(R, [Kq])). Un candidat est (L-Hs)-(Ap-Ai2), Ai2 étant l'atome de la clé (l'atome lui-même hors nom).
% Sous `historique` : le rangement d'avant, inchangé. Sous une autre politique, le rangement est (L, Clé, H, Appui-Atome) : L (le nombre
% d'hypothèses) reste la clé primaire, posée ICI par le noyau ; la politique ne rend qu'une clé par candidat (cle_candidat/4 : exactement une solution,
% close ; sinon une erreur, jamais un repli), calculée sur l'atome de la clé Ai2 (celui que l'appui soutient et que le choix conjoint retient) ; à clés égales,
% l'ordre historique départage (H, puis Appui-Atome). Le rangement est une permutation de Cs0 : aucun candidat n'est ajouté ni retiré.
% G1 (garantie structurelle, docs/POLITIQUE_PREFERENCE.md, § 4.1 point 6, § 6.1 ; décision F-26 (b), 15/12) : si l'atome lié Ai est nom(_, _) (tous ses
% Ai2 issus de atome_par_cle/2 sont alors des nom), le rangement est msort(Cs0, Cs), quelle que soit la politique : preference:cle_candidat/4 n'est
% JAMAIS appelée pour un candidat d'atome nom. La classe d'une solution ne dépend que de l'ordre des candidats des atomes nom : la politique ne peut donc
% pas la changer. Un atome non nom (type, propriete, evenement, role, relation, genre) garde le comportement ci-dessus.
candidats_d_atome(K, M, S, A, Ai-Cs) :-
    lie(A, S, Ai),
    findall((L-Hs)-(Ap-E2),
            ( atome_par_cle(Ai, Ai2), \+ appui(K, M, Ai2, neg, _, _),
              appui_sain(K, M, Ai2, Ap), externe(Ai2, E2), hypotheses_d_appui(K, M, E2, Ap, Hs), length(Hs, L) ),
            Cs0),
    Cs0 \== [],
    (   M:preference(Pol) -> true
    ;   throw(error(politique_non_posee(M), context(candidats_d_atome/5, 'poser_preference/2 doit précéder tout appel : aucune politique par défaut ici')))
    ),
    (   Pol == historique
    ->  msort(Cs0, Cs)                                       % le code d'avant, inchangé
    ;   Ai = nom(_, _)
    ->  msort(Cs0, Cs)                                       % G1 (§ 4.1, point 6) : jamais de clé pour un atome nom ; l'ordre historique, quelle que soit la politique
    ;   Ai = dr(_, nom(_, _))
    ->  msort(Cs0, Cs)                                       % de même pour l'atome de nom de la branche relationnelle
    ;   M:langues(LT, LQ),
        findall(c(L, Cle, Hs, Ap-Ai2),
                ( member((L-Hs)-(Ap-Ai2), Cs0),
                  Cand = candidat(Ai2, Ap, Hs, L),
                  % toute exception de la politique remonte telle quelle (§ 4.1, point 5), sauf les deux atomes du noyau : budget_epuise et
                  % temps_depasse levés par une politique ne doivent jamais passer pour l'épuisement du budget ni pour l'échéance
                  catch(findall(C0, preference:cle_candidat(Pol, ctx(LT, LQ), Cand, C0), Cles),
                        Ex, ( memberchk(Ex, [budget_epuise, temps_depasse]) -> throw(error(politique_exception(Pol, Ex), _)) ; throw(Ex) )),
                  (   Cles = [Cle] -> true
                  ;   Cles == [] -> throw(error(politique_cle_absente(Pol, Cand), _))
                  ;   throw(error(politique_cle_non_deterministe(Pol, Cand), _))
                  ),
                  (   ground(Cle) -> true ; throw(error(politique_cle_non_close(Pol, Cand), _)) ) ),
                Ks0),
        msort(Ks0, Ks),                                      % L d'abord (posé par le noyau, pas par la politique), puis la clé, H, l'appui
        findall((L-Hs)-ApAi, member(c(L, _, Hs, ApAi), Ks), Cs)
    ).
% l'atome d'une clé : nom(R, Ks) donne nom(R, [Kq]) pour chaque Kq ; tout autre atome est lui-même
atome_par_cle(nom(R, Ks), nom(R, [Kq])) :- !, member(Kq, Ks).
atome_par_cle(dr(R, nom(X, Ks)), dr(R, nom(X, [Kq]))) :- !, member(Kq, Ks).
atome_par_cle(A, A).
choix_conjoint(_, _, [], Acc, _, _, Choix) :- reverse(Acc, Choix).
choix_conjoint(K, M, [_-Cs|Css], Acc, Hc, Es, Choix) :-
    member((_-Hs)-(Ap-Ai2), Cs), Acc1 = [r(Ai2, Ap, Hs)|Acc],
    compatibles(K, M, Acc1, Hc, Es),
    choix_conjoint(K, M, Css, Acc1, Hc, Es, Choix).

% INC-1 à INC-5 (§ 2, § 6) sur une combinaison d'appuis et les hypothèses des contraintes ; INC-6, qui n'est pas monotone (un individu
% de plus peut défaire l'identité de deux désignations), n'est contrôlée que sur la combinaison entière (retenus_conjoints/8)
compatibles(K, M, Acc, Hc, Es) :-
    inc1(Acc),
    findall(H, ( member(r(_, _, Hs), Acc), member(H, Hs) ), Ha), append(Hc, Ha, Hs0), sort(Hs0, Hs),
    \+ inc3_violee(K, M, Hs),
    \+ inc5_violee(K, M, Hs),
    \+ inc5_appuis_violee(K, M, Acc),
    \+ inc4_violee(K, M, Acc, Es, Hs).

% INC-1 : tous les liens cités d'une même occurrence ont le même sens témoin
inc1(Acc) :-
    findall(O-S0, ( member(r(_, appui(O, _, _, Lien), _), Acc), lien_s0(Lien, _, S0) ), Ps),
    \+ ( member(O-S1, Ps), member(O-S2, Ps), S1 \== S2 ).
lien_s0(couverture(W, S0, _), W, S0).
lien_s0(chemin(W, [S0|_]), W, S0).

% INC-3 : deux négation_autre_sens dont une négation N touche les deux atomes, dont l'inventaire du mot est certainement
% exhaustif, et dont chaque sens inclut (par des pas quelconques) tous les nœuds du type de l'un ou tous ceux du type de l'autre
inc3_violee(K, M, Hs) :-
    findall(L-A, member(hyp(lecture_sens, negation_autre_sens(L, A)), Hs), LAs0), sort(LAs0, LAs), LAs = [_, _|_],
    member(L1-A1, LAs), member(L2-A2, LAs), L1-A1 @< L2-A2,
    negation_commune(K, M, L1, A1, L2, A2), !.
negation_commune(K, M, L1, A1, L2, A2) :-
    M:langues(LT, _),
    appui_(K, M, L1, A1, negl, _, appui(N, _, _, negation(negl, _, Cat, T1, W, LA1))),
    appui_(K, M, L2, A2, negl, _, appui(N, _, _, negation(negl, _, Cat, T2, W, LA2))),
    sens_mot(K, LT, Cat, W, Ws, WK), inventaire_clos(K, [], LT, Cat, W, WK),
    noeuds_type(K, LA1, Cat, T1, N1, _), noeuds_type(K, LA2, Cat, T2, N2, _),
    forall(member(S, Ws), ( tous_inclus(K, N1, S) ; tous_inclus(K, N2, S) )), !.
tous_inclus(K, Ns, S) :- forall(member(N, Ns), reach_mem(K, tout, [], N, S)).

% INC-5 (§ 6) : deux designation_supposee d'occurrences d'une même classe dont les candidats retenus (les individus de Dom(LT, C) qu'une
% chaîne relie à Cibles(LQ, Ks), alias quelconques) sont tous deux non vides et n'ont aucun individu relié (alias quelconques, ou le
% même, sauf un couple dont les classes d'alias certains sont reliées par un distincts certain : B5) : le nom supposerait deux individus sans lien pour une même classe. Une désignation supposée sans individu connu (par la clé,
% ou hors de K) ne retient aucun candidat et n'est contredite par aucune autre.
inc5_violee(K, M, Hs) :-
    findall(O-C-Ks, member(hyp(designation, designation_supposee(O, C, Ks)), Hs), Ds0), sort(Ds0, Ds), Ds = [_, _|_],
    M:langues(LT, LQ),
    member(O1-C1-Ks1, Ds), member(O2-C2-Ks2, Ds), O1-C1-Ks1 @< O2-C2-Ks2,
    classe_de_nom(M, O1, R), classe_de_nom(M, O2, R),
    individus_retenus(K, LT, LQ, C1, Ks1, I1), I1 \== [],
    individus_retenus(K, LT, LQ, C2, Ks2, I2), I2 \== [],
    \+ lies_inc5(K, I1, I2), !.
classe_de_nom(M, O, R) :- M:nom(O, E, _, _), M:classe(E, R).
% INC-5 étendue (complément du contrat, c4473a2) : à TOUS les appuis de nom, désignation supposée ou non. Les candidats d'un appui (occurrence O, clé C, clé d'atome Kq)
% sont Ret(O, C, [Kq]) s'il porte designation_supposee, sinon les individus de Dom(LT, C) reliés à Dom(LQ, Kq) : dans les deux cas individus_retenus(LT, LQ, C, [Kq]).
% Deux appuis de nom d'une même classe dont les candidats sont non vides et sans couple relié (alias quelconques, ou le même individu) rendent la preuve incompatible
% (deux désignations closes sur des individus sans lien ne sont jamais établies).
inc5_appuis_violee(K, M, Acc) :-
    M:langues(LT, LQ),
    findall(R-O-Is, ( member(r(nom(R, [Kq]), appui(O, _, _, Li), _), Acc), nom_de_l_appui(K, M, O, Li, Nom), K:cle_de_nom(Nom, C),
                      individus_retenus(K, LT, LQ, C, [Kq], Is), Is \== [] ),
            Ps),
    append(Pre, [R-_-I2|_], Ps), member(R-_-I1, Pre),
    \+ lies_inc5(K, I1, I2), !.

% INC-6 (§ 6, arbitrage C et « suite ») : deux classes A et B que la preuve tient pour distinctes (une contrainte distincts de la preuve, quel que soit son fondement).
% Comp(R) est l'intersection, sur les appuis de nom des occurrences de R dans la preuve, des composantes d'alias (quelconques) de leurs candidats non vides ; les candidats
% d'un appui (occurrence O, clé C, clé d'atome Kq) sont les individus de Dom(LT, C) reliés à Dom(LQ, Kq) (Ret(O, C, [Kq]) s'il porte designation_supposee). La preuve est
% incompatible si Comp(A) et Comp(B) sont non vides et forment ensemble une seule composante (tous leurs individus sont reliés par des alias)
inc6_violee(K, M, Choix, _, Ds) :-
    Ds \== [],
    M:langues(LT, LQ),
    member(Ra-Rb, Ds),
    comp_de_classe(K, M, LT, LQ, Choix, Ra, Ca), Ca \== [],
    comp_de_classe(K, M, LT, LQ, Choix, Rb, Cb), Cb \== [],
    append(Ca, Cb, Is), \+ ( member(X, Is), member(Y, Is), \+ alias_mem(K, tout, [], X, Y) ), !.
comp_de_classe(K, M, LT, LQ, Choix, R, Comp) :-
    findall(Cl, ( member(r(nom(R, [Kq]), appui(O, _, _, Li), _), Choix), nom_de_l_appui(K, M, O, Li, Nom), K:cle_de_nom(Nom, C),
                  individus_retenus(K, LT, LQ, C, [Kq], Is), Is \== [], composantes(K, Is, Cl) ),
            Cls),
    (   Cls = [C1|Reste] -> foldl([X, A0, A]>>intersection(A0, X, A), Reste, C1, Comp0), sort(Comp0, Comp) ; Comp = [] ).
% la réunion des composantes d'alias (quelconques) qui contiennent un individu de Is
composantes(K, Is, Cl) :-
    findall(Y, ( member(I, Is), alias_liste(K, tout, [], I, Ys), member(Y, Ys) ), Ys0), sort(Ys0, Cl).
% les paires de classes (représentants) que la sélection tient pour distinctes : une contrainte distincts vraie, quel que soit son fondement (établie, documentaire, supposée)
classes_distinctes(K, M, S, Sel, Ds) :-
    findall(A-B, ( member(_-Co, Sel), Co = distincts(X, Y), memberchk(X-A, S), memberchk(Y-B, S),
                   contrainte_valeur(K, M, Co, S, V), ( V = h(distinction_supposee(_, _, _, _)) ; V = v(_) ) ),
            Ds0),
    sort(Ds0, Ds).

% INC-4 (NOYAU 0.4, § 2 et corrections 7 et 8) : on tient pour certains les faits P des hypothèses de connaissance de la
% preuve. Alors (a) aucune prémisse citée ne devient niée de façon certaine (les appuis retenus, et l'existence des entités
% citées par les justifications distinct(E1, E2) et nombre(E)) ; (b) chaque negation_non_etablie de la preuve, reclassée selon
% le § 3.3 sous P, ne devient ni certaine ni possible par lecture ; (c) (B4, tranche 2) K, avec P pour certain, reste conforme à INV-K5 :
% aucun alias supposé (de P) ne relie deux individus que K tient pour distincts de façon certaine. Sans hypothèse de connaissance (P vide),
% rien ne change : INC-4 ne se déclenche jamais.
inc4_violee(K, M, Acc, Es, Hs) :-
    findall(F, member(hyp(_, connaissance(F, _, _)), Hs), Fs0), sort(Fs0, P),
    P \== [],
    (   inv_k5_promu_violee(K, P) -> true
    ;   premisse_niee(K, M, P, Acc) -> true
    ;   existence_niee(K, M, P, Es) -> true
    ;   member(hyp(_, negation_non_etablie(L, A, Faits)), Hs), negation_reclassee(K, M, P, L, A, Faits)
    ), !.
% INV-K5 sous P (B4) : un fait distincts/3 certain (par son fondement, ou promu par P) dont les deux extrémités sont reliées par des alias certains ou
% promus par P. Seuls un alias ou un distincts promu par P changent la fermeture de K (qui respecte INV-K5 sans P : précondition, controler_inv_k5/1) ;
% sans eux, rien n'est à recalculer.
inv_k5_promu_violee(K, P) :-
    once(( member(F, P), ( F = alias(_, _) ; F = distincts(_, _, _) ) )),
    k_defini(K, distincts/3), K:distincts(I1, I2, S), fait_certain(K, P, distincts(I1, I2, S)), alias_mem(K, cert, P, I1, I2), !.
premisse_niee(K, M, P, Acc) :-
    M:langues(LT, LQ),
    member(r(Ai, Ap, _), Acc),
    (   L = LQ, At = Ai
    ;   base(M, Ai, Ap, At), L = LT
    ;   porteur(M, Ai, Ap, E), M:entite(E, W, _), W \== nom_propre, M:classe(E, R), L = LT, At = type(R, W)
    ;   Ai = role(V, _, _), M:evenement(V, W, _), L = LT, At = evenement(V, W)
    ),
    appui_p(K, M, P, L, At, neg, _, _), !.
% l'existence d'une entité citée par une contrainte : le type de son mot n'est pas nié de façon certaine sous P (correction 8)
existence_niee(K, M, P, Es) :-
    M:langues(LT, _),
    member(E, Es), M:entite(E, W, _), W \== nom_propre, M:classe(E, R),
    appui_p(K, M, P, LT, type(R, W), neg, _, _), !.
% une négation non établie de la preuve, reclassée sous P : certaine ou possible par lecture (correction 7). Les faits sens
% et les pas comptent comme au § 3.3 (classe_neg : faits sens certains, pas inclus certains ou promus).
negation_reclassee(K, M, P, L, A, Faits) :-
    M:langues(LT, _),
    appui_(K, M, L, A, negc, _, appui(_, _, _, negation(negc, Faits, Cat, T, W, LA))),
    classe_neg(K, P, LT, LA, Cat, T, W, Classe), memberchk(Classe, [certaine, lecture]), !.

% les entités citées par les justifications des contraintes d'une sélection sous σ : etablie(distinct(E1, E2)), nombre(E)
entites_citees(K, M, S, Sel, Es) :-
    findall(E, ( member(_-Co, Sel), requetes:contrainte(Co), contrainte_valeur(K, M, Co, S, v(J)), entite_citee(J, E) ), Es0),
    sort(Es0, Es).
entite_citee(etablie(distinct(E1, E2)), E) :- ( E = E1 ; E = E2 ).
entite_citee(nombre(E), E).

% un appui sain : de l'auteur, dont l'assertion (avec son propre mot) n'est pas contestée, et dont la lecture (son sens
% témoin, INC-2) n'est pas niée de façon certaine (audit final, B3 : « une pomme ; pas de fruit ; pas d'objet » : aucune
% lecture de « pomme » ne s'y établit, même sous hypothèse)
appui_sain(K, M, Ai, Ap) :-
    M:langues(_, LQ),
    appui_(K, M, LQ, Ai, pos, auteur, Ap), externe(Ai, E), \+ conteste(K, M, E, Ap), lecture_possible(K, M, E, Ap).
lecture_possible(K, M, Ai, Ap) :-
    (   Ap = appui(_, _, _, Lien), lien_s0(Lien, _, S0), base(M, Ai, Ap, B)
    ->  M:langues(LT, _), au_sens(B, S0, Bs), \+ appui_(K, M, LT, Bs, neg, _, _)
    ;   true
    ).

% les hypothèses d'un appui : celles de son lien (connaissance, sens supposé, inventaire non exhaustif) et les négations
% seulement possibles (par lecture, par connaissance) de l'atome, de l'assertion citée avec son mot, de l'existence de son
% porteur, de l'événement d'un rôle ; hyp(Nature, Contenu), triées
hypotheses_d_appui(K, M, Ai, Ap, Hs) :-
    findall(H, hypothese_d_appui(K, M, Ai, Ap, H), Hs0), sort(Hs0, Hs).
hypothese_d_appui(K, M, Ai, appui(O, _, _, Lien), H) :-
    lien_s0(Lien, W, S0), categorie(Ai, Cat, T), M:langues(LT, LQ),
    liens_pos(K, LT, LQ, Cat, W, T, Liens), member(l(S0, Lien, HypsK, Extra), Liens),
    (   member(H, HypsK)
    ;   Extra == inventorie, H = hyp(inventaire_non_exhaustif, sens_inventorie(O, W))
    ;   Extra == suppose, H = hyp(lecture_sens, sens_suppose(O, W, T))
    ).
% un appui de nom (§ 6) : les hypothèses de connaissance des chaînes citées, et designation_supposee(O, C, Ks) sauf si la désignation de C
% dans LT est certainement exhaustive (R1 seulement)
hypothese_d_appui(K, M, nom(_, Ks), appui(O, _, _, Lien), H) :-
    nom_de_l_appui(K, M, O, Lien, Nom), K:cle_de_nom(Nom, C), M:langues(LT, LQ),
    liens_nom(K, LT, LQ, C, Ks, Liens), member(l(_, Lien, HypsK, Extra), Liens),
    (   member(H, HypsK)
    ;   Extra == supposee, H = hyp(designation, designation_supposee(O, C, Ks))
    ).
hypothese_d_appui(K, M, Ai, _, H) :- M:langues(_, LQ), hyps_neg(K, M, LQ, Ai, Hs), member(H, Hs).
hypothese_d_appui(K, M, Ai, Ap, H) :- M:langues(LT, _), base(M, Ai, Ap, B), hyps_neg(K, M, LT, B, Hs), member(H, Hs).
hypothese_d_appui(K, M, Ai, Ap, H) :-
    M:langues(LT, _), porteur(M, Ai, Ap, E), M:entite(E, W, _), W \== nom_propre, M:classe(E, R),
    hyps_neg(K, M, LT, type(R, W), Hs), member(H, Hs).
hypothese_d_appui(K, M, role(V, _, _), _, H) :-
    M:langues(LT, _), M:evenement(V, W, _), hyps_neg(K, M, LT, evenement(V, W), Hs), member(H, Hs).

% les hypothèses des négations seulement possibles d'un atome (de langue L) : par lecture (negation_autre_sens) et par
% connaissance (negation_non_etablie, avec ses faits, dont la nature dit s'il y en a un de contesté)
hyps_neg(K, M, L, A, Hs) :- findall(H, hyp_neg(K, M, L, A, H), Hs0), sort(Hs0, Hs).
hyp_neg(K, M, L, A, H) :-
    (   nom_atome(A, Ha)                                    % § 6 : la négation possible d'un nom est de nature designation
    ->  once(appui_(K, M, L, A, negl, _, _)), H = hyp(designation, negation_autre_designation(Ha))
    ;   (   once(appui_(K, M, L, A, negl, _, _)), H = hyp(lecture_sens, negation_autre_sens(L, A))
        ;   appui_(K, M, L, A, negc, _, appui(_, _, _, negation(negc, Faits, _, _, _, _))), nature_faits(K, Faits, Nat),
            H = hyp(Nat, negation_non_etablie(L, A, Faits))
        )
    ).
% l'atome d'un nom, et ce que dit son hypothèse : l'atome lui-même, ou, pour la prémisse d'un appui de nom, nom(R, [C])
nom_atome(nom(R, Ks), nom(R, Ks)).
nom_atome(nom_prem(R, _, C), nom(R, [C])).

categorie(type(_, T), n, T). categorie(genre(T), n, T). categorie(propriete(_, T), a, T).
categorie(evenement(_, T), v, T). categorie(relation(_, T, _), r, T).
% l'assertion de l'appui prise en un sens (au_sens/3 de 0.3) : le nœud S du sens, lu tel quel (noeud(S))
au_sens(type(R, _), S, type(R, noeud(S))). au_sens(propriete(R, _), S, propriete(R, noeud(S))).
au_sens(evenement(V, _), S, evenement(V, noeud(S))). au_sens(relation(R1, _, R2), S, relation(R1, noeud(S), R2)).
au_sens(genre(_), S, genre(noeud(S))).
% les prémisses d'un appui (cycle 7) : l'assertion avec son mot ; l'existence de chaque porteur (le type de son entité
% n'est pas nié : « un homme nommé Pierre ; il n'y a pas d'homme ») ; pour un rôle, son événement (« la femme ne tient
% pas l'enfant » contre le rôle de « la femme tient l'enfant »)
conteste(K, M, Ai, Ap) :- M:langues(LT, _), base(M, Ai, Ap, B), once(appui_(K, M, LT, B, neg, _, _)), !.
conteste(K, M, Ai, Ap) :- porteur(M, Ai, Ap, E), porteur_nie(K, M, E), !.
conteste(K, M, role(V, _, _), _) :-
    M:langues(LT, _), M:evenement(V, W, _), once(appui_(K, M, LT, evenement(V, W), neg, _, _)), !.
porteur(_, Ai, appui(_, E, _, _), E) :- Ai \= genre(_).     % le genre : sa prémisse est sa propre assertion
porteur(M, relation(_, _, _), appui(A, _, _, _), E2) :- M:relation(A, _, _, E2, _).
porteur_nie(K, M, E) :-
    M:langues(LT, _), M:entite(E, W, _), W \== nom_propre, M:classe(E, R), once(appui_(K, M, LT, type(R, W), neg, _, _)).
% l'assertion de l'appui reformée avec son propre mot (langue LT)
base(_, type(R, _), appui(_, _, _, Lien), type(R, W)) :- lien_s0(Lien, W, _).
% la prémisse d'un appui de nom : l'assertion avec son propre nom ; contestée de façon certaine par un nom nié de même forme d'origine
% (§ 6), possiblement par un nom de même clé : nom_prem(R, Nom, C), dont l'hypothèse s'écrit negation_autre_designation(nom(R, [C]))
base(M, nom(R, _), appui(A, _, _, Lien), nom_prem(R, Forme, C)) :-
    lien_nom_cle(Lien, C), M:nom(A, _, Nom, _),
    ( M:nom_sans_titre(A, Court) -> Forme = titre(Nom, Court) ; Forme = Nom ).
base(_, propriete(R, _), appui(_, _, _, Lien), propriete(R, W)) :- lien_s0(Lien, W, _).
base(_, evenement(V, _), appui(_, _, _, Lien), evenement(V, W)) :- lien_s0(Lien, W, _).
base(_, relation(R1, _, R2), appui(_, _, _, Lien), relation(R1, W, R2)) :- lien_s0(Lien, W, _).
base(_, genre(_), appui(_, _, _, Lien), genre(W)) :- lien_s0(Lien, W, _).
lien_nom_cle(designation(C, _, _), C).
lien_nom_cle(designation_chaine(C, _), C).
lien_nom_cle(designation_par_cle(C), C).

union_coherente(P, N, S) :-
    forall(( member(V-X, P), memberchk(V-Y, N) ), X == Y), append(P, N, S0), sort(S0, S).
sous_ensemble(A, B) :- forall(member(X, A), memberchk(X, B)).
minimales(Ss0, Ms) :- sort(Ss0, Ss), findall(S, ( member(S, Ss), \+ ( member(T, Ss), T \== S, sous_ensemble(T, S) ) ), Ms).

% --- Le résultat -----------------------------------------------------------------------------------------------------

% L'échéance (option echeance(T)) couvre la requête entière, mise en forme comprise (comme le faisait temps(S)) ; dépassée,
% le résultat est celui de temps(S) dépassé, même si une solution certifiable vraie avait été trouvée (comportement de
% satisfaire/5 avec temps(S), gardé tel quel ; docs/NOYAU.md, § 4.5).
resoudre(K, M, Id, F0, Opts, Resultat) :-
    interne(F0, F),                               % la désignation relationnelle : forme interne (en-tête)
    poser_langues(M, Opts), poser_preference(M, Opts),
    retractall(M:echeance(_)),
    retractall(M:cert(_)),                        % le module sert à toute la liste : aucune certification de la requête d'avant (Q3)
    ( memberchk(echeance(T), Opts) -> assertz(M:echeance(T)) ; true ),
    catch(( controler_echeance(M), resoudre_(K, M, Id, F, Opts, Resultat) ),
          temps_depasse,
          ( Resultat = resultat(incomplet, [temps_depasse], incomplet), noter_interrompue(K, M, Id, F) )).

% NOYAU 0.4, Q3 : une requête interrompue (échéance, ou budget épuisé sans solution vraie) garde, à part, les preuves des
% solutions sous hypothèses qu'elle avait déjà certifiées. M:cert/1 ne reçoit une solution qu'une fois sa certification
% finie : ces preuves sont complètes, jamais partielles. La mise en forme se fait hors échéance et hors budget (ils sont
% levés dans M : la requête est finie) ; elle ne change pas le résultat, que l'appelant a déjà fixé.
noter_interrompue(K, M, Id, F) :-
    retractall(M:echeance(_)), retractall(M:limite(_)),
    findall(C, ( M:cert(C), C = cert(sous_hypotheses(_), _, _) ), Cs0), sort(Cs0, Cs),
    (   Cs == [] -> true
    ;   regime(F, Rg), maplist(preuve(K, M, Id, Rg), Cs, Ps0), sort(Ps0, Ps),
        assertz(interrompue_(Id, Ps))
    ).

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
        ;   Statut = incomplet, partiel(K, M, F, P), Elements = [P], noter_interrompue(K, M, Id, F)
        )
    ;   Vue = vue(Cert, Cmin, NCmin, Fmin),
        (   statut_certifie(K, M, Id, F, Cert, Statut, Elements) -> true
        ;   Cmin \== [] -> Statut = contradictoire, maplist(contradiction(K, M, F), Cmin, Elements)
        ;   NCmin \== [] -> Statut = non_certifiee, Elements = NCmin
        ;   Fmin \== [] -> Statut = ecartee, maplist(refutation(K, M, F, Id), Fmin, Elements)
        ;   Statut = inconnue, partiel(K, M, F, P), Elements = [P]
        )
    ).

cert_vraie(cert(vraie, _, _)).
statut_certifie(K, M, Id, F, Cert, Statut, Elements) :-
    (   include(cert_vraie, Cert, Vs), Vs \== [] -> Statut = etablie
    ;   Cert \== [] -> Statut = etablie_sous_hypotheses, Vs = Cert
    ),
    regime(F, Rg), maplist(preuve(K, M, Id, Rg), Vs, Ps0), sort(Ps0, Elements).

% un contradictoire, avec sa nature : interne (un même énonciateur des deux côtés) ou documentaire
contradiction(K, M, F, S, contradictoire(S, Nature, Atomes)) :-
    requetes:atomes(F, As),
    findall(E-Qp-Qn, ( member(_-A, As), atome_i(A), lie(A, S, Ai),
                       setof(Q, Ap^appui(K, M, Ai, pos, Q, Ap), Qp), setof(Q, Ap^appui(K, M, Ai, neg, Q, Ap), Qn), externe(A, E) ),
            Atomes),
    ( member(_-Qp-Qn, Atomes), member(Q, Qp), memberchk(Q, Qn) -> Nature = interne ; Nature = documentaire ).

% une réfutation (D31) : sa portée (la substitution partielle qu'elle réfute, jamais la notation ni le document) et ses
% fondements (l'énonciateur de chaque appui négatif d'un atome : auteur ou source citée ; une distinction documentaire
% de K, avec sa source, pour une contrainte)
refutation(K, M, F, Id, S, R) :-
    refutation_(K, M, F, S, R, Js),
    (   Js == [] -> true
    ;   sort(Js, Js1), assertz(refutee_(Id, S, Js1))          % Q-A3 (a) : le relevé, sans effet sur le résultat
    ).

refutation_(K, M, F, S, refutation(S, substitution, Fondements), Js) :-
    requetes:atomes(F, As),
    findall(Q, ( member(_-A, As), atome_i(A), lie(A, S, Ai), appui(K, M, Ai, neg, Q, _) ), Qs),
    findall(documentaire(Src)-J,
            ( member(_-Co, As), requetes:contrainte(Co), requetes:variables(Co, Vs), forall(member(V, Vs), memberchk(V-_, S)),
              contrainte_valeur(K, M, Co, S, X), memberchk(X, [f, b]), Co = meme(X1, Y1), memberchk(X1-A1, S),
              memberchk(Y1-B1, S),
              (   A1 == B1 -> documentee_dans_(K, M, A1, Src, J)
              ;   J = documentaire(_, _, Src, _, _), distinction(K, M, A1, B1, J) ) ),
            DJs),
    findall(texte, ( member(_-Co, As), requetes:contrainte(Co), requetes:variables(Co, Vs), forall(member(V, Vs), memberchk(V-_, S)),
                     contrainte_valeur(K, M, Co, S, X), memberchk(X, [f, b]),
                     ( Co = meme(X1, Y1) -> memberchk(X1-A1, S), memberchk(Y1-B1, S), distinction(K, M, A1, B1, etablie(_))
                     ; true ) ), Ts),
    pairs_keys_values(DJs, Ds, Js0), M:langues(LT, _), findall(justif(LT, J), member(J, Js0), Js),
    append([Qs, Ds, Ts], Fs0), sort(Fs0, Fondements).

regime(F, classement) :- requetes:atomes(F, As), forall(( member(_-A, As), atome_i(A) ), A = genre(_)), !.
regime(_, figuration).

preuve(K, M, Id, Rg, cert(Cl, S, Sel), preuve(Id, [noyau(V), connaissances(Vk), graphe(H), langues(LT, LQ)], Rg, S, Js, Hs)) :-
    version_noyau(V), K:version(Vk), M:empreinte(H), M:langues(LT, LQ),
    findall(C-A, ( member(C-A, Sel), atome_i(A) ), CAs), pairs_values(CAs, As),
    hyps_contraintes(K, M, S, Sel, Hc), entites_citees(K, M, S, Sel, Es), classes_distinctes(K, M, S, Sel, Ds),
    retenus_conjoints(K, M, S, As, Hc, Es, Ds, Choix),      % les mêmes appuis que la certification (lot 4)
    findall(j(C, E, Ap), ( nth1(I, CAs, C-A), nth1(I, Choix, r(_, Ap, _)), externe(A, E) ), Ja),
    findall(j(C, Co, contrainte(J)), ( member(C-Co, Sel), requetes:contrainte(Co),
                                       contrainte_valeur(K, M, Co, S, X), justification(X, J) ), Jc),
    append(Ja, Jc, Js0), sort(Js0, Js),
    ( Cl = sous_hypotheses(Hs) -> true ; Hs = [] ).
justification(v(J), J).
% un meme vrai sous negation_autre_designation(meme(X, Y)) (§ 6) reste une contrainte d'égalité ; l'hypothèse est dans la liste des hypothèses de la preuve
justification(h(negation_autre_designation(meme(_, _))), egalite) :- !.
justification(h(_), hypothese).

% une correspondance partielle : les atomes qui ont un appui positif quelque part
partiel(K, M, F, partiel(Sat, Manq)) :-
    retractall(M:limite(_)), M:langues(_, LQ),
    requetes:atomes(F, As),
    findall(C-A, ( member(C-A, As), atome_i(A), instancier(A, [], Ai, _), once(appui_(K, M, LQ, Ai, pos, _, _)) ), Sat0),
    findall(C-A, ( member(C-A, As), atome_i(A), \+ memberchk(C-A, Sat0) ), Manq0),
    maplist(atome_externe, Sat0, Sat), maplist(atome_externe, Manq0, Manq).
atome_externe(C-A, C-E) :- externe(A, E).

% la vue (solutions_classees/5) rend les atomes de la requête
vue_externe(vue(Cert0, Cmin, NCmin, Fmin), vue(Cert, Cmin, NCmin, Fmin)) :-
    maplist([cert(Cl, S, Sel0), cert(Cl, S, Sel)]>>maplist(selection_externe, Sel0, Sel), Cert0, Cert).
selection_externe(C-A, C-E) :- externe(A, E).

% =================================================================================================================
% Le lien lexical de 0.3, pour les K au format 0.3 (K:sens/3, connaissances_en/fr) : l'option de sûreté X2 du lecteur
% (interpretation.pl : lien_lexical/3) l'appelle par satisfaction:lien_pos/5 et satisfaction:lien_pos_certain/4. Le moteur
% 0.4 ne s'en sert pas ; il disparaîtra avec les K 0.3 (connaissances_{commun,en,fr}.pl, figés).
% =================================================================================================================

sens_conceptuels(K, Cat, W, Ss) :-
    findall(S, K:sens(Cat, W, S), Ss0), sort(Ss0, Ss1), include(integer, Ss1, Is), ( Is \== [] -> Ss = Is ; Ss = Ss1 ).
lien_pos(K, Cat, W, T, chemin(W, Ch)) :- sens_conceptuels(K, Cat, W, Ss), member(S0, Ss), chemin_court(K, sous, S0, T, Ch).
lien_pos_certain(K, Cat, W, T) :-
    sens_conceptuels(K, Cat, W, Ss), Ss \== [], forall(member(S, Ss), once(chemin_court(K, sous, S, T, _))).
chemin_court(K, P, S0, T, Ch) :-
    atteignables(K, P, S0, Ns),
    (   nonvar(T) -> member(T0-Ch0, Ns), T0 == T, !, Ch = Ch0
    ;   member(T-Ch, Ns)
    ).
:- table atteignables/4.
atteignables(K, P, S0, Ns) :-
    list_to_assoc([S0-t], Vus), parcours(K, P, [S0-[S0]], Vus, Ns0), reverse(Ns0, Ns1),
    findall(N-Ch, ( member(N-R, Ns1), reverse(R, Ch) ), Ns).
parcours(_, _, [], _, []).
parcours(K, P, [N-R|File], Vus0, [N-R|Ns]) :-
    findall(S1, pas03(K, P, N, S1), Ss0), list_to_set(Ss0, Ss),
    foldl(voir(R), Ss, Vus0-[], Vus-Nouveaux0), reverse(Nouveaux0, Nouveaux),
    append(File, Nouveaux, File1), parcours(K, P, File1, Vus, Ns).
voir(R, S1, Vus0-Acc, Vus-Acc1) :-
    (   get_assoc(S1, Vus0, _) -> Vus = Vus0, Acc1 = Acc
    ;   put_assoc(S1, Vus0, t, Vus), Acc1 = [S1-[S1|R]|Acc]
    ).
pas03(K, sous, S, S1) :- K:sous(S, S1).
pas03(K, inclus, S, S1) :- K:inclus(S, S1).
