% Base miniature des tests de substitution : aucun WordNet (les sens viennent du K de CI). Le module et les prédicats que la
% morphologie consulte (s/6, exc/3) sont déclarés, et vides : oedipamaas:assertions_de_figure/3 charge la morphologie
% (R-P, § 7.5), qui s'indexe sur WordNet au chargement et lève « Unknown procedure » sur une base qui n'en déclare rien.
:- module(wordnet, [s/6, exc/3]).
:- dynamic s/6, exc/3.
