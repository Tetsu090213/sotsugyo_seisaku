require "csv"

class LogCsvExporter
  HEADERS = [ "エピソード番号", "種別", "発生日時", "内容" ].freeze
  BOM = "\uFEFF".freeze

  def self.call(logs)
    new(logs).call
  end

  def initialize(logs)
    @logs = logs
  end

  def call
    CSV.generate(BOM.dup, force_quotes: true) do |csv|
      csv << HEADERS
      @logs.each.with_index(1) do |parent_log, index|
        append_log_rows(csv, parent_log, index)
      end
    end
  end

  private

  def append_log_rows(csv, parent_log, index)
    csv << [ index, "最初の指示", format_time(parent_log.occurred_at), parent_log.content ]
    parent_log.children.each do |child_log|
      csv << [ index, "矛盾した叱責・指示", format_time(child_log.occurred_at), child_log.content ]
    end
  end

  def format_time(time)
    time.strftime("%Y/%m/%d %H:%M")
  end
end
