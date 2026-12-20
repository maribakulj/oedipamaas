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
% (B4, 14/12) le même, sans la distinction attestée : l'alias proposé ne contredit aucun fait certain de K
k2_var(k_dg_david_clos_alias_prop_sans_dist, k_dg_david_clos_alias_prop, [att(distincts(i_david,i_goliath,bible))], []).
k2_var(k_dg_ouvert, k_dg, [att(exhaustif(designe(en,'DAVID'))), att(exhaustif(designe(en,'GOLIATH')))], []).
k2_var(k_dg_clos_prop, k_dg, [att(exhaustif(designe(en,'GOLIATH')))], [prop(exhaustif(designe(en,'GOLIATH')))]).
% Abel / Caïn : jamais clos (t2_08)
k2(k_ac, [att(designe(en,'ABEL',i_abel)), att(designe(en,'CAIN',i_cain)), att(distincts(i_abel,i_cain,bible))]).
k2_var(k_ac_abel_clos, k_ac, [], [att(exhaustif(designe(en,'ABEL')))]).
% (c4473a2) même K, les deux individus reliés par un alias seulement proposé (alias quelconque : INC-5 ne s'applique pas ; INV-K5 : l'alias
% n'est pas certain)
k2_var(k_ac_abel_clos_alias_prop, k_ac_abel_clos, [], [prop(alias(i_abel,i_cain))]).
% (B5, 14/12) témoin négatif de B5 : le même, SANS le distincts attesté : l'alias proposé n'est réfuté par rien, la preuve de repli (« par la clé ») reste compatible
k2_var(k_ac_abel_clos_alias_prop_sans_dist, k_ac_abel_clos_alias_prop, [att(distincts(i_abel,i_cain,bible))], []).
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
% (Q-A2 (a), 19/12 : dans le domaine de (b2), le K k_jean_post n'a aucun alias non certain (l'alias i_a/i_x est attesté) ; pas de garde nécessaire)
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
% REQUALIFIÉ (B1, 14/12, forme documentaire/5) pour les quatre cas dont l'extra est contrainte(documentaire(_, _, bible, ['DAVID'], ['GOLIATH'])) :
% ANCIEN ATTENDU contrainte(documentaire(_, _, bible)). Les clés sont celles des noms admissibles de chaque classe (David, Goliath).
% témoins de d1 : sans la contrainte, aucune incompatibilité (conditionnelle) ; la contrainte documentaire seule (David, Goliath) est etablie
c2(arb2_d1_temoin_sans_distincts, k_saul_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL'])])), a(etablie_sous_hypotheses, nat_dans([designation])), []) :- g_saul_conteste(F).
c2(arb2_d1_temoin_documentaire, k_saul_ouvert, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), a(etablie, exact([])), [contrainte(documentaire(_, _, bible, ['DAVID'], ['GOLIATH']))]) :-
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
   a(etablie, exact([])), [contrainte(documentaire(_, _, bible, ['DAVID'], ['GOLIATH']))]) :- g_dg(F).
% la distinction dans l'autre ordre (distincts(Goliath, David)) : symétrique
c2(dist_documentaire_ordre_inverse, k_dg_inv, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
   a(etablie, exact([])), [contrainte(documentaire(_, _, bible, ['DAVID'], ['GOLIATH']))]) :- g_dg(F).
% documentaire certaine par un postulat (certain)
c2(dist_documentaire_postulat, k_dg_post, complet, en, en, F, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
   a(etablie, exact([])), [contrainte(documentaire(_, _, bible, ['DAVID'], ['GOLIATH']))]) :- g_dg(F).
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
% REQUALIFIÉ (B4, 14/12 : « Tranche 2 après la revue sémantique », INC-4 étendue). ANCIEN ATTENDU : etablie_sous_hypotheses, hypothèses
% et([nat_dans([designation, connaissance_non_attestee]), contient([hyp(connaissance_non_attestee, connaissance(alias(i_abel, i_cain), _, _)),
% hyp(designation, negation_autre_designation(meme(_, _)))])]) : la preuve passait par l'alias ABEL -> CAIN seulement proposé. K tient pour
% certain distincts(i_abel, i_cain) : en tenant pour certain l'alias de l'hypothèse (INC-4 étendue), INV-K5 est violée, la preuve par l'alias est
% incompatible et disparaît. Elle n'est PAS la seule : CAIN, non clos, se prouve aussi sans alias (R1 sur son propre domaine, ou « par la clé »)
% sous designation_supposee(n2, 'CAIN', ['CAIN']) ; INC-5 n'est pas violée (candidats {i_abel} et {i_cain} reliés par l'alias QUELCONQUE, § 6).
% ATTENDU DU 14/12 (B4) : etablie_sous_hypotheses, aucune hypothèse de connaissance, exactement negation_autre_designation(meme) et la designation supposée.
% REQUALIFIÉ (B5, 14/12 : docs/NOYAU_0_4.md, « B5, INC-5 et un alias que K réfute » et § 6, INC-5). La preuve de repli « par la clé » n'était compatible
% qu'à travers l'alias proposé que K réfute (distincts attesté) : en B5, un couple de candidats dont les classes d'alias certains sont reliées par un
% distincts certain n'est pas « relié ». Les candidats {i_abel} et {i_cain} n'ont donc aucun couple relié : INC-5 s'applique, la preuve de repli est
% incompatible, et la preuve par l'alias l'était déjà (B4). NOUVEL ATTENDU : non_certifiee.
c2(dist_possible_dans_la_classe_meme_vrai, k_ac_abel_clos_alias_prop, complet, en, en, F, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
   a(non_certifiee, rien), []) :- g_ac_meme_classe(F).
% (B5, 14/12) témoin négatif : même requête, alias proposé sans distincts certain : le couple reste relié, le statut est etablie_sous_hypotheses (le moteur
% prouve par l'alias proposé, sous une hypothèse de connaissance ; la preuve de repli (sans negation_autre_designation, rien ne touche le meme) est acceptée par le vérificateur,
% voir t2_b5:b5_temoin_meme_repli_accepte, sans cette hypothèse) ; sa preuve ne porte pas negation_autre_designation, d'où l'autre base de d29
c2(b5_meme_alias_sans_distincts_repli_reste, k_ac_abel_clos_alias_prop_sans_dist, complet, en, en, F, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
   a(etablie_sous_hypotheses, nat_dans([designation, connaissance_non_attestee])), []) :- g_ac_meme_classe(F).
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
% REQUALIFIÉ (B4, 14/12). ANCIEN K : k_dg_david_clos_alias_prop (alias proposé ET distincts(i_david, i_goliath) attesté) ; avec ce K, l'alias
% supposé relie deux individus certainement distincts : la preuve par l'alias est incompatible (INC-4 étendue), voir le cas suivant. Le test
% visait INC-5 (« candidats reliés : pas de violation ») : il est joué sur le K sans `distincts`, où B4 ne joue pas. ATTENDU INCHANGÉ.
c2(inc5_une_seule_supposee_reliee, k_dg_david_clos_alias_prop_sans_dist, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
   a(etablie_sous_hypotheses, et([nat_dans([designation, connaissance_non_attestee]),
                                  contient([hyp(connaissance_non_attestee, connaissance(alias(i_david, i_goliath), _, _))])])), []) :-
    g_dg_meme_classe(F).
% B4 (14/12) : le cas d'origine, avec le `distincts` attesté. La preuve par l'alias proposé est incompatible (INV-K5 violée en tenant l'alias pour
% certain) et disparaît ; elle n'est pas la seule (GOLIATH, non clos, se prouve « par la clé » sous designation_supposee, INC-5 non violée : candidats
% reliés par l'alias quelconque) : etablie_sous_hypotheses, sans hypothèse de connaissance.
% REQUALIFIÉ (B5, 14/12). ANCIEN ATTENDU (B4) : a(etablie_sous_hypotheses, et([exact([hyp(designation, designation_supposee(n2, 'GOLIATH', ['GOLIATH']))]),
% sans([hyp(_, connaissance(_, _, _))])])). Avec B5, les candidats {i_david} et {i_goliath} ont des classes d'alias certains reliées par distincts
% (attesté) : le couple n'est pas relié, INC-5 s'applique à la preuve de repli. NOUVEL ATTENDU : non_certifiee, comme sans l'alias (inc5_une_seule_supposee, K1).
c2(inc5_une_seule_supposee_reliee_distincts_b4, k_dg_david_clos_alias_prop, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
   a(non_certifiee, rien), []) :-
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
% (B1, 14/12 : documentaire/5 ; ancien patron documentaire(_, _, _))
t2_paires_distinctes(Sigma, Js, Hs, Paires) :-
    findall(C1-C2, ( member(hyp(identite, distinction_supposee(X, Y, _, _)), Hs), memberchk(X-C1, Sigma), memberchk(Y-C2, Sigma) ), P1),
    findall(C1-C2, ( member(j(_, distincts(X, Y), contrainte(documentaire(_, _, _, _, _))), Js), memberchk(X-C1, Sigma), memberchk(Y-C2, Sigma) ), P2),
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
% (Q-A2 (a), 19/12 : (b2) vaut pour un texte sans négation et un K sans alias non certain visible en complet ; k_jean_post n'a qu'un alias attesté,
%  donc dans le domaine ; le contre-modèle hors domaine est cf3_03 de donnees_campagne_a/ksa_cas.pl ; aucun attendu ne change)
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
% B4 (14/12) : l'alias supposé entre deux individus certainement distincts rend la preuve par l'alias incompatible ; INC-5 reste non violée
% REQUALIFIÉ (B5, 14/12) : ANCIEN ATTENDU etablie_sous_hypotheses par la preuve de repli ; maintenant non_certifiee (INC-5 s'applique, B5).
test(b4_inc5_alias_suppose_entre_distincts_ecarte_la_preuve_par_l_alias) :-
    t2_ok([inc5_une_seule_supposee_reliee_distincts_b4]).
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
    findall(E, ( member(L, [fr, en]), member(C, Cs), t2_a_designe(Des, L, C), t2_gen_exh(L, C, E0), t2_x1(Des, L, C, E0, E) ), Exh),
    findall(E, ( member(A, Is), member(B, Is), A @< B, t2_peut(0.3), t2_gen_alias(A, B, E) ), Al),
    findall(E, ( member(A, Is), member(B, Is), A @< B, t2_peut(0.25), t2_gen_dist(A, B, E) ), Di0),
    t2_sans_k5(Al, Di0, Di),
    append([Des, Exh, Al, Di], Faits).
% INV-X1 des désignations (docs/NOYAU_0_4.md § 6, précondition de K, 14/12) : une clôture ATTESTÉE n'a que des membres attestés ; sinon K est invalide
% (error(k_invalide(inv_x1(L, C, I)), _)). Le générateur, antérieur à cette précondition, tirait un designe postulé sous une clôture attestée : la clôture
% est alors postulée (aucun tirage de plus : les graines produisent les mêmes K, à la clôture près). ANCIEN : la clôture restait attestée.
t2_x1(Des, L, C, att(exhaustif(designe(L, C))), post(p_exh, exhaustif(designe(L, C)))) :-
    member(E, Des), t2_fait(E, designe(L, C, _)), \+ E = att(_), !.
t2_x1(_, _, _, E, E).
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
        t2_sans_exh(KF, L, C, KF1), t2_x1(KF1, L, C, att(exhaustif(designe(L, C))), Ex), append(KF1, [Ex], KF2),   % B1/X1, 14/12 : ancien : att(exhaustif(...)) toujours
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
% REQUALIFIÉES (B1, 14/12, forme documentaire/5 : l'ancienne forme documentaire(i_david, i_goliath, bible) à trois arguments ne s'appliquait plus à la
% preuve, la mutation était « sans effet »). Mêmes mutations, clés des noms admissibles ['DAVID'] et ['GOLIATH'] ; le vérificateur recalcule les clés.
mut2(d25, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_david, bible, ['DAVID'], ['GOLIATH'])), [contraintes]).   % m20
mut2(d26, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, autre, ['DAVID'], ['GOLIATH'])), [contraintes]).
mut2(d27, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), hypothese), [contraintes, hypotheses]).
% nouvelles (B1, 14/12) : les clés sont recalculées par le vérificateur : liste tronquée, clé en trop, clés échangées entre les deux classes
mut2(d25b, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, bible, [], ['GOLIATH'])), [contraintes]).
mut2(d25c, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, bible, ['DAVID', 'ZZZ'], ['GOLIATH'])), [contraintes]).
mut2(d25d, dist_documentaire_distincts, contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, bible, ['GOLIATH'], ['DAVID'])), [contraintes]).
mut2(d28, dist_supposee_sans_k, retirer_hyp(hyp(identite, distinction_supposee(_, _, _, _))), [hypotheses]).
% REQUALIFIÉE (B5, 14/12) : l'ancienne base dist_possible_dans_la_classe_meme_vrai est devenue non_certifiee (INC-5 B5) : « pas_de_preuve_a_alterer ». Plus aucun
% cas du moteur ne porte negation_autre_designation(meme(_, _)) : avec un alias proposé non réfuté, le moteur prouve par l'alias (hypothèse de connaissance), et
% sans alias INC-5 s'applique. La base est un cas qui porte encore une preuve avec negation_autre_designation (arb2_a3_liste_simon), MÊME mutation ;
% la variante « meme » n'a plus de support : sans distinction possible, negation_autre_designation(meme) est une hypothèse en trop (t2_b5:b5_temoin_meme_repli_hypothese_en_trop_rejetee).
% ANCIENNE LIGNE : mut2(d29, dist_possible_dans_la_classe_meme_vrai, retirer_hyp(hyp(designation, negation_autre_designation(_))), [hypotheses]).
mut2(d29, arb2_a3_liste_simon, retirer_hyp(hyp(designation, negation_autre_designation(_))), [hypotheses]).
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

% =================================================================================================================
% REVUE SÉMANTIQUE DE LA TRANCHE 2 (orchestrateur, 14/12) : B1, B4 (INC-4 étendue), et le test unitaire de Q5
%   Source des attendus : docs/NOYAU_0_4.md, « Tranche 2 après la revue sémantique » (B1, B4), § 2 (INC-4), § 5 (V6 : la raison est
%   `incompatibilites`), § 6 (distinction documentaire, exhaustivité des désignations), § 7 (qualification.postulats,
%   connaissances_non_attestees, connaissances_contestees). Les cas de la revue (q1, q1b, q7) sont des DONNÉES de départ : chaque attendu
%   est tiré du texte ci-dessus, aucun d'une sortie du code.
%   Groupes : t2_b1_postulats (JSON de sortie_noyau, cas ciblés), t2_b1_generes (propriétés générées, graine fixe et variable),
%             t2_b4_inc4_etendue (moteur, référence, vérificateur), t2_b4_generes, t2_q5_preuve_sure.
%   Les tests JSON passent par le vrai codage (codage:coder/5 sur un index de requêtes écrit ici, comme test_codage.pl) puis par
%   sortie_noyau:codes_vers_json/5 : on lit qualification.postulats, connaissances_non_attestees, connaissances_contestees, satisfaction.statut.
% =================================================================================================================

:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module(adaptation_04, [k04/2]).
:- use_module(connaissances_essai, []).
:- dynamic requetes_index:requete_compilee/8.

% ---- les K de la revue --------------------------------------------------------------------------------------------

% q1b : DAVID et GOLIATH clos par un postulat, distinction attestée (la clôture ne sert qu'à la contrainte documentaire)
k2(k_b1_clos_post, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
                    post(p_clos, designe(fr,'DAVID',i_d)), post(p_clos, exhaustif(designe(fr,'DAVID'))),
                    post(p_clos, designe(fr,'GOLIATH',i_g)), post(p_clos, exhaustif(designe(fr,'GOLIATH'))),
                    att(distincts(i_d,i_g,bible))]).
% q1b, E1 généralisé : la distinction est entre i_d2 et i_g, i_d est alias de i_d2 par un postulat
k2(k_b1_alias_post, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
                     att(designe(fr,'DAVID',i_d)), att(exhaustif(designe(fr,'DAVID'))),
                     att(designe(fr,'GOLIATH',i_g)), att(exhaustif(designe(fr,'GOLIATH'))),
                     post(p_alias, alias(i_d,i_d2)), att(distincts(i_d2,i_g,bible))]).
% témoin négatif : tout est attesté, aucun postulat nulle part
k2(k_b1_att, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
              att(designe(fr,'DAVID',i_d)), att(exhaustif(designe(fr,'DAVID'))),
              att(designe(fr,'GOLIATH',i_g)), att(exhaustif(designe(fr,'GOLIATH'))),
              att(distincts(i_d,i_g,bible))]).
% témoin négatif : un postulat existe dans K, sur une clé que la preuve n'emploie pas
k2(k_b1_hors, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
               att(designe(fr,'DAVID',i_d)), att(exhaustif(designe(fr,'DAVID'))),
               att(designe(fr,'GOLIATH',i_g)), att(exhaustif(designe(fr,'GOLIATH'))),
               att(distincts(i_d,i_g,bible)),
               post(p_hors, designe(fr,'ZZZ',i_z)), post(p_hors, exhaustif(designe(fr,'ZZZ')))]).
% limite : deux postulats distincts, l'un sur les clôtures (p_a), l'autre sur un designe (p_b), chacun nécessaire (une clôture attestée n'a que des membres
% attestés, INV-X1 des désignations : le designe postulé exige des clôtures postulées ; B1, 14/12 : ancienne version, post(p_a, designe) avec une clôture attestée)
k2(k_b1_deux, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
               att(designe(fr,'DAVID',i_d)), post(p_a, exhaustif(designe(fr,'DAVID'))),
               post(p_b, designe(fr,'GOLIATH',i_g)), post(p_a, exhaustif(designe(fr,'GOLIATH'))),
               att(distincts(i_d,i_g,bible))]).
% limite : le postulat porte sur le fait distincts cité (voir l'ambiguïté signalée au rapport)
k2(k_b1_dist_post, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
                    att(designe(fr,'DAVID',i_d)), att(exhaustif(designe(fr,'DAVID'))),
                    att(designe(fr,'GOLIATH',i_g)), att(exhaustif(designe(fr,'GOLIATH'))),
                    post(p_dist, distincts(i_d,i_g,bible))]).

% limite de B1 (revue, 14/12) : DAVID et ROI sur la même entité ; ROI est clos par un POSTULAT (sur i_b > i_a), DAVID par attestation (i_a) ; GOLIATH (i_c) ;
% distincts attestés de i_a et de i_b contre i_c, aucun lien entre i_a et i_b. La clôture postulée de ROI ne désigne pas le plus petit candidat de la classe.
k2(k_b1_roi, [att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))),
              att(designe(fr,'DAVID',i_a)), att(exhaustif(designe(fr,'DAVID'))),
              post(p_roi, designe(fr,'ROI',i_b)), post(p_roi, exhaustif(designe(fr,'ROI'))),
              att(designe(fr,'GOLIATH',i_c)), att(exhaustif(designe(fr,'GOLIATH'))),
              att(distincts(i_a,i_c,bible)), att(distincts(i_b,i_c,bible))]).
% témoin : ROI n'est pas clos (le postulat ne porte que le designe) : la classe n'a plus de désignations toutes closes
k2_var(k_b1_roi_ouvert, k_b1_roi, [post(p_roi, exhaustif(designe(fr,'ROI')))], []).
g_b1_roi([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n3, e1, roi, p_5), entite(e2, homme, p_4), nom(n2, e2, goliath, p_3)]).
g_b1([entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_4), nom(n2, e2, goliath, p_3)]).
t2r_req_types(et([type(v(x), homme), type(v(y), homme), distincts(v(x), v(y))])).
t2r_req_noms(et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])).

% q7 : Abel et Caïn
% S* : l'hypothèse (de connaissance) est réfutée par des faits certains de K (B4) ; G* : témoins qui restent certifiés sous hypothèse
k2(k_b4_abel_clos, [att(designe(en,'ABEL',i_abel)), att(exhaustif(designe(en,'ABEL'))),
                    att(designe(en,'CAIN',i_cain)), att(exhaustif(designe(en,'CAIN')))]).
k2_var(k_b4_alias_refute,   k_b4_abel_clos, [], [att(distincts(i_abel,i_cain,bible)), prop(alias(i_abel,i_cain))]).
k2_var(k_b4_alias_refute_inv, k_b4_abel_clos, [], [att(distincts(i_abel,i_cain,bible)), prop(alias(i_cain,i_abel))]).
k2_var(k_b4_alias_refute_cont, k_b4_abel_clos, [], [att(distincts(i_abel,i_cain,bible)), cont(alias(i_abel,i_cain))]).
k2_var(k_b4_alias_refute_post, k_b4_abel_clos, [], [post(p_dist, distincts(i_abel,i_cain,bible)), prop(alias(i_abel,i_cain))]).
% limite : chaîne de deux pas, le premier proposé, le second certain ; en prenant le premier pour certain, i_abel et i_cain sont reliés
k2_var(k_b4_alias_refute_chaine, k_b4_abel_clos, [],
       [att(distincts(i_abel,i_cain,bible)), prop(alias(i_abel,i_m)), att(alias(i_m,i_cain))]).
% témoins : sans distincts certain
k2_var(k_b4_alias_sans_dist, k_b4_abel_clos, [], [prop(alias(i_abel,i_cain))]).
k2_var(k_b4_alias_dist_propose, k_b4_abel_clos, [], [prop(distincts(i_abel,i_cain,bible)), prop(alias(i_abel,i_cain))]).
k2_var(k_b4_alias_dist_contestee, k_b4_abel_clos, [], [cont(distincts(i_abel,i_cain,bible)), prop(alias(i_abel,i_cain))]).
% témoin : une distinction certaine existe, mais entre i_abel et un autre individu : l'alias ne la contredit pas
k2_var(k_b4_alias_dist_ailleurs, k_b4_abel_clos, [],
       [att(designe(en,'ZED',i_zed)), att(distincts(i_abel,i_zed,bible)), prop(alias(i_abel,i_cain))]).
% désignation supposée contraire à une désignation close : CAIN est clos (attesté : tous ses membres le sont, INV-X1) sur i_cain ;
% la désignation designe(en, CAIN, i_abel) n'est que proposée
k2_var(k_b4_desig_refute, k_b4_abel_clos, [], [prop(designe(en,'CAIN',i_abel))]).
% même contradiction, côté clé du texte : ABEL est clos sur i_abel, designe(en, ABEL, i_cain) n'est que proposée (chemin R2)
k2_var(k_b4_desig_refute_texte, k_b4_abel_clos, [], [prop(designe(en,'ABEL',i_cain))]).
% témoin : CAIN n'est pas clos, la désignation proposée ne contredit aucune clôture
k2_var(k_b4_desig_ouverte, k_b4_abel_clos, [att(exhaustif(designe(en,'CAIN')))], [prop(designe(en,'CAIN',i_abel))]).

k2(k_b4_double_alias_base, [att(designe(en,'ABEL',i_b)), att(exhaustif(designe(en,'ABEL'))), att(designe(en,'CAIN',i_a)), att(exhaustif(designe(en,'CAIN'))),
                            prop(alias(i_a,i_b)), prop(alias(i_b,i_a))]).
k2_var(k_b4_double_alias_ab, k_b4_double_alias_base, [], [att(distincts(i_a,i_b,bible))]).
k2_var(k_b4_double_alias_ba, k_b4_double_alias_base, [], [att(distincts(i_b,i_a,bible))]).
k2_var(k_b4_double_alias_sans_dist, k_b4_double_alias_base, [], []).
g_b4([entite(e1, homme, p_1), nom(n1, e1, abel, p_2)]).
g_b4_deux([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), entite(e2, homme, p_3), nom(n2, e2, cain, p_4)]).
t2r_req_b4(requete(q, nom(v(x), ['CAIN']))).

% les preuves forgées à la main (liens et hypothèses écrits d'après les § 4 et § 6 : chaîne, hypothèse de connaissance de K:fondement)
t2r_hc(Nat, Fait, Prov, L, hyp(Nat, connaissance(Fait, Prov, conditions(L, essai)))).
t2r_forge_b4(k_b4_alias_refute, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_cain), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_refute_inv, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_cain,i_abel), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_refute_cont, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_contestee, alias(i_abel,i_cain), prov(essai, [j_essai_1, j_essai_2]), toutes, H).
t2r_forge_b4(k_b4_alias_refute_post, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_cain), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_refute_chaine, [[i_abel,i_m,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_m), prov(essai), toutes, H).
% D1 (revue finale) : alias(i_a,i_b) ET alias(i_b,i_a), tous deux proposés ; ABEL -> i_b, CAIN -> i_a ; la chaîne est [i_b, i_a] et son pas se nomme
% alias(i_b, i_a) (§ 6 : « alias(A, B) si certain, sinon alias(B, A) s'il est certain, sinon celui des deux qui existe, en commençant par alias(A, B) »)
t2r_forge_b4(k_b4_double_alias_ab, [[i_b,i_a]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_b,i_a), prov(essai), toutes, H).
t2r_forge_b4(k_b4_double_alias_ba, [[i_b,i_a]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_b,i_a), prov(essai), toutes, H).
t2r_forge_b4(k_b4_double_alias_sans_dist, [[i_b,i_a]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_b,i_a), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_sans_dist, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_cain), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_dist_propose, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_cain), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_dist_contestee, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_cain), prov(essai), toutes, H).
t2r_forge_b4(k_b4_alias_dist_ailleurs, [[i_abel,i_cain]], [H]) :- t2r_hc(connaissance_non_attestee, alias(i_abel,i_cain), prov(essai), toutes, H).
t2r_forge_b4(k_b4_desig_refute, [[i_abel]], [H]) :- t2r_hc(connaissance_non_attestee, designe(en,'CAIN',i_abel), prov(essai), en, H).
t2r_forge_b4(k_b4_desig_ouverte, [[i_abel]], [H]) :- t2r_hc(connaissance_non_attestee, designe(en,'CAIN',i_abel), prov(essai), en, H).
% k_b4_desig_refute_texte : preuve forgée à part (t2r_preuve_forgee_texte : designation_chaine, designation_supposee)

t2r_preuve_forgee(KNom, K, G, P) :-
    t2r_forge_b4(KNom, Chaines, Hs),
    Chaines = [Ch|_], Ch = [I0|_],
    Js = [j([], nom(v(x), ['CAIN']), appui(n1, e1, p_2, designation('ABEL', I0, Chaines)))],
    t2_forge(K, G, en, en, [v(x)-e1], Js, Hs, P).
t2r_preuve_forgee_texte(K, G, P) :-       % k_b4_desig_refute_texte : R2, chaîne [i_cain] (désignation supposée de ABEL)
    Js = [j([], nom(v(x), ['CAIN']), appui(n1, e1, p_2, designation_chaine('ABEL', [i_cain])))],
    t2r_hc(connaissance_non_attestee, designe(en,'ABEL',i_cain), prov(essai), en, H1),
    Hs = [H1, hyp(designation, designation_supposee(n1, 'ABEL', ['CAIN']))],
    t2_forge(K, G, en, en, [v(x)-e1], Js, Hs, P).

t2r_refute([k_b4_alias_refute, k_b4_alias_refute_inv, k_b4_alias_refute_cont, k_b4_alias_refute_post, k_b4_alias_refute_chaine,
            k_b4_double_alias_ab, k_b4_double_alias_ba]).
% (B4) les deux cas k_b4_desig_* : voir le groupe t2_b4_designation_supposee (requalifié le 14/12 : INV-X1 des désignations).
t2r_garde([k_b4_double_alias_sans_dist, k_b4_alias_sans_dist, k_b4_alias_dist_propose, k_b4_alias_dist_contestee, k_b4_alias_dist_ailleurs, k_b4_desig_ouverte]).
t2r_est_refute(Id) :- t2r_refute(L), member(Id, L).
t2r_est_garde(Id) :- t2r_garde(L), member(Id, L).

% ---- la sortie JSON de sortie_noyau (codage de l'index puis traduction) ---------------------------------------------

t2r_index_vide :- retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer.

% t2r_json(+K, +LQ, +G, +F, -Code, -J) : la requête F, comme index de requêtes compilées (suffisante seule), codée puis traduite en JSON
t2r_json(K, LQ, G, F, Code, J) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee('T2R', LQ, classe, requete('T2R', F), aucune, compilee, [], f)),
    codage:reindexer,
    codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)], R), R = [Code],
    sortie_noyau:kctx_de(K, "normal", KC),
    sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, []), R, KC, sortie([J], _, _, _)).

t2r_qual(J, Champ, Liste) :- get_dict(qualification, J, Q), get_dict(Champ, Q, Liste).
t2r_ids(Strs, Ids) :- maplist([S, I]>>atom_string(I, S), Strs, Ids0), sort(Ids0, Ids).
t2r_statut_json(J, S) :- get_dict(satisfaction, J, Sa), get_dict(statut, Sa, S).
% un fait écrit comme le fait la traduction (~q) ou en ~w : la forme textuelle n'est pas ce qu'on teste
t2r_fait_liste(F, Strs) :- ( format(string(S1), "~q", [F]) ; format(string(S2), "~w", [F]), S1 = S2 ), memberchk(S1, Strs), !.

% une contrainte documentaire, quelle que soit l'arité du terme (le § 6 écrit documentaire(I1, I2, Src))
t2r_a_documentaire(Js) :- member(j(_, _, contrainte(C)), Js), compound(C), functor(C, documentaire, _), !.
% la contrainte documentaire existe dans une preuve du code, le statut est celui du contrat, le JSON garde le statut
t2r_b1_prealable(K, LQ, G, F) :-
    t2_appel(K, G, requete(q, F), LQ, resultat(S, Els, _)), assertion(S == etablie),
    t2_preuves(Els, Ps),
    assertion(( member(preuve(_, _, _, _, Js, _), Ps), t2r_a_documentaire(Js) )).
t2r_b1_json(K, LQ, G, F, Ids) :-
    t2r_json(K, LQ, G, F, code(_, CS, _, _), J),
    assertion(memberchk(CS, [etabli, etablissable])),                % positif : la conclusion est inchangée
    t2r_statut_json(J, SJ), atom_string(CS, SJ),
    t2r_qual(J, postulats, Ps), t2r_ids(Ps, Ids).

:- begin_tests(t2_b1_postulats, [setup(t2r_index_vide), cleanup(t2r_index_vide)]).

% ---- B1, q1 : K de l'adaptateur sous individus(convention_cle) ; la clôture postulée ne sert qu'à la contrainte documentaire
test(b1_q1_convention_cle_types) :-
    k04(connaissances_essai, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F),
    t2r_b1_json(K, fr, G, F, Ids),
    assertion(memberchk('convention:cle_individu', Ids)),
    % les postulats des désignations et des clôtures des deux clés (§ 6 : noms admissibles de chaque classe) y sont tous
    forall(( member(C, ['DAVID', 'GOLIATH']),
             ( K:designe(fr, C, I), Fait = designe(fr, C, I) ; Fait = exhaustif(designe(fr, C)), call(K:exhaustif(designe(fr, C))) ),
             K:fondement(Fait, postulat(Id, _)) ),
           assertion(memberchk(Id, Ids))).
% contrôle positif : la même conclusion par appuis de nom (la qualification les lisait déjà)
test(b1_q1_convention_cle_noms) :-
    k04(connaissances_essai, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_noms(F),
    t2r_b1_prealable(K, fr, G, F),
    t2r_b1_json(K, fr, G, F, Ids), assertion(memberchk('convention:cle_individu', Ids)).

% ---- B1, q1b : K synthétiques, les deux modes
test(b1_q1b_post_clos_types, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_clos_post, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_clos]).
test(b1_q1b_post_clos_noms, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_clos_post, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_noms(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_clos]).
test(b1_q1b_post_alias_types, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_alias_post, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_alias]).
test(b1_q1b_post_alias_noms, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_alias_post, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_noms(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_alias]).
% limite : deux postulats, un designe et une exhaustivité : les deux sont listés
test(b1_deux_postulats_listes, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_deux, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_a, p_b]).
% négatif : rien n'est postulé, la qualification n'invente rien
test(b1_aucun_postulat_aucune_liste, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_att, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == []).
% négatif : un postulat de K que la preuve n'emploie pas n'est pas listé (§ 7 : « les postulats employés par ses preuves »)
test(b1_postulat_non_employe_non_liste, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_hors, Mode, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == []).
% limite, AMBIGUÏTÉ (voir le rapport) : le postulat porte sur le fait distincts cité ; B1 dit « tous les postulats dont dépend … chacune de ses
% contraintes », mais son énumération (désignations, exhaustivité, designe, alias certains) ne nomme pas le fait distincts lui-même
test(b1_postulat_du_fait_distincts_cite) :-
    t2_k(k_b1_dist_post, complet, K), g_b1(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F), t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_dist]).

% limite de B1 (revue) : le postulat de clôture d'un nom de la classe qui ne désigne pas le plus petit candidat : statut etablie, postulats == [p_roi] ;
% les clés de la contrainte (documentaire/5, § 6) sont celles des noms admissibles de chaque classe : ['DAVID','ROI'] et ['GOLIATH']
test(b1_limite_cloture_postulee_d_un_nom_non_minimal, [forall(member(Mode, [attestees_seules, complet]))]) :-
    t2_k(k_b1_roi, Mode, K), g_b1_roi(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2r_b1_prealable(K, fr, G, F),
    t2_appel(K, G, requete(q, F), fr, resultat(_, Els, _)), t2_preuves(Els, Ps),
    forall(( member(preuve(_, _, _, _, Js, _), Ps), member(j(_, _, contrainte(C)), Js), compound(C), functor(C, documentaire, _) ),
           ( C =.. [documentaire, _, _, _, C1, C2], msort([C1, C2], Cs), assertion(Cs == [['DAVID', 'ROI'], ['GOLIATH']]) )),
    t2r_b1_json(K, fr, G, F, Ids), assertion(Ids == [p_roi]).
% témoin : sans la clôture de ROI, pas de distinction documentaire : etablie_sous_hypotheses (distinction supposée), pas etablie
test(b1_limite_temoin_roi_non_clos) :-
    t2_k(k_b1_roi_ouvert, complet, K), g_b1_roi(Fs), t2_graphe(fr, Fs, G), t2r_req_types(F),
    t2_appel(K, G, requete(q, F), fr, resultat(S, Els, _)), assertion(S == etablie_sous_hypotheses),
    t2_preuves(Els, Ps),
    forall(member(preuve(_, _, _, _, Js, _), Ps), assertion(\+ t2r_a_documentaire(Js))).

:- end_tests(t2_b1_postulats).

% ---- B1, propriétés générées -------------------------------------------------------------------------------------------
% Le générateur (K de deux clés UN/DEUX, deux entités, fondements aléatoires att / post / prop / cont, alias de i1 vers i3 une fois sur deux,
% un candidat de plus une fois sur cinq) vise la distinction documentaire. L'ORACLE de dépendance ne lit pas le code : « une preuve dépend d'un
% fait de K » se mesure par la sensibilité de la conclusion à ce fait. Si K donne une conclusion positive (etablie ou etablie_sous_hypotheses)
% et que K privé de ce fait (retiré) en donne une plus faible, une preuve du code employait ce fait : B1 exige alors que son postulat
% (resp. son fait proposé, contesté) figure dans la qualification JSON.

t2r_pick(F, Ws, E) :- random(X), t2r_pick_(Ws, X, F, E).
t2r_pick_([_-C], _, F, E) :- !, t2r_con(C, F, E).
t2r_pick_([W-C|R], X, F, E) :- ( X < W -> t2r_con(C, F, E) ; X1 is X - W, t2r_pick_(R, X1, F, E) ).
t2r_con(att, F, att(F)). t2r_con(prop, F, prop(F)). t2r_con(cont, F, cont(F)). t2r_con(post(I), F, post(I, F)).

% t2r_gen_doc(-gd(Faits de K, Faits du graphe, Requête))
t2r_gen_doc(gd(KF, GF, Q)) :-
    ( t2_peut(0.5) -> Alias = oui, DA = i3 ; Alias = non, DA = i1 ),
    % la clôture d'abord : une clôture attestée n'a que des membres attestés (INV-X1)
    t2r_pick(exhaustif(designe(fr,'UN')), [0.45-att, 0.40-post(p_exh), 0.08-prop, 0.07-cont], E3),
    t2r_pick(exhaustif(designe(fr,'DEUX')), [0.45-att, 0.40-post(p_exh), 0.08-prop, 0.07-cont], E4),
    t2r_membres(E3, designe(fr,'UN',i1), E1),
    t2r_membres(E4, designe(fr,'DEUX',i2), E2),
    (   Alias == oui
    ->  ( t2_peut(0.5) -> AF = alias(i1,i3) ; AF = alias(i3,i1) ),
        t2r_pick(AF, [0.40-att, 0.40-post(p_alias), 0.10-prop, 0.10-cont], E5), Al = [E5]
    ;   Al = [] ),
    t2r_pick(distincts(DA,i2,bible), [0.45-att, 0.40-post(p_dist), 0.15-prop], E6),
    (   t2_peut(0.2)
    ->  t2r_membres(E3, designe(fr,'UN',i4), E7),
        t2r_pick(distincts(i4,i2,bible), [0.5-att, 0.4-post(p_dist), 0.1-prop], E8), Ex = [E7, E8]
    ;   Ex = [] ),
    append([[att(sens(fr,n,homme,c_homme)), att(exhaustif(sens(fr,n,homme))), E1, E2, E3, E4, E6], Al, Ex], KF),
    GF = [entite(e1, homme, p_1), nom(n1, e1, un, p_2), entite(e2, homme, p_3), nom(n2, e2, deux, p_4)],
    (   t2_peut(0.75) -> t2r_req_types_gen(Q) ; Q = requete(q, et([nom(v(x), ['UN']), nom(v(y), ['DEUX']), distincts(v(x), v(y))])) ).
t2r_req_types_gen(requete(q, et([type(v(x), homme), type(v(y), homme), distincts(v(x), v(y))]))).
% un membre : attesté si la clôture est attestée (INV-X1 des désignations, précondition de K) ; sinon n'importe quel fondement
t2r_membres(att(_), F, E) :- !, t2r_con(att, F, E).
t2r_membres(_, F, E) :- t2r_pick(F, [0.55-att, 0.35-post(p_des), 0.10-prop], E).

t2r_k_de(KF, K) :-
    gensym(t2r_k, M), t2_construire(M, M, complet, KF), K = M.

t2r_propriete(Nom, Seed, Gen, Prop) :-
    t2_nombre_cas(N), set_random(seed(Seed)),
    format(user_error, "~w : graine ~w (OEDIPAMAAS_GRAINE_TRANCHE2), ~w cas~n", [Nom, Seed, N]),
    findall(I-Cas-Pb,
            ( between(1, N, I), call(Gen, Cas),
              catch(( call(Prop, Cas, Pbs0) -> Pbs = Pbs0 ; Pbs = [echec_inattendu] ), E, Pbs = [exception(E)]),
              member(Pb, Pbs) ),
            Tous),
    (   Tous == [] -> true
    ;   format(user_error, "~w : ECHEC, graine ~w~n", [Nom, Seed]),
        forall(( nth1(J, Tous, T), J =< 3 ), format(user_error, "  ~q~n", [T]))
    ),
    Tous == [].

t2r_force(inconnue, 0). t2r_force(non_certifiee, 1). t2r_force(etablie_sous_hypotheses, 2). t2r_force(etablie, 3).
t2r_force(ecartee, 0). t2r_force(contradictoire, 0).
t2r_positif(S) :- memberchk(S, [etablie, etablie_sous_hypotheses]).
t2r_statut(KF, GF, Q, S) :- t2r_k_de(KF, K), t2_graphe(fr, GF, G), t2_appel(K, G, Q, fr, resultat(S, _, _)).

% P-B1a : tout postulat dont dépend la conclusion est listé. Ids : les postulats sur lesquels porte la propriété
t2r_p_postulats(Ids, gd(KF, GF, Q), Pbs) :-
    t2r_k_de(KF, K), t2_graphe(fr, GF, G), Q = requete(_, F),
    t2_appel(K, G, Q, fr, resultat(S0, _, _)),
    (   t2r_positif(S0)
    ->  t2r_json(K, fr, G, F, _, J), t2r_qual(J, postulats, Strs), t2r_ids(Strs, Listes),
        findall(manque(Id, S0, S1),
                ( member(Id, Ids), memberchk(post(Id, _), KF),
                  findall(E, ( member(E, KF), \+ E = post(Id, _) ), KF1),
                  t2r_statut(KF1, GF, Q, S1), t2r_force(S0, F0), t2r_force(S1, F1), F0 > F1,
                  \+ memberchk(Id, Listes) ),
                Pbs)
    ;   Pbs = [] ).
% P-B1b : tout fait proposé (resp. contesté) dont dépend la conclusion est dans connaissances_non_attestees (resp. contestees)
t2r_p_faits(Nature, gd(KF, GF, Q), Pbs) :-
    t2r_k_de(KF, K), t2_graphe(fr, GF, G), Q = requete(_, F),
    t2_appel(K, G, Q, fr, resultat(S0, _, _)),
    (   t2r_positif(S0)
    ->  t2r_json(K, fr, G, F, _, J),
        ( Nature == prop -> Champ = connaissances_non_attestees ; Champ = connaissances_contestees ), t2r_qual(J, Champ, Strs),
        findall(manque(Fait, S0, S1),
                ( member(E, KF), E =.. [Nature, Fait],
                  findall(E2, ( member(E2, KF), E2 \== E ), KF1),
                  t2r_statut(KF1, GF, Q, S1), t2r_force(S0, F0), t2r_force(S1, F1), F0 > F1,
                  \+ t2r_fait_liste(Fait, Strs) ),
                Pbs)
    ;   Pbs = [] ).
% la sensibilité est mesurée sur des cas où la documentaire est effective : on le garantit (garde de la propriété, pas du code testé)
t2r_p_couverture(gd(KF, GF, Q), Pbs) :-
    t2r_k_de(KF, K), t2_graphe(fr, GF, G),
    t2_appel(K, G, Q, fr, resultat(_, Els, _)), t2_preuves(Els, Ps),
    (   member(preuve(_, _, _, _, Js, _), Ps), t2r_a_documentaire(Js) -> Pbs = [documentaire]
    ;   Pbs = [] ).

:- begin_tests(t2_b1_generes, [setup(t2r_index_vide), cleanup(t2r_index_vide)]).

test(b1_postulats_listes_graine_fixe) :-
    t2_graine_fixe(S), t2r_propriete(b1_postulats, S, t2r_gen_doc, t2r_p_postulats([p_des, p_exh, p_alias])).
test(b1_postulats_listes_graine_variable) :-
    t2_graine_variable(S), t2r_propriete(b1_postulats, S, t2r_gen_doc, t2r_p_postulats([p_des, p_exh, p_alias])).
% AMBIGUÏTÉ (voir le rapport) : le postulat sur le fait distincts lui-même (B1 « tous les postulats dont dépend … ») est mesuré à part
test(b1_postulat_distincts_graine_fixe) :-
    t2_graine_fixe(S), t2r_propriete(b1_postulat_distincts, S, t2r_gen_doc, t2r_p_postulats([p_dist])).
test(b1_postulat_distincts_graine_variable) :-
    t2_graine_variable(S), t2r_propriete(b1_postulat_distincts, S, t2r_gen_doc, t2r_p_postulats([p_dist])).
test(b1_faits_proposes_listes_graine_fixe) :-
    t2_graine_fixe(S), t2r_propriete(b1_faits_proposes, S, t2r_gen_doc, t2r_p_faits(prop)).
test(b1_faits_proposes_listes_graine_variable) :-
    t2_graine_variable(S), t2r_propriete(b1_faits_proposes, S, t2r_gen_doc, t2r_p_faits(prop)).
test(b1_faits_contestes_listes_graine_fixe) :-
    t2_graine_fixe(S), t2r_propriete(b1_faits_contestes, S, t2r_gen_doc, t2r_p_faits(cont)).
test(b1_faits_contestes_listes_graine_variable) :-
    t2_graine_variable(S), t2r_propriete(b1_faits_contestes, S, t2r_gen_doc, t2r_p_faits(cont)).
% garde : le générateur produit bien des contraintes documentaires, sinon les propriétés ci-dessus seraient vides
test(b1_le_generateur_atteint_la_documentaire) :-
    t2_graine_fixe(S), set_random(seed(S)), t2_nombre_cas(N),
    findall(x, ( between(1, N, _), t2r_gen_doc(C), t2r_p_couverture(C, [documentaire]) ), Xs),
    length(Xs, Nb), Seuil is max(1, N // 10), assertion(Nb >= Seuil).

:- end_tests(t2_b1_generes).

% ---- B4 : INC-4 étendue, les trois composants -------------------------------------------------------------------

t2r_b4_prep(KNom, K, G, Q) :- t2_k(KNom, complet, K), g_b4(Fs), t2_graphe(en, Fs, G), t2r_req_b4(Q).

:- begin_tests(t2_b4_inc4_etendue).

% moteur : l'hypothèse est réfutée par des faits certains de K : la preuve est incompatible, et seule : non_certifiee
test(b4_moteur_non_certifiee, [forall(t2r_est_refute(Id))]) :-
    t2r_b4_prep(Id, K, G, Q),
    t2_appel(K, G, Q, en, resultat(S, Els, Complet)),
    assertion(S == non_certifiee), assertion(Complet == complet), assertion(t2_preuves(Els, [])),
    t2_vue(K, G, Q, en, V), assertion(V == vue([], [], [[v(x)-e1]], [])).
% référence : même statut, même vue
test(b4_reference_non_certifiee, [forall(t2r_est_refute(Id))]) :-
    t2r_b4_prep(Id, K, G, Q),
    t2_statut_ref(K, G, Q, en, SR), assertion(SR == non_certifiee),
    t2_vue_ref(K, G, Q, en, VR), assertion(VR == vue([], [], [[v(x)-e1]], [])),
    t2_vue(K, G, Q, en, V), assertion(V == VR).
% vérificateur : une preuve forgée qui porte l'hypothèse est rejetée par V6 (raison `incompatibilites`)
test(b4_verificateur_rejette_la_preuve_forgee, [forall(t2r_est_refute(Id))]) :-
    t2r_b4_prep(Id, K, G, Q), t2r_preuve_forgee(Id, K, G, P),
    t2_verif(K, G, Q, en, P, V), assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)).

% témoins négatifs : sans faits certains qui la réfutent, la preuve reste certifiée sous hypothèse, par les trois composants
test(b4_temoin_moteur_etablie_sous_hypotheses, [forall(t2r_est_garde(Id))]) :-
    t2r_b4_prep(Id, K, G, Q),
    t2_appel(K, G, Q, en, resultat(S, Els, _)), assertion(S == etablie_sous_hypotheses),
    t2_preuves(Els, Ps), assertion(Ps = [_|_]),
    t2r_forge_b4(Id, _, [hyp(Nat, Contenu)]),
    assertion(( member(preuve(_, _, _, _, _, Hs), Ps), memberchk(hyp(Nat, Contenu), Hs) )).
test(b4_temoin_reference_etablie_sous_hypotheses, [forall(t2r_est_garde(Id))]) :-
    t2r_b4_prep(Id, K, G, Q),
    t2_statut_ref(K, G, Q, en, SR), assertion(SR == etablie_sous_hypotheses),
    t2_vue_ref(K, G, Q, en, VR), t2_vue(K, G, Q, en, V), assertion(V == VR).
test(b4_temoin_verificateur_accepte_la_preuve_forgee, [forall(t2r_est_garde(Id))]) :-
    t2r_b4_prep(Id, K, G, Q),
    t2r_preuve_forgee(Id, K, G, P),
    t2_verif(K, G, Q, en, P, V), assertion(V == accepte).

% limite : l'hypothèse incompatible n'est qu'une solution parmi d'autres : la solution par le nom de Caïn (e2) reste certaine, celle par Abel
% (e1, via l'alias supposé) est non certifiable ; la vue les classe séparément, et la conclusion est `etablie`
test(b4_une_preuve_incompatible_ne_gene_pas_la_solution_certaine) :-
    t2_k(k_b4_alias_refute, complet, K), g_b4_deux(Fs), t2_graphe(en, Fs, G), t2r_req_b4(Q),
    t2_appel(K, G, Q, en, resultat(S, Els, _)), assertion(S == etablie),
    t2_preuves(Els, Ps),
    forall(member(preuve(_, _, _, _, _, Hs), Ps),
           assertion(\+ memberchk(hyp(_, connaissance(alias(_, _), _, _)), Hs))),
    t2_vue(K, G, Q, en, V), V = vue(Cert, _, NonCert, _),
    findall(E, member(cert(_, [v(x)-E], _), Cert), Es), assertion(Es == [e2]),
    assertion(memberchk([v(x)-e1], NonCert)),
    t2_vue_ref(K, G, Q, en, VR), assertion(VR == V).

:- end_tests(t2_b4_inc4_etendue).

% désignation supposée contraire à une désignation close.
% REQUALIFIÉ (14/12, docs/NOYAU_0_4.md § 6, « INV-X1 des désignations est aussi une précondition de K », commit 398d4ee). La clause « aucune désignation
% supposée ne contredit une désignation close » est retirée de B4. ANCIEN ATTENDU (écrit pour cette clause) : statut non_certifiee pour le moteur et la
% référence, rejet `incompatibilites` du vérificateur. NOUVEL ATTENDU : un exhaustif(designe(L, Cle)) attesté dont un designe(L, Cle, I) n'est pas attesté rend
% K invalide : satisfaire/5 et le moteur de référence lèvent error(k_invalide(inv_x1(L, Cle, I)), _) ; le vérificateur rejette avec la raison `fondements`.
% Témoin : la même clôture POSTULÉE (ou proposée) peut avoir des membres non attestés : aucune erreur.
t2r_x1([k_b4_desig_refute-inv_x1(en, 'CAIN', i_abel), k_b4_desig_refute_texte-inv_x1(en, 'ABEL', i_cain)]).
k2_var(k_b4_desig_post, k_b4_abel_clos, [att(exhaustif(designe(en,'CAIN')))], [post(p_cl, exhaustif(designe(en,'CAIN'))), prop(designe(en,'CAIN',i_abel))]).
:- begin_tests(t2_b4_designation_supposee).
test(inv_x1_le_moteur_leve_k_invalide, [forall(( t2r_x1(L), member(Id-E, L) ))]) :-
    t2r_b4_prep(Id, K, G, Q),
    catch(( t2_appel(K, G, Q, en, _), Err = aucune ), error(k_invalide(Inv), _), Err = Inv),
    assertion(Err == E).
test(inv_x1_la_reference_leve_k_invalide, [forall(( t2r_x1(L), member(Id-E, L) ))]) :-
    t2r_b4_prep(Id, K, G, Q),
    catch(( t2_statut_ref(K, G, Q, en, _), Err = aucune ), error(k_invalide(Inv), _), Err = Inv),
    assertion(Err == E).
test(inv_x1_le_verificateur_rejette_par_fondements, [forall(member(Id, [k_b4_desig_refute, k_b4_desig_refute_texte]))]) :-
    t2r_b4_prep(Id, K, G, Q),
    (   Id == k_b4_desig_refute -> t2r_preuve_forgee(Id, K, G, P) ; t2r_preuve_forgee_texte(K, G, P) ),
    t2_verif(K, G, Q, en, P, V), assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(fondements, Rs)).
% témoin : clôture postulée de CAIN, designe(en, CAIN, i_abel) proposé : aucune erreur, preuve sous hypothèse de connaissance, vérificateur la juge conforme
test(inv_x1_cloture_postulee_aucune_erreur) :-
    t2r_b4_prep(k_b4_desig_post, K, G, Q),
    t2_appel(K, G, Q, en, resultat(S, Els, _)), assertion(S == etablie_sous_hypotheses),
    t2_preuves(Els, Ps), assertion(Ps = [_|_]),
    assertion(( member(preuve(_, _, _, _, _, Hs), Ps), memberchk(hyp(connaissance_non_attestee, connaissance(designe(en, 'CAIN', i_abel), _, _)), Hs) )),
    t2_statut_ref(K, G, Q, en, SR), assertion(SR == etablie_sous_hypotheses),
    t2r_forge_b4(k_b4_desig_ouverte, Chaines, Hs0), Chaines = [[I0]],
    Js = [j([], nom(v(x), ['CAIN']), appui(n1, e1, p_2, designation('ABEL', I0, Chaines)))],
    t2_forge(K, G, en, en, [v(x)-e1], Js, Hs0, P), t2_verif(K, G, Q, en, P, V), assertion(V == accepte).
:- end_tests(t2_b4_designation_supposee).

% ---- B4, propriété générée : aucune conclusion ne porte un alias supposé qui relie deux individus certainement distincts ----
% L'oracle est écrit d'après le texte de B4 : on tient pour certains les faits des hypothèses connaissance(alias(…)) ; la fermeture des alias
% certains et de ces hypothèses ne relie aucun couple de distincts certain. Il ne lit que K (K:alias, K:distincts, K:fondement).

t2r_certain(K, F) :- K:fondement(F, Fo), t2_certain_fo(Fo).
t2r_alias_clos(Pas, A, B) :- t2r_ac_(Pas, [A], [A], B).
t2r_ac_(_, _, Vus, B) :- memberchk(B, Vus), !.
t2r_ac_(Pas, Front, Vus, B) :-
    findall(Y, ( member(X, Front), ( member(X-Y, Pas) ; member(Y-X, Pas) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys), Ys \== [],
    append(Vus, Ys, Vus1), t2r_ac_(Pas, Ys, Vus1, B).
t2r_hyps_incompatibles(K, Hs, Pb) :-
    findall(X-Y, ( K:alias(X, Y), t2r_certain(K, alias(X, Y)) ), Cert),
    findall(X-Y, member(hyp(_, connaissance(alias(X, Y), _, _)), Hs), Sup),
    Sup \== [],
    append(Cert, Sup, Pas),
    K:distincts(I, J, Src), t2r_certain(K, distincts(I, J, Src)), t2r_alias_clos(Pas, I, J),
    Pb = alias_suppose_entre_distincts_certains(I, J, Hs).
t2r_p_b4(Cas, Pbs) :-
    Cas = gc(_, _, LQ, _, Q), t2_prep_gen(Cas, K, G),
    t2_vue(K, G, Q, LQ, vue(C1, _, _, _)), t2_vue_ref(K, G, Q, LQ, vue(C2, _, _, _)),
    findall(P, ( ( member(cert(sous_hypotheses(Hs), _, _), C1), V = moteur ; member(cert(sous_hypotheses(Hs), _, _), C2), V = reference ),
                 t2r_hyps_incompatibles(K, Hs, P0), P = V-P0 ), Pbs).

:- begin_tests(t2_b4_generes).
test(b4_aucun_alias_suppose_entre_distincts_certains_graine_fixe) :-
    t2_graine_fixe(S), t2r_propriete(b4_alias, S, t2_gen, t2r_p_b4).
test(b4_aucun_alias_suppose_entre_distincts_certains_graine_variable) :-
    t2_graine_variable(S), t2r_propriete(b4_alias, S, t2_gen, t2r_p_b4).
:- end_tests(t2_b4_generes).

% ---- Q5 : inclusion:preuve_sure/4 (une preuve sûre : aucune distinction documentaire) ----------------------------------
% preuve_sure(K, L, G, Preuve). La revue (Q5) : le mutant de la garde est équivalent tant que K⁺ n'a pas de distinctions ; le test unitaire
% sur une preuve forgée le rend détectable. Spécification : « une preuve sûre : aucune distinction documentaire, chaque lien transmet la
% négation, et chaque meme de Q2 tombe sur une classe que Q1 dit une… » (inclusion.pl, commentaire de preuve_sure ; NOYAU_0_4.md § 8 : K⁺).

t2r_preuve_nue(Js, preuve(q, [], figuration, [v(x)-e1, v(y)-e2], Js, [])).

:- begin_tests(t2_q5_preuve_sure).

% négatif : une preuve forgée qui porte une contrainte documentaire n'est pas sûre
test(q5_preuve_avec_distinction_documentaire_non_sure) :-   % la contrainte du § 6 : documentaire(I1, I2, Src)
    t2_k(k_vide, complet, K), t2_graphe(en, [entite(e1, homme, p_1), entite(e2, homme, p_2)], G),
    t2r_preuve_nue([j([3], distincts(v(x), v(y)), contrainte(documentaire(a, b, s)))], P),
    assertion(\+ inclusion:preuve_sure(K, en, G, P)).
% la même, avec une contrainte documentaire à cinq arguments (documentaire(I1, I2, Src, Noms1, Noms2) : forme émise par le code après B1) : la garde
% doit reconnaître la contrainte documentaire quelle que soit la forme du terme
test(q5_preuve_avec_distinction_documentaire_a_cinq_arguments_non_sure) :-
    t2_k(k_vide, complet, K), t2_graphe(en, [entite(e1, homme, p_1), entite(e2, homme, p_2)], G),
    t2r_preuve_nue([j([3], distincts(v(x), v(y)), contrainte(documentaire(a, b, s, ['A'], ['B'])))], P),
    assertion(\+ inclusion:preuve_sure(K, en, G, P)).
% limite : la contrainte documentaire parmi d'autres liens sûrs : l'exclusion ne dépend pas de la place
test(q5_distinction_documentaire_parmi_d_autres_liens_non_sure) :-
    t2_k(k_vide, complet, K), t2_graphe(en, [entite(e1, homme, p_1), entite(e2, homme, p_2)], G),
    t2r_preuve_nue([j([1], distincts(v(x), v(y)), contrainte(etablie(distinct(e1, e2)))),
                    j([2], distincts(v(x), v(y)), contrainte(documentaire(a, b, s)))], P),
    assertion(\+ inclusion:preuve_sure(K, en, G, P)).
% positif : sans contrainte documentaire (ici, aucun lien), la preuve est sûre
test(q5_preuve_sans_contrainte_documentaire_sure) :-
    t2_k(k_vide, complet, K), t2_graphe(en, [entite(e1, homme, p_1), entite(e2, homme, p_2)], G),
    t2r_preuve_nue([], P),
    assertion(inclusion:preuve_sure(K, en, G, P)).
% positif : une contrainte qui n'est pas documentaire (distinction établie par le texte) ne rend pas la preuve non sûre
test(q5_distinction_etablie_par_le_texte_sure) :-
    t2_k(k_vide, complet, K), t2_graphe(en, [entite(e1, homme, p_1), entite(e2, homme, p_2), distinct(e1, e2)], G),
    t2r_preuve_nue([j([1], distincts(v(x), v(y)), contrainte(etablie(distinct(e1, e2))))], P),
    assertion(inclusion:preuve_sure(K, en, G, P)).

:- end_tests(t2_q5_preuve_sure).

% =================================================================================================================
% REVUE FINALE DE LA TRANCHE 2 (orchestrateur, 14/12) : B5 (INC-5 ne relie pas deux candidats certainement distincts), D1 (alias dans les deux
% orientations), D3 (témoin d'INV-K5 : premier dans l'ordre standard), et la couverture des refus (K invalides tirés).
%   Source : docs/NOYAU_0_4.md, « B5, INC-5 et un alias que K réfute » (commit ac48dc9), § 6 (INC-5, INC-6, nom des pas d'alias, INV-K5, INV-X1), et la
%   revue finale (cas q4_non_monotonie, q4_inc6, b4_double_alias, k5_temoin), prise comme DONNÉES.
% =================================================================================================================

% ---- B5 : cas -----------------------------------------------------------------------------------------------------------
% limite déclarée : un conflit sur un nœud INTERMÉDIAIRE du chemin d'alias n'est pas regardé. i_david et i_goliath sont reliés par le chemin proposé
% i_david - i_m - i_goliath ; les classes d'alias certains de i_david et i_goliath ne sont reliées par aucun distincts certain (seul i_david et i_m le sont) :
% le couple est « relié » (B5), la preuve de repli est compatible, bien que la lecture exacte (« un chemin dont la promotion laisse K conforme à INV-K5 »)
% la refuserait. Ce cas DOCUMENTE la limite, il ne la défend pas.
k2(k_b5_intermediaire, [att(designe(en,'DAVID',i_david)), att(exhaustif(designe(en,'DAVID'))), att(designe(en,'GOLIATH',i_goliath)),
                        prop(alias(i_david,i_m)), prop(alias(i_m,i_goliath)), att(distincts(i_david,i_m,bible))]).
c2(b5_noeud_intermediaire_limite, k_b5_intermediaire, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])), a(etablie_sous_hypotheses, nat_dans([designation])), []) :- g_dg_meme_classe(F).
% INC-6 inchangée (« alias quelconques », revue finale q4_inc6) : deux entités que le texte distingue, « David » et « Goliath » ; K1 sans alias, K2 avec l'alias
% proposé que distincts attesté réfute. K2 reste non_certifiee (INC-6 voit une seule composante) ; K1 est certifiable sous la désignation supposée de Goliath.
g_q4_inc6([entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4), distinct(e1, e2)]).
c2(b5_inc6_inchangee_k1_sans_alias, k_dg_david_clos, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), a(etablie_sous_hypotheses, nat_dans([designation])), []) :- g_q4_inc6(F).
c2(b5_inc6_inchangee_k2_alias_refute, k_dg_david_clos_alias_prop, complet, en, en, F,
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), a(non_certifiee, rien), []) :- g_q4_inc6(F).

% les preuves de repli (« par la clé »), forgées d'après le § 6 (R1 sur le nom clos, « par la clé » sur l'autre, hypothèse de désignation supposée)
t2r_repli_david(K, G, P) :-
    Js = [j([1], nom(v(x), ['DAVID']), appui(n1, e1, p_2, designation('DAVID', i_david, [[i_david]]))),
          j([2], nom(v(x), ['GOLIATH']), appui(n2, e1, p_3, designation_par_cle('GOLIATH')))],
    Hs = [hyp(designation, designation_supposee(n2, 'GOLIATH', ['GOLIATH']))],
    t2_forge(K, G, en, en, [v(x)-e1], Js, Hs, P).
t2r_repli_abel_cain_sans_neg(K, G, P) :-
    Js = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation('ABEL', i_abel, [[i_abel]]))),
          j([2], nom(v(y), ['CAIN']), appui(n2, e1, p_3, designation_par_cle('CAIN'))),
          j([3], meme(v(x), v(y)), contrainte(egalite))],
    Hs = [hyp(designation, designation_supposee(n2, 'CAIN', ['CAIN']))],
    t2_forge(K, G, en, en, [v(x)-e1, v(y)-e1], Js, Hs, P).
t2r_repli_abel_cain(K, G, P) :-
    Js = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation('ABEL', i_abel, [[i_abel]]))),
          j([2], nom(v(y), ['CAIN']), appui(n2, e1, p_3, designation_par_cle('CAIN'))),
          j([3], meme(v(x), v(y)), contrainte(egalite))],
    Hs = [hyp(designation, negation_autre_designation(meme(v(x), v(y)))), hyp(designation, designation_supposee(n2, 'CAIN', ['CAIN']))],
    t2_forge(K, G, en, en, [v(x)-e1, v(y)-e1], Js, Hs, P).

:- begin_tests(t2_b5).

% le contrat : la preuve de repli est incompatible (INC-5) quand un distincts certain relie les classes des candidats : K1 (sans alias), K2 (alias proposé)
test(b5_k1_k2_non_certifiee_moteur_et_reference, [forall(member(Id, [inc5_une_seule_supposee, inc5_une_seule_supposee_reliee_distincts_b4, dist_possible_dans_la_classe_meme_vrai]))]) :-
    t2_ok([Id]).
test(b5_verificateur_rejette_la_preuve_de_repli, [forall(member(KNom, [k_dg_david_clos, k_dg_david_clos_alias_prop]))]) :-
    t2_k(KNom, complet, K), g_dg_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
    t2r_repli_david(K, G, P), t2_verif(K, G, Q, en, P, V), assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)).
test(b5_verificateur_rejette_la_preuve_de_repli_meme) :-
    t2_k(k_ac_abel_clos_alias_prop, complet, K), g_ac_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
    t2r_repli_abel_cain(K, G, P), t2_verif(K, G, Q, en, P, V), assertion(V = rejete(_)), V = rejete(Rs), assertion(memberchk(incompatibilites, Rs)).
% témoin négatif : l'alias proposé sans distincts certain : la preuve de repli reste compatible (acceptée), et le statut reste etablie_sous_hypotheses
test(b5_temoin_sans_distincts_la_preuve_de_repli_reste) :-
    t2_ok([inc5_une_seule_supposee_reliee]),
    t2_k(k_dg_david_clos_alias_prop_sans_dist, complet, K), g_dg_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
    t2r_repli_david(K, G, P), t2_verif(K, G, Q, en, P, V), assertion(V == accepte).
% témoin négatif : un distincts seulement PROPOSÉ ne compte pas (B5 : « distincts certain »)
test(b5_temoin_distincts_propose_la_preuve_de_repli_reste) :-
    t2_faits_de(k_dg_david_clos_alias_prop, F0), subtract(F0, [att(distincts(i_david,i_goliath,bible))], F1),
    append(F1, [prop(distincts(i_david,i_goliath,bible))], F2), t2_construire(t2k_b5_dist_prop, b5_dist_prop, complet, F2),
    K = t2k_b5_dist_prop, g_dg_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])),
    t2_appel(K, G, Q, en, resultat(S, _, _)), assertion(S == etablie_sous_hypotheses),
    t2_statut_ref(K, G, Q, en, SR), assertion(SR == etablie_sous_hypotheses),
    t2r_repli_david(K, G, P), t2_verif(K, G, Q, en, P, V), assertion(V == accepte).
% témoin négatif, forme « meme » : sans distincts certain, aucune distinction ne touche le meme : la preuve de repli (par la clé) est acceptée SANS
% negation_autre_designation(meme) ; avec cette hypothèse en trop (rien ne la fonde), elle est rejetée (hypotheses). Avec le distincts certain, c'est INC-5
% (test b5_verificateur_rejette_la_preuve_de_repli_meme).
test(b5_temoin_meme_repli_accepte) :-
    t2_ok([b5_meme_alias_sans_distincts_repli_reste]),
    t2_k(k_ac_abel_clos_alias_prop_sans_dist, complet, K), g_ac_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
    t2r_repli_abel_cain_sans_neg(K, G, P), t2_verif(K, G, Q, en, P, V), assertion(V == accepte).
test(b5_temoin_meme_repli_hypothese_en_trop_rejetee) :-
    t2_k(k_ac_abel_clos_alias_prop_sans_dist, complet, K), g_ac_meme_classe(Fs), t2_graphe(en, Fs, G),
    Q = requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
    t2r_repli_abel_cain(K, G, P), t2_verif(K, G, Q, en, P, V), assertion(V = rejete(_)).
% limite déclarée : le nœud intermédiaire n'est pas regardé (documente, ne défend pas)
test(b5_limite_noeud_intermediaire_non_regarde) :- t2_ok([b5_noeud_intermediaire_limite]).
% INC-6 inchangée
test(b5_inc6_inchangee) :- t2_ok([b5_inc6_inchangee_k1_sans_alias, b5_inc6_inchangee_k2_alias_refute]).

:- end_tests(t2_b5).

% ---- D3 : le témoin d'INV-K5 est le premier dans l'ordre standard des termes (§ 6, 14/12) -------------------------------
% deux violations ; la plus grande dans l'ordre standard est écrite d'abord dans K (et l'ordre des clauses est aussi essayé à l'envers)
t2r_k5_deux([att(designe(fr,'ABEL',i_a)), att(alias(i_z,i_y)), att(distincts(i_z,i_y,s)), att(alias(i_a,i_b)), att(distincts(i_a,i_b,s))]).

:- begin_tests(t2_d3_temoin_k5).
test(temoin_inv_k5_premier_dans_l_ordre_standard, [forall(member(Sens, [direct, inverse]))]) :-
    t2r_k5_deux(F0), ( Sens == direct -> KF = F0 ; reverse(F0, KF) ),
    gensym(t2r_d3_, M), t2_construire(M, M, complet, KF),
    t2_graphe(fr, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2)], G), Q = requete(q, nom(v(x), ['ABEL'])),
    catch(( t2_appel(M, G, Q, fr, _), E1 = aucune ), error(k_invalide(W1), _), E1 = W1),
    catch(( t2_statut_ref(M, G, Q, fr, _), E2 = aucune ), error(k_invalide(W2), _), E2 = W2),
    assertion(E1 == inv_k5(i_a, i_b)), assertion(E2 == inv_k5(i_a, i_b)).
% limite : un seul témoin
test(temoin_inv_k5_unique) :-
    KF = [att(designe(fr,'ABEL',i_a)), att(alias(i_z,i_y)), att(distincts(i_z,i_y,s))],
    gensym(t2r_d3_, M), t2_construire(M, M, complet, KF),
    t2_graphe(fr, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2)], G), Q = requete(q, nom(v(x), ['ABEL'])),
    catch(( t2_appel(M, G, Q, fr, _), E1 = aucune ), error(k_invalide(W1), _), E1 = W1),
    catch(( t2_statut_ref(M, G, Q, fr, _), E2 = aucune ), error(k_invalide(W2), _), E2 = W2),
    assertion(E1 == inv_k5(i_z, i_y)), assertion(E2 == inv_k5(i_z, i_y)).
% négatif : un K sans violation ne lève rien
test(k_valide_ne_leve_rien) :-
    KF = [att(designe(fr,'ABEL',i_a)), att(alias(i_z,i_y)), att(distincts(i_a,i_y,s))],
    gensym(t2r_d3_, M), t2_construire(M, M, complet, KF),
    t2_graphe(fr, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2)], G), Q = requete(q, nom(v(x), ['ABEL'])),
    t2_appel(M, G, Q, fr, _), t2_statut_ref(M, G, Q, fr, _).
:- end_tests(t2_d3_temoin_k5).

% ---- les refus : K invalides tirés (INV-K5, INV-X1, les deux) ---------------------------------------------------------
% Le générateur part d'un K valide de t2_gen_k, y injecte une violation, puis le TEST calcule le témoin attendu d'après le contrat : INV-K5 d'abord, puis INV-X1 ;
% dans chacune le premier dans l'ordre standard des termes (k_invalide(inv_k5(I1, I2)) ; k_invalide(inv_x1(L, Cle, I))). Les deux moteurs doivent lever
% la même erreur, à chaque appel (la signature d'un K invalide n'est pas retenue).
t2r_gen_invalide(gi(Genre, Mode, KF, LT)) :-
    t2_gen_k(Base), t2_un([k5, x1, les_deux], Genre),
    (   Genre == k5 -> t2_un([complet, attestees_seules], Mode) ; Mode = complet ),
    ( memberchk(Genre, [k5, les_deux]) -> t2r_inj_k5(Base, B1) ; B1 = Base ),
    ( memberchk(Genre, [x1, les_deux]) -> t2r_inj_x1(B1, KF) ; KF = B1 ),
    t2_un([fr, en], LT).
t2r_sans_paire(KF, A, B, KF1) :-
    findall(E, ( member(E, KF), \+ ( t2_fait(E, F), ( F = alias(X, Y) ; F = distincts(X, Y, _) ), ( X-Y == A-B ; X-Y == B-A ) ) ), KF1).
t2r_inj_k5(Base, KF) :-
    t2_inds(Is), random_permutation(Is, [A0, B0, C|_]), ( A0 @< B0 -> A = A0, B = B0 ; A = B0, B = A0 ),
    t2_un([att, post], FD), ( FD == att -> D = att(distincts(A, B, viol)) ; D = post(p_dist, distincts(A, B, viol)) ),
    (   t2_peut(0.5)
    ->  t2r_sans_paire(Base, A, B, B1), t2r_alias_cert(A, B, E), Nv = [E]
    ;   t2r_sans_paire(Base, A, B, B0a), t2r_sans_paire(B0a, A, C, B0b), t2r_sans_paire(B0b, C, B, B1),
        t2r_alias_cert(A, C, E1), t2r_alias_cert(C, B, E2), Nv = [E1, E2] ),
    append([B1, Nv, [D]], KF).
t2r_alias_cert(X, Y, E) :-
    ( t2_peut(0.5) -> F = alias(X, Y) ; F = alias(Y, X) ), ( t2_peut(0.5) -> E = att(F) ; E = post(p_alias, F) ).
t2r_inj_x1(Base, KF) :-
    t2_un([fr, en], L), t2_cles(Cs), t2_un(Cs, C), t2_inds(Is), random_permutation(Is, P),
    random_between(0, 2, Na), random_between(1, 2, Nn), length(Att, Na), length(Non, Nn), append(Att, R, P), append(Non, _, R),
    findall(E, ( member(E, Base), \+ ( t2_fait(E, F), ( F = designe(L, C, _) ; F = exhaustif(designe(L, C)) ) ) ), B1),
    findall(att(designe(L, C, I)), member(I, Att), Ea),
    findall(E, ( member(I, Non), t2_un([prop, post, cont], Fd), ( Fd == post -> E = post(p_alea, designe(L, C, I)) ; Fd == prop -> E = prop(designe(L, C, I)) ; E = cont(designe(L, C, I)) ) ), En),
    append([B1, Ea, En, [att(exhaustif(designe(L, C)))]], KF).
% le témoin attendu : calculé d'après le contrat, sur les faits tirés (jamais lu dans un moteur)
t2r_attendu(KF, Mode, M, W) :-
    t2_construire(M, M, Mode, KF),
    t2_inv_k5(M, L5), L5 \== [], !,
    msort(L5, [inv_k5(I1, I2)|_]), W = inv_k5(I1, I2).
t2r_attendu(KF, _, _, W) :-
    findall(inv_x1(L, C, I), ( member(att(exhaustif(designe(L, C))), KF), member(E, KF), t2_fait(E, designe(L, C, I)), E \= att(_) ), Ws),
    Ws \== [], msort(Ws, [W|_]).
t2r_p_refus(gi(_, Mode, KF, LT), Pbs) :-
    gensym(t2r_ref_, M), t2r_attendu(KF, Mode, M, W),
    t2_graphe(LT, [entite(e1, homme, p_1), nom(n1, e1, un, p_2)], G), Q = requete(q, nom(v(x), ['UN'])),
    findall(P, ( member(Moteur-Appel, [moteur-t2r_appel_moteur, reference-t2r_appel_reference]), member(Tour, [1, 2]),
                 catch(( call(Appel, M, G, Q, LT), Err = aucune ), error(k_invalide(W1), _), Err = W1),
                 Err \== W, P = refus(Moteur, Tour, attendu(W), obtenu(Err)) ), Pbs).
t2r_appel_moteur(M, G, Q, LT) :- t2_appel(M, G, Q, LT, _).
t2r_appel_reference(M, G, Q, LT) :- t2_statut_ref(M, G, Q, LT, _).
:- begin_tests(t2_refus_generes).
test(refus_des_k_invalides_graine_fixe) :- t2_graine_fixe(S), t2r_propriete(refus, S, t2r_gen_invalide, t2r_p_refus).
test(refus_des_k_invalides_graine_variable) :- t2_graine_variable(S), t2r_propriete(refus, S, t2r_gen_invalide, t2r_p_refus).
:- end_tests(t2_refus_generes).
