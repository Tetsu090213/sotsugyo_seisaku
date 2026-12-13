require "rails_helper"

RSpec.describe "指示と矛盾した叱責の記録フロー", type: :system do
  let(:user) { create(:user, nickname: "テスト労働者", email: "worker@example.com", password: "password123") }

  describe "ログイン〜指示ログの作成・編集・削除" do
    it "ログイン後に指示ログを作成・編集・削除できること" do
      # 1. ログイン
      visit new_user_session_path
      fill_in "メールアドレス", with: user.email
      fill_in "パスワード", with: "password123"
      click_button "ログインする"

      expect(page).to have_content("事実記録タイムライン")
      expect(page).to have_content("顧客名やソースコード等の機密情報は伏せて抽象化して記録してください")

      # 2. 最初の指示を新規投稿
      within("#new_log_form") do
        fill_in "指示の内容（事実メモ）", with: "要点だけ3行で今日中に出すよう指示された"
        click_button "指示を記録する"
      end

      expect(page).to have_content("要点だけ3行で今日中に出すよう指示された")
      expect(page).to have_content("全 1 件")

      # 3. 指示ログの編集
      log = user.logs.last
      within("#log_#{log.id}") do
        click_link "編集"
      end

      within("#log_#{log.id}") do
        fill_in "内容", with: "修正後の指示内容メモ"
        click_button "更新する"
      end

      expect(page).to have_content("修正後の指示内容メモ")
      expect(page).not_to have_content("要点だけ3行で今日中に出すよう指示された")

      # 4. 指示ログの削除
      within("#log_#{log.id}") do
        click_button "削除"
      end

      expect(page).not_to have_content("修正後の指示内容メモ")
      expect(page).to have_content("全 0 件")
    end
  end

  describe "矛盾した叱責のツリー紐付け" do
    let!(:parent_log) { create(:log, user: user, content: "最初は3行でまとめろと指示された") }

    it "親指示ログに対して矛盾した叱責を紐付けてツリー表示・個別削除できること" do
      visit new_user_session_path
      fill_in "メールアドレス", with: user.email
      fill_in "パスワード", with: "password123"
      click_button "ログインする"

      # 1. 親ログのフォームを開いて矛盾（叱責）を投稿
      find("#contradiction_details_#{parent_log.id} summary").click
      within("#contradiction_form_#{parent_log.id}") do
        fill_in "矛盾した叱責・指示の内容", with: "なんで中身がスカスカなんだと叱責された"
        click_button "矛盾を記録する"
      end

      # 2. 親ログのツリー領域にぶら下がって表示されること
      within("#contradictions_#{parent_log.id}") do
        expect(page).to have_content("⚡ 矛盾した叱責・指示")
        expect(page).to have_content("なんで中身がスカスカなんだと叱責された")
      end

      # 2.5 親ログを編集・更新しても子ログの記録ボタンや吹き出しが増殖しないこと
      within("#log_#{parent_log.id}") do
        click_link "編集"
      end
      within("#log_#{parent_log.id}") do
        fill_in "内容", with: "最初は3行でまとめろと指示された（編集済み）"
        click_button "更新する"
      end
      expect(page).to have_content("最初は3行でまとめろと指示された（編集済み）")
      expect(page).to have_content("⚡ この指示への矛盾（叱責）を記録", count: 1)

      # 3. 子ログ（矛盾した叱責）のみを個別削除できること
      child_log = parent_log.children.last
      within("#log_#{child_log.id}") do
        click_button "削除"
      end

      expect(page).not_to have_content("なんで中身がスカスカなんだと叱責された")
      expect(page).to have_content("最初は3行でまとめろと指示された")
    end
  end

  describe "CSVダウンロードおよびコピー用整形テキスト出力" do
    let!(:parent_log) { create(:log, user: user, content: "最初の指示テスト") }
    let!(:child_log) { create(:log, :contradiction, user: user, parent: parent_log, content: "矛盾した叱責テスト") }

    it "コピー用テキストが整形されており、CSVファイルをダウンロードできること" do
      visit new_user_session_path
      fill_in "メールアドレス", with: user.email
      fill_in "パスワード", with: "password123"
      click_button "ログインする"

      clipboard_textarea = find("#export_clipboard_source", visible: false)
      expect(clipboard_textarea.value).to include("最初の指示テスト")
      expect(clipboard_textarea.value).to include("矛盾した叱責テスト")

      click_link "📥 CSV出力"
      expect(page.response_headers["Content-Type"]).to include("text/csv")
      expect(page.body).to include("最初の指示テスト")
      expect(page.body).to include("矛盾した叱責テスト")
    end
  end

  describe "TOPページの匿名集計表示" do
    it "全ユーザーの総記録数が数値のみで表示されること" do
      create(:log, user: user)
      create(:log, user: create(:user))

      visit root_path
      expect(page).to have_content("これまでに記録された理不尽・事実の総数：")
      expect(page).to have_content("2 件")
    end
  end

  describe "キーワードおよび指定日時による検索" do
    let!(:old_log) do
      create(:log, user: user, content: "先月の定例会議での指示", occurred_at: Time.zone.parse("2026-11-10 10:00:00"))
    end
    let!(:recent_parent) do
      create(:log, user: user, content: "今月のA社資料の指示", occurred_at: Time.zone.parse("2026-12-10 14:00:00"))
    end
    let!(:recent_child) do
      create(:log, :contradiction, user: user, parent: recent_parent,
                                   content: "数字が足りないと激しく叱責された", occurred_at: Time.zone.parse("2026-12-11 09:00:00"))
    end

    it "キーワード（親・子ログ）と指定日時で絞り込み、クリアで全件表示に戻せること" do
      visit new_user_session_path
      fill_in "メールアドレス", with: user.email
      fill_in "パスワード", with: "password123"
      click_button "ログインする"

      # 1. 子ログのキーワードで検索し、該当スレッドのみ表示されること
      fill_in "キーワード検索", with: "激しく叱責"
      click_button "🔍 検索する"

      expect(page).to have_content("今月のA社資料の指示")
      expect(page).to have_content("数字が足りないと激しく叱責された")
      expect(page).not_to have_content("先月の定例会議での指示")
      expect(page).to have_content("全 1 件")

      # 2. クリアボタンで全件表示に戻ること
      click_link "クリア"
      expect(page).to have_content("先月の定例会議での指示")
      expect(page).to have_content("今月のA社資料の指示")
      expect(page).to have_content("全 2 件")

      # 3. 開始日・終了日で絞り込みできること
      fill_in "開始日", with: "2026-12-01"
      fill_in "終了日", with: "2026-12-31"
      click_button "🔍 検索する"

      expect(page).to have_content("今月のA社資料の指示")
      expect(page).not_to have_content("先月の定例会議での指示")
      expect(page).to have_content("全 1 件")

      # 4. 該当なしのキーワードで0件メッセージが表示されること
      fill_in "キーワード検索", with: "存在しないワード"
      click_button "🔍 検索する"

      expect(page).to have_content("該当する記録が見つかりませんでした")
      expect(page).to have_content("全 0 件")
    end
  end
end
