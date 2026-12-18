namespace :deadlines do
  desc "Queue reminder emails for tasks and projects due in 3 days, 1 day or today"
  task send_reminders: :environment do
    DeadlineReminderJob.perform_now
    puts "Deadline reminders queued."
  end
end
