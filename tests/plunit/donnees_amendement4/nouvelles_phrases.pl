% Phrases nouvelles du test de monotonie de l'amendement 4 (docs/CHANTIER_R.md, § 4.5), écrites d'après la spécification seule.
% Analyses en dépendances écrites à la main (schéma Universal Dependencies, comme les tests D0-b), jamais produites par le moteur.
% Notation compacte : f(Forme, Lemme, Catégorie, Tête, Relation) ; fv(Forme, Lemme, Tête, Relation) : verbe fini au présent.
% Les têtes sont des positions (1..n) ; 0 : racine.
:- encoding(utf8).

nouvelle(n01_conjoint_complement_fr, fr, 'Portrait de Charles Quint et de sa femme.',
  [f('Portrait',portrait,'NOUN',0,root), f(de,de,'ADP',3,case), f('Charles','Charles','PROPN',1,nmod), f('Quint','Quint','PROPN',3,'flat:name'),
   f(et,et,'CCONJ',8,cc), f(de,de,'ADP',8,case), f(sa,son,'DET',8,det), f(femme,femme,'NOUN',3,conj), f('.','.','PUNCT',1,punct)]).
nouvelle(n02_conjoint_du_complement_en, en, 'The painting shows a portrait of Augustus and a lion.',
  [f('The',the,'DET',2,det), f(painting,painting,'NOUN',3,nsubj), fv(shows,show,0,root), f(a,a,'DET',5,det), f(portrait,portrait,'NOUN',3,obj),
   f(of,of,'ADP',7,case), f('Augustus','Augustus','PROPN',5,nmod), f(and,and,'CCONJ',10,cc), f(a,a,'DET',10,det), f(lion,lion,'NOUN',7,conj), f('.','.','PUNCT',3,punct)]).
nouvelle(n02b_conjoint_rattache_au_pont_en, en, 'The painting shows a portrait of Augustus and a lion.',
  [f('The',the,'DET',2,det), f(painting,painting,'NOUN',3,nsubj), fv(shows,show,0,root), f(a,a,'DET',5,det), f(portrait,portrait,'NOUN',3,obj),
   f(of,of,'ADP',7,case), f('Augustus','Augustus','PROPN',5,nmod), f(and,and,'CCONJ',10,cc), f(a,a,'DET',10,det), f(lion,lion,'NOUN',5,conj), f('.','.','PUNCT',3,punct)]).
nouvelle(n03_apposition_fr, fr, 'Denier d\'argent romain, portrait d\'Auguste.',
  [f('Denier',denier,'NOUN',0,root), f('d\'',de,'ADP',3,case), f(argent,argent,'NOUN',1,nmod), f(romain,romain,'ADJ',1,amod), f(',',',','PUNCT',6,punct),
   f(portrait,portrait,'NOUN',1,appos), f('d\'',de,'ADP',8,case), f('Auguste','Auguste','PROPN',6,nmod), f('.','.','PUNCT',1,punct)]).
nouvelle(n04_copule_en, en, 'The man is a portrait of Charles V.',
  [f('The',the,'DET',2,det), f(man,man,'NOUN',5,nsubj), f(is,be,'AUX',5,cop), f(a,a,'DET',5,det), f(portrait,portrait,'NOUN',0,root),
   f(of,of,'ADP',7,case), f('Charles','Charles','PROPN',5,nmod), f('V','V','PROPN',7,'flat:name'), f('.','.','PUNCT',5,punct)]).
nouvelle(n05_copule_fr, fr, 'La femme est une effigie de sainte Catherine.',
  [f('La',le,'DET',2,det), f(femme,femme,'NOUN',5,nsubj), f(est,être,'AUX',5,cop), f(une,un,'DET',5,det), f(effigie,effigie,'NOUN',0,root),
   f(de,de,'ADP',8,case), f(sainte,saint,'ADJ',8,amod), f('Catherine','Catherine','PROPN',5,nmod), f('.','.','PUNCT',5,punct)]).
nouvelle(n06_sketch_of_en, en, 'Sketch of a horse.',
  [f('Sketch',sketch,'NOUN',0,root), f(of,of,'ADP',4,case), f(a,a,'DET',4,det), f(horse,horse,'NOUN',1,nmod), f('.','.','PUNCT',1,punct)]).
nouvelle(n07_esquisse_pour_fr, fr, 'Esquisse pour le plafond de la chapelle Sixtine.',
  [f('Esquisse',esquisse,'NOUN',0,root), f(pour,pour,'ADP',4,case), f(le,le,'DET',4,det), f(plafond,plafond,'NOUN',1,nmod), f(de,de,'ADP',7,case),
   f(la,le,'DET',7,det), f(chapelle,chapelle,'NOUN',4,nmod), f('Sixtine','Sixtine','ADJ',7,amod), f('.','.','PUNCT',1,punct)]).
nouvelle(n08_study_by_en, en, 'Study by Rubens for a lion.',
  [f('Study',study,'NOUN',0,root), f(by,by,'ADP',3,case), f('Rubens','Rubens','PROPN',1,nmod), f(for,for,'ADP',6,case), f(a,a,'DET',6,det),
   f(lion,lion,'NOUN',1,nmod), f('.','.','PUNCT',1,punct)]).
nouvelle(n09_etude_par_fr, fr, 'Étude de lion par Rubens.',
  [f('Étude',étude,'NOUN',0,root), f(de,de,'ADP',3,case), f(lion,lion,'NOUN',1,nmod), f(par,par,'ADP',5,case), f('Rubens','Rubens','PROPN',1,nmod),
   f('.','.','PUNCT',1,punct)]).
nouvelle(n10_sujet_oeuvre_en, en, 'The picture and the portrait show a lion.',
  [f('The',the,'DET',2,det), f(picture,picture,'NOUN',6,nsubj), f(and,and,'CCONJ',5,cc), f(the,the,'DET',5,det), f(portrait,portrait,'NOUN',2,conj),
   fv(show,show,0,root), f(a,a,'DET',8,det), f(lion,lion,'NOUN',6,obj), f('.','.','PUNCT',6,punct)]).
nouvelle(n10b_sujet_oeuvre_fr, fr, 'L\'image et le portrait montrent un lion.',
  [f('L\'',le,'DET',2,det), f(image,image,'NOUN',6,nsubj), f(et,et,'CCONJ',5,cc), f(le,le,'DET',5,det), f(portrait,portrait,'NOUN',2,conj),
   fv(montrent,montrer,0,root), f(un,un,'DET',8,det), f(lion,lion,'NOUN',6,obj), f('.','.','PUNCT',6,punct)]).
nouvelle(n11_recit_conjoint_en, en, 'According to Vasari, the bishop holds a portrait and a lion.',
  [f('According',accord,'VERB',3,case), f(to,to,'ADP',1,fixed), f('Vasari','Vasari','PROPN',7,obl), f(',',',','PUNCT',7,punct), f(the,the,'DET',6,det),
   f(bishop,bishop,'NOUN',7,nsubj), fv(holds,hold,0,root), f(a,a,'DET',9,det), f(portrait,portrait,'NOUN',7,obj), f(and,and,'CCONJ',12,cc),
   f(a,a,'DET',12,det), f(lion,lion,'NOUN',9,conj), f('.','.','PUNCT',7,punct)]).
nouvelle(n12_recit_oeuvre_en, en, 'According to Vasari, the image and the caption show a lion.',
  [f('According',accord,'VERB',3,case), f(to,to,'ADP',1,fixed), f('Vasari','Vasari','PROPN',10,obl), f(',',',','PUNCT',10,punct), f(the,the,'DET',6,det),
   f(image,image,'NOUN',10,nsubj), f(and,and,'CCONJ',9,cc), f(the,the,'DET',9,det), f(caption,caption,'NOUN',6,conj), fv(show,show,0,root),
   f(a,a,'DET',12,det), f(lion,lion,'NOUN',10,obj), f('.','.','PUNCT',10,punct)]).
nouvelle(n13_trois_maillons_fr, fr, 'On voit une image, un texte et un lion.',
  [f('On',on,'PRON',2,nsubj), fv(voit,voir,0,root), f(une,un,'DET',4,det), f(image,image,'NOUN',2,obj), f(',',',','PUNCT',7,punct), f(un,un,'DET',7,det),
   f(texte,texte,'NOUN',4,conj), f(et,et,'CCONJ',10,cc), f(un,un,'DET',10,det), f(lion,lion,'NOUN',4,conj), f('.','.','PUNCT',2,punct)]).
nouvelle(n13b_chaine_fr, fr, 'On voit une image, un texte et un lion.',
  [f('On',on,'PRON',2,nsubj), fv(voit,voir,0,root), f(une,un,'DET',4,det), f(image,image,'NOUN',2,obj), f(',',',','PUNCT',7,punct), f(un,un,'DET',7,det),
   f(texte,texte,'NOUN',4,conj), f(et,et,'CCONJ',10,cc), f(un,un,'DET',10,det), f(lion,lion,'NOUN',7,conj), f('.','.','PUNCT',2,punct)]).
nouvelle(n14_apposition_sketch_en, en, 'Roman coin, a sketch of a lion.',
  [f('Roman','Roman','ADJ',2,amod), f(coin,coin,'NOUN',0,root), f(',',',','PUNCT',5,punct), f(a,a,'DET',5,det), f(sketch,sketch,'NOUN',2,appos),
   f(of,of,'ADP',8,case), f(a,a,'DET',8,det), f(lion,lion,'NOUN',5,nmod), f('.','.','PUNCT',2,punct)]).
nouvelle(n15_copule_autoportrait_fr, fr, 'L\'homme est un autoportrait de l\'artiste.',
  [f('L\'',le,'DET',2,det), f(homme,homme,'NOUN',5,nsubj), f(est,être,'AUX',5,cop), f(un,un,'DET',5,det), f(autoportrait,autoportrait,'NOUN',0,root),
   f(de,de,'ADP',8,case), f('l\'',le,'DET',8,det), f(artiste,artiste,'NOUN',5,nmod), f('.','.','PUNCT',5,punct)]).
nouvelle(n16_apposition_esquisse_fr, fr, 'Portrait de Charles Quint, esquisse pour un lion.',
  [f('Portrait',portrait,'NOUN',0,root), f(de,de,'ADP',3,case), f('Charles','Charles','PROPN',1,nmod), f('Quint','Quint','PROPN',3,'flat:name'), f(',',',','PUNCT',6,punct),
   f(esquisse,esquisse,'NOUN',1,appos), f(pour,pour,'ADP',9,case), f(un,un,'DET',9,det), f(lion,lion,'NOUN',6,nmod), f('.','.','PUNCT',1,punct)]).
nouvelle(n17_autoportrait_en, en, 'Self-portrait of the artist.',
  [f('Self-portrait','self-portrait','NOUN',0,root), f(of,of,'ADP',4,case), f(the,the,'DET',4,det), f(artist,artist,'NOUN',1,nmod), f('.','.','PUNCT',1,punct)]).
nouvelle(n18_depiction_apposition_en, en, 'Sketch by Rubens, depiction of a lion.',
  [f('Sketch',sketch,'NOUN',0,root), f(by,by,'ADP',3,case), f('Rubens','Rubens','PROPN',1,nmod), f(',',',','PUNCT',5,punct), f(depiction,depiction,'NOUN',1,appos),
   f(of,of,'ADP',8,case), f(a,a,'DET',8,det), f(lion,lion,'NOUN',5,nmod), f('.','.','PUNCT',1,punct)]).
nouvelle(n19_study_savant_en, en, 'The scholar wrote a study of the lion in medieval art.',
  [f('The',the,'DET',2,det), f(scholar,scholar,'NOUN',3,nsubj), fvp(wrote,write,0,root), f(a,a,'DET',5,det), f(study,study,'NOUN',3,obj), f(of,of,'ADP',8,case),
   f(the,the,'DET',8,det), f(lion,lion,'NOUN',5,nmod), f(in,in,'ADP',11,case), f(medieval,medieval,'ADJ',11,amod), f(art,art,'NOUN',8,nmod), f('.','.','PUNCT',3,punct)]).
nouvelle(n20_conjoint_de_pont_fr, fr, 'Au fond, une étude et un lion.',
  [f('Au',à,'ADP',2,case), f(fond,fond,'NOUN',5,obl), f(',',',','PUNCT',5,punct), f(une,un,'DET',5,det), f(étude,étude,'NOUN',0,root), f(et,et,'CCONJ',8,cc), f(un,un,'DET',8,det),
   f(lion,lion,'NOUN',5,conj), f('.','.','PUNCT',5,punct)]).
