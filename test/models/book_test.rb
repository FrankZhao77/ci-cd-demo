require "test_helper"

class BookTest < ActiveSupport::TestCase
  test "is valid with a title" do
    assert Book.new(title: "Refactoring", author: "Martin Fowler").valid?
  end

  test "requires a title" do
    book = Book.new(author: "Anonymous")
    assert_not book.valid?
    assert_includes book.errors[:title], "can't be blank"
  end
end
