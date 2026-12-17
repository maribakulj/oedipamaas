:- encoding(utf8).
/*  Campagne A, lot A7 : les OBSERVATIONS DU NOYAU sur les instances exportées (outil de mesure, hors du dépôt ; aucun fichier du dépôt n'est modifié).

    KSA_DEPOT=/tmp/wt-ca swipl -g main -t halt obs_noyau.pl -- ENTREE.jsonl SORTIE.jsonl

    Pour chaque instance du fichier d'export d'A2 (le MÊME fichier que lisent O1 et O2), une ligne JSON :
      - le bilan du harnais d'A2 (ksa_harnais:ksa_executer/3 : noyau, vue, référence, vérificateur, sortie) et ses constats (anomalies) ;
      - le statut du noyau, la complétude, les certifications (σ, classe, hypothèses, postulats par preuve : sortie_noyau:postulats_de_preuve/3,
        le calcul de B1 du noyau lui-même), les réfutations (σ, fondements), les substitutions non certifiées / contradictoires ;
      - les codes de la sortie (notation, statut, qualification.postulats, exploitable, raison) sous usage « tests » (AFF-1, AFF-5) ;
      - G-6 : si un code porte un postulat, la même sortie avec usage « normal » forcé (exploitable ?).
    Aucun attendu n'est lu. Aucun repli : une exception du noyau est consignée telle quelle (champ `erreur`), jamais avalée. Seules les instances
    sans interrupteur d'INC-6 et à politique `historique` sont exécutées (les autres : `saute`, comme dans le harnais).  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(readutil)).

:- ( getenv('KSA_DEPOT', D) -> true ; D = '/tmp/wt-ca' ),
   atom_concat(D, '/tests/plunit/campagne_a/', P), asserta(user:file_search_path(ksa_a, P)),
   atom_concat(D, '/oedipamaas/socle/', S), asserta(user:file_search_path(socle_a, S)).
:- use_module(ksa_a(ksa_k)).
:- use_module(ksa_a(ksa_instances)).
:- use_module(ksa_a(ksa_harnais)).
:- use_module(ksa_a(ksa_export)).
:- use_module(ksa_a(ksa_juge), []).
:- use_module(socle_a(satisfaction), []).
:- use_module(socle_a(sortie_noyau), []).

main :-
    current_prolog_flag(argv, [Entree, Sortie]),
    ksa_instances:ksa_charger_cas,
    ksa_lire_instances(Entree, Objets),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                       forall(member(O, Objets),
                              ( ksa_instance_de_json(O, Inst), observer(Inst, D), json_write_dict(S, D, [width(0)]), nl(S) )),
                       close(S)).

texte(T, S) :- format(string(S), "~q", [T]).
texte_ns(T, S) :- ksa_juge:texte_sans_espace(T, S).

observer(Inst, Dict) :-
    get_dict(id, Inst, Id), get_dict(cas, Inst, Cas), get_dict(mode, Inst, Mode), get_dict(famille, Inst, Fam),
    get_dict(source, Inst, Source),
    ( Source = genere(Gr, _) -> true ; Gr = null ),
    ksa_harnais:ksa_executer(Inst, [], Res),
    get_dict(bilan, Res, Bilan), get_dict(etapes, Res, Etapes), get_dict(anomalies, Res, Anoms),
    bilan_json(Bilan, BJ), maplist(texte, Anoms, AnomsT),
    Base = _{instance: Id, id: Cas, famille: Fam, mode: Mode, graine: Gr, bilan: BJ, anomalies: AnomsT},
    (   memberchk(noyau-ok(noyau(Statut, _, Complet, _, _)), Etapes)
    ->  noyau_json(Inst, Statut, Complet, N1),
        sortie_json(Etapes, Sj),
        verifs_json(Etapes, Vj),
        g6(Inst, Sj, G6),
        Dict = Base.put(N1).put(_{sortie: Sj, verificateur: Vj, g6: G6, erreur: null})
    ;   memberchk(noyau-exc(E), Etapes)
    ->  texte(E, ET), Dict = Base.put(_{statut: null, erreur: ET})
    ;   Dict = Base.put(_{statut: null, erreur: "saute_ou_echec"})
    ).

bilan_json(ok, "ok") :- !.
bilan_json(B, S) :- texte(B, S).

% la seconde exécution du noyau, avec le module de K sous la main (postulats par preuve)
noyau_json(Inst, Statut, Complet, J) :-
    get_dict(id, Inst, Id), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques), get_dict(source, Inst, Source),
    ( Source == ksa1 -> KOpts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)] ; KOpts = [] ),
    setup_call_cleanup(true,
                       ksa_k:ksa_k_temporaire(Id, Mode, Marques, KOpts, user:corps(Inst, J0)),
                       satisfaction:oublier_tables),
    J = J0.put(_{statut: Statut, complet: Complet}).

corps(Inst, J, K) :-
    get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ), get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q),
    ksa_harnais:ksa_graphe_de(LT, G0, G),
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(_, Els, _)),
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)], vue(Cert, Contra, NonCert, Fausses)),
    findall(_{sigma: SJ, classe: Cl, hypotheses: Hs, postulats: Ps, preuves: NP},
            ( member(cert(Classe, Sigma, _), Cert), sigma_json(Sigma, SJ), classe_hyps(Classe, Cl, Hs0), maplist(hyp_texte, Hs0, Hs),
              findall(Po, ( member(P, Els), P = preuve(_, _, _, Sg, _, _), Sg == Sigma, sortie_noyau:postulats_de_preuve(K, P, Po) ), Ps0),
              sort(Ps0, Ps),
              aggregate_all(count, ( member(P, Els), P = preuve(_, _, _, Sg2, _, _), Sg2 == Sigma ), NP) ),
            Certs),
    findall(_{sigma: SJ, fondements: Fs},
            ( member(refutation(Sigma, _, Fo), Els), sigma_json(Sigma, SJ), maplist(texte_ns, Fo, Fs) ),
            Refs),
    findall(SJ, ( member(S, Fausses), sigma_json(S, SJ) ), FaussesJ),
    findall(SJ, ( member(S, Contra), sigma_json(S, SJ) ), ContraJ),
    findall(SJ, ( member(S, NonCert), sigma_json(S, SJ) ), NonCertJ),
    J = _{certifications: Certs, refutations: Refs, fausses: FaussesJ, contradictoires: ContraJ, non_certifiees: NonCertJ}.

classe_hyps(vraie, "vraie", []) :- !.
classe_hyps(sous_hypotheses(Hs), "sous_hypotheses", Hs).

hyp_texte(H, T) :- ksa_juge:norm_hyp(H, NF), texte_ns(NF, T).

sigma_json(Sigma, J) :-
    findall(K-V, ( member(v(X)-E, Sigma), K = X, V = E ), Ps0), sort(Ps0, Ps),
    dict_create(J, _, Ps).

sortie_json(Etapes, J) :-
    (   memberchk(sortie-ok(sortie(Codes, NEc, Compl)), Etapes)
    ->  findall(_{notation: N, statut: St, postulats: Po, exploitable: Ex, raison: Ra}, member(c(N, St, Po, Ex, Ra), Codes), CJ),
        J = _{codes: CJ, ecartes: NEc, complet: Compl}
    ;   memberchk(sortie-exc(E), Etapes) -> texte(E, ET), J = _{erreur: ET}
    ;   J = _{erreur: "echec"}
    ).

verifs_json(Etapes, J) :-
    (   memberchk(verificateur-ok(verdicts(Vs)), Etapes)
    ->  length(Vs, N), include(==(accepte), Vs, Ac), length(Ac, NA), J = _{preuves: N, acceptees: NA}
    ;   J = _{preuves: null, acceptees: null}
    ).

% G-6 : la même exécution sous usage « normal » forcé, seulement si un code porte un postulat
g6(Inst, Sj, G6) :-
    (   get_dict(codes, Sj, Codes), member(C, Codes), get_dict(postulats, C, [_|_])
    ->  ksa_harnais:ksa_executer(Inst, [usage("normal")], Res), get_dict(etapes, Res, Es),
        (   memberchk(sortie-ok(sortie(Cs, _, _)), Es)
        ->  findall(_{notation: N, statut: St, postulats: Po, exploitable: Ex, raison: Ra}, member(c(N, St, Po, Ex, Ra), Cs), CJ),
            G6 = _{applicable: true, codes: CJ}
        ;   G6 = _{applicable: true, erreur: "sortie_indisponible"}
        )
    ;   G6 = _{applicable: false}
    ).
