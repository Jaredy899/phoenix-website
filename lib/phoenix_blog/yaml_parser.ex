defmodule PhoenixBlog.YamlParser do
  @moduledoc """
  A custom parser for NimblePublisher that handles YAML frontmatter.
  """

  @doc """
  Parses a markdown file with YAML frontmatter.
  Returns {attrs_map, body_string}.
  """
  def parse(_path, contents) do
    case parse_frontmatter(contents) do
      {:ok, attrs, body} ->
        {atomize_keys(attrs), body}

      {:error, reason} ->
        raise "Failed to parse YAML frontmatter: #{inspect(reason)}"
    end
  end

  defp parse_frontmatter(contents) do
    # Normalize line endings to Unix style
    normalized = String.replace(contents, "\r\n", "\n")

    case String.split(normalized, ~r/\n---\n/, parts: 2) do
      ["---\n" <> yaml_content, body] ->
        case YamlElixir.read_from_string(yaml_content) do
          {:ok, attrs} -> {:ok, attrs, body}
          {:error, reason} -> {:error, reason}
        end

      [body] ->
        # No frontmatter, return empty attrs
        {:ok, %{}, body}

      _ ->
        {:error, "Invalid frontmatter format"}
    end
  end

  # Convert string keys to atoms for consistency
  defp atomize_keys(map) when is_map(map) do
    Map.new(map, fn {k, v} ->
      key = if is_binary(k), do: String.to_atom(k), else: k
      {key, atomize_keys(v)}
    end)
  end

  defp atomize_keys(list) when is_list(list) do
    Enum.map(list, &atomize_keys/1)
  end

  defp atomize_keys(value), do: value
end
