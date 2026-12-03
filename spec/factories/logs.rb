FactoryBot.define do
  factory :log do
    user { nil }
    parent_id { "" }
    log_type { 1 }
    content { "MyText" }
    occurred_at { "2026-12-04 03:26:27" }
  end
end
