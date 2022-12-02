# Реализуйте функцию get_words_count_by_lang(), которая считает количество слов в тексте

text = 'php ruby php java javascript go go go'
get_words_count_by_lang text
# {
#   php: 2,
#   ruby: 1,
#   java: 1,
#   javascript: 1,
#   go: 3
# }

# frozen_string_literal: true

# BEGIN (write your solution here)
def get_words_count_by_lang(text)
  word_h = Hash.new 0
  text.split.each { |word| word_h[word.to_s] += 1 }

  word_h
end
# END
