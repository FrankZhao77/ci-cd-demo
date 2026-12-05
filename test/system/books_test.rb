require "application_system_test_case"

class BooksTest < ApplicationSystemTestCase
  test "adding a book from the home page" do
    visit root_url
    click_on "New book"

    fill_in "Title", with: "Working Effectively with Legacy Code"
    fill_in "Author", with: "Michael Feathers"
    click_on "Create Book"

    assert_text "Book was successfully created"
    assert_text "Working Effectively with Legacy Code"
  end
end
