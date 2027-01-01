#!/bin/sh
# Дублирует бинды tmux для раскладки «Русская – ПК»: на каждую клавишу
# с латинским биндом вешается та же команда для кириллической буквы на той же
# физической клавише (ь → m, Р → H, ж → ; и т.д.).
# Option/Ctrl-комбинации сюда не входят — их переводит WezTerm (phys:-бинды).

# Пары «кириллица латиница»; латиница в том виде, как её печатает list-keys.
pairs='
й q  ц w  у e  к r  е t  н y  г u  ш i  щ o  з p  х [  ъ ]
ф a  ы s  в d  а f  п g  р h  о j  л k  д l  ж \;  э '\''
я z  ч x  с c  м v  и b  т n  ь m  б ,  ю .  ё `
Й Q  Ц W  У E  К R  Е T  Н Y  Г U  Ш I  Щ O  З P  Х \{  Ъ \}
Ф A  Ы S  В D  А F  П G  Р H  О J  Л K  Д L  Ж :  Э \"
Я Z  Ч X  С C  М V  И B  Т N  Ь M  Б <  Ю >  Ё \~
'

for table in prefix copy-mode-vi; do
  tmux list-keys -T "$table"
done | PAIRS="$pairs" awk '
  BEGIN {
    s = ENVIRON["PAIRS"]; gsub(/^[ \n]+|[ \n]+$/, "", s)
    n = split(s, p, /[ \n]+/); for (i = 1; i < n; i += 2) cyr[p[i+1]] = p[i]
  }
  match($0, /^bind-key +(-r +)?-T +[^ ]+ +/) {
    head = substr($0, 1, RLENGTH); rest = substr($0, RLENGTH + 1)
    key = rest; sub(/ .*/, "", key)
    if (key in cyr) print head cyr[key] substr(rest, length(key) + 1)
  }
' | tmux source-file -
