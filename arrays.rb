# Напишите функцию intersection(), которая находит пересечение двух массивов. Под пересечением понимается новый
# массив, который состоит из элементов, входящих одновременно в оба исходных массива:

intersection([1, 3, 8], [9, 3, 1]); # [1, 3]
intersection([8], [5, 0]) # []

# frozen_string_literal: true

# BEGIN (write your solution here)
def intersection(ar1, ar2)
  ar1.sort!
  ar2.sort!
  excess = ar1 - ar2
  excess_str = excess.join
  excess_int = excess_str.to_i
  ar1.delete(excess_int)

  ar1
end
# END
