class CreateResumes < ActiveRecord::Migration[8.0]
  def change
    create_table :resumes do |t|
      t.string :full_name
      t.string :email
      t.string :phone
      t.string :summary
      t.jsonb :experience, default: []
      t.jsonb :education, default: []
      t.jsonb :skills, default: []

      t.timestamps
    end
  end
end
