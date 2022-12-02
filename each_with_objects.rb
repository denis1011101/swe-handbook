# Реализуйте функцию words_by_letters(), которая разбирает текст и группирует слова по буквам:

sentence = 'hexlet helps people to become developers'
result = words_by_letters(sentence)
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
  sentence.split(' ').each_with_object({}) do |word, acc|
    acc[word[0].to_sym] ||= []
    acc[word[0].to_sym] << word
  end
end
# END
