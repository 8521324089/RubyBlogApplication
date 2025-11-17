# app/controllers/api/v1/posts_controller.rb
class Api::V1::PostsController < Api::V1::BaseController
  # No CSRF here – BaseController already skipped it

  before_action :ensure_logged_in, only: [:create, :update, :destroy]
  before_action :set_post,        only: [:show, :update, :destroy]
  before_action :authorize_post!, only: [:update, :destroy]

  # Anyone can see all posts
  def index
    posts = Post.includes(:tags, :comments, :user).order(created_at: :desc)

    render json: posts.as_json(
      only: [:id, :title, :content, :body, :author_name, :created_at, :updated_at],
      include: {
        user:     { only: [:id, :email] },
        tags:     { only: [:id, :name] },
        comments: {
          only:    [:id, :content, :created_at],
          include: {
            user: { only: [:id, :email] }
          }
        }
      }
    )
  end

  # Anyone can see a single post
  def show
    render json: @post.as_json(
      only: [:id, :title, :content, :body, :author_name, :created_at, :updated_at],
      include: {
        user:     { only: [:id, :email] },
        tags:     { only: [:id, :name] },
        comments: {
          only:    [:id, :content, :created_at],
          include: {
            user: { only: [:id, :email] }
          }
        }
      }
    )
  end

  # Authenticated user only (via ensure_logged_in)
  def create
    post = current_user.posts.build(post_params.except(:tag_names))

    # content is NOT NULL in DB, so ensure it's set
    post.content ||= post.body

    # Set author_name (simple default)
    post.author_name ||= current_user.email.split('@').first

    if post.save
      attach_tags(post, post_params[:tag_names])

      render json: post.as_json(
        only: [:id, :title, :content, :body, :author_name, :created_at, :updated_at],
        include: { tags: { only: [:id, :name] } }
      ), status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # Authenticated + authorized (owner) only
  def update
    @post.assign_attributes(post_params.except(:tag_names))

    # Again, make sure content is never NULL
    @post.content ||= @post.body

    if @post.save
      attach_tags(@post, post_params[:tag_names]) if post_params[:tag_names].present?

      render json: @post.as_json(
        only: [:id, :title, :content, :body, :author_name, :created_at, :updated_at],
        include: { tags: { only: [:id, :name] } }
      )
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # Authenticated + authorized (owner) only
  def destroy
    @post.destroy
    head :no_content
  end

  # 🔍 /api/v1/posts/search_filter
  # mirrors your Java searchFilterSort logic
  def search_filter
    keyword   = params[:keyword].to_s.strip
    authors   = Array(params[:authors]).reject(&:blank?)
    tag_names = Array(params[:tag_names]).reject(&:blank?)

    from_date = params[:from_date].presence
    to_date   = params[:to_date].presence

    page     = (params[:page] || 1).to_i
    per_page = (params[:per_page] || 10).to_i

    posts = Post.search_filter_sort(
      keyword: keyword,
      authors: authors,
      tag_names: tag_names,
      from_date: from_date,
      to_date: to_date,
      page: page,
      per_page: per_page
    )

    render json: posts.as_json(
      only: [:id, :title, :body, :content, :author_name, :created_at, :updated_at],
      include: {
        tags: { only: [:id, :name] },
        user: { only: [:id, :email] }
      }
    )
  end

  private

  # ✅ Use JSON 401 instead of Devise redirect
  def ensure_logged_in
    return if current_user

    render json: { error: "Not logged in" }, status: :unauthorized
  end

  def set_post
    @post = Post.find(params[:id])
  end

  # Only allow the post author to update/delete
  def authorize_post!
    return if @post.user_id == current_user&.id

    render json: { error: "Not authorized" }, status: :forbidden
  end

  # Strong params
  def post_params
    params.require(:post).permit(
      :title,
      :body,    # comes from JSON
      :content, # allows client to send content too (optional)
      tag_names: []
    )
  end

  # Create/find tags and associate with the post
  def attach_tags(post, tag_names)
    return if tag_names.blank?

    tags = Array(tag_names).map do |name|
      Tag.find_or_create_by!(name: name.to_s.downcase.strip)
    end

    post.tags = tags.uniq
  end
end
