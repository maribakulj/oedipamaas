# Journal de l'annotateur A, R-B phase 1, lot complet (consigne 0.2), 22/12/2026

Délégation rb-complet-a. Rôle : semantic-annotator. 120 textes annotés à neuf, sans relire d'annotation antérieure.

## Temps

Heures lues à l'horloge de la machine. Le temps par texte n'est pas mesuré un à un : la dernière colonne est la moyenne du
lot. Les heures marquées « env. » sont approchées.

| Lot | Textes | Début | Fin | Moyenne par texte |
|---|---|---|---|---|
| 1 | rb-001 à rb-020 | 09:47:36 | 09:49:34 | 6 s |
| 2 | rb-021 à rb-040 | 09:49:36 | 09:51:06 | 5 s |
| 3 | rb-041 à rb-060 | env. 09:51:06 | 09:52:19 | 4 s |
| 4 | rb-061 à rb-080 | env. 09:52:19 | 09:53:55 | 5 s |
| 5 | rb-081 à rb-100 | env. 09:54:00 | 09:55:27 | 4 s |
| 6 | rb-101 à rb-120 | env. 09:55:45 | 09:57:05 | 4 s |

En plus : harmonisation des postures féminines des lots 1 à 4 (09:55:27 à 09:55:45), puis corrections après la
vérification d'ensemble (09:57:05 à env. 09:59:30).

## Résultat

433 notations sur 110 textes, 10 textes vides (443 lignes). Moyenne 3,6 par texte sur les 120 (3,9 sur les textes non
vides), minimum 0, maximum 20 (rb-031). 124 rattachements approchés, 31 certitudes faibles, 18 sources « titre », 6 lignes
avec `alternative_de`. `verifier_notations.py` : 0 erreur, 25 avertissements, tous « nom libre » (admis par la règle 11).

Textes vides : rb-004, 008, 018, 030, 037, 073, 083, 093, 106, 117.

## Partis pris (à connaître pour l'adjudication)

1. Une personne désignée de façon générique (« une femme », « un employé ») est annotée quand aucune notation de rôle ou
   de scène ne la contient.
2. Les postures dites (assis, agenouillé, couché, debout, vu de dos) sont annotées ; les variantes AA pour les femmes.
3. Les attributs listés dans le libellé d'un saint ou d'un héros ne sont pas répétés. Pour les allégories dont le libellé
   ne les liste pas, ils sont ajoutés.
4. Le décor porté par un objet est annoté, l'objet lui-même ne l'est pas (règle 8). Les parties architecturales d'un
   retable (rb-106) ne le sont pas ; les guirlandes et chutes de fleurs (rb-112) le sont.
5. rb-076 : Isis et Nephthys sont notées dans la branche des déesses (`12CC13`), Osiris dans `12C13`.

## Difficultés de consigne

1. **Règles 2 et 3 en tension (rb-047).** « Simple, elegant garments » et « jewelry » sont deux contenus distincts, mais
   le seul nœud justifié pour les vêtements (`41D2`) est l'ancêtre de celui des bijoux (`41D266`). J'ai appliqué la règle 2
   et perdu le contenu « vêtements » ; une remarque le signale. Même cas pour le jardin et le pavillon (rb-060, parc noté
   `43B42`), pour « arms and armor » et « music » (rb-031). Il faudrait dire si un ancêtre est admis quand il porte un
   contenu distinct.
2. **Objet ou contenu figuré (règles 6 et 8).** La limite reste incertaine pour les retables, autels, dentelles, coffrets,
   miroirs, affiches (rb-074) et médailles (rb-058, titre et description discordants).
3. **Nœuds manquants.** Plusieurs gestes et points de vue (vu de dos, cheveux saisis), et des choses courantes
   (chrysanthème, baïonnette, moulin à café, pavillon de type « gazebo ») obligent à un rattachement approché ou à un nom
   libre.
4. **Scènes sans nœud exact.** Saül et Mikal, Ulysse sur le rivage, Pan et Syrinx, Isaïe, guerre du Latium : rattachement
   au nœud le plus proche, parfois avec une alternative.
5. **Noms libres.** L'outil ne propose pas de liste des noms admis ni de formes voisines ; l'orthographe usuelle n'est pas
   toujours sûre (saint Venant, Ptolémée de Chypre). La règle 11 pourrait dire comment noter ce doute.
6. **Identité incertaine (rb-116).** Portrait dit de Lucy Russell avec doute : nom en certitude faible, et portrait
   générique en alternative.
7. **Outil.** La recherche exige tous les mots et n'a pas de synonymes. Certains libellés proches trompent
   (`31AA2211` est la variante « masque », pas une figure féminine quelconque).
