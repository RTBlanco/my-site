class AddAdminToResumes < ActiveRecord::Migration[8.0]
  def change
    add_reference :resumes, :admin, null: false, foreign_key: true
  end
end
