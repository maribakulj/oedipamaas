/*  Le K d'essai des tests indépendants (k_identite_essai), augmenté de quatre noms et de deux alias, pour la garde des alias réfutés
    (W1). Séparé : un K qui porte un alias réfuté demande les verdicts sous K⁻ pour tout code établi.

      DAVID ~ GOLIATH par la chaîne i_david ~ i_a ~ i_b ~ i_goliath, alias non certains ; un distincts/3 attesté sépare i_a de i_b :
      l'alias (i_a, i_b) est réfuté, et sans lui (K⁻) une entité nommée David et Goliath est incompatible ;
      SAMUEL ~ SAUL : alias attesté (certain) : tout Samuel est aussi un Saul.  */
:- module(k_identite_alias, [ sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                              cle_de_nom/2, designe/3, alias/2, distincts/3, rang_relation/2 ]).
:- encoding(utf8).
:- use_module(k_identite_essai, []).

version('identite alias 1').
perimetre(essai).
sens(L, C, W, S) :- k_identite_essai:sens(L, C, W, S).
concept(C) :- k_identite_essai:concept(C).
sous(A, B) :- k_identite_essai:sous(A, B).
inclus(A, B) :- k_identite_essai:inclus(A, B).
cle_de_nom(N, C) :- k_identite_essai:cle_de_nom(N, C).
rang_relation(R, N) :- k_identite_essai:rang_relation(R, N).

nom_clos('DAVID', i_david).
nom_clos('GOLIATH', i_goliath).
nom_clos('SAMUEL', i_samuel).
nom_clos('SAUL', i_saul).

designe(L, C, I) :- k_identite_essai:designe(L, C, I).
designe(fr, C, I) :- nom_clos(C, I).
exhaustif(I) :- k_identite_essai:exhaustif(I).
exhaustif(designe(fr, C)) :- nom_clos(C, _).

alias(i_david, i_a).
alias(i_a, i_b).
alias(i_b, i_goliath).
alias(i_samuel, i_saul).
distincts(i_a, i_b, source_essai).

non_certain(alias(i_david, i_a)).
non_certain(alias(i_a, i_b)).
non_certain(alias(i_b, i_goliath)).

fondement(F, hypothese(connaissance_non_attestee, prov_k([rel(r1)], essai), conditions(toutes, essai))) :- non_certain(F), !.
fondement(F, attestee(prov(essai, fait))) :- propre(F), !.
fondement(F, D) :- k_identite_essai:fondement(F, D).

propre(alias(i_samuel, i_saul)).
propre(distincts(i_a, i_b, source_essai)).
propre(designe(fr, C, I)) :- nom_clos(C, I).
propre(exhaustif(designe(fr, C))) :- nom_clos(C, _).
