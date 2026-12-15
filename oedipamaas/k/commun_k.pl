:- encoding(utf8).
/*  Ce que partagent les opérations de K : l'accès à la configuration, les identifiants stables (fichier, relation,
    jugement) et les erreurs de configuration.  */
:- module(k_commun, [ cfg_valeur/3, cfg_option/4, cfg_termes/3,
                      id_fichier/3, id_relation/5, id_court/2,
                      id_wn/3, noeud_wn/2,
                      erreur_config/2, nom_base/2, ajouter_unique/3,
                      mode_k/1, modes_connus/1, usages_connus/1, version_de_k/6, forme_blanche/1, violation_e2/3,
                      jugement_recevable/1, source_nommee/1, methode_nommee/1, source_d_essai/1, postulat_complet/1,
                      cfg_typee/4, controler_interface/3, ids_declares/2
                    ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(crypto)).
:- use_module(format_k).
:- use_module(cles, [blanc/1]).
:- use_module(library(ordsets)).
:- use_module('../socle/protocole', [langues/1]).

% Cfg est la liste des termes lus dans la configuration (lire_k, schéma config).
cfg_valeur(Cfg, Cle, V) :-
    (   memberchk(config(Cle, V0), Cfg) -> V = V0
    ;   erreur_config(Cle, 'clé de configuration absente')
    ).
cfg_option(Cfg, Cle, Defaut, V) :- ( memberchk(config(Cle, V0), Cfg) -> V = V0 ; V = Defaut ).
cfg_termes(Cfg, Foncteur/Arite, Termes) :-
    functor(Modele, Foncteur, Arite), findall(Modele, member(Modele, Cfg), Termes).

erreur_config(Cle, Detail) :- throw(error(k_lecture('INV-E1', configuration(Cle), Detail), _)).

nom_base(Chemin, Nom) :- file_base_name(Chemin, Nom0), atom_string(Nom, Nom0).

% f:<ressource>:<nom du fichier>
id_fichier(Ress, Nom, Id) :- file_base_name(Nom, B), format(atom(Id), 'f:~w:~w', [Ress, B]).

% l'identifiant d'une relation ne dépend ni de la ligne ni du fichier : il ne dépend que de ce qu'elle dit
id_relation(Espece, Args, Methode, Origine, Id) :-
    empreinte_terme(rel(Espece, Args, Methode, Origine), H), id_court(H, C), atom_concat('rel:', C, Id).
id_court(Hex, C) :- sub_atom(Hex, 0, 24, _, C).

% wn30:<offset>-<pos>
id_wn(Offset, Pos, Id) :- format(atom(Id), 'wn30:~w-~w', [Offset, Pos]).
% le noeud entier du noyau (docs/NOYAU.md, § 2) : la convention de l'édition Prolog de WordNet, préfixe 1 (n), 2 (v),
% 3 (a, s), 4 (r) devant le décalage
noeud_wn(Id, Noeud) :-
    atom(Id), atom_concat('wn30:', Reste, Id), sub_atom(Reste, 9, 1, 0, Pos), sub_atom(Reste, 0, 8, _, Off0),
    sub_atom(Reste, 8, 1, _, '-'), atom_number(Off0, Off),
    prefixe_pos(Pos, P), Noeud is P * 100000000 + Off.
prefixe_pos(n, 1). prefixe_pos(v, 2). prefixe_pos(a, 3). prefixe_pos(s, 3). prefixe_pos(r, 4).

ajouter_unique(X, L, L) :- memberchk(X, L), !.
ajouter_unique(X, L, [X|L]).

% --- le mode de compilation, l'usage, la version de K ---------------------------------------------------------------------
% attestees_seules : mode conservateur de référence (docs/NOYAU_0_4.md, § 1.4 ; SPECIFICATION_K.md, § 7.1) : seuls les faits certains
% (relations attestées et non contestées, sur des jugements recevables, et postulats) sont visibles, et un (langue, catégorie, clé) dont un
% sens est non attesté, contesté ou ouvert n'a aucun sens visible (mot retenu, PAR LANGUE).
% complet : toutes les relations non rejetées sont visibles, avec leur fondement (K:fondement/2) ; un sens ouvert est le nœud ouvert(Id).
mode_k(attestees_seules).
mode_k(complet).
modes_connus([attestees_seules, complet]).
usages_connus([normal, tests]).

%!  version_de_k(+NomDuKNomme, +EmpreinteDuManifeste, +Mode, +Perimetre, +Usage, -Version)  la valeur de K:version/1 : le nom du K nommé, le mode, le périmètre et
%   l'usage sont ceux du manifeste et du K nommé (jamais ceux du code), et un mode inconnu est refusé par le chargeur. La version nomme le K nommé (revue de sûreté du
%   07/12, C2 : elle nommait tout K « k_verticale ») ; elle entre dans la signature de K (point 14), qui change donc pour tout K compilé. L'adaptateur du K historique
%   a sa propre version.
version_de_k(Nom, Empreinte, Mode, Perimetre, Usage, V) :-
    format(atom(V), '~w ; noyau 0.4 ; specification 0.3 ; mode(~w) ; perimetre(~w) ; usage(~w) ; empreinte(~w)',
           [Nom, Mode, Perimetre, Usage, Empreinte]).

% --- les jugements recevables (INV-Q1) ----------------------------------------------------------------------------------------
% `attestee` et `rejetee` ont une source nommée et une méthode nommée ; sinon le jugement n'est pas recevable : il ne fonde aucun
% statut. Un jugement `proposee` n'a pas cette exigence.
jugement_recevable(jugement(_, _, S, Src, M, _, _, _, _, _)) :-
    (   memberchk(S, [attestee, rejetee]) -> source_nommee(Src), methode_nommee(M) ; true ).
source_nommee(personne(N)) :- N \== '', N \== anonyme.
source_nommee(ressource(N)) :- N \== '', N \== anonyme.
methode_nommee(M) :- M \== '', M \== aucune, M \== anonyme.

% un relecteur d'essai : le manifeste porte alors usage(tests)
source_d_essai(personne(N)) :- atom(N), sub_atom(N, 0, _, _, fixture_).

% --- un postulat de référence complet (INV-P1, § 2.5) ---------------------------------------------------------------------
postulat_complet(postulat(Id, Enonce, Justif, Version, Cas, Contre)) :-
    forall(member(X, [Id, Enonce, Justif, Version]), ( atom(X), X \== '' )),
    Cas = [_|_], Contre = [_|_],
    forall(member(X, Cas), ( atom(X), X \== '' )),
    forall(member(X, Contre), ( atom(X), X \== '' )).

% --- une configuration typée : une valeur mal formée est une entrée mal formée (code 2) -------------------------------------
cfg_typee(Cfg, Cle, Type, V) :-
    cfg_valeur(Cfg, Cle, V),
    (   is_of_type(Type, V) -> true
    ;   erreur_config(Cle, valeur_mal_typee(Type, V))
    ).

% une forme d'origine vide ou faite seulement d'espaces (INV-E2) : une violation primaire, jamais une entrée vide (§ 6.3).
% Le lecteur ne retient pas l'entrée ; il rapporte la violation avec la provenance de la ligne ou du noeud lu.
forme_blanche(F) :- atom_codes(F, Cs), forall(member(C, Cs), blanc(C)).
violation_e2(Prov, Detail, violation('INV-E2', primaire, Prov, Detail)).

% --- les invariants de l'interface 0.4 d'un module K (docs/NOYAU_0_4.md, § 1.3) ----------------------------------------------------------
%!  controler_interface(+K, +Mots, -Violations)
%   INV-K1 (fondement/2 est total et fonctionnel sur les faits visibles : exactement une solution), INV-K2 (inclus(A,B) => sous(A,B)) et
%   INV-K3 (aucun atome n'est à la fois un nœud, K:concept/1, et un mot qui a des sens) et INV-K4 (un mot retenu, K:retenu/3, n'a aucun
%   exhaustif/1, et ses sens/4 visibles sont tous certains : point 10 ; un K qui ne définit pas retenu/3 vaut retenu/3 vide) et INV-K5 (aucun alias certain entre deux individus certainement distincts : NOYAU_0_4.md, § 6 ; un K qui ne définit pas distincts/3 n'a rien à contrôler) et INV-K6 (K:lexique_partiel(L) n'est déclaré que pour une langue que le noyau traite, protocole:langues/1 : point 13 ; un K qui ne définit pas lexique_partiel/1 vaut vide) d'un module K (le K compilé, l'adaptateur historique,
%   un K d'essai). Mots : une liste L-Cat-Mot, les mots dont on contrôle les faits sens/4, retenu/3 et exhaustif/1 ; les pas sous/inclus sont tous
%   énumérés. Violations : une liste triée de violation(Regle, primaire, Objet, Detail).
controler_interface(K, Mots, Violations) :-
    findall(V, invariant_interface(K, Mots, V), Vs0), sort(Vs0, Violations).

invariant_interface(K, Mots, V) :-
    (   fait_visible(K, Mots, Fait),
        fondement_unique(K, Fait, Det), Det \== ok,
        V = violation('INV-K1', primaire, Fait, Det)
    ;   call(K:inclus(A, B)), \+ call(K:sous(A, B)),
        V = violation('INV-K2', primaire, inclus(A, B), sans_sous)
    ;   member(L-Cat-Mot, Mots), atom(Mot), call(K:concept(Mot)), call(K:sens(L, Cat, Mot, _)),
        V = violation('INV-K3', primaire, Mot, noeud_et_mot_a_des_sens(L, Cat))
    ;   member(L-Cat-Mot, Mots), atom(Mot), predicate_property(K:retenu(_, _, _), defined), call(K:retenu(L, Cat, Mot)),
        (   call(K:exhaustif(sens(L, Cat, Mot))) -> Det = exhaustif_visible
        ;   call(K:sens(L, Cat, Mot, N)), \+ fondement_certain_k(K, sens(L, Cat, Mot, N)) -> Det = sens_visible_non_certain(N)
        ),
        V = violation('INV-K4', primaire, Mot, mot_retenu_et(Det, L, Cat))
    ;   predicate_property(K:lexique_partiel(_), defined), call(K:lexique_partiel(L)), langues(Ls), \+ memberchk(L, Ls),
        V = violation('INV-K6', primaire, lexique_partiel(L), langue_non_traitee)
    ;   % INV-K5 (NOYAU_0_4.md, § 6) : aucun alias certain entre deux individus certainement distincts (un K sans distincts/3 n'a rien à contrôler)
        predicate_property(K:distincts(_, _, _), defined), predicate_property(K:alias(_, _), defined),
        catch(findall(A-B-S, call(K:distincts(A, B, S)), Ds), error(instantiation_error, _), fail),
        member(A-B-S, Ds), fondement_certain_k(K, distincts(A, B, S)), alias_certains_relies(K, A, B),
        V = violation('INV-K5', primaire, distincts(A, B, S), extremites_reliees_par_des_alias_certains)
    ).

% deux identifiants reliés par des alias certains (fondement attestee ou postulat), dans les deux sens, par fermeture
alias_certains_relies(K, A, B) :- alias_certains_fermeture(K, [A], [A], F), memberchk(B, F), !.
alias_certains_fermeture(_, [], Vus, Vus) :- !.
alias_certains_fermeture(K, [X|Q], Vus, F) :-
    findall(Y, ( voisin_alias_certain(K, X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(Vus, Ys, Vus1), append(Q, Ys, Q1), alias_certains_fermeture(K, Q1, Vus1, F).
voisin_alias_certain(K, X, Y) :- call(K:alias(X, Y)), fondement_certain_k(K, alias(X, Y)).
voisin_alias_certain(K, X, Y) :- call(K:alias(Y, X)), fondement_certain_k(K, alias(Y, X)).

% un fait visible dont le fondement est certain (attestee/1 ou postulat/2) ; sans fondement, ou à fondement hypothétique : non certain
fondement_certain_k(K, Fait) :-
    catch(findall(F, call(K:fondement(Fait, F)), Fs), error(_, _), fail),
    Fs = [F0], ( F0 = attestee(_) ; F0 = postulat(_, _) ), !.

% les faits visibles contrôlés : les sens et l'exhaustivité des mots donnés, tous les pas
fait_visible(K, Mots, sens(L, Cat, Mot, N)) :- member(L-Cat-Mot, Mots), call(K:sens(L, Cat, Mot, N)).
fait_visible(K, Mots, exhaustif(sens(L, Cat, Mot))) :- member(L-Cat-Mot, Mots), call(K:exhaustif(sens(L, Cat, Mot))).
fait_visible(K, _, inclus(A, B)) :- call(K:inclus(A, B)).
% les faits de la tranche 2 (NOYAU_0_4.md, § 6) : un K qui ne définit pas designe/3, alias/2, distincts/3 les a vides
% designe/3 d'un K à désignation non énumérable (la convention de la clé de l'adaptateur : une infinité de clés) lève une erreur d'instanciation : ses faits ne
% sont alors pas énumérés (ils sont fondés un à un par fondement/2, mais ne se contrôlent pas en bloc)
fait_visible(K, _, designe(L, C, I)) :-
    predicate_property(K:designe(_, _, _), defined),
    catch(call(K:designe(L, C, I)), error(instantiation_error, _), fail).
% exhaustif(designe(L, C)) : de même, énumérable seulement pour un K qui le dit clés par clés
fait_visible(K, _, exhaustif(designe(L, C))) :-
    predicate_property(K:exhaustif(_), defined),
    catch(call(K:exhaustif(designe(L, C))), error(instantiation_error, _), fail), nonvar(L), nonvar(C).
fait_visible(K, _, alias(A, B)) :- predicate_property(K:alias(_, _), defined), call(K:alias(A, B)).
fait_visible(K, _, distincts(A, B, S)) :- predicate_property(K:distincts(_, _, _), defined), call(K:distincts(A, B, S)).

% exactement une solution de K:fondement/2 : ok | fondement_absent(Fait) | fondement_multiple(Fait)
fondement_unique(K, Fait, Det) :-
    catch(findall(F, call(K:fondement(Fait, F)), Fs), error(E, _), Err = E),
    (   nonvar(Err) -> Det = Err
    ;   Fs = [_] -> Det = ok
    ;   Fs == [] -> Det = fondement_absent(Fait)
    ;   Det = fondement_multiple(Fait)
    ).

%!  ids_declares(+Liste, -Ids)  les identifiants d'une liste de sens déclarée (INV-X2) : un sens ouvert ouvert(Id) compte pour Id ; triés
ids_declares(Liste, Ids) :-
    findall(I, ( member(S, Liste), ( S = ouvert(I) -> true ; I = S ) ), Is), sort(Is, Ids).
