require "rails_helper"

RSpec.describe Log, type: :model do
  describe "バリデーション" do
    it "必要な属性が揃っていれば有効であること" do
      log = build(:log)
      expect(log).to be_valid
    end

    it "内容が空欄の場合は無効であること" do
      log = build(:log, content: "")
      expect(log).to be_invalid
    end

    it "内容が1001文字以上の場合は無効であること" do
      log = build(:log, content: "a" * 1001)
      expect(log).to be_invalid
    end

    it "発生日時が空欄の場合は無効であること" do
      log = build(:log, occurred_at: nil)
      expect(log).to be_invalid
    end

    it "他人の指示ログを親ログに指定した場合は無効であること" do
      other_user = create(:user)
      other_log = create(:log, user: other_user)
      log = build(:log, user: create(:user), parent: other_log, log_type: :contradiction)
      expect(log).to be_invalid
    end
  end
end
