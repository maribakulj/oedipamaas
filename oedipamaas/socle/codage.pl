/*  Le codage d'un texte par Iconclass avec le noyau (docs/PLAN_V1.md, C4 et C5) : la couche propre à Iconclass, au-
    dessus du noyau générique (docs/NOYAU.md). Les requêtes sont celles du compilateur des libellés
    (requetes_iconclass.pl), compilées une fois dans BASE/requetes_index.pl (outils/requetes/compiler_tout.pl) :
    requete_compilee(N, Langue, Type, Suffisante, Necessaire, Statut, Raisons, Famille).

    coder(+Langue, +Faits, +Mode, -Resultats)
    coder(+Langue, +Faits, +Mode, +Options, -Resultats)
        Faits : les assertions d'un document (interpretation.pl, ancrage compris) ; Mode : indexe | exhaustif
        Options : k(K) (le module de connaissances 0.4 ; sinon adaptateur_historique, le K historique à l'interface
                  0.4 : docs/NOYAU_0_4.md, § 1.4) ; normaliser(non) (le graphe tel quel) ;
                  budget(N) (par requête) ; echeance(T) (une échéance absolue, l'instant de get_time/1, commune à toutes les
                  requêtes : transmise telle quelle à satisfaire_lot/5, qui la contrôle ; passée, une requête rend
                  resultat(incomplet, [temps_depasse], incomplet), donc un code « incomplet » ; docs/NOYAU.md, § 4.5) ;
                  derivations(oui) (la passe des assertions dérivées par les règles
                  hypothétiques de la normalisation, avec leur provenance : plus bas, lot 3) ;
                  preference(Nom) (la politique de préférence entre preuves admissibles, transmise telle quelle au noyau :
                  satisfaction.pl, docs/POLITIQUE_PREFERENCE.md ; sans elle, historique)
        Resultats : [code(N, Statut, Detail, annexe(Complet, Necessaire))], triés.
          Statut, d'après la condition SUFFISANTE seule :
            etabli          la suffisante est établie, la compilation est « compilee », sa famille de constructions est
                            justifiée (familles_justifiees/1 : C3.3, invariant I3 ; la signature exacte de la suffisante,
                            dans la langue de la requête : I-5, I-4), au moins une preuve est dans le régime d'identité de
                            l'approbation (identite_famille.pl), le vérificateur accepte chaque preuve (Detail : les preuves),
                            et la décision sur les versions linguistiques du libellé est versions_etablies(_)
                            (versions_libelle.pl ; versions_bloquantes/3). Le régime d'identité et le plafond des versions sont
                            deux conditions indépendantes
            etablissable    tout cela, sauf que la famille n'est pas encore justifiée, qu'aucune preuve n'est dans le régime, qu'une
                            version du libellé bloque, ou que la compilation porte une note
                            renforcee(_) (F-28, R4 : une suffisante renforcée est au plus etablissable, même d'une famille
                            justifiée, jusqu'à une qualification indépendante ; renforcement.pl) : un candidat, jamais un code
            candidat        la suffisante est établie, mais la compilation n'est que partielle
                            Pour ces trois statuts, la suffisante est établie sans hypothèse : une preuve qui en porte une est une
                            incohérence du moteur et lève une erreur (R-1 ; exiger_preuves_sans_hypothese/1)
                            Établie, avec ou sans hypothèses (« conditionnel » compris), la suffisante a au moins une preuve : sinon
                            une erreur (CE9 ; exiger_des_preuves/1)
            conditionnel    la suffisante n'est établie que sous hypothèses (distinction, sens, négation possible).
                            NE PAS EXPLOITER AUTOMATIQUEMENT (décision du 27/11). Depuis le lot 4, une hypothèse de
                            sens nomme son occurrence et les lectures d'une solution sont conjointes (une occurrence,
                            un sens : NOYAU § 2) ; mais rien ne dit encore quel sens le texte veut (aucune
                            désambiguïsation : un sens supposé n'est que possible), et les négations seulement
                            possibles ne sont pas confrontées aux sens supposés
            conditionnel_par_derivation  (option derivations(oui) seulement) la suffisante, inconnue sur le graphe, est
                            établie sur le graphe augmenté d'assertions dérivées par des règles hypothétiques
                            (Detail : derivation(Hypotheses, Preuves), plus bas). NE PAS EXPLOITER AUTOMATIQUEMENT
                            Établie sur le graphe augmenté, la suffisante a au moins une preuve : sinon une erreur (CE9 ;
                            exiger_des_preuves/1), jamais un repli vers sans_suffisante
            rejete_par_le_verificateur
            contradictoire  des appuis des deux signes
            non_certifie    vraie selon le graphe, non certifiable
            suffisante_ecartee  des substitutions de la suffisante sont réfutées (Detail : les réfutations, avec leur
                            portée et leurs fondements, D31) : la notation n'est PAS réfutée par là (une condition
                            suffisante réfutée ne dit rien de la notation)
            incomplet       le calcul de la suffisante s'est arrêté (budget, échéance) sans conclusion
            sans_suffisante la suffisante est inconnue ; le code n'est donné que pour sa condition nécessaire
            suffisante_mal_formee  la suffisante n'est pas une requête bien formée (Detail : les erreurs) : un défaut du
                            compilateur, signalé ; une nécessaire mal formée donne Necessaire = mal_formee
          Complet : complet | incomplet : la complétude DÉCISIONNELLE (F-27 ; docs/INTEGRATION_NOYAU.md, « Protocole 1.3 »). Le code
                    est complet si le calcul de ce qui peut changer son statut ou ses preuves s'est terminé : le lot de la
                    SUFFISANTE et la vérification de ses preuves. Le calcul de la nécessaire n'y entre plus (avant F-27, il
                    y entrait : un calcul diagnostique rendait un code incomplet). Il est gardé jusqu'à la sortie (un calcul
                    incomplet ne donne jamais de conclusion négative)
          Necessaire : la condition NÉCESSAIRE, un calcul diagnostique (INV-NEC : elle ne fonde aucun statut) :
                    - le statut du noyau d'un calcul COMPLET : etablie, etablie_sous_hypotheses, contradictoire,
                      non_certifiee, ecartee, inconnue ; une nécessaire écartée réfute des substitutions, jamais la
                      notation pour le document ;
                    - aucune : la requête n'a pas de nécessaire ;
                    - mal_formee : la nécessaire n'est pas une requête bien formée (non calculée : pas une interruption) ;
                    - interrompue(S) : le calcul de la nécessaire s'est arrêté avant la fin (budget, échéance) ; S est le
                      statut atteint : incomplet (aucune conclusion), etablie ou etablie_sous_hypotheses (une conclusion
                      positive trouvée avant l'arrêt). Jamais interrompue d'un autre statut (D32 : un calcul interrompu ne
                      conclut jamais négativement) : domain_error.
        L'ordre des calculs (§ 3.2 de la spécification F-27) : le lot des suffisantes, puis leurs statuts avec la vérification de
        leurs preuves, PUIS le lot des nécessaires. En calcul complet, les résultats sont ceux de l'ordre précédent ; sous échéance,
        la nécessaire ne prend pas le temps de la vérification. Le lot des nécessaires reçoit la même échéance : passée, ses requêtes
        rendent resultat(incomplet, [temps_depasse], incomplet), donc interrompue(incomplet).
        lot_en_cours(-Nature) : decisionnel | diagnostique, la nature du lot que coder/5 fait satisfaire (la commande, qui observe
        les résultats de satisfaire_lot/5, y sépare les requêtes interrompues par l'échéance).
        Un code est donné si la suffisante ou la nécessaire n'est pas inconnue. Les notations sont toutes données, sans
        réduction aux plus précises : l'arbre d'Iconclass est une ascendance documentaire, pas une implication
        (docs/PLAN_V1.md, I11) ; la réduction est une présentation, à part.

    preuves_avant_interruption(-Liste)    (NOYAU 0.4, Q3 ; docs/NOYAU_0_4.md, l. 21-24)
        Liste = [interrompue(Notation, G, Requete, Preuves)] : pour chaque notation dont la suffisante a été interrompue
        (échéance ou budget) après avoir certifié des solutions sous hypothèses, ces preuves (preuve/6) : COMPLÈTES, jamais
        partielles, non vérifiées ; G est le graphe (celui de coder/5, normalisé) et Requete la requête compilée sur lesquels
        elles sont écrites (verificateur:verifier/6 les contrôle sur eux). Elles ne sont pas dans les codes de coder/5, dont le
        statut reste « incomplet » (D32) ; l'appelant les vérifie à part et les rend hors de tout statut. Il s'agit du dernier
        coder/5 : chaque appel de coder/5 repart d'une liste vide (état global, un fil à la fois). [] sans interruption ; seule
        la condition suffisante est suivie (ni la nécessaire, ni la passe derivations(oui)).

    Le graphe est d'abord normalisé par les seules règles certaines de normalisation.pl (aucune à ce jour : le graphe
    est inchangé, lot 2) ; les règles hypothétiques ne servent que dans la passe des dérivations, sans jamais fonder
    un code déductif.

    L'index et sa complétude (docs/PLAN_V1.md, C5.3). Chaque requête (suffisante et nécessaire) est rangée sous une
    clé par clause de sa forme normale disjonctive : un atome lexical de la clause (un nom, sinon un type, un genre, un
    prédicat, une propriété, sinon une relation) ; une clause sans atome lexical est rangée sous « toujours ». Les clés
    d'un graphe sont les noms de ses entités, les clés que K désigne pour les individus que ses noms désignent, ceux-ci clos par alias
    (NOYAU 0.4, § 6 : la chaîne d'un nom va de Dom(LT, C) à Cibles(LQ, Ks) par des alias), et tous les nœuds
    que K atteint depuis chacun de ses mots, de quelque état qu'ils soient, identifiants de concepts (entiers) compris
    (NOYAU 0.4, § 3.1 : les nœuds de Sens(L, Cat, W) et leurs ascendants par sous/2 ; le type T d'une clé mot(T) est
    retenu quand l'un de ses nœuds, Noeuds(L, Cat, T), est atteint, pour une catégorie quelconque).
    Si une clause est satisfaite, son atome-clé a un appui, dont le mot atteint le type de l'atome par K : la clé est
    parmi celles du graphe. Toute requête qui peut être établie est donc essayée ; le mode exhaustif (toutes les
    requêtes) le vérifie (tests/plunit/test_codage.pl : mêmes résultats positifs dans les deux modes).
*/
:- module(codage, [ coder/4, coder/5, indexer/0, preuves_avant_interruption/1, lot_en_cours/1,
                    justifications_des_refutations/2, familles_de_la_politique/1, famille_justifiee/2,
                    famille_de_requete_justifiee/3, famille_de_requete_justifiee/4, famille_couvre/4, versions_bloquantes/3,
                    etats_des_versions_du_code/2, preuves_qui_comptent/5 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(satisfaction).
:- use_module(verificateur).
:- use_module('../k/adaptateur_historique', []).
:- use_module(normalisation, []).
:- use_module(renforcement, []).
:- use_module(requetes, []).
:- use_module(signature_famille, [signature/3, signature_valide/1]).
:- use_module(identite_famille, [paires_libres_de_signature/2, deux_evenements_dans_une_selection/1, preuve_dans_le_regime/3]).
:- use_module(versions_libelle, [etats_des_versions/2, decision_des_versions/5, plafond_des_versions/3]).
:- use_module(connaissances_en, []).
:- use_module(connaissances_fr, []).

% le K par défaut : le K historique à l'interface 0.4 (les deux langues ; ses options de comparaison avec 0.3 sont celles de
% adaptateur_historique:definir_options/1). La langue de la requête est celle du texte : les requêtes sont compilées par langue.
k_de(_, Opts, K) :- ( memberchk(k(K0), Opts) -> K = K0 ; K = adaptateur_historique ).

% --- L'index --------------------------------------------------------------------------------------------------------

% cle(?Cle, ?Langue, ?N) ; Cle : nom(K) | mot(T) | toujours. Les clés sont rangées « à plat », cle_fait(Atome, Genre, Langue, N), le
% nom ou le mot en premier argument : l'index de SWI-Prolog y mène directement, alors qu'un premier argument nom(K) | mot(T) le
% laissait parcourir toutes les clés de la langue. Une clause de cle_fait par clé, dans l'ordre d'indexer/0 : mêmes solutions,
% même ordre (tests/plunit/test_codage_index.pl). cle/3 est la vue de ces faits (une seule clause, posée par indexer/0) :
% retractall(cle(_, _, _)) vide toute la vue, et un retractall partiel (cle(mot(lion), fr, _)) aussi, sans retirer indexe/0 ; seul
% reindexer/0 refait l'index. Aucun appelant ne retire de clé une à une (revue du 23/12).
:- dynamic cle/3, cle_fait/4, indexe/0.

cle_vue(C, L, N) :- var(C), !, cle_fait(A, Genre, L, N), cle_a_plat(C, A, Genre).      % tout l'index, dans son ordre
cle_vue(C, L, N) :- cle_a_plat(C, A, Genre), cle_fait(A, Genre, L, N).

cle_a_plat(toujours, toujours, toujours).
cle_a_plat(nom(K), K, nom).
cle_a_plat(mot(T), T, mot).

indexer :- indexe, !.
indexer :-
    retractall(cle(_, _, _)), retractall(cle_fait(_, _, _, _)),
    forall(( requetes_index:requete_compilee(N, L, _, Qs, Qn, St, _, _), memberchk(St, [compilee, partielle]),
             member(requete(_, F), [Qs, Qn]), cas_dnf(F, As), cle_de_clause(As, C) ),
           ( cle_a_plat(C, A, Genre), assertz(cle_fait(A, Genre, L, N)) )),
    assertz((cle(C1, L1, N1) :- cle_vue(C1, L1, N1))),
    assertz(indexe).
% un index refait (après un changement des requêtes compilées)
reindexer :- retractall(indexe), indexer.

cas_dnf(et(Fs), As) :- !, cas_liste(Fs, As).
cas_dnf(ou(Fs), As) :- !, member(F, Fs), cas_dnf(F, As).
cas_dnf(A, [A]).
cas_liste([], []).
cas_liste([F|Fs], As) :- cas_dnf(F, A1), cas_liste(Fs, A2), append(A1, A2, As).

% la clé d'une clause : un nom (rare), sinon un mot ; une clause sans atome lexical : toujours
cle_de_clause(As, nom(K)) :- member(nom(_, Ks), As), !, member(K, Ks).
cle_de_clause(As, mot(T)) :-
    member(P, [type, genre, evenement, propriete, relation]), member(A, As), cle_mot(P, A, T), !.
cle_de_clause(_, toujours).
cle_mot(type, type(_, T), T).
cle_mot(genre, genre(T), T).
cle_mot(evenement, evenement(_, T), T).
cle_mot(propriete, propriete(_, T), T).
cle_mot(relation, relation(_, T, _), T).

% les clés d'un graphe : ses noms, et les clés Kq telles que designe(LQ, Kq, J) pour un individu J de la fermeture par alias (réflexive, symétrique,
% transitive, comme le noyau) de Dom(LT, C), C étant la clé d'un nom du graphe (NOYAU 0.4, § 6 ; une clé Kq en trop ne coûte qu'une requête essayée),
% et tout ce que K atteint depuis ses mots (NOYAU 0.4, § 3.1) : les nœuds de Sens(L, Cat, W) et leurs ascendants par sous/2
% (entiers compris), puis les types T de l'index dont un nœud de Noeuds(L, Cat, T) est atteint. Une clé mot(T) en trop ne
% coûte qu'une requête essayée ; une clé en moins perdrait un code : l'ensemble est un sur-ensemble de ce que les appuis
% atteignent (toute catégorie, tout chemin de sous/2 ; le mode exhaustif le contrôle).
cles_du_graphe(K, L, G, Cs) :-
    satisfaction:ouvrir_session(K),
    findall(LT, ( LT = L ; member(doc(LT, _), G) ), LTs0), sort(LTs0, LTs),
    findall(nom(C), ( member(nom(_, _, Nom, _), G), K:cle_de_nom(Nom, C0), cles_de_nom_du_graphe(K, L, LTs, C0, Ca), member(C, Ca) ), Cn),
    findall(Cat-W, mot_du_graphe(G, Cat, W), CW0), sort(CW0, CW),
    findall(X, ( member(Cat-W, CW), satisfaction:noeuds_de_type(K, L, Cat, W, S0s), member(S0, S0s), atteint(K, S0, X) ), Xs0),
    sort(Xs0, Xs),
    index_inverse(K, L),                          % une fois par document : la signature de K se calcule à chaque appel
    findall(mot(T), ( member(X, Xs), inv_noeud(K, L, X, T) ), Cm),
    append([[toujours], Cn, Cm], Cs0), sort(Cs0, Cs).
mot_du_graphe(G, n, W) :- member(entite(_, W, _), G), atom(W), W \== nom_propre.
mot_du_graphe(G, a, W) :- member(propriete(_, _, W, _), G), atom(W).
mot_du_graphe(G, v, W) :- member(evenement(_, W, _), G), atom(W).
mot_du_graphe(G, r, W) :- member(relation(_, _, W, _, _), G), atom(W).

% C0 et les clés Kq qui désignent (langue LQ) un individu relié par alias à un individu que C0 désigne (langue du texte parmi LTs) : un K sans designe/3 n'en a aucune
cles_de_nom_du_graphe(K, LQ, LTs, C0, Cs) :-
    (   predicate_property(K:designe(_, _, _), defined)
    ->  findall(I, ( member(LT, LTs), K:designe(LT, C0, I) ), Is0), sort(Is0, Is),
        fermeture(K, Is, Is, Js),
        findall(Kq, ( member(J, Js), K:designe(LQ, Kq, J) ), Kqs)
    ;   Kqs = []
    ),
    sort([C0|Kqs], Cs).
fermeture(K, Front, Vus, Cs) :-
    findall(Y, ( member(X, Front), ( K:alias(X, Y) ; K:alias(Y, X) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    ( Ys == [] -> Cs = Vus ; append(Vus, Ys, Vus1), fermeture(K, Ys, Vus1, Cs) ).

% les nœuds que K atteint par « sous » depuis S (S compris), chacun une fois
atteint(K, S, X) :- atteints(K, [S], [S], Xs), member(X, Xs).
atteints(K, Front, Vus, Xs) :-
    findall(Y, ( member(X, Front), K:sous(X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    ( Ys == [] -> Xs = Vus ; append(Vus, Ys, Vus1), atteints(K, Ys, Vus1, Xs) ).

% les types de l'index dont X est un nœud : l'index inverse (K, langue) -> nœud -> types, construit une fois par K et par
% langue (un fait par couple) et refait quand K change (sa version ou ses prédicats : satisfaction:signature_de_k/2) ou quand l'index change (reindexer/0)
:- dynamic inv_noeud/4, inv_pret/3.      % inv_noeud(K, L, Noeud, T) ; inv_pret(K, L, Signature)
index_inverse(K, L) :-
    must_be(atom, K), must_be(atom, L),                  % le fait inv_pret(K, L, Sig) d'une langue libre vaudrait pour toute langue
    satisfaction:signature_de_k(K, SigK),
    ( predicate_property(cle_fait(_, _, _, _), last_modified_generation(Gi)) -> true ; Gi = 0 ),     % l'index change : les types aussi
    Sig = SigK-Gi,
    (   inv_pret(K, L, Sig) -> true
    ;   retractall(inv_noeud(K, L, _, _)), retractall(inv_pret(K, L, _)),
        findall(T, ( cle(mot(T), L, _) ), Ts0), sort(Ts0, Ts),
        forall(( member(T, Ts), member(Cat, [n, a, v, r]), satisfaction:noeuds_de_type(K, L, Cat, T, Ns), member(N, Ns) ),
               ( inv_noeud(K, L, N, T) -> true ; assertz(inv_noeud(K, L, N, T)) )),
        assertz(inv_pret(K, L, Sig))
    ).

% --- Le codage -------------------------------------------------------------------------------------------------------

coder(L, Fs, Mode, Resultats) :- coder(L, Fs, Mode, [], Resultats).
coder(L, Fs, Mode, Opts, Resultats) :-
    retractall(avant_interruption_(_)), retractall(refutee_justifiee_(_, _, _)),
    indexer, k_de(L, Opts, K),
    ( memberchk(normaliser(non), Opts) -> G = Fs ; normalisation:enrichir(L, Fs, G) ),
    candidates(K, L, G, Mode, Ns),
    ( memberchk(budget(B), Opts) -> Ob0 = [budget(B)] ; Ob0 = [] ),
    ( memberchk(echeance(T), Opts) -> Ob1 = [echeance(T)|Ob0] ; Ob1 = Ob0 ),
    ( memberchk(preference(Pref), Opts) -> Ob = [preference(Pref)|Ob1] ; Ob = Ob1 ),
    codes(K, L, G, Ns, Ob, R1),
    (   memberchk(derivations(oui), Opts) -> sous_derivations(K, L, G, Mode, Ob, R1, Resultats)
    ;   Resultats = R1
    ).

candidates(K, L, G, Mode, Ns) :-
    (   Mode == exhaustif
    ->  findall(N, ( requetes_index:requete_compilee(N, L, _, _, _, St, _, _), memberchk(St, [compilee, partielle]) ),
                Ns0)
    ;   cles_du_graphe(K, L, G, Cs), findall(N, ( member(C, Cs), cle(C, L, N) ), Ns0)
    ),
    sort(Ns0, Ns).

% L'ordre des calculs (F-27, docs/INTEGRATION_NOYAU.md, « Protocole 1.3 ») : (1) le lot des suffisantes ; (2) ce que le noyau garde des
% calculs interrompus ; (3) les statuts des suffisantes, dont la VÉRIFICATION de leurs preuves ; (4) le lot des nécessaires ; (5)
% l'assemblage. La vérification ne dépend que du lot des suffisantes : en calcul complet (aucune échéance), les résultats sont ceux de
% l'ordre précédent (nécessaires avant statuts). Sous échéance, la condition nécessaire (un calcul diagnostique : INV-NEC) ne prend plus
% le temps de la vérification, et ne rend pas inexploitable une conclusion qu'elle ne fonde pas.
codes(K, L, G, Ns, Ob, Resultats) :-
    findall(N-(Qs-Qn), ( member(N, Ns), requetes_index:requete_compilee(N, L, _, Qs, Qn, _, _, _) ), NQs),
    findall(Q, ( member(_-(Q-_), NQs), Q \== aucune ), Suff),
    findall(Q, ( member(_-(_-Q), NQs), Q \== aucune ), Nec),
    satisfaction:satisfaire_lot(K, G, Suff, [langue_requete(L)|Ob], Rs),
    noter_avant_interruption(G, NQs),                  % tout de suite : le lot suivant efface ce que le noyau garde
    noter_justifications_des_refutations,              % Q-A3 (a) : idem
    findall(N-s(Statut, Detail, Cs), ( member(N-_, NQs), suffisante_du_code(K, G, L, N, Rs, Statut, Detail, Cs) ), Ss),
    lot_necessaires(K, G, Nec, [langue_requete(L)|Ob], Rn),
    findall(Code, ( member(N-_, NQs), memberchk(N-S, Ss), code(L, N, S, Rn, Code) ), Resultats0),
    sort(Resultats0, Resultats).

% --- Le lot des nécessaires : un calcul diagnostique ----------------------------------------------------------------------------
% lot_en_cours(-Nature) : decisionnel | diagnostique : la nature du lot que codage:coder/5 fait satisfaire en ce moment (la commande,
% qui observe les résultats de satisfaire_lot/5, y distingue les requêtes interrompues par l'échéance : oedipamaas.pl, noter_retards/2).
% Tout lot hors du lot des nécessaires est décisionnel (suffisantes, dérivations) ; la marque est retirée au retour du lot, même par
% une exception (l'échéance de la lecture, la garde).
:- dynamic lot_diagnostique_/0.
lot_en_cours(Nature) :- ( lot_diagnostique_ -> Nature = diagnostique ; Nature = decisionnel ).

lot_necessaires(K, G, Qs, Opts, Rs) :-
    setup_call_cleanup(assertz(lot_diagnostique_),
                       satisfaction:satisfaire_lot(K, G, Qs, Opts, Rs),
                       retractall(lot_diagnostique_)).

% la suffisante d'une notation : son statut (avec la vérification de ses preuves) et la complétude de son calcul
suffisante_du_code(K, G, L, N, Rs, Statut, Detail, Cs) :-
    requetes_index:requete_compilee(N, L, _, Qs, _, St, Rc, Fa),
    ( Qs \== aucune, memberchk(N-Res0, Rs) -> true ; Res0 = resultat(inconnue, [], complet) ),
    % une requête mal formée est une erreur du compilateur : elle est dite, jamais perdue en silence (audit final)
    ( Res0 = mal_formee(Es) -> Res = resultat(mal_formee, Es, complet) ; Res = Res0 ),
    Res = resultat(Ss, Els, Cs),
    must_be(oneof([complet, incomplet]), Cs),
    statut_plafonne(K, G, L, Qs, St, Fa, Ss, Els, Rc, Statut, Detail).          % R4 bis (F-28) : la règle de statut, plafond compris

% --- Les preuves trouvées avant une interruption (NOYAU 0.4, Q3) ------------------------------------------------------------

:- dynamic avant_interruption_/1.            % avant_interruption_(interrompue(Notation, G, Requete, Preuves))

preuves_avant_interruption(Liste) :- findall(I, avant_interruption_(I), Liste).

% ce que satisfaction:preuves_interrompues/1 garde du lot de suffisantes qui vient de finir : par requête (son identifiant est
% celui de la notation, comme pour les résultats), ses preuves complètes sous hypothèses ; chacune avec la requête qu'elle
% prouve, pour que la vérification les retrouve
noter_avant_interruption(G, NQs) :-
    satisfaction:preuves_interrompues(Pis),
    forall(member(N-Ps, Pis),
           (   memberchk(N-(Qs-_), NQs), Qs \== aucune
           ->  assertz(avant_interruption_(interrompue(N, G, Qs, Ps)))
           ;   throw(error(erreur_interne(preuves_interrompues_sans_requete(N)), _))
           )).

% --- Les justifications documentaires des réfutations (Q-A3 (a), 19/12 ; docs/NOYAU_0_4.md, § 7) ------------------------------------
% justifications_des_refutations(+Notation, -Liste) : Liste = [S-[justif(LT, J)]] : pour chaque substitution S réfutée de la suffisante de la
% notation (statut suffisante_ecartee) dont un fondement est documentaire(_), les justifications des contraintes `meme` réfutées
% documentairement (satisfaction:justifications_des_refutations/1), du dernier coder/5. Liste vide si aucune : sortie_noyau.pl en tire les
% postulats ; une réfutation à fondement documentaire sans justification relevée y est une erreur (jamais une liste vide en silence).
:- dynamic refutee_justifiee_/3.             % refutee_justifiee_(Notation, Substitution, Justifications)

noter_justifications_des_refutations :-
    satisfaction:justifications_des_refutations(Liste),
    forall(( member(N-Ss, Liste), member(S-Js, Ss) ), assertz(refutee_justifiee_(N, S, Js))).

justifications_des_refutations(N, Liste) :-
    findall(S-Js, refutee_justifiee_(N, S, Js), Liste0), sort(Liste0, Liste).

% --- Les assertions dérivées (lot 3) ----------------------------------------------------------------------------------
%
% Option derivations(oui) : les règles hypothétiques de la normalisation (normalisation:deriver/3) ajoutent au graphe
% des assertions dont la provenance est gardée. Elles ne sont jamais des prémisses déductives : le codage déductif est
% celui du graphe sans elles (ci-dessus), inchangé ; une notation dont la suffisante n'y est qu'inconnue
% (sans_suffisante, ou pas même candidate) et qui est établie sur le graphe augmenté devient
%     code(N, conditionnel_par_derivation, derivation(Hypotheses, Preuves), annexe(Complet, Necessaire))
%   Hypotheses  [derivation(Fait, Regle, hypothetique, Sources)] : les assertions dérivées que demandent les preuves,
%               avec les dérivations de leurs sources dérivées (normalisation:derivations_requises/3) ; la conclusion
%               vaut si chacune est vraie
%   Preuves     les preuves du noyau sur le graphe d'origine augmenté de ces seules hypothèses (leur empreinte est
%               celle de ce graphe), acceptées par le vérificateur ; si les hypothèses tirées des preuves ne suffisent
%               pas (un appui dérivé que les preuves ne citent pas), toutes les dérivations sont prises, et la
%               liste le dit : derivation(toutes(Hypotheses), Preuves)
%   Complet     celui de la suffisante sur le graphe augmenté (complétude décisionnelle : F-27, § 3.3)
%   Necessaire  celle du graphe d'origine, au sens de l'annexe de coder/5 (calcul diagnostique)
% NE PAS EXPLOITER AUTOMATIQUEMENT : une lecture hypothétique du texte (docs/QUALIFICATION_NOYAU.md, § 10, L3).
% Une notation que le graphe d'origine dit contradictoire, écartée, non certifiée ou incomplète n'est jamais reprise
% (une assertion ajoutée peut retirer une négation : une entité niée cesse d'être « nue », NOYAU § 1).
sous_derivations(K, L, G0, Mode, Ob, R1, Resultats) :-
    normalisation:deriver(L, G0, Ds0),
    include(hypothetique, Ds0, Ds),
    findall(F, member(derivation(F, _, _, _), Ds), Fs0), append(G0, Fs0, Gd0), sort(Gd0, Gd), msort(G0, G0s),
    (   Gd == G0s -> Resultats = R1
    ;   candidates(K, L, Gd, Mode, Nd),
        findall(N, ( member(N, Nd), \+ ( member(code(N, S, _, _), R1), S \== sans_suffisante ) ), Ns),
        findall(N-Q, ( member(N, Ns), requetes_index:requete_compilee(N, L, _, Q, _, _, _, _), Q \== aucune ), NQs),
        pairs_values(NQs, Qs), satisfaction:satisfaire_lot(K, Gd, Qs, [langue_requete(L)|Ob], Rd),
        findall(N, ( member(N-Q, NQs), memberchk(N-resultat(St, _, _), Rd), memberchk(St, [etablie, etablie_sous_hypotheses]) ),
                Nouveaux),
        findall(C, ( member(N, Nouveaux), code_derive(K, L, G0, Gd, Ds, Ob, R1, Rd, N, C) ), Cs),
        findall(N, member(code(N, _, _, _), Cs), Ncs),
        exclude(code_de(Ncs), R1, R1b),
        append(R1b, Cs, R2), sort(R2, Resultats)
    ).

hypothetique(derivation(_, _, hypothetique, _)).
code_de(Ns, code(N, _, _, _)) :- memberchk(N, Ns).

code_derive(K, L, G0, Gd, Ds, Ob, R1, Rd, N, code(N, conditionnel_par_derivation, Detail, annexe(Complet, Necessaire))) :-
    requetes_index:requete_compilee(N, L, _, Q, Qn, _, _, _),
    memberchk(N-resultat(_, Ps0, _), Rd),
    hypotheses_des_preuves(Ds, Ps0, Hs),
    findall(F, member(derivation(F, _, _, _), Hs), Fh), append(G0, Fh, G10), sort(G10, G1),
    (   etablie_verifiee(K, L, G1, Q, Ob, Ps, C1) -> Detail = derivation(Hs, Ps)
    ;   etablie_verifiee(K, L, Gd, Q, Ob, Ps, C1) -> Detail = derivation(toutes(Ds), Ps)
    ),
    % la nécessaire est celle du graphe d'origine (son calcul est diagnostique : il vient après la vérification des preuves ci-dessus) ;
    % Complet est celui de la suffisante sur le graphe augmenté seulement
    (   memberchk(code(N, _, _, annexe(_, Necessaire)), R1) -> true
    ;   Qn == aucune -> Necessaire = aucune
    ;   lot_necessaires(K, G0, [Qn], [langue_requete(L)|Ob], [_-Rn]), necessaire_annexe(Qn, Rn, Necessaire)
    ),
    ( C1 == incomplet -> Complet = incomplet ; Complet = complet ).

% etablie_verifiee(+K, +L, +G, +Q, +Ob, -Preuves, -Completude) : la suffisante est établie sur G et le vérificateur accepte chaque preuve.
% Établie sans preuve, elle lève une erreur avant la vérification (CE9) : un échec laisserait la notation sans_suffisante en silence.
etablie_verifiee(K, L, G, Q, Ob, Ps, C) :-
    satisfaction:satisfaire(K, G, Q, [langue_requete(L)|Ob], resultat(St, Ps, C)), memberchk(St, [etablie, etablie_sous_hypotheses]),
    exiger_des_preuves(Ps),
    forall(member(P, Ps), verifier(K, G, Q, L, P, accepte)).

% les dérivations que citent les preuves : un fait dérivé dont l'identifiant (le premier argument ; un rôle : le rôle
% lui-même ; une coréférence : l'une de ses entités) est cité par une justification ou par σ, et ses sources dérivées
hypotheses_des_preuves(Ds, Ps, Hs) :-
    findall(X, ( member(preuve(_, _, _, S, Js, _), Ps), member(T, [S, Js]), sous_terme(X, T), atomic(X) ), Ids0),
    sort(Ids0, Ids),
    findall(F, ( member(derivation(F, _, _, _), Ds), cite(F, Ps, Ids) ), Fs0), sort(Fs0, Fs),
    normalisation:derivations_requises(Ds, Fs, Hs).
cite(role(V, R, X), Ps, _) :- !, member(preuve(_, _, _, _, Js, _), Ps), sous_terme(T, Js), T == role(V, R, X), !.
cite(coref(A, B), _, Ids) :- !, ( ord_memberchk(A, Ids) ; ord_memberchk(B, Ids) ), !.
cite(F, _, Ids) :- arg(1, F, A), ord_memberchk(A, Ids).
sous_terme(X, X).
sous_terme(X, T) :- compound(T), arg(_, T, A), sous_terme(X, A).

% le code d'une notation : la suffisante et la nécessaire, chacune pour elle-même. Complet : la complétude DÉCISIONNELLE (le calcul de la
% suffisante et la vérification de ses preuves), jamais celle de la nécessaire, qui se lit dans Necessaire (F-27).
code(L, N, s(Statut, Detail, Cs), Rn, code(N, Statut, Detail, annexe(Complet, Necessaire))) :-
    requetes_index:requete_compilee(N, L, _, _, Qn, _, _, _),
    (   Qn == aucune -> Ren = aucune
    ;   memberchk(N-Ren, Rn) -> true
    ;   throw(error(erreur_interne(necessaire_sans_resultat(N)), _))
    ),
    necessaire_annexe(Qn, Ren, Necessaire),
    ( Cs == incomplet -> Complet = incomplet ; Complet = complet ),
    ( Statut \== sans_suffisante -> true ; \+ memberchk(Necessaire, [aucune, inconnue]) ).

% necessaire_annexe(+Requete, +Resultat, -Necessaire) : la nécessaire de l'annexe : le statut du noyau d'un calcul complet, aucune (pas de
% requête), mal_formee (non calculée : une erreur du compilateur, pas une interruption), ou interrompue(S) quand le calcul s'est arrêté
% avant la fin, S étant le statut atteint (incomplet, ou une conclusion positive trouvée avant l'arrêt : D32, jamais une négative)
necessaire_annexe(aucune, _, aucune) :- !.
necessaire_annexe(_, mal_formee(_), mal_formee) :- !.
necessaire_annexe(_, resultat(S, _, complet), S) :- !,
    (   memberchk(S, [etablie, etablie_sous_hypotheses, contradictoire, non_certifiee, ecartee, inconnue]) -> true
    ;   domain_error(statut_de_la_necessaire_calculee, S)
    ).
necessaire_annexe(_, resultat(S, _, incomplet), interrompue(S)) :- !,
    (   memberchk(S, [incomplet, etablie, etablie_sous_hypotheses]) -> true
    ;   domain_error(statut_de_la_necessaire_interrompue, S)
    ).
necessaire_annexe(_, R, _) :- domain_error(resultat_de_la_necessaire, R).

% R4 et R4 bis (F-28, docs/RENFORCEMENT_SUFFISANTE.md) : LA règle de statut d'un code est statut_plafonne/11, que tout outil qui calcule un statut
% à partir d'une compilation appelle avec les raisons de celle-ci (code/7 ; outils/croise/croiser.pl, outils/bancs/mesurer_moteur.pl).
% statut/10 est le statut avant le plafond : on ne l'appelle pas seul.
% Raisons : la liste des raisons de la compilation, des termes (index) ou des chaînes (sorties JSON : COMPILEES.json, mesures) ;
% ce n'est pas une liste : erreur de type (jamais un plafond qui s'abstient en silence).
statut_plafonne(K, G, L, Q, St, Fa, Ss, Els, Raisons, Statut, Detail) :-
    must_be(list, Raisons),
    statut(K, G, L, Q, St, Fa, Ss, Els, Statut0, Detail),
    plafond_de_renforcement(Raisons, Statut0, Statut1),
    plafond_des_versions_du_code(L, Q, Fa, Statut1, Statut).

% Les versions du libellé (versions_libelle.pl, § 1.4) : après le plafond de renforcement, seul un statut etabli est examiné (il n'en naît
% qu'ici : statut/10). La notation est l'identifiant de la requête (celui des résultats du noyau), LQ sa langue, Type celui de sa famille.
plafond_des_versions_du_code(LQ, Requete, Famille, etabli, Statut) :- !,
    exiger_etat_du_registre,
    decision_de_la_requete(LQ, Requete, Famille, Decision),
    plafond_des_versions(Decision, etabli, Statut).
plafond_des_versions_du_code(_, _, _, Statut, Statut).

decision_de_la_requete(LQ, requete(N, F), Type/_/_, Decision) :-
    decision_des_versions(N, LQ, Type, requete(N, F), Decision).

% versions_bloquantes(+Notation, +LQ, -Bloquantes) : pour un code dont la famille est justifiée dans LQ, les versions [L-Etat] qui interdisent
% « etabli » (versions_libelle:decision_des_versions/5) ; [] quand la décision est versions_etablies(_). La requête et sa famille sont celles de
% l'index. Sans ligne d'index ou sans famille justifiée : une erreur (l'appelant a déjà constaté la justification). État du registre inconnu : une
% erreur (exiger_etat_du_registre/0).
versions_bloquantes(N, LQ, Bloquantes) :-
    exiger_etat_du_registre,
    (   requetes_index:requete_compilee(N, LQ, _, Qs, _, _, _, Famille),
        famille_de_requete_justifiee(Famille, Qs, LQ)
    ->  true
    ;   throw(error(erreur_interne(versions_d_un_code_sans_famille_justifiee(N, LQ)), context(codage:versions_bloquantes/3, _)))
    ),
    decision_de_la_requete(LQ, Qs, Famille, Decision),
    (   Decision = versions_non_etablies(Bloquantes) -> true
    ;   Decision = versions_etablies(_), Bloquantes = []
    ).

% etats_des_versions_du_code(+Notation, -Etats) : l'état de chaque version du libellé (versions_libelle:etats_des_versions/2), tel que la
% sortie le dit d'un code ; comme pour le statut, l'état du registre des défauts doit être connu (sinon « aucun défaut lu » le tiendrait lieu)
etats_des_versions_du_code(N, Etats) :-
    exiger_etat_du_registre,
    etats_des_versions(N, Etats).

% plafond_de_renforcement(+Raisons, +Statut0, -Statut) : une compilation « compilee » dont les raisons portent une note renforcee(_) donne au
% plus etablissable, même si sa famille est justifiée. Seul etabli est plafonné (statut/10 ne le rend que pour St == compilee) ;
% tous les autres statuts suivent leurs règles, inchangées. Le passage à etabli demandera une qualification indépendante.
% La note est lue par renforcement:part_compilee/2, comme les comptes et la raison d'exploitabilité : une note mal formée (§ 5 ter), en terme
% comme en chaîne, lève domain_error(note_renforcee, _), quel que soit le statut : jamais un plafond qui s'abstient en silence.
% Prédicat pur : les tests l'appellent sans base (codage:plafond_de_renforcement/3).
plafond_de_renforcement(Raisons, Statut0, Statut) :-
    must_be(list, Raisons),
    renforcement:part_compilee(Raisons, Part),
    (   Statut0 == etabli, Part = renforcee(_)
    ->  Statut = etablissable
    ;   Statut = Statut0
    ).

statut(K, G, L, Q, St, Fa, etablie, Ps, Statut, Ps) :- !,
    exiger_des_preuves(Ps),
    exiger_preuves_sans_hypothese(Ps),
    (   St == compilee -> statut_compile(K, G, L, Q, Fa, Ps, Statut)
    ;   forall(member(P, Ps), verifier(K, G, Q, L, P, accepte)) -> Statut = candidat
    ;   Statut = rejete_par_le_verificateur
    ).
% une conclusion sous hypothèses : conditionnelle, jamais un code établi
statut(K, G, L, Q, _, _, etablie_sous_hypotheses, Ps, Statut, Ps) :- !,
    exiger_des_preuves(Ps),
    ( forall(member(P, Ps), verifier(K, G, Q, L, P, accepte)) -> Statut = conditionnel ; Statut = rejete_par_le_verificateur ).
statut(_, _, _, _, _, _, contradictoire, D, contradictoire, D) :- !.
statut(_, _, _, _, _, _, non_certifiee, D, non_certifie, D) :- !.
statut(_, _, _, _, _, _, ecartee, D, suffisante_ecartee, D) :- !.
statut(_, _, _, _, _, _, incomplet, D, incomplet, D) :- !.
statut(_, _, _, _, _, _, inconnue, _, sans_suffisante, []).
statut(_, _, _, _, _, _, mal_formee, Es, suffisante_mal_formee, Es).

% statut_compile(+K, +G, +L, +Q, +Famille, +Preuves, -Statut) : sous « etablie » et « compilee ». Famille approuvée sous classes_distinctes
% (1.10, W1) : seules les preuves dans le régime d'identité décident du statut ; une preuve hors régime ne compense rien et ne retire rien.
% Chaque preuve est quand même vérifiée : la sortie montre son verdict. Sans preuve dans le régime : etablissable. Sinon (aucune
% approbation, sans_objet, coreference_comprise) : toutes les preuves comptent, comme avant le régime.
statut_compile(K, G, L, Q, Fa, Ps, Statut) :-
    famille_de_requete_justifiee(Fa, Q, L, classes_distinctes), !,
    preuves_qui_comptent(Fa, Q, L, Ps, Comptent),
    exclude(acceptee(K, G, Q, L), Ps, Refusees),
    (   Comptent == [] -> Statut = etablissable
    ;   member(P, Comptent), member(R, Refusees), R == P -> Statut = rejete_par_le_verificateur
    ;   Statut = etabli
    ).
statut_compile(K, G, L, Q, Fa, Ps, Statut) :-
    (   \+ forall(member(P, Ps), verifier(K, G, Q, L, P, accepte)) -> Statut = rejete_par_le_verificateur
    ;   famille_couvre(Fa, Q, L, Ps) -> Statut = etabli
    ;   Statut = etablissable
    ).
acceptee(K, G, Q, L, P) :- verifier(K, G, Q, L, P, accepte).

% exiger_des_preuves(+Preuves) (CE9, v0.3.1) : sous « etablie » et « etablie_sous_hypotheses », les preuves sont une liste non vide. Une
% vérification vraie à vide ne certifie rien : une liste vide est une incohérence du moteur, une non-liste une erreur de type.
% Appelé par statut/10 et par etablie_verifiee/7 (voie conditionnel_par_derivation).
exiger_des_preuves(Preuves) :-
    must_be(list, Preuves),
    (   Preuves == []
    ->  throw(error(erreur_interne(etablie_sans_preuve), context(codage:exiger_des_preuves/1, _)))
    ;   true
    ).

% exiger_preuves_sans_hypothese(+Preuves) (R-1) : sous le statut « etablie », aucune preuve ne porte d'hypothèse. Contrôle fait ici, sur
% le terme preuve/6 (son dernier argument), sans s'en remettre au moteur : une hypothèse sous ce statut est une incohérence du moteur,
% une erreur explicite, jamais un repli vers « conditionnel ». Une preuve d'une autre forme n'est pas de son ressort : le vérificateur
% la rejette.
exiger_preuves_sans_hypothese(Preuves) :-
    (   member(preuve(Id, _, _, _, _, Hs), Preuves), Hs \== []
    ->  throw(error(erreur_interne(etablie_avec_hypotheses(Id, Hs)), context(codage:statut/10, _)))
    ;   true
    ).

% exiger_etat_du_registre : avant d'examiner un « etabli », l'état du registre des défauts de la base est connu : le registre est chargé, ou son
% absence est déclarée (base sans_registre : fidelite:registre_absent_declare/0 ; fidelite:charger_registre_de_la_base/1 fait l'un ou l'autre).
% Sinon « aucun défaut lu » ne dirait pas qu'il n'y en a aucun : un libellé contredit pourrait être établi. Erreur, jamais un repli.
exiger_etat_du_registre :-
    (   etat_du_registre_connu -> true
    ;   throw(error(existence_error(etat_du_registre_des_defauts, registre_des_defauts),
                    context(codage:exiger_etat_du_registre/0,
                            'registre des défauts ni chargé ni déclaré absent (fidelite:charger_registre_de_la_base/1) : la politique des familles doit être posée avant charger_noyau')))
    ).

etat_du_registre_connu :-
    predicate_property(defauts_ressource:defaut_ressource(_, _, _, _), defined),
    predicate_property(defauts_ressource:version_registre(_, _), defined),
    defauts_ressource:version_registre(_, _),
    !.
etat_du_registre_connu :-
    predicate_property(fidelite:registre_absent_declare, defined),
    fidelite:registre_absent_declare.

% les familles de constructions dont la suffisance est justifiée (C3.3 : un échantillon jugé par famille, borne
% supérieure de Wilson du taux de requêtes trop faibles ≤ 5 %) ; aucune ne l'est à ce jour. La politique : chaque clause de
% familles_justifiees/1 est une liste d'entrées famille_justifiee(Sig, LQ) ou famille_justifiee(Sig, LQ, Regime), Sig la forme écrite
% (chaîne) de la signature exacte (signature_famille.pl, I-5), LQ la langue de la requête (tout atome : pas de liste close ; une
% approbation ne vaut que dans sa langue, I-4). Le régime d'identité (protocole 1.10 ; identite_famille.pl) : l'arité 2 n'est admise que
% pour une signature sans paire libre ; l'arité 3, exigée sinon, dit classes_distinctes (l'approbation ne couvre que les preuves qui
% placent les deux membres de chaque paire libre sur des classes différentes) ou coreference_comprise (toutes les preuves). Une
% signature à paire libre coargumentale n'est approuvable sous aucun régime ; de même une signature dont une sélection porte deux
% événements non identifiés (1.10, W3 : deux événements de la requête peuvent tomber sur un seul du graphe, et rien ne le dit).
:- dynamic familles_justifiees/1.

% familles_de_la_politique(-Entrees) : les entrées, triées ; une entrée d'une autre forme (dont l'ancienne, Type/NA/Formes), dont la
% chaîne n'est pas une signature canonique (elle n'approuverait jamais rien), ou dont le régime ne convient pas à sa signature, est une
% erreur, jamais ignorée ; de même deux régimes pour un même (Sig, LQ)
familles_de_la_politique(Entrees) :-
    findall(Fs, familles_justifiees(Fs), Listes),
    maplist(must_be(list), Listes),
    append(Listes, Es),
    maplist(controler_entree, Es),
    sort(Es, Entrees),
    controler_un_seul_regime(Entrees).
controler_entree(E) :-
    (   forme_d_entree(E, Sig, _, Ecrit) -> true ; domain_error(famille_justifiee, E) ),
    ( signature_valide(Sig) -> true ; domain_error(signature_de_famille, E) ),
    (   Ecrit == sans_regime -> true
    ;   Ecrit = regime(R), ( R == classes_distinctes ; R == coreference_comprise ) -> true
    ;   domain_error(regime_d_identite_connu, E)
    ),
    paires_libres_de_signature(Sig, Paires),
    (   memberchk(paire(_, _, coargumentale), Paires)
    ->  domain_error(famille_a_distinction_coargumentale_representee, E)
    ;   deux_evenements_dans_une_selection(Sig)                  % W3 : les deux événements peuvent tomber sur un seul
    ->  domain_error(famille_a_deux_evenements_refusee, E)
    ;   Paires == [], Ecrit \== sans_regime
    ->  domain_error(famille_a_regime_refuse_sans_paire_libre, E)
    ;   Paires \== [], Ecrit == sans_regime
    ->  domain_error(famille_a_regime_exige_par_les_paires_libres, E)
    ;   true
    ).
% Ecrit : sans_regime (arité 2) ou regime(R), R le terme écrit dans l'entrée (arité 3) : un atome quelconque écrit à la place du régime
% n'est jamais confondu avec l'absence de régime
forme_d_entree(E, Sig, LQ, Ecrit) :-
    nonvar(E),
    (   E = famille_justifiee(Sig, LQ) -> Ecrit = sans_regime ; E = famille_justifiee(Sig, LQ, R), nonvar(R), Ecrit = regime(R) ),
    string(Sig), atom(LQ).
controler_un_seul_regime(Entrees) :-
    (   member(famille_justifiee(Sig, LQ, R1), Entrees), member(famille_justifiee(Sig2, LQ2, R2), Entrees),
        Sig == Sig2, LQ == LQ2, R1 @< R2
    ->  domain_error(famille_a_un_seul_regime, famille_justifiee(Sig, LQ, R1-R2))
    ;   true
    ).

% le régime d'une entrée : sans_objet pour l'arité 2
regime_approuve(Entrees, Sig, LQ, Regime) :-
    (   memberchk(famille_justifiee(Sig, LQ), Entrees) -> Regime = sans_objet
    ;   memberchk(famille_justifiee(Sig, LQ, Regime0), Entrees) -> Regime = Regime0
    ).

famille_justifiee(Sig, LQ) :- familles_de_la_politique(Es), regime_approuve(Es, Sig, LQ, _).

% famille_couvre(+Famille, +Requete, +LQ, +Preuves) : la règle d'approbation (A.3), écrite une fois : la signature de la suffisante est
% approuvée dans la langue de la requête ET, sous classes_distinctes, au moins une preuve est dans le régime d'identité ; sous sans_objet et
% coreference_comprise toute preuve y est (rien à contrôler : le statut etabli exige par ailleurs des preuves, exiger_des_preuves/1). Elle
% sert au statut et à la raison d'exploitabilité (sortie_noyau.pl)
famille_couvre(Famille, Requete, LQ, Preuves) :-
    famille_de_requete_justifiee(Famille, Requete, LQ, Regime),
    regime_couvre(Regime, Requete, Preuves).
regime_couvre(sans_objet, _, _).
regime_couvre(coreference_comprise, _, _).
regime_couvre(classes_distinctes, Requete, Preuves) :-
    preuves_du_regime(Requete, Preuves, [_|_]).
preuves_du_regime(requete(_, F), Preuves, Dans) :-
    include(preuve_dans_le_regime(classes_distinctes, F), Preuves, Dans).

% preuves_qui_comptent(+Famille, +Requete, +LQ, +Preuves, -Comptent) (1.10, W1) : les preuves que lit toute condition menant à « etabli »,
% « exploitable » ou « certifie » : sous une approbation classes_distinctes, celles du régime d'identité ; sinon toutes. Le statut
% (statut_compile/7) et l'exploitabilité (sortie_noyau.pl : clôture postulée, alias réfutés, vérification interrompue) l'appellent.
preuves_qui_comptent(Famille, Requete, LQ, Preuves, Comptent) :-
    (   famille_de_requete_justifiee(Famille, Requete, LQ, classes_distinctes) -> preuves_du_regime(Requete, Preuves, Comptent)
    ;   Comptent = Preuves
    ).

% famille_de_requete_justifiee(+Famille, +Requete, +LQ[, -Regime]) : la signature exacte de la suffisante est-elle approuvée dans la langue
% de la requête (et sous quel régime : sans_objet, classes_distinctes, coreference_comprise) ? Famille (Type/NA/Formes, de l'index) donne le type du libellé. Sans suffisante, pour une requête mal formée (elle n'a
% pas de signature et la compilation la dit invalide) ou pour la famille « reference » (les requêtes de référence de outils/croise/ :
% jamais justifiées), non. La signature n'est calculée et LQ n'est contrôlé que si la politique n'est pas vide (liste vide : échec sans
% contrôle). LQ est alors un atome (une langue non liée s'unifierait à toute langue approuvée).
famille_de_requete_justifiee(Famille, Requete, LQ) :- famille_de_requete_justifiee(Famille, Requete, LQ, _).
famille_de_requete_justifiee(Famille, Requete, LQ, Regime) :-
    familles_de_la_politique(Es), Es \== [],
    must_be(atom, LQ),
    Famille \== reference,
    Requete \== aucune,
    ( Requete = requete(_, _) -> true ; type_error(requete, Requete) ),
    requetes:bien_formee(Requete, []),
    ( Famille = Type/_/_ -> true ; domain_error(famille_de_requete, Famille) ),
    signature(Type, Requete, Sig),
    regime_approuve(Es, Sig, LQ, Regime).
