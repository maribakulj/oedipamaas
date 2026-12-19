# X0-titre : résultats (19/12)

Mesure du lot D0, partie titre (F-37), d'après le protocole figé `PROTOCOLE_X0_TITRE.md`. Il a reçu cinq amendements, tous
écrits avant l'exécution de la partie qu'ils touchent ; leurs empreintes sont dans `EMPREINTES_AVANT_EXECUTION.txt`.

Code comparé :
- **Avant :** 16e54e6 sur `base_mesure_r3`.
- **Après :** e0935dc, tête de `claude/r-d0-titre` après deux revues Opus, sur `base_mesure_d0`. Cette base est
  identique octet pour octet à `base_mesure_r3`, sauf les `*.code.empreinte`.

On ne mesure que les 64 lignes de développement, en mode M0. La partie scellée n'est ni exécutée ni lue.

## Verdicts

Rapport : `comparaison/rapport_x0.{md,json}`. Outil : `outil/comparer_x0.py`, 22 tests.

| Critère | Verdict |
|---|---|
| K1 : la sortie de figure de C2, C2-perm et C2-langue est égale à celle de C1 | atteint. 0 écart sur les documents non interrompus du passage 1 ; 0 écart et 0 document interrompu dans le passage 2 sans délai. Les écarts connus (r_1_10, 34F, 41A1) ont disparu. |
| K2 : C3 et C5 donnent 0 code, `complet`, motif écrit | atteint. 0 code ; toutes les lignes portent `figure: sans_description`. |
| K3 : C1 avant est égal à C1 après | atteint, hors champs exclus (durées, `protocole`, `versions.regles`, `versions.base`). |
| K4 : dans le passage 3, aucune preuve ni assertion sur le titre | atteint. 0 preuve, 0 assertion de modalité `titre`. Les 3 128 écarts avec C1 sont tous sur des documents interrompus, où l'égalité n'est pas exigée. |
| K5 : transferts de l'étalon | atteint. C3 passe de 82 à 0, C1 reste à 21. |
| K6 : C4 (notice), constat | inchangé : 64/64 dans les passages 1 et 3. |

Pour comparaison, le passage 2 au délai par défaut, publié sans verdict :
- sous 16e54e6, C2 s'écartait de C1 de 12 126 valeurs sur les documents non interrompus ;
- sous D0, l'écart est nul.

## Ce qui s'est passé pendant la mesure, et pourquoi chaque amendement

- **A1, avant exécution.** Le passage « complet » garde le délai par défaut de 30 s. Les documents interrompus y sont donc
  publiés à part. La base de l'après est reconstruite.
- **A2, avant exécution.** Le protocole de sortie passe en 1.4, et le champ `protocole` est exclu de K3.
- **A3, avant exécution sur le banc.** `versions.regles` et `versions.base` sont exclus de K3 : ces champs identifient le
  code et la base, ils ne décrivent pas la sortie.
- **A4, avant le passage 2 sous D0.** Le passage 2 « sans délai » avait en réalité tourné avec le délai par défaut,
  défaut relevé par le comparateur sur les sorties « avant ». On ajoute un passage 2 au délai neutralisé
  (`--delai-ms 3600000`), avant comme après. Les passages au délai de 30 s sont publiés sans verdict.
- **A5, après un essai à vide sur `apres/complet`.** L'outil r3-1 `lire_graphe.pl` code en dur le chemin de 16e54e6,
  titre compris, ce qui viole son propre contrat (« répéter exactement le chemin du noyau »). On ajoute la variante
  `outil/lire_graphe_d0.pl`. Sa fidélité est contrôlée contre les empreintes `graphe(H)` que la commande écrit dans ses
  preuves : 0 écart. Ses sorties sont dans `apres/*/graphes_d0/`. Les sorties r3-1 sur le code D0 sont publiées comme
  constat.
- **Incidents.**
  - Deux exécutions ont été tuées par la limite de temps de l'outil d'orchestration. Elles sont mises à part, ne sont
    pas des mesures, et ont été relancées :
    - `avant/perm_budget_INTERROMPU_limite_de_temps` ;
    - `apres/budget_sans_delai_INTERROMPU_limite_de_temps`.
  - Le premier rapport du comparateur (`comparaison/rapport_x0_v1.*`) déclarait K1 et K4 « non évaluables ». La cause
    était dans le comparateur : sa regex exigeait des guillemets autour du hachage, que Prolog omet quand le hachage
    commence par une lettre. Cela touchait 19 documents par configuration. Un contrôle indépendant de l'orchestrateur
    l'a confirmé, et un test reproduit maintenant les deux formes. Aucun critère n'a été modifié.

## Ce que la mesure ne dit pas

- Elle ne dit rien du chemin `notice` ni du genre `inconnu` : Q-R2 n'est pas tranchée, et C4 est inchangé.
- Elle ne mesure ni la précision ni le rappel du codage. Elle montre seulement que la sortie de figure ne dépend plus du
  titre, et que les 82 transferts de C3 ont disparu.
