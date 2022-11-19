# Реализуйте функцию reverse(), которая переворачивает строку. Не используйте в своем решении метод строки reverse

reverse 'hexlet' # telxeh
reverse 'basics' # scisab


# frozen_string_literal: true

# BEGIN (write your solution here)
def reverse(word)
  ar = []
  word.each_char do |c|
    ar.prepend c
  end
  ar.join
end
# END
