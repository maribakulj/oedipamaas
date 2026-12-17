:- encoding(utf8).
/*  Campagne A, lot A7 : l'outil F-2 antérieur (f2_conflits.pl, INCHANGÉ) rejoué sur les instances de la couche I (module de K de la campagne).

    F2_DEPOT=/tmp/wt-ca swipl -g main -t halt f2_run.pl -- ENTREE.jsonl SORTIE.jsonl

    f2_conflits.pl se charge tel quel (sa directive `initialization(main, main)` est neutralisée : aucun point d'entrée de l'outil n'est appelé) ; rapport/2 est appelé sur le module
    de K que construit le module de la campagne (ksa_k:ksa_k_temporaire/5) pour chaque instance exécutable ; la ligne écrite porte les comptes de l'outil. */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- ( getenv('F2_DEPOT', D) -> true ; D = '/tmp/wt-ca' ),
   atom_concat(D, '/tests/plunit/campagne_a/', P), asserta(user:file_search_path(ksa_a, P)),
   atom_concat(D, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(ksa_a(ksa_k)).
:- use_module(ksa_a(ksa_instances)).
:- use_module(ksa_a(ksa_export)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(satisfaction)).
:- load_files('/home/user/donnees/mesures/f26_f2_1712/outils/f2_conflits.pl', [silent(true)]).

main :-
    current_prolog_flag(argv, [Entree, Sortie]),
    ksa_instances:ksa_charger_cas,
    ksa_lire_instances(Entree, Objets),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                       forall(member(O, Objets), ( ksa_instance_de_json(O, Inst), un(Inst, S) )),
                       close(S)).

un(Inst, S) :-
    get_dict(id, Inst, Id), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques), get_dict(source, Inst, Source),
    get_dict(inc, Inst, Inc), get_dict(politique, Inst, Pol), get_dict(erreur_prevue, Inst, Prevue), get_dict(cas, Inst, Cas),
    (   ( Inc \== none ; Pol \== historique )
    ->  true
    ;   Prevue == true
    ->  json_write_dict(S, _{instance: Id, id: Cas, mode: Mode, etat: "k_invalide_ou_erreur_prevue"}, [width(0)]), nl(S)
    ;   ( Source == ksa1 -> KOpts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)] ; KOpts = [] ),
        catch(( setup_call_cleanup(true, ksa_k:ksa_k_temporaire(Id, Mode, Marques, KOpts, user:rapporter(Id, Cas, Mode, S)), satisfaction:oublier_tables) ),
              E, ( format(string(T), "~q", [E]), json_write_dict(S, _{instance: Id, id: Cas, mode: Mode, etat: "exception", erreur: T}, [width(0)]), nl(S) ))
    ).

rapporter(Id, Cas, Mode, S, K) :-
    rapport(K, R),
    Rs = R.resume,
    json_write_dict(S, _{instance: Id, id: Cas, mode: Mode, etat: "ok", aretes_refutees_outil: Rs.conflits_directs_par_un_pas_non_certain,
                         paires_de_classes_outil: Rs.conflits_paires_de_classes, couples_individus_outil: Rs.conflits_couples_d_individus,
                         couples_de_cles_outil: Rs.conflits_couples_de_cles, composantes_touchees_outil: Rs.composantes_touchees,
                         par_un_seul_pas_outil: Rs.conflits_par_un_seul_pas, violations_inv_k5_outil: Rs.violations_inv_k5,
                         concordant_moteur: Rs.concordant_avec_le_moteur, recompte_moteur: Rs.recompte_par_les_definitions_du_moteur,
                         alias_non_certains: Rs.alias_non_certains, alias_certains: Rs.alias_certains}, [width(0)]),
    nl(S).
