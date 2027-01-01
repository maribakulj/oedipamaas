:- encoding(utf8).
/*  Campagne A, KSA-4 : la sortie du protocole 1.3 d'une instance, avec la garde C_E (SPEC_CE.md, § 3, § 5), K d'usage « normal ».

    ksa_sortie_normale(+Instance, -Codes)
        Exécute l'instance comme le fait la commande autour de la sortie : codage:coder/5 (sur un index d'une ligne), les verdicts du vérificateur sous K
        (accepte | rejete, chaînes), les verdicts sous K⁻ (accepte | rejete(Raisons)), puis sortie_noyau:codes_vers_json/5 avec reglage/5.
        Le K⁻ de ce module est construit INDÉPENDAMMENT de alias_refutes.pl : les marques de K sans les arêtes d'alias non certaines réfutées (ksa_struct:ksa_conflits/2,
        calculées sur la structure), même identifiant donc même version de K. Un K sans arête réfutée n'a pas de K⁻ (les verdicts K⁻ sont alors []).
        Codes : [c(Notation, Statut, Hypotheses, Exploitable, Raison)].  */
:- module(ksa_sortie, [ ksa_sortie_normale/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(sha)).
:- use_module('../../../oedipamaas/socle/codage', []).
:- use_module('../familles_d_essai', []).
:- use_module('../../../oedipamaas/socle/verificateur', []).
:- use_module('../../../oedipamaas/socle/sortie_noyau', []).
:- use_module(ksa_k).
:- use_module(ksa_struct).
:- use_module(ksa_harnais).
:- use_module('../libelles_d_essai', [libelle_d_essai/2]).

:- dynamic requetes_index:requete_compilee/8.

ksa_sortie_normale(Inst, Codes) :-
    get_dict(id, Inst, Id), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques),
    get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ), get_dict(graphe, Inst, G0), get_dict(requete, Inst, requete(_, F)),
    ksa_graphe_de(LT, G0, G),
    ksa_struct:ksa_conflits(Marques, Cs),
    (   Cs == [] -> Moins = aucun ; moins(Marques, Cs, MM), Moins = k_moins(MM) ),
    ksa_k:ksa_k_temporaire(Id, Mode, Marques, [], ksa_sortie:corps(Id, Mode, LQ, G, F, Moins, Codes)),
    satisfaction:oublier_tables.

moins(Marques, Cs, MM) :-
    findall(M, ( member(M, Marques), \+ ( member(conflit(U, V, _), Cs), arete(M, U, V) ) ), MM).
arete(prop(alias(A, B), _), U, V) :- ( A-B == U-V ; A-B == V-U ), !.
arete(cont(alias(A, B), _), U, V) :- ( A-B == U-V ; A-B == V-U ), !.

corps(Id, Mode, LQ, G, F, Moins, Codes, K) :-
    setup_call_cleanup(installer(zz, LQ, F, Sv),
        (   codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)], R),
            findall(P, ( member(code(_, S, Det, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]), member(P, Det), P = preuve(_, _, _, _, _, _) ), Ps),
            Q = requete(zz, F),
            findall(H-V, ( member(P, Ps), variant_sha1(P, H), verificateur:verifier(K, G, Q, LQ, P, V0), ( V0 == accepte -> V = "accepte" ; V = "rejete" ) ), Vs),
            (   Moins = k_moins(MM)
            ->  ksa_k:ksa_k_temporaire(Id, Mode, MM, [], ksa_sortie:verifs(G, Q, LQ, Ps, VsM))
            ;   VsM = [] ),
            sortie_noyau:kctx_de(K, "normal", KC),
            sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
            findall(c(N, St, Hs, Ex, Ra),
                    ( member(J, Js), get_dict(notation, J, N), get_dict(satisfaction, J, Sa), get_dict(statut, Sa, St), get_dict(hypotheses, J, Hs),
                      get_dict(exploitabilite, J, E), get_dict(exploitable, E, Ex), get_dict(raison, E, Ra) ),
                    Codes) ),
        retablir(Sv)).
verifs(G, Q, LQ, Ps, VsM, Km) :- findall(H-V, ( member(P, Ps), variant_sha1(P, H), verificateur:verifier(Km, G, Q, LQ, P, V) ), VsM).

installer(Cas, LQ, F, sauve(Index, Familles)) :-
    findall(r(A, B, C, D, E, St, Rs, Fa), requetes_index:requete_compilee(A, B, C, D, E, St, Rs, Fa), Index),
    findall(Fs, codage:familles_justifiees(Fs), Familles),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    familles_d_essai:famille_de_l_index(classe, F, Famille),
    assertz(requetes_index:requete_compilee(Cas, LQ, classe, requete(Cas, F), aucune, compilee, [], Famille)),
    libelle_d_essai(Cas, LQ),
    retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes,
    codage:reindexer.
retablir(sauve(Index, Familles)) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(r(A, B, C, D, E, St, Rs, Fa), Index), assertz(requetes_index:requete_compilee(A, B, C, D, E, St, Rs, Fa))),
    retractall(codage:familles_justifiees(_)),
    forall(member(Fs, Familles), assertz(codage:familles_justifiees(Fs))),
    codage:reindexer.
