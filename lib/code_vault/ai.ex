defmodule CodeVault.AI do
  @moduledoc """
  AI-powered code analysis using the Anthropic Claude API.
  """

  def analyze_code(code, language) do
    api_key = Application.get_env(:code_vault, :anthropic_api_key)

    if api_key do
      prompt = """
      Analyze this #{language} code snippet. Provide:
      1. **Summary**: Brief description of what the code does
      2. **Quality**: Code quality assessment (readability, patterns, potential issues)
      3. **Suggestions**: Specific improvements or best practices
      4. **Security**: Any security concerns

      Keep your response concise and actionable.

      ```#{language}
      #{String.slice(code, 0, 4000)}
      ```
      """

      body =
        Jason.encode!(%{
          model: "claude-haiku-4-5-20251001",
          max_tokens: 1024,
          messages: [%{role: "user", content: prompt}]
        })

      case Req.post("https://api.anthropic.com/v1/messages",
             body: body,
             headers: [
               {"x-api-key", api_key},
               {"anthropic-version", "2023-06-01"},
               {"content-type", "application/json"}
             ],
             receive_timeout: 30_000
           ) do
        {:ok, %{status: 200, body: resp}} ->
          text =
            resp
            |> Map.get("content", [])
            |> Enum.find(%{}, &(&1["type"] == "text"))
            |> Map.get("text", "No analysis available")

          {:ok, text}

        {:ok, %{status: status, body: body}} ->
          {:error, "API returned status #{status}: #{inspect(body)}"}

        {:error, reason} ->
          {:error, "Request failed: #{inspect(reason)}"}
      end
    else
      {:error, "ANTHROPIC_API_KEY not configured"}
    end
  end
end
