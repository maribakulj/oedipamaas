:- encoding(utf8).
/*  La politique de préférence : les tests de RÉGRESSION de trois défauts relevés par la revue ciblée (rapport REVUE.md,
    CE-2 et le § « le repli »), écrits d'après la spécification seule (docs/POLITIQUE_PREFERENCE.md, § 7.7, § 12.1, § 13,
    § 6.3) et la règle permanente « pas de repli silencieux », sans regarder la correction.

      regr_qlf        CE-2, la provenance de l'index (§ 7.7 : « un index est servi seulement s'il est établi qu'il est celui de la
                      source contrôlée »). Un rangs_sens.qlf plus récent que rangs_sens.pl mais compilé depuis une AUTRE source
                      ne doit jamais être servi. Issues acceptées : (a) la source contrôlée est servie (les rangs servis sont
                      ceux du .pl ; versions.preference annonce le sha256 de ce .pl) ; (b) une erreur nommée est levée.
                      Jamais : (c) les rangs du .qlf étranger servis, alors que la description annonce la source.
                      Une base minimale est fabriquée dans un répertoire temporaire ; la base réelle n'est jamais touchée.
      regr_sans_pol   le module de la requête sans M:preference/1 : le noyau lève une erreur nommée qui mentionne la préférence ou
                      la politique ; il ne prend pas `historique` en silence (règle permanente, § 13.3 écart 2 de la conception).
      regr_aide       le texte de --aide : la ligne de --preference mentionne le délai ou l'échéance, car l'invariance des statuts
                      ne vaut qu'en calcul complet et sous budget seul (§ 6.3 ; sous délai le statut peut changer).

    Les valeurs attendues viennent du document : les rangs servis sont ceux de la source (§ 7.2, § 7.7), la clé vaut r(0, R) (§ 7.2).
    Aucune ne vient d'une sortie du moteur.

    Générateur : graine fixée (OEDIPAMAAS_GRAINE_PREFERENCE_REGR, entier ; défaut 20261214), nombre de cas
    OEDIPAMAAS_CAS_PREFERENCE_REGR (défaut 8). La graine est affichée ; un échec la rappelle.

    Ambiguïtés de la spécification, isolées ici : le nom de l'erreur « module sans politique » n'est pas défini : on accepte toute
    erreur error(Formel, _) dont le terme formel mentionne « politique » ou « preference » (et qui n'est pas une procédure
    inconnue) ; le nom de l'erreur « .qlf étranger » n'est pas défini : on accepte toute erreur error(Formel, _) nommée ; l'avertissement
    de l'issue (a) n'est pas contrôlé (il sort par user_error, hors de portée d'un test).  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module('../../oedipamaas/socle/empreinte_code').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(error)).

:- prolog_load_context(directory, D), asserta(regr_dossier(D)).
regr_racine(R) :- regr_dossier(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

regr_graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_PREFERENCE_REGR', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 20261214 ).
regr_nombre(N) :- ( getenv('OEDIPAMAAS_CAS_PREFERENCE_REGR', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 8 ).

:- initialization(( regr_graine(G), regr_nombre(N), format(user_error, "% preference_regressions : graine ~w, ~w cas~n", [G, N]) )).

% =====================================================================================================================
% Les outils : une base minimale temporaire, un index signé, un .qlf compilé à part
% =====================================================================================================================

regr_base(Base) :- tmp_file(regr_base, Base), make_directory_path(Base).

% une base minimale : rangs_sens.pl (module rangs_sens) signé par rangs_sens.code.empreinte (comme les produits de la base) ;
% Faits : [f(Langue, Cat, Mot, Noeud, Rang)]
ecrire_index(Dir, Faits) :-
    directory_file_path(Dir, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).~n:- encoding(utf8).~n", []),
          format(S, "index_rangs(definition(1), parametres([]), ressources([]), convention_noeuds(wn30_pos_offset), couverture([])).~n", []),
          forall(member(f(L, C, M, N, R), Faits), format(S, "rang_sens(~q, ~q, ~q, ~q, ~q, lemme).~n", [L, C, M, N, R])) ),
        close(S)).

signer_index(Base) :-
    regr_racine(R),
    directory_file_path(R, 'oedipamaas/socle/preference.pl', Code), sha256_fichier(Code, Sha),
    ecrire_empreinte_produit(Base, rangs_sens, R, ['oedipamaas/socle/preference.pl'-Sha], [], []).

base_signee(Faits, Base) :- regr_base(Base), ecrire_index(Base, Faits), signer_index(Base).

% compile Faits en un .qlf (sous-processus : le processus du test ne charge jamais la source étrangère) et le dépose dans Base
% sous le nom rangs_sens.qlf ; Delta : sa date de modification, par rapport à rangs_sens.pl de Base, en secondes (> 0 : plus récent)
poser_qlf_etranger(Base, FaitsEtrangers, Delta) :-
    regr_base(Etr), ecrire_index(Etr, FaitsEtrangers),
    directory_file_path(Etr, 'rangs_sens.pl', Pl),
    format(atom(Goal), "qcompile('~w')", [Pl]),
    current_prolog_flag(executable, Exe),
    process_create(Exe, ['-q', '-g', Goal, '-t', halt], [stderr(null), stdout(null), process(P)]),
    process_wait(P, Statut), assertion(Statut == exit(0)),
    directory_file_path(Etr, 'rangs_sens.qlf', QlfEtr),
    assertion(exists_file(QlfEtr)),
    directory_file_path(Base, 'rangs_sens.qlf', Qlf),
    copy_file(QlfEtr, Qlf),
    dater_qlf(Base, Delta).

dater_qlf(Base, Delta) :-
    directory_file_path(Base, 'rangs_sens.pl', Pl), directory_file_path(Base, 'rangs_sens.qlf', Qlf),
    time_file(Pl, T), T1 is T + Delta,
    set_time_file(Qlf, _, [modified(T1)]),
    time_file(Qlf, TQ), time_file(Pl, TP),
    (   Delta > 0 -> assertion(TQ > TP) ; assertion(TQ < TP) ).

% les faits servis par le module rangs_sens (vide s'il n'est pas défini)
faits_servis(Fs) :-
    (   current_module(rangs_sens), predicate_property(rangs_sens:rang_sens(_, _, _, _, _, _), defined)
    ->  findall(f(L, C, M, N, R), rangs_sens:rang_sens(L, C, M, N, R, _), Fs0), msort(Fs0, Fs)
    ;   Fs = []
    ).

% une erreur NOMMÉE : error(Formel, _) avec un terme formel qui n'est ni libre ni une procédure inconnue
erreur_nommee(E) :-
    nonvar(E), E = error(F, _), nonvar(F), \+ F = existence_error(procedure, _), \+ F = instantiation_error,
    ( atom(F) ; compound(F) ), !.

sans_derogation :- unsetenv('OEDIPAMAAS_INDEX_PERIME').

% L'oracle de la propriété CE-2. Faits : les faits de la source contrôlée (le .pl de Base), Etr : ceux du .qlf étranger.
% Une issue est conforme si : (a) la préparation réussit, les faits servis sont exactement ceux de la source, la description annonce
% le sha256 du .pl, et la clé du candidat des faits modifiés est celle du rang de la SOURCE ; ou (b) une erreur nommée.
issue_conforme(Base, Faits, Etr) :-
    sans_derogation,
    catch(( preference:preparer_politique(rang_traduction_cumule, Base, D), Res = ok(D) ), E, Res = exception(E)),
    (   Res = exception(Ex)
    ->  (   erreur_nommee(Ex) -> true
        ;   format(user_error, "issue non conforme : exception non nommée ~q~n", [Ex]), fail )
    ;   Res = ok(D),
        faits_servis(Servis),
        (   servis_conformes(Servis, Faits, Etr) -> true
        ;   format(user_error, "issue non conforme : faits servis ~q (source ~q, .qlf étranger ~q)~n", [Servis, Faits, Etr]), fail
        ),
        directory_file_path(Base, 'rangs_sens.pl', Pl), sha256_fichier(Pl, Sha),
        atom_string(Sha, ShaS),
        (   ShaS == D.index.sha256 -> true
        ;   format(user_error, "issue non conforme : la description annonce ~q, la source est ~q~n", [D.index.sha256, ShaS]), fail ),
        forall(( member(f(L, C, M, N, R), Faits), \+ memberchk(f(L, C, M, N, R), Etr) ),
               (   cle_du_fait(L, C, M, N, K) -> ( K == r(0, R) -> true
                   ; format(user_error, "issue non conforme : clé ~q pour le rang de la source ~w~n", [K, R]), fail )
               ;   format(user_error, "issue non conforme : pas de clé pour ~q~n", [f(L, C, M, N, R)]), fail ))
    ).

% les faits servis sont exactement ceux de la source (et, quand elle diffère, pas ceux du .qlf étranger)
servis_conformes(Servis, Faits, Etr) :-
    msort(Faits, Ft), msort(Etr, Et), msort(Servis, St),
    St == Ft, ( Ft == Et -> true ; St \== Et ).

% la clé de rang_traduction_cumule d'un candidat dont le sens témoin est (L, C, M, N)
cle_du_fait(L, C, M, N, K) :-
    atome_de_la_categorie(C, A),
    preference:cle_candidat(rang_traduction_cumule, ctx(L, L), candidat(A, appui(e1, e1, p, chemin(M, [N, t])), [], 0), K).
atome_de_la_categorie(n, type(x, t)).
atome_de_la_categorie(v, evenement(x, t)).
atome_de_la_categorie(a, propriete(x, t)).

prefixe(n, 1). prefixe(v, 2). prefixe(a, 3).

% pose M:preference(Nom) dans le module de la requête (ou rien : aucune)
regr_poser(aucune, _) :- !.
regr_poser(Nom, M) :- assertz(M:preference(Nom)).

% un cas tiré : Faits de la source, Etr = les mêmes faits dont un rang est modifié (différent)
cas_tire(I, Faits, Etr) :-
    random_between(3, 8, NF),
    numlist(1, NF, Is),
    maplist(fait_tire(I), Is, Faits),
    random_member(f(L, C, M, N, R), Faits),
    random_between(1, 40, Dl), R1 is R + Dl,
    maplist(muter(f(L, C, M, N, R), f(L, C, M, N, R1)), Faits, Etr).
muter(Avant, Apres, F, G) :- ( F == Avant -> G = Apres ; G = F ).
fait_tire(I, J, f(L, C, M, N, R)) :-
    random_member(L, [fr, en]), random_member(C, [n, v, a]),
    format(atom(M), "mot~w_~w", [I, J]),
    prefixe(C, P), N is 100000000 * P + 1000 * I + J,
    random_between(1, 50, R).

% =====================================================================================================================
% CE-2 : la provenance de l'index
% =====================================================================================================================

:- begin_tests(regr_qlf).

% le contre-exemple de la revue (ce_qlf.pl), ramené à une base minimale : lion n'a le rang 1 que dans la source ; le .qlf, plus
% récent, le met à 99
faits_lion([ f(fr, n, lion, 102129165, 1), f(fr, n, lion, 102129166, 2), f(en, n, lion, 102129165, 3), f(fr, v, courir, 201000001, 4) ]).
faits_lion_etrangers([ f(fr, n, lion, 102129165, 99), f(fr, n, lion, 102129166, 2), f(en, n, lion, 102129165, 3), f(fr, v, courir, 201000001, 4) ]).

% la condition qui rend le test non vide : l'index signé seul est accepté et servi (sans .qlf, la source fait foi)
test(temoin_sans_qlf_la_source_est_servie) :-
    sans_derogation,
    faits_lion(F), base_signee(F, B),
    preference:preparer_politique(rang_traduction_cumule, B, D),
    msort(F, Fs), faits_servis(Servis), assertion(Servis == Fs),
    assertion(D.politique == "rang_traduction_cumule"),
    cle_du_fait(fr, n, lion, 102129165, K), assertion(K == r(0, 1)).

% CE-2 : positif (le test détecte le défaut) : un .qlf étranger plus récent n'est jamais servi
test(qlf_etranger_plus_recent_n_est_jamais_servi) :-
    faits_lion(F), faits_lion_etrangers(Etr), base_signee(F, B), poser_qlf_etranger(B, Etr, 10),
    assertion(issue_conforme(B, F, Etr)).

% la même propriété, sur des cas tirés (graine fixée ou variable reproductible)
test(qlf_etranger_plus_recent_cas_tires) :-
    regr_graine(G), regr_nombre(N), set_random(seed(G)),
    forall(between(1, N, I),
           (   cas_tire(I, F, Etr), base_signee(F, B), poser_qlf_etranger(B, Etr, 10),
               (   issue_conforme(B, F, Etr) -> true
               ;   format(user_error, "graine ~w, cas ~w : un .qlf étranger plus récent a été servi (faits de la source ~q)~n", [G, I, F]), fail )
           )).

% cas limite : le .qlf étranger n'est plus récent que d'une seconde (la plus petite différence que les systèmes de fichiers rendent sans
% ambiguïté ; le chargement actuel l'accepte dès qu'il n'est « pas plus ancien »)
test(qlf_etranger_plus_recent_d_une_seconde_n_est_jamais_servi) :-
    faits_lion(F), faits_lion_etrangers(Etr), base_signee(F, B), poser_qlf_etranger(B, Etr, 1),
    assertion(issue_conforme(B, F, Etr)).

% négatif (le contrôle de l'oracle) : un .qlf étranger plus ancien que la source n'est pas pris non plus (c'est déjà vrai)
test(qlf_etranger_plus_ancien_n_est_pas_servi) :-
    faits_lion(F), faits_lion_etrangers(Etr), base_signee(F, B), poser_qlf_etranger(B, Etr, -10),
    assertion(issue_conforme(B, F, Etr)).

% un .qlf issu de la MÊME source : l'issue est conforme (source servie, ou erreur nommée si la provenance n'est pas établissable)
test(qlf_de_la_meme_source_issue_conforme) :-
    faits_lion(F), base_signee(F, B), poser_qlf_etranger(B, F, 10),
    assertion(issue_conforme(B, F, F)).

% un .qlf illisible, plus récent : jamais en silence ; la source est servie (avec avertissement) ou une erreur nommée est levée
test(qlf_illisible_plus_recent_issue_conforme) :-
    faits_lion(F), faits_lion_etrangers(Etr), base_signee(F, B),
    directory_file_path(B, 'rangs_sens.qlf', Qlf),
    setup_call_cleanup(open(Qlf, write, S, [encoding(utf8)]), format(S, "pas un qlf~n", []), close(S)),
    dater_qlf(B, 10),
    assertion(issue_conforme(B, F, Etr)).

% le contrôle de l'oracle lui-même : des faits servis qui sont ceux du .qlf étranger sont jugés non conformes, ceux de la source conformes
test(l_oracle_detecte_le_service_de_l_index_etranger) :-
    faits_lion(F), faits_lion_etrangers(Etr),
    assertion(servis_conformes(F, F, Etr)),
    assertion(\+ servis_conformes(Etr, F, Etr)),
    assertion(\+ servis_conformes([], F, Etr)),
    assertion(\+ servis_conformes([f(fr, n, lion, 102129165, 1)], F, Etr)).

:- end_tests(regr_qlf).

% =====================================================================================================================
% Le module sans politique
% =====================================================================================================================

:- begin_tests(regr_sans_pol).

% appelle le noyau par un module temporaire, comme le fait solutions_classees/5, avec ou sans M:preference/1
vue_par_module(Id, Pose, Resultat) :-
    t_harnais:preparer(Id, K, G, requete(_, F), _, LQ, _),
    catch(( satisfaction:in_temporary_module(M,
                  ( satisfaction:charger(M, G), satisfaction:poser_langues(M, [langue_requete(LQ)]), user:regr_poser(Pose, M) ),
                  satisfaction:vue(K, M, F, [budget(inf)], Vue) ),
              Resultat = vue(Vue) ),
          E, Resultat = exception(E)).

mentionne(Terme, Mots) :-
    sub_term(S, Terme),
    (   ( atom(S) ; string(S) ) -> A = S ; compound(S), compound_name_arity(S, A, _) ),
    downcase_atom(A, D), member(Mot, Mots), sub_atom(D, _, _, _, Mot), !.

erreur_de_politique(E) :-
    erreur_nommee(E), E = error(F, _), mentionne(F, [politique, preference, 'préférence']).

cas_lexicaux([c01_lionne_exhaustive, c04_lion_anglais_polyseme, c05_lion_francais_complet]).

% positif (le défaut est détecté) : sans M:preference/1 une erreur nommée, pas de repli sur historique
test(module_sans_politique_leve_une_erreur_nommee) :-
    forall(( cas_lexicaux(Is), member(Id, Is) ),
           (   vue_par_module(Id, aucune, R),
               (   R = exception(E) -> assertion(erreur_de_politique(E))
               ;   R = vue(V), format(user_error, "~w : le noyau a rendu ~q sans politique posée (repli silencieux)~n", [Id, V]), fail ))).

% négatif (le témoin) : avec la politique posée, le même appel réussit (le test ne passe pas par une panne du montage)
test(avec_politique_posee_le_meme_appel_reussit) :-
    forall(( cas_lexicaux(Is), member(Id, Is) ),
           (   vue_par_module(Id, historique, R), assertion(R = vue(vue(_, _, _, _))) )).

% la sortie publique n'est pas changée : solutions_classees/5 pose historique par défaut
test(le_point_d_entree_public_garde_le_defaut_historique) :-
    t_harnais:preparer(c01_lionne_exhaustive, K, G, Q, _, LQ, _),
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)], V1),
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ), preference(historique)], V2),
    assertion(V1 == V2).

% cas limite : une politique à index posée sans préparation reste une erreur (aucun repli), nommée
test(politique_a_index_non_preparee_est_une_erreur_nommee) :-
    sans_derogation,
    forall(( cas_lexicaux(Is), member(Id, Is) ),
           (   vue_par_module(Id, rang_traduction_cumule, R),
               (   R = exception(E) -> assertion(erreur_de_politique(E))
               ;   true ) )).

% le contrôle de l'oracle : une erreur sans rapport avec la politique n'est pas acceptée
test(l_oracle_refuse_une_erreur_sans_rapport) :-
    assertion(\+ erreur_de_politique(error(type_error(integer, a), _))),
    assertion(\+ erreur_de_politique(error(existence_error(procedure, m:preference/1), _))),
    assertion(\+ erreur_de_politique(boum)),
    assertion(erreur_de_politique(error(politique_non_posee(m), _))),
    assertion(erreur_de_politique(error(domain_error(preference, x), _))).

:- end_tests(regr_sans_pol).

% =====================================================================================================================
% Le texte de --aide
% =====================================================================================================================

:- begin_tests(regr_aide).

% le texte de --aide, tel que la commande l'écrit
texte_de_l_aide(Texte) :-
    regr_racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    current_prolog_flag(executable, Exe),
    setup_call_cleanup(
        process_create(Exe, ['-q', Cmd, '--aide'], [stdout(pipe(Out)), stderr(pipe(Err)), process(P)]),
        ( read_string(Out, _, Texte0), read_string(Err, _, _) ),
        ( close(Out), close(Err) )),
    process_wait(P, Statut), assertion(Statut == exit(0)),
    Texte = Texte0.

% le bloc d'une option : sa ligne (« ␣␣--NOM ») et ses lignes de suite (plus indentées), jusqu'à la prochaine option
bloc_de_l_option(Texte, Option, Bloc) :-
    split_string(Texte, "\n", "", Lignes),
    format(string(Debut), "  --~w", [Option]),
    append(_, [L0|Suite], Lignes), sub_string(L0, 0, _, _, Debut), !,
    prendre_la_suite(Suite, Reste), atomic_list_concat([L0|Reste], ' ', A), atom_string(A, Bloc).
prendre_la_suite([L|Ls], [L|Rs]) :- continuation(L), !, prendre_la_suite(Ls, Rs).
prendre_la_suite(_, []).
continuation(L) :- sub_string(L, 0, 3, _, "   "), !.

% une mention du délai ou de l'échéance : insensible à la casse et aux accents
mention_du_delai(Bloc) :-
    string_lower(Bloc, B1), normaliser_accents(B1, B2),
    (   sub_string(B2, _, _, _, "delai") ; sub_string(B2, _, _, _, "echeance") ), !.
normaliser_accents(S0, S) :-
    string_codes(S0, Cs0), maplist(sans_accent, Cs0, Cs), string_codes(S, Cs).
sans_accent(C0, C) :- ( memberchk(C0-C1, [0'é-0'e, 0'è-0'e, 0'ê-0'e, 0'à-0'a, 0'â-0'a]) -> C = C1 ; C = C0 ).

% positif : le texte réel de --aide dit, dans la ligne de --preference, que l'invariance ne vaut pas sous délai
test(la_ligne_de_preference_mentionne_le_delai_ou_l_echeance) :-
    texte_de_l_aide(T), bloc_de_l_option(T, preference, B),
    (   mention_du_delai(B) -> true
    ;   format(user_error, "la ligne de --preference ne mentionne ni le délai ni l'échéance : ~s~n", [B]), fail ).

% l'extraction est bonne : le bloc de --preference ne déborde pas sur --delai-ms (qui, lui, parle du délai) ni sur --diagnostic
test(le_bloc_de_preference_est_bien_delimite) :-
    texte_de_l_aide(T), bloc_de_l_option(T, preference, B),
    assertion(sub_string(B, _, _, _, "rang_traduction_cumule")),
    assertion(\+ sub_string(B, _, _, _, "--diagnostic")),
    assertion(\+ sub_string(B, _, _, _, "  --delai-ms ")),       % l'en-tête de l'autre option (une citation « --delai-ms » dans le texte reste permise)
    assertion(\+ sub_string(B, _, _, _, "La garde dure")),
    bloc_de_l_option(T, 'delai-ms', Bd), assertion(mention_du_delai(Bd)),
    assertion(\+ sub_string(Bd, _, _, _, "rang_traduction_cumule")).

% négatif et limite : le détecteur de mention ne se contente pas de n'importe quoi, et lit les variantes d'écriture
test(le_detecteur_de_mention) :-
    assertion(\+ mention_du_delai("ni l'une ni l'autre ne change un statut, une classe ni ce que le verificateur accepte")),
    assertion(mention_du_delai("en calcul complet ; sous délai, le statut peut changer")),
    assertion(mention_du_delai("sous DÉLAI")),
    assertion(mention_du_delai("sous delai")),
    assertion(mention_du_delai("avant l'échéance")),
    assertion(mention_du_delai("avant l'echeance")),
    assertion(\+ mention_du_delai("")).

test(extraction_sur_un_texte_synthetique) :-
    T = "  --a X   premier\n                  suite de a, sous delai\n  --b Y   deuxieme\n  --c Z   troisieme\n",
    bloc_de_l_option(T, a, Ba), assertion(mention_du_delai(Ba)),
    bloc_de_l_option(T, b, Bb), assertion(\+ mention_du_delai(Bb)),
    assertion(\+ sub_string(Bb, _, _, _, "troisieme")),
    assertion(\+ bloc_de_l_option(T, absente, _)).

:- end_tests(regr_aide).
