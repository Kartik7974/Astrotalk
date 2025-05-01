ActiveAdmin.register User do
  permit_params :name, :email, :gender, :dob, :birth_time, :city, :phone_number

  index do
    selectable_column
    id_column
    column :name
    column :email
    column :gender
    column :dob
    column :birth_time
    column :city
    column :phone_number
    column :created_at
    actions
  end

  filter :name
  filter :email
  filter :gender
  filter :dob
  filter :city
  filter :created_at

    form do |f|
      f.inputs do
        f.input :name
        f.input :email
        f.input :gender, as: :select, collection: User.genders.keys
        f.input :dob, as: :datepicker
        f.input :birth_time, as: :time_picker
        f.input :city
        f.input :phone_number
      end
      f.actions
    end
end
