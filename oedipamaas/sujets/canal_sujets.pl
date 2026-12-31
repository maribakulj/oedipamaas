/*  Le canal A⁻ des sujets déclarés (docs/CANAL_SUJETS.md) : le lot.

    traiter_lot(+Entree, +Sortie, +DossierTable) : lit l'entrée JSONL (entree_sujets.pl : tout le fichier est lu et contrôlé AVANT
    toute écriture), charge la table (table_sujets_lecture.pl), désigne chaque déclaration (designation.pl), écrit une ligne JSONL par
    document, dans l'ordre de l'entrée, puis le manifeste de lot. Chaque ligne est sérialisée, relue et validée (schema_sujets.pl)
    avant d'être écrite : une ligne non conforme lève une erreur et rien n'est laissé (la sortie est écrite sous SORTIE.partiel, puis
    renommée à la fin normale ; le manifeste de même ; sur échec ou erreur, le .partiel est supprimé : D16).

    Fichiers : SORTIE et SORTIE.manifeste.json (le chemin de SORTIE, tel que donné, plus « .manifeste.json »).
    Déterminisme (X8) : mêmes entrée, table et code, même sortie à l'octet : ordre des clés fixé, listes triées, aucune date, aucun
    compteur de temps, aucun identifiant tiré au hasard. Les identifiants sont « <document>/sujet/<n> », n = rang (à partir de 1)
    de la désignation dans la ligne (titre, titre_texte, sujet : seules les déclarations présentes comptent).
    § 7 ter : aucune sortie (ni son manifeste, ni leurs fichiers .partiel) n'est une entrée, table comprise (D8) ; l'empreinte de l'entrée est
    calculée avant toute écriture ; le manifeste compte les documents dont le texte est ignoré faute de genre (D11).

    Ce module ne charge ni le noyau, ni le lecteur, ni l'analyseur, ni aucun module de oedipamaas/socle/ (S1). */
:- module(canal_sujets, [traiter_lot/3, ligne_du_document/6, statuts_comptes/2]).
:- encoding(utf8).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(filesex)).
:- use_module(commun).
:- use_module(entree_sujets).
:- use_module(table_sujets_lecture).
:- use_module(designation).
:- use_module(schema_sujets).

traiter_lot(Entree, Sortie, Table) :-
    must_be(atom, Entree), must_be(atom, Sortie), must_be(atom, Table),
    % D8 : aucune sortie (ni son manifeste, ni leurs fichiers temporaires) n'est une entrée, la table comprise ; l'empreinte de l'entrée
    % est calculée AVANT toute écriture
    directory_file_path(Table, 'table_sujets.pl', FichTable), directory_file_path(Table, 'table_sujets.manifeste.json', FichManTable),
    sorties_de_commande(Sortie, Sorties),
    refuser_sorties_sur_entrees([Entree, FichTable, FichManTable], Sorties),
    lire_entree_sujets(Entree, Docs, TexteIgnore),
    sha256_fichier(Entree, ShaE),
    charger_table(Table),
    info_table(info(ShaTable, EmpExcl, NL1, NL2)),
    empreinte_du_code(Code),
    Versions = obj(["table"-ShaTable, exclusions-EmpExcl, regles-Code]),
    ecrire_sortie(Sortie, Docs, Versions, Comptes),
    sha256_fichier(Sortie, ShaS),
    file_base_name(Entree, BE), file_base_name(Sortie, BS),
    Comptes = c(ND, NSD, NDecl, Statuts),
    Manifeste = obj([ canal-"sujets", protocole_sujets-"1.0",
                      entree-obj([fichier-BE, sha256-ShaE]), sortie-obj([fichier-BS, sha256-ShaS]),
                      documents-ND, documents_sans_declaration-NSD, declarations-NDecl,
                      documents_texte_ignore_sans_genre-TexteIgnore,
                      statuts-obj(Statuts), versions-Versions,
                      "table"-obj([libelles_l1-NL1, libelles_l2-NL2]) ]),
    json_en_chaine(Manifeste, MS), atom_json_dict(MS, MD, []),
    valider_manifeste(MD, Es),
    (   Es == [] -> true ; throw(error(manifeste_non_conforme(Es), context(traiter_lot/3, _))) ),
    atom_concat(Sortie, '.manifeste.json', FM),
    ecrire_fichier_atomique(FM, {Manifeste}/[O]>>( ecrire_json(O, Manifeste), nl(O) )).

% la sortie est écrite sous SORTIE.partiel, renommée à la fin normale, supprimée sur échec ou erreur (D16 : ecrire_fichier_atomique/2)
ecrire_sortie(Sortie, Docs, Versions, c(ND, NSD, NDecl, Statuts)) :-
    ecrire_fichier_atomique(Sortie, ecrire_documents(Docs, Versions, c(ND, NSD, NDecl, Cs0))),
    statuts_comptes(Cs0, Statuts).

ecrire_documents(Docs, Versions, Comptes, O) :-
    foldl(ecrire_document(O, Versions), Docs, c(0, 0, 0, []), Comptes).

ecrire_document(O, Versions, doc(Id, Langue, Decls), c(ND0, NSD0, NDecl0, Cs0), c(ND, NSD, NDecl, Cs)) :-
    ligne_du_document(Id, Langue, Decls, Versions, Ligne, Statuts),
    json_en_chaine(Ligne, Texte),
    atom_json_dict(Texte, Dict, []),
    valider_ligne(Dict, Es),
    (   Es == [] -> true ; throw(error(sortie_non_conforme(Id, Es), context(traiter_lot/3, 'la ligne produite ne respecte pas le schéma fermé'))) ),
    write(O, Texte), nl(O),
    ND is ND0 + 1, length(Decls, K), NDecl is NDecl0 + K,
    ( Decls == [] -> NSD is NSD0 + 1 ; NSD = NSD0 ),
    append(Cs0, Statuts, Cs).

% ligne_du_document(+Id, +Langue, +Declarations, +Versions, -Ligne, -ClesDeStatut)
ligne_du_document(Id, Langue, Decls, Versions, Ligne, Cles) :-
    findall(Rang-Obj-Cle,
            ( nth1(Rang, Decls, decl(Sorte, Chaine)),
              designation_json(Id, Rang, Langue, Sorte, Chaine, Obj, Cle) ),
            Rs),
    findall(Obj, member(_-Obj-_, Rs), Os), findall(C, member(_-_-C, Rs), Cles),
    Ligne = obj([ canal-"sujets", protocole_sujets-"1.0", document-Id, designations-Os, versions-Versions ]).

designation_json(Doc, Rang, Langue, Sorte, Chaine, Obj, Cle) :-
    designer(Langue, Sorte, Chaine, designation(Statut, Notations, Provenance, Forme, Regles)),
    format(string(IdD), "~w/sujet/~d", [Doc, Rang]),
    statut_en_chaine(Statut, StatutS),
    maplist([N, S]>>atom_string(N, S), Notations, NotS),
    maplist(provenance_json, Provenance, ProvJ),
    maplist([R, S]>>atom_string(R, S), Regles, RegS),
    atom_string(Sorte, SorteS),
    Obj = obj([ id-IdD, declaration-SorteS, chaine-Chaine, forme_normalisee-Forme, statut-StatutS,
                notations-NotS, provenance-ProvJ, regles-RegS ]),
    cle_de_statut(Statut, Cle).

provenance_json(e(Source, Id, Langue, Libelle, _), obj([source-S, id-I, langue-L, libelle-Libelle])) :-
    atom_string(Source, S), atom_string(Id, I), atom_string(Langue, L).

cle_de_statut(declare(_), declare).
cle_de_statut(designe_sous_hypothese(_), usage_conventionnel).
cle_de_statut(designe_sous_hypothese(_, designation_partielle(R)), C) :- atom_concat(partielle_, R, C).
cle_de_statut(ambigu(_, _), ambigu).
cle_de_statut(non_resolu, non_resolu).

statuts_comptes(Cles, Pairs) :-
    Toutes = [declare, usage_conventionnel, partielle_prefixe_de_titre, partielle_nom_seul, ambigu, non_resolu],
    findall(K-N, ( member(K, Toutes), aggregate_all(count, member(K, Cles), N) ), Pairs).
