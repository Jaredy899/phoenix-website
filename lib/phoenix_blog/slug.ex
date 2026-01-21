defmodule PhoenixBlog.Slug do
  @moduledoc """
  Utility functions for cleaning and generating slugs.
  Ported from the Astro website's src/utils/slug.ts
  """

  @doc """
  Cleans a slug by removing date prefixes and normalizing the string.

  ## Examples

      iex> PhoenixBlog.Slug.clean_slug("2025/05/my-first-post")
      "my-first-post"

      iex> PhoenixBlog.Slug.clean_slug("2025-01-15-hello-world")
      "hello-world"

      iex> PhoenixBlog.Slug.clean_slug("12-some-post")
      "some-post"
  """
  def clean_slug(original_slug) when is_binary(original_slug) do
    original_slug
    |> String.split("/")
    |> List.last()
    |> Kernel.||("")
    # Remove leading date (YYYY-MM-DD-) or numeric prefixes (e.g., 12-)
    |> String.replace(~r/^\d{4}-\d{2}-\d{2}-/, "")
    |> String.replace(~r/^\d+-/, "")
    # Basic slugify: lowercase, replace non-alphanumerics with '-', collapse, and trim '-'
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9-]+/, "-")
    |> String.replace(~r/--+/, "-")
    |> String.trim("-")
  end

  def clean_slug(nil), do: ""
end
