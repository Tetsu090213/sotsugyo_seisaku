require "csv"

class LogsController < ApplicationController
  before_action :set_log, only: %i[edit update destroy]

  def index
    @logs = current_user.logs.root_logs.includes(:children).chronological
    @log = current_user.logs.build(occurred_at: Time.current)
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
      respond_to do |format|
        format.turbo_stream do
          target_id = @log.parent_id.present? ? "contradiction_form_#{@log.parent_id}" : "new_log_form"
          partial_name = @log.parent_id.present? ? "logs/contradiction_form" : "logs/form"
          render turbo_stream: turbo_stream.replace(target_id, partial: partial_name, locals: { log: @log }),
                 status: :unprocessable_entity
        end
        format.html do
          @logs = current_user.logs.root_logs.includes(:children).chronological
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
        format.turbo_stream do
          if @log.contradiction?
            render turbo_stream: turbo_stream.replace(@log, partial: "logs/contradiction", locals: { contradiction: @log })
          else
            render turbo_stream: turbo_stream.replace("thread_log_#{@log.id}", partial: "logs/log", locals: { log: @log })
          end
        end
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
    logs = current_user.logs.root_logs.includes(:children).chronological
    send_data generate_csv(logs),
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

  def generate_csv(logs)
    bom = "\uFEFF"
    CSV.generate(bom, force_quotes: true) do |csv|
      csv << [ "エピソード番号", "種別", "発生日時", "内容" ]
      logs.each.with_index(1) do |parent_log, index|
        csv << [ index, "最初の指示", parent_log.occurred_at.strftime("%Y/%m/%d %H:%M"), parent_log.content ]
        parent_log.children.each do |child_log|
          csv << [ index, "矛盾した叱責・指示", child_log.occurred_at.strftime("%Y/%m/%d %H:%M"), child_log.content ]
        end
      end
    end
  end
end
