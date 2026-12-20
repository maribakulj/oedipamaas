# Spécification de la campagne A, version 2 : amendement du 20/12 (contre-modèles du déblocage d'INC-6)

Base : `SPEC_CAMPAGNE_A.md` du 17/12 (version 1), **conservée inchangée** (archive `donnees/banc-graphes`, `etudes_1712/`). Cet
amendement remplace les passages cités pour toute exécution postérieure au 20/12. Les résultats déjà publiés (KSA-2, KSA-3,
`docs/mesures/CAMPAGNE_A_1712.md`, `EFFETS_QA1_1912.md`, l'étude B5 du 19/12) ne sont pas modifiés : ils restent lus sous la
version 1. Source : décision de la propriétaire du 20/12, § 3 (QB5-1 (a), QB5-2) ; registre, section XIV.

## § 2.2, F2-P1 : corrigée

Version 1, réfutée le 19/12 : « (i) toute σ certifiable sous K' l'est sous K ; (ii) si σ a une combinaison sans hypothèse sous
K', elle en a une sous K ». Contre-modèle (vérifié sur le noyau, l'oracle O1 et O2) : témoin `inc6_direct` (§ 2.5 ci-dessous,
CF-07). L'argument d'esquisse omettait qu'INC-6 lit les composantes d'alias quelconques : un conflit direct isolé peut
**séparer** deux composantes qu'INC-6 aurait réunies (ou l'inverse) et donc retirer une raison d'incompatibilité.

**F2-P1 (version 2).** Soit K valide et K' = K + a, a un conflit direct isolé.
- (iii) et (iv) de la version 1 sont maintenus (non contredits ; à tester comme avant).
- (i) et (ii) sont **restreints** : ils valent pour toute requête où INC-6 n'est pas en jeu (au plus une classe à appuis de nom par
  variable distinguée, au sens du § 2.3) ; hors de ce domaine ils sont **faux** et l'écart est la limite déclarée L-INC6
  (ci-dessous). Un écart (i)/(ii) dans le domaine restreint reste une escalade.

**L-INC6 (limite déclarée, 19/12, `docs/NOYAU_0_4.md` § 6).** Ajouter un alias réfuté, y compris par un conflit direct isolé, peut
lever INC-6 et rendre `etablie`, sans hypothèse, une conclusion `non_certifiee` sans lui, jusqu'à une conclusion à vérité vide
(Adm vide). Garde en sortie : C_E (`SPEC_CE.md`), pour les conclusions établies sans hypothèse, quand le déblocage passe par une arête
réfutée. **Non couvertes** (revue sémantique du 20/12, cas exécutés) : X1, le chemin réfuté sans arête réfutée (p~m~q,
`distincts(p,q)`), qui lève INC-6 et donne `etablie`, exploitable, à vérité vide, sans qu'aucun diagnostic (C_E, C_X, C_C,
INC-6 par arête) ne le voie ; X2, un chemin réfuté resté dans K⁻ à côté d'une arête réfutée (la garde voit une preuve
« indépendante »). Ces formes sont générées par F8i (variante ajoutée) pour être mesurées ; leur garde en production relève
d'une décision de la propriétaire.

F2-P2 : la classe « K plus fort que K⁻ » compte désormais à part, et séparément, la limite B5 (F2-L1) et L-INC6.

## § 2.5 : contre-exemples ciblés ajoutés (attendus vérifiés sur le noyau par l'étude B5, à rejouer par les tests)

Notation : `clos(L, C, Is)` = `att(designe(L, C, I))` pour I ∈ Is et `att(exhaustif(designe(L, C)))`. Graphe commun G6 :
e1 homme nommé « abel » et « cain », e2 homme nommé « seth », `distinct(e1, e2)`. Requête commune Q6 :
`et([nom(x, ['ABEL']), nom(x, ['CAIN']), nom(y, ['SETH']), distincts(x, y)])`.

| Id | Famille | K | Attendu (K ; K⁻) | C_E |
|---|---|---|---|---|
| CF-07 `inc6_direct` | F8i | `clos(en,ABEL,[i_a,i_p])`, `clos(en,CAIN,[i_a,i_q])`, `clos(en,SETH,[i_a])`, `prop(alias(i_p,i_q))`, `att(distincts(i_p,i_q,src))` | `etablie` ; `non_certifiee`. O2 : 0 monde admissible | oui |
| CF-08 `inc6_direct_non_vide` | F8i | CF-07 avec i_r ajouté aux clôtures d'ABEL et de CAIN, `prop(alias(i_a,i_r))` | à rejouer ; O2 : mondes non vides | si établie sous K |
| CF-09 `inc6_chemin` | F8i | CF-07 avec `prop(alias(i_p,i_m))`, `prop(alias(i_m,i_n))`, `prop(alias(i_n,i_q))`, `att(distincts(i_m,i_n,src))` à la place de l'arête directe | à rejouer | si établie sous K |
| CF-10 `l1_trois` | F8 | `clos(en,DAVID,[i_x])`, `clos(en,GOLIATH,[i_y])`, `prop(alias(i_x,i_m))`, `prop(alias(i_m,i_y))`, `att(distincts(i_x,i_m,src))` ; graphe et requête de CF-01 | à rejouer | si établie sous K |
| CF-11 `chemin_sans_arete` | F8 | `prop(alias(i_x,i_m))`, `prop(alias(i_m,i_n))`, `prop(alias(i_n,i_y))`, `att(distincts(i_x,i_n,src))` ; graphe et requête de CF-01 | K = K⁻ | non (limite non couverte, déclarée) |

Les attendus « à rejouer » sont ceux du noyau constatés par l'étude (`sorties_limites.txt`, archive `etudes_1912/b5_f2l1`) ; un test
ne les fixe qu'après les avoir confrontés à O1 et O2 (jamais d'après la seule sortie du noyau).

## § 3.1 : famille F8i (sous-famille d'F8, déblocage d'INC-6)

Ajout d'une famille `f8i` au générateur, **sans toucher aux familles f1 à f10** : leurs cas, à graine et indice égaux, restent
identiques (mêmes empreintes `ksa_empreinte_cas/2`), et KSA-3 reste reproductible. Modèle : deux à trois clés closes partageant un
individu i_a, des individus propres à chaque clé, au moins un conflit (U, V) entre individus propres (direct isolé, direct par un
pas certain, ou sur chemin), une seconde entité distinguée nommée par une clé close sur {i_a} seul ou sur {i_a, i_r} ; requête à
deux variables distinctes (motif Q6) ou à une variable (motif CF-01). Variantes, chacune ≥ 5 % des cas : direct isolé / chemin /
non vide / chemin réfuté sans arête réfutée (forme X1 de la revue du 20/12 : p~m~q avec distincts(p,q), K = K⁻) / sans conflit
(témoin). Effectif : 1 000 cas par graine. Métadonnée `conflit_declare/3` comme F8. Bornes du fragment
d'O2 : dérogation pour F8i seule, le motif Q6 ayant 4 atomes de requête (borne 4 au lieu de 3 ; décision de l'orchestrateur du 20/12, après revue). Le juge classe un écart « K plus fort que K⁻ » de F8i comme L-INC6 (limite déclarée), et vérifie que C_E marque
toute conclusion établie sans hypothèse ainsi obtenue.

## § 3.3 : versionnage

Jeu **KSA-4** = KSA-3 + F8i (mêmes graines). KSA-3 n'est ni régénéré ni réécrit ; ses mesures restent publiées telles quelles.
