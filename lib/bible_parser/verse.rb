class BibleParser
  class Verse
    attr_reader :num, :num_end, :book_id, :book_num, :book_title, :chapter_num, :text

    def initialize(num:, book_id:, book_num:, book_title:, chapter_num:, text:, parser:, num_end: nil)
      @num = num
      @num_end = num_end
      @book_id = book_id
      @book_num = book_num
      @book_title = book_title
      @chapter_num = chapter_num
      @text = text
      @parser = parser
    end

    def inspect
      "<#{to_s}>"
    end

    def to_s
      "#{book_title} #{chapter_num}:#{num}" + (num_end ? "-#{num_end}" : '')
    end


    def book
      Book.new(
        id: book_id,
        num: book_num,
        title: book_title,
        parser: @parser
      )
    end

    def chapter
      Chapter.new(
        book_id: book_id,
        book_num: book_num,
        book_title: book_title,
        num: chapter_num,
        parser: @parser
      )
    end

    def to_h
      data = {
        num:         num,
        book_id:     book_id,
        book_num:    book_num,
        book_title:  book_title,
        chapter_num: chapter_num,
        text:        text
      }
      data[:num_end] = num_end if num_end
      data
    end
  end
end
