:- encoding(utf8).
/*  L'attestation des lexicalisations françaises de K par l'accord de deux témoins indépendants (docs/ATTESTATION_ACCORD.md ;
    règle oedipamaas/k/accord.pl, version accord_0_1). Décisions de la propriétaire du 24/12/2026.

        swipl outils/k/attester_accord.pl --sortie /home/user/donnees/k/accord_2412 \
              [--k DOSSIER] [--wordnet DICT] [--iconclass TXT] [--lignees FICHIER] [--date AAAA-MM-JJ]

    CE PROGRAMME NE MODIFIE PAS K. Il lit un K construit (k.pl, en flux, ligne à ligne, chaque terme contrôlé par lire_k.pl), l'inventaire
    nominal de WordNet (data.noun) et les libellés d'Iconclass (couche outils/k/temoins_iconclass.pl), et il écrit, dans --sortie :
      jugements_accord.pl    des jugements `attestee` (schéma `jugements`), un par relation de lexicalisation de K dont l'assertion a deux
                             témoins indépendants ; source ressource(T1+T2), méthode accord_independant_0_1 ; à donner à une configuration À PART
                             (une configuration qui les nomme, à écrire au versement) : rien n'entre dans le K de production (consigne du 17/12) ;
      provenance_lexicale.pl la provenance de chaque assertion lexicale française nominale témoignée : assertion/6 (accord.pl) et divergence/3 ;
      ecarts_versions.pl     les écarts entre versions d'une même notation : ecart_versions/5 (document, § 2.6). Ils sont dans un fichier
                             à part, et non dans provenance_lexicale.pl : les lecteurs de ce dernier (oedipamaas/typage/, étape 4)
                             refusent tout terme qu'ils ne connaissent pas ;
      rapport.txt, MANIFESTE.pl : comptes, empreintes des entrées, du code et des sorties, version, date.
    Deux exécutions sur les mêmes entrées et la même date donnent les mêmes octets. Gardes (garde_sortie.pl) : une option inconnue
    est une erreur ; --sortie ne peut être ni le K lu, ni un dossier qui contient un k.pl, ni un dossier du dépôt.

    Options (défauts) :
      --k         /home/user/donnees/k/iconclass_04_aat202612     (k.pl d'un K nommé en mode complet)
      --wordnet   /home/user/donnees/WordNet-3.0/dict
      --iconclass /home/user/donnees/iconclass-data/txt
      --lignees   oedipamaas/k/configs/lignees_0_2.pl
      --date      le jour

    PÉRIMÈTRE de la version 0.1 : le français, les noms (entrées WOLF de catégorie n, entrées DBnary `noun`, termes de l'AAT, libellés
    d'Iconclass), le pivot WordNet 3.0 nominal. Les verbes et les adjectifs suivront la même règle (document, § 6).  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(filesex)).
:- use_module(library(crypto)).
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/cles', [cle_recherche/2]).
:- use_module('../../oedipamaas/k/flux', [lire_lignes/3, empreinte_fichier/2]).
:- use_module('../../oedipamaas/k/lire_k', [lire_termes/3, lire_termes_texte/4]).
:- use_module('../../oedipamaas/k/importer_wordnet', [lemmes_de_synsets/3]).
:- use_module(temoins_iconclass).
:- use_module(garde_sortie).

:- if(\+ current_prolog_flag(attester_accord_bibliotheque, true)).
:- initialization(main, main).
:- endif.

:- dynamic wolf_/3, dbe_/3, dbt_/4, dba_/2, aat_/3.

main :-
    current_prolog_flag(argv, Argv),
    (   catch(options(Argv, Opts), E0, ( print_message(error, E0), halt(2) )) -> true
    ;   format(user_error, 'usage : swipl outils/k/attester_accord.pl --sortie DOSSIER [--k D] [--wordnet D] [--iconclass D] [--lignees F] [--date J]~n', []),
        halt(2)
    ),
    (   catch_with_backtrace(attester(Opts), E, ( print_message(error, E), fail )) -> halt(0) ; halt(1) ).

options(Argv, o(Sortie, K, Wn, Ic, Lig, Date)) :-
    options_connues(Argv, ['--sortie', '--k', '--wordnet', '--iconclass', '--lignees', '--date']),
    opt(Argv, '--sortie', S0), absolute_file_name(S0, Sortie),
    racine_du_depot(R),
    opt_ou(Argv, '--k', '/home/user/donnees/k/iconclass_04_aat202612', K),
    opt_ou(Argv, '--wordnet', '/home/user/donnees/WordNet-3.0/dict', Wn),
    opt_ou(Argv, '--iconclass', '/home/user/donnees/iconclass-data/txt', Ic),
    directory_file_path(R, 'oedipamaas/k/configs/lignees_0_2.pl', LigDef),
    opt_ou(Argv, '--lignees', LigDef, Lig),
    (   opt(Argv, '--date', Date) -> true ; get_time(T), format_time(atom(Date), '%F', T) ),
    garde_sortie(Sortie, [K], R).
opt(Argv, Nom, V) :- append(_, [Nom, V|_], Argv), !.
opt_ou(Argv, Nom, D, V) :- ( opt(Argv, Nom, V0) -> V = V0 ; V = D ).

racine_du_depot(R) :-
    source_file(user:attester(_), F), !,
    file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).

phase(Nom) :- statistics(cputime, T), format(user_error, '[~2f s CPU] ~w~n', [T, Nom]).

% --- le traitement ---------------------------------------------------------------------------------------------------------------
attester(o(Sortie, DK, DWn, DIc, FLig, Date)) :-
    make_directory_path(Sortie),
    directory_file_path(DK, 'k.pl', FK),
    directory_file_path(DWn, 'data.noun', FData),
    lire_termes(FLig, lignees, TLig),
    memberchk(version_lignees(VLig), TLig),
    include([T]>>(T = lignee(_, _, _)), TLig, Lignees), lignees_valides(Lignees),
    phase(lignees),
    % l'inventaire nominal du pivot : clé du lemme -> synsets
    lemmes_de_synsets(n, FData, Lemmes),
    findall(Cle-C, ( member(lemme(O, M), Lemmes), id_synset(O, C), lemme_cle(M, Cle) ), P0),
    sort(P0, P1), group_pairs_by_key(P1, P2), list_to_assoc(P2, Inv),
    phase(wordnet),
    % K, en flux
    lire_k_utile(FK),
    phase(k),
    % Iconclass
    libelles_bilingues(DIc, Libelles, FicIc),
    phase(iconclass),
    temoins(Inv, Libelles, Temoins, Divergences, Originales),
    phase(temoins),
    assertions(Temoins, Lignees, Assertions),
    phase(assertions),
    jugements(Assertions, VLig, Date, Jugements),
    phase(jugements),
    ecrire_sorties(Sortie, Assertions, Divergences, Jugements, Originales,
                   entrees(FK, FData, FicIc, FLig, VLig), Date).

id_synset(O, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-n', [O]).
lemme_cle(M, Cle) :- atomic_list_concat(Ms, '_', M), atomic_list_concat(Ms, ' ', M2), cle_recherche(M2, Cle).

% --- la lecture de K : seulement les termes utiles, chacun contrôlé par le lecteur sûr --------------------------------------------
lire_k_utile(FK) :-
    retractall(wolf_(_, _, _)), retractall(dbe_(_, _, _)), retractall(dbt_(_, _, _, _)), retractall(dba_(_, _, _)), retractall(aat_(_, _, _)),
    lire_lignes(fichier(FK), [encodage(utf8)], ligne_k(FK)).

ligne_k(FK, _, S) :-
    (   ( sub_string(S, 0, _, _, "entree(wolf,") ; sub_string(S, 0, _, _, "entree(dbnary_fr,") ; sub_string(S, 0, _, _, "entree(aat,")
        ; sub_string(S, 0, _, _, "alignement("), sub_string(S, 0, 70, _, D), sub_string(D, _, _, _, ",dbnary_fr,") )
    ->  lire_termes_texte(S, FK, k, [T]), noter(T)
    ;   true
    ).

noter(entree(wolf, _, Id, F, _, A)) :- !,
    (   memberchk(categorie-n, A), memberchk(concept-C, A) -> cle_recherche(F, K), assertz(wolf_(K, C, Id)) ; true ).
noter(entree(dbnary_fr, _, E, F, Prov, A)) :- !,
    (   memberchk(traduction_de-De, A), memberchk(langue-en, A)
    ->  ( memberchk(sens-Ss, A) -> true ; Ss = [] ), cle_recherche(F, W), assertz(dbt_(De, E, W, Ss))
    ;   memberchk(langue-fr, A), memberchk(categorie-noun, A)
    ->  ( Prov = prov(_, bloc(Iri), _) -> true ; Iri = E ), cle_recherche(F, K), assertz(dbe_(Iri, E, K))
    ;   true
    ).
noter(entree(aat, _, _, F, _, A)) :- !,
    (   memberchk(langue-L, A), memberchk(L, [fr, en]), memberchk(concepts-Cs, A)
    ->  cle_recherche(F, K), forall(member(C, Cs), assertz(aat_(C, L, K)))
    ;   true
    ).
% un alignement de rang 2 (`rang_inferieur`, docs/PIVOT_SENS_A_SENS.md, § 3) ne porte aucune relation de K : il est ignoré
noter(alignement(_, dbnary_fr, _, E, _, _, C, _, St, _)) :- !, ( St == rang_inferieur -> true ; assertz(dba_(E, C)) ).
noter(_).

% --- les témoins ---------------------------------------------------------------------------------------------------------------------
% temoin(fr, Cle, Concept, Lignee, Nature, Preuve) ; divergence(Lignee, Source, Concepts) ; Originales : comptes des assertions originales lues
temoins(Inv, Libelles, Temoins, Divergences, originales(NTr, NAat, NIc)) :-
    % WOLF : automatique
    findall(temoin(fr, K, C, wolf, automatique, wolf(Id)), wolf_(K, C, Id), TW),
    % le Wiktionnaire : par sens source (une traduction sans sens lié est sa propre source)
    findall(src(Iri, Ws)-W, ( dbt_(Iri, Tr, W, Ss), ( Ss == [] -> Ws = traduction(Tr) ; member(S, Ss), Ws = sens(S) ) ), SW0),
    length(SW0, NTr),
    msort(SW0, SW1), group_pairs_by_key(SW1, SW),
    findall(R, ( member(src(Iri, Ws)-Mots, SW), dbe_(Iri, _, K), determination(Mots, Inv, D),
                 resultat(D, fr, K, wiktionnaire, wiktionnaire(Iri, Ws), R) ), RW),
    % l'AAT : par concept du thésaurus, ses termes anglais ; chaque terme français du concept
    findall(Ca, aat_(Ca, fr, _), Cas0), sort(Cas0, Cas),
    findall(x, aat_(_, fr, _), XA), length(XA, NAat),
    findall(R, ( member(Ca, Cas), findall(W, aat_(Ca, en, W), Ws0), sort(Ws0, Ws), determination(Ws, Inv, D),
                 aat_(Ca, fr, K), resultat(D, fr, K, aat, aat(Ca), R) ), RA0),
    sort(RA0, RA),
    % Iconclass : un libellé bilingue à un seul terme
    length(Libelles, NIc),
    findall(R, ( member(libelle_bilingue(N, KF, KE), Libelles), determination([KE], Inv, D),
                 resultat(D, fr, KF, iconclass, iconclass(N), R) ), RI),
    append([RW, RA, RI], Rs),
    findall(T, member(t(T), Rs), T1),
    findall(Dv, member(d(Dv), Rs), Dv0), sort(Dv0, Divergences),
    append(TW, T1, T2), sort(T2, Temoins).

resultat(determine(C, J), L, K, Lig, Src, t(temoin(L, K, C, Lig, derivee, preuve(Src, J)))).
resultat(divergence(Cs), _, K, Lig, Src, d(divergence(Lig, K-Src, Cs))).
% indetermine : aucun témoin, rien à rapporter (le choix du concept est un alignement automatique, non rejouable : pas un témoin)

% --- les jugements ---------------------------------------------------------------------------------------------------------------------
% Un jugement `attestee` par relation de lexicalisation de K qui porte une assertion validée indépendamment : les liens de WOLF et
% les alignements de DBnary de même clé et même concept. Une assertion validée sans relation dans K n'ajoute rien à K (rapportée).
jugements(Assertions, VLig, Date, Jugements) :-
    findall(J, ( member(assertion(fr, K, C, validee_independamment, T1-T2, Ts), Assertions),
                 relation_de_k(K, C, Sel),
                 jugement_accord(Sel, T1, T2, Ts, VLig, Date, J) ),
            J0),
    sort(J0, Jugements).

relation_de_k(K, C, lexicalisation(wolf, Id, C)) :- wolf_(K, C, Id).
relation_de_k(K, C, lexicalisation(dbnary_fr, E, C)) :- dbe_(_, E, K), dba_(E, C).

jugement_accord(Sel, T1, T2, Ts, VLig, Date, jugement(Etiq, Sel, attestee, ressource(Src), accord_independant_0_1, iconographie_fr,
                                                  accord_0_1, Date, Just, [])) :-
    format(atom(Src), '~w+~w', [T1, T2]),
    findall(P, ( member(temoin(_, _, _, L, _, P0), Ts), memberchk(L, [T1, T2]), format(atom(P), '~w : ~q', [L, P0]) ), Ps),
    atomic_list_concat(Ps, ' ; ', Pj),
    format(atom(Just), 'accord de deux temoins de lignees disjointes (~w) : ~w', [VLig, Pj]),
    format(atom(T), '~q', [Sel]), crypto_data_hash(T, H, [algorithm(sha256), encoding(utf8)]), sub_atom(H, 0, 20, _, H20),
    atom_concat(acc_, H20, Etiq).

% --- les écarts entre versions d'une même notation --------------------------------------------------------------------------
% ecart_versions(Langue, Cle, iconclass(Notation), ConceptDeLaVersionAnglaise, ConceptsValides) : le libellé anglais de la notation
% détermine un concept qui n'est pas parmi les concepts validés indépendamment du mot français de son libellé. Ce n'est PAS une
% contradiction : le mot peut avoir d'autres sens que ceux qui sont validés (aucune clôture de l'inventaire français, décision du
% 25/12, Q-C). L'écart est rapporté pour que la divergence des versions reste représentable ; il n'est jamais tranché.
ecarts_de_versions(Assertions, Ecarts) :-
    findall(K-C, member(assertion(fr, K, C, validee_independamment, _, _), Assertions), KV0), sort(KV0, KV),
    findall(ecart_versions(fr, K, iconclass(N), C2, Cs),
            ( member(assertion(fr, K, C2, _, _, Ts), Assertions),
              member(temoin(fr, K, C2, iconclass, derivee, preuve(iconclass(N), _)), Ts),
              findall(C, member(K-C, KV), Cs), Cs \== [], \+ memberchk(C2, Cs) ),
            E0),
    sort(E0, Ecarts).

% --- les sorties ---------------------------------------------------------------------------------------------------------------------
ecrire_sorties(Sortie, Assertions, Divergences, Jugements, originales(NTr, NAat, NIc), entrees(FK, FData, FicIc, FLig, VLig), Date) :-
    directory_file_path(Sortie, 'jugements_accord.pl', FJ),
    directory_file_path(Sortie, 'provenance_lexicale.pl', FP),
    directory_file_path(Sortie, 'ecarts_versions.pl', FE),
    directory_file_path(Sortie, 'rapport.txt', FR),
    directory_file_path(Sortie, 'MANIFESTE.pl', FM),
    version_accord(VA),
    ecrire_termes(FJ, ['% Jugements d attestation par accord de deux temoins independants (outils/k/attester_accord.pl, ~w). NE PAS donner au K de production.'-[VA]], Jugements),
    findall(relations_k(fr, K, C, Sels), ( member(assertion(fr, K, C, validee_independamment, _, _), Assertions),
                                           findall(Sel, relation_de_k(K, C, Sel), Sels0), sort(Sels0, Sels) ), RelsK),
    append(Divergences, RelsK, Annexes),
    ecrire_termes(FP, ['% Provenance des assertions lexicales francaises nominales (accord.pl, ~w) : assertion(Langue, Cle, Concept, Statut, Paire, Temoins) ; divergence(Lignee, Source, Concepts) ; relations_k(Langue, Cle, Concept, Selecteurs) : les relations de K que porte une assertion validee ([] : aucune).'-[VA]],
                  [version(VA)|Assertions], Annexes),
    % les écarts, à part : calculés après les jugements, sans effet sur eux ni sur les divergences
    ecarts_de_versions(Assertions, Ecarts),
    ecrire_termes(FE, ['% Ecarts entre versions d une notation (outils/k/attester_accord.pl, ~w) : ecart_versions(Langue, Cle, iconclass(Notation), ConceptAnglais, ConceptsValides) : ecart rapporte, non une contradiction.'-[VA]], Ecarts),
    % comptes
    findall(St, member(assertion(_, _, _, St, _, _), Assertions), Sts), msort(Sts, StsM), clumped_compte(StsM, CSt),
    findall(Ls, ( member(assertion(_, _, _, _, _, Ts), Assertions), findall(L, member(temoin(_, _, _, L, _, _), Ts), Ls0), sort(Ls0, Ls) ), LsL),
    msort(LsL, LsM), clumped_compte(LsM, CLs),
    findall(P, member(assertion(_, _, _, validee_independamment, P, _), Assertions), Pv), msort(Pv, PvM), clumped_compte(PvM, CPv),
    findall(x, ( member(assertion(fr, K, C, validee_independamment, _, _), Assertions), \+ relation_de_k(K, C, _) ), Sans), length(Sans, NSans),
    findall(Lg, member(divergence(Lg, _, _), Divergences), Dl), msort(Dl, DlM), clumped_compte(DlM, CDv),
    length(Jugements, NJ), length(Assertions, NA),
    findall(R-N, ( member(R, [wolf, dbnary_fr]), aggregate_all(count, member(jugement(_, lexicalisation(R, _, _), _, _, _, _, _, _, _, _), Jugements), N) ), CJ),
    setup_call_cleanup(open(FR, write, S, [encoding(utf8)]),
        ( format(S, 'Attestation par accord (~w, lignees ~w), le ~w~n~n', [VA, VLig, Date]),
          format(S, 'Assertions originales lues : ~d traductions du Wiktionnaire (fr vers en), ~d termes francais de l AAT, ~d libelles bilingues a un terme d Iconclass~n', [NTr, NAat, NIc]),
          format(S, 'Assertions lexicales francaises nominales temoignees : ~d~n', [NA]),
          format(S, '~nPar statut :~n', []), forall(member(X-N, CSt), format(S, '  ~w : ~d~n', [X, N])),
          format(S, '~nPar ensemble de temoins :~n', []), forall(member(X-N, CLs), format(S, '  ~w : ~d~n', [X, N])),
          format(S, '~nValidees independamment, par paire retenue :~n', []), forall(member(X-N, CPv), format(S, '  ~w : ~d~n', [X, N])),
          format(S, '~nValidees sans relation dans K (n ajoutent rien a K) : ~d~n', [NSans]),
          format(S, '~nDivergences (un sens source qui determine plusieurs concepts), par lignee :~n', []), forall(member(X-N, CDv), format(S, '  ~w : ~d~n', [X, N])),
          length(Ecarts, NEc), format(S, '~nEcarts entre versions d une notation (rapportes, non des contradictions) : ~d~n', [NEc]),
          format(S, '~nJugements ecrits : ~d~n', [NJ]), forall(member(X-N, CJ), format(S, '  relations ~w : ~d~n', [X, N])) ),
        close(S)),
    % le manifeste
    racine_du_depot(Rac),
    findall(f(Ff, H), ( member(Ff, [FK, FData, FLig|FicIc]), empreinte_fichier(Ff, H) ), EIn),
    findall(f(Ff, H), ( member(Rel, ['oedipamaas/k/accord.pl', 'outils/k/attester_accord.pl', 'outils/k/temoins_iconclass.pl']),
                        directory_file_path(Rac, Rel, Ff), empreinte_fichier(Ff, H) ), ECode),
    findall(f(Ff, H), ( member(Ff, [FJ, FP, FE, FR]), empreinte_fichier(Ff, H) ), EOut),
    ecrire_termes(FM, ['% Manifeste de l attestation par accord'-[]],
                  [version(VA), lignees(VLig), date(Date), entrees(EIn), code(ECode), sorties(EOut)], []).

clumped_compte(L, C) :- clumped(L, C).

ecrire_termes(F, Entetes, Termes) :- ecrire_termes(F, Entetes, Termes, []).
ecrire_termes(F, Entetes, T1, T2) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( forall(member(Fmt-Args, Entetes), ( format(S, Fmt, Args), nl(S) )),
          forall(( member(T, T1) ; member(T, T2) ), ( write_term(S, T, [quoted(true), ignore_ops(true)]), write(S, '.'), nl(S) )) ),
        close(S)).
