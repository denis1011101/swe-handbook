# Коллекция данных
data = [
  { "product" => "apple", "price" => 1.2, "quantity" => 10 },
  { "product" => "banana", "price" => 0.5, "quantity" => 20 },
  { "product" => "orange", "price" => 0.8, "quantity" => 15 }
]

# Найти сумму всех значений "price"
total_price_sum = data.reduce(0) { |sum, item| sum + item["price"] }
puts "Total price sum: #{total_price_sum}"

# Найти сумму всех значений "quantity"
total_quantity_sum = data.reduce(0) { |sum, item| sum + item["quantity"] }
puts "Total quantity sum: #{total_quantity_sum}"


total_price_sum = data.rebuce(0) { |sum, item| sum + item["price"] }
puts "sum #{total_price_sum}"
