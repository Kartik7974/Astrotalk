ActiveAdmin.register PrivacyPolicy do
  permit_params :title, :content

  index do
    selectable_column
    id_column
    column :title
    column :created_at
    actions
  end

  filter :title
  filter :created_at

  form do |f|
    f.inputs do
      f.input :title
      f.input :content
    end
    f.actions
  end
end
