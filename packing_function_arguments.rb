# Реализуйте функцию merge_all(), которая принимает на вход любое количество хешей и сливает (мержит) их в один хеш,
# который возвращается наружу:

hash1 = { key: 'value' }
hash2 = { key2: 'value2' }
hash3 = { key3: 'value3', key: 'new value' }
hash = merge_all(hash1, hash2, hash3)
# { key: 'new value', key2: 'value2', key3: 'value3' }



# Подсказки
# merge()

# frozen_string_literal: true

# BEGIN (write your solution here)
def merge_all(*opt)
  hash = {}
  hash.merge(*opt)
end
# END
