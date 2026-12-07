FactoryBot.define do
  factory :log do
    association :user
    parent { nil }
    log_type { :instruction }
    content { "A社向け資料は要点だけ3行で今日中に出すよう指示された" }
    occurred_at { Time.current }

    trait :contradiction do
      association :parent, factory: :log
      log_type { :contradiction }
      content { "なんでこんなに中身がスカスカなんだと叱責された" }
    end
  end
end
