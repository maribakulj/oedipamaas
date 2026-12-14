/*  Compare les requêtes compilées (requetes_iconclass.pl) aux requêtes de référence écrites à la main, par inclusion
    logique (docs/PLAN_V1.md, C3 et C6.2), avec le noyau lui-même.
        swipl outils/requetes/comparer.pl BASE COMPILEES.json REFERENCE.json SORTIE.json [sans_normalisation]
                                          [--k historique|DOSSIER [--k-convention d30] [--k-essai]] [--ecraser]

    À l'interface du noyau 0.4 (docs/NOYAU_0_4.md) : inclusion:comparer/6, avec l'option obligatoire langue_requete(LQ), et un K à
    sens/4. Le K est choisi comme dans les autres outils de mesure (outils/noyau/choix_k.pl ; défaut : l'adaptateur du K historique,
    sans convention). La langue LQ est le champ « langue » de la requête compilée ; celle de la référence doit être la même (les
    deux requêtes se lisent dans une seule langue : sinon, une erreur, jamais une paire comparée dans la mauvaise langue). Une
    sortie qui existe n'est jamais réécrite (sauf --ecraser). Chaque paire porte le mode du K (k_mode).

    L'inclusion est celle de oedipamaas/socle/inclusion.pl (docs/NOYAU.md, § 8, et NOYAU 0.4) : graphe canonique de chaque cas
    (sélection et nom choisi dans chaque liste de noms), contraintes rendues par des assertions, statut `etablie`
    exigé ; hors du fragment, « indetermine ».
    Pour la condition suffisante :
      exacte          compilée ⊆ référence et référence ⊆ compilée
      trop_forte      compilée ⊆ référence seulement : sûre, mais manquera des cas
      trop_faible     référence ⊆ compilée seulement : dangereuse, elle établirait des codes que le libellé ne dit pas
      incomparable    ni l'une ni l'autre : chacune a un contre-exemple (dangereuse jusqu'à preuve du contraire)
      indetermine     l'inclusion n'est pas décidée par la méthode (hors du fragment, budget, négation non transmise,
                      distinction documentaire, normalisation qui change le graphe canonique) : ni sûre ni dangereuse
      echec           le comparateur a échoué ou levé une erreur (signalée) : un défaut à corriger
    Les correspondances de mots passent par le K choisi (K:sens/4 : WordNet et WOLF pour le K historique).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module('../noyau/choix_k').

main :-
    current_prolog_flag(argv, [Base, Compilees, Reference, Sortie|Args]),
    options_k(Args, Opts, Rest0),
    (   selectchk(sans_normalisation, Rest0, Rest) -> nb_setval(normaliser, non) ; Rest = Rest0, nb_setval(normaliser, oui) ),
    ( Rest == [] -> true ; throw(error(usage_incorrect(arguments_inconnus(Rest)), _)) ),
    sortie_neuve(Sortie, Opts),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', Res), load_files(Res, []),
    use_module(socle(satisfaction)), use_module(socle(normalisation), []), use_module(socle(inclusion), []),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K), k_mode_json(KInfo, Km),
    lire(Compilees, Cs), lire(Reference, Rs),
    findall(J, ( member(C, Cs), member(R, Rs), R.k =:= C.k, comparer(K, Km, C, R, J) ), Js),
    setup_call_cleanup(open(Sortie, write, O, [encoding(utf8)]), json_write_dict(O, Js, [width(160)]), close(O)),
    length(Js, N), format("~d comparaisons~n", [N]).

lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

comparer(K, Km, C, R, J) :-
    atom_string(L, C.langue),
    (   get_dict(langue, R, LR0), atom_string(LR, LR0), LR \== L
    ->  throw(error(langues_differentes(C.k, compilee(L), reference(LR)), _))
    ;   true
    ),
    (   terme(C.suffisante, Qc), terme(R.get(suffisante, null), Qr)
    ->  verdict(K, L, Qc, Qr, V)
    ;   C.statut == "non_prise_en_charge" -> V = non_prise_en_charge
    ;   V = sans_reference
    ),
    J = _{k: C.k, notation: C.notation, langue: C.langue, type: C.type, statut: C.statut, famille: C.famille,
          verdict: V, compilee: C.suffisante, reference: R.get(suffisante, null), k_mode: Km}.

terme(S, T) :- string(S), S \== "aucune", catch(term_string(T, S), _, fail), T = requete(_, _).

% le verdict, par inclusion.pl (docs/NOYAU.md, § 8) : la compilée contre la référence
verdict(K, L, Qc, Qr, V) :-
    ( nb_getval(normaliser, oui) -> N = normalisation:enrichir(L) ; N = aucune ),
    (   catch(inclusion:comparer(K, N, Qc, Qr, [langue_requete(L)], R), E, ( print_message(error, E), fail ))
    ->  verdict_(R, V)
    ;   V = echec                                  % jamais une paire perdue en silence
    ).
verdict_(equivalentes, exacte).
verdict_(incluse, trop_forte).
verdict_(contient, trop_faible).
verdict_(incomparables(_, _), incomparable).
verdict_(indetermine(_), indetermine).
