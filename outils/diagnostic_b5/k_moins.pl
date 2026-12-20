:- encoding(utf8).
/*  K⁻ : le module de K privé de ses alias réfutés (docs/mesures/ETUDE_B5_F2L1_1912.md, § 2.0 ; SPEC_CE.md, § 2).

    Un alias réfuté de K est un fait alias(A, B) visible dans K dont le fondement n'est pas certain (attestee/1 ou postulat/2 : certains ;
    hypothese/3 : non certain) et dont les extrémités sont certainement distinctes (critere_b5:aretes_refutees/2, « aux alias certains près »).
    K⁻ est un module dérivé, en mémoire, qui délègue à K chaque prédicat de l'interface K qu'il définit, sauf alias/2, que K⁻ rend filtré.
    Les fondements, la version, le mode et les désignations de K sont ceux de K : seule la lecture de alias/2 change. Les tables du noyau
    sont indexées par module : K⁻ n'en partage aucune avec K (même version de K, module distinct).

    Cet outil est hors production : il ne remplace pas le futur oedipamaas/socle/alias_refutes.pl (SPEC_CE.md, § 5), qu'il n'importe pas.

    avec_k_moins(+K, +Rs, :But)   Rs = les arêtes A-B réfutées de K (critere_b5:aretes_refutees/2). Si Rs = [] : K⁻ = K, But est appelé
                                  avec K (aucun module construit, aucun coût). Sinon But est appelé avec un module temporaire K⁻, détruit
                                  ensuite.
    interface_k(-Predicats)       les prédicats que K⁻ délègue (N/A), ceux que lisent le noyau et le vérificateur  */
:- module(k_moins, [ avec_k_moins/3, interface_k/1, predicats_delegues/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(modules)).

:- meta_predicate avec_k_moins(+, +, 1).

% l'interface de K lue par le noyau et le vérificateur (docs/NOYAU_0_4.md, § 1 et § 6)
interface_k([sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, mode/1, usage/1,
             cle_de_nom/2, alias/2, distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]).

% les prédicats de l'interface que K définit
predicats_delegues(K, Ps) :-
    must_be(atom, K),
    interface_k(Is),
    include(defini_dans(K), Is, Ps).

defini_dans(K, N/A) :- functor(H, N, A), catch(predicate_property(K:H, defined), _, fail).

avec_k_moins(K, Rs, But) :-
    must_be(atom, K), must_be(list, Rs),
    (   Rs == [] -> call(But, K)
    ;   maplist([R]>>( R = A-B, atomic(A), atomic(B) ), Rs) -> in_temporary_module(Km, k_moins:construire(Km, K, Rs), call(But, Km))
    ;   domain_error(liste_d_aretes, Rs)
    ).

construire(Km, K, Rs) :-
    predicats_delegues(K, Ps),
    (   memberchk(alias/2, Ps) -> true
    ;   throw(error(existence_error(predicat, K:alias/2), context(k_moins:construire/3, 'K sans alias/2 : aucune arête à retirer'))) ),
    forall(member(N/A, Ps), dynamic(Km:N/A)),
    dynamic(Km:alias_retire_/2),
    dynamic(Km:origine_/1),
    forall(member(A-B, Rs), assertz(Km:alias_retire_(A, B))),
    assertz(Km:origine_(K)),
    % K est lu à l'exécution (K0:But) : un module temporaire ne peut pas être référencé par une clause compilée
    forall(( member(N/A, Ps), N/A \== alias/2 ), ( functor(H, N, A), assertz(Km:(H :- origine_(K0), K0:H)) )),
    assertz(Km:(alias(X, Y) :- origine_(K0), K0:alias(X, Y), \+ alias_retire_(X, Y))).
