:- encoding(utf8).
/*  Campagne A, lot A5 : le JUGE des mutants du noyau, du constructeur et de K (SPEC_CAMPAGNE_A.md, § 5, § 7 ligne A5).

    swipl -g main -t halt tests/plunit/campagne_a/ksa_juge.pl -- [--cas Id1,Id2,…] [--sortie FICHIER.jsonl]
    swipl -g main -t halt tests/plunit/campagne_a/ksa_juge.pl -- --attendus FICHIER.jsonl
        (exporte, pour chaque instance de KSA-2, l'attendu qui s'y applique, mis en texte normalisé : lu par tests/mutations/juge_o1.py)

    Pour chaque instance de KSA-2 que le harnais exécute (ksa_instances.pl, ksa_harnais.pl), le juge compare le résultat du NOYAU aux ATTENDUS
    FIGÉS d'A1 (tests/plunit/donnees_campagne_a/ksa_cas.pl). Il n'écrit et ne modifie aucun attendu ; il ne lit jamais une sortie pour
    la changer en attendu. Le noyau jugé est celui que les chemins relatifs du harnais désignent : le dépôt, ou, pour un mutant, la copie de
    l'arbre où le fichier muté a été posé (tests/mutations/mesurer.py).

    Verdict d'une instance :
      ok                    tout ce que l'attendu fixe est observé : le statut (ou l'erreur `error(T, _)`), les hypothèses (une preuve du noyau
                            qui les porte exactement, ou `non_vides`), les postulats de `qualification.postulats` (union sur les codes de la sortie),
                            la source d'une réfutation documentaire ;
      ko(Raisons)           au moins un écart ;
      non_juge(Raison)      aucun attendu ne s'applique, ou l'instance dépend d'un interrupteur que le noyau n'a pas (inc(_), jugé par O1), ou
                            d'une politique à index absent ; les détails `incompletude/1`, `combinaison_nulle/1`, `existence_certification/1`
                            ne sont pas calculables sur le noyau : ils sont rangés dans `non_calcules` (jugés par O1, tests/mutations/juge_o1.py).
    Les constats du harnais qu'il ne juge pas (vues noyau/référence, statuts noyau/référence, preuves non acceptées par le vérificateur) sont
    rendus à part (`differentiel`) : c'est une seconde voie de détection d'un mutant, distincte du jugement par les attendus.

    Hypothèses : `hyp(Nature, connaissance(Fait, Ref))` de l'attendu se lit `hyp(Nature, connaissance(Fait, Prov, Conditions))` avec Ref le dernier
    élément de la provenance (LISEZMOI.md d'A1) ; seules Nature et Fait sont comparées (la provenance est celle de la marque, jugée par A2).  */
:- module(ksa_juge, [ main/0, ksa_juger/2, ksa_juger_tout/1, ksa_attendu_de/3, ksa_ecart_k_k_moins/2, ksa_marques_sans_aretes/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(ksa_k).
:- use_module(ksa_instances).
:- use_module(ksa_harnais).
:- use_module(ksa_struct).
:- use_module('../../../oedipamaas/socle/satisfaction', []).

% =====================================================================================================================
% L'attendu qui s'applique à une instance
% =====================================================================================================================

% ksa_attendu_de(+Inst, -Attendu, -Raison) : l'attendu dont les conditions décrivent l'instance (mode, K, graphe, interrupteur, politique) ;
% une condition absente vaut la valeur de base du cas. Rend le premier ; deux attendus qui s'appliquent sont une erreur du jeu.
ksa_attendu_de(Inst, Att, Raison) :-
    ksa_instances:ksa_charger_cas,
    get_dict(cas, Inst, Cas), get_dict(mode, Inst, Mode), get_dict(k, Inst, K), get_dict(graphe_nom, Inst, G),
    get_dict(inc, Inst, Inc), get_dict(politique, Inst, Pol),
    ksa_cas:ksa_cas(Cas, _, KBase, _, _, GBase, _, Attendus, _),
    findall(A, ( member(A, Attendus), A = attendu(Cond, _, _, _, _, _), conditions_ok(Cond, Mode, K, KBase, G, GBase, Inc, Pol) ), As),
    (   As = [Att] -> Raison = ok
    ;   As = [] -> Raison = aucun_attendu
    ;   Raison = plusieurs_attendus(Cas, Mode)
    ).

conditions_ok(Cond, Mode, K, KBase, G, GBase, Inc, Pol) :-
    (   memberchk(modes(Ms), Cond) -> memberchk(Mode, Ms) ; memberchk(mode(M0), Cond) -> Mode == M0 ; Mode == complet ),
    ( memberchk(k(K0), Cond) -> K == K0 ; K == KBase ),
    ( memberchk(graphe(G0), Cond) -> G == G0 ; G == GBase ),
    ( memberchk(inc(I0), Cond) -> Inc == I0 ; Inc == none ),
    ( memberchk(politique(P0), Cond) -> Pol == P0 ; Pol == historique ).

% =====================================================================================================================
% Le jugement d'une instance
% =====================================================================================================================

% ksa_juger(+Inst, -Juge) : Juge = juge(Id, Cas, Mode, Verdict, Differentiel, NonCalcules)
ksa_juger(Inst, juge(Id, Cas, Mode, Verdict, Diff, NonCalc)) :-
    get_dict(id, Inst, Id), get_dict(cas, Inst, Cas), get_dict(mode, Inst, Mode),
    ksa_attendu_de(Inst, Att, RaisonAtt),
    (   RaisonAtt \== ok
    ->  Verdict = non_juge(RaisonAtt), Diff = [], NonCalc = []
    ;   executer_borne(Inst, Res),
        get_dict(bilan, Res, Bilan),
        (   Bilan = saute(S)
        ->  Verdict = non_juge(saute(S)), Diff = [], NonCalc = []
        ;   Att = attendu(_, Statut, Hyps, Posts, Details, _),
            partition(non_calcule, Details, NonCalc, Calc),
            differentiel(Res, Diff),
            (   Statut = erreur(T)
            ->  verdict_erreur(Bilan, Res, T, Verdict)
            ;   verdict_normal(Inst, Res, Bilan, Statut, Hyps, Posts, Calc, Verdict) ) )
    ).

% une instance qui ne termine pas (un mutant qui boucle) est un écart, jamais un blocage
executer_borne(Inst, Res) :-
    catch(call_with_time_limit(60, ksa_executer(Inst, Res)), time_limit_exceeded,
          ( get_dict(id, Inst, Id), get_dict(cas, Inst, Cas), get_dict(mode, Inst, Mode),
            Res = res{id: Id, cas: Cas, mode: Mode, bilan: erreur(delai, time_limit_exceeded), etapes: [], anomalies: []} )).

non_calcule(incompletude(_)).
non_calcule(combinaison_nulle(_)).
non_calcule(existence_certification(_)).

% l'erreur attendue doit venir du NOYAU (étape `noyau` du harnais), non de la référence ni du vérificateur : un noyau sans contrôle qui ne lève rien
% est un écart même si la référence lève l'erreur
verdict_erreur(Bilan, Res, T, Verdict) :-
    get_dict(etapes, Res, Es),
    (   memberchk(noyau-exc(error(E, _)), Es), nonvar(E), E = T
    ->  Verdict = ok
    ;   memberchk(noyau-exc(Autre), Es)
    ->  Verdict = ko([erreur_autre(noyau, Autre)])
    ;   Bilan \== ok
    ->  Verdict = ko([erreur_hors_noyau(Bilan), attendue(T)])
    ;   Verdict = ko([aucune_erreur_du_noyau(attendue(T))]) ).

verdict_normal(Inst, Res, Bilan, Statut, Hyps, Posts, Details, Verdict) :-
    (   Bilan \== ok -> Verdict = ko([bilan(Bilan)])
    ;   get_dict(etapes, Res, Es),
        memberchk(noyau-ok(noyau(StObs, _, _, HsObs, _)), Es),
        findall(R, ecart(Statut, Hyps, Posts, Details, Inst, Es, StObs, HsObs, R), Rs),
        (   Rs == [] -> Verdict = ok ; Verdict = ko(Rs) ) ).

ecart(Statut, _, _, _, _, _, StObs, _, statut(attendu(Statut), obtenu(StObs))) :- Statut \== StObs.
ecart(Statut, Hyps, _, _, _, _, Statut, HsObs, hypotheses(attendues(Hyps), obtenues(Ns))) :-
    Hyps \== sans_objet,
    maplist(norm_hyps, HsObs, Ns),
    \+ hyps_ok(Hyps, Ns).
ecart(Statut, _, Posts, _, _, Es, Statut, _, postulats(attendus(Posts), obtenus(Obs))) :-
    Posts \== sans_objet,
    memberchk(sortie-SR, Es),
    (   SR = ok(sortie(Codes, _, _)) -> findall(P, ( member(c(_, _, Ps, _, _), Codes), member(P, Ps) ), Ps0), sort(Ps0, Obs)
    ;   Obs = sortie_indisponible ),
    msort(Posts, PostsT), PostsT \== Obs.
ecart(Statut, _, _, Details, Inst, _, Statut, _, refutation(attendue(Src), obtenue(Obs))) :-
    memberchk(refutation(documentaire(Src)), Details),
    source_refutation(Inst, Obs),
    Obs \== documentaire(Src).

hyps_ok(non_vides, Ns) :- !, member(N, Ns), N \== [], !.
hyps_ok(Attendues, Ns) :- maplist(norm_hyp_attendue, Attendues, A0), sort(A0, A), memberchk(A, Ns).

norm_hyps(Hs, Ns) :- maplist(norm_hyp, Hs, Ns0), sort(Ns0, Ns).
norm_hyp(hyp(N, connaissance(F, _, _)), N-F) :- !.
norm_hyp(hyp(N, T), N-T).
norm_hyp_attendue(hyp(N, connaissance(F, _)), N-F) :- !.
norm_hyp_attendue(hyp(N, T), N-T).

% la source d'une réfutation documentaire : un second appel du noyau (le harnais n'en garde que le compte)
source_refutation(Inst, Obs) :-
    get_dict(id, Inst, Id), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques),
    get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ), get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q),
    KOpts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)],
    catch(( ksa_k:ksa_k_temporaire(Id, Mode, Marques, KOpts, ksa_juge:refutations(LT, LQ, G0, Q, Rs)), Obs0 = Rs ),
          E, Obs0 = exception(E)),
    (   is_list(Obs0), Obs0 = [S|_] -> Obs = documentaire(S) ; Obs = Obs0 ),
    satisfaction:oublier_tables.

refutations(LT, LQ, G0, Q, Rs, K) :-
    ksa_harnais:ksa_graphe_de(LT, G0, G),
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(_, Els, _)),
    findall(S, ( member(refutation(_, _, Ds), Els), member(documentaire(S), Ds) ), Rs).

differentiel(Res, Diff) :-
    findall(A, ( get_dict(anomalies, Res, As), member(A, As) ), Diff).

% =====================================================================================================================
% F2-P2 (comparaison de K et de K⁻) et la limite L-INC6 (AMENDEMENT_CAMPAGNE_A_V2.md, § 2.2 F2-P2, § 3.1 F8i)
% =====================================================================================================================
% ksa_ecart_k_k_moins(+Inst, -Ecart) : le statut du noyau sous K et sous K⁻ (les marques de K sans les arêtes d'alias non certaines réfutées, calculées sur la
% STRUCTURE par ksa_struct:ksa_conflits/2, jamais sur une sortie), et la classe de l'écart :
%   Ecart = egal(S)                    mêmes statuts (K sans arête réfutée : K = K⁻)
%         | k_moins_fort(S, Sm)        K est moins fort que K⁻ : une prudence due à un alias réfuté (INC-6, D26, distinction supposée…), comptée par site
%         | k_plus_fort(Classe, S, Sm) K est plus fort que K⁻ : un statut plus élevé dans l'ordre etablie > etablie_sous_hypotheses > autre
%         | limite_non_couverte(l_inc6, Forme, S)   la limite déclarée que la garde ne couvre pas (voir limite_non_couverte/4), comptée à part
%   Classe : l_inc6 pour une instance de la famille F8i (limite déclarée L-INC6, amendement du 20/12 : « le juge classe un écart de F8i comme L-INC6 ») ;
%            limite_b5 pour une instance de F8 (la limite déclarée de B5, F-0) ; hors_limite_declaree pour toute autre famille : un écart que la spécification
%            ne déclare pas, ESCALADE (jamais rangé dans une limite par défaut).
% La classe suit la FAMILLE de l'instance, comme le dit l'amendement ; le mécanisme (INC-6 ou INC-5) se lit à part (ksa_struct:ksa_flags/7 de la requête).
ksa_ecart_k_k_moins(Inst, Ecart) :-
    get_dict(marques, Inst, Ms), ksa_struct:ksa_conflits(Ms, Cs),
    statut_du_noyau(Inst, S),
    (   Cs == [] -> Base = egal(S)
    ;   ksa_marques_sans_aretes(Ms, Ms2), put_dict(marques, Inst, Ms2, Inst2), statut_du_noyau(Inst2, Sm),
        get_dict(famille, Inst, Fam),
        (   S == Sm -> Base = egal(S)
        ;   rang_statut(S, R), rang_statut(Sm, Rm),
            (   R > Rm -> classe_limite(Fam, C), Base = k_plus_fort(C, S, Sm)
            ;   R < Rm -> Base = k_moins_fort(S, Sm)
            ;   Base = egal_au_rang(S, Sm) ) ) ),
    limite_non_couverte(Inst, Cs, Base, Ecart).

% L-INC6 non couverte (amendement du 20/12 : la limite déclarée, 19/12 ; revue sémantique du 20/12 : X1 et X2). K et K⁻ ont le même statut `etablie`, et pourtant la
% conclusion est à vérité vide (aucun monde admissible, lecture d'O2 : S-vraie par vacuité). Ce n'est pas un écart « K plus fort que K⁻ » : K⁻ garde le chemin réfuté
% qui lève INC-6, et la garde C_E ne le voit pas (aucune arête réfutée, ou une preuve « indépendante » observée sous K⁻). Le juge le range à part, jamais dans
% k_plus_fort, jamais dans egal :
%   limite_non_couverte(l_inc6, x1, etablie)   aucune arête réfutée (K = K⁻) ; un chemin d'alias relie deux classes certainement distinctes
%   limite_non_couverte(l_inc6, x2, etablie)   une arête réfutée, et le chemin réfuté reste dans K⁻ (V⁻ = accepte : la garde voit une preuve indépendante)
% Conditions (structurelles, jamais lues sur une sortie) : famille f8i, mode complet, statut `etablie` sous K et sous K⁻, chemin réfuté restant, vérité vide.
limite_non_couverte(Inst, Cs, egal(etablie), Ecart) :-
    get_dict(famille, Inst, f8i), get_dict(mode, Inst, complet),
    get_dict(marques, Inst, Ms), get_dict(lt, Inst, LT), get_dict(graphe, Inst, G),
    ksa_struct:ksa_chemin_refute_restant(Ms),
    ksa_struct:ksa_verite_vide_structurelle(Ms, LT, G), !,
    (   Cs == [] -> Forme = x1 ; Forme = x2 ),
    Ecart = limite_non_couverte(l_inc6, Forme, etablie).
limite_non_couverte(_, _, Base, Base).

classe_limite(f8i, l_inc6) :- !.
classe_limite(f8, limite_b5) :- !.
classe_limite(_, hors_limite_declaree).

rang_statut(etablie, 3) :- !.
rang_statut(etablie_sous_hypotheses, 2) :- !.
rang_statut(_, 1).

% les marques de K sans les arêtes d'alias non certaines réfutées (les alias certains ne sont jamais réfutés)
ksa_marques_sans_aretes(Ms, Ms2) :-
    ksa_struct:ksa_conflits(Ms, Cs),
    findall(M, ( member(M, Ms), \+ ( member(conflit(U, V, _), Cs), arete(M, U, V) ) ), Ms2).
arete(prop(alias(A, B), _), U, V) :- ( A-B == U-V ; A-B == V-U ), !.
arete(cont(alias(A, B), _), U, V) :- ( A-B == U-V ; A-B == V-U ), !.

% le statut du noyau (satisfaction:satisfaire/5) sur une instance, K construit en mémoire
statut_du_noyau(Inst, Statut) :-
    get_dict(id, Inst, Id), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques),
    get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ), get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q),
    ksa_k:ksa_k_temporaire(Id, Mode, Marques, [], ksa_juge:statut_(LT, LQ, G0, Q, Statut)),
    satisfaction:oublier_tables.
statut_(LT, LQ, G0, Q, Statut, K) :-
    ksa_harnais:ksa_graphe_de(LT, G0, G),
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(Statut, _, _)).

% =====================================================================================================================
% L'exécution en série et l'export
% =====================================================================================================================

ksa_juger_tout(Juges) :-
    ksa_instances_ksa1(Is),
    findall(J, ( member(I, Is), ksa_juger(I, J) ), Juges).

main :-
    current_prolog_flag(argv, Argv), options(Argv, Opts),
    ksa_instances:ksa_charger_cas,
    (   memberchk(cas(Cs), Opts)
    ->  findall(I, ( member(C, Cs), ksa_instances_du_cas(C, Is), member(I, Is) ), Insts)
    ;   ksa_instances_ksa1(Insts) ),
    (   memberchk(attendus(FA), Opts)
    ->  setup_call_cleanup(open(FA, write, SA, [encoding(utf8)]), forall(member(I, Insts), ecrire_attendu(SA, I)), close(SA)),
        halt(0)
    ;   true ),
    findall(J, ( member(I, Insts), ksa_juger(I, J) ), Juges),
    (   memberchk(sortie(F), Opts) -> setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ecrire(S, Juges), close(S))
    ;   ecrire(current_output, Juges) ).

options([], []).
options(['--cas', A|T], [cas(Cs)|O]) :- !, atomic_list_concat(Cs, ',', A), options(T, O).
options(['--sortie', F|T], [sortie(F)|O]) :- !, options(T, O).
options(['--attendus', F|T], [attendus(F)|O]) :- !, options(T, O).
options([X|_], _) :- domain_error(option_de_ksa_juge, X).

ecrire(S, Juges) :-
    forall(member(juge(Id, Cas, Mode, V, Diff, NC), Juges),
           ( verdict_json(V, VJ, Raisons), terme_texte(Diff, DT), terme_texte(NC, NT),
             json_write_dict(S, _{instance: Id, cas: Cas, mode: Mode, verdict: VJ, raisons: Raisons, differentiel: DT, non_calcules: NT},
                             [width(0)]), nl(S) )).

verdict_json(ok, "ok", []).
verdict_json(ko(Rs), "ko", Ts) :- maplist(terme_texte, Rs, Ts).
verdict_json(non_juge(R), "non_juge", [T]) :- terme_texte(R, T).

terme_texte(T, S) :- format(string(S), "~q", [T]).

% --- l'export des attendus (pour le juge d'O1) -----------------------------------------------------------------------------------
% Texte normalisé, sans espace : hypothèse « Nature-Fait » (la provenance d'un fait de connaissance n'est pas comparée), terme d'erreur,
% détails. Les attendus ne sont qu'ÉCRITS ici, jamais modifiés.
ecrire_attendu(S, Inst) :-
    get_dict(id, Inst, Id), get_dict(cas, Inst, Cas),
    ksa_attendu_de(Inst, Att, Raison),
    (   Raison == ok
    ->  Att = attendu(_, Statut, Hyps, Posts, Details, _),
        (   Statut = erreur(T) -> St = _{erreur: ET}, texte_sans_espace(T, ET) ; St = Statut ),
        (   Hyps == sans_objet -> HJ = "sans_objet" ; Hyps == non_vides -> HJ = "non_vides"
        ;   maplist(hyp_texte, Hyps, HJ) ),
        (   Posts == sans_objet -> PJ = "sans_objet" ; PJ = Posts ),
        maplist(texte_sans_espace, Details, DJ),
        json_write_dict(S, _{instance: Id, cas: Cas, attendu: true, statut: St, hypotheses: HJ, postulats: PJ, details: DJ}, [width(0)])
    ;   json_write_dict(S, _{instance: Id, cas: Cas, attendu: false, raison: Raison}, [width(0)]) ),
    nl(S).
hyp_texte(H, T) :- norm_hyp_attendue(H, NF), texte_sans_espace(NF, T).
texte_sans_espace(T, S) :-
    format(string(S0), "~q", [T]), split_string(S0, " ", "", Ps), atomics_to_string(Ps, S).
