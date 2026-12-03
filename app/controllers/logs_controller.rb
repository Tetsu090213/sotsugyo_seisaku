class LogsController < ApplicationController
  def index
    @logs = current_user.logs.root_logs.chronological
    @log = current_user.logs.build(occurred_at: Time.current)
  end

  def create
    @log = current_user.logs.build(log_params)
    @log.log_type = :instruction

    if @log.save
      redirect_to logs_path, notice: "指示を記録しました。"
    else
      @logs = current_user.logs.root_logs.chronological
      flash.now[:alert] = "記録に失敗しました。入力内容を確認してください。"
      render :index, status: :unprocessable_entity
    end
  end

  private

  def log_params
    params.require(:log).permit(:content, :occurred_at)
  end
end
