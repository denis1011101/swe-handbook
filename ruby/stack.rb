class Stack
  def initialize
    @store = []
  end

  def push(item)
    @store << item
  end

  def pop
    @store.pop
  end

  def peek
    @store.last
  end

  def empty?
    @store.empty?
  end
end

# Пример использования:
stack = Stack.new
stack.push(1)
stack.push(2)
puts stack.pop   # => 2
puts stack.peek  # => 1
puts stack.empty? # false
