% Contrôle positif de la mesure F-26 : le contre-exemple ce_incompletude (docs/POLITIQUE_PREFERENCE.md, § 6.1 bis ; copie de
% etudes_formelles/formel_classe_pref/scripts/ce_incompletude.pl, réduite à la politique `historique`). Un atome type et deux atomes
% nom couplés par INC-5 étendue ; historique rend etablie_sous_hypotheses alors qu'une combinaison sans hypothèse existe. Le crochet
% doit donc rapporter EXACTEMENT 1 incomplétude. Un deuxième cas, SANS le motif (une seule clé de nom, un seul individu), doit en
% rapporter 0 (contrôle négatif).
% Usage : F26_DEPOT=/home/user/oedipamaas F26_SORTIE=… F26_COMPTES=… swipl hook_f26.pl controle_positif_f26.pl
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- initialization(main, main).

main :-
    getenv('F26_DEPOT', Racine),
    atom_concat(Racine, '/tests/plunit/donnees_noyau04/t_harnais', H), use_module(H),
    % --- cas 1 : le motif de l'incomplétude
    Fs = [att(sens(en, n, w, sa)), att(sens(en, n, w, sb)), att(exhaustif(sens(en, n, w))),
          att(sous(sa, t1)), att(sous(sb, t1)),
          att(designe(en, 'AAA', i1)), att(exhaustif(designe(en, 'AAA'))),
          att(designe(en, 'BBB', i2)), att(exhaustif(designe(en, 'BBB'))),
          att(designe(en, 'CCC', i2)), att(exhaustif(designe(en, 'CCC')))],
    t_harnais:reconstruire_k(kce, kce, complet, Fs),
    t_harnais:graphe_de(en, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n3, e1, ccc, p_4),
                             nom(n4, e1, ddd, p_5)], G),
    F = et([type(v(x), t1), nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])]),
    satisfaction:satisfaire(kce, G, requete(q_ce, F), [langue_requete(en), preference(historique), budget(inf)], resultat(St, _, Cpl)),
    format("cas 1 (motif) : ~w (~w)~n", [St, Cpl]),
    % --- cas 2 : sans le motif (contrôle négatif) : les deux atomes nom visent le même individu i1
    Fs2 = [att(sens(en, n, w, sa)), att(sens(en, n, w, sb)), att(exhaustif(sens(en, n, w))),
           att(sous(sa, t1)), att(sous(sb, t1)),
           att(designe(en, 'AAA', i1)), att(exhaustif(designe(en, 'AAA'))),
           att(designe(en, 'CCC', i1)), att(exhaustif(designe(en, 'CCC')))],
    t_harnais:reconstruire_k(kneg, kneg, complet, Fs2),
    t_harnais:graphe_de(en, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n3, e1, ccc, p_4)], G2),
    F2 = et([type(v(x), t1), nom(v(x), ['AAA']), nom(v(x), ['CCC'])]),
    satisfaction:satisfaire(kneg, G2, requete(q_neg, F2), [langue_requete(en), preference(historique), budget(inf)], resultat(St2, _, Cpl2)),
    format("cas 2 (sans motif) : ~w (~w)~n", [St2, Cpl2]).
