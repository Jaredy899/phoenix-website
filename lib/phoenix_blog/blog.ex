defmodule PhoenixBlog.Blog.Post do
  @moduledoc """
  A blog post struct parsed from markdown files.
  """

  @enforce_keys [:id, :title, :description, :body, :pub_date, :slug]
  defstruct [:id, :title, :description, :body, :pub_date, :slug, :draft, :category, :tags]

  def build(filename, attrs, body) do
    [slug] = Path.rootname(filename) |> Path.split() |> Enum.take(-1)
    clean_slug = PhoenixBlog.Slug.clean_slug(slug)

    # Parse the date - handle both Date and string formats
    pub_date =
      case attrs[:pubDate] || attrs["pubDate"] || attrs[:pub_date] || attrs["pub_date"] do
        %Date{} = date -> date
        date_string when is_binary(date_string) -> Date.from_iso8601!(date_string)
        nil -> Date.utc_today()
      end

    struct!(
      __MODULE__,
      [
        id: slug,
        title: attrs[:title] || attrs["title"],
        description: attrs[:description] || attrs["description"],
        body: body,
        pub_date: pub_date,
        slug: clean_slug,
        draft: attrs[:draft] || attrs["draft"] || false,
        category: attrs[:category] || attrs["category"],
        tags: attrs[:tags] || attrs["tags"] || []
      ]
    )
  end
end

defmodule PhoenixBlog.Blog do
  @moduledoc """
  The Blog context for managing blog posts.
  Uses NimblePublisher to parse markdown files at compile time.
  """

  alias PhoenixBlog.Blog.Post

  use NimblePublisher,
    build: Post,
    from: "priv/posts/**/*.md",
    as: :posts,
    highlighters: [:makeup_elixir, :makeup_js],
    parser: PhoenixBlog.YamlParser

  # The @posts variable is first defined by NimblePublisher.
  # Filter out drafts and sort by date (newest first)
  @posts @posts
         |> Enum.reject(& &1.draft)
         |> Enum.sort_by(& &1.pub_date, {:desc, Date})

  @doc """
  Returns all published (non-draft) posts sorted by date (newest first).
  """
  def all_posts, do: @posts

  @doc """
  Returns a post by its slug, or nil if not found.
  """
  def get_post_by_slug(slug) do
    Enum.find(all_posts(), &(&1.slug == slug))
  end

  @doc """
  Returns recent posts, limited by count.
  """
  def recent_posts(count \\ 5) do
    all_posts() |> Enum.take(count)
  end
end
