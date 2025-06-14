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


# отсортировать массив без использования метода sort

mass = [1, 3, 2, 4, 5, 6, 7, 8, 9, 10]

def bubble_sort(array)
  n = array.length
  loop do
    swapped = false
    (n - 1).times do |i|
      if array[i] > array[i + 1]
        array[i], array[i + 1] = array[i + 1], array[i]
        swapped = true
      end
    end
    break unless swapped
  end
  array
end

sorted_mass = bubble_sort(mass)
puts sorted_mass.inspect

# Reverse an array in different programming languages
# Ruby

arr = ['a', 'b', 'c', 'd']
reversed = arr.reverse
puts reversed.inspect  # ["d", "c", "b", "a"]

# with manual reversal

arr = ['a', 'b', 'c', 'd']
reversed = []
(arr.length - 1).downto(0) { |i| reversed << arr[i] }
puts reversed.inspect  # ["d", "c", "b", "a"]

# Python

arr = ['a', 'b', 'c', 'd']
reversed = arr[::-1]
print(reversed)  # ['d', 'c', 'b', 'a']

# with manual reversal

arr = ['a', 'b', 'c', 'd']
reversed = []
for i in range(len(arr) - 1, -1, -1):
    reversed.append(arr[i])
print(reversed)  # ['d', 'c', 'b', 'a']

# JavaScript

let arr = ['a', 'b', 'c', 'd'];
let reversed = arr.reverse();
console.log(reversed); // ['d', 'c', 'b', 'a']

# with manual reversal

let arr = ['a', 'b', 'c', 'd'];
let reversed = [];
for (let i = arr.length - 1; i >= 0; i--) {
  reversed.push(arr[i]);
}
console.log(reversed); // ['d', 'c', 'b', 'a']

# Go

package main

import "fmt"

func reverse(arr []string) []string {
    n := len(arr)
    res := make([]string, n)
    for i, v := range arr {
        res[n-1-i] = v
    }
    return res
}

func main() {
    arr := []string{"a", "b", "c", "d"}
    reversed := reverse(arr)
    fmt.Println(reversed) # [d c b a]
}

# Ruby code to print a word with a border

word = "hello"
border = "#" * (word.length + 4)
puts border
puts "# #{word} #"
puts border

# or

word = "hello"
border = "#" * (word.length + 4)
puts <<FRAME
#{border}
# #{word} #
#{border}
FRAME

#########
# hello #
#########

# python code to print a word with a border

word = "hello"
border = "#" * (len(word) + 4)
print(border)
print(f"# {word} #")
print(border)


# JavaScript code to print a word with a border

let word = "hello";
let border = "#".repeat(word.length + 4);
console.log(border);
console.log(`# ${word} #`);
console.log(border);

# Go code to print a word with a border

package main

import (
    "fmt"
    "strings"
)

func main() {
    word := "hello"
    border := strings.Repeat("#", len(word)+4)
    fmt.Println(border)
    fmt.Printf("# %s #\n", word)
    fmt.Println(border)
}

