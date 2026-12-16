# Contrôles de `preparer_adjudication.py`

Lots traités : 01-06 (`--lots 01-06`).

## 1. Déterminisme

Deux exécutions de `preparer` en processus séparés (PYTHONHASHSEED = 1 puis 2) : 1038 fichiers ; sorties identiques entre elles : **oui** ; identiques aux sorties publiées : **oui**.

## 2. Sommes des sorties (`SHA256SUMS.txt`)

1037 fichiers vérifiés ; non conformes : aucun.

## 3. Anonymat : aucune lettre d'annotateur dans `paquets/`

Contrôles : champ `annotateur` des 510 fiches (X ou Y seulement) ; mentions « annotateur <lettre> » et « fiche <lettre> » dans leur texte ; étiquettes `annotateur_<lettre>` ; jetons d'une seule majuscule (lettres des annotateurs des lots 01 à 10, hors X et Y) dans le texte propre des `releve.md` (titre et citations entre « » exclus : initiales de la notation) et des index. Problèmes : aucun.

## 4. Mots interdits dans `paquets/` (`strate`, `quota`, `F11`, `compilee`, `partielle`)

Recherche sans casse. Origine `feuille` : copie verbatim de `feuille_1.md` (libellé Iconclass) ; `fiche` : texte écrit par un annotateur, conservé tel quel ; `outil` : texte produit par l'outil. Occurrences : 72, dont **mot entier : 0** ; anomalies (origine `outil`, hors identifiant d'unité) : **0**.

| origine | mot interdit | nature | mot ou identifiant contenant | fichiers |
|---|---|---|---|---|
| feuille | F11 | identifiant d'unité | df117a4f | 1 |
| feuille | partielle | fragment d'un mot plus long | partiellement | 1 |
| feuille | strate | fragment d'un mot plus long | Pisistrate | 2 |
| feuille | strate | fragment d'un mot plus long | Praemonstratense | 16 |
| feuille | strate | fragment d'un mot plus long | Praemonstratensians | 16 |
| feuille | strate | fragment d'un mot plus long | Stratelate | 16 |
| feuille | strate | fragment d'un mot plus long | Stratelates | 16 |
| fiche | F11 | identifiant d'unité | df117a4f | 2 |
| outil | F11 | identifiant d'unité | df117a4f | 2 |

## 5. Sommes de `annotations_initiales/SHA256SUMS.txt`

40 fichiers vérifiés ; non conformes : aucun.

## 6. Fiches X et Y, feuilles et tirage

Pour les 255 unités de `correspondance_xy.tsv` : fiche X et fiche Y identiques à la fiche de l'annotateur désigné, au champ `annotateur` près ; feuille de phase 1 identique à la section de `feuille_1.md` ; tirage X/Y conforme à la règle du premier octet de sha256("xy-" + id). Écarts : aucun.

## 7. Comparateur d'inclusion : les traductions écrites sont celles qui ont été comparées

Pour les 134 paires traduites (`inclusion/paires_evaluees.json`), les formules nr-1 écrites en JSON sont relues par `json_concret.lire_formule` et recomparées dans les deux sens : verdicts identiques pour 134 paires ; écarts : aucun.

## 8. Cohérence avec les sorties d'avant le comparateur (`avant_inclusion/`)

Pour les 600 unités : les motifs d'avant, recalculés sans le comparateur, sont ceux du relevé d'avant ; constructions, ambiguïté, marquage, conformité et tirage X/Y sont inchangés ; les 27 unités sorties n'ont plus de paquet, les autres à adjuger en ont un ; le tirage X/Y des unités restantes est celui d'avant. Écarts : aucun.

## 9. Contrôle de sûreté : 20 paires équivalentes par inclusion, tirées au sort, pour la relecture de l'orchestrateur

Tirage : parmi les 29 paires appariées par inclusion, tri croissant par sha256("controle-inclusion-v1|" + lot|unité|lecture X|lecture Y), les 20 premières (graine fixe, reproductible). Pour chacune : Φ de X, Φ de Y (en clair, sans les `mots`), les `q_ref` de X et de Y, leur traduction (la formule nr-1 passée à l'interpréteur : `?v` une variable, `pred(args):type=valeur`, `type(?e):evt:…` un événement), les sortes, et le verdict. « Φ identique hors sorte » : les deux Φ ne diffèrent que par la `sorte` des référents, que les `q_ref` ne disent pas. Les noms ne portent que X et Y.

### 1. unité 6da1b61d (lot 06, 25F38(BUSTARD)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" type={"union": ["lex:oiseau_coureur", "lex:gallinacé"]}`
  - `e2 type [difference] porte_sur="e1" type="lex:outarde"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type={"union": ["lex:oiseau_coureur", "lex:gallinacé"]}`
  - `e2 type [difference] porte_sur="e1" type="lex:outarde"`
- `q_ref` X : `et([ou([type(v(x1), oiseau_coureur), type(v(x1), 'gallinacé')]), type(v(x1), outarde)])`
- `q_ref` Y : `et([ou([type(v(x), oiseau_coureur), type(v(x), 'gallinacé')]), type(v(x), outarde)])`
- traduction X : `et(ou(type(?x1):lex:oiseau_coureur, type(?x1):lex:gallinacé), type(?x1):lex:outarde)` ; sortes : {"x1": "entite"}
- traduction Y : `et(ou(type(?x):lex:oiseau_coureur, type(?x):lex:gallinacé), type(?x):lex:outarde)` ; sortes : {"x": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 2. unité ec6fee78 (lot 01, 25G21(FIG)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:fruit"`
  - `e2 type [difference] porte_sur="e1" type="lex:figue"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:fruit"`
  - `e2 type [difference] porte_sur="e1" type="lex:figue"`
- `q_ref` X : `et([type(v(x1), fruit), type(v(x1), figue)])`
- `q_ref` Y : `et([type(v(x1), fruit), type(v(x1), figue)])`
- traduction X : `et(type(?x1):lex:fruit, type(?x1):lex:figue)` ; sortes : {"x1": "entite"}
- traduction Y : `et(type(?x1):lex:fruit, type(?x1):lex:figue)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 3. unité 409fb7e2 (lot 02, 11H(BONIFACE)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [difference] sorte="individu" nom="BONIFACE"`
  - `e2 type [difference] porte_sur="e1" type="lex:martyr"`
  - `e3 type [difference] porte_sur="e1" type={"conjonction": ["lex:apostle_of_germany", "lex:archbishop"]}`
  - `e4 referent [difference] sorte="individu" nom="MAINZ"`
  - `e5 relation [difference] de="e1" relation="lex:of" vers="e4"`
- Φ Y :
  - `e1 referent [difference] sorte="individu" nom="BONIFACE"`
  - `e2 type [difference] porte_sur="e1" type="lex:martyr"`
  - `e3 type [difference] porte_sur="e1" type={"conjonction": ["oc:apostle_of_germany", "lex:archbishop"]}`
  - `e4 referent [difference] sorte="individu" nom="MAINZ"`
  - `e5 relation [difference] de="e1" relation="lex:of" vers="e4"`
- `q_ref` X : `et([nom(v(e1), ['BONIFACE']), type(v(e1), martyr), et([type(v(e1), apostle_of_germany), type(v(e1), archbishop)]), nom(v(e4), ['MAINZ']), relation(v(e1), of, v(e4))])`
- `q_ref` Y : `et([nom(v(x), ['BONIFACE']), type(v(x), martyr), et([type(v(x), apostle_of_germany), type(v(x), archbishop)]), nom(v(y), ['MAINZ']), relation(v(x), of, v(y))])`
- traduction X : `et(nom(?e1)=BONIFACE, type(?e1):lex:martyr, et(type(?e1):lex:apostle_of_germany, type(?e1):lex:archbishop), nom(?e4)=MAINZ, relation(?e1,?e4):lex:of)` ; sortes : {"e1": "entite", "e4": "entite"}
- traduction Y : `et(nom(?x)=BONIFACE, type(?x):lex:martyr, et(type(?x):lex:apostle_of_germany, type(?x):lex:archbishop), nom(?y)=MAINZ, relation(?x,?y):lex:of)` ; sortes : {"x": "entite", "y": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : False
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : mots de Φ absents du `q_ref` ['type:oc:apostle_of_germany'] ; mots du `q_ref` absents de Φ ['type:apostle_of_germany']

### 4. unité 563b719d (lot 02, 47I15(SCYTHE)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:matériel"`
  - `e2 propriete [non_distinctif] porte_sur="e1" propriete="lex:agricole"`
  - `e3 type [difference] porte_sur="e1" type="lex:faux"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:matériel"`
  - `e2 propriete [non_distinctif] porte_sur="e1" propriete="lex:agricole"`
  - `e3 type [difference] porte_sur="e1" type="lex:faux"`
- `q_ref` X : `et([type(v(e1), 'matériel'), propriete(v(e1), agricole), type(v(e1), faux)])`
- `q_ref` Y : `et([type(v(x), 'matériel'), propriete(v(x), agricole), type(v(x), faux)])`
- traduction X : `et(type(?e1):lex:matériel, propriete(?e1):lex:agricole, type(?e1):lex:faux)` ; sortes : {"e1": "entite"}
- traduction Y : `et(type(?x):lex:matériel, propriete(?x):lex:agricole, type(?x):lex:faux)` ; sortes : {"x": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 5. unité 3e88a7b6 (lot 06, 25FF26(WOMBAT)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:rongeur"`
  - `e2 type [non_distinctif] porte_sur="e1" type={"union": ["lex:wombat", "lex:phascolome"]}`
  - `e3 type [non_distinctif] porte_sur="e1" type="lex:animal"`
  - `e4 propriete [non_distinctif] porte_sur="e1" propriete="lex:fabuleux"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:rongeur"`
  - `e2 type [non_distinctif] porte_sur="e1" type={"union": ["lex:wombat", "lex:phascolome"]}`
  - `e3 type [non_distinctif] porte_sur="e1" type="lex:animal"`
  - `e4 propriete [non_distinctif] porte_sur="e1" propriete="lex:fabuleux"`
- `q_ref` X : `et([type(v(x1), rongeur), ou([type(v(x1), wombat), type(v(x1), phascolome)]), type(v(x1), animal), propriete(v(x1), fabuleux)])`
- `q_ref` Y : `et([type(v(x), rongeur), ou([type(v(x), wombat), type(v(x), phascolome)]), type(v(x), animal), propriete(v(x), fabuleux)])`
- traduction X : `et(type(?x1):lex:rongeur, ou(type(?x1):lex:wombat, type(?x1):lex:phascolome), type(?x1):lex:animal, propriete(?x1):lex:fabuleux)` ; sortes : {"x1": "entite"}
- traduction Y : `et(type(?x):lex:rongeur, ou(type(?x):lex:wombat, type(?x):lex:phascolome), type(?x):lex:animal, propriete(?x):lex:fabuleux)` ; sortes : {"x": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 6. unité 53e1d971 (lot 02, 11H(JOSEPH)) : X l1, Y l1 ; l'unité reste à adjuger (autre motif)

- Φ X :
  - `e1 referent [difference] sorte="individu" nom="JOSEPH"`
  - `e2 type [difference] porte_sur="e1" type="lex:foster_father"`
  - `e3 referent [difference] sorte="individu" nom="CHRIST"`
  - `e4 relation [difference] de="e1" relation="lex:of" vers="e3"`
  - `e5 distincts [difference] entre=["e1", "e3"]`
  - `e6 referent [difference] sorte="individu" nom="NAZARETH"`
  - `e7 relation [difference] de="e1" relation="lex:of" vers="e6"`
  - `e8 type [difference] porte_sur="e1" type="lex:husband"`
  - `e9 referent [difference] sorte="individu" nom="MARY"`
  - `e10 relation [difference] de="e1" relation="lex:of" vers="e9"`
  - `e11 distincts [difference] entre=["e1", "e9"]`
- Φ Y :
  - `e1 referent [difference] sorte="individu" nom="JOSEPH"`
  - `e2 type [difference] porte_sur="e1" type={"conjonction": ["lex:foster_father", "lex:husband"]}`
  - `e3 referent [difference] sorte="individu" nom="CHRIST"`
  - `e4 referent [difference] sorte="individu" nom="MARY"`
  - `e5 referent [difference] sorte="individu" nom="NAZARETH"`
  - `e6 relation [difference] de="e1" relation="lex:of" vers="e3"`
  - `e7 relation [difference] de="e1" relation="lex:of" vers="e4"`
  - `e8 relation [difference] de="e1" relation="lex:of" vers="e5"`
  - `e9 distincts [difference] entre=["e1", "e3"]`
  - `e10 distincts [difference] entre=["e1", "e4"]`
- `q_ref` X : `et([nom(v(e1), ['JOSEPH']), type(v(e1), foster_father), nom(v(e3), ['CHRIST']), relation(v(e1), of, v(e3)), distincts(v(e1), v(e3)), nom(v(e6), ['NAZARETH']), relation(v(e1), of, v(e6)), type(v(e1), husband), nom(v(e9), ['MARY']), relation(v(e1), of, v(e9)), distincts(v(e1), v(e9))])`
- `q_ref` Y : `et([nom(v(x), ['JOSEPH']), et([type(v(x), foster_father), type(v(x), husband)]), nom(v(y), ['CHRIST']), nom(v(z), ['MARY']), nom(v(u), ['NAZARETH']), relation(v(x), of, v(y)), relation(v(x), of, v(z)), relation(v(x), of, v(u)), distincts(v(x), v(y)), distincts(v(x), v(z))])`
- traduction X : `et(nom(?e1)=JOSEPH, type(?e1):lex:foster_father, nom(?e3)=CHRIST, relation(?e1,?e3):lex:of, distinct(?e1,?e3), nom(?e6)=NAZARETH, relation(?e1,?e6):lex:of, type(?e1):lex:husband, nom(?e9)=MARY, relation(?e1,?e9):lex:of, distinct(?e1,?e9))` ; sortes : {"e1": "entite", "e3": "entite", "e6": "entite", "e9": "entite"}
- traduction Y : `et(nom(?x)=JOSEPH, et(type(?x):lex:foster_father, type(?x):lex:husband), nom(?y)=CHRIST, nom(?z)=MARY, nom(?u)=NAZARETH, relation(?x,?y):lex:of, relation(?x,?z):lex:of, relation(?x,?u):lex:of, distinct(?x,?y), distinct(?x,?z))` ; sortes : {"u": "entite", "x": "entite", "y": "entite", "z": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : False
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 7. unité e16abbfb (lot 01, 25G41(ORCHID)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:fleur"`
  - `e2 type [difference] porte_sur="e1" type="lex:orchidée"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:fleur"`
  - `e2 type [difference] porte_sur="e1" type="lex:orchidée"`
- `q_ref` X : `et([type(v(x1), fleur), type(v(x1), 'orchidée')])`
- `q_ref` Y : `et([type(v(x1), fleur), type(v(x1), 'orchidée')])`
- traduction X : `et(type(?x1):lex:fleur, type(?x1):lex:orchidée)` ; sortes : {"x1": "entite"}
- traduction Y : `et(type(?x1):lex:fleur, type(?x1):lex:orchidée)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 8. unité 4e1db6a1 (lot 06, 25FF24(BISON)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:animal"`
  - `e2 propriete [non_distinctif] porte_sur="e1" propriete="lex:hoofed"`
  - `e3 type [non_distinctif] porte_sur="e1" type="lex:bison"`
  - `e4 propriete [non_distinctif] porte_sur="e1" propriete="lex:fabulous"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:animal"`
  - `e2 propriete [non_distinctif] porte_sur="e1" propriete="lex:hoofed"`
  - `e3 type [non_distinctif] porte_sur="e1" type="lex:bison"`
  - `e4 propriete [non_distinctif] porte_sur="e1" propriete="lex:fabulous"`
- `q_ref` X : `et([type(v(x), animal), propriete(v(x), hoofed), type(v(x), bison), propriete(v(x), fabulous)])`
- `q_ref` Y : `et([type(v(x1), animal), propriete(v(x1), hoofed), type(v(x1), bison), propriete(v(x1), fabulous)])`
- traduction X : `et(type(?x):lex:animal, propriete(?x):lex:hoofed, type(?x):lex:bison, propriete(?x):lex:fabulous)` ; sortes : {"x": "entite"}
- traduction Y : `et(type(?x1):lex:animal, propriete(?x1):lex:hoofed, type(?x1):lex:bison, propriete(?x1):lex:fabulous)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 9. unité 53acb21d (lot 01, 45B621) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:soldier"`
  - `e2 referent [difference] sorte="individu" type="lex:company"`
  - `e3 propriete [difference] porte_sur="e2" propriete="lex:gay"`
  - `e4 relation [difference] de="e1" relation="lex:in" vers="e2"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:soldier"`
  - `e2 referent [difference] sorte="entite" type="lex:company"`
  - `e3 propriete [difference] porte_sur="e2" propriete="lex:gay"`
  - `e4 relation [difference] de="e1" relation="lex:in" vers="e2"`
- `q_ref` X : `et([type(v(x1), soldier), type(v(x2), company), propriete(v(x2), gay), relation(v(x1), in, v(x2))])`
- `q_ref` Y : `et([type(v(x1), soldier), type(v(x2), company), propriete(v(x2), gay), relation(v(x1), in, v(x2))])`
- traduction X : `et(type(?x1):lex:soldier, type(?x2):lex:company, propriete(?x2):lex:gay, relation(?x1,?x2):lex:in)` ; sortes : {"x1": "entite", "x2": "entite"}
- traduction Y : `et(type(?x1):lex:soldier, type(?x2):lex:company, propriete(?x2):lex:gay, relation(?x1,?x2):lex:in)` ; sortes : {"x1": "entite", "x2": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 10. unité dcb49e8b (lot 02, 25F72(SQUID)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:mollusc"`
  - `e2 type [difference] porte_sur="e1" type="lex:squid"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:mollusc"`
  - `e2 type [difference] porte_sur="e1" type="lex:squid"`
- `q_ref` X : `et([type(v(e1), mollusc), type(v(e1), squid)])`
- `q_ref` Y : `et([type(v(x), mollusc), type(v(x), squid)])`
- traduction X : `et(type(?e1):lex:mollusc, type(?e1):lex:squid)` ; sortes : {"e1": "entite"}
- traduction Y : `et(type(?x):lex:mollusc, type(?x):lex:squid)` ; sortes : {"x": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 11. unité bace1f9b (lot 01, 92N4) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [difference] sorte="entite" nom=["KER", "KERES"]`
- Φ Y :
  - `e1 referent [difference] sorte="individu" nom=["KER", "KERES"]`
- `q_ref` X : `nom(v(x1), ['KER', 'KERES'])`
- `q_ref` Y : `nom(v(x1), ['KER', 'KERES'])`
- traduction X : `ou(nom(?x1)=KER, nom(?x1)=KERES)` ; sortes : {"x1": "entite"}
- traduction Y : `ou(nom(?x1)=KER, nom(?x1)=KERES)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 12. unité 505149f1 (lot 01, 25G3(AVOCADO)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:arbre"`
  - `e2 type [difference] porte_sur="e1" type="lex:avocatier"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:arbre"`
  - `e2 type [difference] porte_sur="e1" type="lex:avocatier"`
- `q_ref` X : `et([type(v(x1), arbre), type(v(x1), avocatier)])`
- `q_ref` Y : `et([type(v(x1), arbre), type(v(x1), avocatier)])`
- traduction X : `et(type(?x1):lex:arbre, type(?x1):lex:avocatier)` ; sortes : {"x1": "entite"}
- traduction Y : `et(type(?x1):lex:arbre, type(?x1):lex:avocatier)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 13. unité fe657b4e (lot 06, 25F37(TROCHILUS)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type={"union": ["lex:échassier", "lex:oiseau_riverain"]}`
  - `e2 type [difference] porte_sur="e1" type="lex:trochile"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="individu" type={"union": ["lex:échassier", "lex:oiseau_riverain"]}`
  - `e2 type [difference] porte_sur="e1" type="lex:trochile"`
- `q_ref` X : `et([ou([type(v(x), 'échassier'), type(v(x), oiseau_riverain)]), type(v(x), trochile)])`
- `q_ref` Y : `et([ou([type(v(x1), 'échassier'), type(v(x1), oiseau_riverain)]), type(v(x1), trochile)])`
- traduction X : `et(ou(type(?x):lex:échassier, type(?x):lex:oiseau_riverain), type(?x):lex:trochile)` ; sortes : {"x": "entite"}
- traduction Y : `et(ou(type(?x1):lex:échassier, type(?x1):lex:oiseau_riverain), type(?x1):lex:trochile)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 14. unité ba9216d2 (lot 02, 31A22232) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:breast"`
  - `e2 evenement [difference] predicat="lex:give"`
  - `e3 role [difference] evenement="e2" role="agent" participant="e1"`
  - `e4 referent [difference] sorte="individu" type="lex:milk"`
  - `e5 role [difference] evenement="e2" role="patient" participant="e4"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:breast"`
  - `e2 referent [difference] sorte="entite" type="lex:milk"`
  - `e3 evenement [difference] predicat="lex:give"`
  - `e4 role [difference] evenement="e3" role="agent" participant="e1"`
  - `e5 role [difference] evenement="e3" role="patient" participant="e2"`
- `q_ref` X : `et([type(v(e1), breast), evenement(v(e2), give), role(v(e2), agent, v(e1)), type(v(e4), milk), role(v(e2), patient, v(e4))])`
- `q_ref` Y : `et([type(v(x), breast), type(v(y), milk), evenement(v(z), give), role(v(z), agent, v(x)), role(v(z), patient, v(y))])`
- traduction X : `et(type(?e1):lex:breast, type(?e2):evt:lex:give, role(?e2,?e1)=agent, type(?e4):lex:milk, role(?e2,?e4)=patient)` ; sortes : {"e1": "entite", "e2": "processus", "e4": "entite"}
- traduction Y : `et(type(?x):lex:breast, type(?y):lex:milk, type(?z):evt:lex:give, role(?z,?x)=agent, role(?z,?y)=patient)` ; sortes : {"x": "entite", "y": "entite", "z": "processus"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 15. unité f9e09bee (lot 03, 11H(GEORGE)66) : X l1, Y l1 ; l'unité reste à adjuger (autre motif)

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" nom=["GEORGE", "GEORGES"]`
  - `e2 type [non_distinctif] porte_sur="e1" type="lex:saint"`
  - `e3 evenement [difference] predicat="lex:déchirer"`
  - `e4 role [difference] evenement="e3" role="patient" participant="e1"`
  - `e5 referent [difference] sorte="entite" type="lex:onglet"`
  - `e6 role [difference] evenement="e3" role="instrument" participant="e5"`
  - `e7 referent [difference] sorte="individu" type="lex:fer"`
  - `e8 relation [difference] de="e5" relation="lex:de" vers="e7"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="individu" nom=["GEORGE", "GEORGES"]`
  - `e2 type [non_distinctif] porte_sur="e1" type="lex:saint"`
  - `e3 evenement [difference] predicat="lex:déchirer"`
  - `e4 role [difference] evenement="e3" role="patient" participant="e1"`
  - `e5 referent [difference] sorte="entite" type="lex:onglet"`
  - `e6 role [difference] evenement="e3" role="instrument" participant="e5"`
  - `e7 referent [difference] sorte="entite" type="lex:fer"`
  - `e8 relation [difference] de="e5" relation="lex:de" vers="e7"`
- `q_ref` X : `et([nom(v(e1), ['GEORGE', 'GEORGES']), type(v(e1), saint), evenement(v(e3), 'déchirer'), role(v(e3), patient, v(e1)), type(v(e5), onglet), role(v(e3), instrument, v(e5)), type(v(e7), fer), relation(v(e5), de, v(e7))])`
- `q_ref` Y : `et([nom(v(e1), ['GEORGE', 'GEORGES']), type(v(e1), saint), evenement(v(e3), 'déchirer'), role(v(e3), patient, v(e1)), type(v(e5), onglet), role(v(e3), instrument, v(e5)), type(v(e7), fer), relation(v(e5), de, v(e7))])`
- traduction X : `et(ou(nom(?e1)=GEORGE, nom(?e1)=GEORGES), type(?e1):lex:saint, type(?e3):evt:lex:déchirer, role(?e3,?e1)=patient, type(?e5):lex:onglet, role(?e3,?e5)=instrument, type(?e7):lex:fer, relation(?e5,?e7):lex:de)` ; sortes : {"e1": "entite", "e3": "processus", "e5": "entite", "e7": "entite"}
- traduction Y : `et(ou(nom(?e1)=GEORGE, nom(?e1)=GEORGES), type(?e1):lex:saint, type(?e3):evt:lex:déchirer, role(?e3,?e1)=patient, type(?e5):lex:onglet, role(?e3,?e5)=instrument, type(?e7):lex:fer, relation(?e5,?e7):lex:de)` ; sortes : {"e1": "entite", "e3": "processus", "e5": "entite", "e7": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 16. unité 1412059f (lot 01, 57AA61) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [difference] sorte="concept" type={"union": ["lex:dishonesty", "lex:falsety"]}`
- Φ Y :
  - `e1 referent [difference] sorte="individu" type={"union": ["lex:dishonesty", "lex:falsety"]}`
- `q_ref` X : `ou([type(v(x1), dishonesty), type(v(x1), falsety)])`
- `q_ref` Y : `ou([type(v(x1), dishonesty), type(v(x1), falsety)])`
- traduction X : `ou(type(?x1):lex:dishonesty, type(?x1):lex:falsety)` ; sortes : {"x1": "entite"}
- traduction Y : `ou(type(?x1):lex:dishonesty, type(?x1):lex:falsety)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 17. unité e57f54ad (lot 03, 73D431) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:station"`
  - `e2 propriete [difference] porte_sur="e1" propriete="lex:franciscain"`
  - `e3 referent [difference] sorte="concept" type="lex:chemin_de_la_croix"`
  - `e4 relation [difference] de="e1" relation="lex:de" vers="e3"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:station"`
  - `e2 propriete [difference] porte_sur="e1" propriete="lex:franciscain"`
  - `e3 referent [non_distinctif] sorte="individu" type="lex:chemin_de_la_croix"`
  - `e4 relation [non_distinctif] de="e1" relation="lex:de" vers="e3"`
- `q_ref` X : `et([type(v(e1), station), propriete(v(e1), franciscain), type(v(e3), chemin_de_la_croix), relation(v(e1), de, v(e3))])`
- `q_ref` Y : `et([type(v(e1), station), propriete(v(e1), franciscain), type(v(e3), chemin_de_la_croix), relation(v(e1), de, v(e3))])`
- traduction X : `et(type(?e1):lex:station, propriete(?e1):lex:franciscain, type(?e3):lex:chemin_de_la_croix, relation(?e1,?e3):lex:de)` ; sortes : {"e1": "entite", "e3": "entite"}
- traduction Y : `et(type(?e1):lex:station, propriete(?e1):lex:franciscain, type(?e3):lex:chemin_de_la_croix, relation(?e1,?e3):lex:de)` ; sortes : {"e1": "entite", "e3": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 18. unité dd279819 (lot 06, 25G31(JUNIPER)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:arbuste"`
  - `e2 type [difference] porte_sur="e1" type="lex:genévrier"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:arbuste"`
  - `e2 type [difference] porte_sur="e1" type="lex:genévrier"`
- `q_ref` X : `et([type(v(x1), arbuste), type(v(x1), 'genévrier')])`
- `q_ref` Y : `et([type(v(x), arbuste), type(v(x), 'genévrier')])`
- traduction X : `et(type(?x1):lex:arbuste, type(?x1):lex:genévrier)` ; sortes : {"x1": "entite"}
- traduction Y : `et(type(?x):lex:arbuste, type(?x):lex:genévrier)` ; sortes : {"x": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 19. unité e0f25228 (lot 02, 25G21(GOURD)) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [non_distinctif] sorte="entite" type="lex:fruit"`
  - `e2 type [difference] porte_sur="e1" type="lex:gourd"`
- Φ Y :
  - `e1 referent [non_distinctif] sorte="individu" type="lex:fruit"`
  - `e2 type [difference] porte_sur="e1" type="lex:gourd"`
- `q_ref` X : `et([type(v(e1), fruit), type(v(e1), gourd)])`
- `q_ref` Y : `et([type(v(x), fruit), type(v(x), gourd)])`
- traduction X : `et(type(?e1):lex:fruit, type(?e1):lex:gourd)` ; sortes : {"e1": "entite"}
- traduction Y : `et(type(?x):lex:fruit, type(?x):lex:gourd)` ; sortes : {"x": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

### 20. unité e26fa5fe (lot 01, 11Q7441) : X l1, Y l1 ; l'unité sort de l'adjudication

- Φ X :
  - `e1 referent [difference] sorte="individu" type={"union": ["lex:office_nocturne", "lex:vigile", "lex:matines"]}`
- Φ Y :
  - `e1 referent [difference] sorte="entite" type={"union": ["lex:office_nocturne", "lex:vigile", "lex:matines"]}`
- `q_ref` X : `ou([type(v(x1), office_nocturne), type(v(x1), vigile), type(v(x1), matines)])`
- `q_ref` Y : `ou([type(v(x1), office_nocturne), type(v(x1), vigile), type(v(x1), matines)])`
- traduction X : `ou(type(?x1):lex:office_nocturne, type(?x1):lex:vigile, type(?x1):lex:matines)` ; sortes : {"x1": "entite"}
- traduction Y : `ou(type(?x1):lex:office_nocturne, type(?x1):lex:vigile, type(?x1):lex:matines)` ; sortes : {"x1": "entite"}
- verdict : X ⊆ Y : oui ; Y ⊆ X : oui ; Φ identique hors sorte : True
- écart de vocabulaire entre Φ et son `q_ref` (information) : X : aucun écart ; Y : aucun écart

## Résultat

**OK** (anonymat, déterminisme, sommes, absence de mot interdit produit par l'outil, traductions relues, cohérence avec les sorties d'avant). Les occurrences d'origine `feuille` ou `fiche` sont signalées, non corrigées : les feuilles et les fiches sont conservées telles quelles.

