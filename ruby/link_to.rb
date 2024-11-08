=begin
Реализуйте функцию link_to(), которая генерирует html-ссылки. Функция принимает на вход три параметра:
- Текст ссылки
- Сама ссылка
- Хеш с атрибутами (не обязательный)
=end

def link_to(text, link, attributes = {})
  attributes_str = attributes.each { |key, value| "#{key}=\"#{value}\"" }.join(' ')
  "<a href=\"#{link}\" #{attributes_str}>#{text}</a>"
end

puts link_to 'name', '/url'
# <a href="/url">name</a>

puts link_to 'name', '/url', class: 'link'
# <a href="/url" class="link">name</a>
