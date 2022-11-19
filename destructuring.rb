# Реализуйте функцию convert(), которая преобразует переданные на вход данные по примеру:

data = [
  ['ruby', 'dynamic', 'strong'],
  ['js', 'dynamic', 'weak'],
  ['c', 'static', 'weak'],
  ['kotlin', 'static', 'strong']
]
# Удаляет вид типизации (второй элемент в массиве)
result = convert(data)
# [
#   ['ruby', 'strong'],
#   ['js', 'weak'],
#   ['c', 'weak'],
#   ['kotlin', 'strong']
# ]

# frozen_string_literal: true

# BEGIN (write your solution here)
def convert(data)
  data.each do |v|
    v.delete('dynamic')
    v.delete('static')
  end
end
# END
