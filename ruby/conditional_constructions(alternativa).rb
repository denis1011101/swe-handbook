# Реализуйте функцию get_sentence_tone(), которая принимает строку и определяет тон предложения. Если все символы
# в верхнем регистре, то это вопль — 'scream'. В ином случае — нормальное предложение — 'general'.
#
# Примеры вызова:

get_sentence_tone('Hello') # general
get_sentence_tone('WOW') # scream


=begin
Алгоритм:

  Сгенерируйте строку в верхнем регистре на основе строки-аргумента с помощью метода upcase.
  Сравните её с исходной строкой:
                           Если строки равны, значит строка-аргумент в верхнем регистре.
  В ином случае — строка-аргумент не в верхнем регистре.
=end


  # frozen_string_literal: true

  # BEGIN (write your solution here)
def get_sentence_tone(string)
  if string == string.upcase
    'scream'
  else
  'general'
  end
end
# END
