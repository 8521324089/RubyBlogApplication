module Api
  module V1
    class TagsController < ApplicationController
      # all public

      # GET /api/v1/tags
      def index
        tags = Tag.order(:name)
        render json: tags.map { |t| { id: t.id, name: t.name } }, status: :ok
      end

      # GET /api/v1/tags/:id
      def show
        tag = Tag.find(params[:id])
        render json: { id: tag.id, name: tag.name }, status: :ok
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Tag not found" }, status: :not_found
      end

      # GET /api/v1/tags/:id/posts
      def posts
        tag = Tag.find(params[:id])
        posts = tag.posts.includes(:user, :tags).order(created_at: :desc)

        render json: posts.map { |p| post_json(p) }, status: :ok
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Tag not found" }, status: :not_found
      end

      private

      def post_json(post)
        {
          id: post.id,
          title: post.title,
          body: post.body,
          author_name: post.user.email,
          created_at: post.created_at,
          updated_at: post.updated_at,
          tags: post.tags.map { |t| { id: t.id, name: t.name } }
        }
      end
    end
  end
end
