/*  Un K d'essai au format 0.4 (docs/NOYAU_0_4.md, § 1), écrit à la main pour les tests indépendants de l'identité des entités et des
    trois catégories (SPEC « Identité des entités et trois catégories de codes », protocole 1.10). Aucune ressource externe.
    Chaque mot est là pour produire une nature d'hypothèse précise (NOYAU 0.4, § 2), et rien d'autre :

      homme, pomme, lion, felin, faucon, oiseau, rapace, tenir : sens attesté, inventaire exhaustif attesté : preuves sans hypothèse
      (lion est un félin) ;
      chien, chiot (un chiot est un chien) : sens attesté, inventaire non déclaré exhaustif : sens_inventorie ;
      aigle : le fait sens(fr, n, aigle, _) n'est pas attesté (relation r1) ; vautour : de même, par une relation de second rang (r2) ;
      milan : son sens n'est pas attesté, le mot n'est pas celui de la requête « rapace » ;
      faucon -> volatile : un pas non attesté (pas un fait sens) ;
      ours : exhaustif par postulat (clôture postulée) ;
      bat : deux sens (chauve_souris, batte) : lecture à supposer ;
      noms : Pierre, Céphas, Simon désignations closes et attestées ; Georges désignation non close.  */
:- module(k_identite_essai, [ sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                              cle_de_nom/2, designe/3, alias/2, distincts/3, rang_relation/2 ]).
:- encoding(utf8).

version('identite essai 1').
perimetre(essai).

mot(W) :- member(W, [homme, pomme, lion, felin, faucon, oiseau, rapace, volatile, chien, chiot, aigle, vautour, milan, ours,
                     chauve_souris, batte]).
noeud(W, C) :- atom_concat(c_, W, C).

sens(fr, n, W, C) :- mot(W), noeud(W, C).
sens(fr, n, bat, c_chauve_souris).
sens(fr, n, bat, c_batte).
sens(fr, v, tenir, c_tenir).

concept(c_chauve_souris). concept(c_batte). concept(c_tenir).
concept(C) :- mot(W), W \== chauve_souris, W \== batte, noeud(W, C).

sous(c_lion, c_felin).
sous(c_chiot, c_chien).
sous(c_milan, c_rapace).
sous(c_faucon, c_volatile).
inclus(A, B) :- sous(A, B).

exhaustif(sens(fr, n, W)) :- member(W, [homme, pomme, lion, felin, faucon, oiseau, rapace, volatile, ours, bat, chauve_souris]).
exhaustif(sens(fr, v, tenir)).
exhaustif(designe(fr, C)) :- member(C, ['PIERRE', 'CEPHAS', 'SIMON']).

cle_de_nom(Nom, C) :- upcase_atom(Nom, C).
designe(fr, 'PIERRE', i_pierre).
designe(fr, 'CEPHAS', i_cephas).
designe(fr, 'SIMON', i_simon).
designe(fr, 'GEORGES', i_georges).
alias(_, _) :- fail.
distincts(_, _, _) :- fail.

rang_relation(r2, 2).

non_atteste(sens(fr, n, aigle, c_aigle), r1).
non_atteste(sens(fr, n, vautour, c_vautour), r2).
non_atteste(sens(fr, n, milan, c_milan), r1).
non_atteste(inclus(c_faucon, c_volatile), r1).
non_atteste(sous(c_faucon, c_volatile), r1).

fondement(F, hypothese(connaissance_non_attestee, prov_k([rel(R)], essai), conditions(L, essai))) :-
    non_atteste(F, R), !, ( F = sens(L, _, _, _) -> true ; L = toutes ).
fondement(exhaustif(sens(fr, n, ours)), postulat('essai:cloture', prov(essai, ours))) :- !.
fondement(F, attestee(prov(essai, fait))) :- fait(F).

fait(sens(L, C, W, S)) :- sens(L, C, W, S).
fait(sous(A, B)) :- sous(A, B).
fait(inclus(A, B)) :- inclus(A, B).
fait(exhaustif(I)) :- exhaustif(I).
fait(designe(L, C, I)) :- designe(L, C, I).
