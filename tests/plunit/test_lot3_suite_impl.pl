/*  Les tests d'IMPLÉMENTATION de la suite du lot 3 : C22 genitif_de_nom_d_action(N, X), C23 suffisante_insatisfiable(X, Y), L3-14 (identite_hors_domaine /
    renforcement_non_inscrit pour les paires communes, domaine D de PREUVE_VARIANTES_VIRGULE.md § 3, resserré par CE-1, CE-3 et CE-4) et la fusion M1
    (fusion_apposition.pl ; SPEC_FUSION_M1.md v4, gelée, D_M1 = m0 à m18).

    Les valeurs attendues viennent des spécifications (SPEC_LOT3_DETECTEURS.md § 7, PREUVE_VARIANTES_VIRGULE.md § 9.2, SPEC_FUSION_M1.md § 2.3, § 4 et v1 § 2.5), des
    attendus de contre_exemples/cm_v4.pl (écrits avant l'exécution de l'oracle) et des fichiers de mesure (cstar_marques.tsv, c23.tsv, paires_D_M1.tsv, lignes_m1_statut.tsv).
    Aucun attendu n'est tiré d'une sortie du code.

    GROUPES
      domaine_m1      D_M1 (m0 à m18) sur des lectures écrites à la main : les 15 formes de cm_v4.pl (a1 à a8, n1, n1b, n2 à n6), n40, les conditions nommées, les N de la
                      spécification (N9 à N17), L_êtres (m14), m1 (préfixe e), m15 (traits lus), la lecture absente (hors domaine).
      fusion          la transformation (SPEC_FUSION_M1.md § 2.2, § 2.3) sur des formules : les exemples P1 (71K421 fr) et P2 (73F21461 en), l'ordre conservé, les doublons, les
                      `et` imbriqués, le report des atomes, la note, deux paires disjointes (P9), l'erreur d'une fusion mal formée.
      ligne           corriger_appositions/2 sur des lignes synthétiques : statut, raisons (P-7), Q_n intacte, famille recalculée, idempotence (L-4), une erreur de D_M1 ne fusionne pas.
      c23             C1 à C6 (SPEC_FUSION_M1.md § 3, § 4.3) : chaîne de meme, nombre, ou, ordre du libellé ; P-7 et statut par corriger_lot3_suite/2.
      l3_14           le domaine D (d1 à d12, CE-1, CE-3, CE-4) : P5 à P8, N6 à N14 de PREUVE_VARIANTES_VIRGULE.md § 9.2, sur des lectures écrites à la main.
      c22             C22 : une base calculée sur les ressources (pas de repli : une ressource absente est une erreur), les têtes marquées et non marquées, les prépositions, P-7.
      reel            (OEDIPAMAAS_BASE, un index produit avec la suite) les lignes citées par les spécifications.
      index_suite     OEDIPAMAAS_INDEX_AVANT_SUITE = un requetes_index.pl produit AVANT la suite (index du lot 3) : contre l'index de OEDIPAMAAS_BASE (« après »), les invariants, les
                      comptes, la fusion de référence, fusion_declaree (v1 § 2.5 (iii) et (iv)) et, si les chemins sont donnés, les oracles (OEDIPAMAAS_C23_TSV,
                      OEDIPAMAAS_PAIRES_M1_TSV, OEDIPAMAAS_LIGNES_M1_TSV, OEDIPAMAAS_CSTAR_MARQUES + OEDIPAMAAS_INDEX_LOT2).
      reprise_l3_19   D5 (preposition_introuvable), D6 (du, des, d'), D3 (garde K-7), N2 (une décision par paire), K-10 (aucune fusion sur une erreur de D_M1 ; une compilee ne porte aucune erreur de
                      détecteur), C9 sur la forme quotient (C9F-1 à C9F-7, SPEC_FUSION_M1.md v4.2 § 2.10), L-16 (les raisons d'un aspect nomment des variables de Q_s).
      reprise_base    (avec la base) N1 : les drapeaux de cstar_drapeaux/5 contre cstar_base.pl, drapeau par drapeau (OEDIPAMAAS_CSTAR_BASE) ; C22 sur du, des, d' avec C* inchangé.
      reprise_index   (avec l'index d'après et celui d'avant) C9F-1 à C9F-6 sur les lignes réelles, les comptes, K-10, L-16 sur toutes les lignes.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fusion_apposition', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- if(\+ getenv('OEDIPAMAAS_BASE', _)).
:- dynamic libelles_lus:partie/7.
:- initialization(format(user_error, "test_lot3_suite_impl : OEDIPAMAAS_BASE absente : les groupes sur lignes réelles et C22 sont SAUTÉS~n", [])).
:- endif.
:- dynamic base_chargee/0.

sans_base :- \+ getenv('OEDIPAMAAS_BASE', _).

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    directory_file_path(B, 'requetes_index.pl', I), exists_file(I),
    !.

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
        directory_file_path(Base, 'requetes_index.pl', Ix), load_files(Ix, [silent(true)]),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

ligne_reelle(N, L, compilation(N, L, T, S, Ne, St, Rs, Fa)) :-
    requetes_index:requete_compilee(N, L, T, S, Ne, St, Rs, Fa), !.

% --- les lectures écrites à la main --------------------------------------------------------------------------------------------------------------------------------------
% m(K, Forme, Etiquette, Tete, Relation) ; p(...) : VerbForm=Part ; pl(...) : Number=Plur ; le lemme est la forme
mot_de_lecture(m(K, F, U, H, D), mot(K, F, F, U, [], H, D, 0, 0)).
mot_de_lecture(p(K, F, U, H, D), mot(K, F, F, U, ['VerbForm'='Part'], H, D, 0, 0)).
mot_de_lecture(pl(K, F, U, H, D), mot(K, F, F, U, ['Number'='Plur'], H, D, 0, 0)).
lecture([Ms0], [phrase(Ms)]) :- is_list(Ms0), !, maplist(mot_de_lecture, Ms0, Ms).
lecture(Ms0, [phrase(Ms)]) :- maplist(mot_de_lecture, Ms0, Ms).

% une ligne synthétique (sans base) : la lecture est posée dans libelles_lus:partie/7 ; la lecture corrigée n'a aucun verbe (WordNet est absent)
pose_lecture(N, L, Ms0) :-
    retractall(libelles_lus:partie(N, L, _, _, _, _, _)),
    lecture(Ms0, Ph),
    assertz(libelles_lus:partie(N, L, 1, propre, 'texte', [], Ph)).

% Q_n de la ligne : N0, la nécessaire que calcule requetes_iconclass:necessaire/2 sur les conjoints de F
necessaire_n0(N, F, requete(N, Fn)) :- ( F = et(Cs) -> true ; Cs = [F] ), requetes_iconclass:necessaire(Cs, Fn).

compilation_de(N, L, F, St, Rs, compilation(N, L, scene, requete(N, F), Ne, St, Rs, scene/1/[[meme]])) :- necessaire_n0(N, F, Ne).

% ================================================================================================================================
% D_M1 (m0 à m18) : cm_v4.pl (a1 à a8, n1, n1b, n2 à n6) ; attendus écrits avant l'exécution de l'oracle
% ================================================================================================================================

% cas_dm1(Id, Langue, Q_s, Mots, A, B, Attendu), transcrit de contre_exemples/cm_v4.pl (cas_d_m1 et cas_nouveaux)
cas_dm1(a1, fr,
    et([type(v(e_1_2),mère),type(v(e_1_4),roi),nom(v(e_1_6),['BETHSABEE']),evenement(v(v_1_7),intercéder),role(v(v_1_7),agent,v(e_1_2)),relation(v(e_1_2),de,v(e_1_4)),meme(v(e_1_4),v(e_1_6))]),
    [m(1,la,'DET',2,det),m(2,mère,'NOUN',7,nsubj),m(3,du,'ADP',4,case),m(4,roi,'NOUN',2,nmod),m(5,',','PUNCT',6,punct),m(6,'Bethsabée','PROPN',4,appos),m(7,intercède,'VERB',0,root)],
    e_1_4, e_1_6, hors).
cas_dm1(a2, fr,
    et([type(v(e_1_2),chef),type(v(e_1_5),armée),nom(v(e_1_6),['PIKOL']),evenement(v(v_1_7),arriver),role(v(v_1_7),agent,v(e_1_2)),relation(v(e_1_2),de,v(e_1_5)),meme(v(e_1_5),v(e_1_6))]),
    [m(1,le,'DET',2,det),m(2,chef,'NOUN',7,nsubj),m(3,de,'ADP',5,case),m(4,son,'DET',5,det),m(5,armée,'NOUN',2,nmod),m(6,'Pikol','PROPN',5,appos),m(7,arrive,'VERB',0,root)],
    e_1_5, e_1_6, hors).
cas_dm1(a3, fr,
    et([type(v(e_1_6),coursier),nom(v(e_1_1),['HERCULE']),nom(v(e_1_3),['AREION']),nom(v(e_1_10),['ELIS']),propriete(v(e_1_6),ailé),evenement(v(v_1_2),monter),evenement(v(v_1_9),saccager),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_9),agent,v(e_1_1)),role(v(v_1_9),patient,v(e_1_10)),meme(v(e_1_1),v(e_1_6)),distincts(v(e_1_1),v(e_1_3))]),
    [m(1,'Hercule','PROPN',9,nsubj),p(2,montant,'VERB',1,acl),m(3,'Aréion','PROPN',2,xcomp),m(4,',','PUNCT',6,punct),m(5,le,'DET',6,det),m(6,coursier,'NOUN',1,appos),m(7,ailé,'ADJ',6,amod),m(8,',','PUNCT',6,punct),m(9,saccage,'VERB',0,root),m(10,'Élis','PROPN',9,obj)],
    e_1_1, e_1_6, hors).
cas_dm1(a4, fr,
    et([nom(v(e_1_1),['JUDITH']),type(v(e_1_4),tête),nom(v(e_1_6),['HOLOPHERNE']),relation(v(e_1_4),de,v(e_1_6)),meme(v(e_1_1),v(e_1_4)),distincts(v(e_1_1),v(e_1_6))]),
    [m(1,'Judith','PROPN',0,root),m(2,',','PUNCT',4,punct),m(3,la,'DET',4,det),m(4,tête,'NOUN',1,appos),m(5,'d\'','ADP',6,case),m(6,'Holopherne','PROPN',4,nmod)],
    e_1_1, e_1_4, hors).
cas_dm1(a5, fr,
    et([nom(v(e_1_1),['HOPHNI']),nom(v(e_1_3),['PINHAS']),type(v(e_1_6),fils),nom(v(e_1_8),['ELI']),type(v(e_1_12),arche),relation(v(e_1_6),de,v(e_1_8)),evenement(v(v_1_10),transporter),role(v(v_1_10),agent,v(e_1_1)),role(v(v_1_10),patient,v(e_1_12)),meme(v(e_1_1),v(e_1_6)),distincts(v(e_1_1),v(e_1_3)),distincts(v(e_1_1),v(e_1_8)),distincts(v(e_1_3),v(e_1_8))]),
    [m(1,'Hophni','PROPN',10,nsubj),m(2,et,'CCONJ',3,cc),m(3,'Pinhas','PROPN',1,conj),m(4,',','PUNCT',6,punct),m(5,les,'DET',6,det),pl(6,fils,'NOUN',1,appos),m(7,'d\'','ADP',8,case),m(8,'Éli','PROPN',6,nmod),m(9,',','PUNCT',6,punct),m(10,transportent,'VERB',0,root),m(11,'l\'','DET',12,det),m(12,arche,'NOUN',10,obj)],
    e_1_1, e_1_6, hors).
cas_dm1(a6, en,
    et([type(v(e_1_3),return),nom(v(e_1_1),['NEHEMIAH']),nom(v(e_1_5),['JERUSALEM']),nom(v(e_1_7),['NEHEMIAH']),relation(v(e_1_3),of,v(e_1_1)),relation(v(e_1_3),to,v(e_1_5)),meme(v(e_1_3),v(e_1_7))]),
    [m(1,'Nehemiah','PROPN',3,'nmod:poss'),m(2,'\'s','PART',1,case),m(3,return,'NOUN',0,root),m(4,to,'ADP',5,case),m(5,'Jerusalem','PROPN',3,nmod),m(6,':','PUNCT',7,punct),m(7,'Nehemiah','PROPN',3,appos),m(8,'1','NUM',7,nummod)],
    e_1_3, e_1_7, hors).
cas_dm1(a7, en,
    et([type(v(e_1_3),return),nom(v(e_1_1),['NEHEMIAH']),nom(v(e_1_5),['JERUSALEM']),nom(v(e_1_7),['NEHEMIAH']),relation(v(e_1_3),of,v(e_1_1)),relation(v(e_1_3),to,v(e_1_5)),meme(v(e_1_3),v(e_1_7))]),
    [m(1,'Nehemiah','PROPN',3,'nmod:poss'),m(2,'\'s','PART',1,case),m(3,return,'NOUN',0,root),m(4,to,'ADP',5,case),m(5,'Jerusalem','PROPN',3,nmod),m(6,'(','PUNCT',7,punct),m(7,'Nehemiah','PROPN',3,appos),m(8,'1','NUM',7,dep)],
    e_1_3, e_1_7, hors).
cas_dm1(a8, fr,
    et([nom(v(e_1_1),['PIERRE']),type(v(e_1_4),soldat),type(v(e_1_7),servante),meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Pierre','PROPN',0,root),m(2,',','PUNCT',4,punct),m(3,un,'DET',4,det),m(4,soldat,'NOUN',1,appos),m(5,et,'CCONJ',7,cc),m(6,une,'DET',7,det),m(7,servante,'NOUN',4,conj)],
    e_1_1, e_1_4, hors).
cas_dm1(n1, fr,
    et([nom(v(e_1_1),['MARIE']),type(v(e_1_4),ange),type(v(e_1_7),roi),nom(v(e_1_8),['ACHAZ']),meme(v(e_1_1),v(e_1_4)),meme(v(e_1_7),v(e_1_8))]),
    [m(1,'Marie','PROPN',0,root),m(2,',','PUNCT',4,punct),m(3,'l\'','DET',4,det),m(4,ange,'NOUN',1,appos),m(5,et,'CCONJ',7,cc),m(6,le,'DET',7,det),m(7,roi,'NOUN',1,conj),m(8,'Achaz','PROPN',7,appos)],
    e_1_1, e_1_4, hors).
cas_dm1(n1b, fr,
    et([nom(v(e_1_1),['MARIE']),type(v(e_1_4),ange),type(v(e_1_7),roi),nom(v(e_1_8),['ACHAZ']),meme(v(e_1_1),v(e_1_4)),meme(v(e_1_7),v(e_1_8))]),
    [m(1,'Marie','PROPN',0,root),m(2,',','PUNCT',4,punct),m(3,'l\'','DET',4,det),m(4,ange,'NOUN',1,appos),m(5,et,'CCONJ',7,cc),m(6,le,'DET',7,det),m(7,roi,'NOUN',1,conj),m(8,'Achaz','PROPN',7,appos)],
    e_1_7, e_1_8, dans).
cas_dm1(n2, en,
    et([nom(v(e_1_1),['TOBIAS']),type(v(e_1_4),angel),type(v(e_1_7),dog),meme(v(e_1_1),v(e_1_4))]),
    [m(1,'Tobias','PROPN',0,root),m(2,',','PUNCT',4,punct),m(3,the,'DET',4,det),m(4,angel,'NOUN',1,appos),m(5,and,'CCONJ',7,cc),m(6,the,'DET',7,det),m(7,dog,'NOUN',1,conj)],
    e_1_1, e_1_4, hors).
cas_dm1(n3, fr,
    et([nom(v(e_1_1),['JUDITH']),type(v(e_1_4),servante),type(v(e_1_7),tête),nom(v(e_1_9),['HOLOPHERNE']),relation(v(e_1_7),de,v(e_1_9)),meme(v(e_1_1),v(e_1_4)),distincts(v(e_1_1),v(e_1_9))]),
    [m(1,'Judith','PROPN',0,root),m(2,',','PUNCT',4,punct),m(3,sa,'DET',4,det),m(4,servante,'NOUN',1,appos),m(5,et,'CCONJ',7,cc),m(6,la,'DET',7,det),m(7,tête,'NOUN',1,conj),m(8,'d\'','ADP',9,case),m(9,'Holopherne','PROPN',7,nmod)],
    e_1_1, e_1_4, hors).
cas_dm1(n4, fr,
    et([type(v(e_1_4),roi),nom(v(e_1_6),['DANIEL']),evenement(v(v_1_2),convaincre),evenement(v(v_1_10),prier),role(v(v_1_2),patient,v(e_1_4)),meme(v(e_1_4),v(e_1_6))]),
    [m(1,pour,'ADP',2,mark),m(2,convaincre,'VERB',10,advcl),m(3,le,'DET',4,det),m(4,roi,'NOUN',2,obj),m(5,',','PUNCT',6,punct),m(6,'Daniel','PROPN',4,appos),m(7,',','PUNCT',10,punct),m(8,à,'ADP',9,case),m(9,genoux,'NOUN',10,obl),m(10,prie,'VERB',0,root)],
    e_1_4, e_1_6, hors).
cas_dm1(n5, fr,
    et([nom(v(e_1_1),['NAAMAN']),type(v(e_1_4),serviteur),type(v(e_1_6),prophète),nom(v(e_1_7),['GUEHAZI']),relation(v(e_1_4),de,v(e_1_6)),meme(v(e_1_6),v(e_1_7))]),
    [m(1,'Naaman','PROPN',0,root),m(2,et,'CCONJ',4,cc),m(3,le,'DET',4,det),m(4,serviteur,'NOUN',1,conj),m(5,du,'ADP',6,case),m(6,prophète,'NOUN',4,nmod),m(7,'Guéhazi','PROPN',6,appos)],
    e_1_6, e_1_7, hors).
cas_dm1(n6, en,
    et([type(v(e_1_2),woman),type(v(e_1_5),king),nom(v(e_1_7),['BATHSHEBA']),evenement(v(v_1_9),intercede),role(v(v_1_9),agent,v(e_1_2)),relation(v(e_1_2),beside,v(e_1_5)),meme(v(e_1_5),v(e_1_7))]),
    [m(1,the,'DET',2,det),m(2,woman,'NOUN',9,nsubj),m(3,beside,'ADP',5,case),m(4,the,'DET',5,det),m(5,king,'NOUN',2,nmod),m(6,',','PUNCT',7,punct),m(7,'Bathsheba','PROPN',5,appos),m(8,',','PUNCT',7,punct),m(9,intercedes,'VERB',0,root)],
    e_1_5, e_1_7, hors).

% la condition nommée par le tableau de SPEC_FUSION_M1.md § 4.2 (N30, N31, N32, N39, N41, N42, N43, N44) : elle figure parmi les conditions en échec
condition_attendue(a1, m12_genitif_ponctue).          % N30
condition_attendue(a4, m14_etre).                     % N31
condition_attendue(a5, m11_nom_entre).                % N32
condition_attendue(n1, m13_suite).                    % N39 : m13 (b)
condition_attendue(n1, m16_enumeration).              % N39
condition_attendue(n3, m13_suite).                    % N41
condition_attendue(n3, m16_enumeration).              % N41
condition_attendue(n4, m17_frontiere).                % N42
condition_attendue(n5, m18_complement_contigu).       % N43
condition_attendue(n6, m17_frontiere).                % N44

echecs_de(Id, Echecs) :-
    cas_dm1(Id, L, Qs, Ms, A, B, _),
    lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(Qs, [], L, Ph, A, B, _, _, Echecs).

% --- aides communes (hors des groupes) : la substitution simultanée de toutes les notes d'une ligne (SPEC_FUSION_M1.md v4.1 § 2.9 (a))
renomme(T, R, G, T2) :- ( T == v(R) -> T2 = v(G) ; compound(T) -> T =.. [Fo|As], maplist(renomme_de(R, G), As, Bs), T2 =.. [Fo|Bs] ; T2 = T ).
renomme_de(R, G, A, B) :- renomme(A, R, G, B).
renomme_toutes(Notes, D0, D) :- foldl(renomme_note, Notes, D0, D).
renomme_note(apposition_fusionnee(G, R, _), D0, D) :- renomme(D0, R, G, D).

:- begin_tests(domaine_m1).

test(les_quinze_formes_de_cm_v4) :-
    findall(Id-Obt-Att, ( cas_dm1(Id, _, _, _, _, _, Att), echecs_de(Id, E), ( E == [] -> Obt = dans ; Obt = hors ) ), Rs),
    length(Rs, N), assertion(N == 15),
    forall(member(Id-Obt-Att, Rs), assertion(Id-Obt == Id-Att)).

test(les_conditions_nommees_par_la_specification) :-
    forall(condition_attendue(Id, C), ( echecs_de(Id, E), assertion(Id-C-E == Id-C-E), assertion(memberchk(C, E)) )).

test(n40_virgule_avant_et_la_paire_roi_achaz_reste_dans) :-       % m16 seule ; la paire (roi, Achaz) reste dans (contre_exemples/n40.out)
    lecture([m(1,'Marie','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,'l\'','DET',4,det), m(4,ange,'NOUN',1,appos),
             m(5,',','PUNCT',8,punct), m(6,et,'CCONJ',8,cc), m(7,le,'DET',8,det), m(8,roi,'NOUN',1,conj), m(9,'Achaz','PROPN',8,appos)], Ph),
    Qs = et([nom(v(e_1_1),['MARIE']), type(v(e_1_4),ange), type(v(e_1_8),roi), nom(v(e_1_9),['ACHAZ']), meme(v(e_1_1),v(e_1_4)), meme(v(e_1_8),v(e_1_9))]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, e_1_1, e_1_4, _, _, E1),
    assertion(E1 == [m16_enumeration]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, e_1_8, e_1_9, _, _, E2),
    assertion(E2 == []).

test(x_et_y_dans_l_ordre_du_libelle) :-            % A et B donnés à l'envers : X est le terme de rang le plus petit
    cas_dm1(n1b, L, Qs, Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(Qs, [], L, Ph, B, A, X, Y, E),
    assertion(E == []), assertion(X-Y == A-B).

% m1 : positions e_P_I dans la même phrase, à des rangs distincts ; le préfixe e seulement (une variable d'événement v_P_I n'est pas une paire M1) ; sinon X et Y dans l'ordre des arguments
test(m1_variables_d_aspect_et_d_evenement) :-
    lecture([m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos)], Ph),
    Qs = et([nom(v(a1_e_1_1),['PIERRE']), type(v(a1_e_1_4),saint), meme(v(a1_e_1_1),v(a1_e_1_4))]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, a1_e_1_1, a1_e_1_4, X, Y, E),
    assertion(memberchk(m1_positions, E)), assertion(X-Y == a1_e_1_1-a1_e_1_4),         % N13 : X et Y dans l'ordre des arguments
    Qv = et([nom(v(v_1_1),['PIERRE']), type(v(e_1_4),saint), meme(v(v_1_1),v(e_1_4))]),
    fusion_apposition:echecs_d_m1(Qv, [], fr, Ph, v_1_1, e_1_4, _, _, Ev),
    assertion(memberchk(m1_positions, Ev)).

test(m2_chaine_de_meme) :-                            % N14 : meme(a, b), meme(b, c)
    lecture([m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,le,'DET',4,det), m(4,saint,'NOUN',1,appos), m(5,',','PUNCT',7,punct), m(6,le,'DET',7,det), m(7,apôtre,'NOUN',4,appos)], Ph),
    Qs = et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),saint), type(v(e_1_7),apôtre), meme(v(e_1_1),v(e_1_4)), meme(v(e_1_4),v(e_1_7))]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, e_1_1, e_1_4, _, _, E),
    assertion(memberchk(m2_unicite, E)).

test(m3_un_ou_dans_la_suffisante) :-                  % N15
    cas_dm1(n1b, L, et(As), Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(et([ou([propriete(v(e_1_1), x), propriete(v(e_1_1), y)])|As]), [], L, Ph, A, B, _, _, E),
    assertion(memberchk(m3_conjonctive, E)).

test(m4_le_cote_nom_porte_aussi_un_type) :-           % N16
    lecture([m(1,le,'DET',2,det), m(2,roi,'NOUN',0,root), m(3,',','PUNCT',5,punct), m(4,'Saint','PROPN',5,flat), m(5,'Pierre','PROPN',2,appos)], Ph),
    Qs = et([type(v(e_1_2),roi), type(v(e_1_5),apôtre), nom(v(e_1_5),['PIERRE']), meme(v(e_1_2),v(e_1_5))]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, e_1_2, e_1_5, _, _, E),
    assertion(memberchk(m4_sortes, E)).

test(m4_un_nombre_sur_l_un_des_termes) :-
    cas_dm1(n1b, L, et(As), Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(et([nombre(v(e_1_7), 2)|As]), [], L, Ph, A, B, _, _, E),
    assertion(memberchk(m4_nombre, E)).

test(m5_relation_ou_distincts_entre_les_deux_termes) :-            % N17
    cas_dm1(n1b, L, et(As), Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(et([relation(v(e_1_7), de, v(e_1_8))|As]), [], L, Ph, A, B, _, _, E1),
    assertion(memberchk(m5_compatibles, E1)),
    fusion_apposition:echecs_d_m1(et([distincts(v(e_1_8), v(e_1_7))|As]), [], L, Ph, A, B, _, _, E2),
    assertion(memberchk(m5_compatibles, E2)).

test(m6_copule_sans_apposition) :-                    % N12 : « la figure est un saint »
    lecture([m(1,la,'DET',2,det), m(2,figure,'NOUN',5,nsubj), m(3,est,'AUX',5,cop), m(4,un,'DET',5,det), m(5,saint,'NOUN',0,root)], Ph),
    Qs = et([type(v(e_1_2),figure), type(v(e_1_5),saint), meme(v(e_1_2),v(e_1_5))]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, e_1_2, e_1_5, _, _, E),
    assertion(memberchk(m6_apposition, E)).

test(m8_les_dependants_de_j) :-                       % N9 : « Pierre, les mains liées » (liées : amod, VerbForm=Part) ; N7 et N8 : un compound avec case
    lecture([m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',4,punct), m(3,les,'DET',4,det), m(4,mains,'NOUN',1,appos), p(5,liées,'ADJ',4,amod)], Ph),
    Qs = et([nom(v(e_1_1),['PIERRE']), type(v(e_1_4),main), meme(v(e_1_1),v(e_1_4))]),
    fusion_apposition:echecs_d_m1(Qs, [], fr, Ph, e_1_1, e_1_4, _, _, E),
    assertion(memberchk(m8_second_terme, E)),
    lecture([m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',5,punct), m(3,une,'DET',5,det), m(4,corde,'NOUN',5,compound), m(5,cou,'NOUN',1,appos), m(6,au,'ADP',4,case)], Ph2),
    Q2 = et([nom(v(e_1_1),['PIERRE']), type(v(e_1_5),cou), meme(v(e_1_1),v(e_1_5))]),
    fusion_apposition:echecs_d_m1(Q2, [], fr, Ph2, e_1_1, e_1_5, _, _, E2),         % N7 et N8 : un compound qui a lui-même un dépendant case (CE-4)
    assertion(memberchk(m8_second_terme, E2)).

test(m9_la_langue) :-
    cas_dm1(n1b, _, Qs, Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(Qs, [], de, Ph, A, B, _, _, E),
    assertion(memberchk(m9_langue, E)).

test(m0_gerondif_reecrit) :-                         % N29 : une ligne qui porte gerondif_reecrit(_, _)
    cas_dm1(n1b, L, Qs, Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(Qs, [gerondif_reecrit(a, b)], L, Ph, A, B, _, _, E),
    assertion(memberchk(m0_gerondif_reecrit, E)).

test(m14_etre_la_liste_fermee) :-                    % N31 : « tête » n'est pas dans L_êtres ; roi, king, enfant le sont
    assertion(fusion_apposition:etre(roi)), assertion(fusion_apposition:etre(king)), assertion(fusion_apposition:etre(enfant)),
    assertion(\+ fusion_apposition:etre('tête')), assertion(\+ fusion_apposition:etre(armée)), assertion(\+ fusion_apposition:etre(prophétie)).

test(m15_nombre_pluriel_lu_dans_les_traits) :-       % a5 : fils (Number=Plur) ; un singulier au même endroit n'échoue pas m15
    cas_dm1(a5, L, Qs, Ms, A, B, _), lecture(Ms, Ph),
    fusion_apposition:echecs_d_m1(Qs, [], L, Ph, A, B, _, _, E), assertion(memberchk(m15_pluriel, E)),
    cas_dm1(n1b, L2, Qs2, Ms2, A2, B2, _), lecture(Ms2, Ph2),
    fusion_apposition:echecs_d_m1(Qs2, [], L2, Ph2, A2, B2, _, _, E2), assertion(\+ memberchk(m15_pluriel, E2)).

test(lecture_absente_hors_du_domaine) :-             % une condition non établie est fausse : la paire est hors du domaine
    cas_dm1(n1b, L, Qs, _, A, B, _),
    fusion_apposition:echecs_d_m1(Qs, [], L, [], A, B, _, _, E),
    assertion(E \== []).

test(determinisme) :-
    cas_dm1(n1b, L, Qs, Ms, A, B, _), lecture(Ms, Ph),
    findall(E, fusion_apposition:echecs_d_m1(Qs, [], L, Ph, A, B, _, _, E), Es),
    assertion(Es == [[]]).

:- end_tests(domaine_m1).

% ================================================================================================================================
% La fusion (SPEC_FUSION_M1.md § 2.2, § 2.3)
% ================================================================================================================================

% 71K421 fr, « le roi Salmanasar assiège Samarie » : la suffisante d'avant la fusion, la suffisante et la note du § 2.3
q_71k421_avant(et([type(v(e_1_2),roi), nom(v(e_1_3),['SALMANASAR']), nom(v(e_1_5),['SAMARIE']), evenement(v(v_1_4),assiéger),
                   role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_5)), meme(v(e_1_2),v(e_1_3)), distincts(v(e_1_3),v(e_1_5))])).
q_71k421_apres(et([type(v(e_1_2),roi), nom(v(e_1_2),['SALMANASAR']), nom(v(e_1_5),['SAMARIE']), evenement(v(v_1_4),assiéger),
                   role(v(v_1_4),agent,v(e_1_2)), role(v(v_1_4),patient,v(e_1_5)), distincts(v(e_1_2),v(e_1_5))])).
% 73F21461 en, « Rhoda, the maidservant, recognizes Peter » : G = e_1_4 (maidservant), R = e_1_1
q_73f21461_avant(et([type(v(e_1_4),maidservant), nom(v(e_1_1),['RHODA']), nom(v(e_1_7),['PETER']), evenement(v(v_1_6),recognize),
                     role(v(v_1_6),agent,v(e_1_1)), role(v(v_1_6),patient,v(e_1_7)), meme(v(e_1_1),v(e_1_4)), distincts(v(e_1_1),v(e_1_7))])).
q_73f21461_apres(et([type(v(e_1_4),maidservant), nom(v(e_1_4),['RHODA']), nom(v(e_1_7),['PETER']), evenement(v(v_1_6),recognize),
                     role(v(v_1_6),agent,v(e_1_4)), role(v(v_1_6),patient,v(e_1_7)), distincts(v(e_1_4),v(e_1_7))])).

:- begin_tests(fusion).

test(p1_71k421_fr) :-
    q_71k421_avant(Q0), q_71k421_apres(Att),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_2-e_1_3], Q, Notes),
    assertion(Q == Att),
    assertion(Notes == [apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['SALMANASAR']), distincts(v(e_1_3),v(e_1_5))])]).

test(p1_la_paire_donnee_dans_l_autre_sens_donne_le_meme_resultat) :-       % G est le côté qui porte le type, quel que soit l'ordre des arguments
    q_71k421_avant(Q0), q_71k421_apres(Att),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_3-e_1_2], Q, Notes),
    assertion(Q == Att), assertion(Notes = [apposition_fusionnee(e_1_2, e_1_3, _)]).

test(p2_73f21461_en_un_role_et_un_distincts_reportes) :-
    q_73f21461_avant(Q0), q_73f21461_apres(Att),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_1-e_1_4], Q, Notes),
    assertion(Q == Att),
    assertion(Notes == [apposition_fusionnee(e_1_4, e_1_1, [nom(v(e_1_1),['RHODA']), role(v(v_1_6),agent,v(e_1_1)), distincts(v(e_1_1),v(e_1_7))])]).

test(p3_92l32_amalthea_la_transformation_seule) :-          % illustration du § 2.3 (hors D_M1 en v4 par m15, mais la transformation reste celle-ci)
    Q0 = et([type(v(e_1_3),nymph), nom(v(e_1_5),['AMALTHEA']), propriete(v(e_1_3),single), propriete(v(e_1_3),name), meme(v(e_1_3),v(e_1_5))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_3-e_1_5], Q, [apposition_fusionnee(G, R, _)]),
    assertion(Q == et([type(v(e_1_3),nymph), nom(v(e_1_3),['AMALTHEA']), propriete(v(e_1_3),single), propriete(v(e_1_3),name)])),
    assertion(G-R == e_1_3-e_1_5).

test(p4_11i62_aaron_la_transformation_seule) :-
    Q0 = et([type(v(e_1_3),patron), type(v(e_1_5),intercesseur), nom(v(e_1_1),['AARON']), relation(v(e_1_1),en,v(e_1_3)), meme(v(e_1_1),v(e_1_5))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_1-e_1_5], Q, [apposition_fusionnee(G, R, _)]),
    assertion(Q == et([type(v(e_1_3),patron), type(v(e_1_5),intercesseur), nom(v(e_1_5),['AARON']), relation(v(e_1_5),en,v(e_1_3))])),
    assertion(G-R == e_1_5-e_1_1).

test(p6_distincts_reportes_jamais_reflexifs) :-          % 94R21 en : G = e_1_3, R = e_1_6 ; les deux distincts deviennent distincts(e_1_1, e_1_3) et distincts(e_1_12, e_1_3)
    Q0 = et([nom(v(e_1_1),['LEUCIPPUS']), type(v(e_1_3),daughter), nom(v(e_1_6),['LEUCIPPIDES']), type(v(e_1_12),x), meme(v(e_1_3),v(e_1_6)),
             distincts(v(e_1_1),v(e_1_6)), distincts(v(e_1_12),v(e_1_6))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_3-e_1_6], Q, [apposition_fusionnee(e_1_3, e_1_6, Ds)]),
    Q = et(As),
    assertion(memberchk(distincts(v(e_1_1),v(e_1_3)), As)), assertion(memberchk(distincts(v(e_1_12),v(e_1_3)), As)),
    assertion(\+ ( member(distincts(v(A), v(A)), As) )), assertion(length(Ds, 3)).

test(p9_deux_paires_disjointes_deux_notes_et_meme_suffisante_quel_que_soit_l_ordre) :-
    Q0 = et([type(v(e_1_1),roi), nom(v(e_1_2),['A']), type(v(e_1_4),reine), nom(v(e_1_5),['B']), meme(v(e_1_1),v(e_1_2)), meme(v(e_1_4),v(e_1_5)), distincts(v(e_1_2),v(e_1_5))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_1-e_1_2, e_1_4-e_1_5], Q1, N1),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_4-e_1_5, e_1_1-e_1_2], Q2, N2),
    assertion(Q1 == Q2), assertion(length(N1, 2)), assertion(length(N2, 2)),
    assertion(Q1 == et([type(v(e_1_1),roi), nom(v(e_1_1),['A']), type(v(e_1_4),reine), nom(v(e_1_4),['B']), distincts(v(e_1_1),v(e_1_4))])).

test(v4_1_les_notes_d_une_ligne_a_plusieurs_paires_sont_calculees_sur_la_q_s_d_origine_et_ne_dependent_pas_de_l_ordre) :-
    Q0 = et([type(v(e_1_1),roi), nom(v(e_1_2),['A']), type(v(e_1_4),reine), nom(v(e_1_5),['B']), meme(v(e_1_1),v(e_1_2)), meme(v(e_1_4),v(e_1_5)),
             distincts(v(e_1_2),v(e_1_5)), propriete(v(e_1_5),p)]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_1-e_1_2, e_1_4-e_1_5], Q1, N1),
    fusion_apposition:fusion_de_la_suffisante(Q0, [e_1_4-e_1_5, e_1_1-e_1_2], Q2, N2),
    assertion(Q1 == Q2),
    % Deplaces lue sur Q0 : le distincts commun garde les DEUX variables retirées, quel que soit l'ordre de fusion
    assertion(N1 == [apposition_fusionnee(e_1_1, e_1_2, [nom(v(e_1_2),['A']), distincts(v(e_1_2),v(e_1_5))]),
                     apposition_fusionnee(e_1_4, e_1_5, [nom(v(e_1_5),['B']), distincts(v(e_1_2),v(e_1_5)), propriete(v(e_1_5),p)])]),
    msort(N1, S1), msort(N2, S2), assertion(S1 == S2),
    % la condition (iii) sous la substitution simultanée : chaque atome de Deplaces, R_i renommé en G_i pour TOUTES les notes, est un conjoint de Q_s
    Q1 = et(As),
    forall(( member(apposition_fusionnee(_, _, Ds), N1), member(D, Ds) ),
           ( renomme_toutes(N1, D, D1), assertion(memberchk(D1, As)) )).

test(les_doublons_d_un_meme_et_sont_retires_le_premier_est_garde_l_ordre_est_conserve) :-
    Q0 = et([type(v(g),roi), nom(v(r),['A']), role(v(v_1_9),agent,v(g)), role(v(v_1_9),agent,v(r)), propriete(v(g),p), meme(v(g),v(r))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [g-r], Q, _),
    assertion(Q == et([type(v(g),roi), nom(v(g),['A']), role(v(v_1_9),agent,v(g)), propriete(v(g),p)])).

test(les_et_imbriques_sont_conserves_et_dedoublonnes_chacun) :-
    Q0 = et([et([type(v(g),roi), nom(v(r),['A']), nom(v(g),['A'])]), et([propriete(v(r),x), propriete(v(g),x)]), meme(v(g),v(r))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [g-r], Q, _),
    assertion(Q == et([et([type(v(g),roi), nom(v(g),['A'])]), et([propriete(v(g),x)])])).

test(la_recursion_ne_traverse_que_les_et_un_ou_n_est_ni_aplati_ni_dedoublonne) :-
    Q0 = et([type(v(g),roi), nom(v(r),['A']), ou([et([propriete(v(g),x), propriete(v(r),x)]), propriete(v(r),y)]), meme(v(g),v(r))]),
    fusion_apposition:fusion_de_la_suffisante(Q0, [g-r], Q, _),
    assertion(Q == et([type(v(g),roi), nom(v(g),['A']), ou([et([propriete(v(g),x), propriete(v(g),x)]), propriete(v(g),y)])])).

test(une_suffisante_de_la_forme_et_unique_conjoint_apres_fusion_est_mal_formee_donc_une_erreur_levee) :-
    compilation_synthetique_mal_formee(C, Paires),
    catch(( fusion_apposition:fusionner_paires(C, Paires, _, _), Res = rien ), error(Err, _), Res = erreur(Err)),
    assertion(Res = erreur(fusion_apposition(_, _))).

% une compilation dont la fusion donne un et vide : meme(a, b) seul
compilation_synthetique_mal_formee(compilation('X', fr, scene, requete('X', et([meme(v(e_1_1), v(e_1_2))])), aucune, partielle, [], f), [e_1_1-e_1_2]).

test(la_famille_est_recalculee_et_ne_contient_plus_meme) :-
    q_71k421_avant(Q0), q_71k421_apres(Att),
    necessaire_n0('71K421', Q0, Ne),
    C0 = compilation('71K421', fr, scene, requete('71K421', Q0), Ne, compilee, [], scene/1/[[distincts,evenement,meme,nom,role,type]]),
    fusion_apposition:fusionner_paires(C0, [e_1_2-e_1_3], C, _),
    C = compilation(_, _, T, requete(_, F), Ne1, St, Rs, Fa),
    assertion(F == Att), assertion(Ne1 == Ne), assertion(T == scene), assertion(St == compilee),
    requetes_iconclass:famille(scene, Att, FaAtt),
    assertion(Fa == FaAtt), assertion(Fa == scene/1/[[distincts,evenement,nom,role,type]]),
    assertion(Rs = [apposition_fusionnee(e_1_2, e_1_3, _)]).

:- end_tests(fusion).

% ================================================================================================================================
% corriger_appositions/2 sur des lignes synthétiques (sans base : la lecture est posée à la main)
% ================================================================================================================================

% « le roi Salmanasar » : X = roi (e_1_2), Y = Salmanasar (e_1_3), forme contiguë, apposition ; dans D_M1
ms_roi_salmanasar([m(1,le,'DET',2,det), m(2,roi,'NOUN',0,root), m(3,'Salmanasar','PROPN',2,appos)]).
q_roi_salmanasar(et([type(v(e_1_2),roi), nom(v(e_1_3),['SALMANASAR']), meme(v(e_1_2),v(e_1_3))])).
% « le chat Salmanasar » : chat n'est pas dans L_êtres (m14) : hors de D_M1
ms_chat_salmanasar([m(1,le,'DET',2,det), m(2,chat,'NOUN',0,root), m(3,'Salmanasar','PROPN',2,appos)]).
q_chat_salmanasar(et([type(v(e_1_2),chat), nom(v(e_1_3),['SALMANASAR']), meme(v(e_1_2),v(e_1_3))])).

prepare_lignes :-
    ms_roi_salmanasar(M1), pose_lecture('LS1', fr, M1),
    ms_chat_salmanasar(M2), pose_lecture('LS2', fr, M2).

:- begin_tests(ligne, [condition(sans_base), setup(prepare_lignes)]).

test(dans_d_m1_compilee_reste_compilee_fusionnee_avec_note_sans_renforcee) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation('LS1', fr, scene, requete('LS1', F), Ne, St, Rs, Fa),
    assertion(F == et([type(v(e_1_2),roi), nom(v(e_1_2),['SALMANASAR'])])),
    C0 = compilation(_, _, _, _, Ne0, _, _, _), assertion(Ne == Ne0),                  % Nec jamais touchée
    assertion(St == compilee),
    assertion(Rs == [apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['SALMANASAR'])])]),
    assertion(\+ memberchk(renforcee(_), Rs)),
    assertion(Fa == scene/1/[[nom,type]]).

test(hors_d_m1_compilee_devient_partielle_q_s_et_nec_intactes) :-      % m14 : chat n'est pas un être
    q_chat_salmanasar(Q), compilation_de('LS2', fr, Q, compilee, [recuperee(l11_x)], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation('LS2', fr, T, S, Ne, St, Rs, Fa),
    C0 = compilation(_, _, T0, S0, Ne0, _, _, Fa0),
    assertion(S == S0), assertion(Ne == Ne0), assertion(T == T0), assertion(Fa == Fa0),
    assertion(St == partielle),
    assertion(Rs == [identite_hors_domaine(e_1_2, e_1_3)]),                              % la note recuperee(_) est retirée avec le statut compilee
    assertion(\+ memberchk(apposition_fusionnee(_, _, _), Rs)).

test(p7_une_ligne_partielle_recoit_la_raison_sans_changer_de_statut_et_une_non_prise_en_charge_aussi) :-       % N18, P-7
    q_chat_salmanasar(Q),
    compilation_de('LS2', fr, Q, partielle, [non_couvert(x)], C1),
    compilation_de('LS2', fr, Q, non_prise_en_charge, [construction_negative(x)], C2),
    fusion_apposition:corriger_appositions([C1, C2], [D1, D2]),
    D1 = compilation(_, _, _, _, _, St1, Rs1, _), D2 = compilation(_, _, _, _, _, St2, Rs2, _),
    assertion(St1 == partielle), assertion(Rs1 == [non_couvert(x), identite_hors_domaine(e_1_2, e_1_3)]),
    assertion(St2 == non_prise_en_charge), assertion(Rs2 == [construction_negative(x), identite_hors_domaine(e_1_2, e_1_3)]).

test(une_partielle_dans_d_m1_est_fusionnee_et_reste_partielle) :-       % P5 : fusionnée et partielle ; les raisons d'avant sont inchangées
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, partielle, [genitif_de_nom_d_action(e_1_2, e_1_4)], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation(_, _, _, requete(_, F), _, St, Rs, _),
    assertion(F == et([type(v(e_1_2),roi), nom(v(e_1_2),['SALMANASAR'])])),
    assertion(St == partielle),
    assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4), apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['SALMANASAR'])])]).

test(les_lignes_sans_suffisante_ou_invalides_sont_rendues_telles_quelles) :-
    C1 = compilation('LS1', fr, rubrique, aucune, aucune, non_prise_en_charge, [type(rubrique)], rubrique-aucune),
    q_roi_salmanasar(Q), C2 = compilation('LS1', fr, scene, requete('LS1', Q), aucune, invalide, [mal_formee([x])], f),
    fusion_apposition:corriger_appositions([C1, C2], Cs), assertion(Cs == [C1, C2]).

test(une_ligne_sans_paire_m1_est_rendue_telle_quelle) :-
    C0 = compilation('LS1', fr, scene, requete('LS1', et([type(v(e_1_2),roi), type(v(e_1_3),reine)])), aucune, compilee, [], f),
    fusion_apposition:corriger_appositions([C0], [C]), assertion(C == C0).

test(l4_idempotence_au_niveau_de_la_compilation) :-
    q_roi_salmanasar(Q1), compilation_de('LS1', fr, Q1, compilee, [], A0),
    q_chat_salmanasar(Q2), compilation_de('LS2', fr, Q2, compilee, [], B0),
    fusion_apposition:corriger_appositions([A0, B0], Cs1),
    fusion_apposition:corriger_appositions(Cs1, Cs2),
    assertion(Cs1 == Cs2).

test(la_lecture_absente_met_la_paire_hors_du_domaine) :-               % une condition non établie est fausse : pas de fusion, la raison est posée
    q_roi_salmanasar(Q), compilation_de('ABSENTE', fr, Q, compilee, [], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation(_, _, _, S, _, St, Rs, _), C0 = compilation(_, _, _, S0, _, _, _, _),
    assertion(S == S0), assertion(St == partielle), assertion(Rs == [identite_hors_domaine(e_1_2, e_1_3)]).

test(une_erreur_de_d_m1_est_visible_sans_fusion_et_la_ligne_est_partielle) :-          % N34 : une lecture mal formée (phrase(foo)) fait lever D_M1
    retractall(libelles_lus:partie('LERR', fr, _, _, _, _, _)),
    assertz(libelles_lus:partie('LERR', fr, 1, propre, 'texte', [], [phrase(foo)])),
    q_roi_salmanasar(Q), compilation_de('LERR', fr, Q, compilee, [], C1),
    fusion_apposition:corriger_appositions([C1], [C]),
    C = compilation(_, _, _, S, Ne, St, Rs, Fa), C1 = compilation(_, _, _, S1, Ne1, _, _, Fa1),
    assertion(St == partielle), assertion(S == S1), assertion(Ne == Ne1), assertion(Fa == Fa1),
    assertion(\+ memberchk(apposition_fusionnee(_, _, _), Rs)), assertion(\+ memberchk(identite_hors_domaine(_, _), Rs)),
    assertion(Rs = [detecteur_en_erreur(d_m1, _)]).

test(la_fusion_est_deterministe_et_ne_laisse_aucun_point_de_choix) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [], C0),
    findall(C, fusion_apposition:corriger_appositions([C0], C), Cs), assertion(length(Cs, 1)).

:- end_tests(ligne).

% ================================================================================================================================
% C23 suffisante_insatisfiable(X, Y)
% ================================================================================================================================

c23(F, Rs) :- fidelite:suffisante_insatisfiable('N', fr, F, Rs).

:- begin_tests(c23).

test(c2_une_chaine_de_meme_et_un_distincts_aux_extremites) :-
    c23(et([type(v(e_1_1),t), type(v(e_1_3),t), type(v(e_1_5),t), meme(v(e_1_1),v(e_1_3)), meme(v(e_1_3),v(e_1_5)), distincts(v(e_1_1),v(e_1_5))]), Rs),
    assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_5)]).

test(x_et_y_dans_l_ordre_du_libelle) :-
    c23(et([meme(v(e_1_1),v(e_1_3)), distincts(v(e_1_3),v(e_1_1))]), Rs),
    assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_3)]).

test(distincts_d_une_variable_avec_elle_meme) :-
    c23(et([type(v(e_1_1),t), distincts(v(e_1_1),v(e_1_1))]), Rs),
    assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_1)]).

test(c3_deux_nombres_differents_sur_une_classe) :-
    c23(et([type(v(e_1_1),t), type(v(e_1_3),t), meme(v(e_1_1),v(e_1_3)), nombre(v(e_1_1),2), nombre(v(e_1_3),3)]), Rs),
    assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_3)]).

test(le_meme_nombre_sur_une_classe_n_est_pas_un_conflit) :-
    c23(et([meme(v(e_1_1),v(e_1_3)), nombre(v(e_1_1),2), nombre(v(e_1_3),2)]), Rs), assertion(Rs == []).

test(c4_meme_et_distincts_dans_une_seule_alternative_d_un_ou) :-
    c23(et([type(v(e_1_1),t), ou([et([meme(v(e_1_1),v(e_1_3)), distincts(v(e_1_1),v(e_1_3))]), type(v(e_1_3),u)])]), Rs),
    assertion(Rs == []),
    c23(et([meme(v(e_1_1),v(e_1_3)), ou([distincts(v(e_1_1),v(e_1_3)), type(v(e_1_3),u)])]), Rs2),
    assertion(Rs2 == []).

test(c5_distincts_sans_chaine) :-
    c23(et([type(v(e_1_1),t), type(v(e_1_3),t), type(v(e_1_5),t), meme(v(e_1_1),v(e_1_3)), distincts(v(e_1_1),v(e_1_5))]), Rs),
    assertion(Rs == []).

test(c6_12i6_en_un_ou_ailleurs_une_chaine_de_tete) :-
    c23(et([type(v(e_1_1),t), type(v(e_1_3),t), type(v(e_1_5),t), meme(v(e_1_1),v(e_1_3)), meme(v(e_1_3),v(e_1_5)), distincts(v(e_1_1),v(e_1_5)),
            ou([propriete(v(e_1_1),a), propriete(v(e_1_1),b)])]), Rs),
    assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_5)]).

test(les_et_imbriques_sont_de_tete) :-
    c23(et([et([meme(v(e_1_1),v(e_1_3))]), et([et([distincts(v(e_1_1),v(e_1_3))])])]), Rs),
    assertion(Rs == [suffisante_insatisfiable(e_1_1, e_1_3)]).

test(pas_de_non_dans_la_tete_un_non_n_est_pas_un_conjoint) :-
    c23(et([meme(v(e_1_1),v(e_1_3)), non(distincts(v(e_1_1),v(e_1_3)))]), Rs), assertion(Rs == []).

test(sans_conflit_aucune_raison_et_determinisme) :-
    c23(et([type(v(e_1_1),t), type(v(e_1_3),u), distincts(v(e_1_1),v(e_1_3))]), Rs0), assertion(Rs0 == []),
    findall(R, c23(et([meme(v(e_1_1),v(e_1_3)), distincts(v(e_1_1),v(e_1_3))]), R), Rs), assertion(Rs == [[suffisante_insatisfiable(e_1_1, e_1_3)]]).

test(p7_statut_par_la_ligne_compilee_partielle_non_prise_en_charge, [condition(sans_base)]) :-
    F = et([meme(v(e_1_1),v(e_1_3)), distincts(v(e_1_1),v(e_1_3))]),      % sans type : ce n'est pas une paire commune (L3-14 ne s'y applique pas)
    mk('C23A', compilee, [], F, C1), mk('C23B', partielle, [x], F, C2), mk('C23C', non_prise_en_charge, [y], F, C3), mk('C23D', invalide, [z], F, C4),
    fidelite:corriger_lot3_suite([C1, C2, C3, C4], [D1, D2, D3, D4]),
    R = suffisante_insatisfiable(e_1_1, e_1_3),
    D1 = compilation(_, _, _, S1, Ne1, St1, Rs1, Fa1), C1 = compilation(_, _, _, S01, Ne01, _, _, Fa01),
    assertion(St1 == partielle), assertion(memberchk(R, Rs1)), assertion(S1 == S01), assertion(Ne1 == Ne01), assertion(Fa1 == Fa01),
    D2 = compilation(_, _, _, _, _, St2, Rs2, _), assertion(St2 == partielle), assertion(Rs2 == [x, R]),
    D3 = compilation(_, _, _, _, _, St3, Rs3, _), assertion(St3 == non_prise_en_charge), assertion(Rs3 == [y, R]),
    assertion(D4 == C4).
mk(N, St, Rs, F, compilation(N, fr, scene, requete(N, F), aucune, St, Rs, scene/1/[[distincts,meme,type]])).

:- end_tests(c23).

% ================================================================================================================================
% L3-14 : le domaine D de la règle variantes_virgule (PREUVE_VARIANTES_VIRGULE.md § 3, § 9.2)
% ================================================================================================================================

% une ligne de F-34 : lecture posée, Q_n = N0 (CE-1)
ligne_d(N, L, Ms, F, C) :- pose_lecture(N, L, Ms), compilation_de(N, L, F, compilee, [], C).

decision_de(C, Dans, Hors, Rs) :- fidelite:decision_variantes_virgule(C, Dans, Hors, Rs).

:- begin_tests(l3_14, [condition(sans_base)]).

% P6 « long métrage, grand film » : un adjectif simple sur X est admis par d6
test(p6_adjectif_simple_sur_x) :-
    ligne_d('D6', fr, [m(1,long,'ADJ',2,amod), m(2,'métrage','NOUN',0,root), m(3,',','PUNCT',5,punct), m(4,grand,'ADJ',5,amod), m(5,film,'NOUN',2,appos)],
            et([type(v(e_1_2),'métrage'), propriete(v(e_1_2),long), type(v(e_1_5),film), propriete(v(e_1_5),grand), meme(v(e_1_2),v(e_1_5))]), C),
    decision_de(C, Dans, Hors, Rs),
    assertion(Dans == [e_1_2-e_1_5]), assertion(Hors == []), assertion(Rs == [renforcement_non_inscrit(variantes_virgule)]).

% P8 « poignard, un couteau », X racine : les mots entre la virgule et Y sont des dépendants de Y (d4)
test(p8_x_racine_les_mots_entre_la_virgule_et_y_dependent_de_y) :-
    ligne_d('D8', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)],
            et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]), C),
    decision_de(C, Dans, _, Rs), assertion(Dans == [e_1_1-e_1_4]), assertion(Rs == [renforcement_non_inscrit(variantes_virgule)]).

% P5 « héroïnes, personnages féminins des origines de Rome » : le génitif par le déterminant « des », sans case, est admis par d7
test(p5_genitif_par_le_determinant_des) :-
    ligne_d('D5', fr, [m(1,'héroïnes','NOUN',0,root), m(2,',','PUNCT',3,punct), m(3,personnages,'NOUN',1,appos), m(4,'féminins','ADJ',3,amod), m(5,des,'DET',6,det),
                       m(6,origines,'NOUN',3,nmod), m(7,de,'ADP',8,case), m(8,'Rome','PROPN',6,nmod)],
            et([type(v(e_1_1),'héroïne'), type(v(e_1_3),personnage), propriete(v(e_1_3),'féminin'), type(v(e_1_6),origine), nom(v(e_1_8),['ROME']),
                relation(v(e_1_3),de,v(e_1_6)), relation(v(e_1_6),de,v(e_1_8)), meme(v(e_1_1),v(e_1_3))]), C),
    decision_de(C, Dans, Hors, Rs), assertion(Dans == [e_1_1-e_1_3]), assertion(Hors == []), assertion(Rs == [renforcement_non_inscrit(variantes_virgule)]).

% P7 « souffrance, mésaventures d'Anne, soeur de Didon » : l'apposition à nom propre (M1) est dans le sous-arbre de Y, elle n'empêche pas D
test(p7_l_apposition_a_nom_propre_dans_le_sous_arbre_de_y) :-
    ligne_d('D7', fr, [m(1,souffrance,'NOUN',0,root), m(2,',','PUNCT',3,punct), m(3,'mésaventures','NOUN',1,appos), m(4,'d\'','ADP',5,case), m(5,'Anne','PROPN',3,nmod),
                       m(6,',','PUNCT',7,punct), m(7,soeur,'NOUN',5,appos), m(8,de,'ADP',9,case), m(9,'Didon','PROPN',7,nmod)],
            et([type(v(e_1_1),souffrance), type(v(e_1_3),'mésaventure'), nom(v(e_1_5),['ANNE']), type(v(e_1_7),soeur), nom(v(e_1_9),['DIDON']),
                relation(v(e_1_3),de,v(e_1_5)), relation(v(e_1_7),de,v(e_1_9)), meme(v(e_1_1),v(e_1_3)), meme(v(e_1_5),v(e_1_7))]), C),
    decision_de(C, Dans, Hors, Rs),
    assertion(Dans == [e_1_1-e_1_3]), assertion(Hors == []),                         % la paire (Anne, soeur) est M1 : elle n'est pas commune, elle ne figure ni dans Dans ni dans Hors
    assertion(Rs == [renforcement_non_inscrit(variantes_virgule)]).

% N6 d3 « la figure est un saint » (copule) : une coréférence sans appos
test(n6_d3_copule) :-
    ligne_d('D9', fr, [m(1,la,'DET',2,det), m(2,figure,'NOUN',5,nsubj), m(3,est,'AUX',5,cop), m(4,un,'DET',5,det), m(5,saint,'NOUN',0,root)],
            et([type(v(e_1_2),figure), type(v(e_1_5),saint), meme(v(e_1_2),v(e_1_5))]), C),
    decision_de(C, Dans, Hors, Rs), assertion(Dans == []), assertion(Hors == [e_1_2-e_1_5]), assertion(Rs == [identite_hors_domaine(e_1_2, e_1_5)]).

% N7 d7 « les anges, des harpes à la main » : un nmod nominal non génitif sur Y
test(n7_d7_un_nmod_non_genitif_sur_y) :-
    ligne_d('D10', fr, [m(1,les,'DET',2,det), m(2,anges,'NOUN',0,root), m(3,',','PUNCT',5,punct), m(4,des,'DET',5,det), m(5,harpes,'NOUN',2,appos),
                        m(6,'à','ADP',8,case), m(7,la,'DET',8,det), m(8,main,'NOUN',5,nmod)],
            et([type(v(e_1_2),ange), type(v(e_1_5),harpe), type(v(e_1_8),main), relation(v(e_1_5),'à',v(e_1_8)), meme(v(e_1_2),v(e_1_5))]), C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_2-e_1_5]).

% N8 d7 « un homme, les mains liées » : un participe sur Y
test(n8_d7_un_participe_sur_y) :-
    ligne_d('D11', fr, [m(1,un,'DET',2,det), m(2,homme,'NOUN',0,root), m(3,',','PUNCT',5,punct), m(4,les,'DET',5,det), m(5,mains,'NOUN',2,appos), p(6,'liées','ADJ',5,amod)],
            et([type(v(e_1_2),homme), type(v(e_1_5),main), meme(v(e_1_2),v(e_1_5))]), C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_2-e_1_5]).

% N9 d6 « wedding trip, honeymoon » (forme française, sans WordNet) : un compound sur X
test(n9_d6_un_compound_sur_x) :-
    ligne_d('D12', fr, [m(1,noces,'NOUN',2,compound), m(2,voyage,'NOUN',0,root), m(3,',','PUNCT',4,punct), m(4,lune,'NOUN',2,appos)],     % la lecture anglaise interrogerait WordNet
            et([type(v(e_1_2),voyage), type(v(e_1_4),lune), meme(v(e_1_2),v(e_1_4))]), C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_2-e_1_4]).

% CE-3 : un dépendant de X (autre que Y) n'a pour dépendants que des ponctuations ; CE-4 : idem pour un dépendant det, nummod, compound, flat ou punct de Y
test(ce3_un_adjectif_de_x_qui_a_un_dependant) :-
    ligne_d('D13', fr, [m(1,'très','ADV',2,advmod), m(2,long,'ADJ',3,amod), m(3,'métrage','NOUN',0,root), m(4,',','PUNCT',6,punct), m(5,grand,'ADJ',6,amod), m(6,film,'NOUN',3,appos)],
            et([type(v(e_1_3),'métrage'), type(v(e_1_6),film), meme(v(e_1_3),v(e_1_6))]), C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_3-e_1_6]).
test(ce4_un_determinant_de_y_qui_a_un_dependant) :-
    ligne_d('D14', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos), m(5,'quasi','ADV',3,advmod)],
            et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]), C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_1-e_1_4]).

% N10 d1 et d12 : une paire sur des variables d'aspect (a1_e_1_2)
test(n10_d1_d12_variables_d_aspect) :-
    ligne_d('D15', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)],
            et([type(v(a1_e_1_1),poignard), type(v(a1_e_1_4),couteau), meme(v(a1_e_1_1),v(a1_e_1_4))]), C),
    decision_de(C, Dans, Hors, Rs), assertion(Dans == []), assertion(Hors == [a1_e_1_1-a1_e_1_4]), assertion(Rs == [identite_hors_domaine(a1_e_1_1, a1_e_1_4)]).

% N11 d10 : une ligne de D qui porte limite_necessaire(_) est hors de D ; CE-1 : Q_n différente de N0
test(n11_d10_limite_necessaire_et_ce1_q_n_differente_de_n0) :-
    Ms = [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)],
    F = et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]),
    ligne_d('D16', fr, Ms, F, compilation(N, L, T, S, Ne, St, _, Fa)),
    decision_de(compilation(N, L, T, S, Ne, St, [limite_necessaire(x)], Fa), Dans, Hors, _),
    assertion(Dans == []), assertion(Hors == [e_1_1-e_1_4]),
    decision_de(compilation(N, L, T, S, requete(N, type(v(e_1_1), poignard)), St, [], Fa), Dans2, Hors2, _),
    assertion(Dans2 == []), assertion(Hors2 == [e_1_1-e_1_4]).

% N12 d11 : une requête de type classe est hors de D
test(n12_d11_type_classe) :-
    ligne_d('D17', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)],
            et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]), compilation(N, L, _, S, Ne, St, Rs, Fa)),
    decision_de(compilation(N, L, classe, S, Ne, St, Rs, Fa), Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_1-e_1_4]).

% d9 : la langue est fr ou en
test(d9_une_autre_langue_est_hors_de_d) :-
    ligne_d('D18', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)],
            et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]), compilation(N, _, T, S, Ne, St, Rs, Fa)),
    decision_de(compilation(N, de, T, S, Ne, St, Rs, Fa), Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_1-e_1_4]).

% d2 (N5) : deux meme sur X : deux raisons, aucune paire dans D
test(n5_d2_deux_meme_sur_x_deux_raisons) :-
    ligne_d('D19', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos), m(5,',','PUNCT',7,punct), m(6,un,'DET',7,det), m(7,glaive,'NOUN',1,appos)],
            et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), type(v(e_1_7),glaive), meme(v(e_1_1),v(e_1_4)), meme(v(e_1_1),v(e_1_7))]), C),
    decision_de(C, Dans, Hors, Rs), assertion(Dans == []), assertion(Hors == [e_1_1-e_1_4, e_1_1-e_1_7]),
    assertion(Rs == [identite_hors_domaine(e_1_1, e_1_4), identite_hors_domaine(e_1_1, e_1_7)]).

% d5 : X n'est pas la racine
test(d5_x_n_est_pas_la_racine) :-
    ligne_d('D20', fr, [m(1,voit,'VERB',0,root), m(2,le,'DET',3,det), m(3,poignard,'NOUN',1,obj), m(4,',','PUNCT',6,punct), m(5,un,'DET',6,det), m(6,couteau,'NOUN',3,appos)],
            et([type(v(e_1_3),poignard), type(v(e_1_6),couteau), meme(v(e_1_3),v(e_1_6))]), C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_3-e_1_6]).

% N13 M1 : « St Pierre, apôtre » (nom d'un côté) : ni note ni raison (une paire M1 n'est pas une paire commune)
test(n13_une_paire_m1_ni_note_ni_raison) :-
    ligne_d('D21', fr, [m(1,'Pierre','PROPN',0,root), m(2,',','PUNCT',3,punct), m(3,'apôtre','NOUN',1,appos)],
            et([nom(v(e_1_1),['PIERRE']), type(v(e_1_3),'apôtre'), meme(v(e_1_1),v(e_1_3))]), C),
    decision_de(C, Dans, Hors, Rs), assertion(Dans == []), assertion(Hors == []), assertion(Rs == []),
    fidelite:paires_communes([nom(v(e_1_1),['PIERRE']), type(v(e_1_3),'apôtre'), meme(v(e_1_1),v(e_1_3))], Pc), assertion(Pc == []).

% N14 / R6 : une ligne de D qu'une correction C1 à C19 retient reste partielle, avec la raison de L3-14 ; la ligne compilee de D devient partielle (la règle n'est pas inscrite)
test(n14_la_ligne_de_d_devient_partielle_et_une_ligne_deja_partielle_garde_son_statut) :-
    Ms = [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)],
    F = et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]),
    ligne_d('D22', fr, Ms, F, C1), compilation_de('D22', fr, F, partielle, [non_couvert(x)], C2), compilation_de('D22', fr, F, non_prise_en_charge, [y], C3),
    fidelite:corriger_lot3_suite([C1, C2, C3], [D1, D2, D3]),
    D1 = compilation(_, _, _, S1, Ne1, St1, Rs1, Fa1), C1 = compilation(_, _, _, S01, Ne01, _, _, Fa01),
    assertion(St1 == partielle), assertion(Rs1 == [renforcement_non_inscrit(variantes_virgule)]), assertion(S1 == S01), assertion(Ne1 == Ne01), assertion(Fa1 == Fa01),
    D2 = compilation(_, _, _, _, _, St2, Rs2, _), assertion(St2 == partielle), assertion(Rs2 == [non_couvert(x), renforcement_non_inscrit(variantes_virgule)]),
    D3 = compilation(_, _, _, _, _, St3, Rs3, _), assertion(St3 == non_prise_en_charge), assertion(Rs3 == [y, renforcement_non_inscrit(variantes_virgule)]).

% une paire hors de D : partielle, identite_hors_domaine(X, Y), Q_s et Q_n inchangées, aucune note
test(une_paire_hors_de_d_donne_identite_hors_domaine_et_q_s_et_q_n_intactes) :-
    F = et([type(v(e_1_2),figure), type(v(e_1_5),saint), meme(v(e_1_2),v(e_1_5))]),
    ligne_d('D23', fr, [m(1,la,'DET',2,det), m(2,figure,'NOUN',5,nsubj), m(3,est,'AUX',5,cop), m(4,un,'DET',5,det), m(5,saint,'NOUN',0,root)], F, C0),
    fidelite:corriger_lot3_suite([C0], [C]),
    C = compilation(_, _, _, S, Ne, St, Rs, Fa), C0 = compilation(_, _, _, S0, Ne0, _, _, Fa0),
    assertion(S == S0), assertion(Ne == Ne0), assertion(Fa == Fa0), assertion(St == partielle), assertion(Rs == [identite_hors_domaine(e_1_2, e_1_5)]).

% la lecture absente : une condition non établie est fausse (hors de D) ; aucune erreur
test(la_lecture_absente_est_hors_de_d) :-
    compilation_de('SANSLECTURE', fr, et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]), compilee, [], C),
    decision_de(C, Dans, Hors, _), assertion(Dans == []), assertion(Hors == [e_1_1-e_1_4]).

test(determinisme_et_idempotence) :-
    F = et([type(v(e_1_1),poignard), type(v(e_1_4),couteau), meme(v(e_1_1),v(e_1_4))]),
    ligne_d('D24', fr, [m(1,poignard,'NOUN',0,root), m(2,',','PUNCT',4,punct), m(3,un,'DET',4,det), m(4,couteau,'NOUN',1,appos)], F, C),
    findall(D-H-R, decision_de(C, D, H, R), L1), assertion(length(L1, 1)),
    fidelite:corriger_lot3_suite([C], Cs1), fidelite:corriger_lot3_suite(Cs1, Cs2), assertion(Cs1 == Cs2).

:- end_tests(l3_14).

% ================================================================================================================================
% C22 genitif_de_nom_d_action(N, X) : la base de C* est calculée sur les ressources ; une ressource absente est une erreur
% ================================================================================================================================

:- begin_tests(c22_sans_ressources, [condition(sans_base)]).

test(sans_ressources_pas_de_repli_une_erreur_d_existence) :-
    catch(( fidelite:c22_ressources_accessibles, R = accessible ), error(existence_error(ressource, _), _), R = erreur),
    assertion(R == erreur).

test(une_tete_listee_comme_ajoutee_est_marquee_sans_ressource) :-       % cstar_ajoute/3 est lu avant les ressources
    assertion(fidelite:cstar_tete(en, prophecy)), assertion(fidelite:cstar_tete(fr, supplice)), assertion(fidelite:cstar_tete(fr, 'conquête')).

test(une_tete_exclue_n_est_jamais_marquee) :-
    assertion(\+ fidelite:cstar_tete(en, portrait)), assertion(\+ fidelite:cstar_tete(fr, 'armée')), assertion(\+ fidelite:cstar_tete(en, time)).

test(une_langue_autre_que_fr_en_n_a_aucune_tete_marquee) :-
    assertion(\+ fidelite:cstar_tete(de, destruction)).

:- end_tests(c22_sans_ressources).

mkc22(Tete, _Lang, Prep, F) :- F = et([type(v(e_1_2), Tete), type(v(e_1_4), x), relation(v(e_1_2), Prep, v(e_1_4))]).
c22(L, F, Rs) :- fidelite:genitif_de_nom_d_action('N', L, F, Rs).

:- begin_tests(c22, [condition(base_disponible), setup(charger_la_base)]).

test(les_ressources_sont_accessibles) :- assertion(fidelite:c22_ressources_accessibles).

test(en_noun_act_destruction_de) :-
    mkc22(destruction, en, of, F), c22(en, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(fr_suffixe_ation) :-
    mkc22('destruction', fr, de, F), c22(fr, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(en_gerondif_preaching) :-
    mkc22(preaching, en, of, F), c22(en, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(en_possessif_s) :-
    mkc22(baptism, en, '\'s', F), c22(en, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(ajoute_prophecy_en_et_supplice_fr) :-
    mkc22(prophecy, en, of, F1), c22(en, F1, R1), assertion(R1 == [genitif_de_nom_d_action(e_1_2, e_1_4)]),
    mkc22(supplice, fr, de, F2), c22(fr, F2, R2), assertion(R2 == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(une_tete_concrete_n_est_pas_marquee) :-
    mkc22(dog, en, of, F1), c22(en, F1, R1), assertion(R1 == []),               % ni noun.act, ni noun.event, ni noun.process (cat et chat, eux, ont un sens act : C* est large, cstar_base.pl)
    mkc22(roi, fr, de, F2), c22(fr, F2, R2), assertion(R2 == []).
test(une_tete_exclue_n_est_pas_marquee) :-
    mkc22(portrait, en, of, F1), c22(en, F1, R1), assertion(R1 == []),
    mkc22('armée', fr, de, F2), c22(fr, F2, R2), assertion(R2 == []).
test(une_autre_preposition_ne_donne_rien) :-
    mkc22(destruction, en, in, F1), c22(en, F1, R1), assertion(R1 == []),
    mkc22(destruction, fr, dans, F2), c22(fr, F2, R2), assertion(R2 == []).
test(la_casse_du_lemme_est_ignoree) :-
    mkc22('Destruction', en, of, F), c22(en, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(la_tete_doit_avoir_un_type_c_est_le_type_qui_compte) :-
    c22(fr, et([nom(v(e_1_2),['DESTRUCTION']), type(v(e_1_4),x), relation(v(e_1_2),de,v(e_1_4))]), Rs), assertion(Rs == []).
test(plusieurs_relations_une_raison_chacune_triees_et_sans_doublon) :-
    F = et([type(v(e_1_2),destruction), type(v(e_1_4),x), type(v(e_1_6),y), relation(v(e_1_2),de,v(e_1_6)), relation(v(e_1_2),de,v(e_1_4)), relation(v(e_1_2),de,v(e_1_4))]),
    c22(fr, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4), genitif_de_nom_d_action(e_1_2, e_1_6)]).
test(une_relation_sous_un_ou_ou_un_et_imbrique_est_vue) :-
    F = et([type(v(e_1_4),x), et([type(v(e_1_2),destruction), ou([relation(v(e_1_2),de,v(e_1_4)), propriete(v(e_1_4),a)])])]),
    c22(fr, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(statut_p7_et_q_s_intacte, [condition(sans_base)]) :-
    F = et([type(v(e_1_2),destruction), type(v(e_1_4),x), relation(v(e_1_2),de,v(e_1_4))]),
    mk('C22A', compilee, [], F, C1), mk('C22B', partielle, [x], F, C2), mk('C22C', non_prise_en_charge, [y], F, C3),
    fidelite:corriger_lot3_suite([C1, C2, C3], [D1, D2, D3]),
    R = genitif_de_nom_d_action(e_1_2, e_1_4),
    D1 = compilation(_, _, _, S1, Ne1, St1, Rs1, Fa1), C1 = compilation(_, _, _, S0, Ne0, _, _, Fa0),
    assertion(St1 == partielle), assertion(Rs1 == [R]), assertion(S1 == S0), assertion(Ne1 == Ne0), assertion(Fa1 == Fa0),
    D2 = compilation(_, _, _, _, _, St2, Rs2, _), assertion(St2 == partielle), assertion(Rs2 == [x, R]),
    D3 = compilation(_, _, _, _, _, St3, Rs3, _), assertion(St3 == non_prise_en_charge), assertion(Rs3 == [y, R]).
test(determinisme) :-
    F = et([type(v(e_1_2),destruction), type(v(e_1_4),x), relation(v(e_1_2),de,v(e_1_4))]),
    findall(R, c22(fr, F, R), Rs), assertion(length(Rs, 1)).

:- end_tests(c22).

% ================================================================================================================================
% Les lignes citées par les spécifications, sur l'index « après »
% ================================================================================================================================

raisons_de(N, L, Rs) :- ligne_reelle(N, L, compilation(_, _, _, _, _, _, Rs, _)).
statut_de(N, L, St) :- ligne_reelle(N, L, compilation(_, _, _, _, _, St, _, _)).
a_la_raison(N, L, R) :- raisons_de(N, L, Rs), memberchk(R, Rs).
est_fusionnee(N, L) :- a_la_raison(N, L, apposition_fusionnee(_, _, _)).
est_hors(N, L, X, Y) :- a_la_raison(N, L, identite_hors_domaine(X, Y)).

:- begin_tests(reel, [condition(base_disponible), setup(charger_la_base)]).

% --- L3-14 : PREUVE_VARIANTES_VIRGULE.md § 9.2 (P1 à P4, N1 à N5). La règle n'est pas inscrite : une ligne de D est partielle avec renforcement_non_inscrit(variantes_virgule)
test(l3_14_p1_a_p4_dans_d) :-
    forall(member(N-L, ['13D41'-fr, '98B(SOCRATES)6'-fr, '11H(KILIAN)68'-en, '13D2'-fr, '91B1116'-fr]),
           ( assertion(a_la_raison(N, L, renforcement_non_inscrit(variantes_virgule))), assertion(statut_de(N, L, partielle)),
             assertion(\+ ( raisons_de(N, L, Rs), member(renforcee(_), Rs) )) )).

test(l3_14_n1_d5_33a34_en) :-
    assertion(est_hors('33A34', en, e_1_4, e_1_6)), assertion(statut_de('33A34', en, partielle)),
    assertion(\+ a_la_raison('33A34', en, renforcement_non_inscrit(_))).
test(l3_14_n2_n3_n4_hors_de_d) :-
    assertion(est_hors('11I62(AARON)2', en, _, _)), assertion(est_hors('71E11341', fr, _, _)), assertion(est_hors('71O7121', fr, _, _)),
    forall(member(N-L, ['11I62(AARON)2'-en, '71E11341'-fr, '71O7121'-fr]), assertion(statut_de(N, L, partielle))).
test(l3_14_n5_d2_33c3211_fr_deux_raisons) :-
    raisons_de('33C3211', fr, Rs), findall(X-Y, member(identite_hors_domaine(X, Y), Rs), Ps), assertion(length(Ps, 2)).

% --- C23 : C1 (73F223352 en et fr, 73F2233 en) ; N6 : 73F223352 fr porte aussi identite_hors_domaine(e_1_4, e_1_6) et suffisante_insatisfiable(e_1_4, e_1_6)
test(c23_c1_sur_le_developpement) :-
    forall(member(N-L, ['73F223352'-en, '73F223352'-fr, '73F2233'-en]), assertion(a_la_raison(N, L, suffisante_insatisfiable(_, _)))).
test(fusion_n6_73f223352_fr) :-
    assertion(est_hors('73F223352', fr, e_1_4, e_1_6)), assertion(a_la_raison('73F223352', fr, suffisante_insatisfiable(e_1_4, e_1_6))).

% --- la fusion : les exemples du § 2.3 et P10
test(fusion_p1_71k421_fr_q_s_note_nec_famille_exactes) :-
    ligne_reelle('71K421', fr, compilation(_, _, T, requete(_, F), Ne, St, Rs, Fa)),
    q_71k421_apres(Att), assertion(F == Att),
    % v4.2 (C9F-1, L3-20) : 71K421 fr est partielle par C9 sur la forme quotient (sa jumelle en a un référent de plus) ; sa Q_s, sa note, sa Nec et sa famille sont celles du § 2.3
    assertion(Rs == [divergence_des_langues_apres_fusion, apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3),['SALMANASAR']), distincts(v(e_1_3),v(e_1_5))])]),
    assertion(Ne == requete('71K421', et([type(v(e_1_2),roi), nom(v(e_1_3),['SALMANASAR']), nom(v(e_1_5),['SAMARIE'])]))),
    assertion(Fa == scene/1/[[distincts,evenement,nom,role,type]]), assertion(T == scene), assertion(St == partielle).
test(fusion_p2_73f21461_en) :-
    ligne_reelle('73F21461', en, compilation(_, _, _, requete(_, F), _, St, Rs, _)),
    q_73f21461_apres(Att), assertion(F == Att), assertion(St == compilee),
    assertion(Rs == [apposition_fusionnee(e_1_4, e_1_1, [nom(v(e_1_1),['RHODA']), role(v(v_1_6),agent,v(e_1_1)), distincts(v(e_1_1),v(e_1_7))])]).
test(fusion_p5_marcus_aurelius_fusionnee_et_partielle_par_c22) :-
    assertion(est_fusionnee('98B(MARCUS AURELIUS)51', fr)), assertion(statut_de('98B(MARCUS AURELIUS)51', fr, partielle)),
    assertion(a_la_raison('98B(MARCUS AURELIUS)51', fr, genitif_de_nom_d_action(_, _))).
test(fusion_p10_71z32_fr_et_98b_abdalonymus_51_fr_dans) :-
    assertion(est_fusionnee('71Z32', fr)), assertion(est_fusionnee('98B(ABDALONYMUS)51', fr)).
test(fusion_p3_p4_p6_passent_en_negatif_hors_de_d_m1) :-       % 92L32(AMALTHEA) en (m15), 11I62(AARON)2 fr (m11, m14), 94R21 en (m15)
    forall(member(N-L, ['92L32(AMALTHEA)'-en, '11I62(AARON)2'-fr, '94R21'-en]),
           ( assertion(est_hors(N, L, _, _)), assertion(\+ est_fusionnee(N, L)) )).
test(fusion_negatifs_de_la_specification_hors_de_d_m1_q_s_non_fusionnee) :-
    forall(member(N-L-X-Y, ['71R31'-en-e_1_3-e_1_7, '73F2236'-en-e_1_2-e_1_8, '94R21'-fr-e_1_2-e_1_7, '92N63'-en-e_1_1-e_1_3, '92B421'-en-e_1_3-e_1_7]),
           ( assertion(est_hors(N, L, X, Y)) )),
    forall(member(N-L, ['94L421'-fr, '71C1291'-fr, '71R321'-fr, '11H(ANTONY OF PADUA)51'-en, '73E376'-en, '73F28611'-fr, '71F832'-fr, '97I2'-fr, '73B531'-en,
                        '71E1313'-fr, '92L32(CORYCIA)'-en, '73E22'-fr, '46C2891'-fr, '96B62'-fr]),
           assertion(est_hors(N, L, _, _))).
test(fusion_une_ligne_hors_de_d_m1_a_son_q_s_et_sa_nec) :-       % N4bis : 11I62(AARON)2 fr : Q_s avec son meme, aucune note
    ligne_reelle('11I62(AARON)2', fr, compilation(_, _, _, requete(_, F), _, _, Rs, _)),
    assertion(sub_term(meme(_, _), F)), assertion(\+ memberchk(apposition_fusionnee(_, _, _), Rs)).

:- end_tests(reel).

% ================================================================================================================================
% L'index « après » contre l'index « avant » (la suite) : invariants, comptes, fusion de référence, fusion_declaree, oracles
% ================================================================================================================================

index_avant_dispo :- getenv('OEDIPAMAAS_INDEX_AVANT_SUITE', F), exists_file(F), base_disponible.

:- dynamic av/8.
charge_avant :-
    (   av(_, _, _, _, _, _, _, _) -> true
    ;   getenv('OEDIPAMAAS_INDEX_AVANT_SUITE', F),
        setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_avant(S), close(S))
    ).
lire_avant(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> assertz(av(N, L, Ty, Su, Ne, St, Rs, Fa)) ; true ), lire_avant(S)
    ).

% les paires lignes avant/après, alignées par position (4 clés de l'index sont en double, comme dans tous les index précédents : une jointure sur la clé multiplierait ces lignes)
:- dynamic paires_memo/1.
les_paires(Ps) :-
    (   paires_memo(Ps0) -> Ps = Ps0
    ;   findall(lig(N, L, Ty, Su, Ne, St, Rs, Fa), av(N, L, Ty, Su, Ne, St, Rs, Fa), As),
        findall(lig(N, L, Ty, Su, Ne, St, Rs, Fa), requetes_index:requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa), Bs),
        pairs_alignes(As, Bs, Ps), assertz(paires_memo(Ps))
    ).
pairs_alignes([], [], []).
pairs_alignes([A|As], [B|Bs], [A-B|Ps]) :- A = lig(N, L, _, _, _, _, _, _), B = lig(N, L, _, _, _, _, _, _), pairs_alignes(As, Bs, Ps).
paire(A, B) :- les_paires(Ps), member(A-B, Ps).

nouvelle(R) :- memberchk(R, [genitif_de_nom_d_action(_, _), suffisante_insatisfiable(_, _), identite_hors_domaine(_, _), renforcement_non_inscrit(_), apposition_fusionnee(_, _, _),
                               divergence_des_langues_apres_fusion, preposition_introuvable(_)]), !.
nouvelle(detecteur_en_erreur(N, _)) :- memberchk(N, [c22, c23, l3_14, d_m1]).
nouvelle(detecteur_en_echec(N)) :- memberchk(N, [c22, c23, l3_14, d_m1]).
sans_note_recuperee(Rs0, Rs) :- exclude(est_recuperee, Rs0, Rs).
est_recuperee(recuperee(_)).

:- begin_tests(index_suite, [condition(index_avant_dispo), setup(( charger_la_base, charge_avant ))]).

test(i0_les_cles_sont_les_memes_ligne_a_ligne_l15) :-
    aggregate_all(count, av(_, _, _, _, _, _, _, _), NAv), aggregate_all(count, requetes_index:requete_compilee(_, _, _, _, _, _, _, _), NAp),
    assertion(NAv == NAp), assertion(NAp == 81394),
    aggregate_all(count, ( paire(_, _) ), NP), assertion(NP == NAv).

test(le_type_et_q_n_ne_changent_jamais) :-
    findall(N-L, ( paire(lig(N, L, Ty, _, Ne, _, _, _), lig(_, _, Ty2, _, Ne2, _, _, _)), ( Ty, Ne ) \== ( Ty2, Ne2 ) ), Ch), assertion(Ch == []).

test(q_s_ne_change_que_sur_les_lignes_a_note_et_les_notes_sont_suivies_d_un_changement) :-
    findall(N-L, ( paire(lig(N, L, _, Su, _, _, _, _), lig(_, _, _, Su2, _, _, Rs2, _)), Su \== Su2, \+ memberchk(apposition_fusionnee(_, _, _), Rs2) ), A), assertion(A == []),
    findall(N-L, ( paire(lig(N, L, _, Su, _, _, _, _), lig(_, _, _, Su2, _, _, Rs2, _)), Su == Su2, memberchk(apposition_fusionnee(_, _, _), Rs2) ), B), assertion(B == []).

test(aucune_partielle_ne_devient_compilee_et_les_seules_transitions_sont_compilee_vers_partielle) :-
    findall(S0-S1, ( paire(lig(_, _, _, _, _, S0, _, _), lig(_, _, _, _, _, S1, _, _)), S0 \== S1, \+ ( S0 == compilee, S1 == partielle ) ), Ts), assertion(Ts == []).

% Les raisons d'avant (l'index du lot 3) sont intactes et en tête ; les ajoutées sont de la suite. Une seule exception, déclarée : le renommage L-16 (L3-21, point 3), qui donne aux raisons des aspects les
% variables préfixées de leur requête (a<I>_) : sur ces lignes les raisons d'avant se lisent modulo le préfixe d'aspect, comme un ensemble (le tri des raisons change avec les noms).
test(les_raisons_d_avant_sont_intactes_et_en_tete_les_ajoutees_sont_de_la_suite) :-
    findall(N-L, ( paire(lig(N, L, _, _, _, _, R0, _), lig(_, _, _, _, _, _, R1, _)), sans_note_recuperee(R0, R0b), sans_note_recuperee(R1, R1b),
                   \+ append(R0b, _, R1b), \+ intactes_modulo_aspects(R0b, R1b) ), Casses),
    assertion(Casses == []),
    findall(R, ( paire(lig(_, _, _, _, _, _, R0, _), lig(_, _, _, _, _, _, R1, _)), member(R, R1), \+ memberchk(R, R0), \+ nouvelle(R), \+ nom_d_aspect_renomme(R0, R) ), Etr), assertion(Etr == []).

% R1 contient toutes les raisons de R0 à un préfixe d'aspect près, et ses autres raisons sont de la suite
intactes_modulo_aspects(R0, R1) :-
    maplist(sans_prefixe_d_aspect, R0, N0), maplist(sans_prefixe_d_aspect, R1, N1),
    forall(member(R, N0), memberchk(R, N1)),
    forall(( member(R, R1), \+ nouvelle(R) ), ( sans_prefixe_d_aspect(R, Rn), memberchk(Rn, N0) )).
nom_d_aspect_renomme(R0, R) :- sans_prefixe_d_aspect(R, Rn), maplist(sans_prefixe_d_aspect, R0, N0), memberchk(Rn, N0).
sans_prefixe_d_aspect(T, T1) :-
    (   atom(T), sub_atom(T, 0, 1, _, a), sub_atom(T, 1, _, 0, Rest), atomic_list_concat(Parts, '_', Rest), Parts = [I, E|Suite], atom_number(I, _), memberchk(E, [e, v])
    ->  atomic_list_concat([E|Suite], '_', T1)
    ;   compound(T) -> T =.. [F|As], maplist(sans_prefixe_d_aspect, As, Bs), T1 =.. [F|Bs]
    ;   T1 = T ).

test(aucune_erreur_ni_echec_de_detecteur_dans_l_index_apres) :-
    findall(N-L-R, ( requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), member(R, Rs), ( R = detecteur_en_erreur(_, _) ; R = detecteur_en_echec(_) ) ), Es), assertion(Es == []).

test(l5_aucune_compilee_n_a_d_atome_meme_sans_note_renforcee) :-
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, requete(_, F), _, compilee, Rs, _), sub_term(meme(_, _), F), \+ memberchk(renforcee(_), Rs) ), Ls), assertion(Ls == []).

test(l12_la_famille_est_celle_de_la_suffisante_finale_sur_les_lignes_fusionnees) :-
    findall(N-L, ( requetes_index:requete_compilee(N, L, T, requete(_, F), _, _, Rs, Fa), memberchk(apposition_fusionnee(_, _, _), Rs), requetes_iconclass:famille(T, F, Fa1), Fa1 \== Fa ), Ls),
    assertion(Ls == []).

test(les_comptes_de_la_fusion_1024_lignes_dont_25_compilee_fr_16_en_9) :-       % v4.2 § 2.10 : 37 (fr 27, en 10) avant C9 sur la forme quotient, 25 (fr 16, en 9) après
    aggregate_all(count, ( requetes_index:requete_compilee(_, _, _, _, _, _, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs) ), N1),
    assertion(N1 == 1024),
    findall(L, ( requetes_index:requete_compilee(_, L, _, _, _, compilee, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs) ), Ls),
    msort(Ls, Ss), aggregate_all(count, member(fr, Ss), Fr), aggregate_all(count, member(en, Ss), En), length(Ls, Tot),
    assertion(Tot == 25), assertion(Fr == 16), assertion(En == 9).

test(les_comptes_de_l3_14_116_renforcees_et_75_hors_d_parmi_les_compilee_d_avant) :-
    findall(L, ( paire(lig(N, L, _, _, _, compilee, _, _), lig(N, L, _, _, _, _, Rs, _)), memberchk(renforcement_non_inscrit(_), Rs) ), Ls),
    msort(Ls, Ss), aggregate_all(count, member(fr, Ss), Fr), aggregate_all(count, member(en, Ss), En), length(Ls, Tot),
    assertion(Tot == 116), assertion(Fr == 111), assertion(En == 5).

test(les_comptes_de_c22_1337_lignes_compilee_apres_lot_2_fr_753_en_584, [condition(getenv('OEDIPAMAAS_INDEX_LOT2', _))]) :-
    getenv('OEDIPAMAAS_INDEX_LOT2', F2), charge_lot2(F2),
    findall(N-L, ( lot2(N, L, compilee), requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), memberchk(genitif_de_nom_d_action(_, _), Rs) ), Ks0), sort(Ks0, Ks),
    findall(L, member(_-L, Ks), Ls0), msort(Ls0, Ls),
    aggregate_all(count, member(fr, Ls), Fr), aggregate_all(count, member(en, Ls), En), length(Ks, Tot),
    assertion(Tot == 1337), assertion(Fr == 753), assertion(En == 584).

:- dynamic lot2/3.
charge_lot2(F) :-
    (   lot2(_, _, _) -> true
    ;   setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lot2(S), close(S)) ).
lire_lot2(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(N, L, _, _, _, St, _, _) -> assertz(lot2(N, L, St)) ; true ), lire_lot2(S) ).

% --- fusion_declaree (SPEC_FUSION_M1_v1.md § 2.5 (iii) et (iv)) : sur toute ligne qui porte apposition_fusionnee(G, R, Ds)
test(fusion_declaree_iii) :-
    findall(N-L-Pb, ( requetes_index:requete_compilee(N, L, _, requete(_, F), _, _, Rs, _), include(est_note, Rs, Notes), Notes \== [],
                      nth1(K, Notes, apposition_fusionnee(G, R, Ds)), probleme_de_fusion(N, L, F, Notes, K, G, R, Ds, Pb) ), Pbs),
    assertion(Pbs == []).

est_note(apposition_fusionnee(_, _, _)).

% (iii) : G et R ont une position e_P_I dans la même phrase ; R ne figure plus dans Q_s, ni G dans un atome de Ds ; chaque atome de Ds, R renommé en G, est un conjoint de Q_s ;
% Ds contient un nom(v(R), _) ; le mot de rang max a pour tête le mot de rang min, relation appos. Version 4.1 (§ 2.9 (a)) : « chaque atome de Ds, R renommé en G » se lit sous la substitution
% SIMULTANÉE de toutes les notes de la ligne (Deplaces est calculée sur la Q_s d'origine).
probleme_de_fusion(N, L, F, Notes, _, G, R, Ds, Pb) :-
    fidelite:atomes_de_la_formule(F, As),
    (   \+ ( fidelite:position_de_variable(G, P, I), fidelite:position_de_variable(R, P, J), I \== J ) -> Pb = positions
    ;   fidelite:position_de_variable(G, P, I), fidelite:position_de_variable(R, P, J),
        (   ( member(A, As), A =.. [_|Args], memberchk(v(R), Args) ) -> Pb = r_reste_dans_q_s
        ;   ( member(D, Ds), D =.. [_|Args], memberchk(v(G), Args) ) -> Pb = g_dans_un_atome_de_ds
        ;   ( member(D, Ds), renomme_toutes(Notes, D, D2), \+ memberchk(D2, As) ) -> Pb = atome_de_ds_absent_de_q_s
        ;   \+ ( member(nom(v(R), _), Ds) ) -> Pb = ds_sans_nom
        ;   requetes_iconclass:lecture_corrigee(N, L, Ph), fidelite:jetons_avec_traits(Ph, Ts),
            ( Pmin is min(I, J), Pmax is max(I, J),
              \+ ( memberchk(t(P, Pmax, _, _, _, Pmin, D, _), Ts), fidelite:base_de_dependance(D, appos) ) -> Pb = pas_d_appos_entre_les_mots ; fail )
        )
    ).

% v4.1 § 2.9 (a) : sur toute ligne à note, Deplaces de chaque note = les atomes de la Q_s D'ORIGINE (celle d'avant la suite : les étapes 1 à 3 ne touchent pas Q_s) où v(R) figure, hors le meme de la paire ;
% les notes ne changent pas si l'on fusionne les paires dans l'ordre inverse ; Q_s est celle de la fusion simultanée
test(v4_1_deplaces_sur_la_q_s_d_origine_et_notes_independantes_de_l_ordre_sur_toutes_les_lignes_a_note) :-
    findall(N-L-Pb, ( paire(lig(N, L, _, requete(_, F0), _, _, _, _), lig(_, _, _, requete(_, F), _, _, Rs, _)), include(est_note, Rs, Notes), Notes \== [],
                      probleme_v4_1(F0, F, Notes, Pb) ), Pbs),
    assertion(Pbs == []).
probleme_v4_1(F0, F, Notes, Pb) :-
    fidelite:atomes_de_la_formule(F0, As0),
    findall(X-Y, ( member(apposition_fusionnee(G, R, _), Notes), X = G, Y = R ), Paires),
    (   member(apposition_fusionnee(G, R, Ds), Notes),
        findall(A, ( member(A, As0), \+ ( A = meme(_, _), sub_term(v(G), A), sub_term(v(R), A) ), sub_term(v(R), A) ), Ds1),
        Ds1 \== Ds
    ->  Pb = deplaces_pas_sur_q_s_d_origine
    ;   reverse(Paires, Inv),
        fusion_apposition:fusion_de_la_suffisante(F0, Inv, Q2, N2), msort(N2, S2), msort(Notes, S1),
        (   S1 \== S2 -> Pb = notes_dependantes_de_l_ordre
        ;   Q2 \== F -> Pb = q_s_dependante_de_l_ordre
        )
    ).

test(fusion_declaree_iv_71k421_fr_g_roi_r_salmanasar) :-
    ligne_reelle('71K421', fr, compilation(_, _, _, _, _, _, Rs71, _)), memberchk(apposition_fusionnee(G, R, _), Rs71),
    assertion(G == e_1_2), assertion(R == e_1_3),
    requetes_iconclass:lecture_corrigee('71K421', fr, Ph), fidelite:jetons_de_la_lecture(Ph, Ts),
    assertion(memberchk(t(1, 2, 'roi', _, _, _, _), Ts)), assertion(memberchk(t(1, 3, 'Salmanasar', _, _, _, _), Ts)).

test(l16_toute_variable_citee_par_une_raison_est_dans_q_s_ou_est_le_r_d_une_note) :-
    findall(N-L, ( paire(lig(_, _, _, Su0, _, _, _, _), lig(N, L, _, Su, _, _, Rs, _)), memberchk(apposition_fusionnee(_, _, _), Rs), \+ bien_cite(Su0, Su, Rs) ), Ls),
    assertion(Ls == []).
variables(Su, Vs) :- ( Su = requete(_, F) -> true ; F = Su ), findall(V, sub_term(v(V), F), Vs0), sort(Vs0, Vs).
bien_cite(Su0, Su, Rs) :-
    variables(Su0, V0), variables(Su, V1), findall(R, member(apposition_fusionnee(_, R, _), Rs), Rr),
    forall(( member(Rai, Rs), Rai \= apposition_fusionnee(_, _, _), Rai \= recuperee(_), sub_term(A, Rai), atom(A), memberchk(A, V0) ),
           ( memberchk(A, V1) ; memberchk(A, Rr) )).

% --- les oracles (si les chemins sont donnés)
tsv(Var, Rows) :-
    getenv(Var, F), exists_file(F),
    read_file_to_string(F, Str, [encoding(utf8)]), split_string(Str, "\n", "", [_|Ls0]), exclude(==(""), Ls0, Ls),
    maplist(ligne_tsv, Ls, Rows).
ligne_tsv(S, Row) :- split_string(S, "\t", "", Fs), maplist(atom_string_inv, Fs, Row).
atom_string_inv(S, A) :- atom_string(A, S).

test(c23_egale_c23_tsv, [condition(getenv('OEDIPAMAAS_C23_TSV', _))]) :-
    tsv('OEDIPAMAAS_C23_TSV', Rows),
    findall(N-L, member([N, L|_], Rows), O0), sort(O0, O),
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), memberchk(suffisante_insatisfiable(_, _), Rs) ), M0), sort(M0, M),
    assertion(O == M), length(O, K), assertion(K == 364).

test(d_m1_egale_paires_d_m1_tsv_paire_par_paire, [condition(getenv('OEDIPAMAAS_PAIRES_M1_TSV', _))]) :-
    tsv('OEDIPAMAAS_PAIRES_M1_TSV', Rows),
    findall(N-L-XY-D, ( member([N, L, _, X, Y, _, D0], Rows), msort([X, Y], XY), ( D0 == dans -> D = dans ; D = hors ) ), O0), sort(O0, O),
    findall(N-L-XY-D, paire_m1_decidee(N, L, XY, D), M0), sort(M0, M),
    assertion(O == M), length(O, K), assertion(K == 4404).

% les paires M1 se lisent sur l'index « avant » (la fusion retire le meme des paires fusionnées) ; la décision se lit sur l'index « après »
paire_m1_decidee(N, L, XY, D) :-
    av(N, L, _, requete(_, F), _, _, _, _), fidelite:atomes_de_la_formule(F, As), fusion_apposition:paires_m1(As, Ps), member(X-Y, Ps), msort([X, Y], XY),
    requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _),
    (   ( memberchk(identite_hors_domaine(X, Y), Rs) ; memberchk(identite_hors_domaine(Y, X), Rs) ) -> D = hors ; D = dans ).

test(les_lignes_m1_egalent_lignes_m1_statut_tsv, [condition(getenv('OEDIPAMAAS_LIGNES_M1_TSV', _))]) :-
    tsv('OEDIPAMAAS_LIGNES_M1_TSV', Rows),
    length(Rows, K), assertion(K == 186),
    findall(N-L-Pb, ( member([N, L, _, Dom, _, C2021, C22, C23, SF], Rows), ligne_m1_ecart(N, L, Dom, C2021, C22, C23, SF, Pb) ), Pbs),
    assertion(Pbs == []).

ligne_m1_ecart(N, L, Dom, C2021, C22, C23, SF, Pb) :-
    requetes_index:requete_compilee(N, L, _, _, _, St, Rs, _),
    mots_de(SF, W0), ( C2021 == '' -> W1 = [] ; downcase_atom(C2021, W1a), W1 = [W1a] ),
    ( C22 == oui -> W2 = [c22] ; W2 = [] ), ( C23 == oui -> W3 = [c23] ; W3 = [] ),
    append([W0, W1, W2, W3], Wo00), sort(Wo00, Wo0),
    ( Dom == mixte -> subtract(Wo0, [en, partie], Wo1) ; Wo1 = Wo0 ),       % v4.1 : l'étiquette « mixte » dit « fusionnee en partie »
    % v4.2 : lignes_m1_statut.tsv (v4.1) précède C9 sur la forme quotient : une ligne qui porte divergence_des_langues_apres_fusion est partielle, là où l'oracle v4.1 la dit compilee
    ( memberchk(divergence_des_langues_apres_fusion, Rs), memberchk(compilee, Wo1) -> subtract(Wo1, [compilee], Wo2), sort([partielle|Wo2], Wo) ; Wo = Wo1 ),
    findall(T, ( member(R, Rs), etiquette(R, T) ), Ts0), sort([St|Ts0], We0),
    (   Dom == hors -> exclude(ignore_hors, We0, We) ; Dom == mixte -> exclude(==('l3-14'), We0, We) ; We = We0 ),
    (   Wo == We -> fail ; Pb = ecart(Wo, We) ).
ignore_hors(W) :- memberchk(W, ['l3-14', fusionnee]).      % une ligne hors D_M1 dont une autre paire est fusionnée, ou qui a aussi une paire commune : l'étiquette de l'oracle ne les dit pas
etiquette(apposition_fusionnee(_, _, _), fusionnee).
etiquette(identite_hors_domaine(_, _), identite_hors_domaine).
etiquette(relation_generalisee(_, lieu), c20).
etiquette(relation_generalisee(_, instrument), c21).
etiquette(genitif_de_nom_d_action(_, _), c22).
etiquette(suffisante_insatisfiable(_, _), c23).
etiquette(renforcement_non_inscrit(_), 'l3-14').
mots_de(At, Ws) :-
    downcase_atom(At, Lo), atomic_list_concat(P0, '(', Lo), atomic_list_concat(P0, ' ', S1), atomic_list_concat(P1, ')', S1), atomic_list_concat(P1, ' ', S2),
    atomic_list_concat(P2, ';', S2), atomic_list_concat(P2, ' ', S3), atomic_list_concat(Ws0, ' ', S3), exclude(==(''), Ws0, Ws).

:- end_tests(index_suite).

% ================================================================================================================================
% La reprise (décisions L3-19, L3-20, L3-21) : D5, D6, D3, N2, K-10, C9 sur la forme quotient, L-16
% ================================================================================================================================

jt(I, F, Le, Pos, H, D, t(1, I, F, Le, Pos, H, D)).

% une lecture « Moïse prie sur la montagne » sans et avec la préposition « sur » (jetons t(Phrase, Rang, Forme, Lemme, Etiquette, Tete, Dependance))
lecture_sans_case([T1, T2, T3]) :- jt(1, 'Moïse', 'Moïse', 'PROPN', 2, nsubj, T1), jt(2, prie, prier, 'VERB', 0, root, T2), jt(3, montagne, montagne, 'NOUN', 2, obl, T3).
lecture_avec_sur([T1, T2, T3, T4]) :- jt(1, 'Moïse', 'Moïse', 'PROPN', 2, nsubj, T1), jt(2, prie, prier, 'VERB', 0, root, T2), jt(3, sur, sur, 'ADP', 4, case, T3), jt(4, montagne, montagne, 'NOUN', 2, obl, T4).

% une notation à deux langues, à une apposition fusionnée (« le roi A ») : la ligne fr porte la note, la jumelle en a un référent de plus
ligne_c9(N, L, F, St, Rs, compilation(N, L, scene, requete(N, F), aucune, St, Rs, scene/1/[[nom,type]])).
resume_de_ligne(compilation(N, L, _, requete(_, F), _, St, Rs, _), N-L-F-St-Rs).
note_fusion(apposition_fusionnee(e_1_2, e_1_3, [nom(v(e_1_3), ['A'])])).
q_fusionnee(et([type(v(e_1_2), roi), nom(v(e_1_2), ['A'])])).
q_jumelle_a_deux_referents(et([type(v(e_1_2), king), nom(v(e_1_3), ['A'])])).
q_jumelle_a_meme_non_fusionne(et([type(v(e_1_2), king), nom(v(e_1_3), ['A']), meme(v(e_1_2), v(e_1_3))])).

raisons_de_ligne(compilation(_, _, _, _, _, _, Rs, _), Rs).
statut_de_ligne(compilation(_, _, _, _, _, St, _, _), St).

:- begin_tests(reprise_l3_19, [condition(sans_base), setup(prepare_lignes)]).

% ---- D5 : la raison bloquante preposition_introuvable(Role)
test(d5_un_atome_de_lieu_sans_case_donne_preposition_introuvable_lieu) :-
    lecture_sans_case(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(v_1_2), lieu, v(e_1_3))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).
test(d5_un_atome_d_instrument_sans_case_donne_preposition_introuvable_instrument) :-
    lecture_sans_case(Ts),
    fidelite:relation_generalisee_instrument_sur(Ts, [role(v(v_1_2), instrument, v(e_1_3))], Rs),
    assertion(Rs == [preposition_introuvable(instrument)]).
test(d5_une_variable_d_aspect_sans_position_donne_la_raison) :-
    lecture_sans_case(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(a1_v_1_2), lieu, v(a1_e_1_5))], Rs),
    assertion(Rs == [preposition_introuvable(lieu)]).
test(d5_une_preposition_trouvee_ne_donne_pas_preposition_introuvable) :-
    lecture_avec_sur(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(v_1_2), lieu, v(e_1_4))], Rs),
    assertion(Rs == [relation_generalisee(sur, lieu)]).
test(d5_deux_atomes_dont_un_introuvable_une_raison_de_perte_puis_la_raison_une_seule_fois_par_role) :-
    lecture_avec_sur(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(v_1_2), lieu, v(e_1_4)), role(v(v_1_2), lieu, v(e_1_9)), role(v(v_1_2), lieu, v(e_1_8))], Rs),
    assertion(Rs == [relation_generalisee(sur, lieu), preposition_introuvable(lieu)]).
test(d5_la_preposition_gardee_ne_donne_rien) :-
    lecture_avec_sur(Ts),
    fidelite:relation_generalisee_lieu_sur(Ts, [role(v(v_1_2), lieu, v(e_1_4)), relation(v(e_1_2), sur, v(e_1_4))], Rs),
    assertion(Rs == []).
test(d5_une_ligne_compilee_dont_la_preposition_est_introuvable_devient_partielle_avec_la_raison) :-
    N = 'LS5', pose_lecture(N, fr, [m(1,homme,'NOUN',2,nsubj), m(2,prie,'VERB',0,root), m(3,montagne,'NOUN',2,obl)]),
    F = et([type(v(e_1_1), homme), type(v(e_1_3), montagne), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)), role(v(v_1_2), lieu, v(e_1_3))]),
    compilation_de(N, fr, F, compilee, [recuperee(x)], C0),
    fidelite:corriger_lot3([C0], [C]),
    C = compilation(_, _, _, S, Ne, St, Rs, _), C0 = compilation(_, _, _, S0, Ne0, _, _, _),
    assertion(St == partielle), assertion(Rs == [preposition_introuvable(lieu)]), assertion(S == S0), assertion(Ne == Ne0).
test(d5_une_partielle_et_une_non_prise_en_charge_a_requete_recoivent_la_raison_sans_changer_de_statut) :-
    N = 'LS5', pose_lecture(N, fr, [m(1,homme,'NOUN',2,nsubj), m(2,prie,'VERB',0,root), m(3,montagne,'NOUN',2,obl)]),
    F = et([type(v(e_1_1), homme), type(v(e_1_3), montagne), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)), role(v(v_1_2), lieu, v(e_1_3))]),
    compilation_de(N, fr, F, partielle, [non_couvert(x)], C1), compilation_de(N, fr, F, non_prise_en_charge, [construction_negative(x)], C2),
    fidelite:corriger_lot3([C1, C2], [D1, D2]),
    statut_de_ligne(D1, S1), raisons_de_ligne(D1, R1), statut_de_ligne(D2, S2), raisons_de_ligne(D2, R2),
    assertion(S1 == partielle), assertion(R1 == [non_couvert(x), preposition_introuvable(lieu)]),
    assertion(S2 == non_prise_en_charge), assertion(R2 == [construction_negative(x), preposition_introuvable(lieu)]).

% ---- D6 : « du », « des » et « d' » sont des prépositions de génitif pour C22 (C* ne change pas : « supplice » est dans la liste des têtes ajoutées)
test(d6_du_des_d_apostrophe_donnent_le_genitif_comme_de, [forall(member(P, [de, du, des, 'd\'']))]) :-
    F = et([type(v(e_1_2), supplice), type(v(e_1_4), x), relation(v(e_1_2), P, v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', fr, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(d6_d_2_les_apostrophes_typographiques_d_et_s_donnent_le_genitif_comme_les_droites, [forall(member(P-L-T, ['d’'-fr-supplice, '’s'-en-prophecy, 'd\''-fr-supplice, '\'s'-en-prophecy]))]) :-
    % décision L3-23, D-2 : « d’ » et « ’s » (U+2019) comme « d' » et « 's » ; contre-exemple CE6 de la revue
    F = et([type(v(e_1_2), T), type(v(e_1_4), x), relation(v(e_1_2), P, v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', L, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(d6_d_2_une_tete_exclue_reste_exclue_avec_d_typographique) :-
    F = et([type(v(e_1_2), 'armée'), type(v(e_1_4), x), relation(v(e_1_2), 'd’', v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', fr, F, Rs), assertion(Rs == []).
test(d6_d_2_la_liste_des_prepositions_de_genitif_est_exactement_celle_de_la_decision) :-
    findall(P, ( member(P, [de, of, '\'s', du, des, 'd\'', '’s', 'd’', au, aux, sur, a, to, '’']), fidelite:preposition_de_genitif(P) ), Ps),
    assertion(Ps == [de, of, '\'s', du, des, 'd\'', '’s', 'd’']).
test(d6_les_prepositions_de_l_anglais_sont_inchangees, [forall(member(P, [of, '\'s']))]) :-
    F = et([type(v(e_1_2), prophecy), type(v(e_1_4), x), relation(v(e_1_2), P, v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', en, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).
test(d6_une_autre_preposition_ne_donne_rien, [forall(member(P, [au, aux, sur, dans, a, en, to, in]))]) :-
    F = et([type(v(e_1_2), supplice), type(v(e_1_4), x), relation(v(e_1_2), P, v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', fr, F, Rs), assertion(Rs == []).
test(d6_une_tete_exclue_reste_exclue_avec_du, [forall(member(P, [du, des, 'd\'']))]) :-
    F = et([type(v(e_1_2), 'armée'), type(v(e_1_4), x), relation(v(e_1_2), P, v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', fr, F, Rs), assertion(Rs == []).

% ---- N2 : une décision par paire, ou l'échec visible (jamais une paire effacée en silence)
test(n2_une_paire_sans_decision_fait_echouer_echecs_des_paires) :-
    F = et([type(v(e_1_2), roi), nom(v(e_1_3), ['A']), meme(v(e_1_2), v(e_1_3))]),
    assertion(\+ fusion_apposition:echecs_des_paires('N', fr, [], F, [e_1_2-e_1_3, pas_une_paire], _)).
test(n2_la_decision_de_la_ligne_est_alors_detecteur_en_echec_d_m1_sans_dans_ni_hors) :-
    F = et([type(v(e_1_2), roi), nom(v(e_1_3), ['A']), meme(v(e_1_2), v(e_1_3))]),
    fusion_apposition:decision_d_m1('N', fr, [], F, [e_1_2-e_1_3, pas_une_paire], Dans, Hors, Rd),
    assertion(Dans == []), assertion(Hors == []), assertion(Rd == [detecteur_en_echec(d_m1)]).
test(n2_une_decision_par_paire_quand_tout_va_bien) :-
    F = et([type(v(e_1_2), roi), nom(v(e_1_3), ['A']), type(v(e_1_5), reine), nom(v(e_1_6), ['B']), meme(v(e_1_2), v(e_1_3)), meme(v(e_1_5), v(e_1_6))]),
    fusion_apposition:echecs_des_paires('N', fr, [], F, [e_1_2-e_1_3, e_1_5-e_1_6], Ds), assertion(length(Ds, 2)).

% ---- K-10 : aucune fusion sur une ligne qui porte detecteur_en_*(d_m1), quel que soit son statut ; une compilee ne porte aucune erreur de détecteur
test(k10_une_compilee_qui_porte_detecteur_en_echec_d_m1_est_refusee_non_fusionnee_et_partielle) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [detecteur_en_echec(d_m1)], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation(_, _, _, requete(_, F), _, St, Rs, _), assertion(F == Q), assertion(St == partielle),
    assertion(Rs == [detecteur_en_echec(d_m1)]).
test(k10_idem_pour_detecteur_en_erreur_d_m1_et_pour_une_partielle_ou_une_non_prise_en_charge, [forall(member(St0, [compilee, partielle, non_prise_en_charge]))]) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, St0, [detecteur_en_erreur(d_m1, error(x, y))], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation(_, _, _, requete(_, F), _, St, Rs, _), assertion(F == Q),
    ( St0 == compilee -> assertion(St == partielle) ; assertion(St == St0) ),
    assertion(Rs == [detecteur_en_erreur(d_m1, error(x, y))]).
test(k10_une_compilee_qui_porte_une_autre_erreur_de_detecteur_devient_partielle_et_sa_paire_dans_d_m1_reste_fusionnee) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [detecteur_en_echec(c22)], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(memberchk(detecteur_en_echec(c22), Rs)), assertion(memberchk(apposition_fusionnee(_, _, _), Rs)).
test(k10_invariant_detecteurs_coherents) :-
    q_roi_salmanasar(Q),
    compilation_de('LS1', fr, Q, partielle, [detecteur_en_echec(c22)], A), compilation_de('LS1', fr, Q, compilee, [], B),
    compilation_de('LS1', fr, Q, compilee, [detecteur_en_erreur(c23, e)], Mauvaise),
    assertion(fusion_apposition:detecteurs_coherents([A, B])), assertion(\+ fusion_apposition:detecteurs_coherents([A, B, Mauvaise])),
    fusion_apposition:corriger_appositions([A, B, Mauvaise], Cs), assertion(fusion_apposition:detecteurs_coherents(Cs)).

% ---- D3 : la garde K-7
test(k7_des_familles_justifiees_avec_une_ligne_fusionnee_est_refuse_par_une_erreur) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [], C0),
    setup_call_cleanup(assertz(codage:familles_justifiees([scene/1/[[nom,type]]])),
                       catch(( fusion_apposition:corriger_appositions([C0], _), R = accepte ), error(k7_levee_de_f13_sans_obligation(_, _), _), R = refuse),
                       retract(codage:familles_justifiees([scene/1/[[nom,type]]]))),
    assertion(R == refuse).
test(k7_sans_famille_justifiee_ou_sans_ligne_fusionnee_aucune_erreur) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [], C0), q_chat_salmanasar(Q2), compilation_de('LS2', fr, Q2, compilee, [], C1),
    assertion(\+ codage:familles_justifiees(_)),
    fusion_apposition:corriger_appositions([C0], _),
    setup_call_cleanup(assertz(codage:familles_justifiees([f])), fusion_apposition:corriger_appositions([C1], [D1]), retract(codage:familles_justifiees([f]))),
    raisons_de_ligne(D1, Rs1), assertion(\+ memberchk(apposition_fusionnee(_, _, _), Rs1)).
test(k7_une_raison_c22_qui_cite_la_variable_retiree_est_lue_avec_le_renommage_de_la_fusion) :-
    % « le supplice du roi Salmanasar » : relation(e_1_5, de, e_1_3) où e_1_3 est le nom propre R de la paire (e_1_2, e_1_3)
    pose_lecture('LS6', fr, [m(1,le,'DET',2,det), m(2,roi,'NOUN',0,root), m(3,'Salmanasar','PROPN',2,appos)]),
    F = et([type(v(e_1_2), roi), nom(v(e_1_3), ['SALMANASAR']), type(v(e_1_5), supplice), relation(v(e_1_5), de, v(e_1_3)), meme(v(e_1_2), v(e_1_3))]),
    compilation_de('LS6', fr, F, partielle, [genitif_de_nom_d_action(e_1_5, e_1_3), non_lie([v(e_1_3)])], C0),
    fusion_apposition:corriger_appositions([C0], [C]),
    C = compilation(_, _, _, requete(_, F1), _, _, Rs, _),
    F1 = et(As), assertion(memberchk(relation(v(e_1_5), de, v(e_1_2)), As)),
    assertion(memberchk(genitif_de_nom_d_action(e_1_5, e_1_2), Rs)), assertion(\+ memberchk(genitif_de_nom_d_action(e_1_5, e_1_3), Rs)),
    assertion(memberchk(non_lie([v(e_1_3)]), Rs)),                               % K-8 : une raison des lots précédents reste telle quelle, elle se lit par la note
    assertion(memberchk(apposition_fusionnee(e_1_2, e_1_3, _), Rs)).
test(k7_la_garde_leve_une_erreur_si_une_raison_de_la_suite_cite_une_variable_retiree) :-
    C = compilation('LS1', fr, scene, requete('LS1', et([type(v(e_1_2), roi)])), aucune, partielle,
                    [genitif_de_nom_d_action(e_1_5, e_1_3), apposition_fusionnee(e_1_2, e_1_3, [])], f),
    catch(( fusion_apposition:garde_k7([C]), R = accepte ), error(k7_raison_sur_variable_retiree(_, _, _), _), R = refuse),
    assertion(R == refuse).

% ---- L-16 : une raison d'un aspect est renommée avec la requête de l'aspect (le préfixe a<I>_)
test(l16_les_raisons_d_un_aspect_nomment_les_variables_prefixees_de_q_s) :-
    Rss = [[aspect_non_lie_a_la_personne, evenement_sans_participant(v_1_2), non_lie([v(e_1_6), v(v_1_2)]), construction_negative(e_1_6), construction_negative(n_e_1_6), metalangage(w)],
           [non_lie([v(e_1_1), v(e_1_3)])]],
    requetes_iconclass:renommer_raisons_d_aspects(Rss, 1, Rs),
    assertion(Rs == [[aspect_non_lie_a_la_personne, evenement_sans_participant(a1_v_1_2), non_lie([v(a1_e_1_6), v(a1_v_1_2)]), construction_negative(a1_e_1_6), construction_negative(n_e_1_6), metalangage(w)],
                     [non_lie([v(a2_e_1_1), v(a2_e_1_3)])]]).

% ---- C9 sur la forme quotient (SPEC_FUSION_M1.md v4.2 § 2.10) : C9F-5, C9F-6, C9F-7 sur des lignes synthétiques
test(c9f_une_notation_fusionnee_dont_la_jumelle_a_un_referent_de_plus_recoit_la_raison_sur_les_deux_lignes) :-
    q_fusionnee(Qf), q_jumelle_a_deux_referents(Qe), note_fusion(Nt),
    ligne_c9('Q1', fr, Qf, compilee, [Nt], Cf), ligne_c9('Q1', en, Qe, compilee, [], Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    statut_de_ligne(Df, S1), statut_de_ligne(De, S2), raisons_de_ligne(Df, R1), raisons_de_ligne(De, R2),
    assertion(S1 == partielle), assertion(S2 == partielle),
    assertion(R1 == [divergence_des_langues_apres_fusion, Nt]), assertion(R2 == [divergence_des_langues_apres_fusion]),
    Df = compilation(_, _, _, SF, NF, _, _, FaF), Cf = compilation(_, _, _, SF0, NF0, _, _, FaF0), assertion(SF == SF0), assertion(NF == NF0), assertion(FaF == FaF0).
test(c9f_la_note_recuperee_est_retiree_d_une_compilee_qui_devient_partielle) :-
    q_fusionnee(Qf), q_jumelle_a_deux_referents(Qe), note_fusion(Nt),
    ligne_c9('Q1', fr, Qf, compilee, [recuperee(x), Nt], Cf), ligne_c9('Q1', en, Qe, compilee, [recuperee(y)], Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    raisons_de_ligne(Df, R1), raisons_de_ligne(De, R2),
    assertion(R1 == [divergence_des_langues_apres_fusion, Nt]), assertion(R2 == [divergence_des_langues_apres_fusion]).
test(c9f_une_partielle_recoit_la_raison_sans_changer_de_statut_et_une_non_prise_en_charge_est_ignoree) :-
    q_fusionnee(Qf), q_jumelle_a_deux_referents(Qe), note_fusion(Nt),
    ligne_c9('Q1', fr, Qf, partielle, [Nt, non_couvert(x)], Cf), ligne_c9('Q1', en, Qe, partielle, [non_lie([v(e_1_2)])], Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    statut_de_ligne(Df, S1), statut_de_ligne(De, S2), raisons_de_ligne(Df, R1), raisons_de_ligne(De, R2),
    assertion(S1 == partielle), assertion(S2 == partielle),
    assertion(R1 == [non_couvert(x), divergence_des_langues_apres_fusion, Nt]), assertion(R2 == [non_lie([v(e_1_2)]), divergence_des_langues_apres_fusion]),
    ligne_c9('Q1', en, Qe, non_prise_en_charge, [construction_negative(x)], Cn),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Cn], Cs), assertion(Cs == [Cf, Cn]).
test(c9f_5_rejouer_la_regle_ne_change_rien) :-
    q_fusionnee(Qf), q_jumelle_a_deux_referents(Qe), note_fusion(Nt),
    ligne_c9('Q1', fr, Qf, compilee, [Nt], Cf), ligne_c9('Q1', en, Qe, compilee, [], Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], Cs1), fusion_apposition:corriger_divergence_apres_fusion(Cs1, Cs2),
    assertion(Cs1 == Cs2).
test(c9f_6_sur_une_notation_sans_fusion_aucune_raison_n_est_ajoutee) :-
    q_fusionnee(Qf), q_jumelle_a_deux_referents(Qe),
    ligne_c9('Q2', fr, Qf, compilee, [], Cf), ligne_c9('Q2', en, Qe, compilee, [], Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], Cs), assertion(Cs == [Cf, Ce]).
test(c9f_7_une_jumelle_a_meme_non_fusionne_et_de_meme_structure_ne_recoit_pas_la_raison) :-
    % groupe A : la signature de C9 divergerait (le meme compte comme une relation), la forme quotient est égale
    q_fusionnee(Qf), q_jumelle_a_meme_non_fusionne(Qe), note_fusion(Nt),
    ligne_c9('Q3', fr, Qf, compilee, [Nt], Cf), ligne_c9('Q3', en, Qe, compilee, [], Ce),
    assertion(fidelite:divergence(Qf, Qe)),                               % C9 tel quel diverge : c'est l'artefact de la fusion
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], Cs), assertion(Cs == [Cf, Ce]).
test(c9f_les_trois_criteres_de_divergence_de_la_forme_quotient, [forall(member(Cas, [genre, relation, nombre]))]) :-
    note_fusion(Nt),
    Qf = et([type(v(e_1_2), roi), nom(v(e_1_2), ['A'])]),
    (   Cas == genre -> Qe = ou([type(v(e_1_2), king), nom(v(e_1_2), ['A'])])
    ;   Cas == relation -> Qe = et([type(v(e_1_2), king), nom(v(e_1_2), ['A']), relation(v(e_1_2), of, v(e_1_2))])
    ;   Qe = et([type(v(e_1_2), king), nom(v(e_1_3), ['A'])]) ),
    ligne_c9('Q4', fr, Qf, compilee, [Nt], Cf), ligne_c9('Q4', en, Qe, compilee, [], Ce),
    fusion_apposition:corriger_divergence_apres_fusion([Cf, Ce], [Df, De]),
    statut_de_ligne(Df, S1), statut_de_ligne(De, S2), raisons_de_ligne(De, R2),
    assertion(S1 == partielle), assertion(S2 == partielle), assertion(R2 == [divergence_des_langues_apres_fusion]).
test(c9f_une_notation_a_une_seule_langue_n_est_pas_comparee) :-
    q_fusionnee(Qf), note_fusion(Nt), ligne_c9('Q5', fr, Qf, compilee, [Nt], Cf),
    fusion_apposition:corriger_divergence_apres_fusion([Cf], Cs), assertion(Cs == [Cf]).
test(c9f_la_signature_quotient_compte_les_classes_de_meme) :-
    fusion_apposition:qsignature_requete(et([type(v(a), x), nom(v(b), ['B']), meme(v(a), v(b)), type(v(c), y)]), S1), assertion(S1 == sig(et, 2, non)),
    fusion_apposition:qsignature_requete(et([role(v(v), agent, v(a)), type(v(a), x)]), S2), assertion(S2 == sig(et, 2, oui)),
    fusion_apposition:qsignature_requete(et([meme(v(a), v(b)), meme(v(b), v(c)), type(v(a), x), type(v(d), z)]), S3), assertion(S3 == sig(et, 2, non)).

% ---- D-1 (L3-23) : le quotient C9 porte sur TOUTES les lignes d'une clé (N, L) ; une divergence suffit ; le résultat ne dépend pas de l'ordre (contre-exemple CE1 de la revue)
ce1_lignes([En, Fr1, Fr2]) :-
    Qen = et([type(v(e_1_1), king), type(v(e_1_2), son)]),
    Qfr1 = et([type(v(e_1_1), roi), type(v(e_1_2), fils)]),
    Qfr2 = et([type(v(e_1_1), roi), nom(v(e_1_1), ['X'])]),
    Nt = apposition_fusionnee(e_1_1, e_1_3, [nom(v(e_1_3), ['X'])]),
    ligne_c9('D', en, Qen, compilee, [], En),
    ligne_c9('D', fr, Qfr1, partielle, [non_lie([v(e_1_1), v(e_1_2)])], Fr1),
    ligne_c9('D', fr, Qfr2, compilee, [Nt], Fr2).

test(d1_ce1_les_signatures_de_l_exemple) :-
    ce1_lignes([compilation(_, _, _, requete(_, Q1), _, _, _, _), compilation(_, _, _, requete(_, Q2), _, _, _, _), compilation(_, _, _, requete(_, Q3), _, _, _, _)]),
    fusion_apposition:qsignature_requete(Q1, S1), fusion_apposition:qsignature_requete(Q2, S2), fusion_apposition:qsignature_requete(Q3, S3),
    assertion(S1 == sig(et, 2, non)), assertion(S2 == sig(et, 2, non)), assertion(S3 == sig(et, 1, non)).
test(d1_ce1_une_divergence_avec_la_seconde_ligne_de_la_cle_suffit_dans_les_deux_ordres) :-
    ce1_lignes([En, Fr1, Fr2]),
    forall(member(Ordre, [[En, Fr1, Fr2], [En, Fr2, Fr1], [Fr2, Fr1, En], [Fr1, Fr2, En]]),
           (   fusion_apposition:corriger_divergence_apres_fusion(Ordre, Cs),
               forall(member(C, Cs), ( statut_de_ligne(C, St), raisons_de_ligne(C, Rs),
                                       assertion(St == partielle), assertion(memberchk(divergence_des_langues_apres_fusion, Rs)) )),
               forall(member(C, Cs), ( raisons_de_ligne(C, Rs), ( member(R, Rs), est_note(R) -> last(Rs, Der), assertion(est_note(Der)) ; true ) )) )).
test(d1_ce1_le_resultat_ne_depend_pas_de_l_ordre_de_la_liste) :-
    ce1_lignes([En, Fr1, Fr2]),
    findall(Rs, ( member(Ordre, [[En, Fr1, Fr2], [En, Fr2, Fr1], [Fr2, Fr1, En], [Fr1, En, Fr2], [Fr2, En, Fr1], [Fr1, Fr2, En]]),
                  fusion_apposition:corriger_divergence_apres_fusion(Ordre, Cs), maplist(resume_de_ligne, Cs, R0), msort(R0, Rs) ), Tous),
    sort(Tous, Distincts), assertion(length(Distincts, 1)).
test(d1_sans_divergence_aucune_ligne_ne_change_dans_aucun_ordre) :-
    Q = et([type(v(e_1_1), roi), nom(v(e_1_1), ['X'])]), Nt = apposition_fusionnee(e_1_1, e_1_3, [nom(v(e_1_3), ['X'])]),
    QenA = et([type(v(e_1_1), king), nom(v(e_1_1), ['X'])]),
    ligne_c9('D', en, QenA, compilee, [], En), ligne_c9('D', fr, Q, compilee, [Nt], Fr1), ligne_c9('D', fr, Q, partielle, [non_lie([v(e_1_9)])], Fr2),
    forall(member(Ordre, [[En, Fr1, Fr2], [En, Fr2, Fr1], [Fr2, Fr1, En]]),
           ( fusion_apposition:corriger_divergence_apres_fusion(Ordre, Cs), assertion(Cs == Ordre) )).
test(d1_une_non_prise_en_charge_de_la_cle_ne_compte_pas_dans_la_comparaison) :-
    ce1_lignes([En, Fr1, _]), Nt = apposition_fusionnee(e_1_1, e_1_3, []),
    Qnp = et([type(v(e_1_1), roi), nom(v(e_1_1), ['X']), type(v(e_1_5), a), type(v(e_1_6), b)]),
    ligne_c9('D', fr, Qnp, non_prise_en_charge, [construction_negative(x)], Np),
    ligne_c9('D', fr, et([type(v(e_1_1), roi), type(v(e_1_2), fils)]), compilee, [Nt], Fr3),
    fusion_apposition:corriger_divergence_apres_fusion([En, Np, Fr1, Fr3], Cs), assertion(Cs == [En, Np, Fr1, Fr3]).

est_note(R) :- nonvar(R), analyse_corrigee:note(R).

% ---- R1 (L3-23) : l'invariant « une ligne compilee ne porte que des notes »
test(r1_une_compilee_qui_ne_porte_que_des_notes_est_coherente) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [recuperee(x), lemme_corrige(a, b, c), limite_necessaire(y)], C),
    assertion(fusion_apposition:detecteurs_coherents([C])).
test(r1_une_compilee_qui_porte_autre_chose_qu_une_note_est_incoherente, [forall(member(R, [nouvelle(detecteur_en_erreur(c1, e)), exception(e), detecteur_en_erreur(c22, e), detecteur_en_echec(c23), non_lie([v(a)]), foo]))]) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [recuperee(x), R], C), compilation_de('LS2', fr, Q, partielle, [R], P),
    assertion(\+ fusion_apposition:detecteurs_coherents([C])), assertion(fusion_apposition:detecteurs_coherents([P])),
    fusion_apposition:detecteurs_incoherents([C, P], Ls), assertion(Ls == ['LS1'-fr]).
test(r1_ce3_corriger_appositions_retrograde_une_compilee_a_nouvelle_ou_exception, [forall(member(R, [nouvelle(detecteur_en_erreur(c1, e)), exception(e)]))]) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [R], C0),
    capture_user_error(fusion_apposition:corriger_appositions([C0], [C]), _),
    statut_de_ligne(C, St), raisons_de_ligne(C, Rs), assertion(St == partielle), assertion(memberchk(R, Rs)),
    assertion(fusion_apposition:detecteurs_coherents([C])).
test(r1_les_notes_seules_ne_retrogradent_pas_une_compilee) :-
    Q = et([type(v(e_1_2), roi)]), compilation_de('LS2', fr, Q, compilee, [recuperee(x), lemme_corrige(a, b, c)], C0),
    fusion_apposition:retrogradees_a_l_entree([C0], Rg), assertion(Rg == []),
    capture_user_error(fusion_apposition:corriger_appositions([C0], [C]), Texte),
    statut_de_ligne(C, St), assertion(St == compilee), assertion(\+ sub_string(Texte, _, _, _, "K-10")).

% ---- R2 (L3-23) : la rétrogradation d'entrée est comptée et écrite sur la sortie d'erreur, jamais en silence
test(r2_la_retrogradation_d_entree_est_comptee_et_dite_sur_la_sortie_d_erreur) :-
    q_roi_salmanasar(Q), compilation_de('LS1', fr, Q, compilee, [detecteur_en_erreur(c22, e)], C1), compilation_de('LS1', en, Q, compilee, [exception(x)], C2),
    compilation_de('LS3', fr, Q, compilee, [], C3),
    fusion_apposition:retrogradees_a_l_entree([C1, C2, C3], Rg), assertion(Rg == ['LS1'-en, 'LS1'-fr]),
    capture_user_error(fusion_apposition:corriger_appositions([C1, C2, C3], _), Texte),
    assertion(sub_string(Texte, _, _, _, "K-10 : 2 ligne(s) compilee retrogradee(s)")), assertion(sub_string(Texte, _, _, _, "'LS1'-en")).
test(r2_sans_retrogradation_rien_n_est_dit) :-
    q_roi_salmanasar(Q), compilation_de('LS3', fr, Q, compilee, [], C3),
    capture_user_error(fusion_apposition:corriger_appositions([C3], _), Texte), assertion(Texte == "").

% ---- R3 (L3-23) : compiler_tout.pl contrôle K-10 et R1 avant d'écrire l'index et son empreinte
test(r3_le_controle_precede_l_ecriture_de_l_index_et_de_l_empreinte) :-
    source_de_compiler_tout(Texte),
    once(sub_string(Texte, Appel, _, _, "controler_invariants_k10(Cs4, Cs),")),
    once(sub_string(Texte, Ecriture, _, _, "open(Sortie, write, S")),
    once(sub_string(Texte, Empreinte, _, _, "ecrire_empreinte_du_programme(Base, requetes_index")),
    assertion(Appel < Ecriture), assertion(Ecriture < Empreinte),
    assertion(\+ ( sub_string(Texte, A2, _, _, "controler_invariants_k10(Cs4, Cs)"), A2 > Ecriture )).
source_de_compiler_tout(Texte) :-
    source_file(fidelite:corriger_voisinage(_, _), F0), file_directory_name(F0, D0), file_directory_name(D0, D1), file_directory_name(D1, Racine),
    atomic_list_concat([Racine, '/outils/requetes/compiler_tout.pl'], Fichier), read_file_to_string(Fichier, Texte, [encoding(utf8)]).

% capture_user_error(:But, -Texte) : ce que But écrit sur la sortie d'erreur (une erreur levée par But reste levée)
capture_user_error(But, Texte) :-
    tmp_file_stream(Fichier, S0, [encoding(utf8), extension(txt)]),
    stream_property(Ancien, alias(user_error)),
    setup_call_cleanup(set_stream(S0, alias(user_error)),
                       once(But),
                       ( flush_output(S0), set_stream(Ancien, alias(user_error)), close(S0) )),
    read_file_to_string(Fichier, Texte, [encoding(utf8)]), delete_file(Fichier).

:- end_tests(reprise_l3_19).

% ================================================================================================================================
% La reprise sur l'index : OEDIPAMAAS_BASE = l'index d'après la reprise ; OEDIPAMAAS_INDEX_V41 = l'index d'avant la reprise (suite du lot 3 en v4.1)
% ================================================================================================================================
index_v41_dispo :- getenv('OEDIPAMAAS_INDEX_V41', F), exists_file(F), base_disponible.

:- dynamic v41/8, paires41_memo/1.
charge_v41 :-
    (   v41(_, _, _, _, _, _, _, _) -> true
    ;   getenv('OEDIPAMAAS_INDEX_V41', F),
        setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_v41(S), close(S))
    ).
lire_v41(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> assertz(v41(N, L, Ty, Su, Ne, St, Rs, Fa)) ; true ), lire_v41(S)
    ).
les_paires41(Ps) :-
    (   paires41_memo(Ps0) -> Ps = Ps0
    ;   findall(lig(N, L, Ty, Su, Ne, St, Rs, Fa), v41(N, L, Ty, Su, Ne, St, Rs, Fa), As),
        findall(lig(N, L, Ty, Su, Ne, St, Rs, Fa), requetes_index:requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa), Bs),
        pairs_alignes(As, Bs, Ps), assertz(paires41_memo(Ps))
    ).
paire41(A, B) :- les_paires41(Ps), member(A-B, Ps).

% un nom de variable de requête : e_P_I, v_P_I, avec le préfixe d'aspect a<I>_ éventuel
nom_de_variable(A) :- atom(A), atom_codes(A, Cs), phrase(nomvar_dcg, Cs).
nomvar_dcg --> ( "a", chiffres, "_" -> [] ; [] ), ( "e" ; "v" ), "_", chiffres, "_", chiffres.
chiffres --> [C], { code_type(C, digit) }, chiffres_.
chiffres_ --> [C], { code_type(C, digit) }, !, chiffres_.
chiffres_ --> [].
variables_de(T, Vs) :- findall(V, sub_term(v(V), T), Vs0), sort(Vs0, Vs).

:- begin_tests(reprise_index, [condition(index_v41_dispo), setup(( charger_la_base, charge_v41 ))]).

test(i0_les_cles_sont_les_memes_ligne_a_ligne) :-
    aggregate_all(count, v41(_, _, _, _, _, _, _, _), NA), aggregate_all(count, requetes_index:requete_compilee(_, _, _, _, _, _, _, _), NP),
    assertion(NA == NP), assertion(NP == 81394), aggregate_all(count, paire41(_, _), NPr), assertion(NPr == NP).

% L-16 (L3-21 point 3) : toute variable nommée par une raison (v(X), ou en nom nu) est dans Q_s ou Q_n, ou est le R d'une note de la ligne (K-8) ; l'identifiant d'assertion n_e_… n'est pas une variable
test(l16_chaque_raison_ne_nomme_que_des_variables_de_q_s_ou_de_q_n_ou_le_r_d_une_note) :-
    findall(N-L-Nm-X, ( requetes_index:requete_compilee(N, L, _, Su, Ne, _, Rs, _), variables_de(Su, V1), variables_de(Ne, V2), append(V1, V2, Vq),
                        findall(R, member(apposition_fusionnee(_, R, _), Rs), Rr),
                        member(Ra, Rs), Ra \= apposition_fusionnee(_, _, _), Ra \= recuperee(_), functor(Ra, Nm, _),
                        ( sub_term(v(X), Ra) ; sub_term(X, Ra), nom_de_variable(X) ), \+ memberchk(X, Vq), \+ memberchk(X, Rr) ), Ps0),
    sort(Ps0, Ps), length(Ps, K), format(user_error, "reprise : raisons qui nomment une variable absente de Q_s et de Q_n : ~d~n", [K]),
    assertion(Ps == []).

% la reprise ne change ni le type, ni Q_n, ni Q_s, ni la famille ; aucune partielle ne devient compilee ; la seule transition est compilee -> partielle, par la raison de C9 sur la forme quotient
test(la_reprise_ne_change_ni_le_type_ni_q_n_ni_q_s_ni_la_famille) :-
    findall(N-L, ( paire41(lig(N, L, Ty, Su, Ne, _, _, Fa), lig(_, _, Ty2, Su2, Ne2, _, _, Fa2)), ( Ty, Su, Ne, Fa ) \== ( Ty2, Su2, Ne2, Fa2 ) ), Ch), assertion(Ch == []).
test(les_seules_transitions_sont_compilee_vers_partielle_et_elles_portent_la_raison_de_c9_quotient) :-
    findall(S0-S1, ( paire41(lig(_, _, _, _, _, S0, _, _), lig(_, _, _, _, _, S1, _, _)), S0 \== S1, \+ ( S0 == compilee, S1 == partielle ) ), Ts), assertion(Ts == []),
    findall(N-L, ( paire41(lig(N, L, _, _, _, compilee, _, _), lig(_, _, _, _, _, partielle, Rs, _)), \+ memberchk(divergence_des_langues_apres_fusion, Rs) ), Sans), assertion(Sans == []).
test(c9f_les_lignes_compilee_perdues_sont_les_16_de_la_specification_v4_2) :-
    findall(N-L, ( paire41(lig(N, L, _, _, _, compilee, _, _), lig(_, _, _, _, _, partielle, _, _)) ), Ls0), sort(Ls0, Ls), length(Ls, K),
    format(user_error, "reprise : lignes compilee perdues par C9 sur la forme quotient : ~d ~q~n", [K, Ls]),
    assertion(K == 16).
test(c9f_1_71k421_fr_et_sa_jumelle_en_recoivent_la_raison) :-
    forall(member(L, [fr, en]), ( ligne_reelle('71K421', L, compilation(_, _, _, _, _, _, Rs, _)), assertion(memberchk(divergence_des_langues_apres_fusion, Rs)) )).
test(c9f_2_71o14_fr_ne_la_recoit_pas_groupe_a) :-
    ligne_reelle('71O14', fr, compilation(_, _, _, _, _, _, Rs, _)), assertion(\+ memberchk(divergence_des_langues_apres_fusion, Rs)).
test(c9f_3_94l3322_en_la_recoit) :-
    ligne_reelle('94L3322', en, compilation(_, _, _, _, _, _, Rs, _)), assertion(memberchk(divergence_des_langues_apres_fusion, Rs)).
test(c9f_4_71z18_en_la_recoit_et_passe_de_compilee_a_partielle) :-
    findall(S, v41('71Z18', en, _, _, _, S, _, _), [S0|_]), assertion(S0 == compilee),
    ligne_reelle('71Z18', en, compilation(_, _, _, _, _, S1, Rs, _)), assertion(S1 == partielle), assertion(memberchk(divergence_des_langues_apres_fusion, Rs)).
test(c9f_5_la_raison_n_est_posee_que_sur_des_notations_qui_ont_une_fusion_et_deux_langues) :-
    findall(N, ( requetes_index:requete_compilee(N, _, _, _, _, _, Rs, _), memberchk(divergence_des_langues_apres_fusion, Rs) ), Ns0), sort(Ns0, Ns),
    findall(N, ( member(N, Ns), \+ ( requetes_index:requete_compilee(N, _, _, _, _, _, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs) ) ), Sans), assertion(Sans == []),
    findall(N, ( member(N, Ns), \+ ( requetes_index:requete_compilee(N, en, _, _, _, S1, _, _), memberchk(S1, [compilee, partielle]) ) ), SansEn), assertion(SansEn == []),
    findall(N, ( member(N, Ns), \+ ( requetes_index:requete_compilee(N, fr, _, _, _, S2, _, _), memberchk(S2, [compilee, partielle]) ) ), SansFr), assertion(SansFr == []).
test(c9f_6_les_lignes_compilee_fusionnees_restantes_sont_25_fr_16_en_9) :-
    findall(L, ( requetes_index:requete_compilee(_, L, _, _, _, compilee, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs) ), Ls),
    msort(Ls, Ss), aggregate_all(count, member(fr, Ss), Fr), aggregate_all(count, member(en, Ss), En), length(Ls, Tot),
    format(user_error, "reprise : lignes compilee fusionnees : ~d (fr ~d, en ~d)~n", [Tot, Fr, En]),
    assertion(Tot == 25), assertion(Fr == 16), assertion(En == 9).

% les notes apposition_fusionnee restent les dernières raisons de la ligne (la raison de C9 sur la forme quotient n'est pas une note : elle se place avant elles)
test(les_notes_sont_toujours_les_dernieres_raisons_et_la_raison_de_c9_quotient_les_precede) :-
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs),
                   nth1(I, Rs, apposition_fusionnee(_, _, _)), nth1(J, Rs, X), J > I, X \= apposition_fusionnee(_, _, _) ), Mal),
    assertion(Mal == []),
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs), nth1(I, Rs, divergence_des_langues_apres_fusion),
                   nth1(J, Rs, apposition_fusionnee(_, _, _)), J < I ), Apres), assertion(Apres == []).

% D5 : aucune ligne compilee n'est touchée (revue Opus : « Aucune ligne compilee n'est touchée aujourd'hui »)
test(d5_aucune_ligne_compilee_d_avant_ne_recoit_preposition_introuvable) :-
    findall(N-L, ( paire41(lig(N, L, _, _, _, compilee, _, _), lig(_, _, _, _, _, _, Rs, _)), memberchk(preposition_introuvable(_), Rs) ), Ls), assertion(Ls == []).
test(d5_la_raison_est_posee_sur_des_lignes_partielle_et_non_prise_en_charge_sans_changer_leur_statut) :-
    findall(St, ( paire41(lig(_, _, _, _, _, St0, _, _), lig(_, _, _, _, _, St, Rs, _)), memberchk(preposition_introuvable(_), Rs), St \== St0 ), Ch), assertion(Ch == []),
    aggregate_all(count, ( requetes_index:requete_compilee(_, _, _, _, _, _, Rs, _), memberchk(preposition_introuvable(_), Rs) ), K),
    format(user_error, "reprise : lignes qui portent preposition_introuvable(_) : ~d~n", [K]), assertion(K > 0).

% D6 : aucune ligne compilee d'avant ne reçoit C22 par du, des, d' ; les lignes qui reçoivent la raison portent une relation du, des ou d' vers X
test(d6_aucune_ligne_compilee_d_avant_ne_change_par_du_des_d_apostrophe) :-
    findall(N-L, ( paire41(lig(N, L, _, _, _, compilee, Rs0, _), lig(_, _, _, requete(_, F), _, _, Rs, _)), member(genitif_de_nom_d_action(A, B), Rs), \+ memberchk(genitif_de_nom_d_action(A, B), Rs0),
                   fidelite:atomes_de_la_formule(F, As), memberchk(relation(v(A), P, v(B)), As), memberchk(P, [du, des, 'd\'']) ), Ls),
    assertion(Ls == []).
test(d6_les_lignes_nouvellement_marquees_ne_portent_qu_une_relation_du_des_ou_d_apostrophe) :-
    findall(N-L-A-B, ( paire41(lig(N, L, _, _, _, _, Rs0, _), lig(_, _, _, requete(_, _), _, _, Rs, _)), member(genitif_de_nom_d_action(A, B), Rs), \+ memberchk(genitif_de_nom_d_action(A, B), Rs0) ), Ks0),
    sort(Ks0, Ks), length(Ks, K), format(user_error, "reprise : raisons genitif_de_nom_d_action nouvelles (D6, K-7 compris) : ~d ~q~n", [K, Ks]).

% K-10 : une compilee ne porte aucune erreur de détecteur ; aucune ligne qui porte detecteur_en_*(d_m1) n'est fusionnée
test(k10_aucune_compilee_ne_porte_d_erreur_de_detecteur) :-
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, _, _, compilee, Rs, _), member(R, Rs), nonvar(R), ( R = detecteur_en_erreur(_, _) ; R = detecteur_en_echec(_) ) ), Ls), assertion(Ls == []).
test(r1_toute_compilee_de_l_index_ne_porte_que_des_notes) :-
    findall(N-L-R, ( requetes_index:requete_compilee(N, L, _, _, _, compilee, Rs, _), member(R, Rs), \+ ( nonvar(R), analyse_corrigee:note(R) ) ), Ls), assertion(Ls == []).
test(r2_aucune_compilee_de_l_index_n_est_retrogradee_a_l_entree_de_la_fusion) :-
    findall(compilation(N, L, T, S, Ne, St, Rs, Fa), requetes_index:requete_compilee(N, L, T, S, Ne, St, Rs, Fa), Cs),
    fusion_apposition:retrogradees_a_l_entree(Cs, Rg), length(Rg, NRg), assertion(NRg == 0),
    assertion(fusion_apposition:detecteurs_coherents(Cs)).
test(k10_aucune_ligne_qui_porte_une_erreur_de_d_m1_n_est_fusionnee) :-
    findall(N-L, ( requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), member(R, Rs), nonvar(R), ( R = detecteur_en_erreur(d_m1, _) ; R = detecteur_en_echec(d_m1) ),
                   memberchk(apposition_fusionnee(_, _, _), Rs) ), Ls), assertion(Ls == []).

% D3 : aucune raison de la suite (C22, C23) ne cite une variable retirée par la fusion
test(k7_aucune_raison_de_la_suite_ne_cite_une_variable_retiree_par_la_fusion) :-
    fusion_apposition:raisons_de_la_suite(Fs),
    findall(N-L-Ra, ( requetes_index:requete_compilee(N, L, _, _, _, _, Rs, _), member(apposition_fusionnee(_, R, _), Rs), member(Ra, Rs), member(Fo, Fs), subsumes_term(Fo, Ra),
                      Ra =.. [_|Args], memberchk(R, Args) ), Ls), assertion(Ls == []).

:- end_tests(reprise_index).

% N1 (revue Opus, L3-19) : les drapeaux exportés par cstar_drapeaux/5 égalent ceux de l'oracle cstar_base.pl (OEDIPAMAAS_CSTAR_BASE), drapeau par drapeau, sur les 1 152 lemmes
cstar_base_dispo :- base_disponible, getenv('OEDIPAMAAS_CSTAR_BASE', F), exists_file(F).

:- begin_tests(reprise_base, [condition(base_disponible), setup(charger_la_base)]).

test(n1_death_a_c1b_et_c4ce_a_un) :-          % « death » : le sens 107355491 (noun.event) porte un lien event ; l'oracle a 1 1 0
    fidelite:cstar_drapeaux(en, death, C1b, C4ce, Ger), assertion([C1b, C4ce, Ger] == [1, 1, 0]).
test(n1_c4ce_est_calcule_meme_quand_c1b_est_vrai, [forall(member(L, [death, destruction, baptism]))]) :-
    fidelite:cstar_drapeaux(en, L, C1b, _, _), assertion(C1b == 1).
test(n1_les_drapeaux_egalent_cstar_base_pl_drapeau_par_drapeau, [condition(cstar_base_dispo)]) :-
    getenv('OEDIPAMAAS_CSTAR_BASE', F), load_files(F, [module(cstar_base_oracle), silent(true)]),
    findall(Lg-Lm-O-M, ( cstar_base_oracle:base_lemme(Lg, Lm, A, B, C), O = [A, B, C], fidelite:cstar_drapeaux(Lg, Lm, A1, B1, C1), M = [A1, B1, C1], O \== M ), Ecarts),
    aggregate_all(count, cstar_base_oracle:base_lemme(_, _, _, _, _), NL), format(user_error, "reprise : N1, ~d lemmes de l'oracle, ecarts de drapeaux : ~q~n", [NL, Ecarts]),
    assertion(NL == 1152), assertion(Ecarts == []).
test(d6_c22_du_des_d_apostrophe_avec_une_tete_c_star_de_la_base) :-
    forall(member(P, [du, des, 'd\'']),
           ( F = et([type(v(e_1_2), 'destruction'), type(v(e_1_4), x), relation(v(e_1_2), P, v(e_1_4))]),
             fidelite:genitif_de_nom_d_action('N', fr, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]) )).

% D-1 (L3-23) : C9 lui-même porte sur toutes les lignes d'une clé (N, L) ; une divergence suffit ; le résultat ne dépend pas de l'ordre
test(d1_c9_une_divergence_avec_la_seconde_ligne_de_la_cle_suffit_dans_tous_les_ordres) :-
    Qen = et([type(v(e_1_1), king)]), Qfr1 = et([type(v(e_1_1), roi)]), Qfr2 = et([type(v(e_1_1), roi), type(v(e_1_2), fils)]),
    assertion(\+ fidelite:divergence(Qen, Qfr1)), assertion(fidelite:divergence(Qen, Qfr2)),
    ligne_c9('99Z99', en, Qen, compilee, [], En), ligne_c9('99Z99', fr, Qfr1, compilee, [], Fr1), ligne_c9('99Z99', fr, Qfr2, partielle, [non_lie([v(e_1_1)])], Fr2),
    findall(Rs, ( member(Ordre, [[En, Fr1, Fr2], [En, Fr2, Fr1], [Fr2, Fr1, En], [Fr1, En, Fr2], [Fr2, En, Fr1], [Fr1, Fr2, En]]),
                  fidelite:corriger_voisinage(Ordre, Cs), maplist(resume_de_ligne, Cs, R0), msort(R0, Rs) ), Tous),
    sort(Tous, [Un]), assertion(length(Un, 3)),
    forall(member(_-_-_-St-R, Un), ( assertion(St == partielle), assertion(memberchk(divergence_des_langues, R)) )).
test(d1_c9_sans_divergence_aucune_ligne_ne_change_dans_aucun_ordre) :-
    Qen = et([type(v(e_1_1), king)]), Qfr = et([type(v(e_1_1), roi)]),
    ligne_c9('99Z99', en, Qen, compilee, [], En), ligne_c9('99Z99', fr, Qfr, compilee, [], Fr1), ligne_c9('99Z99', fr, Qfr, partielle, [non_lie([v(e_1_1)])], Fr2),
    forall(member(Ordre, [[En, Fr1, Fr2], [En, Fr2, Fr1], [Fr2, Fr1, En]]), ( fidelite:corriger_voisinage(Ordre, Cs), assertion(Cs == Ordre) )).
test(d1_c9_la_ligne_non_prise_en_charge_ne_compte_pas) :-
    Qen = et([type(v(e_1_1), king)]), Qfr = et([type(v(e_1_1), roi)]), Qnp = et([type(v(e_1_1), roi), type(v(e_1_2), fils)]),
    ligne_c9('99Z99', en, Qen, compilee, [], En), ligne_c9('99Z99', fr, Qfr, compilee, [], Fr), ligne_c9('99Z99', fr, Qnp, non_prise_en_charge, [construction_negative(x)], Np),
    forall(member(Ordre, [[En, Fr, Np], [En, Np, Fr], [Np, Fr, En]]), ( fidelite:corriger_voisinage(Ordre, Cs), assertion(Cs == Ordre) )).
test(d6_d_2_c22_d_typographique_avec_une_tete_c_star_de_la_base) :-
    F = et([type(v(e_1_2), 'destruction'), type(v(e_1_4), x), relation(v(e_1_2), 'd’', v(e_1_4))]),
    fidelite:genitif_de_nom_d_action('N', fr, F, Rs), assertion(Rs == [genitif_de_nom_d_action(e_1_2, e_1_4)]).

:- end_tests(reprise_base).
