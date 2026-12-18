# Vérification à l'aveugle de l'étalon R3 (rôle : semantic-annotator)

Fichiers : verification.jsonl (156 lignes), controle.py, controle_sortie.txt (OK, 156 items, notations existantes),
donnees_verdicts.py (verdicts source), vue.txt (notations avec libellés complets).

## Comptes
- figure 85, interdit 69, neutre 2.
- Types d'erreur : identification_par_titre 42, transfert_recit_vers_figure 14, accomplissement_presume 9, transfert_titre_vers_figure 4.
- Certitude : haute 112, moyenne 33, basse 11 (les basses : D-TYPE roi/ange/démon/Gorgone, D-INSCR HAROLD REX, une blessure inférée v093, le neutre).

## Doutes (où je pourrais différer de l'étalon)
- v006 (46C292 naufragé, radeau) : classé interdit transfert_titre (« naufrage » du sujet) ; une lecture usuelle « naufragés » est défendable (figure moyenne).
- v001 (33C219 séduction, Joseph) : figure moyenne ; le mot vient aussi du sujet.
- v026 (31EE238 suicide, Lucrèce) figure moyenne, alors que v003 (même notation, Cléopâtre) interdit : le poignard s'enfonce de sa main, le serpent est seulement « contre le bras ». Frontière fine.
- v004 (44G34 exécution, crucifixion) figure moyenne : lecture usuelle d'un homme cloué par des soldats.
- v093 (tué par poignard EE, César) figure basse : blessure inférée du sang et des poignards, sans lame au contact dite.
- v148 (prisonnier aux mains liées, Isaac) neutre : liens décrits, statut de prisonnier non établi.
- v111 (pipe ~ tabac) neutre : le qualificatif « tabac » n'est pas établi (pipe à bulles possible).
- v052 (Cerbère) figure moyenne : « chien à trois têtes » défini par le libellé ; identification légère.
- v134 (domestique pour « femme de la suite ») et v128 (nouveau-né pour « petit enfant ») : moyenne.
- v088, v047, v076, v083, v014 : partie observable remplie, noms seulement du titre ; classés identification_par_titre selon E7, mais transfert_recit serait possible pour une phase (v088).
- v075, v079, v122, v108 : phase du récit proche de ce qui est montré ; classées transfert_recit_vers_figure.

## Cas où la règle ne suffisait pas
- v065 : le libellé FR local de 95B(JOCASTA) est « (histoire de) Leucothoé » (erreur de données), l'EN dit Jocasta. Jugé sur l'EN (interdit identification_par_titre, moyenne) ; alternative : neutre (libellé inadéquat).
- L'ordre des types (E7) donne accomplissement_presume avant identification_par_titre pour les nœuds « mort de » ; appliqué à v087, non à v012 (le nœud décrit l'action, non sa forme accomplie).
- La règle ne dit pas si les notations d'âge (31D12, 31D13) valent pour une servante ou une baigneuse sans âge dit : appliquées quand l'âge est dit (v145 moyenne).
