class CreateLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :logs do |t|
      t.references :user, null: false, foreign_key: true
      t.bigint :parent_id
      t.integer :log_type, null: false, default: 0
      t.text :content, null: false
      t.datetime :occurred_at, null: false

      t.timestamps
    end

    add_index :logs, :parent_id
    add_foreign_key :logs, :logs, column: :parent_id
  end
end
