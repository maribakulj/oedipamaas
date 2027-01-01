/*  La fidélité de chaque version linguistique d'un libellé (option C de VER-26 ; règle : « Fidélité de chaque version d'un libellé », v0.2,
    § 1 et 3). Un code (N, LQ), prouvé par la définition en LQ, n'est établi que si la version LQ est suffisante : attestée, ou seule présente.
    Aucune langue n'est nommée ici : les langues sont celles de l'édition chargée (iconclass:libelle/3).

    langues_de_l_edition(-Ls)
        Toutes les langues de iconclass:libelle/3, triées ; calculées une fois, recalculées quand la base change (génération du prédicat).
        Base sans libellé : existence_error.

    etats_des_versions(+N, -Etats)
        Etats : [version(L, Etat, MemeTexte)], une par langue de l'édition, triée par L (§ 1.1) ; Etat, le premier qui s'applique :
          absente                aucun libellé non vide de N dans L (un libellé fait de blancs seulement est vide) ;
          contredite(Source)     un libellé présent dont un témoin de contenu établit l'erreur : un défaut du registre pour (N, L)
                                 (defauts_ressource:defaut_ressource/4, si le module est chargé : Source = defaut_de_ressource(Id, Categorie)),
                                 ou une entrée version_exclue(N, L, Source) de la politique (Source telle quelle). Le défaut prime ; sinon la
                                 première source d'exclusion dans l'ordre des termes. Une exclusion est un témoin de contenu sur (N, L) :
                                 elle vaut quelle que soit la signature et ne dépend d'aucune attestation (amendement A1) ;
          non_formalisee(R)      présent, non contredit, sans définition « compilee » : R = langue_sans_compilation (aucune ligne (N, L)
                                 dans requetes_index:requete_compilee/8), ou le statut de compilation ;
          formalisee             présent, non contredit, de définition « compilee ».
        MemeTexte : les autres langues dont les libellés non vides de N sont exactement les mêmes textes (signalé, sans effet sur l'état).
        Suppose l'état du registre connu : chargé, ou absent et déclaré tel. Seul, ce prédicat est descriptif : il rend ce qui est chargé, et
        « aucun défaut » si rien ne l'est. L'exigence est posée par codage.pl avant tout « etabli » (exiger_etat_du_registre/0) ; il en va de
        même pour decision_des_versions/5.

    La politique des versions : chaque clause de versions_attestees/1 est une liste d'entrées
        version_attestee(Signature, Langue, notations(Notations), qualification(Id, Date, Reference))
        version_exclue(Notation, Langue, Source)
    Signature : chaîne canonique (signature_famille.pl) ; Langue, Notation : atomes ; Source, Id, Date, Reference : termes clos non vides.
    Notations : la population figée de l'attestation, liste propre et non vide d'atomes renseignés (ni vides ni faits de blancs),
    strictement croissante dans l'ordre standard. C'est un plafond : une notation hors de la liste n'est pas couverte (comme si
    l'attestation n'existait pas), une notation de la liste dont la signature diffère, absente de l'édition ou non compilée, ne l'est
    pas non plus, sans erreur ; une exclusion ou un défaut du registre prime. Toute autre forme, celle sans population comprise, est
    une erreur.
    Vide par défaut. politique_des_versions(-Entrees) : triées ; une entrée mal formée est une erreur, jamais ignorée.

    decision_des_versions(+N, +LQ, +Type, +Requete, -Decision) (§ 1.3)
        versions_etablies(attestee(Id))   la version LQ est formalisee et la signature exacte de (Type, Requete) a une attestation dans LQ
                                          dont la population contient N (plusieurs : celle dont le terme qualification est le premier dans
                                          l'ordre standard, quels que soient l'ordre d'écriture et les populations) ; les autres versions
                                          ne bloquent plus ;
        versions_etablies(seule)          LQ formalisee, sans attestation, et aucune autre version présente ;
        versions_non_etablies([L-Etat])   sinon : les versions bloquantes, triées par langue : la version LQ si elle n'est pas formalisee
                                          (contredite, non formalisée ou absente : jamais établie, même attestée ou seule), et chaque autre
                                          version présente (formalisee comprise : le moteur ne constate le code que par LQ).
        Une notation sans libellé dans aucune langue n'a pas de version qui l'établisse : versions_non_etablies([LQ-absente]) (A3).
        Une base sans aucune langue : existence_error, jamais une décision (A2).

    plafond_des_versions(+Decision, +Statut0, -Statut)   pur : etabli devient etablissable quand la décision n'est pas versions_etablies(_) ;
        tous les autres statuts sont inchangés. La règle ne peut que retirer des « etabli » (§ 1.4).  */
:- module(versions_libelle, [ langues_de_l_edition/1, etats_des_versions/2, politique_des_versions/1,
                              decision_des_versions/5, plafond_des_versions/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(signature_famille, [signature/3, signature_valide/1]).

% --- Les langues de l'édition ------------------------------------------------------------------------------------------

:- dynamic langues_memo/2.                  % langues_memo(Cle, Ls) : Cle dit l'état de la base au moment du calcul

edition_chargee :- predicate_property(iconclass:libelle(_, _, _), defined).

cle_de_l_edition(G-C) :-
    ( predicate_property(iconclass:libelle(_, _, _), last_modified_generation(G)) -> true ; G = 0 ),
    ( predicate_property(iconclass:libelle(_, _, _), number_of_clauses(C)) -> true ; C = 0 ).

langues_de_l_edition(Ls) :-
    (   edition_chargee -> true
    ;   existence_error(edition_iconclass, iconclass:libelle/3)
    ),
    cle_de_l_edition(Cle),
    (   langues_memo(Cle, Ls0) -> true
    ;   with_mutex(versions_libelle_langues, memoriser_les_langues(Cle, Ls0))
    ),
    Ls = Ls0.

memoriser_les_langues(Cle, Ls) :-
    findall(L, iconclass:libelle(_, L, _), Ls1),
    sort(Ls1, Ls),
    ( Ls == [] -> existence_error(edition_iconclass, iconclass:libelle/3) ; true ),
    retractall(langues_memo(_, _)),
    assertz(langues_memo(Cle, Ls)).

% --- La politique des attestations -------------------------------------------------------------------------------------

:- dynamic versions_attestees/1.

politique_des_versions(Entrees) :-
    findall(Es, versions_attestees(Es), Listes),
    maplist(must_be(list), Listes),
    append(Listes, Toutes),
    maplist(controler_entree, Toutes),
    sort(Toutes, Entrees).

controler_entree(E) :-
    (   nonvar(E), E = version_attestee(Sig, L, P, Q), string(Sig), atom(L), nonvar(P), P = notations(Ns), population(Ns),
        nonvar(Q), Q = qualification(Id, Date, Ref), maplist(renseigne, [L, Id, Date, Ref])
    ->  % la garde de codage:controler_entree/1 (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 16.2) : aucune famille à branche
        ( sub_string(Sig, _, _, _, "relationnelle(") -> domain_error(famille_sans_branche, E) ; true ),
        ( signature_valide(Sig) -> true ; domain_error(signature_de_famille, E) )
    ;   nonvar(E), E = version_exclue(N, L, Source), atom(N), atom(L), maplist(renseigne, [N, L, Source])
    ->  true
    ;   domain_error(entree_de_la_politique_des_versions, E)
    ).

% la population d'une attestation : liste propre, non vide, d'atomes renseignés, strictement croissante (donc sans doublon)
population(Ns) :-
    is_list(Ns), Ns = [_|_], maplist(notation_renseignee, Ns), sort(Ns, Tries), Tries == Ns.

notation_renseignee(N) :- atom(N), renseigne(N).

% un terme clos et non vide : ni [], ni un texte vide ou fait de blancs
renseigne(T) :- ground(T), T \== [], \+ ( ( atom(T) ; string(T) ), blanc(T) ).

blanc(T) :-
    string_codes(T, Cs),
    forall(member(C, Cs), ( code_type(C, space) -> true ; memberchk(C, [0xA0, 0x2007, 0x202F]) )).

% --- L'état de chaque version ------------------------------------------------------------------------------------------

etats_des_versions(N, Etats) :-
    must_be(atom, N),
    langues_de_l_edition(Ls),
    politique_des_versions(Politique),
    findall(L-Ts, ( member(L, Ls), textes(N, L, Ts) ), LTs),
    maplist(etat_de_version(N, Politique, LTs), LTs, Etats).

% les textes non vides de N en L, en ensemble
textes(N, L, Ts) :-
    findall(S, ( iconclass:libelle(N, L, T), text_to_string(T, S), \+ blanc(S) ), Ss),
    sort(Ss, Ts).

etat_de_version(N, Politique, LTs, L-Ts, version(L, Etat, Memes)) :-
    (   Ts == [] -> Etat = absente, Memes = []
    ;   findall(L2, ( member(L2-Ts2, LTs), L2 \== L, Ts2 == Ts ), Memes),
        etat_present(N, L, Politique, Etat)
    ).

etat_present(N, L, Politique, Etat) :-
    (   contradiction(N, L, Politique, Source) -> Etat = contredite(Source)
    ;   statut_de_compilation(N, L, St),
        ( St == compilee -> Etat = formalisee ; Etat = non_formalisee(St) )
    ).

contradiction(N, L, Politique, Source) :-
    (   defaut(N, L, Source) -> true
    ;   findall(S, member(version_exclue(N, L, S), Politique), Ss0),
        sort(Ss0, [Source|_])
    ).

defaut(N, L, defaut_de_ressource(Id, Categorie)) :-
    predicate_property(defauts_ressource:defaut_ressource(_, _, _, _), defined),
    findall(I-C, defauts_ressource:defaut_ressource(N, L, I, C), Ds0),
    sort(Ds0, [Id-Categorie|_]).

% le statut de la ligne (N, L) de l'index ; aucune ligne : langue_sans_compilation. Deux statuts différents : une erreur
statut_de_compilation(N, L, Statut) :-
    (   predicate_property(requetes_index:requete_compilee(_, _, _, _, _, _, _, _), defined) -> true
    ;   existence_error(index_des_requetes, requetes_index:requete_compilee/8)
    ),
    findall(St, requetes_index:requete_compilee(N, L, _, _, _, St, _, _), Sts0),
    sort(Sts0, Sts),
    (   Sts == [] -> Statut = langue_sans_compilation
    ;   Sts = [Statut] -> true
    ;   domain_error(statut_de_compilation_unique, N-L-Sts)
    ).

% --- La décision et le plafond -----------------------------------------------------------------------------------------

decision_des_versions(N, LQ, Type, Requete, Decision) :-
    must_be(atom, N), must_be(atom, LQ),
    etats_des_versions(N, Etats),
    ( memberchk(version(LQ, EtatLQ, _), Etats) -> true ; EtatLQ = absente ),
    findall(L-E, ( member(version(L, E, _), Etats), L \== LQ, E \== absente ), Autres),
    (   EtatLQ \== formalisee
    ->  msort([LQ-EtatLQ|Autres], Bloquantes),
        Decision = versions_non_etablies(Bloquantes)
    ;   attestation(N, LQ, Type, Requete, Id)
    ->  Decision = versions_etablies(attestee(Id))
    ;   Autres == []
    ->  Decision = versions_etablies(seule)
    ;   Decision = versions_non_etablies(Autres)
    ).

% la signature n'est calculée que si une attestation dans la langue de la requête contient la notation
attestation(N, LQ, Type, Requete, Id) :-
    politique_des_versions(Politique),
    include(attestation_de(N, LQ), Politique, Attestations),
    Attestations \== [],
    signature(Type, Requete, Sig),
    findall(Q, member(version_attestee(Sig, LQ, _, Q), Attestations), Qualifications),
    msort(Qualifications, [qualification(Id, _, _)|_]).          % le départage : la qualification seule, jamais la population

attestation_de(N, LQ, version_attestee(_, L, notations(Ns), _)) :- L == LQ, memberchk(N, Ns).

plafond_des_versions(Decision, Statut0, Statut) :-
    must_be(nonvar, Decision),
    (   Decision = versions_etablies(Motif), nonvar(Motif), ( Motif = seule -> true ; Motif = attestee(_) )
    ->  Statut = Statut0
    ;   Decision = versions_non_etablies(Bloquantes), is_list(Bloquantes)
    ->  ( Statut0 == etabli -> Statut = etablissable ; Statut = Statut0 )
    ;   domain_error(decision_des_versions, Decision)
    ).
