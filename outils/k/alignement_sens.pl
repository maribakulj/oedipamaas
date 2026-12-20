:- encoding(utf8).
/*  Le classement des alignements nominaux de K au niveau du sens (chantier B, prototype O3-A et O3-A+ ; les variantes O1, O2-r et
    O2-e, qui n'en sont que des vues). Source : /home/user/donnees/etudes/chantier_B_prototypes_1612/SPEC_PROTOTYPES.md (fait foi) et
    ETUDE_O3_copie.md, § 3.2 à 3.8 et § 5.A. Version de la règle : « o3a_0_1 ».

    OUTIL EXPÉRIMENTAL, HORS DU MOTEUR (arbitrage du 20/12) : placé sous outils/k/, il n'est chargé par aucun module de oedipamaas/ ni
    par la chaîne de la base ; il ne fait pas partie du moteur distribuable.

    CE MODULE NE CHANGE RIEN À K. Il ne construit aucun terme de K, ne lit aucun fichier et ne dépend d'aucun état global : il reçoit des
    faits (les lemmes de WordNet, les entrées et les traductions de DBnary, les liens de WOLF) et rend des classes. Les lectures
    (intermédiaires de K, WordNet, WOLF) et les écritures sont dans outils/k/classer_alignements.pl.

    VOCABULAIRE (SPEC_PROTOTYPES.md, T2). Classes d'appui : `corrobore`, `refute`, `incertain` (avec une raison). Classes de couple :
    `couple_corrobore`, `couple_non_soutenu`, `couple_incertain`. Le mot réservé à la propriétaire (O3.Q1) n'est écrit dans aucune sortie. Aucune absence de signal ne
    produit `refute` : un refus exige un certificat positif (casse, catégorie, sens source).

    CE QUI EST UN APPUI. Le triplet appui(Entree, Trad, Synset) que produit transformer:alignements_dbnary/4 : une entrée nominale française
    de DBnary, une de ses traductions anglaises, un synset nominal de WordNet dont l'un des lemmes a la clé de recherche (pliage de casse)
    de la forme anglaise. Un couple est (clé de recherche du lemme français, synset) : c'est le couple de vote de K (vote/6).

    LES RÈGLES (ETUDE_O3, § 3.3 à 3.6) :
      N1  normalisation : NFC, `_` lu comme une espace, blancs réduits à une espace (les mêmes que les clés de K, sans pliage de casse) ;
          pas de retrait d'articles ni de « to » (SPEC_PROTOTYPES.md : « tant que leur fréquence n'est pas mesurée »). Les parenthèses
          explicatives des formes DBnary ne sont pas retirées non plus (voir le rapport : aucun appui de K ne porte de parenthèse
          dans sa forme ; le retrait ne pourrait donc que retirer des appuis, jamais en créer).
      N2  catégorie : une traduction sans lemme WordNet n'a pas d'appui (rien à classer) ; elle est comptée par l'outil (lacune_cible).
      N3  R-F1 : Σ(w,c) (lemmes égaux à w en casse exacte) non vide, et σ n'y est pas : refute(casse).
      N4  Σ(w,c) vide, σ atteint par le seul pliage : incertain(casse_seule).
      R-F2 la catégorie déclarée de l'entrée (n, v, a, r) diffère de celle du synset : refute(categorie).
      R-F3 (A+ seulement) : la traduction a un lien de sens, σ converge (n2 >= 2) pour un autre sens de l'entrée et pas pour le sens lié :
          refute(sens_source_autre).  LECTURE : la condition « S5 = 0 pour tout sens de L(t) » suppose S5 (recouvrement de définitions),
          que ce prototype ne calcule pas (pas de définitions lues). On la remplace par « n2(σ, s) < 2 pour tout s de L(t) », la
          condition analogue pour S2 ; elle est plus étroite que la condition sans S5 (on réfute moins) : lecture conservatrice.
      S1  monosémie exacte : Σ(w,c) = {σ}.
      S2  convergence : n2 = |Λ(σ) ∩ W| >= 2, en formes distinctes normalisées, comparées en casse exacte. W = les formes anglaises de
          l'ENTRÉE (O3-A, SPEC T4) ; pour O3-A+, W(e, s) des traductions liées au sens s quand la traduction a un lien de sens (le
          maximum sur les sens liés), sinon W de l'entrée.
      S7  lien WOLF : (clé du lemme français, σ) est un lien WOLF de K.
      corrobore = aucun refute, S2 et (S7 ou S1) ; incertain sinon, avec la raison : casse_seule, sans_signal, ambigu (un autre candidat
          de la même traduction a autant de familles), sens_source_inconnu (S2 seul, traduction sans lien de sens), deux_signaux_non_independants (S1 et S7
          sans S2 : M n'est pas comptée indépendante de W tant que l'indépendance n'est pas mesurée), signal_unique (le reste : une seule famille).
      Les raisons `conflit` et `lacune_cible` du § 3.5 ne sont jamais émises à ce niveau (voir le rapport).
      Les rôles des prémisses d'un certificat p(Ressource, Version, IdOrigine, Role) : traduction, lemme_wordnet, lien_wolf, sens_lie (L(t)),
      sens_convergent (le sens de R-F3), categorie_de_l_entree(C), categorie_du_synset(C). L'identité d'un lemme de WordNet est celle d'une
      entrée de K : `wn30:OFFSET-n/lemme` ; celle d'un lien WOLF : `OFFSET-n/forme` ; celle d'une traduction ou d'un sens : l'IRI de DBnary.

    AGRÉGATION (§ 3.6). couple_corrobore : un appui corrobore (le second membre du § 3.6, « lien WOLF avec une famille indépendante », se
    ramène à lui : en O3-A les familles sont T, M, W, et W + T est déjà un appui corrobore ; W + M seul ne l'est pas, comme au niveau de
    l'appui). couple_non_soutenu : au moins un appui DBnary, tous refute, aucun lien WOLF. couple_incertain : le reste.
    POLITIQUES (§ 3.7) : R1 garde tout ; R2 retire couple_non_soutenu ; R3 ne garde que couple_corrobore.

    Aucun flottant, aucune dépendance à l'ordre de hachage : listes triées, ordre standard des termes, départage par identifiant de synset.  */
:- module(alignement_sens, [ version_regle/1, variantes/1,
                             normaliser_forme/2, indexer_wordnet/2, synsets_exacts/4, synsets_replies/4, lemmes_du_synset/3,
                             categorie_declaree/3,
                             preparer_contexte/7, seuils_valides/2, appuis_k0/6, classe_appui/4,
                             classer_k0/5,
                             certificat_texte/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(unicode)).
:- use_module('../../oedipamaas/k/cles').      % module du moteur, lu seulement (outil expérimental hors moteur)

version_regle(o3a_0_1).

% les variantes, dans l'ordre des colonnes
variantes(['K0', 'O2-r', 'O2-e', 'O3-A-R1', 'O3-A-R2', 'O3-A-R3', 'O3-A+-R1', 'O3-A+-R2', 'O3-A+-R3']).

% --- N1 : la normalisation ------------------------------------------------------------------------------------------------
%!  normaliser_forme(+Forme, -Norm)  NFC, `_` lu comme une espace, toute suite de blancs réduite à une espace ; aucun pliage de casse.
normaliser_forme(F, N) :-
    must_be(atom, F),
    unicode_nfc(F, F1),
    atom_codes(F1, Cs0),
    maplist([C0, C]>>( C0 =:= 0'_ -> C = 0'\s ; C = C0 ), Cs0, Cs1),
    blancs_reduits(Cs1, Cs2),
    atom_codes(F2, Cs2),
    unicode_nfc(F2, N).

blancs_reduits([], []).
blancs_reduits([C|T], [0'\s|R]) :- blanc(C), !, sauter_blancs(T, T1), blancs_reduits(T1, R).
blancs_reduits([C|T], [C|R]) :- blancs_reduits(T, R).
sauter_blancs([C|T], R) :- blanc(C), !, sauter_blancs(T, R).
sauter_blancs(T, T).

% --- l'index de WordNet --------------------------------------------------------------------------------------------------
%  wn(Exact, Replie, Lemmes) : Exact : Cat-FormeNormalisee -> synsets ; Replie : Cat-Cle -> synsets ; Lemmes : synset -> [Norm-Brut, ...]
%  Les synsets sont des atomes `wn30:OFFSET-C` (C : n, v, a ou r), comme les concepts de K.
%!  indexer_wordnet(+Lemmes, -Wn)   Lemmes : [lemme(Synset, LemmeBrut)] (casse d'origine, traits de soulignement)
indexer_wordnet(Lemmes, wn(Exact, Replie, Lemmes1)) :-
    must_be(list, Lemmes),
    findall(Cat-N-(S-B)-K,
            ( member(lemme(S, B), Lemmes), categorie_du_synset(S, Cat), normaliser_forme(B, N), cle_recherche(N, K) ),
            T),
    findall((Cat-N)-S, member(Cat-N-(S-_)-_, T), PE), grouper(PE, Exact),
    findall((Cat-K)-S, member(Cat-_-(S-_)-K, T), PR), grouper(PR, Replie),
    findall(S-(N-B), member(_-N-(S-B)-_, T), PL), keysort(PL, PL1), group_pairs_by_key(PL1, PL2),
    findall(S-Ls, ( member(S-Ls0, PL2), sort(1, @<, Ls0, Ls) ), PL3),     % un lemme brut par forme normalisée (le premier du fichier)
    list_to_assoc(PL3, Lemmes1).

grouper(Paires, Assoc) :-
    keysort(Paires, P1), group_pairs_by_key(P1, P2),
    findall(K-Ss, ( member(K-Ss0, P2), sort(Ss0, Ss) ), P3),
    list_to_assoc(P3, Assoc).

%!  categorie_du_synset(+Synset, -Cat)  la dernière lettre de `wn30:OFFSET-C`
categorie_du_synset(S, Cat) :-
    must_be(atom, S),
    (   sub_atom(S, _, 2, 0, Suf), atom_concat('-', Cat, Suf), memberchk(Cat, [n, v, a, r]) -> true
    ;   domain_error(identifiant_de_synset, S)
    ).

%!  synsets_exacts(+Wn, +Cat, +Forme, -Sigma)   Σ(w, c) : les synsets de la catégorie qui ont un lemme égal à la forme normalisée
synsets_exacts(wn(Exact, _, _), Cat, Forme, Sigma) :-
    normaliser_forme(Forme, N),
    (   get_assoc(Cat-N, Exact, Sigma0) -> Sigma = Sigma0 ; Sigma = [] ).
%!  synsets_replies(+Wn, +Cat, +Forme, -Tous)   Σ ∪ Σ~ : les synsets atteints par la clé de recherche de la forme normalisée
synsets_replies(wn(_, Replie, _), Cat, Forme, Tous) :-
    normaliser_forme(Forme, N), cle_recherche(N, K),
    (   get_assoc(Cat-K, Replie, Tous0) -> Tous = Tous0 ; Tous = [] ).
%!  lemmes_du_synset(+Wn, +Synset, -Lemmes)  Lemmes : [FormeNormalisee-LemmeBrut], triés
lemmes_du_synset(wn(_, _, L), S, Ls) :- ( get_assoc(S, L, Ls0) -> Ls = Ls0 ; Ls = [] ).

lemmes_normalises(Wn, S, Ns) :- lemmes_du_synset(Wn, S, Ls), pairs_keys(Ls, Ns).

% la catégorie déclarée d'une entrée DBnary : la partie du discours lexinfo, à défaut la catégorie propre de DBnary ; `inconnue` si aucune
categorie_declaree(Cat, DbCat, C) :-
    (   cat_lexinfo(Cat, C0) -> C = C0
    ;   cat_dbnary(DbCat, C0) -> C = C0
    ;   C = inconnue
    ).
cat_lexinfo(noun, n).
cat_lexinfo(properNoun, n).
cat_lexinfo(verb, v).
cat_lexinfo(adjective, a).
cat_lexinfo(adverb, r).
cat_dbnary('-nom-', n).
cat_dbnary('-nom-pr-', n).
cat_dbnary('-verb-', v).
cat_dbnary('-adj-', a).
cat_dbnary('-adv-', r).

%!  seuils_valides(+Termes, -Seuils)
%   Les termes du fichier de seuils (outils/k/seuils_o3a_0_1.pl) : version(o3a_0_1) et seuil(n2_convergence, N), N entier >= 1, sans autre terme.
%   Seuils = seuils(N). Une version autre que celle de la règle, un seuil absent, double ou mal formé est une erreur.
seuils_valides(Termes, seuils(N)) :-
    must_be(list, Termes), version_regle(V),
    (   memberchk(version(V0), Termes), V0 == V -> true ; domain_error(version_des_seuils(V), Termes) ),
    findall(X, member(seuil(n2_convergence, X), Termes), Xs),
    (   Xs = [N] -> true ; domain_error(un_seul_seuil_n2_convergence, Termes) ),
    must_be(positive_integer, N),
    forall(member(T, Termes), ( T = version(_) ; T = seuil(n2_convergence, _) ; domain_error(terme_de_seuils, T) )).

% --- le contexte -----------------------------------------------------------------------------------------------------------
%  ctx(Wn, Entrees, Trads, Wolf, Versions, Seuils)   Seuils = seuils(N2Min) : le seuil de convergence de S2 (fichier de seuils, jamais dans le code)
%    Entrees : E -> ei(Iri, Etiquette, Cle, CatDeclaree, FormesDeLEntree, FormesParSens, Trads)
%    Trads   : T -> ti(Iri, FormeBrute, FormeNormalisee, Sens)   (Sens : L(t), trié)
%    Wolf    : Cle-Synset -> [IdEntreeWolf]    (l'identité d'une entrée WOLF de K : `OFFSET-n/forme`)
%    Versions = v(VersionDbnary, VersionWordnet, VersionWolf)
%!  preparer_contexte(+Wn, +Entrees, +Trads, +Wolf, +Versions, +Seuils, -Ctx)
%   Entrees : [entree(Id, Iri, Etiquette, Cat, DbCat, Sens)] ; Trads : [trad(Id, Iri, Forme, Sens)] (Iri : l'entrée traduite) ;
%   Wolf : [wolf(Synset, Forme)] (les lignes WOLF retenues).
preparer_contexte(Wn, Entrees, Trads, Wolf, Versions, Seuils, ctx(Wn, EA, TA, WA, Versions, Seuils)) :-
    must_be(compound, Seuils), Seuils = seuils(N0), must_be(positive_integer, N0),
    must_be(list, Entrees), must_be(list, Trads), must_be(list, Wolf),
    findall(T-ti(Iri, F, N, LT),
            ( member(trad(T, Iri, F, S0), Trads), normaliser_forme(F, N), sort(S0, LT) ),
            TP),
    ( pairs_keys(TP, TKs), sort(TKs, TKu), length(TKs, L1), length(TKu, L1) -> true ; domain_error(traductions_distinctes, Trads) ),
    list_to_assoc(TP, TA),
    findall(Iri-t(T, N, LT), member(T-ti(Iri, _, N, LT), TP), IP0), keysort(IP0, IP1), group_pairs_by_key(IP1, IP2),
    findall(I-L, ( member(I-L0, IP2), sort(L0, L) ), IP3), list_to_assoc(IP3, ParIri),
    findall(E-ei(Iri, Etiq, Cle, CatD, Formes, ParSens, Ts),
            ( member(entree(E, Iri, Etiq, Cat, DbCat, _), Entrees),
              categorie_declaree(Cat, DbCat, CatD),
              cle_recherche(Etiq, Cle),
              (   get_assoc(Iri, ParIri, Ts) -> true ; Ts = [] ),
              findall(N, member(t(_, N, _), Ts), Ns), sort(Ns, Formes),
              findall(S-N, ( member(t(_, N, LT), Ts), member(S, LT) ), SP0), keysort(SP0, SP1), group_pairs_by_key(SP1, SP2),
              findall(S-Fs, ( member(S-Fs0, SP2), sort(Fs0, Fs) ), SP3), list_to_assoc(SP3, ParSens) ),
            EP),
    ( pairs_keys(EP, EKs), sort(EKs, EKu), length(EKs, L2), length(EKu, L2) -> true ; domain_error(entrees_distinctes, Entrees) ),
    list_to_assoc(EP, EA),
    findall((Cle-S)-Id,
            ( member(wolf(S, Forme), Wolf), cle_recherche(Forme, Cle), id_wolf(S, Forme, Id) ),
            WP0), keysort(WP0, WP1), group_pairs_by_key(WP1, WP2),
    findall(K-Ids, ( member(K-Ids0, WP2), sort(Ids0, Ids) ), WP3),
    list_to_assoc(WP3, WA).

% l'identité d'une entrée de WOLF dans K : « 04194289-n/navire »
id_wolf(S, Forme, Id) :- atom_concat('wn30:', Off, S), format(atom(Id), '~w/~w', [Off, Forme]).

% --- les appuis de K0 (la règle `pivot_traduction_anglaise_0_1`) ----------------------------------------------------------------
%!  appuis_k0(+Wn, +Entrees, +Trads, +SynsetsK, -Appuis, -SansCandidat)
%   Les appuis que produit transformer:alignements_dbnary/4 : pour chaque entrée dont la catégorie lexinfo est `noun`, chaque traduction de
%   son IRI, chaque synset NOMINAL de la clé de recherche de la forme (brute : K ne lit pas `_` dans les formes DBnary), restreint aux
%   synsets de K (SynsetsK : liste triée, les concepts nominaux que K a lus). SansCandidat : le nombre de traductions d'entrées nominales
%   sans aucun synset nominal de WordNet pour leur clé (N2, `lacune_cible` : jamais un refus). Appuis : [appui(E, T, Synset)] triés.
appuis_k0(Wn, Entrees, Trads, SynsetsK, Appuis, SansCandidat) :-
    must_be(list, SynsetsK),
    Wn = wn(_, Replie, _),
    findall(S-t, member(S, SynsetsK), SK), list_to_assoc(SK, SKA),
    findall(Iri-E, member(entree(E, Iri, _, noun, _, _), Entrees), NP0), keysort(NP0, NP1), group_pairs_by_key(NP1, NP2),
    list_to_assoc(NP2, Nominales),
    findall(appui(E, T, S),
            ( member(trad(T, Iri, F, _), Trads), get_assoc(Iri, Nominales, Es),
              cle_recherche(F, K), get_assoc(n-K, Replie, Ss),
              member(S, Ss), get_assoc(S, SKA, _), member(E, Es) ),
            As0),
    sort(As0, Appuis),
    findall(T, ( member(trad(T, Iri, F, _), Trads), get_assoc(Iri, Nominales, _),
                 cle_recherche(F, K), \+ get_assoc(n-K, Replie, _) ),
            Ts0),
    sort(Ts0, Ts), length(Ts, SansCandidat).

% --- la classe d'un appui ----------------------------------------------------------------------------------------------------
%!  classe_appui(+Variante, +Ctx, +Appui, -Classe)
%   Variante : a (O3-A) ou aplus (O3-A+). Classe = cl(Classe, Raison, Certificat, Signaux) ; Certificat : [p(Ressource, Version, IdOrigine,
%   Role)] (§ 3.8, `classe_alignement/6`) suivi de la règle ; Signaux = sig(S1, N2, Niveau, S7) (S1, S7 : vrai/faux ; N2 : entier).
classe_appui(Var, Ctx, appui(E, T, Syn), Classe) :-
    must_be(oneof([a, aplus]), Var),
    Ctx = ctx(Wn, Es, Ts, _, _, _),
    (   get_assoc(E, Es, EI) -> true ; existence_error(entree, E) ),
    (   get_assoc(T, Ts, TI) -> true ; existence_error(traduction, T) ),
    EI = ei(Iri, _, _, _, _, _, _), TI = ti(IriT, _, _, _),
    (   Iri == IriT -> true ; domain_error(traduction_de_l_entree(E), T) ),
    categorie_du_synset(Syn, CatS),
    decider(Var, Ctx, Wn, E, EI, T, TI, Syn, CatS, Classe).

decider(_, Ctx, _, E, ei(_, _, _, CatE, _, _, _), T, _, Syn, CatS, cl(refute, categorie, Cert, sig(faux, 0, entree, faux))) :-
    CatE \== inconnue, CatE \== CatS, !,
    Ctx = ctx(_, _, _, _, v(VD, VW, _), _),
    Cert = [p(dbnary_fr, VD, T, traduction), p(dbnary_fr, VD, E, categorie_de_l_entree(CatE)),
            p(wordnet30, VW, Syn, categorie_du_synset(CatS)), o3(r_f2_categorie)].
decider(Var, Ctx, Wn, E, EI, T, TI, Syn, CatS, Classe) :-
    Ctx = ctx(_, _, _, _, v(VD, VW, _), seuils(Seuil)),
    TI = ti(_, F, W, LT),
    synsets_exacts(Wn, CatS, W, Exact),
    synsets_replies(Wn, CatS, W, Replie),
    (   ord_memberchk(Syn, Replie) -> true
    ;   domain_error(synset_candidat_de_la_forme(F), Syn)
    ),
    Trad = p(dbnary_fr, VD, T, traduction),
    (   Exact \== [], \+ ord_memberchk(Syn, Exact)
    ->  % R-F1 : la forme a des synsets en casse exacte, et le synset n'est atteint que par le pliage
        Exact = [Premier|_],
        lemme_cite(Wn, VW, Premier, W, exact, CiteExact),
        lemmes_replies_cites(Wn, VW, Syn, W, CitesReplie),
        append([[Trad, CiteExact], CitesReplie, [o3(r_f1_casse)]], Cert),
        Classe = cl(refute, casse, Cert, sig(faux, 0, entree, faux))
    ;   Exact == []
    ->  % N4 : aucun synset en casse exacte, le pliage seul atteint le synset
        lemmes_replies_cites(Wn, VW, Syn, W, CitesReplie),
        append([[Trad], CitesReplie, [o3(n4_casse_seule)]], Cert),
        Classe = cl(incertain, casse_seule, Cert, sig(faux, 0, entree, faux))
    ;   Var == aplus, regle_rf3(Wn, Seuil, EI, LT, Syn, SensLie, AutreSens, Conv)
    ->  Ctx = ctx(_, _, TAs, _, _, _),
        cites_traductions(TAs, VD, EI, AutreSens, Conv, CitesTr),
        findall(p(dbnary_fr, VD, S, sens_lie), member(S, SensLie), CitesLies),
        Cert = [Trad, p(dbnary_fr, VD, AutreSens, sens_convergent)|Reste0],
        append([CitesLies, CitesTr, [o3(r_f3_sens_source_autre)]], Reste0),
        Classe = cl(refute, sens_source_autre, Cert, sig(faux, 0, sens(AutreSens), faux))
    ;   signaux(Var, Ctx, Wn, EI, TI, Syn, Exact, Sig),
        Sig = sig(S1, N2, _, S7),
        (   N2 >= Seuil, ( S1 == vrai ; S7 == vrai )
        ->  raison_corrobore(S1, S7, Raison),
            certificat_signaux(Var, Ctx, Wn, E, EI, TI, Syn, Exact, Sig, T, CertS),
            append([[Trad], CertS, [o3(r_a_deux_familles)]], Cert),
            Classe = cl(corrobore, Raison, Cert, Sig)
        ;   raison_incertain(Var, Ctx, Wn, EI, TI, Syn, Exact, Sig, Raison),
            certificat_signaux(Var, Ctx, Wn, E, EI, TI, Syn, Exact, Sig, T, CertS),
            (   CertS == [] -> lemme_cite(Wn, VW, Syn, W, exact, C0), Base = [Trad, C0] ; Base = [Trad] ),
            append([Base, CertS, [o3(incertain(Raison))]], Cert),
            Classe = cl(incertain, Raison, Cert, Sig)
        )
    ).

raison_corrobore(vrai, vrai, s2_s1_s7) :- !.
raison_corrobore(vrai, faux, s2_s1) :- !.
raison_corrobore(faux, vrai, s2_s7).

% --- les signaux -----------------------------------------------------------------------------------------------------------
%  sig(S1, N2, Niveau, S7). Niveau : entree, ou sens(S) (O3-A+, traduction avec lien de sens : le sens où la convergence est la plus forte).
signaux(Var, Ctx, Wn, EI, TI, Syn, Exact, sig(S1, N2, Niveau, S7)) :-
    Ctx = ctx(_, _, _, Wolf, _, _),
    EI = ei(_, _, Cle, _, _, _, _),
    (   Exact == [Syn] -> S1 = vrai ; S1 = faux ),
    convergence(Var, Wn, EI, TI, Syn, Niveau, Conv), length(Conv, N2),
    (   get_assoc(Cle-Syn, Wolf, _) -> S7 = vrai ; S7 = faux ).

% la convergence : les formes de Λ(σ) qui sont aussi des formes anglaises de l'entrée (ou du sens)
convergence(Var, Wn, EI, TI, Syn, Niveau, Conv) :-
    EI = ei(_, _, _, _, Formes, ParSens, _),
    TI = ti(_, _, _, LT),
    lemmes_normalises(Wn, Syn, Ls),
    (   Var == aplus, LT \== []
    ->  findall(N-S-C, ( member(S, LT), ( get_assoc(S, ParSens, Fs) -> true ; Fs = [] ),
                         ord_intersection(Ls, Fs, C), length(C, N0), N is -N0 ),
                Cs0),
        sort(Cs0, [_-S1-Conv|_]),               % la plus forte convergence ; à égalité, le sens de plus petit identifiant
        Niveau = sens(S1)
    ;   ord_intersection(Ls, Formes, Conv), Niveau = entree
    ).

% R-F3 : la traduction a un lien de sens ; σ converge (n2 >= 2) pour un sens de l'entrée hors L(t), et pour aucun sens de L(t)
regle_rf3(Wn, Seuil, ei(_, _, _, _, _, ParSens, _), LT, Syn, LT, AutreSens, Conv) :-
    LT \== [],
    lemmes_normalises(Wn, Syn, Ls),
    forall(member(S, LT), ( ( get_assoc(S, ParSens, Fs) -> true ; Fs = [] ), ord_intersection(Ls, Fs, C), length(C, N), N < Seuil )),
    assoc_to_list(ParSens, Paires),
    findall(S2-C2, ( member(S2-Fs2, Paires), \+ memberchk(S2, LT), ord_intersection(Ls, Fs2, C2), length(C2, N2), N2 >= Seuil ), Autres),
    Autres = [AutreSens-Conv|_].

familles(Seuil, sig(S1, N2, _, S7), F) :-
    findall(X, ( ( S1 == vrai, X = m ) ; ( N2 >= Seuil, X = t ) ; ( S7 == vrai, X = w ) ), F).

raison_incertain(Var, Ctx, Wn, EI, TI, Syn, Exact, Sig, Raison) :-
    Ctx = ctx(_, _, _, _, _, seuils(Seuil)),
    familles(Seuil, Sig, F), length(F, NF),
    TI = ti(_, _, _, LT),
    (   F == [] -> Raison = sans_signal
    ;   autre_candidat_a_egalite(Var, Ctx, Wn, EI, TI, Syn, Exact, NF) -> Raison = ambigu
    ;   F == [t], LT == [] -> Raison = sens_source_inconnu
    ;   F == [m, w] -> Raison = deux_signaux_non_independants     % S1 et S7 sans S2 : M n'est pas comptée indépendante de W (décision de l'orchestrateur)
    ;   Raison = signal_unique
    ).

autre_candidat_a_egalite(Var, Ctx, Wn, EI, TI, Syn, Exact, NF) :-
    Ctx = ctx(_, _, _, _, _, seuils(Seuil)),
    member(S2, Exact), S2 \== Syn,
    signaux(Var, Ctx, Wn, EI, TI, S2, Exact, Sig2), familles(Seuil, Sig2, F2), length(F2, NF),
    !.

% --- les certificats ---------------------------------------------------------------------------------------------------------
lemme_cite(Wn, VW, Syn, W, Mode, p(wordnet30, VW, Id, lemme_wordnet)) :-
    lemmes_du_synset(Wn, Syn, Ls),
    (   Mode == exact, memberchk(W-B, Ls) -> true
    ;   Ls = [_-B|_]
    ),
    id_wordnet(Syn, B, Id).
id_wordnet(Syn, B, Id) :- format(atom(Id), '~w/~w', [Syn, B]).

% les lemmes du synset qui ont la clé de la forme (le pliage seul les a atteints)
lemmes_replies_cites(Wn, VW, Syn, W, Cites) :-
    cle_recherche(W, K), lemmes_du_synset(Wn, Syn, Ls),
    findall(p(wordnet30, VW, Id, lemme_wordnet), ( member(N-B, Ls), cle_recherche(N, K), id_wordnet(Syn, B, Id) ), Cites).

% les prémisses positives de S1, S2, S7 : les lemmes de WordNet et les traductions de l'entrée qui les fondent
certificat_signaux(Var, Ctx, Wn, _E, EI, TI, Syn, _Exact, sig(S1, _, _, S7), _T, Cites) :-
    Ctx = ctx(_, _, TAs, Wolf, v(VD, VW, VWolf), seuils(Seuil)),
    TI = ti(_, _, W, _),
    EI = ei(_, _, Cle, _, _, _, _),
    convergence(Var, Wn, EI, TI, Syn, Niveau, Conv),
    findall(C, ( S1 == vrai, lemme_cite(Wn, VW, Syn, W, exact, C) ), C1),
    (   length(Conv, N), N >= Seuil
    ->  findall(C, ( member(F, Conv), lemmes_du_synset(Wn, Syn, Ls), memberchk(F-B, Ls), id_wordnet(Syn, B, Id),
                     C = p(wordnet30, VW, Id, lemme_wordnet) ), C2),
        sens_du_niveau(Niveau, S),
        cites_traductions(TAs, VD, EI, S, Conv, C3)
    ;   C2 = [], C3 = []
    ),
    findall(C, ( S7 == vrai, get_assoc(Cle-Syn, Wolf, [Id|_]), C = p(wolf, VWolf, Id, lien_wolf) ), C4),
    append([C1, C2, C3, C4], Cites).

sens_du_niveau(entree, tous) :- !.
sens_du_niveau(sens(S), S).

% une traduction de l'entrée (la première, par identifiant) pour chaque forme de la convergence, dans le sens demandé (ou dans tous)
cites_traductions(_, VD, ei(_, _, _, _, _, _, Ts), Sens, Conv, Cites) :-
    findall(p(dbnary_fr, VD, T, traduction),
            ( member(F, Conv),
              once(( member(t(T, F, LT), Ts), ( Sens == tous -> true ; memberchk(Sens, LT) ) )) ),
            Cites0),
    sort(Cites0, Cites).

%!  certificat_texte(+Certificat, -Texte)  une ligne, sans tabulation ni fin de ligne
certificat_texte(Cert, Texte) :-
    findall(S, ( member(P, Cert), format(atom(S), '~q', [P]) ), Ss),
    atomic_list_concat(Ss, ' ; ', T0),
    atomic_list_concat(Ps, '\t', T0), atomic_list_concat(Ps, ' ', T1),
    atomic_list_concat(Qs, '\n', T1), atomic_list_concat(Qs, ' ', Texte).


% --- les couples et les variantes ---------------------------------------------------------------------------------------------
%!  classer_k0(+Ctx, +Appuis, +WolfK, +Rangs, -Resultat)
%   Appuis : [appui(E, T, Synset)] (appuis_k0/6) ; WolfK : [wolf(Synset, Forme)], les liens WOLF de K (les synsets nominaux de K) ;
%   Rangs : [rang(LemmeIndex, Synset, Numero)], le numéro de sens de WordNet (index.sense : le lemme en minuscules, traits de soulignement).
%   Resultat = res(Appuis, Couples) :
%     Appuis  : [appui_cl(E, Cle, Etiquette, T, Forme, Synset, ClA, ClAplus)] triés par (Cle, E, T, Synset) ;
%               ClX = cl(Classe, Raison, Certificat, Signaux)
%     Couples : [couple(Cle, Lemme, Synset, O1, Vars)] triés par (Cle, Synset) ;
%               O1   = o1(ClassePreuve, RangO1, Source, NRepl, NExact, RangWn, Casse, NConv, NFam) (`none` : sans objet, couple W seul)
%               Vars = [Variante-v(Retenu, Classe)] dans l'ordre de variantes/1 (Retenu : 0 ou 1)
classer_k0(Ctx, Appuis, WolfK, Rangs, res(AppuisCl, Couples)) :-
    Ctx = ctx(Wn, Es, Ts, _, _, _),
    findall((L-S)-N, member(rang(L, S, N), Rangs), RP0), keysort(RP0, RP1), group_pairs_by_key(RP1, RP2),
    findall(K-Min, ( member(K-Ns, RP2), min_list(Ns, Min) ), RP3), list_to_assoc(RP3, RA),
    findall(k(Cle, E, T, S)-appui_cl(E, Cle, Etiq, T, F, S, ClA, ClAp),
            ( member(appui(E, T, S), Appuis),
              get_assoc(E, Es, ei(_, Etiq, Cle, _, _, _, _)), get_assoc(T, Ts, ti(_, F, _, _)),
              classe_appui(a, Ctx, appui(E, T, S), ClA),
              classe_appui(aplus, Ctx, appui(E, T, S), ClAp) ),
            AL0),
    keysort(AL0, AL1), pairs_values(AL1, AppuisCl),
    findall((Cle-S)-A, ( member(A, AppuisCl), A = appui_cl(_, Cle, _, _, _, S, _, _) ), AP0), keysort(AP0, AP1), group_pairs_by_key(AP1, AP2),
    findall(Cle-S, ( member(wolf(S, Forme), WolfK), cle_recherche(Forme, Cle) ), WP0), sort(WP0, WP1),
    pairs_keys(AP2, KD), ord_union(KD, WP1, Cles2),
    list_to_assoc(AP2, ApAssoc), findall(K-t, member(K, WP1), WP2), list_to_assoc(WP2, WoAssoc),
    etiquettes_par_cle(AppuisCl, WolfK, Etiqs),
    findall(c(Cle, S, ApC, Wolf, Info),
            ( member(Cle-S, Cles2),
              ( get_assoc(Cle-S, ApAssoc, ApC) -> true ; ApC = [] ),
              ( get_assoc(Cle-S, WoAssoc, _) -> Wolf = vrai ; Wolf = faux ),
              infos_couple(Wn, Ctx, RA, Cle, S, ApC, Wolf, Info) ),
            C1),
    rangs_o1(C1, C2),
    findall(couple(Cle, Lemme, S, o1(Classe, Rang, Src, NR, NE, Rg, Ca, NC, NF), Vars),
            ( member(c(Cle, S, ApC, Wolf, Info, Rang), C2),
              Info = i(Src, NR, NE, Rg, Ca, NC, NF, MonoE, _),
              classe_preuve(Src, MonoE, Classe, _),
              lemme_de_la_cle(Etiqs, Cle, Lemme),
              variantes_du_couple(Info, ApC, Wolf, Vars) ),
            Couples).

etiquettes_par_cle(AppuisCl, WolfK, Assoc) :-
    findall(Cle-Etiq, member(appui_cl(_, Cle, Etiq, _, _, _, _, _), AppuisCl), P1),
    findall(Cle-Forme, ( member(wolf(_, Forme), WolfK), cle_recherche(Forme, Cle) ), P2),
    append(P1, P2, P), keysort(P, P3), group_pairs_by_key(P3, P4),
    findall(K-Ls, ( member(K-Ls0, P4), sort(Ls0, Ls) ), P5), list_to_assoc(P5, Assoc).

% le lemme d'une clé : l'étiquette égale à la clé si elle existe, sinon la première par l'ordre standard
lemme_de_la_cle(Etiqs, Cle, Lemme) :-
    get_assoc(Cle, Etiqs, Ls),
    (   memberchk(Cle, Ls) -> Lemme = Cle ; Ls = [Lemme|_] ).

% --- la classe de preuve O1 d'un couple ---------------------------------------------------------------------------------------------
%  i(Source, NRepl, NExact, RangWn, Casse, NConv, NFam, MonoExact, MonoRepl)
%    Source : 'D', 'W' ou 'DW' ; NRepl, NExact : le plus petit nombre de synsets nominaux du pivot, en clé repliée et en casse exacte, sur les
%    appuis DBnary du couple ; RangWn : le plus petit numéro de sens WordNet du (lemme anglais, synset) ; Casse : exacte (un appui où le synset
%    a un lemme égal à la forme) ou repliee_seule ; NConv : le plus grand n2 d'entrée ; NFam : le nombre de familles parmi M (S1), T (S2, n2 >= 2),
%    W (lien WOLF), sur les appuis sans tenir compte des refus (O1 ne retire rien) ; MonoExact, MonoRepl : un appui dont le pivot n'a qu'un
%    synset nominal en casse exacte (le synset en est un), ou en clé repliée.
infos_couple(Wn, Ctx, RA, Cle, S, ApC, Wolf, i(Source, NRepl, NExact, RangWn, Casse, NConv, NFam, MonoExact, MonoRepl)) :-
    Ctx = ctx(_, Es, Ts, _, _, seuils(Seuil)),
    (   ApC == [], Wolf == vrai -> Source = 'W'
    ;   ApC \== [], Wolf == vrai -> Source = 'DW'
    ;   ApC \== [], Wolf == faux -> Source = 'D'
    ;   domain_error(couple_sans_appui, Cle-S)
    ),
    categorie_du_synset(S, Cat),
    findall(r(NR, NE, Rg, Ex, N2, S1, Mx, Mr),
            ( member(appui_cl(E, _, _, T, _, S, _, _), ApC),
              get_assoc(E, Es, EI), get_assoc(T, Ts, TI),
              TI = ti(_, _, W, _),
              synsets_exacts(Wn, Cat, W, Exact), synsets_replies(Wn, Cat, W, Replie),
              length(Replie, NR), length(Exact, NE),
              rang_du_sens(RA, W, S, Rg),
              ( ord_memberchk(S, Exact) -> Ex = exacte ; Ex = repliee_seule ),
              convergence(a, Wn, EI, TI, S, _, Conv), length(Conv, N2),
              ( Exact == [S] -> S1 = 1, Mx = 1 ; S1 = 0, Mx = 0 ),
              ( NR =:= 1 -> Mr = 1 ; Mr = 0 ) ),
            Rs),
    (   Rs == []
    ->  NRepl = none, NExact = none, RangWn = none, Casse = none, NConv = 0, MonoExact = 0, MonoRepl = 0, FamD = []
    ;   findall(X, member(r(X, _, _, _, _, _, _, _), Rs), Xs), min_list(Xs, NRepl),
        findall(X, member(r(_, X, _, _, _, _, _, _), Rs), Ys), min_list(Ys, NExact),
        findall(X, ( member(r(_, _, X, _, _, _, _, _), Rs), integer(X) ), Zs),
        (   Zs == [] -> RangWn = none ; min_list(Zs, RangWn) ),
        (   memberchk(r(_, _, _, exacte, _, _, _, _), Rs) -> Casse = exacte ; Casse = repliee_seule ),
        findall(X, member(r(_, _, _, _, X, _, _, _), Rs), Ns), max_list(Ns, NConv),
        (   memberchk(r(_, _, _, _, _, _, 1, _), Rs) -> MonoExact = 1 ; MonoExact = 0 ),
        (   memberchk(r(_, _, _, _, _, _, _, 1), Rs) -> MonoRepl = 1 ; MonoRepl = 0 ),
        findall(F, ( ( memberchk(r(_, _, _, _, _, 1, _, _), Rs), F = m ) ; ( member(r(_, _, _, _, N2, _, _, _), Rs), N2 >= Seuil, F = t ) ), FamD0),
        sort(FamD0, FamD)
    ),
    length(FamD, NFD),
    (   Wolf == vrai -> NFam is NFD + 1 ; NFam = NFD ).

rang_du_sens(RA, W, S, Rg) :-
    downcase_atom(W, W1), atomic_list_concat(Ps, ' ', W1), atomic_list_concat(Ps, '_', L),
    (   get_assoc(L-S, RA, Rg0) -> Rg = Rg0 ; Rg = none ).

% l'ordre total des sens d'une clé : classe de preuve, puis nombre de familles décroissant, puis rang WordNet (absent : à la fin), puis synset
rangs_o1(C1, C2) :-
    findall(Cle-(k(CR, NegF, RgK, S)-c(Cle, S, ApC, Wolf, Info)),
            ( member(c(Cle, S, ApC, Wolf, Info), C1),
              Info = i(Src, _, _, Rg, _, _, NFam, MonoE, _),
              classe_preuve(Src, MonoE, _, CR),
              NegF is -NFam,
              ( integer(Rg) -> RgK = Rg ; RgK = 1000000000 ) ),
            L0),
    keysort(L0, L1), group_pairs_by_key(L1, L2),
    findall(c(Cle, S, ApC, Wolf, Info, R),
            ( member(Cle-KCs, L2), keysort(KCs, Tries), nth1(R, Tries, _-c(Cle, S, ApC, Wolf, Info)) ),
            C2).

% DW < W < D-pivot-exact-monosémique < D-autre
classe_preuve('DW', _, 'DW', 0).
classe_preuve('W', _, 'W', 1).
classe_preuve('D', 1, 'D_exact_mono', 2).
classe_preuve('D', 0, 'D_autre', 3).

% --- les variantes d'un couple -------------------------------------------------------------------------------------------------------
variantes_du_couple(i(Src, _, _, _, _, _, _, MonoE, MonoR), ApC, Wolf, Vars) :-
    classe_de_couple(a, ApC, Wolf, CA),
    classe_de_couple(aplus, ApC, Wolf, CAp),
    (   Src == 'D' -> O2r = MonoR, O2e = MonoE ; O2r = 1, O2e = 1 ),
    politique_r2(CA, R2a), politique_r3(CA, R3a),
    politique_r2(CAp, R2p), politique_r3(CAp, R3p),
    Vars = [ 'K0'-v(1, '-'),
             'O2-r'-v(O2r, '-'), 'O2-e'-v(O2e, '-'),
             'O3-A-R1'-v(1, CA), 'O3-A-R2'-v(R2a, CA), 'O3-A-R3'-v(R3a, CA),
             'O3-A+-R1'-v(1, CAp), 'O3-A+-R2'-v(R2p, CAp), 'O3-A+-R3'-v(R3p, CAp) ].

politique_r2(couple_non_soutenu, 0) :- !.
politique_r2(_, 1).
politique_r3(couple_corrobore, 1) :- !.
politique_r3(_, 0).

% § 3.6
classe_de_couple(Var, ApC, Wolf, Classe) :-
    findall(C, ( member(appui_cl(_, _, _, _, _, _, ClA, ClAp), ApC), ( Var == a -> ClA = cl(C, _, _, _) ; ClAp = cl(C, _, _, _) ) ), Cs),
    (   memberchk(corrobore, Cs) -> Classe = couple_corrobore
    ;   Cs \== [], Wolf == faux, forall(member(C, Cs), C == refute) -> Classe = couple_non_soutenu
    ;   Classe = couple_incertain
    ).
