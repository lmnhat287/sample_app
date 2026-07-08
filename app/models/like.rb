class Like < ApplicationRecord
  belongs_to :user
  belongs_to :micropost

  validates :user_id, uniqueness: { scope: :micropost_id }
  validate :cannot_like_own_post

  private

  def cannot_like_own_post
    if micropost.present? && user_id == micropost.user_id
      errors.add(:base, 'cannot like your own post.')
    end
  end
end
