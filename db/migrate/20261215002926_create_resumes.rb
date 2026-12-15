class CreateResumes < ActiveRecord::Migration[8.0]
  def change
    create_table :resumes do |t|
      t.string :full_name
      t.string :email
      t.string :phone
      t.text :summary
      t.jsonb :experience
      t.text :skills

      t.timestamps
    end
  end
end
