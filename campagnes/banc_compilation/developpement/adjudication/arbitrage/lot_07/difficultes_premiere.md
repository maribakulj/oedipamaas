# Lot 07 : les difficultés de la lecture première (arbitre A7)

Ce fichier porte sur le premier temps seulement (`GUIDE_ADJUDICATION.md`, § 3). J'ai lu les feuilles, le guide v2.1, ses
changements, le schéma, les exemples, les errata E-1 à E-8 et le journal figé R-1 à R-27. Le journal a été vérifié par
son empreinte (sha256 58e44c51…6f7f), qui est conforme.

Les 50 fiches sont dans `premiere/<id>.json`, avec `annotateur` `A7-premiere` et `version_guide` 2.1. Toutes passent
trois contrôles :
- le schéma 2.1, avec jsonschema en Draft 2020-12 ;
- les contrôles croisés du § 10 du guide d'annotation ;
- R-F1.

Le validateur est dans mon brouillon (`arbitre_A7/valider.py`). Il a été éprouvé sur les dix fiches exemplaires, que
toutes il accepte, et sur des contre-épreuves, que toutes il rejette.

Aucune escalade bloquante. Aucune feuille n'est incomplète ou illisible. Aucune clé `cle_nom` n'a été refusée : la seule
clé à « & », HERO & LEANDER, est partagée selon R-2.

## 1. Les unités en difficulté

| id | notation | difficulté | confiance |
|---|---|---|---|
| 96975e2e | 11HH(MYRRHOPHORES)82 (fr) | Le numéral « trois (parfois quatre) » laisse deux lectures : `cardinalite_figuree` ou `epithete_d_un_ensemble`. Je l'ai marquée intrinsèque. « représentées » n'est pas dans la liste du 4.1 : pas de D7. | basse |
| e040a6b9 | 23R32 (fr) | « les 12 dernières heures » : même alternative de précisions. Ce qui l'appuie (l'enfant 23R320, le mot-clé « douze ») n'exclut rien. Je l'ai marquée intrinsèque. | basse |
| 5a6fb55f | 11H(LUKE)52 (fr) | Les deux langues divergent : fr « montrant le portrait à la Madone » (la Madone destinataire), en « showing the portrait of the Madonna » (la Madone sujet du portrait). J'ai gardé les deux rattachements (intrinsèque). C'est peut-être un défaut de ressource, de la nature de E-7 : à examiner. | basse |
| 3899a4f3 | 71Y2(Eccles. 12:11) (en) | Le X du « ~ » est une citation de verset, sans référent figuré. Je l'ai écrit par un `source_texte`, sujet du `theme` ; le guide ne prévoit pas ce cas. | basse |
| 3ca8da33 | 71W64(Job 38:7) (en) | « when the morning stars sang together » : j'ai lu le chant comme figuré, sujet du `theme`, et non comme un simple repère de temps (3.10). | basse |
| ffb91b25 | 71C11443 (en) | Le D1 entre deux verbes n'a pas de fonction dans la liste : je l'ai classé `autre`. Le contenu de l'ordre suit R-13. L'agent de l'ordre n'est pas dit en anglais ; le français dit Pharaon. | basse |
| cb144dae | 71L232 (fr) | « guerre avec la Syrie et avec Israël » : j'ai mis `co_agent` (3.5, « fight with »). La sœur 71L233 dit « contre », ce qui ferait un patient (R-14). « histoire d'Achaz » est écrite selon R-19, aplatie dans l'aspect du « ~ ». | basse |
| 52c090bd, 7d99d003 | 95B(HERO & LEANDER)1, 12H13(VISHNU)1 | « early life » et « première période de la vie » : je les ai classés comme mots de rubrique (« life », « vie »), donc `theme`, et non comme des noms d'état. | moyenne |
| 08ab176f | 47D8(GRINDSTONE) (fr) | Le français dit « des métiers et industries » là où l'anglais et le parent disent « ~ ». J'ai écrit le `theme` du parent. La lecture « relation lex:de, métiers figurés » est écartée par l'autre langue et le parent. | moyenne |
| cc7c5894 | 11F42122 (en) | « throne of Solomon » est un seul type, sans D4 (voir G5). Une branche de la disjonction contient « alone » (L8) : je l'ai jugée `non_representable` (voir G13). | moyenne |
| 26d3ed19 | 94P34 (en) | « the Gorgon's head » est un seul type, sans D4 (G5). La lecture D4, où la Gorgone est figurée, est écartée par l'enfant 94P341. | moyenne |
| 573b5ce4 | 11HH(MARY MAGDALENE)41 (en) | Le D1 a un verbe commun et des compléments communs (« with », « in ») : je l'ai classé `composition_scene`, avec un D2 et un D3. « other companions » n'est pas un D11. La glose « (expulsion from Judea) » est écrite comme un événement sans rôle. | moyenne |
| 8133c8a1 | 11H(PHILIP BENIZZI) (en) | « the Order of the Servites » est une apposition : un seul référent, nom SERVITES et type order, sans D4. « prior general » est décomposé. | moyenne |
| 40f29e85 | 73D351 (en) | J'ai relevé le D2 sur « flagellation by soldiers, Christ » : le Christ n'est le patient de la flagellation que par la phrase apposée. « usually » rend facultatif « tied to a column ». | moyenne |
| fee0a866 | 73F3564 (fr) | L'âme compte comme une figure (D2). La possession écrit `distincts` entre l'âme et Étienne (3.7) ; je n'applique pas R-18 à l'âme. | moyenne |
| 0940f365 | 47H521 (fr) | « sur tissu » est un patient, d'après « painting of cloth » (R-20 par analogie), et non une relation de lieu. | moyenne |
| c2a9c884 | 44B23 (fr) | L'enfant 44B233 « hôtel de ville » n'est couvert par aucune lecture fidèle : je l'ai traité comme un conflit interne à la feuille, sans exclusion (pratique de E-8). | moyenne |
| 658e5fda | 95B(HERO & LEANDER)6 (en) | J'ai écrit un événement par figure du couple, par analogie avec R-5. | moyenne |
| 5baa8222 | 31A4629(ERGOTISM) (fr) | « empoisonnement » est écrit comme le type d'un référent, et non comme un événement : un élément `type` ne peut porter que sur un référent. | moyenne |
| 4c8ff123, ec91069e | 12H13(VISHNU)9, 11I72(MALEFACTORS)7 | « etc. » suit R-23. Pour Visnu, la lecture est `representable_seulement_plus_forte` (R-23) ; pour les Malfaiteurs, elle est non représentable (résidu, exclusion). | moyenne |

## 2. Les critères généraux que j'ai adoptés, que ni le guide ni le journal ne donnent

- **G1. Mots de rubrique.** Un aspect de gabarit qui contient « life » ou « vie » (« early life », « première période de la
  vie ») est un mot de rubrique (4.9), qui donne un `theme`. Ce n'est pas un nom d'état.
- **G2. Générique après un nom relationnel.** Le générique qui reprend X après un nom de possession ou de relation
  (« reliques de la sainte », « descendants … de divinités non-chrétiennes ») ne fait pas de D4. Φ écrit pourtant la
  relation `lex:de` du terme vers X, comme R-24.
- **G3. Citation dans un « ~ ».** Quand le X d'un « ~ » est une citation, sans référent, X s'écrit par un `source_texte`
  (référence telle quelle), qui est le sujet du `theme`.
- **G4. Marquage du theme.** Le `theme` d'un « ~ » se marque avec ses termes, comme une relation (§ 6). Si son sujet est
  une différence, le theme l'est aussi, même quand toutes les sœurs ont « ~ Y ». Le cas de 47D8(PLANE) est différent : le
  sujet y vient du parent.
- **G5. Nom à complément d'un seul objet.** Un nom à complément qui nomme un seul objet, que les mots-clés donnent entier
  (« throne of Solomon », « Gorgon's head »), est un seul type, sans D4. Le guide se contredit sur ce point : le 2.1
  compte « of » ou « 's » suivi d'une figure comme un D4, et la liste des non-déclencheurs exclut ce même nom.
- **G6. « with » dans un groupe participial.** Un « with » qui suit le participe, dans son groupe (« blowing with rounded
  cheeks », « making man with a clod »), est régi par le verbe : il donne un instrument, et pas de D3.
- **G7. « de » qui rend un « ~ ».** Un « de » du libellé français qui rend le « ~ » de l'anglais et du parent s'écrit par
  le `theme`.
- **G8. « / » entre deux déterminants.** « un/des » est un D1 de fonction `autre`, sans effet sur Φ.
- **G9. R-5 étendu.** Un nom d'état singulier dont X est un couple s'écrit par un événement par figure.
- **G10. Glose de scène.** Une glose de nom de scène entre parenthèses (« (expulsion from Judea) ») s'écrit comme un
  événement, sans rôle, à la manière du nom de scène du 4.3.
- **G11. Catégorie de nom d'action.** La catégorie qui est un nom d'action devant « : » (« empoisonnement : ergotisme »)
  donne un référent à deux types.
- **G12. Groupes nommés.** La règle du 5.3 (majuscule dans les deux langues, sans article indéfini) fait des noms de
  « Sainte Famille » et de « Israelites ».
- **G13. Branche hors du langage.** Une disjonction dont une branche est hors du langage (« seul ») est
  `non_representable`, selon la lettre du 7.2. Je n'ai pas étendu R-23 hors de « etc. ».
- **G14. L'âme.** L'âme d'une personne compte comme une figure.
- **G15. Marquage par synonymie analytique.** Je marque non distinctif un élément que le parent dit par un synonyme
  analytique, attesté par le parent de l'autre langue : « combustion » et « burning as process », fr « mode de
  combustion ». Je ne le fais pas pour « make » sous « creation ».
- **G16. Sujets d'un theme.** Les sujets d'un `theme` ne sont que des référents, jamais l'événement.
- **G17. Institution et apposition.** Une institution après un titre (« prior general of the Order ») est une chose : pas
  de D4. « the Order of the Servites » est une apposition.
