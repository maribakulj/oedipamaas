# E1 : listes fermées et règle de classement (écrites avant tout lancement du moteur)

Rôle : ingénieur Python (étude de mesure E1, protocole `../PROTOCOLES.md` § E1, sha256 3a7c383a…f2ee vérifié).
Date : 20/12. Moteur : `/home/user/oedipamaas`, HEAD `d023b4c9`. Aucune sortie du moteur de ce lot n'a été lue avant l'écriture
de ce fichier. Sources lues pour le dresser : `tests/plunit/paires.pl` (l. 132-133, « Le Sacrifice d'Isaac »), AUDIT R1A § 3.3 et § 5,
`docs/INTEGRATION_NOYAU.md` (§ 3, forme des preuves), `oedipamaas/socle/satisfaction.pl` (l. 686-720, `liens_pos`),
`oedipamaas/socle/verificateur.pl` (l. 355-368, `lien_lexical_valide`), `oedipamaas/socle/sortie_noyau.pl` (l. 494-545,
`lien_lexical`, `type_de_l_atome`, `classe_d_un_appui`), la base de requêtes compilées `requetes_index.pl` (types de libellés
`scene` / `recit` / `classe` … ; noms d'épisode compilés en `type(v(_), Nom)`), `wordnet.pl` (identifiants de synsets, relation `hyp/2`).
Le format d'une ancienne sortie du moteur (lot D0-b du 19/12) a été regardé pour la **forme** de `terme` seulement, pas pour les
comptes ni pour choisir les listes.

Python est justifié ici comme **outil de mesure hors moteur** (relevé sur des sorties sérialisées, tirage d'un fichier de jugement) :
il ne construit ni ne manipule de connaissances du moteur, n'est appelé par aucun composant du moteur.

## 1. Ce que dit la preuve sérialisée (forme utile)

Chaque `codes[].satisfaction.preuves[]` porte un `terme`, terme Prolog :
`preuve(Code, [noyau(_), connaissances(_), graphe(_), langues(LT,LQ)], Mode, Substitution, Jugements, Hypotheses)`.
Un jugement est `j(Rangs, Atome, appui(Obj, Ref, Pn, Lien))`. Atomes lus : `type(v(X),T)`, `evenement(v(X),T)`, `nom(…)`,
`relation(…)`, `propriete(…)`, `genre(T)`, `role(…)`. Lien lexical (`sortie_noyau:lien_lexical/3`) :
`chemin(W, [S0,…,Sn])` (lecture supposée) ou `couverture(W, S0, [Chaîne,…])` (la chaîne retenue est l'unique dont la tête est S0).
`S0` : sens du mot W du texte (langue LT) ; `Sn` : synset du type T demandé (langue LQ) ; chaque pas est une hyperonymie
(`sous`) ou une inclusion de K. Chaîne à un seul élément : mot et type de même nœud (classe `mot_egal_type` ou `direct`) ;
deux éléments ou plus : **hyperonymie** (classe `inclusion`). Les identifiants de synsets du français (WOLF) sont ceux de WordNet 3.0.
Une preuve est retenue si `verificateur` vaut `accepte`.

## 2. Classes (mécaniques, par preuve, d'après `terme`)

- **(i) nom d'épisode compilé en type d'événement.** Un jugement `j(_, type(v(X), N), _)` tel que
  (a) `N` ∈ `noms_evenement[LQ]` (§ 4), et (b) la requête compilée du code, dans la langue `LQ` de la preuve, est de type `scene` ou
  `recit` (colonne 3 de `requete_compilee/8` de `requetes_index.pl`) et contient l'atome `type(v(X), N)` (champ 4 ou 5).
  Le type `classe`, `individu`, `gabarit` … n'est pas un nom d'épisode : il n'entre pas en (i).
- **(ii) hyperonymie d'accomplissement.** Un jugement dont l'atome est `evenement(_, T)` ou `type(_, T)` et dont le lien lexical a une
  chaîne de **deux éléments ou plus** dont le **dernier synset** `Sn` ∈ `synsets_accomplissement` (§ 3). Sous-étiquette : `verbe`
  (Sn dans la liste des verbes) ou `nom` (Sn dans la liste des noms). Les deux listes comptent pour (ii) ; le rapport donne la ventilation.
- **(iii)** : la preuve relève de (i) et de (ii) (dans un même jugement ou dans deux jugements).
- **(iv)** : ni l'un ni l'autre.
- Sous-étiquette descriptive de (iv), **non jugée, non incluse dans `a_juger.jsonl`** : `iv_evt_direct` = la preuve a un jugement
  `evenement(_, T)` à chaîne d'un seul élément dont ce synset ∈ `synsets_accomplissement` (verbe d'accomplissement employé tel quel ;
  voir AUDIT R1A § 5.1-2 : « pour tuer » / « to kill » sont lus comme accomplis). Elle sert à mesurer ce que le protocole ne classe pas.
- **Classe d'un code** (statut ≥ conditionnel : `etabli`, `etablissable`, `candidat`, `conditionnel`, `conditionnel_par_derivation`,
  définition du contrat X1) : d'après ses preuves acceptées. (iv) si **au moins une** preuve acceptée est (iv) (le code a un appui
  indépendant d'une présomption) ; sinon (i) si toutes sont (i), (ii) si toutes sont (ii), (iii) dans les autres cas. Un code sans
  preuve acceptée est classé d'après toutes ses preuves et marqué `sans_preuve_acceptee` (compté à part, jamais omis).
  Les comptes par **preuve** sont publiés en plus.
- Une preuve dont le `terme` ne s'analyse pas : erreur comptée et listée, jamais classée par défaut.

## 3. Synsets d'accomplissement (WordNet 3.0, identifiants de `wordnet.pl`) : liste fermée

Termes généraux d'accomplissement (tuer, mourir, détruire, vaincre et leurs formes proches) ; la liste est celle des synsets, les
lemmes ne sont qu'une aide de lecture. En français la règle s'applique aux synsets (sens WOLF = identifiants WordNet).

```json
{"synsets_verbes": {
  "201323958": "kill (cause to die)",
  "200358431": "die, decease, perish, expire, pass away",
  "202482425": "murder, slay, dispatch, bump off",
  "202483267": "execute, put to death",
  "202483000": "assassinate",
  "202484049": "crucify",
  "201571354": "behead, decapitate",
  "201326528": "destroy, put down (kill an animal)",
  "201619929": "destroy, destruct",
  "201564144": "destroy, ruin",
  "201083373": "demolish, destroy",
  "201108148": "defeat, overcome, get the better of",
  "201101913": "beat, vanquish, trounce, crush",
  "201104018": "overcome, have the best"},
 "synsets_noms": {
  "100219012": "killing, putting to death",
  "107361576": "killing, violent death",
  "107355491": "death, decease, expiry",
  "115143477": "death, dying, demise",
  "100217014": "destruction, devastation",
  "107334490": "destruction, demolition, wipeout",
  "107475364": "defeat, licking"}}
```

Lemmes de lecture, fr : tuer, assassiner, massacrer, égorger, décapiter, exécuter, mourir, périr, décéder, détruire, démolir,
anéantir, vaincre, terrasser ; en : kill, murder, slay, execute, behead, die, perish, destroy, demolish, defeat, vanquish.
Exclus volontairement : sacrifice (verbe) et ses voisins (« sacrifier » est un **hyponyme** de kill, jamais un terme général),
noyer / drown, martyriser, ruiner au sens figuré : non listés, donc non comptés.

## 4. Noms d'épisode d'accomplissement (règle (i)) : liste fermée de lemmes

Noms dont l'événement nommé entraîne la mort, la destruction ou la défaite de son patient (relevé dans les types des requêtes
`scene` / `recit` de `requetes_index.pl`, lemmes retenus a priori, sans mesure sur le banc) :

```json
{"noms_evenement": {
 "en": ["sacrifice", "self-sacrifice", "death", "violent death", "decease", "martyrdom", "execution", "murder", "beheading",
        "decapitation", "killing", "slaying", "slaughter", "massacre", "assassination", "homicide", "parricide", "suicide",
        "lynching", "strangling", "asphyxiation", "gassing", "electrocution", "euthanasia", "genocide", "extermination",
        "eradication", "destruction", "demolition", "defeat", "crucifixion"],
 "fr": ["sacrifice", "mort", "martyre", "exécution", "meurtre", "décapitation", "assassinat", "homicide", "massacre", "tuerie",
        "carnage", "suicide", "destruction", "extermination", "extinction", "défaite", "victoire", "lapidation", "pendaison",
        "noyade", "strangulation", "suffocation", "parricide", "crucifixion", "décès", "supplice"]}}
```

Limites connues de cette liste (déclarées avant mesure) : « mort » (fr) est aussi le nom de la personne morte, « death » (en) peut
désigner la figure allégorique ; la règle (i) est purement lexicale et les compte quand même (le jugement à l'aveugle tranche).
Les noms de bataille, de guerre, de chute, de naufrage ne sont pas listés (pas d'accomplissement nécessaire).

## 5. Corpus et entrées (rappel, protocole § E1)

Banc R de développement : `cas_developpement.jsonl` (60 lignes, 30 cas) et `cas_v1_1_developpement.jsonl` (64 lignes, 32 cas) ;
texte = `description_figuree`, genre `description`, langue de la ligne ; les documents dont (langue, texte) sont identiques entre les
deux fichiers ne sont lancés qu'une fois (même entrée, même sortie) et comptés dans chaque fichier. Sondes de développement R1A :
15 documents, `genre: description` ajouté sauf S15 (qui porte déjà `genre: titre`) ; S01 n'a qu'un titre (texte absent : sortie
d'erreur attendue, comptée). Moteur : `commande.pl`, budget 300000, délai 3 600 000 ms, base `/home/user/brouillons/r-tests/base`
(surcouche), `OEDIPAMAAS_INDEX_PERIME=accepter`, raisonneur par défaut (noyau).

## 6. Jugements de développement existants

`etalon_gele_developpement.jsonl` (32 cas, étalon adjugé R3 de développement, copie du lot D0-b sous `/home/user/donnees/etudes/chantier_r_1912/entrees/R3_etalon/` ; son sha256 est consigné dans `EMPREINTES.tsv`) : la classe
d'un code par cas suit `comparaison.classe` (`exact`, `generalisation`, `interdit:<erreur>`, `surspecification`, `hors_etalon`) ;
l'erreur `accomplissement_presume` est la plus proche de la question. Le croisement est un **descriptif** ; l'étalon n'est pas
modifié. Les lignes de `cas_developpement.jsonl` n'ont d'étalon que pour les 30 cas communs.
