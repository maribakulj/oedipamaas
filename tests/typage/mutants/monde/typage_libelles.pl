%   Ressource d'essai VALIDE, écrite à la main (les termes sont développés depuis un gabarit, aucun calcul du moteur).
:- module(typage_libelles, [version_typage/1,point/6,domaine_initial/3,exclusion/4,domaine/3,meme_point/3,appariement/4,temoin/2,premisse/2,contradiction/3,suspension/3]).
:- encoding(utf8).
version_typage(v(2,empreintes([]),borne_cas(64))).
point(p('2A',en,p_1_1),'2A',en,p_1_1,n,snake).
point(p('2A',fr,p_1_1),'2A',fr,p_1_1,n,serpent).
point(p('2A(VIPER)',en,p_1_1),'2A(VIPER)',en,p_1_1,n,snake).
point(p('2A(VIPER)',fr,p_1_1),'2A(VIPER)',fr,p_1_1,n,serpent).
point(p('2A(VIPER)',en,cle('VIPER')),'2A(VIPER)',en,cle('VIPER'),n,viper).
point(p('2A(VIPER)',fr,cle('VIPER')),'2A(VIPER)',fr,cle('VIPER'),n,'vipère').
point(p('2A(ASP)',en,p_1_1),'2A(ASP)',en,p_1_1,n,snake).
point(p('2A(ASP)',fr,p_1_1),'2A(ASP)',fr,p_1_1,n,serpent).
point(p('2A(ASP)',en,cle('ASP')),'2A(ASP)',en,cle('ASP'),n,asp).
point(p('2A(ASP)',fr,cle('ASP')),'2A(ASP)',fr,cle('ASP'),n,aspic).
point(p('2B',en,p_1_1),'2B',en,p_1_1,n,bird).
point(p('2B',fr,p_1_1),'2B',fr,p_1_1,n,oiseau).
point(p('2B(DANDELION)',en,p_1_1),'2B(DANDELION)',en,p_1_1,n,bird).
point(p('2B(DANDELION)',fr,p_1_1),'2B(DANDELION)',fr,p_1_1,n,oiseau).
point(p('2B(DANDELION)',en,cle('DANDELION')),'2B(DANDELION)',en,cle('DANDELION'),n,dandelion).
point(p('2B(DANDELION)',fr,cle('DANDELION')),'2B(DANDELION)',fr,cle('DANDELION'),n,pissenlit).
point(p('2C1',en,p_1_1),'2C1',en,p_1_1,n,snake).
point(p('2C1',fr,p_1_1),'2C1',fr,p_1_1,n,serpent).
point(p('2C1(VIPER)',en,p_1_1),'2C1(VIPER)',en,p_1_1,n,snake).
point(p('2C1(VIPER)',fr,p_1_1),'2C1(VIPER)',fr,p_1_1,n,serpent).
point(p('2C1(VIPER)',en,cle('VIPER')),'2C1(VIPER)',en,cle('VIPER'),n,viper).
point(p('2C1(VIPER)',fr,cle('VIPER')),'2C1(VIPER)',fr,cle('VIPER'),n,'vipère').
point(p('2D',en,p_1_1),'2D',en,p_1_1,n,crown).
point(p('2D',en,p_1_3),'2D',en,p_1_3,n,head).
point(p('2D',fr,p_1_1),'2D',fr,p_1_1,n,'tête').
domaine_initial(p('2A',en,p_1_1),[100000101],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2A',fr,p_1_1),[100000101,100000402,bot],ouvert).
domaine_initial(p('2A(VIPER)',en,p_1_1),[100000101],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2A(VIPER)',fr,p_1_1),[100000101,100000402,bot],ouvert).
domaine_initial(p('2A(VIPER)',en,cle('VIPER')),[100000102,100000201],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2A(VIPER)',fr,cle('VIPER')),[100000102,bot],ouvert).
domaine_initial(p('2A(ASP)',en,p_1_1),[100000101],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2A(ASP)',fr,p_1_1),[100000101,100000402,bot],ouvert).
domaine_initial(p('2A(ASP)',en,cle('ASP')),[100000103,100000401],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2A(ASP)',fr,cle('ASP')),[100000103,bot],ouvert).
domaine_initial(p('2B',en,p_1_1),[100000104],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2B',fr,p_1_1),[100000104,bot],ouvert).
domaine_initial(p('2B(DANDELION)',en,p_1_1),[100000104],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2B(DANDELION)',fr,p_1_1),[100000104,bot],ouvert).
domaine_initial(p('2B(DANDELION)',en,cle('DANDELION')),[100000301],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2B(DANDELION)',fr,cle('DANDELION')),[100000301,bot],ouvert).
domaine_initial(p('2C1',en,p_1_1),[100000101],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2C1',fr,p_1_1),[100000101,100000402,bot],ouvert).
domaine_initial(p('2C1(VIPER)',en,p_1_1),[100000101],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2C1(VIPER)',fr,p_1_1),[100000101,100000402,bot],ouvert).
domaine_initial(p('2C1(VIPER)',en,cle('VIPER')),[100000102,100000201],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2C1(VIPER)',fr,cle('VIPER')),[100000102,bot],ouvert).
domaine_initial(p('2D',en,p_1_1),[100000501,100000502],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2D',en,p_1_3),[100000502],clos(hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[]))).
domaine_initial(p('2D',fr,p_1_1),[100000502,bot],ouvert).
exclusion(p('2A(VIPER)',en,cle('VIPER')),100000201,cls(p('2A(VIPER)',en,p_1_1)),[non_vacuite,exhaustif(sens(en,n,snake)),inclus(100000101,100000100),inclus(100000201,100000200),lexfile(100000101,'noun.animal'),lexfile(100000201,'noun.person'),paire_disjointe(animal,personne),prefixe_herite('2A(VIPER)','2A'),classement('2A(VIPER)',p('2A(VIPER)',en,cle('VIPER')),p('2A(VIPER)',en,p_1_1),libelle(en,'snakes: viper')),sens(en,n,snake,100000101)]).
exclusion(p('2A',fr,p_1_1),100000402,trad(p('2A(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2A(VIPER)','2A'),appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2A',fr,p_1_1),bot,trad(p('2A(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2A(VIPER)','2A'),appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2A(VIPER)',fr,p_1_1),100000402,trad(p('2A(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2A(VIPER)','2A'),appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2A(VIPER)',fr,p_1_1),bot,trad(p('2A(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2A(VIPER)','2A'),appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2A(ASP)',fr,p_1_1),100000402,trad(p('2A(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2A(VIPER)','2A'),prefixe_herite('2A(ASP)','2A'),appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2A(ASP)',fr,p_1_1),bot,trad(p('2A(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2A(VIPER)','2A'),prefixe_herite('2A(ASP)','2A'),appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2A(VIPER)',fr,cle('VIPER')),bot,trad(p('2A(VIPER)',en,cle('VIPER'))),[exhaustif(sens(en,n,viper)),appariement('2A(VIPER)',p('2A(VIPER)',en,cle('VIPER')),p('2A(VIPER)',fr,cle('VIPER'))),sens(en,n,viper,100000102),sens(en,n,viper,100000201)]).
exclusion(p('2A(ASP)',fr,cle('ASP')),bot,trad(p('2A(ASP)',en,cle('ASP'))),[exhaustif(sens(en,n,asp)),appariement('2A(ASP)',p('2A(ASP)',en,cle('ASP')),p('2A(ASP)',fr,cle('ASP'))),sens(en,n,asp,100000103),sens(en,n,asp,100000401)]).
exclusion(p('2C1',fr,p_1_1),100000402,trad(p('2C1(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2C1(VIPER)','2C1'),appariement('2C1(VIPER)',p('2C1(VIPER)',en,p_1_1),p('2C1(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2C1',fr,p_1_1),bot,trad(p('2C1(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2C1(VIPER)','2C1'),appariement('2C1(VIPER)',p('2C1(VIPER)',en,p_1_1),p('2C1(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2C1(VIPER)',fr,p_1_1),100000402,trad(p('2C1(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2C1(VIPER)','2C1'),appariement('2C1(VIPER)',p('2C1(VIPER)',en,p_1_1),p('2C1(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2C1(VIPER)',fr,p_1_1),bot,trad(p('2C1(VIPER)',en,p_1_1)),[exhaustif(sens(en,n,snake)),prefixe_herite('2C1(VIPER)','2C1'),appariement('2C1(VIPER)',p('2C1(VIPER)',en,p_1_1),p('2C1(VIPER)',fr,p_1_1)),sens(en,n,snake,100000101)]).
exclusion(p('2C1(VIPER)',fr,cle('VIPER')),bot,trad(p('2C1(VIPER)',en,cle('VIPER'))),[exhaustif(sens(en,n,viper)),appariement('2C1(VIPER)',p('2C1(VIPER)',en,cle('VIPER')),p('2C1(VIPER)',fr,cle('VIPER'))),sens(en,n,viper,100000102),sens(en,n,viper,100000201)]).
exclusion(p('2B',en,p_1_1),100000104,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B(DANDELION)',en,p_1_1),100000104,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B',fr,p_1_1),100000104,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B',fr,p_1_1),bot,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B(DANDELION)',fr,p_1_1),100000104,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B(DANDELION)',fr,p_1_1),bot,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B(DANDELION)',en,cle('DANDELION')),100000301,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B(DANDELION)',fr,cle('DANDELION')),100000301,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
exclusion(p('2B(DANDELION)',fr,cle('DANDELION')),bot,ac(comp(p('2B',en,p_1_1)),[sans_temoin]),[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
domaine(p('2A',en,p_1_1),[100000101],fixe).
domaine(p('2A',fr,p_1_1),[100000101],fixe).
domaine(p('2A(VIPER)',en,p_1_1),[100000101],fixe).
domaine(p('2A(VIPER)',fr,p_1_1),[100000101],fixe).
domaine(p('2A(VIPER)',en,cle('VIPER')),[100000102],fixe).
domaine(p('2A(VIPER)',fr,cle('VIPER')),[100000102],fixe).
domaine(p('2A(ASP)',en,p_1_1),[100000101],fixe).
domaine(p('2A(ASP)',fr,p_1_1),[100000101],fixe).
domaine(p('2A(ASP)',en,cle('ASP')),[100000103,100000401],inchange).
domaine(p('2A(ASP)',fr,cle('ASP')),[100000103,100000401],ouvert).
domaine(p('2B',en,p_1_1),[],vide).
domaine(p('2B',fr,p_1_1),[],vide).
domaine(p('2B(DANDELION)',en,p_1_1),[],vide).
domaine(p('2B(DANDELION)',fr,p_1_1),[],vide).
domaine(p('2B(DANDELION)',en,cle('DANDELION')),[],vide).
domaine(p('2B(DANDELION)',fr,cle('DANDELION')),[],vide).
domaine(p('2C1',en,p_1_1),[100000101],fixe).
domaine(p('2C1',fr,p_1_1),[100000101],fixe).
domaine(p('2C1(VIPER)',en,p_1_1),[100000101],fixe).
domaine(p('2C1(VIPER)',fr,p_1_1),[100000101],fixe).
domaine(p('2C1(VIPER)',en,cle('VIPER')),[100000102,100000201],inchange).
domaine(p('2C1(VIPER)',fr,cle('VIPER')),[100000102,100000201],ouvert).
domaine(p('2D',en,p_1_1),[100000501,100000502],inchange).
domaine(p('2D',en,p_1_3),[100000502],fixe).
domaine(p('2D',fr,p_1_1),[100000502,bot],inchange).
meme_point(p('2A(VIPER)',en,p_1_1),p('2A',en,p_1_1),prefixe_herite('2A')).
meme_point(p('2A(VIPER)',fr,p_1_1),p('2A',fr,p_1_1),prefixe_herite('2A')).
meme_point(p('2A(ASP)',en,p_1_1),p('2A',en,p_1_1),prefixe_herite('2A')).
meme_point(p('2A(ASP)',fr,p_1_1),p('2A',fr,p_1_1),prefixe_herite('2A')).
meme_point(p('2B(DANDELION)',en,p_1_1),p('2B',en,p_1_1),prefixe_herite('2B')).
meme_point(p('2B(DANDELION)',fr,p_1_1),p('2B',fr,p_1_1),prefixe_herite('2B')).
meme_point(p('2C1(VIPER)',en,p_1_1),p('2C1',en,p_1_1),prefixe_herite('2C1')).
meme_point(p('2C1(VIPER)',fr,p_1_1),p('2C1',fr,p_1_1),prefixe_herite('2C1')).
appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1),vitale([p('2A(VIPER)',en,p_1_1)-p('2A(VIPER)',fr,p_1_1),p('2A(VIPER)',en,cle('VIPER'))-p('2A(VIPER)',fr,cle('VIPER'))])).
appariement('2A(VIPER)',p('2A(VIPER)',en,cle('VIPER')),p('2A(VIPER)',fr,cle('VIPER')),vitale([p('2A(VIPER)',en,p_1_1)-p('2A(VIPER)',fr,p_1_1),p('2A(VIPER)',en,cle('VIPER'))-p('2A(VIPER)',fr,cle('VIPER'))])).
appariement('2A(ASP)',p('2A(ASP)',en,p_1_1),p('2A(ASP)',fr,p_1_1),vitale([p('2A(ASP)',en,p_1_1)-p('2A(ASP)',fr,p_1_1),p('2A(ASP)',en,cle('ASP'))-p('2A(ASP)',fr,cle('ASP'))])).
appariement('2A(ASP)',p('2A(ASP)',en,cle('ASP')),p('2A(ASP)',fr,cle('ASP')),vitale([p('2A(ASP)',en,p_1_1)-p('2A(ASP)',fr,p_1_1),p('2A(ASP)',en,cle('ASP'))-p('2A(ASP)',fr,cle('ASP'))])).
appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1),vitale([p('2B(DANDELION)',en,p_1_1)-p('2B(DANDELION)',fr,p_1_1),p('2B(DANDELION)',en,cle('DANDELION'))-p('2B(DANDELION)',fr,cle('DANDELION'))])).
appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION')),vitale([p('2B(DANDELION)',en,p_1_1)-p('2B(DANDELION)',fr,p_1_1),p('2B(DANDELION)',en,cle('DANDELION'))-p('2B(DANDELION)',fr,cle('DANDELION'))])).
appariement('2C1(VIPER)',p('2C1(VIPER)',en,p_1_1),p('2C1(VIPER)',fr,p_1_1),vitale([p('2C1(VIPER)',en,p_1_1)-p('2C1(VIPER)',fr,p_1_1),p('2C1(VIPER)',en,cle('VIPER'))-p('2C1(VIPER)',fr,cle('VIPER'))])).
appariement('2C1(VIPER)',p('2C1(VIPER)',en,cle('VIPER')),p('2C1(VIPER)',fr,cle('VIPER')),vitale([p('2C1(VIPER)',en,p_1_1)-p('2C1(VIPER)',fr,p_1_1),p('2C1(VIPER)',en,cle('VIPER'))-p('2C1(VIPER)',fr,cle('VIPER'))])).
temoin(comp(p('2A',en,p_1_1)),[p('2A',en,p_1_1)-100000101,p('2A',fr,p_1_1)-100000101,p('2A(VIPER)',en,p_1_1)-100000101,p('2A(VIPER)',fr,p_1_1)-100000101,p('2A(ASP)',en,p_1_1)-100000101,p('2A(ASP)',fr,p_1_1)-100000101,p('2A(VIPER)',en,cle('VIPER'))-100000102,p('2A(VIPER)',fr,cle('VIPER'))-100000102]).
temoin(comp(p('2A(ASP)',en,cle('ASP'))),[p('2A(ASP)',en,cle('ASP'))-100000103,p('2A(ASP)',fr,cle('ASP'))-100000103]).
temoin(comp(p('2C1',en,p_1_1)),[p('2C1',en,p_1_1)-100000101,p('2C1',fr,p_1_1)-100000101,p('2C1(VIPER)',en,p_1_1)-100000101,p('2C1(VIPER)',fr,p_1_1)-100000101]).
temoin(comp(p('2C1(VIPER)',en,cle('VIPER'))),[p('2C1(VIPER)',en,cle('VIPER'))-100000102,p('2C1(VIPER)',fr,cle('VIPER'))-100000102]).
temoin(comp(p('2D',en,p_1_1)),[p('2D',en,p_1_1)-100000501]).
temoin(comp(p('2D',en,p_1_3)),[p('2D',en,p_1_3)-100000502]).
temoin(comp(p('2D',fr,p_1_1)),[p('2D',fr,p_1_1)-100000502]).
premisse(non_vacuite,postulat('sortes:non_vacuite_des_concepts',prov(table_sortes,'essai-1'))).
premisse(exhaustif(sens(en,n,snake)),hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[])).
premisse(inclus(100000101,100000100),attestee(prov(wordnet30,hyp))).
premisse(inclus(100000201,100000200),attestee(prov(wordnet30,hyp))).
premisse(lexfile(100000101,'noun.animal'),attestee(prov(wordnet30,lexfile))).
premisse(lexfile(100000201,'noun.person'),attestee(prov(wordnet30,lexfile))).
premisse(paire_disjointe(animal,personne),hypothese(connaissance_non_attestee,table_sortes('essai-1'),[])).
premisse(prefixe_herite('2A(VIPER)','2A'),hypothese(connaissance_non_attestee,adaptateur(p_pref),[])).
premisse(classement('2A(VIPER)',p('2A(VIPER)',en,cle('VIPER')),p('2A(VIPER)',en,p_1_1),libelle(en,'snakes: viper')),hypothese(connaissance_non_attestee,adaptateur(p_cls),[])).
premisse(sens(en,n,snake,100000101),attestee(prov(wordnet30,synset))).
premisse(appariement('2A(VIPER)',p('2A(VIPER)',en,p_1_1),p('2A(VIPER)',fr,p_1_1)),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(prefixe_herite('2A(ASP)','2A'),hypothese(connaissance_non_attestee,adaptateur(p_pref),[])).
premisse(exhaustif(sens(en,n,viper)),hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[])).
premisse(appariement('2A(VIPER)',p('2A(VIPER)',en,cle('VIPER')),p('2A(VIPER)',fr,cle('VIPER'))),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(sens(en,n,viper,100000102),attestee(prov(wordnet30,synset))).
premisse(sens(en,n,viper,100000201),attestee(prov(wordnet30,synset))).
premisse(exhaustif(sens(en,n,asp)),hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[])).
premisse(appariement('2A(ASP)',p('2A(ASP)',en,cle('ASP')),p('2A(ASP)',fr,cle('ASP'))),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(sens(en,n,asp,100000103),attestee(prov(wordnet30,synset))).
premisse(sens(en,n,asp,100000401),attestee(prov(wordnet30,synset))).
premisse(prefixe_herite('2C1(VIPER)','2C1'),hypothese(connaissance_non_attestee,adaptateur(p_pref),[])).
premisse(appariement('2C1(VIPER)',p('2C1(VIPER)',en,p_1_1),p('2C1(VIPER)',fr,p_1_1)),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(appariement('2C1(VIPER)',p('2C1(VIPER)',en,cle('VIPER')),p('2C1(VIPER)',fr,cle('VIPER'))),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(exhaustif(sens(en,n,bird)),hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[])).
premisse(exhaustif(sens(en,n,dandelion)),hypothese(inventaire_non_atteste,inventaire_k1(wordnet30),[])).
premisse(inclus(100000104,100000100),attestee(prov(wordnet30,hyp))).
premisse(inclus(100000301,100000300),attestee(prov(wordnet30,hyp))).
premisse(lexfile(100000104,'noun.animal'),attestee(prov(wordnet30,lexfile))).
premisse(lexfile(100000301,'noun.plant'),attestee(prov(wordnet30,lexfile))).
premisse(paire_disjointe(animal,plante),hypothese(connaissance_non_attestee,table_sortes('essai-1'),[])).
premisse(prefixe_herite('2B(DANDELION)','2B'),hypothese(connaissance_non_attestee,adaptateur(p_pref),[])).
premisse(classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),hypothese(connaissance_non_attestee,adaptateur(p_cls),[])).
premisse(appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),hypothese(connaissance_non_attestee,adaptateur(p_trad),[])).
premisse(sens(en,n,bird,100000104),attestee(prov(wordnet30,synset))).
premisse(sens(en,n,dandelion,100000301),attestee(prov(wordnet30,synset))).
contradiction(comp(p('2B',en,p_1_1)),[cls(p('2B(DANDELION)',en,cle('DANDELION')))],[non_vacuite,exhaustif(sens(en,n,bird)),exhaustif(sens(en,n,dandelion)),inclus(100000104,100000100),inclus(100000301,100000300),lexfile(100000104,'noun.animal'),lexfile(100000301,'noun.plant'),paire_disjointe(animal,plante),prefixe_herite('2B(DANDELION)','2B'),classement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',en,p_1_1),libelle(en,'birds: dandelion')),appariement('2B(DANDELION)',p('2B(DANDELION)',en,p_1_1),p('2B(DANDELION)',fr,p_1_1)),appariement('2B(DANDELION)',p('2B(DANDELION)',en,cle('DANDELION')),p('2B(DANDELION)',fr,cle('DANDELION'))),sens(en,n,bird,100000104),sens(en,n,dandelion,100000301)]).
suspension(p('2C1(VIPER)',en,p_1_1),cls(p('2C1(VIPER)',en,cle('VIPER'))),[verbe_de_changement('2C',en,turn,200000001)]).
suspension(p('2C1(VIPER)',en,cle('VIPER')),cls(p('2C1(VIPER)',en,p_1_1)),[verbe_de_changement('2C',en,turn,200000001)]).
suspension(p('2C1(VIPER)',fr,p_1_1),cls(p('2C1(VIPER)',fr,cle('VIPER'))),[verbe_de_changement('2C',fr,transformer,200000001)]).
suspension(p('2C1(VIPER)',fr,cle('VIPER')),cls(p('2C1(VIPER)',fr,p_1_1)),[verbe_de_changement('2C',fr,transformer,200000001)]).
