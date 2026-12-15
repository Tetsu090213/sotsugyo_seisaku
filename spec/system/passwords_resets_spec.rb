require "rails_helper"

RSpec.describe "アカウント存在漏洩対策とパスワード再設定", type: :system do
  let!(:user) { create(:user, email: "existing@example.com", password: "password123") }

  describe "新規登録時の重複エラーメッセージ" do
    it "登録済みメールアドレスで再登録しようとした際、存在を推測させないメッセージが表示されること" do
      visit new_user_registration_path
      fill_in "ニックネーム", with: "別ユーザー"
      fill_in "メールアドレス", with: "existing@example.com"
      fill_in "パスワード", with: "password123"
      fill_in "パスワード（確認用）", with: "password123"
      click_button "アカウントを作成する"

      expect(page).to have_content("メールアドレスは使用できません")
      expect(page).not_to have_content("すでに存在します")
    end
  end

  describe "パスワード再設定画面（パラノイアモード）" do
    xit "未登録のメールアドレスを入力しても、登録済みと同じ案内メッセージが表示されること" do
      visit new_user_password_path
      fill_in "メールアドレス", with: "not_registered@example.com"
      click_button "再設定メールを送信する"

      expect(page).to have_content("メールアドレスが登録済みの場合、パスワード再設定用のメールが数分以内に送信されます。")
      expect(page).not_to have_content("見つかりませんでした")
    end
  end
end
