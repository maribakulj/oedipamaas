# Requêtes et pages consultées sur le web (17/12/2026)

Aucune requête ne contient d'information sur la propriétaire, le projet ou le dépôt : seulement des noms de ressources publiques, de saints, de personnages et de listes de personnages. Aucun nom d'agent ou de client personnel dans les en-têtes (un seul essai d'API avec un nom de client générique, refusé par la limite de débit).

## Recherches (moteur de recherche web, mode standard)
1. `Seven Sleepers of Ephesus Catholic Encyclopedia newadvent.org cathen`
2. `Fourteen Holy Helpers Catholic Encyclopedia newadvent.org cathen list of names`
3. `Iconclass help keys notation 11H(JEROME) names of saints in parentheses explanation`
4. `Lexikon der christlichen Ikonographie Kirschbaum Herder 1968-1976 8 Bände Ikonographie der Heiligen`
5. `Bibliotheca Sanctorum Istituto Giovanni XXIII Pontificia Università Lateranense 1961-1970 13 volumi`
6. `Perseus Digital Library Hesiod Theogony 75-79 Evelyn-White nine Muses names Cleio Euterpe`
7. `Getty ULAN Raphael Raffaello Sanzio Italian painter 1483-1520 vocabularies ulan record`
8. `Plato Protagoras 343a seven sages Thales Pittacus Bias Solon Cleobulus Myson Chilon Perseus`

## Pages ouvertes (liste ; le détail du statut est dans `references_verifiees.tsv`)
- wikidata.org : `Wikidata:Licensing` (lue) ; `w/api.php` (HTTP 429, trois essais, abandonné).
- newadvent.org/cathen : index `index.html`, `f.htm`, `t.htm`, `h.htm`, `j.htm`, `m.htm`, `r.htm`, `s.htm`, `p.htm` (liens) ; articles `05496a`, `08341a`, `15464b`, `09761a`, `08492a`, `08486b`, `08504a`, `11744a`, `08554a`, `14749c`, `07289c`, `12640b`, `13403a`, `09732b`, `09652b`, `09493b`, `11480c` ; un essai d'URL au hasard (`13722a`) a mené à un autre article (« Septuagint Version ») et n'est pas cité.
- catholic.com/encyclopedia/four-crowned-martyrs (lue).
- iconclass.org/help/basics ; forum.iconclass.org/t/list-saints-missing-in-iconclass/148 (lues).
- en.wikipedia.org : `Herodian_dynasty`, `Fourteen_Holy_Helpers`, `Seven_Sages_of_Greece`, `Jerome_of_Prague`, `Saint_Jerome_(disambiguation)`, `Paris_(disambiguation)`, `Jerome_(disambiguation)`, `Mary_(name)`, `John_(given_name)` (les trois dernières peu utiles, non citées).
- perseus.tufts.edu : texte 1999.01.0130 (Théogonie, vers 1-28 ; vers 61 et plus : HTTP 503) ; texte de Platon (HTTP 503).
- theoi.com/Ouranios/Mousai.html ; sourcebooks.fordham.edu/basis/goldenlegend/ ; vatican.va (Nova Vulgata, index et index de l'Ancien Testament) ; getty.edu/research/vocabularies/ulan/500023578 (titre seulement) ; ULAN 500023735 (autre artiste : écarté).

## Reproductibilité
Les résultats de recherche web changent ; les URL ci-dessus et le texte lu sont ceux du 17/12/2026. Les mesures locales (`sources/outils/lancer.sh`) sont, elles, déterministes.
