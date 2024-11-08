# Реализуйте функцию convert(), которая принимает на вход список строк и применяет к нему следующую цепочку действий:
#
# Список сортируется
# Фильтрация: удаляются строки, не заканчивающиеся на '?'
# Отображение: все строки приводятся к нижнему регистру
# Результат возвращается наружу:

strings = ['wow?', 'One?', 'tWo!', 'THREE']
convert(strings) # ["one?", "wow?"]


# frozen_string_literal: true

# BEGIN (write your solution here)
def convert(strings)
  strings.filter! { |v| v.include? '?' }
  strings.map!(&:downcase)
  strings.sort!
end
# END
