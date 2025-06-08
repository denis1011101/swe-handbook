# #учи.ру #ruby #rails
# Собес на 350к 3 месяца назад.

# 1. задачка на массивы
# arr = [{"a" => 10, "d" => 20, "e" => 30}, {"b" => 10, "k" => 20}, {"c" => 30}]
# # получить массив всех ключей
# # посчитать сумму всех элементов
# 2. чем отличается модуль от класса
# 3. что такое self
# 4. что такое block, proc, lambda, отличия
# 5. разница между include и extend, порядок вызова методов
# 6. добавит ли скорости работы добавление тредов в последовательное обращение по внешним урлам. (Есть массив с урлами, проходим по нему ичом, долбимся в каждый урл, см.картинку).
# 7. задача на left join
# users = [ { id: 1, group_id: 1 },
#  { id: 2, group_id: 2 },
#  { id: 3, group_id: 2 },
#  { id: 4, group_id: 1 },
#  { id: 5, group_id: 4 }
# ]

# groups = [
#  { id: 1, name: 'G1' },
#  { id: 2, name: 'G2' },
#  { id: 3, name: 'G3' }
# ]

# # Написать метод, который подцепит groups[:name] к юзерам
# { id: 1, group_id: 1, name: 'G1'} и т.д.
# 8. определить что за функция
# def whatami(n)
#  return n if n <= 1
#  n * whatami(n - 1)
# end

# Какие проблемы у рекурсии
# 9. Переписать запрос на SQL
# Comment.joins(:author).where(authors: {username: ‘vasya’})
# 10. Переписать то же с подзапросом
# 11. Какие методы для сравнения эффективности этих запросов
# (EXPLAIN, EXPLAIN ANALYZE)
# 12. Сработает ли запрос, если вместо joins будет использован includes
# 13. Как удалить таблицу из базы данных на проде и код, который ее использует.
# 14. Отревьюить кусок контроллера и модели (n+1, сервисные объекты, валидация параметров, сохранение батчами)
# 15. Что происходит, когда вводишь адрес сайта в браузер.
# 16. Структура HTTP запроса
# 17. Для чего используются заголовки
# 18. Как передаются cookies
# 19. Что такое CORS, для чего используется
# 20. Чем HTTP отличается от HTTPS
# 21. Как работает аутентификация, как сервер понимает, что пользователь аутентифицирован (JWT токены, сессии)
# 22. Как рефрешится токен
#
arr = [{"a" => 10, "d" => 20, "e" => 30}, {"b" => 10, "k" => 20}, {"c" => 30}]

puts arr.map(&:keys)
puts arr.map(&:values).flatten.sum

puts arr.map(&:keys)
puts arr.map(&:values).flatten.sum

all_keys = arr.flat_map(&:keys)
puts all_keys

all_values = arr.flat_map(&:values)
puts all_values.sum

total_sum = arr.reduce(0) { |sum, hash| sum + hash.values.sum }
puts total_sum

arr.each do |hash|
  hash.each do |key, value|
    puts key
  end
end

sum = 0
arr.each do |hash|
  hash.each_value do |value|
    sum += value
  end
end
puts sum
