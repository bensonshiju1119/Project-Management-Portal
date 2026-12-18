class SendEmailJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  def perform(log)
    return unless log.queued? # already handled

    if log.source_missing?
      return log.update!(status: :failed,
                         error_message: "The task or project was deleted before this email was sent.")
    end

    delivery = NotificationMailer.public_send(EmailLog::MAILER_ACTIONS.fetch(log.kind), log)
    delivery.deliver_now

    message = delivery.message
    body    = (message.text_part || message).body.decoded.to_s
    log.update!(status: :sent, sent_at: Time.current, body: body.truncate(20_000), error_message: nil)
  rescue StandardError => e
    log.update!(status: :failed, error_message: "#{e.class}: #{e.message}".truncate(500)) if log&.persisted?
  end
end
