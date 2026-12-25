:- encoding(utf8).
/*  X7.3, domaines (docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.4 et § 5.3) : l'affinité entre le profil de domaine d'un texte
    et les domaines d'un sens. Les domaines d'un synset sont les cibles de ses pointeurs « ;c » de WordNet ; ce module ne les
    lit pas, l'appelant les donne (outils/sel/preparer_contexte.pl). Il ne retire aucun candidat : il rend une clé par sens.

    profil_domaines(+Mots, -Profil)
        Mots : une liste, un élément par occurrence de mot plein du contexte (hors lemme cible) ; chaque élément est la liste,
        un élément par sens du mot, des domaines de ce sens (liste, vide sans domaine). Chaque occurrence répartit le poids 1
        à parts égales entre ses sens ; chaque part va à chacun des domaines du sens. Un mot sans sens ne pèse rien.
        Profil : liste ordonnée Domaine-Poids (rationnels exacts, indépendants de l'ordre des mots).
    cle_domaines(+Profil, +Domaines, -Cle)
        Cle = dom(-Score), Score = somme des poids du profil sur les domaines du candidat (0 sans domaine) : la plus petite clé
        est préférée.  */
:- module(contexte_domaines, [profil_domaines/2, cle_domaines/3]).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(pairs)).

profil_domaines(Mots, Profil) :-
    must_be(list, Mots),
    maplist(parts_du_mot, Mots, Parts0),
    append(Parts0, Parts),
    msort(Parts, Triees),                                % les rationnels s'additionnent exactement : l'ordre est indifférent
    group_pairs_by_key(Triees, Groupes),
    maplist([D-Ws, D-W]>>sumlist(Ws, W), Groupes, Profil).

parts_du_mot([], []) :- !.
parts_du_mot(Sens, Parts) :-
    must_be(list(list(atom)), Sens),
    length(Sens, N),
    W is 1 rdiv N,
    findall(D-W, ( member(Ds0, Sens), sort(Ds0, Ds), member(D, Ds) ), Parts).

cle_domaines(Profil, Domaines, dom(N)) :-
    must_be(list, Profil),
    must_be(list(atom), Domaines),
    sort(Domaines, Ds),
    findall(W, ( member(D, Ds), memberchk(D-W, Profil) ), Ws),
    sum_list(Ws, S),
    N is -S.
