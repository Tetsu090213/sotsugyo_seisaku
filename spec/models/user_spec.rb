require "rails_helper"

RSpec.describe User, type: :model do
  describe "バリデーション" do
    it "ニックネーム、メールアドレス、パスワードがあれば有効であること" do
      user = build(:user)
      expect(user).to be_valid
    end

    it "ニックネームが空欄の場合は無効であること" do
      user = build(:user, nickname: "")
      expect(user).to be_invalid
    end

    it "ニックネームが31文字以上の場合は無効であること" do
      user = build(:user, nickname: "a" * 31)
      expect(user).to be_invalid
    end
  end
end
