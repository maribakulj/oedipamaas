:- encoding(utf8).
/*  K3, valider (docs/SPECIFICATION_K.md, § 6). Cette opération contrôle et rapporte ; elle ne répare rien et n'ignore
    aucune violation.

    valider(+Termes, +Options, -Violations)
      Termes     : tout K construit et compilé (ressource/6, entree/6, concept/5, cle/5, alignement/10, vote/6, relation/6,
                   jugement/10, qualification/5, postulat/6, faits compilés, fichier/5...).
      Options    : historique(Jugements)  les jugements d'une construction antérieure (INV-J1) ;
                   declarees([IdFichier-Sha256])  les empreintes déclarées (INV-R2) ;
                   diffusion(interne|publique)  (INV-L1).
      Violations : une liste triée de violation(Regle, Nature, Objet, Detail) ;
                   Nature : primaire | derivee(Regle0, Objet0) | signalement.

    Les violations primaires et dérivées (§ 6.2) : une violation est dérivée quand l'invariant ne peut pas être évalué, ou
    échoue, parce qu'un objet dont il dépend viole déjà un invariant. Elle est toujours rapportée, et nomme la violation
    primaire dont elle dérive ; la cascade ne dépend jamais des données. Pour M01 (entrée de ressource non déclarée) :
    INV-R1 primaire sur l'entrée, puis INV-A1 et INV-V1 dérivées de celle-ci. Un alignement vers un pivot non déclaré :
    INV-R1 primaire sur la référence au pivot, INV-A1 et INV-A2 en dérivent ; vers un pivot déclaré mais sans la cible :
    INV-A2 primaire.

    Les signalements de données (§ 6.2) : INV-N1, INV-N2, INV-N3 et INV-ID3 décrivent les données sans qu'aucun objet soit
    fautif ; ils ont la nature `signalement`, sont toujours rapportés et comptés, et ne donnent pas, seuls, le code 1.

    Un terme hors du schéma de K est une erreur (code 2), pas une violation (INV-C2).

    Les termes sont rangés dans une base dynamique indexée (module valider_db), et chaque règle l'interroge par ses arguments
    liés : la validation n'est pas quadratique dans le nombre de termes.

    verifier_c3(+Termes, -Violations) : seulement INV-C3 et ce dont il dépend (le chargeur du noyau le revérifie).  */
:- module(valider, [ valider/3, verifier_c3/2, verifier_c3_termes_lus/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(format_k).
:- use_module(cles).
:- use_module(commun_k).
:- use_module(flux).
:- use_module('../socle/protocole', [langues/1]).

valider(Termes, Opts, Violations) :-
    verifier_schema(Termes),
    % la base de clauses va prendre de la mémoire hors des piles : ramasse-miettes d'abord (la pile est laissée à sa taille :
    % la rendre obligerait à la redoubler plus tard, en gardant l'ancienne et la nouvelle ensemble)
    garbage_collect,
    charger_db(Termes),
    option_(historique(Hist), Opts, []),
    option_(declarees(Decl), Opts, []),
    option_(diffusion(Diff), Opts, interne),
    findall(V, regle(Hist, Decl, Diff, V), Vs0),
    sort(Vs0, Violations),
    liberer_db,
    length(Violations, N), compter(valider_violations, N).

verifier_c3(Termes, Violations) :-
    verifier_schema(Termes),
    verifier_c3_termes_lus(Termes, Violations).

%!  verifier_c3_termes_lus(+Termes, -Violations)
%   Comme verifier_c3/2, sans refaire verifier_schema/1 (INV-C2), pour des termes que lire_fichier_k(Fichier, k, Termes) vient de lire
%   (c'est le cas du chargeur : SPECIFICATION_K § 6.3, « le chargeur revérifie INV-C3 »). Précondition : Termes est la liste rendue par
%   lire_fichier_k/3 avec le schéma `k`. Elle couvre exactement les mêmes termes et le même contrôle que verifier_schema/1 :
%   lire_fichier_k/3 -> lire_suite/4 -> lire_un_terme/4 -> lire_terme_valide/4 appelle, pour CHAQUE terme de la liste rendue et avant de
%   l'y mettre, terme_valide(k, T, Err) et refuse (INV-C2) tout Err \== [] ; verifier_schema/1 appelle terme_valide(k, T, Err) sur ces mêmes
%   termes, avec le même refus. terme_valide/3 est pur : il ne dépend que des clauses statiques de schema/3 et de type/2, et le contrôle
%   des types est fait sous \+ (type_ok/2), donc ne lie aucune variable du terme. Il refuse aussi tout terme non clos (`non_clos`, INV-C2),
%   car des types à unification de tête (methode, origine, loc, statut, bool, espece_i) réussiraient sur une variable.
%   La liste n'est pas modifiée entre la lecture et ce contrôle, la copie de nb_setval/2 est égale.
%   Pour tout autre terme, appeler verifier_c3/2.
verifier_c3_termes_lus(Termes, Violations) :-
    charger_db(Termes),
    findall(V, ( c3(V) ; modes(V) ; k1(V) ; k3(V) ; k4(V) ; k5(V) ; k6(V) ; c3_designe(V) ; x1(V) ; x2(V) ), Vs0), sort(Vs0, Violations).

option_(Opt, Opts, Defaut) :- ( memberchk(Opt, Opts) -> true ; Opt =.. [_, Defaut] ).

% INV-C2 : un terme hors de la liste déclarée est une erreur
verifier_schema(Termes) :-
    forall(member(T, Termes),
           (   terme_valide(k, T, Err),
               (   Err == [] -> true
               ;   throw(error(k_lecture('INV-C2', terme(T), Err), _))
               ) )).

% --- la base indexée -----------------------------------------------------------------------------------------------------
% Seuls les foncteurs que les règles interrogent (t/1, directement ou par fait_compile/4) sont rangés dans la base : les autres
% (sens_ouvert_k, sans_appui_k, individus...) ne sont lus par aucune règle, et sur les ressources entières ils font plusieurs
% centaines de milliers de clauses de plus. Un test (tests/plunit/test_k_echelle.pl) compare cette liste aux t(foncteur(...)) du source.
foncteurs_interroges([ ressource/6, licence/5, fichier/5, entree/6, cle/5, concept/5, alignement/10, relation/6, vote/6,
                       qualification/5, jugement/10, postulat/6, k_nomme/6, mode_k/1, mot_retenu_k/5,
                       inclusion_k/5, lexicalisation_k/7, hierarchie_documentaire_k/4, alias_k/5, distincts_k/5, designe_k/4, individu_k/3,
                       distinction_individus_k/5, fondement_k/2, ouvert_k/6, exhaustif_k/4, exhaustif_designe_k/3, lexique_partiel_k/1,
                       perimetre_restreint_k/1, rang_relation/2 ]).

:- dynamic valider_db:hyper_ab/3.

charger_db(Termes) :-
    forall(schema(k, F/A, _), ( functor(M, F, A), dynamic(valider_db:F/A), retractall(valider_db:M) )),
    foncteurs_interroges(Fs),
    forall(( member(T, Termes), functor(T, F, A), memberchk(F/A, Fs) ), assertz(valider_db:T)),
    % index auxiliaire (A, B) -> relation d'hyperonymie lue, pour fondement_d_inclusion_incoherent/3 : t(relation(Rel, hyperonymie, [A, B], ...))
    % avec Rel libre ne s'indexe ni sur le 2e ni sur le 3e argument et parcourait toutes les relations pour chaque inclusion. Même filtre que ce
    % motif, mêmes relations, même ordre (ordre d'assertion = ordre de relation/6).
    retractall(valider_db:hyper_ab(_, _, _)),
    forall(member(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, _), Termes), assertz(valider_db:hyper_ab(A, B, Rel))).

% la base indexée rendue dès que les règles ont tourné (sur les ressources entières, elle fait près de 2 Go de tas, que l'écriture de
% k.pl qui suit n'a plus à partager)
liberer_db :-
    liberer_termes,
    retractall(valider_db:hyper_ab(_, _, _)).

% les termes rangés seuls (l'index hyper_ab, quelques Mo, reste)
liberer_termes :-
    forall(schema(k, F/A, _), ( functor(M, F, A), retractall(valider_db:M) )).

% t(+Motif) : un terme de K qui s'unifie au motif (l'équivalent de member/2 sur la liste, indexé)
t(P) :- call(valider_db:P).

% --- les règles ---------------------------------------------------------------------------------------------------------
regle(Hist, Decl, Diff, V) :-
    (   r1(V) ; r2(Decl, V) ; id1(V) ; id2(V) ; id3(V) ; a1(V) ; a2(V) ; v1(V) ; v2(V)
    ;   q1(V) ; q2(V) ; p1(V) ; j1(Hist, V) ; n1(V) ; n2(V) ; n3(V) ; c1(V) ; c3(V) ; modes(V) ; k1(V) ; k3(V) ; k4(V) ; k5(V) ; k6(V) ; c3_designe(V) ; x1(V) ; x2(V) ; e1(V) ; e2(V)
    ;   l1(Diff, V)
    ;   i10(V)
    ).

v(Regle, Nature, Obj, Detail, violation(Regle, Nature, Obj, Detail)).

% --- INV-R1 ---------------------------------------------------------------------------------------------------------------
% les objets en infraction, primaires : une entrée ou un concept dont la ressource n'est pas déclarée complète, ou la référence
% à une ressource non déclarée (le pivot, ou la source, d'un alignement)
r1_objet(e(R, V, I), Detail) :- t(entree(R, V, I, _, _, _)), r1_defaut(R, V, Detail).
r1_objet(concept(C), Detail) :- t(concept(C, R, V, _, _)), r1_defaut(R, V, Detail).
r1_objet(ressource(R), reference_non_declaree(Role)) :-
    t(alignement(_, Rs, _, E, P, _, _, _, _, _)),
    (   R = P, Role = pivot
    ;   R = Rs, \+ t(entree(Rs, _, E, _, _, _)), Role = source
    ),
    \+ t(ressource(R, _, _, _, _, _)).

r1_defaut(R, V, Detail) :-
    (   \+ t(ressource(R, _, _, _, _, _)) -> Detail = ressource_non_declaree(R)
    ;   t(ressource(R, Vd, _, _, _, _)), Vd \== V -> Detail = version_differente(declaree(Vd), lue(V))
    ;   t(ressource(R, Vd, L, F, _, _)), ( Vd == '' ; L == '' ; F == '' ) -> Detail = ressource_incomplete(R)
    ).

r1(V) :-
    (   r1_objet(Obj, Detail), v('INV-R1', primaire, Obj, Detail, V)
    ;   t(ressource(R, Vd, L, F, _, _)), ( Vd == '' ; L == '' ; F == '' ),
        v('INV-R1', primaire, ressource(R), ressource_incomplete, V)
    ).

r1_primaire(Obj) :- r1_objet(Obj, _).

% --- INV-R2 ---------------------------------------------------------------------------------------------------------------
r2(Decl, V) :-
    (   t(fichier(Id, _, _, Sha, _)), memberchk(Id-Att, Decl), Att \== Sha,
        v('INV-R2', primaire, fichier(Id), empreinte_differente(declaree(Att), lue(Sha)), V)
    ;   t(entree(R, Ve, I, _, prov(F, _, _), _)), \+ t(fichier(F, _, _, _, _)),
        v('INV-R2', primaire, e(R, Ve, I), fichier_de_provenance_inconnu(F), V)
    ).

% --- INV-ID1 / ID2 / ID3 -----------------------------------------------------------------------------------------------
id1(V) :-
    t(entree(R, Ve, '', _, _, _)),
    v('INV-ID1', primaire, e(R, Ve, ''), id_origine_vide, V).

% les entrées de même identité (R-Ve-I), groupées : (R-Ve-I) -> [contenu-IdFichier], pour les seules identités portées par au moins
% deux entrées (INV-ID2 et INV-ID3 ne lisent que celles-là : un groupe d'une entrée n'a ni contenus différents ni occurrence
% au-delà de la première). Les identités répétées sont cherchées d'abord, sur les seules identités ; les contenus (attributs
% compris) ne sont copiés que pour elles, au lieu des millions d'entrées d'un K entier.
groupes_d_entrees(Gs) :-
    findall(R-Ve-I, t(entree(R, Ve, I, _, _, _)), Ids0), msort(Ids0, Ids),
    identites_repetees(Ids, Rep),
    (   Rep == [] -> Gs = []
    ;   findall(Id-true, member(Id, Rep), RP), list_to_assoc(RP, RA),
        findall((R-Ve-I)-(contenu(F, A)-IdF),
                ( t(entree(R, Ve, I, F, prov(IdF, _, _), A)), get_assoc(R-Ve-I, RA, _) ), Ps0),
        keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs)
    ).

% les éléments d'une liste triée qui y figurent au moins deux fois (une fois chacun, dans l'ordre)
identites_repetees([], []).
identites_repetees([X|T], Rep) :- repetees_apres(T, X, Rep).
repetees_apres([], _, []).
repetees_apres([Y|T], X, Rep) :-
    (   Y == X -> Rep = [X|Rep1], sauter_egaux(T, X, T1), identites_repetees(T1, Rep1)
    ;   repetees_apres(T, Y, Rep)
    ).
sauter_egaux([Y|T], X, T1) :- Y == X, !, sauter_egaux(T, X, T1).
sauter_egaux(T, _, T).

id2(V) :-
    groupes_d_entrees(Gs),
    member((R-Ve-I)-Cs, Gs), Cs = [_, _|_],
    findall(C, member(C-_, Cs), Cc), sort(Cc, Cd), Cd = [_, _|_],
    v('INV-ID2', primaire, e(R, Ve, I), contenus_differents(Cd), V).

% INV-ID3 : un doublon exact de la ressource est compté (les occurrences au-delà de la première), par ressource et par fichier ;
% c'est un signalement, jamais une fusion en silence
id3(V) :-
    findall((R-IdF)-1, ( groupes_d_entrees(Gs), member((R-_-_)-Cs, Gs), extras(Cs, IdFs), member(IdF, IdFs) ), E0),
    relations_en_double(RE),
    append(E0, RE, Tous), keysort(Tous, Ts), group_pairs_by_key(Ts, Gr),
    member((R-IdF)-Unites, Gr), length(Unites, N),
    v('INV-ID3', signalement, source(R, IdF), doublons(N), V).

% les occurrences au-delà de la première de chaque contenu : le fichier de chacune
extras(Cs, IdFs) :-
    keysort(Cs, Ks), group_pairs_by_key(Ks, Gs),
    findall(IdF, ( member(_-Fs, Gs), Fs = [_|Reste], member(IdF, Reste) ), IdFs).

% les relations lues deux fois (même terme) : leurs occurrences au-delà de la première, par ressource et par fichier
relations_en_double(RE) :-
    findall(Id-r(E, A, M, O, P), t(relation(Id, E, A, M, O, P)), Ps0), msort(Ps0, Ps),
    group_pairs_by_key(Ps, Gs),
    findall((Res-IdF)-1,
            ( member(_-Rs, Gs), Rs = [_, _|_],
              msort(Rs, Rm), contenus_repetes(Rm, Repetees),
              member(r(_, _, _, _, prov(IdF, _, _)), Repetees), ressource_du_fichier(IdF, Res) ),
            RE).

% pour chaque terme présent n fois, ses n-1 occurrences supplémentaires
contenus_repetes([], []).
contenus_repetes([X|T], Rs) :-
    (   T = [Y|_], X == Y -> Rs = [X|Rs1], contenus_repetes(T, Rs1)
    ;   contenus_repetes(T, Rs)
    ).

ressource_du_fichier(IdF, R) :- ( t(fichier(IdF, R0, _, _, _)) -> R = R0 ; R = inconnue ).

% --- INV-A1 / A2 -------------------------------------------------------------------------------------------------------
a1(V) :-
    t(alignement(Id, R, VS, E, P, VP, _, M, _, _)),
    a1_defaut(R, VS, E, P, VP, M, Nature, Detail),
    v('INV-A1', Nature, alignement(Id), Detail, V).

% une méthode manquante ou une version qui diffère d'un caractère : primaire ; un objet dont l'alignement dépend (l'entrée,
% la référence à la source ou au pivot) en violation de INV-R1 : dérivée
a1_defaut(R, VS, E, _, _, _, derivee('INV-R1', e(R, VS, E)), source_orpheline(R)) :-
    r1_primaire(e(R, VS, E)).
a1_defaut(R, _, E, _, _, _, derivee('INV-R1', ressource(R)), source_non_declaree(R)) :-
    \+ t(ressource(R, _, _, _, _, _)), \+ t(entree(R, _, E, _, _, _)).
a1_defaut(_, _, _, P, _, _, derivee('INV-R1', ressource(P)), pivot_non_declare(P)) :-
    \+ t(ressource(P, _, _, _, _, _)).
a1_defaut(R, VS, _, _, _, _, primaire, version_source(declaree(Vd), citee(VS))) :-
    t(ressource(R, Vd, _, _, _, _)), Vd \== VS.
a1_defaut(_, _, _, P, VP, _, primaire, version_pivot(declaree(Vd), citee(VP))) :-
    t(ressource(P, Vd, _, _, _, _)), Vd \== VP.
a1_defaut(_, _, _, _, _, M, primaire, methode_absente) :-
    \+ M = alignement_automatique(_).

a2(V) :-
    t(alignement(Id, _, _, _, P, VP, C, _, _, _)),
    (   \+ t(ressource(P, _, _, _, _, _))
    ->  % le pivot n'est pas déclaré : la cible ne peut pas être évaluée, INV-A2 dérive de INV-R1 (sur la référence au pivot)
        Nature = derivee('INV-R1', ressource(P)), Det = pivot_non_declare(P)
    ;   \+ t(concept(C, P, VP, _, _))
    ->  (   t(ressource(P, Vd, _, _, _, _)), Vd \== VP -> Nature = derivee('INV-A1', alignement(Id))
        ;   Nature = primaire
        ),
        Det = cible_absente_du_pivot(C, P, VP)
    ),
    v('INV-A2', Nature, alignement(Id), Det, V).

% --- INV-I10 -----------------------------------------------------------------------------------------------------------
% le marquage du rang 2 est exact (docs/PIVOT_SENS_A_SENS.md, § 3 bis, I10) : rang_relation(R, 2) existe si et seulement si R est
% la relation d'un alignement `pivot_forme_seule_0_2` (recalculé à partir des relations et des alignements, indépendamment de la
% transformation)
i10(V) :-
    findall(Id-(E-C),
            ( t(relation(Id, lexicalisation, [E, C], alignement_automatique(pivot_forme_seule_0_2), _, _)) ),
            Rels0),
    sort(Rels0, Rels),
    findall(Id, member(Id-_, Rels), Ids0), sort(Ids0, Ids),
    findall(Id, t(rang_relation(Id, _)), Marques0), sort(Marques0, Marques),
    findall(e(R, Ve, I)-C,
            t(alignement(_, R, Ve, I, _, _, C, alignement_automatique(pivot_forme_seule_0_2), _, _)),
            Als0),
    sort(Als0, Als), findall(A-vrai, member(A, Als), Ps), list_to_assoc(Ps, Alignes),
    (   ord_subtract(Marques, Ids, SansRelation), member(Id, SansRelation),
        v('INV-I10', primaire, relation(Id), marque_sans_relation_de_rang_2, V)
    ;   ord_subtract(Ids, Marques, SansMarque), member(Id, SansMarque),
        v('INV-I10', primaire, relation(Id), relation_de_rang_2_sans_marque, V)
    ;   member(Id-K, Rels), \+ get_assoc(K, Alignes, _),
        v('INV-I10', primaire, relation(Id), relation_sans_alignement_de_rang_2, V)
    ).

% --- INV-V1 / V2 -------------------------------------------------------------------------------------------------------
% le vote attendu est recalculé à partir des entrées (clés) et des alignements, indépendamment de la transformation ; un alignement de
% rang 2 (`rang_inferieur`, docs/PIVOT_SENS_A_SENS.md, § 3) n'en donne aucun
votes_attendus(Attendus) :-
    findall((K-C)-e(R, Ve, I),
            ( t(alignement(_, R, Ve, I, _, _, C, _, S, _)), S \== rang_inferieur, t(cle(R, Ve, I, _, K)) ), Ps0),
    keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    findall(att(K, C, Es, Fs),
            ( member((K-C)-Es0, Gs), sort(Es0, Es),
              findall(F, ( member(e(R, _, _), Es), famille(R, F) ), Fs0), sort(Fs0, Fs) ),
            Attendus).

famille(R, F) :- ( t(ressource(R, _, _, F0, _, _)) -> F = F0 ; F = inconnue ).

v1(V) :-
    votes_attendus(Attendus),
    % les couples (clé, concept) attendus, en arbre : « ce vote n'est attendu par personne » ne parcourt pas la liste entière pour chaque
    % vote (centaines de milliers de votes sur les ressources entières)
    findall((K0-C0)-vrai, member(att(K0, C0, _, _), Attendus), PairesAtt), list_to_assoc(PairesAtt, AttenduA),
    (   member(att(K, C, Es, Fs), Attendus),
        (   \+ t(vote(_, K, C, _, _, _))
        ->  v('INV-V1', primaire, couple(K, C), vote_absent, V)
        ;   t(vote(Id, K, C, Es1, Fs1, _)),
            (   sort(Es1, Es2), Es2 \== Es, ord_subtract(Es, Es2, Manque), ord_subtract(Es2, Es, Trop),
                v('INV-V1', primaire, vote(Id), entrees(manque(Manque), en_trop(Trop)), V)
            ;   sort(Fs1, Fs2), Fs2 \== Fs,
                v('INV-V1', primaire, vote(Id), familles(attendues(Fs), enregistrees(Fs2)), V)
            )
        )
    ;   t(vote(Id, K, C, _, _, _)), \+ get_assoc(K-C, AttenduA, _),
        v('INV-V1', primaire, vote(Id), vote_sans_alignement(K, C), V)
    ;   % toujours rapportée : un vote qui cite une entrée orpheline, qu'il en cite d'autres de la même famille ou non
        t(vote(Id, _, _, Es1, _, _)), member(E, Es1), r1_primaire(E),
        v('INV-V1', derivee('INV-R1', E), vote(Id), cite_une_entree_orpheline(E), V)
    ).

v2(V) :-
    t(vote(Id, _, _, _, _, S)), S \== proposee,
    v('INV-V2', primaire, vote(Id), statut(S), V).

% --- INV-Q1 / Q2 / P1 -----------------------------------------------------------------------------------------------------
% `attestee` et `rejetee` ont une source et une méthode nommées ; sinon le jugement n'est pas recevable (il ne fonde aucun
% statut : le qualifier l'écarte, le compilateur et le chargeur le refusent comme fondement d'un appui)
q1(V) :-
    t(jugement(Id, _, S, Src, M, _, _, _, _, Cs)),
    (   memberchk(S, [attestee, rejetee]),
        (   \+ source_nommee(Src) -> Det = source_non_nommee ; \+ methode_nommee(M) -> Det = methode_non_nommee )
    ;   M == adjudication, Cs == [], Det = adjudication_sans_citation
    ),
    v('INV-Q1', primaire, jugement(Id), Det, V).

q2(V) :-
    (   t(relation(Rel, _, _, _, postulat_reference, _)),
        (   t(jugement(Id, Rel, _, _, _, _, _, _, _, _)), Obj = jugement(Id), Det = jugement_sur_un_postulat
        ;   t(qualification(Rel, S, _, _, _)), Obj = relation(Rel), Det = statut_de_qualification(S)
        ),
        v('INV-Q2', primaire, Obj, Det, V)
    ;   t(postulat(Id, _, _, _, _, [])), v('INV-Q2', primaire, postulat(Id), sans_contre_exemple, V)
    ).

% INV-P1 : un postulat de référence n'est compilé que s'il est complet (déclaré, avec son énoncé, sa justification, sa version,
% ses cas et au moins un contre-exemple) et cité par le K nommé ; un postulat incomplet est une violation primaire
p1(V) :-
    (   t(relation(_, _, _, _, postulat_reference, prov(_, bloc(P), _))),
        (   \+ t(postulat(P, _, _, _, _, _)) -> Det = postulat_non_declare
        ;   t(postulat(P, E, J, Ve, Ca, Co)), \+ postulat_complet(postulat(P, E, J, Ve, Ca, Co)) -> Det = postulat_incomplet
        ),
        v('INV-P1', primaire, postulat(P), Det, V)
    ;   t(k_nomme(_, _, _, Ps, _, _)), member(P, Ps),
        (   \+ t(postulat(P, _, _, _, _, _)) -> Det = postulat_cite_non_declare
        ;   t(postulat(P, E, J, Ve, Ca, Co)), \+ postulat_complet(postulat(P, E, J, Ve, Ca, Co)) -> Det = postulat_cite_incomplet
        ;   \+ t(relation(_, _, _, _, postulat_reference, prov(_, bloc(P), _))) -> Det = postulat_cite_sans_relation
        ),
        v('INV-P1', primaire, postulat(P), Det, V)
    ).

% --- INV-J1 -------------------------------------------------------------------------------------------------------------
j1(Hist, V) :-
    (   member(J0, Hist), J0 = jugement(Id, _, _, _, _, _, _, _, _, _), \+ t(J0),
        v('INV-J1', primaire, jugement(Id), jugement_disparu_ou_modifie, V)
    ;   t(jugement(Id, _, _, _, _, _, _, _, _, Cs)), member(C, Cs),
        \+ t(jugement(C, _, _, _, _, _, _, _, _, _)),
        v('INV-J1', primaire, jugement(Id), citation_inconnue(C), V)
    ;   t(jugement(Id, _, _, _, _, _, _, _, _, _)),
        findall(J, ( t(jugement(Id, R, S, Sr, M, P, Ve, D, Ju, Ci)), J = j(R, S, Sr, M, P, Ve, D, Ju, Ci) ), [A, B|_]), A \== B,
        v('INV-J1', primaire, jugement(Id), identifiant_de_deux_contenus, V)
    ).

% --- INV-N1 / N2 / N3 : les signalements de données ------------------------------------------------------------------------
n1(V) :-
    findall(K-F, ( t(entree(R, Ve, I, F, _, _)), t(cle(R, Ve, I, K, _)) ), Ps0), sort(Ps0, Ps),
    group_pairs_by_key(Ps, Gs),
    member(K-Fs, Gs), Fs = [_, _|_],
    v('INV-N1', signalement, cle(K), collision_de_formes(Fs), V).

% une collision change un vote dès qu'elle change ses entrées : deux formes d'origine différentes parmi ses entrées, même à
% l'intérieur d'une seule famille
n2(V) :-
    t(vote(Id, K, C, Es, _, _)),
    findall(F, ( member(e(R, Ve, I), Es), t(entree(R, Ve, I, F, _, _)) ), Fs0), sort(Fs0, Fs),
    Fs = [_, _|_],
    v('INV-N2', signalement, vote(Id), collision_dans_le_vote(K, C, Fs), V).

n3(V) :-
    t(entree(R, Ve, I, F, _, A)), forme_suspecte(F, controle(Cs)),
    (   memberchk(forme_suspecte-Att, A) -> Det = forme_suspecte(Att) ; Det = attribut_manquant(Cs) ),
    v('INV-N3', signalement, e(R, Ve, I), Det, V).

% --- INV-C1 / C3 -------------------------------------------------------------------------------------------------------
% les faits compilés qui portent une relation et une provenance
fait_compile(F, F0, Rel, Prov) :-
    (   F0 = inclusion_k(_, _, _, Rel, Prov) ; F0 = lexicalisation_k(_, _, _, _, _, Rel, Prov)
    ;   F0 = hierarchie_documentaire_k(_, _, Rel, Prov) ; F0 = alias_k(_, _, _, Rel, Prov)
    ;   F0 = distincts_k(_, _, _, Rel, Prov) ; F0 = distinction_individus_k(_, _, _, Rel, Prov) ),
    functor(F0, F, _), t(F0).

c1(V) :-
    (   fait_compile(F, _, Rel, Prov),
        (   Prov = prov(IdF, _, IdO) ->
            (   IdO == '' -> Det = id_origine_vide
            ;   \+ t(fichier(IdF, _, _, _, _)) -> Det = fichier_de_provenance_inconnu(IdF)
            ;   t(fichier(IdF, _, _, S, _)), S == '' -> Det = empreinte_vide
            )
        ),
        v('INV-C1', primaire, fait(F, Rel), Det, V)
    ;   t(vote(Id, _, _, [], _, _)), v('INV-C1', primaire, vote(Id), vote_sans_entree, V)
    ).

% INV-C3 : aucun fait n'est compilé comme appui si son statut effectif ne le permet pas (§ 3.4) : la relation citée est
% `attestee` et non contestée, sur des jugements recevables ; ou c'est un postulat complet que le K nommé déclare (INV-P1)
c3(V) :-
    fait_compile(F, F0, Rel, _),
    appui_refuse(F, F0, Rel, Det),
    v('INV-C3', primaire, fait(F, Rel), Det, V).

% une inclusion qui cite un postulat de référence (`postulat:P`) : la relation est celle d'un postulat complet que le K nommé cite
appui_refuse(inclusion_k, inclusion_k(A, B, Post, Rel, _), Rel, Det) :- sub_atom(Post, 0, _, _, 'postulat:'), !,
    (   \+ t(relation(Rel, inclusion, [A, B], redaction, postulat_reference, prov(_, bloc(_), _))) -> Det = sans_relation_de_postulat
    ;   t(relation(Rel, inclusion, [A, B], redaction, postulat_reference, prov(_, bloc(P), _))),
        (   \+ ( t(postulat(P, E, J, Ve, Ca, Co)), postulat_complet(postulat(P, E, J, Ve, Ca, Co)) ) -> Det = postulat_incomplet
        ;   \+ ( t(k_nomme(_, _, _, Ps, _, _)), memberchk(P, Ps) ) -> Det = postulat_non_cite_par_le_k_nomme
        ;   atom_concat('postulat:', P, Post0), Post0 \== Post -> Det = nom_de_postulat_incoherent
        )
    ).
appui_refuse(F, F0, Rel, Det) :-
    (   \+ t(qualification(Rel, _, _, _, _)) -> Det = sans_qualification
    ;   t(qualification(Rel, S, Et, _, _)), \+ statut_admis(F, S, Et) -> Det = statut_effectif(S, Et)
    ;   t(qualification(Rel, attestee, normal, Eff, _)), member(Id, Eff), jugement_effectif_refuse(Id, Det)
    ;   incoherent(F, F0, Rel, Det)
    ).

% le statut effectif d'une relation qui porte un appui : `attestee` et non contestée ; en mode `complet`, une lexicalisation, une inclusion ou,
% depuis Q-A1 (a) (19/12 : le constructeur émet en `complet` les relations d'individus non attestées), un alias ou une distinction d'individus
% peut aussi porter une hypothèse (proposée ou contestée), jamais un rejet
statut_admis(_, S, Et) :- S == attestee, Et == normal.
statut_admis(F, S, Et) :-
    memberchk(F, [lexicalisation_k, inclusion_k, alias_k, distincts_k, distinction_individus_k]), t(mode_k(complet)),
    \+ ( S == rejetee, Et \== contestee ).

jugement_effectif_refuse(Id, Det) :-
    (   \+ t(jugement(Id, _, _, _, _, _, _, _, _, _)) -> Det = jugement_effectif_inconnu(Id)
    ;   t(jugement(Id, R, S, Sr, M, P, V, D, Ju, Ci)), \+ jugement_recevable(jugement(Id, R, S, Sr, M, P, V, D, Ju, Ci))
    ->  Det = jugement_non_recevable(Id)
    ).

% la règle de passage d'une inclusion : attestée sur des jugements recevables ; en mode `complet` (décision de l'orchestrateur du 07/12, NOYAU_0_4.md, § 1.2),
% elle peut aussi être proposée ou contestée, jamais rejetée (le fondement de l'inclusion est alors une hypothèse, que le chargeur recalcule)
regle_de_passage_admise(Regle) :-
    t(qualification(Regle, attestee, normal, Eff, _)), \+ ( member(I, Eff), jugement_effectif_refuse(I, _) ), !.
regle_de_passage_admise(Regle) :-
    t(mode_k(complet)), t(qualification(Regle, S, Et, _, _)), \+ ( S == rejetee, Et \== contestee ).
% le fait doit être celui de sa relation : l'espèce et les arguments
incoherent(inclusion_k, inclusion_k(A, B, Regle, Rel, _), Rel, Det) :-
    (   \+ t(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, _)) -> Det = relation_de_l_espece_hyperonymie_attendue
    ;   \+ regle_de_passage_admise(Regle)
    ->  Det = regle_de_passage_non_attestee(Regle)
    ;   \+ domaine_de_la_regle(A, B) -> Det = hors_du_domaine_de_la_regle
    ).
incoherent(lexicalisation_k, lexicalisation_k(C, Cat, Cle, _, L, Rel, _), Rel, Det) :-
    (   \+ t(relation(Rel, lexicalisation, [_, C], _, ressource_externe, _)) -> Det = relation_de_lexicalisation_attendue
    ;   t(mot_retenu_k(L, Cat, Cle, _, _)), \+ fondement_certain(sens(L, Cat, Cle, C)) -> Det = mot_retenu_et_visible_non_certain
    ).
incoherent(hierarchie_documentaire_k, hierarchie_documentaire_k(E, P, Rel, _), Rel, relation_de_hierarchie_documentaire_attendue) :-
    \+ t(relation(Rel, hierarchie_documentaire, [E, P, _], lecture, ressource_externe, _)).
incoherent(alias_k, alias_k(I1, I2, _, Rel, _), Rel, relation_d_alias_attendue) :-
    \+ t(relation(Rel, alias, [I1, I2], _, _, _)).
incoherent(distincts_k, distincts_k(I1, I2, _, Rel, _), Rel, relation_de_distinction_attendue) :-
    \+ t(relation(Rel, distinction, [I1, I2], _, _, _)).
incoherent(distinction_individus_k, distinction_individus_k(I1, I2, _, Rel, _), Rel, relation_de_distinction_attendue) :-
    \+ t(relation(Rel, distinction, [I1, I2], _, _, _)).

% le domaine de la règle de passage : l'hyperonymie nominale d'une ressource de la famille wordnet, dans sa version déclarée
domaine_de_la_regle(A, B) :-
    t(concept(A, R, V, _, AA)), memberchk(categorie-n, AA),
    t(concept(B, R, V, _, AB)), memberchk(categorie-n, AB),
    t(ressource(R, V, _, wordnet, _, _)), !.

% le mode compilé est celui du K nommé, et il est connu
modes(V) :-
    t(mode_k(M)),
    (   modes_connus(Ms), \+ memberchk(M, Ms) -> Det = mode_inconnu(M)
    ;   t(k_nomme(_, _, _, _, _, M2)), M2 \== M -> Det = mode_different_du_k_nomme(M, M2)
    ),
    v('INV-C3', primaire, mode(M), Det, V).

% --- INV-K1, INV-K3, INV-K4, INV-X1, INV-X2 : les faits compilés (NOYAU_0_4.md, § 1.3) -----------------------------------------------------------
% les faits visibles : sens(L, Cat, Cle, N), inclus(A, B), exhaustif(sens(L, Cat, Cle))
fait_visible_compile(sens(L, Cat, Cle, C)) :- t(lexicalisation_k(C, Cat, Cle, _, L, _, _)).
fait_visible_compile(sens(L, Cat, Cle, ouvert(Id))) :- t(ouvert_k(L, Cat, Cle, Id, _, _)).
fait_visible_compile(inclus(A, B)) :- t(inclusion_k(A, B, _, _, _)).
fait_visible_compile(exhaustif(sens(L, Cat, Cle))) :- t(exhaustif_k(L, Cat, Cle, _)).
fait_visible_compile(exhaustif(designe(L, Cle))) :- t(exhaustif_designe_k(L, Cle, _)).
fait_visible_compile(designe(L, Cle, I)) :- t(designe_k(L, Cle, I, _)).
fait_visible_compile(alias(I1, I2)) :- t(alias_k(I1, I2, _, _, _)).
fait_visible_compile(distincts(I1, I2, Src)) :- t(distincts_k(I1, I2, Src, _, _)).

% INV-K1 : exactement un fondement par fait visible, aucun fondement sans fait, aucune hypothèse en mode attestees_seules
k1(V) :-
    (   setof(F, fait_visible_compile(F), Fs), member(Fait, Fs),
        findall(Fo, t(fondement_k(Fait, Fo)), Fos),
        (   Fos == [] -> Det = fondement_absent
        ;   Fos = [_, _|_] -> Det = fondement_multiple
        ),
        v('INV-K1', primaire, Fait, Det, V)
    ;   t(fondement_k(Fait, _)), \+ fait_visible_compile(Fait),
        v('INV-K1', primaire, Fait, fondement_sans_fait_visible, V)
    ;   t(mode_k(attestees_seules)), t(fondement_k(Fait, hypothese(N, _, _))),
        v('INV-K1', primaire, Fait, hypothese_en_mode_attestees_seules(N), V)
    ;   fondement_d_inclusion_incoherent(Fait, Attendu, Lu),
        v('INV-K1', primaire, Fait, fondement_d_inclusion_incoherent_avec_les_statuts(attendu(Attendu), lu(Lu)), V)
    ).

% Le contrôle indépendant des inclusions (décision I5, NOYAU_0_4.md ; revue de sûreté du 07/12, C1) : la nature du fondement d'une inclusion se relit des statuts
% effectifs de ses relations d'hyperonymie et de ses règles de passage (les qualifications de k.pl), sans le calcul du compilateur : `attestee` seulement si la
% relation (§ 1.2, plusieurs relations : attestée et rejetée : contestée) ET la règle sont attestées sur des jugements recevables ; `connaissance_contestee` si l'une
% est contestée ; `connaissance_non_attestee` sinon. Une inclusion qu'un postulat porte aussi n'est pas contrôlée ici (le postulat prime).
fondement_d_inclusion_incoherent(inclus(A, B), Attendu, Lu) :-
    t(fondement_k(inclus(A, B), Fo)), Fo \= postulat(_, _),
    \+ ( t(inclusion_k(A, B, P, _, _)), sub_atom(P, 0, _, _, 'postulat:') ),
    findall(R, t(inclusion_k(A, B, R, _, _)), Rs0), sort(Rs0, Rs), Rs \== [],
    findall(C, ( t(hyper_ab(A, B, Rel)), statut_effectif_de(Rel, C) ), Cr0), sort(Cr0, Cr),
    classe_de_relations(Cr, ClsRel),
    findall(Pc, ( member(R, Rs), statut_effectif_de(R, ClsR), ClsR \== rejetee, conjonction_de_statuts(ClsRel, ClsR, Pc) ), Pcs0), sort(Pcs0, Pcs),
    Pcs \== [],
    (   memberchk(contestee, Pcs) -> Cls = contestee ; memberchk(attestee, Pcs) -> Cls = attestee ; Cls = proposee ),
    nature_du_statut(Cls, Attendu),
    nature_du_fondement(Fo, Lu),
    Attendu \== Lu.

% le statut effectif d'une relation ou d'une règle (qualification/5) : attestee (attestée, non contestée, jugements recevables), contestee, rejetee, proposee
statut_effectif_de(Id, Cls) :-
    t(qualification(Id, S, Et, Eff, _)),
    (   S == attestee, Et == normal, \+ ( member(I, Eff), jugement_effectif_refuse(I, _) ) -> Cls = attestee
    ;   Et == contestee -> Cls = contestee
    ;   S == rejetee -> Cls = rejetee
    ;   Cls = proposee
    ).
classe_de_relations(Cs, Cls) :-
    (   memberchk(attestee, Cs), \+ memberchk(contestee, Cs), \+ memberchk(rejetee, Cs) -> Cls = attestee
    ;   ( memberchk(contestee, Cs) ; memberchk(attestee, Cs), memberchk(rejetee, Cs) ) -> Cls = contestee
    ;   memberchk(proposee, Cs) -> Cls = proposee
    ).
conjonction_de_statuts(attestee, attestee, attestee) :- !.
conjonction_de_statuts(C, R, contestee) :- ( C == contestee ; R == contestee ), !.
conjonction_de_statuts(_, _, proposee).
nature_du_statut(attestee, attestee).
nature_du_statut(contestee, connaissance_contestee).
nature_du_statut(proposee, connaissance_non_attestee).
nature_du_fondement(attestee(_), attestee).
nature_du_fondement(hypothese(N, _, _), N).

% INV-K3 : aucun atome n'est à la fois un nœud et un mot qui a des sens dans une langue
k3(V) :-
    setof(N, noeud_compile(N), Ns), member(N, Ns), atom(N),
    (   t(lexicalisation_k(_, Cat, N, _, L, _, _)) ; t(ouvert_k(L, Cat, N, _, _, _)) ),
    v('INV-K3', primaire, N, noeud_et_mot_a_des_sens(L, Cat), V).

% INV-K4 (points 9 et 10 : K:retenu/3) : un (langue, catégorie, clé) retenu (mot_retenu_k/5, que le mode attestees_seules compile, et K:retenu/3 en
% est la lecture) n'a aucun exhaustif, et ses sens visibles sont tous certains (fondement attestee/1 ou postulat/2 ; ni sens ouvert, ni hypothèse)
k4(V) :-
    t(mot_retenu_k(L, Cat, Cle, _, _)),
    (   t(exhaustif_k(L, Cat, Cle, _)) -> Det = exhaustif_visible
    ;   t(ouvert_k(L, Cat, Cle, _, _, _)) -> Det = sens_ouvert_visible
    ;   t(lexicalisation_k(C, Cat, Cle, _, L, _, _)), \+ fondement_certain(sens(L, Cat, Cle, C)) -> Det = sens_visible_non_certain(C)
    ),
    v('INV-K4', primaire, Cle, mot_retenu_et(Det, L, Cat), V).
% INV-K4 étendu aux désignations (§ 6, arbitrage E) : en `attestees_seules`, une clé (L, Cle) dont un designe est retiré (un individu qui la porte n'a aucun designe_k visible) n'a
% aucun exhaustif(designe(L, Cle)) visible : la clôture d'une désignation ne vaut pas pour un domaine amputé
k4(V) :-
    t(mode_k(attestees_seules)), t(exhaustif_designe_k(L, Cle, _)),
    t(individu_k(I, _, Cles)), memberchk(Cle, Cles), \+ t(designe_k(L, Cle, I, _)),
    v('INV-K4', primaire, Cle, exhaustif_designe_visible_et_designe_retire(L, I), V).

% INV-K5 (NOYAU_0_4.md, § 6) : aucun alias certain entre deux individus certainement distincts ; un fait `distincts` certain dont les deux identifiants sont
% reliés par des alias certains (dans les deux sens, clos) est une violation (la distinction de deux identifiants d'un même individu se contredit)
k5(V) :-
    t(distincts_k(I1, I2, Src, _, _)), fondement_certain(distincts(I1, I2, Src)),
    alias_certains_relies(I1, I2),
    v('INV-K5', primaire, distincts(I1, I2, Src), extremites_reliees_par_des_alias_certains, V).

alias_certains_relies(A, B) :- ferme_alias_certains([A], [A], Fermeture), memberchk(B, Fermeture), !.
ferme_alias_certains([], Vus, Vus).
ferme_alias_certains([X|Q], Vus, F) :-
    findall(Y, ( voisin_alias_certain(X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(Vus, Ys, Vus1), append(Q, Ys, Q1), ferme_alias_certains(Q1, Vus1, F).
voisin_alias_certain(X, Y) :- t(alias_k(X, Y, _, _, _)), fondement_certain(alias(X, Y)).
voisin_alias_certain(X, Y) :- t(alias_k(Y, X, _, _, _)), fondement_certain(alias(Y, X)).

% INV-C3 pour designe_k/4 : l'individu est déclaré (individu_k/3), la clé est l'une de ses clés, la langue est traitée par le noyau
c3_designe(V) :-
    protocole:langues(Ls),
    t(designe_k(L, C, I, _)),
    (   \+ t(individu_k(I, _, _)) -> Det = individu_non_declare
    ;   \+ ( t(individu_k(I, _, Cs)), memberchk(C, Cs) ) -> Det = cle_non_portee_par_l_individu
    ;   \+ memberchk(L, Ls) -> Det = langue_non_traitee
    ),
    v('INV-C3', primaire, fait(designe_k, designe(L, C, I)), Det, V).

% INV-K6 (point 13 : K:lexique_partiel/1) : lexique_partiel_k(L) n'est déclaré que pour une langue que le noyau traite (protocole:langues/1) ; et, quand la
% configuration dit son périmètre (perimetre_restreint_k/1), il l'est pour chaque langue traitée si le périmètre est restreint (qu'elle ait ou non des faits dans
% le K), pour aucune sinon
k6(V) :-
    protocole:langues(Ls),
    (   t(lexique_partiel_k(L)), \+ memberchk(L, Ls),
        v('INV-K6', primaire, lexique_partiel(L), langue_non_traitee, V)
    ;   t(perimetre_restreint_k(true)), member(L, Ls), \+ t(lexique_partiel_k(L)),
        v('INV-K6', primaire, lexique_partiel(L), perimetre_restreint_sans_lexique_partiel, V)
    ;   t(perimetre_restreint_k(false)), t(lexique_partiel_k(L)),
        v('INV-K6', primaire, lexique_partiel(L), lexique_partiel_sans_perimetre_restreint, V)
    ).

% un fait dont le fondement compilé est certain (attestee/1 ou postulat/2) ; un fait sans fondement n'est pas certain (INV-K1 le rapporte)
fondement_certain(Fait) :- t(fondement_k(Fait, Fo)), ( Fo = attestee(_) ; Fo = postulat(_, _) ), !.

noeud_compile(C) :- t(lexicalisation_k(C, _, _, _, _, _, _)).
noeud_compile(ouvert(Id)) :- t(ouvert_k(_, _, _, Id, _, _)).
noeud_compile(N) :- t(inclusion_k(A, B, _, _, _)), ( N = A ; N = B ).

% l'inventaire compilé d'un (langue, catégorie, clé)
inventaire_compile(L, Cat, Cle, Ids) :-
    findall(I, ( t(lexicalisation_k(I, Cat, Cle, _, L, _, _)) ; t(ouvert_k(L, Cat, Cle, I, _, _)) ), Is), sort(Is, Ids).

% les membres non attestés de l'inventaire d'un (langue, catégorie, clé) : les sens ouverts, les sens de fondement non attesté, et ceux que le mode retient
membres_non_attestes(L, Cat, Cle, Ms) :-
    findall(M, ( t(ouvert_k(L, Cat, Cle, M, _, _))
               ; t(fondement_k(sens(L, Cat, Cle, M), Fo)), \+ Fo = attestee(_)
               ; t(mot_retenu_k(L, Cat, Cle, _, Non)), member(M, Non) ), Ms0),
    sort(Ms0, Ms).

% l'inventaire compilé d'un (langue, catégorie, clé), mots retenus compris
inventaire_complet(L, Cat, Cle, Ids) :-
    findall(I, ( t(lexicalisation_k(I, Cat, Cle, _, L, _, _)) ; t(ouvert_k(L, Cat, Cle, I, _, _))
               ; t(mot_retenu_k(L, Cat, Cle, Att, Non)), ( member(I, Att) ; member(I, Non) ) ), Is), sort(Is, Ids).

% une relation d'exhaustivité que son statut effectif n'a pas rejetée
relation_exhaustivite(Rel, L, Cat, Cle, Liste) :-
    t(relation(Rel, exhaustivite, [L, Cat, Cle, Liste], _, _, _)),
    \+ t(qualification(Rel, rejetee, _, _, _)).

% INV-X1 : un exhaustif de fondement `attestee` n'a que des membres `attestee` ; une relation d'exhaustivité attestée (statut effectif `attestee`, non contestée) sur un inventaire
% qui a un membre non attesté est une violation (le fait n'est pas compilé, ce que l'on rapporte)
x1(V) :-
    (   t(exhaustif_k(L, Cat, Cle, _)), t(fondement_k(exhaustif(sens(L, Cat, Cle)), attestee(_))),
        membres_non_attestes(L, Cat, Cle, [M|_]),
        v('INV-X1', primaire, exhaustif(sens(L, Cat, Cle)), membre_non_atteste(M), V)
    ;   relation_exhaustivite(Rel, L, Cat, Cle, _), t(qualification(Rel, attestee, normal, _, _)),
        membres_non_attestes(L, Cat, Cle, [M|_]),
        v('INV-X1', primaire, relation(Rel), exhaustivite_attestee_sur_un_membre_non_atteste(L, Cat, Cle, M), V)
    ).

% INV-X1 pour une désignation (§ 6) : un exhaustif(designe(L, Cle)) de fondement `attestee` n'a que des individus de fondement `attestee` ; une relation `exhaustivite_designation` attestée
% sur une clé qui a un individu non attesté est une violation (le fait n'est pas compilé)
x1(V) :-
    (   t(exhaustif_designe_k(L, Cle, _)), t(fondement_k(exhaustif(designe(L, Cle)), attestee(_))),
        member_non_atteste_designe(L, Cle, I),
        v('INV-X1', primaire, exhaustif(designe(L, Cle)), membre_non_atteste(I), V)
    ;   relation_exhaustivite_designation(Rel, L, Cle, _), t(qualification(Rel, attestee, normal, _, _)),
        member_non_atteste_designe(L, Cle, I),
        v('INV-X1', primaire, relation(Rel), exhaustivite_designation_attestee_sur_un_membre_non_atteste(L, Cle, I), V)
    ).
member_non_atteste_designe(L, Cle, I) :-
    t(designe_k(L, Cle, I, _)), \+ ( t(fondement_k(designe(L, Cle, I), attestee(_))) ), !.
relation_exhaustivite_designation(Rel, L, Cle, Liste) :-
    t(relation(Rel, exhaustivite_designation, [L, Cle, Liste], _, _, _)),
    \+ t(qualification(Rel, rejetee, _, _, _)).
% INV-X2 pour une désignation : la liste déclarée égale Dom(L, Cle) compilé
x2(V) :-
    relation_exhaustivite_designation(Rel, L, Cle, Liste),
    findall(I, t(designe_k(L, Cle, I, _)), Is0), sort(Is0, Compile), sort(Liste, Declares),
    Declares \== Compile,
    v('INV-X2', primaire, relation(Rel), liste_declaree_differente_designation(L, Cle, declares(Declares), compiles(Compile)), V).

% INV-X2 : la liste déclarée égale l'inventaire compilé ; sinon le fait n'est pas compilé, et la violation est rapportée
x2(V) :-
    relation_exhaustivite(Rel, L, Cat, Cle, Liste),
    ids_declares(Liste, Declares), inventaire_complet(L, Cat, Cle, Compile),
    Declares \== Compile,
    v('INV-X2', primaire, relation(Rel), liste_declaree_differente(L, Cat, Cle, declares(Declares), compiles(Compile)), V).

% --- INV-E1 / E2 ----------------------------------------------------------------------------------------------------------
% un ensemble attendu non vide qui est vide : une violation primaire (code 1). Une ressource déclarée, hors rédaction, a des
% entrées. (Un K sans aucune relation attestée n'est pas en faute : ce n'est pas un ensemble attendu.)
e1(V) :-
    t(ressource(R, _, _, Fam, _, _)), Fam \== redaction,
    \+ t(entree(R, _, _, _, _, _)), \+ t(concept(_, R, _, _, _)),
    v('INV-E1', primaire, ressource(R), ressource_declaree_sans_entree, V).

e2(V) :-
    t(entree(R, Ve, I, F, _, _)), atom_codes(F, Cs), forall(member(C, Cs), blanc(C)),
    v('INV-E2', primaire, e(R, Ve, I), forme_vide_ou_blanche, V).

% --- INV-L1 -------------------------------------------------------------------------------------------------------------
l1(publique, V) :-
    t(ressource(R, _, _, _, _, _)),
    (   \+ t(licence(R, _, _, _, _)) -> Det = licence_non_declaree
    ;   t(licence(R, _, _, _, Red)), \+ memberchk(Red, [permise, avec_attribution, partage_identique]),
        Det = redistribution_non_verifiee(Red)
    ),
    v('INV-L1', primaire, ressource(R), Det, V).
