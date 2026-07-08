class UsersController < ApplicationController
  before_action :logged_in_user, only: %i[ index edit update destroy following followers ]
  before_action :correct_user, only: %i[ edit update ]
  before_action :admin_user, only:  %i[ destroy toggle_status ]

  def new
    @user = User.new
  end

  def index
    if params[:search].present?
      @users = User.where("name LIKE ?", "%#{params[:search]}%").order(:id).paginate(page: params[:page], per_page: 15)
    else
      @users = User.paginate(page: params[:page])
    end
  end

  def show
    @user = User.find(params[:id])
    @microposts = @user.microposts.paginate(page: params[:page], per_page: 10)
    redirect_to root_url and return if not @user.activated?
  end

  def create
    @user = User.new(user_params)
    if @user.save
      @user.send_activation_email
      flash[:info] = 'Please check your email to activate your account.'
      redirect_to root_url
    else
      render :new
    end
  end

  def edit
    @user = User.find(params[:id])
  end

  def update
    @user = User.find(params[:id])
    if @user.update(user_params)
      flash[:success] = 'Profile updated'
      redirect_to @user
    else
      render :edit
    end
  end

  def destroy
    User.find(params[:id]).destroy
    flash[:success] = 'User deleted'
    redirect_to users_url
  end

  def following
    @title = 'Following'
    @user = User.find(params[:id])
    @users = @user.following.paginate(page: params[:page], per_page: 10)
    render :show_follow
  end

  def followers
    @title = 'Followers'
    @user = User.find(params[:id])
    @users = @user.followers.paginate(page: params[:page], per_page: 10)
    render :show_follow
  end

  def toggle_status
    @user = User.find(params[:id])
    @user.toggle!(:activated)
    status = @user.activated? ? "kích hoạt" : "vô hiệu hóa"
    flash[:success] = "Đã #{status} tài khoản của #{@user.name}!"
    redirect_back(fallback_location: user_url)
  end

  private

    def user_params
      params.require(:user).permit(:name, :email, :password, :password_confirmation)
    end

    def correct_user
      @user = User.find(params[:id])
      redirect_to(root_url) if not current_user?(@user)
    end

    def admin_user
      redirect_to(root_url) if not current_user.admin?
    end
end
