# Accord M1(c) avant adjudication

Mesure externe (script `accord_m1c.py`, bibliothèque standard). Aucune adjudication, aucune feuille modifiée.
Unité : élément (un identifiant). Annotateurs : A et B. κ de Cohen ; IC à 95 % par bootstrap sur les éléments (2000 tirages, graine 1412). Les réponses lues sont les copies archivées dans `annotations_initiales/`.

## Langue fr

Effectifs : 120 éléments dans la feuille ; 120 réponses de A, 120 de B.

### E1, trois catégories (oui / non / incertain)

- n = 120 ; accord brut = 0,8667 ; κ = 0,7701 ; IC 95 % κ = [0,6748 ; 0,8603]
- tirages bootstrap écartés (κ indéfini) : 0

| A \ B | oui | non | incertain |
|---|---|---|---|
| oui | 60 | 0 | 1 |
| non | 1 | 37 | 3 |
| incertain | 8 | 3 | 7 |

### E1 binarisé : oui contre non ∪ incertain

- n = 120 ; accord brut = 0,9167 ; κ = 0,8329 ; IC 95 % κ = [0,7306 ; 0,9301]

| A \ B | oui | autre |
|---|---|---|
| oui | 60 | 1 |
| autre | 9 | 50 |

### E1 binarisé : oui ∪ incertain contre non

- n = 120 ; accord brut = 0,9417 ; κ = 0,8696 ; IC 95 % κ = [0,7690 ; 0,9498]

| A \ B | oui | non |
|---|---|---|
| oui | 76 | 3 |
| non | 4 | 37 |

### E2 (éléments où les deux annotateurs ont un E2)

- n = 76 ; accord brut = 0,9474 ; κ = 0,8856 ; IC 95 % κ = [0,7532 ; 0,9734]
- tirages bootstrap écartés (κ indéfini) : 0

| A \ B | oui | non | incertain |
|---|---|---|---|
| oui | 19 | 0 | 0 |
| non | 2 | 50 | 1 |
| incertain | 0 | 1 | 3 |

Présence de E2 (compté à part, hors κ E2) :

- deux E2 : 76 ; seulement A a un E2 : 3 ; seulement B a un E2 : 4 ; aucun E2 : 37

Éléments à adjuger (A et B diffèrent sur E1 ou E2, présence comprise, ou un « incertain ») : **29**

## Langue en

Effectifs : 120 éléments dans la feuille ; 120 réponses de A, 120 de B.

### E1, trois catégories (oui / non / incertain)

- n = 120 ; accord brut = 1,0000 ; κ = 1,0000 ; IC 95 % κ = [1,0000 ; 1,0000]
- tirages bootstrap écartés (κ indéfini) : 748

| A \ B | oui | non | incertain |
|---|---|---|---|
| oui | 119 | 0 | 0 |
| non | 0 | 1 | 0 |
| incertain | 0 | 0 | 0 |

### E1 binarisé : oui contre non ∪ incertain

- n = 120 ; accord brut = 1,0000 ; κ = 1,0000 ; IC 95 % κ = [1,0000 ; 1,0000]

| A \ B | oui | autre |
|---|---|---|
| oui | 119 | 0 |
| autre | 0 | 1 |

### E1 binarisé : oui ∪ incertain contre non

- n = 120 ; accord brut = 1,0000 ; κ = 1,0000 ; IC 95 % κ = [1,0000 ; 1,0000]

| A \ B | oui | non |
|---|---|---|
| oui | 119 | 0 |
| non | 0 | 1 |

### E2 (éléments où les deux annotateurs ont un E2)

- n = 119 ; accord brut = 0,9496 ; κ = 0,8846 ; IC 95 % κ = [0,7987 ; 0,9628]
- tirages bootstrap écartés (κ indéfini) : 0

| A \ B | oui | non | incertain |
|---|---|---|---|
| oui | 29 | 0 | 1 |
| non | 0 | 83 | 0 |
| incertain | 4 | 1 | 1 |

Présence de E2 (compté à part, hors κ E2) :

- deux E2 : 119 ; seulement A a un E2 : 0 ; seulement B a un E2 : 0 ; aucun E2 : 1

Éléments à adjuger (A et B diffèrent sur E1 ou E2, présence comprise, ou un « incertain ») : **7**

## Anomalies

Aucune anomalie de format.
