class User < ApplicationRecord
    enum :gender, { male: 0, female: 1, other: 2 }

    validates :name, presence: true, length: { maximum: 100 }
    validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
    validates :phone_number, presence: true, uniqueness: true, length: { minimum: 10, maximum: 15 }
    validates :dob, presence: true
    validates :city, presence: true
    validates :gender, presence: true


    validates :birth_time, presence: true

    
    def self.ransackable_attributes(auth_object = nil)
        ["birth_time", "city", "created_at", "dob", "email", "gender", "id", "name", "phone_number", "updated_at"]
      end
      
end
