require "rails_helper"

RSpec.describe User, type: :model do
  describe "バリデーション" do
    context "正常系" do
      it "ニックネーム、メールアドレス、パスワードがあれば有効であること" do
        user = build(:user)
        expect(user).to be_valid
      end

      it "ニックネームが30文字以内であれば有効であること" do
        user = build(:user, nickname: "a" * 30)
        expect(user).to be_valid
      end
    end

    context "異常系：ニックネーム" do
      it "ニックネームが空欄の場合は無効であること" do
        user = build(:user, nickname: "")
        expect(user).to be_invalid
      end

      it "ニックネームが31文字以上の場合は無効であること" do
        user = build(:user, nickname: "a" * 31)
        expect(user).to be_invalid
      end
    end

    context "異常系：メールアドレス" do
      it "メールアドレスが空欄の場合は無効であること" do
        user = build(:user, email: "")
        expect(user).to be_invalid
      end

      it "重複したメールアドレスの場合は無効であること" do
        create(:user, email: "duplicate@example.com")
        user = build(:user, email: "duplicate@example.com")
        expect(user).to be_invalid
      end

      it "不正な形式のメールアドレスの場合は無効であること" do
        user = build(:user, email: "invalid-email")
        expect(user).to be_invalid
      end
    end

    context "異常系：パスワード" do
      it "パスワードが空欄の場合は無効であること" do
        user = build(:user, password: "", password_confirmation: "")
        expect(user).to be_invalid
      end

      it "パスワードが5文字以下の場合は無効であること" do
        user = build(:user, password: "a" * 5, password_confirmation: "a" * 5)
        expect(user).to be_invalid
      end

      it "パスワードと確認用パスワードが一致しない場合は無効であること" do
        user = build(:user, password: "password123", password_confirmation: "different123")
        expect(user).to be_invalid
      end
    end
  end
end
