defmodule Servy.FileHandler do
  @moduledoc """
  Handles serving static files (HTML and markdown) from the pages directory.

  Supports:
  - `.html` files → served as plain HTML
  - `.md`   files → rendered to HTML using MDEx

  Returns appropriate HTTP status codes:
  - `200` for successful file reads
  - `404` when file not found or unsupported extension
  - `500` for rendering errors or other file system errors
  """
  @pages_path Path.expand("pages", File.cwd!())

  def file_not_found(convo) do
    %{convo | status: 404, resp_body: "File not found"}
  end

  defp file_error(reason, convo) do
    %{convo | status: 500, resp_body: "File error: #{reason}"}
  end

  @doc """
  Handles the result of reading a markdown file.

  ## Cases:
  - `{:error, :enoent}` → returns convo with status 404
  - `{:error, reason}`   → returns convo with status 500 and error message
  - `{:ok, content}`     → renders markdown to HTML and returns updated convo
                         → if rendering fails, returns status 500
  """
  def handle_markdown(file_result, convo) do
    case file_result do
      {:error, :enoent} ->
        file_not_found(convo)

      {:error, reason} ->
        file_error(reason, convo)

      {:ok, content} ->
        try do
          %{convo | resp_body: MDEx.to_html!(content)}
        rescue
          _ -> %{convo | status: 500, resp_body: "Failed to render markdown"}
        end
    end
  end

  @doc """
  Handles the result of reading a hypertext (HTML) file.

  ## Cases:
  - `{:error, :enoent}` → returns convo with status 404
  - `{:error, reason}`   → returns convo with status 500 and error message
  - `{:ok, content}`     → returns convo with content as response body
  """
  def handle_hypertext(file_result, convo) do
    case file_result do
      {:ok, content} -> %{convo | resp_body: content}
      {:error, :enoent} -> file_not_found(convo)
      {:error, reason} -> file_error(reason, convo)
    end
  end

  @doc """
  Serves a file from the pages directory based on its extension.

  ## Cases:
  - `.html` → renders as plain HTML using `handle_hypertext/2`
  - `.md`   → renders markdown to HTML using `handle_markdown/2`
  - other   → returns convo with status 404 and 'File type not supported'

  ## Parameters:
  - `file_name` - the filename to serve (e.g., "about.html", "readme.md")
  - `convo`     - the conversation map containing request/response state

  ## Returns:
  A modified convo with appropriate status and response body.
  """
  def serve_file(file_name, convo) do
    result = @pages_path |> Path.join(file_name) |> File.read()

    case Path.extname(file_name) do
      ".html" ->
        handle_hypertext(result, convo)

      ".md" ->
        handle_markdown(result, convo)

      _ ->
        %{convo | status: 404, resp_body: "File type not supported"}
    end
  end
end
