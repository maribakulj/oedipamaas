/*  Rejeu de mesure : TOUTES les preuves des conclusions conditionnelles de c5 (K Iconclass), et les alternatives de sens.
    Outil de mesure hors du dépôt (aucune règle du noyau n'est refaite ; le code chargé est celui de /home/user/wt/E7, commit 853b607 ; copie adaptée pour la campagne c5 du 19/12 : voir ADAPTATIONS.md).

        swipl --stack-limit=3g rejeu_preuves.pl BASE TEXTES.json PAIRES.json SORTIE_DIR [--phases AB] --k DOSSIER [--k-essai]

    Phase A : pour chaque paire de PAIRES.json (même format que l'entrée de complement.pl : id, n, langue, langue_requete, description, suffisante),
      toutes les preuves rendues par satisfaction:satisfaire/5 (pas seulement la première), avec leurs liens et leurs hypothèses.
    Phase B : le codage de outils/vertical/coder.pl (même appel, codage:coder/5, mêmes options, PAS = 1, aucun contrôle exhaustif), avec,
      pour chaque code conditionnel, ses preuves sous forme compacte (le sens témoin de chaque appui lexical, les natures, les faits de sens).
    Pour chaque appui lexical (langue du texte, catégorie, mot du texte, type de la requête), la table alternatives.jsonl donne tous les
    liens que satisfaction:liens_pos/7 calcule (un par sens témoin S0) : les alternatives de sens que la preuve rendue n'a pas retenues.
    Rien n'est écrit dans le dépôt ni dans K.
    ADAPTATION B1 (ablation A-pref) : voir code_compact/5 ; ADAPTATION B2 (variante _pref seulement) : politique rang_traduction_cumule. */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/wt/E7/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(time)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module('/home/user/wt/E7/outils/noyau/choix_k').

:- dynamic key_id/6, analyse/1, flux_alt/1, pair_fs/6.

main :-
    current_prolog_flag(argv, [Base, Textes, Paires, Dir|Args]),
    options_k(Args, OptsK, Opt),
    ( Opt = ['--phases', Ph|_] -> atom_chars(Ph, Phases) ; Phases = [a, b] ),
    make_directory_path(Dir),
    directory_file_path(Dir, 'alternatives.jsonl', FAlt),
    open(FAlt, write, SAlt, [encoding(utf8)]), assertz(flux_alt(SAlt)),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/requetes_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(codage)), codage:indexer,
    use_module(socle(satisfaction)), use_module(socle(verificateur)), use_module(socle(conllu)), use_module(socle(udpipe)),
    use_module(socle(assertions)), use_module(socle(preference)),
    % ADAPTATION B2 (ablation A-pref) : la politique rang_traduction_cumule, préparée comme le fait la commande (oedipamaas.pl, preparer_la_preference/4) :
    % registre contrôlé, index BASE/rangs_sens.pl contrôlé (empreinte du code) ; jamais de repli sur `historique` (une erreur arrête le rejeu)
    preference:controler_registre,
    preference:preparer_politique(rang_traduction_cumule, Base, PrefDesc), nb_setval(pref_desc, PrefDesc),
    valider_et_choisir_k(OptsK, KInfo), k_module(KInfo, Km), k_mode_json(KInfo, KMode),
    nb_setval(k_choisi, Km),
    get_time(T0), format(user_error, "K charge a ~w~n", [T0]),
    (   memberchk(a, Phases) -> phase_a(Km, Paires, Dir) ; true ),
    flush_output(SAlt),
    (   memberchk(b, Phases) -> phase_b(Km, Textes, Dir, KMode) ; true ),
    (   memberchk(c, Phases) -> phase_c(Km, Dir) ; true ),
    close(SAlt),
    format(user_error, "fini~n", []).

% ------------------------------------------------------------------------------------------------------------------
% utilitaires
s(T, S) :- format(string(S), "~w", [T]).
sq(T, S) :- format(string(S), "~q", [T]).
lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

% ------------------------------------------------------------------------------------------------------------------
% les appuis lexicaux et la table des alternatives
atome_lex(type(_, T), n, T).
atome_lex(genre(T), n, T).
atome_lex(evenement(_, T), v, T).
atome_lex(propriete(_, T), a, T).
atome_lex(relation(_, T, _), r, T).

lien_mot(couverture(W, _, _), W).
lien_mot(chemin(W, _), W).

% l'identifiant de la clé (LT, LQ, Cat, W, T) ; la table des alternatives est écrite une fois par clé
cle_alt(none, _, _, _, _, _, null) :- !.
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
    ;   findall(A, ( member(l(S0, Lien, Hs, Extra), Liens), alt_un(S0, Lien, Hs, Extra, A) ), Aj)
    ).
alt_un(S0, couverture(_, _, Chs), Hs, Extra, _{s0: S0s, kind: couverture, ch: Chj, nh: Nh, hf: Hf, extra: Ex}) :- !,
    s(S0, S0s), ( member([S0|Ch], Chs) -> maplist(s, [S0|Ch], Chj) ; Chj = [] ),
    alt_hyps(Hs, Nh, Hf), s(Extra, Ex).
alt_un(S0, chemin(_, Ch), Hs, Extra, _{s0: S0s, kind: chemin, ch: Chj, nh: Nh, hf: Hf, extra: Ex}) :- !,
    s(S0, S0s), maplist(s, Ch, Chj), alt_hyps(Hs, Nh, Hf), s(Extra, Ex).
alt_un(S0, L, Hs, Extra, _{s0: S0s, kind: autre, v: Ls, nh: Nh, hf: Hf, extra: Ex}) :-
    s(S0, S0s), sq(L, Ls), alt_hyps(Hs, Nh, Hf), s(Extra, Ex).
alt_hyps(Hs, Nh, Hf) :-
    length(Hs, Nh),
    findall(F, ( member(hyp(_, connaissance(Fait, _, _)), Hs), sq(Fait, F) ), Hf0), sort(Hf0, Hf).

% ------------------------------------------------------------------------------------------------------------------
% une preuve, complète (phase A)
preuve_json(K, preuve(_, Meta, Rg, _, Js, Hs), _{regime: Rg, lt: LTs, lq: LQs, liens: Lj, hyps: Hj}) :-
    memberchk(langues(LT, LQ), Meta), s(LT, LTs), s(LQ, LQs),
    findall(J, ( member(j(C, A, Ap), Js), lien_json(K, LT, LQ, C, A, Ap, J) ), Lj),
    findall(H, ( member(hyp(N, Ct), Hs), hyp_json(N, Ct, H) ), Hj).

lien_json(K, LT, LQ, C, A, appui(O, E, _, Lien), J0) :- !,
    s(C, Cs), sq(A, As), sq(O, Os), sq(E, Es),
    (   atome_lex(A, Cat, T), lien_mot(Lien, W)
    ->  cle_alt(K, LT, LQ, Cat, W, T, Id), Cle = Id, s(Cat, Cats), s(W, Ws), s(T, Ts)
    ;   Cle = null, Cats = null, Ws = null, Ts = null
    ),
    lien_terme(Lien, Lj),
    J0 = _{c: Cs, atome: As, o: Os, e: Es, cle: Cle, cat: Cats, w: Ws, t: Ts, lien: Lj}.
lien_json(_, _, _, C, A, Autre, _{c: Cs, atome: As, autre: Ss}) :- s(C, Cs), sq(A, As), sq(Autre, Ss).

lien_terme(couverture(W, S0, Chs), _{k: couverture, w: Ws, s0: S0s, chs: Cj}) :- !,
    s(W, Ws), s(S0, S0s), findall(Cs, ( member(Ch, Chs), maplist(s, Ch, Cs) ), Cj).
lien_terme(chemin(W, Ch), _{k: chemin, w: Ws, ch: Cj}) :- !, s(W, Ws), maplist(s, Ch, Cj).
lien_terme(L, _{k: autre, v: Ls}) :- sq(L, Ls).

hyp_json(N, connaissance(Fait, Prov, Cond), _{nature: N, genre: connaissance, fait: Fs, fait_type: Ft, prov: Ps, cond: Cs}) :- !,
    functor(Fait, Ft, _), sq(Fait, Fs), sq(Prov, Ps), sq(Cond, Cs).
hyp_json(N, C, _{nature: N, genre: G, contenu: Cs}) :- functor(C, G, _), sq(C, Cs).

% ------------------------------------------------------------------------------------------------------------------
% PHASE A
phase_a(K, Fichier, Dir) :-
    lire(Fichier, Paires),
    ( getenv('OEDIPAMAAS_INFERENCES', I0) -> atom_number(I0, Imax) ; Imax = 1000000000 ),
    ( getenv('OEDIPAMAAS_TEMPS', T0) -> atom_number(T0, Tmax) ; Tmax = 120 ),
    findall(La, ( member(P, Paires), atom_string(La, P.langue) ), Ls0), sort(Ls0, Ls),
    findall(J, ( member(La, Ls), findall(P, ( member(P, Paires), atom_string(La, P.langue) ), Ps),
                 lot_a(La, Ps, K, Imax, Tmax, Js), member(J, Js) ), Js),
    directory_file_path(Dir, 'preuves_paires.json', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), json_write_dict(S, Js, [width(0)]), close(S)),
    length(Js, N), format(user_error, "phase A : ~d paires~n", [N]).

lot_a(La, Ps, K, Imax, Tmax, Js) :-
    findall(T, ( member(P, Ps), T = P.description ), Textes),
    udpipe:analyser_lot(Textes, La, Phs),
    findall(J, ( nth1(I, Ps, P), nth1(I, Phs, Phrases),
                 (   catch(paire_a(K, La, P, Phrases, Imax, Tmax, J0), E, ( print_message(error, E), fail )) -> J = J0
                 ;   J = _{id: P.id, n: P.n, langue: La, echec: mesure} ) ), Js).

paire_a(K, La, P, Phrases, Imax, Tmax, J) :-
    atom_string(Lq, P.langue_requete),
    term_string(Su, P.suffisante),
    interpretation:interpreter(P.description, La, description, 0, Phrases, Fs),
    assertz(pair_fs(P.id, P.n, La, Lq, Fs, Su)),
    catch(call_with_inference_limit(satisfaction:satisfaire(K, Fs, Su, [langue_requete(Lq), temps(Tmax)], R0), Imax, I), E, I = erreur(E)),
    (   I == inference_limit_exceeded -> J0 = _{statut: incomplet, detail: limite_d_inferences}
    ;   I = erreur(E1) -> sq(E1, Es), J0 = _{statut: erreur, detail: Es}
    ;   R0 = resultat(St, Els, Complet),
        (   memberchk(St, [etablie_sous_hypotheses, etablie])
        ->  length(Els, N), findall(Pj, ( member(Pr, Els), preuve_json(K, Pr, Pj) ), Pjs),
            J0 = _{statut: St, complet: Complet, nb_preuves: N, preuves: Pjs}
        ;   J0 = _{statut: St, complet: Complet}
        )
    ),
    mots_texte(Fs, Mots),
    J = J0.put(_{id: P.id, n: P.n, langue: La, langue_requete: Lq, mots_texte: Mots}).

% les (catégorie, lemme) des mots du texte qui peuvent porter un sens (comme occurrences/4 de complement.pl)
mots_texte(Fs, Mots) :-
    findall(C-W, ( mot_de(Fs, C, W) ), Ms0), sort(Ms0, Ms),
    findall([Cs, Ws], ( member(C-W, Ms), s(C, Cs), s(W, Ws) ), Mots).
mot_de(Fs, n, W) :- member(entite(_, W, _), Fs), W \== nom_propre.
mot_de(Fs, v, W) :- member(evenement(_, W, _), Fs).
mot_de(Fs, a, W) :- member(propriete(_, _, W, _), Fs).
mot_de(Fs, r, W) :- member(relation(_, _, W, _, _), Fs).


% ------------------------------------------------------------------------------------------------------------------
% PHASE C : des variantes de K (simulation hors de K : un module enveloppe qui masque des faits sens/4 ; K n'est pas modifié).
% Attend DIR/variantes_I.json (I = 1, 2, …) : [{nom, interdits: [[Langue, Cat, Mot, Noeud], …]}] ; s'arrête à DIR/stop ou après
% OEDIPAMAAS_ATTENTE_MAX secondes (6 h) sans nouveau lot. Écrit DIR/variantes_I_resultats.json.
phase_c(K, Dir) :-
    ( getenv('OEDIPAMAAS_ATTENTE_MAX', M0) -> atom_number(M0, Max) ; Max = 21600 ),
    get_time(T0), c_boucle(1, K, Dir, T0, Max).
c_boucle(I, K, Dir, T0, Max) :-
    format(atom(F), "~w/variantes_~d.json", [Dir, I]), format(atom(Stop), "~w/stop", [Dir]),
    (   exists_file(F) -> sleep(2), lot_variantes(K, F, I, Dir), I1 is I + 1, get_time(T1), c_boucle(I1, K, Dir, T1, Max)
    ;   exists_file(Stop) -> true
    ;   get_time(T), T - T0 > Max -> true
    ;   sleep(30), c_boucle(I, K, Dir, T0, Max)
    ).
lot_variantes(K, F, I, Dir) :-
    lire(F, Vs),
    findall(R, ( nth1(J, Vs, V), variante(K, I, J, V, R) ), Rs),
    format(atom(Fo), "~w/variantes_~d_resultats.json", [Dir, I]),
    setup_call_cleanup(open(Fo, write, S, [encoding(utf8)]), json_write_dict(S, Rs, [width(0)]), close(S)),
    length(Rs, NRs), format(user_error, "phase C : lot ~d : ~d variantes~n", [I, NRs]).
variante(K, I, J, V, _{nom: V.nom, interdits: NI, paires: Pj}) :-
    format(atom(M), "k_var_~d_~d", [I, J]),
    creer_enveloppe(K, M, V.interdits),
    length(V.interdits, NI),
    ( getenv('OEDIPAMAAS_TEMPS', T0) -> atom_number(T0, Tmax) ; Tmax = 120 ),
    ( getenv('OEDIPAMAAS_INFERENCES', I0) -> atom_number(I0, Imax) ; Imax = 1000000000 ),
    findall(P, ( pair_fs(Id, N, La, Lq, Fs, Su), paire_variante(M, Id, N, La, Lq, Fs, Su, Imax, Tmax, P) ), Pj),
    satisfaction:purger_k(M),
    abolish_module_k(M).
paire_variante(M, Id, N, La, Lq, Fs, Su, Imax, Tmax, J) :-
    catch(call_with_inference_limit(satisfaction:satisfaire(M, Fs, Su, [langue_requete(Lq), temps(Tmax)], R0), Imax, I), E, I = erreur(E)),
    (   I == inference_limit_exceeded -> J0 = _{statut: incomplet, detail: limite_d_inferences}
    ;   I = erreur(E1) -> sq(E1, Es), J0 = _{statut: erreur, detail: Es}
    ;   R0 = resultat(St, Els, Complet),
        (   memberchk(St, [etablie_sous_hypotheses, etablie])
        ->  length(Els, Np), findall(Pj, ( member(Pr, Els), preuve_json(none, Pr, Pj) ), Pjs),
            J0 = _{statut: St, complet: Complet, nb_preuves: Np, preuves: Pjs}
        ;   J0 = _{statut: St, complet: Complet}
        )
    ),
    J = J0.put(_{id: Id, n: N, langue: La, langue_requete: Lq}).
creer_enveloppe(K, M, Interdits) :-
    dynamic(M:interdit/4),
    forall(member(X, Interdits),
           ( X = [L0, C0, W0, N0], atom_string(L, L0), atom_string(C, C0), atom_string(W, W0), assertz(M:interdit(L, C, W, N0)) )),
    assertz(M:(sens(L, C, W, N) :- K:sens(L, C, W, N), \+ ( format(string(S), "~w", [N]), interdit(L, C, W, S) ))),
    forall(member(Pn/A, [retenu/3, lexique_partiel/1, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                         cle_de_nom/2, alias/2, distincts_documentes/3]),
           ( functor(H, Pn, A), ( predicate_property(K:H, defined) -> assertz(M:(H :- K:H)) ; true ) )).
abolish_module_k(M) :-
    forall(( current_predicate(_, M:H), \+ predicate_property(M:H, imported_from(_)) ),
           ( functor(H, N, A), catch(abolish(M:N/A), _, true) )).

% ------------------------------------------------------------------------------------------------------------------
% PHASE B : le codage (coder.pl), avec les preuves des codes conditionnels
phase_b(K, Entree, Dir, KMode) :-
    get_time(D0), nb_setval(debut, D0),
    lire(Entree, Fiches0), notations(Entree, Fiches0, Fiches),
    findall(L-t(Kf, Genre, T, N), ( member(Fi, Fiches), atom_string(L, Fi.langue), Kf = Fi.k, atom_string(N, Fi.notation), textes(Fi, Genre, T) ), Ts),
    findall(L, member(L-_, Ts), Ls0), sort(Ls0, Ls),
    directory_file_path(Dir, 'codage_preuves.jsonl', FP),
    open(FP, write, SP, [encoding(utf8)]),
    forall(member(L, Ls), ( findall(X, member(L-X, Ts), Xs), lire_et_coder(K, L, Xs, SP) )),
    close(SP),
    directory_file_path(Dir, 'passe_rejeu.json', FPass),
    findall(A, analyse(A), As), get_time(D1),
    setup_call_cleanup(open(FPass, write, S2, [encoding(utf8)]),
                       ( nb_getval(pref_desc, PD), json_write_dict(S2, _{entree: Entree, k_mode: KMode, analyses: As, debut: D0, fin: D1, preference: PD}, [width(140)]) ), close(S2)).

% ADAPTATION A1 (campagne c5 du 19/12) : un texte absent (null : les textes anglais positifs et négatifs sont perdus, CAMPAGNE_C5_1912.md § 1) n'est pas codé
textes(Fi, G, T) :- member(G, [positif, negatif, indetermine]), T = Fi.get(G), T \== null.
notations(_, Fs, Fs) :- Fs = [F|_], get_dict(notation, F, _), !.
notations(Entree, Fs0, Fs) :-
    file_directory_name(Entree, D), directory_file_path(D, 'fiches.json', Ff), lire(Ff, Fis),
    maplist(avec_notation(Fis), Fs0, Fs).
avec_notation(Fis, F0, F) :- member(Fi, Fis), Fi.k =:= F0.k, !, F = F0.put(notation, Fi.notation).

lire_et_coder(K, L, Xs, SP) :-
    findall(T, member(t(_, _, T, _), Xs), Textes),
    get_time(A0), statistics(cputime, C0),
    udpipe:analyser_lot(Textes, L, Ps),
    get_time(A1), statistics(cputime, C1), Ma is A1 - A0, Ca is C1 - C0, length(Textes, Nt),
    assertz(analyse(_{langue: L, textes: Nt, mur: Ma, cpu_prolog: Ca})),
    forall(( nth1(I, Xs, t(Kf, G, T, N)), nth1(I, Ps, Phrases) ),
           (   coder_texte(T, L, Phrases, indexe, Res, Me),
               ecrire_texte(K, SP, L, Kf, G, N, Res, Me),
               flush_output(SP) )).

% l'enregistrement d'un texte : les comptes (visee/5 de coder.pl) et, pour chaque code conditionnel, ses preuves compactes
ecrire_texte(K, SP, L, Kf, G, N, Res, Me) :-
    visee(N, Res, non_controle, Me, V),
    usages_du_texte(K, L, Res, Us, UsErr),
    (   is_list(Res)
    ->  findall(C, ( member(code(Nc, conditionnel, Ps, _), Res), code_compact(K, _, Nc, Ps, C0), avec_note(L, Nc, C0, C1), avec_usage(Us, Nc, C1, C) ), Cj)
    ;   Cj = []
    ),
    ( is_list(Res) -> findall(E, member(code(E, etabli, _, _), Res), Es) ; Es = [] ),
    % ADAPTATION A2 : les autres codes dont la suffisante est établie (etabli, etablissable, candidat) gardent leurs preuves compactes, dans `autres`
    % (le champ `conditionnels` reste celui de l'original) ; les statuts sont ceux de codage:coder/5
    (   is_list(Res)
    ->  findall(C, ( member(code(Nc, S, Ps, _), Res), memberchk(S, [etabli, etablissable, candidat]), code_compact(K, _, Nc, Ps, C0), avec_note(L, Nc, C0, C1), avec_usage(Us, Nc, C1, C2), C = C2.put(st, S) ), Au)
    ;   Au = []
    ),
    D0 = _{k: Kf, g: G, langue: L, notation: N, v: V, conditionnels: Cj, etablis: Es, autres: Au, usage_erreur: UsErr},
    json_write_dict(SP, D0, [width(0)]), nl(SP).

% ADAPTATION A4 (E4 et suivants, F-28) : la note renforcee(_) de la compilation du code, lue par le prédicat de l'état (renforcement:part_compilee/2) dans
% les raisons de requetes_index:requete_compilee/8 ; `renf` : la liste des règles (vide : aucune note), null si la requête n'est pas dans l'index
avec_note(L, N, C0, C) :-
    (   requetes_index:requete_compilee(N, L, _, _, _, _, Raisons, _)
    ->  renforcement:part_compilee(Raisons, Part),
        (   Part = renforcee(Rs) -> maplist(s, Rs, Rf) ; Rf = [] )
    ;   Rf = null
    ),
    C = C0.put(renf, Rf).
% ADAPTATION A5 : la classe d'usage et l'exploitabilité de chaque code, calculées par sortie_noyau:codes_vers_json/5 DE L'ÉTAT (la traduction que la commande
% fait des codes du noyau ; aucune règle refaite) sur les codes de ce texte. Le verdict de chaque preuve y est « accepte » : un code conditionnel, etabli, etablissable
% ou candidat n'a ce statut que si codage.pl a fait accepter chacune de ses preuves par verificateur:verifier/6 (codage:statut/10). Une traduction qui échoue est
% écrite (champ usage_erreur du texte), jamais remplacée. `classe` : le champ usage.classe du code JSON (absent avant E1 : null), `exploitable` : exploitabilite.exploitable.
usages_du_texte(K, L, Res, Us, Err) :-
    (   is_list(Res)
    ->  findall(H-"accepte", ( member(code(_, S, Ps, _), Res), memberchk(S, [conditionnel, etabli, etablissable, candidat]), member(P, Ps), variant_sha1(P, H) ), Vs0),
        sort(Vs0, Vs),
        catch(( sortie_noyau:kctx_de(K, "normal", KCtx),
                sortie_noyau:codes_vers_json(L, reglage(0, 300000, [], Vs), Res, KCtx, sortie(Js, _, _, _)),
                findall(N-U, ( member(J, Js), atom_string(N, J.notation), usage_json(J, U) ), Us),
                Err = null ),
              E, ( sq(E, Err), Us = [] ))
    ;   Us = [], Err = null
    ).
usage_json(J, _{classe: Cl, exploitable: Ex}) :-
    ( get_dict(usage, J, U), get_dict(classe, U, Cl0) -> Cl = Cl0 ; Cl = null ),
    get_dict(exploitabilite, J, X), get_dict(exploitable, X, Ex).
avec_usage(Us, N, C0, C) :- ( memberchk(N-U, Us) -> C = C0.put(usage, U) ; C = C0 ).

code_compact(K, _, Nc, Ps, _{n: Nc, ps: Pj, ordre: Ord}) :-
    findall(P, ( member(Pr, Ps), preuve_compacte(K, Pr, P) ), Pj0), sort(Pj0, Pj),
    % ADAPTATION B1 (ablation A-pref, campagne c5 du 19/12) : les preuves dans l'ORDRE du noyau (celui de Ps : sort/2 des preuve/6 de
    % satisfaction:statut_certifie/7, dont « la première preuve »), non triées ; chaque appui lexical est résolu (langue du texte, catégorie,
    % mot, type, genre de lien, sens témoin S0). Les champs n et ps sont ceux de l'original.
    findall(_{i: I, sigma: SigS, j: Jo, x: Nx}, ( nth1(I, Ps, preuve(_, Meta, _, Sig, Js, _)), memberchk(langues(LT, _), Meta), sq(Sig, SigS),
                                                findall(Lj, ( member(j(_, A, appui(O, _, _, Lien)), Js), atome_lex(A, Cat, T), lien_mot(Lien, W),
                                                              lien_ordre(Lien, LT, Cat, W, T, O, Lj) ), Jo),
                                                findall(x, ( member(j(_, A, appui(_, _, _, Lien)), Js), \+ ( atome_lex(A, _, _), lien_mot(Lien, _) ) ), Xl), length(Xl, Nx) ),
            Ord).
lien_ordre(couverture(_, S0, _), LT, Cat, W, T, O, _{lt: LTs, cat: Cats, w: Ws, t: Ts, k: c, s0: S0s, o: Os}) :- !, s(LT, LTs), s(Cat, Cats), s(W, Ws), s(T, Ts), s(S0, S0s), s(O, Os).
lien_ordre(chemin(_, [S0|_]), LT, Cat, W, T, O, _{lt: LTs, cat: Cats, w: Ws, t: Ts, k: p, s0: S0s, o: Os}) :- s(LT, LTs), s(Cat, Cats), s(W, Ws), s(T, Ts), s(S0, S0s), s(O, Os).

preuve_compacte(K, preuve(_, Meta, _, _, Js, Hs), _{j: Jl, n: Ns, sk: Sk, x: Nx}) :-
    memberchk(langues(LT, LQ), Meta),
    findall(Lj, ( member(j(_, A, appui(O, _, _, Lien)), Js), atome_lex(A, Cat, T), lien_mot(Lien, W),
                  cle_alt(K, LT, LQ, Cat, W, T, Id), lien_compact(Lien, O, Id, Lj) ), Jl0),
    msort(Jl0, Jl),
    findall(Nat, member(hyp(Nat, _), Hs), Ns0), sort(Ns0, Ns),
    findall(F, ( member(hyp(_, connaissance(Fait, _, _)), Hs), Fait = sens(_, _, _, _), sq(Fait, F) ), Sk0), sort(Sk0, Sk),
    findall(x, ( member(j(_, A, appui(_, _, _, Lien)), Js), \+ ( atome_lex(A, _, _), lien_mot(Lien, _) ) ), Xl), length(Xl, Nx).

lien_compact(couverture(_, S0, _), O, Id, _{o: Os, c: Id, k: c, s0: S0s}) :- !, s(O, Os), s(S0, S0s).
lien_compact(chemin(_, Ch), O, Id, _{o: Os, c: Id, k: p, s0: S0s, sn: Sns}) :- s(O, Os), Ch = [S0|_], last(Ch, Sn), s(S0, S0s), s(Sn, Sns).

% --- ce qui suit est celui de outils/vertical/coder.pl (commit 6c9eadb), sans changement de sémantique -----------------------------
coder_texte(T, L, Phrases, Mode, Res, Me) :-
    nb_getval(k_choisi, Kc),
    % ADAPTATION B2 : preference(rang_traduction_cumule) transmis à codage:coder/5 (comme la commande, --preference)
    ( getenv('OEDIPAMAAS_NORMALISATION', non) -> Opts0 = [k(Kc), normaliser(non), preference(rang_traduction_cumule)] ; Opts0 = [k(Kc), preference(rang_traduction_cumule)] ),
    ( getenv('OEDIPAMAAS_DERIVATIONS', oui) -> Opts = [derivations(oui)|Opts0] ; Opts = Opts0 ),
    ( getenv('OEDIPAMAAS_INFERENCES', I0), atom_number(I0, Imax) -> true ; Imax = inf ),
    ( getenv('OEDIPAMAAS_DELAI', D0), atom_number(D0, D) -> true ; D = inf ),
    nb_setval(phase, lecture),
    get_time(W0), statistics(cputime, C0), statistics(inferences, N0),
    Lire = ( interpretation:interpreter(T, L, description, 0, Phrases, Fs),
             get_time(W1), statistics(cputime, C1), statistics(inferences, N1),
             nb_setval(lecture, m(W1, C1, N1)), nb_setval(phase, codage),
             codage:coder(L, Fs, Mode, Opts, Res0), length(Fs, Na), nb_setval(assertions, Na) ),
    (   Imax == inf
    ->  Borne = ( Lire -> Issue = ok ; Issue = echec )
    ;   Borne = ( call_with_inference_limit(Lire, Imax, R)
                -> ( R == inference_limit_exceeded -> Issue = limite ; Issue = ok ) ; Issue = echec )
    ),
    ( D == inf -> Appel = Borne ; Appel = call_with_time_limit(D, Borne) ),
    nb_setval(lecture, aucune), nb_setval(assertions, null),
    catch(Appel, E, ( E == time_limit_exceeded -> Issue = mur ; print_message(error, E), Issue = echec )),
    (   Issue == ok -> Res1 = Res0
    ;   Issue == echec -> Res1 = erreur
    ;   Res1 = Issue
    ),
    get_time(W2), statistics(cputime, C2), statistics(inferences, N2), nb_getval(phase, Ph),
    (   Res1 == limite -> Res = interrompu(inferences, Ph)
    ;   Res1 == mur -> Res = interrompu(mur, Ph)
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
% necessaire_dite(+Annexe, -Statut, -Etat) : la nécessaire de l'annexe de codage:coder/5, sérialisable (jamais un terme composé : json_write_dict
% refuse interrompue(S)). Une annexe hors de la forme du noyau est un domain_error : aucun repli.
necessaire_dite(Ne, Ne, Etat) :- memberchk(Ne, [etablie, etablie_sous_hypotheses, ecartee, contradictoire, non_certifiee, inconnue]), !, Etat = "calculee".
necessaire_dite(aucune, aucune, "absente") :- !.
necessaire_dite(mal_formee, mal_formee, "mal_formee") :- !.
necessaire_dite(interrompue(S), S, "interrompue") :- memberchk(S, [incomplet, etablie, etablie_sous_hypotheses]), !.
necessaire_dite(Ne, _, _) :- domain_error(necessaire_de_l_annexe, Ne).
evaluer(M0, M) :- dict_pairs(M0, T, Ps0), findall(K-V, ( member(K-E, Ps0), V is E ), Ps), dict_pairs(M, T, Ps).

hyp_derivations(toutes(Hs), Hs) :- !.
hyp_derivations(Hs, Hs).

visee(_, erreur, _, Me, _{statut: erreur, temps: Me.total_mur}) :- !.
visee(_, interrompu(C, Ph), _, Me, _{statut: interrompu, interruption: C, phase: Ph, temps: Me.total_mur}) :- !.
visee(N, R, A, Me, _{statut: St, complet: Co, necessaire: Ne, descendant_etabli: De, etablis: Es, etablissables: Eb,
                     hors_branche: Hs, hors_branche_etablissables: Hb, accord: A, temps: Me.total_mur, comptes: Cp,
                     conditionnels_par_sens: Nsens, derivations_par_regle: Dr, visee_derivations: Vd,
                     necessaire_etat: NeEtat, complet_diagnostic: CoDiag}) :-
    findall(S, member(code(_, S, _, _), R), Ss), msort(Ss, Ss1), clumped(Ss1, Cl), dict_pairs(Cp, c, Cl),
    aggregate_all(count, ( member(code(_, conditionnel, Ps, _), R), member(preuve(_, _, _, _, _, Hs0), Ps),
                           memberchk(hyp(lecture_sens, sens_suppose(_, _, _)), Hs0) ), Nsens),
    % lot 3 : les règles des hypothèses de dérivation, sur tous les codes conditionnels par dérivation ; celles de la
    % notation visée
    findall(Rg, ( member(code(_, conditionnel_par_derivation, derivation(Hd, _), _), R), hyp_derivations(Hd, Hl),
                  member(derivation(_, Rg, _, _), Hl) ), Rgs), msort(Rgs, Rgs1), clumped(Rgs1, ClR), dict_pairs(Dr, d, ClR),
    (   memberchk(code(N, conditionnel_par_derivation, derivation(Hv, _), _), R)
    ->  hyp_derivations(Hv, Hvl), findall(Rg, member(derivation(_, Rg, _, _), Hvl), Vd0), msort(Vd0, Vd)
    ;   Vd = []
    ),
    (   memberchk(code(N, S0, _, annexe(C0, N0)), R)
    ->  St = S0, Co = C0, necessaire_dite(N0, Ne, NeEtat), ( NeEtat == "interrompue" -> CoDiag = false ; CoDiag = true )
    ;   St = absent, Co = null, Ne = null, NeEtat = null, CoDiag = null
    ),
    ( member(code(N2, etabli, _, _), R), arbre:ancetre(N2, N) -> De = N2 ; De = null ),
    findall(E, member(code(E, etabli, _, _), R), Es),
    findall(E, ( member(E, Es), E \== N, \+ arbre:ancetre(E, N), \+ arbre:ancetre(N, E) ), Hs),
    findall(E, member(code(E, etablissable, _, _), R), Eb),
    findall(E, ( member(E, Eb), E \== N, \+ arbre:ancetre(E, N), \+ arbre:ancetre(N, E) ), Hb).
