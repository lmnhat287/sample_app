module UsersHelper
  def gravatar_for(user, size: 80)
    gravatar_id = Digest::MD5.hexdigest(user.email.downcase)
    gravatar_url = "https://secure.gravatar.com/avatar/#{gravatar_id}?s=#{size}"
    image_tag(gravatar_url, alt: user.name, class: 'gravatar img-rounded')
  end

  def render_user_avatars(users)
    users.map do |user|
      link_to(gravatar_for(user, size: 30), user)
    end.join.html_safe
  end
end
