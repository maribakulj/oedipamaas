:- encoding(utf8).
/*  Campagne A, KSA-4 : le chargeur des cas ciblés de l'amendement du 20/12 (CF-07 à CF-11) et de la revue du 20/12 (CF-12, CF-13 : formes X1 et X2), tests/plunit/donnees_campagne_a/ksa_cas_ksa4.pl.

    Le fichier de données se charge dans le module `ksa_cas_ksa4` : ksa_cas.pl (KSA-3, 77 cas) n'est pas touché, KSA-3 garde son nom et ses cas.

        ksa4_charger                       charge les données (une fois)
        ksa4_cas_ids(-Ids)                 [cf_07, cf_08, cf_09, cf_10, cf_11, cf_12, cf_13]
        ksa4_marques(+KNom, -Marques)      un K nommé : une base, ou une variante (marques de la base, moins celles à retirer, plus celles à ajouter)
        ksa4_instance(+Cas, +Mode, +KNom, -Inst)   une instance au format de ksa_instances.pl (source `ksa4` : provenance par défaut de ksa_k.pl)
        ksa4_instance(+Cas, +Mode, -Inst)          l'instance de base du cas (le K du cas)  */
:- module(ksa_cas4, [ ksa4_charger/0, ksa4_cas_ids/1, ksa4_marques/2, ksa4_instance/4, ksa4_instance/3, ksa4_fichier/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- prolog_load_context(directory, D), asserta(dossier_ici(D)).
:- dynamic dossier_ici/1.

ksa4_fichier(F) :- dossier_ici(D), directory_file_path(D, '../donnees_campagne_a/ksa_cas_ksa4.pl', F0), absolute_file_name(F0, F).

ksa4_charger :-
    (   current_predicate(ksa_cas_ksa4:ksa_cas/9) -> true
    ;   ksa4_fichier(F), ksa_cas_ksa4:load_files(F, [encoding(utf8), silent(true)])
    ).

ksa4_cas_ids(Ids) :- ksa4_charger, findall(Id, ksa_cas_ksa4:ksa_cas(Id, _, _, _, _, _, _, _, _), Ids).

ksa4_marques(Nom, Marques) :-
    ksa4_charger,
    (   ksa_cas_ksa4:ksa_k(Nom, Fs) -> Marques = Fs
    ;   ksa_cas_ksa4:ksa_k_variante(Nom, Base, Retirer, Ajouter)
    ->  ksa4_marques(Base, M0), subtract(M0, Retirer, M1), append(M1, Ajouter, Marques)
    ;   existence_error(k_de_ksa4, Nom)
    ).

ksa4_instance(Cas, Mode, I) :-
    ksa4_charger, ksa_cas_ksa4:ksa_cas(Cas, _, KNom, _, _, _, _, _, _), ksa4_instance(Cas, Mode, KNom, I).

ksa4_instance(Cas, Mode, KNom, I) :-
    ksa4_charger,
    ksa_cas_ksa4:ksa_cas(Cas, Fam, KBase, LT, LQ, GNom, QNom, _, _),
    ksa4_marques(KNom, Marques),
    ksa_cas_ksa4:ksa_graphe(GNom, Graphe), ksa_cas_ksa4:ksa_requete(QNom, Requete),
    (   KNom == KBase -> Id0 = Cas ; format(atom(Id0), "~w@k=~w", [Cas, KNom]) ),
    atomic_list_concat([Id0, Mode], '@', Id),
    findall(U-V-T, member(conflit_declare(U, V, T), Marques), Declares),
    I = inst{ id: Id, cas: Cas, source: ksa4, famille: Fam, k: KNom, graphe_nom: GNom, requete_nom: QNom, mode: Mode, lt: LT, lq: LQ,
              marques: Marques, graphe: Graphe, requete: Requete, politique: historique, inc: none, erreur_prevue: false,
              meta: [conflits_declares(Declares)] }.
