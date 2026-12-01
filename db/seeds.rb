admin = AdminUser.find_by(email: "admin@gmail.com") ||
        AdminUser.find_or_initialize_by(username: "admin")
if admin.username.blank?
  username = "admin"
  suffix = 1
  while AdminUser.where(username: username).where.not(id: admin.id).exists?
    username = "admin-#{suffix}"
    suffix += 1
  end
  admin.username = username
end
admin.assign_attributes(email: "admin@gmail.com", password: "Cherry0601@")
admin.save!
