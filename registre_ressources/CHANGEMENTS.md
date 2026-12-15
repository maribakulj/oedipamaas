# Journal des changements du registre des errata et anomalies des ressources Iconclass

Règles : voir LISEZMOI.md, § 10 (semver ; un id n'est jamais réutilisé ; tout changement de catégorie, de statut ou de texte est consigné ici).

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
