# Retours des annotateurs du pilote (v1 du guide), rapportés par l'orchestrateur, 15/12

Ce sont les difficultés signalées par les deux annotateurs, A et B, chacun de son côté. Elles sont reprises de leurs
rapports, regroupées et sans jugement. Les unités sont désignées par (notation).

**Schéma**
- Aucun champ ne porte l'`id` de la feuille : `additionalProperties` est à false, et `unite` ne contient que notation et
  langue. A et B l'ont tous deux relevé.
- Le choix entre deux précisions d'une même fonction n'est pas codable, car `choix` ne porte que sur les fonctions.
  C'est le cas du numéral : `cardinalite_figuree` ou `epithete_d_un_ensemble` (71F53221, 91B3). A et B l'ont relevé.
- Un « ~ » et un « : » dans le même libellé demandent deux constructions, mais une seule précision par construction est
  permise : 47D8(PLANE), relevé par A.

**Constructions sans fonction**
- Le préfixe « (story of) » / « (histoire de) » et le tiret « - » des libellés de subdivision : 95A(PHAON)6,
  98B(HYPERIDES)68, 98B(CATILINE)69, 11I62(JESUS SIRACH)5, 11HH(PETRONILLA)84, 11H(MACARIUS)84, 96A347,
  98C(MESSALINA)3 (A et B). Un aspect qui suit le tiret se lit-il comme un thème ou comme un événement ?
- Les épithètes coordonnées d'un même individu, « vierge et martyre », « martyr / archbishop » : 11HH(PETRONILLA)84,
  11H(THOMAS BECKET) (A et B).
- « of » / « de » suivi d'une chose ou d'un lieu (partie-tout, siège, origine) : 11Q7131(DOME), 25GG211, 11H(JEROME)51,
  11H(REMIGIUS), 11H(THOMAS BECKET), 11H(MACARIUS)84, 91A21 (A et B). Le § 3.7 ne couvre que « of » + personne.
- Le nom d'action avec « of » + personne : faut-il le lire en 3.5 ou en 3.7 ? Le rôle est laissé au choix libre :
  98B(HYPERIDES)68, 98B(CATILINE)69 (A).
- Le point-virgule : 48A7 (A).
- Le discours rapporté (73F212331), la relation temporelle « avant » (71E337), un nom de scène suivi de « : » et d'une
  description (73E74), « X and variants » (43C7123), les titres d'œuvre qui contiennent « et » (84(THE BEAUTY AND THE
  BEAST)), un cadre locatif sans verbe (41CC520), le préfixe « non- » (12B64), une modalité comme « on peut apposer le
  NOM » (98C(MESSALINA)3), un composé lexicalisé ou décomposable (41C317) (A et B).

**Règles imprécises**
- **Identité non dite.** Un nom propre suivi d'un générique (« person from classical history », « du saint ») :
  faut-il écrire un `meme`, est-ce intrinsèque ou une coréférence admise ? (A et B, mêmes unités que plus haut.)
- **« possible attributes: » / « attributs possibles : ».** La catégorie entre-t-elle dans Φ ? La liste est-elle
  facultative ? Il manque une précision « liste facultative » (A et B, tous les 11H).
- **« ~ ».** Le guide dit « Y comme condition de X si le libellé le permet, sinon `theme` » sans dire quand le libellé
  le permet. Avec un tilde partagé par le parent et toutes les sœurs, la lecture devient `non_representable` pour un
  élément non distinctif : 47D8(PLANE), 12B64, 44B51, 12A5211, 91A21, 71H711 (A et B).
- **Lettres doublées et deux parents.** Le § 6 suppose un seul parent, et le sens de « CC », « GG », « AA » n'est pas
  dit : 41CC520, 44GG522, 31AA2623, 25GG211 (A et B). Le cas d'une seule sœur ou d'aucune sœur pose la même question :
  11H(HOMOBONUS)411, 71E431, 12A5211 (A).
- **Une notation à nom sans suffixe, dont le libellé est celui du parent** : 25G3(PEAR-TREE) (A et B).
- **Deux fonctions qui donnent le même Φ** (synonymes ou énumération) : faut-il garder toutes les lectures ? (B :
  41A722, 31D172, 47D8(PLANE).)
- **`designation_d_episode` étendue** à une rubrique de paraboles (73C881) et aux « love-affairs of Laius »
  (95A(LAIUS)22) (B).
- **Clés de nom.** Le guide ne dit rien de « Mithra(s) » ; en français, la clé vient du libellé (A et B).

**Limites du langage rencontrées** : pas de rôle de résultat (97I), pas de rôle comitatif (71C317, 71C1112 : Q est plus
forte et met le compagnon en agent).
