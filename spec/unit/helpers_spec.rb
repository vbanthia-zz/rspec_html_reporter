# frozen_string_literal: true

require_relative 'spec_helper'
require 'tmpdir'

RSpec.describe Helpers do
  describe '.theme' do
    it 'defaults to yeti when no theme is given' do
      expect(described_class.theme(nil)).to eq('yeti')
    end

    it 'accepts a supported theme regardless of case' do
      expect(described_class.theme('Cerulean')).to eq('cerulean')
    end

    it 'falls back to yeti for an unsupported theme' do
      expect(described_class.theme('not-a-theme')).to eq('yeti')
    end
  end

  describe '.rename_duplicate_filename' do
    around do |example|
      Dir.mktmpdir { |dir| @dir = dir; example.run }
    end

    def path(name)
      File.join(@dir, name)
    end

    it 'leaves a filename that does not exist alone' do
      expect(described_class.rename_duplicate_filename(path('group.html'))).to eq(path('group.html'))
    end

    it 'appends a number to a duplicate, keeping the extension' do
      FileUtils.touch(path('group.html'))

      expect(described_class.rename_duplicate_filename(path('group.html'))).to eq(path('group-2.html'))
    end

    it 'numbers past the duplicates that already exist' do
      FileUtils.touch(path('group.html'))
      FileUtils.touch(path('group-2.html'))

      expect(described_class.rename_duplicate_filename(path('group.html'))).to eq(path('group-3.html'))
    end
  end
end
