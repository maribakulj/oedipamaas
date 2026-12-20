# REPRODUCTIBILITE : mesure_v2 (campagne c5 suivante)

Document d'archive (docs/ARCHIVAGE_CAMPAGNES.md, § 2 et § 3 ; docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 11).
Le manifeste `CAMPAGNE.json` de cette archive donne l'empreinte de l'archive publique ; l'archive privée complète est
citée dans `CAMPAGNE.json` (champ `exclus`, recette) et dans le manifeste d'empreintes privées.

## Ce qui est reproductible

| artefact | statut | comment |
|---|---|---|
| `couverture.json` | reproductible | `python3 -B scripts/simuler_couverture.py --sortie couverture.json` (10^4 répétitions par scénario ; graine publiée dans le fichier) |
| `couverture_v1_beta_4000rep.json` | reproductible (archive de la version bêta, 4 000 répétitions) | sortie d'une exécution antérieure du même script ; conservée sans modification |
| `allocation.json`, `allocation.md` | reproductible | `python3 -B scripts/allouer_echantillon.py --sortie allocation.json` (ne tire rien ; lit `resultats_v2.json` pour les taux observés, voir ci-dessous) |
| `RESULTATS_V2.md` | rédigé à partir des sorties | chiffres lus dans `resultats_v2.json` et `allocation.json` |
| `resultats_v2.json` | restaurable seulement (archive privée) | sortie de `python3 -B scripts/mesurer_v2.py --sortie .` ; privé (voir `EMPREINTES_PRIVEES_resultats_bruts.tsv`) |

## Entrées et versions

- Moteur : commit `853b607a4821d882ad3d7e9085162223fb8c5e98` (état E7).
- Protocole : `docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md`, commit `2615f0197ed943c5ae46cea2dae92e415a19bf3a`
  (projet 0.2, non figé à la date de cette archive).
- Ressource : K, déclarée dans `CAMPAGNE.json` (empreinte et recette de reconstruction) ; la ressource elle-même n'est pas archivée.
- Les données de campagne lues par `mesurer_v2.py` (population union, codages par état) ne sont pas dans cette archive.
  Leur emplacement n'a pas été vérifié par l'archiveur : à compléter après le test de restauration.

## Tests

- `python3 -B -m pytest -q -p no:cacheprovider tests` : tests de fumée, Korn-Graubard, Wilson, R_f, intervalle garanti,
  allocation, corrections. Ils s'exécutent sur la copie restaurée sans données de campagne (les tests de fumée n'en lisent pas).
- `python3 -B -m pytest -q -p no:cacheprovider tests_spec` : tests d'après la spécification (écrits par un agent distinct).

## Limites connues

- La méthode de couverture retenue est lue dans `couverture.json` (champ `methode_retenue`) ; `allocation.json` en dépend.
- Les variables d'environnement du moteur ne sont pas consignées pour cette archive (le manifeste `moteur` est vide).
