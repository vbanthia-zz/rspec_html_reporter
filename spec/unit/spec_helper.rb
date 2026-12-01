# frozen_string_literal: true

require 'cgi'

require 'rspec'
require 'rspec_pretty_html_reporter'

module SpecHelpers
  # Rouge wraps every token in a span, so assertions on visible text have to go through the tags.
  def plain_text(html)
    CGI.unescapeHTML(html.gsub(/<[^>]+>/, ''))
  end
end

RSpec.configure do |config|
  config.include SpecHelpers
end
