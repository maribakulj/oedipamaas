:- encoding(utf8).
/*  La coordination des classes et des genres (docs/preuves/COORDINATION_DE_CLASSE.md) est une OPTION, DÉSACTIVÉE PAR DÉFAUT : la
    remesure du 27/12 n'a tenu ni le critère 1 ni le critère 2 bis (docs/mesures/COORDINATION_DE_CLASSE_2612.md). Sans l'option, les
    définitions, les requêtes, le typage et la commande sont ceux d'avant la règle, et le registre de renforcement est vide : une note
    renforcee(coordination_de_classe) y est refusée (renforcement:controler_raisons/1, F-28 R3).

    L'option s'appelle --coordination-classes, sur outils/definitions/compiler_definitions.pl, outils/requetes/compiler_tout.pl,
    outils/base/reconstruire_chaine.pl, outils/typage/calculer_typage.pl et la commande (oedipamaas.pl). Chacun appelle
    activer_coordination_classes/0 avant tout calcul ; aucune variable d'environnement ni aucun autre chemin ne l'active. Elle met les
    deux choses ensemble, pour le processus :
      - le drapeau Prolog oedipamaas_coordination_classes, que lisent definitions.pl, requetes_iconclass.pl et l'adaptateur du typage
        (A1 à A24) ;
      - l'entrée du registre de renforcement de la règle coordination_de_classe.
    L'entrée du registre n'est posée qu'ici : sans l'option, une note venue d'ailleurs (un index construit avec l'option, un défaut du
    code) lève renforcement(regle_hors_registre(coordination_de_classe)) au lieu d'être acceptée. Le drapeau est créé à false au
    chargement de ce module ; les fils d'exécution et les fork créés ensuite en héritent. Un index construit avec l'option porte le
    paramètre coordination_classes dans son empreinte (empreinte_code.pl) : il est refusé sans l'option, et un index construit sans elle
    est refusé avec elle.  */
:- module(coordination_classes, [ coordination_classes_active/0,       % vrai si l'option a été activée dans ce processus
                                  activer_coordination_classes/0,      % le drapeau et l'entrée du registre ; sans effet la seconde fois
                                  parametres_de_coordination/2         % +Params0, -Params : les paramètres d'empreinte d'un produit
                                ]).
:- use_module(library(error)).
:- use_module(renforcement, []).

:- create_prolog_flag(oedipamaas_coordination_classes, false, [type(boolean)]).

coordination_classes_active :- current_prolog_flag(oedipamaas_coordination_classes, true).

% l'entrée du registre (F-28 R2 : la preuve est un fichier du dépôt, la revue est non vide ; renforcement:controler_registre/0)
entree_du_registre('docs/preuves/COORDINATION_DE_CLASSE.md', 'docs/revues/COORDINATION_DE_CLASSE.md').

activer_coordination_classes :-
    (   renforcement:regle_de_renforcement(coordination_de_classe, _, _) -> true
    ;   entree_du_registre(Preuve, Revue),
        assertz(renforcement:regle_de_renforcement(coordination_de_classe, Preuve, Revue))
    ),
    set_prolog_flag(oedipamaas_coordination_classes, true).

% le paramètre n'est écrit que si l'option est active : sans elle, les paramètres sont ceux d'avant
parametres_de_coordination(Params0, Params) :-
    must_be(list, Params0),
    (   coordination_classes_active -> Params = [coordination_classes|Params0] ; Params = Params0 ).
