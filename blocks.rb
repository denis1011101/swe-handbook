# Реализуйте функцию show_me_numbers(), которая выводит на экран числа от одного до переданного в функцию
# в обратном порядке:

show_me_numbers(3)
# => 3
# => 2
# => 1

# frozen_string_literal: true

# BEGIN (write your solution here)
def show_me_numbers(numeric)
  numeric.times do
    puts numeric
    numeric -= 1
  end
end
# END
