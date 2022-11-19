# Создайте модуль MyNumber. Реализуйте внутри модуля функцию reverse_int(), которая переворачивает цифры в переданном
# числе (типа Integer) и возвращает новое число.

reverse_int(13) # 31
reverse_int(-123) # -321
reverse_int(8900) # 98


# Полезные методы:
#
# abs() – возвращает модуль числа
# to_s() – преобразование в строку
# to_i() – преобразование в число
# reverse() – переворачивает строку

# frozen_string_literal: true

# BEGIN (write your solution here)
module MyNumber
  def self.reverse_int(integer)
    numeric = integer.to_s
    numeric = numeric.reverse
    if numeric.include? '-'
      numeric = numeric.to_i
      numeric = numeric.to_s
      numeric = "-#{numeric}"
    end
    numeric.to_i
  end
end
# END
