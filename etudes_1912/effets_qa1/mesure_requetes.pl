:- encoding(utf8).
/*  Mesure des effets de Q-A1 (a) sur la couche C (campagne A), 19/12. Brouillon du rôle researcher ; aucune modification du dépôt.
    Usage : LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g main -t halt mesure_requetes.pl -- RACINE_DEPOT DOSSIER_K SORTIE.tsv
      RACINE_DEPOT : le dépôt dont on charge le noyau (satisfaction, verificateur, connaissances_k) ; DOSSIER_K : sortie du constructeur.
    Pour chaque requête (graphes par paire de clés de noms d'individus, formes A à E), une ligne TSV :
      id, statut dans K, nombre d'hypothèses, natures des hypothèses, C_E / C_X / C_C du prototype critere_b5 (preuve `etablie`), statut sous K⁻
      (K privé de ses alias non certains réfutés, même version), verdict du vérificateur sur la preuve de K rejouée sous K⁻.
    Le noyau et le vérificateur sont ceux du dépôt, sans modification. critere_b5.pl est le prototype de l'étude B5 du 19/12 (copie en lecture). */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- initialization(true).

:- dynamic racine/1.
charger_noyau(Racine) :-
    assertz(racine(Racine)),
    atomic_list_concat([Racine, '/oedipamaas/socle/'], S), asserta(user:file_search_path(socle_a, S)),
    atomic_list_concat([Racine, '/oedipamaas/k/'], Kd), asserta(user:file_search_path(k_a, Kd)),
    use_module(socle_a(satisfaction), []), use_module(socle_a(verificateur), []),
    use_module(k_a(connaissances_k), []).

% --- les clés et les noms de surface -------------------------------------------------------------------------------------------------------
% (individu, nom de surface, clé) de la couche C, lus dans le K chargé : designe(fr, Cle, Id) ; le nom de surface est la clé en minuscules (le texte est un graphe d'essai)
cles_touchees(['ALDOVRAND', 'BERENGUER', 'CADOC', 'DAGOBERT', 'ERWAN', 'FAUSTINE', 'GONTRAN', 'HILDEGARDE', 'IVON', 'YSOLINE']).
cles_temoins(['JOVIN', 'KERLAN', 'LANDRY', 'MAELYS', 'NOLWENN', 'PARIS', 'GAUDRIC', 'EVRARD']).
cles_homonymes(['YSOLINE', 'PARIS', 'GAUDRIC', 'EVRARD']).

surface(Cle, S) :- downcase_atom(Cle, S).

% --- les requêtes ------------------------------------------------------------------------------------------------------------------------------
% requete(Id, Forme, K1, K2, Graphe(LT), Formule)
forme(a, [K1], G, F) :- surface(K1, S1), G = [entite(e1, homme, p_1), nom(n1, e1, S1, p_2)], F = nom(v(x), [K1]).
forme(b, [K1, K2], G, F) :- surface(K1, S1), surface(K2, S2),
    G = [entite(e1, homme, p_1), nom(n1, e1, S1, p_2), nom(n2, e1, S2, p_3)], F = et([nom(v(x), [K1]), nom(v(x), [K2])]).
forme(c, [K1, K2], G, F) :- surface(K1, S1), surface(K2, S2),
    G = [entite(e1, homme, p_1), nom(n1, e1, S1, p_2), entite(e2, homme, p_4), nom(n2, e2, S2, p_5), distinct(e1, e2)],
    F = et([nom(v(x), [K1]), nom(v(y), [K2]), distincts(v(x), v(y))]).
forme(d, [K1, K2], G, F) :- surface(K1, S1), surface(K2, S2),
    G = [entite(e1, homme, p_1), nom(n1, e1, S1, p_2), entite(e2, homme, p_4), nom(n2, e2, S2, p_5)],
    F = et([nom(v(x), [K1]), nom(v(y), [K2]), distincts(v(x), v(y))]).
forme(e, [K1, K2], G, F) :- surface(K1, S1), surface(K2, S2),
    G = [entite(e1, homme, p_1), nom(n1, e1, S1, p_2), entite(e2, homme, p_4), nom(n2, e2, S2, p_5)],
    F = et([nom(v(x), [K1]), nom(v(y), [K2]), meme(v(x), v(y))]).

langues(fr-fr). langues(en-en). langues(fr-en). langues(en-fr).

paires(Ks, Hs, Ps) :-
    findall(K1-K2, ( nth1(I, Ks, K1), nth1(J, Ks, K2), I < J ), P0),
    findall(H-H, member(H, Hs), P1), append(P0, P1, Ps).

requete(id(Forme, LT, LQ, Cles, Groupe), LT, LQ, G, F) :-
    cles_touchees(T), cles_temoins(W), cles_homonymes(Hs), append(T, W, Tous),
    langues(LT-LQ),
    (   Forme = a, member(K, Tous), Cles = [K]
    ;   member(Forme, [b, c, d, e]), paires(Tous, Hs, Ps), member(K1-K2, Ps), Cles = [K1, K2] ),
    groupe(Cles, T, Groupe),
    forme(Forme, Cles, G0, F),
    graphe(LT, G0, G).

% touche : toutes les clés sont celles d'individus d'une relation non attestée ; mixte : une partie ; temoin : aucune
groupe(Cles, T, touche) :- forall(member(C, Cles), memberchk(C, T)), !.
groupe(Cles, T, mixte) :- member(C, Cles), memberchk(C, T), !.
groupe(_, _, temoin).

% le graphe de la couche d'essai : t_harnais:graphe_de/3 (texte + doc(LT, inconnu) + qualificatifs + passages), recopié pour ne pas charger le harnais de test
graphe(LT, Fs, G) :-
    findall(A, ( member(F, Fs), identifiant(F, A) ), As),
    findall(Q, ( member(A, As), qualificatif(A, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs), identifiant(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(LT, inconnu)], Fs, Qs, Ps], G).
identifiant(entite(A, _, _), A). identifiant(nom(A, _, _, _), A).
qualificatif(A, polarite(A, pos)). qualificatif(A, modalite(A, affirme)).
qualificatif(A, portee(A, represente)). qualificatif(A, enonciateur(A, auteur)).

% --- K⁻ : un module qui délègue à K sauf pour alias/2 (sans les arêtes réfutées) et fondement/2 de ces alias ------------------------------------
:- dynamic refutees/1.
installer_kmoins :-
    critere_b5:aretes_refutees(connaissances_k, Rs), retractall(refutees(_)), assertz(refutees(Rs)),
    forall(member(N/A, [sens/4, retenu/3, lexique_partiel/1, concept/1, sous/2, inclus/2, exhaustif/1, perimetre/1, version/1,
                        cle_de_nom/2, designe/3, distincts/3]),
           ( functor(H, N, A), assertz(kmoins:(H :- connaissances_k:H)) )),
    assertz(kmoins:(alias(A, B) :- connaissances_k:alias(A, B), \+ mesure_requetes:refutee(A, B))),
    assertz(kmoins:(fondement(F, Fo) :- connaissances_k:fondement(F, Fo), \+ ( F = alias(A, B), mesure_requetes:refutee(A, B) ))).
refutee(A, B) :- refutees(Rs), ( memberchk(A-B, Rs) ; memberchk(B-A, Rs) ), !.

% --- l'exécution -----------------------------------------------------------------------------------------------------------------------------------
premier(K, G, Q, LQ, St, P, Hs) :-
    satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(St, Els, _)),
    (   member(P0, Els), P0 = preuve(_, _, _, _, _, Hs0) -> P = P0, Hs = Hs0 ; P = aucune, Hs = [] ).

natures(Hs, Ns) :- findall(N, member(hyp(N, _), Hs), N0), msort(N0, Ns).

traiter(id(Forme, LT, LQ, Cles, Groupe), G, F, Ligne) :-
    Q = requete(q, F),
    catch(( premier(connaissances_k, G, Q, LQ, St, P, Hs),
            natures(Hs, Ns), length(Hs, NH),
            (   P = preuve(_, _, _, _, _, _) -> catch(critere_b5:critere_b5(connaissances_k, P, d(E, X, C, _)), Er, ( E = erreur(Er), X = '-', C = '-' )) ; E = '-', X = '-', C = '-' ),
            premier(kmoins, G, Q, LQ, StM, _, _),
            (   P = preuve(_, _, _, _, _, _)
            ->  verificateur:vider_memo_graphes, verificateur:verifier(kmoins, G, Q, LQ, P, V0), ( V0 == accepte -> V = accepte ; V = rejete )
            ;   V = '-' ),
            satisfaction:oublier_tables,
            format(atom(Ligne), "~q\t~w\t~w\t~q\t~w\t~w\t~w\t~w\t~w", [Forme-LT-LQ-Cles-Groupe, St, NH, Ns, E, X, C, StM, V]) ),
          Err, format(atom(Ligne), "~q\terreur\t-\t-\t-\t-\t-\t-\t~q", [Forme-LT-LQ-Cles-Groupe, Err])).

main :-
    current_prolog_flag(argv, [Racine, DossierK, Sortie]),
    charger_noyau(Racine), use_module(critere_b5),
    connaissances_k:charger(DossierK),
    installer_kmoins,
    refutees(Rs), format(user_error, "aretes refutees : ~q~n", [Rs]),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
        forall(requete(Id, _LT, _LQ, G, F), ( traiter(Id, G, F, L), format(Out, "~w~n", [L]) )),
        close(Out)).
