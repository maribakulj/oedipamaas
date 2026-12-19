/*  cm_v4.pl : rejeu de cm_v3.pl (contre-revue, semantic-auditor) contre D_M1 v4. Rôle : formal-architect.
    Seuls changent : l'oracle consulté (domaine_m1_v4_sans_init.pl) et les attendus de n1, n3, n4, n5, n6 (dans -> hors),
    écrits avant l'exécution (SPEC_FUSION_M1.md v4, § 1.2 : m13 (b) restreinte, m16, m17, m18).
    Texte d'origine :
    D_M1 v3 : m1/spec_fusion_v3/scripts/domaine_m1_v3.pl, copié sans la seule directive initialization
    (domaine_m1_v3_sans_init.pl ; diff : cette ligne seule). Appel à 9 arguments, raisons de ligne Rs = [].
    Synthétiques a1-a8 de la revue v1, reproduits à l'identique ; n1-n6 nouveaux ; b3 et b7-b8 au comparateur.
        cd ../src/tests/plunit && swipl -q -f none ../../../cm/cm_v3.pl
    Chaque ligne : identifiant, objet, valeur obtenue, valeur attendue écrite AVANT l'exécution, ok | ÉCART. */
:- encoding(utf8).
:- consult('domaine_m1_v4_sans_init.pl').
:- use_module('../src/tests/plunit/adaptation_04', []).
:- use_module('../src/tests/plunit/connaissances_gen', []).
:- use_module('../src/oedipamaas/socle/requetes', []).
:- initialization(main, main).

dire(Id, Objet, V, Att) :- ( V == Att -> Ok = ok ; Ok = 'ÉCART' ), format("~w\t~w\t~q\tattendu ~q\t~w~n", [Id, Objet, V, Att, Ok]).

% ---------------------------------------------------------------- A. D_M1 (conditions de l'auteur) sur des lectures écrites à la main
% m(K, Forme, Étiquette, Tête, Relation) ; traits : [] sauf p(...) pour VerbForm=Part, pl pour Number=Plur
mot(m(K, F, U, H, D), mot(K, F, F, U, [], H, D, 0, 0)).
mot(p(K, F, U, H, D), mot(K, F, F, U, ['VerbForm'='Part'], H, D, 0, 0)).
mot(pl(K, F, U, H, D), mot(K, F, F, U, ['Number'='Plur'], H, D, 0, 0)).
lecture(Ms0, [phrase(Ms)]) :- maplist(mot, Ms0, Ms).
dm1(Id, Objet, L, Qs, Ms0, A, B, Att) :-
    lecture(Ms0, Ph), conditions(Qs, [], L, Ph, A, B, _, _, E), ( E == [] -> V = dans ; V = hors ),
    ( V == Att -> Ok = ok ; Ok = 'ÉCART' ), format("~w\t~w\t~w ~q\tattendu ~w\t~w~n", [Id, Objet, V, E, Att, Ok]).

cas_d_m1 :-
    % a1 : rattachement erroné, virgule (« la mère du roi, Bethsabée, intercède ») : le guide dit Bethsabée = la mère
    dm1(a1, 'rattachement erroné après virgule, X complément du vrai porteur : admis en v1', fr,
        et([type(v(e_1_2),mère), type(v(e_1_4),roi), nom(v(e_1_6),['BETHSABEE']), evenement(v(v_1_7),intercéder),
            role(v(v_1_7),agent,v(e_1_2)), relation(v(e_1_2),de,v(e_1_4)), meme(v(e_1_4),v(e_1_6))]),
        [m(1,la,'DET',2,det), m(2,mère,'NOUN',7,nsubj), m(3,du,'ADP',4,case), m(4,roi,'NOUN',2,nmod), m(5,',','PUNCT',6,punct),
         m(6,'Bethsabée','PROPN',4,appos), m(7,intercède,'VERB',0,root)], e_1_4, e_1_6, hors),
    % a2 : rattachement erroné, contigu (71C1291 fr, « le chef de son armée Pikol arrive »)
    dm1(a2, 'rattachement erroné contigu (forme de 71C1291 fr) : admis en v1', fr,
        et([type(v(e_1_2),chef), type(v(e_1_5),armée), nom(v(e_1_6),['PIKOL']), evenement(v(v_1_7),arriver),
            role(v(v_1_7),agent,v(e_1_2)), relation(v(e_1_2),de,v(e_1_5)), meme(v(e_1_5),v(e_1_6))]),
        [m(1,le,'DET',2,det), m(2,chef,'NOUN',7,nsubj), m(3,de,'ADP',5,case), m(4,son,'DET',5,det), m(5,armée,'NOUN',2,nmod),
         m(6,'Pikol','PROPN',5,appos), m(7,arrive,'VERB',0,root)], e_1_5, e_1_6, hors),
    % a3 : une proposition entre les termes (94L421 fr, « Hercule montant Aréion, le coursier ailé, saccage Élis »)
    dm1(a3, 'proposition participiale entre les termes (forme de 94L421 fr) : admis en v1', fr,
        et([type(v(e_1_6),coursier), nom(v(e_1_1),['HERCULE']), nom(v(e_1_3),['AREION']), nom(v(e_1_10),['ELIS']),
            propriete(v(e_1_6),ailé), evenement(v(v_1_2),monter), evenement(v(v_1_9),saccager), role(v(v_1_2),agent,v(e_1_1)),
            role(v(v_1_9),agent,v(e_1_1)), role(v(v_1_9),patient,v(e_1_10)), meme(v(e_1_1),v(e_1_6)), distincts(v(e_1_1),v(e_1_3))]),
        [m(1,'Hercule','PROPN',9,nsubj), p(2,montant,'VERB',1,acl), m(3,'Aréion','PROPN',2,xcomp), m(4,',','PUNCT',6,punct),
         m(5,le,'DET',6,det), m(6,coursier,'NOUN',1,appos), m(7,ailé,'ADJ',6,amod), m(8,',','PUNCT',6,punct),
         m(9,saccage,'VERB',0,root), m(10,'Élis','PROPN',9,obj)], e_1_1, e_1_6, hors),
    % a4 : énumération lue en apposition (« Judith, la tête d'Holopherne »)
    dm1(a4, 'énumération lue en apposition : admis en v1', fr,
        et([nom(v(e_1_1),['JUDITH']), type(v(e_1_4),tête), nom(v(e_1_6),['HOLOPHERNE']), relation(v(e_1_4),de,v(e_1_6)),
            meme(v(e_1_1),v(e_1_4)), distincts(v(e_1_1),v(e_1_6))]),
        [m(1,'Judith','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,la,'DET',4,det), m(4,tête,'NOUN',1,appos),
         m(5,'d''','ADP',6,case), m(6,'Holopherne','PROPN',4,nmod)], e_1_1, e_1_4, hors),
    % a5 : coordination et apposition plurielle (forme de 71F832 fr, « Hophni et Pinhas, les fils d'Éli, transportent l'arche »)
    dm1(a5, 'coordination + apposition plurielle (forme de 71F832 fr) : admis en v1', fr,
        et([nom(v(e_1_1),['HOPHNI']), nom(v(e_1_3),['PINHAS']), type(v(e_1_6),fils), nom(v(e_1_8),['ELI']), type(v(e_1_12),arche),
            relation(v(e_1_6),de,v(e_1_8)), evenement(v(v_1_10),transporter), role(v(v_1_10),agent,v(e_1_1)),
            role(v(v_1_10),patient,v(e_1_12)), meme(v(e_1_1),v(e_1_6)), distincts(v(e_1_1),v(e_1_3)), distincts(v(e_1_1),v(e_1_8)),
            distincts(v(e_1_3),v(e_1_8))]),
        [m(1,'Hophni','PROPN',10,nsubj), m(2,et,'CCONJ',3,cc), m(3,'Pinhas','PROPN',1,conj), m(4,',','PUNCT',6,punct),
         m(5,les,'DET',6,det), pl(6,fils,'NOUN',1,appos), m(7,'d''','ADP',8,case), m(8,'Éli','PROPN',6,nmod), m(9,',','PUNCT',6,punct),
         m(10,transportent,'VERB',0,root), m(11,'l''','DET',12,det), m(12,arche,'NOUN',10,obj)], e_1_1, e_1_6, hors),
    % a6 : la référence de 71R31 en, avec « : » au lieu de « ( » et le numéro en nummod (variante synthétique, plausibilité faible)
    dm1(a6, 'référence sans parenthèse (« : », nummod) : admis en v1', en,
        et([type(v(e_1_3),return), nom(v(e_1_1),['NEHEMIAH']), nom(v(e_1_5),['JERUSALEM']), nom(v(e_1_7),['NEHEMIAH']),
            relation(v(e_1_3),of,v(e_1_1)), relation(v(e_1_3),to,v(e_1_5)), meme(v(e_1_3),v(e_1_7))]),
        [m(1,'Nehemiah','PROPN',3,'nmod:poss'), m(2,'''s','PART',1,case), m(3,return,'NOUN',0,root), m(4,to,'ADP',5,case),
         m(5,'Jerusalem','PROPN',3,nmod), m(6,':','PUNCT',7,punct), m(7,'Nehemiah','PROPN',3,appos), m(8,'1','NUM',7,nummod)],
        e_1_3, e_1_7, hors),
    % témoins : la forme réelle de 71R31 en (« ( », « 1 » en dep) est hors ; un conj sur J est hors (m8)
    dm1(a7, 'témoin : 71R31 en tel que lu (« ( », dep) : hors', en,
        et([type(v(e_1_3),return), nom(v(e_1_1),['NEHEMIAH']), nom(v(e_1_5),['JERUSALEM']), nom(v(e_1_7),['NEHEMIAH']),
            relation(v(e_1_3),of,v(e_1_1)), relation(v(e_1_3),to,v(e_1_5)), meme(v(e_1_3),v(e_1_7))]),
        [m(1,'Nehemiah','PROPN',3,'nmod:poss'), m(2,'''s','PART',1,case), m(3,return,'NOUN',0,root), m(4,to,'ADP',5,case),
         m(5,'Jerusalem','PROPN',3,nmod), m(6,'(','PUNCT',7,punct), m(7,'Nehemiah','PROPN',3,appos), m(8,'1','NUM',7,dep)],
        e_1_3, e_1_7, hors),
    dm1(a8, 'témoin : « Pierre, un soldat et une servante » (conj sur J) : hors', fr,
        et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),soldat), type(v(e_1_7),servante), meme(v(e_1_1),v(e_1_4))]),
        [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,soldat,'NOUN',1,appos),
         m(5,et,'CCONJ',7,cc), m(6,une,'DET',7,det), m(7,servante,'NOUN',4,conj)], e_1_1, e_1_4, hors).

% ---------------------------------------------------------------- B. Le comparateur (inclusion.pl, K des tests)
c(Id, Objet, Q1, Q2, Att) :-
    forall(member(Q, [Q1, Q2]), ( requetes:bien_formee(requete(x, Q), Es), ( Es == [] -> true ; format("  mal formée : ~q~n", [Es]) ) )),
    catch(adaptation_04:comparer(connaissances_gen, aucune, requete(a, Q1), requete(b, Q2), V0), E, V0 = erreur(E)),
    ( V0 = incomparables(_, _) -> V = incomparables ; V = V0 ),
    dire(Id, Objet, V, Att).

cas_comparateur :-
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]),
    F  = et([type(v(x),roi), nom(v(x),['S'])]),
    c(b1, 'S-1 : Q_s face à F (« le roi S ») : Q_s plus forte', Qs, F, incluse),
    c(b2, 'S-1 : F face à Φ_app (une variable) : équivalentes', F, et([nom(v(v),['S']), type(v(v),roi)]), equivalentes),
    % rattachement erroné : la fusion certifie un roi nommé B, que Φ (la mère nommée B) n'accepte pas
    Fm = et([type(v(m),mere), type(v(r),roi), nom(v(r),['B']), relation(v(m),de,v(r))]),
    Phim = et([type(v(m),mere), nom(v(m),['B']), type(v(r),roi), relation(v(m),de,v(r))]),
    c(b3, 'a1/a2 : F face à Φ (le nom sur le vrai porteur) : incomparables, F ⋢ Φ (une perte)', Fm, Phim, incomparables),
    c(b4, 'a1/a2 : Q_s (avant fusion) face au même Φ : incomparables aussi (la perte précède la fusion)',
      et([type(v(m),mere), type(v(r),roi), nom(v(b),['B']), relation(v(m),de,v(r)), meme(v(r),v(b))]), Phim, incomparables),
    % « la nuit Néhémie inspecte » : F strictement plus forte que Φ, sans note (F-28 R1)
    c(b5, '71R321 fr : F face à Φ (la nuit et Néhémie, deux référents) : incluse stricte, renforcement sans note',
      et([type(v(n),nuit), nom(v(n),['N']), evenement(v(e),inspecter), role(v(e),agent,v(n))]),
      et([type(v(t),nuit), nom(v(p),['N']), evenement(v(e),inspecter), role(v(e),agent,v(p))]), incluse),
    % coordination + pluriel : Φ donne le type aux deux conjoints ; F au premier seulement
    c(b6, 'a5 : F face à Φ (les deux fils) : contient (Φ ⊑ F, F ⋢ Φ : une perte)',
      et([nom(v(h),['H']), nom(v(p),['P']), type(v(h),fils), distincts(v(h),v(p))]),
      et([nom(v(h),['H']), nom(v(p),['P']), type(v(h),fils), type(v(p),fils), distincts(v(h),v(p))]), contient).

% ---------------------------------------------------------------- C. Le noyau sur des graphes écrits à la main (satisfaction, K des tests)
% gr/2 : le graphe/2 de tests/plunit/test_noyau.pl (qualificatifs par défaut : positive, affirmée, représentée, de l'auteur), recopié
gr(Fs, G) :-
    findall(A, ( member(F, Fs), ident(F, A) ), As),
    findall(Q, ( member(A, As), member(Q, [polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs), ident(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0), sort(Ps0, Ps),
    append([[texte("x"), doc(fr, inconnu)], Fs, Qs, Ps], G).
ident(entite(A, _, _), A). ident(nom(A, _, _, _), A). ident(propriete(A, _, _, _), A).
ident(evenement(A, _, _), A). ident(relation(A, _, _, _, _), A).
statut(G, F, St) :- catch(( adaptation_04:satisfaire(connaissances_gen, G, requete(q, F), resultat(St, _, _)) ), E, St = erreur(E)).
s(Id, Objet, G, F, Att) :- statut(G, F, St), dire(Id, Objet, St, Att).
certif(G, F, R) :- statut(G, F, St), ( memberchk(St, [etablie, etablie_sous_hypotheses]) -> R = certifiee ; R = non_certifiee(St) ).

cas_noyau :-
    Qs = et([type(v(x),roi), nom(v(y),['S']), meme(v(x),v(y))]),
    F  = et([type(v(x),roi), nom(v(x),['S'])]),
    % le jumeau : une coréférence et une distinction établie entre les deux porteurs
    gr([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, s, p_3), coref(e1, e2), distinct(e1, e2)], Gj),
    s(c1, 'S-2 jumeau : Q_s', Gj, Qs, contradictoire),
    s(c2, 'S-2 jumeau : F', Gj, F, etablie),
    % deux noms dans la classe, que K documente comme deux individus (X, Z dans connaissances_gen)
    Qx = et([type(v(x),roi), nom(v(y),['X']), meme(v(x),v(y))]), Fx = et([type(v(x),roi), nom(v(x),['X'])]),
    gr([entite(e1, roi, p_1), nom(n1, e1, x, p_2), entite(e2, homme, p_3), nom(n2, e2, z, p_4), coref(e1, e2)], Gd),
    s(c3, 'deux noms documentés distincts dans la classe : Q_s', Gd, Qx, contradictoire),
    s(c4, 'deux noms documentés distincts dans la classe : F', Gd, Fx, etablie),
    % S-4 : deux classes distinguées, l'une typée, l'autre nommée
    gr([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, s, p_3), distinct(e1, e2)], Gs),
    s(c5, 'S-4 : Q_s (réfutation locale par le meme)', Gs, Qs, ecartee),
    s(c6, 'S-4 : F (aucune substitution, ni écartée ni certifiée)', Gs, F, inconnue),
    % sans distinction : mêmes conclusions (S-3)
    gr([entite(e1, roi, p_1), entite(e2, homme, p_2), nom(n1, e2, s, p_3), coref(e1, e2)], Gc),
    s(c7, 'S-3 sans distinction : Q_s', Gc, Qs, etablie),
    s(c8, 'S-3 sans distinction : F', Gc, F, etablie),
    % C23 : une chaîne de meme et un distincts à ses extrémités
    Q23 = et([type(v(a),t), type(v(b),t), type(v(c),t), meme(v(a),v(b)), meme(v(b),v(c)), distincts(v(a),v(c))]),
    gr([entite(e1, t, p_1), entite(e2, t, p_2), entite(e3, t, p_3), coref(e1, e2), coref(e2, e3), distinct(e1, e3)], G23),
    certif(G23, Q23, R23), dire(c9, 'C23 distincts : chaîne coréférente avec distinction interne', R23, non_certifiee(contradictoire)),
    gr([entite(e1, t, p_1), entite(e2, t, p_2), entite(e3, t, p_3), coref(e1, e2), coref(e2, e3)], G23b),
    certif(G23b, Q23, R23b), dire(c10, 'C23 distincts : une seule classe, sans distinction', R23b, non_certifiee(inconnue)),
    gr([entite(e1, t, p_1), entite(e2, t, p_2), entite(e3, t, p_3), distinct(e1, e3)], G23c),
    certif(G23c, Q23, R23c), dire(c11, 'C23 distincts : trois classes', R23c, non_certifiee(inconnue)),
    Qn = et([type(v(a),t), type(v(b),t), meme(v(a),v(b)), nombre(v(a),2), nombre(v(b),3)]),
    gr([entite(e1, t, p_1), entite(e2, t, p_2), coref(e1, e2), nombre(e1, 2), nombre(e2, 3)], Gn),
    certif(Gn, Qn, Rn), dire(c12, 'C23 nombre : deux nombres dans la classe', Rn, non_certifiee(contradictoire)),
    gr([entite(e1, t, p_1), entite(e2, t, p_2), nombre(e1, 2), nombre(e2, 3)], Gn2),
    certif(Gn2, Qn, Rn2), dire(c13, 'C23 nombre : deux classes', Rn2, non_certifiee(inconnue)).


% ---------------------------------------------------------------- A bis. Formes nouvelles (contre-revue v3), attendues dans le domaine
cas_nouveaux :-
    % n1 : énumération, conjoint rattaché au premier terme (forme de F020 sans « Gabriel ») : le guide lit trois référents
    dm1(n1, 'énumération « Marie, l\'ange et le roi Achaz », conj sur I : ange = Marie (fausse identité)', fr,
        et([nom(v(e_1_1),['MARIE']), type(v(e_1_4),ange), type(v(e_1_7),roi), nom(v(e_1_8),['ACHAZ']),
            meme(v(e_1_1),v(e_1_4)), meme(v(e_1_7),v(e_1_8))]),
        [m(1,'Marie','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,'l\'','DET',4,det), m(4,ange,'NOUN',1,appos),
         m(5,et,'CCONJ',7,cc), m(6,le,'DET',7,det), m(7,roi,'NOUN',1,conj), m(8,'Achaz','PROPN',7,appos)], e_1_1, e_1_4, hors),
    dm1(n1b, 'même ligne, seconde paire (roi, Achaz) : correcte', fr,
        et([nom(v(e_1_1),['MARIE']), type(v(e_1_4),ange), type(v(e_1_7),roi), nom(v(e_1_8),['ACHAZ']),
            meme(v(e_1_1),v(e_1_4)), meme(v(e_1_7),v(e_1_8))]),
        [m(1,'Marie','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,'l\'','DET',4,det), m(4,ange,'NOUN',1,appos),
         m(5,et,'CCONJ',7,cc), m(6,le,'DET',7,det), m(7,roi,'NOUN',1,conj), m(8,'Achaz','PROPN',7,appos)], e_1_7, e_1_8, dans),
    % n2 : la même forme en anglais
    dm1(n2, 'énumération « Tobias, the angel and the dog », conj sur I : angel = Tobias', en,
        et([nom(v(e_1_1),['TOBIAS']), type(v(e_1_4),angel), type(v(e_1_7),dog), meme(v(e_1_1),v(e_1_4))]),
        [m(1,'Tobias','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,the,'DET',4,det), m(4,angel,'NOUN',1,appos),
         m(5,and,'CCONJ',7,cc), m(6,the,'DET',7,det), m(7,dog,'NOUN',1,conj)], e_1_1, e_1_4, hors),
    % n3 : « Judith, sa servante et la tête d'Holopherne »
    dm1(n3, 'énumération « Judith, sa servante et la tête d\'Holopherne », conj sur I : servante = Judith', fr,
        et([nom(v(e_1_1),['JUDITH']), type(v(e_1_4),servante), type(v(e_1_7),tête), nom(v(e_1_9),['HOLOPHERNE']),
            relation(v(e_1_7),de,v(e_1_9)), meme(v(e_1_1),v(e_1_4)), distincts(v(e_1_1),v(e_1_9))]),
        [m(1,'Judith','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,sa,'DET',4,det), m(4,servante,'NOUN',1,appos),
         m(5,et,'CCONJ',7,cc), m(6,la,'DET',7,det), m(7,tête,'NOUN',1,conj), m(8,'d\'','ADP',9,case),
         m(9,'Holopherne','PROPN',7,nmod)], e_1_1, e_1_4, hors),
    % n4 : frontière de proposition (forme de F418, type dans L_êtres, sans abréviation)
    dm1(n4, 'frontière de proposition « pour convaincre le roi, Daniel, à genoux, prie » : roi = Daniel', fr,
        et([type(v(e_1_4),roi), nom(v(e_1_6),['DANIEL']), evenement(v(v_1_2),convaincre), evenement(v(v_1_10),prier),
            role(v(v_1_2),patient,v(e_1_4)), meme(v(e_1_4),v(e_1_6))]),
        [m(1,pour,'ADP',2,mark), m(2,convaincre,'VERB',10,advcl), m(3,le,'DET',4,det), m(4,roi,'NOUN',2,obj),
         m(5,',','PUNCT',6,punct), m(6,'Daniel','PROPN',4,appos), m(7,',','PUNCT',10,punct), m(8,à,'ADP',9,case),
         m(9,genoux,'NOUN',10,obl), m(10,prie,'VERB',0,root)], e_1_4, e_1_6, hors),
    % n5 : rattachement contigu au complément (forme de F174, type dans L_êtres, fin du libellé)
    dm1(n5, 'contigu « Naaman et le serviteur du prophète Guéhazi » : prophète = Guéhazi (lecture à juger)', fr,
        et([nom(v(e_1_1),['NAAMAN']), type(v(e_1_4),serviteur), type(v(e_1_6),prophète), nom(v(e_1_7),['GUEHAZI']),
            relation(v(e_1_4),de,v(e_1_6)), meme(v(e_1_6),v(e_1_7))]),
        [m(1,'Naaman','PROPN',0,root), m(2,et,'CCONJ',4,cc), m(3,le,'DET',4,det), m(4,serviteur,'NOUN',1,conj),
         m(5,du,'ADP',6,case), m(6,prophète,'NOUN',4,nmod), m(7,'Guéhazi','PROPN',6,appos)], e_1_6, e_1_7, hors),
    % n6 : la forme a1 avec un complément non génitif (« beside »)
    dm1(n6, 'ponctué, X complément non génitif « the woman beside the king, Bathsheba, intercedes » : king = Bathsheba', en,
        et([type(v(e_1_2),woman), type(v(e_1_5),king), nom(v(e_1_7),['BATHSHEBA']), evenement(v(v_1_9),intercede),
            role(v(v_1_9),agent,v(e_1_2)), relation(v(e_1_2),beside,v(e_1_5)), meme(v(e_1_5),v(e_1_7))]),
        [m(1,the,'DET',2,det), m(2,woman,'NOUN',9,nsubj), m(3,beside,'ADP',5,case), m(4,the,'DET',5,det),
         m(5,king,'NOUN',2,nmod), m(6,',','PUNCT',7,punct), m(7,'Bathsheba','PROPN',5,appos), m(8,',','PUNCT',7,punct),
         m(9,intercedes,'VERB',0,root)], e_1_5, e_1_7, hors).

cas_comparateur_v3 :-
    Fm = et([type(v(m),mere), type(v(r),roi), nom(v(r),['B']), relation(v(m),de,v(r))]),
    Phim = et([type(v(m),mere), nom(v(m),['B']), type(v(r),roi), relation(v(m),de,v(r))]),
    c(b3, 'b3 (inchangé) : F face à Φ, nom sur le vrai porteur : incomparables', Fm, Phim, incomparables),
    Fe = et([nom(v(m),['M']), type(v(m),ange), type(v(r),roi), nom(v(r),['A'])]),
    c(b7, 'n1 : F face à Φ énumération sans distincts : F incluse stricte (renforcement sans note)', Fe,
      et([nom(v(m),['M']), type(v(a),ange), type(v(r),roi), nom(v(r),['A'])]), incluse),
    c(b8, 'n1 : F face à Φ énumération avec distincts(Marie, ange) : incomparables', Fe,
      et([nom(v(m),['M']), type(v(a),ange), type(v(r),roi), nom(v(r),['A']), distincts(v(m),v(a))]), incomparables).

main :- cas_d_m1, cas_nouveaux, cas_comparateur_v3.
