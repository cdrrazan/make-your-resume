# Drops the PaperTrail versions table. No model ever called
# has_paper_trail, so the table was always empty, and the gem is gone.
class DropVersions < ActiveRecord::Migration[8.1]
  def change
    drop_table :versions do |t|
      t.string :item_type, null: false
      t.integer :item_id, null: false
      t.string :event, null: false
      t.string :whodunnit
      t.text :object
      t.datetime :created_at
      t.index %i[item_type item_id]
    end
  end
end
