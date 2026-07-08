class MicropostsController < ApplicationController
    before_action :logged_in_user, only: %i[ create destroy ]
    before_action :correct_user, only: [:destroy, :edit, :update]

    def create
        @micropost = current_user.microposts.build(micropost_params)
        if @micropost.save
            flash[:success] = 'Micropost created!'
            redirect_to root_url
        else
            @feed_items = current_user.feed.paginate(page: params[:page], per_page: 10)
            render 'static_pages/home'
        end
    end

    def edit
    @micropost = current_user.microposts.find(params[:id])
    end

    def update
    @micropost = current_user.microposts.find(params[:id])
      if @micropost.update(micropost_params.merge(edited: true)) # Ép trạng thái sang true
        flash[:success] = "Bài viết đã được cập nhật!"
        redirect_to root_url
      else
        render 'edit', status: :unprocessable_entity
      end
    end

    def destroy
        @micropost.destroy
        flash[:success] = 'Micropost deleted'
        redirect_back(fallback_location: root_url)
    end

    private
    def micropost_params
        params.require(:micropost).permit(:content, :image)
    end

    def correct_user
        @micropost = current_user.microposts.find_by(id: params[:id])
        redirect_to root_url if @micropost.nil?
    end
end
