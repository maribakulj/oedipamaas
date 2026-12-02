:- encoding(utf8).
/*  Ce que partagent les opérations de K : l'accès à la configuration, les identifiants stables (fichier, relation,
    jugement) et les erreurs de configuration.  */
:- module(k_commun, [ cfg_valeur/3, cfg_option/4, cfg_termes/3,
                      id_fichier/3, id_relation/5, id_court/2,
                      id_wn/3, noeud_wn/2,
                      erreur_config/2, nom_base/2, ajouter_unique/3,
                      mode_k/1, modes_connus/1, usages_connus/1, version_de_k/4, forme_blanche/1, violation_e2/3,
                      jugement_recevable/1, source_nommee/1, methode_nommee/1, source_d_essai/1, postulat_complet/1,
                      cfg_typee/4
                    ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(crypto)).
:- use_module(format_k).
:- use_module(cles, [blanc/1]).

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
% attestees_seules : mode intérimaire (docs/SPECIFICATION_K.md, § 7.1) ; seules les relations attestées et non contestées, sur
% des jugements recevables, sont des appuis, et un mot n'est visible que si tout son inventaire de sens est attesté
mode_k(attestees_seules).
modes_connus([attestees_seules]).
usages_connus([normal, tests]).

%!  version_de_k(+EmpreinteDuManifeste, +Mode, +Usage, -Version)  la valeur de K:version/1 : le mode et l'usage sont ceux du
%   manifeste (jamais ceux du code), et un mode inconnu est refusé par le chargeur
version_de_k(Empreinte, Mode, Usage, V) :-
    format(atom(V), 'k_verticale 0.1 ; specification 0.2 ; mode(~w) ; usage(~w) ; empreinte(~w)', [Mode, Usage, Empreinte]).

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
