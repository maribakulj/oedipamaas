:- encoding(utf8).
/*  NOYAU 0.4, TRANCHE 2 : individus et noms propres. Tests écrits d'après la spécification seule, indépendamment des
    implémentations :
      - docs/NOYAU_0_4.md : § 6 (primitives, `nom(X, Ks)` atome d'identité, R1, R2, « par la clé », négation d'un nom,
        distinction documentaire, INC-5, INC-6), § 2 (natures, incompatibilités), § 4 (la preuve, liens de tranche 2),
        § 5 (le vérificateur, V1 à V7 et le banc de mutations), § 7 (protocole), § 8 (« Tranche 2 », invariant), E8, arbitrage Q2 ;
      - docs/NOYAU.md (0.3, en vigueur pour ce que 0.4 ne modifie pas) : § 1 (distinction établie, documentaire, supposée),
        § 1.1 (ce que nie une assertion niée, liste de noms D24), § 4.1 (meme, distincts), § 4.3 (prémisses), § 4.4 (statuts) ;
      - les décisions de la propriétaire (06/12) : « les alias s'appliquent aux identifiants individuels seulement » ; « un
        individu nommé ne ferme pas le domaine. Le monde reste ouvert par défaut. Une fermeture doit reposer sur une
        information explicite et suffisante, conformément à D1 ».
    MISE À JOUR du 14/12 : l'arbitrage de la tranche 2 (docs/NOYAU_0_4.md, « Arbitrage de la tranche 2 (orchestrateur, 14/12) », § 6 réécrit,
    § 5 V6, § 8) tranche les ambiguïtés. Attendus requalifiés (ancien attendu, raison et article dans le commentaire du cas) :
    A (une liste de clés est une disjonction : sa négation demande que CHAQUE clé soit touchée), B/E1 (la prémisse d'un appui de nom est
    l'atome nom(R,[C]) lu dans LT, niée par la règle de négation d'un nom), C (Ret ne dépend que du contenu de l'hypothèse ; INC-6 par
    intersection), E/E2 (INV-K4 étendu aux désignations), F (INV-K5 : erreur nommée des moteurs, rejet `fondements` du vérificateur).
    Nouveau groupe : t2_arbitrage.
    Aucun attendu ne vient d'une sortie du code : chaque cas est tiré à la main des articles ci-dessus (le champ de commentaire
    de chaque cas cite l'article). Les K sont de petits modules synthétiques (aucun K Iconclass), construits ici : un module par
    (nom, mode), avec sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2,
    alias/2 (sur des IDENTIFIANTS), distincts/3, designe/3, retenu/3, lexique_partiel/1. Les graphes sont écrits à la main.

    INTERFACES SUPPOSÉES (celles de main, `git show 6c9eadb`, et du contrat) :
      satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(Statut, Elements, Complet))
      satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)], vue(Cert, Contra, NonCert, Fausses))
      satisfaction_reference:vue_reference/5, statut_reference/5 (même forme)
      verificateur:verifier(K, G, Q, LQ, Preuve, accepte | rejete(Raisons))
      preuve(Id, [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)], Regime, Sigma, [j(Chemin, Atome, Appui)], Hyps)
      liens de nom (§ 4) : designation(C, I0, [Chaine, …]) | designation_chaine(C, Chaine) | designation_par_cle(C) ; une
        Chaine est la liste des identifiants d'individus de I à J (des pas alias, dans les deux sens)
      hypothèses : hyp(designation, designation_supposee(O, Cle, Cles)), hyp(designation, negation_autre_designation(A)),
        hyp(identite, distinction_supposee(X, Y, N1, N2)), hyp(connaissance_*, connaissance(Fait, Prov, Cond))
    Si une de ces interfaces diffère de l'implémentation, c'est dit au rapport (ambiguïté du contrat), le test n'est pas ajusté.

    Ce qui est vérifié, par groupe de tests :
      t2_k_de_test            les K de ce banc respectent INV-K1 (fondement unique), K2, INV-K5 ; le vérificateur de ce banc
                              attrape un K qui les viole
      t2_r1_r2                R1, R2 (§ 6) : chaînes certaines, proposées, contestées ; directions de l'alias ; chaîne la moins hypothétique
      t2_par_la_cle           « par la clé » : toujours designation_supposee (P6) ; cas où elle est exclue
      t2_monde_ouvert         P7 : designation_supposee sauf exhaustif(designe) certain ; exhaustivité proposée ou postulée ; mode attestees_seules
      t2_negation_d_un_nom    négation certaine, possible, liste de clés (D24)
      t2_premisse_contestee   la prémisse d'un appui de nom n'est contestée que par un nom nié de MÊME FORME D'ORIGINE
      t2_distinction          distinction documentaire certaine (seule à réfuter meme, seule à donner (1,1)), distinction
                              seulement possible (ne réfute rien ; meme vrai sous negation_autre_designation), distincts(X,Y)
                              établie, documentaire, supposée
      t2_inc5_inc6            INC-5 et INC-6 : aucune preuve ne les viole ; une preuve forgée qui les viole est rejetée
      t2_invariants           sans individus ni convention : aucune conclusion par nom sans hypothèse ; INV-K5 ;
                              « Pâris » et « Paris » ; homographe interlangue ; convention de clé
      t2_g1_g4                G1 à G4 avec des noms (par cas et par propriété générée)
      t2_metamorphiques       renommer les identifiants ; ajouter un individu de même clé ; déclarer exhaustif(designe)
      t2_verificateur         le vérificateur accepte les preuves du moteur ; mutations du § 5 adaptées aux désignations
      t2_protocole            la nature `designation` est admise par le validateur du protocole
    Propriétés générées : OEDIPAMAAS_GRAINE_TRANCHE2 (entier ; graine du test « graine variable », défaut 20271214 ; l'autre
    test emploie la graine fixe 20261207) et OEDIPAMAAS_CAS_TRANCHE2 (nombre de cas, défaut 100). La graine est écrite sur
    la sortie d'erreur ; un échec donne la graine, l'indice du cas et le cas.  */
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/satisfaction_reference', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(random)).

:- discontiguous k2/2, k2_var/4, c2/9, mut2/4.

% =================================================================================================================
% LES K DE TEST
%   Faits : att(F) | prop(F) | cont(F) | post(Id, F) ; F : designe(L,Cle,I) | exhaustif(designe(L,Cle)) | alias(I1,I2)
%   | distincts(I1,I2,Src) | sens(L,Cat,Mot,N) | exhaustif(sens(L,Cat,Mot)) | inclus(A,B).
%   Fondements : att -> attestee(prov(essai)) ; prop -> hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai)) ;
%   cont -> hypothese(connaissance_contestee, prov(essai,[j_essai_1,j_essai_2]), conditions(L, essai)) ; post -> postulat(Id, prov(essai)).
%   L est la langue du fait (designe, exhaustif(designe)), sinon `toutes`.
% =================================================================================================================

k2(k_vide, []).

% Jésus (fr, clos) = Christ (en, clos), alias attesté entre identifiants
k2(k_jc, [att(designe(fr,'JESUS',i_jesus)), att(exhaustif(designe(fr,'JESUS'))),
          att(designe(en,'CHRIST',i_christ)), att(exhaustif(designe(en,'CHRIST'))),
          att(alias(i_jesus,i_christ))]).
k2_var(k_jc_alias_prop,  k_jc, [att(alias(i_jesus,i_christ))], [prop(alias(i_jesus,i_christ))]).
k2_var(k_jc_alias_cont,  k_jc, [att(alias(i_jesus,i_christ))], [cont(alias(i_jesus,i_christ))]).
k2_var(k_jc_alias_inv,   k_jc, [att(alias(i_jesus,i_christ))], [att(alias(i_christ,i_jesus))]).
k2_var(k_jc_ouvert,      k_jc, [att(exhaustif(designe(fr,'JESUS')))], []).
k2_var(k_jc_ouvert_prop, k_jc, [att(exhaustif(designe(fr,'JESUS')))], [prop(exhaustif(designe(fr,'JESUS')))]).
k2_var(k_jc_ouvert_post, k_jc, [att(exhaustif(designe(fr,'JESUS')))], [post(conv_cle, exhaustif(designe(fr,'JESUS')))]).
k2_var(k_jc_cibles_ouvertes, k_jc, [att(exhaustif(designe(en,'CHRIST')))], []).
k2_var(k_jc_sans_alias,  k_jc, [att(alias(i_jesus,i_christ))], []).
% la désignation elle-même (et sa clôture) n'est que proposée
k2_var(k_jc_designe_prop, k_jc, [att(designe(fr,'JESUS',i_jesus)), att(exhaustif(designe(fr,'JESUS')))],
       [prop(designe(fr,'JESUS',i_jesus)), prop(exhaustif(designe(fr,'JESUS')))]).
% Jésus et Christ par un intermédiaire (alias dans les deux sens, transitif : D33)
k2(k_jc_chaine, [att(designe(fr,'JESUS',i_jesus)), att(exhaustif(designe(fr,'JESUS'))),
                 att(designe(en,'CHRIST',i_christ)), att(exhaustif(designe(en,'CHRIST'))),
                 att(alias(i_m,i_jesus)), att(alias(i_m,i_christ))]).
k2_var(k_jc_chaine_milieu_prop, k_jc_chaine, [att(alias(i_m,i_christ))], [prop(alias(i_m,i_christ))]).
% Jésus, Christ et le Messie (deux clés de requête pour le même individu : liste de noms, D24)
k2(k_jcm, [att(designe(fr,'JESUS',i_jesus)), att(exhaustif(designe(fr,'JESUS'))),
           att(designe(en,'CHRIST',i_christ)), att(exhaustif(designe(en,'CHRIST'))),
           att(designe(en,'MESSIAH',i_messie)), att(exhaustif(designe(en,'MESSIAH'))),
           att(designe(en,'DAVID',i_david)), att(exhaustif(designe(en,'DAVID'))),
           att(alias(i_jesus,i_christ)), att(alias(i_jesus,i_messie))]).

% une chaîne de quatre individus (alias dans des sens mêlés) : début, milieu, fin d'une chaîne
k2(k_ch3, [att(designe(fr,'DEB',i_0)), att(exhaustif(designe(fr,'DEB'))),
           att(designe(en,'FIN',i_3)), att(exhaustif(designe(en,'FIN'))),
           att(alias(i_1,i_0)), att(alias(i_1,i_2)), att(alias(i_3,i_2))]).
k2_var(k_ch3_debut, k_ch3, [att(alias(i_1,i_0))], [prop(alias(i_1,i_0))]).
k2_var(k_ch3_milieu, k_ch3, [att(alias(i_1,i_2))], [cont(alias(i_1,i_2))]).
k2_var(k_ch3_fin, k_ch3, [att(alias(i_3,i_2))], [prop(alias(i_3,i_2))]).
% un raccourci proposé et une chaîne longue certaine : la chaîne canonique est la moins hypothétique
k2_var(k_ch3_raccourci, k_ch3, [], [prop(alias(i_0,i_3))]).

% deux Jean (fr, clos) et deux John (en, clos), alias apparié : R1 sur un domaine de deux individus
k2(k_jean, [att(designe(fr,'JEAN',i_a)), att(designe(fr,'JEAN',i_b)), att(exhaustif(designe(fr,'JEAN'))),
            att(designe(en,'JOHN',i_x)), att(designe(en,'JOHN',i_y)), att(exhaustif(designe(en,'JOHN'))),
            att(alias(i_a,i_x)), att(alias(i_b,i_y))]).
k2_var(k_jean_ouvert, k_jean, [att(exhaustif(designe(fr,'JEAN')))], []).
k2_var(k_jean_alias_prop, k_jean, [att(alias(i_b,i_y))], [prop(alias(i_b,i_y))]).
k2_var(k_jean_alias_cont, k_jean, [att(alias(i_b,i_y))], [cont(alias(i_b,i_y))]).
k2_var(k_jean_un_seul_alias, k_jean, [att(alias(i_b,i_y))], []).
% arbitrage de la tranche 2 : Jésus et Christ en français, chacun clos, alias attesté ; Barabbas clos, sans lien
k2(k_jcb_fr, [att(designe(fr,'JESUS',i_jesus)), att(exhaustif(designe(fr,'JESUS'))),
              att(designe(fr,'CHRIST',i_christ)), att(exhaustif(designe(fr,'CHRIST'))),
              att(alias(i_jesus,i_christ)),
              att(designe(fr,'BARABBAS',i_barabbas)), att(exhaustif(designe(fr,'BARABBAS')))]).
k2_var(k_jcb_fr_prop, k_jcb_fr, [att(alias(i_jesus,i_christ))], [prop(alias(i_jesus,i_christ))]).
% Jean (fr) : clôture par postulat déclarée sur {i_a, i_b}, i_b seulement proposé ; John (en) clos ; i_a = i_x
k2(k_jean_post, [post(conv_jean, exhaustif(designe(fr,'JEAN'))), att(designe(fr,'JEAN',i_a)), prop(designe(fr,'JEAN',i_b)),
                 att(designe(en,'JOHN',i_x)), att(exhaustif(designe(en,'JOHN'))), att(alias(i_a,i_x))]).
% arbitrage 2 : clés d'une liste sans individu côté requête (UN n'a aucun individu en français) ; Simon, Pierre (apôtre, ermite), Barabbas ; Saul
k2(k_trois_un, [att(designe(fr,'TROIS',i3)), att(exhaustif(designe(fr,'TROIS'))),
                att(designe(en,'UN',i3)), post(p_exh, exhaustif(designe(en,'UN')))]).
k2(k_simon, [att(designe(fr,'PIERRE',i_ap)), att(designe(fr,'PIERRE',i_er)), att(exhaustif(designe(fr,'PIERRE'))),
             att(designe(fr,'SIMON',i_ap)), att(exhaustif(designe(fr,'SIMON'))),
             att(designe(fr,'ERMITE',i_er)), att(exhaustif(designe(fr,'ERMITE'))),
             att(designe(fr,'B',i_b)), att(exhaustif(designe(fr,'B')))]).
k2(k_saul_ouvert, [att(designe(en,'DAVID',i_d)), att(exhaustif(designe(en,'DAVID'))),
                   att(designe(en,'GOLIATH',i_g)), att(exhaustif(designe(en,'GOLIATH'))),
                   att(distincts(i_d,i_g,bible)), att(designe(en,'SAUL',i_s))]).
k2(k_saul_clos, [att(designe(en,'SAUL',i_s)), att(exhaustif(designe(en,'SAUL')))]).
k2(k_saul_clos_deux, [att(designe(en,'SAUL',i_s)), att(designe(en,'SAUL',i_t)), att(exhaustif(designe(en,'SAUL')))]).
k2(k_u_w_clos, [att(designe(en,'A',i_u)), att(exhaustif(designe(en,'A'))), att(designe(en,'C',i_w)), att(exhaustif(designe(en,'C')))]).
% INC-6 par intersection : P désigne {i1, i2}, Q désigne {i2}, S désigne {i3} (variantes : S désigne i2, ou i1)
k2(k_i6, [att(designe(en,'P',i1)), att(designe(en,'P',i2)), att(designe(en,'Q',i2)), att(designe(en,'S',i3))]).
k2(k_jean_r2_prop, [att(designe(fr,'JEAN',i_a)), att(designe(fr,'JEAN',i_b)), att(exhaustif(designe(fr,'JEAN'))),
                    att(designe(en,'JOHN',i_x)), att(designe(en,'JOHN',i_y)), att(exhaustif(designe(en,'JOHN'))),
                    prop(alias(i_a,i_x))]).

% Tobie : aucun individu / un individu non clos / un individu clos / langues différentes
k2(k_tobie_ouvert, [att(designe(fr,'TOBIE',i_t))]).
k2(k_tobie_clos,   [att(designe(fr,'TOBIE',i_t)), att(exhaustif(designe(fr,'TOBIE')))]).
% Dom(LT, C) clos non vide, Dom(LQ, C) = un autre individu, aucun alias
k2(k_tob_lt_clos, [att(designe(fr,'TOBIE',i_t1)), att(exhaustif(designe(fr,'TOBIE'))), att(designe(en,'TOBIE',i_t2))]).
% Dom(LQ, C) clos non vide, Dom(LT, C) ouvert
k2(k_tob_lq_clos, [att(designe(fr,'TOBIE',i_t1)), att(designe(en,'TOBIE',i_t2)), att(exhaustif(designe(en,'TOBIE')))]).
% les deux ouverts, deux individus sans alias : l'égalité de clés ne donne qu'une hypothèse de désignation
k2(k_tob_ouverts, [att(designe(fr,'TOBIE',i_t1)), att(designe(en,'TOBIE',i_t2))]).

% Pâris (le Troyen) et Paris (la ville) : même clé, deux individus ; chacun a une clé propre en anglais
k2(k_paris, [att(designe(fr,'PARIS',i_paris_ville)), att(designe(fr,'PARIS',i_paris_troyen)),
             att(exhaustif(designe(fr,'PARIS'))),
             att(designe(en,'PARIS_CITY',i_paris_ville)), att(exhaustif(designe(en,'PARIS_CITY'))),
             att(designe(en,'PARIS_TROJAN',i_paris_troyen)), att(exhaustif(designe(en,'PARIS_TROJAN')))]).
k2_var(k_paris_dist, k_paris, [], [att(distincts(i_paris_ville,i_paris_troyen,atlas))]).

% homographe interlangue : « Paris » désigne un individu en français, un autre en anglais ; « pain » (fr) / pain (en)
k2(k_homo, [att(designe(fr,'PARIS',i_pf)), att(exhaustif(designe(fr,'PARIS'))),
            att(designe(en,'PARIS',i_pe)), att(exhaustif(designe(en,'PARIS'))),
            att(sens(fr,n,pain,c_pain_aliment)), att(exhaustif(sens(fr,n,pain))),
            att(sens(en,n,pain,c_douleur)), att(exhaustif(sens(en,n,pain)))]).

% negation : Jésus/Christ dans une seule langue (Christ non clos), puis clos
k2(k_kn, [att(designe(fr,'JESUS',i_j)), att(exhaustif(designe(fr,'JESUS'))),
          att(designe(fr,'CHRIST',i_c)), att(alias(i_j,i_c))]).
k2_var(k_kn_clos, k_kn, [], [att(exhaustif(designe(fr,'CHRIST')))]).
k2(k_kn2, [att(designe(fr,'JESUS',i_j)), att(designe(fr,'CHRIST',i_c)), att(alias(i_j,i_c))]).   % rien n'est clos

% David / Goliath (en) : clos, distinction attestée ; variantes
k2(k_dg, [att(designe(en,'DAVID',i_david)), att(exhaustif(designe(en,'DAVID'))),
          att(designe(en,'GOLIATH',i_goliath)), att(exhaustif(designe(en,'GOLIATH'))),
          att(distincts(i_david,i_goliath,bible))]).
k2_var(k_dg_inv,   k_dg, [att(distincts(i_david,i_goliath,bible))], [att(distincts(i_goliath,i_david,bible))]).
k2_var(k_dg_prop,  k_dg, [att(distincts(i_david,i_goliath,bible))], [prop(distincts(i_david,i_goliath,bible))]).
k2_var(k_dg_post,  k_dg, [att(distincts(i_david,i_goliath,bible))], [post(conv_dist, distincts(i_david,i_goliath,bible))]).
k2_var(k_dg_david_clos, k_dg, [att(exhaustif(designe(en,'GOLIATH')))], []).
% (c4473a2) david clos, goliath ouvert, les deux individus reliés par un alias seulement proposé (INV-K5 : non certain)
k2_var(k_dg_david_clos_alias_prop, k_dg_david_clos, [], [prop(alias(i_david,i_goliath))]).
k2_var(k_dg_ouvert, k_dg, [att(exhaustif(designe(en,'DAVID'))), att(exhaustif(designe(en,'GOLIATH')))], []).
k2_var(k_dg_clos_prop, k_dg, [att(exhaustif(designe(en,'GOLIATH')))], [prop(exhaustif(designe(en,'GOLIATH')))]).
% Abel / Caïn : jamais clos (t2_08)
k2(k_ac, [att(designe(en,'ABEL',i_abel)), att(designe(en,'CAIN',i_cain)), att(distincts(i_abel,i_cain,bible))]).
k2_var(k_ac_abel_clos, k_ac, [], [att(exhaustif(designe(en,'ABEL')))]).
% (c4473a2) même K, les deux individus reliés par un alias seulement proposé (alias quelconque : INC-5 ne s'applique pas ; INV-K5 : l'alias
% n'est pas certain)
k2_var(k_ac_abel_clos_alias_prop, k_ac_abel_clos, [], [prop(alias(i_abel,i_cain))]).
k2_var(k_ac_alias, k_ac, [att(distincts(i_abel,i_cain,bible))], [att(alias(i_abel,i_cain))]).
k2_var(k_ac_sans_dist, k_ac, [att(distincts(i_abel,i_cain,bible))], []).
% deux noms d'un même individu, clés différentes
k2(k_pierre_simon, [att(designe(fr,'PIERRE',i_p)), att(designe(fr,'SIMON',i_p))]).
k2(k_david_ouvert_alias, [att(designe(en,'DAVID',i_david)), att(designe(en,'GOLIATH',i_goliath)), att(distincts(i_david,i_goliath,bible)),
                          att(designe(en,'DAVID2',i_david2)), att(alias(i_david,i_david2))]).

% une chaîne de trois noms pour des classes à noms coréférents
k2(k_triple, [att(designe(fr,'UN',i_1)), att(designe(fr,'DEUX',i_2)), att(designe(fr,'TROIS',i_3)),
              att(alias(i_1,i_2)), att(alias(i_2,i_3))]).

% convention d'essai (comparaison avec 0.3 seulement) : un individu cle(C) par clé, désignation exhaustive par postulat
k2(k_convention, []).    % le module est construit à part (règles, voir t2_construire_convention/1)

% K violant INV-K5 (alias certain entre deux individus certainement distincts), et variantes admises
k2(k_k5_viole, [att(designe(fr,'X1',i_a)), att(designe(fr,'Y1',i_b)), att(alias(i_a,i_b)), att(distincts(i_a,i_b,src))]).
k2(k_k5_alias_prop, [att(designe(fr,'X1',i_a)), att(designe(fr,'Y1',i_b)), prop(alias(i_a,i_b)), att(distincts(i_a,i_b,src))]).
k2(k_k5_dist_prop, [att(designe(fr,'X1',i_a)), att(designe(fr,'Y1',i_b)), att(alias(i_a,i_b)), prop(distincts(i_a,i_b,src))]).
k2(k_k5_alias_post, [att(designe(fr,'X1',i_a)), att(designe(fr,'Y1',i_b)), post(conv, alias(i_a,i_b)), att(distincts(i_a,i_b,src))]).

t2_faits_de(Nom, Faits) :- k2(Nom, Faits), !.
t2_faits_de(Nom, Faits) :-
    k2_var(Nom, Base, Retirer, Ajouter), !, t2_faits_de(Base, F0),
    subtract(F0, Retirer, F1), append(F1, Ajouter, Faits).

% ---- le constructeur de K -------------------------------------------------------------------------------------------

t2_fait(att(F), F). t2_fait(prop(F), F). t2_fait(cont(F), F). t2_fait(post(_, F), F).
t2_certain_e(att(_)). t2_certain_e(post(_, _)).

t2_langue(F, L) :-
    (   F = designe(L0, _, _) -> L = L0
    ;   F = exhaustif(designe(L0, _)) -> L = L0
    ;   F = sens(L0, _, _, _) -> L = L0
    ;   F = exhaustif(sens(L0, _, _)) -> L = L0
    ;   L = toutes
    ).
t2_fondement(att(_), _, attestee(prov(essai))).
t2_fondement(prop(_), F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))) :- t2_langue(F, L).
t2_fondement(cont(_), F, hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(L, essai))) :- t2_langue(F, L).
t2_fondement(post(I, _), _, postulat(I, prov(essai))).
t2_certain_fo(attestee(_)). t2_certain_fo(postulat(_, _)).

t2_visibles(complet, Fs, Fs).
% attestees_seules : les faits certains seulement ; INV-K4 étendu aux désignations (docs/NOYAU_0_4.md, § 6, arbitrage de la tranche 2, point E) :
% une clé (L, Cle) dont un designe(L, Cle, I) non certain est retiré garde ses designe certains et n'a AUCUN exhaustif(designe(L, Cle))
% visible, même certain (sinon la clôture, postulée sur le domaine complet, vaudrait sur un domaine amputé)
t2_visibles(attestees_seules, Fs, Vis) :-
    findall(L-C, ( member(E, Fs), \+ t2_certain_e(E), t2_fait(E, designe(L, C, _)) ), A0), sort(A0, Amputees),
    include(t2_exh_gardee(Amputees), Fs, Vis).
t2_exh_gardee(Amputees, E) :- t2_certain_e(E), \+ ( t2_fait(E, exhaustif(designe(L, C))), memberchk(L-C, Amputees) ).

t2_preds([sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2, alias/2,
          distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]).

% la clé de nom : capitales sans accents (« Pâris » et « Paris » ont la même clé : capitales sans accents, NOYAU.md § 2)
t2_cle(Nom, Cle) :-
    atom_string(Nom, S), string_codes(S, Cs0), maplist(t2_sans_accent, Cs0, Cs1), string_codes(S1, Cs1),
    string_upper(S1, U), atom_string(Cle, U).
t2_sans_accent(C0, C) :-
    atom_codes(Avec, [C0]),
    (   sub_atom('àâäáéèêëíîïôöóûüùúçÀÂÄÉÈÊËÎÏÔÖÛÜÙÇ', I, 1, _, Avec), sub_atom('aaaaeeeeiiiooouuuucAAAEEEEIIOOUUUC', I, 1, _, Sans)
    ->  atom_codes(Sans, [C])
    ;   C = C0
    ).

t2_construire(M, VNom, Mode, Fs) :-
    t2_preds(Ps), forall(member(N/A, Ps), ( dynamic(M:N/A), functor(H, N, A), retractall(M:H) )),
    t2_visibles(Mode, Fs, Vis),
    assertz(M:perimetre(essai)),
    assertz(M:version(t2_essai(VNom, Mode))),
    assertz(M:(cle_de_nom(X, C) :- user:t2_cle(X, C))),
    forall(member(E, Vis), t2_enregistrer(M, E)),
    findall(N, ( member(E, Vis), t2_fait(E, F), t2_noeud(F, N) ), Ns0), sort(Ns0, Ns),
    forall(member(N, Ns), assertz(M:concept(N))).
t2_enregistrer(M, E) :-
    t2_fait(E, F), t2_fondement(E, F, Fo),
    assertz(M:F), assertz(M:fondement(F, Fo)),
    (   F = inclus(A, B) -> assertz(M:sous(A, B)), assertz(M:fondement(sous(A, B), Fo)) ; true ).
t2_noeud(sens(_, _, _, N), N).
t2_noeud(inclus(A, _), A). t2_noeud(inclus(_, B), B).

% le module de K pour un nom et un mode (construit une fois)
t2_k(Nom, Mode, M) :-
    atomic_list_concat([t2k, Nom, Mode], '_', M),
    (   current_module(M) -> true
    ;   Nom == k_convention -> t2_construire_convention(M)
    ;   t2_faits_de(Nom, Fs), t2_construire(M, Nom, Mode, Fs)
    ).

% la convention de clé (§ 8, tranche 2 : comparaison avec 0.3 seulement) : cle(C) désigne C dans toute langue, exhaustivement, par postulat
t2_construire_convention(M) :-
    t2_preds(Ps), forall(member(N/A, Ps), dynamic(M:N/A)),
    assertz(M:perimetre(essai)), assertz(M:version(t2_essai(k_convention, complet))),
    assertz(M:(cle_de_nom(X, C) :- user:t2_cle(X, C))),
    assertz(M:(designe(_, C, cle(C)) :- nonvar(C))),
    assertz(M:(exhaustif(designe(_, C)) :- nonvar(C))),
    assertz(M:(fondement(designe(_, C, cle(C)), postulat('convention:cle', prov(essai))) :- nonvar(C))),
    assertz(M:(fondement(exhaustif(designe(_, C)), postulat('convention:cle', prov(essai))) :- nonvar(C))).

% =================================================================================================================
% LES GRAPHES (comme tests/plunit/donnees_noyau04/t_harnais.pl, rédigés ici : entite/3, nom/4, coref/2, distinct/2 et les
% marqueurs neg/1, mod/2, por/2, enon/2 ; qualificatifs par défaut : pos, affirme, represente, auteur)
% =================================================================================================================

t2_graphe(LT, Fs0, G) :-
    exclude(t2_marqueur, Fs0, Fs1), include(t2_marqueur, Fs0, Ms),
    findall(A, ( member(F, Fs1), t2_ident(F, A) ), As),
    findall(Q, ( member(A, As), t2_qualif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs1), t2_ident(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(LT, inconnu)], Fs1, Qs, Ps], G).
t2_marqueur(neg(_)). t2_marqueur(mod(_, _)). t2_marqueur(por(_, _)). t2_marqueur(enon(_, _)).
t2_ident(entite(A, _, _), A). t2_ident(nom(A, _, _, _), A).
t2_qualif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
t2_qualif(A, Ms, modalite(A, M)) :- ( memberchk(mod(A, M), Ms) -> true ; M = affirme ).
t2_qualif(A, Ms, portee(A, P)) :- ( memberchk(por(A, P), Ms) -> true ; P = represente ).
t2_qualif(A, Ms, enonciateur(A, Q)) :- ( memberchk(enon(A, Q), Ms) -> true ; Q = auteur ).

% =================================================================================================================
% LES APPELS
% =================================================================================================================

% une preuve forgée (versions et empreinte de K et du graphe donnés)
t2_forge(K, G, LT, LQ, Sigma, Js, Hs, preuve(q, [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)], figuration, Sigma, Js, Hs1)) :-
    K:version(Vk), satisfaction:empreinte(G, H), sort(Hs, Hs1).
t2_appel(K, G, Q, LQ, R) :- satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R).
t2_vue(K, G, Q, LQ, V) :- satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)], V).
t2_vue_ref(K, G, Q, LQ, V) :- satisfaction_reference:vue_reference(K, G, Q, [langue_requete(LQ)], V).
t2_statut_ref(K, G, Q, LQ, S) :- satisfaction_reference:statut_reference(K, G, Q, [langue_requete(LQ)], S).
t2_verif(K, G, Q, LQ, P, V) :- verificateur:verifier(K, G, Q, LQ, P, V).
t2_preuve(preuve(_, _, _, _, _, _)).
t2_preuves(Els, Ps) :- include(t2_preuve, Els, Ps).

t2_signaler(Nom, Pbs) :-
    length(Pbs, N),
    (   N =:= 0 -> true
    ;   format(user_error, "~w : ~d écart(s)~n", [Nom, N]),
        forall(( nth1(I, Pbs, P), I =< 8 ), format(user_error, "  ~q~n", [P]))
    ).

% =================================================================================================================
% LES CAS : c2(Id, K, Mode, LT, LQ, Faits du graphe, Requete, a(Statut, Spec), Extras)
%   Spec (hypothèses, pour etablie et etablie_sous_hypotheses) : exact(Hs) | nat(Natures) | nat_dans(Natures) | contient(Patrons)
%     | sans(Patrons) | et(Specs) | rien ; pour ecartee : fond(Fondements) ; sinon rien.
%   Extras : lien(Patron) (l'un des liens des preuves unifie), pas_lien(Patron), contrainte(Patron), pas_contrainte(Patron).
%   Chaque cas est joué sur : le moteur optimisé, le moteur de référence (même vue), le vérificateur (chaque preuve acceptée),
%   la forme des hypothèses, et les contrôles de spécification sur les preuves (liens, hypothèses de désignation, G1/G2, INC-5/6).
% =================================================================================================================

% le graphe type : une entité « homme » portant un nom
g_nom(Nom, [entite(e1, homme, p_1), nom(n1, e1, Nom, p_2)]).
g_nom_neg(Nom, [entite(e1, homme, p_1), nom(n1, e1, Nom, p_2), neg(n1)]).
g_deux([entite(e1, homme, p_1), nom(n1, e1, A, p_2), entite(e2, femme, p_3), nom(n2, e2, B, p_4)], A, B).
g_dg([entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, femme, p_3), nom(n2, e2, goliath, p_4)]).
g_ac([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), entite(e2, femme, p_3), nom(n2, e2, cain, p_4)]).
g_dg_meme_classe([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
g_ac_meme_classe([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)]).

hyp_supp(O, C, Ks, hyp(designation, designation_supposee(O, C, Ks))).
hyp_conn(Nat, Fait, Prov, Cond, hyp(Nat, connaissance(Fait, Prov, Cond))).

% ---- R1 -----------------------------------------------------------------------------------------------------------------
% R1, cas positif (t2_01) : domaine clos et attesté, chaîne attestée : identité certaine, aucune hypothèse
c2(r1_jesus_christ_certain, k_jc, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(etablie, exact([])), [lien(designation('JESUS', _, _))]) :-
    g_nom(jesus, F).
% R1 : la chaîne dans l'autre sens (alias(Christ, Jésus)) : l'alias est clos par le noyau (D33), symétrique
c2(r1_alias_sens_inverse, k_jc_alias_inv, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(etablie, exact([])), []) :-
    g_nom(jesus, F).
% R1, la chaîne est celle de l'alias proposé : hypothèse de connaissance (t2_02), nature non_attestee
c2(r1_alias_propose, k_jc_alias_prop, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_non_attestee, connaissance(alias(i_jesus, i_christ), prov(essai), conditions(toutes, essai)))])), []) :-
    g_nom(jesus, F).
% R1, alias contesté : nature connaissance_contestee, provenance = les jugements qui se contredisent (§ 1.2)
c2(r1_alias_conteste, k_jc_alias_cont, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_contestee, connaissance(alias(i_jesus, i_christ), prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))])), []) :-
    g_nom(jesus, F).
% R1 sur un domaine de deux individus : chacun a sa chaîne (limite : domaine à plusieurs éléments)
c2(r1_deux_individus_clos, k_jean, complet, fr, en, F, requete(q, nom(v(x), ['JOHN'])), a(etablie, exact([])), [lien(designation('JEAN', _, [_, _]))]) :-
    g_nom(jean, F).
% R1 sur deux individus, domaine non clos : monde ouvert, designation_supposee
c2(r1_deux_individus_ouvert, k_jean_ouvert, complet, fr, en, F, requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN']))])), []) :-
    g_nom(jean, F).
% R1 sur deux individus, un alias proposé : la connaissance de la chaîne de cet individu seulement
c2(r1_deux_individus_alias_propose, k_jean_alias_prop, complet, fr, en, F, requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_non_attestee, connaissance(alias(i_b, i_y), prov(essai), conditions(toutes, essai)))])), []) :-
    g_nom(jean, F).
c2(r1_deux_individus_alias_conteste, k_jean_alias_cont, complet, fr, en, F, requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_contestee, connaissance(alias(i_b, i_y), prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))])), []) :-
    g_nom(jean, F).
% R1 : la liste de clés est une disjonction ; une clé qui ne désigne aucun individu n'ôte rien
c2(r1_liste_de_cles, k_jean, complet, fr, en, F, requete(q, nom(v(x), ['ZZZ', 'JOHN'])), a(etablie, exact([])), []) :- g_nom(jean, F).
% R1, chaîne par un intermédiaire (alias dans les deux sens), certain
c2(r1_chaine_par_intermediaire, k_jc_chaine, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(etablie, exact([])), []) :- g_nom(jesus, F).
% R1, la chaîne passe par un pas non certain au milieu : l'hypothèse de ce pas seulement (G2)
c2(r1_chaine_milieu_propose, k_jc_chaine_milieu_prop, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_non_attestee, connaissance(alias(i_m, i_christ), prov(essai), conditions(toutes, essai)))])), []) :-
    g_nom(jesus, F).
% chaîne de quatre individus, un pas non certain au début / au milieu / à la fin (chacun, son hypothèse)
c2(r1_chaine3_debut, k_ch3_debut, complet, fr, en, F, requete(q, nom(v(x), ['FIN'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_non_attestee, connaissance(alias(i_1, i_0), prov(essai), conditions(toutes, essai)))])), []) :- g_nom(deb, F).
c2(r1_chaine3_milieu, k_ch3_milieu, complet, fr, en, F, requete(q, nom(v(x), ['FIN'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_contestee, connaissance(alias(i_1, i_2), prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))])), []) :- g_nom(deb, F).
c2(r1_chaine3_fin, k_ch3_fin, complet, fr, en, F, requete(q, nom(v(x), ['FIN'])),
   a(etablie_sous_hypotheses, exact([hyp(connaissance_non_attestee, connaissance(alias(i_3, i_2), prov(essai), conditions(toutes, essai)))])), []) :- g_nom(deb, F).
c2(r1_chaine3_certaine, k_ch3, complet, fr, en, F, requete(q, nom(v(x), ['FIN'])), a(etablie, exact([])), []) :- g_nom(deb, F).
% la chaîne canonique : un raccourci proposé n'est pas préféré à la chaîne longue certaine (moins d'hypothèses d'abord, § 3.2)
c2(r1_chaine_canonique_la_moins_hypothetique, k_ch3_raccourci, complet, fr, en, F, requete(q, nom(v(x), ['FIN'])), a(etablie, exact([])), []) :-
    g_nom(deb, F).
% R1, désignation certaine mais exhaustivité postulée : le postulat est certain (§ 1.2)
c2(r1_exhaustivite_postulee, k_jc_ouvert_post, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(etablie, exact([])), []) :- g_nom(jesus, F).

% ---- R2 -----------------------------------------------------------------------------------------------------------------
% R2 (t2_04) : Pierre désigne l'apôtre ou l'ermite ; une chaîne existe pour l'apôtre seulement : designation_chaine + supposée
c2(r2_pierre_deux_individus, k_pierre, complet, fr, en, F, requete(q, nom(v(x), ['PETER'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'PIERRE', ['PETER']))])), [lien(designation_chaine('PIERRE', _)), pas_lien(designation(_, _, _))]) :-
    g_nom(pierre, F).
% R2 : même avec un domaine CLOS, designation_supposee reste (R2 la porte toujours)
c2(r2_domaine_clos_un_sans_chaine, k_jean_un_seul_alias, complet, fr, en, F, requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN']))])), [lien(designation_chaine('JEAN', _)), pas_lien(designation(_, _, _))]) :-
    g_nom(jean, F).
% R2 avec un alias proposé : designation_supposee ET les hypothèses de connaissance de la chaîne
c2(r2_alias_propose, k_jean_r2_prop, complet, fr, en, F, requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN'])),
                                     hyp(connaissance_non_attestee, connaissance(alias(i_a, i_x), prov(essai), conditions(toutes, essai)))])), [lien(designation_chaine('JEAN', _))]) :-
    g_nom(jean, F).
% négatif : aucune chaîne, aucune clé commune : rien n'est établi
c2(r2_aucune_chaine, k_jc_sans_alias, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom(jesus, F).
% négatif : le nom du texte est inconnu de K et n'est pas une clé de la requête
c2(r2_nom_inconnu_hors_requete, k_jc, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom(moise, F).
% négatif : un nom clos et attesté mais d'un autre individu que ceux visés
c2(r2_autre_individu_clos, k_jcm, complet, fr, en, F, requete(q, nom(v(x), ['DAVID'])), a(inconnue, rien), []) :- g_nom(jesus, F).

k2(k_pierre, [att(designe(fr,'PIERRE',i_apotre)), att(designe(fr,'PIERRE',i_ermite)),
              att(designe(en,'PETER',i_apotre)), att(exhaustif(designe(en,'PETER')))]).

% ---- par la clé (P6) -----------------------------------------------------------------------------------------------------
% t2_05 : aucun individu : l'égalité de clés ne vaut qu'une hypothèse de désignation, jamais une preuve d'identité
c2(cle_sans_individu, k_vide, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIE'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))])), [lien(designation_par_cle('TOBIE'))]) :-
    g_nom(tobie, F).
% la même, d'une langue de texte à une autre langue de requête
c2(cle_sans_individu_langues_differentes, k_vide, complet, en, fr, F, requete(q, nom(v(x), ['TOBIE'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))])), [lien(designation_par_cle('TOBIE'))]) :-
    g_nom(tobie, F).
% la clé de nom est celle de K (« Pâris » et « PARIS » : capitales sans accents) : même clé donc par la clé
c2(cle_accent_normalise, k_vide, complet, fr, fr, F, requete(q, nom(v(x), ['PARIS'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS']))])), []) :-
    g_nom('Pâris', F).
% un individu connu mais non clos : toujours designation_supposee (l'individu nommé ne ferme pas le domaine)
c2(cle_individu_non_clos, k_tobie_ouvert, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIE'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))])), []) :-
    g_nom(tobie, F).
% limite : le domaine du texte est clos et non vide : la clé ne suffit plus, R1 s'applique : identité certaine
c2(cle_domaine_clos_r1, k_tobie_clos, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIE'])), a(etablie, exact([])), [pas_lien(designation_par_cle(_))]) :-
    g_nom(tobie, F).
% négatif : la clé du texte n'est pas une clé de la requête
c2(cle_hors_requete, k_vide, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIAS'])), a(inconnue, rien), []) :- g_nom(tobie, F).
% négatif : Dom(LT, C) clos non vide, mais l'individu de LQ pour la même clé est un autre : aucune chaîne, pas de « par la clé »
c2(cle_lt_clos_individus_differents, k_tob_lt_clos, complet, fr, en, F, requete(q, nom(v(x), ['TOBIE'])), a(inconnue, rien), []) :- g_nom(tobie, F).
% négatif : Dom(LQ, C) clos non vide, Dom(LT, C) ouvert, individus différents : de même
c2(cle_lq_clos_individus_differents, k_tob_lq_clos, complet, fr, en, F, requete(q, nom(v(x), ['TOBIE'])), a(inconnue, rien), []) :- g_nom(tobie, F).
% positif : les deux domaines ouverts, deux individus sans alias : par la clé, avec designation_supposee
c2(cle_deux_domaines_ouverts, k_tob_ouverts, complet, fr, en, F, requete(q, nom(v(x), ['TOBIE'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))])), [lien(designation_par_cle('TOBIE'))]) :-
    g_nom(tobie, F).
% la clé figure dans une liste de clés : par la clé aussi (D24 : disjonction). REQUALIFIÉ (§ 6, « Arbitrage de la tranche 2, suite », A corrigée) :
% un appui passe par UNE clé Kq et ses hypothèses s'écrivent avec [Kq]. ANCIEN ATTENDU : designation_supposee(n1,'TOBIE',['AUTRE','TOBIE']).
c2(cle_dans_une_liste, k_vide, complet, fr, fr, F, requete(q, nom(v(x), ['AUTRE', 'TOBIE'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))])), [lien(designation_par_cle('TOBIE'))]) :-
    g_nom(tobie, F).

% ---- le monde ouvert (P7) --------------------------------------------------------------------------------------------------
% t2_03 : sans clôture déclarée, Jésus peut désigner un individu que K ne connaît pas
c2(ouvert_jesus_sans_cloture, k_jc_ouvert, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))])), [lien(designation('JESUS', _, _))]) :-
    g_nom(jesus, F).
% exhaustivité seulement proposée : pas certaine, designation_supposee reste (« une information explicite et suffisante », D1)
c2(ouvert_exhaustivite_proposee, k_jc_ouvert_prop, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, et([contient([hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))]),
                                  nat_dans([designation, connaissance_non_attestee])])), []) :-
    g_nom(jesus, F).
% en attestees_seules, une exhaustivité proposée est invisible : designation_supposee et rien d'autre (aucune connaissance)
c2(ouvert_exhaustivite_proposee_attestees_seules, k_jc_ouvert_prop, attestees_seules, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))])), []) :-
    g_nom(jesus, F).
% la désignation elle-même seulement proposée : une hypothèse de connaissance sur ce fait (§ 1.1 : designe est un fait ;
% § 3.2 par analogie) ; la clôture proposée ne ferme rien : designation_supposee. (INTERPRÉTATION : voir le rapport)
c2(ouvert_designation_proposee, k_jc_designe_prop, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, et([contient([hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))]),
                                  contient([hyp(connaissance_non_attestee, connaissance(designe(fr, 'JESUS', i_jesus), prov(essai), conditions(fr, essai)))])])), []) :-
    g_nom(jesus, F).
% limite : le domaine ne compte qu'un individu, attesté : un individu nommé ne ferme pas le domaine (décision du 06/12)
c2(ouvert_un_individu_nomme_ne_ferme_pas, k_tobie_ouvert, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIE'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))])), []) :-
    g_nom(tobie, F).
% négatif : en mode attestees_seules, les K tout certains clos donnent toujours etablie sans hypothèse
c2(ouvert_k_clos_attestees_seules, k_jc, attestees_seules, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(etablie, exact([])), []) :- g_nom(jesus, F).

% ---- la négation d'un nom (certaine ou possible ; D24) -----------------------------------------------------------------------
% certaine : Dom(LT, JESUS) et Dom(LQ, CHRIST) clos non vides, couple certainement alias : « il ne s'appelle pas Jésus » nie nom(x,[CHRIST])
c2(neg_certaine, k_jc, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(ecartee, fond([auteur])), []) :- g_nom_neg(jesus, F).
% possible : la clôture côté requête manque : aucune réfutation (G3), aucune contradiction
c2(neg_possible_cibles_ouvertes, k_jc_cibles_ouvertes, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom_neg(jesus, F).
c2(neg_possible_texte_ouvert, k_jc_ouvert, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom_neg(jesus, F).
% possible : le couple n'est relié que par un alias proposé (pas « certainement alias »)
c2(neg_possible_alias_propose, k_jc_alias_prop, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom_neg(jesus, F).
c2(neg_possible_alias_conteste, k_jc_alias_cont, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom_neg(jesus, F).
% négatif : aucun couple relié : la négation ne touche rien (aucune hypothèse, aucune réfutation)
c2(neg_ne_touche_rien, k_jc_sans_alias, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST'])), a(inconnue, rien), []) :- g_nom_neg(jesus, F).
% D24 : une liste de clés n'est niée que si CHAQUE clé l'est : DAVID n'est pas un alias de Jésus : pas certaine, aucune réfutation
c2(neg_d24_une_cle_non_niee, k_jcm, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST', 'DAVID'])), a(inconnue, rien), []) :- g_nom_neg(jesus, F).
% D24, positif : chaque clé de la liste (Christ, Messie) est un alias certain de Jésus : certaine, réfutation
c2(neg_d24_toutes_les_cles_niees, k_jcm, complet, fr, en, F, requete(q, nom(v(x), ['CHRIST', 'MESSIAH'])), a(ecartee, fond([auteur])), []) :- g_nom_neg(jesus, F).
% D24, limite : une seule clé dans la liste : même résultat que sans liste
c2(neg_d24_liste_d_une_cle, k_jcm, complet, fr, en, F, requete(q, nom(v(x), ['MESSIAH'])), a(ecartee, fond([auteur])), []) :- g_nom_neg(jesus, F).
% REQUALIFIÉ (arbitrage de la tranche 2, point A, § 6 « Négation d'un nom »). Une liste de clés est une disjonction (D24) : la négation de
% nom(X, Ks) demande que CHAQUE clé de Ks soit au moins possiblement touchée. Ici DEUX n'est touchée par rien (« trois » nié ne touche pas
% DEUX : clés différentes, aucun individu) : l'atome est intact, seule designation_supposee demeure. ANCIEN ATTENDU : etablie_sous_hypotheses
% avec contient(negation_autre_designation(_)) (lecture « une clé de Ks possiblement touchée suffit »), écarté.
c2(neg_possible_liste_partielle_k_vide, k_vide, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, trois, p_2), neg(n1), nom(n2, e1, deux, p_3)], requete(q, nom(v(y), ['DEUX', 'TROIS'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n2, 'DEUX', ['DEUX']))])), []).
% (requalifié encore, « Arbitrage de la tranche 2, suite » : nom(X, Ks) est exactement la disjonction de ses clés, l'appui passe par la clé DEUX et
%  l'hypothèse s'écrit avec [DEUX]. ANCIEN ATTENDU : designation_supposee(n2,'DEUX',['DEUX','TROIS']).)
% possible, touche une conclusion positive : « s'appelle Jésus ; ne s'appelle pas Christ » (Christ non clos) : la positive n'est vraie que
% sous negation_autre_designation (G3 : la négation possible ne retire rien) ; jamais contradictoire ni écartée
c2(neg_possible_touche_positif, k_kn, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, et([nat([designation]), contient([hyp(designation, negation_autre_designation(nom(_, ['CHRIST'])))])])), []).
% la même négation, CHRIST clos : certaine : l'atome devient contradictoire (appui positif de Jésus, appui négatif de Christ)
c2(neg_certaine_touche_positif, k_kn_clos, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(contradictoire, rien), []).
% une négation certaine d'un nom étranger à la requête ne touche rien (David n'a aucun individu relié à Jésus)
c2(neg_nom_etranger_aucun_effet, k_jc, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, david, p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(etablie, exact([])), []).

% ---- la prémisse contestée seulement par un nom nié de même forme d'origine --------------------------------------------------
% même forme (« jesus » affirmé et nié), Jésus clos : la prémisse nom(e1,[JESUS]) est niée de façon certaine : non certifiable
c2(premisse_meme_forme_niee, k_jc_cibles_ouvertes, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, jesus, p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(non_certifiee, rien), []).
% REQUALIFIÉ (arbitrage de la tranche 2, point B/E1, § 6 « La prémisse d'un appui de nom »). Forme différente, même clé (« Jesus » / « jesus »),
% désignation de JESUS (fr) close : le nom nié « Jesus » (clé JESUS) touche CERTAINEMENT la clé JESUS (Dom exhaustif non vide, couple
% (i_jesus, i_jesus) certainement alias) : la prémisse nom(e1,[JESUS]) est niée de façon certaine : non_certifiee.
% ANCIEN ATTENDU : etablie_sous_hypotheses avec negation_autre_designation(nom(_,['JESUS'])) (seule la même forme d'origine niait de façon certaine).
c2(premisse_forme_differente_meme_cle, k_jc_cibles_ouvertes, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(non_certifiee, rien), []).
% la même forme sous une autre casse, mais la désignation de JESUS n'est PAS close : la négation ne touche la clé que possiblement :
% etablie_sous_hypotheses sous negation_autre_designation(nom(R,[JESUS])) (la ligne de l'ancien attendu, qui reste vraie ici ; d31 s'y rattache)
c2(premisse_forme_differente_meme_cle_ouvert, k_jc_ouvert, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(etablie_sous_hypotheses, et([nat([designation]), contient([hyp(designation, negation_autre_designation(nom(_, ['JESUS'])))])])), []).
% forme différente et K tout clos : l'atome de la requête reçoit un appui négatif certain (clés) : contradictoire (la forme ne compte
% que pour la prémisse)
c2(premisse_forme_differente_k_clos, k_jc, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(contradictoire, rien), []).
% négatif : clé différente, aucun couple relié : aucune contestation, aucune hypothèse
c2(premisse_cle_differente_aucun_effet, k_jc, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, moise, p_3), neg(n2)], requete(q, nom(v(x), ['CHRIST'])),
   a(etablie, exact([])), []).
% limite : la même forme niée par une AUTRE source (enonciateur cite) : appui négatif de la source, qui conteste la prémisse de l'auteur
c2(premisse_meme_forme_niee_par_une_source, k_jc_cibles_ouvertes, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, jesus, p_3), neg(n2), enon(n2, cite(etude))], requete(q, nom(v(x), ['CHRIST'])),
   a(non_certifiee, rien), []).

% ---- l'arbitrage de la tranche 2 : A (liste = disjonction), E1 (prémisse niée par K), E2 (INV-K4 étendu), C (INC-5 sur le contenu) --------
% A (D24) : « Paul, pas Pierre » : PAUL n'est touché par rien ; la liste (disjonction) reste vraie, comme la disjonction des deux atomes
c2(arb_liste_paul_pas_pierre, k_convention, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, paul, p_2), nom(n2, e1, pierre, p_3), neg(n2)], requete(q, nom(v(x), ['PIERRE', 'PAUL'])),
   a(etablie, exact([])), []).
c2(arb_liste_david_pas_goliath, k_convention, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3), neg(n2)], requete(q, nom(v(x), ['DAVID', 'GOLIATH'])),
   a(etablie, exact([])), []).
c2(arb_disjonction_david_pas_goliath, k_convention, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3), neg(n2)],
   requete(q, ou([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])), a(etablie, exact([])), []).
% A, limite : la liste dont chaque clé est certainement touchée est niée (certaine) : contradictoire
c2(arb_liste_toutes_les_cles_niees, k_convention, complet, en, en,
   [entite(e1, homme, p_1), nom(n2, e1, goliath, p_3), neg(n2), nom(n3, e1, david, p_4), neg(n3)],
   requete(q, nom(v(x), ['DAVID', 'GOLIATH'])), a(ecartee, fond([auteur])), []).
% E1 : K, par ses seuls faits certains (Jésus = Christ, désignations closes), nie la prémisse nom(e1,[JESUS]) : elle ne certifie rien
c2(arb_premisse_niee_par_k_liste, k_jcb_fr, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)], requete(q, nom(v(x), ['JESUS', 'BARABBAS'])),
   a(non_certifiee, rien), []).
c2(arb_premisse_niee_par_k_atome, k_jcb_fr, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)], requete(q, nom(v(x), ['JESUS'])),
   a(contradictoire, rien), []).
c2(arb_premisse_niee_par_k_disjonction, k_jcb_fr, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
   requete(q, ou([nom(v(x), ['JESUS']), nom(v(x), ['BARABBAS'])])), a(non_certifiee, rien), []).
% E1, négatif : l'alias n'est que proposé : la prémisse n'est que possiblement niée (etablie_sous_hypotheses, rien d'autre)
c2(arb_premisse_possiblement_niee_alias_propose, k_jcb_fr_prop, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)], requete(q, nom(v(x), ['JESUS', 'BARABBAS'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))])), []).
% E1, limite : la même clé sous une autre forme, désignation close : les deux formes désignent le même individu
c2(arb_premisse_meme_cle_designation_close, k_jcb_fr, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)], requete(q, nom(v(x), ['JESUS', 'BARABBAS'])),
   a(non_certifiee, rien), []).
% E2 : clôture postulée par un postulat ; i_b (proposé) sans chaîne : R2 (complet)
c2(arb_cloture_postulee_complet, k_jean_post, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jean, p_2)], requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN']))])), [lien(designation_chaine('JEAN', _))]).
% E2 : attestees_seules, i_b est retiré, JEAN perd son exhaustif(designe) : R1 sous designation_supposee ; jamais plus fort qu'en complet
c2(arb_cloture_postulee_attestees_seules, k_jean_post, attestees_seules, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jean, p_2)], requete(q, nom(v(x), ['JOHN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN']))])), [lien(designation('JEAN', i_a, _))]).
% C : INC-5 sur le contenu des hypothèses : i_david et i_goliath certainement distincts, deux supposées d'une même classe
c2(arb_inc5_meme_classe, k_dg_ouvert, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)], requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
   a(non_certifiee, rien), []).

% ---- l'arbitrage de la tranche 2, suite (f87452e) : nom(X, Ks) est exactement la disjonction de ses clés ; INC-6 étendue ------------------
% a1 : la liste a le statut et les hypothèses de la disjonction ; le seul appui passe par TROIS, que « trois » nié touche possiblement (Dom(en,TROIS) vide)
c2(arb2_a1_liste_trois_un, k_trois_un, complet, en, fr,
   [entite(e2, homme, p_1), nom(n21, e2, trois, p_2), neg(n21), nom(n22, e2, un, p_3)], requete(q, nom(v(x), ['TROIS', 'UN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, negation_autre_designation(nom(e2, ['TROIS'])))])), []).
c2(arb2_a1_disjonction_trois_un, k_trois_un, complet, en, fr,
   [entite(e2, homme, p_1), nom(n21, e2, trois, p_2), neg(n21), nom(n22, e2, un, p_3)],
   requete(q, ou([nom(v(x), ['TROIS']), nom(v(x), ['UN'])])),
   a(etablie_sous_hypotheses, exact([hyp(designation, negation_autre_designation(nom(e2, ['TROIS'])))])), []).
% a2 : « Paul, qui n'est pas Pierre » : l'appui passe par PAUL, que rien ne touche : etablie sans hypothèse (liste et disjonction)
c2(arb2_a2_disjonction_paul, k_convention, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, paul, p_2), nom(n2, e1, pierre, p_3), neg(n2)],
   requete(q, ou([nom(v(x), ['PIERRE']), nom(v(x), ['PAUL'])])), a(etablie, exact([])), []).
% a3 : la négation « ermite » touche PIERRE par un couple relié (i_er) : l'appui par PIERRE est conditionnel (règle intra-clé), la liste comme la disjonction
c2(arb2_a3_liste_simon, k_simon, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, simon, p_2), nom(n2, e1, ermite, p_3), neg(n2)], requete(q, nom(v(x), ['PIERRE', 'B'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, negation_autre_designation(nom(e1, ['PIERRE'])))])), []).
c2(arb2_a3_disjonction_simon, k_simon, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, simon, p_2), nom(n2, e1, ermite, p_3), neg(n2)], requete(q, ou([nom(v(x), ['PIERRE']), nom(v(x), ['B'])])),
   a(etablie_sous_hypotheses, exact([hyp(designation, negation_autre_designation(nom(e1, ['PIERRE'])))])), []).
% d1 : INC-6 atteignable : documentaire David/Goliath entre les deux classes, mais leurs noms « Saul » (possiblement contestés, non admissibles :
% D50) les font désigner i_s par des suppositions : classes distinctes, un même individu : non_certifiee
c2(arb2_d1_inc6_atteignable, k_saul_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), a(non_certifiee, rien), []) :- g_saul_conteste(F).
% témoins de d1 : sans la contrainte, aucune incompatibilité (conditionnelle) ; la contrainte documentaire seule (David, Goliath) est etablie
c2(arb2_d1_temoin_sans_distincts, k_saul_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL'])])), a(etablie_sous_hypotheses, nat_dans([designation])), []) :- g_saul_conteste(F).
c2(arb2_d1_temoin_documentaire, k_saul_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), a(etablie, exact([])), [contrainte(documentaire(_, _, bible))]) :-
    g_saul_conteste(F).
% d1b : K dit (attesté, clos) qu'un seul individu s'appelle Saul ; le texte en distingue deux (distinction ÉTABLIE par le texte, ni documentaire ni
% supposée) : INC-6 étendue (désignations closes, sans designation_supposee) : non_certifiee
c2(arb2_d1b_identite_close_et_distinction, k_saul_clos, complet, en, en, F,
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), a(non_certifiee, rien), []) :- g_saul_deux(F).
% INC-6 étendue, négatif (limite) : deux individus que K clôt sous « Saul » : les deux classes distinctes peuvent viser deux composantes : etablie
c2(arb2_d1b_deux_individus_clos, k_saul_clos_deux, complet, en, en, F,
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), a(etablie, exact([])), []) :- g_saul_deux(F).
% INC-6 étendue, désignations supposées et distinction établie par le texte (ni documentaire ni distinction_supposee) : même individu supposé : non_certifiee
c2(arb2_inc6_distinction_etablie_supposees, k_saul_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), a(non_certifiee, rien), []) :- g_saul_deux(F).

g_saul_conteste([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, 'Saul', p_3), nom(n3, e1, saul, p_4), neg(n3),
                 entite(e2, homme, p_5), nom(n4, e2, goliath, p_6), nom(n5, e2, 'Saul', p_7), nom(n6, e2, saul, p_8), neg(n6)]).
g_saul_deux([entite(e1, homme, p_1), nom(n1, e1, saul, p_2), entite(e2, homme, p_3), nom(n2, e2, saul, p_4), distinct(e1, e2)]).

% ---- distinctions : documentaire certaine, possible, établie, supposée -----------------------------------------------------------
% documentaire certaine (t2_06) : distincts(x,y) établie, contrainte documentaire de source bible
c2(dist_documentaire_distincts, k_dg, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
   a(etablie, exact([])), [contrainte(documentaire(_, _, bible))]) :- g_dg(F).
% la distinction dans l'autre ordre (distincts(Goliath, David)) : symétrique
c2(dist_documentaire_ordre_inverse, k_dg_inv, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
   a(etablie, exact([])), [contrainte(documentaire(_, _, bible))]) :- g_dg(F).
% documentaire certaine par un postulat (certain)
c2(dist_documentaire_postulat, k_dg_post, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
   a(etablie, exact([])), [contrainte(documentaire(_, _, bible))]) :- g_dg(F).
% seule la documentaire certaine réfute meme (t2_07) : refutation(Sigma, substitution, [documentaire(bible)])
c2(dist_documentaire_refute_meme, k_dg, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))])),
   a(ecartee, fond([documentaire(bible)])), []) :- g_dg(F).
% la réfutation par types (aucun nom dans la requête) : la distinction repose sur les noms du texte
c2(dist_documentaire_refute_meme_par_types, k_dg, complet, en, en, F, requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])),
   a(ecartee, fond([documentaire(bible)])), []) :- g_dg(F).
% seulement possible : la distinction n'est qu'attestée sur des domaines non clos (t2_08) : meme n'est pas réfuté
c2(dist_possible_domaines_ouverts, k_ac, complet, en, en, F, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
   a(inconnue, rien), []) :- g_ac(F).
c2(dist_possible_un_domaine_ouvert, k_dg_david_clos, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))])),
   a(inconnue, rien), []) :- g_dg(F).
% seulement possible : les domaines sont clos mais la distinction n'est que proposée / seulement une exhaustivité proposée
c2(dist_possible_distincts_propose, k_dg_prop, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))])),
   a(inconnue, rien), []) :- g_dg(F).
c2(dist_possible_cloture_proposee, k_dg_clos_prop, complet, en, en, F, requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])),
   a(inconnue, rien), []) :- g_dg(F).
% D26 : la classe de Goliath porte aussi le nom « david » : aucune distinction documentaire, meme et distincts non résolus
c2(dist_d26_nom_partage_meme, k_dg, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, femme, p_3), nom(n2, e2, goliath, p_4), nom(n3, e2, david, p_5)],
   requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])), a(inconnue, rien), []).
c2(dist_d26_nom_partage_distincts, k_dg, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, femme, p_3), nom(n2, e2, goliath, p_4), nom(n3, e2, david, p_5)],
   requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])), a(inconnue, rien), []).
% D26 par un alias : la classe de David porte le nom d'un alias de Goliath
c2(dist_d26_alias, k_david_ouvert_alias_cloture, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, femme, p_3), nom(n2, e2, goliath, p_4), nom(n3, e2, david2, p_5)],
   requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])), a(inconnue, rien), []).
k2(k_david_ouvert_alias_cloture, [att(designe(en,'DAVID',i_david)), att(exhaustif(designe(en,'DAVID'))),
                                  att(designe(en,'GOLIATH',i_goliath)), att(exhaustif(designe(en,'GOLIATH'))), att(distincts(i_david,i_goliath,bible)),
                                  att(designe(en,'DAVID2',i_david2)), att(exhaustif(designe(en,'DAVID2'))), att(alias(i_david,i_david2))]).
% un nom non admissible (énoncé par une source citée, non par l'auteur) : pas de distinction documentaire ; meme non réfuté
c2(dist_nom_non_admissible_source_citee, k_dg, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, femme, p_3), nom(n2, e2, goliath, p_4), enon(n2, cite(etude))],
   requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])), a(inconnue, rien), []).
% un nom contredit par une assertion niée de la classe (D50) : non admissible
c2(dist_nom_non_admissible_contredit, k_dg, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, femme, p_3), nom(n2, e2, goliath, p_4), nom(n5, e2, goliath, p_6), neg(n5)],
   requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])), a(inconnue, rien), []).
% la contre-épreuve des deux précédents : les noms admissibles (de l'auteur, non contredits) réfutent meme
c2(dist_noms_admissibles_refutent, k_dg, complet, en, en, F, requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])),
   a(ecartee, fond([documentaire(bible)])), []) :- g_dg(F).
% (1,1) dans une classe : deux noms admissibles que K dit deux individus (documentaire certaine) : contradictoire
c2(dist_un_un_dans_la_classe, k_dg, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))])),
   a(contradictoire, rien), []) :- g_dg_meme_classe(F).
% seulement possible dans la classe : pas de (1,1), et meme est vrai sous negation_autre_designation(meme(X,Y)) (Abel clos, Caïn non clos).
% REQUALIFIÉ (c4473a2, § 6 INC-5 : deux appuis de nom d'une même classe, candidats non vides sans couple relié ; pour un appui à désignation
% close les candidats sont les individus de Dom(LT,C) reliés à Dom(LQ,Kq)). ANCIEN SCÉNARIO : k_ac_abel_clos, ABEL clos vers i_abel et CAIN supposée
% vers i_cain SANS lien, même classe : attendu etablie_sous_hypotheses ; c'est maintenant une violation d'INC-5 (cas dist_possible_dans_la_classe_inc5,
% non_certifiee). NOUVEAU SCÉNARIO : les deux individus sont reliés par un alias seulement proposé (alias quelconque, D33), la distinction reste
% seulement possible : la règle de meme est inchangée. Avec l'alias proposé, R1 sur ABEL (domaine clos) atteint i_cain par une chaîne : l'hypothèse
% de connaissance de l'alias remplace la designation_supposee de CAIN (le contrat n'impose pas le chemin, seulement les hypothèses nécessaires).
c2(dist_possible_dans_la_classe_meme_vrai, k_ac_abel_clos_alias_prop, complet, en, en, F, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
   a(etablie_sous_hypotheses, et([nat_dans([designation, connaissance_non_attestee]),
                                  contient([hyp(connaissance_non_attestee, connaissance(alias(i_abel, i_cain), _, _)),
                                            hyp(designation, negation_autre_designation(meme(_, _)))])])), []) :- g_ac_meme_classe(F).
% l'ancien scénario : INC-5 étendue aux appuis à désignation close, candidats {i_abel} et {i_cain} sans lien : non certifiable
c2(dist_possible_dans_la_classe_inc5, k_ac_abel_clos, complet, en, en, F, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
   a(non_certifiee, rien), []) :- g_ac_meme_classe(F).
% distincts établie par le texte (« un autre homme ») : aucune hypothèse, aucune dépendance à K
c2(dist_etablie_par_le_texte, k_vide, complet, en, en,
   [entite(e1, homme, p_1), entite(e2, femme, p_2), distinct(e1, e2)],
   requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])), a(etablie, exact([])), [contrainte(etablie(distinct(_, _)))]).
% distincts supposée : deux noms différents, aucune clé commune, aucun candidat relié : vraie sous hypothèse (identite)
c2(dist_supposee_sans_k, k_vide, complet, en, en, F, requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])),
   a(etablie_sous_hypotheses, et([nat([identite]), contient([hyp(identite, distinction_supposee(_, _, _, _))])])), []) :- g_ac(F).
c2(dist_supposee_domaines_ouverts, k_ac, complet, en, en, F, requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])),
   a(etablie_sous_hypotheses, et([nat_dans([identite, connaissance_non_attestee, connaissance_contestee]),
                                  contient([hyp(identite, distinction_supposee(_, _, _, _))])])), []) :- g_ac(F).
% distincts, la documentaire n'est que proposée : retombe sur la supposée (jamais « etablie »)
c2(dist_documentaire_proposee_retombe_sur_supposee, k_dg_prop, complet, en, en, F,
   requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])),
   a(etablie_sous_hypotheses, et([nat_dans([identite, connaissance_non_attestee]), contient([hyp(identite, distinction_supposee(_, _, _, _))])])), []) :- g_dg(F).
% négatif : un candidat relié (alias) : ni documentaire ni supposée : inconnue
c2(dist_supposee_candidats_relies, k_ac_alias, complet, en, en, F, requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])),
   a(inconnue, rien), []) :- g_ac(F).
% négatif : même nom (clé commune) : ni documentaire ni supposée
c2(dist_supposee_cle_commune, k_ac, complet, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), entite(e2, femme, p_3), nom(n2, e2, abel, p_4)],
   requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])), a(inconnue, rien), []).
% négatif : aucun nom propre (rien n'est dit des classes) : pas de distinction supposée
c2(dist_supposee_sans_nom, k_ac, complet, en, en, [entite(e1, homme, p_1), entite(e2, femme, p_2)],
   requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])), a(inconnue, rien), []).
% deux noms d'un même individu (clés différentes) : les candidats se confondent : pas de distinction supposée
c2(dist_deux_noms_d_un_meme_individu, k_pierre_simon, complet, fr, fr, F,
   requete(q, et([nom(v(x), ['PIERRE']), nom(v(y), ['SIMON']), distincts(v(x), v(y))])), a(inconnue, rien), []) :-
    g_deux(F, pierre, simon).
% (x et y tombent alors sur la classe de « pierre » : « simon » désigne le même individu, R1 sous designation_supposee ; meme (même classe) est vrai)
c2(dist_deux_noms_d_un_meme_individu_meme, k_pierre_simon, complet, fr, fr, F,
   requete(q, et([nom(v(x), ['PIERRE']), nom(v(y), ['SIMON']), meme(v(x), v(y))])),
   a(etablie_sous_hypotheses, et([nat([designation]), contient([hyp(designation, designation_supposee(_, _, _))])])), []) :-
    g_deux(F, pierre, simon).

% ---- INC-5 et INC-6 --------------------------------------------------------------------------------------------------------------
% INC-5 : deux designation_supposee d'une même classe, candidats non reliés : aucune preuve ; la substitution est vraie, non certifiable
c2(inc5_meme_classe_candidats_non_relies, k_dg_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])), a(non_certifiee, rien), []) :- g_dg_meme_classe(F).
% INC-5 par coréférence : deux entités coréférentes forment une seule classe
c2(inc5_par_coreference, k_dg_ouvert, complet, en, en, [coref(e1, e2)|F],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH'])])), a(non_certifiee, rien), []) :- g_dg(F).
% REQUALIFIÉ (c4473a2, INC-5 étendue à tous les appuis de nom). ANCIEN : « limite : une seule des deux supposée (l'autre clos) : pas d'incompatibilité »,
% attendu etablie_sous_hypotheses avec la seule hypothèse GOLIATH. RAISON : les candidats de l'appui clos DAVID ({i_david}) et de la supposée GOLIATH
% ({i_goliath}) n'ont aucun couple relié : INC-5 s'applique (§ 6 INC-5) ; non certifiable.
c2(inc5_une_seule_supposee, k_dg_david_clos, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])), a(non_certifiee, rien), []) :-
    g_dg_meme_classe(F).
% la limite d'origine, sous INC-5 étendue : l'appui clos et la supposée ont des candidats reliés (alias seulement proposé) : établie sous l'hypothèse de l'alias
c2(inc5_une_seule_supposee_reliee, k_dg_david_clos_alias_prop, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
   a(etablie_sous_hypotheses, et([nat_dans([designation, connaissance_non_attestee]),
                                  contient([hyp(connaissance_non_attestee, connaissance(alias(i_david, i_goliath), _, _))])])), []) :-
    g_dg_meme_classe(F).
% négatif : classes différentes : deux supposées sans incompatibilité (t2_08, atomes seuls)
c2(inc5_classes_differentes, k_dg_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH'])])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID'])), hyp(designation, designation_supposee(n2, 'GOLIATH', ['GOLIATH']))])), []) :-
    g_dg(F).
% négatif : candidats reliés (alias) : compatibles
c2(inc5_candidats_relies, k_kn2, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3)], requete(q, et([nom(v(x), ['JESUS']), nom(v(x), ['CHRIST'])])),
   a(etablie_sous_hypotheses, et([nat([designation]), contient([hyp(designation, designation_supposee(_, _, _))])])), []).
% négatif : candidats reliés par une chaîne de trois individus (alias quelconques, D33)
c2(inc5_candidats_relies_en_chaine, k_triple, complet, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, un, p_2), nom(n2, e1, trois, p_3)], requete(q, et([nom(v(x), ['UN']), nom(v(x), ['TROIS'])])),
   a(etablie_sous_hypotheses, et([nat([designation]), contient([hyp(designation, designation_supposee(_, _, _))])])), []).
% INC-6 (côté moteur) : deux noms d'un même individu ne donnent pas de distinction supposée : donc aucune preuve ne tient les deux classes
% pour distinctes avec un même individu (voir dist_deux_noms_d_un_meme_individu)

% ---- invariants ----------------------------------------------------------------------------------------------------------------
% Pâris et Paris : même clé, deux individus ; un alias seulement chez la ville : jamais identifiés sans hypothèse
c2(paris_cite_ville, k_paris, complet, fr, en, F, requete(q, nom(v(x), ['PARIS_CITY'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS_CITY']))])), []) :- g_nom('Paris', F).
c2(paris_troyen_ville, k_paris, complet, fr, en, F, requete(q, nom(v(x), ['PARIS_TROJAN'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS_TROJAN']))])), []) :- g_nom('Pâris', F).
c2(paris_troyen_cite_avec_accent, k_paris, complet, fr, en, F, requete(q, nom(v(x), ['PARIS_CITY'])),
   a(etablie_sous_hypotheses, exact([hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS_CITY']))])), []) :- g_nom('Pâris', F).
% deux entités « Pâris » et « Paris » : meme et distincts restent inconnues (clé commune ; candidats confondus) même quand K distingue les individus
c2(paris_deux_entites_meme, k_paris_dist, complet, fr, fr, F, requete(q, et([type(v(x), homme), type(v(y), femme), meme(v(x), v(y))])),
   a(inconnue, rien), []) :- g_deux(F, 'Pâris', 'Paris').
c2(paris_deux_entites_distincts, k_paris_dist, complet, fr, fr, F, requete(q, et([type(v(x), homme), type(v(y), femme), distincts(v(x), v(y))])),
   a(inconnue, rien), []) :- g_deux(F, 'Pâris', 'Paris').
% la même entité nommée des deux manières, interrogée sur chacun des deux individus : jamais sans hypothèse (deux supposées, deux
% occurrences : aucune preuve car INC-5 ; au pire non certifiée, jamais etablie)
c2(paris_une_classe_deux_noms, k_paris_dist, complet, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, 'Pâris', p_2), nom(n2, e1, 'Paris', p_3)],
   requete(q, et([nom(v(x), ['PARIS_CITY']), nom(v(x), ['PARIS_TROJAN'])])), a(une_de([non_certifiee, etablie_sous_hypotheses]), rien), []).
% homographe interlangue : « Paris » (fr) désigne i_pf, « Paris » (en) i_pe : le même mot de langues différentes ne crée pas de polysémie
c2(homographe_nom_fr, k_homo, complet, fr, fr, F, requete(q, nom(v(x), ['PARIS'])), a(etablie, exact([])), []) :- g_nom(paris, F).
c2(homographe_nom_en, k_homo, complet, en, en, F, requete(q, nom(v(x), ['PARIS'])), a(etablie, exact([])), []) :- g_nom(paris, F).
% le domaine d'une langue n'est pas celui de l'autre : français vers anglais, aucun alias : ni chaîne ni « par la clé » (Dom(LT,C) clos non vide)
c2(homographe_nom_fr_vers_en, k_homo, complet, fr, en, F, requete(q, nom(v(x), ['PARIS'])), a(inconnue, rien), []) :- g_nom(paris, F).
% un mot commun homographe (« pain ») dans un texte qui a aussi un nom : aucune polysémie interlangue, aucune hypothèse
c2(homographe_mot_commun, k_homo, complet, fr, fr,
   [entite(e1, pain, p_1), entite(e2, homme, p_2), nom(n1, e2, paris, p_3)], requete(q, et([type(v(x), pain), nom(v(y), ['PARIS'])])),
   a(etablie, exact([])), []).
% la convention de clé (comparaison avec 0.3) : l'individu cle(C) désigne C exhaustivement par postulat : identité certaine
c2(convention_cle_donne_etablie, k_convention, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIE'])), a(etablie, exact([])), []) :- g_nom(tobie, F).
c2(convention_cle_pas_de_cle_commune, k_convention, complet, fr, fr, F, requete(q, nom(v(x), ['TOBIAS'])), a(inconnue, rien), []) :- g_nom(tobie, F).

% ---- G1 à G4 avec des noms (cas ciblés ; le reste, par propriétés générées) ------------------------------------------------------------
% G1 : aucune hypothèse de connaissance => seuls des faits certains (r1_jesus_christ_certain) ; G2 : un fait non certain laisse son
% hypothèse, où qu'il soit dans la chaîne (r1_chaine3_*, r1_chaine_milieu_propose) ; G3 : une négation possible ne réfute rien
% (neg_possible_*, neg_d24_une_cle_non_niee) ; G4 : aucune hypothèse incompatible (inc5_*).

% =================================================================================================================
% L'EXÉCUTION D'UN CAS
% =================================================================================================================

t2_ok(Ids) :-
    findall(Id-Pb, ( member(Id, Ids), t2_pb_cas(Id, Pbs), member(Pb, Pbs) ), Tous),
    t2_signaler(cas, Tous), Tous == [].

t2_pb_cas(Id, Pbs) :-
    (   \+ c2(Id, _, _, _, _, _, _, _, _) -> Pbs = [cas_inconnu]
    ;   catch(( t2_pb_cas_(Id, Pbs0) -> Pbs = Pbs0 ; Pbs = [echec_inattendu] ), E, Pbs = [exception(E)])
    ).
t2_pb_cas_(Id, Pbs) :-
    c2(Id, KNom, Mode, LT, LQ, Faits, Req, Att, Extras), !,
    t2_k(KNom, Mode, K), t2_graphe(LT, Faits, G),
    t2_appel(K, G, Req, LQ, resultat(S, Els, Complet)),
    Att = a(SA0, Spec),
    (   SA0 = une_de(L0) -> ( memberchk(S, L0) -> SA = S ; SA = une_de(L0) ) ; SA = SA0 ),
    findall(P, ( S \== SA, P = statut(attendu(SA), obtenu(S)) ), P1),
    findall(P, ( Complet \== complet, P = pas_complet(Complet) ), P2),
    t2_pb_spec(SA, S, Spec, Els, P3),
    t2_pb_reference(K, G, Req, LQ, S, P4),
    t2_pb_preuves(K, G, Req, LT, LQ, Els, P5),
    t2_pb_extras(Extras, Els, P6),
    append([P1, P2, P3, P4, P5, P6], Pbs).

t2_pb_spec(SA, S, Spec, Els, Pbs) :-
    (   S \== SA -> Pbs = []
    ;   memberchk(SA, [etablie, etablie_sous_hypotheses])
    ->  t2_preuves(Els, Ps),
        (   Ps == [] -> Pbs = [aucune_preuve]
        ;   findall(P, ( member(preuve(_, _, _, _, _, Hs), Ps), \+ t2_spec_hyps(Spec, Hs), P = hypotheses(Spec, Hs) ), Pbs)
        )
    ;   SA == ecartee, Spec = fond(Fs)
    ->  (   member(refutation(_, substitution, Fo), Els), forall(member(F, Fs), memberchk(F, Fo)) -> Pbs = []
        ;   Pbs = [refutation_attendue(Fs, Els)]
        )
    ;   Pbs = []
    ).
t2_spec_hyps(rien, _) :- !.
t2_spec_hyps(exact(L), Hs) :- !, sort(L, S), S == Hs.
t2_spec_hyps(nat(Ns), Hs) :- !, findall(N, member(hyp(N, _), Hs), N0), sort(N0, S), sort(Ns, S2), S == S2.
t2_spec_hyps(nat_dans(Ns), Hs) :- !, forall(member(hyp(N, _), Hs), memberchk(N, Ns)).
t2_spec_hyps(contient(Ps), Hs) :- !, forall(member(P, Ps), ( member(H, Hs), subsumes_term(P, H) )).
t2_spec_hyps(sans(Ps), Hs) :- !, \+ ( member(P, Ps), member(H, Hs), subsumes_term(P, H) ).
t2_spec_hyps(et(L), Hs) :- !, forall(member(S, L), t2_spec_hyps(S, Hs)).

t2_pb_reference(K, G, Q, LQ, S, Pbs) :-
    t2_statut_ref(K, G, Q, LQ, SR), t2_vue(K, G, Q, LQ, V1), t2_vue_ref(K, G, Q, LQ, V2),
    findall(P, ( SR \== S, P = statut_reference_different(S, SR) ), P1),
    findall(P, ( V1 \== V2, P = vues_differentes ), P2),
    append(P1, P2, Pbs).

t2_pb_extras(Extras, Els, Pbs) :-
    t2_preuves(Els, Ps),
    findall(L, ( member(preuve(_, _, _, _, Js, _), Ps), member(j(_, _, appui(_, _, _, L)), Js) ), Liens),
    findall(C, ( member(preuve(_, _, _, _, Js, _), Ps), member(j(_, _, contrainte(C)), Js) ), Cs),
    findall(P, ( member(E, Extras), t2_pb_extra(E, Liens, Cs, P) ), Pbs).
t2_pb_extra(lien(Pat), Liens, _, lien_absent(Pat)) :- \+ ( member(L, Liens), subsumes_term(Pat, L) ).
t2_pb_extra(pas_lien(Pat), Liens, _, lien_present(Pat)) :- member(L, Liens), subsumes_term(Pat, L).
t2_pb_extra(contrainte(Pat), _, Cs, contrainte_absente(Pat)) :- \+ ( member(C, Cs), subsumes_term(Pat, C) ).
t2_pb_extra(pas_contrainte(Pat), _, Cs, contrainte_presente(Pat)) :- member(C, Cs), subsumes_term(Pat, C).

% ---- les contrôles de spécification sur chaque preuve rendue ---------------------------------------------------------------------------
t2_pb_preuves(K, G, Q, LT, LQ, Els, Pbs) :-
    t2_preuves(Els, Ps),
    findall(P, ( member(Pr, Ps), t2_pb_une_preuve(K, G, Q, LT, LQ, Pr, P) ), Pbs).
t2_pb_une_preuve(K, G, Q, LT, LQ, Pr, P) :-
    Pr = preuve(_, _, _, _, _, Hs),
    (   t2_verif(K, G, Q, LQ, Pr, V), V \== accepte, P = non_acceptee(V)
    ;   t2_hyps_mal_formees(Hs, P)
    ;   t2_pb_designations(K, G, LT, LQ, Pr, P)
    ;   t2_pb_inc56(K, G, LT, Pr, P)
    ).
t2_natures([lecture_sens, inventaire_non_exhaustif, connaissance_non_attestee, connaissance_contestee, identite, designation]).
t2_hyps_mal_formees(Hs, P) :- sort(Hs, S), S \== Hs, P = hypotheses_non_triees(Hs).
t2_hyps_mal_formees(Hs, P) :- t2_natures(Ns), member(H, Hs), ( H = hyp(N, _) -> \+ memberchk(N, Ns), P = nature_hors_liste(H) ; P = forme(H) ).

% =================================================================================================================
% OUTILS D'ANALYSE D'UNE PREUVE (indépendants du moteur : ils ne recalculent que ce que dit le contrat)
% =================================================================================================================

t2_dom(K, L, C, Is) :- findall(I, K:designe(L, C, I), Is0), sort(Is0, Is).
t2_certain_fait(K, F) :- K:fondement(F, Fo), t2_certain_fo(Fo).
t2_exh_certain(K, L, C) :- K:exhaustif(designe(L, C)), t2_certain_fait(K, exhaustif(designe(L, C))).
t2_exh_non_vide(K, L, C) :- t2_exh_certain(K, L, C), t2_dom(K, L, C, [_|_]).
t2_cibles(K, LQ, Ks, Js) :- findall(J, ( member(Kq, Ks), K:designe(LQ, Kq, J) ), Js0), sort(Js0, Js).
t2_pas_alias(K, A, B) :- ( K:alias(A, B) ; K:alias(B, A) ).
t2_chaine_valide(_, [_]) :- !.
t2_chaine_valide(K, [A, B|R]) :- A \== B, t2_pas_alias(K, A, B), t2_chaine_valide(K, [B|R]).
t2_atteint(K, I, Js) :- t2_atteint_(K, [I], [I], Js).
t2_atteint_(_, Front, Vus, Js) :- member(X, Vus), memberchk(X, Js), Front = Front, !.
t2_atteint_(K, Front, Vus, Js) :-
    findall(Y, ( member(X, Front), t2_pas_alias(K, X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys), Ys \== [],
    append(Vus, Ys, Vus1), t2_atteint_(K, Ys, Vus1, Js).
t2_relies(K, A, B) :- ( A == B -> true ; t2_atteint(K, A, [B]) ).

% la classe d'une entité (coref/2, fermeture réflexive symétrique transitive ; le représentant est le plus petit identifiant)
t2_classe(G, E, R) :- t2_comp(G, [E], [E], Comp), min_member(R, Comp).
t2_comp(G, Front, Vus, Comp) :-
    findall(Y, ( member(X, Front), ( member(coref(X, Y), G) ; member(coref(Y, X), G) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    (   Ys == [] -> Comp = Vus ; append(Vus, Ys, Vus1), t2_comp(G, Ys, Vus1, Comp) ).

% les liens de désignation d'une preuve : l(Assertion, Entite, Atome, Lien)
t2_lien_nom(Js, A, E, At, Lien) :- member(j(_, At, appui(A, E, _, Lien)), Js), t2_lien_desig(Lien).
t2_lien_desig(designation(_, _, _)). t2_lien_desig(designation_chaine(_, _)). t2_lien_desig(designation_par_cle(_)).
t2_lien_ancien(cle(_)). t2_lien_ancien(alias(_, _)).

% les candidats retenus d'un lien
t2_retenus(designation(_, _, Chs), _, _, Is) :- !, findall(I, member([I|_], Chs), Is0), sort(Is0, Is).
t2_retenus(designation_chaine(_, [I|_]), _, _, [I]) :- !.
t2_retenus(designation_par_cle(C), K, LT, Is) :- t2_dom(K, LT, C, Is).

% (1) les liens et la présence de designation_supposee (R1, R2, par la clé)
t2_pb_designations(K, G, LT, LQ, preuve(_, _, _, _, Js, Hs), Pb) :-
    (   member(j(_, At, appui(A, _, _, Lien)), Js), t2_lien_ancien(Lien), At = nom(_, _),
        Pb = lien_de_0_3_pour_un_nom(A, Lien)
    ;   member(j(_, nom(R, Ks), appui(A, E, _, Lien)), Js), t2_lien_desig(Lien),
        t2_pb_un_lien(K, G, LT, LQ, A, E, R, Ks, Lien, Hs, Pb)
    ;   % NOYAU 0.4 § 6 (f87452e) : l'hypothèse porte une seule clé de la requête, designation_supposee(O, C, [Kq])
        member(hyp(designation, designation_supposee(O, C, [Kq])), Hs),
        \+ ( member(j(_, nom(_, Ks), appui(O, _, _, Lien)), Js), memberchk(Kq, Ks), t2_lien_desig(Lien), arg(1, Lien, C) ),
        Pb = designation_supposee_sans_lien(O, C, [Kq])
    ).
% V3 : il existe une clé Kq de l'atome pour laquelle le lien, Cibles = Dom(LQ,Kq) et les hypothèses conviennent ; il y a problème
% seulement si aucune clé ne convient
t2_pb_un_lien(K, G, LT, LQ, A, E, R, Ks, Lien, Hs, Pb) :-
    findall(Pbk, ( member(Kq, Ks), ( t2_pb_un_lien_q(K, G, LT, LQ, A, E, R, [Kq], Lien, Hs, P0) -> Pbk = P0 ; Pbk = ok ) ), Pbs),
    Pbs = [Pb|_], \+ memberchk(ok, Pbs).
t2_pb_un_lien_q(K, G, LT, LQ, A, _E, _R, Ks, Lien, Hs, Pb) :-
    memberchk(nom(A, E0, Nom, _), G), E0 = E0,
    K:cle_de_nom(Nom, C0), arg(1, Lien, C),
    (   C \== C0 -> Pb = cle_du_lien_differente(A, C, C0)
    ;   t2_dom(K, LT, C, Dom), t2_cibles(K, LQ, Ks, Cibles),
        Supp = hyp(designation, designation_supposee(A, C, Ks)),
        (   Lien = designation(_, I0, Chs)
        ->  (   Dom == [] -> Pb = r1_domaine_vide
            ;   findall(I, member([I|_], Chs), Is0), sort(Is0, Is), Is \== Dom -> Pb = r1_une_chaine_par_individu_attendue(Dom, Chs)
            ;   \+ memberchk(I0, Dom) -> Pb = r1_i0_hors_domaine(I0)
            ;   \+ member([I0|_], Chs) -> Pb = r1_pas_de_chaine_pour_i0(I0)
            ;   member(Ch, Chs), \+ t2_chaine_valide(K, Ch) -> Pb = chaine_invalide(Ch)
            ;   member(Ch, Chs), last(Ch, J), \+ memberchk(J, Cibles) -> Pb = chaine_hors_cibles(Ch, Cibles)
            ;   t2_exh_certain(K, LT, C), memberchk(Supp, Hs) -> Pb = supposee_malgre_exhaustivite_certaine(C)
            ;   \+ t2_exh_certain(K, LT, C), \+ memberchk(Supp, Hs) -> Pb = supposee_manquante_monde_ouvert(C)
            )
        ;   Lien = designation_chaine(_, Ch)
        ->  (   \+ t2_chaine_valide(K, Ch) -> Pb = chaine_invalide(Ch)
            ;   Ch = [I|_], \+ memberchk(I, Dom) -> Pb = r2_depart_hors_domaine(I, Dom)
            ;   last(Ch, J), \+ memberchk(J, Cibles) -> Pb = chaine_hors_cibles(Ch, Cibles)
            ;   Dom \== [], forall(member(I1, Dom), t2_atteint(K, I1, Cibles)) -> Pb = r2_alors_que_r1_s_applique(C)
            ;   \+ memberchk(Supp, Hs) -> Pb = r2_sans_supposee(C)
            )
        ;   Lien = designation_par_cle(_)
        ->  (   \+ memberchk(C, Ks) -> Pb = par_cle_hors_liste(C, Ks)
            ;   ( t2_exh_non_vide(K, LT, C) ; t2_exh_non_vide(K, LQ, C) ) -> Pb = par_cle_malgre_cloture(C)
            ;   \+ memberchk(Supp, Hs) -> Pb = par_cle_sans_supposee(C)
            )
        )
    ).

% (2) INC-5 et INC-6, recalculés d'après les preuves : aucune preuve ne les viole
t2_supposees(K, G, LT, Js, Hs, Ss) :-
    findall(s(A, C, Cl, Ret),
            ( member(hyp(designation, designation_supposee(A, C, [Kq])), Hs),
              member(j(_, nom(_, Ks), appui(A, E, _, Lien)), Js), memberchk(Kq, Ks), t2_lien_desig(Lien), arg(1, Lien, C),
              t2_classe(G, E, Cl), t2_retenus(Lien, K, LT, Ret) ),
            Ss0), sort(Ss0, Ss).
t2_pb_inc56(K, G, LT, preuve(_, _, _, Sigma, Js, Hs), Pb) :-
    t2_supposees(K, G, LT, Js, Hs, Ss),
    (   % INC-5
        member(s(A1, _, Cl, R1), Ss), member(s(A2, _, Cl, R2), Ss), A1 @< A2, R1 \== [], R2 \== [],
        \+ ( member(I1, R1), member(I2, R2), t2_relies(K, I1, I2) ),
        Pb = inc5_violee(A1, R1, A2, R2)
    ;   % INC-6 : deux classes tenues pour distinctes (distinction_supposee, ou contrainte documentaire), mêmes seuls individus retenus
        t2_paires_distinctes(Sigma, Js, Hs, Paires), member(Cl1-Cl2, Paires),
        findall(I, ( member(s(_, _, Cl1, R), Ss), member(I, R) ), Is1a), sort(Is1a, Is1),
        findall(I, ( member(s(_, _, Cl2, R), Ss), member(I, R) ), Is2a), sort(Is2a, Is2),
        Is1 = [Ix], Is2 = [Ix],
        Pb = inc6_violee(Cl1, Cl2, Ix)
    ).
t2_paires_distinctes(Sigma, Js, Hs, Paires) :-
    findall(C1-C2, ( member(hyp(identite, distinction_supposee(X, Y, _, _)), Hs), memberchk(X-C1, Sigma), memberchk(Y-C2, Sigma) ), P1),
    findall(C1-C2, ( member(j(_, distincts(X, Y), contrainte(documentaire(_, _, _))), Js), memberchk(X-C1, Sigma), memberchk(Y-C2, Sigma) ), P2),
    append(P1, P2, Paires).

% =================================================================================================================
% LES TESTS
% =================================================================================================================

% INV-K1 (un fondement par fait visible), INV-K2, INV-K5 (aucun alias certain entre deux individus certainement distincts) : un
% vérificateur de K écrit ici, appliqué aux K de ce banc ; il attrape aussi un K qui les viole (les contre-épreuves)
t2_pb_k(K, Pbs) :-
    findall(F, ( member(F0, [designe(_, _, _), exhaustif(_), alias(_, _), distincts(_, _, _), sens(_, _, _, _), inclus(_, _)]),
                 copy_term(F0, F), t2_visible(K, F) ), Fs0), sort(Fs0, Fs),
    findall(inv_k1(F, Fos), ( member(F, Fs), findall(Fo, K:fondement(F, Fo), Fos), Fos \= [_] ), P1),
    findall(inv_k2(A, B), ( K:inclus(A, B), \+ K:sous(A, B) ), P2),
    t2_inv_k5(K, P3),
    append([P1, P2, P3], Pbs).
t2_visible(K, F) :- ( F = designe(_, _, _) ; F = exhaustif(_) ; F = alias(_, _) ; F = distincts(_, _, _) ; F = sens(_, _, _, _) ; F = inclus(_, _) ), call(K:F).
% INV-K5 : aucun alias certain (fermeture D33 des alias certains) entre deux individus certainement distincts
t2_inv_k5(K, Pbs) :-
    findall(I-J, ( K:distincts(I, J, Src), K:fondement(distincts(I, J, Src), Fo), t2_certain_fo(Fo) ), Ds0), sort(Ds0, Ds),
    findall(inv_k5(I, J), ( member(I-J, Ds), t2_alias_certain_clos(K, I, J) ), Pbs).
t2_alias_certain_clos(K, I, J) :- t2_ac_(K, [I], [I], J).
t2_ac_(_, _, Vus, J) :- memberchk(J, Vus), !.
t2_ac_(K, Front, Vus, J) :-
    findall(Y, ( member(X, Front), ( K:alias(X, Y), K:fondement(alias(X, Y), Fo) ; K:alias(Y, X), K:fondement(alias(Y, X), Fo) ),
                 t2_certain_fo(Fo), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys), Ys \== [],
    append(Vus, Ys, Vus1), t2_ac_(K, Ys, Vus1, J).

:- begin_tests(t2_k_de_test).

test(les_k_de_test_respectent_les_invariants) :-
    findall(Nom-Mode-Pb,
            ( member(Nom, [k_vide, k_jc, k_jc_alias_prop, k_jc_alias_cont, k_jc_alias_inv, k_jc_ouvert, k_jc_ouvert_prop, k_jc_ouvert_post,
                           k_jc_cibles_ouvertes, k_jc_sans_alias, k_jc_designe_prop, k_jc_chaine, k_jc_chaine_milieu_prop, k_jcm, k_ch3,
                           k_ch3_debut, k_ch3_milieu, k_ch3_fin, k_ch3_raccourci, k_jean, k_jean_ouvert, k_jean_alias_prop, k_jean_alias_cont,
                           k_jean_un_seul_alias, k_jean_r2_prop, k_tobie_ouvert, k_tobie_clos, k_tob_lt_clos, k_tob_lq_clos, k_tob_ouverts,
                           k_paris, k_paris_dist, k_homo, k_kn, k_kn_clos, k_kn2, k_dg, k_dg_inv, k_dg_prop, k_dg_post, k_dg_david_clos, k_dg_david_clos_alias_prop,
                           k_dg_ouvert, k_dg_clos_prop, k_ac, k_ac_abel_clos, k_ac_abel_clos_alias_prop, k_ac_alias, k_ac_sans_dist, k_pierre_simon, k_pierre,
                           k_david_ouvert_alias, k_david_ouvert_alias_cloture, k_triple,
                           k_k5_alias_prop, k_k5_dist_prop]),
              member(Mode, [complet, attestees_seules]),
              t2_k(Nom, Mode, K), t2_pb_k(K, Pbs), member(Pb, Pbs) ),
            Tous),
    t2_signaler(k_de_test, Tous), Tous == [].
% la contre-épreuve : le vérificateur de ce banc attrape un K qui viole INV-K5 (sinon le test précédent ne prouverait rien)
test(le_verificateur_du_banc_attrape_inv_k5) :-
    t2_k(k_k5_viole, complet, K), t2_pb_k(K, Pbs), assertion(memberchk(inv_k5(i_a, i_b), Pbs)).
% le mode attestees_seules ne garde que des faits certains, sur les individus aussi
test(attestees_seules_ne_garde_que_le_certain) :-
    t2_k(k_jc_alias_prop, attestees_seules, K),
    assertion(\+ K:alias(_, _)),
    findall(F, ( K:fondement(F, Fo), \+ t2_certain_fo(Fo) ), Hors), assertion(Hors == []).
test(les_k_de_test_ont_les_primitives_de_tranche_2) :-
    t2_k(k_jc, complet, K),
    assertion(K:designe(fr, 'JESUS', i_jesus)), assertion(K:alias(i_jesus, i_christ)),
    assertion(K:exhaustif(designe(en, 'CHRIST'))),
    assertion(K:fondement(alias(i_jesus, i_christ), attestee(prov(essai)))),
    K:cle_de_nom('Pâris', C1), K:cle_de_nom('Paris', C2), assertion(C1 == 'PARIS'), assertion(C2 == 'PARIS').

:- end_tests(t2_k_de_test).

:- begin_tests(t2_r1_r2).

% R1 : chaîne attestée (t2_01), directions de l'alias, alias proposé ou contesté (nature et provenance), plusieurs individus
test(r1_chaine_certaine_et_sens_de_l_alias) :-
    t2_ok([r1_jesus_christ_certain, r1_alias_sens_inverse, r1_chaine_par_intermediaire, r1_exhaustivite_postulee]).
test(r1_alias_propose_ou_conteste) :-
    t2_ok([r1_alias_propose, r1_alias_conteste]).
test(r1_domaine_de_deux_individus) :-
    t2_ok([r1_deux_individus_clos, r1_deux_individus_ouvert, r1_deux_individus_alias_propose, r1_deux_individus_alias_conteste]).
test(r1_liste_de_cles_est_une_disjonction) :-
    t2_ok([r1_liste_de_cles]).
% G2 : un pas non certain laisse son hypothèse, au début, au milieu, à la fin d'une chaîne ; la chaîne canonique est la moins hypothétique
test(r1_pas_non_certain_au_debut_milieu_fin) :-
    t2_ok([r1_chaine3_debut, r1_chaine3_milieu, r1_chaine3_fin, r1_chaine3_certaine, r1_chaine_milieu_propose]).
test(r1_chaine_canonique_la_moins_hypothetique) :-
    t2_ok([r1_chaine_canonique_la_moins_hypothetique]).
% R2 : un individu du domaine sans chaîne ; designation_supposee même sur un domaine clos ; hypothèses de connaissance de la chaîne
test(r2_chaine_et_supposee) :-
    t2_ok([r2_pierre_deux_individus, r2_domaine_clos_un_sans_chaine, r2_alias_propose]).
% négatifs : aucune chaîne, nom inconnu, individu clos d'un autre
test(r2_negatifs) :-
    t2_ok([r2_aucune_chaine, r2_nom_inconnu_hors_requete, r2_autre_individu_clos]).

:- end_tests(t2_r1_r2).

:- begin_tests(t2_par_la_cle).

% P6 : une égalité de clés n'est jamais une preuve d'identité : toujours designation_supposee
test(par_la_cle_sans_individu) :-
    t2_ok([cle_sans_individu, cle_sans_individu_langues_differentes, cle_accent_normalise, cle_dans_une_liste]).
test(par_la_cle_avec_individu_non_clos) :-
    t2_ok([cle_individu_non_clos, cle_deux_domaines_ouverts]).
% cas où elle est exclue : domaine du texte ou de la requête clos non vide
test(par_la_cle_exclue_par_une_cloture) :-
    t2_ok([cle_domaine_clos_r1, cle_lt_clos_individus_differents, cle_lq_clos_individus_differents]).
test(par_la_cle_negatif_cle_hors_requete) :-
    t2_ok([cle_hors_requete]).

:- end_tests(t2_par_la_cle).

:- begin_tests(t2_monde_ouvert).

% P7 : designation_supposee sauf exhaustif(designe) certain
test(sans_cloture_declaree) :-
    t2_ok([ouvert_jesus_sans_cloture, ouvert_un_individu_nomme_ne_ferme_pas]).
test(cloture_proposee_ne_ferme_pas) :-
    t2_ok([ouvert_exhaustivite_proposee, ouvert_exhaustivite_proposee_attestees_seules, ouvert_designation_proposee]).
test(cloture_attestee_ou_postulee_ferme) :-
    t2_ok([ouvert_k_clos_attestees_seules, r1_exhaustivite_postulee, cle_domaine_clos_r1]).
% un individu nommé ne ferme pas le domaine : en ajouter un à la clé n'est pas une clôture (décision du 06/12)
test(un_individu_de_plus_ne_ferme_rien) :-
    t2_ok([cle_individu_non_clos, ouvert_un_individu_nomme_ne_ferme_pas, cle_deux_domaines_ouverts]).

:- end_tests(t2_monde_ouvert).

:- begin_tests(t2_negation_d_un_nom).

test(negation_certaine_refute) :-
    t2_ok([neg_certaine, neg_d24_toutes_les_cles_niees, neg_d24_liste_d_une_cle]).
test(negation_possible_ne_refute_rien) :-
    t2_ok([neg_possible_cibles_ouvertes, neg_possible_texte_ouvert, neg_possible_alias_propose, neg_possible_alias_conteste]).
test(negation_ne_touchant_rien) :-
    t2_ok([neg_ne_touche_rien, neg_nom_etranger_aucun_effet]).
% D24 : une liste de noms n'est niée que si chacun de ses noms l'est
test(d24_liste_de_cles) :-
    t2_ok([neg_d24_une_cle_non_niee, neg_d24_toutes_les_cles_niees]).
% la négation possible d'un nom qui touche une conclusion positive : vraie sous negation_autre_designation ; certaine : contradictoire
test(negation_possible_touche_une_conclusion) :-
    t2_ok([neg_possible_touche_positif, neg_certaine_touche_positif]).
% (requalifié, point A) une seule clé d'une liste niée (D24), sans individu : l'atome est intact, aucune negation_autre_designation
test(negation_possible_liste_partielle) :-
    t2_ok([neg_possible_liste_partielle_k_vide]).

:- end_tests(t2_negation_d_un_nom).

:- begin_tests(t2_premisse_contestee).

test(meme_forme_d_origine_conteste_la_premisse) :-
    t2_ok([premisse_meme_forme_niee, premisse_meme_forme_niee_par_une_source]).
% (requalifié, point B/E1) désignation close : niée de façon certaine (non_certifiee) ; désignation ouverte : seulement possiblement
test(forme_differente_meme_cle_nie_certainement_si_designation_close) :-
    t2_ok([premisse_forme_differente_meme_cle, premisse_forme_differente_k_clos]).
test(forme_differente_meme_cle_ne_conteste_que_possiblement_si_designation_ouverte) :-
    t2_ok([premisse_forme_differente_meme_cle_ouvert]).
test(cle_differente_ne_conteste_rien) :-
    t2_ok([premisse_cle_differente_aucun_effet]).

:- end_tests(t2_premisse_contestee).

:- begin_tests(t2_distinction).

test(documentaire_certaine_donne_distincts) :-
    t2_ok([dist_documentaire_distincts, dist_documentaire_ordre_inverse, dist_documentaire_postulat]).
test(documentaire_certaine_est_seule_a_refuter_meme) :-
    t2_ok([dist_documentaire_refute_meme, dist_documentaire_refute_meme_par_types, dist_noms_admissibles_refutent]).
test(documentaire_certaine_est_seule_a_donner_un_un_dans_la_classe) :-
    t2_ok([dist_un_un_dans_la_classe]).
test(distinction_seulement_possible_ne_refute_rien) :-
    t2_ok([dist_possible_domaines_ouverts, dist_possible_un_domaine_ouvert, dist_possible_distincts_propose, dist_possible_cloture_proposee]).
test(meme_vrai_sous_negation_autre_designation) :-
    t2_ok([dist_possible_dans_la_classe_meme_vrai]).
test(meme_ancien_scenario_sans_lien_est_non_certifiee_par_inc5) :-
    t2_ok([dist_possible_dans_la_classe_inc5]).
test(d26_nom_partage_ou_alias_bloque_la_documentaire) :-
    t2_ok([dist_d26_nom_partage_meme, dist_d26_nom_partage_distincts, dist_d26_alias]).
test(noms_non_admissibles_ne_fondent_pas_la_documentaire) :-
    t2_ok([dist_nom_non_admissible_source_citee, dist_nom_non_admissible_contredit]).
test(distincts_etablie) :-
    t2_ok([dist_etablie_par_le_texte]).
test(distincts_supposee) :-
    t2_ok([dist_supposee_sans_k, dist_supposee_domaines_ouverts, dist_documentaire_proposee_retombe_sur_supposee]).
test(distincts_ni_documentaire_ni_supposee) :-
    t2_ok([dist_supposee_candidats_relies, dist_supposee_cle_commune, dist_supposee_sans_nom,
           dist_deux_noms_d_un_meme_individu, dist_deux_noms_d_un_meme_individu_meme]).

:- end_tests(t2_distinction).

:- begin_tests(t2_arbitrage).

% A : une liste de clés est une disjonction (D24) ; sa négation demande que chaque clé soit touchée
test(a_liste_et_disjonction_ont_le_meme_statut) :-
    t2_ok([arb_liste_paul_pas_pierre, arb_liste_david_pas_goliath, arb_disjonction_david_pas_goliath, neg_possible_liste_partielle_k_vide]).
test(a_liste_toutes_les_cles_niees_est_ecartee) :-          % limite
    t2_ok([arb_liste_toutes_les_cles_niees, neg_d24_toutes_les_cles_niees]).
% A, « même statut » : une clé de Ks sans individu côté requête (ici UN en fr) n'est touchée par rien : la liste reste intacte (§ 6 : « une clé que
% rien ne touche laisse l'atome intact ») alors que la disjonction, dont la branche TROIS est possiblement niée, est conditionnelle. Le contrat
% affirme les deux (« ont toujours le même statut ») : contradiction à trancher (voir le rapport), le test garde l'assertion du contrat.
test(a_liste_et_disjonction_cle_sans_individu_meme_statut) :-
    Fs = [att(designe(fr, 'TROIS', i3)), att(exhaustif(designe(fr, 'TROIS'))), att(designe(en, 'UN', i3)), post(p_exh, exhaustif(designe(en, 'UN')))],
    t2_construire(t2k_liste_dis, liste_dis, complet, Fs), t2_graphe(en, [entite(e2, homme, p_e2), nom(n21, e2, trois, p_n21), neg(n21), nom(n22, e2, un, p_n22)], G),
    QL = requete(q, nom(v(x), ['TROIS', 'UN'])), QD = requete(q, ou([nom(v(x), ['TROIS']), nom(v(x), ['UN'])])),
    t2_appel(t2k_liste_dis, G, QL, fr, resultat(SL, _, _)), t2_appel(t2k_liste_dis, G, QD, fr, resultat(SD, _, _)),
    assertion(SL == SD).
% E1 : la prémisse niée de façon certaine par K ne certifie rien
test(e1_premisse_niee_par_k_ne_certifie_rien) :-
    t2_ok([arb_premisse_niee_par_k_liste, arb_premisse_niee_par_k_atome, arb_premisse_niee_par_k_disjonction, arb_premisse_meme_cle_designation_close]).
test(e1_premisse_possiblement_niee_reste_conditionnelle) :-  % négatif
    t2_ok([arb_premisse_possiblement_niee_alias_propose, premisse_forme_differente_meme_cle_ouvert]).
% E2 : INV-K4 étendu aux désignations ; l'attestees_seules n'est jamais plus fort que complet
test(e2_cloture_postulee_attestees_seules_jamais_plus_forte) :-
    t2_ok([arb_cloture_postulee_complet, arb_cloture_postulee_attestees_seules]),
    t2_k(k_jean_post, complet, Kc), t2_k(k_jean_post, attestees_seules, Ka),
    g_nom(jean, Fs), t2_graphe(fr, Fs, G), Q = requete(q, nom(v(x), ['JOHN'])),
    t2_appel(Kc, G, Q, en, resultat(Sc, _, _)), t2_appel(Ka, G, Q, en, resultat(Sa, _, _)),
    t2_force(Sc, Fc), t2_force(Sa, Fa), assertion(Fa =< Fc + 0), assertion(Sa \== etablie).
t2_force(inconnue, 0). t2_force(non_certifiee, 1). t2_force(etablie_sous_hypotheses, 2). t2_force(etablie, 3).
t2_force(ecartee, 0). t2_force(contradictoire, 0).
% E2, visibles : la clé amputée garde ses designe certains et perd son exhaustif ; une clé non amputée garde le sien ; complet garde tout
test(e2_visibles_inv_k4_etendu) :-
    t2_k(k_jean_post, complet, Kc),
    assertion(Kc:exhaustif(designe(fr, 'JEAN'))), assertion(Kc:designe(fr, 'JEAN', i_b)),
    t2_k(k_jean_post, attestees_seules, Ka),
    assertion(\+ Ka:exhaustif(designe(fr, 'JEAN'))), assertion(Ka:designe(fr, 'JEAN', i_a)), assertion(\+ Ka:designe(fr, 'JEAN', i_b)),
    assertion(Ka:exhaustif(designe(en, 'JOHN'))), assertion(Ka:alias(i_a, i_x)).
% C : INC-5 sur le contenu des hypothèses (Ret), quel que soit le lien cité
test(c_inc5_meme_classe_non_certifiee) :- t2_ok([arb_inc5_meme_classe]).
% A corrigée (« Arbitrage de la tranche 2, suite ») : nom(X, Ks) est exactement la disjonction de ses clés (statut, appuis, hypothèses avec [Kq])
test(a_liste_et_disjonction_memes_hypotheses) :-
    t2_ok([arb2_a1_liste_trois_un, arb2_a1_disjonction_trois_un, arb_liste_paul_pas_pierre, arb2_a2_disjonction_paul,
           arb2_a3_liste_simon, arb2_a3_disjonction_simon]).
% INC-6 étendue : tous les appuis de nom et toute contrainte distincts (quel que soit le fondement)
test(inc6_etendue_distinction_documentaire_et_noms_contestes) :-
    t2_ok([arb2_d1_inc6_atteignable, arb2_d1_temoin_sans_distincts, arb2_d1_temoin_documentaire]).
test(inc6_etendue_distinction_etablie_designations_closes) :-
    t2_ok([arb2_d1b_identite_close_et_distinction, arb2_d1b_deux_individus_clos]).
test(inc6_etendue_distinction_etablie_designations_supposees) :-
    t2_ok([arb2_inc6_distinction_etablie_supposees]).
% INC-5, analogue sur des désignations closes (POINT DE CONTRAT À CONFIRMER : « Arbitrage de la tranche 2, suite », « À vérifier par la revue ») :
% deux appuis de nom d'une même classe dont des désignations closes visent deux individus (i_u, i_w) sans lien. Attendu sûr : jamais etablie.
test(inc5_analogue_designations_closes_jamais_etablie) :-
    t2_k(k_u_w_clos, complet, K),
    t2_graphe(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), nom(n2, e1, c, p_3)], G),
    Q = requete(q, et([nom(v(x), ['A']), nom(v(x), ['C'])])),
    t2_appel(K, G, Q, en, resultat(S, _, _)), t2_statut_ref(K, G, Q, en, SR),
    assertion(S \== etablie), assertion(SR \== etablie).
% limite : les mêmes désignations closes mais reliées par un alias certain : la classe peut être un seul individu (non violation)
test(inc5_analogue_designations_closes_reliees_par_alias) :-
    t2_faits_de(k_u_w_clos, F0), t2_construire(t2k_uw_alias, uw_alias, complet, [att(alias(i_u, i_w))|F0]),
    t2_graphe(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), nom(n2, e1, c, p_3)], G),
    Q = requete(q, et([nom(v(x), ['A']), nom(v(x), ['C'])])),
    t2_appel(t2k_uw_alias, G, Q, en, resultat(S, _, _)), assertion(S == etablie).
% INC-6 étendue, preuve forgée : deux classes distinctes (distinction établie par le texte, ni documentaire ni supposée), un même individu clos
test(inc6_etendue_preuve_forgee_distinction_etablie_rejetee) :-
    t2_k(k_saul_clos, complet, K), g_saul_deux(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])),
    Js = [j([1], nom(v(x), ['SAUL']), appui(n1, e1, p_2, designation('SAUL', i_s, [[i_s]]))),
          j([2], nom(v(y), ['SAUL']), appui(n2, e2, p_4, designation('SAUL', i_s, [[i_s]]))),
          j([3], distincts(v(x), v(y)), contrainte(etablie(distinct(e1, e2))))],
    t2_forge(K, G, en, en, [v(x)-e1, v(y)-e2], Js, [], P),
    t2_verif(K, G, Q, en, P, V), assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)).

:- end_tests(t2_arbitrage).

:- begin_tests(t2_inc5_inc6).

test(inc5_viole_non_certifiee) :-
    t2_ok([inc5_meme_classe_candidats_non_relies, inc5_par_coreference, inc5_une_seule_supposee]).
test(inc5_non_viole_compatibles) :-
    t2_ok([inc5_une_seule_supposee_reliee, inc5_classes_differentes, inc5_candidats_relies, inc5_candidats_relies_en_chaine]).
% INC-6 : le moteur ne tient jamais pour distinctes deux classes aux mêmes seuls candidats
test(inc6_aucune_distinction_sur_un_meme_individu) :-
    t2_ok([dist_deux_noms_d_un_meme_individu, dist_deux_noms_d_un_meme_individu_meme]).
% une preuve forgée qui viole INC-5 (deux classes fusionnées par une coréférence, mêmes preuve et σ) est rejetée
test(inc5_preuve_forgee_rejetee, [nondet]) :-
    t2_k(k_dg_ouvert, complet, K), g_dg(Fs), t2_graphe(en, Fs, G1),
    Q = requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH'])])),
    t2_appel(K, G1, Q, en, resultat(S, Els, _)), assertion(S == etablie_sous_hypotheses),
    t2_preuves(Els, [P0|_]), P0 = preuve(Id, Vs, Rg, _, Js, Hs),
    t2_graphe(en, [coref(e1, e2)|Fs], G2), satisfaction:empreinte(G2, H2),
    select(graphe(_), Vs, Vs0), nth0(2, Vs1, graphe(H2), Vs0), P = preuve(Id, Vs1, Rg, [v(x)-e1, v(y)-e1], Js, Hs),
    t2_verif(K, G2, Q, en, P, V),
    assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)).
% INC-6 forgé : deux classes tenues pour distinctes (distinction_supposee) dont les désignations supposées ne retiennent qu'un même
% individu (le K du vérificateur donne aux deux clés le même individu, à version égale)
test(inc6_preuve_forgee_rejetee) :-
    t2_k(k_ac, complet, K), g_ac(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), distincts(v(x), v(y))])),
    t2_appel(K, G, Q, en, resultat(S, Els, _)), assertion(S == etablie_sous_hypotheses),
    t2_preuves(Els, [P0|_]),
    t2_faits_de(k_ac, F0), subtract(F0, [att(designe(en, 'CAIN', i_cain))], F1), append(F1, [att(designe(en, 'CAIN', i_abel))], F2),
    t2_construire(t2k_inc6_forge, k_ac, complet, F2), K2 = t2k_inc6_forge,
    t2_remplacer_atome(i_cain, i_abel, P0, P1),
    t2_verif(K2, G, Q, en, P1, V),
    % le § 5 (V6) fait recalculer INC-6 par `incompatibilites` ; la preuve forgée change aussi K, donc d'autres contrôles
    % (contraintes : la distinction supposée n'a plus de sens) peuvent la rejeter : on exige le rejet, pas la raison seule
    assertion(V = rejete(_)).
% INC-6 : la raison `incompatibilites` doit apparaître quand seul INC-6 est violé (on le dit à part : s'il échoue, V6 ne recalcule pas INC-6)
test(inc6_raison_incompatibilites_du_verificateur) :-
    t2_k(k_ac, complet, K), g_ac(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), distincts(v(x), v(y))])),
    t2_appel(K, G, Q, en, resultat(_, Els, _)), t2_preuves(Els, [P0|_]),
    t2_faits_de(k_ac, F0), subtract(F0, [att(designe(en, 'CAIN', i_cain))], F1), append(F1, [att(designe(en, 'CAIN', i_abel))], F2),
    t2_construire(t2k_inc6_forge2, k_ac, complet, F2), K2 = t2k_inc6_forge2,
    t2_remplacer_atome(i_cain, i_abel, P0, P1),
    t2_verif(K2, G, Q, en, P1, rejete(Rs)),
    assertion(memberchk(incompatibilites, Rs)).

% C : Ret(O, C, Ks) ne dépend que du contenu de l'hypothèse : deux preuves de mêmes hypothèses et de liens différents (par la clé, ou une
% désignation) reçoivent la même décision sur INC-5 (violation : david/goliath ; compatibles : jésus/christ reliés par un alias)
test(c_inc5_meme_decision_quel_que_soit_le_lien) :-
    t2_k(k_dg_ouvert, complet, K), g_dg_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
    Hs = [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID'])), hyp(designation, designation_supposee(n2, 'GOLIATH', ['GOLIATH']))],
    Ja = [j([1], nom(v(x), ['DAVID']), appui(n1, e1, p_2, designation_par_cle('DAVID'))),
          j([2], nom(v(x), ['GOLIATH']), appui(n2, e1, p_3, designation_par_cle('GOLIATH')))],
    Jb = [j([1], nom(v(x), ['DAVID']), appui(n1, e1, p_2, designation('DAVID', i_david, [[i_david]]))),
          j([2], nom(v(x), ['GOLIATH']), appui(n2, e1, p_3, designation('GOLIATH', i_goliath, [[i_goliath]])))],
    forall(member(Js, [Ja, Jb]),
           (   t2_forge(K, G, en, en, [v(x)-e1], Js, Hs, P), t2_verif(K, G, Q, en, P, V),
               assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)) )).
test(c_inc5_meme_decision_compatibles) :-
    t2_k(k_kn2, complet, K), t2_graphe(fr, [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3)], G),
    Q = requete(q, et([nom(v(x), ['JESUS']), nom(v(x), ['CHRIST']) ])),
    Hs = [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS'])), hyp(designation, designation_supposee(n2, 'CHRIST', ['CHRIST']))],
    Ja = [j([1], nom(v(x), ['JESUS']), appui(n1, e1, p_2, designation_par_cle('JESUS'))),
          j([2], nom(v(x), ['CHRIST']), appui(n2, e1, p_3, designation_par_cle('CHRIST')))],
    Jb = [j([1], nom(v(x), ['JESUS']), appui(n1, e1, p_2, designation('JESUS', i_j, [[i_j]]))),
          j([2], nom(v(x), ['CHRIST']), appui(n2, e1, p_3, designation('CHRIST', i_c, [[i_c]])))],
    forall(member(Js, [Ja, Jb]),
           (   t2_forge(K, G, fr, fr, [v(x)-e1], Js, Hs, P), t2_verif(K, G, Q, fr, P, V),
               ( V = rejete(Rs) -> assertion(\+ memberchk(incompatibilites, Rs)) ; assertion(V == accepte) ) )).

% C : INC-6 par intersection des composantes. A suppose {i1, i2} puis {i2}, B suppose {i2} : A et B sont forcés sur i2 alors que la preuve les
% tient pour distincts (la lecture « union » ne le voit pas). B suppose {i3} : aucune violation. B suppose {i1} : A forcé sur i2, B sur i1.
t2_i6_graphe(G) :-
    t2_graphe(en, [entite(e1, homme, p_1), nom(n1, e1, p, p_2), nom(n2, e1, q, p_3), entite(e2, homme, p_4), nom(n3, e2, s, p_5)], G).
t2_i6_requete(requete(q, et([nom(v(x), ['P']), nom(v(x), ['Q']), nom(v(y), ['S']), distincts(v(x), v(y))]))).
% la preuve du moteur sur K (S désigne i3), puis présentée avec le K où S désigne `Ind` (même version) et ses atomes i3 remplacés
t2_i6_preuve(Ind, K, G, Q, P) :-
    t2_k(k_i6, complet, K0), t2_i6_graphe(G), t2_i6_requete(Q),
    t2_appel(K0, G, Q, en, resultat(_, Els, _)), t2_preuves(Els, [P0|_]),
    (   Ind == i3 -> K = K0, P = P0
    ;   t2_faits_de(k_i6, F0), subtract(F0, [att(designe(en, 'S', i3))], F1), append(F1, [att(designe(en, 'S', Ind))], F2),
        atom_concat(t2k_i6_, Ind, M), t2_construire(M, k_i6, complet, F2), K = M, t2_remplacer_atome(i3, Ind, P0, P) ).
test(c_inc6_temoin_b_suppose_i3_accepte) :-
    t2_i6_preuve(i3, K, G, Q, P), t2_verif(K, G, Q, en, P, V), assertion(V == accepte).
test(c_inc6_intersection_violee_rejetee) :-
    t2_i6_preuve(i2, K, G, Q, P), t2_verif(K, G, Q, en, P, V),
    assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)).
test(c_inc6_deux_composantes_pas_de_violation) :-
    t2_i6_preuve(i1, K, G, Q, P), t2_verif(K, G, Q, en, P, V),
    (   V = rejete(Rs) -> assertion(\+ memberchk(incompatibilites, Rs)) ; assertion(V == accepte) ).

:- end_tests(t2_inc5_inc6).

:- begin_tests(t2_invariants).

% sans individus ni convention, aucune conclusion par nom n'est sans hypothèse (E8, § 8)
test(sans_individus_aucune_conclusion_par_nom_sans_hypothese) :-
    t2_ok([cle_sans_individu, cle_sans_individu_langues_differentes, cle_accent_normalise, cle_dans_une_liste]),
    forall(( member(Q, [nom(v(x), ['TOBIE']), nom(v(x), ['TOBIE', 'AUTRE']), et([nom(v(x), ['TOBIE']), nom(v(y), ['TOBIE'])])]),
             member(LT-LQ, [fr-fr, en-fr, fr-en]) ),
           (   t2_k(k_vide, complet, K),
               t2_graphe(LT, [entite(e1, homme, p_1), nom(n1, e1, tobie, p_2), entite(e2, homme, p_3), nom(n2, e2, tobie, p_4)], G),
               t2_appel(K, G, requete(q, Q), LQ, resultat(S, Els, _)),
               assertion(S \== etablie),
               forall(( t2_preuves(Els, Ps), member(preuve(_, _, _, _, Js, Hs), Ps), member(j(_, nom(_, _), _), Js) ),
                      assertion(memberchk(hyp(designation, designation_supposee(_, _, _)), Hs))) )).
% la contre-épreuve : avec des individus clos et attestés, la même conclusion est sans hypothèse (le test précédent n'est pas vide)
test(avec_individus_clos_la_conclusion_est_sans_hypothese) :-
    t2_ok([cle_domaine_clos_r1, r1_jesus_christ_certain]).
% la convention de clé (comparaison avec 0.3) : etablie par postulat ; hors de la convention, rien
test(convention_de_cle) :-
    t2_ok([convention_cle_donne_etablie, convention_cle_pas_de_cle_commune]).
% INV-K5 est une précondition de K (§ 6, arbitrage point F) : `satisfaire/5` et le moteur de référence lèvent à la première utilisation d'un K
% error(k_invalide(inv_k5(I1, I2)), _) ; le vérificateur rejette avec la raison `fondements` ; jamais un repli. Ce qui n'est pas « certain » est admis.
t2_k5_graphe(G) :- t2_graphe(fr, [entite(e1, homme, p_1), nom(n1, e1, x1, p_2)], G).
t2_k5_requete(requete(q, nom(v(x), ['Y1']))).
t2_k5_appel(optimise, K, G, Q) :- t2_appel(K, G, Q, fr, _).
t2_k5_appel(reference, K, G, Q) :- t2_statut_ref(K, G, Q, fr, _).
test(inv_k5_k_incoherent_erreur_nommee) :-
    forall(( member(Nom, [k_k5_viole, k_k5_alias_post]), member(Moteur, [optimise, reference]) ),
           (   t2_faits_de(Nom, Fs), atomic_list_concat([t2k5, Nom, Moteur], '_', M), atomic_list_concat([k5, Nom, Moteur], '_', VN),
               t2_construire(M, VN, complet, Fs), t2_k5_graphe(G), t2_k5_requete(Q),
               catch(( t2_k5_appel(Moteur, M, G, Q), E = aucune_erreur ), E, true),
               assertion(E = error(k_invalide(inv_k5(_, _)), _)),
               (   E = error(k_invalide(inv_k5(A, B)), _) -> msort([A, B], AB), assertion(AB == [i_a, i_b]) ; true ) )).
test(inv_k5_alias_ou_distinction_non_certains_admis) :-
    forall(member(Nom, [k_k5_alias_prop, k_k5_dist_prop]),
           (   t2_k(Nom, complet, K), t2_k5_graphe(G), t2_k5_requete(Q),
               catch(( t2_appel(K, G, Q, fr, resultat(S, _, _)), Ok = oui(S) ), E, Ok = erreur(E)),
               assertion(Ok = oui(_)) )).
% le vérificateur : la preuve d'un K sain, présentée avec le K qui viole INV-K5 (même version) : raison `fondements`
test(inv_k5_verificateur_rejette_avec_fondements) :-
    t2_faits_de(k_k5_viole, [A, B, C, _Dist]), Sain = [A, B, C],
    t2_construire(t2k5_sain, k5ver, complet, Sain), t2_construire(t2k5_viole, k5ver, complet, [A, B, C, att(distincts(i_a, i_b, src))]),
    t2_k5_graphe(G), t2_k5_requete(Q),
    t2_appel(t2k5_sain, G, Q, fr, resultat(S, Els, _)), assertion(S == etablie_sous_hypotheses), t2_preuves(Els, [P|_]),
    t2_verif(t2k5_sain, G, Q, fr, P, V0), assertion(V0 == accepte),
    t2_verif(t2k5_viole, G, Q, fr, P, V), assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(fondements, Rs)).
% « Pâris » et « Paris » : même clé, deux individus ; jamais identifiés sans hypothèse
test(paris_et_paris_jamais_identifies_sans_hypothese) :-
    t2_ok([paris_cite_ville, paris_troyen_ville, paris_troyen_cite_avec_accent, paris_deux_entites_meme, paris_deux_entites_distincts,
           paris_une_classe_deux_noms]).
% homographe interlangue : pas de polysémie (E1 : les inventaires sont par langue)
test(homographe_interlangue_pas_de_polysemie) :-
    t2_ok([homographe_nom_fr, homographe_nom_en, homographe_nom_fr_vers_en, homographe_mot_commun]).

:- end_tests(t2_invariants).

% =================================================================================================================
% LES PROPRIÉTÉS GÉNÉRÉES : générateur de K, de graphes et de requêtes de nom (graine fixe, graine variable par l'environnement)
% =================================================================================================================

t2_graine_fixe(20261207).
t2_graine_variable(S) :- ( getenv('OEDIPAMAAS_GRAINE_TRANCHE2', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20271214 ).
t2_nombre_cas(N) :- ( getenv('OEDIPAMAAS_CAS_TRANCHE2', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 100 ).

t2_peut(P) :- random(X), X < P.
t2_un(L, X) :- random_member(X, L).

t2_inds([i1, i2, i3, i4]).
t2_cles(['UN', 'DEUX', 'TROIS']).
t2_noms([un, deux, trois]).

% les faits d'un K tiré : désignations certaines (att / postulat), exhaustivités (jamais certaines sur un membre incertain : ici
% tous les membres sont certains), alias de fondements variés, distinctions (INV-K5 respecté)
t2_gen_k(Faits) :-
    t2_inds(Is), t2_cles(Cs),
    findall(Es, ( member(L, [fr, en]), member(C, Cs), t2_gen_designe(L, C, Is, Es) ), Dess), append(Dess, Des),
    findall(E, ( member(L, [fr, en]), member(C, Cs), t2_a_designe(Des, L, C), t2_gen_exh(L, C, E) ), Exh),
    findall(E, ( member(A, Is), member(B, Is), A @< B, t2_peut(0.3), t2_gen_alias(A, B, E) ), Al),
    findall(E, ( member(A, Is), member(B, Is), A @< B, t2_peut(0.25), t2_gen_dist(A, B, E) ), Di0),
    t2_sans_k5(Al, Di0, Di),
    append([Des, Exh, Al, Di], Faits).
t2_a_designe(Des, L, C) :- member(E, Des), t2_fait(E, designe(L, C, _)), !.
t2_gen_designe(L, C, Is, Es) :-
    random_between(0, 2, N), random_permutation(Is, P), length(Pre, N), append(Pre, _, P),
    findall(E, ( member(I, Pre), ( t2_peut(0.9) -> E = att(designe(L, C, I)) ; E = post(p_alea, designe(L, C, I)) ) ), Es).
t2_gen_exh(L, C, E) :-
    random(X),
    (   X < 0.45 -> E = att(exhaustif(designe(L, C)))
    ;   X < 0.55 -> E = post(p_exh, exhaustif(designe(L, C)))
    ;   X < 0.70 -> E = prop(exhaustif(designe(L, C)))
    ;   X < 0.75 -> E = cont(exhaustif(designe(L, C)))
    ).
t2_gen_alias(A, B, E) :-
    random(X), ( t2_peut(0.5) -> F = alias(A, B) ; F = alias(B, A) ),
    (   X < 0.55 -> E = att(F) ; X < 0.80 -> E = prop(F) ; X < 0.90 -> E = cont(F) ; E = post(p_alias, F) ).
t2_gen_dist(A, B, E) :-
    random(X), F = distincts(A, B, bible),
    (   X < 0.70 -> E = att(F) ; X < 0.90 -> E = prop(F) ; E = post(p_dist, F) ).
% INV-K5 : retire les distinctions certaines entre individus reliés par des alias certains (fermeture)
t2_sans_k5(Al, Di0, Di) :-
    findall(X-Y, ( member(E, Al), t2_certain_e(E), t2_fait(E, alias(X, Y)) ), Pas),
    findall(D, ( member(D, Di0), \+ t2_distinction_fautive(D, Pas) ), Di).
t2_distinction_fautive(D, Pas) :- t2_certain_e(D), t2_fait(D, distincts(A, B, _)), t2_connexes(Pas, A, B).
t2_connexes(Pas, A, B) :- t2_conn_(Pas, [A], [A], B).
t2_conn_(_, _, Vus, B) :- memberchk(B, Vus), !.
t2_conn_(Pas, Front, Vus, B) :-
    findall(Y, ( member(X, Front), ( member(X-Y, Pas) ; member(Y-X, Pas) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    Ys \== [], append(Vus, Ys, Vus1), t2_conn_(Pas, Ys, Vus1, B).

% le texte : de 1 à 3 entités « homme », 0 à 2 noms chacune (15 % niés, 10 % cités), quelques coréférences
t2_gen_texte(Fs) :-
    random_between(1, 3, N), numlist(1, N, Is), t2_noms(Ns),
    findall(F, ( member(I, Is), t2_gen_entite(I, Ns, F) ), Fs0), append(Fs0, Fs1),
    findall(coref(E1, E2), ( member(I, Is), J is I + 1, memberchk(J, Is), t2_peut(0.15), atom_concat(e, I, E1), atom_concat(e, J, E2) ), Cr),
    append(Fs1, Cr, Fs).
t2_gen_entite(I, Ns, Fs) :-
    atom_concat(e, I, E), atom_concat(p_e, I, P), random_between(0, 2, K),
    (   K =:= 0 -> Js = [] ; numlist(1, K, Js) ),
    findall(Fn, ( member(J, Js), t2_gen_nom(I, J, E, Ns, Fn) ), Fns), append(Fns, Fs2),
    Fs = [entite(E, homme, P)|Fs2].
% un nom (assertion nom/4) avec ses marqueurs éventuels : 15 % nié, 10 % énoncé par une source citée
t2_gen_nom(I, J, E, Ns, [nom(A, E, Nom, Pn)|Ms]) :-
    atomic_list_concat([n, I, J], A), atomic_list_concat([p_n, I, J], Pn), t2_un(Ns, Nom),
    findall(M, t2_gen_marqueur(A, M), Ms).
t2_gen_marqueur(A, neg(A)) :- t2_peut(0.15).
t2_gen_marqueur(A, enon(A, cite(src))) :- t2_peut(0.10).

% la requête : 1 ou 2 atomes de nom (1 à 2 clés chacun), parfois meme ou distincts entre deux variables distinctes
t2_gen_req(requete(q, F)) :-
    t2_cles(Cs), random_between(1, 2, NA),
    t2_gen_ks(Cs, Ks1), t2_gen_ks(Cs, Ks2),
    (   NA =:= 1 -> F = nom(v(x), Ks1)
    ;   t2_peut(0.5) -> V2 = y, A1 = nom(v(x), Ks1), A2 = nom(v(V2), Ks2),
        (   t2_peut(0.5) -> t2_un([meme, distincts], Cn), C =.. [Cn, v(x), v(y)], F = et([A1, A2, C]) ; F = et([A1, A2]) )
    ;   F = et([nom(v(x), Ks1), nom(v(x), Ks2)])
    ).
t2_gen_ks(Cs, Ks) :-
    random_between(1, 2, N), random_permutation(Cs, P), length(Pre, N), append(Pre, _, P), sort(Pre, Ks).

t2_gen(gc(KF, LT, LQ, GF, Q)) :-
    t2_gen_k(KF), t2_un([fr, en], LT), ( t2_peut(0.6) -> LQ = LT ; t2_un([fr, en], LQ) ),
    t2_gen_texte(GF), t2_gen_req(Q).

% l'exécution d'un cas tiré : K en deux modules réutilisés
t2_gen_modules(t2k_gen_a, t2k_gen_b, t2k_gen_c).
t2_prep_gen(gc(KF, LT, _, GF, _), K, G) :-
    t2_gen_modules(Ma, _, _), t2_construire(Ma, gen, complet, KF), K = Ma, t2_graphe(LT, GF, G).

% boucle : N cas ; Prop(+Cas, -Problemes) ; un échec écrit la graine, l'indice et le cas
t2_propriete(Nom, Seed, Prop) :-
    t2_nombre_cas(N), set_random(seed(Seed)),
    format(user_error, "~w : graine ~w (OEDIPAMAAS_GRAINE_TRANCHE2), ~w cas~n", [Nom, Seed, N]),
    findall(I-Cas-Pb,
            ( between(1, N, I), t2_gen(Cas),
              catch(( call(Prop, Cas, Pbs0) -> Pbs = Pbs0 ; Pbs = [echec_inattendu] ), E, Pbs = [exception(E)]),
              member(Pb, Pbs) ),
            Tous),
    (   Tous == [] -> true
    ;   format(user_error, "~w : ECHEC, graine ~w~n", [Nom, Seed]),
        forall(( nth1(J, Tous, T), J =< 3 ), format(user_error, "  ~q~n", [T]))
    ),
    Tous == [].

% ---- P1 (G1, G2, G4, V1 à V7) : sur chaque preuve : acceptée, formée, liens et hypothèses de désignation conformes, INC-5/6, G1/G2 sur les alias
t2_p_preuves(Cas, Pbs) :-
    Cas = gc(_, LT, LQ, _, Q), t2_prep_gen(Cas, K, G),
    t2_appel(K, G, Q, LQ, resultat(_, Els, _)), t2_preuves(Els, Ps),
    findall(P, ( member(Pr, Ps), t2_pb_une_preuve(K, G, Q, LT, LQ, Pr, P) ), P1),
    findall(P, ( member(Pr, Ps), t2_pb_alias_g1g2(K, Pr, P) ), P2),
    append(P1, P2, Pbs).

% G1 et G2 : les hypothèses connaissance(alias(…)) d'une preuve sont exactement les alias non certains des chaînes citées
t2_pb_alias_g1g2(K, preuve(_, _, _, _, Js, Hs), Pb) :-
    findall(F, ( member(j(_, _, appui(_, _, _, Lien)), Js), t2_chaines_du_lien(Lien, Chs), member(Ch, Chs),
                 t2_pas_de_chaine(Ch, A, B), t2_fait_alias_de(K, A, B, F) ), Fs0), sort(Fs0, Fs),
    findall(Fa, ( member(F, Fs), K:fondement(F, Fo), \+ t2_certain_fo(Fo), t2_hyp_de_fondement(F, Fo, Fa) ), Attendues0), sort(Attendues0, Attendues),
    findall(H, ( member(H, Hs), H = hyp(_, connaissance(alias(_, _), _, _)) ), Presentes0), sort(Presentes0, Presentes),
    (   Attendues \== Presentes -> Pb = g1_g2_alias_hypotheses(attendues(Attendues), presentes(Presentes)) ).
t2_chaines_du_lien(designation(_, _, Chs), Chs).
t2_chaines_du_lien(designation_chaine(_, Ch), [Ch]).
t2_pas_de_chaine([A, B|_], A, B).
t2_pas_de_chaine([_, B, C|R], X, Y) :- t2_pas_de_chaine([B, C|R], X, Y).
t2_fait_alias_de(K, A, B, F) :- ( K:alias(A, B), F = alias(A, B) ; K:alias(B, A), F = alias(B, A) ).
t2_hyp_de_fondement(F, hypothese(Nat, Prov, Cond), hyp(Nat, connaissance(F, Prov, Cond))).

t2_p_verifier_et_inc(Cas, Pbs) :- t2_p_preuves(Cas, Pbs).

% ---- P2 : les deux moteurs rendent la même vue et le même statut
t2_p_deux_moteurs(Cas, Pbs) :-
    Cas = gc(_, _, LQ, _, Q), t2_prep_gen(Cas, K, G),
    t2_vue(K, G, Q, LQ, V1), t2_vue_ref(K, G, Q, LQ, V2), t2_appel(K, G, Q, LQ, resultat(S, _, _)), t2_statut_ref(K, G, Q, LQ, SR),
    findall(P, ( V1 \== V2, P = vues_differentes ), P1), findall(P, ( S \== SR, P = statuts_differents(S, SR) ), P2),
    append(P1, P2, Pbs).

% ---- P3 (G3) : toute substitution fausse sous K l'est encore sous K privé de ses faits non certains
t2_p_g3(Cas, Pbs) :-
    Cas = gc(KF, _, LQ, _, Q), t2_prep_gen(Cas, K, G),
    t2_gen_modules(_, Mb, _), t2_construire(Mb, gen, attestees_seules, KF), K2 = Mb,
    t2_vue(K, G, Q, LQ, vue(_, _, _, F1)), t2_vue(K2, G, Q, LQ, vue(_, _, _, F2)),
    findall(sigma_fausse_perdue(S1), ( member(S1, F1), \+ ( member(S2, F2), t2_sigma_sous(S2, S1) ) ), Pbs).
% A (métamorphique) : la liste de clés et la disjonction de ses clés ont le même statut
t2_p_liste_disjonction(Cas, Pbs) :-
    Cas = gc(_, _, LQ, _, _), t2_prep_gen(Cas, K, G),
    findall(P, ( member(K1-K2, ['DEUX'-'TROIS', 'DEUX'-'UN', 'TROIS'-'UN']),
                 QL = requete(q, nom(v(x), [K1, K2])), QD = requete(q, ou([nom(v(x), [K1]), nom(v(x), [K2])])),
                 t2_appel(K, G, QL, LQ, resultat(S1, _, _)), t2_appel(K, G, QD, LQ, resultat(S2, _, _)),
                 t2_statut_ref(K, G, QL, LQ, R1), t2_statut_ref(K, G, QD, LQ, R2),
                 (   S1 \== S2, P = statuts_differents(K1, K2, S1, S2)
                 ;   R1 \== R2, P = statuts_de_reference_differents(K1, K2, R1, R2) ) ), Pbs).
t2_sigma_sous(S2, S1) :- forall(member(B, S2), memberchk(B, S1)).

% ---- P4 : sans individus ni convention, aucune conclusion par nom n'est sans hypothèse ; aucune négation de nom n'est certaine
t2_p_sans_individus(Cas, Pbs) :-
    Cas = gc(_, LT, LQ, GF, Q), t2_gen_modules(_, _, Mc),
    t2_construire(Mc, vide, complet, []), K = Mc, t2_graphe(LT, GF, G),
    t2_appel(K, G, Q, LQ, resultat(S, Els, _)),
    findall(P, ( S == etablie, P = etablie_sans_individus ), P1),
    findall(P, ( memberchk(S, [ecartee, contradictoire]), P = refutation_par_nom_sans_individus(S) ), P2),
    findall(P, ( t2_preuves(Els, Ps), member(preuve(_, _, _, _, Js, Hs), Ps), member(j(_, nom(_, _), appui(_, _, _, _)), Js),
                 \+ memberchk(hyp(designation, designation_supposee(_, _, _)), Hs), P = nom_sans_supposee(Hs) ), P3),
    append([P1, P2, P3], Pbs).

:- begin_tests(t2_g1_g4).

% G1, G2, G4, V1 à V7 sur des preuves tirées (liens conformes, hypothèses exactes, INC-5 et INC-6 jamais violées, vérificateur accepte)
test(preuves_conformes_graine_fixe) :- t2_graine_fixe(S), t2_propriete(preuves, S, t2_p_verifier_et_inc).
test(preuves_conformes_graine_variable) :- t2_graine_variable(S), t2_propriete(preuves, S, t2_p_verifier_et_inc).
test(deux_moteurs_graine_fixe) :- t2_graine_fixe(S), t2_propriete(deux_moteurs, S, t2_p_deux_moteurs).
test(deux_moteurs_graine_variable) :- t2_graine_variable(S), t2_propriete(deux_moteurs, S, t2_p_deux_moteurs).
% G3 : une substitution fausse sous K l'est sous K privé de ses faits non certains
test(g3_graine_fixe) :- t2_graine_fixe(S), t2_propriete(g3, S, t2_p_g3).
test(g3_graine_variable) :- t2_graine_variable(S), t2_propriete(g3, S, t2_p_g3).
% cas ciblés
test(g1_g2_cas_ciblees) :-
    t2_ok([r1_alias_propose, r1_alias_conteste, r1_chaine3_debut, r1_chaine3_milieu, r1_chaine3_fin, r1_chaine_milieu_propose, r2_alias_propose]).
test(g3_cas_cible_negation_possible) :-
    t2_ok([neg_possible_cibles_ouvertes, neg_possible_alias_propose, neg_d24_une_cle_non_niee, neg_possible_touche_positif]).
test(g4_cas_cibles_incompatibilites) :-
    t2_ok([inc5_meme_classe_candidats_non_relies, inc5_par_coreference, inc5_candidats_relies]).

:- end_tests(t2_g1_g4).

:- begin_tests(t2_invariants_generes).

test(sans_individus_graine_fixe) :- t2_graine_fixe(S), t2_propriete(sans_individus, S, t2_p_sans_individus).
test(sans_individus_graine_variable) :- t2_graine_variable(S), t2_propriete(sans_individus, S, t2_p_sans_individus).

:- end_tests(t2_invariants_generes).

% =================================================================================================================
% LES TESTS MÉTAMORPHIQUES
% =================================================================================================================

% le résumé d'une réponse pour comparer des statuts : le statut et l'ensemble des σ des preuves rendues
t2_resume(K, G, Q, LQ, S-Sgs) :-
    t2_appel(K, G, Q, LQ, resultat(S, Els, _)), t2_preuves(Els, Ps),
    findall(Sg, member(preuve(_, _, _, Sg, _, _), Ps), Sgs0), msort(Sgs0, Sgs).

% renommer les identifiants d'individus ne change ni les statuts ni les hypothèses qui ne les mentionnent pas
t2_renommer(Map, T0, T) :-
    (   atom(T0), memberchk(T0-T1, Map) -> T = T1
    ;   compound(T0) -> T0 =.. [F|As0], maplist(t2_renommer(Map), As0, As), T =.. [F|As]
    ;   T = T0
    ).
t2_p_renommage(Cas, Pbs) :-
    Cas = gc(KF, LT, LQ, GF, Q), t2_prep_gen(Cas, K, G),
    Map = [i1-w4, i2-w3, i3-w2, i4-w1], t2_renommer(Map, KF, KF2),
    t2_gen_modules(_, _, Mc), t2_construire(Mc, gen_renomme, complet, KF2), t2_graphe(LT, GF, G2),
    t2_resume(K, G, Q, LQ, R1), t2_resume(Mc, G2, Q, LQ, R2),
    (   R1 == R2 -> Pbs = [] ; Pbs = [renommage_change_les_statuts(R1, R2)] ).

% ajouter un individu de même clé ne transforme jamais une conclusion avec hypothèse en conclusion sans hypothèse
% (la clôture éventuelle de (L, C) est retirée : la liste déclarée ne serait plus l'inventaire, INV-X2 de la tranche 1 par analogie)
t2_p_ajout_individu(Cas, Pbs) :-
    Cas = gc(KF, LT, LQ, GF, Q), t2_prep_gen(Cas, K, G),
    t2_appel(K, G, Q, LQ, resultat(S0, _, _)),
    random_member(L, [fr, en]), random_member(C, ['UN', 'DEUX', 'TROIS']),
    t2_sans_exh(KF, L, C, KF1),
    append(KF1, [att(designe(L, C, i_nouveau))], KF2),
    t2_gen_modules(_, _, Mc), t2_construire(Mc, gen_plus, complet, KF2), t2_graphe(LT, GF, G2),
    t2_appel(Mc, G2, Q, LQ, resultat(S1, _, _)),
    findall(P, ( S0 == etablie_sous_hypotheses, S1 == etablie, P = hypothese_perdue(L, C) ), Pbs).

% déclarer exhaustif(designe(L, C)) certain ne fait que retirer des designation_supposee, jamais en ajouter
t2_p_cloture(Cas, Pbs) :-
    Cas = gc(KF, LT, LQ, GF, Q), t2_prep_gen(Cas, K, G),
    t2_appel(K, G, Q, LQ, resultat(_, Els0, _)),
    findall(L-C, ( member(L, [fr, en]), member(C, ['UN', 'DEUX', 'TROIS']), t2_cloturable(KF, L, C) ), Cl),
    (   Cl == [] -> Pbs = []
    ;   random_member(L-C, Cl),
        t2_sans_exh(KF, L, C, KF1), append(KF1, [att(exhaustif(designe(L, C)))], KF2),
        t2_gen_modules(_, _, Mc), t2_construire(Mc, gen_clos, complet, KF2), t2_graphe(LT, GF, G2),
        t2_appel(Mc, G2, Q, LQ, resultat(_, Els1, _)),
        t2_preuves(Els0, P0), t2_preuves(Els1, P1),
        findall(P, ( member(preuve(_, _, _, Sg, _, H1), P1), member(hyp(designation, designation_supposee(O, Cl0, Ks)), H1),
                     member(preuve(_, _, _, Sg, _, _), P0),            % le même σ avait une preuve : sinon, une preuve nouvelle (INC levée), non comparée
                     \+ ( member(preuve(_, _, _, Sg, _, H0), P0), memberchk(hyp(designation, designation_supposee(O, Cl0, Ks)), H0) ),
                     P = supposee_ajoutee(L-C, Sg, designation_supposee(O, Cl0, Ks)) ), Pbs)
    ).
t2_sans_exh(KF, L, C, KF1) :- findall(E, ( member(E, KF), \+ t2_fait(E, exhaustif(designe(L, C))) ), KF1).
% (L, C) a des individus, tous certains, et n'est pas déjà clos de façon certaine
t2_cloturable(KF, L, C) :-
    member(E, KF), t2_fait(E, designe(L, C, _)), !,
    forall(( member(E2, KF), t2_fait(E2, designe(L, C, _)) ), t2_certain_e(E2)),
    \+ ( member(E3, KF), t2_fait(E3, exhaustif(designe(L, C))), t2_certain_e(E3) ).

:- begin_tests(t2_metamorphiques).

% A : nom(X, [K1, K2]) et ou([nom(X, [K1]), nom(X, [K2])]) ont le même statut (moteur optimisé et moteur de référence), sur des K tirés
test(liste_de_cles_et_disjonction_meme_statut_graine_fixe) :- t2_graine_fixe(S), t2_propriete(liste_disjonction, S, t2_p_liste_disjonction).
test(liste_de_cles_et_disjonction_meme_statut_graine_variable) :- t2_graine_variable(S), t2_propriete(liste_disjonction, S, t2_p_liste_disjonction).

test(renommer_les_identifiants_graine_fixe) :- t2_graine_fixe(S), t2_propriete(renommage, S, t2_p_renommage).
test(renommer_les_identifiants_graine_variable) :- t2_graine_variable(S), t2_propriete(renommage, S, t2_p_renommage).
test(ajouter_un_individu_de_meme_cle_graine_fixe) :- t2_graine_fixe(S), t2_propriete(ajout_individu, S, t2_p_ajout_individu).
test(ajouter_un_individu_de_meme_cle_graine_variable) :- t2_graine_variable(S), t2_propriete(ajout_individu, S, t2_p_ajout_individu).
test(declarer_exhaustif_graine_fixe) :- t2_graine_fixe(S), t2_propriete(cloture, S, t2_p_cloture).
test(declarer_exhaustif_graine_variable) :- t2_graine_variable(S), t2_propriete(cloture, S, t2_p_cloture).
% cas ciblés : l'ajout d'un individu non clos ne ferme rien ; la clôture retire la supposée
test(cas_cible_cloture_retire_la_supposee) :-
    t2_ok([ouvert_jesus_sans_cloture, r1_jesus_christ_certain, r1_deux_individus_ouvert, r1_deux_individus_clos]),
    forall(member(Av-Ap, [k_jc_ouvert-k_jc, k_jean_ouvert-k_jean]),
           (   ( Av == k_jc_ouvert -> N = jesus, Ks = ['CHRIST'], LT = fr, LQ = en ; N = jean, Ks = ['JOHN'], LT = fr, LQ = en ),
               g_nom(N, F), t2_graphe(LT, F, G), Q = requete(q, nom(v(x), Ks)),
               t2_k(Av, complet, K1), t2_k(Ap, complet, K2),
               t2_appel(K1, G, Q, LQ, resultat(S1, E1, _)), t2_appel(K2, G, Q, LQ, resultat(S2, E2, _)),
               assertion(S1 == etablie_sous_hypotheses), assertion(S2 == etablie),
               t2_preuves(E1, [preuve(_, _, _, _, _, H1)|_]), t2_preuves(E2, [preuve(_, _, _, _, _, H2)|_]),
               assertion(memberchk(hyp(designation, designation_supposee(_, _, _)), H1)), assertion(H2 == []) )).
test(cas_cible_un_individu_de_plus_ne_donne_jamais_etablie) :-
    % k_tobie_ouvert + un individu de même clé : toujours sous hypothèse ; k_vide + un individu : sous hypothèse
    forall(member(Faits, [[att(designe(fr, 'TOBIE', i_t)), att(designe(fr, 'TOBIE', i_u))], [att(designe(fr, 'TOBIE', i_t)), prop(designe(fr, 'TOBIE', i_u))]]),
           (   t2_construire(t2k_plus, plus, complet, Faits), g_nom(tobie, F), t2_graphe(fr, F, G),
               t2_appel(t2k_plus, G, requete(q, nom(v(x), ['TOBIE'])), fr, resultat(S, _, _)), assertion(S == etablie_sous_hypotheses) )).

:- end_tests(t2_metamorphiques).

% =================================================================================================================
% LE VÉRIFICATEUR : acceptation des preuves du moteur sur tous les cas (déjà dans chaque cas) et mutations du § 5 adaptées
% =================================================================================================================

t2_remplacer_atome(Old, New, T0, T) :-
    (   T0 == Old -> T = New
    ;   compound(T0) -> T0 =.. [F|As0], maplist(t2_remplacer_atome(Old, New), As0, As), T =.. [F|As]
    ;   T = T0
    ).

% mut2(Id, Cas, Alteration, Controles) : la preuve du cas, altérée, est rejetée, et l'un des Controles est parmi les raisons
%  Alterations : retirer_hyp(Patron) | ajouter_hyp(H) | remplacer_hyp(Patron, H) | nature(Patron, N2) | provenance(Old, New) |
%    conditions(Old, New) | lien(Fn) (Fn(Old, New) sur le premier lien de désignation où elle réussit) |
%    atome_des_liens(Old, New) | contrainte(Old, New) | et(Liste) | changer_mode(Mode) | changer_langues(Old, New)
mut2(d01, r2_alias_propose, retirer_hyp(hyp(connaissance_non_attestee, _)), [hypotheses]).          % m17 : la connaissance de la chaîne retirée
mut2(d02, r1_alias_conteste, retirer_hyp(hyp(connaissance_contestee, _)), [hypotheses]).
mut2(d03, r2_pierre_deux_individus, retirer_hyp(hyp(designation, designation_supposee(_, _, _))), [hypotheses]).   % m18
mut2(d04, cle_sans_individu, retirer_hyp(hyp(designation, designation_supposee(_, _, _))), [hypotheses]).           % m19
mut2(d05, ouvert_jesus_sans_cloture, retirer_hyp(hyp(designation, designation_supposee(_, _, _))), [hypotheses]).
mut2(d06, r1_jesus_christ_certain, ajouter_hyp(hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))), [hypotheses]).   % en trop (G2)
mut2(d07, ouvert_jesus_sans_cloture, remplacer_hyp(hyp(designation, designation_supposee(_, _, _)),
                                                    hyp(designation, designation_supposee(n1, 'JESUS', ['AUTRE']))), [hypotheses]).
mut2(d08, ouvert_jesus_sans_cloture, nature(hyp(designation, designation_supposee(_, _, _)), identite), [hypotheses]).
mut2(d09, ouvert_jesus_sans_cloture, nature(hyp(designation, designation_supposee(_, _, _)), lecture_sens), [hypotheses]).
mut2(d10, r1_alias_propose, nature(hyp(connaissance_non_attestee, _), connaissance_contestee), [hypotheses, fondements]).
mut2(d11, r1_alias_conteste, nature(hyp(connaissance_contestee, _), connaissance_non_attestee), [hypotheses, fondements]).
mut2(d12, r1_alias_propose, nature(hyp(connaissance_non_attestee, _), lecture_sens), [hypotheses]).
mut2(d13, r1_alias_propose, provenance(prov(essai), prov(autre)), [fondements, hypotheses]).
mut2(d14, r1_alias_propose, conditions(conditions(toutes, essai), conditions(fr, essai)), [fondements, hypotheses]).
mut2(d15, r1_chaine3_debut, retirer_hyp(hyp(connaissance_non_attestee, _)), [hypotheses]).            % début de chaîne
mut2(d16, r1_chaine3_milieu, retirer_hyp(hyp(connaissance_contestee, _)), [hypotheses]).              % milieu
mut2(d17, r1_chaine3_fin, retirer_hyp(hyp(connaissance_non_attestee, _)), [hypotheses]).              % fin
mut2(d18, cle_sans_individu, lien(t2_lf_par_cle_vers_cle), [liens]).                                  % la clé du 0.3 ne prouve plus rien
mut2(d19, cle_sans_individu, lien(t2_lf_par_cle_vers_individu), [liens]).                             % un individu que K n'a pas
mut2(d20, r1_jesus_christ_certain, atome_des_liens(i_christ, i_goliath), [liens]).                    % un pas inventé
mut2(d21, r1_chaine3_certaine, atome_des_liens(i_1, i_9), [liens]).                                   % un pas inventé au milieu
mut2(d22, r1_deux_individus_clos, lien(t2_lf_retirer_chaine), [liens]).                               % un chemin retiré d'une « couverture »
mut2(d23, r1_deux_individus_clos, lien(t2_lf_r1_vers_r2), [liens, hypotheses]).                       % R1 réécrite en R2 (sans la supposée)
mut2(d24, r1_deux_individus_clos, et([lien(t2_lf_r1_vers_r2),
                                      ajouter_hyp(hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN'])))]), [liens]).   % R1 réécrite en R2 + supposée
mut2(d25, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible), documentaire(i_david, i_david, bible)), [contraintes]).   % m20
mut2(d26, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible), documentaire(i_david, i_goliath, autre)), [contraintes]).
mut2(d27, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible), hypothese), [contraintes, hypotheses]).
mut2(d28, dist_supposee_sans_k, retirer_hyp(hyp(identite, distinction_supposee(_, _, _, _))), [hypotheses]).
mut2(d29, dist_possible_dans_la_classe_meme_vrai, retirer_hyp(hyp(designation, negation_autre_designation(_))), [hypotheses]).
mut2(d30, neg_possible_touche_positif, retirer_hyp(hyp(designation, negation_autre_designation(_))), [hypotheses]).
% (d31 : requalifiée, point B/E1 : sa base est maintenant le cas à désignation ouverte, où la négation de la prémisse n'est que possible ;
%  ancienne base premisse_forme_differente_meme_cle, devenue non_certifiee : elle n'a plus de preuve à muter)
mut2(d31, premisse_forme_differente_meme_cle_ouvert, retirer_hyp(hyp(designation, negation_autre_designation(nom(_, ['JESUS'])))), [hypotheses]).
mut2(d32, r1_jesus_christ_certain, changer_mode(attestees_seules), [versions]) :- true.               % une preuve de K complet avec K attestees_seules
mut2(d33, r1_jesus_christ_certain, changer_langues(langues(fr, en), langues(en, en)), [langues]).
mut2(d34, r1_jesus_christ_certain, changer_langues(langues(fr, en), langues(fr, fr)), [langues]).
mut2(d35, ouvert_designation_proposee, conditions(conditions(fr, essai), conditions(en, essai)), [fondements, hypotheses]).   % un fait d'une autre langue
mut2(d36, ouvert_designation_proposee, retirer_hyp(hyp(connaissance_non_attestee, connaissance(designe(_, _, _), _, _))), [hypotheses]).

% les transformations de lien
t2_lf_par_cle_vers_cle(designation_par_cle(C), cle(C)).
t2_lf_par_cle_vers_individu(designation_par_cle(C), designation(C, i_inconnu, [[i_inconnu]])).
t2_lf_retirer_chaine(designation(C, I0, Chs), designation(C, I0, Chs1)) :-
    select(Ch, Chs, Chs1), Ch = [F|_], F \== I0, !.
t2_lf_r1_vers_r2(designation(C, I0, Chs), designation_chaine(C, Ch)) :- member(Ch, Chs), Ch = [I0|_], !.

t2_muter(et(L), P0, P) :- !, foldl([A, P1, P2]>>t2_muter(A, P1, P2), L, P0, P).
t2_muter(retirer_hyp(Pat), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs1)) :-
    select(H, Hs, Hs1), subsumes_term(Pat, H), !.
t2_muter(ajouter_hyp(H), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs1)) :- !, sort([H|Hs], Hs1).
t2_muter(remplacer_hyp(Pat, H), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    select(H0, Hs, Hs1), subsumes_term(Pat, H0), !, sort([H|Hs1], Hs2).
t2_muter(nature(Pat, N2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    select(H0, Hs, Hs1), subsumes_term(Pat, H0), !, H0 = hyp(_, C), sort([hyp(N2, C)|Hs1], Hs2).
t2_muter(provenance(P1, P2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    select(hyp(N, connaissance(F, P1, C)), Hs, Hs1), !, sort([hyp(N, connaissance(F, P2, C))|Hs1], Hs2).
t2_muter(conditions(C1, C2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    select(hyp(N, connaissance(F, P, C1)), Hs, Hs1), !, sort([hyp(N, connaissance(F, P, C2))|Hs1], Hs2).
t2_muter(lien(Fn), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js2, Hs)) :-
    select(j(C, A, appui(X, E, Pa, L0)), Js, j(C, A, appui(X, E, Pa, L1)), Js2), call(Fn, L0, L1), !.
t2_muter(atome_des_liens(Old, New), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js2, Hs)) :-
    select(j(C, A, appui(X, E, Pa, L0)), Js, j(C, A, appui(X, E, Pa, L1)), Js2), t2_lien_desig(L0),
    t2_remplacer_atome(Old, New, L0, L1), L1 \== L0, !.
t2_muter(contrainte(Old, New), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js2, Hs)) :-
    select(j(C, A, contrainte(Old)), Js, j(C, A, contrainte(New)), Js2), !.
t2_muter(changer_langues(L1, L2), preuve(I, V, R, S, Js, Hs), preuve(I, V2, R, S, Js, Hs)) :-
    memberchk(L1, V), !, t2_remplacer_atome(L1, L2, V, V2).
t2_muter(_, P, P).     % une altération qui ne s'applique pas : signalée « sans effet », jamais acceptée en silence

t2_pb_mutation(mut2(Id, Cas, Alt, Ctls), Pbs) :-
    catch(( t2_pb_mutation_(Id, Cas, Alt, Ctls, Pbs0) -> Pbs = Pbs0 ; Pbs = [mutation(Id, echec_inattendu)] ), E, Pbs = [mutation(Id, exception(E))]).
t2_pb_mutation_(Id, Cas, Alt, Ctls, Pbs) :-
    c2(Cas, KNom, Mode, LT, LQ, Faits, Req, _, _), !,
    t2_k(KNom, Mode, K0), t2_graphe(LT, Faits, G),
    t2_appel(K0, G, Req, LQ, resultat(_, Els, _)), t2_preuves(Els, Ps),
    (   Ps == [] -> Pbs = [mutation(Id, pas_de_preuve_a_alterer(Cas))]
    ;   findall(P, ( member(Pr0, Ps), t2_une_mutation(Id, Alt, Ctls, K0, KNom, G, Req, LQ, Pr0, P) ), Pbs)
    ).
t2_une_mutation(Id, Alt, Ctls, K0, KNom, G, Q, LQ, Pr0, P) :-
    (   Alt = changer_mode(M2) -> t2_k(KNom, M2, K), Pr = Pr0
    ;   K = K0, t2_muter(Alt, Pr0, Pr)
    ),
    (   Alt \= changer_mode(_), Pr == Pr0 -> P = mutation(Id, sans_effet)
    ;   t2_verif(K, G, Q, LQ, Pr, V),
        (   V = rejete(Rs), member(C, Ctls), memberchk(C, Rs) -> fail
        ;   V = rejete(Rs) -> P = mutation(Id, raison_attendue(Ctls), raisons(Rs))
        ;   P = mutation(Id, acceptee_a_tort)
        )
    ).

:- begin_tests(t2_verificateur).

% le vérificateur accepte les preuves du moteur sur tous les cas (en plus de chaque test de cas)
test(toute_preuve_du_moteur_est_acceptee) :-
    findall(Id, c2(Id, _, _, _, _, _, _, _, _), Ids0), sort(Ids0, Ids),
    findall(Id-Pb, ( member(Id, Ids), t2_pb_acceptation(Id, Pbs), member(Pb, Pbs) ), Tous),
    t2_signaler(acceptation, Tous), Tous == [].
test(le_banc_de_mutations_n_est_pas_vide) :-
    findall(Id, mut2(Id, _, _, _), Ids), length(Ids, N), assertion(N >= 30).
test(toute_mutation_est_rejetee_avec_la_raison_attendue) :-
    findall(Id-Pb, ( mut2(Id, Cas, Alt, Ctl), t2_pb_mutation(mut2(Id, Cas, Alt, Ctl), Pbs), member(Pb, Pbs) ), Tous),
    t2_signaler(mutations, Tous), Tous == [].
% contre-épreuve : les preuves non altérées des mêmes cas sont acceptées (le banc ne rejette pas tout)
test(contre_epreuve_les_preuves_non_alterees_sont_acceptees) :-
    findall(Cas, mut2(_, Cas, _, _), Cs0), sort(Cs0, Cs),
    findall(Cas-Pb, ( member(Cas, Cs), t2_pb_acceptation(Cas, Pbs), member(Pb, Pbs) ), Tous),
    t2_signaler(contre_epreuve, Tous), Tous == [].
% deux S0 pour une occurrence, analogue : deux chaînes de départ différentes pour une même occurrence (R1 : une chaîne par individu,
% I0 parmi eux) : le lien reste valide si I0 change pour un autre individu du domaine ; il est rejeté si I0 n'est pas du domaine
test(i0_hors_du_domaine_est_rejete) :-
    c2(r1_deux_individus_clos, KNom, Mode, LT, LQ, Fs, Req, _, _), t2_k(KNom, Mode, K), t2_graphe(LT, Fs, G),
    t2_appel(K, G, Req, LQ, resultat(_, Els, _)), t2_preuves(Els, [P0|_]),
    t2_remplacer_atome(i_a, i_zzz, P0, P1), t2_verif(K, G, Req, LQ, P1, V),
    assertion(V = rejete(_)).

:- end_tests(t2_verificateur).

t2_pb_acceptation(Id, Pbs) :-
    c2(Id, KNom, Mode, LT, LQ, Faits, Req, _, _), !,
    catch(( t2_k(KNom, Mode, K), t2_graphe(LT, Faits, G), t2_appel(K, G, Req, LQ, resultat(_, Els, _)), t2_preuves(Els, Ps),
            findall(P, ( member(Pr, Ps), t2_verif(K, G, Req, LQ, Pr, V), V \== accepte, P = non_acceptee(V) ), Pbs) ),
          E, Pbs = [exception(E)]).

% =================================================================================================================
% LE PROTOCOLE (§ 7) : la nature `designation` est admise par le validateur
% =================================================================================================================

:- begin_tests(t2_protocole).

test(designation_dans_la_liste_fermee_des_natures) :-
    protocole:natures_hypotheses_1_1(Ns), assertion(memberchk(designation, Ns)), assertion(memberchk(identite, Ns)),
    msort(Ns, S), assertion(length(S, 6)).
% une hypothèse de désignation d'une preuve du moteur est rendue en JSON, de nature « designation »
test(hypothese_de_designation_rendue_en_json) :-
    c2(ouvert_jesus_sans_cloture, KNom, Mode, LT, LQ, Fs, Req, _, _), t2_k(KNom, Mode, K), t2_graphe(LT, Fs, G),
    t2_appel(K, G, Req, LQ, resultat(_, Els, _)), t2_preuves(Els, [preuve(_, _, _, _, _, Hs)|_]),
    member(H, Hs), H = hyp(designation, _), !,
    sortie_noyau:hypothese_json(H, J), assertion(J.nature == "designation"), assertion(string(J.contenu)).
test(hypothese_de_negation_autre_designation_rendue_en_json) :-
    sortie_noyau:hypothese_json(hyp(designation, negation_autre_designation(nom(e1, ['CHRIST']))), J),
    assertion(J.nature == "designation").
% le validateur du protocole 1.1 accepte la nature designation et refuse une nature hors liste
test(le_validateur_accepte_la_nature_designation) :-
    D = _{protocole: "1.1"},
    assertion(\+ protocole:c_nature(D, [hypotheses, 0, nature], "designation", _)),
    assertion(\+ protocole:c_nature(D, [hypotheses, 0, nature], "identite", _)),
    assertion(protocole:c_nature(D, [hypotheses, 0, nature], "designation_bidon", _)).

:- end_tests(t2_protocole).
