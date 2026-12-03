class Log < ApplicationRecord
  belongs_to :user
  belongs_to :parent, class_name: "Log", optional: true
  has_many :children, class_name: "Log", foreign_key: :parent_id, dependent: :destroy

  enum :log_type, { instruction: 0, contradiction: 1 }

  validates :content, presence: true, length: { maximum: 1000 }
  validates :occurred_at, presence: true
  validates :log_type, presence: true

  scope :root_logs, -> { where(parent_id: nil) }
  scope :chronological, -> { order(occurred_at: :asc, created_at: :asc) }
end
