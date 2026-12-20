# Plan du tirage pour le jugement (écrit le 20/12/2026 AVANT toute lecture des sorties du moteur)

Graine du tirage : `chantier_r_2012_jugement_v1`. Un générateur `random.Random("<graine>/<population>/<langue>/<strate>")` par cellule
pour le tirage ; `random.Random("<graine>/melange")` pour le mélange final ; id opaque = 8 premiers hex de sha256("<graine>/id/<population>/<document>/<code>").

Populations (éléments uniques par (document, code)) :
- KEPT = codes de statut >= conditionnel (etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation) présents en R.
- LOST = codes >= conditionnel présents en D et absents de l'ensemble >= conditionnel de R.

Cellules = langue x strate (6). n = 120 par population. Allocation : plancher de 8 par cellule si la cellule a >= 8 éléments (sinon toute la cellule,
probabilité 1) ; le reste réparti proportionnellement à l'effectif de cellule (plus fortes parties entières ; plafond = effectif ; itération tant
qu'une cellule tombe sous le plancher). Tirage aléatoire simple sans remise dans la cellule (éléments classés par (document, code) avant tirage) :
probabilité d'inclusion pi = n_cellule / N_cellule, écrite dans la clé.
