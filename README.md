# RubyBlogApplication

This is a Ruby on Rails style blog application skeleton that mirrors a typical RESTful blog API:

- Ruby on Rails 8 style structure
- PostgreSQL as the database
- Resources:
  - `User` (author)
  - `Post`
  - `Comment`

⚠️ **How to use this template**

1. On your machine, generate a fresh Rails app (Rails 8) with Postgres:

   ```bash
   rails new RubyBlogApplication --database=postgresql
   ```

2. Replace the generated `app/`, `config/routes.rb`, and `db/migrate` with the ones from this ZIP.
3. Update `config/database.yml` in your local project with your PostgreSQL username/password.
4. Run:

   ```bash
   bundle install
   rails db:create
   rails db:migrate
   rails s
   ```

5. Open `http://localhost:3000`.

The routes are fully RESTful; see **Endpoints** at the bottom of this file.

## REST Endpoints

### HTML (standard Rails views)

- `GET /`  
  - Controller: `HomeController#index`  
  - Description: Home page showing welcome message and the latest posts.

- `GET /posts`  
  - Controller: `PostsController#index`  
  - Description: List all posts.

- `GET /posts/new`  
  - Controller: `PostsController#new`  
  - Description: Show form to create a new post.

- `POST /posts`  
  - Controller: `PostsController#create`  
  - Params: `post[title]`, `post[content]`, optional `post[author_name]`  
  - Description: Create a new post and redirect to its show page.

- `GET /posts/:id`  
  - Controller: `PostsController#show`  
  - Description: Show a single post and its comments.

- `GET /posts/:id/edit`  
  - Controller: `PostsController#edit`  
  - Description: Show form to edit a post.

- `PATCH /posts/:id`  
  - Controller: `PostsController#update`  
  - Params: same as `create`  
  - Description: Update an existing post.

- `DELETE /posts/:id`  
  - Controller: `PostsController#destroy`  
  - Description: Delete a post.

- `POST /posts/:post_id/comments`  
  - Controller: `CommentsController#create`  
  - Params: `comment[author_name]`, `comment[body]`  
  - Description: Create a new comment for a given post.

- `DELETE /posts/:post_id/comments/:id`  
  - Controller: `CommentsController#destroy`  
  - Description: Delete a specific comment of a post.

---
