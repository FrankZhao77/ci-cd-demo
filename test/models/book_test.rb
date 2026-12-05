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

  test "display name includes the author" do
    book = Book.new(title: "Clean Code", author: "Robert C. Martin")
    assert_equal "Clean Code, by Robert C. Martin", book.display_name
  end
  
end
