class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "XaasIO Portal <no-reply@xaasio.example>")
  layout "mailer"
end
