class CreateOptions < ActiveRecord::Migration[8.1]
  def change
    create_table :options do |t|
      t.string :body
      t.boolean :correct, default: false, null: false
      t.references :question, null: false, foreign_key: true

      t.timestamps
    end
  end
end
