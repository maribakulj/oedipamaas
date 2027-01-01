:- encoding(utf8).
/*  Le module de connaissances du noyau 0.4 pour K compilé (docs/NOYAU_0_4.md, § 1 ; docs/SPECIFICATION_K.md, § 7.1) :

        K:sens/4, K:retenu/3, K:lexique_partiel/1, K:concept/1, K:sous/2, K:inclus/2, K:exhaustif/1, K:fondement/2, K:perimetre/1, K:version/1,
        K:cle_de_nom/2 (recherche de candidats seulement), K:designe/3, K:alias/2 (identifiants), K:distincts/3 (tranche 2 : ils remplacent alias/2 et
        distincts_documentes/3 sur des clés)

    K:rang_relation/2 (docs/PIVOT_SENS_A_SENS.md, § 3 bis) est hors de cette interface : ni le noyau ni le vérificateur ne le lisent,
    seule la sortie le lit.

    CHARGEMENT. `charger/1` lit la sortie de oedipamaas/k/construire.pl (manifeste.pl, k.pl, violations.pl) avec la lecture
    sûre de lire_k.pl : aucun `consult`, aucune directive, une liste de foncteurs et d'arités. Il REFUSE (erreur de lecture,
    code 2 de la commande) :
      - une sortie dont les empreintes (k.pl, violations.pl) ne sont pas celles du manifeste, ou dont le manifeste n'est pas
        celui de sa propre empreinte (l'empreinte protège contre une altération incohérente, pas contre une altération
        recalculée : c'est pourquoi ce qui suit est revérifié) ;
      - un K qui a une violation primaire ou dérivée (§ 6.3) : d'après violations.pl, et d'après le compte du manifeste, qui
        doivent s'accorder. Les signalements de données (INV-N1, N2, N3, ID3) n'empêchent pas le chargement ;
      - un K dont un appui compilé ne cite pas une relation `attestee` et non contestée, sur des jugements recevables, ou un
        postulat complet du K nommé (INV-C3 revérifié), ou qui contredit INV-X1 ou INV-X2 ;
      - un K dont l'interface viole INV-K1 (fondement/2 total et fonctionnel), INV-K2 (inclus => sous) ou INV-K3 (nœud et mot
        à sens), contrôlés sur l'interface chargée (commun_k:controler_interface/3) ;
      - un mode inconnu : `version/1` prend le mode, le périmètre et l'usage dans le manifeste et le K nommé, jamais dans le code.
    Il ne se charge jamais en silence : un appel sans K chargé est une erreur (`charger/1`, ou la variable d'environnement
    OEDIPAMAAS_K_DOSSIER).

    Ce que le noyau voit (sens/4 ne rend JAMAIS le mot lui-même : le repli D20 est fait par le noyau) :
      - sens(L, Cat, Mot, N) : dans la langue L, les sens du mot ; K calcule la clé de recherche ; un nœud est l'entier de
        l'édition Prolog d'un synset de WordNet, un identifiant atomique sinon ('aat:300375726'), ou `ouvert(Id)` (mode `complet`
        seulement). Mode `attestees_seules` : un (langue, catégorie, clé) dont un sens n'est pas certain est un mot
        retenu (lisible par `mot_retenu/5`) : il garde ses sens attestés et ceux que fonde un postulat, et perd les autres (point 10) ;
        inventaires par langue (E1) ;
      - retenu(L, Cat, Mot) : dans la langue L, des sens de Mot existent dans les ressources mais ne sont pas visibles dans ce mode
        (point 9 des corrections de l'orchestrateur) ; K calcule lui-même la clé, comme pour sens/4. Définie pour chaque (langue,
        catégorie, clé) retenu en `attestees_seules` ; vide en `complet`. Un mot retenu n'a aucun exhaustif/1, et ses sens/4 visibles sont tous certains (INV-K4, point 10) ;
      - lexique_partiel(L) : dans la langue L, un mot sans sens/4 peut avoir des sens dans des ressources hors du périmètre de K (point 13 des
        corrections de l'orchestrateur) ; déclarée pour chaque langue que le noyau traite (protocole:langues/1), même sans fait dans K, par un K compilé dont le
        périmètre n'est pas l'intégralité de ses ressources (la configuration le dit : config(perimetre_restreint, true)), jamais pour une autre langue (INV-K6) ; vide sinon. Le noyau traite alors
        le repli D20 d'un mot sans sens/4 comme celui d'un mot retenu : il n'est pas exhaustif ;
      - concept(N) : les nœuds ; sous(A, B) = inclus(A, B) : la lexicalisation n'est plus un pas ;
      - exhaustif(sens(L, Cat, Mot)) : uniquement d'une source déclarée (relation `exhaustivite`, postulat, règle d'exhaustivité) ;
      - fondement(Fait, F) : exactement un fondement par fait visible (attestee/1, postulat/2, hypothese/3) ; `attestees_seules`
        ne rend jamais d'hypothèse ;
      - cle_de_nom : la clé du noyau d'un nom, pour chercher des candidats ; designe(L, Cle, I) : dans L, Cle est un nom de l'individu I (tiré de `individu/3`,
        pour chaque langue du K nommé) ; alias(I1, I2), distincts(I1, I2, Src) : sur des identifiants, attestés seulement ; chacun a son fondement/2. Aucun
        exhaustif(designe(L, Cle)) n'est compilé (aucune source déclarée : NOYAU_0_4.md, § 6).  */
:- module(connaissances_k, [ sens/4, retenu/3, lexique_partiel/1, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1,
                             cle_de_nom/2, designe/3, alias/2, distincts/3, version/1,
                             charger/1, dossier_charge/1,
                             qualification/6, statut_effectif/3, hierarchie_documentaire/2, distinction_individus/5,
                             cle_ambigue/2, cle_ambigue/3, mot_retenu/5, mode/1, usage/1, manifeste/1,
                             provenance_de_inclusion/4, rang_relation/2, cles_de_recherche/4
                           ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(format_k).
:- use_module(library(ordsets)).
:- use_module(lire_k).
:- use_module(cles).
:- use_module(commun_k).
:- use_module(valider, [verifier_c3_termes_lus/2]).
:- use_module(compiler, [compiler/3, foncteurs_compiles/1]).
:- use_module(qualifier, [calculer_qualifications/4]).
:- use_module(historique, [verifier_etat_nomme/4]).
:- use_module(cle_noyau, []).

:- dynamic dossier_charge/1, k_version/1, k_mode/1, k_usage/1, k_manifeste/1,
           k_perimetre/1, n_sens/4, n_concept/1, n_inclus/4, n_designe/3, n_exhd/2, n_alias/2, n_distincts/3, n_sans_appui/6, n_qualif/3, n_hdoc/2,
           n_dist_ind/5, n_ambigue/3, n_retenu/5, n_exh/3, n_fond/2, n_lexique_partiel/1, n_rang/2.

% Le mémo des clés d'un mot (cles_du_mot/2) est rempli à la demande, pendant les requêtes : il vit dans un module à part,
% pas dans celui de K. Le noyau tient la génération de chaque prédicat du module de K pour sa signature (satisfaction.pl,
% signature_k/2 : une table de session n'est valable que pour la signature où elle a été calculée) ; un mémo qui y
% serait écrit changerait cette signature à chaque mot nouveau et viderait les tables à chaque document.
:- dynamic connaissances_k_memo:cache_cle/2.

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
    % INV-C3 revérifié : l'empreinte n'est pas une authentification. Faits vient de lire_fichier_k(FK, k, Faits), qui a contrôlé chaque terme contre
    % le schéma k (INV-C2) : le contrôle de schéma n'est pas refait (valider:verifier_c3_termes_lus/2 en donne la preuve).
    garbage_collect,
    verifier_c3_termes_lus(Faits, ViosC3),
    % les termes rangés pour le contrôle ne sont plus lus : ils sont rendus avant le recalcul de la vue (l'index hyper_ab reste)
    valider:liberer_termes,
    garbage_collect_clauses,
    garbage_collect,
    (   ViosC3 == [] -> true
    ;   ViosC3 = [violation(Regle, _, Objet, Detail)|_],
        throw(error(k_lecture(Regle, chargement(Objet), appui_refuse(Detail)), _))
    ),
    % les jugements de k.pl sont ceux de la chaîne d'historique, à l'état que nomme le manifeste (INV-J1)
    verifier_jugements_contre_historique(Man, Faits),
    % la vue du noyau est recalculée par le code même du compilateur : une vue compilée qui diffère est refusée (INV-C3)
    verifier_vue_recalculee(Faits),
    garbage_collect,
    memberchk(empreinte_k(HK), Man),
    retractall(dossier_charge(_)), retractall(k_version(_)), retractall(k_mode(_)), retractall(k_usage(_)),
    retractall(k_manifeste(_)),
    retractall(k_perimetre(_)), retractall(n_sens(_, _, _, _)), retractall(n_concept(_)), retractall(n_exh(_, _, _)), retractall(n_fond(_, _)),
    retractall(n_inclus(_, _, _, _)), retractall(n_designe(_, _, _)), retractall(n_exhd(_, _)), retractall(n_alias(_, _)),
    retractall(n_distincts(_, _, _)), retractall(n_sans_appui(_, _, _, _, _, _)), retractall(n_qualif(_, _, _)),
    retractall(n_hdoc(_, _)), retractall(n_dist_ind(_, _, _, _, _)), retractall(n_ambigue(_, _, _)),
    retractall(n_retenu(_, _, _, _, _)), retractall(n_lexique_partiel(_)), retractall(n_rang(_, _)),
    retractall(connaissances_k_memo:cache_cle(_, _)),
    memberchk(k_nomme(NomK, _, _, _, Perimetre, _), Faits),
    version_de_k(NomK, HK, Mode, Perimetre, Usage, V),
    assertz(k_perimetre(Perimetre)),
    assertz(k_version(V)), assertz(k_mode(Mode)), assertz(k_usage(Usage)), assertz(k_manifeste(Man)),
    forall(member(F, Faits), poser(F)),
    assertz(dossier_charge(Dossier)),
    % INV-K1, INV-K2, INV-K3 sur l'interface chargée
    (   controler_interface_chargee(Vios) -> true ; Vios = [] ),
    (   Vios == [] -> true
    ;   Vios = [violation(Regle, _, Objet, Detail)|_],
        retractall(dossier_charge(_)),
        throw(error(k_lecture(Regle, chargement(Objet), Detail), _))
    ),
    % les piles et le tas de la lecture et du recalcul sont rendus au système (sur le K Iconclass : pic de 6,6 Go sans ramasse-miettes entre les étapes)
    trim_stacks, garbage_collect, trim_heap.

controler_interface_chargee(Vios) :-
    findall(L-Cat-Cle, ( n_sens(L, Cat, Cle, _) ; n_retenu(L, Cat, Cle, _, _) ; n_exh(L, Cat, Cle) ), Ms0), sort(Ms0, Mots),
    controler_interface(connaissances_k, Mots, Vios).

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
    (   findall(B, member(perimetre_restreint_k(B), Faits), [Restreint]) -> true ; refus_c3(vue_recalculee, perimetre_restreint_k_absent_ou_multiple) ),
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
    compiler([config(pivot, Pivot), config(perimetre_restreint, Restreint), KNomme], Entrees, Calc0), sort(Calc0, Calc),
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

poser(lexicalisation_k(C, Cat, Cle, _, L, _, _)) :- !,
    noeud(C, N), poser_noeud(N),
    (   n_sens(L, Cat, Cle, N) -> true ; assertz(n_sens(L, Cat, Cle, N)) ).
poser(ouvert_k(L, Cat, Cle, Id, _, _)) :- !,
    poser_noeud(ouvert(Id)),
    (   n_sens(L, Cat, Cle, ouvert(Id)) -> true ; assertz(n_sens(L, Cat, Cle, ouvert(Id))) ).
poser(mot_retenu_k(L, Cat, Cle, Att, Non)) :- !, assertz(n_retenu(L, Cat, Cle, Att, Non)).
poser(lexique_partiel_k(L)) :- !, ( n_lexique_partiel(L) -> true ; assertz(n_lexique_partiel(L)) ).
poser(exhaustif_k(L, Cat, Cle, _)) :- !,
    (   n_exh(L, Cat, Cle) -> true ; assertz(n_exh(L, Cat, Cle)) ).
poser(fondement_k(Fait, F)) :- !, fait_du_noyau(Fait, Fait1), assertz(n_fond(Fait1, F)).
poser(inclusion_k(A, B, Regle, Rel, Prov)) :- !,
    noeud(A, NA), noeud(B, NB), poser_noeud(NA), poser_noeud(NB), assertz(n_inclus(NA, NB, Regle, Rel-Prov)).
poser(exhaustif_designe_k(L, C, _)) :- !, ( n_exhd(L, C) -> true ; assertz(n_exhd(L, C)) ).
poser(designe_k(L, C, I, _)) :- !, ( n_designe(L, C, I) -> true ; assertz(n_designe(L, C, I)) ).
poser(alias_k(I1, I2, _, _, _)) :- !, ( n_alias(I1, I2) -> true ; assertz(n_alias(I1, I2)) ).
poser(distincts_k(I1, I2, Src, _, _)) :- !, ( n_distincts(I1, I2, Src) -> true ; assertz(n_distincts(I1, I2, Src)) ).
poser(sans_appui_k(R, E, A, S, Et, N)) :- !, assertz(n_sans_appui(R, E, A, S, Et, N)).
poser(qualification(R, S, E, _, _)) :- !, assertz(n_qualif(R, S, E)).
poser(hierarchie_documentaire_k(E, P, _, _)) :- !, assertz(n_hdoc(E, P)).
poser(distinction_individus_k(A, B, S, R, P)) :- !, assertz(n_dist_ind(A, B, S, R, P)).
poser(cle_ambigue_k(C, Is, Ca)) :- !, assertz(n_ambigue(C, Is, Ca)).
poser(rang_relation(R, N)) :- !, assertz(n_rang(R, N)).
poser(_).

poser_noeud(N) :- ( n_concept(N) -> true ; assertz(n_concept(N)) ).

% un fait compilé, dont les nœuds sont ceux du noyau
fait_du_noyau(sens(L, Cat, Cle, C), sens(L, Cat, Cle, N)) :- !, noeud(C, N).
fait_du_noyau(inclus(A, B), inclus(NA, NB)) :- !, noeud(A, NA), noeud(B, NB).
fait_du_noyau(F, F).

% le noeud du noyau : l'entier de l'édition Prolog pour un synset de WordNet, l'identifiant atomique sinon
noeud(C, N) :- ( C = ouvert(_) -> N = C ; noeud_wn(C, N0) -> N = N0 ; N = C ).

ensure :-
    (   dossier_charge(_) -> true
    ;   getenv('OEDIPAMAAS_K_DOSSIER', D) -> charger(D)
    ;   throw(error(existence_error(connaissances_k, 'aucun K charge : charger/1 ou OEDIPAMAAS_K_DOSSIER'), _))
    ).

% --- le repli des variantes d'orthographe françaises (k_cles:variantes_fr/2) -------------------------------------------------
%!  cles_de_recherche(+Langue, +Categorie, +Mot, -Cles)
%   Les clés sous lesquelles les sens de Mot se lisent, pour sens/4, retenu/3 et fondement(sens(…)) : les clés du mot
%   (cles_du_mot/2), sauf si TOUTES ces conditions tiennent : la langue est le français ; l'option OEDIPAMAAS_VARIANTES_FR est
%   active ; aucune clé du mot n'a de sens dans cette langue et cette catégorie (un sens visible ou ouvert, un sens retenu, ni un
%   inventaire déclaré complet) ; au moins une variante existe. Les clés sont alors les variantes. C'est un repli, jamais une
%   addition : un mot qui a un sens n'acquiert rien. exhaustif/1 ne lit PAS les variantes : un sens trouvé par le repli n'est
%   jamais un inventaire complet.
%   La trace : le fondement d'un lien trouvé est celui de la relation de K (un lien non attesté le reste) ; sa provenance cite la
%   relation (rel:…), dont le fait lexicalisation_k porte la clé trouvée (« sœur » pour le mot « soeur ») ; un sens ouvert la
%   porte dans son identifiant.
cles_de_recherche(L, Cat, W, Cles) :-
    ensure, cles_du_mot(W, C0),
    (   L == fr, variantes_fr_actives, \+ cle_connue(Cat, C0), variantes_des_cles(C0, Vs), Vs \== []
    ->  Cles = Vs
    ;   Cles = C0
    ).
cle_connue(Cat, Cles) :-
    member(Cle, Cles),
    ( n_sens(fr, Cat, Cle, _) ; n_retenu(fr, Cat, Cle, _, _) ; n_exh(fr, Cat, Cle) ), !.
variantes_des_cles(Cles, Vs) :-
    findall(V, ( member(Cle, Cles), variantes_fr(Cle, Vs1), member(V, Vs1) ), Vs0),
    sort(Vs0, Vs2), ord_subtract(Vs2, Cles, Vs).

% --- l'interface du noyau (docs/NOYAU_0_4.md, § 1.1) ---------------------------------------------------------------------
% sens/4 ne rend jamais le mot lui-même ; un (langue, catégorie, clé) retenu ne garde que ses sens certains (point 10 ; les autres ne sont pas
% compilés : mot_retenu/5 les nomme)
sens(L, Cat, W, S) :-
    atom(W), ensure,
    langue_categorie(L, Cat),
    cles_de_recherche(L, Cat, W, Cles),
    findall(N, ( member(Cle, Cles), n_sens(L, Cat, Cle, N) ), Ns0), sort(Ns0, Ns),
    member(S, Ns).

% retenu(L, Cat, W) : dans la langue L, des sens de W existent dans les ressources mais ne sont pas visibles dans ce mode ; vide hors
% `attestees_seules` (aucun mot_retenu_k n'est compilé) ; la clé est calculée par K, comme pour sens/4 ; le mot lui-même (atome) est
% donné, comme pour sens/4 et exhaustif/1
retenu(L, Cat, W) :-
    atom(W), ensure,
    (   nonvar(L), nonvar(Cat) -> true
    ;   findall(L0-C0, n_retenu(L0, C0, _, _, _), Ps0), sort(Ps0, Ps), member(L-Cat, Ps)
    ),
    \+ \+ ( cles_de_recherche(L, Cat, W, Cles), member(Cle, Cles), n_retenu(L, Cat, Cle, _, _) ).

% lexique_partiel(L) : dans la langue L, un mot sans sens/4 peut avoir des sens dans des ressources hors du périmètre de K (point 13) ; compilé pour chaque
% langue de K quand sa configuration déclare un périmètre restreint (lexique_partiel_k/1), sinon aucune clause : vide
lexique_partiel(L) :- ensure, n_lexique_partiel(L).

concept(N) :- ensure, n_concept(N).

% une langue ou une catégorie non liée s'énumère (les findall internes ne lient pas leurs variables libres)
langue_categorie(L, Cat) :-
    (   nonvar(L), nonvar(Cat) -> true
    ;   findall(L0-C0, n_sens(L0, C0, _, _), Ps0), sort(Ps0, Ps), member(L-Cat, Ps)
    ).

exhaustif(sens(L, Cat, W)) :-
    atom(W), ensure,
    langue_categorie(L, Cat),
    cles_du_mot(W, Cles),
    member(Cle, Cles), n_exh(L, Cat, Cle), !.

% exhaustif(designe(L, Cle)) : l'ensemble des individus de Dom(L, Cle) est complet (§ 6, P5) ; d'une source déclarée seulement (relation `exhaustivite_designation`
% ou postulat du K nommé, jamais l'importation) ; aucune n'est déclarée à ce jour
exhaustif(designe(L, C)) :- ensure, n_exhd(L, C).

%!  fondement(+Fait, -Fondement)  exactement une solution pour un fait visible ; échoue sinon
fondement(sens(L, Cat, W, N), F) :- !,
    ensure, atom(W), langue_categorie(L, Cat), cles_de_recherche(L, Cat, W, Cles),
    findall(F1, ( member(Cle, Cles), n_fond(sens(L, Cat, Cle, N), F1) ), Fs0), sort(Fs0, Fs), fusion_fondements(Fs, F).
fondement(exhaustif(sens(L, Cat, W)), F) :- !,
    ensure, atom(W), langue_categorie(L, Cat), cles_du_mot(W, Cles),
    findall(F1, ( member(Cle, Cles), n_fond(exhaustif(sens(L, Cat, Cle)), F1) ), Fs0), sort(Fs0, Fs), fusion_fondements(Fs, F).
fondement(exhaustif(designe(L, C)), F) :- !, ensure, n_fond(exhaustif(designe(L, C)), F).
fondement(designe(L, C, I), F) :- !, ensure, n_fond(designe(L, C, I), F).
fondement(alias(I1, I2), F) :- !, ensure, n_fond(alias(I1, I2), F).
fondement(distincts(I1, I2, S), F) :- !, ensure, n_fond(distincts(I1, I2, S), F).
fondement(inclus(A, B), F) :- !, ensure, findall(F1, n_fond(inclus(A, B), F1), Fs0), sort(Fs0, Fs), member(F, Fs).

perimetre(P) :- ensure, k_perimetre(P).

% un mot qui a plusieurs clés de recherche (« sea-monsters », « sea monsters ») : le fait est porté par plusieurs relations ; la règle du § 1.2
% s'applique encore : attestee si l'une l'atteste et qu'aucune n'est contestée ; contestée si l'une l'est ; sinon non attestée ; un postulat prime
% sur une hypothèse, et l'attestation sur le postulat (le postulat ne vaut que faute d'attestation)
fusion_fondements([F], F) :- !.
fusion_fondements(Fs, F) :-
    findall(P, ( member(Fo, Fs), prov_de(Fo, P) ), Ps), fusion_prov(Ps, Prov),
    (   \+ ( member(hypothese(connaissance_contestee, _, _), Fs) ), memberchk(attestee(_), Fs) -> F = attestee(Prov)
    ;   member(postulat(Id, _), Fs), \+ memberchk(hypothese(connaissance_contestee, _, _), Fs) -> F = postulat(Id, Prov)
    ;   member(hypothese(connaissance_contestee, _, C), Fs) -> F = hypothese(connaissance_contestee, Prov, C)
    ;   member(hypothese(N, _, C), Fs) -> F = hypothese(N, Prov, C)
    ).
prov_de(attestee(P), P).
prov_de(postulat(_, P), P).
prov_de(hypothese(_, P, _), P).
fusion_prov(Ps, prov_k(Items, Jugs)) :-
    findall(I, ( member(prov_k(Is, _), Ps), member(I, Is) ), Items0), sort(Items0, Items),
    findall(J, ( member(prov_k(_, Js), Ps), member(J, Js) ), Jugs0), sort(Jugs0, Jugs).

cles_du_mot(W, Cles) :-
    (   connaissances_k_memo:cache_cle(W, Cs) -> Cles = Cs
    ;   cle_recherche(W, K1),
        atomic_list_concat(Ps, '_', W), atomic_list_concat(Ps, ' ', W2),
        atomic_list_concat(Qs, '-', W), atomic_list_concat(Qs, ' ', W3),
        findall(K, ( member(X, [W2, W3]), X \== W, cle_recherche(X, K) ), Ks),
        sort([K1|Ks], Cles), assertz(connaissances_k_memo:cache_cle(W, Cles))
    ).

% sous = inclus dans le K compilé : la lexicalisation n'est plus un pas (E2), et la hiérarchie documentaire n'en est pas un
sous(S, P) :- inclus(S, P).

inclus(S, P) :- ensure, findall(S-P, n_inclus(S, P, _, _), Ps0), sort(Ps0, Ps), member(S-P, Ps).

% la clé du noyau pour un nom propre : la normalisation historique, figée (§ 4)
cle_de_nom(Nom, C) :- cle_noyau:cle_de_nom(Nom, C).

% designe(L, Cle, I) : dans L, Cle est un nom de l'individu I ; alias(I1, I2) : deux identifiants d'un même individu (le noyau les clôt, D33) ;
% distincts(I1, I2, Src) : deux identifiants que la source donne pour deux individus distincts
designe(L, C, I) :- ensure, n_designe(L, C, I).
alias(I1, I2) :- ensure, n_alias(I1, I2).
distincts(I1, I2, Src) :- ensure, n_distincts(I1, I2, Src).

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
%!  mot_retenu(?Langue, ?Categorie, ?Cle, ?SensAttestes, ?SensNonAttestes)
%   Un (langue, catégorie, clé) à l'inventaire de sens incomplet : aucun sens visible du noyau (§ 7.1, règle 2 ; E1).
mot_retenu(L, Cat, Cle, Att, Non) :- ensure, n_retenu(L, Cat, Cle, Att, Non).
mode(M) :- ensure, k_mode(M).
usage(U) :- ensure, k_usage(U).
manifeste(M) :- ensure, k_manifeste(M).
provenance_de_inclusion(A, B, Regle, Rel-Prov) :- ensure, n_inclus(A, B, Regle, Rel-Prov).
%!  rang_relation(?Relation, ?Rang)
%   La relation de lexicalisation Relation est de rang 2 (§ 3 bis) ; une relation sans ce fait est de rang 1.
rang_relation(R, Rang) :- ensure, n_rang(R, Rang).
