# Реализуйте функцию link_to(), которая генерирует html-ссылки. Функция принимает на вход три параметра:
#
# Текст ссылки
# Сама ссылка
# Хеш с атрибутами (не обязательный)

link_to 'name', '/url'
# <a href="/url">name</a>

link_to 'name', '/url', class: 'link'
# <a href="/url" class="link">name</a>


# frozen_string_literal: true

# BEGIN (write your solution here)
def link_to(text, link, attributes = {})
  if attributes.any?
    attributes_str = attributes.map { |key, value| "#{key}=\"#{value}\"" }.join(' ')
    "<a href=\"#{link}\" #{attributes_str}>#{text}</a>"
  else
    "<a href=\"#{link}\">#{text}</a>"
  end
end
# END
