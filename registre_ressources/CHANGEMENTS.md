# Journal des changements du registre des errata et anomalies des ressources Iconclass

Règles : voir LISEZMOI.md, § 10 (semver ; un id n'est jamais réutilisé ; tout changement de catégorie, de statut ou de texte est consigné ici).

## 1.1.0 : 26/12/2026 : famille F-PROETUS-PROTEE-FR

- Numéro : la demande parlait d'une 1.0.2. Les règles du registre (LISEZMOI, § 10) classent un ajout d'entrées en version mineure : c'est donc la 1.1.0. Le schéma ne change pas.

- Ajout de 18 entrées, RES-0140 à RES-0157, toutes `erreur_de_traduction`, `verifiee`, en langue fr, famille `F-PROETUS-PROTEE-FR` : les 15 enfants de 95B(PROETUS' DAUGHTERS), 94S21, 94S211 et 95A(MELAMPUS)53. Le libellé fr rend « Proetus » par « Protée », le dieu marin (92H4). Source : la proposition du fil campagne B (R-P) du 26/12, `/mnt/project-files/campagne_b_rp/defauts/PROPOSITION_REGISTRE_PROETUS.md`, entrée 1.
- Catégorie tranchée : `erreur_de_traduction`, et non `ambiguite_du_referentiel`. La lecture de référence est établie de deux façons. Plusieurs langues indépendantes portent Proetus : cz, jp et pt partout, it et de sur une partie des notations. Un fait lexical s'y ajoute : Proétos (grec Προῖτος, latin Prœtus, parfois « Prétus ») n'est pas Protée (Πρωτεύς). Sources : https://fr.wikipedia.org/wiki/Prœtos (qui cite Grimal, *Dictionnaire de la mythologie grecque et romaine*, p. 64, sans lecture directe de Grimal ici) et https://fr.wikipedia.org/wiki/Protée_(mythologie), consultées le 26/12/2026. Aucune source consultée ne donne « Protée » pour Proetus. Le de partage le défaut sur une partie des notations : il est cité en comparaison, comme pour les racines 95B.
- Aucune correction proposée : aucune forme française correcte n'existe dans la ressource (§ 4). `corrections_proposees.jsonl` est inchangé.
- L'entrée 2 de la proposition (la racine 95B(PROETUS' DAUGHTERS), libellé fr « (histoire de) Sémélé ») existe déjà : RES-0054, `erreur_confirmee`, famille F-DECALAGE-95B-RACINES, depuis la 1.0.0. Elle a été revérifiée le 26/12 dans `iconclass-data/txt/fr/txt_fr_9.txt`, l. 5160, et n'est pas dupliquée.
- Les 139 entrées de la 1.0.1 sont inchangées, octet pour octet. Le script d'ajout est `scripts/ajouter_proetus.py`. `verifier_registre.py` ne relève aucune erreur sur les 157 entrées. Les nouvelles entrées citent `iconclass-data/` (commit 0595358b, identique pour en et fr à la copie `ressources/iconclass/`).

## 1.0.1 : 15/12/2026 : licence

- Le registre est placé sous CC0 1.0 Universal, comme la ressource Iconclass (décision de la propriétaire du 15/12). Ajout du fichier `LICENSE`. Aucune entrée modifiée ; `registre.jsonl` et `corrections_proposees.jsonl` sont inchangés.

## 1.0.0 : 15/12/2026 : constitution

- Création : 139 entrées (`registre.jsonl`), 87 corrections proposées non appliquées (`corrections_proposees.jsonl`), schémas, scripts, étude de faisabilité.
- Sources : errata E-4, E-6, E-7, E-8, E-9, E-10 du guide v2.1 (13 notations) ; extension par le chercheur aux défauts de même mécanisme et à des contrôles structurels (126 entrées, voir LISEZMOI, § 6 et § 7). Les errata E-1, E-2, E-3 et E-5 portent sur le guide d'annotation et n'ont pas été versés.
- Répartition : erreur_confirmee 87 ; erreur_de_traduction 18 ; erreur_de_langue 13 ; anomalie_suspectee 17 (dont 4 vérifiées) ; ambiguite_du_referentiel 3 ; divergence_semantique 1.
- Vérification des trois points laissés « non vérifiés » par les errata E-9 et E-10 :
  - **98B(VESPASIAN)9** : confirmé. Le libellé fr (`txt_fr_9.txt`, l. 8525) est « portrait of Vespasian », identique au libellé en (`txt_en_9.txt`, l. 8543) : erreur_de_langue (RES-0089). Douze autres notations de même nature trouvées (voir F-FR-EN-ANGLAIS).
  - **71N1342** : confirmé. en « Elisha's servant » (l. 3962), fr « Élisée » (l. 3961) : omission de « serviteur » ; six autres langues alignées sur en : erreur_de_traduction (RES-0006).
  - **Parent fr « (histoire des) Danaïdes »** : confirmé. Seule notation portant ce libellé fr exact : 95B(COMAETHO) (`txt_fr_9.txt`, l. 4643) ; en « (story of) Comaetho ». Défaut du décalage de deux rangs des racines 95B(NOM) (49 sur 49), erreur_confirmee (RES-0004). La correspondance avec l'unité 2f8c4d84 est déduite, non lue.
- Points relevés qui modifient la portée des errata : (1) le défaut de E-4 (25F72(SQUID)) est aussi dans les mots-clés fr ; (2) les défauts de E-4, E-7 et E-8 relèvent d'une même famille de décalages de libellés fr (racines 95B, blocs 92L721, 92L722, 96A191) ; (3) le libellé de 25F72(SQUID) ne se retrouve sur aucune autre notation (la notation d'origine n'est donc pas confirmée).
- Aucun fichier de la ressource n'a été modifié.
