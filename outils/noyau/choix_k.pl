/*  Le choix du K et les champs de mesure communs aux outils d'expérience (outils/inference/experience.pl,
    outils/croise/croiser.pl, outils/bancs/mesurer_moteur.pl), à l'interface du noyau 0.4 (docs/NOYAU_0_4.md, § 1 et § 7 ;
    docs/INTEGRATION_NOYAU.md, § 3, version 1.1).

    Les options communes, après les arguments positionnels de l'outil :
        --k historique        le K historique à l'interface 0.4 (adaptateur_historique : WordNet et WOLF), sans convention (défaut)
        --k-convention d30    avec lui seulement : les conventions D30 de la comparaison avec 0.3 (chaque inventaire non vide
                              déclaré exhaustif, les sens de WOLF fondés par postulat) ; versions.k_mode les affiche
        --k DOSSIER           un K nommé, compilé (oedipamaas/k/construire.pl), en mode attestees_seules ou complet (celui de
                              son manifeste : /home/user/donnees/k/verticale_04_attestees ou verticale_04_complet) ; refusé
                              s'il n'est pas chargeable (k_non_chargeable, code 2)
        --k-essai             accepte un K dont le manifeste porte usage(tests) (sinon k_d_essai_refuse, code 2)
        --ecraser             accepte d'écrire sur un fichier de sortie qui existe (sinon l'outil s'arrête : une mesure
                              ancienne n'est jamais réécrite)
    Le choix et ses refus sont ceux de la commande publique (oedipamaas:choisir_k/2 et valider_options_k/1, appelés tels
    quels : aucune règle n'est refaite ici). Aucun repli : un K refusé n'est jamais remplacé par un autre.

    Les champs de mesure :
        k_mode_json(+KInfo, -Dict)       {mode, options, usage, version, module} : le mode du K (attestees_seules | complet |
                                         historique), ses options, son usage, la version de K (empreinte comprise)
        natures_hypotheses(+Elements, -Natures)   les natures (triées, sans doublon) des hypothèses des preuves
        etablissement(+Statut, -Etablissement)    inconditionnel (etablie), conditionnel (etablie_sous_hypotheses),
                                         non_etabli sinon (le statut inconditionnel ou conditionnel de la conclusion)  */
:- module(choix_k, [ options_k/3, valider_et_choisir_k/2, k_module/2, k_mode_json/2, natures_hypotheses/2,
                     etablissement/2, hypotheses_chaines/2, sortie_neuve/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).

%!  options_k(+Args, -Opts, -Rest)
%   Opts : un dict (clés k, k_convention, 'k-essai', ecraser, quand elles sont données) ; Rest : les arguments qui ne sont pas des
%   options communes, dans l'ordre. Une option commune sans valeur ou répétée est une erreur (usage_incorrect).
options_k(Args, Opts, Rest) :-
    options_k_(Args, [], Ps, Rest),
    dict_pairs(Opts, o, Ps).

options_k_([], Ps, Ps, []).
options_k_(['--k', V|As], Ps0, Ps, Rest) :- !, poser(k, V, Ps0, Ps1), options_k_(As, Ps1, Ps, Rest).
options_k_(['--k-convention', V|As], Ps0, Ps, Rest) :- !, poser(k_convention, V, Ps0, Ps1), options_k_(As, Ps1, Ps, Rest).
options_k_(['--k-essai'|As], Ps0, Ps, Rest) :- !, poser('k-essai', true, Ps0, Ps1), options_k_(As, Ps1, Ps, Rest).
options_k_(['--ecraser'|As], Ps0, Ps, Rest) :- !, poser(ecraser, true, Ps0, Ps1), options_k_(As, Ps1, Ps, Rest).
options_k_([A|As], _, _, _) :- ( A == '--k' ; A == '--k-convention' ), As == [], !,
    throw(error(usage_incorrect(sans_valeur(A)), _)).
options_k_([A|As], Ps0, Ps, [A|Rest]) :- options_k_(As, Ps0, Ps, Rest).

poser(Cle, V, Ps0, Ps) :-
    (   memberchk(Cle-_, Ps0) -> throw(error(usage_incorrect(option_repetee(Cle)), _)) ; true ),
    Ps = [Cle-V|Ps0].

%!  valider_et_choisir_k(+Opts, -KInfo)
%   KInfo : k{module, version, mode, options, usage}. Les erreurs d'usage (--k-convention avec un K compilé, une convention
%   inconnue, un dossier absent) s'arrêtent avec un message et le code 2.
valider_et_choisir_k(Opts, KInfo) :-
    catch(oedipamaas:valider_options_k(Opts), usage(format(Fmt, Args)),
          ( format(user_error, "outil : ", []), format(user_error, Fmt, Args), nl(user_error), halt(2) )),
    oedipamaas:choisir_k(Opts, KInfo).

k_module(KInfo, K) :- get_dict(module, KInfo, K).

k_mode_json(KInfo, _{mode: M, options: Os, usage: U, version: V, module: Mo}) :-
    get_dict(mode, KInfo, M), get_dict(options, KInfo, Os), get_dict(usage, KInfo, U), get_dict(version, KInfo, V),
    get_dict(module, KInfo, Mo0), atom_string(Mo0, Mo).

natures_hypotheses(Els, Natures) :-
    findall(N, ( member(preuve(_, _, _, _, _, Hs), Els), member(hyp(N, _), Hs) ), Ns0),
    sort(Ns0, Natures).

etablissement(etablie, inconditionnel) :- !.
etablissement(etablie_sous_hypotheses, conditionnel) :- !.
etablissement(_, non_etabli).

% les hypothèses des preuves, triées, sans doublon, chacune en chaîne (~q) : hyp(Nature, Contenu)
hypotheses_chaines(Els, Hj) :-
    findall(S, ( member(preuve(_, _, _, _, _, Hs), Els), member(H, Hs), format(string(S), "~q", [H]) ), Hj0),
    sort(Hj0, Hj).

%!  sortie_neuve(+Fichier, +Opts)
%   Une mesure ancienne n'est jamais réécrite : un fichier de sortie qui existe est une erreur, sauf avec --ecraser.
sortie_neuve(Fichier, Opts) :-
    (   exists_file(Fichier), \+ get_dict(ecraser, Opts, true)
    ->  throw(error(permission_error(ecraser, fichier_de_mesure, Fichier), context(_, 'le fichier existe : une mesure ancienne ne se réécrit pas ; choisir un nouveau fichier, ou --ecraser')))
    ;   true
    ).
