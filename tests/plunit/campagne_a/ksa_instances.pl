:- encoding(utf8).
/*  Campagne A, lot A2 : les INSTANCES d'exécution (SPEC_CAMPAGNE_A.md, § 4.3, § 7 ligne A2).

    Une instance est une exécution à définir complètement : un cas, un mode, un K (le K du cas ou une variante), un graphe, des
    options (interrupteur d'INC-6, politique de préférence). Les instances viennent de deux sources :

      KSA-2 (les 77 cas de ksa_cas.pl, chargés dans le module `ksa_cas`) : pour chaque cas, l'instance de base dans CHACUN des deux modes
        (complet, attestees_seules) ; puis, pour chaque attendu du cas, l'instance que ses conditions décrivent (mode(M) | modes(Ms),
        k(Variante), graphe(Nom), inc(I), politique(P)) si elle n'est pas déjà une instance de base. Les ATTENDUS NE SONT LUS QUE POUR
        ÉNUMÉRER LES CONDITIONS (et dire si le cas annonce une erreur) : leur contenu (statuts, hypothèses, postulats) n'est jamais lu ici.
      générées : (famille, graine, indice) -> un cas gcas/8 de ksa_gen.pl, dans chacun des deux modes.

    inst{ id, cas, source, famille, k, graphe_nom, requete_nom, mode, lt, lq, marques, graphe, requete, politique, inc,
          erreur_prevue, meta }
      id             atome unique : `Cas@Mode` (+ `@k=…`, `@g=…`, `@inc=…`, `@pol=…` pour une variante)
      source         ksa1 | genere(Graine, Indice)
      k, graphe_nom, requete_nom   les noms du fichier de cas (pour un cas généré : null)
      marques        le K de la couche I, variante appliquée (marques de ksa_k.pl)
      graphe         les faits du graphe (format de ksa_cas.pl) ; requete : requete(Id, Formule)
      politique      historique | prefere_n2 | rang_traduction_cumule | … ; inc : none | sans_inc6 | inc6_arete | inc6_couple
      erreur_prevue  true si le cas annonce au moins une erreur parmi ses attendus (§ 7 : « sauf les erreurs attendues explicitement »)
      meta           [variante(V), conflits_declares([U-V-Type…]), …]  */
:- module(ksa_instances, [ ksa_charger_cas/0, ksa_cas_ids/1, ksa_instances_ksa1/1, ksa_instances_du_cas/2, ksa_instance_generee/5,
                           ksa_marques_de_k/2, ksa_k_prov/2, ksa_fichier_cas/1, ksa_modes/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(ksa_gen).
:- use_module(ksa_k).

:- prolog_load_context(directory, D), asserta(dossier_ici(D)).
:- dynamic dossier_ici/1.

ksa_modes([complet, attestees_seules]).

ksa_fichier_cas(F) :- dossier_ici(D), directory_file_path(D, '../donnees_campagne_a/ksa_cas.pl', F0), absolute_file_name(F0, F).

% les cas sont chargés dans le module ksa_cas (le fichier n'a pas de module : il y définit ksa_cas/9, ksa_k/2, …)
ksa_charger_cas :-
    (   current_predicate(ksa_cas:ksa_cas/9) -> true
    ;   ksa_fichier_cas(F), ksa_cas:load_files(F, [encoding(utf8), silent(true)])
    ).

ksa_cas_ids(Ids) :- ksa_charger_cas, findall(Id, ksa_cas:ksa_cas(Id, _, _, _, _, _, _, _, _), Ids).

% les options de provenance pour le module de K : celles que lit le fichier de cas (ksa_prov/2, ksa_prov_conteste/2)
ksa_k_prov(Cas, [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)]) :- nonvar(Cas), ksa_charger_cas.

% un K nommé : une base, ou une variante (les marques de la base, moins celles à retirer, plus celles à ajouter)
ksa_marques_de_k(Nom, Marques) :-
    ksa_charger_cas,
    (   ksa_cas:ksa_k(Nom, Fs) -> Marques = Fs
    ;   ksa_cas:ksa_k_variante(Nom, Base, Retirer, Ajouter)
    ->  ksa_marques_de_k(Base, M0), subtract(M0, Retirer, M1), append(M1, Ajouter, Marques)
    ;   existence_error(k_de_ksa, Nom)
    ).

ksa_instances_ksa1(Insts) :-
    ksa_cas_ids(Ids),
    findall(I, ( member(Id, Ids), ksa_instances_du_cas(Id, Is), member(I, Is) ), Insts).

% ksa_instances_du_cas(+Id, -Instances) : les instances de base (deux modes), puis celles que demandent les conditions des attendus
ksa_instances_du_cas(Cas, Insts) :-
    ksa_charger_cas,
    (   ksa_cas:ksa_cas(Cas, Fam, KNom, LT, LQ, GNom, QNom, Attendus, _) -> true ; existence_error(cas_ksa, Cas) ),
    ksa_modes(Modes),
    findall(t(M, KNom, GNom, none, historique), member(M, Modes), Base),
    findall(T, ( member(attendu(Cond, _, _, _, _, _), Attendus), tuples_de_condition(Cond, KNom, GNom, T) ), Extra0),
    append(Base, Extra0, Tous0), dedoublonner(Tous0, Tous),
    (   member(attendu(_, erreur(_), _, _, _, _), Attendus) -> Prevue = true ; Prevue = false ),
    ksa_cas:ksa_requete(QNom, Req0), Req = Req0,
    findall(I, ( member(t(M, K, G, Inc, Pol), Tous),
                 instance_ksa(Cas, Fam, KNom, GNom, QNom, LT, LQ, M, K, G, Inc, Pol, Req, Prevue, I) ),
            Insts).

tuples_de_condition(Cond, KNom, GNom, t(M, K, G, Inc, Pol)) :-
    (   memberchk(modes(Ms), Cond) -> member(M, Ms) ; memberchk(mode(M0), Cond) -> M = M0 ; M = complet ),
    ( memberchk(k(K0), Cond) -> K = K0 ; K = KNom ),
    ( memberchk(graphe(G0), Cond) -> G = G0 ; G = GNom ),
    ( memberchk(inc(I0), Cond) -> Inc = I0 ; Inc = none ),
    ( memberchk(politique(P0), Cond) -> Pol = P0 ; Pol = historique ).

dedoublonner([], []).
dedoublonner([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Zs), dedoublonner(Zs, Ys).

instance_ksa(Cas, Fam, KNom0, GNom0, QNom, LT, LQ, Mode, K, G, Inc, Pol, Req, Prevue, I) :-
    ksa_marques_de_k(K, Marques),
    ksa_cas:ksa_graphe(G, Graphe),
    findall(S, ( K \== KNom0, S = (k=K) ; G \== GNom0, S = (g=G) ; Inc \== none, S = (inc=Inc) ; Pol \== historique, S = (pol=Pol) ), Suffixes),
    atomic_list_concat([Cas, Mode], '@', Id0),
    foldl([N=V, A0, A]>>( format(atom(A), "~w@~w=~w", [A0, N, V]) ), Suffixes, Id0, Id),
    findall(U-V-T, member(conflit_declare(U, V, T), Marques), Declares),
    I = inst{ id: Id, cas: Cas, source: ksa1, famille: Fam, k: K, graphe_nom: G, requete_nom: QNom, mode: Mode, lt: LT, lq: LQ,
              marques: Marques, graphe: Graphe, requete: Req, politique: Pol, inc: Inc, erreur_prevue: Prevue,
              meta: [conflits_declares(Declares)] }.

% ksa_instance_generee(+Famille, +Graine, +Indice, +Mode, -Instance)
ksa_instance_generee(Fam, Graine, Indice, Mode, I) :-
    must_be(oneof([complet, attestees_seules]), Mode),
    ksa_gen_cas(Fam, Graine, Indice, gcas(Cas, Fam, Marques, LT, LQ, Graphe, Requete, Meta)),
    atomic_list_concat([Cas, Mode], '@', Id),
    findall(U-V-T, member(conflit_declare(U, V, T), Marques), Declares),
    I = inst{ id: Id, cas: Cas, source: genere(Graine, Indice), famille: Fam, k: null, graphe_nom: null, requete_nom: null, mode: Mode,
              lt: LT, lq: LQ, marques: Marques, graphe: Graphe, requete: Requete, politique: historique, inc: none,
              erreur_prevue: Prevue, meta: [conflits_declares(Declares)|Meta] },
    (   Fam == f10 -> Prevue = true ; Prevue = false ).
