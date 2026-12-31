:- encoding(utf8).
/*  Les variantes O3-S : classement des alignements nominaux de K contre les erreurs structurelles (chantier B, expérimental).
    Spécification : SPEC_VARIANTES_STRUCTURELLES.md (SHA-256 1c366da31cf6a039ebb57716b5769a114e1dec6cb24d770796c9d82f8c55d058), qui prolonge
    SPEC_PROTOTYPES.md (SHA-256 8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8) et ETUDE_O3 (§ 3 et § 5.A).
    Version des règles : « 0_1 » ; chaque variante porte l'identifiant `o3s_<nom>_0_1` et son fichier de seuils (outils/k/seuils_o3s_<nom>_0_1.pl).

    CE MODULE NE CHANGE RIEN À K. Comme alignement_sens.pl, il reçoit des faits (le contexte de alignement_sens:preparer_contexte/7, les appuis de
    appuis_k0/6, les classes O3-A de classe_appui/4) et rend des classes ; les lectures et les écritures sont dans outils/k/classer_alignements_s.pl.
    Aucune sortie n'emploie le mot réservé à la propriétaire (O3.Q1).

    PRINCIPES (S1 à S4). Chaque appui et chaque couple reçoit, par variante, une CLASSE (corrobore, refute, incertain ; couple_corrobore,
    couple_non_soutenu, couple_incertain), une RAISON, un TYPE d'erreur structurelle présumée et une STRATE. `refute` exige un certificat positif
    (casse, catégorie) : un appui absent, une glose absente, un lien de sens absent donnent `incertain`, jamais `refute`. Le type sert à stratifier
    la mesure, il ne vaut pas jugement. Aucun signal nouveau hors F-17 : les liens de sens (`sens-Ss`) ne servent qu'à `sens_source`, et
    `sens_source_sans_f17` en est l'ablation.

    LES VARIANTES (§ 2). Appui = (entrée, traduction, synset), comme alignement_sens.pl ; w = la forme anglaise normalisée (N1) ; Σ(w) = les synsets
    de la catégorie du synset qui ont un lemme égal à w en casse exacte ; Σ ∪ Σ~ = ceux de la clé repliée.
      casse        σ ∈ Σ : incertain(casse_exacte), type aucun. σ ∉ Σ, Σ non vide : refute(casse), type casse_repliee. σ ∉ Σ, Σ vide :
                   incertain(casse_seule), type casse_repliee.
      pivot        σ ∈ Σ, N = |Σ| : corrobore si au moins deux formes anglaises distinctes de l'entrée sont des lemmes de σ (seuil n2_corroboration)
                   ou si (clé du lemme, σ) est un lien WOLF ; sinon incertain(pivot_polyseme(N)) si N >= 2 (type pivot_polyseme(N), strate 2, 3-4
                   ou >=5), incertain(pivot_monoseme) si N = 1. σ ∉ Σ : incertain(pivot_hors_casse_exacte) (la casse est l'affaire de `casse`).
      sens_source  l'entrée a au moins deux sens DBnary. Les traductions de l'entrée qui atteignent σ (les appuis de K) : si deux formes distinctes
                   portent un même sens source (lien `sens-Ss`) : corrobore(sens_source_convergent) ; sinon si l'une n'a pas de lien :
                   incertain(sens_source_inconnu) ; sinon si K >= 2 sens sources différents et au moins deux formes :
                   incertain(sens_source_disperse(K)), type sens_source_disperse(K) ; sinon incertain(sens_source_unique).
      sens_source_sans_f17  les liens de sens ne sont pas lus : corrobore(convergence_entree) si deux formes distinctes de l'entrée atteignent σ,
                   sinon incertain(sens_source_non_lu).
      faux         l'union des refute à certificat : R-F1 et R-F2 de O3-A, et refute(casse) de `casse` (qui coïncide avec R-F1) ; pivot et
                   sens_source n'ont aucun certificat de refus. Aucun appui n'y entre par absence de preuve. Vue de mesure avec retrait :
                   couple_non_soutenu est retiré (comme la politique R2 de O3-A).
      rang         ordre total par lemme : palier autres (0), pivot_polyseme (1), refute (2), puis le rang O1 (rang_o1) ; aucun couple n'est retiré.
                   Le palier refute = couple_non_soutenu de `faux` ; le palier pivot_polyseme = type de couple pivot_polyseme(N) de `pivot`.
      tout         classes de casse, pivot, sens_source (ou sens_source_sans_f17) et faux, ordre de `rang`. Priorités : refute (faux) ; sinon un
                   avertissement structurel (casse_repliee > pivot_polyseme > sens_source_disperse) donne incertain avec sa raison ; sinon corrobore
                   si pivot ou sens_source corrobore ; sinon incertain(aucun_signal_structurel). Retrait : couple_non_soutenu comme `faux`.

    COUPLE (§ 3.6 de l'étude). couple_corrobore : un appui corrobore ; couple_non_soutenu : au moins un appui, tous refute, aucun lien WOLF ;
    couple_incertain : le reste, dont tout couple sans appui DBnary (WOLF seul : raison appui_dbnary_absent). Raison, type et strate d'un couple :
    ceux de l'appui représentant, le plus favorable par (classe, gravité du type, identifiants) ; gravité : aucun < sens_source_disperse(K) <
    pivot_polyseme(N) < casse_repliee < refute_certifie(R) (K, N croissants).

    TYPES (S3) : pivot_polyseme(N), casse_repliee, sens_source_disperse(K), refute_certifie(R), aucun.
    Aucun flottant, aucune dépendance à l'ordre de hachage : listes triées, ordre standard des termes, départage par identifiant.  */
:- module(alignement_sens_s, [ noms_variantes_s/1, noms_appui_s/1, id_variante_s/2,
                               seuils_s_valides/3, preparer_contexte_s/5,
                               classes_appui_s/4, classer_couples_s/4,
                               classe_de_couple_s/3, severite_type/2, strate_pivot/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module('../../oedipamaas/socle/option_fermee').
:- use_module('../../oedipamaas/k/cles').      % module du moteur, lu seulement (outil expérimental hors moteur)
:- use_module(alignement_sens).

% --- les identifiants -----------------------------------------------------------------------------------------------------------
%! noms_variantes_s(-Noms)   les huit variantes (tout et sens_source existent avec et sans F-17), dans l'ordre des colonnes
noms_variantes_s([casse, pivot, sens_source, sens_source_sans_f17, faux, rang, tout, tout_sans_f17]).
%! noms_appui_s(-Noms)   les variantes qui classent les appuis (rang n'ordonne que les couples)
noms_appui_s([casse, pivot, sens_source, sens_source_sans_f17, faux, tout, tout_sans_f17]).

version_suffixe('0_1').
id_variante_s(Nom, Id) :-
    noms_variantes_s(Ns), parmi(Ns, Nom), version_suffixe(V),
    atomic_list_concat([o3s, Nom, V], '_', Id).

% --- les seuils (fichiers séparés, empreints avant la mesure) -----------------------------------------------------------------
%  cles de seuil entières attendues, par variante : [Cle-Minimum]
seuils_attendus(casse, []).
seuils_attendus(pivot, [n_polyseme_min-2, n2_corroboration-1, strate_moyenne_des-3, strate_haute_des-4]).
seuils_attendus(sens_source, [sens_min_entree-2, convergence_meme_sens-2, k_disperse_min-2]).
seuils_attendus(sens_source_sans_f17, [sens_min_entree-2, convergence_entree-2]).
seuils_attendus(faux, []).
seuils_attendus(rang, []).
seuils_attendus(tout, []).
seuils_attendus(tout_sans_f17, []).

composants_attendus(faux, Ids) :- version_regle(O3a), id_variante_s(casse, C), id_variante_s(pivot, P), id_variante_s(sens_source, S), Ids = [O3a, C, P, S].
composants_attendus(tout, Ids) :- tout_composants(sens_source, Ids).
composants_attendus(tout_sans_f17, Ids) :- tout_composants(sens_source_sans_f17, Ids).
tout_composants(Sens, Ids) :-
    maplist(id_variante_s, [casse, pivot, Sens, faux, rang], Ids).

%!  seuils_s_valides(+Nom, +Termes, -Seuils)
%   Les termes d'un fichier de seuils : version(Id) (l'identifiant de la variante), seuil(Cle, Entier) (les clés de la variante, chacune une fois),
%   composant(Id) (faux, tout : les identifiants des composants, exactement ceux attendus), palier(P, N) (rang : autres 0, pivot_polyseme 1,
%   refute 2), sans_seuil_numerique (casse). Tout autre terme, un seuil absent, double ou mal formé, une version autre : erreur.
%   Seuils = ss(Id, [Cle-Valeur], [Composants], [Palier-N]).
seuils_s_valides(Nom, Termes, ss(Id, Seuils, Composants, Paliers)) :-
    id_variante_s(Nom, Id), must_be(list, Termes),
    (   findall(V, member(version(V), Termes), [V0]), V0 == Id -> true ; domain_error(version_des_seuils(Id), Termes) ),
    seuils_attendus(Nom, Attendus),
    findall(K-V, member(seuil(K, V), Termes), Seuils0),
    pairs_keys(Attendus, Ks), pairs_keys(Seuils0, Ks0),
    (   msort(Ks0, Ks1), msort(Ks, Ks2), Ks1 == Ks2 -> true ; domain_error(cles_de_seuil(Ks), Ks0) ),
    forall(member(K-Min, Attendus),
           (   memberchk(K-V, Seuils0), must_be(integer, V),
               (   V >= Min -> true ; domain_error(seuil_minimal(K, Min), V) ) )),
    findall(K-V, ( member(K, Ks), memberchk(K-V, Seuils0) ), Seuils),
    coherence_seuils(Nom, Seuils),
    findall(C, member(composant(C), Termes), Composants0), msort(Composants0, Composants),
    (   composants_attendus(Nom, Ids0) -> msort(Ids0, Ids1), ( Composants == Ids1 -> true ; domain_error(composants(Ids1), Composants) )
    ;   Composants == [] -> true
    ;   domain_error(composants_interdits, Composants)
    ),
    findall(P-N, member(palier(P, N), Termes), Paliers0), msort(Paliers0, Paliers1),
    (   Nom == rang
    ->  msort([autres-0, pivot_polyseme-1, refute-2], Att), ( Paliers1 == Att -> Paliers = Paliers1 ; domain_error(paliers(Att), Paliers1) )
    ;   Paliers1 == [] -> Paliers = []
    ;   domain_error(paliers_interdits, Paliers1)
    ),
    forall(member(T, Termes),
           (   T = version(_) ; T = seuil(_, _) ; T = composant(_) ; T = palier(_, _) ; T == sans_seuil_numerique
           ;   domain_error(terme_de_seuils, T) )),
    (   Nom == casse -> ( memberchk(sans_seuil_numerique, Termes) -> true ; domain_error(sans_seuil_numerique_attendu, Termes) )
    ;   \+ memberchk(sans_seuil_numerique, Termes)
    ->  true
    ;   domain_error(sans_seuil_numerique_interdit, Nom)
    ).

coherence_seuils(pivot, Seuils) :- !,
    memberchk(n_polyseme_min-NMin, Seuils), memberchk(strate_moyenne_des-M, Seuils), memberchk(strate_haute_des-H, Seuils),
    (   NMin < M, M < H -> true ; domain_error(n_polyseme_min_lt_strate_moyenne_lt_strate_haute, NMin-M-H) ).
coherence_seuils(_, _).

% --- le contexte ---------------------------------------------------------------------------------------------------------------
%!  preparer_contexte_s(+Ctx, +Entrees, +Appuis, +Seuils, -CtxS)
%   Ctx : alignement_sens:preparer_contexte/7 ; Entrees : [entree(Id, Iri, Etiquette, Cat, DbCat, Sens)] (Sens : les sens DBnary de l'entrée) ;
%   Appuis : [appui(E, T, Synset)] (appuis_k0/6) ; Seuils : [Nom-ss(...)], une paire par variante (seuils_s_valides/3).
%   CtxS = ctxs(Ctx, NbSensParEntree, TraductionsParEntreeEtSynset, SeuilsParNom).
preparer_contexte_s(Ctx, Entrees, Appuis, SeuilsL, ctxs(Ctx, SensA, ReachA, SeuilsA)) :-
    must_be(list, Entrees), must_be(list, Appuis), must_be(list, SeuilsL),
    Ctx = ctx(_, _, Ts, _, _, _),
    findall(E-N, ( member(entree(E, _, _, _, _, Sens), Entrees), must_be(list, Sens), sort(Sens, Su), length(Su, N) ), SP0),
    sort(SP0, SP1),
    (   pairs_keys(SP1, SKs), sort(SKs, SKu), length(SKs, L1), length(SKu, L1) -> true ; domain_error(entrees_distinctes, Entrees) ),
    list_to_assoc(SP1, SensA),
    findall((E-S)-r(T, N, LT), ( member(appui(E, T, S), Appuis), get_assoc(T, Ts, ti(_, _, N, LT)) ), RP0),
    keysort(RP0, RP1), group_pairs_by_key(RP1, RP2),
    findall(K-Rs, ( member(K-Rs0, RP2), sort(Rs0, Rs) ), RP3),
    list_to_assoc(RP3, ReachA),
    noms_variantes_s(Noms), msort(Noms, NomsT),
    pairs_keys(SeuilsL, NomsL0), msort(NomsL0, NomsL),
    (   NomsL == NomsT -> true ; domain_error(seuils_de_toutes_les_variantes(NomsT), NomsL) ),
    forall(member(Nom-ss(Id, _, _, _), SeuilsL), ( id_variante_s(Nom, Id) -> true ; domain_error(seuils_de_la_variante(Nom), Id) )),
    list_to_assoc(SeuilsL, SeuilsA).

sg(ctxs(_, _, _, SA), Nom, Cle, V) :-
    (   get_assoc(Nom, SA, ss(_, Ps, _, _)), memberchk(Cle-V, Ps) -> true ; existence_error(seuil(Nom), Cle) ).

% --- les données d'un appui ----------------------------------------------------------------------------------------------------------
%  a(Ctx, E, T, Syn, W, Exact, N2, S7, Reach, NSens) : W la forme normalisée, Exact = Σ(w) ; N2 = |Λ(σ) ∩ formes de l'entrée| ; S7 : lien WOLF ;
%  Reach : [r(T', Forme, LT')] les traductions de l'entrée qui atteignent σ (au moins T) ; NSens : le nombre de sens DBnary de l'entrée.
donnees_appui(CtxS, appui(E, T, Syn), a(Ctx, E, T, Syn, W, Exact, N2, S7, Reach, NSens)) :-
    CtxS = ctxs(Ctx, SensA, ReachA, _),
    Ctx = ctx(Wn, Es, Ts, Wolf, _, _),
    (   get_assoc(E, Es, EI) -> true ; existence_error(entree, E) ),
    (   get_assoc(T, Ts, TI) -> true ; existence_error(traduction, T) ),
    EI = ei(Iri, _, Cle, _, Formes, _, _), TI = ti(IriT, F, W, LT),
    (   Iri == IriT -> true ; domain_error(traduction_de_l_entree(E), T) ),
    categorie_s(Syn, CatS),
    synsets_exacts(Wn, CatS, W, Exact), synsets_replies(Wn, CatS, W, Replie),
    (   ord_memberchk(Syn, Replie) -> true ; domain_error(synset_candidat_de_la_forme(F), Syn) ),
    lemmes_du_synset(Wn, Syn, Ls), pairs_keys(Ls, Ns), ord_intersection(Ns, Formes, Conv), length(Conv, N2),
    (   get_assoc(Cle-Syn, Wolf, _) -> S7 = vrai ; S7 = faux ),
    (   get_assoc(E-Syn, ReachA, R0) -> true ; R0 = [] ),
    ord_union(R0, [r(T, W, LT)], Reach),
    (   get_assoc(E, SensA, NSens) -> true ; existence_error(entree, E) ).

categorie_s(S, Cat) :-
    must_be(atom, S),
    (   sub_atom(S, _, 2, 0, Suf), atom_concat('-', Cat, Suf), memberchk(Cat, [n, v, a, r]) -> true
    ;   domain_error(identifiant_de_synset, S)
    ).

trad_cite(Ctx, T, p(dbnary_fr, VD, T, traduction)) :- Ctx = ctx(_, _, _, _, v(VD, _, _), _).
id_wordnet(Syn, B, Id) :- format(atom(Id), '~w/~w', [Syn, B]).
% le lemme du synset égal à la forme normalisée (à défaut, le premier)
lemme_cite(Ctx, Syn, W, p(wordnet30, VW, Id, lemme_wordnet)) :-
    Ctx = ctx(Wn, _, _, _, v(_, VW, _), _),
    lemmes_du_synset(Wn, Syn, Ls),
    (   memberchk(W-B, Ls) -> true ; Ls = [_-B|_] ),
    id_wordnet(Syn, B, Id).
% les lemmes du synset qui ont la clé de la forme (le pliage seul les a atteints)
lemmes_replies_cites(Ctx, Syn, W, Cites) :-
    Ctx = ctx(Wn, _, _, _, v(_, VW, _), _),
    cle_recherche(W, K), lemmes_du_synset(Wn, Syn, Ls),
    findall(p(wordnet30, VW, Id, lemme_wordnet), ( member(N-B, Ls), cle_recherche(N, K), id_wordnet(Syn, B, Id) ), Cites).

% --- casse ------------------------------------------------------------------------------------------------------------------------
%  cs(Classe, Raison, Type, Strate, Certificat)
casse_s(A, Cs) :-
    A = a(Ctx, _, T, Syn, W, Exact, _, _, _, _),
    trad_cite(Ctx, T, Trad),
    (   ord_memberchk(Syn, Exact)
    ->  Cs = cs(incertain, casse_exacte, aucun, exacte, [Trad, o3s(casse_exacte)])
    ;   Exact = [Premier|_]
    ->  lemme_cite(Ctx, Premier, W, CiteExact), lemmes_replies_cites(Ctx, Syn, W, Cites),
        append([[Trad, CiteExact], Cites, [o3s(r_casse)]], Cert),
        Cs = cs(refute, casse, casse_repliee, repliee_exacte_existe, Cert)
    ;   lemmes_replies_cites(Ctx, Syn, W, Cites),
        append([[Trad], Cites, [o3s(casse_seule)]], Cert),
        Cs = cs(incertain, casse_seule, casse_repliee, repliee_seule, Cert)
    ).

% --- pivot ------------------------------------------------------------------------------------------------------------------------
%!  strate_pivot(+CtxS, +N, -Strate)   '1' (monosémique), '2', '3-4', '>=5'
strate_pivot(CtxS, N, Strate) :-
    sg(CtxS, pivot, n_polyseme_min, NMin), sg(CtxS, pivot, strate_moyenne_des, M), sg(CtxS, pivot, strate_haute_des, H),
    (   N < NMin -> Strate = '1'
    ;   N < M -> Strate = '2'
    ;   N < H -> Strate = '3-4'
    ;   Strate = '>=5'
    ).

pivot_s(CtxS, A, Cs) :-
    A = a(Ctx, _, T, Syn, W, Exact, N2, S7, _, _),
    trad_cite(Ctx, T, Trad),
    (   \+ ord_memberchk(Syn, Exact)
    ->  Cs = cs(incertain, pivot_hors_casse_exacte, aucun, hors_exact, [Trad, o3s(pivot_hors_casse_exacte)])
    ;   length(Exact, N), strate_pivot(CtxS, N, Strate),
        sg(CtxS, pivot, n2_corroboration, SeuilN2), sg(CtxS, pivot, n_polyseme_min, NMin),
        (   N2 >= SeuilN2 -> TV = vrai ; TV = faux ),
        lemme_cite(Ctx, Syn, W, Lem),
        (   corroboration(TV, S7, Raison)
        ->  Cs = cs(corrobore, Raison, aucun, Strate, [Trad, Lem, o3s(r_pivot_corrobore(Raison))])
        ;   N >= NMin
        ->  Cs = cs(incertain, pivot_polyseme(N), pivot_polyseme(N), Strate, [Trad, Lem, o3s(r_pivot_polyseme(N))])
        ;   Cs = cs(incertain, pivot_monoseme, aucun, Strate, [Trad, Lem, o3s(pivot_monoseme)])
        )
    ).

corroboration(vrai, vrai, pivot_convergence_wolf) :- !.
corroboration(vrai, faux, pivot_convergence) :- !.
corroboration(faux, vrai, pivot_wolf).

% --- sens_source (avec F-17) -------------------------------------------------------------------------------------------------------
sens_source_s(CtxS, A, Cs) :-
    A = a(Ctx, _, T, _, _, _, _, _, Reach, NSens),
    trad_cite(Ctx, T, Trad),
    sg(CtxS, sens_source, sens_min_entree, SensMin), sg(CtxS, sens_source, convergence_meme_sens, Conv),
    sg(CtxS, sens_source, k_disperse_min, KMin),
    findall(S, ( member(r(_, _, LT), Reach), member(S, LT) ), Ss0), sort(Ss0, Ss),
    findall(F, member(r(_, F, _), Reach), Fs0), sort(Fs0, Fs), length(Fs, NF),
    (   NSens < SensMin
    ->  Cs = cs(incertain, entree_a_un_sens, aucun, entree_monosens, [Trad, o3s(entree_a_un_sens)])
    ;   member(S, Ss), formes_du_sens(Reach, S, FS), length(FS, NFS), NFS >= Conv
    ->  Ctx = ctx(_, _, _, _, v(VD, _, _), _),        % avant le findall : sinon VD y serait libre, et le certificat non clos
        findall(p(dbnary_fr, VD, T2, traduction), ( member(r(T2, F2, LT2), Reach), memberchk(S, LT2), memberchk(F2, FS) ), Cites0),
        sort(0, @>=, Cites0, Cites),        % identifiants de traduction décroissants : l'ordre des certificats déjà produits
        append([[p(dbnary_fr, VD, S, sens_lie)], Cites, [o3s(r_sens_source_convergent)]], Cert),
        Cs = cs(corrobore, sens_source_convergent, aucun, convergent, Cert)
    ;   member(r(_, _, []), Reach)
    ->  Cs = cs(incertain, sens_source_inconnu, aucun, sans_lien, [Trad, o3s(sens_source_inconnu)])
    ;   length(Ss, K), K >= KMin, NF >= 2
    ->  strate_k(K, Strate),
        Cs = cs(incertain, sens_source_disperse(K), sens_source_disperse(K), Strate, [Trad, o3s(r_sens_source_disperse(K))])
    ;   Cs = cs(incertain, sens_source_unique, aucun, 'k=1', [Trad, o3s(sens_source_unique)])
    ).
strate_k(K, Strate) :- ( K =:= 2 -> Strate = 'k=2' ; Strate = 'k>=3' ).

% les formes distinctes (triées) des traductions de Reach liées au sens S
formes_du_sens(Reach, S, Fs) :-
    findall(F, ( member(r(_, F, LT), Reach), memberchk(S, LT) ), Fs0), sort(Fs0, Fs).

% --- sens_source_sans_f17 -----------------------------------------------------------------------------------------------------------
sens_source_sans_f17_s(CtxS, A, Cs) :-
    A = a(Ctx, _, T, _, _, _, _, _, Reach, NSens),
    trad_cite(Ctx, T, Trad),
    sg(CtxS, sens_source_sans_f17, sens_min_entree, SensMin), sg(CtxS, sens_source_sans_f17, convergence_entree, Conv),
    findall(F, member(r(_, F, _), Reach), Fs0), sort(Fs0, Fs), length(Fs, NF),
    (   NSens < SensMin
    ->  Cs = cs(incertain, entree_a_un_sens, aucun, entree_monosens, [Trad, o3s(entree_a_un_sens)])
    ;   NF >= Conv
    ->  Ctx = ctx(_, _, _, _, v(VD, _, _), _),
        findall(p(dbnary_fr, VD, T2, traduction), ( member(F, Fs), once(member(r(T2, F, _), Reach)) ), Cites),
        append([Cites, [o3s(r_convergence_entree)]], Cert),
        Cs = cs(corrobore, convergence_entree, aucun, convergent_entree, Cert)
    ;   Cs = cs(incertain, sens_source_non_lu, aucun, non_converge, [Trad, o3s(sens_source_non_lu)])
    ).

% --- faux -------------------------------------------------------------------------------------------------------------------------
faux_s(ClA, Ca, Cs) :-
    (   ClA = cl(refute, R, Cert, _) -> true
    ;   Ca = cs(refute, R, _, _, Cert) -> true
    ),
    !,
    Cs = cs(refute, R, refute_certifie(R), R, Cert).
faux_s(_, _, cs(incertain, sans_certificat, aucun, '-', [o3s(sans_certificat)])).

% --- tout ------------------------------------------------------------------------------------------------------------------------
tout_s(Ca, Pi, Se, Fa, Cs) :-
    (   Fa = cs(refute, _, _, _, _)
    ->  Cs = Fa
    ;   avertissement([Ca, Pi, Se], cs(incertain, R, Ty, St, Ce))
    ->  Cs = cs(incertain, R, Ty, St, [o3s(r_tout_avertissement)|Ce])
    ;   findall(R-St-Ce, member(cs(corrobore, R, _, St, Ce), [Pi, Se]), Cor), Cor \== []
    ->  findall(R, member(R-_-_, Cor), Rs), atomic_list_concat(Rs, '+', Raison),
        Cor = [_-St1-_|_],
        findall(C, ( member(_-_-Ce, Cor), member(C, Ce) ), Cert0),
        Cs = cs(corrobore, Raison, aucun, St1, [o3s(r_tout_corrobore)|Cert0])
    ;   Cs = cs(incertain, aucun_signal_structurel, aucun, '-', [o3s(aucun_signal_structurel)])
    ).

% le premier avertissement structurel, par priorité casse_repliee > pivot_polyseme > sens_source_disperse
avertissement(Cs, Av) :-
    member(P, [casse_repliee, pivot_polyseme, sens_source_disperse]),
    member(Av, Cs), Av = cs(incertain, _, Ty, _, _), nom_type(Ty, P),
    !.
nom_type(casse_repliee, casse_repliee).
nom_type(pivot_polyseme(_), pivot_polyseme).
nom_type(sens_source_disperse(_), sens_source_disperse).

%!  classes_appui_s(+CtxS, +Appui, +ClA, -Classes)
%   Appui = appui(E, T, Synset) ; ClA : la classe O3-A de l'appui (alignement_sens:classe_appui(a, ...) : cl(Classe, Raison, Certificat, Signaux)).
%   Classes : [Nom-cs(Classe, Raison, Type, Strate, Certificat)] pour les variantes de noms_appui_s/1, dans cet ordre.
classes_appui_s(CtxS, Appui, ClA, Classes) :-
    donnees_appui(CtxS, Appui, A),
    casse_s(A, Ca), pivot_s(CtxS, A, Pi), sens_source_s(CtxS, A, Se), sens_source_sans_f17_s(CtxS, A, Ss),
    faux_s(ClA, Ca, Fa),
    tout_s(Ca, Pi, Se, Fa, To), tout_s(Ca, Pi, Ss, Fa, ToS),
    Classes = [casse-Ca, pivot-Pi, sens_source-Se, sens_source_sans_f17-Ss, faux-Fa, tout-To, tout_sans_f17-ToS].

% --- les couples -----------------------------------------------------------------------------------------------------------------------
%!  classe_de_couple_s(+ClassesDesAppuis, +Wolf, -Classe)   § 3.6 ; Wolf : vrai ou faux (le couple a un lien WOLF)
classe_de_couple_s(Cs, Wolf, Classe) :-
    must_be(list, Cs), must_be(oneof([vrai, faux]), Wolf),
    (   memberchk(corrobore, Cs) -> Classe = couple_corrobore
    ;   Cs \== [], Wolf == faux, forall(member(C, Cs), C == refute) -> Classe = couple_non_soutenu
    ;   Classe = couple_incertain
    ).

%!  severite_type(+Type, -Cle)   la gravité d'un type : aucun < sens_source_disperse(K) < pivot_polyseme(N) < casse_repliee < refute_certifie(R)
severite_type(aucun, t(0, 0)) :- !.
severite_type(sens_source_disperse(K), t(1, K)) :- !.
severite_type(pivot_polyseme(N), t(2, N)) :- !.
severite_type(casse_repliee, t(3, 0)) :- !.
severite_type(refute_certifie(_), t(4, 0)) :- !.
severite_type(T, _) :- domain_error(type_d_erreur_structurelle, T).

rang_classe(corrobore, 0) :- !.
rang_classe(incertain, 1) :- !.
rang_classe(refute, 2) :- !.
rang_classe(C, _) :- domain_error(classe_d_appui, C).

retire_par(faux).
retire_par(tout).
retire_par(tout_sans_f17).

%!  classer_couples_s(+CtxS, +AppuisS, +Couples, -CouplesS)
%   AppuisS : [ap(Cle, Synset, E, T, Classes)] (Classes : classes_appui_s/4) ; Couples : [couple(Cle, Lemme, Synset, o1(Classe, Rang, Source, ...), _)]
%   (classer_k0/5 : le rang O1 est celui du lemme, 1..n). CouplesS : [couple_s(Cle, Synset, Vars, RangS, Palier)] dans l'ordre de Couples ;
%   Vars : [Nom-v(Retenu, Classe, Raison, Type, Strate)] pour noms_appui_s/1 ; RangS : le rang de la variante rang (1..n dans le lemme) ;
%   Palier : autres, pivot_polyseme ou refute.
classer_couples_s(CtxS, AppuisS, Couples, CouplesS) :-
    findall((Cle-S)-ap(E, T, Cs), member(ap(Cle, S, E, T, Cs), AppuisS), P0), keysort(P0, P1), group_pairs_by_key(P1, P2),
    list_to_assoc(P2, AA),
    noms_appui_s(Noms),
    findall(c(Cle, S, Rang1, Vars, Palier, PNum),
            ( member(couple(Cle, _, S, o1(_, Rang1, Src, _, _, _, _, _, _), _), Couples),
              must_be(integer, Rang1),
              (   get_assoc(Cle-S, AA, Aps) -> true ; Aps = [] ),
              wolf_de_source(Src, Aps, Cle-S, Wolf),
              findall(Nom-V, ( member(Nom, Noms), couple_variante(Nom, Aps, Wolf, V) ), Vars),
              palier_du_couple(CtxS, Vars, Palier, PNum) ),
            C1),
    findall(Cle-(PNum-Rang1-S), member(c(Cle, S, Rang1, _, _, PNum), C1), K0), keysort(K0, K1), group_pairs_by_key(K1, K2),
    findall((Cle-S)-R,
            ( member(Cle-Ks, K2), msort(Ks, Tries), nth1(R, Tries, _-_-S) ),
            R0),
    list_to_assoc(R0, RA),
    findall(couple_s(Cle, S, Vars, RangS, Palier),
            ( member(c(Cle, S, _, Vars, Palier, _), C1), get_assoc(Cle-S, RA, RangS) ),
            CouplesS).

% la source O1 d'un couple (D, DW : au moins un appui DBnary ; W : aucun) doit s'accorder aux appuis
wolf_de_source(Src, Aps, Id, Wolf) :-
    (   Src == 'W', Aps == [] -> Wolf = vrai
    ;   Src == 'DW', Aps \== [] -> Wolf = vrai
    ;   Src == 'D', Aps \== [] -> Wolf = faux
    ;   domain_error(source_du_couple_accordee_aux_appuis, Id-Src)
    ).

couple_variante(Nom, Aps, Wolf, v(Retenu, Classe, Raison, Type, Strate)) :-
    findall(k(CR, TK, E, T)-cs(C, R, Ty, St, Ce),
            ( member(ap(E, T, Cs), Aps), memberchk(Nom-cs(C, R, Ty, St, Ce), Cs), rang_classe(C, CR), severite_type(Ty, TK) ),
            Reps0),
    keysort(Reps0, Reps),
    findall(C, member(_-cs(C, _, _, _, _), Reps), Classes),
    classe_de_couple_s(Classes, Wolf, Classe),
    (   Reps = [_-cs(_, Raison, Type, Strate, _)|_] -> true
    ;   Raison = appui_dbnary_absent, Type = aucun, Strate = '-'
    ),
    (   retire_par(Nom), Classe == couple_non_soutenu -> Retenu = 0 ; Retenu = 1 ).

% le palier de la variante rang : refute (couple_non_soutenu de faux), pivot_polyseme (type de couple de pivot), autres
palier_du_couple(CtxS, Vars, Palier, PNum) :-
    memberchk(faux-v(_, ClF, _, _, _), Vars), memberchk(pivot-v(_, _, _, TyP, _), Vars),
    (   ClF == couple_non_soutenu -> Palier = refute
    ;   TyP = pivot_polyseme(_) -> Palier = pivot_polyseme
    ;   Palier = autres
    ),
    CtxS = ctxs(_, _, _, SA), get_assoc(rang, SA, ss(_, _, _, Paliers)), memberchk(Palier-PNum, Paliers).
