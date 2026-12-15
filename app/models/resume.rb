class Resume < ApplicationRecord
	belongs_to :Admin
	has_one_attached :resume
end
