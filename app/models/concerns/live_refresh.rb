# Tells open browser pages to refresh after a record changes.
# Never blocks saving: if Redis is down, the failure is only logged.
module LiveRefresh
  extend ActiveSupport::Concern

  included do
    after_commit :broadcast_live_refresh
  end

  private

  def broadcast_live_refresh
    live_refresh_streams.each do |stream|
      Turbo::StreamsChannel.broadcast_refresh_later_to(stream)
    end
  rescue StandardError => e
    Rails.logger.warn("Live refresh skipped: #{e.class}: #{e.message}")
  end

  def live_refresh_streams
    ["status", self]
  end
end
