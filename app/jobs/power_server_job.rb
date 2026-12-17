class PowerServerJob < ApplicationJob
  queue_as :default
  discard_on ActiveJob::DeserializationError

  def perform(server, action)
    case action
    when "start"
      return unless server.starting?
      FakeCloudProvider.start(server)
      server.running!
    when "stop"
      return unless server.stopping?
      FakeCloudProvider.stop(server)
      server.stopped!
    end
  end
end