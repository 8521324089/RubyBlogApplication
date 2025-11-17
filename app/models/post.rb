class Post < ApplicationRecord
  belongs_to :user

  has_many :comments, dependent: :destroy
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags

  validates :title, presence: true
  validates :body,  presence: true

  def self.search_filter_sort(
    keyword: nil,
    authors: [],
    tag_names: [],
    from_date: nil,
    to_date: nil,
    page: 1,
    per_page: 10
  )
    rel = Post.left_outer_joins(:tags) # LEFT JOIN posts.tags

    # --- keyword filter (author/title/content/tags) ---
    if keyword.present?
      kw = "%#{keyword.downcase}%"
      rel = rel.where(
        <<~SQL,
          LOWER(posts.author_name) LIKE :kw
          OR LOWER(posts.title)    LIKE :kw
          OR LOWER(posts.body)     LIKE :kw
          OR LOWER(tags.name)      LIKE :kw
        SQL
        kw: kw
      )
    end

    # --- authors filter ---
    authors = Array(authors).map { |a| a.to_s.downcase.strip }.reject(&:blank?)
    if authors.any?
      rel = rel.where("LOWER(posts.author_name) IN (?)", authors)
    end

    # --- tags filter (WHERE part, same as Java's :hasTags) ---
    tag_names = Array(tag_names).map { |t| t.to_s.downcase.strip }.reject(&:blank?)
    if tag_names.any?
      rel = rel.where("LOWER(tags.name) IN (?)", tag_names)
    end

    # --- date range filter ---
    if from_date.present?
      from_dt = Time.zone.parse(from_date.to_s).beginning_of_day rescue nil
      rel = rel.where("posts.created_at >= ?", from_dt) if from_dt
    end

    if to_date.present?
      to_dt = Time.zone.parse(to_date.to_s).end_of_day rescue nil
      rel = rel.where("posts.created_at <= ?", to_dt) if to_dt
    end

    # --- HAVING COUNT(DISTINCT tag) = tagCount ---
    if tag_names.any?
      tag_count = tag_names.uniq.size
      rel = rel
        .group("posts.id")
        .having("COUNT(DISTINCT LOWER(tags.name)) = ?", tag_count)
    else
      rel = rel.distinct
    end

    # --- ordering + pagination (simple) ---
    rel = rel.order(created_at: :desc)
             .limit(per_page.to_i)
             .offset((page.to_i - 1) * per_page.to_i)

    rel
  end
end
