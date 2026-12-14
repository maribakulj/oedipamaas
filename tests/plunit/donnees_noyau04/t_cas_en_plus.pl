:- encoding(utf8).
/*  Des cas de NOYAU 0.4 (tranche 1) ajoutés par l'ingénieur de tests, au format de cas_0_4.pl, écrits d'après le contrat seul :
    E3 (les sens conceptuels se reconnaissent à K:concept/1, non à integer/1 ; contre-exemple k_atomes_e3.pl), le sens ouvert
    ouvert(Id) (§ 1.4), D20 dans la langue, la polysémie réelle sans exhaustivité, deux langues sur un même atome.
    Les attendus sont écrits à la main, d'après les règles R1, R2 (§ 3.2), le tableau des statuts (§ 3.4) ; chacun dit pourquoi.  */
:- multifile k04/2, k04_variante/4, cas04/11, mutation04/4.
:- discontiguous k04/2, k04_variante/4, cas04/11.

% E3 : k_atomes_e3.pl en forme 0.4. Deux sens du mot w : un entier et un concept atome ; K déclare ses nœuds.
k04(k_e3, [
    att(sens(en,n,w,1)), att(sens(en,n,w,'aat:9')), att(exhaustif(sens(en,n,w))),
    att(inclus(1,t)), att(inclus('aat:9',autre))
]).
cas04(e3_01_un_w_vers_t, 1, [e3, d30], k_e3, complet, en, en,
      [entite(e1, w, p_1)], requete(q, type(v(x), t)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, w, t))]),
      'E3 : 0.3 disait etablie ; le sens aat:9 n atteint pas t : R2, sens_suppose (D30)').
cas04(e3_02_un_w_vers_autre, 1, [e3, d30], k_e3, complet, en, en,
      [entite(e1, w, p_1)], requete(q, type(v(x), autre)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, w, autre))]),
      'E3 : 0.3 disait inconnue ; le sens 1 n atteint pas autre : R2, sens_suppose (D30)').
cas04(e3_03_un_w_vers_un_noeud_atome, 1, [e3], k_e3, complet, en, en,
      [entite(e1, w, p_1)], requete(q, type(v(x), 'aat:9')),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, w, 'aat:9'))]),
      'le type demandé est un nœud (K:concept) : Noeuds = {aat:9} ; le sens 1 ne l atteint pas').

% un sens ouvert (§ 1.4) : un nœud sans aucun pas, qui compte dans l'inventaire
k04(k_ouvert, [
    att(sens(en,n,w,c_a)), prop(sens(en,n,w,ouvert(o1))), att(inclus(c_a,c_b)),
    att(sens(en,n,b,c_b)), att(exhaustif(sens(en,n,b)))
]).
cas04(o_01_sens_ouvert_complet, 1, [p2], k_ouvert, complet, en, en,
      [entite(e1, w, p_1)], requete(q, type(v(x), c_b)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, w, c_b))]),
      'le sens ouvert n atteint rien : R2 ; le chemin cité part du sens attesté c_a, aucun fait non certain dessus').
cas04(o_02_sens_ouvert_attestees_seules, 1, [p8], k_ouvert, attestees_seules, en, en,
      [entite(e1, w, p_1)], requete(q, type(v(x), c_b)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, w))]),
      % ancien attendu : attendu(inconnue, sans_objet), « un sens non attesté retient tout le mot, repli mot(en, w) » ; remplacé par le point 10 (06/12)
      'point 10 : w est retenu (son sens ouvert est invisible) mais garde son sens attesté c_a, qui atteint c_b par un pas certain ; sans exhaustif, R1 porte sens_inventorie').

% D20 dans la langue ; deux langues sur un même atome
k04(k_langues, [
    att(sens(en,n,table,c_table_meuble)), att(exhaustif(sens(en,n,table))), att(inclus(c_table_meuble,c_meuble)),
    att(sens(fr,n,table,c_table_fr)), att(exhaustif(sens(fr,n,table))), att(inclus(c_table_fr,c_meuble)),
    att(sens(en,n,furniture,c_meuble)), att(exhaustif(sens(en,n,furniture))),
    att(sens(fr,n,meuble,c_meuble)), att(exhaustif(sens(fr,n,meuble)))
]).
cas04(l_01_table_fr_vers_meuble_fr, 1, [p4], k_langues, complet, fr, fr,
      [entite(e1, table, p_1)], requete(q, type(v(x), meuble)),
      attendu(etablie, []),
      'un seul sens français de table, attesté et exhaustif, qui atteint c_meuble : aucune hypothèse').
cas04(l_02_table_fr_vers_furniture_en, 1, [p4], k_langues, complet, fr, en,
      [entite(e1, table, p_1)], requete(q, type(v(x), furniture)),
      attendu(etablie, []),
      'le texte est français, la requête anglaise : les nœuds du type furniture (en) sont c_meuble, atteint par le sens français').
cas04(l_03_table_en_vers_meuble_fr, 1, [p4], k_langues, complet, en, fr,
      [entite(e1, table, p_1)], requete(q, type(v(x), meuble)),
      attendu(etablie, []),
      'symétrique : sens anglais de table, nœuds du type meuble (fr)').
cas04(l_04_mot_inconnu_repli_meme_langue, 1, [d20], k_langues, complet, en, en,
      [entite(e1, zzz, p_1)], requete(q, type(v(x), zzz)),
      attendu(etablie, []),
      'D20 : zzz est son propre sens mot(en, zzz), et le type zzz a pour nœuds {mot(en, zzz)} : couverture triviale, aucune hypothèse').
