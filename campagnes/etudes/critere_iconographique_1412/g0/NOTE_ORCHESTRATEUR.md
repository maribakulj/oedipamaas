# Note de l'orchestrateur (14/12) : exécution de G0

- Annotation : deux annotateurs isolés (feuilles A et B), puis adjudication à l'aveugle des 41 éléments en désaccord par
  un auditeur (57 champs : 52 tranchés, 5 `incertain`, tous imputés à la consigne ; voir `adjudication/NOTE_ADJUDICATION.md`).
- Accord avant adjudication (`22_g0_accord.py`) : κ ternaire 0,83 à 0,86 selon le champ ; C1 satisfait sur les quatre champs.
  Le test-retest (25 doublons, 100 %) est peu informatif : l'annotateur A dit avoir remarqué les doublons.
- Correction de `scripts/23_g0_comparaison_x71.py` (l. 20) : l'adjudication ne porte que sur les champs en désaccord (consigne
  donnée à l'auditeur) ; le script attendait les quatre champs. Les champs concordants gardent désormais la valeur commune.
  Version d'avant : empreinte dans SHA256SUMS.avant_correction.txt. Aucune autre modification.
- Résultat : `resultats_g0.json` (sortie de 23), journal `resultats_g0.log`.
