# Préinscription : l'option `discours` sur des notices neuves (1/1, avant tout tirage et toute lecture)

**Question.** Retirer du contenu le praticien nommé, l'objet désigné et la fiche technique (`docs/DISCOURS_SUR_L_OEUVRE.md` 1.4, D2 à D4) enlève-t-il
des codes faux sans perdre de codes justes ? **Une seule règle à l'essai**, `discours`, entière. `recit_passe` n'est pas jugée : elle perd
des justes sur les notices de développement. Cette mesure peut permettre d'activer l'option ; elle ne qualifie ni ne certifie aucun code.

**Critère.** F1 à F5 de `docs/PERIMETRES_INDEXATION.md` 1.1, § 3, sans changement. Verdict langue par langue, sur le contenu ; les deux langues doivent
réussir.

**Code et base.** Le commit de fusion de la PR 178 et une base construite par ce commit, tous deux inscrits avant la première lecture. Même K que la mesure
du 31/12 (`p1_022`). Textes lus par UDPipe, genre non déclaré. Aucune correction de la règle après la première lecture.

**Textes.** Par langue, 600 notices du vivier du 27/12 (liste v3), strates NOM et AUTRE, 300 chacune, aux rangs qui suivent les notices
consommées : français 501 à 800, anglais 201 à 500, comptés après retrait de la liste v3 dans `permutations.tsv` (`preparer.py` de la mesure
du 31/12). Le fil du banc a vérifié qu'ils sont libres. Une notice incomplète dans un bras est écartée et comptée, sans remplacement. Les identifiants sont
inscrits au registre de consommation le jour du tirage.

**Deux étapes**, à l'aveugle, retraits et témoins mêlés :

1. toute la case `A`, avec deux lecteurs, une adjudication et la contre-annotation du 31/12 ; on calcule F1, F2, F3 et F5 ;
2. la case `B`, pour F4, seulement si ces quatre critères sont tenus dans les deux langues. Sinon la règle est non qualifiée et la mesure s'arrête : cet
   arrêt ne peut que lui être défavorable. Un lecteur lit tout ; un second relit chaque réponse autre que « fausse », et 10 % des « fausse » tirées
   au hasard. Si plus de 1 % de ces 10 % changent, le second lit tout.

Les tirages des deux étapes (notices, témoins de `A`, retraits et témoins de `B`, les 10 %) sont faits ensemble, avant tout jugement.

| | anglais | français |
|---|---|---|
| codes de `A` des textes touchés | tous | tous |
| codes de `A` des autres textes exposés | 200 | 200 |
| retraits de `B`, et autant de témoins de `B` | 800 et 800 | 1 500 et 1 500 |

Une population plus petite est jugée entière. Les juges sont des modèles ; ce ne sont pas des jugements humains.

**Puissance**, simulée avec les taux de développement (`A` : 12,6 % de retraits en anglais, 17,1 % en français ; `B` : 5,3 % et 7,0 % ; notices neuves
supposées plus pauvres de 40 %). Si la règle perd 2 % des justes de `A`, F2 et F3 réussissent dans 96 % des cas au moins. F4 dépend de `B`, dont la
précision est d'environ 1 % : il réussit dans 98 % des cas si la règle y est dix fois plus sélective que le hasard, mais dans 73 % (anglais) et
27 % (français) si elle ne l'est que deux fois. En français, un échec de F4 seul dirait donc peu sur la règle, mais il reste un échec. Avec 4 % de pertes dans `A`, F2 et F3 échouent environ trois fois sur dix. Un échec est donc possible
pour une règle utile ; il sera publié comme un échec.

**Ce qui est su d'avance.** Sur les codes jugés du 31/12, qui ont servi à écrire la règle : 0 juste perdu sur 46 en anglais, 1 sur 75 en français ;
43 et 35 codes non justes retirés. Ces notices sont exclues. La compilation des libellés de genre a un défaut connu (`genre(W)` pour chaque mot du libellé) :
les codes qui en viennent sont comptés à part, à titre descriptif, sans changer le verdict.

**Toujours publiés** : les codes faux retirés pour 1 000 notices, la précision de `A` avant et après, les codes justes pour l'œuvre retirés,
les variantes `buste` et `titre`, le temps de calcul.
