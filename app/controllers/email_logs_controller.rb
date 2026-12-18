class EmailLogsController < ApplicationController
  before_action :set_log, only: %i[show resend]

  def index
    @kind   = EmailLog.kinds.key?(params[:kind]) ? params[:kind] : nil
    @status = EmailLog.statuses.key?(params[:status]) ? params[:status] : nil
    @query  = params[:q].to_s.strip.first(100)

    base   = policy_scope(EmailLog)
    @counts = base.group(:status).count

    logs = base.includes(:sent_by, :project)
    logs = logs.where(kind: @kind)     if @kind
    logs = logs.where(status: @status) if @status
    if @query.present?
      logs = logs.where("email_logs.recipient_email ILIKE :q OR email_logs.subject ILIKE :q",
                        q: "%#{EmailLog.sanitize_sql_like(@query)}%")
    end

    @logs = logs.order(created_at: :desc).limit(200)
  end

  def show
    authorize @log
  end

  def new
    authorize EmailLog
    @subject = @message = ""
    @team_ids = @user_ids = []
    load_form_data
  end

  def create
    authorize EmailLog

    @subject    = params[:subject].to_s.gsub(/[\r\n]+/, " ").strip
    @message    = params[:message].to_s.strip
    @project_id = params[:project_id].presence&.to_i
    @team_ids   = Array(params[:team_ids]).reject(&:blank?).map(&:to_i)
    @user_ids   = Array(params[:user_ids]).reject(&:blank?).map(&:to_i)

    project    = @project_id && policy_scope(Project).find_by(id: @project_id)
    recipients = User.where(id: @user_ids)
                     .or(User.where(id: TeamMembership.where(team_id: @team_ids).select(:user_id)))
                     .to_a

    @errors = []
    @errors << "Choose at least one team or person to send to" if recipients.empty?
    @errors << "Too many recipients (the maximum is 100)"       if recipients.size > 100
    @errors << "Subject can't be blank"                         if @subject.blank?
    @errors << "Subject is too long (maximum 150 characters)"   if @subject.length > 150
    @errors << "Message can't be blank"                         if @message.blank?
    @errors << "Message is too long (maximum 5000 characters)"  if @message.length > 5000
    @errors << "That project was not found"                     if @project_id && project.nil?

    if @errors.any?
      load_form_data
      return render :new, status: :unprocessable_entity
    end

    logs = Notifier.manual(recipients, subject: @subject, message: @message,
                                       actor: current_user, project: project)
    if logs.any?
      audit!("email.manual_sent", logs.first,
             metadata: { subject: @subject, recipients: logs.size, project: project&.name })
    end

    redirect_to email_logs_path, notice: "Email queued for #{helpers.pluralize(logs.size, 'recipient')}."
  end

  def resend
    authorize @log
    @log.update!(status: :queued, error_message: nil)
    Notifier.enqueue(@log)
    redirect_to email_log_path(@log), notice: "The email was queued again."
  end

  def remind
    authorize EmailLog

    begin
      DeadlineReminderJob.perform_later
      redirect_to email_logs_path, notice: "Deadline reminders are being prepared. Refresh in a few seconds."
    rescue StandardError => e
      redirect_to email_logs_path, alert: "Could not start the reminder job: #{e.message}"
    end
  end

  private

  def set_log
    @log = policy_scope(EmailLog).find(params[:id])
  end

  def load_form_data
    @projects = policy_scope(Project).active.order(:name)
    @teams    = Team.includes(:parent).sort_by(&:full_name)
    @users    = User.order(:name, :email)
  end
end
