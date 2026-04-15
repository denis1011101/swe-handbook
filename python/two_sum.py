# Дан массив чисел nums и число target.
# Нужно найти два числа в массиве, сумма которых равна target.
# Вернуть их индексы.

nums = [2, 7, 11, 15]
target = 9

# ответ: [0, 1], потому что nums[0] + nums[1] = 2 + 7 = 9

# Сложность:
# Time: O(n), потому что проходим по массиву один раз.
# Memory: O(n), потому что в худшем случае храним почти все числа в словаре seen.


def two_sum(nums, target):
    seen = {}

    for index, num in enumerate(nums):
        need = target - num

        if need in seen:
            return [seen[need], index]

        seen[num] = index

    return None


print(two_sum(nums, target))
