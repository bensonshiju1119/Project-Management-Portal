class ProvisionServerJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  retry_on FakeCloudProvider::TemporaryError, wait: 5.seconds, attempts: 3 do |job, error|
    server = job.arguments.first
    server.failed!
    AuditLog.record(action: "server.provision_failed", resource: server,
                    organization: server.organization,
                    metadata: { name: server.name, reason: error.message })
  end

  def perform(server)
    return unless server.pending? || server.provisioning?

    server.provisioning!
    FakeCloudProvider.create(server)
    server.running!
    AuditLog.record(action: "server.provisioned", resource: server,
                    organization: server.organization,
                    metadata: { name: server.name })
  rescue FakeCloudProvider::PermanentError => e
    server.failed!
    AuditLog.record(action: "server.provision_failed", resource: server,
                    organization: server.organization,
                    metadata: { name: server.name, reason: e.message })
  end
end
