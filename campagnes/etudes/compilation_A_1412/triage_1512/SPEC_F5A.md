# Spécification de F-5 (a), restreinte au sous-ensemble décidé : compilation séparée de la condition nécessaire

Rôle : architecte formel. Spécification seulement ; l'implémentation (Prolog, dans `socle/`) est déléguée. Fondements :
[D15] et le tri de `TRI_F5A.md` (A-1, A-2, A-3, A-6, A-7, A-10 en (ii)) ; INV-NEC ([FS] § 2.8) ; [IN] § 8 ; étude
`modalites_facultatives/ETUDE_MODALITES.md` (§ 3, § 5, § 6), dont cette spécification corrige trois points (§ 3.4,
§ 3.1 frontières, § 4 lignes vidées).

## 0. Objet, périmètre, invariant de portée

- **Ce qui change** : le 5e argument de `requete_compilee/8` (Q_n, `Nec`), et seulement lui, plus des **notes**
  `limite_necessaire(_)` dans la liste des raisons (7e argument).
- **Ce qui ne change jamais** : la suffisante, le statut, le type, la famille, les autres raisons, sur les 81 394 lignes.
- **Lignes visées** : type `scene`, `classe`, `gabarit` ou `genre`, `Nec ≠ aucune`, dont la partie 1 (partie propre)
  contient un marqueur de la table active (§ 2). Toute autre ligne garde `Nec` octet pour octet. Les types `individu`,
  `recit`, `concept`, `rubrique`, `attribut` (Q_n tirée de la clé) ne sont pas visés. Les parties 2 et suivantes (aspects,
  « ~ », « - ») ne sont pas lues par la règle ; leurs atomes sont gardés (limite connue, mesurée au § 6).
- **Paliers** : **P1**, décidé ([D15] : fréquence, option, alternative, CE22 ; plus `etc.` devenu atome) ;
  **P2**, défauts de l'orchestrateur (TRI_F5A : possibilité, capacité, saillance, éléments de liste avant `etc.`),
  activable séparément, mesuré séparément. Chaque palier est un drapeau de compilation ; les mesures se donnent par palier.

## 1. Entrées

- **La lecture de base** de la partie 1 : `libelles_lus:partie(N, L, 1, _, Net, Ms, Ph)`, ses mots
  `mot(I, Forme, Lemme, UPOS, Traits, Tête, Dep, Début, Fin)` (positions dans Net).
- **Les positions de coupe** des parenthèses : pour chaque marque de Ms, la position dans Net où la parenthèse a été
  ôtée. `pretraiter/3` ne la rend pas aujourd'hui : l'implémentation l'ajoute par un prédicat à part, sans changer Net
  ni Ms (donc sans reconstruire `libelles_lus.pl`).
- **N₀** : la nécessaire actuelle (`necessaire/2` sur les conditions de la lecture de base). Règle de construction pour
  l'avenir : un atome ajouté par une règle de récupération (provenance `regle(_)`) n'entre jamais dans N₀.
- **La provenance** de chaque atome de N₀ (ensemble de mots de la partie 1) :
  - variable `v(e_P_T)` ou `v(v_P_T)` : le mot T de la phrase P ; si le terme a plusieurs mots (`'wild boar'`, un nom à
    plusieurs mots), on y ajoute les mots contigus de la même phrase dont la forme ou le lemme donne les autres mots du
    terme ; si on ne peut pas les compléter : provenance **incertaine** ;
  - `genre(W)` : les mots de la partie 1 de lemme W ; aucun : provenance externe ;
  - toute autre variable (`personne`, `p`, `x`, `a1_…`) : provenance **externe** (héritage, gabarit, aspect) : l'atome
    est obligatoire et n'est jamais retiré.

## 2. La table des marqueurs (fermée ; formes en minuscules, mots consécutifs)

| famille | palier | en | fr |
|---|---|---|---|
| F fréquence | P1 | sometimes, occasionally, usually, often, generally, mostly, frequently | parfois, occasionnellement, généralement, habituellement, souvent, éventuellement |
| O option | P1 | with or without, at will, or not, not necessarily | avec ou sans, ou non |
| A alternative | P1 | marque `alternative(C)` ; `or`, `either … or`, `and/or`, `or other(s)` | marque `alternative(C)` ; `ou`, `soit … soit` (soit après début, virgule ou parenthèse), `et/ou`, `ou autre(s)` |
| E `etc.` atome | P1 | atome dont le terme est `'etc.'` ou `etc` | idem |
| H possibilité | P2 | possibly, perhaps, maybe, may, might, could | peut-être, il se peut (que), peut, peuvent, pouvant, supposé, présumé |
| X saillance | P2 | especially, in particular, including | en particulier, notamment, principalement, y compris |
| L liste ouverte | P2 | les éléments de la liste close par `etc.` | idem |

Exclusions : `may be attached`, `on peut apposer` (métalangage de gabarit) ; « May » nom propre ; `soit` ailleurs
(subjonctif) ; `also`, `aussi`, `instead of`, `so-called`, `even` ne sont pas des marqueurs ; les marques `facultatif(_)`
de `pretraiter/3` (parenthèses non classées, **exigées**) ne sont jamais lues comme modales.

## 3. La règle

### 3.1 Propositions

Une **proposition** est une suite maximale de mots d'une même phrase de la partie 1 entre deux frontières : début, fin,
mot PUNCT « ; » ou « : ». Une région ne franchit jamais une frontière, ni une partie (« ~ », « - » séparent des parties
dans `libelles_lus.pl`).

### 3.2 Régions des marqueurs F, H, X (H, X au palier P2)

Pour une occurrence de marqueur m dans la proposition π :
- **R-a (tête)** : m est le premier mot non PUNCT de π : région = π.
- **R-b (queue)** : le mot avant m est « , », une conjonction (and, or, et, ou), un relatif (who, which, that, qui, que,
  dont) ou un auxiliaire ou une copule (UPOS AUX) ; et aucune « , » ne suit m dans π : région = de m à la fin de π.
- **R-c** : `il se peut que` : de m à la fin de π (P2).
- **R-e (prémodificateur)** : m est suivi d'un ADJ, ou d'un VERB à `VerbForm=Part`, lui-même suivi d'un NOUN : région =
  ce seul mot (il ne porte aucun atome de N₀ : effet nul, mais aucune limite).
- **R-d (incertaine)** : sinon (autre virgule après m, adverbe ou modal après un sujet, toute autre position) :
  région = π ; limite `portee_modale_incertaine(m)`.
- **Négation** : si la région contient not, n't, no, never, without, ne, pas, jamais, sans, ni, aucun : région = π ;
  limite `modalite_et_negation(m)`.
- **Capacité** (P2) : m ∈ {may, might, could, peut, peuvent, pouvant} : région = π ; limite
  `modal_de_capacite_ou_possibilite(m)`.

### 3.3 Options (O) et alternatives (A)

- **O-1** `with or without X`, `avec ou sans X` : X = de mot après « without » ou « sans » jusqu'à la prochaine « , » ou la
  fin de π : région = X, sans limite.
- **O-2** `or not`, `ou non`, `not necessarily` : région = le mot qui précède (« legendary or not ») ou qui suit
  (« not necessarily liturgical »). `at will` : région vide.
- **A-par** (marque `alternative(C)` coupée à la position o) : le contenu C après la conjonction n'a que des DET, NUM ou
  quantifieurs (des, les, more, plusieurs, several, deux…) : aucun effet (alternance de nombre). Sinon, soit t le dernier
  mot avant o :
  - **antécédent d'un mot** : t est NOUN ou PROPN, et le mot avant t est le début de π, un DET, un ADP ou « , » :
    région = {t}, sans limite (l'atome de t devient ⊤ : option (a) de A-3) ;
  - sinon (groupe) : région = du début de π à o ; limite `alternative_de_portee_incertaine`.
- **Priorité** : les mots d'un marqueur O (« with or without », « avec ou sans », « or not », « ou non ») et le « either »
  qui le précède ne sont jamais lus comme une alternative A-libre (73D722).
- **A-libre** (`or`, `ou`, `either…or`, `soit…soit`, `and/or`, `et/ou`), sauf quand N₀ est une union dont les deux côtés
  sont dans deux disjoints différents (une classe déjà disjonctive) :
  - **conjoints d'un mot** : a, le mot avant la conjonction (en sautant either, soit), et b, le premier mot après (en sautant
    un DET), sont NOUN ou PROPN ; le mot avant a est le début de π, un DET, un ADP, either ou soit (**pas** « , » : liste) ;
    le mot après b est la fin de π, un PUNCT ou un ADP. Alors : si a et b ont chacun des atomes de provenance {a} et {b},
    on remplace ces atomes, dans le même `et`, par `ou([Aa, Ab])` (Aa, Ab : l'atome, ou le `et` des atomes, de chaque mot),
    sans limite ; si un seul a un atome, cet atome devient ⊤, sans limite ;
  - `or other(s)`, `ou autre(s)` : l'atome du conjoint a devient ⊤, sans limite ;
  - sinon (groupes, propositions, listes « A, B or C ») : région = π ; limite `alternative_de_portee_incertaine`.
- **E (`etc.`)** : tout atome de terme `'etc.'` ou `etc` devient ⊤ ; limite `liste_ouverte(etc)`. Au palier P2 seulement,
  la proposition qui contient `etc.` devient une région (les éléments de la liste) avec la même limite.

### 3.4 Retrait : substitution par ⊤, puis simplification (corrige M2 de l'étude)

1. Un atome dont **toute** la provenance est dans l'union des régions devient ⊤. Un atome qui a un mot hors région reste
   (il est exigé ailleurs). Un atome de provenance incertaine qui touche une région devient ⊤, limite
   `provenance_incertaine`. Un atome de provenance externe reste.
2. Simplification : `et` ôte ses ⊤ (vide : ⊤ ; un seul élément : cet élément) ; `ou` qui contient ⊤ devient ⊤.
   Supprimer un disjoint sans cette règle **renforcerait** la disjonction.
3. Si la racine devient ⊤ : `Nec = aucune`, limite `necessaire_vide`. La ligne ne devient pas `invalide` (la voie 5 de
   [IN] ne doit pas s'appliquer à une nécessaire vidée par la règle). `aucune` est un format existant : le codage
   l'ignore (`codage.pl` l. 204), la sortie écrit `necessaire: null` (`sortie_noyau:necessaire/2`).
4. Les variables gardent leurs noms ; l'ordre des atomes restants est celui de N₀.

### 3.5 Propriétés exigées

- **Affaiblissement** : N₀ ⊑ N (N₀ implique N), vérifié par `inclusion.pl` sur chaque ligne modifiée ; un verdict `non`
  ou `indetermine` est une anomalie (la ligne garde N₀ et l'erreur est rapportée, jamais tue).
- **Idempotence** ; **identité** sur les lignes sans marqueur actif ; **aucun atome retiré** qui a un mot hors région.
- **Q_s, statut, type, famille** : égalité sur les 81 394 lignes.

## 4. Où s'attachent les limites (A-2)

Une note `limite_necessaire(R)` par limite, dans la liste des raisons, triée comme les autres raisons de l'index.
`analyse_corrigee:note/1` reçoit la clause `note(limite_necessaire(_))` : une note ne change pas le statut (même voie que
`lemme_corrige`, présent sur 39 lignes `compilee`). Le format de l'index ne change pas. Les outils de mesure rangent ces
notes à part (ni raisons propres, ni voisinage). Aucun composant de sortie ne les lit pour décider d'un statut. Valeurs :
`portee_modale_incertaine(M)`, `alternative_de_portee_incertaine`, `modalite_et_negation(M)`,
`modal_de_capacite_ou_possibilite(M)`, `provenance_incertaine`, `liste_ouverte(etc)`, `necessaire_vide`.

Je n'ai trouvé aucune impossibilité ; pas d'escalade sur ce point.

## 5. Cas de référence (Q_n attendues ; Q_s, statut et raisons propres inchangés)

| notation, langue, libellé | N₀ (index c6745e4) | N attendue | limites |
|---|---|---|---|
| **11F42122 en** (CE22) « Madonna (or Mary alone) on the throne of Solomon, sometimes surrounded by virtues » ; `compilee` | `et([type(v(e_1_11),virtue), type(v(e_1_4),throne), nom(v(e_1_1),['MADONNA']), nom(v(e_1_6),['SOLOMON'])])` | `requete('11F42122', et([type(v(e_1_4),throne), nom(v(e_1_6),['SOLOMON'])]))` : « sometimes » en R-b (région « sometimes surrounded by virtues ») ; `(or Mary alone)` en A-par, antécédent « Madonna » au début de π | aucune |
| **11F42122 fr** « Madone (ou Marie seule) sur le trône de Salomon, parfois en compagnie des Vertus » ; `partielle` (`non_lie`) | `et([type(compagnie), type(trône), nom(['MADONE']), nom(['VERTUS']), nom(['SALOMON'])])` | `requete('11F42122', et([type(v(e_1_4),trône), nom(v(e_1_6),['SALOMON'])]))` | aucune |
| 73D631 en « the centurion confessing his belief in Christ; sometimes the soldiers do the same » | `et([type(soldier), type(centurion), type(belief), nom(['CHRIST'])])` | `et([type(v(e_1_2),centurion), type(v(e_1_5),belief), nom(v(e_1_7),['CHRIST'])])` (R-a sur la 2e proposition) | aucune |
| 94N322 en « the wild boar is killed, usually by Meleager » ; `compilee` | `et([type('wild boar'), nom(['MELEAGER','MELEAGRE'])])` | `type(v(e_1_3),'wild boar')` (R-b) | aucune |
| 42B54 en « parricide, killing a parent (or another close relative) » ; `compilee` | `et([type(parricide), type(parent)])` | `type(v(e_1_1),parricide)` (A-par, antécédent après DET) | aucune |
| 11F4232 en « Madonna surrounded by a garland of flowers (or fruits) » ; `compilee` | `et([type(garland), type(flower), nom(['MADONNA'])])` | `et([type(v(e_1_5),garland), nom(v(e_1_1),['MADONNA'])])` | aucune |
| 73A14 fr « naissance de Jean Baptiste, parfois en présence de Marie » ; `compilee` | `et([type(naissance), type(présence), nom(['MARIE']), nom(['JEAN BAPTISTE'])])` | `et([type(v(e_1_1),naissance), nom(v(e_1_3),['JEAN BAPTISTE'])])` | aucune |
| 73D722 en « 'Pietà', 'Vesperbild', 'Marienklage' : Christ, either with or without crown of thorns, mourned by Mary (no others present) » (π = après « : ») | `et([type(crown), type(thorn), nom(['CHRIST']), nom(['MARY'])])` | `et([nom(v(e_1_13),['CHRIST']), nom(v(e_1_25),['MARY'])])` (O-1) | aucune |
| 73A52 en « the Annunciation: Mary, usually reading, is visited by the angel » | `et([type(angel), type(annunciation), nom(['MARY'])])` | `type(v(e_1_2),annunciation)` (R-d : virgule après « usually » ; π = après « : ») | `portee_modale_incertaine(usually)` |
| 11D334 en (disjoint à `etc.`) | `ou([…, et([type(v(e_1_11),'etc.'), type(v(e_1_9),saint)])])` | le 3e disjoint devient `type(v(e_1_9),saint)` (§ 3.4) ; le reste selon les autres marqueurs | `liste_ouverte(etc)` |

Les positions des mots ont été lues dans `libelles_lus.pl` ; si l'implémentation trouve une autre tokenisation, le test
échoue et l'écart remonte : on ne réécrit pas l'attendu d'après la sortie.

## 6. Mesure attendue, et ce qui reste à mesurer

**Ce que l'étude a mesuré** (un estimateur, pas le compilateur : provenance par racines de mots, sans étiqueteur ; bornes) :
nécessaire modifiée 574–836 en, 587–818 fr (F/H/O seuls 215–241 et 234–250 ; alternatives libres 310–526 et 302–490 ;
`(or X)` 103–125 et 108–137) ; sur `compilee` : 13 en, 6–8 fr (21 lignes listées au § 4.2 de l'étude) ; limites 604 en,
594 fr ; nécessaires vidées 3–40 en, 5–43 fr ; suffisante modifiée 0 (par construction). `etc.` : 164 nécessaires en
(106 classes, 58 scènes, toutes `partielle` ; recompté sur l'index).

**Ce que l'implémentation doit mesurer** (index recompilé, copie de la base ; rapport par palier, langue, statut, cause) :
1. lignes à `Nec` modifiée ; atomes passés à ⊤ ; `ou` introduits ; lignes à `Nec = aucune` ; limites par nom ;
2. les 21 lignes `compilee` de l'étude, une à une (attendu contre obtenu ; tout écart expliqué) ;
3. l'écart aux bornes de l'étude. Attendu : P1 + P2 dans [574, 836] en et [587, 818] fr, avec deux biais connus : la borne
   haute de l'étude est gonflée sur les lignes à « ~ » (71 en, 62 fr : `TRI_F5A.md` § 3.2) ; la provenance par mot peut
   retirer un atome que la borne basse gardait. Un écart hors bornes s'explique ligne par ligne ; on n'ajuste ni la règle
   ni les bornes ;
4. les effets indirects, sans changement de conclusion : notations retirées du diagnostic `sans_suffisante` (Q_n devenue
   `aucune`) ; clés d'index ajoutées par les `ou` ; codes rendus incomplets par Q_n (voie 4), avant et après ;
5. zéro différence de Q_s, statut, type, famille, raisons propres ; zéro `invalide` nouveau ; zéro détecteur en erreur ;
6. un échantillon adjugé : 60 lignes modifiées tirées par empreinte (30 en, 30 fr, stratifiées par cause), jugées sur la
   seule question « N₀ ⇒ N, et le libellé ⇒ N ? » (N est-elle une condition nécessaire du libellé ?), sans voir la règle.
   Les lignes à limite sont sur-représentées (moitié de l'échantillon).

## 7. Tests

Écrits avant le code, d'après cette spécification, par un agent autre que l'implémenteur. Lectures synthétiques
(`partie/7` écrites à la main, positions comprises) pour les cas hors index. Aucun test existant n'est modifié ni
désactivé ; `ce22_necessaire` (`test_compilation_fidelite.pl`), rouge aujourd'hui, doit passer **sans être modifié**.

**Spécification** : le tableau du § 5 (N, limites, et égalité de Q_s, statut, raisons propres).

**Propriétés sur l'index entier** : § 3.5 (affaiblissement par `inclusion.pl`, idempotence, identité hors marqueurs,
égalité de Q_s, statut, type, famille).

**Métamorphiques.**
- **TM1 (renforcer Q_s ne change pas Q_n).** Ajouter à la lecture de base un conjoint de provenance `regle(test)` (par
  exemple `type(v(z), dog)`) : Q_s change, Q_n est identique octet pour octet.
- **TM2 (un marqueur facultatif ne renforce jamais Q_n).** Pour une lecture L et L' = L suivie de « , sometimes with a
  dog » (ou « , parfois avec un chien ») : N(L') = N(L) à un renommage près. Inséré en position incertaine (« X, sometimes
  with a dog, Y ») : N(L) ⊑ N(L') et la limite est présente. Jamais N(L') strictement plus forte que N(L).
- **TM3 (alternative).** Remplacer un mot NOUN a par « a or b » (b nouveau) : l'atome de a devient `ou([a, b])` ; N(L) ⊑ N(L').
- **TM4 (incertitude monotone).** Ajouter une virgule après le marqueur (R-b → R-d) ne renforce jamais N.
- **TM5 (retrait du marqueur).** Ôter le seul marqueur d'une lecture : N = N₀.
- **TM6 (disjonction).** Pour N₀ = `ou([A, et([E, B])])` avec E de terme `'etc.'` : N = `ou([A, B])` ; pour
  N₀ = `ou([A, E])` : N = `aucune` (et non `A`).
- **TM7 (INV-NEC).** En mode exhaustif, sur un petit K et des graphes de test, remplacer N₀ par N ne change ni le statut,
  ni `ecartes`, ni `exploitabilite` d'aucun code ; seuls `satisfaction.necessaire` et `diagnostic.sans_suffisante`
  peuvent changer (et seulement par N moins exigeante ou `aucune`).
- **TM8 (frontières).** Un marqueur dans une partie « ~ » ou après « ; » ne retire aucun atome d'une autre partie ou
  d'une autre proposition.

## 8. Escalade prévue

- Un verdict `non` ou `indetermine` de `inclusion.pl` sur N₀ ⊑ N.
- Une différence de Q_s, de statut, ou un `invalide` nouveau.
- Un écart du tableau du § 5 dû à la tokenisation.
- La sortie `necessaire: null` sert à la fois pour `aucune` et pour un calcul interrompu (D32) : si un client doit les
  distinguer, c'est une décision de format, à remonter (hors de ce lot).
