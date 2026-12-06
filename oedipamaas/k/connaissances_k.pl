:- encoding(utf8).
/*  Le module de connaissances du noyau pour K compilé (docs/NOYAU.md, § 2 ; docs/SPECIFICATION_K.md, § 7.1) :

        K:sens/3, K:sous/2, K:inclus/2, K:cle_de_nom/2, K:alias/2, K:distincts_documentes/3, K:version/1

    CHARGEMENT. `charger/1` lit la sortie de oedipamaas/k/construire.pl (manifeste.pl, k.pl, violations.pl) avec la lecture
    sûre de lire_k.pl : aucun `consult`, aucune directive, une liste de foncteurs et d'arités. Il REFUSE (erreur de lecture,
    code 2 de la commande) :
      - une sortie dont les empreintes (k.pl, violations.pl) ne sont pas celles du manifeste, ou dont le manifeste n'est pas
        celui de sa propre empreinte (l'empreinte protège contre une altération incohérente, pas contre une altération
        recalculée : c'est pourquoi ce qui suit est revérifié) ;
      - un K qui a une violation primaire ou dérivée (§ 6.3) : d'après violations.pl, et d'après le compte du manifeste, qui
        doivent s'accorder. Les signalements de données (INV-N1, N2, N3, ID3) n'empêchent pas le chargement ;
      - un K dont un appui compilé ne cite pas une relation `attestee` et non contestée, sur des jugements recevables, ou un
        postulat complet du K nommé (INV-C3 revérifié) ;
      - un mode inconnu : `version/1` prend le mode et l'usage dans le manifeste, jamais dans le code.
    Il ne se charge jamais en silence : un appel sans K chargé est une erreur (`charger/1`, ou la variable d'environnement
    OEDIPAMAAS_K_DOSSIER).

    MODE INTÉRIMAIRE `attestees_seules` (§ 7.1, en attendant que l'interface du noyau sache porter une hypothèse de
    connaissance ; ce mode ne doit jamais rendre une conclusion plus forte que le § 3.4 ne le permet) :
      1. seules les relations de statut effectif `attestee`, non contestées, sur des jugements recevables (INV-Q1), sont des
         appuis visibles du noyau ;
      2. un mot n'est visible que si TOUT son inventaire de sens est attesté (toutes ressources et toutes langues, hormis les
         lexicalisations rejetées). Sinon la clé n'a aucun sens dans `sens/3` : elle est un `mot_retenu_k`, lisible par
         `mot_retenu/4` et `qualification/6`, et ne fonde rien, ni positif ni négatif (plus faible que le § 3.4) ;
      3. les postulats complets du K nommé restent visibles (INV-P1) : exception à « seul l'attesté », car le § 3.4 les rend
         visibles dans le K complet aussi ;
      4. un alias ou une distinction ne sont émis que pour une clé non ambiguë au-delà des individus de K (une clé qui est
         aussi celle d'un lemme d'une ressource importée n'émet rien : `cle_ambigue/3` dit pourquoi) ;
      5. la langue d'une lexicalisation est gardée dans k.pl, mais `sens/3` n'a pas de langue : l'inventaire d'une clé est
         l'union de toutes les langues ;
      6. `version/1` porte le mode, l'usage (`usage(tests)` si un jugement vient d'un relecteur d'essai) et l'empreinte du
         manifeste.

    Ce que le noyau voit :
      - sens(n, Mot, Noeud) : les lexicalisations attestées d'un mot à inventaire complet (le noeud d'un synset de WordNet est
        l'entier de l'édition Prolog : préfixe 1 pour un nom ; tout autre concept reste un identifiant atomique, ex.
        'aat:300375726'), et le mot lui-même (l'égalité), comme dans les K historiques ;
      - sous(Noeud, Parent) : l'inclusion que la règle de passage a admise (l'hyperonymie nominale de WordNet 3.0, hors
        instances) et les postulats complets que le K nommé déclare ; d'un sens vers son lemme (sa lexicalisation attestée) ;
      - inclus(Noeud, Parent) : l'inclusion seulement ; jamais une lexicalisation, une hiérarchie documentaire (`broader`
        de l'AAT), une instance ni une association ;
      - cle_de_nom(Nom, Cle) : la normalisation historique des noms propres (figée pour T1/T2) ;
      - alias(C1, C2), distincts_documentes(C1, C2, Source) : sur des clés de noms (l'interface du noyau n'a pas
        d'identifiants d'individus) ; une égalité de clés ne crée jamais un alias, et deux individus de même clé ne se
        distinguent que sur leurs identifiants (distinction_individus/5).  */
:- module(connaissances_k, [ sens/3, sous/2, inclus/2, cle_de_nom/2, alias/2, distincts_documentes/3, version/1,
                             charger/1, dossier_charge/1,
                             qualification/6, statut_effectif/3, hierarchie_documentaire/2, distinction_individus/5,
                             cle_ambigue/2, cle_ambigue/3, mot_retenu/4, mode/1, usage/1, manifeste/1,
                             provenance_de_inclusion/4
                           ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(format_k).
:- use_module(library(ordsets)).
:- use_module(lire_k).
:- use_module(cles).
:- use_module(commun_k).
:- use_module(valider, [verifier_c3/2]).
:- use_module(compiler, [compiler/3, foncteurs_compiles/1]).
:- use_module(qualifier, [calculer_qualifications/4]).
:- use_module(historique, [verifier_etat_nomme/4]).
:- use_module(cle_noyau, []).

:- dynamic dossier_charge/1, k_version/1, k_mode/1, k_usage/1, k_manifeste/1,
           n_sens/3, n_lemme/3, n_inclus/4, n_alias/2, n_distincts/3, n_sans_appui/6, n_qualif/3, n_hdoc/2,
           n_dist_ind/5, n_ambigue/3, n_retenu/4, cache_cle/2.

% --- le chargement -------------------------------------------------------------------------------------------------------
charger(Dossier) :-
    directory_file_path(Dossier, 'manifeste.pl', FM), directory_file_path(Dossier, 'k.pl', FK),
    directory_file_path(Dossier, 'violations.pl', FV),
    lire_fichier_k(FM, manifeste, Man),
    verifier_manifeste(Man),
    lire_fichier_k(FK, k, Faits),
    lire_fichier_k(FV, violations, Violations),
    k_flux:fichiers_lus(Lus),
    verifier_empreinte(Man, 'k.pl', FK, Lus),

    verifier_empreinte(Man, 'violations.pl', FV, Lus),
    verifier_violations(Man, Violations),
    verifier_mode_et_usage(Man, Faits, Mode, Usage),
    % INV-C3 revérifié : l'empreinte n'est pas une authentification
    verifier_c3(Faits, ViosC3),
    (   ViosC3 == [] -> true
    ;   ViosC3 = [violation(Regle, _, Objet, Detail)|_],
        throw(error(k_lecture(Regle, chargement(Objet), appui_refuse(Detail)), _))
    ),
    % les jugements de k.pl sont ceux de la chaîne d'historique, à l'état que nomme le manifeste (INV-J1)
    verifier_jugements_contre_historique(Man, Faits),
    % la vue du noyau est recalculée par le code même du compilateur : une vue compilée qui diffère est refusée (INV-C3)
    verifier_vue_recalculee(Faits),
    memberchk(empreinte_k(HK), Man),
    retractall(dossier_charge(_)), retractall(k_version(_)), retractall(k_mode(_)), retractall(k_usage(_)),
    retractall(k_manifeste(_)),
    retractall(n_sens(_, _, _)), retractall(n_lemme(_, _, _)), retractall(n_inclus(_, _, _, _)), retractall(n_alias(_, _)),
    retractall(n_distincts(_, _, _)), retractall(n_sans_appui(_, _, _, _, _, _)), retractall(n_qualif(_, _, _)),
    retractall(n_hdoc(_, _)), retractall(n_dist_ind(_, _, _, _, _)), retractall(n_ambigue(_, _, _)),
    retractall(n_retenu(_, _, _, _)), retractall(cache_cle(_, _)),
    version_de_k(HK, Mode, Usage, V),
    assertz(k_version(V)), assertz(k_mode(Mode)), assertz(k_usage(Usage)), assertz(k_manifeste(Man)),
    forall(member(F, Faits), poser(F)),
    assertz(dossier_charge(Dossier)).

% le manifeste doit être celui de sa propre empreinte
verifier_manifeste(Man) :-
    (   append(Avant, [empreinte_k(H)], Man)
    ->  empreinte_terme(Avant, H1),
        (   H1 == H -> true
        ;   throw(error(k_lecture('INV-R2', manifeste, empreinte_k_differente), _))
        )
    ;   throw(error(k_lecture('INV-R2', manifeste, empreinte_k_absente), _))
    ).

verifier_empreinte(Man, Nom, Fichier, Lus) :-
    (   memberchk(sortie(Nom, ShaAttendue, _), Man) -> true
    ;   throw(error(k_lecture('INV-R2', manifeste, sortie_absente(Nom)), _))
    ),
    memberchk(fichier_lu(Fichier, ShaLue, _), Lus),
    (   ShaLue == ShaAttendue -> true
    ;   throw(error(k_lecture('INV-R2', fichier(Fichier), empreinte_differente_du_manifeste(ShaAttendue, ShaLue)), _))
    ).

% un K qui a une violation primaire ou dérivée n'est pas chargeable ; le compte du manifeste et violations.pl s'accordent
verifier_violations(Man, Violations) :-
    (   memberchk(violations(P, D, S), Man) -> true
    ;   throw(error(k_lecture('INV-R2', manifeste, compte_des_violations_absent), _))
    ),
    aggregate_all(count, member(violation(_, primaire, _, _), Violations), P1),
    aggregate_all(count, ( member(violation(_, N, _, _), Violations), N = derivee(_, _) ), D1),
    aggregate_all(count, member(violation(_, signalement, _, _), Violations), S1),
    (   ( P, D, S ) == ( P1, D1, S1 ) -> true
    ;   throw(error(k_lecture('INV-R2', violations, compte_different_du_manifeste(manifeste(P, D, S), fichier(P1, D1, S1))), _))
    ),
    (   P1 + D1 =:= 0 -> true
    ;   throw(error(k_lecture('INV-C3', violations, k_non_chargeable(primaires(P1), derivees(D1))), _))
    ).

verifier_mode_et_usage(Man, Faits, Mode, Usage) :-
    (   memberchk(mode(Mode), Man) -> true ; throw(error(k_lecture('INV-C3', manifeste, mode_absent), _)) ),
    modes_connus(Ms),
    (   memberchk(Mode, Ms) -> true ; throw(error(k_lecture('INV-C3', manifeste, mode_inconnu(Mode)), _)) ),
    (   memberchk(mode_k(M2), Faits), M2 == Mode -> true
    ;   throw(error(k_lecture('INV-C3', k, mode_de_k_different_du_manifeste(Mode)), _))
    ),
    (   memberchk(usage(Usage), Man) -> true ; throw(error(k_lecture('INV-C3', manifeste, usage_absent), _)) ),
    usages_connus(Us),
    (   memberchk(Usage, Us) -> true ; throw(error(k_lecture('INV-C3', manifeste, usage_inconnu(Usage)), _)) ).

%!  verifier_jugements_contre_historique(+Manifeste, +Faits)
%   Un jugement de k.pl absent de la chaîne d'historique, ou différent, est refusé : sans cela, un jugement forgé, dont les
%   qualifications et la vue sont recalculées, passerait. Une sortie dont la configuration n'a pas d'historique (`historique(aucun,
%   Raison)`, configurations d'essai) le dit au manifeste ; un manifeste qui ne dit ni l'un ni l'autre est refusé.
verifier_jugements_contre_historique(Man, Faits) :-
    (   memberchk(historique(Fichier, Etat, N), Man)
    ->  verifier_etat_nomme(Fichier, Etat, N, Blocs),
        findall(J, ( member(ajout(I, _, Js, _), Blocs), I =< N, member(J, Js) ), Chaine0), sort(Chaine0, Chaine),
        include(est_jugement_k, Faits, Jk),
        forall(member(J, Jk),
               (   ord_memberchk(J, Chaine) -> true
               ;   J = jugement(Id, _, _, _, _, _, _, _, _, _),
                   refus_c3_j1(Id) ))
    ;   memberchk(historique_aucun(_), Man) -> true
    ;   throw(error(k_lecture('INV-J1', manifeste, historique_ni_declare_ni_ecarte), _))
    ).

est_jugement_k(jugement(_, _, _, _, _, _, _, _, _, _)).
refus_c3_j1(Id) :- throw(error(k_lecture('INV-J1', chargement(jugement(Id)), jugement_absent_de_la_chaine_d_historique_ou_different), _)).

%!  verifier_vue_recalculee(+Faits)
%   Les clés (depuis les formes d'origine), les inventaires et les mots retenus, les appuis visibles, les alias : tout ce que le
%   compilateur déduit des termes de k.pl est recalculé, et comparé à ce que k.pl en dit. Les qualifications le sont d'abord, par
%   le code du qualifier : un statut effectif que ses jugements ne donnent pas est refusé.
verifier_vue_recalculee(Faits) :-
    (   findall(P, member(pivot_k(P), Faits), [Pivot]) -> true ; refus_c3(vue_recalculee, pivot_k_absent_ou_multiple) ),
    (   findall(E, member(familles_editoriales_k(E), Faits), [Editoriales]) -> true ; refus_c3(vue_recalculee, familles_editoriales_k_absentes_ou_multiples) ),
    (   include(est_k_nomme, Faits, [KNomme]) -> true
    ;   refus_c3(vue_recalculee, k_nomme_absent_ou_multiple) ),
    KNomme = k_nomme(_, _, _, _, Perimetre, _),
    % 1. les qualifications
    include(est_qualification, Faits, QsLues0), sort(QsLues0, QsLues),
    calculer_qualifications(Faits, Perimetre, Editoriales, QsCalc0), sort(QsCalc0, QsCalc),
    (   QsLues == QsCalc -> true
    ;   difference_k(QsLues, QsCalc, Manque, EnPlus),
        refus_c3(vue_recalculee, qualifications_recalculees_differentes(manque(Manque), en_plus(EnPlus))) ),
    % 2. la vue compilée
    foncteurs_compiles(Fs),
    exclude(est_compile(Fs), Faits, Entrees),
    include(est_compile(Fs), Faits, Lus0), sort(Lus0, Lus),
    compiler([config(pivot, Pivot), KNomme], Entrees, Calc0), sort(Calc0, Calc),
    (   Lus == Calc -> true
    ;   difference_k(Lus, Calc, Manque2, EnPlus2),
        refus_c3(vue_recalculee, vue_compilee_differente(en_trop_dans_k(Manque2), absents_de_k(EnPlus2))) ).

% des prédicats nommés, non des lambdas yall (voir qualifier.pl : le sens d'une lambda dépend de l'ordre de chargement de yall)
est_k_nomme(k_nomme(_, _, _, _, _, _)).
est_qualification(qualification(_, _, _, _, _)).
est_compile(Fs, T) :- functor(T, N, A), memberchk(N/A, Fs).

difference_k(A, B, SeulA, SeulB) :-
    ord_subtract(A, B, SA), ord_subtract(B, A, SB),
    length(SA, NA), length(SB, NB), premiers(SA, 3, PA), premiers(SB, 3, PB),
    SeulA = NA-PA, SeulB = NB-PB.
premiers(L, N, P) :- length(P, N), append(P, _, L), !.
premiers(L, _, L).

refus_c3(Objet, Detail) :- throw(error(k_lecture('INV-C3', chargement(Objet), Detail), _)).

poser(lexicalisation_k(C, Cat, Cle, Forme, _, _, _)) :- !,
    noeud(C, N),
    (   n_sens(Cle, Cat, N) -> true ; assertz(n_sens(Cle, Cat, N)) ),
    (   n_lemme(N, Cat, Forme) -> true ; assertz(n_lemme(N, Cat, Forme)) ).
poser(mot_retenu_k(Cat, Cle, Att, Non)) :- !, assertz(n_retenu(Cat, Cle, Att, Non)).
poser(inclusion_k(A, B, Regle, Rel, Prov)) :- !,
    noeud(A, NA), noeud(B, NB), assertz(n_inclus(NA, NB, Regle, Rel-Prov)).
poser(alias_k(C1, C2, _, _, _)) :- !, assertz(n_alias(C1, C2)).
poser(distincts_k(C1, C2, Src, _, _)) :- !, assertz(n_distincts(C1, C2, Src)).
poser(sans_appui_k(R, E, A, S, Et, N)) :- !, assertz(n_sans_appui(R, E, A, S, Et, N)).
poser(qualification(R, S, E, _, _)) :- !, assertz(n_qualif(R, S, E)).
poser(hierarchie_documentaire_k(E, P, _, _)) :- !, assertz(n_hdoc(E, P)).
poser(distinction_individus_k(A, B, S, R, P)) :- !, assertz(n_dist_ind(A, B, S, R, P)).
poser(cle_ambigue_k(C, Is, Ca)) :- !, assertz(n_ambigue(C, Is, Ca)).
poser(_).

% le noeud du noyau : l'entier de l'édition Prolog pour un synset de WordNet, l'identifiant atomique sinon
noeud(C, N) :- ( noeud_wn(C, N0) -> N = N0 ; N = C ).

ensure :-
    (   dossier_charge(_) -> true
    ;   getenv('OEDIPAMAAS_K_DOSSIER', D) -> charger(D)
    ;   throw(error(existence_error(connaissances_k, 'aucun K charge : charger/1 ou OEDIPAMAAS_K_DOSSIER'), _))
    ).

% --- l'interface du noyau (docs/NOYAU.md, § 2) ---------------------------------------------------------------------------
% un mot désigne lui-même (l'égalité des K historiques) ; il désigne les sens que K lui connaît (lexicalisations attestées)
% seulement si TOUT son inventaire de sens est attesté : un mot retenu (mot_retenu_k) n'a que l'égalité
sens(_, W, W) :- atom(W).
sens(Cat, W, S) :-
    atom(W), ensure,
    cles_du_mot(W, Cles),
    \+ ( member(Cle, Cles), n_retenu(Cat, Cle, _, _) ),
    member(Cle, Cles),
    n_sens(Cle, Cat, S).

cles_du_mot(W, Cles) :-
    (   cache_cle(W, Cs) -> Cles = Cs
    ;   cle_recherche(W, K1),
        atomic_list_concat(Ps, '_', W), atomic_list_concat(Ps, ' ', W2),
        atomic_list_concat(Qs, '-', W), atomic_list_concat(Qs, ' ', W3),
        findall(K, ( member(X, [W2, W3]), X \== W, cle_recherche(X, K) ), Ks),
        sort([K1|Ks], Cles), assertz(cache_cle(W, Cles))
    ).

sous(S, P) :- ensure, n_inclus(S, P, _, _).
sous(S, W) :- ensure, n_lemme(S, _, F), ( W = F ; cle_recherche(F, K), K \== F, W = K ).

inclus(S, P) :- ensure, n_inclus(S, P, _, _).

% la clé du noyau pour un nom propre : la normalisation historique, figée (§ 4)
cle_de_nom(Nom, C) :- cle_noyau:cle_de_nom(Nom, C).

alias(C1, C2) :- ensure, n_alias(C1, C2).
distincts_documentes(C1, C2, Src) :- ensure, n_distincts(C1, C2, Src).

version(V) :- ensure, k_version(V).

% --- hors de l'interface du noyau : la qualification et la trace ---------------------------------------------------------------
%!  qualification(?Relation, ?Espece, ?Arguments, ?Statut, ?Etat, ?Nature)
%   Ce que K sait d'une relation qui n'est pas un appui : proposée (connaissance_non_attestee), contestée
%   (connaissance_contestee) ou rejetée (rejet). Invisible du raisonnement dans le mode attestees_seules.
qualification(R, E, A, S, Et, N) :- ensure, n_sans_appui(R, E, A, S, Et, N).
statut_effectif(R, S, Et) :- ensure, n_qualif(R, S, Et).
hierarchie_documentaire(E, P) :- ensure, n_hdoc(E, P).
distinction_individus(A, B, S, R, P) :- ensure, n_dist_ind(A, B, S, R, P).
cle_ambigue(C, Is) :- ensure, n_ambigue(C, Is, _).
cle_ambigue(C, Is, Causes) :- ensure, n_ambigue(C, Is, Causes).
%!  mot_retenu(?Categorie, ?Cle, ?SensAttestes, ?SensNonAttestes)
%   Un mot à l'inventaire de sens incomplet : aucun sens visible du noyau (§ 7.1, règle 2).
mot_retenu(Cat, Cle, Att, Non) :- ensure, n_retenu(Cat, Cle, Att, Non).
mode(M) :- ensure, k_mode(M).
usage(U) :- ensure, k_usage(U).
manifeste(M) :- ensure, k_manifeste(M).
provenance_de_inclusion(A, B, Regle, Rel-Prov) :- ensure, n_inclus(A, B, Regle, Rel-Prov).
