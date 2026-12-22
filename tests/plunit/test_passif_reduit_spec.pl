/*  TESTS DE SPÉCIFICATION de PR-1 : le passif réduit des libellés Iconclass anglais.

    SPÉCIFICATION : /home/user/donnees/etudes/compil_non_lie_2212/SPEC_PASSIF_REDUIT.md, version 0.3 (22/12), SHA-256
    cfde12c0e69d21fb845cd74703ecf5f4288a07c217b7da43776e8bfcfcb25018 ; citée ci-dessous par « § n » et « condition k » (§ 3). Les § 3 bis et
    § 3 ter (adjudications de l'orchestrateur) l'emportent sur le § 3. Les attendus viennent de ce texte et de rien d'autre : ni du code testé,
    ni de ses sorties. Le code n'a servi qu'à lire des interfaces (compiler/3, interpreter/5 et /7, graphe/5, partie/7 de libelles_lus, les
    formes des requêtes et des assertions, definitions:conditions/7).

    INTERFACE (§ 3 bis, « Signal de définition »).
      I1. Le signal est l'option `libelle_iconclass` (un atome de la liste d'options) de interpretation:interpreter/7 (arité 7 avec FinTitre et
          Options). Elle est passée par la compilation des définitions : compiler/3, requetes_iconclass:graphe/5, definitions:conditions/7.
      I2. Sans cette option, interpreter/5 et /7 lisent un TEXTE, même avec le genre `description` : la règle n'y est pas appliquée.
      Non couvert ici : outils/bancs/adaptateur_scene.pl (nommé au § 3 bis), dont l'interface n'est pas exercée.
    Les raisons sont reconnues par leur foncteur à un argument, quel que soit l'argument (§ 3 écrit « (V) » sans dire ce qu'est V).

    LECTURES QUE LE TEXTE NE FIXE PAS MOT POUR MOT, choisies ici (chaque test concerné le dit) :
      T1. « La condition ne peut pas être établie » (§ 3) : illustrée par Tense=Past sans aucun trait VerbForm (condition 1).
      T4. Un participe en `acl` à l'intérieur d'une relative « se trouve dans une relative » (condition 4) : la règle ne s'applique pas.
      T6. Un passif réduit en `acl` avec « by » : le nom complété est patient (§ 3 ne parle que du `nsubj` ; le lecteur lit ainsi un participe
          passé épithète, en-tête d'interpretation.pl). Sans « by » ni objet, le générateur admet la lecture actuelle comme le nom lu patient.
      T7. « Un conj sans nsubj propre prend pour sujet celui du verbe qui le gouverne » (§ 3 ter) vaut aussi sans objet et avec « by » : ce sujet
          est alors le patient du conj (§ 3, « le nsubj devient patient »).
      T8. Sans `nsubj` et avec objet, la lecture actuelle est gardée (§ 3 bis) ; si la phrase porte aussi « by », le seul écart toléré est un
          agent « by » ajouté (§ 4).

    DONNÉES. Aucune base n'est lue : les analyses sont des fixtures figées (celles des cas réels de l'étude sont recopiées de libelles_lus.pl ; les
    autres sont écrites à la main au même format mot/9), et iconclass, WordNet et WOLF sont remplacés par un petit lexique écrit ici. Les tests
    tournent donc aussi en CI. Aucun appel à UDPipe.

    GRAINES. Le générateur a une graine fixée (20261222) ET une graine variable : OEDIPAMAAS_GRAINE (entier), sinon tirée de l'horloge ; elle est
    écrite sur la sortie d'erreur, et OEDIPAMAAS_GRAINE=<valeur écrite> la rejoue. OEDIPAMAAS_CAS_PASSIF : le nombre de cas par graine (300).

    Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster.  */
:- encoding(utf8).

% les ressources remplacées : déclarées AVANT le chargement des modules (morphologie les indexe au chargement)
:- dynamic iconclass:enfant/3, iconclass:n/1, iconclass:libelle/3, wordnet:s/6, wordnet:exc/3, wordnet:hyp/2, wordnet:ins/2,
           wordnet:lexfile/2, ressources:wolf/2, libelles_lus:partie/7, sujets:ferme/2.

:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/morphologie', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

% ================================================================================================================================
% Le lexique de remplacement et l'environnement
% ================================================================================================================================

lexique_verbes([suckle, consecrate, anoint, sell, bring, crown, mock, behead, stone, weep, crow, heal, see, flee, crucify, slay, be, have,
                sow, brand]).
lexique_noms([king, bishop, elder, tribe, soul, devil, monk, son, bitch, infant, soldier, cock, man, angel, saint, cross, stone, thorn,
              friend, child, sheep, lightning, shepherd, sower, seed, person]).

:- dynamic pret/0.
preparer :- pret, !.
preparer :-
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    lexique_verbes(Vs), lexique_noms(Ns),
    forall(nth1(I, Vs, V), ( S is 200000000 + I, assertz(wordnet:s(S, 1, V, v, 1, 1)) )),
    forall(nth1(I, Ns, N), ( S is 100000000 + I, assertz(wordnet:s(S, 1, N, n, 1, 1)) )),
    morphologie:indexer,
    graines,
    assertz(pret).

% ================================================================================================================================
% Les fixtures : cas(Id, Notation, Langue, Libelle, Mots)
% ================================================================================================================================

:- discontiguous cas/5.

% --- analyses réelles de l'étude, recopiées telles quelles de libelles_lus.pl ------------------------------------------------------

cas(samuel, '71F8131', en, 'Samuel suckled by Hannah',
    [mot(1,'Samuel','Samuel','PROPN',['Number'='Sing'],2,nsubj,0,6),
     mot(2,suckled,suckle,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,7,14),
     mot(3,by,by,'ADP',[],4,case,15,17),
     mot(4,'Hannah','Hannah','PROPN',['Number'='Sing'],2,obl,18,24)]).
cas(cyrus, '98B(CYRUS)12', en, 'the infant Cyrus suckled by a bitch',
    [mot(1,the,the,'DET',['Definite'='Def','PronType'='Art'],3,det,0,3),
     mot(2,infant,infant,'NOUN',['Number'='Sing'],3,compound,4,10),
     mot(3,'Cyrus','Cyrus','PROPN',['Number'='Sing'],4,nsubj,11,16),
     mot(4,suckled,suckle,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,17,24),
     mot(5,by,by,'ADP',[],7,case,25,27),
     mot(6,a,a,'DET',['Definite'='Ind','PronType'='Art'],7,det,28,29),
     mot(7,bitch,bitch,'NOUN',['Number'='Sing'],4,obl,30,35)]).
cas(nicholas, '11H(NICHOLAS)32', en, 'St. Nicholas consecrated bishop',
    [mot(1,'St','St','PROPN',['Number'='Sing'],4,vocative,0,2),
     mot(2,'.','.','PUNCT',[],1,punct,2,3),
     mot(3,'Nicholas','Nicholas','PROPN',['Number'='Sing'],4,nsubj,4,12),
     mot(4,consecrated,consecrate,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,13,24),
     mot(5,bishop,bishop,'NOUN',['Number'='Sing'],4,obj,25,31)]).
cas(david, '71H482', en, 'David anointed king by the elders of Israel',
    [mot(1,'David','David','PROPN',['Number'='Sing'],2,nsubj,0,5),
     mot(2,anointed,anoint,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,6,14),
     mot(3,king,king,'NOUN',['Number'='Sing'],2,obj,15,19),
     mot(4,by,by,'ADP',[],6,case,20,22),
     mot(5,the,the,'DET',['Definite'='Def','PronType'='Art'],6,det,23,26),
     mot(6,elders,elder,'NOUN',['Number'='Plur'],2,obl,27,33),
     mot(7,of,of,'ADP',[],8,case,34,36),
     mot(8,'Israel','Israel','PROPN',['Number'='Sing'],6,nmod,37,43)]).
cas(tobit, '71T36', en, 'Tobit mocked by his friends',
    [mot(1,'Tobit','Tobit','PROPN',['Number'='Sing'],2,nsubj,0,5),
     mot(2,mocked,mock,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,6,12),
     mot(3,by,by,'ADP',[],5,case,13,15),
     mot(4,his,his,'PRON',['Case'='Gen','Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'],5,'nmod:poss',16,19),
     mot(5,friends,friend,'NOUN',['Number'='Plur'],2,obl,20,27)]).
% un participe que l'analyseur dit déjà passif (VerbForm=Part, Voice=Pass, sans auxiliaire)
cas(bartholomew, '73F2751', en, 'Bartholomew crowned by Christ and Mary',
    [mot(1,'Bartholomew','Bartholomew','PROPN',['Number'='Sing'],2,nsubj,0,11),
     mot(2,crowned,crown,'VERB',['Mood'='Ind','Tense'='Past','VerbForm'='Part','Voice'='Pass'],0,root,12,19),
     mot(3,by,by,'ADP',[],4,case,20,22),
     mot(4,'Christ','Christ','PROPN',['Number'='Sing'],2,obl,23,29),
     mot(5,and,and,'CCONJ',[],6,cc,30,33),
     mot(6,'Mary','Mary','PROPN',['Number'='Sing'],4,conj,34,38)]).
% « is consecrated bishop » : le participe est ici amod du nom attribut (condition 3 fausse)
cas(kilian, '11H(KILIAN)32', en, 'saint Kilian is consecrated bishop',
    [mot(1,saint,saint,'NOUN',['Number'='Sing'],4,'nsubj:pass',0,5),
     mot(2,'Kilian','Kilian','PROPN',['Number'='Sing'],1,flat,6,12),
     mot(3,is,be,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],5,cop,13,15),
     mot(4,consecrated,consecrate,'VERB',['Tense'='Past','VerbForm'='Part','Voice'='Pass'],5,amod,16,27),
     mot(5,bishop,bishop,'NOUN',['Number'='Sing'],0,root,28,34)]).
% le français : le libellé réel au participe
cas(samuel_fr, '71F8131', fr, 'Samuel allaité par Anne',
    [mot(1,'Samuel','Samuel','PROPN',[],0,root,0,6),
     mot(2,allaité,allaiter,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part','Voice'='Pass'],1,acl,7,14),
     mot(3,par,par,'ADP',[],4,case,15,18),
     mot(4,'Anne','Anne','PROPN',[],2,'obl:agent',19,23)]).

% --- analyses écrites à la main : a(Id, Notation, Langue, Mots), Mots = m(Forme, Lemme, Cat, Traits, Tete, Relation) -----------------

trait_fin(['Mood'='Ind','Tense'='Past','VerbForm'='Fin']).
trait_pres(['Mood'='Ind','Tense'='Pres','VerbForm'='Fin']).

% Jesse : la tête du libellé réel 71H114, au présent
a(jesse, '71H114', en,
  [m('Jesse','Jesse','PROPN',[],2,nsubj), m(brings,bring,'VERB',T,0,root), m(his,his,'PRON',['Poss'='Yes','PronType'='Prs'],4,'nmod:poss'),
   m(sons,son,'NOUN',['Number'='Plur'],2,obj)]) :- trait_pres(T).
% la relative (d'après le libellé réel 11F831, sans « legend of » ni « to the devil »)
a(theophilus, '11F831', en,
  [m(the,the,'DET',[],2,det), m(monk,monk,'NOUN',['Number'='Sing'],0,root), m('Theophilus','Theophilus','PROPN',[],2,appos),
   m(',',',','PUNCT',[],6,punct), m(who,who,'PRON',['PronType'='Rel'],6,nsubj), m(sold,sell,'VERB',T,2,'acl:relcl'),
   m(his,his,'PRON',['Poss'='Yes','PronType'='Prs'],8,'nmod:poss'), m(soul,soul,'NOUN',['Number'='Sing'],6,obj)]) :- trait_fin(T).

% français, passé simple actif : Tense=Past, VerbForm=Fin, sans auxiliaire, avec objet (toutes les conditions de forme, mais § 2 : pas le français)
a(samuel_passe_simple_fr, '99Z1', fr,
  [m('Samuel','Samuel','PROPN',[],2,nsubj),
   m(allaita,allaiter,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root),
   m(le,le,'DET',[],4,det), m(roi,roi,'NOUN',['Number'='Sing'],2,obj)]).

% verbe au passé AVEC auxiliaire (condition 2)
a(has_suckled, '99Z2', en,
  [m('Hannah','Hannah','PROPN',[],3,nsubj), m(has,have,'AUX',T1,3,aux), m(suckled,suckle,'VERB',['Tense'='Past','VerbForm'='Part'],0,root),
   m('Samuel','Samuel','PROPN',[],3,obj)]) :- trait_pres(T1).
a(had_suckled, '99Z3', en,
  [m('Hannah','Hannah','PROPN',[],3,nsubj), m(had,have,'AUX',T1,3,aux), m(suckled,suckle,'VERB',['Tense'='Past','VerbForm'='Part'],0,root),
   m('Samuel','Samuel','PROPN',[],3,obj)]) :- trait_fin(T1).
a(was_suckled, '99Z4', en,
  [m('Samuel','Samuel','PROPN',[],3,'nsubj:pass'), m(was,be,'AUX',T1,3,'aux:pass'),
   m(suckled,suckle,'VERB',['Tense'='Past','VerbForm'='Part','Voice'='Pass'],0,root), m(by,by,'ADP',[],5,case),
   m('Hannah','Hannah','PROPN',[],3,obl)]) :- trait_fin(T1).

% T1 : Tense=Past sans VerbForm
a(indetermine, '99Z5', en,
  [m('Samuel','Samuel','PROPN',[],2,nsubj), m(suckled,suckle,'VERB',['Mood'='Ind','Tense'='Past'],0,root), m(by,by,'ADP',[],4,case),
   m('Hannah','Hannah','PROPN',[],2,obl)]).

% condition 3 : acl (le nom complété est patient ; le « by » devient agent)
a(acl, '99Z6', en,
  [m(saint,saint,'NOUN',['Number'='Sing'],0,root), m(crowned,crown,'VERB',['Tense'='Past','VerbForm'='Part'],1,acl),
   m(by,by,'ADP',[],4,case), m(angels,angel,'NOUN',['Number'='Plur'],2,obl)]).
% condition 3 : conj d'un verbe qui satisfait la règle
a(conj, '99Z7', en,
  [m('Christ','Christ','PROPN',[],2,nsubj), m(crowned,crown,'VERB',T,0,root), m(with,with,'ADP',[],4,case),
   m(thorns,thorn,'NOUN',['Number'='Plur'],2,obl), m(and,and,'CCONJ',[],6,cc), m(mocked,mock,'VERB',T,2,conj), m(by,by,'ADP',[],8,case),
   m(soldiers,soldier,'NOUN',['Number'='Plur'],6,obl)]) :- trait_fin(T).
% condition 3 : parataxis
a(parataxis, '99Z8', en,
  [m('Peter','Peter','PROPN',[],2,nsubj), m(weeps,weep,'VERB',P,0,root), m(',',',','PUNCT',[],5,punct),
   m('John','John','PROPN',[],5,nsubj), m(beheaded,behead,'VERB',T,2,parataxis), m(by,by,'ADP',[],7,case),
   m('Herod','Herod','PROPN',[],5,obl)]) :- trait_pres(P), trait_fin(T).
% condition 3 fausse : advcl
a(advcl, '99Z9', en,
  [m('Peter','Peter','PROPN',[],2,nsubj), m(weeps,weep,'VERB',P,0,root), m(when,when,'SCONJ',[],6,mark), m(the,the,'DET',[],5,det),
   m(cock,cock,'NOUN',['Number'='Sing'],6,nsubj), m(crowed,crow,'VERB',T,2,advcl)]) :- trait_pres(P), trait_fin(T).
% condition 3 fausse : acl:relcl sans pronom relatif sujet (whom est objet)
a(relcl_objet, '99Z10', en,
  [m(the,the,'DET',[],2,det), m(man,man,'NOUN',['Number'='Sing'],0,root), m(whom,whom,'PRON',['PronType'='Rel'],5,obj),
   m('Christ','Christ','PROPN',[],5,nsubj), m(healed,heal,'VERB',T,2,'acl:relcl')]) :- trait_fin(T).
% conditions 3 et 4 : conjoint d'un verbe de relative, avec objet
a(conj_de_relative, '99Z11', en,
  [m(the,the,'DET',[],2,det), m(monk,monk,'NOUN',['Number'='Sing'],0,root), m(who,who,'PRON',['PronType'='Rel'],4,nsubj),
   m(fled,flee,'VERB',T,2,'acl:relcl'), m(and,and,'CCONJ',[],6,cc), m(sold,sell,'VERB',T,4,conj),
   m(his,his,'PRON',['Poss'='Yes','PronType'='Prs'],8,'nmod:poss'), m(soul,soul,'NOUN',['Number'='Sing'],6,obj)]) :- trait_fin(T).
% condition 4 : pronom relatif sujet, relation `acl` (et non acl:relcl)
a(pronom_relatif_acl, '99Z12', en,
  [m(the,the,'DET',[],2,det), m(monk,monk,'NOUN',['Number'='Sing'],0,root), m(who,who,'PRON',['PronType'='Rel'],4,nsubj),
   m(sold,sell,'VERB',T,2,acl), m(his,his,'PRON',['Poss'='Yes','PronType'='Prs'],6,'nmod:poss'),
   m(soul,soul,'NOUN',['Number'='Sing'],4,obj)]) :- trait_fin(T).
% condition 4 (T4) : acl à l'intérieur d'une relative
a(acl_dans_relative, '99Z13', en,
  [m(the,the,'DET',[],2,det), m(man,man,'NOUN',['Number'='Sing'],0,root), m(who,who,'PRON',['PronType'='Rel'],4,nsubj),
   m(sees,see,'VERB',P,2,'acl:relcl'), m(a,a,'DET',[],6,det), m(saint,saint,'NOUN',['Number'='Sing'],4,obj),
   m(crowned,crown,'VERB',['Tense'='Past','VerbForm'='Part'],6,acl), m(by,by,'ADP',[],9,case),
   m(angels,angel,'NOUN',['Number'='Plur'],7,obl)]) :- trait_pres(P).
% « les autres compléments gardent leur lecture »
a(lieu, '99Z14', en,
  [m('Peter','Peter','PROPN',[],2,nsubj), m(crucified,crucify,'VERB',T,0,root), m(on,on,'ADP',[],5,case), m(a,a,'DET',[],5,det),
   m(cross,cross,'NOUN',['Number'='Sing'],2,obl)]) :- trait_fin(T).
a(instrument, '99Z15', en,
  [m('Stephen','Stephen','PROPN',[],2,nsubj), m(stoned,stone,'VERB',T,0,root), m(with,with,'ADP',[],4,case),
   m(stones,stone,'NOUN',['Number'='Plur'],2,obl)]) :- trait_fin(T).
% T3
a(objet_sans_by, '99Z16', en,
  [m('David','David','PROPN',[],2,nsubj), m(slew,slay,'VERB',T,0,root), m('Goliath','Goliath','PROPN',[],2,obj)]) :- trait_fin(T).

% § 3 ter : objet et nsubj sans « by », la phrase active de même forme
a(sower, '99Z17', en,
  [m(a,a,'DET',[],2,det), m(sower,sower,'NOUN',['Number'='Sing'],3,nsubj), m(sowed,sow,'VERB',T,0,root), m(good,good,'ADJ',[],5,amod),
   m(seeds,seed,'NOUN',['Number'='Plur'],3,obj)]) :- trait_fin(T).
% § 3 bis : sans nsubj, objet présent : participe antéposé ou épithète
a(crucified_christ, '99Z18', en,
  [m(crucified,crucify,'VERB',T,0,root), m('Christ','Christ','PROPN',[],1,obj)]) :- trait_fin(T).
a(branded_person, '99Z19', en,
  [m(branded,brand,'VERB',['Tense'='Past','VerbForm'='Part'],0,root), m(person,person,'NOUN',['Number'='Sing'],1,obj)]).
a(consecrated_sans_sujet, '99Z20', en,
  [m(consecrated,consecrate,'VERB',T,0,root), m(bishop,bishop,'NOUN',['Number'='Sing'],1,obj)]) :- trait_fin(T).
% sans nsubj ni objet, avec « by » : la règle s'applique, « by » est agent
a(crowned_by_angels, '99Z21', en,
  [m(crowned,crown,'VERB',T,0,root), m(by,by,'ADP',[],3,case), m(angels,angel,'NOUN',['Number'='Plur'],1,obl)]) :- trait_fin(T).
% § 3 ter : verbe coordonné qui hérite du sujet
a(conj_herite, '99Z22', en,
  [m('Samuel','Samuel','PROPN',[],2,nsubj), m(mocked,mock,'VERB',T,0,root), m(and,and,'CCONJ',[],4,cc), m(crowned,crown,'VERB',T,2,conj),
   m(king,king,'NOUN',['Number'='Sing'],4,obj)]) :- trait_fin(T).
a(conj_herite_by, '99Z23', en,
  [m('Samuel','Samuel','PROPN',[],2,nsubj), m(mocked,mock,'VERB',T,0,root), m(and,and,'CCONJ',[],4,cc), m(anointed,anoint,'VERB',T,2,conj),
   m(king,king,'NOUN',['Number'='Sing'],4,obj), m(by,by,'ADP',[],8,case), m(the,the,'DET',[],8,det),
   m(elders,elder,'NOUN',['Number'='Plur'],4,obl)]) :- trait_fin(T).
a(conj_herite_sans_objet, '99Z24', en,
  [m('Samuel','Samuel','PROPN',[],2,nsubj), m(mocked,mock,'VERB',T,0,root), m(and,and,'CCONJ',[],4,cc), m(crowned,crown,'VERB',T,2,conj),
   m(by,by,'ADP',[],6,case), m(angels,angel,'NOUN',['Number'='Plur'],4,obl)]) :- trait_fin(T).
% condition 3 fausse : conj d'un verbe au présent
a(conj_d_un_present, '99Z25', en,
  [m('Peter','Peter','PROPN',[],2,nsubj), m(weeps,weep,'VERB',P,0,root), m(and,and,'CCONJ',[],4,cc), m(crowned,crown,'VERB',T,2,conj),
   m(king,king,'NOUN',['Number'='Sing'],4,obj)]) :- trait_pres(P), trait_fin(T).

cas(Id, N, L, Net, Ms) :- a(Id, N, L, Specs), positions(Specs, Net, Ms).

positions(Specs, Net, Ms) :- positions_(Specs, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
positions_([], _, _, [], []).
positions_([m(F, Le, C, Tr, H, R)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Le, C, Tr, H, R, D, Fin)|Ms]) :-
    (   I == 1 -> D = 0, Txt = F
    ;   memberchk(F, [',', '.', ';', ':']) -> D = Prec, Txt = F
    ;   D is Prec + 1, atom_concat(' ', F, Txt)
    ),
    atom_length(F, Len), Fin is D + Len, I1 is I + 1,
    positions_(Ws, I1, Fin, Fs, Ms).

% ================================================================================================================================
% Lire : une définition (compiler/3) et un texte (interpreter/5)
% ================================================================================================================================

compiler_mots(N, L, Net, Ms, C) :-
    setup_call_cleanup(
        ( retractall(libelles_lus:partie(N, L, _, _, _, _, _)),
          assertz(libelles_lus:partie(N, L, 1, propre, Net, [], [phrase(Ms)])) ),
        once(requetes_iconclass:compiler(N, L, C)),
        retractall(libelles_lus:partie(N, L, _, _, _, _, _))).

definition(Id, def(Statut, Suff, Raisons)) :-
    preparer,
    once(cas(Id, N, L, Net, Ms)),
    compiler_mots(N, L, Net, Ms, compilation(N, L, _, Suff, _, Statut, Raisons, _)).

% avec la condition nécessaire (compiler/3, 5e argument) : « ne rien affirmer » vaut aussi pour elle
definition_complete(Id, def(Statut, Suff, Raisons), Nec) :-
    preparer,
    once(cas(Id, N, L, Net, Ms)),
    compiler_mots(N, L, Net, Ms, compilation(N, L, _, Suff, Nec, Statut, Raisons, _)).

texte(Id, Faits) :- preparer, once(cas(Id, _, L, Net, Ms)), once(interpretation:interpreter(Net, L, description, [phrase(Ms)], Faits)).

% --- interroger une requête (rôles désignés par le lemme de l'événement et le nom ou le type du participant) ---------------------------

atomes(aucune, []).
atomes(requete(_, F), As) :- formule_atomes(F, As).
formule_atomes(F, As) :-
    (   ( F = et(Fs) ; F = ou(Fs) ) -> maplist(formule_atomes, Fs, Ass), append(Ass, As)
    ;   As = [F]
    ).

canon(A, C) :- raisonnement:normaliser_nom(A, K), downcase_atom(K, C).
mots_de(A, Ws) :- canon(A, C), atomic_list_concat(Ws, ' ', C).

denote(As, X, Qui) :- member(nom(X, Ks), As), member(K, Ks), mots_de(K, Ws), memberchk(Qui, Ws), !.
denote(As, X, Qui) :- member(type(X, T), As), mots_de(T, Ws), memberchk(Qui, Ws), !.

role_q(Suff, Lemme, Role, Qui) :-
    atomes(Suff, As), member(evenement(V, Lemme), As), member(role(V, Role, X), As), denote(As, X, Qui), !.

denote_t(Fs, E, Qui) :- member(nom(_, E, Nom, _), Fs), mots_de(Nom, Ws), memberchk(Qui, Ws), !.
denote_t(Fs, E, Qui) :- member(entite(E, T, _), Fs), mots_de(T, Ws), memberchk(Qui, Ws), !.
role_t(Fs, Lemme, Role, Qui) :-
    member(evenement(V, Lemme, _), Fs), member(role(V, Role, E), Fs), denote_t(Fs, E, Qui), !.

raison_passif(passif_reduit_avec_attribut(_)).
raison_passif(passif_reduit_voix_indeterminee(_)).
raison_passif(passif_reduit_indetermine(_)).
raisons_passif(Rs, Ps) :- include([R]>>( raison_passif(P), subsumes_chk(P, R) ), Rs, Ps).
avec_attribut(Rs) :- member(passif_reduit_avec_attribut(_), Rs), !.
voix_indeterminee(Rs) :- member(passif_reduit_voix_indeterminee(_), Rs), !.
indetermine(Rs) :- member(passif_reduit_indetermine(_), Rs), !.
abstention(Rs) :- ( avec_attribut(Rs) -> true ; voix_indeterminee(Rs) ).

% aucun rôle du verbe Lemme pour Qui
sans_role(Suff, Lemme, Qui) :- \+ role_q(Suff, Lemme, _, Qui).

% le passif réduit est lu : Patient patient, Agent agent, jamais l'inverse ; la requête existe et aucune raison du passif réduit n'est émise
verifier_passif(Id, Lemme, Patient, Agent) :-
    definition(Id, def(Statut, S, Rs)),
    verifier(Id-requete_presente, ( S = requete(_, _), Statut \== invalide, Statut \== non_prise_en_charge ), def(Statut, S, Rs)),
    (   Patient == aucun -> true
    ;   verifier(Id-patient(Patient), role_q(S, Lemme, patient, Patient), S),
        verifier(Id-pas_agent(Patient), \+ role_q(S, Lemme, agent, Patient), S)
    ),
    (   Agent == aucun -> true
    ;   verifier(Id-agent(Agent), role_q(S, Lemme, agent, Agent), S),
        verifier(Id-pas_patient(Agent), \+ role_q(S, Lemme, patient, Agent), S)
    ),
    verifier(Id-sans_raison_passif, raisons_passif(Rs, []), Rs).

% § 3 ter, objet et nsubj AVEC « by » : sujet patient, « by » agent, objet sans rôle, raison avec_attribut, partielle
verifier_attribut(Id, Lemme, Sujet, Agent, Objet) :-
    definition_complete(Id, def(Statut, S, Rs), Nec),
    verifier(Id-raison_avec_attribut, avec_attribut(Rs), def(Statut, Rs)),
    verifier(Id-pas_voix_indeterminee, \+ voix_indeterminee(Rs), Rs),
    verifier(Id-partielle, Statut == partielle, def(Statut, Rs)),
    verifier(Id-sujet_patient, role_q(S, Lemme, patient, Sujet), S),
    verifier(Id-sujet_pas_agent, \+ role_q(S, Lemme, agent, Sujet), S),
    verifier(Id-by_agent, role_q(S, Lemme, agent, Agent), S),
    verifier(Id-by_pas_patient, \+ role_q(S, Lemme, patient, Agent), S),
    verifier(Id-objet_sans_role, sans_role(S, Lemme, Objet), S),
    verifier(Id-necessaire_objet_sans_role, sans_role(Nec, Lemme, Objet), Nec),
    verifier(Id-necessaire_sujet_pas_agent, \+ role_q(Nec, Lemme, agent, Sujet), Nec).

% § 3 ter, objet et nsubj SANS « by » : aucun rôle de V pour le sujet ni pour l'objet, raison voix_indeterminee, partielle
verifier_voix_indeterminee(Id, Lemme, Sujet, Objet) :-
    definition_complete(Id, def(Statut, S, Rs), Nec),
    verifier(Id-raison_voix_indeterminee, voix_indeterminee(Rs), def(Statut, Rs)),
    verifier(Id-pas_avec_attribut, \+ avec_attribut(Rs), Rs),
    verifier(Id-partielle, Statut == partielle, def(Statut, Rs)),
    verifier(Id-sujet_sans_role, sans_role(S, Lemme, Sujet), S),
    verifier(Id-objet_sans_role, sans_role(S, Lemme, Objet), S),
    verifier(Id-necessaire_sujet_sans_role, sans_role(Nec, Lemme, Sujet), Nec),
    verifier(Id-necessaire_objet_sans_role, sans_role(Nec, Lemme, Objet), Nec).

% inchangé : les rôles attendus sont ceux de la lecture actuelle, et aucune raison du passif réduit
verifier_inchange(Id, Presents, Absents) :-
    definition(Id, def(Statut, S, Rs)),
    forall(member(r(Le, R, Q), Presents), verifier(Id-present(Le, R, Q), role_q(S, Le, R, Q), def(Statut, S, Rs))),
    forall(member(r(Le, R, Q), Absents), verifier(Id-absent(Le, R, Q), \+ role_q(S, Le, R, Q), S)),
    verifier(Id-sans_raison_passif, raisons_passif(Rs, []), Rs).

% mêmes rôles que la lecture du même énoncé comme texte (la lecture « actuelle »)
verifier_memes_roles_que_texte(Id) :-
    definition(Id, def(_, S, Rs)), texte(Id, Fs),
    roles_requete(S, Rq), roles_texte(Fs, Rt),
    verifier(Id-memes_roles, Rq == Rt, Rq/Rt),
    verifier(Id-sans_raison_passif, raisons_passif(Rs, []), Rs).

% un échec dit ce qui manque et ce qui a été obtenu
verifier(Quoi, But, Obtenu) :-
    (   \+ But -> format(user_error, "~n  ECHEC ~q : obtenu ~q~n", [Quoi, Obtenu]), fail ; true ).

% ================================================================================================================================
% § 6 : les cas de la spécification
% ================================================================================================================================

:- begin_tests(passif_reduit_cas, [setup(preparer)]).

% § 6, § 3 : « Samuel suckled by Hannah » : Samuel patient, Hannah agent
test(samuel_patient_hannah_agent) :- verifier_passif(samuel, suckle, samuel, hannah).
% § 1 : le cas « by a bitch » (Cyrus allaité, la chienne allaite)
test(cyrus_patient_chienne_agent) :- verifier_passif(cyrus, suckle, cyrus, bitch).
test(tobit_patient_amis_agents) :- verifier_passif(tobit, mock, tobit, friend).
% condition 1, VerbForm=Part (et Voice=Pass déjà dit par l'analyseur) : la lecture passive
test(participe_deja_passif) :- verifier_passif(bartholomew, crown, bartholomew, christ).
% § 6, § 3 ter : « St. Nicholas consecrated bishop » : la voix est indécidable
test(nicholas_voix_indeterminee) :- verifier_voix_indeterminee(nicholas, consecrate, nicholas, bishop).
% § 3 ter : la phrase active de même forme n'est pas affirmée non plus (ni active, ni passive)
test(sower_voix_indeterminee) :- verifier_voix_indeterminee(sower, sow, sower, seed).
% § 6, § 3 ter : « David anointed king by the elders » : sujet patient, « by » agent, objet sans rôle, raison nommée
test(david_passif_avec_attribut) :- verifier_attribut(david, anoint, david, elder, king).
% § 6, condition 4 : la relative reste active
test(relative_who_sold_inchangee) :-
    verifier_inchange(theophilus, [r(sell, agent, monk), r(sell, patient, soul)], [r(sell, patient, monk), r(sell, agent, soul)]).
% § 6 : le présent actif est inchangé
test(jesse_brings_inchange) :-
    verifier_inchange(jesse, [r(bring, agent, jesse), r(bring, patient, son)], [r(bring, patient, jesse)]).
% § 6, § 2 : la même phrase comme description d'œuvre : lecture active
test(david_comme_description_inchange) :-
    texte(david, Fs),
    verifier(david-texte_agent, role_t(Fs, anoint, agent, david), Fs),
    verifier(david-texte_patient, role_t(Fs, anoint, patient, king), Fs),
    verifier(david-texte_pas_patient, \+ role_t(Fs, anoint, patient, david), Fs),
    verifier(david-texte_elders_sans_agent, \+ role_t(Fs, anoint, agent, elder), Fs).
% § 2, § 1 : un récit au passé y est actif, y compris par les chemins de la commande (options de l'ancrage) et pour un cartel
test(samuel_comme_texte_inchange) :-
    preparer, once(cas(samuel, _, en, Net, Ms)),
    forall(member(G-Os, [description-[], description-[ancrage(par_construction)], cartel-[ancrage(requis)], inconnu-[]]),
           ( once(interpretation:interpreter(Net, en, G, 0, [phrase(Ms)], Fs, Os)),
             verifier(G-agent_samuel, role_t(Fs, suckle, agent, samuel), Fs),
             verifier(G-pas_patient_samuel, \+ role_t(Fs, suckle, patient, samuel), Fs),
             verifier(G-hannah_pas_agent, \+ role_t(Fs, suckle, agent, hannah), Fs) )).
% § 6, § 2 : le libellé français au participe est inchangé (déjà passif)
test(francais_participe_inchange) :-
    verifier_inchange(samuel_fr, [r(allaiter, patient, samuel), r(allaiter, agent, anne)], [r(allaiter, agent, samuel)]).
% § 2 : le français n'est pas concerné, même quand les traits d'un verbe au passé simple remplissent les conditions 1 à 4
test(francais_passe_simple_inchange) :-
    verifier_inchange(samuel_passe_simple_fr, [r(allaiter, agent, samuel), r(allaiter, patient, roi)], [r(allaiter, patient, samuel)]).
% § 6, condition 2 : un verbe au passé avec auxiliaire est inchangé
test(avec_aux_has_inchange) :-
    verifier_inchange(has_suckled, [r(suckle, agent, hannah), r(suckle, patient, samuel)], [r(suckle, agent, samuel)]).
test(avec_aux_had_inchange) :-
    verifier_inchange(had_suckled, [r(suckle, agent, hannah), r(suckle, patient, samuel)], [r(suckle, agent, samuel)]).
test(avec_aux_passif_inchange) :-
    verifier_inchange(was_suckled, [r(suckle, patient, samuel), r(suckle, agent, hannah)], [r(suckle, agent, samuel)]).
% § 3 « ni postulat ni repli » : condition indéterminable (T1, T2) : lecture actuelle gardée et raison émise
test(indetermine_raison_et_lecture_gardee) :-
    definition(indetermine, def(Statut, S, Rs)),
    verifier(raison_indetermine, indetermine(Rs), def(Statut, Rs)),
    verifier(pas_d_attribut, \+ avec_attribut(Rs), Rs),
    verifier(partielle, Statut == partielle, def(Statut, Rs)),                    % T2
    verifier(sujet_reste_agent, role_q(S, suckle, agent, samuel), S),
    verifier(hannah_pas_agent, \+ role_q(S, suckle, agent, hannah), S).

:- end_tests(passif_reduit_cas).

% ================================================================================================================================
% § 3 bis : sans `nsubj`, objet présent, la lecture actuelle est gardée, sans raison
% ================================================================================================================================

:- begin_tests(passif_reduit_sans_nsubj, [setup(preparer)]).

test(crucified_christ) :-
    verifier_inchange(crucified_christ, [r(crucify, patient, christ)], [r(crucify, agent, christ)]),
    verifier_memes_roles_que_texte(crucified_christ).
test(branded_person) :-
    verifier_inchange(branded_person, [r(brand, patient, person)], [r(brand, agent, person)]),
    verifier_memes_roles_que_texte(branded_person).
% cas limite : la phrase de Nicholas sans son nsubj : plus d'abstention
test(consecrated_bishop_sans_sujet) :- verifier_memes_roles_que_texte(consecrated_sans_sujet).
% négatif de la restriction : avec le nsubj, l'abstention revient
test(le_nsubj_retablit_l_abstention) :-
    definition(nicholas, def(_, _, Rs)), verifier(abstention, abstention(Rs), Rs).
% sans nsubj ni objet, la règle s'applique : « by » agent
test(sans_sujet_sans_objet_by_agent) :- verifier_passif(crowned_by_angels, crown, aucun, angel).

:- end_tests(passif_reduit_sans_nsubj).

% ================================================================================================================================
% § 3 ter : le verbe coordonné hérite du sujet de son gouverneur
% ================================================================================================================================

:- begin_tests(passif_reduit_conj_herite, [setup(preparer)]).

% « Samuel mocked and crowned king » : abstention pour « crowned » ; « mocked » reste un passif réduit
test(objet_sans_by_abstention) :-
    verifier_voix_indeterminee(conj_herite, crown, samuel, king),
    definition(conj_herite, def(_, S, _)),
    verifier(tete-patient, role_q(S, mock, patient, samuel), S),
    verifier(tete-pas_agent, \+ role_q(S, mock, agent, samuel), S).
test(objet_avec_by) :- verifier_attribut(conj_herite_by, anoint, samuel, elder, king).
% T7 : sans objet, le sujet hérité est patient
test(sans_objet_sujet_herite_patient) :- verifier_passif(conj_herite_sans_objet, crown, samuel, angel).
% négatif : le gouverneur ne satisfait pas la règle (présent) : lecture actuelle gardée, sans raison
test(gouverneur_au_present_inchange) :- verifier_memes_roles_que_texte(conj_d_un_present).

:- end_tests(passif_reduit_conj_herite).

% ================================================================================================================================
% § 3 : les conditions une à une
% ================================================================================================================================

:- begin_tests(passif_reduit_conditions, [setup(preparer)]).

% condition 3, positifs : acl, conj, parataxis
test(acl) :- verifier_passif(acl, crown, saint, angel).
test(conj_d_un_passif_reduit) :-
    verifier_passif(conj, mock, christ, soldier),                                % T7 : le sujet hérité
    verifier_passif(conj, crown, christ, aucun).
test(parataxis) :- verifier_passif(parataxis, behead, john, herod).
% condition 3, négatifs
test(advcl_inchange) :- verifier_inchange(advcl, [r(crow, agent, cock)], [r(crow, patient, cock)]).
test(relcl_sans_pronom_sujet_inchangee) :- verifier_inchange(relcl_objet, [r(heal, agent, christ)], [r(heal, patient, christ)]).
test(conj_d_un_verbe_de_relative_inchange) :- verifier_inchange(conj_de_relative, [r(sell, patient, soul)], [r(sell, agent, soul)]).
% condition 4
test(pronom_relatif_sujet_en_acl_inchange) :-
    verifier_inchange(pronom_relatif_acl, [r(sell, agent, monk), r(sell, patient, soul)], [r(sell, patient, monk)]).
test(acl_dans_une_relative_inchange) :-                                          % T4
    verifier_inchange(acl_dans_relative, [], [r(crown, agent, angel)]).
% condition 3 fausse, l'exemple réel : « is consecrated bishop » (participe amod) : mêmes rôles que la lecture du texte, sans raison
test(participe_amod_inchange) :- verifier_memes_roles_que_texte(kilian).
% § 3 : « les autres compléments gardent leur lecture »
test(lieu_garde) :-
    verifier_passif(lieu, crucify, peter, aucun),
    definition(lieu, def(_, S, _)), verifier(lieu-lieu, role_q(S, crucify, lieu, cross), S).
test(instrument_garde) :-
    verifier_passif(instrument, stone, stephen, aucun),
    definition(instrument, def(_, S, _)), verifier(instrument-instrument, role_q(S, stone, instrument, stone), S).
% § 3 ter, cas limite : un actif au passé avec objet et sans « by » : l'actif n'est plus affirmé
test(objet_sans_by_voix_indeterminee) :- verifier_voix_indeterminee(objet_sans_by, slay, david, goliath).

:- end_tests(passif_reduit_conditions).

% --- le signal de lecture ne fuit pas (§ 2, § 4) ------------------------------------------------------------------------------------

:- begin_tests(passif_reduit_sans_fuite, [setup(preparer)]).

test(texte_apres_compilation) :-
    texte(samuel, Avant),
    definition(samuel, _), definition(david, _),
    texte(samuel, Apres),
    verifier(texte_identique, Avant == Apres, Avant/Apres),
    verifier(texte_actif, role_t(Apres, suckle, agent, samuel), Apres).
test(francais_apres_compilation_anglaise) :-
    definition(samuel, _),
    verifier_inchange(samuel_passe_simple_fr, [r(allaiter, agent, samuel)], [r(allaiter, patient, samuel)]).
test(definition_apres_texte, [true]) :-
    texte(samuel, _),
    verifier_passif(samuel, suckle, samuel, hannah).
% § 4 : une abstention de définition ne gagne pas les textes
test(textes_des_abstentions_actifs) :-
    definition(nicholas, _), definition(conj_herite, _), texte(nicholas, Fn), texte(sower, Fs),
    verifier(texte_nicholas, role_t(Fn, consecrate, agent, nicholas), Fn),
    verifier(texte_sower, ( role_t(Fs, sow, agent, sower), role_t(Fs, sow, patient, seed) ), Fs).
% § 3 bis : des raisons françaises dérivées sont admises, la requête et le statut français ne changent pas quand la jumelle anglaise change de
% lecture. compiler/3 lit le français avec et sans la jumelle : les raisons ne sont pas comparées.
test(francais_avec_jumelle_anglaise) :-
    preparer,
    once(cas(samuel_fr, N, fr, NetF, MsF)), once(cas(samuel, N, en, NetE, MsE)),
    compiler_mots(N, fr, NetF, MsF, compilation(_, _, _, S1, _, St1, _, _)),
    setup_call_cleanup(
        assertz(libelles_lus:partie(N, en, 1, propre, NetE, [], [phrase(MsE)]), Ref),
        compiler_mots(N, fr, NetF, MsF, compilation(_, _, _, S2, _, St2, Rs2, _)),
        erase(Ref)),
    verifier(requete_francaise_identique, S1 =@= S2, S1/S2),
    verifier(statut_francais_identique, St1 == St2, St1/St2),
    verifier(pas_de_raison_passif, raisons_passif(Rs2, []), Rs2).
test(compilation_repetee_identique) :-
    definition(samuel, D1), definition(samuel, D2), verifier(idempotence, D1 =@= D2, D1/D2).

:- end_tests(passif_reduit_sans_fuite).

% --- I1 : l'option libelle_iconclass de interpreter/7, et graphe/5 (§ 3 bis, « Signal de définition ») --------------------------------

lire_libelle(Id, Fs) :-
    preparer, once(cas(Id, _, L, Net, Ms)),
    once(interpretation:interpreter(Net, L, description, 0, [phrase(Ms)], Fs, [libelle_iconclass])).

:- begin_tests(passif_reduit_option, [setup(preparer)]).

test(option_passif) :-
    lire_libelle(samuel, Fs),
    verifier(option-patient, role_t(Fs, suckle, patient, samuel), Fs),
    verifier(option-agent, role_t(Fs, suckle, agent, hannah), Fs),
    verifier(option-pas_agent, \+ role_t(Fs, suckle, agent, samuel), Fs).
% négatif : sans l'option, la même phrase est lue à l'actif
test(sans_option_actif) :-
    preparer, once(cas(samuel, _, en, Net, Ms)),
    once(interpretation:interpreter(Net, en, description, 0, [phrase(Ms)], Fs, [])),
    verifier(sans_option-agent, role_t(Fs, suckle, agent, samuel), Fs),
    verifier(sans_option-pas_patient, \+ role_t(Fs, suckle, patient, samuel), Fs).
% cas limite, § 2 : l'option ne change rien au français ni au présent anglais
test(francais_et_present_identiques, [forall(member(Id, [samuel_fr, samuel_passe_simple_fr, jesse]))]) :-
    texte(Id, Sans), lire_libelle(Id, Avec),
    verifier(Id-identique, Sans == Avec, Sans/Avec).
test(option_voix_indeterminee) :-
    lire_libelle(nicholas, Fs),
    verifier(option-sujet_sans_role, \+ role_t(Fs, consecrate, _, nicholas), Fs),
    verifier(option-objet_sans_role, \+ role_t(Fs, consecrate, _, bishop), Fs).
test(graphe_5) :-
    preparer, once(cas(samuel, _, en, Net, Ms)),
    once(requetes_iconclass:graphe(scene, en, Net, [phrase(Ms)], Fs)),
    verifier(graphe-patient, role_t(Fs, suckle, patient, samuel), Fs),
    verifier(graphe-agent, role_t(Fs, suckle, agent, hannah), Fs),
    verifier(graphe-pas_agent, \+ role_t(Fs, suckle, agent, samuel), Fs).

:- end_tests(passif_reduit_option).

% --- le graphe de la définition gardé par definitions_index (§ 2) -------------------------------------------------------------------

lecture_index(Id, Fs) :-
    preparer, once(cas(Id, N, L, Net, Ms)),
    once(definitions:conditions(scene, N, L, Net, [phrase(Ms)], [], Cs)),
    memberchk(assertions(Fs), Cs).

:- begin_tests(passif_reduit_index_definitions, [setup(preparer)]).

test(samuel) :-
    lecture_index(samuel, Fs),
    verifier(index-patient, role_t(Fs, suckle, patient, samuel), Fs),
    verifier(index-agent, role_t(Fs, suckle, agent, hannah), Fs),
    verifier(index-pas_agent, \+ role_t(Fs, suckle, agent, samuel), Fs).
test(david_passif_avec_attribut) :-
    lecture_index(david, Fs),
    verifier(index-patient, role_t(Fs, anoint, patient, david), Fs),
    verifier(index-pas_agent, \+ role_t(Fs, anoint, agent, david), Fs),
    verifier(index-agent, role_t(Fs, anoint, agent, elder), Fs),
    verifier(index-objet_sans_role, \+ role_t(Fs, anoint, _, king), Fs).
test(nicholas_voix_indeterminee) :-
    lecture_index(nicholas, Fs),
    verifier(index-sujet_sans_role, \+ role_t(Fs, consecrate, _, nicholas), Fs),
    verifier(index-objet_sans_role, \+ role_t(Fs, consecrate, _, bishop), Fs).
test(jesse_inchange) :-
    lecture_index(jesse, Fs),
    verifier(index-agent, role_t(Fs, bring, agent, jesse), Fs).

:- end_tests(passif_reduit_index_definitions).

% ================================================================================================================================
% § 4 : « aucune requête ne devient plus permissive » (propriété générale)
%   La référence « avant » est la lecture du même énoncé comme texte, que § 2 et § 4 disent inchangée.
%   Pour chaque énoncé : tout événement et tout participant désigné de la référence reste dans la requête, avec le même rôle, ou avec
%   `patient` à la place d'`agent` (§ 3) ; sinon la requête est `partielle` avec une raison d'abstention (avec_attribut ou voix_indeterminee,
%   § 3 ter) et garde tous les événements. Le passage à `compilee` d'une lecture passive est admis (§ 3 bis) : le statut n'est contraint que
%   par les abstentions.
% ================================================================================================================================

qui_q(As, X, Q) :- member(nom(X, [K|_]), As), !, canon(K, Q).
qui_q(As, X, Q) :- member(type(X, T), As), !, canon(T, Q).
qui_t(Fs, E, Q) :- member(nom(_, E, Nom, _), Fs), !, canon(Nom, Q).
qui_t(Fs, E, Q) :- member(entite(E, T, _), Fs), !, canon(T, Q).

roles_requete(Suff, Rs) :-
    atomes(Suff, As),
    findall(L-R-Q, ( member(evenement(V, L), As), member(role(V, R, X), As), qui_q(As, X, Q) ), Rs0), sort(Rs0, Rs).
roles_texte(Fs, Rs) :-
    findall(L-R-Q, ( member(evenement(V, L, _), Fs), member(role(V, R, E), Fs), qui_t(Fs, E, Q) ), Rs0), sort(Rs0, Rs).

% pas_plus_permissive(+Statut, +Suff, +Raisons, +FaitsTexte)
pas_plus_permissive(Statut, Suff, Raisons, Fs) :-
    atomes(Suff, As),
    forall(member(evenement(_, L, _), Fs), memberchk(evenement(_, L), As)),
    (   abstention(Raisons)
    ->  Statut == partielle                                                     % l'abstention ne peut rien établir
    ;   roles_requete(Suff, Rq), roles_texte(Fs, Rt),
        forall(member(L-R-Q, Rt), ( memberchk(L-R-Q, Rq) -> true ; R == agent, memberchk(L-patient-Q, Rq) )),
        forall(member(nom(_, _, Nom, _), Fs), ( mots_de(Nom, [W|_]), once(denote(As, _, W)) ))
    ).

:- begin_tests(passif_reduit_non_permissive, [setup(preparer)]).

test(corpus_des_fixtures, [forall(cas(Id, _, _, _, _))]) :-
    definition(Id, def(Statut, S, Rs)), texte(Id, Fs),
    verifier(Id-pas_plus_permissive, pas_plus_permissive(Statut, S, Rs, Fs), def(Statut, S, Rs)).
% la propriété n'est pas vide : elle refuse un rôle perdu dans une requête compilee, et une abstention compilee
test(la_propriete_refuse_un_role_perdu, [fail]) :-
    texte(samuel, Fs),
    pas_plus_permissive(compilee, requete(x, et([nom(v(a), ['SAMUEL']), evenement(v(b), suckle)])), [], Fs).
test(la_propriete_refuse_une_abstention_compilee, [fail, forall(member(R, [passif_reduit_avec_attribut(x), passif_reduit_voix_indeterminee(x)]))]) :-
    pas_plus_permissive(compilee, aucune, [R], []).
% § 3 bis : une lecture passive devenue `compilee` est admise
test(la_propriete_admet_le_passage_a_compilee) :-
    texte(samuel, Fs),
    pas_plus_permissive(compilee,
                        requete(x, et([nom(v(a), ['SAMUEL']), nom(v(h), ['HANNAH']), evenement(v(b), suckle),
                                       role(v(b), patient, v(a)), role(v(b), agent, v(h))])),
                        [], Fs).

:- end_tests(passif_reduit_non_permissive).

% ================================================================================================================================
% Le générateur : des énoncés tirés au sort ; l'oracle est le § 3 écrit ici
% ================================================================================================================================

graine_fixee(20261222).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(passif_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T * 1000) mod 100000000, nb_setval(passif_graine_tiree, S)
    ).
graines :-
    graine_fixee(F), graine_variable(V),
    format(user_error, "test_passif_reduit_spec : graine fixee ~d ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [F, V, V]).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_PASSIF', A), atom_number(A, N), integer(N) -> true ; N = 300 ).

% e(Langue, Construction, Forme, Auxiliaire, Objet, By, Verbe, Sujet, Complement)
% Constructions : root, conj (conjoint d'un passé qui hérite du sujet), conj_present, parataxis, acl, relcl, advcl, sans_sujet (racine sans
% aucun nsubj ; S n'apparaît pas)
verbe_gen(suckle, suckled, suckles).
verbe_gen(behead, beheaded, beheads).
verbe_gen(anoint, anointed, anoints).
verbe_gen(crown, crowned, crowns).
verbe_gen(stone, stoned, stones).
noms_gen(['Samuel', 'Hannah', 'Lucy', 'Herod', 'David', 'John']).

tirer(E) :-
    (   random_between(1, 8, 1)
    ->  tirer_fr(E)
    ;   random_member(C, [root, root, conj, conj, conj_present, parataxis, acl, relcl, advcl, sans_sujet]),
        random_member(F, [past_fin, past_fin, past_part, pres_fin, past_sans_forme]),
        ( memberchk(C, [acl, relcl, sans_sujet]) -> A0 = aucun ; random_member(A0, [aucun, aucun, aucun, aucun, has, was]) ),
        (   A0 == was -> O = non
        ;   F == past_sans_forme, \+ a_un_nsubj(C) -> O = non             % hors générateur : le § 3 bis et « indéterminé » se croiseraient
        ;   random_member(O, [non, oui])
        ),
        random_member(B, [non, oui]),
        findall(V, verbe_gen(V, _, _), Vs), random_member(V, Vs),
        noms_gen(Ns), random_select(S, Ns, Ns1), random_member(Ag, Ns1),
        E = e(en, C, F, A0, O, B, V, S, Ag)
    ).
tirer_fr(e(fr, root, F, aucun, O, B, allaiter, S, Ag)) :-
    random_member(F, [passe_simple, participe_passif]),
    ( F == passe_simple -> O = oui, B = non ; O = non, B = oui ),
    noms_gen(Ns), random_select(S, Ns, Ns1), random_member(Ag, Ns1).

% l'oracle : § 3 (conditions 1 à 4), § 3 bis, § 3 ter, § 2 (le français)
position_admise(C) :- memberchk(C, [root, conj, parataxis, acl, sans_sujet]).   % conj_present, relcl, advcl : condition 3 ou 4 fausse
a_un_nsubj(C) :- memberchk(C, [root, conj, conj_present, parataxis, relcl, advcl]).   % propre, ou hérité (conj)
attendu(e(en, acl, F, _, non, non, _, _, _), epithete) :- memberchk(F, [past_fin, past_part]), !.   % sans « by » ni objet (T6)
attendu(e(en, C, F, aucun, O, B, _, _, _), A) :- position_admise(C), memberchk(F, [past_fin, past_part]), !,
    (   O == non -> A = passif
    ;   \+ a_un_nsubj(C) -> A = objet_sans_sujet
    ;   B == oui -> A = attribut
    ;   A = voix
    ).
attendu(e(en, C, past_sans_forme, aucun, _, _, _, _, _), indetermine) :- position_admise(C), !.
attendu(_, inchange).

traits_gen(past_fin, ['Mood'='Ind','Tense'='Past','VerbForm'='Fin']).
traits_gen(past_part, ['Tense'='Past','VerbForm'='Part']).
traits_gen(pres_fin, ['Mood'='Ind','Tense'='Pres','VerbForm'='Fin']).
traits_gen(past_sans_forme, ['Mood'='Ind','Tense'='Past']).

forme_gen(V, F, Forme) :- verbe_gen(V, Passe, Present), ( F == pres_fin -> Forme = Present ; Forme = Passe ).

% enonce(+E, -Mots au format m/6) : les têtes sont calculées d'après la position du verbe
enonce(e(fr, root, passe_simple, _, _, _, _, S, _), Ms) :- !,
    Ms = [m(S, S, 'PROPN', [], 2, nsubj),
          m(allaita, allaiter, 'VERB', ['Mood'='Ind','Tense'='Past','VerbForm'='Fin'], 0, root),
          m(le, le, 'DET', [], 4, det), m(roi, roi, 'NOUN', ['Number'='Sing'], 2, obj)].
enonce(e(fr, root, participe_passif, _, _, _, _, S, Ag), Ms) :- !,
    Ms = [m(S, S, 'PROPN', [], 0, root),
          m(allaité, allaiter, 'VERB', ['Tense'='Past','VerbForm'='Part','Voice'='Pass'], 1, acl),
          m(par, par, 'ADP', [], 4, case), m(Ag, Ag, 'PROPN', [], 2, 'obl:agent')].
enonce(e(en, C, F, A, O, B, V, S, Ag), Ms) :-
    forme_gen(V, F, Fo), traits_gen(F, Tr),
    avant(C, S, A, Avant, TeteV, RelV),
    length(Avant, NA), ( A == aucun -> IV is NA + 1 ; IV is NA + 2 ),
    ( A == aucun -> Aux = []
    ; A == has -> Aux = [m(has, have, 'AUX', ['Tense'='Pres','VerbForm'='Fin'], IV, aux)]
    ; Aux = [m(was, be, 'AUX', ['Tense'='Past','VerbForm'='Fin'], IV, 'aux:pass')]
    ),
    sujet_local(C, S, IV, A, Avant, Avant1),
    ( O == oui -> Obj = [m(king, king, 'NOUN', ['Number'='Sing'], IV, obj)] ; Obj = [] ),
    length(Obj, NO),
    ( B == oui -> IB is IV + NO + 2, Q = [m(by, by, 'ADP', [], IB, case), m(Ag, Ag, 'PROPN', [], IV, obl)] ; Q = [] ),
    append([Avant1, Aux, [m(Fo, V, 'VERB', Tr, TeteV, RelV)], Obj, Q], Ms).

% ce qui précède le verbe V, la tête et la relation de V ; le mot s(...) est le sujet de V, complété par sujet_local/6
avant(root, S, _, [s(S)], 0, root).
avant(sans_sujet, _, _, [], 0, root).
avant(acl, S, _, [m(S, S, 'PROPN', [], 0, root)], 1, acl).
avant(parataxis, S, _, [m('Noah', 'Noah', 'PROPN', [], 2, nsubj), m(weeps, weep, 'VERB', P, 0, root), s(S)], 2, parataxis) :- trait_pres(P).
avant(advcl, S, _, [m('Noah', 'Noah', 'PROPN', [], 2, nsubj), m(weeps, weep, 'VERB', P, 0, root), m(when, when, 'SCONJ', [], V, mark), s(S)],
      2, advcl) :- trait_pres(P), V = verbe.
avant(relcl, S, _, [m(the, the, 'DET', [], 2, det), m(S, S, 'PROPN', [], 0, root), m(who, who, 'PRON', ['PronType'='Rel'], V, nsubj)],
      2, 'acl:relcl') :- V = verbe.
avant(conj, S, _, [m(S, S, 'PROPN', [], 2, nsubj), m(mocked, mock, 'VERB', T, 0, root), m(and, and, 'CCONJ', [], V, cc)], 2, conj) :-
    trait_fin(T), V = verbe.
avant(conj_present, S, _, [m(S, S, 'PROPN', [], 2, nsubj), m(mocks, mock, 'VERB', T, 0, root), m(and, and, 'CCONJ', [], V, cc)], 2, conj) :-
    trait_pres(T), V = verbe.

sujet_local(_, _, IV, A, Avant, Avant1) :-
    ( A == was -> R = 'nsubj:pass' ; R = nsubj ),
    maplist(completer(IV, R), Avant, Avant1).
completer(IV, R, s(S), m(S, S, 'PROPN', [], IV, R)) :- !.
completer(IV, _, m(F, Le, C, Tr, H, Rel), m(F, Le, C, Tr, H1, Rel)) :- ( H == verbe -> H1 = IV ; H1 = H ).

% --- la vérification d'un énoncé tiré ----------------------------------------------------------------------------------------------

lire_enonce(E, def(Statut, S, Rs), Fs) :-
    E = e(L, _, _, _, _, _, _, _, _),
    enonce(E, Specs), positions(Specs, Net, Ms),
    compiler_mots('99Z0', L, Net, Ms, compilation(_, _, _, S, _, Statut, Rs, _)),
    once(interpretation:interpreter(Net, L, description, [phrase(Ms)], Fs)).

% roles_de_v(+V, +Roles, -RolesDeV) : les rôles du seul verbe tiré. Le verbe de tête d'une coordination (« mocked », au passé sans auxiliaire) est
% lui-même un passif réduit et se vérifie à part (tete_de_coordination/3).
roles_de_v(V, Rs, Rv) :- findall(V-R-Q, member(V-R-Q, Rs), Rv).
roles_hors_v(V, Rs, Rh) :- findall(L-R-Q, ( member(L-R-Q, Rs), L \== V ), Rh).
tete_de_coordination(e(_, conj, _, _, _, _, _, S, _), def(_, Q, _), _) :- !,
    canon(S, Sc), role_q(Q, mock, patient, Sc), \+ role_q(Q, mock, agent, Sc).
tete_de_coordination(e(_, _, _, _, _, _, V, _, _), def(_, Q, _), Fs) :-
    roles_requete(Q, Rq), roles_texte(Fs, Rt), roles_hors_v(V, Rq, Aq), roles_hors_v(V, Rt, At), Aq == At.

conforme(A, E, D, Fs) :- tete_de_coordination(E, D, Fs), conforme_v(A, E, D, Fs).

conforme_v(voix, e(_, _, _, _, _, _, V, S, _), def(Statut, Q, Rs), _) :-
    Statut == partielle, voix_indeterminee(Rs), \+ avec_attribut(Rs),
    canon(S, Sc), sans_role(Q, V, Sc), sans_role(Q, V, king).
conforme_v(attribut, e(_, _, _, _, _, _, V, S, Ag), def(Statut, Q, Rs), _) :-
    Statut == partielle, avec_attribut(Rs), \+ voix_indeterminee(Rs),
    canon(S, Sc), canon(Ag, Agc),
    role_q(Q, V, patient, Sc), \+ role_q(Q, V, agent, Sc),
    role_q(Q, V, agent, Agc), \+ role_q(Q, V, patient, Agc),
    sans_role(Q, V, king).
conforme_v(passif, e(_, C, _, _, _, B, V, S, Ag), def(_, Q, Rs), _) :-
    raisons_passif(Rs, []),
    canon(S, Sc), canon(Ag, Agc),
    ( C == sans_sujet -> true ; role_q(Q, V, patient, Sc), \+ role_q(Q, V, agent, Sc) ),
    ( B == oui -> role_q(Q, V, agent, Agc), \+ role_q(Q, V, patient, Agc) ; true ).
conforme_v(objet_sans_sujet, e(_, _, _, _, _, B, V, _, Ag), def(_, Q, Rs), Fs) :-     % § 3 bis, T8
    raisons_passif(Rs, []),
    canon(Ag, Agc),
    roles_requete(Q, Rq), roles_texte(Fs, Rt), roles_de_v(V, Rq, Vq), roles_de_v(V, Rt, Vt),
    subtract(Vt, Vq, []), subtract(Vq, Vt, Ajouts),
    ( Ajouts == [] -> true ; B == oui, Ajouts == [V-agent-Agc] ).
% un épithète sans « by » ni objet : la lecture actuelle, ou le nom complété lu patient (T6) ; jamais agent nouveau, aucune raison
conforme_v(epithete, e(_, _, _, _, _, _, V, S, _), def(_, Q, Rs), Fs) :-
    raisons_passif(Rs, []),
    canon(S, Sc),
    roles_requete(Q, Rq), roles_texte(Fs, Rt), roles_de_v(V, Rq, Vq), roles_de_v(V, Rt, Vt),
    subtract(Vq, Vt, Ajouts), subset(Ajouts, [V-patient-Sc]).
conforme_v(indetermine, e(_, _, _, _, _, _, V, _, _), def(Statut, Q, Rs), Fs) :-
    Statut == partielle, indetermine(Rs), \+ abstention(Rs),
    roles_requete(Q, Rq), roles_texte(Fs, Rt), roles_de_v(V, Rq, Vq), roles_de_v(V, Rt, Vt), Vq == Vt.
conforme_v(inchange, e(_, _, _, _, _, _, V, _, _), def(_, Q, Rs), Fs) :-
    raisons_passif(Rs, []),
    roles_requete(Q, Rq), roles_texte(Fs, Rt), roles_de_v(V, Rq, Vq), roles_de_v(V, Rt, Vt), Vq == Vt.

campagne(Graine) :-
    preparer,
    set_random(seed(Graine)), nombre_de_cas(N),
    length(Es, N), maplist(tirer, Es),
    findall(E-A-D-Fs-Motif,
            ( member(E, Es), attendu(E, A), lire_enonce(E, D, Fs), D = def(Statut, S, Rs),
              (   \+ conforme(A, E, D, Fs) -> Motif = oracle
              ;   \+ pas_plus_permissive(Statut, S, Rs, Fs) -> Motif = plus_permissive
              )
            ), Echecs),
    findall(A, ( member(E, Es), attendu(E, A) ), As0), msort(As0, As), clumped(As, Effectifs),
    format(user_error, "test_passif_reduit_spec : graine ~d, ~d cas, attendus ~w~n", [Graine, N, Effectifs]),
    forall(member(Classe, [voix, attribut, passif, objet_sans_sujet, epithete, indetermine, inchange]), memberchk(Classe-_, Effectifs)),
    (   Echecs == [] -> true
    ;   length(Echecs, NE), findall(K-M, ( member(_-K-_-_-M, Echecs) ), Ks0), msort(Ks0, Ks1), clumped(Ks1, Ks),
        format(user_error, "  ~d echecs, par (attendu, motif) : ~w~n", [NE, Ks]),
        plus_court(Echecs, E1-A1-D1-_-M1), enonce(E1, Sp), positions(Sp, Net1, _),
        format(user_error, "  exemple minimal : ~q~n  « ~w » ; attendu ~w, motif ~w, obtenu ~q~n", [E1, Net1, A1, M1, D1]),
        fail
    ).
plus_court(Echecs, X) :-
    findall(Lg-Y, ( member(Y, Echecs), Y = E-_-_-_-_, enonce(E, Sp), length(Sp, Lg) ), P0), keysort(P0, [_-X|_]).

:- begin_tests(passif_reduit_generateur, [setup(preparer)]).

test(graine_fixee) :- graine_fixee(G), campagne(G).
test(graine_variable) :- graine_variable(G), campagne(G).

:- end_tests(passif_reduit_generateur).
