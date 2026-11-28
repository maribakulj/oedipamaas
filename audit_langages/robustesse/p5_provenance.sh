#!/usr/bin/env bash
# Point 5 : la provenance (ressource, version, identifiant d'origine, ligne/nœud lu) est-elle conservée dans les FAITS compilés ?
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
E=$PILOTE/echantillon/s400
$PY construire $E $WORK/k.tsv; $PY compiler $WORK/k.tsv $E/wn30_ids.txt $WORK/f_py.pl; $PL compiler $WORK/k.tsv $E/wn30_ids.txt $WORK/f_pl.pl
titre "5a : une entrée WOLF et une entrée WoNeF dans k.tsv (provenance complète) puis dans les faits compilés"
for id in 'lex:src:wolf:00009046-a:tempérant' 'lex:src:wonef-f:00030914-r:le plus loin'; do
  echo "  -- E dans k.tsv : [id | lemme | synset | source | localisateur | detail | licence]"
  awk -F'\t' -v id="$id" '$1=="E" && $2==id {print "    " $2 " | " $4 " | " $5 " | " $6 " | " $7 " | " $9 " | " $12}' $WORK/k.tsv
  echo "  -- A correspondant (identifiant d'origine, versions) :"
  syn=$(awk -F'\t' -v id="$id" '$1=="E" && $2==id {print $5 "|" $6}' $WORK/k.tsv); s=${syn%|*}; src=${syn#*|}
  awk -F'\t' -v s="$s" -v src="$src" '$1=="A" && $2=="aln:" src ":" s {print "    " $2 " | de " $3 " " $4 " " $5 " -> " $6 " " $7 " " $8}' $WORK/k.tsv
  echo "  -- faits compilés correspondants (Python = Prolog, termes identiques) :"
  grep -F "\"$id\"" $WORK/f_py.pl | sed 's/^/    /'
done
titre "5b : ce que les faits compilés ne portent PAS"
echo "  k_source/6 : $(grep -c '^k_source' $WORK/f_py.pl) faits :"; grep '^k_source' $WORK/f_py.pl | cut -c1-110 | sed 's/^/    /'
echo "  k_sens/5 : arguments (Categorie, Mot, TypeEntier, EntreeId, Statut) : ni la version, ni la source (sauf à l'extraire de la CHAÎNE EntreeId), ni le localisateur, ni la méthode/sélecteur"
echo "  k_vote/4 : arguments (Mot, TypeEntier, Rang, Familles) : aucune référence aux entrées qui soutiennent le vote"
echo "  Les alignements (A) ne sont pas compilés : l'identifiant d'origine « eng-30-… » n'existe plus dans les faits :"
echo "    occurrences de « eng-30 » dans les faits : $(grep -c 'eng-30' $WORK/f_py.pl) ; de « \"ligne N\" » : $(grep -c '"ligne [0-9]' $WORK/f_py.pl)"
titre "5c : retrouver (version, localisateur) depuis un k_sens exige de ré-analyser la chaîne EntreeId"
swipl -q -g "
  consult('$WORK/f_pl.pl'),
  k_federe:k_sens(_, M, _, Id, _), M == \"tempérant\", !,
  ( sub_string(Id, 0, _, _, \"lex:\"), sub_string(Id, 4, _, 0, R), sub_string(R, B, _, _, \":0000\") -> sub_string(R, 0, B, _, SrcId) ; SrcId = '?' ),
  k_federe:k_source(SrcId, Res, Ver, _, _, _),
  format('    analyse de la chaîne ~q -> source ~q -> ~q ~q ; le numéro de ligne reste irrécupérable~n', [Id, SrcId, Res, Ver])
" -t halt 2>&1 | head -3
titre "5d : « ligne N » est relatif au wolf.tab EXTRAIT (regroupé par synset), pas au fichier d'origine dont l'empreinte est dans S"
echo "  wolf.tab : écrit par extraire_echantillon.py (sorted(choisis & set(wolf)) puis f.writelines) ; commentaires '#' et lignes d'autres relations exclus"
echo "  S.sha256(WOLF)=$(awk -F'\t' '$1=="S" && $2=="src:wolf"{print substr($5,1,12)}' $WORK/k.tsv) (origine) ; sha256(wolf.tab lu)=$(sha256sum <$E/wolf.tab | cut -c1-12), absent de k.tsv : $(grep -c "$(sha256sum <$E/wolf.tab | cut -d' ' -f1)" $WORK/k.tsv) occurrence(s)"
