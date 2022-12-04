# Иногда в программировании возникает задача поиска разницы между двумя наборами данных, такими как объекты.
# Например, при поиске различий в json-файлах. Для этого даже существуют специальные сервисы,
# например, http://www.jsondiff.com/ (попробуйте нажать на ссылку sample data и кнопку Compare).
#
# Реализуйте функцию gen_diff(), которая сравнивает два объекта и возвращает результат сравнения в виде объекта.
# Ключами результирующего объекта будут все ключи из двух входящих объектов, а значением — строка с описанием отличий:
# added, deleted, changed или unchanged.
#
# Возможные значения:
#
# added — ключ отсутствовал в первом объекте, но был добавлен во второй
# deleted — ключ был в первом объекте, но отсутствует во втором
# changed — ключ присутствовал и в первом, и во втором объектах, но значения отличаются
# unchanged — ключ присутствовал с одинаковыми значениями и в первом, и во втором объектах


# {
#   one: 'deleted',
#   two: 'changed',
#   four: 'unchanged',
#   zero: 'added'
# }

def gen_diff(obj1, obj2)
  # Create an empty result object
  result = {}

  # Get the keys from both objects
  keys1 = obj1.keys
  keys2 = obj2.keys

  # Merge the keys from both objects
  keys = keys1 | keys2

  # Loop through the keys
  keys.each do |key|
    # Check if the key is in both objects
    if keys1.include?(key) && keys2.include?(key)
      # Check if the values are the same
      if obj1[key] == obj2[key]
        result[key] = "unchanged"
      else
        result[key] = "changed"
      end
    elsif keys1.include?(key)
      # The key is only in obj1
      result[key] = "deleted"
    else
      # The key is only in obj2
      result[key] = "added"
    end
  end

  # Return the result object
  result
end


puts gen_diff(
     { one: 'eon', two: 'two', four: true },
     { two: 'own', zero: 4, four: true }
   )