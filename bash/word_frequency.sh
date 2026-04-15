#!/usr/bin/env bash

# Дан текстовый файл.
# Нужно посчитать, сколько раз встречается каждое слово.
# Результат вывести по убыванию частоты.

# Пример запуска:
# bash bash/word_frequency.sh bash/words.txt

# Сложность:
# Time: O(n log n), потому что sort сортирует слова.
# Memory: зависит от sort и размера входных данных.

set -euo pipefail

input_file="${1:-/dev/stdin}"

tr '[:upper:]' '[:lower:]' < "$input_file" |
  tr -cs '[:alnum:]' '\n' |
  grep -v '^$' |
  sort |
  uniq -c |
  sort -nr
