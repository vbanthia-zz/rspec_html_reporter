# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe Example do
  def build_example(description: 'adds numbers', status: :passed, run_time: 0.123456, metadata: {})
    execution_result = double('execution_result', run_time: run_time, status: status)
    double(
      'example',
      example_group: 'Calculator',
      description: description,
      full_description: "Calculator #{description}",
      execution_result: execution_result,
      metadata: { file_path: 'spec/calculator_spec.rb' }.merge(metadata),
      exception: nil
    )
  end

  subject(:example) { described_class.new(build_example) }

  describe '#example_title' do
    it 'joins the group name and the description' do
      expect(example.example_title).to eq('Calculator → adds numbers')
    end

    it 'drops the RSpec ExampleGroups wrapper' do
      rspec_example = build_example
      allow(rspec_example).to receive(:example_group).and_return('RSpec::ExampleGroups::Calculator')

      expect(described_class.new(rspec_example).example_title).to eq('Calculator → adds numbers')
    end
  end

  describe '#run_time' do
    it 'rounds the execution time to five decimal places' do
      expect(example.run_time).to eq(0.12346)
    end
  end

  describe '#duration' do
    it 'formats the execution time for the report' do
      expect(example.duration).to eq('0.12346')
    end
  end

  describe '#klass' do
    it 'maps the status to a badge class' do
      expect(example.klass).to eq('badge-success')
    end

    it 'accepts a different prefix' do
      expect(example.klass('bg-')).to eq('bg-success')
    end
  end

  describe 'the has_* predicates' do
    it 'reports no exception, spec, screenshots or screenrecord by default' do
      expect(example.has_exception?).to be(false)
      expect(example.has_spec?).to be(false)
      expect(example.has_screenshots?).to be(false)
      expect(example.has_screenrecord?).to be(false)
      expect(example.has_failed_screenshot?).to be(false)
    end

    it 'reports the screenshots and screenrecord that are in the metadata' do
      with_media = described_class.new(
        build_example(metadata: { screenshots: ['a.png'], screenrecord: 'a.mp4', failed_screenshot: 'b.png' })
      )

      expect(with_media.has_screenshots?).to be(true)
      expect(with_media.has_screenrecord?).to be(true)
      expect(with_media.has_failed_screenshot?).to be(true)
    end
  end

  describe '#set_spec' do
    it 'highlights the spec as Gherkin and strips the comment marker' do
      example.set_spec("#-> Feature: Addition\n#->   Scenario: two numbers\n")

      expect(example.has_spec?).to be(true)
      expect(example.spec).to include('class="highlight"')
      expect(example.spec).not_to include('#->')
      expect(plain_text(example.spec)).to include('Feature: Addition')
      expect(plain_text(example.spec)).to include('Scenario: two numbers')
    end
  end
end
