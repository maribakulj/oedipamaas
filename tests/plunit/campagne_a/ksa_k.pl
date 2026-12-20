:- encoding(utf8).
/*  Campagne A, lot A2 : le module de K de la couche I (SPEC_CAMPAGNE_A.md, § 1.1).

    Un K de la couche I est une liste de MARQUES (tests/plunit/donnees_campagne_a/LISEZMOI.md) :
        att(F, Ref) | post(Id, F, Ref) | prop(F, Ref) | cont(F, Ref)       fait marqué, avec la provenance de Ref
        sans_fondement(F) | multi_fondement(F, [Marque, Marque|_])        K invalide (INV-K1) : F visible sans fondement / avec plusieurs
        conflit_declare(U, V, direct|chemin)                              métadonnée : ce n'est pas un fait de K
    F : designe(L,Cle,I) | alias(I1,I2) | distincts(I1,I2,Src) | exhaustif(designe(L,Cle)) et, pour le lexique, sens(L,Cat,Mot,N)
        | exhaustif(sens(L,Cat,Mot)) | sous(A,B) | inclus(A,B).
    Les marques à arité 1 du harnais de NOYAU 0.4 (att(F), prop(F), cont(F), post(Id,F)) restent admises : leur Ref est `sans_ref`.

    Ce que le module de K rend au noyau (interface K 0.4) : sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1,
    version/1, mode/1, designe/3, alias/2, distincts/3, retenu/3, lexique_partiel/1, et cle_de_nom/2 : la clé du K RÉEL (oedipamaas/k/cle_noyau.pl),
    non upcase_atom/2 du harnais (c'est elle qui crée les homonymes à diacritiques, « Pâris » et « Paris »).

    Les fondements (SPEC § 1.1) :
        att       attestee(Prov)                                                            Prov = ksa_prov(Ref)
        post(Id)  postulat(Id, Prov)
        prop      hypothese(connaissance_non_attestee, Prov, conditions(L, essai))          L : la langue du fait, `toutes` sinon
        cont      hypothese(connaissance_contestee, ProvConteste, conditions(L, essai))     ProvConteste : prov(…, Ref, [j(Ref,1), j(Ref,2)])
    La provenance se calcule d'après Ref ; le fichier de cas (ksa_cas.pl) la donne par ksa_prov/2 et ksa_prov_conteste/2 : le constructeur
    les lit par les options prov(Closure) et prov_conteste(Closure) (appelées avec Ref puis Prov) ; sans option, la définition de ce fichier
    (la même : un test le contrôle sur chaque Ref des 77 cas).

    La visibilité par mode (comme t_harnais.pl, qui n'est pas modifié) : `complet` voit toutes les marques ; `attestees_seules` ne voit que les
    faits certains (att, post), et une clé (L, Cle) dont un designe non certain est retiré perd tout exhaustif(designe(L, Cle)) (INV-K4 étendu) ;
    un mot dont un sens non certain est retiré garde ses sens certains, perd ses sens non certains et tout exhaustif (INV-K4), et est déclaré
    retenu/3. Les marques sans_fondement et multi_fondement (K invalides) restent visibles dans les deux modes : ce sont des fautes de K, pas
    des connaissances.  */
:- module(ksa_k, [ ksa_construire_k/5, ksa_visibles/3, ksa_vue/3, ksa_marque_fait/2, ksa_certaine/1, ksa_langue_du_fait/2,
                   ksa_fondement_de_marque/3, ksa_prov_defaut/2, ksa_prov_conteste_defaut/2, ksa_marque_normale/2,
                   ksa_cle_de_nom/2, ksa_fait_est_metadonnee/1, ksa_noeud_de/2, ksa_predicats_k/1,
                   ksa_k_temporaire/5, ksa_version_k/4, ksa_vue/4 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(modules)).
:- use_module('../../../oedipamaas/k/cle_noyau', []).

% la clé du K réel
ksa_cle_de_nom(Nom, Cle) :- cle_noyau:cle_de_nom(Nom, Cle).

% la provenance d'une marque (la définition de ksa_cas.pl : ksa_prov/2 et ksa_prov_conteste/2)
ksa_prov_defaut(Ref, prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref)).
ksa_prov_conteste_defaut(Ref, prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref, [j(Ref, 1), j(Ref, 2)])).

% les marques à arité 1 du harnais de NOYAU 0.4 sont ramenées à la forme avec Ref
ksa_marque_normale(att(F), att(F, sans_ref)) :- !.
ksa_marque_normale(prop(F), prop(F, sans_ref)) :- !.
ksa_marque_normale(cont(F), cont(F, sans_ref)) :- !.
ksa_marque_normale(post(I, F), post(I, F, sans_ref)) :- !.
ksa_marque_normale(M, M).

% le fait d'une marque (échoue pour la métadonnée et pour multi_fondement, qui en porte un par marque)
ksa_marque_fait(att(F, _), F).
ksa_marque_fait(post(_, F, _), F).
ksa_marque_fait(prop(F, _), F).
ksa_marque_fait(cont(F, _), F).
ksa_marque_fait(sans_fondement(F), F).
ksa_marque_fait(multi_fondement(F, _), F).

ksa_fait_est_metadonnee(conflit_declare(_, _, _)).

ksa_certaine(att(_, _)).
ksa_certaine(post(_, _, _)).

% la langue d'un fait, ou `toutes`
ksa_langue_du_fait(sens(L, _, _, _), L) :- !.
ksa_langue_du_fait(exhaustif(sens(L, _, _)), L) :- !.
ksa_langue_du_fait(designe(L, _, _), L) :- !.
ksa_langue_du_fait(exhaustif(designe(L, _)), L) :- !.
ksa_langue_du_fait(_, toutes).

% ksa_fondement_de_marque(+Options, +Marque, -Fondement) : le fondement (K:fondement/2) que le module rend pour une marque à fait
ksa_fondement_de_marque(Opts, att(_, R), attestee(P)) :- !, prov_de(Opts, prov, R, P).
ksa_fondement_de_marque(Opts, post(I, _, R), postulat(I, P)) :- !, prov_de(Opts, prov, R, P).
ksa_fondement_de_marque(Opts, prop(F, R), hypothese(connaissance_non_attestee, P, conditions(L, essai))) :- !,
    prov_de(Opts, prov, R, P), ksa_langue_du_fait(F, L).
ksa_fondement_de_marque(Opts, cont(F, R), hypothese(connaissance_contestee, P, conditions(L, essai))) :- !,
    prov_de(Opts, prov_conteste, R, P), ksa_langue_du_fait(F, L).

prov_de(Opts, Cle, Ref, Prov) :-
    Opt =.. [Cle, Closure],
    (   memberchk(Opt, Opts) -> call(Closure, Ref, Prov)
    ;   Cle == prov -> ksa_prov_defaut(Ref, Prov)
    ;   ksa_prov_conteste_defaut(Ref, Prov)
    ).

% =====================================================================================================================
% La visibilité par mode : les marques visibles (sans la métadonnée)
% =====================================================================================================================

ksa_visibles(Mode, Marques0, Vis) :-
    must_be(oneof([complet, attestees_seules]), Mode),
    exclude([M]>>ksa_fait_est_metadonnee(M), Marques0, Marques1),
    maplist(ksa_marque_normale, Marques1, Marques),
    visibles_(Mode, Marques, Vis).

visibles_(complet, Ms, Ms).
visibles_(attestees_seules, Ms, Vis) :-
    findall(L-C-W, ( member(M, Ms), \+ ksa_certaine(M), M \= sans_fondement(_), M \= multi_fondement(_, _),
                     ksa_marque_fait(M, sens(L, C, W, _)) ), R0),
    sort(R0, Retenus),
    findall(L-C, ( member(M, Ms), \+ ksa_certaine(M), M \= sans_fondement(_), M \= multi_fondement(_, _),
                   ksa_marque_fait(M, designe(L, C, _)) ), A0),
    sort(A0, Amputees),
    findall(M, ( member(M, Ms),
                 (   ( M = sans_fondement(_) ; M = multi_fondement(_, _) ) -> true
                 ;   ksa_certaine(M), ksa_marque_fait(M, F),
                     \+ exhaustif_retenu(F, Retenus), \+ exhaustif_amputee(F, Amputees) ) ),
            Vis).
exhaustif_retenu(exhaustif(sens(L, C, W)), Retenus) :- memberchk(L-C-W, Retenus).
exhaustif_amputee(exhaustif(designe(L, C)), Amputees) :- memberchk(L-C, Amputees).

% les mots retenus (aucun en complet)
retenus(attestees_seules, Ms, L-C-W) :-
    findall(R, ( member(M, Ms), \+ ksa_certaine(M), M \= sans_fondement(_), M \= multi_fondement(_, _),
                 ksa_marque_fait(M, sens(L0, C0, W0, _)), R = L0-C0-W0 ), R0),
    sort(R0, Rs), member(L-C-W, Rs).

% ksa_vue(+Mode, +Marques, -Vue) : la vue d'un K : [v(Fait, Fondement)], un élément par fondement ; Fondement est celui que K:fondement/2
% rendra (terme exact, avec provenance) ; `aucun` pour sans_fondement. L'option de provenance est celle de ksa_construire_k/5.
ksa_vue(Mode, Marques, Vue) :- ksa_vue(Mode, Marques, [], Vue).
ksa_vue(Mode, Marques, Opts, Vue) :-
    ksa_visibles(Mode, Marques, Vis),
    findall(V, ( member(M, Vis), vue_de(Opts, M, V) ), Vue).
vue_de(_, sans_fondement(F), v(F, aucun)) :- !.
vue_de(Opts, multi_fondement(F, Ms0), v(F, Fo)) :- !,
    member(M0, Ms0), ksa_marque_normale(M0, M), ksa_fondement_de_marque(Opts, M, Fo).
vue_de(Opts, M, v(F, Fo)) :- ksa_marque_fait(M, F), ksa_fondement_de_marque(Opts, M, Fo).

% =====================================================================================================================
% La construction du module de K
% =====================================================================================================================

ksa_predicats_k([sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, mode/1,
                 cle_de_nom/2, alias/2, distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]).

% la version de K d'une instance : propre à l'instance (le noyau invalide ses tables quand la version change)
ksa_version_k(VersionJeu, Id, Mode, ksa(VersionJeu, Id, Mode)).

% ksa_construire_k(+M, +IdInstance, +Mode, +Marques, +Options)
%   Options : prov(Closure), prov_conteste(Closure), version_jeu(V) (défaut 'KSA-3'), lexique_partiel(L) (une clause par option)
ksa_construire_k(M, Id, Mode, Marques0, Opts) :-
    must_be(oneof([complet, attestees_seules]), Mode),
    ( memberchk(version_jeu(VJ), Opts) -> true ; VJ = 'KSA-3' ),
    ksa_version_k(VJ, Id, Mode, Version),
    ksa_visibles(Mode, Marques0, Vis),
    ksa_predicats_k(Ps),
    forall(member(N/A, Ps), dynamic(M:N/A)),
    assertz(M:perimetre(essai)),
    assertz(M:version(Version)),
    assertz(M:mode(Mode)),                       % R2-3 (Q-A2 (a), 19/12) : la sortie lit le mode par K:mode/1 ; la version ksa(Jeu, Id, Mode) ne porte pas `mode(attestees_seules)`
    assertz(M:(cle_de_nom(X, C) :- ksa_k:ksa_cle_de_nom(X, C))),
    forall(member(Mq, Vis), enregistrer(M, Opts, Mq)),
    findall(N, ( member(Mq, Vis), ksa_marque_fait(Mq, F), ksa_noeud_de(F, N) ), Ns0), sort(Ns0, Ns),
    forall(member(N, Ns), assertz(M:concept(N))),
    maplist(ksa_marque_normale, Marques0, Marques1),
    forall(retenus(Mode, Marques1, L-C-W), assertz(M:retenu(L, C, W))),
    forall(member(lexique_partiel(L), Opts), assertz(M:lexique_partiel(L))).

enregistrer(M, Opts, sans_fondement(F)) :- !, assertz(M:F), pose_sous(M, F, aucun, Opts).
enregistrer(M, Opts, multi_fondement(F, Ms0)) :- !,
    must_be(list, Ms0),
    ( length(Ms0, N), N >= 2 -> true ; domain_error(multi_fondement_a_deux_marques_au_moins, F) ),
    assertz(M:F),
    forall(member(M0, Ms0),
           (   ksa_marque_normale(M0, Mq),
               (   ksa_marque_fait(Mq, F1), F1 == F -> true ; domain_error(marque_du_meme_fait, F-Mq) ),
               ksa_fondement_de_marque(Opts, Mq, Fo), assertz(M:fondement(F, Fo)),
               pose_sous(M, F, Fo, Opts) )).
enregistrer(M, Opts, Mq) :-
    ksa_marque_fait(Mq, F), ksa_fondement_de_marque(Opts, Mq, Fo),
    assertz(M:F), assertz(M:fondement(F, Fo)),
    pose_sous(M, F, Fo, Opts).

% un inclus(A, B) pose aussi sous(A, B), avec le même fondement (INV-K2, comme t_harnais.pl)
pose_sous(M, inclus(A, B), Fo, _) :- Fo \== aucun, !, assertz(M:sous(A, B)), assertz(M:fondement(sous(A, B), Fo)).
pose_sous(M, inclus(A, B), aucun, _) :- !, assertz(M:sous(A, B)).
pose_sous(_, _, _, _).

ksa_noeud_de(sens(_, _, _, N), N).
ksa_noeud_de(sous(A, _), A). ksa_noeud_de(sous(_, B), B).
ksa_noeud_de(inclus(A, _), A). ksa_noeud_de(inclus(_, B), B).

% ksa_k_temporaire(+Id, +Mode, +Marques, +Options, :But) : le module de K n'existe que le temps du but (aucun module ne s'accumule)
:- meta_predicate ksa_k_temporaire(+, +, +, +, 1).
ksa_k_temporaire(Id, Mode, Marques, Opts, But) :-
    in_temporary_module(M, ksa_k:ksa_construire_k(M, Id, Mode, Marques, Opts), call(But, M)).
