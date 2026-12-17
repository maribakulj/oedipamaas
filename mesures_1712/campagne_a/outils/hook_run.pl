:- encoding(utf8).
/*  Campagne A, lot A7 : le crochet F-26 (outil antérieur, INCHANGÉ : /home/user/donnees/mesures/f26_f2_1712/outils/hook_f26.pl) rejoué sur les instances exportées.

    F26_DEPOT=/tmp/wt-ca F26_SORTIE=S.jsonl F26_COMPTES=C.json swipl -g main -t halt hook_run.pl -- ENTREE.jsonl

    Le crochet enveloppe satisfaction:resoudre/6 en mémoire ; ce pilote appelle une seule fois satisfaction:satisfaire/5 par instance (K de la couche I, sans
    interrupteur, politique historique), et écrit avant chaque appel une ligne `instance` dans le flux du crochet : les lignes `certification` qui suivent
    lui appartiennent. Aucun fichier du dépôt n'est modifié ; le critère A n'est pas implémenté (le crochet refait la recherche exhaustive, comme O1).  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module('/home/user/donnees/mesures/f26_f2_1712/outils/hook_f26').   % installe le crochet (F26_DEPOT, F26_SORTIE, F26_COMPTES)
:- ( getenv('F26_DEPOT', D) -> true ; D = '/tmp/wt-ca' ),
   atom_concat(D, '/tests/plunit/campagne_a/', P), asserta(user:file_search_path(ksa_a, P)).
:- use_module(ksa_a(ksa_k)).
:- use_module(ksa_a(ksa_instances)).
:- use_module(ksa_a(ksa_harnais)).
:- use_module(ksa_a(ksa_export)).

main :-
    current_prolog_flag(argv, [Entree]),
    ksa_instances:ksa_charger_cas,
    ksa_lire_instances(Entree, Objets),
    forall(member(O, Objets),
           ( ksa_instance_de_json(O, Inst), executer(Inst) )).

executer(Inst) :-
    get_dict(id, Inst, Id), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques), get_dict(source, Inst, Source),
    get_dict(inc, Inst, Inc), get_dict(politique, Inst, Pol), get_dict(erreur_prevue, Inst, Prevue),
    (   ( Inc \== none ; Pol \== historique ; Prevue == true )
    ->  true
    ;   ( Source == ksa1 -> KOpts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)] ; KOpts = [] ),
        hook_f26:ecrire(_{type: instance, instance: Id}),
        catch(( setup_call_cleanup(true,
                      ksa_k:ksa_k_temporaire(Id, Mode, Marques, KOpts, user:appel(Inst)),
                      satisfaction:oublier_tables) ),
              E, ( format(string(S), "~q", [E]), hook_f26:ecrire(_{type: erreur, instance: Id, erreur: S}) ))
    ).

appel(Inst, K) :-
    get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ), get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q),
    ksa_harnais:ksa_graphe_de(LT, G0, G),
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], _).
