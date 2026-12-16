/*  Outil de mesure de la politique de préférence (docs/POLITIQUE_PREFERENCE.md, § 9, M1 à M7), HORS du dépôt.

    Justification du langage et du lieu (docs/ARCHITECTURE_LANGAGES.md, § 5) : c'est un outil de mesure, pas un composant du moteur ; il est
    écrit en Prolog parce qu'il appelle le noyau et ses lecteurs tels quels (satisfaction:satisfaire/5, codage:coder/5, les mêmes que la
    commande). Aucune règle du noyau n'est refaite. Le code chargé est celui du worktree /home/user/oedipamaas-pref-wt (commit c5f8ca7, arbre
    propre) ; rien n'est écrit dans le dépôt, dans K ni dans la base. Construit d'après outils/bancs/mesurer_moteur.pl, outils/vertical/coder.pl et
    les outils de rejeu de precision_codage_libre/ (rejeu_phase_b.pl), dont il garde les appels du noyau et le calcul de `visee/5`.

        swipl --stack-limit=3g mesure_pref.pl MODE BASE ENTREE SORTIE_DIR --k DOSSIER --preference NOM [--reglage complet|production]

    MODE paires   ENTREE : entree_paires.json (1494 paires de c5 : id, n, langue, langue_requete, description, suffisante) ;
                  SORTIE_DIR/paires.jsonl : une ligne par paire (statut, complétude, TOUTES les preuves : leurs liens, le sens témoin de
                  chaque appui lexical, son rang, son coût L, les hypothèses), le nombre d'appels à compatibles/5, les temps.
    MODE codage   ENTREE : textes.json (200 fiches, 600 textes ; celui de la sélectivité c5) ; SORTIE_DIR/codage.jsonl : une ligne par
                  texte (le résultat de codage:coder/5 comme coder.pl, plus les preuves compactes de chaque code conditionnel, DANS
                  L'ORDRE DU MOTEUR) ; SORTIE_DIR/alternatives.jsonl : pour chaque clé (langue du texte, langue de la requête, catégorie,
                  mot, type) tous les sens témoins que satisfaction:liens_pos/7 calcule, avec leur rang et leur coût de connaissance.
    --reglage complet      (défaut) les réglages de la mesure c5 : le budget par défaut du noyau (satisfaction:budget/1) pour le codage,
                           budget(inf) pour les paires ; aucune échéance du noyau ; garde-fou de mur de OEDIPAMAAS_DELAI secondes par
                           texte (300 : celui de la mesure c5), temps(120) et 1e9 inférences par paire (comme la mesure c5 des paires).
    --reglage production   le budget du noyau et une échéance de 30 s par texte ou par paire (celles de la commande, sans la vérification).
    L'index des rangs est TOUJOURS chargé (par preparer_politique/3) pour que le rang de chaque témoin soit mesuré aussi sous historique ;
    sous historique le noyau n'appelle jamais ce module (docs/POLITIQUE_PREFERENCE.md, § 7.1).
    Deux enveloppes de mesure (library(prolog_wrap)) : satisfaction:compatibles/5 (un compteur) et satisfaction:hypotheses_d_appui/5
    (le coût L de chaque appui, noté à son calcul). Elles ne modifient aucun résultat.  */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-pref-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(time)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(prolog_wrap)).
:- use_module('/home/user/oedipamaas-pref-wt/outils/noyau/choix_k').

:- dynamic key_id/6, analyse/1, flux_alt/1, lrec/4.

main :-
    current_prolog_flag(argv, [Mode, Base, Entree, Dir|Args]),
    options_k(Args, OptsK, Opt),
    opt(Opt, '--preference', Pref, historique),
    opt(Opt, '--reglage', Reglage, complet),
    must_be(oneof([paires, codage]), Mode),
    must_be(oneof([complet, production]), Reglage),
    make_directory_path(Dir),
    nb_setval(reglage, Reglage), nb_setval(preference, Pref),
    directory_file_path(Dir, 'alternatives.jsonl', FAlt),
    open(FAlt, write, SAlt, [encoding(utf8)]), assertz(flux_alt(SAlt)),
    get_time(Tb0), statistics(cputime, Cb0),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/requetes_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(codage)), codage:indexer,
    use_module(socle(satisfaction)), use_module(socle(verificateur)), use_module(socle(conllu)), use_module(socle(udpipe)),
    use_module(socle(assertions)), use_module(socle(preference)),
    valider_et_choisir_k(OptsK, KInfo), k_module(KInfo, Km), k_mode_json(KInfo, KMode),
    nb_setval(k_choisi, Km),
    get_time(Tk), statistics(cputime, Ck), rss(RssK, _),
    preference:controler_registre,
    get_time(Ti0), statistics(cputime, Ci0),
    preference:preparer_politique(rang_traduction_cumule, Base, DescIndex),
    get_time(Ti1), statistics(cputime, Ci1), rss(RssI, _),
    installer_enveloppes,
    format(user_error, "K charge a ~w~n", [Tk]),
    Charge = _{base_et_k_mur: Tk - Tb0, base_et_k_cpu: Ck - Cb0, rss_apres_k_ko: RssK,
               index_mur: Ti1 - Ti0, index_cpu: Ci1 - Ci0, rss_apres_index_ko: RssI},
    get_time(D0),
    (   Mode == paires -> passe_paires(Km, Entree, Dir, Pref, Reglage)
    ;   passe_codage(Km, Entree, Dir, Pref, Reglage)
    ),
    get_time(D1),
    close(SAlt),
    findall(A, analyse(A), As),
    version_du_code(Co, Mod),
    statistics(cputime, CpuTotal), rss(_, Hwm),
    ( getenv('OEDIPAMAAS_DELAI', Gd) -> true ; Gd = aucune ),
    atom_string(Pref, PrefS),
    evaluer(Charge, ChargeE),
    ( preference:politique(Pref, Vp, _) -> true ; Vp = null ),
    Mur is D1 - D0, Cpu is CpuTotal,
    directory_file_path(Dir, 'passe.json', FPass),
    setup_call_cleanup(open(FPass, write, S2, [encoding(utf8)]),
        json_write_dict(S2, _{mode: Mode, entree: Entree, k_mode: KMode, preference: PrefS, version_politique: Vp, reglage: Reglage,
                              analyses: As, debut: D0, fin: D1, mur_traitement: Mur, cpu_total: Cpu, pic_rss_ko: Hwm,
                              chargement: ChargeE, commit: Co, arbre_modifie: Mod, garde_mur_par_texte: Gd,
                              index: DescIndex.index}, [width(140)]), close(S2)),
    format(user_error, "fini~n", []).

opt(Opt, Nom, V, Def) :- ( append(_, [Nom, V0|_], Opt) -> atom_string(V, V0) ; V = Def ).

% --- les enveloppes de mesure ----------------------------------------------------------------------------------------------------------
installer_enveloppes :-
    wrap_predicate(satisfaction:compatibles(_, _, _, _, _), mesure_compat, W1, ( flag(compat_appels, N, N + 1), W1 )),
    wrap_predicate(satisfaction:hypotheses_d_appui(_, _, Ai, Ap, Hs), mesure_l, W2, ( W2, mesure_pref:noter_l(Ai, Ap, Hs) )).

noter_l(Ai, appui(O, _, _, Lien), Hs) :-
    length(Hs, L),
    (   ground(Ai-O-Lien) -> term_hash(Ai-O-Lien, H), ( lrec(H, Ai, O-Lien, _) -> true ; assertz(lrec(H, Ai, O-Lien, L)) )
    ;   true
    ).
% l'atome d'une justification est écrit avec les variables v(N) ; candidats_d_atome/5 a posé la substitution (lie/3) : on l'applique
% (Sigma = 4e argument de la preuve, nb_setval(sigma, X4) posé par preuve_json/3) avant de chercher le coût L enregistré
l_de(A, appui(O, _, _, Lien), L) :- !,
    nb_getval(sigma, X4), applique_sigma(X4, A, Ai),
    (   ground(Ai-O-Lien), term_hash(Ai-O-Lien, H), lrec(H, Ai, O-Lien, L0) -> L = L0 ; L = null ).
l_de(_, _, null).
applique_sigma(X4, T, R) :-
    (   compound(T), T = v(_), memberchk(T-E, X4) -> R = E
    ;   compound(T) -> T =.. [F|As], maplist(applique_sigma(X4), As, Rs), R =.. [F|Rs]
    ;   R = T ).
reset_compteurs :- flag(compat_appels, _, 0), retractall(lrec(_, _, _, _)).

rss(Ko, Hwm) :-
    catch(( read_file_to_string('/proc/self/status', S, []), split_string(S, "\n", "", Ls),
            champ(Ls, "VmRSS:", Ko), champ(Ls, "VmHWM:", Hwm) ), _, ( Ko = null, Hwm = null )).
champ(Ls, Nom, V) :-
    (   member(L, Ls), string_concat(Nom, Rest, L), split_string(Rest, " ", " \t", Ps), member(P, Ps), number_string(V0, P) -> V = V0 ; V = null ).

% --- utilitaires ------------------------------------------------------------------------------------------------------------------------
s(T, S) :- format(string(S), "~w", [T]).
sq(T, S) :- format(string(S), "~q", [T]).
lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).
evaluer(M0, M) :- dict_pairs(M0, T, Ps0), findall(K-V, ( member(K-E, Ps0), ( number(E) -> V = E ; evaluable(E) -> V is E ; V = E ) ), Ps), dict_pairs(M, T, Ps).
evaluable(E) :- compound(E), E =.. [Op, _, _], memberchk(Op, [-, +]).

atome_lex(type(_, T), n, T).
atome_lex(genre(T), n, T).
atome_lex(evenement(_, T), v, T).
atome_lex(propriete(_, T), a, T).
atome_lex(relation(_, T, _), r, T).

lien_mot(couverture(W, _, _), W).
lien_mot(chemin(W, _), W).

rang_de(LT, Cat, W, S0, R) :-
    (   catch(preference:rang_du_sens(LT, Cat, W, S0, R0), _, fail) -> R = R0 ; R = null ).

% l'identifiant de la clé (LT, LQ, Cat, W, T) ; la table des alternatives est écrite une fois par clé
cle_alt(K, LT, LQ, Cat, W, T, Id) :-
    (   key_id(LT, LQ, Cat, W, T, Id) -> true
    ;   flag(cles_alt, Id, Id + 1),
        assertz(key_id(LT, LQ, Cat, W, T, Id)),
        alt_json(K, LT, LQ, Cat, W, T, Id, J),
        flux_alt(S), json_write_dict(S, J, [width(0)]), nl(S)
    ).

alt_json(K, LT, LQ, Cat, W, T, Id, _{id: Id, lt: LTs, lq: LQs, cat: Cat, w: Ws, t: Ts, alts: Aj}) :-
    s(LT, LTs), s(LQ, LQs), s(W, Ws), s(T, Ts),
    (   catch(satisfaction:liens_pos(K, LT, LQ, Cat, W, T, Liens), E, ( sq(E, Es), Liens = erreur(Es) ))
    ->  true ; Liens = [] ),
    (   Liens = erreur(Es0) -> Aj = erreur(Es0)
    ;   findall(A, ( member(l(S0, Lien, Hs, Extra), Liens), alt_un(LT, Cat, W, S0, Lien, Hs, Extra, A) ), Aj)
    ).
alt_un(LT, Cat, W, S0, Lien, Hs, Extra, _{s0: S0s, kind: Kd, nh: Nh, r: R, extra: Ex}) :-
    s(S0, S0s), length(Hs, Nh), s(Extra, Ex), rang_de(LT, Cat, W, S0, R),
    functor(Lien, Kd, _).

% --- une preuve ------------------------------------------------------------------------------------------------------------------------
lien_json(K, LT, LQ, C, A, appui(O, E, X, Lien), J) :- !,
    s(C, Cs), sq(A, As), sq(O, Os), sq(E, Es),
    l_de(A, appui(O, E, X, Lien), L),
    (   atome_lex(A, Cat, T), lien_mot(Lien, W)
    ->  cle_alt(K, LT, LQ, Cat, W, T, Id), s(Cat, Cats), s(W, Ws), s(T, Ts),
        lien_s0(Lien, S0, Sn, Kd), s(S0, S0s), s(Sn, Sns), rang_de(LT, Cat, W, S0, R), mot_k(K, LT, Cat, W, S0, Km),
        J = _{c: Cs, atome: As, o: Os, e: Es, cle: Id, cat: Cats, w: Ws, t: Ts, k: Kd, s0: S0s, sn: Sns, r: R, l: L, km: Km}
    ;   functor(Lien, Kd, _),
        J = _{c: Cs, atome: As, o: Os, e: Es, cle: null, k: Kd, l: L}
    ).
lien_json(_, _, _, C, A, Autre, _{c: Cs, atome: As, autre: Ss}) :- s(C, Cs), sq(A, As), sq(Autre, Ss).

% la clé de K sous laquelle le fait sens(LT, Cat, Mot, S0) existe, parmi les clés de recherche de W (cles_du_lemme/2 : la fonction de K)
mot_k(K, LT, Cat, W, S0, Km) :-
    (   catch(( k_cles:cles_du_lemme(W, Cles), member(Mot, Cles), K:sens(LT, Cat, Mot, S0) ), _, fail) -> s(Mot, Km) ; Km = null ).

% S0 : le sens témoin ; Sn : la fin du chemin (le sens atteint) ; pour une couverture, Sn = S0
lien_s0(couverture(_, S0, _), S0, S0, couverture).
lien_s0(chemin(_, Ch), S0, Sn, chemin) :- Ch = [S0|_], last(Ch, Sn).

preuve_json(K, preuve(Id0, Meta, Rg, X4, Js, Hs), _{regime: Rg, id: Ids, meta: Ms, x4: X4s, lt: LTs, lq: LQs, liens: Lj, nh: Nh, natures: Nats, sk: Sk, vecteur_l: Ls}) :-
    memberchk(langues(LT, LQ), Meta), s(LT, LTs), s(LQ, LQs), sq(Id0, Ids), sq(Meta, Ms), sq(X4, X4s), nb_setval(sigma, X4),
    findall(J, ( member(j(C, A, Ap), Js), lien_json(K, LT, LQ, C, A, Ap, J) ), Lj),
    findall(L, ( member(j(_, A, Ap), Js), l_de(A, Ap, L) ), Ls),
    length(Hs, Nh),
    findall(N, member(hyp(N, _), Hs), Ns0), msort(Ns0, Ns1), clumped(Ns1, Cl), dict_pairs(Nats, n, Cl),
    findall(F, ( member(hyp(_, connaissance(Fait, _, _)), Hs), Fait = sens(_, _, _, _), sq(Fait, F) ), Sk0), sort(Sk0, Sk).

% --- PHASE PAIRES ----------------------------------------------------------------------------------------------------------------------
passe_paires(K, Fichier, Dir, Pref, Reglage) :-
    lire(Fichier, Paires),
    findall(La, ( member(P, Paires), atom_string(La, P.langue) ), Ls0), sort(Ls0, Ls),
    directory_file_path(Dir, 'paires.jsonl', F),
    open(F, write, S, [encoding(utf8)]),
    forall(member(La, Ls),
           ( findall(P, ( member(P, Paires), atom_string(La, P.langue) ), Ps), lot_paires(La, Ps, K, Pref, Reglage, S) )),
    close(S).

lot_paires(La, Ps, K, Pref, Reglage, S) :-
    findall(T, ( member(P, Ps), T = P.description ), Textes), length(Textes, NT),
    get_time(A0), udpipe:analyser_lot(Textes, La, Phs), get_time(A1), Ma is A1 - A0,
    assertz(analyse(_{langue: La, textes: NT, mur: Ma})),
    forall(( nth1(I, Ps, P), nth1(I, Phs, Phrases) ),
           (   (   catch(paire(K, La, P, Phrases, Pref, Reglage, J0), E, ( print_message(error, E), fail )) -> J = J0
               ;   J = _{id: P.id, n: P.n, langue: La, echec: mesure}
               ),
               json_write_dict(S, J, [width(0)]), nl(S), flush_output(S) )).

paire(K, La, P, Phrases, Pref, Reglage, J) :-
    atom_string(Lq, P.langue_requete),
    term_string(Su, P.suffisante),
    get_time(T0),
    interpretation:interpreter(P.description, La, description, 0, Phrases, Fs),
    get_time(T1),
    reset_compteurs,
    (   Reglage == complet
    ->  Opts = [langue_requete(Lq), preference(Pref), budget(inf), temps(120)]
    ;   Ech is T0 + 30, Opts = [langue_requete(Lq), preference(Pref), echeance(Ech)]
    ),
    Imax = 1000000000,
    (   Su == aucune -> J0 = _{statut: sans_requete}
    ;   statistics(inferences, I0),
        catch(call_with_inference_limit(satisfaction:satisfaire(K, Fs, Su, Opts, R0), Imax, I), E, I = erreur(E)),
        get_time(T2), statistics(inferences, I1),
        (   I == inference_limit_exceeded -> J0 = _{statut: incomplet, detail: limite_d_inferences}
        ;   I = erreur(E1) -> sq(E1, Es), J0 = _{statut: erreur, detail: Es}
        ;   R0 = resultat(St, Els, Complet), detail_paire(K, St, Els, Complet, J1),
            Mn is T2 - T1, In is I1 - I0,
            J0 = J1.put(_{mur_noyau: Mn, inferences_noyau: In})
        )
    ),
    flag(compat_appels, Nc, Nc), Ml is T1 - T0,
    J = J0.put(_{id: P.id, n: P.n, langue: La, langue_requete: Lq, mur_lecture: Ml, appels_compatibles: Nc}).

detail_paire(K, Statut, Els, Complet, _{statut: Statut, complet: Complet, nb_preuves: N, preuves: Pjs}) :-
    memberchk(Statut, [etablie_sous_hypotheses, etablie]), !,
    length(Els, N), findall(Pj, ( member(Pr, Els), preuve_json(K, Pr, Pj) ), Pjs).
detail_paire(_, Statut, Els, Complet, _{statut: Statut, complet: Complet, elements: Es}) :-
    ( Els = [temps_depasse] -> Es = temps_depasse ; Es = autre ).

% --- PHASE CODAGE ----------------------------------------------------------------------------------------------------------------------
passe_codage(K, Entree, Dir, Pref, Reglage) :-
    get_time(D0), nb_setval(debut, D0),
    lire(Entree, Fiches0), notations(Entree, Fiches0, Fiches),
    findall(L-t(Kf, Genre, T, N), ( member(Fi, Fiches), atom_string(L, Fi.langue), Kf = Fi.k, atom_string(N, Fi.notation), textes(Fi, Genre, T) ), Ts),
    findall(L, member(L-_, Ts), Ls0), sort(Ls0, Ls),
    directory_file_path(Dir, 'codage.jsonl', FP),
    open(FP, write, SP, [encoding(utf8)]),
    forall(member(L, Ls), ( findall(X, member(L-X, Ts), Xs), lire_et_coder(K, L, Xs, SP, Pref, Reglage) )),
    close(SP).

textes(Fi, G, T) :- member(G, [positif, negatif, indetermine]), T = Fi.get(G).
notations(_, Fs, Fs) :- Fs = [F|_], get_dict(notation, F, _), !.
notations(Entree, Fs0, Fs) :-
    file_directory_name(Entree, D), directory_file_path(D, 'fiches.json', Ff), lire(Ff, Fis),
    maplist(avec_notation(Fis), Fs0, Fs).
avec_notation(Fis, F0, F) :- member(Fi, Fis), Fi.k =:= F0.k, !, F = F0.put(notation, Fi.notation).

lire_et_coder(K, L, Xs, SP, Pref, Reglage) :-
    findall(T, member(t(_, _, T, _), Xs), Textes),
    get_time(A0), statistics(cputime, C0),
    udpipe:analyser_lot(Textes, L, Ps),
    get_time(A1), statistics(cputime, C1), Ma is A1 - A0, Ca is C1 - C0, length(Textes, Nt),
    assertz(analyse(_{langue: L, textes: Nt, mur: Ma, cpu_prolog: Ca})),
    forall(( nth1(I, Xs, t(Kf, G, T, N)), nth1(I, Ps, Phrases) ),
           (   reset_compteurs,
               coder_texte(T, L, Phrases, Pref, Reglage, Res, Me),
               flag(compat_appels, Nc, Nc),
               ecrire_texte(K, SP, L, Kf, G, N, Res, Me, Nc),
               flush_output(SP) )).

% l'enregistrement d'un texte : les comptes et la visée (visee/5, celle de coder.pl), les codes de chaque statut autre que sans_suffisante,
% et, pour chaque code conditionnel, ses preuves compactes DANS L'ORDRE DU MOTEUR (aucun tri)
ecrire_texte(K, SP, L, Kf, G, N, Res, Me, Nc) :-
    visee(N, Res, non_controle, Me, V0), V = V0.put(mesure, Me),
    (   is_list(Res)
    ->  findall(C, ( member(code(Nc1, conditionnel, Ps, _), Res), code_compact(K, Nc1, Ps, C) ), Cj),
        findall(S0, member(code(_, S0, _, _), Res), Ss0), sort(Ss0, Ss1), subtract(Ss1, [sans_suffisante], Ss),
        findall(S-Ns, ( member(S, Ss), findall(Nn, member(code(Nn, S, _, _), Res), Ns0), sort(Ns0, Ns) ), Pst0),
        dict_pairs(Pst, s, Pst0),
        findall(Nn, ( member(code(Nn, _, _, annexe(Cx, _)), Res), Cx \== complet ), Inc0), sort(Inc0, Inc)
    ;   Cj = [], Pst = s{}, Inc = []
    ),
    D0 = _{k: Kf, g: G, langue: L, notation: N, v: V, conditionnels: Cj, codes_par_statut: Pst, codes_incomplets: Inc, appels_compatibles: Nc},
    json_write_dict(SP, D0, [width(0)]), nl(SP).

code_compact(K, Nc, Ps, _{n: Nc, ps: Pj}) :-
    findall(P, ( member(Pr, Ps), preuve_compacte(K, Pr, P) ), Pj).

preuve_compacte(K, preuve(_, Meta, _, Sig, Js, Hs), _{sg: Sgs, j: Jl, nh: Nh, n: Ns, sk: Sk, x: Nx}) :-
    memberchk(langues(LT, LQ), Meta), sq(Sig, Sgs),
    findall(Lj, ( member(j(_, A, appui(O, _, _, Lien)), Js), atome_lex(A, Cat, T), lien_mot(Lien, W),
                  cle_alt(K, LT, LQ, Cat, W, T, Id), lien_s0(Lien, S0, Sn, Kd),
                  s(O, Os), s(S0, S0s), s(Sn, Sns), rang_de(LT, Cat, W, S0, R), mot_k(K, LT, Cat, W, S0, Km),
                  Lj = _{o: Os, c: Id, k: Kd, s0: S0s, sn: Sns, r: R, km: Km} ), Jl),
    length(Hs, Nh),
    findall(Nat, member(hyp(Nat, _), Hs), Ns0), sort(Ns0, Ns),
    findall(F, ( member(hyp(_, connaissance(Fait, _, _)), Hs), Fait = sens(_, _, _, _), sq(Fait, F) ), Sk0), sort(Sk0, Sk),
    findall(x, ( member(j(_, A, appui(_, _, _, Lien)), Js), \+ ( atome_lex(A, _, _), lien_mot(Lien, _) ) ), Xl), length(Xl, Nx).

% --- ce qui suit est celui de outils/vertical/coder.pl (commit c5f8ca7), avec preference(Nom) et le réglage de production en plus ------------
coder_texte(T, L, Phrases, Pref, Reglage, Res, Me) :-
    nb_getval(k_choisi, Kc),
    (   Reglage == production
    ->  get_time(Tdoc), Ech is Tdoc + 30, Opts = [k(Kc), preference(Pref), echeance(Ech)]
    ;   Opts = [k(Kc), preference(Pref)]
    ),
    ( getenv('OEDIPAMAAS_DELAI', D0), atom_number(D0, D) -> true ; D = inf ),
    nb_setval(phase, lecture),
    get_time(W0), statistics(cputime, C0), statistics(inferences, N0),
    Lire = ( interpretation:interpreter(T, L, description, 0, Phrases, Fs),
             get_time(W1), statistics(cputime, C1), statistics(inferences, N1),
             nb_setval(lecture, m(W1, C1, N1)), nb_setval(phase, codage),
             codage:coder(L, Fs, indexe, Opts, Res0), length(Fs, Na), nb_setval(assertions, Na) ),
    Borne = ( Lire -> Issue = ok ; Issue = echec ),
    ( D == inf -> Appel = Borne ; Appel = call_with_time_limit(D, Borne) ),
    nb_setval(lecture, aucune), nb_setval(assertions, null),
    catch(Appel, E, ( E == time_limit_exceeded -> Issue = mur ; print_message(error, E), Issue = echec )),
    (   Issue == ok -> Res1 = Res0
    ;   Issue == echec -> Res1 = erreur
    ;   Res1 = Issue
    ),
    get_time(W2), statistics(cputime, C2), statistics(inferences, N2), nb_getval(phase, Ph),
    (   Res1 == mur -> Res = interrompu(mur, Ph)
    ;   Res = Res1
    ),
    nb_getval(lecture, Lm), nb_getval(assertions, Na1),
    (   Lm = m(W1, C1, N1)
    ->  Ml = _{mur: W1 - W0, cpu: C1 - C0, inferences: N1 - N0}, Mc = _{mur: W2 - W1, cpu: C2 - C1, inferences: N2 - N1}
    ;   Ml = _{mur: W2 - W0, cpu: C2 - C0, inferences: N2 - N0}, Mc = null
    ),
    evaluer(Ml, Mle), ( Mc == null -> Mce = null ; evaluer(Mc, Mce) ),
    Tm is W2 - W0,
    Me = _{lecture: Mle, codage: Mce, total_mur: Tm, assertions: Na1}.

hyp_derivations(toutes(Hs), Hs) :- !.
hyp_derivations(Hs, Hs).

visee(_, erreur, _, Me, _{statut: erreur, temps: Me.total_mur}) :- !.
visee(_, interrompu(C, Ph), _, Me, _{statut: interrompu, interruption: C, phase: Ph, temps: Me.total_mur}) :- !.
visee(N, R, A, Me, _{statut: St, complet: Co, necessaire: Ne, descendant_etabli: De, etablis: Es, etablissables: Eb,
                     hors_branche: Hs, hors_branche_etablissables: Hb, accord: A, temps: Me.total_mur, comptes: Cp,
                     conditionnels_par_sens: Nsens, derivations_par_regle: Dr, visee_derivations: Vd}) :-
    findall(S, member(code(_, S, _, _), R), Ss), msort(Ss, Ss1), clumped(Ss1, Cl), dict_pairs(Cp, c, Cl),
    aggregate_all(count, ( member(code(_, conditionnel, Ps, _), R), member(preuve(_, _, _, _, _, Hs0), Ps),
                           memberchk(hyp(lecture_sens, sens_suppose(_, _, _)), Hs0) ), Nsens),
    findall(Rg, ( member(code(_, conditionnel_par_derivation, derivation(Hd, _), _), R), hyp_derivations(Hd, Hl),
                  member(derivation(_, Rg, _, _), Hl) ), Rgs), msort(Rgs, Rgs1), clumped(Rgs1, ClR), dict_pairs(Dr, d, ClR),
    (   memberchk(code(N, conditionnel_par_derivation, derivation(Hv, _), _), R)
    ->  hyp_derivations(Hv, Hvl), findall(Rg, member(derivation(_, Rg, _, _), Hvl), Vd0), msort(Vd0, Vd)
    ;   Vd = []
    ),
    ( memberchk(code(N, S0, _, annexe(C0, N0)), R) -> St = S0, Co = C0, Ne = N0 ; St = absent, Co = null, Ne = null ),
    ( member(code(N2, etabli, _, _), R), arbre:ancetre(N2, N) -> De = N2 ; De = null ),
    findall(E, member(code(E, etabli, _, _), R), Es),
    findall(E, ( member(E, Es), E \== N, \+ arbre:ancetre(E, N), \+ arbre:ancetre(N, E) ), Hs),
    findall(E, member(code(E, etablissable, _, _), R), Eb),
    findall(E, ( member(E, Eb), E \== N, \+ arbre:ancetre(E, N), \+ arbre:ancetre(N, E) ), Hb).

% le commit du code au départ de la passe, et si l'arbre de travail avait des modifications non commitées
version_du_code(Co, Mod) :-
    Dir = '/home/user/oedipamaas-pref-wt',
    ( git_ligne(Dir, ['rev-parse', 'HEAD'], Co0) -> Co = Co0 ; Co = inconnu ),
    ( git_ligne(Dir, ['status', '--porcelain', '--untracked-files=no'], _) -> Mod = true ; Mod = false ).
git_ligne(Dir, Args, L) :-
    catch(setup_call_cleanup(process_create(path(git), ['-C', Dir|Args], [stdout(pipe(O))]),
                             read_line_to_string(O, L), close(O)), _, fail),
    L \== end_of_file.
