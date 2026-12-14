:- encoding(utf8).
/*  Les cas de la NÉGATION NUE de NOYAU 0.4 (tranche 1), au format de cas_0_4.pl (cas04/11, k04/2, k04_variante/4,
    mutation04/4). Joués par tests/plunit/test_negation_nue_04.pl (les deux moteurs, le vérificateur, l'oracle par
    tests/test_oracle_negation_nue_04.py : aucun module du noyau n'est chargé par ce fichier).

    Une NÉGATION NUE est une entité niée dont rien d'autre n'est dit (ni nom, ni propriété, ni relation, ni rôle, ni
    nombre, ni distinction) et qui n'est coréférente à aucune autre entité du texte : « pas de lionne ». Chaque attendu
    est tiré d'un texte du contrat, cité dans le champ « Pourquoi » ; AUCUN ne vient d'une sortie du code. Sigles :
      N   = docs/NOYAU.md (version 0.3, en vigueur pour ce que 0.4 ne modifie pas)
      N04 = docs/NOYAU_0_4.md
    Les textes cités :
      N § 1, état neg(Q)            : « polarité négative, modalité affirmé, portée C, hors de toute alternative » ; « aucun état
                                       sinon (une hypothèse, un titre, une alternative, un autre contexte) »
      N § 1.1, ligne « entite nue »  : « `entite(E, W)` nue, seule dans sa classe : `type(X, T)` pour tout référent σ(X), T inclus
                                       dans W (« pas de lion » : aucun lion n'est figuré) »
      N § 1.1, ligne « genre »       : « `entite(E, W)` nue de portée `oeuvre` : `genre(T)`, T inclus dans W »
      N § 2, 3e alinéa de lien       : « nier un type plus général nie les plus spécifiques : « pas de félin » nie « lion » ;
                                       « pas de lion » ne nie pas « félin » »
      N § 4.3                        : « une lionne ne certifie pas un lion quand le texte dit aussi pas de lionne »
      N § 4.4, tableau des statuts   : etablie, contradictoire, non_certifiee, ecartee, inconnue
      N04 § 3.3                      : les trois classes de la négation (certaine, possible par lecture, possible par connaissance)
      N04 § 2, INC-1 à INC-4         : les incompatibilités
      N04 corr. 9, 10, 13            : mot retenu, lexique_partiel
    Les K sont petits et propres à ce fichier (préfixe kn_).  */
:- multifile k04/2, k04_variante/4, cas04/11, mutation04/4.
:- discontiguous k04/2, k04_variante/4, cas04/11, mutation04/4.

% =================================================================================================================
% Les K
% =================================================================================================================

% Félins : un seul sens par mot, attesté, inventaire attesté exhaustif (la négation y est certaine, N04 § 3.3, 1re classe), sauf
% puma (inventaire non déclaré) et lynx (exhaustivité seulement proposée) ; des genres (portrait < tableau, paysage < tableau).
k04(kn_felins, [
    att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))),
    att(sens(en,n,lion,c_lion)),      att(exhaustif(sens(en,n,lion))),
    att(sens(en,n,tiger,c_tigre)),    att(exhaustif(sens(en,n,tiger))),
    att(sens(en,n,feline,c_felin)),   att(exhaustif(sens(en,n,feline))),
    att(sens(en,n,animal,c_animal)),  att(exhaustif(sens(en,n,animal))),
    att(inclus(c_lionne,c_lion)), att(inclus(c_lion,c_felin)), att(inclus(c_tigre,c_felin)), att(inclus(c_felin,c_animal)),
    att(sens(en,n,puma,c_puma)), att(inclus(c_puma,c_felin)),
    att(sens(en,n,lynx,c_lynx)), prop(exhaustif(sens(en,n,lynx))), att(inclus(c_lynx,c_felin)),
    att(sens(en,n,portrait,c_portrait)),   att(exhaustif(sens(en,n,portrait))),
    att(sens(en,n,painting,c_tableau)),    att(exhaustif(sens(en,n,painting))),
    att(sens(en,n,landscape,c_paysage)),   att(exhaustif(sens(en,n,landscape))),
    att(inclus(c_portrait,c_tableau)), att(inclus(c_paysage,c_tableau))
]).

% Une connaissance incertaine entre un type et un autre : un pas proposé (lion < félin), un pas contesté (tigre < fauve).
k04(kn_conn, [
    att(sens(en,n,lion,c_lion)),    att(exhaustif(sens(en,n,lion))),
    att(sens(en,n,feline,c_felin)), att(exhaustif(sens(en,n,feline))),   prop(inclus(c_lion,c_felin)),
    att(sens(en,n,tiger,c_tigre)),  att(exhaustif(sens(en,n,tiger))),
    att(sens(en,n,beast,c_fauve)),  att(exhaustif(sens(en,n,beast))),    cont(inclus(c_tigre,c_fauve))
]).

% lion polysémique (l'animal, le signe), inventaire attesté exhaustif ; lionne < lion.
k04(kn_poly, [
    att(sens(en,n,lion,c_lion)), att(sens(en,n,lion,c_leo)), att(exhaustif(sens(en,n,lion))),
    att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))),
    att(inclus(c_lionne,c_lion)), att(inclus(c_leo,c_signe))
]).

% français : « lion » n'a qu'un sens PROPOSÉ (retenu en attestees_seules, aucun sens visible) ; « zebre » est absent de K (D20).
k04(kn_retenu, [
    prop(sens(fr,n,lion,c_lion)),
    att(sens(fr,n,felin,c_felin)), att(exhaustif(sens(fr,n,felin)))
]).

% périmètre restreint : « lion » n'a aucun sens/4 ; variantes qui déclarent lexique_partiel/1.
k04(kn_lp, [
    att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))),
    att(sens(en,n,feline,c_felin)),   att(exhaustif(sens(en,n,feline))), att(inclus(c_lionne,c_felin))
]).
k04_variante(kn_lp_en, kn_lp, [], [lexique_partiel(en)]).
k04_variante(kn_lp_fr, kn_lp, [], [lexique_partiel(fr)]).

% =================================================================================================================
% A. Un type nié nu, la requête exige ce type (cas 1)
% =================================================================================================================

cas04(nn_a1_pas_de_lionne_requete_lionne, 1, [negation_nue, a], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N 1.1 « entite nue, seule dans sa classe : type(X, T) pour tout referent » + N04 3.3 1re classe (T et W exhaustifs attestes, n = s) : appui negatif certain ; N 4.4 : aucune solution, une substitution fausse : ecartee').
cas04(nn_a2_pas_de_lionne_requete_noeud, 1, [negation_nue, a], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), c_lionne)),
      attendu(ecartee, sans_objet),
      'N04 3.3 : T est un noeud (K:concept), W exhaustif attesté, n = s : certaine ; N 4.4 : ecartee').
cas04(nn_a3_pas_de_lionne_attestees_seules, 1, [negation_nue, a], kn_felins, attestees_seules, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N04 1.4 : attestees_seules ne garde que le certain ; ici tout est attesté et aucun mot n est retenu : la négation reste certaine, ecartee').
cas04(nn_a4_pas_de_lionne_selon_une_etude, 1, [negation_nue, a], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1), enon(e1, cite(etude))], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N 1 « Positifs et negatifs portent leur enonciateur » ; N 4.4 « fondements : l enonciateur de chaque appui negatif (auteur, cite(Source)) » : la négation citée est un appui négatif, ecartee, fondement cite(etude)').
cas04(nn_a5_pas_de_lionne_titre, 1, [negation_nue, a, sans_etat], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1), mod(e1, titre)], requete(q, type(v(x), lioness)),
      attendu(inconnue, sans_objet),
      'N 1 etat neg(Q) : « modalite affirme » ; « aucun etat sinon (une hypothese, un titre, ...) : l assertion n appuie rien, dans un sens ni dans l autre » : inconnue').
cas04(nn_a6_pas_de_lionne_possible, 1, [negation_nue, a, sans_etat], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1), mod(e1, possible)], requete(q, type(v(x), lioness)),
      attendu(inconnue, sans_objet),
      'N 1 : une negation de modalite possible (« une hypothese ») n a aucun etat : inconnue').
cas04(nn_a7_pas_de_lionne_portee_histoire, 1, [negation_nue, a, sans_etat], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1), por(e1, histoire)], requete(q, type(v(x), lioness)),
      attendu(inconnue, sans_objet),
      'N 1 : etat neg(Q) demande la portee C de la condition (represente pour la figuration) ; « un autre contexte » : aucun etat, inconnue').
cas04(nn_a8_pas_de_lionne_portee_oeuvre_requete_figuration, 1, [negation_nue, a, sans_etat], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1), por(e1, oeuvre)], requete(q, type(v(x), lioness)),
      attendu(inconnue, sans_objet),
      'N 1 : la portee oeuvre est le contexte du classement, pas de la figuration (type/2) : aucun etat, inconnue').

% =================================================================================================================
% B. Un type nié nu, la requête exige un type plus général ou plus spécifique (cas 2)
% =================================================================================================================

cas04(nn_b1_pas_de_lionne_requete_lion_general, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N 2 : « pas de lion ne nie pas felin » (nier un type plus specifique ne nie pas le plus general) ; N04 3.3 : le couple (c_lion, c_lionne) n est pas relié (c_lion n est pas inclus dans c_lionne) : aucun appui, inconnue').
cas04(nn_b2_pas_de_lionne_requete_felin_general, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), feline)),
      attendu(inconnue, sans_objet),
      'idem à deux niveaux au-dessus : inconnue').
cas04(nn_b3_pas_de_lion_requete_lionne_specifique, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N 2 : « nier un type plus general nie les plus specifiques » ; c_lionne inclus dans c_lion par un pas atteste, T et W exhaustifs attestes : certaine, ecartee').
cas04(nn_b4_pas_de_felin_requete_lionne_deux_niveaux, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, feline, p_1), neg(e1)], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N 2 : « pas de felin » nie « lion » (et, par transitivite des chemins d inclusion, lionne) : ecartee').
cas04(nn_b5_pas_d_animal_requete_lion, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, animal, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(ecartee, sans_objet),
      'N 2 : nier un type plus general nie les plus specifiques : ecartee').
cas04(nn_b6_pas_de_lion_requete_felin, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), feline)),
      attendu(inconnue, sans_objet),
      'N 2 (texte verbatim) : « pas de lion » ne nie pas « felin » : inconnue').
cas04(nn_b7_pas_de_lion_requete_tigre_non_inclus, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), tiger)),
      attendu(inconnue, sans_objet),
      'N 2 : la negation descend la hierarchie par la seule inclusion ; c_tigre n est pas inclus dans c_lion : aucun appui, inconnue').
cas04(nn_b8_un_lion_pas_de_lionne, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie, []),
      'N 2 : « pas de lionne » ne nie pas « lion » (plus general) ; la premisse de l appui (type(e1, lion), mot de l appui) n est pas niee (N 4.3) ; tout est atteste : etablie sans hypothese').
cas04(nn_b9_un_felin_pas_de_lion, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, feline, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), feline)),
      attendu(etablie, []),
      'N 2 : « pas de lion » ne nie pas « felin » : etablie sans hypothese').
cas04(nn_b10_une_lionne_pas_de_felin, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, feline, p_2), neg(e2)], requete(q, type(v(x), feline)),
      attendu(contradictoire, sans_objet),
      'N 1.1 : e2 nue, seule dans sa classe, nie type(X, felin) pour tout referent, e1 compris ; l appui positif de e1 (lionne < lion < felin) donne (1,1) ; N 4.4 : aucune solution certifiable, une substitution contradictoire').
cas04(nn_b11_un_lion_pas_de_felin, 1, [negation_nue, b], kn_felins, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, feline, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(contradictoire, sans_objet),
      'N 2 : « pas de felin » nie « lion » ; e1 est un lion par appui positif : (1,1), contradictoire').

% =================================================================================================================
% C. Une négation nue en présence d'une entité positive du même type (cas 3) : aucune coréférence n'est établie
% =================================================================================================================

cas04(nn_c1_une_lionne_pas_de_lionne, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(contradictoire, sans_objet),
      'N 1.1 : e2 nue seule dans sa classe nie le type pour tout referent, dont celui de e1 (la coreference possible n est pas dans le graphe, N 1) : e1 est (1,1) : contradictoire (interne : meme enonciateur)').
cas04(nn_c2_une_lionne_pas_de_lionne_requete_lion, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(non_certifiee, sans_objet),
      'N 4.3 verbatim : « une lionne ne certifie pas un lion quand le texte dit aussi pas de lionne » ; type(e1, lion) est vrai (1,0) mais sa premisse est niee : non_certifiee').
cas04(nn_c3_une_lionne_pas_de_lionne_requete_felin, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), feline)),
      attendu(non_certifiee, sans_objet),
      'idem N 4.3, deux niveaux plus haut : la premisse type(e1, lionne) est niee, « pas de lionne » ne nie pas felin : non_certifiee').
cas04(nn_c4_un_tigre_pas_de_lionne_requete_felin, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, tiger, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), feline)),
      attendu(etablie, []),
      'N 2 : « pas de lionne » ne nie pas « felin » ; la premisse type(e1, tigre) n est pas niee : etablie').
cas04(nn_c5_un_tigre_pas_de_lionne_requete_lionne, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, tiger, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N 1.1 : la négation nue nie le type pour tout referent : x = e1 (le tigre) et x = e2 sont fausses (aucun appui positif de lionne) : ecartee').
cas04(nn_c6_une_lionne_pas_de_lionne_selon_une_etude, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lioness, p_2), neg(e2), enon(e2, cite(etude))], requete(q, type(v(x), lioness)),
      attendu(contradictoire, sans_objet),
      'N 1 : « un desaccord entre sources est garde » ; N 4.3 : un contradictoire est documentaire quand deux enonciateurs different ; aucune solution certifiable (N 6, controle 8 : aucun appui negatif d aucun enonciateur) : contradictoire').
cas04(nn_c7_pas_de_lionne_puis_une_lionne, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1), entite(e2, lioness, p_2)], requete(q, type(v(x), lioness)),
      attendu(contradictoire, sans_objet),
      'meme texte que nn_c1 dans l ordre inverse : le contrat ne donne aucun role a l ordre des assertions : contradictoire').
cas04(nn_c8_une_lionne_pas_de_lionne_requete_y, 1, [negation_nue, c], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(y), lioness)),
      attendu(contradictoire, sans_objet),
      'nn_c1 avec la variable y (sert aux mutations qui lient la variable a e2) : contradictoire').

% =================================================================================================================
% D. Les trois classes de la négation (N04 § 3.3), nue
% =================================================================================================================

% --- 2e classe, par lecture : inventaire non déclaré exhaustif (puma) ---
cas04(nn_d0_un_puma_seul, 1, [negation_nue, d, base], kn_felins, complet, en, en,
      [entite(e1, puma, p_1)], requete(q, type(v(x), puma)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, puma))]),
      'N04 3.2 R1 : inventaire de puma sans exhaustif : sens_inventorie ; texte de base (sans negation) des graphes alteres').
cas04(nn_d1_pas_de_puma_inventaire_ouvert, 1, [negation_nue, d, lecture], kn_felins, complet, en, en,
      [entite(e1, puma, p_1), neg(e1)], requete(q, type(v(x), puma)),
      attendu(inconnue, sans_objet),
      'N04 3.3 : T = puma n a pas d exhaustif certain : la negation n est pas certaine ; « une negation possible ne refute rien, ne contredit rien » (G3) : inconnue (cf. c30)').
cas04(nn_d2_un_puma_pas_de_puma, 1, [negation_nue, d, lecture], kn_felins, complet, en, en,
      [entite(e1, puma, p_1), entite(e2, puma, p_2), neg(e2)], requete(q, type(v(x), puma)),
      attendu(etablie_sous_hypotheses,
              [hyp(inventaire_non_exhaustif, sens_inventorie(e1, puma)),
               hyp(lecture_sens, negation_autre_sens(en, type(e1, puma)))]),
      'N04 3.2 R1 sans exhaustif : sens_inventorie(e1, puma) ; N04 3.3 : un couple (n = s) est relie par un pas certain, la negation n est pas certaine : possible par lecture, negation_autre_sens(en, type(e1, puma)) sur la conclusion positive qu elle touche ; N04 2 : natures inventaire_non_exhaustif et lecture_sens').
cas04(nn_d3_un_felin_pas_de_puma, 1, [negation_nue, d, lecture], kn_felins, complet, en, en,
      [entite(e1, feline, p_1), entite(e2, puma, p_2), neg(e2)], requete(q, type(v(x), feline)),
      attendu(etablie, []),
      'N04 3.3 : aucun couple (c_felin, c_puma) relie (pas de puma ne nie pas felin, N 2) : la negation ne touche rien, aucune hypothese ; felin a un inventaire exhaustif atteste').
cas04(nn_d4_un_puma_pas_de_felin, 1, [negation_nue, d, lecture], kn_felins, complet, en, en,
      [entite(e1, puma, p_1), entite(e2, feline, p_2), neg(e2)], requete(q, type(v(x), puma)),
      attendu(non_certifiee, sans_objet),
      'N04 2, INC-2 : l assertion de e1 prise au sens c_puma (un noeud : T est un noeud, W = felin exhaustif atteste, c_puma inclus dans c_felin par un pas atteste) est niee de facon certaine (N04 3.3) : aucune lecture, aucune solution certifiable ; l atome type(e1, puma) (mot, inventaire ouvert) n est que « possible par lecture » : valeur (1,0) : vraie non certifiable, non_certifiee (cf. N 2, « une pomme ; pas de fruit »)').
% --- exhaustivité seulement proposée (lynx) ---
cas04(nn_d5_pas_de_lynx_exhaustivite_proposee, 1, [negation_nue, d, lecture], kn_felins, complet, en, en,
      [entite(e1, lynx, p_1), neg(e1)], requete(q, type(v(x), lynx)),
      attendu(inconnue, sans_objet),
      'N04 3.3 : « exhaustif(sens(...)) est certain » est exige ; un exhaustif propose ne suffit pas : la negation est possible, ne refute rien : inconnue').
cas04(nn_d6_un_lynx_pas_de_lynx_exhaustivite_proposee, 1, [negation_nue, d, lecture, inc4], kn_felins, complet, en, en,
      [entite(e1, lynx, p_1), entite(e2, lynx, p_2), neg(e2)], requete(q, type(v(x), lynx)),
      attendu(non_certifiee, sans_objet),
      'N04 3.2 R1 : l exhaustivite proposee devient connaissance(exhaustif(lynx)) ; N04 3.3 : la negation est possible par lecture ; N04 2, INC-4 : tenu pour certain exhaustif(lynx), « pas de lynx » nie de facon certaine l assertion citee de e1 : hypotheses incompatibles, non_certifiee (forme de aud7_a8)').
% --- 2e classe, mot retenu (point 9, 10) ---
cas04(nn_d7_pas_de_lion_retenu_attestees_seules, 1, [negation_nue, d, lecture, retenu], kn_retenu, attestees_seules, fr, fr,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N04 corr. 9 : « le repli mot(L, W) d un mot retenu n est pas exhaustif ; une negation qui le touche n est pas certaine » : elle ne refute rien (N04 3.3, G3) : inconnue').
cas04(nn_d8_pas_de_lion_sens_propose_complet, 1, [negation_nue, d, connaissance], kn_retenu, complet, fr, fr,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N04 3.3 : le seul sens de lion est un fait propose : la negation est possible par connaissance (3e classe) : ne refute rien, inconnue').
cas04(nn_d9_pas_de_zebre_mot_absent_attestees_seules, 1, [negation_nue, d, d20], kn_retenu, attestees_seules, fr, fr,
      [entite(e1, zebre, p_1), neg(e1)], requete(q, type(v(x), zebre)),
      attendu(ecartee, sans_objet),
      'N04 corr. 9 : « le repli d un mot absent de toute ressource garde la regle D20 inchangee » ; N04 3.3 : T repli mot/2 et W repli mot/2, n = s : certaine : ecartee').
cas04(nn_d10_pas_de_zebre_mot_absent_complet, 1, [negation_nue, d, d20], kn_retenu, complet, fr, fr,
      [entite(e1, zebre, p_1), neg(e1)], requete(q, type(v(x), zebre)),
      attendu(ecartee, sans_objet),
      'idem en mode complet : D20 (N04 3.1, Sens = {mot(L, W)}) : certaine, ecartee').
cas04(nn_d11_un_lion_pas_de_lion_retenu, 1, [negation_nue, d, lecture, retenu], kn_retenu, attestees_seules, fr, fr,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses,
              [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion)),
               hyp(lecture_sens, negation_autre_sens(fr, type(e1, lion)))]),
      'N04 corr. 9 : sens_inventorie (3.2) et negation « possible par lecture » (negation_autre_sens) ; « aucune hypothese de connaissance n apparait » (mode conservateur)').
cas04(nn_d12_un_lion_pas_de_lion_sens_propose_complet, 1, [negation_nue, d, connaissance, inc4], kn_retenu, complet, fr, fr,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(non_certifiee, sans_objet),
      'N04 3.2 : le lien cite le fait propose sens(fr,n,lion,c_lion) (connaissance) ; N04 3.3 : la negation est possible par connaissance (negation_non_etablie) ; N04 corr. 7, INC-4 : tenu pour certain ce fait, la negation devient « possible par lecture » : hypotheses incompatibles, non_certifiee (forme de aud7_a7)').
% --- lexique_partiel (point 13) ---
cas04(nn_d13_pas_de_lion_lexique_partiel_en, 1, [negation_nue, d, lecture, lexique_partiel], kn_lp_en, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N04 corr. 13 : sous lexique_partiel(en), le repli mot(en, lion) n est pas exhaustif : « une negation qui le touche est au plus possible par lecture » : ne refute rien, inconnue').
cas04(nn_d14_pas_de_lion_k_integral, 1, [negation_nue, d, d20], kn_lp, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(ecartee, sans_objet),
      'N04 corr. 13 : « il ne change pas D20 pour un K integral » : repli exhaustif, negation certaine, ecartee').
cas04(nn_d15_pas_de_lion_lexique_partiel_fr_texte_anglais, 1, [negation_nue, d, d20, lexique_partiel], kn_lp_fr, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(ecartee, sans_objet),
      'N04 corr. 13 : K:lexique_partiel(L) vaut « dans la langue L » : le texte est anglais, D20 reste celui de l anglais : ecartee').
cas04(nn_d16_pas_de_lionne_lexique_partiel_en, 1, [negation_nue, d, lexique_partiel], kn_lp_en, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), lioness)),
      attendu(ecartee, sans_objet),
      'N04 corr. 13 : le repli concerne « un mot sans sens/4 » ; lioness a des sens/4 et un exhaustif atteste : negation certaine, ecartee').
cas04(nn_d17_pas_de_lion_lexique_partiel_en_attestees_seules, 1, [negation_nue, d, lecture, lexique_partiel], kn_lp_en, attestees_seules, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N04 corr. 13 : le traitement ne depend pas du mode (le repli est traite comme celui d un mot retenu sans sens visible) : inconnue').

% =================================================================================================================
% E. 3e classe : une connaissance proposée ou contestée relie le couple (négation possible par connaissance)
% =================================================================================================================

cas04(nn_e0_un_lion_seul_k_conn, 1, [negation_nue, e, base], kn_conn, complet, en, en,
      [entite(e1, lion, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie, []),
      'N04 3.2 R1 : un seul sens atteste, inventaire atteste exhaustif, n = s : aucune hypothese ; texte de base (sans negation) des graphes alteres').
cas04(nn_e1_pas_de_felin_pas_propose_requete_lion, 1, [negation_nue, e, connaissance], kn_conn, complet, en, en,
      [entite(e1, feline, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N04 3.3 : le couple (c_lion, c_felin) n est relie que par un pas propose : « possible par connaissance seulement » ; « une negation possible ne refute rien » (G3) : inconnue (0.3, tout visible certain : ecartee)').
cas04(nn_e2_un_lion_pas_de_felin_pas_propose, 1, [negation_nue, e, connaissance], kn_conn, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, feline, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, lion), [inclus(c_lion, c_felin)]))]),
      'N04 3.3 : « hypothese negation_non_etablie(L_A, A, Faits), Faits = les faits non certains par lesquels un couple est relie » ; N04 2 : nature connaissance_non_attestee (aucun fait conteste) ; aucune hypothese de connaissance dans la preuve : INC-4 ne joue pas (corr. 7, Consequence)').
cas04(nn_e3_un_tigre_pas_de_fauve_pas_conteste, 1, [negation_nue, e, connaissance], kn_conn, complet, en, en,
      [entite(e1, tiger, p_1), entite(e2, beast, p_2), neg(e2)], requete(q, type(v(x), tiger)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_contestee, negation_non_etablie(en, type(e1, tiger), [inclus(c_tigre, c_fauve)]))]),
      'N04 2 : negation_non_etablie est de nature connaissance_contestee « si l un des Faits l est » : le pas c_tigre < c_fauve est conteste').
cas04(nn_e4_un_lion_pas_de_felin_attestees_seules, 1, [negation_nue, e, connaissance], kn_conn, attestees_seules, en, en,
      [entite(e1, lion, p_1), entite(e2, feline, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie, []),
      'N04 1.4 : attestees_seules ne voit pas le pas propose ; corr. 10 : « une negation ne touche que les atomes qu un sens connu relie ; une connaissance incertaine absente ne peut pas affaiblir » : etablie, aucune hypothese').
cas04(nn_e5_pas_de_felin_pas_propose_attestees_seules, 1, [negation_nue, e, connaissance], kn_conn, attestees_seules, en, en,
      [entite(e1, feline, p_1), neg(e1)], requete(q, type(v(x), lion)),
      attendu(inconnue, sans_objet),
      'N04 1.4 : le pas propose est invisible : aucun couple relie, aucun appui, inconnue').
cas04(nn_e6_un_lion_pas_de_felin_requete_felin, 1, [negation_nue, e, connaissance], kn_conn, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, feline, p_2), neg(e2)], requete(q, type(v(x), feline)),
      attendu(contradictoire, sans_objet),
      'N04 3.4 : « la valeur de Belnap compte tout lien positif (quels que soient ses fondements) et les seules negations certaines » : le lien positif lion < felin (propose) donne (1,*) ; « pas de felin » (T = W, n = s, exhaustifs attestes) est certaine : (1,1), contradictoire').

% =================================================================================================================
% P. Polysémie du mot nié (N § 2, D30 ; N04 § 3.3 « pour chaque couple (n, s) »)
% =================================================================================================================

cas04(nn_p1_pas_de_lion_polyseme_requete_noeud, 1, [negation_nue, p, lecture], kn_poly, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), c_lion)),
      attendu(inconnue, sans_objet),
      'N 2 : « une negation est certaine si chaque noeud du type demande est inclus dans chaque sens conceptuel du mot nie » : c_lion n est pas inclus dans c_leo : seulement possible, « ne refute rien » : inconnue').
cas04(nn_p2_pas_de_lion_polyseme_requete_lionne, 1, [negation_nue, p, lecture], kn_poly, complet, en, en,
      [entite(e1, lion, p_1), neg(e1)], requete(q, type(v(x), lioness)),
      attendu(inconnue, sans_objet),
      'idem : c_lionne est inclus dans c_lion mais pas dans c_leo : possible, inconnue').
cas04(nn_p3_une_lionne_pas_de_lion_polyseme, 1, [negation_nue, p, lecture], kn_poly, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, negation_autre_sens(en, type(e1, lioness)))]),
      'N 2 : « sinon, si un couple l est, elle n est que possible : une conclusion positive qu elle touche n est plus etablie que sous l hypothese qu elle vise un autre sens (negation_autre_sens) » ; N04 3.3 : le couple (c_lionne, c_lion) est relie ; aucune autre hypothese (lioness : un sens, exhaustif atteste)').
cas04(nn_p4_un_lion_pas_de_lion_polyseme, 1, [negation_nue, p, lecture], kn_poly, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, negation_autre_sens(en, type(e1, lion)))]),
      'N04 3.3 : pour chaque couple de Noeuds(lion) x Sens(lion) = {c_lion, c_leo}^2 : (c_lion, c_leo) n est pas relie, la negation n est pas certaine ; elle est possible par lecture (le couple (c_lion, c_lion) l est) ; le lien positif est une couverture sans hypothese (chaque sens atteint un noeud du type, inventaire exhaustif atteste)').

% =================================================================================================================
% F. Négation nue de genre (N § 1.1, ligne « entite nue de portée oeuvre »)
% =================================================================================================================

cas04(nn_f1_pas_un_portrait_requete_genre, 1, [negation_nue, f], kn_felins, complet, en, en,
      [entite(e1, portrait, p_1), por(e1, oeuvre), neg(e1)], requete(q, genre(portrait)),
      attendu(ecartee, sans_objet),
      'N 1.1 ligne genre : entite nue de portee oeuvre : genre(T), T inclus dans W ; certaine (exhaustifs attestes, n = s) ; N 4.4 : ecartee').
cas04(nn_f2_un_portrait_pas_un_portrait, 1, [negation_nue, f], kn_felins, complet, en, en,
      [entite(e1, portrait, p_1), por(e1, oeuvre), entite(e2, portrait, p_2), por(e2, oeuvre), neg(e2)], requete(q, genre(portrait)),
      attendu(contradictoire, sans_objet),
      'genre(portrait) a un appui positif (e1, portee oeuvre) et un appui negatif certain (e2, nue) : (1,1), contradictoire').
cas04(nn_f3_pas_un_portrait_portee_represente, 1, [negation_nue, f, sans_etat], kn_felins, complet, en, en,
      [entite(e1, portrait, p_1), neg(e1)], requete(q, genre(portrait)),
      attendu(inconnue, sans_objet),
      'N 1 : l etat demande la portee C = oeuvre pour le classement ; une negation de portee represente est « un autre contexte » : aucun etat, inconnue').
cas04(nn_f4_pas_un_tableau_requete_portrait, 1, [negation_nue, f], kn_felins, complet, en, en,
      [entite(e1, painting, p_1), por(e1, oeuvre), neg(e1)], requete(q, genre(portrait)),
      attendu(ecartee, sans_objet),
      'N 1.1 ligne genre + N 2 : nier un type plus general nie les plus specifiques (portrait < tableau) : ecartee').
cas04(nn_f5_pas_un_portrait_requete_tableau, 1, [negation_nue, f], kn_felins, complet, en, en,
      [entite(e1, portrait, p_1), por(e1, oeuvre), neg(e1)], requete(q, genre(painting)),
      attendu(inconnue, sans_objet),
      'N 2 : « pas de lion » ne nie pas « felin » : un genre plus general n est pas nie : inconnue').
cas04(nn_f6_un_paysage_pas_un_portrait, 1, [negation_nue, f], kn_felins, complet, en, en,
      [entite(e1, landscape, p_1), por(e1, oeuvre), entite(e2, portrait, p_2), por(e2, oeuvre), neg(e2)], requete(q, genre(landscape)),
      attendu(etablie, []),
      'c_paysage n est pas inclus dans c_portrait : la negation ne touche pas le genre paysage ; l appui positif de e1 est sans hypothese : etablie').

% =================================================================================================================
% N. Un individu nommé n'échappe pas à une négation nue (docs/NOYAU_0_4.md, « Lectures de l'orchestrateur sur la négation nue », N1)
% =================================================================================================================

cas04(nn_n1_elsa_une_lionne_pas_de_lionne, 1, [negation_nue, n], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), nom(n1, e1, elsa, p_2), entite(e2, lioness, p_3), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(contradictoire, sans_objet),
      'N 1.1 « entite nue, seule dans sa classe : type(X, T) pour tout referent sigma(X) » ; N04 N1 : « Elsa, une lionne ; pas de lionne » est contradictoire sur Elsa comme sur tout referent, un individu nomme n echappe pas a une negation nue (la decision du 06/12 « un individu nomme ne ferme pas le domaine » ne soustrait pas un nomme a une negation enoncee) : e1 est (1,1)').
cas04(nn_n2_elsa_une_lionne_pas_de_lionne_requete_lion, 1, [negation_nue, n], kn_felins, complet, en, en,
      [entite(e1, lioness, p_1), nom(n1, e1, elsa, p_2), entite(e2, lioness, p_3), neg(e2)], requete(q, type(v(x), lion)),
      attendu(non_certifiee, sans_objet),
      'N 1.1 + N04 N1 : la negation nue porte sur Elsa aussi, donc la premisse type(e1, lionne) de l appui est niee (N 4.3 « une lionne ne certifie pas un lion quand le texte dit aussi pas de lionne ») ; « pas de lionne » ne nie pas « lion » (N 2) : type(e1, lion) est (1,0), non certifiable : non_certifiee').

% =================================================================================================================
% Les mutations (N04 § 5, « Banc de mutations ») : preuves correctes altérées, et preuves forgées qui emploient la négation nue
% au-delà de ce que permet le contrat. Contrôles : hypotheses, incompatibilites, pas_d_appui_negatif (contrôle 8 de N § 6), appuis.
% =================================================================================================================

% V5 « l ensemble des hypotheses est egal a celui que demandent les liens cites, les negations possibles recalculees » : une manquante
mutation04(nn_m01, nn_d2_un_puma_pas_de_puma, retirer_hypothese(lecture_sens), hypotheses).
mutation04(nn_m02, nn_d2_un_puma_pas_de_puma, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(nn_m03, nn_e2_un_lion_pas_de_felin_pas_propose, retirer_hypothese(connaissance_non_attestee), hypotheses).
mutation04(nn_m06, nn_p3_une_lionne_pas_de_lion_polyseme, retirer_hypothese(lecture_sens), hypotheses).
% V1 : la nature dictée par le contenu (une negation_non_etablie dont un fait est conteste est de nature contestee)
mutation04(nn_m04, nn_e3_un_tigre_pas_de_fauve_pas_conteste, changer_nature(connaissance_contestee, connaissance_non_attestee), hypotheses).
% V5 : les Faits de negation_non_etablie sont ceux de 3.3 (« ensemble trie des faits non certains »)
mutation04(nn_m05, nn_e2_un_lion_pas_de_felin_pas_propose,
           remplacer_hypothese(hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, lion), []))), hypotheses).
% V5 : une hypothese en trop (la negation de nn_e2 est de la 3e classe, pas de la 2e)
mutation04(nn_m07, nn_e2_un_lion_pas_de_felin_pas_propose, ajouter_hypothese(hyp(lecture_sens, negation_autre_sens(en, type(e1, lion)))), hypotheses).
% V5 : une negation nue qui ne touche pas l atome n a aucune hypothese a porter (nn_b8, nn_b9 : plus general que la negation)
mutation04(nn_m08, nn_b8_un_lion_pas_de_lionne, ajouter_hypothese(hyp(lecture_sens, negation_autre_sens(en, type(e1, lion)))), hypotheses).
mutation04(nn_m09, nn_b9_un_felin_pas_de_lion, ajouter_hypothese(hyp(lecture_sens, negation_autre_sens(en, type(e1, feline)))), hypotheses).
% N 6, controle 8 : « aucun atome justifie n a d appui negatif sous sigma, ni l assertion qu il cite, reformee avec son propre mot »
mutation04(nn_m10, nn_c1_une_lionne_pas_de_lionne,
           forger_preuve([j([], type(v(x), lioness), appui(e1, e1, p_1, couverture(lioness, c_lionne, [[c_lionne]])))], []),
           pas_d_appui_negatif).
mutation04(nn_m11, nn_c2_une_lionne_pas_de_lionne_requete_lion,
           forger_preuve([j([], type(v(x), lion), appui(e1, e1, p_1, couverture(lioness, c_lionne, [[c_lionne, c_lion]])))], []),
           pas_d_appui_negatif).
mutation04(nn_m15, nn_b10_une_lionne_pas_de_felin,
           forger_preuve([j([], type(v(x), feline), appui(e1, e1, p_1, couverture(lioness, c_lionne, [[c_lionne, c_lion, c_felin]])))], []),
           pas_d_appui_negatif).
mutation04(nn_m17, nn_e6_un_lion_pas_de_felin_requete_felin,
           forger_preuve([j([], type(v(x), feline), appui(e1, e1, p_1, couverture(lion, c_lion, [[c_lion, c_felin]])))],
                         [hyp(connaissance_non_attestee, connaissance(inclus(c_lion, c_felin), prov(essai), conditions(toutes, essai)))]),
           pas_d_appui_negatif).
% N 6, controle 6 : « chaque appui existe, est positif » : l entite niee ne peut pas etre un appui positif
mutation04(nn_m16, nn_c8_une_lionne_pas_de_lionne_requete_y,
           forger_preuve([j([], type(v(y), lioness), appui(e2, e2, p_2, couverture(lioness, c_lionne, [[c_lionne]])))], []),
           appuis).
% N04 § 2 INC-4 et INC-2 (§ 5, V6), preuves forgees dont toutes les autres parties sont exactes
mutation04(nn_m12, nn_d6_un_lynx_pas_de_lynx_exhaustivite_proposee,
           forger_preuve([j([], type(v(x), lynx), appui(e1, e1, p_1, couverture(lynx, c_lynx, [[c_lynx]])))],
                         [hyp(connaissance_non_attestee, connaissance(exhaustif(sens(en,n,lynx)), prov(essai), conditions(en, essai))),
                          hyp(lecture_sens, negation_autre_sens(en, type(e1, lynx)))]),
           incompatibilites).
mutation04(nn_m13, nn_d12_un_lion_pas_de_lion_sens_propose_complet,
           forger_preuve([j([], type(v(x), lion), appui(e1, e1, p_1, couverture(lion, c_lion, [[c_lion]])))],
                         [hyp(connaissance_non_attestee, connaissance(sens(fr,n,lion,c_lion), prov(essai), conditions(fr, essai))),
                          hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion)),
                          hyp(connaissance_non_attestee, negation_non_etablie(fr, type(e1, lion), [sens(fr,n,lion,c_lion)]))]),
           incompatibilites).
mutation04(nn_m18, nn_d4_un_puma_pas_de_felin,
           forger_preuve([j([], type(v(x), puma), appui(e1, e1, p_1, couverture(puma, c_puma, [[c_puma]])))],
                         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, puma)),
                          hyp(lecture_sens, negation_autre_sens(en, type(e1, puma)))]),
           incompatibilites).
% une preuve forgee de toutes pieces, sans la negation possible : V5, une hypothese manquante
mutation04(nn_m14, nn_d2_un_puma_pas_de_puma,
           forger_preuve([j([], type(v(x), puma), appui(e1, e1, p_1, couverture(puma, c_puma, [[c_puma]])))],
                         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, puma))]),
           hypotheses).
