def check_bet(result, bet)
  # Проверка формата
  unless result =~ /^\d+:\d+$/ && bet =~ /^\d+:\d+$/
    raise ArgumentError, "Ожидается формат 'X:Y', где X и Y — неотрицательные числа"
  end

  res_home, res_away = result.split(':').map(&:to_i)
  bet_home, bet_away = bet.split(':').map(&:to_i)

  # Проверка на отрицательные числа
  if [res_home, res_away, bet_home, bet_away].any? { |n| n < 0 }
    raise ArgumentError, "Счёт не может быть отрицательным"
  end

  # Полное совпадение
  return 1 if res_home == bet_home && res_away == bet_away

  # Совпадение исхода (победа/ничья/проигрыш)
  res_outcome = res_home <=> res_away
  bet_outcome = bet_home <=> bet_away
  return 0 if res_outcome == bet_outcome

  # Не угадал
  -1
end

# Примеры использования:
puts check_bet("1:1", "0:0") # => 0
puts check_bet("2:1", "2:1") # => 1
puts check_bet("2:1", "0:0") # => -1
puts check_bet("2:1", "1:2") # => -1
puts check_bet("2:2", "3:3") # => 0
# puts check_bet("a:b", "1:1") # => ArgumentError
