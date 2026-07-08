module SessionsHelper
  def log_in(user)
    session[:user_id] = user.id
  end

  def remember(user)
    user.remember
    cookies.permanent.encrypted[:user_id] = user.id
    cookies.permanent[:remember_token] = user.remember_token
  end

  # Returns the user corresponding to the remember token cookie.
  def current_user
    user_id = nil
    return @current_user if @current_user

    return @current_user = find_user_from_session(user_id) if (user_id = session[:user_id])

    @current_user = find_user_from_cookies(user_id) if (user_id = cookies.encrypted[:user_id])
  end

  def current_user?(user)
    user && user == current_user
  end

  def logged_in?
    !current_user.nil?
  end

  def forget(user)
    user.forget
    [ :user_id, :remember_token ].each { |key| cookies.delete(key) }
  end

  def log_out
    forget(current_user)
    session.delete(:user_id)
    @current_user = nil
  end

  # Redirects to stored location (or to the default)
  def redirect_back_or(default)
    redirect_to(session[:forwarding_url] || default)
    session.delete(:forwarding_url)
  end

  # Stores the URL trying to be accessed
  def store_location
    session[:forwarding_url] = request.original_url if request.get?
  end

  private

    def find_user_from_session(user_id)
      User.find_by(id: user_id)
    end

    def find_user_from_cookies(user_id)
      user = User.find_by(id: user_id)
      return if not user&.authenticated?(:remember, cookies[:remember_token])
      log_in user
      user
    end
end
