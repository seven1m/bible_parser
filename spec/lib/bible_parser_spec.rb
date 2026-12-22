require_relative '../spec_helper'

describe BibleParser do
  context 'given OSIS identifiers without numeric n attributes' do
    let(:xml) do
      <<~XML
        <osis><osisText><div type="book" osisID="Matt">
          <chapter sID="Matt.1" />
          <verse sID="Matt.1.6" osisID="Matt.1.6" />First.<verse eID="Matt.1.6" />
          <verse osisID="Matt.1.9 Matt.1.10">Combined.</verse>
          <chapter eID="Matt.1" />
        </div></osisText></osis>
      XML
    end

    it 'reads milestone numbers and uses the first reference of a combined verse' do
      verses = BibleParser.new(xml).verses
      expect(verses.map(&:chapter_num)).to eq([1, 1])
      expect(verses.map(&:num)).to eq([6, 9])
      expect(verses.map { |verse| verse.text.strip }).to eq(['First.', 'Combined.'])
    end
  end

  context 'given a USFX formatted file' do
    let(:path) { fixture_path('web.usfx.truncated.xml') }

    subject { BibleParser.new(File.open(path)) }

    describe '#format' do
      it 'returns "USFX"' do
        expect(subject.format).to eq('USFX')
      end
    end

    describe '#books' do
      let(:books) { subject.books }

      it 'returns an array of all books' do
        expect(books.size).to eq(2)
        genesis = books.first
        expect(genesis).to be_a(BibleParser::Book)
        expect(genesis.id).to eq('GEN')
        expect(genesis.title).to eq('Genesis')
        expect(books.to_a.size).to eq(2)
      end

      it 'parses chapters for each book' do
        genesis = books.first
        expect(genesis.chapters.size).to eq(1)
      end
    end

    describe '#each_book' do
      context 'without a block' do
        let(:books) { subject.each_book }

        it 'returns an enumerable of books' do
          expect(books).to be_an(Enumerator)
          genesis = books.first
          expect(genesis).to be_a(BibleParser::Book)
          expect(genesis.id).to eq('GEN')
          expect(books.to_a.size).to eq(2)
        end
      end

      context 'with a block' do
        let(:books) { [] }

        before do
          subject.each_book do |book|
            books << book
          end
        end

        it 'yields to the block for each book' do
          expect(books.size).to eq(2) # only 2 books in our sample
          genesis = books.first
          expect(genesis).to be_a(BibleParser::Book)
          expect(genesis.id).to eq('GEN')
        end
      end
    end

    describe '#verses' do
      let(:verses) { subject.verses }

      it 'preserves combined verse numbers and excludes published verse labels' do
        xml = <<~XML
          <usfx><book id="JHN"><h>John</h><c id="4" />
            <v id="6-8" />First.<vp>7<it>a</it></vp> Second.<f><vp>8</vp>Note.</f> Third.<ve />
            <v id="9" />Next.<ve />
          </book></usfx>
        XML

        bridge, next_verse = BibleParser.new(xml).verses
        expect(bridge.to_h).to include(num: 6, num_end: 8, text: 'First. Second. Third.')
        expect(bridge.to_s).to eq('John 4:6-8')
        expect(next_verse.to_h).not_to have_key(:num_end)
      end

      it 'returns an array of all verses' do
        expect(verses.size).to eq(8) # only 8 verses in our sample
        gen1_1 = verses.first
        expect(gen1_1).to be_a(BibleParser::Verse)
        expect(gen1_1.num).to eq(1)
        expect(gen1_1.chapter_num).to eq(1)
        expect(gen1_1.book_num).to eq(1)
        expect(gen1_1.book_id).to eq('GEN')
      end
    end

    describe '#each_verse' do
      context 'without a block' do
        let(:verses) { subject.each_verse }

        it 'returns an enumerable of verses' do
          expect(verses).to be_an(Enumerable)
          gen1_1 = verses.first
          expect(gen1_1).to be_a(BibleParser::Verse)
          expect(gen1_1.num).to eq(1)
          expect(gen1_1.chapter_num).to eq(1)
          expect(gen1_1.book_num).to eq(1)
          expect(gen1_1.book_id).to eq('GEN')
        end
      end

      context 'with a block' do
        let(:verses) { [] }

        before do
          subject.each_verse do |verse|
            verses << verse
          end
        end

        it 'yields to the block for each verse' do
          expect(verses.size).to eq(8) # only 8 verses in our sample
          gen1_1 = verses.first
          expect(gen1_1).to be_a(BibleParser::Verse)
          expect(gen1_1.num).to eq(1)
          expect(gen1_1.chapter_num).to eq(1)
          expect(gen1_1.book_num).to eq(1)
          expect(gen1_1.book_id).to eq('GEN')
        end
      end
    end
  end

  context 'given a OSIS formatted file' do
    let(:path) { fixture_path('kjv.osis.truncated.xml') }

    subject { BibleParser.new(File.open(path)) }

    describe '#format' do
      it 'returns "OSIS"' do
        expect(subject.format).to eq('OSIS')
      end
    end

    describe '#books' do
      let(:books) { subject.books }

      it 'returns an array of all books' do
        expect(books.size).to eq(3)
        genesis = books.first
        expect(genesis).to be_a(BibleParser::Book)
        expect(genesis.id).to eq('GEN')
        expect(genesis.title).to eq('Genesis')
      end

      it 'parses chapters for each book' do
        genesis = books.first
        expect(genesis.chapters.size).to eq(1)
      end

      it 'returns proper book ids' do
        expect(books.last.id).to eq('JDG')
      end
    end

    describe '#verses' do
      let(:verses) { subject.verses }

      it 'returns an array of all verses' do
        expect(verses.size).to eq(7) # only 7 verses in our sample
        gen1_1 = verses.first
        expect(gen1_1).to be_a(BibleParser::Verse)
        expect(gen1_1.num).to eq(1)
        expect(gen1_1.chapter_num).to eq(1)
        expect(gen1_1.book_num).to eq(1)
        expect(gen1_1.book_id).to eq('GEN')
      end
    end

    context 'given an OSIS file with footnotes' do
      let(:path) { fixture_path('osis.reference.truncated.xml') }

      describe '#verses' do
        let(:verses) { subject.verses }

        it 'returns an array of all verses' do
          expect(verses.size).to eq(10)
        end

        it 'correctly parses a verse' do
          verse = verses[3]
          expect(verse).to be_a(BibleParser::Verse)
          expect(verse.num).to eq(4)
          expect(verse.chapter_num).to eq(1)
          expect(verse.book_num).to eq(1)
          expect(verse.book_id).to eq('1JN')
          expect(verse.text.strip).to eq('We write these things so that our joy may be complete.')
        end
      end
    end
  end

  context 'given an OSIS file with wrapping verse/chapter tags' do
    let(:path) { fixture_path('bul.osis.truncated.xml') }

    subject { BibleParser.new(File.open(path)) }

    describe '#format' do
      it 'returns "OSIS"' do
        expect(subject.format).to eq('OSIS')
      end
    end

    describe '#books' do
      let(:books) { subject.books }

      it 'returns an array of all books' do
        expect(books.size).to eq(3)
        genesis = books.first
        expect(genesis).to be_a(BibleParser::Book)
        expect(genesis.id).to eq('GEN')
        expect(genesis.title).to eq('Gen')
      end

      it 'parses chapters for each book' do
        genesis = books.first
        expect(genesis.chapters.size).to eq(1)
      end

      it 'returns proper book ids' do
        expect(books.last.id).to eq('JDG')
      end
    end

    describe '#verses' do
      let(:verses) { subject.verses }

      it 'returns an array of all verses' do
        expect(verses.size).to eq(7)
        gen1_1 = verses.first
        expect(gen1_1).to be_a(BibleParser::Verse)
        expect(gen1_1.num).to eq(1)
        expect(gen1_1.chapter_num).to eq(1)
        expect(gen1_1.book_num).to eq(1)
        expect(gen1_1.book_id).to eq('GEN')
      end

      it 'correctly parses verse text' do
        verse = verses.first
        expect(verse.text.strip).to eq('В начало Бог създаде небесата и земята.')
      end
    end
  end

  context 'given a `Zefania XML Bible Markup Language` formatted file' do
    let(:path) { fixture_path('nl-statenvertaling.zefania.truncated.xml') }

    subject { BibleParser.new(File.open(path)) }

    describe '#format' do
      it 'returns "ZXBML"' do
        expect(subject.format).to eq('ZXBML')
      end
    end

    describe '#books' do
      let(:books) { subject.books }

      it 'returns an array of all books' do
        expect(books.size).to eq(3)
        genesis = books.first
        expect(genesis).to be_a(BibleParser::Book)
        expect(genesis.id).to eq('GEN')
        expect(genesis.title).to eq('1 Mose')
      end

      it 'parses chapters for each book' do
        genesis = books.first
        expect(genesis.chapters.size).to eq(1)
      end

      it 'returns proper book ids' do
        expect(books.last.id).to eq('JDG')
      end
    end

    describe '#verses' do
      let(:verses) { subject.verses }

      it 'returns an array of all verses' do
        expect(verses.size).to eq(7) # only 7 verses in our sample
        gen1_1 = verses.first
        expect(gen1_1).to be_a(BibleParser::Verse)
        expect(gen1_1.num).to eq(1)
        expect(gen1_1.chapter_num).to eq(1)
        expect(gen1_1.book_num).to eq(1)
        expect(gen1_1.book_id).to eq('GEN')
      end
    end
  end
end
