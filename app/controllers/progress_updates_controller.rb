class ProgressUpdatesController < ApplicationController
  def create
    @task = policy_scope(Task).find(params[:task_id])
    authorize @task, :progress?

    old_status = @task.status
    new_status = Task.statuses.key?(params[:status]) ? params[:status] : old_status

    update = @task.progress_updates.new(user: current_user,
                                        note: params[:note].to_s.strip,
                                        from_status: old_status,
                                        to_status: new_status)

    ActiveRecord::Base.transaction do
      update.save!
      @task.update!(status: new_status) if new_status != old_status
    end

    if new_status != old_status
      audit!("task.status_changed", @task,
             metadata: { title: @task.title, from: old_status, to: new_status })
      Notifier.task_status_changed(@task, from: old_status, to: new_status,
                                          actor: current_user, note: update.note)
      redirect_to @task, notice: "Status changed to #{new_status.humanize}."
    else
      audit!("task.progress_added", @task, metadata: { title: @task.title })
      redirect_to @task, notice: "Progress update added."
    end
  rescue ActiveRecord::RecordInvalid => e
    redirect_to task_path(params[:task_id]), alert: e.record.errors.full_messages.to_sentence
  end
end
