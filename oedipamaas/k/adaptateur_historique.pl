:- encoding(utf8).
/*  L'adaptateur du K historique (docs/NOYAU_0_4.md, § 1.4) : l'interface K 0.4 sur WordNet 3.0 (wordnet:s/hyp/ins) et WOLF (ressources:wolf), c'est-à-dire
    sur ce que lisent les fichiers figés socle/connaissances_{commun,en,fr}.pl, qui ne sont pas modifiés. Chargé après la base (wordnet, ressources).

        sens(en, Cat, Mot, N)   les synsets (entiers) de WordNet ; fondement attestee(prov(wordnet30, synset))
        sens(fr, Cat, Mot, N)   les synsets de WOLF ; fondement hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))
        sous(A, B), inclus(A, B)   hyp (attestee(prov(wordnet30, hyp))) et ins (postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins)))
        concept(N)              integer(N) ; aucun exhaustif (sauf l'option exhaustivite(convention_d30))
        perimetre(historique), version(V)

    Contrairement au K historique, sens/4 ne rend jamais le mot lui-même (E3) et la lexicalisation n'est plus un pas de sous/2 (E2). La graphie avec
    trait d'union ou avec espace d'un mot est reconnue comme dans connaissances_commun.

    Deux options, pour la comparaison avec 0.3 SEULEMENT, que version/1 affiche (`definir_options/1`, ou la variable d'environnement
    OEDIPAMAAS_ADAPTATEUR_OPTIONS : une liste de ces termes, lue comme terme Prolog) :
        exhaustivite(convention_d30)  chaque inventaire non vide est déclaré exhaustif, fondement postulat('convention:d30_inventaire_clos', _) ;
        wolf(convention_d30)          les sens de WOLF sont fondés par le postulat 'convention:d30_wolf' (au lieu d'une hypothèse).
    Avec les deux options et une seule langue, 0.4 rend la vue de 0.3 (à la forme des hypothèses près).

    TRANCHE 2 (NOYAU_0_4.md, § 1, § 6, § 8) : l'adaptateur n'a AUCUN individu (designe/3, alias/2, distincts/3 vides, exhaustif(designe(_, _)) absent) : les
    conclusions par nom ne s'y font que sous hypothèses. Une troisième option, pour la comparaison avec 0.3 SEULEMENT :
        individus(convention_cle)     un individu par clé, cle(C) : designe(L, C, cle(C)) pour chaque langue traitée (protocole:langues/1), exhaustif(designe(L, C))
                                      pour tout C, fondement postulat('convention:cle_individu', _) ; adapter/3 relève en outre alias/2 et distincts_documentes/3
                                      de K03 (des clés) en alias(cle(A), cle(B)) et distincts(cle(A), cle(B), Src), attestés comme K03 : c'est la convention
                                      « une égalité de clés est une identité » de 0.3, que 0.4 refuse sans elle (P6).  */
:- module(adaptateur_historique, [ sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                                   cle_de_nom/2, designe/3, alias/2, distincts/3, definir_options/1, options_actives/1, adapter/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../socle/noms_propres', []).
:- use_module('../socle/protocole', [langues/1]).

:- dynamic option_active/1, options_lues/0.

%!  definir_options(+Options)  remplace les options (une liste de exhaustivite(convention_d30), wolf(convention_d30) et individus(convention_cle))
definir_options(Options) :-
    must_be(list, Options),
    forall(member(O, Options), ( option_connue(O) -> true ; domain_error(option_de_l_adaptateur, O) )),
    retractall(option_active(_)), retractall(options_lues),
    forall(member(O, Options), assertz(option_active(O))),
    assertz(options_lues).

option_connue(exhaustivite(convention_d30)).
option_connue(wolf(convention_d30)).
option_connue(individus(convention_cle)).

options_actives(Os) :-
    lire_options,
    findall(O, option_active(O), Os0), sort(Os0, Os).

lire_options :-
    (   options_lues -> true
    ;   getenv('OEDIPAMAAS_ADAPTATEUR_OPTIONS', T)
    ->  term_to_atom(L, T), definir_options(L)
    ;   assertz(options_lues)
    ).

actif(O) :- lire_options, option_active(O).

version(V) :-
    options_actives(Os),
    format(atom(V), 'adaptateur_historique 0.4 ; wordnet 3.0 ; wolf omw-1.4 ; perimetre(historique) ; options(~w)', [Os]).
perimetre(historique).

% --- les sens ---------------------------------------------------------------------------------------------------------------
sens(L, Cat, W, S) :-
    atom(W),
    findall(S0, sens_(L, Cat, W, S0), Ss0), sort(Ss0, Ss),
    member(S, Ss).

sens_(L, Cat, W, S) :- ( W1 = W ; graphie(W, W1) ), sens1(L, Cat, W1, S).
sens1(en, Cat, W, S) :- pos(Cat, Ps), member(P, Ps), wordnet:s(S, _, W, P, _, _).
sens1(fr, Cat, W, S) :- prefixe(Cat, Pre), ressources:wolf(S, W), S // 100000000 =:= Pre.

graphie(W, W2) :- sub_atom(W, _, _, _, '-'), atomic_list_concat(Ps, '-', W), atomic_list_concat(Ps, ' ', W2).
graphie(W, W2) :- sub_atom(W, _, _, _, ' '), atomic_list_concat(Ps, ' ', W), atomic_list_concat(Ps, '-', W2).
pos(n, [n]). pos(v, [v]). pos(a, [a, s]). pos(r, [r]).
prefixe(n, 1). prefixe(v, 2). prefixe(a, 3).

concept(N) :- integer(N).

% --- les pas : un seul prédicat, sous = inclus (l'instance de WordNet vaut inclusion dans le K historique) -----------------------
inclus(S, P) :- integer(S), findall(S-P0, pas(S, P0, _), Ps0), sort(Ps0, Ps), member(S-P, Ps).
sous(S, P) :- inclus(S, P).

% le fondement d'un pas : hyp l'emporte sur ins (jamais deux fondements)
pas(S, P, attestee(prov(wordnet30, hyp))) :- wordnet:hyp(S, P).
pas(S, P, postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins))) :- wordnet:ins(S, P), \+ wordnet:hyp(S, P).

% --- l'exhaustivité : aucune, sauf la convention D30 -----------------------------------------------------------------------------
exhaustif(sens(L, Cat, W)) :-
    actif(exhaustivite(convention_d30)), atom(W),
    sens_(L, Cat, W, _), !.
% la désignation est exhaustive par convention de la clé (option individus(convention_cle)), jamais autrement
exhaustif(designe(L, C)) :-
    actif(individus(convention_cle)), atom(C), langue_traitee(L).

langue_traitee(L) :- langues(Ls0), sort(Ls0, Ls), member(L, Ls).

% --- le fondement ------------------------------------------------------------------------------------------------------------------
fondement(sens(L, Cat, W, S), F) :- !,
    atom(W), sens(L, Cat, W, S), !,
    fondement_sens(L, F).
fondement(inclus(A, B), F) :- !,
    integer(A), findall(F0, pas(A, B, F0), Fs0), sort(Fs0, Fs), member(F, Fs).
fondement(exhaustif(sens(L, Cat, W)), postulat('convention:d30_inventaire_clos', prov(convention_d30, inventaire_non_vide))) :- !,
    exhaustif(sens(L, Cat, W)).
fondement(exhaustif(designe(L, C)), postulat('convention:cle_individu', prov(convention_cle, designation_close))) :- !,
    exhaustif(designe(L, C)).
fondement(designe(L, C, I), postulat('convention:cle_individu', prov(convention_cle, cle_de_nom))) :-
    designe(L, C, I).

fondement_sens(en, attestee(prov(wordnet30, synset))).
fondement_sens(fr, F) :-
    (   actif(wolf(convention_d30))
    ->  F = postulat('convention:d30_wolf', prov(wolf, omw_1_4))
    ;   F = hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))
    ).

% --- les noms (tranche 1 : inchangés) ---------------------------------------------------------------------------------------------
cle_de_nom(Nom, C) :- noms_propres:normaliser_nom(Nom, C).
% aucun individu (§ 8) : alias/2 et distincts/3 vides ; designe/3 seulement par la convention de la clé (option individus(convention_cle) : cle(C) désigné par C)
alias(_, _) :- fail.
distincts(_, _, _) :- fail.
designe(L, C, I) :-
    actif(individus(convention_cle)),
    (   nonvar(I) -> I = cle(C0), C = C0
    ;   atom(C) -> I = cle(C)
    ;   throw(error(instantiation_error, context(adaptateur_historique:designe/3, 'la clé ou l individu doit être donné')))
    ),
    atom(C), langue_traitee(L).

% --- adapter/3 : un K au format 0.3 (K:sens/3, K:sous/2, K:inclus/2) vu comme un K 0.4 -------------------------------------------
%
%!  adapter(+K03, +Options, -K04)
%   K04 est un module de K au format 0.4 (docs/NOYAU_0_4.md, § 1) sur un module K03 au format 0.3 (docs/NOYAU.md, § 2) : « sens/4 =
%   les sens conceptuels de 0.3 » (§ 8) ; il sert à rejouer les K de test de 0.3 contre le moteur 0.4, et aux comparaisons de la
%   propriété (i). Options : langue(L) (obligatoire, répétable : les langues de K03, les mêmes sens dans chacune), exhaustivite(convention_d30), wolf(convention_d30),
%   individus(convention_cle).
%     sens(L, Cat, Mot, N)   les sens CONCEPTUELS de 0.3 (D30), comme sens_conceptuels/4 de 0.3 : les identifiants de concepts (entiers) de
%                            K03:sens(Cat, Mot, N) s'il y en a, sinon tous ses sens (le mot lui-même d'un K de test) ; aucun sens dans une
%                            autre langue
%     sous(A, B), inclus(A, B)   ceux de K03 (K03:sous/2 : la lexicalisation et les pas qui ne sont pas des inclusions y restent, comme 0.3 les
%                            chaînait ; K03:inclus/2) : ce n'est pas la forme 0.4 d'un K (E2), c'est la reproduction de 0.3 pour la comparaison
%     concept(N)             integer(N)
%     exhaustif(sens(L, Cat, Mot))   si exhaustivite(convention_d30) : chaque inventaire non vide, postulat 'convention:d30_inventaire_clos'
%     fondement              sens : attestee(prov(historique03, K03)), ou, si L = fr, hypothese(connaissance_non_attestee, …) sauf
%                            wolf(convention_d30) (postulat 'convention:d30_wolf') ; pas : attestee(prov(historique03, hyp))
%   cle_de_nom/2 est celui de K03 ; sans l'option individus(convention_cle), designe/3, alias/2 et distincts/3 sont vides (aucun individu) ; avec elle, un individu
%   cle(C) par clé, et les alias/distincts_documentes de K03 relevés sur ces individus (voir l'en-tête) ; version/1 nomme K03, ses options et la génération de ses faits (un
%   K03 modifié change la version : les tables du noyau ne servent jamais pour un autre état).
adapter(K03, Options, K04) :-
    must_be(atom, K03), must_be(list, Options),
    findall(L0, member(langue(L0), Options), Ls0), sort(Ls0, Ls), Ls = [L|_], must_be(list(atom), Ls),
    forall(member(O, Options),
           ( ( O = langue(_) ; option_connue(O) ) -> true ; domain_error(option_de_l_adaptateur, O) )),
    sort(Options, Os),
    term_hash(Os, H), format(atom(K04), '~w__k04_~w_~w', [K03, L, H]),
    (   current_module(K04), K04:adapte(K03, Os) -> true
    ;   definir_adapte(K03, Ls, Os, K04)
    ).

definir_adapte(K03, Ls, Os, K04) :-
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, designe/3, alias/2, distincts/3, adapte/2]),
           ( functor(Hd, N, A), K04:dynamic(N/A), K04:retractall(Hd) )),
    ( memberchk(exhaustivite(convention_d30), Os) -> Exh = true ; Exh = false ),
    ( memberchk(wolf(convention_d30), Os) -> Wolf = true ; Wolf = false ),
    assertz(K04:adapte(K03, Os)),
    assertz(K04:perimetre(historique)),
    assertz((K04:version(V) :- adapte_version(K03, Os, V))),
    assertz((K04:concept(N) :- integer(N))),
    assertz((K04:sens(L1, Cat, W, S) :- memberchk(L1, Ls), atom(W), adapte_sens(K03, Cat, W, S))),
    assertz((K04:inclus(A, B) :- K03:inclus(A, B))),
    assertz((K04:sous(A, B) :- K03:sous(A, B))),
    assertz((K04:cle_de_nom(Nom, C) :- K03:cle_de_nom(Nom, C))),
    (   memberchk(individus(convention_cle), Os)
    ->  assertz((K04:designe(L1, C, cle(C)) :- memberchk(L1, Ls), atom(C))),
        assertz((K04:alias(cle(A), cle(B)) :- K03:alias(A, B))),
        assertz((K04:distincts(cle(A), cle(B), S) :- K03:distincts_documentes(A, B, S))),
        assertz((K04:exhaustif(designe(L1, C)) :- memberchk(L1, Ls), atom(C))),
        assertz((K04:fondement(exhaustif(designe(L1, C)), postulat('convention:cle_individu', prov(convention_cle, designation_close))) :-
                     K04:exhaustif(designe(L1, C)))),
        assertz((K04:fondement(designe(L1, C, I), postulat('convention:cle_individu', prov(convention_cle, cle_de_nom))) :-
                     K04:designe(L1, C, I))),
        assertz((K04:fondement(alias(A, B), attestee(prov(historique03, alias))) :- K04:alias(A, B))),
        assertz((K04:fondement(distincts(A, B, S), attestee(prov(historique03, distincts_documentes))) :- K04:distincts(A, B, S)))
    ;   true
    ),
    (   Exh == true
    ->  assertz((K04:exhaustif(sens(L1, Cat, W)) :- memberchk(L1, Ls), atom(W), once(adapte_sens(K03, Cat, W, _))))
    ;   true
    ),
    assertz((K04:fondement(sens(L1, Cat, W, S), F) :-
                 memberchk(L1, Ls), atom(W), adapte_sens(K03, Cat, W, S), adapte_fondement_sens(L1, Wolf, K03, F))),
    assertz((K04:fondement(inclus(A, B), attestee(prov(historique03, hyp))) :- K04:inclus(A, B))),
    assertz((K04:fondement(sous(A, B), attestee(prov(historique03, hyp))) :- K04:sous(A, B), \+ K04:inclus(A, B))),
    (   Exh == true
    ->  assertz((K04:fondement(exhaustif(sens(L1, Cat, W)), postulat('convention:d30_inventaire_clos',
                                                                       prov(convention_d30, inventaire_non_vide))) :-
                     K04:exhaustif(sens(L1, Cat, W))))
    ;   true
    ).
% les sens conceptuels de 0.3 (D30) : les identifiants (entiers) s'il y en a, sinon tous les sens ; sans doublon
adapte_sens(K03, Cat, W, S) :-
    findall(S0, K03:sens(Cat, W, S0), Ss0), sort(Ss0, Ss1), include(integer, Ss1, Is),
    ( Is == [] -> Ss = Ss1 ; Ss = Is ), member(S, Ss).
adapte_fondement_sens(fr, false, _, hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))) :- !.
adapte_fondement_sens(fr, true, _, postulat('convention:d30_wolf', prov(wolf, omw_1_4))) :- !.
adapte_fondement_sens(_, _, K03, attestee(prov(historique03, K03))).
adapte_version(K03, Os, V) :-
    K03:version(V0),
    findall(N/A-G, ( member(N/A, [sens/3, sous/2, inclus/2, cle_de_nom/2, alias/2, distincts_documentes/3]),
                     functor(H, N, A), ( predicate_property(K03:H, last_modified_generation(G0)) -> G = G0 ; G = absent ) ), Gs),
    format(atom(V), 'adapte_0_4(~w ; ~w ; ~w)', [V0, Os, Gs]).

