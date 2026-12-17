class FakeCloudProvider
  class TemporaryError < StandardError; end  # worth retrying
  class PermanentError < StandardError; end  # retrying won't help

  def self.create(server)
    sleep 4
    raise TemporaryError, "provider timeout"                if server.name.start_with?("flaky")
    raise PermanentError, "no capacity in #{server.region}" if server.name.start_with?("fail")
    "i-#{SecureRandom.hex(4)}"
  end

  def self.start(server)
    sleep 2
  end

  def self.stop(server)
    sleep 2
  end
end