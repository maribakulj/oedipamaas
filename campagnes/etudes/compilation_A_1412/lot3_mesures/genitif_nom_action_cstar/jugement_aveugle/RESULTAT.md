# F-32 : jugement aveugle de C* (16/12)

- **Juge :** un juge distinct de l'auteur de C*. Il a lu seulement `fiches_aveugles/` (consignes et fiches), pas la clé ni le critère.
- **Fiches :** 180, soit 50 marquées et 40 non marquées par langue, tirées après le gel de C* (graine `F32-cstar-fiches-2026-12-16`).
- **Calcul :** jointure de `fiches_jugees.tsv` avec `cle/cle.tsv`, faite par l'orchestrateur.
- **Cible :** la tête est un nom d'action et le génitif est un rôle (agent, patient, thème).
  - **stricte :** tête jugée O ;
  - **large :** tête jugée O ou D.
- **Intervalles :** Wilson à 95 %.

| langue | strate | n | O / D / N | cible stricte | cible large (O ou D) |
|---|---|---|---|---|---|
| fr | marquées | 50 | 33 / 11 / 6 | 33 [0,52 ; 0,78] | 44 [0,76 ; 0,94] |
| fr | non marquées | 40 | 0 / 2 / 38 | 0 [0 ; 0,09] | 2 [0,01 ; 0,17] |
| en | marquées | 50 | 38 / 9 / 3 | 38 [0,63 ; 0,86] | 44 [0,76 ; 0,94] |
| en | non marquées | 40 | 3 / 4 / 33 | 2 [0,01 ; 0,17] | 6 [0,07 ; 0,29] |

## Lecture

- **Précision.** Entre 66 et 76 % si l'on ne compte que les cas sûrs, 88 % si l'on compte aussi les cas douteux. Les faux positifs nets (tête jugée N) sont 9 sur 100.
- **Oublis.**
  - Cible stricte : 0 sur 40 en français, 2 sur 40 en anglais (« religious deeds of David », « painting of cloth »).
  - Cible large : 6 sur 40 en anglais. Ce sont surtout des états vécus et des récits : dream, piety, story, parable.
- **Lemmes ajoutés ou retirés.** Aucun d'après ce jugement : C* reste gelé. Les oublis sont un risque résiduel déclaré. Ces lignes restent `compilee` avec leur défaut antérieur ; le détecteur ne l'introduit pas.

Script de calcul : reproduit dans le journal de l'orchestrateur, à partir des deux fichiers.
