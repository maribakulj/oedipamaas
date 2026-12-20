# Préparations du 19/12 : contre-annotation humaine (P1, c5) et jeu de sélection contextuelle

Demande de la propriétaire du 19/12 (§ 5) : « préparer le dispositif de contre-annotation humaine en commençant par P1 et
c5, et le jeu indépendant de sélection contextuelle avec plusieurs sens de référence admissibles ». Rien n'est annoté.
Fichiers : branche `donnees/banc-graphes`, `campagnes_1912/cah_p1_c5/` et `campagnes_1912/sel_jeu/` (les textes tiers
téléchargés restent hors de la branche, décrits par leurs empreintes).

## 1. Contre-annotation humaine de P1 et de c5 (F-21 b ; `docs/CONTRE_ANNOTATION_HUMAINE.md`)

- **Prêt à remettre** : populations gelées avec empreinte, tirage emboîté 10 % ⊂ 15 % (graine publique
  « cah-1912-p1-c5 », fixée avant calcul), feuilles TSV sans colonne interdite, clé séparée, pilote de 10 éléments par
  consigne hors échantillon, consignes humaines reprises mot pour mot des consignes gelées, script de contrôle des
  feuilles remplies, `lancer.sh` reproductible (19 tests).
- **Effectifs** : P1, 92 éléments à 10 % (23 adjudiqués) et 138 à 15 % (35) ; c5 du 14/12, plancher de 40 (dont les
  6 adjudiqués). Retest : 15 doublons en P1, 3 en c5.
- **Charge estimée** (§ 7, effectifs réels, P1 + c5) : dispositif A 13,4 h à 10 % et 14,3 h à 15 % (23,4 et 24,3 h avec
  9 h de coûts fixes) ; dispositif B 19,0 et 21,0 h ; dispositif C 7,8 et 8,5 h.
- **Manques** : 12 éléments c5 anglais tirés n'ont pas de texte (positifs et négatifs perdus) : c5 anglais ne peut être
  contre-annoté qu'en partie (28 lignes sur 40). Un élément P1 tiré n'a pas de feuille d'origine (lot perdu).
- **Choix provisoires de l'orchestrateur** (non des décisions) : dispositif A, TSV, plancher 40 pour c5 ; fusion des
  cellules de moins de 6 ; grappes : lemme (P1), texte (c5) ; probabilités d'inclusion par formule et par simulation
  (écart de 8 à 12 % dans certaines cellules c5, CAH.Q14).
- **Reste à décider par la propriétaire** : CAH.Q1 (qui annote), Q2 (combien d'humains), Q3 (fraction), Q4
  (rémunération, licence des textes), Q5 (outil), Q10 (seuil d'action), Q13, Q14.
- **Suite proposée** : contre-annoter aussi la campagne c5 du 19/12 (334 couples, tous textes disponibles), qui remplace
  avantageusement la moitié anglaise perdue du 14/12.

## 2. Jeu de sélection contextuelle (X7.0 ; `docs/ETUDE_SELECTION_CONTEXTUELLE.md` § 4)

- **Réservoir** : 8 000 textes réels, 4 000 par langue (en : 2 000 Art Institute of Chicago, 2 000 Cleveland Museum of
  Art ; fr : 4 000 Joconde), tirage déterministe (graine 20261219), manifestes avec source, date et empreinte.
- **Licences lues au téléchargement** : Cleveland CC0 ; AIC : le champ `description` employé est **CC BY 4.0** (le reste
  CC0) ; Joconde : Licence Ouverte 2.0 au niveau du jeu, mais POP signale des textes « pour partie soumis au droit
  d'auteur » : **à confirmer** avant toute diffusion.
- **Exclusion** : 160 898 empreintes de textes de développement ; 500 textes exclus du réservoir (dont 2 par recouvrement
  de 5-grammes). **La disjonction avec les bancs de qualification n'est pas vérifiée** : elle demande d'ouvrir leurs
  références, ce qui est interdit aux agents (SEL.Q4 : détenteur de la liste). Le script `collecter_bancs.py` est prêt
  pour celui qui en a le droit.
- **Protocole** `PROTOCOLE_SEL.md` v0.1, à figer avant annotation : occurrences dont K (E7, empreinte consignée) admet au
  moins deux sens ; étiquettes A/P/N/I + M ; **ensembles de sens admissibles multiples** (SEL.Q5 b) ; A@1 strict et
  indulgent, N@1, rappel A@k, NDCG@3, abstention ; 400 puis 1 000 occurrences par langue ; sous-échantillon humain (cible
  25 %, plancher 15 %) ; α ordinal et MASI ; lignes de base B0 à B4 ; analyse préinscrite.
- **Pas fait** : le pilote n'est pas tiré. L'extraction des sens candidats de K demande un outil Prolog nouveau,
  spécifié (`SPEC_OUTIL_CANDIDATS_K.md`) et non écrit. 729 quasi-doublons internes sont à retirer au tirage ; le genre
  est confondu avec la langue (pas de descriptions visuelles ni de textes savants dans le réservoir).
- **Reste à décider** : SEL.Q1 (qui annote), Q2, Q3, Q4 (textes et liste d'exclusion), Q6 (licences), Q7, Q8, Q10.
