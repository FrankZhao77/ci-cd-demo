class Book < ApplicationRecord
  validates :title, presence: true

  def display_name
    title + ' by ' + author.to_s   # single quotes = RuboCop offense (Style/StringLiterals)
  end
end