class Log < ApplicationRecord
  belongs_to :user
  belongs_to :parent, class_name: "Log", optional: true
  has_many :children, -> { order(occurred_at: :asc, created_at: :asc) },
           class_name: "Log", foreign_key: :parent_id, dependent: :destroy, inverse_of: :parent

  enum :log_type, { instruction: 0, contradiction: 1 }

  validates :content, presence: true, length: { maximum: 1000 }
  validates :occurred_at, presence: true
  validates :log_type, presence: true
  validate :parent_must_belong_to_same_user

  scope :root_logs, -> { where(parent_id: nil) }
  scope :chronological, -> { order(occurred_at: :asc, created_at: :asc) }
  scope :timeline_threads, -> { root_logs.includes(:children).chronological }

  private

  def parent_must_belong_to_same_user
    return if parent.blank?

    errors.add(:parent_id, "が不正です") if parent.user_id != user_id || parent.contradiction?
  end
end
