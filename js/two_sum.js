// Дан массив чисел nums и число target.
// Нужно найти два числа в массиве, сумма которых равна target.
// Вернуть их индексы.

const nums = [2, 7, 11, 15];
const target = 9;

// ответ: [0, 1], потому что nums[0] + nums[1] = 2 + 7 = 9

// Сложность:
// Time: O(n), потому что проходим по массиву один раз.
// Memory: O(n), потому что в худшем случае храним почти все числа в seen.

function twoSum(nums, target) {
  const seen = new Map();

  for (let index = 0; index < nums.length; index += 1) {
    const num = nums[index];
    const need = target - num;

    if (seen.has(need)) {
      return [seen.get(need), index];
    }

    seen.set(num, index);
  }

  return null;
}

console.log(twoSum(nums, target));
