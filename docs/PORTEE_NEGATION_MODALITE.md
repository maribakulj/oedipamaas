# La portée de la négation et de la modalité (spécification 0.1, 26/12, projet)

## 1. Le principe

La négation et la modalité sont des **opérateurs** : un mot ou une construction les déclenche, et elles portent sur un
domaine de l'arbre de dépendances. Le lecteur calcule ce domaine par la grammaire. Le mot déclencheur vient de la
ressource (`docs/LEXIQUE_LECTURE.md`). Chaque assertion du domaine reçoit le qualificatif de l'opérateur, `polarite neg`
ou `modalite M` (`docs/ASSERTIONS.md`). Hors du domaine, rien ne change. Aucun terme nouveau n'est introduit, et le
noyau ne change pas.

**Dans le doute, la modalité et non la négation.** Une assertion niée réfute un code. Une assertion `non_affirme`
n'appuie aucun code établi et reste disponible pour les candidats. Quand le domaine est incertain, le lecteur pose
donc `modalite non_affirme`, jamais `polarite neg` : il propose sans certifier, et ne réfute rien à tort.

**L'absence n'est pas une négation.** Seul ce que le texte nie est nié. Un référent que le texte ne mentionne pas ne
reçoit rien.

## 2. Les constructions

Chaque cas indique ce que la grammaire décide (le domaine) et ce que la ressource apporte (le déclencheur). Les cas
marqués « existant » sont déjà lus ; les autres manquent.

| | Construction | Domaine | Qualificatif |
|---|---|---|---|
| N1 | verbe nié (existant, D8) | l'événement ; l'objet seulement par « pas de », « no », « any » | `neg` ; sinon l'objet est `non_affirme` |
| N2 | **copule niée** : « the dog is not black », « il n'est pas un saint » | la propriété ou l'identité prédiquée | `neg` |
| N3 | **pronom ou quantifieur négatif** : « nothing », « nobody », « none », « rien », « personne », « aucun » pronom | le groupe lui-même ; les exceptions (« sauf », « but », « except ») restent affirmées | `neg` |
| N4 | **coordination négative** : « ni … ni », « neither … nor », « not X but Y », « sans X ni Y » | chaque conjoint nié ; le conjoint introduit par « but », « mais » reste affirmé | `neg` |
| N5 | « sans », « without » + groupe nominal (existant) ; **« sans que » + proposition** | le groupe et ses conjoints ; l'événement de la proposition | `neg` |
| M1 | adverbe ou verbe modal (existant) | l'assertion qu'il modifie et ses compléments | `possible`, `probable`, `traditionnel`, `ancien` |
| M2 | **conditionnel et « si », « if »** (trait `Mood=Cnd`, `mark` si/if) | la proposition conditionnelle et sa principale | `non_affirme` |
| M3 | **verbe d'attitude** : « croire », « supposer », « sembler », « believe », « think », « be said to », « identify as » | sa complétive ou son attribut ; le sujet du verbe reste affirmé | `non_affirme` |
| M4 | **formule de notice** : « présumé », « supposé », « dit » (« portrait dit de X »), « (?) » après un nom | le groupe qualifié | `non_affirme` |
| M5 | « attribué à », « attributed to » | l'attribution, qui porte sur l'histoire de l'œuvre et non sur la scène | `portee histoire` (existant pour certains cas) |

- **Les déclencheurs ouverts** (verbes d'attitude, adjectifs comme « présumé ») sont des classes de la ressource. Elles
  sont tirées de WordNet (par exemple le fichier `verb.cognition` pour M3), avec la règle « tous les sens » : un verbe
  qui a un seul sens hors de la classe ne déclenche rien.
- **Les déclencheurs grammaticaux** (« ni », « nothing », « sans que », le trait `Mood=Cnd`, le point d'interrogation)
  sont des classes grammaticales de la ressource, non closes (`docs/LEXIQUE_LECTURE.md`, § 2).
- **Coréférence.** Un référent affirmé ailleurs dans le texte garde, dans cette autre mention, son affirmation : seule
  l'assertion qui est dans le domaine change.

## 3. Ce qui reste hors de cette version

- La portée d'une négation sur plusieurs propositions coordonnées qui partagent un argument (« he neither eats nor
  drinks the wine ») au-delà de N4.
- Les quantifieurs qui ne sont pas négatifs (« few », « peu de ») et la négation de second ordre (« not without »).
- Si un de ces cas se révèle fréquent, il pourrait demander d'étendre le noyau, par exemple avec une portée sur un
  ensemble d'assertions. On le dira alors avec ses options.

## 4. Mesure

On ne mesure une construction que lorsqu'une règle l'implémente. Pour chacune :
- un lot ciblé de notices de développement neuves, tirées du corpus de la campagne B hors des textes déjà mesurés, et
  sélectionnées par un repère de surface ;
- les codes qui changent, jugés à l'aveugle (jugements par modèle) ;
- un critère fixé avant la mesure, sur le modèle de `docs/FIGURATION_ET_MENTION.md`, § 5 : justes perdus, faux
  retirés, codes ajoutés, avec un seuil par langue.

Les repères comptés grossièrement le 26/12 sur les 4 000 textes de la campagne B, pour fixer l'ordre de travail :
- en anglais : « probably » ou « perhaps » dans 16 % des textes, « not » ou « no » dans 16 %, « if », « would », « may »
  dans 21 % (avec des faux positifs : le mois de mai, le numéro) ;
- en français : « sans » dans 6 %, « ? » dans 4 %, « ne … pas » dans 3 %, « attribué » dans 2 %.

## Historique

- 0.1 (26/12) : projet, avant toute implémentation.
