# frozen_string_literal: true

require_relative 'spec_helper'

# The report is opened in a browser and archived as a CI artifact, so anything that comes from a
# spec description has to be escaped rather than written into the page as markup.
RSpec.describe 'report templates' do
  def render(template_name, variables)
    template = File.read(File.join(File.expand_path('../../templates', __dir__), template_name))
    formatter = RspecPrettyHtmlReporter.allocate
    variables.each { |name, value| formatter.instance_variable_set("@#{name}", value) }

    formatter.instance_eval do
      ERB.new(template).result(binding)
    end
  end

  describe 'report.erb' do
    let(:html) do
      render(
        'report.erb',
        title: 'Calculator <script>alert(1)</script>',
        theme: 'yeti',
        passed: 0,
        failed: 0,
        pending: 0,
        examples: [],
        total_group_examples: 0,
        example_status: 'success',
        status: 'passed',
        summary_duration: '0.00000'
      )
    end

    it 'escapes the group description' do
      expect(html).to include('Calculator &lt;script&gt;alert(1)&lt;/script&gt;')
      expect(html).not_to include('<script>alert(1)</script>')
    end
  end

  describe 'overview.erb' do
    let(:html) do
      render(
        'overview.erb',
        theme: 'yeti',
        overview: {
          'Calculator' => { group: 'Calculator <b>bold</b>', duration: '0.00000', pending: [], failed: [],
                            passed: [], klass: 'success', status: 'passed' }
        },
        total_examples: 0,
        total_duration: [0.0],
        passed: 0,
        failed: 0,
        pending: 0
      )
    end

    it 'escapes the group name in the summary table' do
      expect(html).to include('Calculator &lt;b&gt;bold&lt;/b&gt;')
      expect(html).not_to include('Calculator <b>bold</b>')
    end
  end
end
