defmodule PhoenixBlogWeb.BlogLive do
  use PhoenixBlogWeb, :live_view

  alias PhoenixBlog.Blog

  @impl true
  def mount(%{"slug" => slug}, _session, socket) do
    posts = Blog.all_posts()

    case Blog.get_post_by_slug(slug) do
      nil ->
        {:ok,
         socket
         |> put_flash(:error, "Post not found")
         |> push_navigate(to: ~p"/")}

      post ->
        {:ok,
         socket
         |> assign(:page_title, post.title)
         |> assign(:page_description, post.description)
         |> assign(:posts, posts)
         |> assign(:post, post)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} posts={@posts} show_sidebar_toggle={false} show_theme_toggle={false}>
      <header class="page-header" id="page-header" phx-hook="BlogHeader">
        <button id="header-sidebar-toggle" aria-label="Toggle sidebar" phx-hook="SidebarToggle">
          <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect>
            <line x1="8" y1="6" x2="8" y2="18"></line>
          </svg>
        </button>
        <div class="logo-container" style="view-transition-name: jc-logo;">
          <.link navigate={~p"/"} class="logo-link" aria-label="Return to home page">
            <Layouts.jc_logo />
          </.link>
        </div>
        <button id="header-theme-toggle" aria-label="Toggle dark mode" phx-hook="ThemeToggle">
          <svg class="header-sun-icon" xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="5"></circle>
            <line x1="12" y1="1" x2="12" y2="3"></line>
            <line x1="12" y1="21" x2="12" y2="23"></line>
            <line x1="4.22" y1="4.22" x2="5.64" y2="5.64"></line>
            <line x1="18.36" y1="18.36" x2="19.78" y2="19.78"></line>
            <line x1="1" y1="12" x2="3" y2="12"></line>
            <line x1="21" y1="12" x2="23" y2="12"></line>
            <line x1="4.22" y1="19.78" x2="5.64" y2="18.36"></line>
            <line x1="18.36" y1="5.64" x2="19.78" y2="4.22"></line>
          </svg>
          <svg class="header-moon-icon" xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"></path>
          </svg>
        </button>
      </header>
      <main class="container mx-auto px-4 py-8 blog-main">
        <article class="prose dark:prose-invert mx-auto fade-in blog-post">
          <time class="text-sm text-gray-500 dark:text-gray-400 blog-date">
            {format_date(@post.pub_date)}
          </time>
          <div class="mt-8 blog-content" phx-hook="CopyButton" id="blog-content">
            {raw(@post.body)}
          </div>
        </article>
      </main>
    </Layouts.app>
    """
  end

  defp format_date(%Date{} = date) do
    Calendar.strftime(date, "%B %d, %Y")
  end
end
