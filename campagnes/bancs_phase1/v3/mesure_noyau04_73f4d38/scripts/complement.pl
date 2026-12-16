/*  Appoint de mesure pour la qualification empirique de NOYAU 0.4 (docs/NOYAU_0_4.md, § 9), hors du dépôt.

    Les mesures du § 9 que outils/bancs/mesurer_moteur.pl ne rend pas : la première preuve et ses hypothèses (pas seulement
    l'union des natures de toutes les preuves), les faits non certains de ces hypothèses avec leur fondement (K:fondement/2),
    le nombre d'occurrences de mots ayant au moins un sens/4, et, pour un statut « inconnue », les éléments qui servent à
    attribuer chaque atome manquant (lecteur, lexicalisation, connaissances).

        swipl complement.pl BASE ENTREE.json SORTIE.json [--k historique|DOSSIER [--k-convention d30] [--k-essai]]

    ENTREE.json : [{id, n, langue, langue_requete, description, suffisante}] ; suffisante : la requête, en chaîne (~q), telle
    que outils/bancs/mesurer_moteur.pl l'a écrite. La lecture (UDPipe, interpretation:interpreter/6), le K (outils/noyau/choix_k.pl)
    et l'appel du noyau (satisfaction:satisfaire/5, mêmes options et mêmes limites) sont ceux de l'outil ; le statut recalculé ici
    est rendu pour être comparé à celui de l'outil, paire par paire.
    Rien n'est écrit dans le dépôt. Aucune règle du noyau n'est refaite, sauf l'accessibilité par K:sous/2 du § 3.1, pour dire
    si un sens d'un mot atteint un type (attribution d'une omission, § 9, point 4).  */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-qualif04b-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('/home/user/oedipamaas-qualif04b-wt/outils/noyau/choix_k').

main :-
    current_prolog_flag(argv, [Base, Entree, Sortie|Args]),
    options_k(Args, Opts, Rest),
    ( Rest == [] -> true ; throw(error(usage_incorrect(arguments_inconnus(Rest)), _)) ),
    sortie_neuve(Sortie, Opts),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(codage)), use_module(socle(satisfaction)), use_module(socle(verificateur)),
    use_module(socle(conllu)), use_module(socle(udpipe)), use_module(socle(assertions)),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K),
    lire(Entree, Paires),
    ( getenv('OEDIPAMAAS_INFERENCES', I0) -> atom_number(I0, Imax) ; Imax = 1000000000 ),
    ( getenv('OEDIPAMAAS_TEMPS', T0) -> atom_number(T0, Tmax) ; Tmax = 120 ),
    findall(La, ( member(P, Paires), atom_string(La, P.langue) ), Ls0), sort(Ls0, Ls),
    findall(J, ( member(La, Ls), findall(P, ( member(P, Paires), atom_string(La, P.langue) ), Ps),
                 lot(La, Ps, K, Imax, Tmax, Js), member(J, Js) ), Js),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), json_write_dict(S, Js, [width(0)]), close(S)),
    length(Js, N), format(user_error, "~d paires complétées~n", [N]).

lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

lot(La, Ps, K, Imax, Tmax, Js) :-
    findall(T, ( member(P, Ps), T = P.description ), Textes),
    length(Textes, NT), format(user_error, "~w : ~d textes~n", [La, NT]),
    udpipe:analyser_lot(Textes, La, Phs),
    findall(J, ( nth1(I, Ps, P), nth1(I, Phs, Phrases),
                 (   catch(paire(K, La, P, Phrases, Imax, Tmax, J0), E, ( print_message(error, E), fail ))
                 ->  J = J0
                 ;   J = _{id: P.id, n: P.n, langue: La, echec: mesure}
                 ),
                 ( I mod 100 =:= 0 -> format(user_error, "~w ~d/~d~n", [La, I, NT]) ; true ) ), Js).

paire(K, La, P, Phrases, Imax, Tmax, J) :-
    atom_string(Lq, P.langue_requete),
    term_string(Su, P.suffisante),
    interpretation:interpreter(P.description, La, description, 0, Phrases, Fs),
    occurrences(K, La, Fs, Occ),
    couverture_requete(K, Lq, Su, CovQ),
    (   Su == aucune -> J0 = _{statut: sans_requete}
    ;   catch(call_with_inference_limit(satisfaction:satisfaire(K, Fs, Su, [langue_requete(Lq), temps(Tmax)], R0), Imax, I), E,
              I = erreur(E)),
        (   I == inference_limit_exceeded -> J0 = _{statut: incomplet, detail: limite_d_inferences}
        ;   I = erreur(E1) -> format(string(Es), "~q", [E1]), J0 = _{statut: erreur, detail: Es}
        ;   R0 = resultat(Ss, Els, Complet),
            detail(K, La, Lq, Fs, Su, Ss, Els, Complet, J0)
        )
    ),
    J = J0.put(_{id: P.id, n: P.n, langue: La, langue_requete: Lq, occurrences: Occ, couverture_requete: CovQ}).

% --- les preuves ---------------------------------------------------------------------------------------------------------

detail(K, _, _, _, _, etablie_sous_hypotheses, Els, Complet, _{statut: etablie_sous_hypotheses, complet: Complet,
                                                              nb_preuves: N, premiere_preuve: P1, natures_toutes_les_preuves: Nat}) :- !,
    length(Els, N), Els = [Pr1|_],
    preuve_json(K, Pr1, P1),
    findall(Nt, ( member(preuve(_, _, _, _, _, Hs), Els), member(hyp(Nt, _), Hs) ), Nts0), sort(Nts0, Nat).
detail(K, _, _, _, _, etablie, Els, Complet, _{statut: etablie, complet: Complet, nb_preuves: N, premiere_preuve: P1}) :- !,
    length(Els, N), Els = [Pr1|_], preuve_json(K, Pr1, P1).
detail(K, La, Lq, Fs, Su, inconnue, Els, Complet, _{statut: inconnue, complet: Complet, atomes: As}) :- !,
    (   Els = [partiel(Sat, Manq)]
    ->  findall(A, ( member(_-At, Manq), atome_json(K, La, Lq, Fs, At, A) ), As0),
        findall(A, ( member(_-At, Sat), atome_json(K, La, Lq, Fs, At, A0), A = A0.put(satisfait, true) ), As1),
        append(As0, As1, As)
    ;   As = []
    ),
    _ = Su.
detail(_, _, _, _, _, S, Els, Complet, _{statut: S, complet: Complet, detail: D}) :- format(string(D), "~q", [Els]).

preuve_json(K, preuve(_, _, _, _, Js, Hs), _{natures: Nats, hypotheses: Hj, liens: Liens}) :-
    findall(N, member(hyp(N, _), Hs), Ns0), sort(Ns0, Nats),
    maplist(hyp_json(K), Hs, Hj),
    findall(T, ( member(j(_, _, appui(_, _, _, Lien)), Js), type_de_lien(Lien, T) ), Ts),
    msort(Ts, Ts1), clumped_liens(Ts1, Liens).

% le type d'un lien (§ 4) : une couverture dont le sens témoin est le repli mot(L, W) (D20 : aucun sens/4 du mot) se distingue d'une
% couverture par des sens de K
type_de_lien(couverture(_, mot(_, _), _), couverture_repli) :- !.
type_de_lien(couverture(_, _, _), couverture_sens) :- !.
type_de_lien(chemin(_, [mot(_, _)|_]), chemin_repli) :- !.
type_de_lien(chemin(_, _), chemin_sens) :- !.
type_de_lien(L, T) :- functor(L, T, _).

clumped_liens(Ts, Liens) :- clump(Ts, Cs), dict_pairs(Liens, l, Cs).
clump([], []).
clump([T|Ts], [T-N|Cs]) :- take_same(T, Ts, 1, N, Rest), clump(Rest, Cs).
take_same(T, [T|Ts], N0, N, Rest) :- !, N1 is N0 + 1, take_same(T, Ts, N1, N, Rest).
take_same(_, Rest, N, N, Rest).

hyp_json(K, hyp(Nat, connaissance(Fait, Prov, Cond)), _{nature: Nat, genre: connaissance, fait_type: Ft, fait: Fs, provenance: Ps, conditions: Cs}) :- !,
    functor(Fait, Ft, _), q(Fait, Fs), q(Prov, Ps), q(Cond, Cs), _ = K.
hyp_json(K, hyp(Nat, negation_non_etablie(L, A, Faits)), _{nature: Nat, genre: negation_non_etablie, langue: L, atome: As, faits: Fj}) :- !,
    q(A, As),
    findall(F, ( member(Fait, Faits), fait_fondement(K, Fait, F) ), Fj).
hyp_json(_, hyp(Nat, C), _{nature: Nat, genre: G, contenu: Cs}) :- functor(C, G, _), q(C, Cs).

fait_fondement(K, Fait, _{fait_type: Ft, fait: Fs, fondement: Fo}) :-
    functor(Fait, Ft, _), q(Fait, Fs),
    (   catch(K:fondement(Fait, Fd), _, fail) -> q(Fd, Fo) ; Fo = "sans_fondement" ).

q(T, S) :- format(string(S), "~q", [T]).

% --- les occurrences de mots et leurs sens --------------------------------------------------------------------------------

mot_de(Fs, Cat, W) :- member(entite(_, W, _), Fs), W \== nom_propre, Cat = n.
mot_de(Fs, Cat, W) :- member(evenement(_, W, _), Fs), Cat = v.
mot_de(Fs, Cat, W) :- member(propriete(_, _, W, _), Fs), Cat = a.
mot_de(Fs, Cat, W) :- member(relation(_, _, W, _, _), Fs), Cat = r.

occurrences(K, La, Fs, _{total: T, avec_sens: A, par_categorie: Pc, sans_sens: Sans}) :-
    findall(Cat-W, mot_de(Fs, Cat, W), Ocs), length(Ocs, T),
    include(a_un_sens(K, La), Ocs, Avec), length(Avec, A),
    findall(C, member(C-_, Ocs), Cs0), sort(Cs0, Cs),
    findall(C-_{total: Tc, avec_sens: Ac}, ( member(C, Cs), de_categorie(C, Ocs, Oc), length(Oc, Tc),
                                             de_categorie(C, Avec, Av), length(Av, Ac) ), Pc0),
    dict_pairs(Pc, c, Pc0),
    findall(S, ( member(C-W, Ocs), \+ memberchk(C-W, Avec), format(string(S), "~w:~w", [C, W]) ), Sans0), sort(Sans0, Sans).

a_un_sens(K, La, Cat-W) :- once(K:sens(La, Cat, W, _)).
de_categorie(C, L, R) :- findall(C-W, member(C-W, L), R).

% --- la requête : ses mots ont-ils des nœuds dans K (langue LQ) ------------------------------------------------------------

mot_de_atome(type(_, T), n, T).
mot_de_atome(propriete(_, T), a, T).
mot_de_atome(evenement(_, T), v, T).
mot_de_atome(relation(_, T, _), r, T).

atomes_de(Su, As) :- ( Su = requete(_, F) -> requetes:atomes(F, As0), findall(A, member(_-A, As0), As) ; As = [] ).

couverture_requete(K, Lq, Su, _{mots: N, avec_noeuds: A, sans_noeuds: Sans}) :-
    atomes_de(Su, As),
    findall(Cat-T, ( member(At, As), mot_de_atome(At, Cat, T) ), Ms0), sort(Ms0, Ms), length(Ms, N),
    include(noeuds_dans_k(K, Lq), Ms, Av), length(Av, A),
    findall(S, ( member(Cat-T, Ms), \+ member(Cat-T, Av), format(string(S), "~w:~w", [Cat, T]) ), Sans).

noeuds_dans_k(K, Lq, Cat-T) :- ( catch(K:concept(T), _, fail) -> true ; once(K:sens(Lq, Cat, T, _)) ).

% --- un atome (manquant ou satisfait) : sa sorte et les éléments de l'attribution -----------------------------------------------

atome_json(K, La, Lq, Fs, At, J) :-
    q(At, S0),
    (   mot_de_atome(At, Cat, T)
    ->  candidats(Fs, At, Ws),
        length(Ws, NC),
        findall(W, ( member(W, Ws), \+ once(K:sens(La, Cat, W, _)) ), Sans0), sort(Sans0, Sans),
        sort(Ws, Wu),
        findall(W, ( member(W, Wu), once(K:sens(La, Cat, W, _)), atteint_type(K, La, Lq, Cat, W, T) ), Att0), sort(Att0, Att),
        findall(W, member(W, Wu), Cands),
        findall(W, ( member(W, Wu), member(W, Sans) ), SansU),
        length(Wu, NU), length(SansU, NS), length(Att, NA),
        findall(Sx, ( member(W, Cands), format(string(Sx), "~w", [W]) ), CandS),
        findall(Sx, ( member(W, Att), format(string(Sx), "~w", [W]) ), AttS),
        J = _{atome: S0, sorte: lexical, categorie: Cat, type: T, candidats: NC, mots_candidats: NU, sans_sens: NS,
              atteignant: NA, mots: CandS, mots_atteignants: AttS}
    ;   At = role(_, R, _) -> ( findall(x, member(role(_, R, _), Fs), L), length(L, NR) ),
        J = _{atome: S0, sorte: role, candidats: NR}
    ;   At = nom(_, _) -> ( findall(x, member(nom(_, _, _, _), Fs), L), length(L, NR) ),
        J = _{atome: S0, sorte: nom, candidats: NR}
    ;   functor(At, F, _), J = _{atome: S0, sorte: F, candidats: 0}
    ).

% les assertions de la bonne sorte, admissibles (positives, affirmées, représentées, de l'auteur : assertions:admissible/2) ;
% leur mot
candidats(Fs, type(_, _), Ws) :- findall(W, ( member(entite(E, W, _), Fs), W \== nom_propre, assertions:admissible(Fs, E) ), Ws).
candidats(Fs, evenement(_, _), Ws) :- findall(W, ( member(evenement(V, W, _), Fs), assertions:admissible(Fs, V) ), Ws).
candidats(Fs, propriete(_, _), Ws) :- findall(W, ( member(propriete(A, _, W, _), Fs), assertions:admissible(Fs, A) ), Ws).
candidats(Fs, relation(_, _, _), Ws) :- findall(W, ( member(relation(A, _, W, _, _), Fs), assertions:admissible(Fs, A) ), Ws).

% § 3.1 : Noeuds(LQ, Cat, T) = {T} si K:concept(T), sinon Sens(LQ, Cat, T) (le repli mot(LQ, T) si vide) ; un chemin part d'un sens S0
% de W (langue La) et suit K:sous/2 sans répétition. Les sens de W sont non vides ici (le cas contraire est une lexicalisation).
atteint_type(K, La, Lq, Cat, W, T) :-
    (   catch(K:concept(T), _, fail) -> Cibles = [T]
    ;   findall(N, K:sens(Lq, Cat, T, N), Cibles0), sort(Cibles0, Cibles0s),
        ( Cibles0s == [] -> Cibles = [mot(Lq, T)] ; Cibles = Cibles0s )
    ),
    findall(S0, K:sens(La, Cat, W, S0), Ss0), sort(Ss0, Ss),
    member(S, Ss), accessible(K, [S], [S], Cibles), !.

accessible(_, [], _, _) :- !, fail.
accessible(K, [N|Fr], Vus, Cibles) :-
    (   memberchk(N, Cibles) -> true
    ;   findall(P, ( K:sous(N, P), \+ memberchk(P, Vus) ), Ps0), sort(Ps0, Ps),
        append(Vus, Ps, Vus1), append(Fr, Ps, Fr1),
        accessible(K, Fr1, Vus1, Cibles)
    ).
