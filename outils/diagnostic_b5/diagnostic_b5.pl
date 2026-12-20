:- encoding(utf8).
/*  QB5-2 : l'outil de mesure C_E / C_X / C_C par conclusion (SPEC_CE.md, §§ 2, 4, 6 ; docs/mesures/ETUDE_B5_F2L1_1912.md).
    Hors production : aucun changement du noyau, du vérificateur ni de la sortie. Aucune donnée dans le dépôt.

    UNITÉ. Une « conclusion » est le résultat de satisfaction:satisfaire/5 sur un document (graphe) et une requête : son statut sous K,
    et les preuves qu'il rend (toutes sont examinées, pas seulement la première : une qualification de code ne dit pas « toutes les preuves
    sont contaminées » d'après la première). Ce n'est pas un code de sortie (codage:coder/5 n'est pas rejoué).

    PAR CONCLUSION, UNE LIGNE (colonnes de colonnes/1) :
      statut_K, statut_Kmoins   le statut du noyau sous K, puis sous K⁻ (K privé de ses alias réfutés : k_moins.pl ; égal à K si K n'a aucun alias réfuté)
      lot                       1 : etablie (sans hypothèse) ; 2 : etablie_sous_hypotheses ; - sinon
      aretes_refutees           les alias réfutés de K (A-B), tous, pas seulement ceux de la preuve
      v_K, v_Kmoins             les verdicts du vérificateur sur les preuves rendues, sous K puis sous K⁻ (accepte | rejete(R1+R2) ; mixte(...) si les
                                preuves diffèrent)
      C_E                       lot 1 : depend si TOUTES les preuves dépendent d'un alias réfuté (critère du prototype, lu dans la preuve et K), independant si
                                aucune, mixte(...) sinon ; lot 2 : hors_lot1 (SPEC_CE.md, § 4 : les garanties ne s'étendent pas)
      C_X, C_C                  idem (C_X : au-dela_borne si k > 16, « indetermine » du prototype ; delai_depasse si le délai du critère est passé) ;
                                C_C : contamine | sain. Des diagnostics, jamais une qualification
      ce_verificateur           oui si la preuve est acceptée sous K et rejetée sous K⁻ avec pour seule raison incompatibilites (définition de C_E, SPEC_CE.md, § 2)
      accord_ce                 lot 1 : oui si le critère C_E et le vérificateur s'accordent preuve par preuve, non sinon
      qualification             lot 1 : la qualification du code de SPEC_CE.md, § 3, calculée sur les preuves rendues : aucun | independante_observee |
                                depend(N) | autre_motif | incomplet(k,N)
      inc6_composante_contaminee  lot 1 : vrai | faux (mixte(...) si les preuves diffèrent) : une composante d'alias QUELCONQUES (K complet, arêtes
                                réfutées comprises) employée par INC-5 et INC-6 pour la preuve contient deux identifiants certainement distincts
                                (critere_b5:composante_contaminee/3 ; sur-approximation, diagnostic seulement, aucune production : QB5-2, option (b) de
                                l'escalade E-1). Voit les formes X1 (chemin réfuté sans arête réfutée, INC-6) et X2 (chemin réfuté resté dans K⁻ à côté
                                d'une arête réfutée) de la revue du 20/12, que C_E, C_X, C_C et INC6_arete ne voient pas tous. lot 2 : hors_lot1
      INC6_arete                viole | ne_viole_pas : la combinaison citée viole INC-6 calculée sur les composantes d'alias privées des arêtes réfutées
                                (INC-6 « par arête », instrument de diagnostic). Lecture de la preuve citée : le noyau n'est pas rejoué avec cette INC-6
      temoins                   les témoins du critère (inc5, inc6, inc5x, inc5c)
      diag_lot2                 lot 2 : les verdicts du prototype appliqués à ces preuves (E=…,X=…,C=…), seulement un diagnostic
      remarque, ms              les constats (K invalide, violation sous K, échéance du critère, résultat incomplet) ; la durée de la conclusion

    Aucun repli silencieux : une exception du noyau est une ligne d'erreur (statut_K = erreur(...)), comptée au résumé.  */
:- module(diagnostic_b5, [ diagnostiquer/4, colonnes/1, ligne_tsv/2, entete_tsv/1, resume_texte/3, comptes/3,
                           agreger/2, qualification_code/4, ecrire_lot/6, instance_vers_document/4 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(time)).
:- use_module(library(error)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module(critere_b5).
:- use_module(k_moins).

colonnes(['id', 'cas', 'famille', 'lot', 'statut_K', 'statut_Kmoins', 'aretes_refutees', 'nb_preuves', 'v_K', 'v_Kmoins',
          'C_E', 'C_X', 'C_C', 'ce_verificateur', 'accord_ce', 'qualification', 'INC6_arete', 'inc6_composante_contaminee', 'temoins', 'diag_lot2', 'remarque', 'ms']).

% =====================================================================================================================
% Une conclusion
% =====================================================================================================================

%!  diagnostiquer(+K, +Doc, +Options, -Ligne)
%   Doc = doc(Id, Cas, Famille, LT, LQ, Graphe, Requete, ErreurPrevue) ; Options : delai_critere(S) (défaut 20).
%   Ligne : un dict, une valeur par colonne (colonnes/1), sauf ms.
diagnostiquer(K, doc(Id, Cas, Fam, _LT, LQ, G, Q, Prevue), Opts, Ligne) :-
    must_be(atom, K), must_be(atom, LQ),
    ( memberchk(delai_critere(Delai), Opts) -> true ; Delai = 20 ),
    statistics(walltime, [T0, _]),
    (   catch(corps(K, G, Q, LQ, Delai, Champs), E, ( Champs = erreur(E) ))
    ->  true
    ;   Champs = erreur(echec_du_calcul)
    ),
    statistics(walltime, [T1, _]), Ms is T1 - T0,
    ligne_de(Champs, Id, Cas, Fam, Prevue, Ms, Ligne),
    catch(satisfaction:oublier_tables, _, true).

ligne_de(erreur(E), Id, Cas, Fam, Prevue, Ms, Ligne) :- !,
    erreur_texte(E, Txt),
    ( Prevue == true -> Genre = erreur_prevue ; Genre = erreur_imprevue ),
    Ligne = l{ id: Id, cas: Cas, famille: Fam, lot: '-', statut_K: erreur(Genre), statut_Kmoins: '-', aretes_refutees: '-', nb_preuves: 0,
               v_K: '-', v_Kmoins: '-', 'C_E': '-', 'C_X': '-', 'C_C': '-', ce_verificateur: '-', accord_ce: '-', qualification: '-',
               'INC6_arete': '-', inc6_composante_contaminee: '-', temoins: '-', diag_lot2: '-', remarque: Txt, ms: Ms }.
ligne_de(c(Lot, St, StM, Rs, NP, VK, VM, CE, CX, CC, CEV, Acc, Qual, I6, Cont, Tem, D2, Rem), Id, Cas, Fam, _, Ms,
         l{ id: Id, cas: Cas, famille: Fam, lot: Lot, statut_K: St, statut_Kmoins: StM, aretes_refutees: Rs, nb_preuves: NP,
            v_K: VK, v_Kmoins: VM, 'C_E': CE, 'C_X': CX, 'C_C': CC, ce_verificateur: CEV, accord_ce: Acc, qualification: Qual,
            'INC6_arete': I6, inc6_composante_contaminee: Cont, temoins: Tem, diag_lot2: D2, remarque: Rem, ms: Ms }).

erreur_texte(E, Txt) :-
    (   E = error(Formal, _) -> Y = Formal ; Y = E ),
    format(string(Txt0), "~q", [Y]),
    string_concat(Txt1, _, Txt0), string_length(Txt1, 200), !, Txt = Txt1.
erreur_texte(E, Txt) :- ( E = error(Formal, _) -> Y = Formal ; Y = E ), format(string(Txt), "~q", [Y]).

corps(K, G, Q, LQ, Delai, c(Lot, St, StM, Rs, NP, VK, VM, CE, CX, CC, CEV, Acc, Qual, I6, Cont, Tem, D2, Rem)) :-
    satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(St, Els, Compl)),
    lot_de(St, Lot),
    (   Lot == '-' -> Ps = [] ; findall(P, ( member(P, Els), P = preuve(_, _, _, _, _, _) ), Ps) ),
    critere_b5:aretes_refutees(K, Rs),
    Ctx = ctx(K, G, Q, LQ, St, Ps, Delai),
    avec_k_moins(K, Rs, sous_k_moins(Ctx, Res)),
    Res = res(StM, Analyses),
    length(Ps, NP),
    colonnes_de(Lot, Rs, Analyses, VK, VM, CE, CX, CC, CEV, Acc, Qual, I6, Cont, Tem, D2, Rem0),
    (   Compl == complet -> Rem1 = Rem0 ; Rem1 = ['resultat_incomplet'|Rem0] ),
    (   Lot \== '-', Ps == [] -> Rem2 = ['aucune_preuve_rendue'|Rem1] ; Rem2 = Rem1 ),
    (   Rem2 == [] -> Rem = '-' ; atomic_list_concat(Rem2, ',', Rem) ).

lot_de(etablie, 1) :- !.
lot_de(etablie_sous_hypotheses, 2) :- !.
lot_de(_, '-').

% sous K⁻ (ou K si aucune arête réfutée) : le statut, et pour chaque preuve les verdicts, le critère
sous_k_moins(ctx(K, G, Q, LQ, St, Ps, Delai), res(StM, Analyses), Km) :-
    (   Km == K -> StM = St
    ;   satisfaction:oublier_tables,
        satisfaction:satisfaire(Km, G, Q, [langue_requete(LQ)], resultat(StM, _, _))
    ),
    maplist(analyser_preuve(K, Km, G, Q, LQ, Delai), Ps, Analyses).

analyser_preuve(K, Km, G, Q, LQ, Delai, P, a(V, VM, Crit, Det, Cont)) :-
    verificateur:verifier(K, G, Q, LQ, P, V),
    (   Km == K -> VM = V ; verificateur:verifier(Km, G, Q, LQ, P, VM) ),
    (   Delai == inf -> critere_b5:critere_b5_ext(K, P, Crit, Det)
    ;   catch(call_with_time_limit(Delai, critere_b5:critere_b5_ext(K, P, Crit, Det)), time_limit_exceeded, ( Crit = delai_depasse, Det = delai_depasse ))
    ->  true
    ;   Crit = echec_du_critere, Det = echec_du_critere
    ),
    composante_contaminee_de(K, P, Cont).

% inc6_composante_contaminee d'une preuve (critere_b5:composante_contaminee/3, sans délai : un calcul de composantes) : vrai | faux ;
% une erreur du calcul est visible (colonne `erreur(...)`), jamais un repli en faux
composante_contaminee_de(K, P, Cont) :-
    (   catch(critere_b5:composante_contaminee(K, P, C0), E, ( E = error(F, _) -> C0 = erreur(F) ; C0 = erreur(E) ))
    ->  Cont = C0
    ;   Cont = echec_du_calcul
    ).

% --- les colonnes d'une conclusion --------------------------------------------------------------------------------------
colonnes_de(Lot, Rs, Analyses, VK, VM, CE, CX, CC, CEV, Acc, Qual, I6, Cont, Tem, D2, Rem) :-
    findall(V, member(a(V, _, _, _, _), Analyses), Vs),
    findall(W, member(a(_, W, _, _, _), Analyses), Ws),
    maplist(categorie, Vs, CVs), maplist(categorie, Ws, CWs),
    agreger(CVs, VK), agreger(CWs, VM),
    findall(Cr, member(a(_, _, Cr, _, _), Analyses), Crs),
    findall(Dt, member(a(_, _, _, Dt, _), Analyses), Dts),
    findall(Ct, member(a(_, _, _, _, Ct), Analyses), Cts),
    (   Rs == [] -> maplist([_, non]>>true, Analyses, Cevs) ; maplist(ce_verif, Vs, Ws, Cevs) ),
    (   Analyses == [] -> CEV = '-', Acc = '-', Qual = '-', I6 = '-', Cont = '-', Tem = '-', D2 = '-', CE = '-', CX = '-', CC = '-',
        Rem = []
    ;   agreger(Cevs, CEV),
        maplist(inc6_arete, Dts, I6s), agreger(I6s, I6),
        ( Lot == 1 -> agreger(Cts, Cont) ; Cont = hors_lot1 ),
        findall(T, ( member(Cr, Crs), Cr = d(_, _, _, Ts), member(T, Ts) ), Ts0), sort(Ts0, Ts1),
        ( Ts1 == [] -> Tem = '-' ; Tem = Ts1 ),
        maplist(crit_e, Crs, Es), maplist(crit_x, Crs, Xs), maplist(crit_c, Crs, Cs),
        (   Lot == 1
        ->  agreger(Es, CE), agreger(Xs, CX), agreger(Cs, CC), D2 = '-',
            maplist(accord, Es, Cevs, Accs), ( forall(member(A, Accs), A == oui) -> Acc = oui ; Acc = non ),
            length(Analyses, NA), qualification_code(Rs, Ws, NA, Qual0), Qual = Qual0
        ;   CE = hors_lot1, CX = hors_lot1, CC = hors_lot1, Acc = '-', Qual = '-',
            agreger(Es, AE), agreger(Xs, AX), agreger(Cs, AC), format(atom(D2), "E=~w,X=~w,C=~w", [AE, AX, AC])
        ),
        remarques(Analyses, Rs, Rem)
    ).

categorie(accepte, accepte) :- !.
categorie(rejete(Rs), C) :- !, atomic_list_concat(Rs, '+', A), format(atom(C), "rejete(~w)", [A]).
categorie(V, C) :- format(atom(C), "autre(~q)", [V]).

ce_verif(accepte, rejete([incompatibilites]), oui) :- !.
ce_verif(_, _, non).

crit_e(d(E, _, _, _), E) :- !.
crit_e(X, X).
crit_x(d(_, X0, _, _), X) :- !, ( X0 == indetermine -> X = 'au-dela_borne' ; X = X0 ).
crit_x(X, X).
crit_c(d(_, _, C, _), C) :- !.
crit_c(X, X).

accord(depend, oui, oui) :- !.
accord(independant, non, oui) :- !.
accord(_, _, non).

inc6_arete(details(_, Moins), R) :- !, ( Moins == [] -> R = ne_viole_pas ; R = viole ).
inc6_arete(X, X).

remarques(Analyses, Rs, Rem) :-
    findall(R, remarque(Analyses, Rs, R), Rem0), sort(Rem0, Rem).
remarque(Analyses, _, viole_sous_K) :-
    member(a(_, _, _, details(V5-V6, _), _), Analyses), ( V5 \== [] ; V6 \== [] ).
remarque(Analyses, _, delai_du_critere_depasse) :- member(a(_, _, delai_depasse, _, _), Analyses).
remarque(Analyses, Rs, autre_motif_sous_K_moins) :-
    Rs \== [], member(a(_, rejete(R), _, _, _), Analyses), R \== [incompatibilites].
remarque(Analyses, _, preuve_non_acceptee_sous_K) :- member(a(V, _, _, _, _), Analyses), V \== accepte.

%!  qualification_code(+Rs, +VerdictsMoins, +N, -Q)    SPEC_CE.md, § 3 (cas 1 à 5), sur les verdicts du vérificateur sous K⁻ des N preuves rendues
qualification_code([], _, _, aucun) :- !.
qualification_code(_, Ws, N, Q) :-
    (   memberchk(accepte, Ws) -> Q = independante_observee
    ;   Ws \== [], forall(member(W, Ws), W == rejete([incompatibilites])) -> Q = depend(N)
    ;   member(rejete(R), Ws), R \== [incompatibilites] -> Q = autre_motif
    ;   include([W]>>( W == accepte ; W = rejete(_) ), Ws, Examinees), length(Examinees, Kk), Q = incomplet(Kk, N) ).

% =====================================================================================================================
% L'agrégation par conclusion : une seule valeur, ou mixte(v=n;…)
% =====================================================================================================================

agreger([], '-') :- !.
agreger(Vs, R) :-
    msort(Vs, S), sort(Vs, U),
    (   U = [V] -> R = V
    ;   findall(V-N, ( member(V, U), aggregate_all(count, member(V, S), N) ), Ps),
        findall(T, ( member(V-N, Ps), format(atom(T), "~w=~d", [V, N]) ), Ts),
        atomic_list_concat(Ts, ';', Inner), format(atom(R), "mixte(~w)", [Inner])
    ).

% =====================================================================================================================
% Le TSV
% =====================================================================================================================

entete_tsv(Txt) :- colonnes(Cs), atomic_list_concat(Cs, '\t', Txt).

ligne_tsv(Ligne, Txt) :-
    colonnes(Cs),
    maplist({Ligne}/[C, T]>>( get_dict(C, Ligne, V), valeur_texte(V, T) ), Cs, Ts),
    atomic_list_concat(Ts, '\t', Txt).

valeur_texte(V, T) :-
    (   V == '' -> T = '-'
    ;   V == [] -> T = '[]'
    ;   ( atom(V) ; string(V) ) -> atom_string(V, S0), assainir(S0, T)
    ;   number(V) -> T = V
    ;   format(string(S0), "~q", [V]), assainir(S0, T)
    ).
assainir(S0, T) :-
    split_string(S0, "\t\n\r", " ", Parts), atomic_list_concat(Parts, ' ', T).

% =====================================================================================================================
% Les instances de la campagne A comme documents
% =====================================================================================================================

%!  instance_vers_document(+Instance, +Options, -Doc, -Marques)    (ksa_instances : instance dict ; le graphe passe par ksa_graphe_de/3 du harnais)
instance_vers_document(Inst, _Opts, doc(Id, Cas, Fam, LT, LQ, G, Q, Prevue), Marques) :-
    get_dict(id, Inst, Id), get_dict(cas, Inst, Cas), get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ),
    get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q), get_dict(marques, Inst, Marques),
    ( get_dict(famille, Inst, Fam0), Fam0 \== null -> Fam = Fam0 ; Fam = '-' ),
    ( get_dict(erreur_prevue, Inst, Prevue) -> true ; Prevue = false ),
    ksa_harnais:ksa_graphe_de(LT, G0, G).

% =====================================================================================================================
% Un lot : l'écriture du TSV au fil de l'eau, puis le résumé
% =====================================================================================================================

:- dynamic ligne_/1.

%!  ecrire_lot(+FichierTsv, +Source, +Options, -Lignes, -Stats, +Meta)
%   Source : un but Source(Callback) qui appelle Callback(Item) pour chaque élément ; chaque Item est traité par Pred(Item, R) (Pred qualifié par son module)
%   Options : traiter(Pred) : R = une ligne (dict) ou ecarte(Raison) ; limite(Secondes) ; Stats = stats(Traitees, Ecartees, Restantes, Arret, Secondes)
:- meta_predicate ecrire_lot(+, :, +, -, -, +).
ecrire_lot(Fichier, Source, Opts, Lignes, stats(N, Ec, Arret, Secs), _Meta) :-
    must_be(list, Opts),
    ( memberchk(traiter(Traiter), Opts) -> true ; throw(error(existence_error(option, traiter), _)) ),
    ( memberchk(limite(Lim), Opts) -> true ; Lim = inf ),
    retractall(ligne_(_)), nb_setval(diag_ecartes, 0), nb_setval(diag_n, 0),
    get_time(T0),
    setup_call_cleanup(open(Fichier, write, Out, [encoding(utf8)]),
        (   entete_tsv(H), format(Out, "~w~n", [H]),
            catch(( call(Source, diagnostic_b5:traiter_item(Traiter, Out, T0, Lim)), Arret = fin ), limite_atteinte, Arret = limite_atteinte)
        ),
        close(Out)),
    get_time(T1), Secs is T1 - T0,
    nb_getval(diag_n, N), nb_getval(diag_ecartes, Ec),
    findall(L, ligne_(L), Lignes),
    retractall(ligne_(_)).

traiter_item(Traiter, Out, T0, Lim, Item) :-
    (   Lim \== inf, get_time(T), T - T0 > Lim -> throw(limite_atteinte) ; true ),
    call(Traiter, Item, R),
    (   R = ecarte(_) -> nb_getval(diag_ecartes, E0), E1 is E0 + 1, nb_setval(diag_ecartes, E1)
    ;   ligne_tsv(R, Txt), format(Out, "~w~n", [Txt]), assertz(ligne_(R)),
        nb_getval(diag_n, N0), N1 is N0 + 1, nb_setval(diag_n, N1)
    ).

% =====================================================================================================================
% Le résumé : des comptes
% =====================================================================================================================

%!  comptes(+Lignes, +Colonne, -Paires)    Valeur-Nombre, triées
comptes(Lignes, Col, Paires) :-
    findall(V, ( member(L, Lignes), get_dict(Col, L, V) ), Vs0), msort(Vs0, Vs), sort(Vs0, U),
    findall(V-N, ( member(V, U), aggregate_all(count, member(V, Vs), N) ), Paires).

%!  resume_texte(+Lignes, +Info, -Texte)    Info = info(Titre, [Cle-Valeur…], stats(N, Ec, Arret, Secs))
resume_texte(Lignes, info(Titre, Infos, stats(_, Ec, Arret, Secs)), Texte) :-
    length(Lignes, N),
    with_output_to(string(Texte), (
        format("# Résumé QB5-2 : ~w~n", [Titre]),
        forall(member(C-V, Infos), format("~w : ~w~n", [C, V])),
        format("conclusions traitées : ~d~n", [N]),
        format("instances écartées (mode, INC-6 d'oracle, politique à index) : ~d~n", [Ec]),
        format("arrêt : ~w~n", [Arret]),
        format("durée totale (s) : ~2f~n", [Secs]),
        ms_stats(Lignes),
        sect("statuts sous K", Lignes, 'statut_K', Lignes),
        sect("statuts sous K⁻", Lignes, 'statut_Kmoins', Lignes),
        format("~nécart des statuts K / K⁻ (conclusions où le statut diffère)~n", []),
        differences_statut(Lignes),
        sect("lots", Lignes, lot, Lignes),
        avec_aretes(Lignes),
        lot1(Lignes),
        lot2(Lignes),
        erreurs(Lignes)
    )).

sect(Titre, _, Col, Lignes) :- format("~n## ~w~n", [Titre]), comptes(Lignes, Col, Ps), forall(member(V-N, Ps), format("  ~w : ~d~n", [V, N])).

ms_stats(Lignes) :-
    findall(M, ( member(L, Lignes), get_dict(ms, L, M) ), Ms),
    (   Ms == [] -> true
    ;   sum_list(Ms, S), max_list(Ms, Mx),
        format("temps cumulé des conclusions (ms) : ~d ; maximum : ~d~n", [S, Mx]) ).

differences_statut(Lignes) :-
    findall(A->B, ( member(L, Lignes), get_dict('statut_K', L, A), get_dict('statut_Kmoins', L, B), A \== B, B \== '-' ), Ds),
    msort(Ds, S), sort(Ds, U),
    (   U == [] -> format("  aucune~n")
    ;   forall(member(D, U), ( aggregate_all(count, member(D, S), N), format("  ~w : ~d~n", [D, N]) )) ).

avec_aretes(Lignes) :-
    format("~n## alias réfutés~n"),
    aggregate_all(count, ( member(L, Lignes), get_dict(aretes_refutees, L, R), R \== [], R \== '-' ), N),
    format("  conclusions dont K a au moins un alias réfuté : ~d~n", [N]).

lot1(Lignes) :-
    include([L]>>( get_dict(lot, L, 1) ), Lignes, L1), length(L1, N1),
    format("~n## lot 1 (etablie sans hypothèse) : ~d conclusions~n", [N1]),
    (   L1 == [] -> true
    ;   forall(member(C-T, ['C_E'-"C_E (toutes les preuves dépendent / aucune / mixte)", 'C_X'-"C_X (diagnostic ; au-dela_borne si k > 16)",
                            'C_C'-"C_C (diagnostic ; sur-approximation)", qualification-"qualification du code (SPEC_CE.md, § 3)",
                            ce_verificateur-"C_E selon le vérificateur (acceptée sous K, rejetée sous K⁻ pour incompatibilites seule)",
                            accord_ce-"accord critère / vérificateur", 'INC6_arete'-"INC-6 par arête (diagnostic)",
                            inc6_composante_contaminee-"composante d'alias quelconques contaminée (diagnostic ; sur-approximation ; voit X1 et X2)",
                            v_Kmoins-"verdict du vérificateur sous K⁻"]),
               (   format("  ~w~n", [T]), comptes(L1, C, Ps), forall(member(V-N, Ps), format("    ~w : ~d~n", [V, N])) )),
        autre_motif(L1) ).

autre_motif(L1) :-
    aggregate_all(count, ( member(L, L1), get_dict(remarque, L, R), sub_string(R, _, _, _, "autre_motif_sous_K_moins") ), N),
    format("  conclusions avec un rejet sous K⁻ pour un autre motif que incompatibilites (cas 4, non attendu) : ~d~n", [N]).

lot2(Lignes) :-
    include([L]>>( get_dict(lot, L, 2) ), Lignes, L2), length(L2, N2),
    format("~n## lot 2 (etablie_sous_hypotheses) : ~d conclusions (diagnostic seulement : pas de qualification, SPEC_CE.md, § 4)~n", [N2]),
    (   L2 == [] -> true
    ;   forall(member(C-T, [v_K-"verdict du vérificateur sous K", v_Kmoins-"verdict du vérificateur sous K⁻",
                            diag_lot2-"critère du prototype appliqué (hors garantie)", 'INC6_arete'-"INC-6 par arête (diagnostic)"]),
               (   format("  ~w~n", [T]), comptes(L2, C, Ps), forall(member(V-N, Ps), format("    ~w : ~d~n", [V, N])) )) ).

erreurs(Lignes) :-
    format("~n## erreurs~n"),
    findall(G, ( member(L, Lignes), get_dict('statut_K', L, erreur(G)) ), Gs0), msort(Gs0, Gs), sort(Gs0, U),
    (   U == [] -> format("  aucune~n")
    ;   forall(member(G, U), ( aggregate_all(count, member(G, Gs), N), format("  ~w : ~d~n", [G, N]) )) ).
