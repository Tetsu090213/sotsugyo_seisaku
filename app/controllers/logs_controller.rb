class LogsController < ApplicationController
  before_action :set_log, only: %i[edit update destroy]

  def index
    @logs = current_user.logs.root_logs.chronological
    @log = current_user.logs.build(occurred_at: Time.current)
  end

  def create
    @log = current_user.logs.build(log_params)
    @log.log_type = :instruction

    if @log.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to logs_path, notice: "指示を記録しました。" }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("new_log_form", partial: "logs/form", locals: { log: @log }),
                 status: :unprocessable_entity
        end
        format.html do
          @logs = current_user.logs.root_logs.chronological
          flash.now[:alert] = "記録に失敗しました。入力内容を確認してください。"
          render :index, status: :unprocessable_entity
        end
      end
    end
  end

  def edit
  end

  def update
    if @log.update(log_params)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(@log) }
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

  private

  def set_log
    @log = current_user.logs.find(params[:id])
  end

  def log_params
    params.require(:log).permit(:content, :occurred_at)
  end
end
