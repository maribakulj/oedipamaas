/*  Le garde-fou C_E : une conclusion établie dont la certification dépend d'un alias réfuté (arbitrage de la propriétaire du 20/12,
    registre de décisions, section XIV ; docs/USAGES_SORTIE.md, « C_E » ; docs/NOYAU_0_4.md, § 6 ; docs/INTEGRATION_NOYAU.md).

    C'est une QUALIFICATION DE SORTIE : aucun changement du noyau (satisfaction, certification, INC-5, INC-6, B5, F-26). Ce module ne
    raisonne pas : il lit les faits de K (K:alias/2, K:fondement/2), demande à satisfaction.pl les extrémités certainement distinctes
    (satisfaction:certainement_distincts/4), construit le module K⁻ et classe les verdicts que le vérificateur indépendant a rendus.
    Aucune quatrième écriture d'INC-5 ni d'INC-6 : le critère C_E est « le vérificateur accepte la preuve sous K et la rejette sous K⁻
    pour la seule raison `incompatibilites` ».

    Définitions.
      Alias réfuté de K : un fait alias(A, B) visible dans K (K:alias/2) dont le fait n'est pas certain (fondement ni attestee(_), ni
        postulat(_, _)) et dont les extrémités sont certainement distinctes : satisfaction:certainement_distincts(K, A, B, Src), aux
        alias certains près. Les alias certains ne sont jamais réfutés (INV-K5).
      K⁻ : le module de K privé de ses alias réfutés, même version, même mode, mêmes désignations, clôtures, distinctions et fondements
        (les faits retirés gardent leur fondement dans K⁻ : seul alias/2 est filtré). Un module dérivé, en mémoire, qui délègue à K
        chaque prédicat défini de K, sauf alias/2 (K:alias/2 moins les alias réfutés).

    alias_refutes(+K, -Rs)
        Rs : liste triée de refute(alias(A, B), FondA, distincts(X, Y, Src), FondD) ; FondA, FondD : les fondements de K (provenance
        comprise) ; distincts(X, Y, Src) : le plus petit fait distincts/3 certain, tel que K le porte, entre les classes d'alias
        certains de A et de B, de source Src. [] si K n'a aucun alias réfuté (ou aucun alias/2 visible dans K, défini ou importé, ou K == none).
        Un K INVALIDE lève son erreur, comme partout (alias sans fondement : fondement_absent, INV-K1 ; fondement_multiple) : aucun repli, le
        document est en erreur et aucun code n'est rendu exploitable ; « sortie identique sans alias réfuté » vaut pour un K valide. Le résultat est
        mémoïsé par K et par la signature de K (satisfaction:signature_de_k/2) : une modification de K le recalcule.
    k_sans_alias_refutes(+K, -Kmoins)
        Construit (ou retrouve, mémoïsé par K, par l'empreinte de Rs et par la signature de K) le module K⁻ de K. ÉCHOUE si K n'a
        aucun alias réfuté : K⁻ n'est alors pas construit (la garde est sans effet ni coût). K⁻ se nomme K + '__sans_alias_refutes'.
        Les tables de satisfaction.pl sont clés par le nom du module : K⁻ a les siennes, qui ne se mêlent pas à celles de K
        (satisfaction.pl ne les lit que pour le K qu'on lui donne ; le vérificateur n'en a aucune).
        K peut être un module TEMPORAIRE (in_temporary_module/3) : K⁻ lit K à l'exécution (Km:'$origine'(K0), K0:H) et ne le référence
        dans aucune clause compilée (un module temporaire ne peut pas être référencé par une clause). K⁻ est lui un module nommé :
        il ne survit pas utilement à K (le vider avec oublier_k_moins/1 quand K est détruit ; le module reste là, vide).
    alias_refutes_pertinents(+K, +Preuves, -Rs, -Restreint)
        Rs : ceux des alias réfutés de K dont une extrémité est dans la composante d'alias QUELCONQUES (K complet, non K⁻) d'un identifiant
        candidat d'une preuve de Preuves (SPEC_CE, § 3 ; décision de l'orchestrateur du 20/12). Les candidats d'une preuve : ses sous-termes
        atomiques (clés des noms, individus des chaînes citées) et les individus que K:designe(_, C, I) donne pour ces clés C : une
        sur-approximation des candidats d'INC-5/INC-6 (jamais moins). Restreint = oui. Si cet ensemble est vide alors que K a des alias
        réfutés, Rs = tous les alias réfutés de K et Restreint = non : le texte le dit (« (liste non restreinte) »). Cela n'arrive pas pour
        un code qui dépend d'un alias réfuté (forme 1 : la relation en cause est toujours dans l'ensemble pertinent). Cela arrive pour un
        code sans rapport avec les alias réfutés dont les verdicts sous K⁻ manquent (échéance passée, erreur sous K⁻, appelant en reglage/3
        ou /4 : CE-3 de la contre-revue) : R est alors la liste de tous les alias réfutés de K, sans borne.
    texte_alias_refutes(+Rs, -Texte)
        Le rendu de R : chaque élément « alias(A,B) [fondement F] réfuté par distincts(A',B',Src) [fondement F'] », séparés par « ; »,
        triés, SANS troncature (la relation en cause reste toujours visible, E1). Rs vide : domain_error.
    qualification_alias_refutes(+K, +Preuves, +VerdictsMoins, -Q)
        Q : aucun | independante_observee | depend(N, Texte) | autre_motif(Texte) | incomplet(Examinees, N, Texte), selon SPEC_CE, § 3
        (docs/USAGES_SORTIE.md) ; Preuves : les preuves rendues du code (non vide si K a des alias réfutés), VerdictsMoins : la liste
        Empreinte-V, V dans accepte | rejete(Raisons) | non_verifie, l'empreinte étant variant_sha1 de la preuve (comme les verdicts
        existants). Une preuve sans verdict compte comme non examinée. Dans autre_motif(Texte), Texte est la raison COMPLÈTE. R est la liste
        des alias réfutés PERTINENTS (alias_refutes_pertinents/4) ; si elle n'a pas pu être restreinte, le texte se termine par
        « (liste non restreinte) ».
        L'appelant (sortie_noyau.pl) ne l'appelle que pour un code `etabli` sans hypothèse (lot 1) : ce module ne regarde pas le statut.
        Les raisons composées ici ne sont écrites que par sortie_noyau:exploitabilite/12.  */
:- module(alias_refutes, [ alias_refutes/2,
                           k_sans_alias_refutes/2,
                           oublier_k_moins/1,
                           alias_refutes_pertinents/4,
                           texte_alias_refutes/2,
                           qualification_alias_refutes/4
                         ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(error)).
:- use_module(satisfaction, [ouvrir_session/1, signature_de_k/2]).

% --- Les alias réfutés -----------------------------------------------------------------------------------------------------

:- dynamic rs_memo/3.            % rs_memo(K, Signature, Rs)
:- dynamic kmoins_memo/4.        % kmoins_memo(K, Kmoins, Signature, EmpreinteRs)

% un K qui voit alias/2 comme prédicat de K : K == none (la version seule, sans module), un module sans alias/2 et un nom de module qui
% n'hérite d'alias/2 que de `user` ou de `system` (un K simulé : kctx(k_essai, ...) des tests de la traduction) n'ont aucun alias réfuté.
% Un alias/2 (et toute l'interface) IMPORTÉ par K d'un autre module compte comme défini dans K : c'est ce que voient le noyau et le
% vérificateur (K:H, predicate_property(K:H, defined)) ; seul l'héritage de `user` ou de `system` est exclu (CE-2 de la contre-revue).
k_a_des_alias(K) :-
    K \== none, atom(K), current_module(K),
    predicate_property(K:alias(_, _), defined), \+ predicate_property(K:alias(_, _), built_in),
    \+ herite_de_user_ou_system(K, alias(_, _)).

% H est HÉRITÉ par K de `user` ou de `system` (le module par défaut de K) : K le résout par ce chemin sans le définir ni l'importer lui-même.
% SWI-Prolog ne le distingue pas d'un import explicite par une propriété (imported_from/1 rend le module d'origine, non `user`) : on
% compare donc la définition vue par K à celle que voient `user` et `system` (même module d'implémentation). Limite : un K qui importerait
% EXPLICITEMENT un prédicat que `user` importe aussi, du même module, est tenu pour héritier (aucun K de production ne le fait).
herite_de_user_ou_system(K, H) :-
    predicate_property(K:H, implementation_module(M)),
    M \== K,
    (   memberchk(M, [user, system])
    ->  true
    ;   K \== user, predicate_property(user:H, implementation_module(M))
    ).

alias_refutes(K, Rs) :-
    must_be(atom, K),
    (   k_a_des_alias(K)
    ->  signature_de_k(K, Sig),
        (   rs_memo(K, Sig, Rs0) -> Rs = Rs0
        ;   ouvrir_session(K),                           % les tables de K sont valides pour la signature lue (satisfaction.pl)
            calculer_alias_refutes(K, Rs0),
            retractall(rs_memo(K, _, _)), assertz(rs_memo(K, Sig, Rs0)),
            Rs = Rs0
        )
    ;   Rs = []
    ).

calculer_alias_refutes(K, Rs) :-
    findall(refute(alias(A, B), FA, distincts(X, Y, Src), FD),
            ( K:alias(A, B),
              \+ satisfaction:fait_certain(K, [], alias(A, B)),
              satisfaction:certainement_distincts(K, A, B, Src),
              temoin_distincts(K, A, B, Src, distincts(X, Y, Src)),
              satisfaction:fondement_de(K, alias(A, B), FA),
              satisfaction:fondement_de(K, distincts(X, Y, Src), FD) ),
            Rs0),
    sort(Rs0, Rs).

% le fait distincts/3 certain de source Src entre les classes d'alias certains de A et de B : le plus petit, tel que K le porte
% (certainement_distincts/4 n'en rend que la source ; il en existe un, sinon il ne réussirait pas)
temoin_distincts(K, A, B, Src, Fait) :-
    satisfaction:alias_liste(K, cert, [], A, Xs), satisfaction:alias_liste(K, cert, [], B, Ys),
    findall(F, ( member(X, Xs), member(Y, Ys), distincts_certain(K, X, Y, Src, F) ), Fs0),
    sort(Fs0, [Fait|_]).
distincts_certain(K, X, Y, Src, distincts(X, Y, Src)) :-
    K:distincts(X, Y, Src), satisfaction:fait_certain(K, [], distincts(X, Y, Src)).
distincts_certain(K, X, Y, Src, distincts(Y, X, Src)) :-
    K:distincts(Y, X, Src), satisfaction:fait_certain(K, [], distincts(Y, X, Src)).

% --- K⁻ ----------------------------------------------------------------------------------------------------------------------

k_sans_alias_refutes(K, Kmoins) :-
    alias_refutes(K, Rs), Rs \== [],
    signature_de_k(K, Sig), variant_sha1(Rs, Emp),
    atom_concat(K, '__sans_alias_refutes', Kmoins),
    (   kmoins_memo(K, Kmoins, Sig, Emp) -> true
    ;   construire_k_moins(K, Kmoins, Rs),
        retractall(kmoins_memo(K, _, _, _)), assertz(kmoins_memo(K, Kmoins, Sig, Emp))
    ).

% le module K⁻ : chaque prédicat défini dans K (importé d'un autre module compris, hors héritage de `user`/`system`) est un prédicat dynamique de K⁻ dont l'unique clause délègue à K ; alias/2
% délègue en retirant les alias réfutés. K est lu à l'exécution ('$origine'(K0), K0:H) : un module temporaire ne peut pas être référencé
% par une clause compilée (permission_error(reference, module, _)). Un K⁻ déjà là (K modifié) est vidé puis refait : ses clauses neuves
% changent sa signature (satisfaction:signature_de_k/2), donc invalident ses tables.
construire_k_moins(K, Km, Rs) :-
    k_a_des_alias(K),
    vider_module(Km),
    findall(N/A, ( current_predicate(_, K:H), predicate_property(K:H, defined), \+ herite_de_user_ou_system(K, H),
                   functor(H, N, A), N/A \== alias/2 ),
            Ps0),
    sort(Ps0, Ps),
    dynamic(Km:'$origine'/1), dynamic(Km:alias/2), dynamic(Km:'$alias_refute'/2),
    assertz(Km:'$origine'(K)),
    forall(member(N/A, Ps),
           ( functor(H, N, A), dynamic(Km:N/A), assertz(Km:(H :- '$origine'(K0), K0:H)) )),
    forall(member(refute(alias(A, B), _, _, _), Rs), assertz(Km:'$alias_refute'(A, B))),
    assertz(Km:(alias(A, B) :- '$origine'(K0), K0:alias(A, B), \+ '$alias_refute'(A, B))).

%!  oublier_k_moins(+K)    oublie les mémos de K et vide le module K⁻ (K temporaire détruit, ou test). SWI-Prolog ne détruit pas un module nommé : il reste
%   là, vide (aucune clause), jusqu'à la fin du processus.
oublier_k_moins(K) :-
    must_be(atom, K),
    atom_concat(K, '__sans_alias_refutes', Km),
    retractall(kmoins_memo(K, _, _, _)), retractall(rs_memo(K, _, _)),
    vider_module(Km).

vider_module(Km) :-
    (   current_module(Km)
    ->  forall(( current_predicate(_, Km:H), \+ predicate_property(Km:H, imported_from(_)),
                 predicate_property(Km:H, dynamic) ),
               retractall(Km:H))
    ;   true
    ).

% --- Le rendu -----------------------------------------------------------------------------------------------------------------

texte_alias_refutes(Rs0, Texte) :-
    must_be(list, Rs0),
    (   Rs0 == [] -> domain_error(alias_refutes_non_vide, Rs0) ; true ),
    maplist(refute_valide, Rs0),
    sort(Rs0, Rs),
    maplist(texte_refute, Rs, Ts),
    atomic_list_concat(Ts, '; ', Texte0),
    atom_string(Texte0, Texte).
refute_valide(R) :-
    (   R = refute(alias(_, _), _, distincts(_, _, _), _) -> true ; domain_error(alias_refute, R) ).
texte_refute(refute(Al, FA, Di, FD), T) :-
    format(string(T), "~q [fondement ~q] réfuté par ~q [fondement ~q]", [Al, FA, Di, FD]).

% --- Les alias réfutés pertinents --------------------------------------------------------------------------------------------

% alias_refutes_pertinents(+K, +Preuves, -Rs, -Restreint) : voir l'en-tête. Les composantes sont celles de K complet (alias quelconques :
% satisfaction:alias_liste/5, mode tout), jamais celles de K⁻.
alias_refutes_pertinents(K, Preuves, Rs, Restreint) :-
    must_be(atom, K), must_be(list, Preuves),
    alias_refutes(K, Tous),
    (   Tous == [] -> Rs = [], Restreint = oui
    ;   ouvrir_session(K),
        candidats_des_preuves(K, Preuves, Cands),
        composantes_des(K, Cands, Comp),
        findall(R, ( member(R, Tous), R = refute(alias(A, B), _, _, _), once(( ord_memberchk(A, Comp) ; ord_memberchk(B, Comp) )) ), Rs0),
        (   Rs0 \== [] -> Rs = Rs0, Restreint = oui
        ;   Rs = Tous, Restreint = non
        )
    ).

% les identifiants candidats : les sous-termes atomiques des preuves, et les individus que K désigne pour chacun d'eux comme clé
candidats_des_preuves(K, Preuves, Cands) :-
    findall(A, ( member(P, Preuves), atomique_de(P, A) ), As0), sort(As0, As),
    (   predicate_property(K:designe(_, _, _), defined)
    ->  findall(I, ( member(C, As), K:designe(_, C, I) ), Is0)
    ;   Is0 = []
    ),
    append(As, Is0, Cs0), sort(Cs0, Cands).
atomique_de(T, A) :-
    (   atomic(T) -> ( atom(T) -> A = T ; string(T) -> atom_string(A, T) )
    ;   compound(T), compound_name_arguments(T, _, Args), member(X, Args), atomique_de(X, A)
    ).

% la réunion des composantes d'alias quelconques des candidats (liste triée)
composantes_des(K, Cands, Comp) :-
    findall(Y, ( member(I, Cands), satisfaction:alias_liste(K, tout, [], I, Ys), member(Y, Ys) ), Ys0),
    sort(Ys0, Comp).

% --- La qualification d'un code ----------------------------------------------------------------------------------------------

qualification_alias_refutes(K, Preuves, VerdictsMoins, Q) :-
    must_be(list, Preuves), must_be(list, VerdictsMoins),
    alias_refutes(K, Tous),
    (   Tous == [] -> Q = aucun
    ;   Preuves == [] -> domain_error(code_etabli_avec_preuves, Preuves)
    ;   alias_refutes_pertinents(K, Preuves, Rs, Restreint),
        texte_alias_refutes(Rs, Texte0),
        (   Restreint == oui -> Texte = Texte0
        ;   format(string(Texte), "~s (liste non restreinte)", [Texte0])
        ),
        length(Preuves, N),
        maplist(verdict_moins_de(VerdictsMoins), Preuves, Vs),
        qualifier(Vs, N, Texte, Q)
    ).

% le verdict K⁻ d'une preuve : accepte | rejete(Raisons) | non_verifie | absent (aucun verdict noté)
verdict_moins_de(Verdicts, P, V) :-
    variant_sha1(P, H),
    (   memberchk(H-V0, Verdicts)
    ->  (   verdict_valide(V0) -> V = V0 ; domain_error(verdict_sans_alias_refutes, V0) )
    ;   V = absent
    ).
verdict_valide(accepte).
verdict_valide(non_verifie).
verdict_valide(rejete(Rs)) :- is_list(Rs).

% les cas 2 à 5 de la spécification, dans cet ordre
qualifier(Vs, N, Texte, Q) :-
    (   memberchk(accepte, Vs)
    ->  Q = independante_observee
    ;   forall(member(V, Vs), V == rejete([incompatibilites]))
    ->  Q = depend(N, Texte)
    ;   findall(R, ( member(rejete(Rs), Vs), Rs \== [incompatibilites], member(R, Rs) ), Ms0), Ms0 \== []
    ->  sort(Ms0, Ms),
        atomic_list_concat(Ms, ', ', M),
        format(string(Raison), "alias réfuté : rejet sans les alias réfutés pour un autre motif (~w) ; alias réfutés : ~s", [M, Texte]),
        Q = autre_motif(Raison)
    ;   include([V]>>( V = rejete(_) ), Vs, Examinees), length(Examinees, Ex),
        Q = incomplet(Ex, N, Texte)
    ).
