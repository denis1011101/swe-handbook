# Реализуйте функцию invert_case(), которая меняет в строке регистр каждой буквы на противоположный.

invert_case('Hello, World!'); // hELLO, wORLD!
invert_case('I loVe JS');     // i LOvE js

# Полезные методы:
#
# upcase() – перевод строки в верхний регистр
# downcase() – перевод строки в нижний регистр
# each_char() – обход строки побуквенно

# frozen_string_literal: true

# BEGIN (write your solution here)
def invert_case(string)
  ar = []
  string.each_char do |c|
    ar << if c == c.downcase
            c.upcase
          else
            c.downcase
          end
  end
  ar.join
end
# END
