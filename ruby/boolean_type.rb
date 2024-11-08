# Реализуйте функцию предикат even?, которая проверяет, является ли переданное число чётным. Функция должна возвращать
# true, если число чётное и false, если не чётное. Не используйте встроенные функции для определения четности:

# frozen_string_literal: true

# BEGIN (write your solution here)
def even?(numeric)
  (numeric % 2).zero?
end


even?(5) # false
even?(6) # true


