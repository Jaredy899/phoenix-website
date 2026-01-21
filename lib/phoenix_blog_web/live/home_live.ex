defmodule PhoenixBlogWeb.HomeLive do
  use PhoenixBlogWeb, :live_view

  alias PhoenixBlog.Blog

  @impl true
  def mount(_params, _session, socket) do
    posts = Blog.all_posts()

    {:ok,
     socket
     |> assign(:page_title, "Jared Cervantes")
     |> assign(:page_description, "Personal website of Jared Cervantes")
     |> assign(:posts, posts)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} posts={@posts}>
      <main class="home-main">
        <div class="logo-container" style="view-transition-name: jc-logo;">
          <Layouts.jc_logo />
        </div>
        <a href="https://home.jaredcervantes.com" class="home-link" target="_blank" rel="noopener noreferrer" aria-label="Personal Applications">
          <div class="icon-container">
            <svg
              class="nav-icon"
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 576 512"
              width="24"
              height="24"
            >
              <path d="M575.8 255.5c0 18-15 32.1-32 32.1h-32l.7 160.2c0 2.7-.2 5.4-.5 8.1V472c0 22.1-17.9 40-40 40H456c-1.1 0-2.2 0-3.3-.1c-1.4 .1-2.8 .1-4.2 .1H416 392c-22.1 0-40-17.9-40-40V448 384c0-17.7-14.3-32-32-32H256c-17.7 0-32 14.3-32 32v64 24c0 22.1-17.9 40-40 40H160 128.1c-1.5 0-3-.1-4.5-.2c-1.2 .1-2.4 .2-3.6 .2H104c-22.1 0-40-17.9-40-40V360c0-.9 0-1.9 .1-2.8V287.6H32c-18 0-32-14-32-32.1c0-9 3-17 10-24L266.4 8c7-7 15-8 22-8s15 2 21 7L564.8 231.5c8 7 12 15 11 24z"/>
            </svg>
          </div>
        </a>
        <Layouts.navigation />
      </main>
    </Layouts.app>
    """
  end
end
