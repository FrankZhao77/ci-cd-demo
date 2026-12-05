class Book < ApplicationRecord
  validates :title, presence: true

  def display_name
    "#{title} by #{author}"
  end
end
