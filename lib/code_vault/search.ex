defmodule CodeVault.Search do
  @moduledoc """
  Elasticsearch-backed full-text code search.
  Falls back to PostgreSQL ILIKE search if Elasticsearch is unavailable.
  """

  @index "code_vault_snippets"

  def index_snippet(snippet) do
    if elasticsearch_configured?() do
      doc = %{
        id: snippet.id,
        title: snippet.title,
        description: snippet.description,
        code: snippet.code,
        language: snippet.language,
        visibility: to_string(snippet.visibility),
        user_id: snippet.user_id,
        tags: Enum.map(snippet.tags || [], & &1.name),
        inserted_at: snippet.inserted_at
      }

      elastic_url = Application.get_env(:code_vault, :elasticsearch_url, "http://localhost:9200")
      Elastix.Document.index(elastic_url, @index, "_doc", snippet.id, doc)
    else
      :ok
    end
  end

  def remove_snippet(snippet_id) do
    if elasticsearch_configured?() do
      elastic_url = Application.get_env(:code_vault, :elasticsearch_url, "http://localhost:9200")
      Elastix.Document.delete(elastic_url, @index, "_doc", snippet_id)
    else
      :ok
    end
  end

  def search_snippets(query, opts \\ []) do
    if elasticsearch_configured?() do
      search_elasticsearch(query, opts)
    else
      search_postgres(query, opts)
    end
  end

  defp search_elasticsearch(query, opts) do
    user_id = Keyword.get(opts, :user_id)
    language = Keyword.get(opts, :language)
    limit = Keyword.get(opts, :limit, 20)

    must = [
      %{
        multi_match: %{
          query: query,
          fields: ["title^3", "description^2", "code", "tags^2"],
          type: "best_fields",
          fuzziness: "AUTO"
        }
      }
    ]

    filter = []
    filter = if user_id, do: [%{term: %{user_id: user_id}} | filter], else: filter
    filter = if language, do: [%{term: %{language: language}} | filter], else: filter

    # Only show public snippets unless filtering by user
    filter =
      if user_id do
        filter
      else
        [%{term: %{visibility: "public"}} | filter]
      end

    body = %{
      query: %{
        bool: %{
          must: must,
          filter: filter
        }
      },
      size: limit,
      _source: ["id", "title", "language", "visibility", "user_id"],
      highlight: %{
        fields: %{
          code: %{fragment_size: 150, number_of_fragments: 3},
          title: %{}
        }
      }
    }

    elastic_url = Application.get_env(:code_vault, :elasticsearch_url, "http://localhost:9200")

    case Elastix.Search.search(elastic_url, @index, [], body) do
      {:ok, %{body: %{"hits" => %{"hits" => hits}}}} ->
        results =
          Enum.map(hits, fn hit ->
            %{
              id: hit["_source"]["id"],
              title: hit["_source"]["title"],
              language: hit["_source"]["language"],
              score: hit["_score"],
              highlights: Map.get(hit, "highlight", %{})
            }
          end)

        {:ok, results}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp search_postgres(query, opts) do
    import Ecto.Query
    alias CodeVault.Repo
    alias CodeVault.Snippets.Snippet

    user_id = Keyword.get(opts, :user_id)
    language = Keyword.get(opts, :language)
    limit = Keyword.get(opts, :limit, 20)
    search = "%#{query}%"

    q =
      from(s in Snippet,
        where: ilike(s.title, ^search) or ilike(s.code, ^search) or ilike(s.description, ^search),
        order_by: [desc: s.updated_at],
        limit: ^limit,
        preload: [:tags]
      )

    q =
      if user_id,
        do: where(q, [s], s.user_id == ^user_id),
        else: where(q, [s], s.visibility == :public)

    q = if language, do: where(q, [s], s.language == ^language), else: q

    results =
      Repo.all(q)
      |> Enum.map(fn s ->
        %{
          id: s.id,
          title: s.title,
          language: s.language,
          score: 1.0,
          highlights: %{}
        }
      end)

    {:ok, results}
  end

  def ensure_index do
    if elasticsearch_configured?() do
      elastic_url = Application.get_env(:code_vault, :elasticsearch_url, "http://localhost:9200")

      mapping = %{
        mappings: %{
          properties: %{
            title: %{type: "text", analyzer: "standard"},
            description: %{type: "text", analyzer: "standard"},
            code: %{type: "text", analyzer: "standard"},
            language: %{type: "keyword"},
            visibility: %{type: "keyword"},
            user_id: %{type: "keyword"},
            tags: %{type: "keyword"},
            inserted_at: %{type: "date"}
          }
        }
      }

      case Elastix.Index.exists?(elastic_url, @index) do
        {:ok, false} -> Elastix.Index.create(elastic_url, @index, mapping)
        _ -> :ok
      end
    else
      :ok
    end
  end

  defp elasticsearch_configured? do
    Application.get_env(:code_vault, :elasticsearch_url) != nil
  end
end
