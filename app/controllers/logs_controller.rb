class LogsController < ApplicationController
  before_action :set_log, only: %i[edit update destroy]

  def index
    @logs = current_user.logs.search_by(
      keyword: params[:keyword],
      start_date: params[:start_date],
      end_date: params[:end_date]
    )
    @log = current_user.logs.build(occurred_at: Time.current)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end


  def create
    @log = current_user.logs.build(log_params)
    @log.log_type = @log.parent_id.present? ? :contradiction : :instruction

    if @log.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to logs_path, notice: "記録しました。" }
      end
    else
      render_create_failure
    end
  end

  def edit
  end

  def update
    if @log.update(log_params)
      respond_to do |format|
        format.turbo_stream { render_update_turbo_stream }
        format.html { redirect_to logs_path, notice: "記録を更新しました。" }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @log.destroy!
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to logs_path, notice: "記録を削除しました。" }
    end
  end

  def export
    logs = current_user.logs.timeline_threads
    send_data LogCsvExporter.call(logs),
              filename: "work_logs_#{Time.current.strftime('%Y%m%d_%H%M')}.csv",
              type: "text/csv; charset=utf-8"
  end

  private

  def set_log
    @log = current_user.logs.find(params[:id])
  end

  def log_params
    params.require(:log).permit(:content, :occurred_at, :parent_id)
  end

  def render_create_failure
    respond_to do |format|
      format.turbo_stream do
        target_id = @log.parent_id.present? ? "contradiction_form_#{@log.parent_id}" : "new_log_form"
        partial_name = @log.parent_id.present? ? "logs/contradiction_form" : "logs/form"
        render turbo_stream: turbo_stream.replace(target_id, partial: partial_name, locals: { log: @log }),
               status: :unprocessable_entity
      end
      format.html do
        @logs = current_user.logs.timeline_threads
        flash.now[:alert] = "記録に失敗しました。入力内容を確認してください。"
        render :index, status: :unprocessable_entity
      end
    end
  end

  def render_update_turbo_stream
    if @log.contradiction?
      render turbo_stream: turbo_stream.replace(@log, partial: "logs/contradiction", locals: { contradiction: @log })
    else
      render turbo_stream: turbo_stream.replace("thread_log_#{@log.id}", partial: "logs/log", locals: { log: @log })
    end
  end
end
