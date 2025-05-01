class CreatePrivacyPolicies < ActiveRecord::Migration[7.2]
  def change
    create_table :privacy_policies do |t|
      t.string :title, null: false
      t.text :content, null: false

      t.timestamps
    end
  end
end
