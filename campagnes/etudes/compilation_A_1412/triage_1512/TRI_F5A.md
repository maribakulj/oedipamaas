# Tri des arbitrages A-1 à A-10 de l'étude des modalités facultatives (F-5 (a))

Rôle : architecte formel. Étude triée : `/home/user/donnees/etudes/compilation_A_1412/modalites_facultatives/ETUDE_MODALITES.md`
(§ 7), lue sans modification. Sigles des sources : ceux de `TRI.md`, plus [D15] = décisions de la propriétaire du 15/12
sur F-5, transmises par l'orchestrateur :
- F-5 option (b) puis (a) ; (a) = compilation séparée de la condition nécessaire, « préservant obligatoire / facultatif /
  alternative » ;
- « Ne procède pas par simple suppression mécanique des mots marqués facultatifs : il faut identifier leur portée
  syntaxique et sémantique » ;
- étudier sometimes, occasionally, usually, often, with or without, et leurs équivalents français ;
- « quand la portée est incertaine, signaler explicitement la limite de compilation » ;
- corriger CE22 par une règle générale et en mesurer l'effet ;
- un usage futur des nécessaires pour la réfutation demande un arbitrage distinct ([FS] § 2.8).

Principe de lecture, tiré de [FS] § 2.8 et [IN] § 8 : Q_n ne fonde aucune conclusion sur N ; elle agit seulement sur
l'index (clés qui **ajoutent** des notations à l'examen), l'annexe `satisfaction.necessaire`, le diagnostic
`sans_suffisante`, la complétude (voie 4) et, mal formée ou impossible, sur `invalide` (voie 5). Un changement qui ne
touche que Q_n, et l'**affaiblit**, n'ajoute ni ne retire aucune conclusion. Il ne relève donc de la propriétaire que s'il
change le langage, ou s'il touche Q_s ou le statut. La direction sûre pour Q_n est l'affaiblissement : le but de F-5 (a)
est N ⇒ Q_n (une nécessaire vraie), et dans le doute on retire.

**Correction de l'étude, § 5.2** : « La nécessaire sert à réfuter (A7…) » n'est plus vrai depuis INV-NEC. La conclusion
(la région haute en cas de doute) reste juste, mais pour une autre raison : garder N ⇒ Q_n.

## 1. Tableau de tri

| # | arbitrage | cat. | décision par défaut ou question |
|---|---|---|---|
| A-1 | portée non déterminée par les délimiteurs | (ii) | [D15] tranche la signalisation (« signaler explicitement la limite ») ; le choix de la région découle du but de F-5 (a) (N ⇒ Q_n) : **(a) région haute + limite**. (b) région basse est exclue : elle peut laisser Q_n plus forte que N (92B1219). (c) `Nec = aucune` perd les atomes obligatoires que [D15] demande de préserver. (d) (arbre de dépendances) : amélioration permise plus tard si une mesure sur un échantillon adjugé montre que sa région contient toujours la portée vraie ; c'est une question d'ingénierie, non de la propriétaire, puisque seule Q_n change. |
| A-2 | où attacher les limites | (ii) | À Q_n seulement, **jamais au statut**. (a) ferait dépendre l'exploitabilité de Q_n, contraire à [IN] § 8 (« `satisfaction.statut` ne dépend que de Q_s ») et à INV-NEC (b), (c). Mécanisme sans changement de format : une note `limite_necessaire(Raison)` dans la liste des raisons, déclarée dans `analyse_corrigee:note/1` (une note ne change pas le statut ; précédent : `lemme_corrige` sur 39 `compilee`). Voir SPEC_F5A § 4. |
| A-3 | `(or X)` : retirer ou lire | (ii) | Défaut **(c)** : (a) maintenant (retirer l'atome de l'antécédent d'un mot : affaiblissement sûr), (b) plus tard. (b) produit `ou(A, X)` à partir d'une lecture de X qui n'existe pas encore ; mal lue, X rendrait Q_n fausse. Le passage à (b) ne touche que Q_n et suppose une mesure de la lecture de X. Pour l'alternative libre « A or B » dont les deux atomes existent déjà, `ou([A, B])` se fait dès maintenant (aucune lecture nouvelle). |
| A-4 | `construction_modale(possible)` (`non_prise_en_charge`) | (i) | Rendre ces lignes `compilee` (option (b)) change le statut : D-R0, et pour la suffisante, Q1 (`TRI.md` : renforcement) ; (c) change la catégorie de la suffisante. Défaut (a) : statut inchangé. La règle de SPEC_F5A peut affaiblir la Q_n de ces lignes (elles en ont une) sans toucher leur statut. Question fermée au § 2. |
| A-5 | fréquence et possibilité : une catégorie ou deux | scindé : (ii) pour Q_n ; (i) pour Q_s | Pour Q_n, même traitement (le contenu de la région n'est pas exigé) : (ii). Pour Q_s, `possibly X` (conjecture) contre `usually X` (typicité) : décider si la suffisante peut exiger X (renforcement) touche Q1 et A-4 : fusion avec A-4. |
| A-6 | modaux de capacité et de permission | (ii) pour Q_n | Défaut : (a) pour Q_n (région haute retirée) avec la limite `modal_de_capacite_ou_possibilite(M)` (b). (c) (liste écrite d'interprétations) déciderait du sens : hors de ce lot. Statut inchangé. |
| A-7 | modalité sous négation | (ii) pour Q_n ; (i) pour le statut | Défaut (a) pour Q_n : région haute + limite `modalite_et_negation(M)`. (b) (`non_prise_en_charge`) change le statut : un retrait conservateur, mais une raison nouvelle sur Q_s, que [D15] ne vise pas ; à décider par l'orchestrateur comme les corrections C1-C13 (décision du 14/12 : « une perte sémantique démontrée »), seulement si une perte est montrée sur Q_s. (c) est exclu (Q_n fausse possible). |
| A-8 | parenthèse ouverte par un marqueur de fréquence (27 lignes) | (ii) **si** D-R0-éq est (ii) ; sinon (i) avec D-R0 | Même nature que F1 du lot 1 : la parenthèse n'est pas lue, Q_s ne change pas, et le contenu est facultatif, donc Q_s ≡ Φ (si le reste est fidèle). « Le principe du 14/12 l'interdit » (étude) est trop large : le 14/12 porte sur les **corrections**, qui ne font que retirer ; le 15/12 ouvre la phase constructive. Hors de SPEC_F5A (qui ne change aucun statut) ; candidat à un composant du lot 1, avec la même mesure. |
| A-9 | statut des parenthèses non classées | (iii) | Fusion avec le n° 3 de `TRI.md` (P3) : [F] § 3.3 fixe le traitement par fonction (le modificateur est exigé). Le nom `facultatif(Texte)` de `pretraiter/3` pour une parenthèse **exigée** est trompeur : le renommer (par exemple `non_classee(Texte)`) est une décision d'ingénierie (ii), sans effet sur les requêtes. SPEC_F5A ne lit jamais `facultatif(_)` comme une marque modale. |
| A-10 | saillance, exemplification, `etc.` | (ii) pour Q_n, en deux degrés | `etc.` devenu atome (`type(_, 'etc.')`, 164 nécessaires en, toutes `partielle`) : une erreur de lecture d'un mot de classe fermée ; on remplace l'atome par ⊤ dans Q_n (affaiblissement sûr) : (ii), dans SPEC_F5A. Les éléments de la liste avant `etc.` et les marqueurs `especially`, `en particulier`, `notamment` : même traitement que F pour Q_n, avec la limite `liste_ouverte` ; (ii) aussi, mais au palier 2 de SPEC_F5A, que l'orchestrateur peut activer à part. |

## 2. Question fermée pour la propriétaire

**Q4 (A-4, avec la partie « suffisante » de A-5).** Une ligne aujourd'hui `non_prise_en_charge` par
`construction_modale(possible)` (316 en, 330 fr) peut-elle recevoir une suffisante qui exige le contenu modalisé
(renforcement), et devenir `compilee` ou `partielle` ?
- (a) Non (statu quo) : abstention totale ; seule sa Q_n peut être corrigée (SPEC_F5A).
- (b) Oui, suffisante renforcée (exige X) et Q_n sans la région : dépend de Q1 (`TRI.md`) ; « possiblement X » lu comme
  exigé ne produit aucune conclusion fausse (X présent est permis par le libellé), au prix du rappel.
- (c) Oui, après une catégorie unique « facultatif » pour fréquence et possibilité, dans Q_s comme dans Q_n.
- Recommandation : (a) jusqu'à Q1 ; puis (b) si Q1 (a).

## 3. Points douteux de l'étude

1. **§ 5.2** : fondement périmé (voir l'en-tête).
2. **Bornes hautes et frontières.** La règle M1 dit que « ~ » n'est jamais franchi ; or, dans `effet_par_ligne.tsv`,
   71 lignes en et 62 fr qui ont « ~ » et une alternative libre retirent des atomes à la borne haute. Exemple : 11B11 en
   « symbols of the Trinity ~ circular and/or triangular forms or arrangements » : la borne haute retire
   `type(symbol)` et `nom(TRINITY)`, alors que l'alternative est dans la partie 2 (le « ~ » est une partie distincte dans
   `libelles_lus.pl`). La borne haute de l'estimateur paraît donc gonflée sur ces lignes ; l'implémentation doit
   respecter les parties.
3. **M2, retrait dans une disjonction.** « Retirer » un atome d'un disjoint, sans plus, renforce la disjonction si le
   disjoint devient vide. Le retrait doit être la substitution par ⊤ suivie de la simplification (SPEC_F5A § 3.4).
   Exemple réel : 11D334 en, `ou([…, et([type(v(e_1_11),'etc.'), type(v(e_1_9),saint)])])`.
4. **`necessaire_vide`.** `necessaire/2` échoue sur une liste vide, et la voie 5 de [IN] rend alors la ligne `invalide` :
   une nécessaire vidée par la règle ne doit pas passer par là ; elle devient `aucune` (format existant ; la sortie
   écrit `necessaire: null`, `sortie_noyau:necessaire/2` l. 327). Les 3-40 en et 5-43 fr lignes vidées sont à mesurer
   pour cet effet.
5. **Codes des genres de l'estimateur.** La colonne `genres` de `effet_par_ligne.tsv` (A, V, L, Q, P, D, O) n'est pas
   décrite dans l'étude, dont le texte emploie F, H, O, A, X, P : la répartition par famille ne se relit pas sans les
   scripts.
