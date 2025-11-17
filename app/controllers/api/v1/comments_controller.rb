# app/controllers/api/v1/comments_controller.rb
module Api
  module V1
    class CommentsController < Api::V1::BaseController
      # ❌ before_action :authenticate_user!, only: [:create, :update, :destroy]
      # ✅ use your API-style auth:
      before_action :ensure_logged_in, only: [:create, :update, :destroy]

      before_action :set_post, only: [:index, :create]
      before_action :set_comment, only: [:show, :update, :destroy]
      before_action :authorize_comment!, only: [:update, :destroy]

      def index
        comments = @post.comments.includes(:user)
        render json: comments.map { |c| comment_json(c) }, status: :ok
      end

      def show
        render json: comment_json(@comment), status: :ok
      end

      def create
        comment = @post.comments.build(comment_params)
        comment.user = current_user

        # fill author_name (NOT NULL in DB)
        comment.author_name ||= if current_user.respond_to?(:username) && current_user.username.present?
                                  current_user.username
                                else
                                  current_user.email.to_s.split("@").first
                                end

        if comment.save
          render json: comment_json(comment), status: :created
        else
          render json: { errors: comment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @comment.update(comment_params)
          render json: comment_json(@comment), status: :ok
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @comment.destroy
        render json: { message: "Comment deleted successfully" }, status: :ok
      end

      private

      def set_post
        @post = Post.find(params[:post_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Post not found" }, status: :not_found
      end

      def set_comment
        @comment = Comment.includes(:user, :post).find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Comment not found" }, status: :not_found
      end

      def authorize_comment!
        unless @comment.user_id == current_user.id || @comment.post.user_id == current_user.id
          render json: { error: "You are not authorized to modify this comment" }, status: :forbidden
        end
      end

      def comment_params
        params.require(:comment).permit(:body)
      end

      def comment_json(comment)
        {
          id: comment.id,
          body: comment.body,
          author_name: comment.author_name,
          post_id: comment.post_id,
          user_id: comment.user_id,
          created_at: comment.created_at,
          updated_at: comment.updated_at
        }
      end
    end
  end
end
