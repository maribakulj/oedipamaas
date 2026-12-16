/*  Diagnostic des liens « sens de meilleur rang à coût égal non retenu » sous rang_traduction_cumule (suite de M3), HORS du dépôt.

    Justification (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure en Prolog parce qu'il rejoue le noyau tel quel (codage:coder/5) et interroge ses prédicats
    (satisfaction:compatibles/5, inc1/1, inc3_violee/3, inc4_violee/5, choix_conjoint/7, liens_pos/7, appui_/7) ; aucune règle n'est refaite. Aucun fichier du dépôt, de K
    ou de la base n'est écrit. Code chargé : worktree /home/user/oedipamaas-pref-wt (commit c5f8ca7).

        swipl --stack-limit=3g diag_rang.pl BASE TEXTES.json LISTE.json SORTIE.jsonl --k DOSSIER

    TEXTES.json : vertical/textes.json ; LISTE.json : [{langue, k, g}] les textes à rejouer (réglage complet de la mesure c5 : budget par défaut, garde de mur OEDIPAMAAS_DELAI).
    Une enveloppe (library(prolog_wrap)) sur satisfaction:choix_conjoint/7, à l'appel de tête (Acc = []) : après la première solution (celle que once/1 retient), pour chaque atome
    lexical dont le sens témoin choisi a une alternative de MÊME nh (le critère de analyse_codage.py : liens_pos/7) et de clé de rang plus petite, on classe :
      c_non_candidat        l'alternative n'est pas un candidat de l'atome (appui_sain/4 la refuse : contestée ou lecture impossible, ou aucun appui) ;
      c_cout_different      candidat, mais de coût L différent de celui du choisi (L = hypotheses_d_appui/5, plus que le nh de liens_pos/7) ;
      d_cle_mesure          candidat de même L, mais la clé du noyau (cle_candidat/4) n'est pas plus petite : le critère de la mesure se trompe ;
      b_incompatibilite     candidat de même L et de clé plus petite, incompatible avec les choix des atomes PRÉCÉDENTS (INC-1, INC-3 ou INC-4, nommé) ;
      a_non_extensible      compatible avec les choix précédents, mais aucune complétion par les atomes suivants (le minimum local n'est pas extensible) ;
      e_defaut              compatible et extensible : une combinaison antérieure dans l'ordre du parcours aurait dû être retenue (contradiction : défaut) ;
      indetermine           limite d'inférences du rejeu atteinte.
    Une ligne JSONL par (appel, atome, sens meilleur). Le tri (L, clé, H, appui) et le parcours de choix_conjoint/7 sont ceux du noyau, non refaits.  */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-pref-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(time)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- use_module(library(prolog_wrap)).
:- use_module('/home/user/oedipamaas-pref-wt/outils/noyau/choix_k').

:- dynamic memo_alt/2, flux_diag/1, texte_courant/1, nb_appels/1.

main :-
    current_prolog_flag(argv, [Base, Textes, Liste, Sortie|Args]),
    options_k(Args, OptsK, _),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/requetes_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(codage)), codage:indexer,
    use_module(socle(satisfaction)), use_module(socle(verificateur)), use_module(socle(conllu)), use_module(socle(udpipe)),
    use_module(socle(assertions)), use_module(socle(preference)),
    valider_et_choisir_k(OptsK, KInfo), k_module(KInfo, Km),
    nb_setval(k_choisi, Km),
    preference:controler_registre,
    preference:preparer_politique(rang_traduction_cumule, Base, _),
    format(user_error, "K charge~n", []),
    wrap_predicate(satisfaction:choix_conjoint(K, M, Css, Acc, Hc, Es, Ch), diag_choix, W,
                   (   Acc == [], Css \== []
                   ->  W, ignore(catch(user:diag(K, M, Css, Hc, Es, Ch), Ex, user:erreur(Ex)))
                   ;   W )),
    lire(Textes, Fiches), lire(Liste, Ls),
    open(Sortie, write, S, [encoding(utf8)]), assertz(flux_diag(S)),
    findall(La, ( member(L, Ls), atom_string(La, L.langue) ), Las0), sort(Las0, Las),
    forall(member(La, Las), rejouer(Km, La, Fiches, Ls)),
    close(S),
    format(user_error, "fini~n", []).

lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

rejouer(Km, La, Fiches, Ls) :-
    % l'analyse syntaxique est celle du LOT COMPLET de la langue (tous les textes de textes.json, dans l'ordre de la mesure : fiches puis positif, négatif, indéterminé),
    % comme la passe mesurée : l'analyse d'un sous-ensemble de textes peut segmenter autrement certains textes (identifiants de nœuds différents), constaté sur 4 textes
    findall(t(K, G, T), ( member(Fi, Fiches), atom_string(La, Fi.langue), K = Fi.k, member(G, [positif, negatif, indetermine]), T = Fi.get(G) ), Tous),
    findall(T, member(t(_, _, T), Tous), Textes),
    udpipe:analyser_lot(Textes, La, Ps),
    forall(( member(L, Ls), atom_string(La, L.langue), atom_string(G, L.g), K = L.k, nth1(I, Tous, t(K1, G, T)), K1 =:= K, nth1(I, Ps, Phrases) ),
           (   retractall(memo_alt(_, _)), retractall(texte_courant(_)), assertz(texte_courant(t(La, K, G))), retractall(nb_appels(_)), assertz(nb_appels(0)),
               get_time(T0),
               catch(coder(Km, T, La, Phrases), E, print_message(error, E)),
               get_time(T1), D is T1 - T0, nb_appels(Na),
               format(user_error, "texte ~w ~w ~w ~2f s ~d appels~n", [La, K, G, D, Na]) )).

coder(Km, T, La, Phrases) :-
    ( getenv('OEDIPAMAAS_DELAI', D0), atom_number(D0, D) -> true ; D = inf ),
    Opts = [k(Km), preference(rang_traduction_cumule)],
    G = ( interpretation:interpreter(T, La, description, 0, Phrases, Fs), codage:coder(La, Fs, indexe, Opts, _) ),
    (   D == inf -> ignore(G) ; catch(ignore(call_with_time_limit(D, G)), time_limit_exceeded, format(user_error, "garde de mur~n", [])) ).

erreur(Ex) :- print_message(error, Ex).


% --- le diagnostic d'un appel de tête --------------------------------------------------------------------------------------------
diag(K, M, Css, Hc, Es, Choix) :-
    retract(nb_appels(A0)), A1 is A0 + 1, assertz(nb_appels(A1)),
    M:langues(LT, LQ),
    length(Css, Na),
    forall(between(1, Na, I), ignore(diag_atome(K, M, LT, LQ, Css, Choix, Hc, Es, I))),
    _ = Na.

diag_atome(K, M, LT, LQ, Css, Choix, Hc, Es, I) :-
    length(Css, Na),
    nth1(I, Css, Ai-Cs), nth1(I, Choix, r(Ai, Ap, _)),
    Ap = appui(O, _, _, Lien),
    satisfaction:lien_s0(Lien, W, S0),
    satisfaction:categorie(Ai, Cat, T),
    !,
    alternatives(K, LT, LQ, Cat, W, T, Alts),
    member(a(S0, Nh, R), Alts), !,
    cle(R, KR),
    findall(KB-S0b-Rb, ( member(a(S0b, Nh, Rb), Alts), S0b \== S0, cle(Rb, KB), KB @< KR ), Bs0), sort(Bs0, Bs1),
    (   Bs1 == [] -> true
    ;   ( member((Lc-_)-Ap, Cs) -> true ; Lc = inconnu ),
        texte_courant(t(La, Kf, G)),
        findall(Cl-S0b-Rb, ( member(_-S0b-Rb, Bs1), classer(K, M, LT, LQ, Css, Choix, Hc, Es, I, Ai, Cs, Lc, KR, S0b, Cl) ), Cls),
        Bs1 = [_-S0m-Rm|_], Cls = [Clm-_-_|_],
        format(string(Atome), "~q", [Ai]), format(string(Os), "~q", [O]),
        findall(_{s0b: Sb, rang_b: Rb2, cause: Cs2}, ( member(C-Sb-Rb2, Cls), format(string(Cs2), "~q", [C]) ), Js),
        format(string(Cm), "~q", [Clm]),
        rec(_{texte: [La, Kf, G], o: Os, atome: Atome, cat: Cat, w: W, t: T, s0: S0, rang: R, nh: Nh, l_choisi: Lc, meilleur_s0: S0m, meilleur_rang: Rm,
              cause: Cm, toutes: Js, atomes: Na, position: I})
    ).
diag_atome(_, _, _, _, _, _, _, _, _).

rec(D) :- flux_diag(S), json_write_dict(S, D, [width(0)]), nl(S), flush_output(S).

cle(null, r(1, 0)) :- !.
cle(R, r(0, R)).

% la table des alternatives de liens_pos/7, mémoïsée par texte : a(S0, Nh, Rang|null) (la première par sens)
alternatives(K, LT, LQ, Cat, W, T, Alts) :-
    (   memo_alt(k(LT, LQ, Cat, W, T), Alts) -> true
    ;   (   catch(satisfaction:liens_pos(K, LT, LQ, Cat, W, T, Liens), _, fail) -> true ; Liens = [] ),
        findall(a(S0, Nh, R), ( member(l(S0, _, Hs, _), Liens), length(Hs, Nh), ( catch(preference:rang_du_sens(LT, Cat, W, S0, R0), _, fail) -> R = R0 ; R = null ) ), Al0),
        keep_first(Al0, Alts),
        assertz(memo_alt(k(LT, LQ, Cat, W, T), Alts))
    ).
keep_first([], []).
keep_first([a(S, N, R)|T], [a(S, N, R)|U]) :- exclude([a(S2, _, _)]>>(S2 == S), T, T1), keep_first(T1, U).

% --- la classification d'un sens meilleur S0b --------------------------------------------------------------------------------------
classer(K, M, LT, LQ, Css, Choix, Hc, Es, I, Ai, Cs, Lc, KR, S0b, Cause) :-
    findall((Lb-Hsb)-Apb, ( member((Lb-Hsb)-Apb, Cs), Apb = appui(_, _, _, Lb1), satisfaction:lien_s0(Lb1, _, S0b) ), Bs),
    (   Bs == []
    ->  non_candidat(K, M, LQ, Ai, S0b, Raison), Cause = c_non_candidat(Raison)
    ;   \+ memberchk((Lc-_)-_, Bs)
    ->  findall(X, member((X-_)-_, Bs), Xs), sort(Xs, Xs1), Cause = c_cout_different(Xs1, Lc)
    ;   findall(Apb-Hsb, ( member((Lc-Hsb)-Apb, Bs), cle_noyau(LT, LQ, Ai, Apb, Hsb, Lc, Kb), Kb @< KR ), Mieux),
        (   Mieux == []
        ->  Cause = d_cle_mesure
        ;   I0 is I - 1, length(Pre, I0), append(Pre, [_|Rest], Css),
            length(PreC, I0), append(PreC, _, Choix), reverse(PreC, PrefRev),
            classer_combinaison(K, M, Hc, Es, Ai, Mieux, PrefRev, Rest, Cause)
        )
    ).

cle_noyau(LT, LQ, Ai, Ap, Hs, L, Cle) :-
    preference:cle_candidat(rang_traduction_cumule, ctx(LT, LQ), candidat(Ai, Ap, Hs, L), Cle).

non_candidat(K, M, LQ, Ai, S0b, Raison) :-
    (   satisfaction:appui_(K, M, LQ, Ai, pos, auteur, Ap0), Ap0 = appui(_, _, _, L0), satisfaction:lien_s0(L0, _, S0b)
    ->  (   satisfaction:conteste(K, M, Ai, Ap0) -> Raison = contesté
        ;   \+ satisfaction:lecture_possible(K, M, Ai, Ap0) -> Raison = lecture_impossible
        ;   Raison = sain_mais_absent_de_la_liste
        )
    ;   Raison = aucun_appui
    ).

classer_combinaison(K, M, Hc, Es, Ai, Mieux, PrefRev, Rest, Cause) :-
    findall(R, ( member(Apb-Hsb, Mieux), un_cas(K, M, Hc, Es, Ai, Apb, Hsb, PrefRev, Rest, R) ), Rs),
    (   memberchk(e, Rs) -> Cause = e_defaut
    ;   memberchk(indetermine, Rs) -> Cause = indetermine
    ;   member(a(Inf), Rs) -> Cause = a_non_extensible(Inf)
    ;   member(b(X), Rs) -> Cause = b_incompatibilite(X)
    ;   Cause = indetermine
    ).

un_cas(K, M, Hc, Es, Ai, Apb, Hsb, PrefRev, Rest, R) :-
    Acc1 = [r(Ai, Apb, Hsb)|PrefRev],
    compat(K, M, Acc1, Hc, Es, C),
    (   C \== ok -> R = b(C)
    ;   call_with_inference_limit(( satisfaction:choix_conjoint(K, M, Rest, Acc1, Hc, Es, _) -> Ex = oui ; Ex = non ), 50000000, Lim),
        (   Lim == inference_limit_exceeded -> R = indetermine
        ;   Ex == oui -> R = e
        ;   blocage(K, M, Hc, Es, Acc1, Rest, Info), R = a(Info)
        )
    ).

% satisfaction:compatibles/5, avec le nom de la règle qui échoue
compat(K, M, Acc, Hc, Es, R) :-
    (   \+ satisfaction:inc1(Acc) -> R = inc1
    ;   findall(H, ( member(r(_, _, Hs), Acc), member(H, Hs) ), Ha), append(Hc, Ha, Hs0), sort(Hs0, Hs),
        (   satisfaction:inc3_violee(K, M, Hs) -> R = inc3
        ;   satisfaction:inc4_violee(K, M, Acc, Es, Hs) -> R = inc4
        ;   R = ok )
    ).

% pourquoi la combinaison n'est pas extensible : le premier atome suivant dont AUCUN candidat n'est compatible avec le préfixe et le meilleur sens (avec les règles qui échouent) ;
% sinon : chaque atome suivant a un candidat compatible, l'impossibilité vient de l'interaction entre les atomes suivants
blocage(K, M, Hc, Es, Acc1, Rest, Info) :-
    (   nth1(J, Rest, Aj-Csj),
        findall(Rg, ( member((_-Hsj)-Apj, Csj), compat(K, M, [r(Aj, Apj, Hsj)|Acc1], Hc, Es, Rg) ), Rgs),
        \+ memberchk(ok, Rgs)
    ->  sort(Rgs, Rgs1), functor(Aj, Fa, _), Info = bloque(atome_suivant(J), Fa, Rgs1)
    ;   Info = interaction_entre_atomes_suivants
    ).
