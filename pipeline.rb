# Реализуйте функцию get_men_count_by_year(), которая принимает список пользователей и возвращает объект, где ключ –
# это год рождения, а значение – это количество мужчин, родившихся в этот год.

users = [
  { name: 'Bronn', gender: 'male', birthday: '1973-03-23' },
  { name: 'Reigar', gender: 'male', birthday: '1973-11-03' },
  { name: 'Eiegon', gender: 'male', birthday: '1963-11-03' },
  { name: 'Sansa', gender: 'female', birthday: '2012-11-03' },
  { name: 'Jon', gender: 'male', birthday: '1980-11-03' },
  { name: 'Robb', gender: 'male', birthday: '1980-05-14' },
  { name: 'Tisha', gender: 'female', birthday: '2012-11-03' },
  { name: 'Rick', gender: 'male', birthday: '2012-11-03' },
  { name: 'Joffrey', gender: 'male', birthday: '1999-11-03' },
  { name: 'Edd', gender: 'male', birthday: '1973-11-03' }
]

# get_men_count_by_year(users)
# {
#   '1973' => 3,
#   '1963' => 1,
#   '1980' => 2,
#   '2012' => 1,
#   '1999' => 1
# }

# frozen_string_literal: true

# rubocop:disable Style/EachWithObject
# BEGIN (write your solution here) (write your solution here)
def get_men_count_by_year(users)
  # Create an empty hash to store the counts
  counts = {}

  # Loop through the users
  users.each do |user|
    # Check if the user is male
    if user[:gender] == "male"
      # Get the year of birth
      year = user[:birthday].split("-").first

      # Increment the count for the year
      if counts[year].nil?
        counts[year] = 1
      else
        counts[year] += 1
      end
    end
  end

  # Return the counts hash
  counts
end


puts get_men_count_by_year(users)