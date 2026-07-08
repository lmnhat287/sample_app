Relationship.delete_all
Micropost.delete_all
User.delete_all
User.create!(
  name: "Minh Nhat",
  email: "nhat123@example.com",
  password: "password",
  password_confirmation: "password",
  admin: true,
  activated: true,
  activated_at: Time.zone.now
)

User.create!(
  name: "Test User",
  email: "test123@example.com",
  password: "password",
  password_confirmation: "password",
  activated: true,
  activated_at: Time.zone.now
)

User.create!(
  name: "Test User 2",
  email: "test234@example.com",
  password: "password",
  password_confirmation: "password",
  activated: false,
  activated_at: nil
)

50.times do |n|
  name = Faker::Name.name
  email = "example-#{n+1}@railstutorial.org"
  password = "password"
  User.create!(name: name,
              email: email,
              password: password,
              password_confirmation: password,
              activated: true,
              activated_at: Time.zone.now)
end

tester = User.find_by(email: "test123@example.com")
tester.microposts.create!(
  content: "Check out the @tauday site by @mhartl: https://tauday.com",
  created_at: 3.years.ago
)
tester.microposts.create!(
  content: "Sad cats are sad: https://youtu.be/PKffm2uI4dk",
  created_at: 2.hours.ago
)

users = User.order(:created_at).take(6)
20.times do
content = Faker::Lorem.sentence(word_count: 5)
users.each { |user| user.microposts.create!(content: content) }
end

users = User.all
user = users.first
following = users[2..50]
followers = users[3..40]
following.each { |followed| user.follow(followed) }
followers.each { |follower| follower.follow(user) }
