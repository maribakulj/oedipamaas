/*  TESTS DE SPÉCIFICATION de PR-1 : le passif réduit des libellés Iconclass anglais.

    SPÉCIFICATION : /home/user/donnees/etudes/compil_non_lie_2212/SPEC_PASSIF_REDUIT.md, version 0.4 (23/12), SHA-256
    c3f4fafc395933848f5bb724290dde3f2e4fe8943543959308185b8e8dcfc965 ; citée ci-dessous par « § n », « condition k » (§ 3) et « R1 » à « R4 »,
    « obliques », « prudence » (§ 3 quater). Les § 3 bis, § 3 ter et § 3 quater (adjudications de l'orchestrateur) l'emportent sur le § 3. Les attendus viennent de ce texte et de rien d'autre : ni du code testé,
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

    CHANGEMENTS v0.3 -> v0.4 dans les tests antérieurs, tous dictés par la spécification (aucun attendu n'est ajusté au code) :
      - R1 : la lecture passive demande un lemme attesté avec `obj` dans les libellés anglais. La base de remplacement contient donc une
        proposition d'attestation par lemme supposé attesté (lemmes_attestes/1) ;
      - obliques : « with » ne donne plus d'instrument à un verbe sans agent affirmé : « Stephen stoned with stones » (ancien test
        instrument_garde) et « Christ crowned with thorns and mocked by soldiers » (conj) attendent `oblique_non_lu` au lieu de l'instrument ;
      - les raisons de v0.4 (by_non_agentif, passif_reduit_patient_ambigu, oblique_non_lu) s'ajoutent à la liste « aucune raison » ;
      - la propriété du § 4 admet un rôle retiré s'il est justifié par la raison v0.4 qui le couvre, et la ligne `partielle`.

    SUPPOSITIONS SUR LA BASE (R1). La base de remplacement pose : ATTESTÉS avec `obj` : suckle, consecrate, anoint, crown, mock, behead, stone,
    crucify, slay, sow, brand, see, heal, sell, bring, love, change, abduct, deliver, lead, baptize, enthrone, mention, set, carry, « carry off »,
    « pull down ». NON ATTESTÉS : « set out » (« set » seul l'est), pull (« pull down » seul l'est), come, arrive (présent sans `obj`, et un `obj`
    d'un AUTRE verbe de la même proposition), appear (un `obj` dans un libellé FRANÇAIS seulement). Ces tests supposent que la liste des lemmes
    attestés se calcule sur libelles_lus:partie/7 chargé. La BASE RÉELLE contredit certaines de ces suppositions (set out, come, enthrone,
    beloved, mean) : voir test_passif_reduit_v04_base.pl.

    LECTURES DE LA v0.4 QUE LE TEXTE NE FIXE PAS, choisies ici :
      V1. R3 : « aucun patient n'est affirmé » : la lecture active n'est pas rétablie, donc aucun des deux noms n'est agent non plus.
      V2. R3 s'applique mécaniquement à toute tête patient qui a un `nmod` en « of », y compris un nom propre (« Mary of Egypt »).
      V3. R4 passe avant R2 : « by saint Ambrose », avec « saint » nom commun sans déterminant, donne l'agent Ambrose.
      V4. R4 ne tient pas compte de la casse (« St », « S. »), et le titre ne reste pas parmi les désignations de l'agent ou du patient.
      V5. Les raisons sont reconnues par leur foncteur et leur arité (by_non_agentif/1, passif_reduit_patient_ambigu/1, oblique_non_lu/2),
          quels que soient les arguments.
      V6. Sur un verbe non attesté (R1), aucune raison passif_reduit_* ni oblique_non_lu ; by_non_agentif n'est ni exigé ni interdit.
    Non testé faute de précision : « by bishop Erhard » (R2, pris à la lettre, retire l'agent : tête nom commun sans déterminant).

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
                sow, brand, love, change, abduct, deliver, lead, baptize, enthrone, mention, set, carry, pull, come, arrive, appear, strike,
                show, present, invade]).
lexique_noms([king, bishop, elder, tribe, soul, devil, monk, son, bitch, infant, soldier, cock, man, angel, saint, cross, stone, thorn,
              friend, child, sheep, lightning, shepherd, sower, seed, person, night, force, land, rod, serpent, miracle, 'ex-voto', woman,
              issue, blood, shape, form, guise, horse, temple, middle, sceptre, globe, officer, army, rescue, servant, gate, heaven, bull,
              gesture, sword, crown, shame]).

% R1 : une proposition d'attestation par lemme supposé attesté (au présent, avec `obj`), sous des notations que les tests ne compilent pas
lemmes_attestes([suckle, consecrate, anoint, crown, mock, behead, stone, crucify, slay, sow, brand, see, heal, sell, bring, love, change,
                 abduct, deliver, lead, baptize, enthrone, mention, set, carry, 'carry off', 'pull down']).

attester(I, Lg, Specs) :-
    format(atom(N), '00ATT~d', [I]), positions(Specs, Net, Ms),
    assertz(libelles_lus:partie(N, Lg, 1, propre, Net, [], [phrase(Ms)])).

attestations :-
    lemmes_attestes(Ls),
    forall(nth1(I, Ls, U), attestation(I, U)),
    T = ['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],
    % appear : un `obj` en français seulement (« libellés Iconclass anglais »)
    attester(901, fr, [m('Pierre','Pierre','PROPN',[],2,nsubj), m(appear,appear,'VERB',T,0,root), m(roi,roi,'NOUN',[],2,obj)]),
    % arrive : présent dans un libellé anglais, sans `obj` ; l'`obj` de la proposition est celui d'un autre verbe
    attester(902, en, [m('Peter','Peter','PROPN',[],2,nsubj), m(arrives,arrive,'VERB',T,0,root), m(to,to,'PART',[],4,mark),
                       m(see,see,'VERB',['VerbForm'='Inf'],2,xcomp), m('Paul','Paul','PROPN',[],4,obj)]).
attestation(I, U) :-
    T = ['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],
    (   atomic_list_concat([V, P], ' ', U)
    ->  attester(I, en, [m('Peter','Peter','PROPN',[],2,nsubj), m(V,V,'VERB',T,0,root), m(P,P,'ADP',[],2,'compound:prt'),
                         m('Paul','Paul','PROPN',[],2,obj)])
    ;   attester(I, en, [m('Peter','Peter','PROPN',[],2,nsubj), m(U,U,'VERB',T,0,root), m('Paul','Paul','PROPN',[],2,obj)])
    ).

:- dynamic pret/0.
preparer :- pret, !.
preparer :-
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    lexique_verbes(Vs), lexique_noms(Ns),
    forall(nth1(I, Vs, V), ( S is 200000000 + I, assertz(wordnet:s(S, 1, V, v, 1, 1)) )),
    forall(nth1(I, Ns, N), ( S is 100000000 + I, assertz(wordnet:s(S, 1, N, n, 1, 1)) )),
    morphologie:indexer,
    attestations,
    graines,
    assertz(pret).

% ================================================================================================================================
% Les fixtures : cas(Id, Notation, Langue, Libelle, Mots)
% ================================================================================================================================

:- discontiguous cas/5.
:- discontiguous a/4.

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
raison_passif(by_non_agentif(_)).
raison_passif(passif_reduit_patient_ambigu(_)).
raison_passif(oblique_non_lu(_, _)).
raisons_passif(Rs, Ps) :- include([R]>>( raison_passif(P), subsumes_chk(P, R) ), Rs, Ps).
avec_attribut(Rs) :- member(passif_reduit_avec_attribut(_), Rs), !.
voix_indeterminee(Rs) :- member(passif_reduit_voix_indeterminee(_), Rs), !.
indetermine(Rs) :- member(passif_reduit_indetermine(_), Rs), !.
abstention(Rs) :- ( avec_attribut(Rs) -> true ; voix_indeterminee(Rs) ).

% aucun rôle du verbe Lemme pour Qui
sans_role(Suff, Lemme, Qui) :- \+ role_q(Suff, Lemme, _, Qui).

% le passif réduit est lu : Patient patient, Agent agent, jamais l'inverse ; la requête existe et aucune raison du passif réduit n'est émise
verifier_passif(Id, Lemme, Patient, Agent) :- verifier_passif(Id, Lemme, Patient, Agent, []).

% Admises : les raisons v0.4 attendues (des motifs) ; aucune autre raison de PR-1
verifier_passif(Id, Lemme, Patient, Agent, Admises) :-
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
    verifier(Id-sans_autre_raison_passif,
             ( raisons_passif(Rs, Ps), forall(member(P, Ps), member_motif(P, Admises)) ), Rs),
    forall(member(M, Admises), verifier(Id-raison_attendue(M), ( member_motif_dans(M, Rs), Statut == partielle ), def(Statut, Rs))).
member_motif(P, Ms) :- member(M, Ms), subsumes_chk(M, P), !.
member_motif_dans(M, Rs) :- member(R, Rs), subsumes_chk(M, R), !.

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
    verifier_passif(conj, mock, christ, soldier, [oblique_non_lu(_, _)]),         % T7 : le sujet hérité
    verifier_passif(conj, crown, christ, aucun, [oblique_non_lu(_, _)]),          % v0.4 : « crowned » n'a pas d'agent
    definition(conj, def(_, S, _)), verifier(conj-pas_d_instrument, \+ role_q(S, crown, instrument, thorn), S).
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
% v0.4 (obliques) : « with » ne donne pas d'instrument à un verbe sans agent affirmé (avec un agent : passif_reduit_v04_obliques)
test(instrument_sans_agent_non_lu) :-
    verifier_passif(instrument, stone, stephen, aucun, [oblique_non_lu(_, _)]),
    definition(instrument, def(_, S, _)), verifier(instrument-pas_d_instrument, \+ role_q(S, stone, instrument, stone), S).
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
%   par les abstentions et les retraits.
%   v0.4 (§ 3 quater, « prudence ») : un rôle peut aussi manquer si la raison qui le couvre est présente et la ligne `partielle` :
%   oblique_non_lu pour un rôle autre qu'agent et patient, passif_reduit_patient_ambigu pour agent ou patient. Un titre (st, saint…) que R4
%   remplace par le nom propre n'est pas un nom perdu.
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
        forall(member(L-R-Q, Rt),
               (   memberchk(L-R-Q, Rq) -> true
               ;   R == agent, memberchk(L-patient-Q, Rq) -> true
               ;   titre(Q), ( memberchk(L-R-_, Rq) ; R == agent, memberchk(L-patient-_, Rq) ) -> true       % R4 : la tête remplacée
               ;   Statut == partielle, retrait_justifie(R, Raisons)
               )),
        forall(member(nom(_, _, Nom, _), Fs),
               ( mots_de(Nom, Ws), ( member(W, Ws), \+ titre(W) -> once(denote(As, _, W)) ; true ) ))
    ).
retrait_justifie(R, Rs) :- \+ memberchk(R, [agent, patient]), memberchk(oblique_non_lu(_, _), Rs), !.
retrait_justifie(R, Rs) :- memberchk(R, [agent, patient]), memberchk(passif_reduit_patient_ambigu(_), Rs).

% les titres de R4 (V4 : la casse ne compte pas)
titre(W) :- atom_concat(B, '.', W), !, titre(B).
titre(W) :- downcase_atom(W, D), memberchk(D, [st, saint, s]).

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

% ================================================================================================================================
% ================================================================================================================================
% § 3 quater (v0.4) : R1 à R4, rôles obliques, invariant de prudence
% ================================================================================================================================
% ================================================================================================================================

% --- un constructeur d'énoncés au participe : sujet, verbe (et particule), objet, groupes ----------------------------------------------
% g(Forme, Lemme, Cat, Traits, Tete, Relation) : Tete = v (le verbe), ou le rang (1…) d'un mot du même groupe

participe(Forme, Lemme, Prt, Sujet, Objet, Groupes, Specs) :-
    sujet_g(Sujet, GS), length(GS, NS), IV is NS + 1,
    placer(GS, 0, IV, MS),
    trait_fin(T), V = [m(Forme, Lemme, 'VERB', T, 0, root)],
    (   Prt == sans -> MP = [] ; MP = [m(Prt, Prt, 'ADP', [], IV, 'compound:prt')] ),
    length(MP, NP),
    (   Objet == sans -> MO = [] ; MO = [m(Objet, Objet, 'NOUN', ['Number'='Sing'], IV, obj)] ),
    length(MO, NO),
    Debut is IV + NP + NO,
    groupes(Groupes, Debut, IV, MG),
    append([MS, V, MP, MO, MG], Specs).
groupes([], _, _, []).
groupes([G|Gs], Base, IV, Ms) :-
    groupe_g(G, Ws), placer(Ws, Base, IV, M1), length(Ws, N), B1 is Base + N, groupes(Gs, B1, IV, M2), append(M1, M2, Ms).
placer(Ws, Base, IV, Ms) :- maplist(place(Base, IV), Ws, Ms).
place(Base, IV, g(F, L, C, Tr, H, R), m(F, L, C, Tr, H1, R)) :- ( H == v -> H1 = IV ; H1 is Base + H ).

sing(['Number'='Sing']).
plur(['Number'='Plur']).

sujet_g(nom(N), [g(N, N, 'PROPN', Ss, v, nsubj)]) :- sing(Ss).
sujet_g(commun(N), [g(the, the, 'DET', [], 2, det), g(N, N, 'NOUN', Ss, v, nsubj)]) :- sing(Ss).
sujet_g(de(A, B), [g(A, A, 'NOUN', Ss, v, nsubj), g(of, of, 'ADP', [], 4, case), g(the, the, 'DET', [], 4, det),
                   g(B, B, 'NOUN', Ss, 1, nmod)]) :- sing(Ss).
sujet_g(titre(T, Rel, N), [g(T, T, Cat, Ss, v, nsubj), g(N, N, 'PROPN', Ss, 1, Rel)]) :- sing(Ss), categorie_titre(T, Cat).
% « saint » en minuscules est un nom commun pour l'analyseur ; les abréviations sont des noms propres (analyses réelles : « St »)
categorie_titre(saint, 'NOUN') :- !.
categorie_titre(_, 'PROPN').

groupe_g(sans, []).
groupe_g(by(propre(N)), [g(by, by, 'ADP', [], 2, case), g(N, N, 'PROPN', Ss, v, obl)]) :- sing(Ss).
groupe_g(by(det(Det, N)), [g(by, by, 'ADP', [], 3, case), g(Det, Det, 'DET', [], 3, det), g(N, N, 'NOUN', Ss, v, obl)]) :- sing(Ss).
groupe_g(by(nu(N)), [g(by, by, 'ADP', [], 2, case), g(N, N, 'NOUN', Ss, v, obl)]) :- sing(Ss).
groupe_g(by(pluriel(F, L)), [g(by, by, 'ADP', [], 2, case), g(F, L, 'NOUN', Ps, v, obl)]) :- plur(Ps).
groupe_g(by(poss(N)), [g(by, by, 'ADP', [], 3, case), g(his, his, 'PRON', ['Poss'='Yes','PronType'='Prs'], 3, 'nmod:poss'),
                       g(N, N, 'NOUN', Ss, v, obl)]) :- sing(Ss).
groupe_g(by(genitif(P, N)), [g(by, by, 'ADP', [], 4, case), g(P, P, 'PROPN', Ss, 4, 'nmod:poss'), g('\'s', '\'s', 'PART', [], 2, case),
                             g(N, N, 'NOUN', Ss, v, obl)]) :- sing(Ss).
groupe_g(by(num(Num, N)), [g(by, by, 'ADP', [], 3, case), g(Num, Num, 'NUM', ['NumType'='Card'], 3, nummod), g(N, N, 'NOUN', Ss, v, obl)]) :-
    sing(Ss).
groupe_g(by(titre(T, Rel, N)), [g(by, by, 'ADP', [], 2, case), g(T, T, Cat, Ss, v, obl), g(N, N, 'PROPN', Ss, 2, Rel)]) :-
    sing(Ss), categorie_titre(T, Cat).
groupe_g(with(F, L), [g(with, with, 'ADP', [], 2, case), g(F, L, 'NOUN', Ps, v, obl)]) :- plur(Ps).
groupe_g(forme(Mot), [g(in, in, 'ADP', [], 3, case), g(the, the, 'DET', [], 3, det), g(Mot, Mot, 'NOUN', Ss, v, obl),
                      g(of, of, 'ADP', [], 6, case), g(a, a, 'DET', [], 6, det), g(horse, horse, 'NOUN', Ss, 3, nmod)]) :- sing(Ss).
groupe_g(temple, [g(in, in, 'ADP', [], 3, case), g(the, the, 'DET', [], 3, det), g(temple, temple, 'NOUN', Ss, v, obl)]) :- sing(Ss).
groupe_g(milieu, [g(in, in, 'ADP', [], 3, case), g(the, the, 'DET', [], 3, det), g(middle, middle, 'NOUN', Ss, v, obl),
                  g(of, of, 'ADP', [], 6, case), g(the, the, 'DET', [], 6, det), g(temple, temple, 'NOUN', Ss, 3, nmod)]) :- sing(Ss).

% --- les analyses réelles des exemples (libelles_lus.pl), tronquées à la proposition citée ------------------------------------------

% 71E5293, entière
cas(joshua, '71E5293', en, 'by night Joshua and his army come to the rescue of Gibeon',
    [mot(1,by,by,'ADP',[],2,case,0,2), mot(2,night,night,'NOUN',['Number'='Sing'],7,obl,3,8),
     mot(3,'Joshua','Joshua','PROPN',['Number'='Sing'],7,nsubj,9,15), mot(4,and,and,'CCONJ',[],6,cc,16,19),
     mot(5,his,his,'PRON',['Case'='Gen','Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'],6,'nmod:poss',20,23),
     mot(6,army,army,'NOUN',['Number'='Sing'],3,conj,24,28),
     mot(7,come,come,'VERB',['Mood'='Ind','Number'='Plur','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,29,33),
     mot(8,to,to,'ADP',[],10,case,34,36), mot(9,the,the,'DET',['Definite'='Def','PronType'='Art'],10,det,37,40),
     mot(10,rescue,rescue,'NOUN',['Number'='Sing'],7,obl,41,47), mot(11,of,of,'ADP',[],12,case,48,50),
     mot(12,'Gibeon','Gibeon','PROPN',['Number'='Sing'],10,nmod,51,57)]).
% 71L1521, entière
cas(jehoram_officiers, '71L1521', en, 'Jehoram and his officers set out and invade Edom',
    [mot(1,'Jehoram','Jehoram','PROPN',['Number'='Sing'],5,nsubj,0,7), mot(2,and,and,'CCONJ',[],4,cc,8,11),
     mot(3,his,his,'PRON',['Case'='Gen','Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'],4,'nmod:poss',12,15),
     mot(4,officers,officer,'NOUN',['Number'='Plur'],1,conj,16,24),
     mot(5,set,set,'VERB',['Mood'='Ind','Number'='Plur','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,25,28),
     mot(6,out,out,'ADP',[],5,'compound:prt',29,32), mot(7,and,and,'CCONJ',[],8,cc,33,36),
     mot(8,invade,invade,'VERB',['Mood'='Ind','Number'='Plur','Person'='3','Tense'='Pres','VerbForm'='Fin'],5,conj,37,43),
     mot(9,'Edom','Edom','PROPN',['Number'='Sing'],8,obj,44,48)]).
% 11H(AUGUSTINE)32, la première proposition
cas(augustine, '11H(AUGUSTINE)32', en, 'St. Augustine baptized by St. Ambrose of Milan',
    [mot(1,'St','St','PROPN',['Number'='Sing'],4,vocative,0,2), mot(2,'.','.','PUNCT',[],1,punct,2,3),
     mot(3,'Augustine','Augustine','PROPN',['Number'='Sing'],4,nsubj,4,13),
     mot(4,baptized,baptize,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],0,root,14,22),
     mot(5,by,by,'ADP',[],6,case,23,25), mot(6,'St','St','PROPN',['Number'='Sing'],4,obl,26,28), mot(7,'.','.','PUNCT',[],8,punct,28,29),
     mot(8,'Ambrose','Ambrose','PROPN',['Number'='Sing'],6,flat,30,37), mot(9,of,of,'ADP',[],10,case,38,40),
     mot(10,'Milan','Milan','PROPN',['Number'='Sing'],8,nmod,41,46)]).

% --- les analyses écrites à la main --------------------------------------------------------------------------------------------------

% 71E114231 et 11D316 : les analyses réelles (tronquées), le lemme « healed » de l'analyseur étant écrit « heal »
a(miracle, '99A1', en,
  [m(miracle,miracle,'NOUN',['Number'='Sing'],5,nsubj), m(of,of,'ADP',[],4,case), m(the,the,'DET',[],4,det),
   m(rod,rod,'NOUN',['Number'='Sing'],1,nmod), m(changed,change,'VERB',T,0,root), m(into,into,'ADP',[],8,case), m(a,a,'DET',[],8,det),
   m(serpent,serpent,'NOUN',['Number'='Sing'],5,obl)]) :- trait_fin(T).
a(ex_voto, '99A2', en,
  [m('ex-voto','ex-voto','NOUN',['Number'='Sing'],5,nsubj), m(of,of,'ADP',[],4,case), m(the,the,'DET',[],4,det),
   m(woman,woman,'NOUN',['Number'='Sing'],1,nmod), m(healed,heal,'VERB',T,0,root), m(from,from,'ADP',[],8,case), m(the,the,'DET',[],8,det),
   m(issue,issue,'NOUN',['Number'='Sing'],5,obl), m(of,of,'ADP',[],10,case), m(blood,blood,'NOUN',['Number'='Sing'],8,nmod)]) :- trait_fin(T).
% le participe épithète de « ex-voto » (l'autre attache possible)
a(ex_voto_acl, '99A3', en,
  [m('ex-voto','ex-voto','NOUN',['Number'='Sing'],0,root), m(of,of,'ADP',[],4,case), m(the,the,'DET',[],4,det),
   m(woman,woman,'NOUN',['Number'='Sing'],1,nmod), m(healed,heal,'VERB',['Tense'='Past','VerbForm'='Part'],1,acl)]).
% négatif : le participe est attaché à « woman », qui n'a pas de `nmod` en « of »
a(femme_guerie_acl, '99A4', en,
  [m('ex-voto','ex-voto','NOUN',['Number'='Sing'],0,root), m(of,of,'ADP',[],4,case), m(the,the,'DET',[],4,det),
   m(woman,woman,'NOUN',['Number'='Sing'],1,nmod), m(healed,heal,'VERB',['Tense'='Past','VerbForm'='Part'],4,acl)]).
a(miracle_by_moses, '99A5', en, Specs) :-
    participe(changed, change, sans, de(miracle, rod), sans, [by(propre('Moses'))], Specs).
a(mary_of_egypt, '99A6', en,
  [m('Mary','Mary','PROPN',['Number'='Sing'],4,nsubj), m(of,of,'ADP',[],3,case), m('Egypt','Egypt','PROPN',['Number'='Sing'],1,nmod),
   m(carried,carry,'VERB',T,0,root), m(to,to,'ADP',[],6,case), m(heaven,heaven,'NOUN',['Number'='Sing'],4,obl)]) :- trait_fin(T).
% négatif de R3 : un `nmod` introduit par « in »
a(homme_du_temple, '99A7', en,
  [m(the,the,'DET',[],2,det), m(man,man,'NOUN',['Number'='Sing'],6,nsubj), m(in,in,'ADP',[],5,case), m(the,the,'DET',[],5,det),
   m(temple,temple,'NOUN',['Number'='Sing'],2,nmod), m(healed,heal,'VERB',T,0,root)]) :- trait_fin(T).
% négatif de R3 : le `nmod` en « of » est sur l'agent
a(by_elders_of_israel, '99A8', en,
  [m('David','David','PROPN',['Number'='Sing'],2,nsubj), m(mocked,mock,'VERB',T,0,root), m(by,by,'ADP',[],5,case),
   m(the,the,'DET',[],5,det), m(elders,elder,'NOUN',['Number'='Plur'],2,obl), m(of,of,'ADP',[],7,case),
   m('Israel','Israel','PROPN',['Number'='Sing'],5,nmod)]) :- trait_fin(T).

% R1
a(jehoram, '99B1', en, Specs) :- participe(set, set, out, nom('Jehoram'), sans, [], Specs).
a(psyche, '99B2', en, Specs) :- participe(loved, love, sans, nom('Psyche'), sans, [by(propre('Cupid'))], Specs).
a(carried_off, '99B3', en, Specs) :- participe(carried, carry, off, nom('Proserpina'), sans, [by(propre('Pluto'))], Specs).
a(pulled, '99B4', en, Specs) :- participe(pulled, pull, sans, nom('Samson'), sans, [by(det(the, soldier))], Specs).
a(pulled_down, '99B5', en, Specs) :- participe(pulled, pull, down, nom('Samson'), sans, [by(det(the, soldier))], Specs).
a(arrived, '99B6', en, Specs) :- participe(arrived, arrive, sans, nom('Paul'), sans, [by(det(the, gate))], Specs).
a(appeared, '99B7', en, Specs) :- participe(appeared, appear, sans, nom('Paul'), sans, [by(det(the, gate))], Specs).

% R2
a(abducted_by_force, '99C1', en, Specs) :- participe(abducted, abduct, sans, nom('Dinah'), sans, [by(nu(force))], Specs).
a(carried_off_by_force, '99C2', en, Specs) :- participe(carried, carry, off, nom('Proserpina'), sans, [by(nu(force))], Specs).
a(led_by_land, '99C3', en, Specs) :- participe(led, lead, sans, nom('Joseph'), sans, [by(nu(land))], Specs).
a(delivered_by_night, '99C4', en, Specs) :- participe(delivered, deliver, sans, nom('Peter'), sans, [by(nu(night))], Specs).
a(anointed_by_force, '99C5', en, Specs) :- participe(anointed, anoint, sans, nom('David'), king, [by(nu(force))], Specs).
a(delivered_angel_night, '99C6', en, Specs) :-
    participe(delivered, deliver, sans, nom('Peter'), sans, [by(det(an, angel)), by(nu(night))], Specs).
% négatifs de R2 : un « by » qui reste agent
by_agentif(det,       by(det(an, angel)),            angel).
by_agentif(pluriel,   by(pluriel(angels, angel)),    angel).
by_agentif(possessif, by(poss(servant)),             servant).
by_agentif(genitif,   by(genitif('Herod', servant)), servant).
by_agentif(numeral,   by(num(one, soldier)),         soldier).
by_agentif(propre,    by(propre('Hannah')),          hannah).
a(r2_agent(K), '99C7', en, Specs) :- by_agentif(K, G, _), participe(delivered, deliver, sans, nom('Peter'), sans, [G], Specs).

% R4
titre_teste(T) :- member(T, [st, 'St', 'st.', 's.', 'S.', saint, 'Saint']).
relation_titre(R) :- member(R, [flat, appos, compound, nmod]).
a(r4_agent(T, R), '99D1', en, Specs) :-
    titre_teste(T), relation_titre(R),
    participe(baptized, baptize, sans, nom('Augustine'), sans, [by(titre(T, R, 'Ambrose'))], Specs).
a(r4_sujet(T, R), '99D2', en, Specs) :-
    titre_teste(T), relation_titre(R),
    participe(beheaded, behead, sans, titre(T, R, 'Lucy'), sans, [by(pluriel(soldiers, soldier))], Specs).
a(by_a_saint, '99D3', en, Specs) :- participe(baptized, baptize, sans, nom('Augustine'), sans, [by(det(a, saint))], Specs).
a(by_mary_magdalene, '99D4', en,
  [m('Peter','Peter','PROPN',['Number'='Sing'],2,nsubj), m(mocked,mock,'VERB',T,0,root), m(by,by,'ADP',[],4,case),
   m('Mary','Mary','PROPN',['Number'='Sing'],2,obl), m('Magdalene','Magdalene','PROPN',['Number'='Sing'],4,flat)]) :- trait_fin(T).

% Rôles obliques. 91B11121 : l'analyse réelle, au lemme « love » (l'analyseur écrit « beloved » : voir le fichier _base)
a(philyra(Mot), '99E1', en,
  [m('Philyra','Philyra','PROPN',['Number'='Sing'],2,nsubj), m(beloved,love,'VERB',T,0,root), m(by,by,'ADP',[],4,case),
   m('Saturn','Saturn','PROPN',['Number'='Sing'],2,obl), m(',',',','PUNCT',[],8,punct), m(in,in,'ADP',[],8,case),
   m(the,the,'DET',[],8,det), m(Mot,Mot,'NOUN',['Number'='Sing'],2,obl), m(of,of,'ADP',[],11,case), m(a,a,'DET',[],11,det),
   m(horse,horse,'NOUN',['Number'='Sing'],8,nmod)]) :- trait_fin(T), member(Mot, [shape, form, guise]).
a(dans_le_temple, '99E2', en, Specs) :- participe(beheaded, behead, sans, nom('Peter'), sans, [temple], Specs).
a(au_milieu_du_temple, '99E3', en, Specs) :- participe(beheaded, behead, sans, nom('Peter'), sans, [milieu], Specs).
a(forme_au_present, '99E4', en,
  [m('Jupiter','Jupiter','PROPN',['Number'='Sing'],2,nsubj), m(appears,appear,'VERB',P,0,root), m(in,in,'ADP',[],5,case),
   m(the,the,'DET',[],5,det), m(form,form,'NOUN',['Number'='Sing'],2,obl), m(of,of,'ADP',[],8,case), m(a,a,'DET',[],8,det),
   m(bull,bull,'NOUN',['Number'='Sing'],5,nmod)]) :- trait_pres(P).
% 11C211 : l'analyse réelle, au lemme « enthrone » (l'analyseur écrit « enthron », que le compilateur corrige)
a(dieu_trone, '99E5', en,
  [m('God','God','PROPN',['Number'='Sing'],4,nsubj), m(the,the,'DET',[],3,det), m('Father','Father','PROPN',['Number'='Sing'],4,nsubj),
   m(enthroned,enthrone,'VERB',['Mood'='Ind','Number'='Sing','Tense'='Past','VerbForm'='Fin','Voice'='Pass'],0,root),
   m(',',',','PUNCT',[],7,punct), m(with,with,'ADP',[],7,case), m(sceptre,sceptre,'NOUN',['Number'='Sing'],4,obl),
   m(and,and,'CCONJ',[],9,cc), m(globe,globe,'NOUN',['Number'='Sing'],7,conj)]).
a(lapide_par_des_soldats, '99E6', en, Specs) :-
    participe(stoned, stone, sans, nom('Stephen'), sans, [by(pluriel(soldiers, soldier)), with(stones, stone)], Specs).
a(lapide_par_force, '99E7', en, Specs) :-
    participe(stoned, stone, sans, nom('Stephen'), sans, [by(nu(force)), with(stones, stone)], Specs).
a(frappe_au_present, '99E8', en,
  [m('Peter','Peter','PROPN',['Number'='Sing'],2,nsubj), m(strikes,strike,'VERB',P,0,root), m(with,with,'ADP',[],5,case),
   m(a,a,'DET',[],5,det), m(sword,sword,'NOUN',['Number'='Sing'],2,obl)]) :- trait_pres(P).
% un oblique fragment de notation (d'après 31A259, « meant under 31 A 25 1 »), tête lettre
a(fragment_lettre, '99E9', en,
  [m(gestures,gesture,'NOUN',['Number'='Plur'],2,nsubj), m(mentioned,mention,'VERB',T,0,root), m(under,under,'ADP',[],4,case),
   m('A','A','NOUN',['Number'='Sing'],2,obl), m('31','31','NUM',['NumType'='Card'],4,nummod), m('25','25','NUM',['NumType'='Card'],4,nummod),
   m('1','1','NUM',['NumType'='Card'],4,nummod)]) :- trait_fin(T).
% le même, tête nombre, dans la suite « 31 A 25 1 »
a(fragment_nombre, '99E10', en,
  [m(gestures,gesture,'NOUN',['Number'='Plur'],2,nsubj), m(mentioned,mention,'VERB',T,0,root), m(under,under,'ADP',[],4,case),
   m('31','31','NUM',['NumType'='Card'],2,obl), m('A','A','PROPN',['Number'='Sing'],4,flat), m('25','25','NUM',['NumType'='Card'],4,flat),
   m('1','1','NUM',['NumType'='Card'],4,flat)]) :- trait_fin(T).
% négatif : un nombre seul qui n'est pas dans une suite de notation
a(en_325, '99E11', en,
  [m('Augustine','Augustine','PROPN',['Number'='Sing'],2,nsubj), m(baptized,baptize,'VERB',T,0,root), m(in,in,'ADP',[],4,case),
   m('325','325','NUM',['NumType'='Card'],2,obl)]) :- trait_fin(T).

% --- les vérifications de la v0.4 ------------------------------------------------------------------------------------------------------

raison_v04(Motif, Rs) :- member(R, Rs), subsumes_chk(Motif, R), !.
raisons_v04_interdites(Rs, Interdites) :- forall(member(R, Rs), \+ raison_parmi(R, Interdites)).
raison_parmi(R, Motifs) :- member(M, Motifs), subsumes_chk(M, R), !.

% R1 : lecture actuelle gardée (V6 : by_non_agentif ni exigé ni interdit)
lecture_actuelle_gardee(Id) :-
    definition(Id, def(Statut, S, Rs)), texte(Id, Fs),
    roles_requete(S, Rq), roles_texte(Fs, Rt),
    verifier(Id-memes_roles, Rq == Rt, Rq/Rt),
    verifier(Id-sans_raison_de_lecture_passive,
             raisons_v04_interdites(Rs, [passif_reduit_avec_attribut(_), passif_reduit_voix_indeterminee(_), passif_reduit_indetermine(_),
                                         passif_reduit_patient_ambigu(_), oblique_non_lu(_, _)]), def(Statut, Rs)).

% un retrait : la raison est là, la ligne est partielle, et aucun des couples (Role, Qui) n'est affirmé (suffisante ni nécessaire)
verifier_retrait(Id, Motif, Absents) :-
    definition_complete(Id, def(Statut, S, Rs), Nec),
    verifier(Id-raison(Motif), raison_v04(Motif, Rs), def(Statut, Rs)),
    verifier(Id-partielle, Statut == partielle, def(Statut, Rs)),
    forall(member(R-Q, Absents),
           ( verifier(Id-suffisante_sans(R, Q), \+ role_q(S, _, R, Q), S),
             verifier(Id-necessaire_sans(R, Q), \+ role_q(Nec, _, R, Q), Nec) )).

% R3 : aucun des deux noms n'est patient ni agent (V1)
verifier_ambigu(Id, Noms) :-
    findall(R-Q, ( member(Q, Noms), member(R, [patient, agent]) ), Absents),
    verifier_retrait(Id, passif_reduit_patient_ambigu(_), Absents).

% R4. Les désignations d'une entité : ses noms et ses types, et ceux des entités que la requête dit la même (meme/2)
memes(As, X, Xs) :- memes_(As, [X], Xs).
memes_(As, X0, Xs) :-
    findall(Y, ( member(X, X0), ( member(meme(X, Y), As) ; member(meme(Y, X), As) ), \+ member(Y, X0) ), N0),
    sort(N0, N), ( N == [] -> Xs = X0 ; append(X0, N, X1), memes_(As, X1, Xs) ).
designations(As, X, Ws) :-
    memes(As, X, Xs),
    findall(W, ( member(Y, Xs), ( member(nom(Y, Ks), As), member(K, Ks) ; member(type(Y, K), As) ), mots_de(K, Ws0), member(W, Ws0) ), Ws).
titre_present(Ws) :- member(W, Ws), titre(W), !.
role_d(As, Role, Nom) :- member(role(_, Role, X), As), designations(As, X, Ws), memberchk(Nom, Ws), !.

% « la tête … cède la place au nom propre (agent Ambrose) » : l'entité du rôle Role est désignée par Nom
verifier_nom_propre(Id, Role, Nom) :-
    definition(Id, def(Statut, S, Rs)), atomes(S, As),
    verifier(Id-role(Role, Nom), role_d(As, Role, Nom), def(Statut, S, Rs)),
    verifier(Id-sans_raison_passif, raisons_passif(Rs, []), Rs).
% V4 : le titre ne reste pas parmi les désignations des participants
verifier_sans_titre(Id) :-
    definition(Id, def(_, S, _)), atomes(S, As),
    verifier(Id-aucun_titre_dans_les_roles, \+ ( member(role(_, _, Y), As), designations(As, Y, Wy), titre_present(Wy) ), S).

% ================================================================================================================================

:- begin_tests(passif_reduit_v04_r1, [setup(preparer)]).

% l'exemple de la spécification, réduit : « set out » non attesté (« set » seul l'est)
test(jehoram_set_out) :-
    lecture_actuelle_gardee(jehoram),
    definition(jehoram, def(_, S, _)),
    verifier(jehoram-pas_patient, \+ role_q(S, _, patient, jehoram), S),
    verifier(jehoram-agent, role_q(S, _, agent, jehoram), S).
test(jehoram_et_ses_officiers) :-
    definition(jehoram_officiers, def(_, S, _)),
    verifier(officiers-pas_patient, \+ role_q(S, set, patient, jehoram), S),
    verifier(officiers-agent, role_q(S, _, agent, jehoram), S).
% « by night Joshua and his army come to the rescue » : come non attesté (R1), « night » n'est pas agent (R1, R2)
test(joshua_come) :-
    definition(joshua, def(_, S, Rs)),
    verifier(joshua-night_pas_agent, \+ role_q(S, _, agent, night), S),
    verifier(joshua-pas_patient, \+ role_q(S, come, patient, joshua), S),
    verifier(joshua-agent, role_q(S, come, agent, joshua), S),
    verifier(joshua-sans_raison_de_lecture_passive,
             raisons_v04_interdites(Rs, [passif_reduit_avec_attribut(_), passif_reduit_voix_indeterminee(_),
                                         passif_reduit_indetermine(_), passif_reduit_patient_ambigu(_)]), Rs).
% positifs : un lemme attesté, et une unité lemme + particule attestée
test(love_atteste) :- verifier_passif(psyche, love, psyche, cupid).
test(carry_off_atteste) :- verifier_passif(carried_off, _, proserpina, pluto).
test(pull_down_atteste) :- verifier_passif(pulled_down, _, samson, soldier).
% négatifs : l'unité attestée est « pull down », pas « pull »
test(pull_seul_non_atteste) :- lecture_actuelle_gardee(pulled).
% « dans au moins une proposition ... avec un obj » : ni la présence sans obj, ni l'obj d'un autre verbe
test(arrive_sans_obj_non_atteste) :- lecture_actuelle_gardee(arrived).
% « des libellés Iconclass anglais » : un obj dans un libellé français ne compte pas
test(attestation_francaise_ne_compte_pas) :- lecture_actuelle_gardee(appeared).
% l'option de interpreter/7 et graphe/5 suivent la même règle
test(option_et_graphe_non_atteste, [forall(member(Id, [jehoram, arrived, pulled]))]) :-
    texte(Id, Sans), lire_libelle(Id, Avec),
    roles_texte(Sans, R1), roles_texte(Avec, R2),
    verifier(Id-option_memes_roles, R1 == R2, R1/R2),
    once(cas(Id, _, en, Net, Ms)), once(requetes_iconclass:graphe(scene, en, Net, [phrase(Ms)], G)),
    roles_texte(G, R3), verifier(Id-graphe_memes_roles, R1 == R3, R1/R3).

:- end_tests(passif_reduit_v04_r1).

:- begin_tests(passif_reduit_v04_r2, [setup(preparer)]).

test(by_force, [forall(member(Id-Q-Mot, [abducted_by_force-dinah-force, carried_off_by_force-proserpina-force,
                                         led_by_land-joseph-land, delivered_by_night-peter-night]))]) :-
    verifier_retrait(Id, by_non_agentif(_), [agent-Mot, patient-Mot, agent-Q]),
    definition(Id, def(_, S, _)),
    verifier(Id-sujet_patient, role_q(S, _, patient, Q), S).
% « le verbe est alors traité comme sans by » : avec objet et nsubj, la voix est indéterminée (§ 3 ter), pas de passif avec attribut
test(objet_et_by_force) :-
    verifier_voix_indeterminee(anointed_by_force, anoint, david, king),
    verifier_retrait(anointed_by_force, by_non_agentif(_), [agent-force, patient-force, agent-david]).
% un vrai agent et un « by night » : l'agent reste, « night » est retiré avec sa raison
test(agent_et_by_night) :-
    verifier_retrait(delivered_angel_night, by_non_agentif(_), [agent-night, patient-night]),
    definition(delivered_angel_night, def(_, S, _)),
    verifier(agent_angel, role_q(S, deliver, agent, angel), S),
    verifier(patient_peter, role_q(S, deliver, patient, peter), S).
% négatifs et limites : déterminant, pluriel nu, possessif, génitif, numéral, nom propre : agent, sans raison
test(by_agentif, [forall(by_agentif(K, _, Q))]) :- verifier_passif(r2_agent(K), deliver, peter, Q).

:- end_tests(passif_reduit_v04_r2).

:- begin_tests(passif_reduit_v04_r3, [setup(preparer)]).

test(miracle_of_the_rod) :- verifier_ambigu(miracle, [miracle, rod]).
test(ex_voto_of_the_woman) :- verifier_ambigu(ex_voto, ['ex-voto', woman]).
test(ex_voto_participe_epithete) :- verifier_ambigu(ex_voto_acl, ['ex-voto', woman]).
test(patient_ambigu_agent_garde) :-
    verifier_ambigu(miracle_by_moses, [miracle, rod]),
    definition(miracle_by_moses, def(_, S, _)),
    verifier(agent_moses, role_q(S, change, agent, moses), S).
% limite (V2) : la règle est mécanique, un nom propre suivi de « of » aussi
test(mary_of_egypt) :- verifier_ambigu(mary_of_egypt, [mary, egypt]).
% négatifs : la tête patient n'a pas de `nmod` en « of »
test(participe_attache_a_woman) :-
    definition(femme_guerie_acl, def(_, S, Rs)),
    verifier(woman_pas_agent, \+ role_q(S, heal, agent, woman), S),
    verifier(pas_ambigu, \+ raison_v04(passif_reduit_patient_ambigu(_), Rs), Rs).
test(nmod_in) :- verifier_passif(homme_du_temple, heal, man, aucun).
test(nmod_of_sur_l_agent) :- verifier_passif(by_elders_of_israel, mock, david, elder).

:- end_tests(passif_reduit_v04_r3).

:- begin_tests(passif_reduit_v04_r4, [setup(preparer)]).

% l'analyse réelle : « St. Augustine baptized by St. Ambrose of Milan »
test(augustine_ambrose) :-
    verifier_nom_propre(augustine, agent, ambrose),
    verifier_nom_propre(augustine, patient, augustine).
test(augustine_sans_titre) :- verifier_sans_titre(augustine).
test(agent, [forall(( titre_teste(T), relation_titre(R) ))]) :-
    verifier_nom_propre(r4_agent(T, R), agent, ambrose),
    verifier_nom_propre(r4_agent(T, R), patient, augustine).
test(agent_sans_titre, [forall(( titre_teste(T), relation_titre(R) ))]) :- verifier_sans_titre(r4_agent(T, R)).
test(sujet, [forall(( titre_teste(T), relation_titre(R) ))]) :-
    verifier_nom_propre(r4_sujet(T, R), patient, lucy).
test(sujet_sans_titre, [forall(( titre_teste(T), relation_titre(R) ))]) :- verifier_sans_titre(r4_sujet(T, R)).
% négatifs : un titre sans nom propre reste la tête ; une tête qui n'est pas un titre n'est pas remplacée
test(by_a_saint) :- verifier_passif(by_a_saint, baptize, augustine, saint).
test(tete_qui_n_est_pas_un_titre) :- verifier_passif(by_mary_magdalene, mock, peter, mary).

:- end_tests(passif_reduit_v04_r4).

:- begin_tests(passif_reduit_v04_obliques, [setup(preparer)]).

test(forme_de, [forall(member(Mot, [shape, form, guise]))]) :-
    verifier_retrait(philyra(Mot), oblique_non_lu(_, _), [lieu-Mot, lieu-horse]),
    definition(philyra(Mot), def(_, S, _)),
    verifier(patient_philyra, role_q(S, love, patient, philyra), S),
    verifier(agent_saturn, role_q(S, love, agent, saturn), S).
% négatif : un lieu ordinaire reste un lieu
test(lieu_ordinaire) :-
    verifier_passif(dans_le_temple, behead, peter, aucun),
    definition(dans_le_temple, def(_, S, _)),
    verifier(lieu_temple, role_q(S, behead, lieu, temple), S).
% limite : « in the middle of » n'est pas une des trois locutions
test(au_milieu_de) :- verifier_passif(au_milieu_du_temple, behead, peter, aucun).
% négatif : un verbe non lu par la règle (présent) garde sa lecture
test(forme_au_present_inchangee) :- verifier_memes_roles_que_texte(forme_au_present).
test(dieu_trone_sans_instrument) :-
    verifier_retrait(dieu_trone, oblique_non_lu(_, _), [instrument-sceptre, instrument-globe, agent-god, agent-father]).
% négatif : avec un agent affirmé, « with » donne toujours l'instrument
test(instrument_avec_agent) :-
    verifier_passif(lapide_par_des_soldats, stone, stephen, soldier),
    definition(lapide_par_des_soldats, def(_, S, _)),
    verifier(instrument_stone, role_q(S, stone, instrument, stone), S).
% limite : un « by » sans déterminant n'affirme pas d'agent : pas d'instrument non plus (R2 et obliques)
test(by_force_puis_with) :-
    verifier_retrait(lapide_par_force, by_non_agentif(_), [agent-force, instrument-stone]),
    verifier_retrait(lapide_par_force, oblique_non_lu(_, _), [instrument-stone]).
test(instrument_au_present_inchange) :- verifier_memes_roles_que_texte(frappe_au_present).
test(fragment_de_notation, [forall(member(Id, [fragment_lettre, fragment_nombre]))]) :-
    definition(Id, def(Statut, S, Rs)),
    verifier(Id-raison, raison_v04(oblique_non_lu(_, _), Rs), def(Statut, Rs)),
    verifier(Id-partielle, Statut == partielle, def(Statut, Rs)),
    atomes(S, As),
    verifier(Id-aucun_role_au_fragment,
             \+ ( member(role(_, _, X), As), designations(As, X, Ws), member(W, Ws), memberchk(W, [a, '31', '25', '1']) ), S),
    verifier(Id-patient_gardé, role_q(S, mention, patient, gesture), S).
test(nombre_seul_hors_notation) :-
    definition(en_325, def(_, _, Rs)),
    verifier(pas_oblique_non_lu, \+ raison_v04(oblique_non_lu(_, _), Rs), Rs).

:- end_tests(passif_reduit_v04_obliques).

:- begin_tests(passif_reduit_v04_prudence, [setup(preparer)]).

test(samuel_toujours_juste) :- verifier_passif(samuel, suckle, samuel, hannah).
% toute raison de retrait rend la ligne partielle (sur toutes les fixtures)
test(raison_de_retrait_rend_partielle, [forall(cas(Id, _, _, _, _))]) :-
    definition(Id, def(Statut, _, Rs)),
    (   member(M, [by_non_agentif(_), passif_reduit_patient_ambigu(_), oblique_non_lu(_, _)]), raison_v04(M, Rs)
    ->  verifier(Id-partielle, Statut == partielle, def(Statut, Rs))
    ;   true
    ).
% la propriété du § 4 refuse un rôle retiré sans raison, et l'admet avec la raison qui le couvre
test(la_propriete_refuse_un_retrait_sans_raison, [fail]) :-
    texte(lapide_par_force, Fs),
    pas_plus_permissive(partielle, requete(x, et([nom(v(a), ['STEPHEN']), evenement(v(b), stone), role(v(b), patient, v(a))])), [], Fs).
test(la_propriete_refuse_un_retrait_compile, [fail]) :-
    texte(lapide_par_des_soldats, Fs),
    pas_plus_permissive(compilee, requete(x, et([nom(v(a), ['STEPHEN']), evenement(v(b), stone), role(v(b), patient, v(a))])),
                        [oblique_non_lu(stone, with)], Fs).

:- end_tests(passif_reduit_v04_prudence).

% § 2 et § 4 : les descriptions d'œuvres sont inchangées
:- begin_tests(passif_reduit_v04_textes, [setup(preparer)]).

% la base des lemmes attestés ne concerne que les définitions : sans elle, les textes sont lus de la même façon
test(textes_independants_de_la_base) :-
    findall(Id-Fs, ( cas(Id, _, en, _, _), texte(Id, Fs) ), Avec),
    findall(cl(H, B), ( H = libelles_lus:partie(N, _, _, _, _, _, _), clause(H, B), atom(N), sub_atom(N, 0, _, _, '00ATT') ), Cls),
    setup_call_cleanup(
        forall(member(cl(H, _), Cls), retract(H)),
        findall(Id-Fs, ( cas(Id, _, en, _, _), texte(Id, Fs) ), Sans),
        forall(member(cl(H, B), Cls), assertz((H :- B)))),
    verifier(textes_identiques, Avec =@= Sans, differents).
test(textes_actifs, [forall(member(Id-Le-Q, [augustine-baptize-augustine, abducted_by_force-abduct-dinah, psyche-love-psyche,
                                             carried_off-carry-proserpina, delivered_by_night-deliver-peter,
                                             lapide_par_force-stone-stephen]))]) :-
    texte(Id, Fs),
    verifier(Id-agent, role_t(Fs, Le, agent, Q), Fs),
    verifier(Id-pas_patient, \+ role_t(Fs, Le, patient, Q), Fs).
% R4 ne vaut que pour « le sujet et l'agent lus par la règle » : un texte garde le titre
test(texte_garde_le_titre, [forall(member(Id, [augustine, r4_sujet(st, flat), r4_agent(st, flat), r4_agent(saint, appos)]))]) :-
    texte(Id, Fs),
    verifier(Id-titre_garde, ( member(entite(_, T, _), Fs), mots_de(T, Ws), titre_present(Ws) ), Fs).
% l'instrument sans agent « by » n'est retiré qu'aux définitions
test(texte_garde_l_instrument) :-
    texte(instrument, Fs), verifier(instrument, role_t(Fs, stone, instrument, stone), Fs).

:- end_tests(passif_reduit_v04_textes).

% ================================================================================================================================
% Le générateur de la v0.4 ; l'oracle est le § 3 quater écrit ici
% ================================================================================================================================

% v4(Verbe, Forme, Sujet, By, Autre)
verbe4(suckle, suckled, suckle, sans, atteste).
verbe4(behead, beheaded, behead, sans, atteste).
verbe4(crown, crowned, crown, sans, atteste).
verbe4(stone, stoned, stone, sans, atteste).
verbe4(love, loved, love, sans, atteste).
verbe4(heal, healed, heal, sans, atteste).
verbe4(carry_off, carried, carry, off, atteste).
verbe4(set_out, set, set, out, non_atteste).
verbe4(arrive, arrived, arrive, sans, non_atteste).
verbe4(appear, appeared, appear, sans, non_atteste).

tirer4(v4(V, Su, By, Autre)) :-
    findall(K, verbe4(K, _, _, _, _), Ks), random_member(V, Ks),
    random_member(Su, [nom, nom, nom, de, titre]),
    random_member(T, [st, 'St', 's.', saint]), random_member(R, [flat, appos, compound, nmod]),
    random_member(By0, [aucun, aucun, propre, det, nu(force), nu(night), nu(land), pluriel, poss, num, titre]),
    ( By0 == titre -> By = titre(T, R) ; By = By0 ),
    random_member(Autre, [sans, sans, with, forme(shape), forme(form), forme(guise), temple]).

sujet4(nom, nom('Samuel')).
sujet4(de, de(miracle, rod)).
sujet4(titre, titre(st, flat, 'Lucy')).
by4(aucun, sans, aucun).
by4(propre, by(propre('Herod')), agent(herod)).
by4(det, by(det(a, soldier)), agent(soldier)).
by4(nu(N), by(nu(N)), non(N)).
by4(pluriel, by(pluriel(soldiers, soldier)), agent(soldier)).
by4(poss, by(poss(servant)), agent(servant)).
by4(num, by(num(one, soldier)), agent(soldier)).
by4(titre(T, R), by(titre(T, R, 'Ambrose')), agent(ambrose)).
autre4(sans, sans).
autre4(with, with(stones, stone)).
autre4(forme(M), forme(M)).
autre4(temple, temple).

enonce4(v4(V, Su, By, Autre), Specs) :-
    verbe4(V, Forme, Lemme, Prt, _), sujet4(Su, S), by4(By, GBy, _), autre4(Autre, GA),
    participe(Forme, Lemme, Prt, S, sans, [GBy, GA], Specs).

% conforme4(+Enonce, +Definition, +FaitsTexte)
conforme4(v4(V, _, _, _), def(Statut, Q, Rs), Fs) :-
    verbe4(V, _, _, _, non_atteste), !,
    roles_requete(Q, Rq), roles_texte(Fs, Rt), Rq == Rt,
    raisons_v04_interdites(Rs, [passif_reduit_avec_attribut(_), passif_reduit_voix_indeterminee(_), passif_reduit_indetermine(_),
                                passif_reduit_patient_ambigu(_), oblique_non_lu(_, _)]),
    Statut \== invalide.
conforme4(v4(_, Su, By, Autre), def(Statut, Q, Rs), Fs) :-
    by4(By, _, Effet),
    conforme_sujet(Su, Q, Rs),
    conforme_by(Effet, Q, Rs),
    conforme_autre(Autre, Effet, Q, Rs, Fs),
    (   ( Su == de ; Effet = non(_) ; Autre = forme(_) ; Autre == with, Effet \= agent(_) ) -> Statut == partielle ; true ),
    \+ raison_v04(passif_reduit_avec_attribut(_), Rs), \+ raison_v04(passif_reduit_voix_indeterminee(_), Rs),
    \+ raison_v04(passif_reduit_indetermine(_), Rs).
conforme_sujet(nom, Q, Rs) :-
    role_q(Q, _, patient, samuel), \+ role_q(Q, _, agent, samuel), \+ raison_v04(passif_reduit_patient_ambigu(_), Rs).
conforme_sujet(titre, Q, Rs) :-
    atomes(Q, As), role_d(As, patient, lucy), \+ role_d(As, agent, lucy), \+ raison_v04(passif_reduit_patient_ambigu(_), Rs),
    \+ ( member(role(_, patient, X), As), designations(As, X, Ws), titre_present(Ws) ).
conforme_sujet(de, Q, Rs) :-
    raison_v04(passif_reduit_patient_ambigu(_), Rs),
    \+ ( member(N, [miracle, rod]), member(R, [patient, agent]), role_q(Q, _, R, N) ).
conforme_by(aucun, _, Rs) :- \+ raison_v04(by_non_agentif(_), Rs).
conforme_by(agent(A), Q, Rs) :-
    atomes(Q, As), role_d(As, agent, A), \+ role_d(As, patient, A), \+ raison_v04(by_non_agentif(_), Rs),
    \+ ( member(role(_, agent, X), As), designations(As, X, Ws), titre_present(Ws) ).
conforme_by(non(N), Q, Rs) :-
    raison_v04(by_non_agentif(_), Rs), \+ role_q(Q, _, agent, N), \+ role_q(Q, _, patient, N).
conforme_autre(sans, _, _, Rs, _) :- \+ raison_v04(oblique_non_lu(_, _), Rs).
conforme_autre(temple, _, Q, Rs, Fs) :-
    \+ raison_v04(oblique_non_lu(_, _), Rs), roles_de_qui(Q, Fs, temple).
conforme_autre(with, agent(_), Q, Rs, Fs) :- !,
    \+ raison_v04(oblique_non_lu(_, _), Rs), roles_de_qui(Q, Fs, stone).
conforme_autre(with, _, Q, Rs, _) :- raison_v04(oblique_non_lu(_, _), Rs), \+ role_q(Q, _, instrument, stone).
conforme_autre(forme(M), _, Q, Rs, _) :-
    raison_v04(oblique_non_lu(_, _), Rs), \+ role_q(Q, _, lieu, M), \+ role_q(Q, _, lieu, horse).
% les rôles de Qui sont ceux de la lecture actuelle (« les autres compléments gardent leur lecture »)
roles_de_qui(Q, Fs, Qui) :-
    roles_requete(Q, Rq), roles_texte(Fs, Rt),
    findall(R, member(_-R-Qui, Rq), A0), sort(A0, A), findall(R, member(_-R-Qui, Rt), B0), sort(B0, B), A == B.

campagne4(Graine) :-
    preparer,
    set_random(seed(Graine)), nombre_de_cas(N),
    length(Es, N), maplist(tirer4, Es),
    findall(E-D-Motif,
            ( member(E, Es), enonce4(E, Sp), positions(Sp, Net, Ms),
              compiler_mots('99Z0', en, Net, Ms, compilation(_, _, _, S, _, St, Rs, _)),
              once(interpretation:interpreter(Net, en, description, [phrase(Ms)], Fs)),
              D = def(St, S, Rs),
              (   \+ conforme4(E, D, Fs) -> Motif = oracle
              ;   \+ pas_plus_permissive(St, S, Rs, Fs) -> Motif = plus_permissive
              )
            ), Echecs),
    % la campagne n'est pas vide : chaque dimension est tirée
    forall(member(K, [miracle_ambigu, by_nu, forme, with_sans_agent, non_atteste, agentif]), once(( member(E, Es), classe4(E, K) ))),
    (   Echecs == [] -> true
    ;   length(Echecs, NE), format(user_error, "  v0.4 : graine ~d : ~d echecs sur ~d~n", [Graine, NE, N]),
        findall(Lg-X, ( member(X, Echecs), X = E-_-_, enonce4(E, Sp), length(Sp, Lg) ), P0), keysort(P0, [_-(E1-D1-M1)|_]),
        enonce4(E1, Sp1), positions(Sp1, Net1, _),
        format(user_error, "  exemple minimal : ~q « ~w » ; motif ~w, obtenu ~q~n", [E1, Net1, M1, D1]),
        fail
    ).
classe4(v4(V, de, _, _), miracle_ambigu) :- verbe4(V, _, _, _, atteste).
classe4(v4(V, _, nu(_), _), by_nu) :- verbe4(V, _, _, _, atteste).
classe4(v4(V, _, _, forme(_)), forme) :- verbe4(V, _, _, _, atteste).
classe4(v4(V, _, aucun, with), with_sans_agent) :- verbe4(V, _, _, _, atteste).
classe4(v4(V, _, _, _), non_atteste) :- verbe4(V, _, _, _, non_atteste).
classe4(v4(V, _, propre, _), agentif) :- verbe4(V, _, _, _, atteste).

:- begin_tests(passif_reduit_v04_generateur, [setup(preparer)]).

test(graine_fixee) :- graine_fixee(G), campagne4(G).
test(graine_variable) :- graine_variable(G), campagne4(G).

:- end_tests(passif_reduit_v04_generateur).
