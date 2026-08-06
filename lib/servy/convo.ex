defmodule Servy.Convo do
  defstruct method: "GET",
            path: "",
            headers: %{},
            params: %{},
            resp_headers: %{"Content-Type" => "text/html", "Content-Length" => "0"},
            resp_body: "",
            status: 200

  defp status_reason(code) do
    %{
      200 => "OK",
      201 => "Created",
      204 => "No Content",
      401 => "Unauthorized",
      403 => "Forbidden",
      404 => "Not Found",
      500 => "Internal Server Error"
    }[code]
  end

  def full_status(convo) do
    "#{convo.status} #{status_reason(convo.status)}"
  end

  def put_resp_content_type(convo, content_type) do
    resp_headers = Map.put(convo.resp_headers, "Content-Type", content_type)
    %{convo | resp_headers: resp_headers}
  end
end
