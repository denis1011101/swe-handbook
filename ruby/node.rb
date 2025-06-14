class Node
  attr_accessor :value, :left, :right

  def initialize(value)
    @value = value
    @left = nil
    @right = nil
  end
end

# Прямой обход (pre-order)
def preorder(node)
  return if node.nil?
  puts node.value
  preorder(node.left)
  preorder(node.right)
end

# Симметричный обход (in-order)
def inorder(node)
  return if node.nil?
  inorder(node.left)
  puts node.value
  inorder(node.right)
end

# Обратный обход (post-order)
def postorder(node)
  return if node.nil?
  postorder(node.left)
  postorder(node.right)
  puts node.value
end

# Пример дерева:
#     1
#    / \
#   2   3
root = Node.new(1)
root.left = Node.new(2)
root.right = Node.new(3)

puts "Pre-order:"
preorder(root)
puts "In-order:"
inorder(root)
puts "Post-order:"
postorder(root)