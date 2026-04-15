package main

import "fmt"

// Дан массив чисел nums и число target.
// Нужно найти два числа в массиве, сумма которых равна target.
// Вернуть их индексы.

// ответ: [0, 1], потому что nums[0] + nums[1] = 2 + 7 = 9

// Сложность:
// Time: O(n), потому что проходим по массиву один раз.
// Memory: O(n), потому что в худшем случае храним почти все числа в seen.

func twoSum(nums []int, target int) []int {
	seen := map[int]int{}

	for index, num := range nums {
		need := target - num

		if seenIndex, ok := seen[need]; ok {
			return []int{seenIndex, index}
		}

		seen[num] = index
	}

	return nil
}

func main() {
	nums := []int{2, 7, 11, 15}
	target := 9

	fmt.Println(twoSum(nums, target))
}
