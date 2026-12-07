class StaticPagesController < ApplicationController
  skip_before_action :authenticate_user!

  def top
    @total_logs_count = Log.count
  end

  def terms
  end

  def privacy
  end
end
