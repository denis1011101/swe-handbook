# Реализуйте функцию words_by_letters(), которая разбирает текст и группирует слова по буквам:


# {
#   b: ['become'],
#   d: ['developers'],
#   t: ['to'],
#   h: ['hexlet', 'helps'],
#   p: ['people']
# }

# frozen_string_literal: true
# BEGIN (write your solution here)
def words_by_letters(sentence)
  result = sentence.split.each_with_object({}) do |word, acc|
    acc[word[0].to_sym] ||= []
    acc[word[0].to_sym] << word
  end
  result.sort_by(&:first).to_h
end
# END

sentence = 'hexlet helps people to become developers'
p result = words_by_letters(sentence)