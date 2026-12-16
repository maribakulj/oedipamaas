# Règles proposées par l'arbitre A4 (lot 04, vague 2)

Ces règles sont nées au second temps du lot 04. Elles suivent le format du § 5 de GUIDE_ADJUDICATION.md. Le journal
`journal_regles_dev.md` (R-1 à R-18) est figé pendant la vague (O-12) : il n'est pas modifié. L'orchestrateur fusionne
ces propositions au journal entre deux vagues ; c'est lui qui leur donnera un numéro R-n.

**Écart de schéma.** Le schéma `decision_arbitre.schema.json` (decision-arbitre/2) limite les items de `regles` et de
`regles_creees` au motif `^R-[1-9][0-9]*$`. Un identifiant `A4-n` y est donc refusé. Les décisions qui appliquent ces
règles laissent `regles` aux seules règles R-n du journal. Elles citent la règle A4-n dans le `motif`. Le bilan les
compte à part, comme décisions « avec règle » (voir BILAN_ARBITRE.md, § 3).

Seuls des critères effectivement appliqués à une décision sont écrits ici.

## A4-1

- **Énoncé.** Un terme coordonné ne se lit pas toujours sans un complément (ou une tête) que le libellé n'écrit qu'avec
  un autre terme : c'est le cas d'une préposition sans son complément (« avant et après la production »). Ce terme donne :
  - un D13 sur lui-même, avec la précision `tete_elidee` si c'est la tête qui manque, `autre` si c'est le complément ;
  - la restitution (« avant la production et après la production ») ;
  - un Φ qui est la lecture restituée : chaque terme restitué est un type composé dans l'union (5.2).

  Un terme complet par lui-même (« à la religion et au bien-être physique ») ne donne pas de D13 : la portée d'un
  complément commun y est un point de portée (3.11). Le complément commun reste hors de l'étendue du D1 (2.2).
- **Paragraphe complété.** GUIDE_ANNOTATION § 3.11 (reconnaissance de l'ellipse), § 2.2 (D1 sans le complément
  commun), § 5.2 (termes composés d'une union restituée).
- **Motif.** Le 2.2 retire le complément commun de l'étendue du D1, sans dire s'il fait une ellipse. Le 3.11 ne nomme
  que l'élision d'une tête ou d'un modificateur. Les fiches divergeaient :
  - l'une relevait un D13, l'autre non ;
  - l'une écrivait les prépositions comme des propriétés de leur complément, ce que le 5.2 exclut (un complément est
    une relation).

  La restitution donne une écriture représentable, conforme au modèle « armes à manche et d'hast » (45C14).
- **Date et unité d'origine.** 15/12/2026 ; 47F (fr), feuille e4b31cf7.
- **Unités où elle est appliquée.** 47F (fr).
- **État.** `proposee`.

## A4-2

- **Énoncé.** L'objet d'un verbe ou d'un nom d'action de parole est le contenu de la parole. Sont visés notamment
  « annoncer », « annonce », « demander », « ask » (« l'annonce … de la naissance de Samson », « demander le chemin »).
  Ce contenu s'écrit comme un discours rapporté (5.6) :
  - un référent de sorte `concept`, rôle `theme`, de type le contenu ;
  - sans son événement ni ses participants, qui ne comptent pas pour un D2.

  R-7 (l'objet direct en patient) ne s'applique pas à ce contenu.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (discours rapporté), § 5.13 (sorte concept) ; journal R-7, R-13.
- **Motif.** Le 5.6 n'illustre le discours rapporté que par des verbes de dire suivis d'une proposition (« dit de
  prendre garde », « says: … »), et R-13 ne l'étend qu'aux verbes d'ordre à complément infinitif. Les fiches
  divergeaient :
  - l'une écrivait le contenu d'une annonce comme un événement figuré (la naissance, Samson patient), alors que la sœur
    71F315 couvre la naissance figurée ;
  - pour l'objet de « demander », l'une écrivait un patient, l'autre un theme, sur un référent individu.
- **Date et unité d'origine.** 15/12/2026 ; 71F311 (fr), feuille 4b2c07ad.
- **Unités où elle est appliquée.**
  - 71F311 (fr) : le contenu de l'annonce.
  - 46C5131 (fr) : le rôle theme.

  À 46C5131, la sorte `concept` que la règle demande pour le chemin n'est pas appliquée : l'accord des deux fiches
  (sorte individu) est antérieur à la règle, et il n'est pas rouvert (O-10).
- **État.** `proposee`.
