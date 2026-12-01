# frozen_string_literal: true

require 'active_support'
require 'active_support/core_ext/numeric'
require 'active_support/inflector'
require 'fileutils'
require 'erb'
require 'rspec/core'
require 'rspec_pretty_html_reporter/example'
require 'rspec_pretty_html_reporter/helpers'
require 'rspec_pretty_html_reporter/parallel'

class RspecPrettyHtmlReporter < RSpec::Core::Formatters::BaseFormatter
  include Helpers
  include ERB::Util
  DEFAULT_REPORT_PATH = File.join(Bundler.root, 'reports', Time.now.strftime('%Y%m%d-%H%M%S'))
  REPORT_PATH = ENV['REPORT_PATH'] || DEFAULT_REPORT_PATH

  SCREENRECORD_DIR = File.join(REPORT_PATH, 'screenrecords')
  SCREENSHOT_DIR = File.join(REPORT_PATH, 'screenshots')
  RESOURCE_DIR = File.join(REPORT_PATH, 'resources')

  RSpec::Core::Formatters.register self, :example_passed, :example_failed, :example_pending, :example_group_finished

  def initialize(_io_standard_out)
    # The theme decides which stylesheet is copied, so it has to be known before the report directory is built.
    @theme = Helpers.theme(ENV['THEME'])
    prepare_reports_dir
    create_screenshots_dir
    create_screenrecords_dir
    @all_groups = {}
    @group_level = 0
  end

  def example_group_started(_notification)
    if @group_level.zero?
      @example_group = {}
      @examples = []
      @group_example_success_count = 0
      @group_example_failure_count = 0
      @group_example_pending_count = 0
    end

    @group_level += 1
  end

  def example_passed(notification)
    @group_example_success_count += 1
    @examples << Example.new(notification.example)
  end

  def example_failed(notification)
    @group_example_failure_count += 1
    @examples << Example.new(notification.example)
  end

  def example_pending(notification)
    @group_example_pending_count += 1
    @examples << Example.new(notification.example)
  end

  def example_group_finished(notification)
    @group_level -= 1

    if @group_level.zero?
      @filename = reserve_filename("#{REPORT_PATH}/#{notification.group.description.parameterize}.html")

      File.open(@filename, 'w') do |f|
        @passed = @group_example_success_count
        @failed = @group_example_failure_count
        @pending = @group_example_pending_count

        duration_values = @examples.map(&:run_time)

        @title = notification.group.description
        @summary_duration = duration_values.inject(0) { |sum, i| sum + i }.to_fs(:rounded, precision: 5)
        Example.load_spec_comments!(@examples)

        @total_group_examples = @passed + @failed + @pending

        class_map = { passed: 'success', failed: 'danger', pending: 'warning' }
        statuses = @examples.map(&:status)
        @status = if statuses.include?('failed')
                    'failed'
                  else
                    (statuses.include?('passed') ? 'passed' : 'pending')
                  end
        # The overview links to the report file, so the file name is the key. It stays unique across parallel workers.
        @spec_description = File.basename(@filename, '.html')
        @all_groups[@spec_description] = {
          group: notification.group.description,
          examples: @examples.size,
          status: @status,
          klass: class_map[@status.to_sym],
          passed: statuses.select { |s| s == 'passed' },
          failed: statuses.select { |s| s == 'failed' },
          pending: statuses.select { |s| s == 'pending' },
          duration: @summary_duration
        }
        @example_status = @all_groups[@spec_description][:klass]

        template_file = File.read("#{File.dirname(__FILE__)}/../templates/report.erb")

        f.puts ERB.new(template_file).result(binding)
      end
    end
  end

  def close(_notification)
    RspecPrettyHtmlParallel.synchronize(REPORT_PATH) { write_overview }
  end

  private

  def write_overview
    File.open("#{REPORT_PATH}/overview.html", 'w') do |f|
      @overview = RspecPrettyHtmlParallel.worker? ? RspecPrettyHtmlParallel.merge_groups(REPORT_PATH, @all_groups) : @all_groups

      @passed = @overview.values.map { |g| g[:passed].size }.inject(0) { |sum, i| sum + i }
      @failed = @overview.values.map { |g| g[:failed].size }.inject(0) { |sum, i| sum + i }
      @pending = @overview.values.map { |g| g[:pending].size }.inject(0) { |sum, i| sum + i }

      duration_values = @overview.values.map { |e| e[:duration] }
      @total_duration = duration_values.map { |d| d.to_f.round(5) }
      @total_examples = @passed + @failed + @pending
      template_file = File.read("#{File.dirname(__FILE__)}/../templates/overview.erb")
      f.puts ERB.new(template_file).result(binding)
    end
  end

  # A parallel worker empties the report directory only when it is the first worker of a new run.
  def prepare_reports_dir
    RspecPrettyHtmlParallel.synchronize(REPORT_PATH) do
      create_reports_dir unless RspecPrettyHtmlParallel.worker? && RspecPrettyHtmlParallel.current_run?(REPORT_PATH)
    end
  end

  def create_reports_dir
    FileUtils.rm_rf(REPORT_PATH) if File.exist?(REPORT_PATH)
    FileUtils.mkpath(REPORT_PATH)
    copy_resources
    RspecPrettyHtmlParallel.mark_run(REPORT_PATH) if RspecPrettyHtmlParallel.worker?
  end

  # Picks a free file name and creates the file, so a parallel worker cannot pick the same name.
  def reserve_filename(filename)
    RspecPrettyHtmlParallel.synchronize(REPORT_PATH) do
      Helpers.rename_duplicate_filename(filename).tap { |name| FileUtils.touch(name) }
    end
  end

  def create_screenshots_dir
    FileUtils.mkdir_p SCREENSHOT_DIR unless File.exist?(SCREENSHOT_DIR)
  end

  def create_screenrecords_dir
    FileUtils.mkdir_p SCREENRECORD_DIR unless File.exist?(SCREENRECORD_DIR)
  end

  def copy_resources
    FileUtils.cp_r("#{File.dirname(__FILE__)}/../resources", REPORT_PATH)
    prune_unused_themes
  end

  # A report uses one theme, so shipping the other five only inflates the report and the CI artifact.
  def prune_unused_themes
    theme_dir = File.join(RESOURCE_DIR, 'bootstrap-4.0.0-dist', 'themes')
    Dir[File.join(theme_dir, 'bootstrap-theme-*.min.css')].each do |theme_file|
      next if File.basename(theme_file) == "bootstrap-theme-#{@theme}.min.css"

      FileUtils.rm_f(theme_file)
    end
  end
end
