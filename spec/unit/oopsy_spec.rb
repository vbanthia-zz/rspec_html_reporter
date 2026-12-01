# frozen_string_literal: true

require_relative 'spec_helper'
require 'tmpdir'

RSpec.describe Oopsy do
  def build_example(exception)
    double('example', exception: exception, metadata: {})
  end

  describe 'when the example has no exception' do
    subject(:oopsy) { described_class.new(build_example(nil), nil) }

    it 'leaves every attribute empty' do
      expect(oopsy.klass).to be_nil
      expect(oopsy.message).to be_nil
      expect(oopsy.explanation).to be_nil
      expect(oopsy.highlighted_source).to be_nil
    end
  end

  describe 'when the example has an exception' do
    let(:exception) { StandardError.new('expected 2 but got 3') }

    subject(:oopsy) { described_class.new(build_example(exception), nil) }

    it 'records the exception class' do
      expect(oopsy.klass).to eq(StandardError)
    end

    it 'renders the message as highlighted HTML' do
      expect(oopsy.explanation).to include('class="highlight"')
      expect(plain_text(oopsy.explanation)).to include('expected 2 but got 3')
    end
  end

  describe '#highlighted_source' do
    around do |example|
      Dir.mktmpdir do |dir|
        @source_file = File.join(dir, 'boom.rb')
        File.write(@source_file, "def boom\n  raise 'kaboom'\nend\n")
        load @source_file
        example.run
      end
    end

    let(:exception) do
      boom
    rescue StandardError => e
      e
    end

    it 'points at the line that raised, from the first line of the backtrace' do
      oopsy = described_class.new(build_example(exception), @source_file)

      expect(plain_text(oopsy.highlighted_source)).to include('--->')
      expect(plain_text(oopsy.highlighted_source)).to include("raise 'kaboom'")
    end
  end
end
