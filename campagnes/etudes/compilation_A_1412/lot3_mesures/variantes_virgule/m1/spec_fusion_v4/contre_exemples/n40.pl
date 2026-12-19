:- encoding(utf8).
:- consult('domaine_m1_v4_sans_init.pl').
m(K,F,U,H,D,mot(K,F,F,U,[],H,D,0,0)).
t :- maplist([A,M]>>(A=a(K,F,U,H,D), m(K,F,U,H,D,M)),
      [a(1,'Marie','PROPN',0,root), a(2,',','PUNCT',4,punct), a(3,'l\'','DET',4,det), a(4,ange,'NOUN',1,appos),
       a(5,',','PUNCT',8,punct), a(6,et,'CCONJ',8,cc), a(7,le,'DET',8,det), a(8,roi,'NOUN',1,conj), a(9,'Achaz','PROPN',8,appos)], Ms),
     Qs = et([nom(v(e_1_1),['MARIE']), type(v(e_1_4),ange), type(v(e_1_8),roi), nom(v(e_1_9),['ACHAZ']), meme(v(e_1_1),v(e_1_4)), meme(v(e_1_8),v(e_1_9))]),
     conditions(Qs, [], fr, [phrase(Ms)], e_1_1, e_1_4, _, _, E), format("N40 (ange, Marie) : ~q~n", [E]),
     conditions(Qs, [], fr, [phrase(Ms)], e_1_8, e_1_9, _, _, E2), format("N40 (roi, Achaz) : ~q~n", [E2]).
:- initialization((t, halt)).
