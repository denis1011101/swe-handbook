# Напишите функцию average(), считающую среднее арифметическое для всех чисел в диапазоне. Функция должна
# возвращать Float:


average(5, 8) # (5 + 6 + 7 + 8) / 4; 26 / 4; 6.5
average(2, 4) # (2 + 3 + 4) / 3; 9 / 3; 3.0


# frozen_string_literal: true

# BEGIN (write your solution here)
def average(num_one, num_two)
  result = 0
  num_one.upto num_two do |i|
    result += i.to_f
  end
  diap = (num_one..num_two).size

  result / diap
end
# END
