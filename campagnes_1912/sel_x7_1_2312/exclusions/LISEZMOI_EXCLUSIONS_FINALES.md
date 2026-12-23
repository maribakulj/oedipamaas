# Exclusions finales pour le jeu de qualification neuf (23/12)

`exclusions_finales.tsv` : 1 057 identifiants du réservoir SEL v2 à exclure (raison principale a = identifiant égal, 697 ;
c = quasi-doublon par la règle des 5-grammes, 360 ; aucun cas b seul). Calculé par `controle_exclusion.py` (`exclusions.tsv`,
toutes les raisons et tous les ensembles sources), puis restreint aux ensembles de **développement**.

Rectificatif de l'orchestrateur : le calcul brut (7 722 exclusions) comptait le réservoir v1 comme un ensemble de
développement. Le réservoir v1 est un vivier : on n'a développé que sur les parties qui en ont été tirées (pilotes SEL,
ancienne P-réel), et elles sont dans la liste par leur propre ensemble. Les lignes dont la seule source est `reservoir_v1`
ne sont donc pas des exclusions. Elles restent dans `exclusions.tsv`, à titre de trace.

Reste du réservoir : 8 946 notices (fr 4 653 : Joconde 3 701, Palissy 952 ; en 4 293 : AIC 1 666, Cleveland 1 679,
AIC alt 369, Cooper Hewitt 353, NMAAHC 193, HAC 26, NMAFA 7). Ensembles non lus et anomalies : `INVENTAIRE.md` et `RESUME.json`.
