# LANG を補わないターミナル（Herdr など）では pbcopy が日本語をコピーできないため
set -q LANG; or set -gx LANG en_US.UTF-8
