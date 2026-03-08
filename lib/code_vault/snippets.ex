defmodule CodeVault.Snippets do
  import Ecto.Query
  alias CodeVault.Repo
  alias CodeVault.Snippets.{Snippet, Collection, SnippetVersion, Tag, Collaborator}

  # ── Snippets ──

  def list_user_snippets(user_id, opts \\ []) do
    language = Keyword.get(opts, :language)
    visibility = Keyword.get(opts, :visibility)
    collection_id = Keyword.get(opts, :collection_id)
    search = Keyword.get(opts, :search)
    limit = Keyword.get(opts, :limit, 50)
    offset = Keyword.get(opts, :offset, 0)

    from(s in Snippet,
      where: s.user_id == ^user_id,
      order_by: [desc: s.updated_at],
      limit: ^limit,
      offset: ^offset,
      preload: [:tags]
    )
    |> maybe_filter_language(language)
    |> maybe_filter_visibility(visibility)
    |> maybe_filter_collection(collection_id)
    |> maybe_search(search)
    |> Repo.all()
  end

  def get_snippet!(id) do
    Snippet
    |> Repo.get!(id)
    |> Repo.preload([:tags, :user, :collection, :versions])
  end

  def get_snippet_by_slug!(slug) do
    Snippet
    |> Repo.get_by!(slug: slug)
    |> Repo.preload([:tags, :user, :collection, :versions])
  end

  def create_snippet(user_id, attrs) do
    tag_names = Map.get(attrs, "tags", Map.get(attrs, :tags, []))

    Ecto.Multi.new()
    |> Ecto.Multi.insert(:snippet, fn _ ->
      %Snippet{user_id: user_id}
      |> Snippet.changeset(attrs)
    end)
    |> Ecto.Multi.run(:tags, fn _repo, %{snippet: snippet} ->
      set_snippet_tags(snippet, tag_names)
    end)
    |> Ecto.Multi.insert(:version, fn %{snippet: snippet} ->
      %SnippetVersion{
        snippet_id: snippet.id,
        code: snippet.code,
        language: snippet.language,
        version_number: 1,
        change_message: "Initial version"
      }
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{snippet: snippet}} -> {:ok, Repo.preload(snippet, [:tags, :user])}
      {:error, :snippet, changeset, _} -> {:error, changeset}
    end
  end

  def update_snippet(snippet, attrs) do
    tag_names = Map.get(attrs, "tags", Map.get(attrs, :tags))
    change_message = Map.get(attrs, "change_message", Map.get(attrs, :change_message))

    Ecto.Multi.new()
    |> Ecto.Multi.update(:snippet, Snippet.changeset(snippet, attrs))
    |> maybe_update_tags(tag_names)
    |> maybe_create_version(snippet, change_message)
    |> Repo.transaction()
    |> case do
      {:ok, %{snippet: snippet}} -> {:ok, Repo.preload(snippet, [:tags, :user], force: true)}
      {:error, :snippet, changeset, _} -> {:error, changeset}
    end
  end

  def delete_snippet(snippet) do
    Repo.delete(snippet)
  end

  def increment_view_count(snippet) do
    from(s in Snippet, where: s.id == ^snippet.id)
    |> Repo.update_all(inc: [view_count: 1])
  end

  # ── Collections ──

  def list_user_collections(user_id) do
    from(c in Collection,
      where: c.user_id == ^user_id,
      order_by: [desc: c.updated_at],
      preload: [snippets: ^from(s in Snippet, select: s.id)]
    )
    |> Repo.all()
    |> Enum.map(fn c -> Map.put(c, :snippet_count, length(c.snippets)) end)
  end

  def get_collection!(id) do
    Collection
    |> Repo.get!(id)
    |> Repo.preload(snippets: [:tags])
  end

  def create_collection(user_id, attrs) do
    %Collection{user_id: user_id}
    |> Collection.changeset(attrs)
    |> Repo.insert()
  end

  def update_collection(collection, attrs) do
    collection
    |> Collection.changeset(attrs)
    |> Repo.update()
  end

  def delete_collection(collection) do
    Repo.delete(collection)
  end

  # ── Versions ──

  def list_snippet_versions(snippet_id) do
    from(v in SnippetVersion,
      where: v.snippet_id == ^snippet_id,
      order_by: [desc: v.version_number]
    )
    |> Repo.all()
  end

  # ── Collaborators ──

  def list_collaborators(snippet_id) do
    from(c in Collaborator,
      where: c.snippet_id == ^snippet_id,
      preload: [:user]
    )
    |> Repo.all()
  end

  def add_collaborator(snippet_id, user_id, role \\ :viewer) do
    %Collaborator{}
    |> Collaborator.changeset(%{snippet_id: snippet_id, user_id: user_id, role: role})
    |> Repo.insert()
  end

  def remove_collaborator(snippet_id, user_id) do
    from(c in Collaborator,
      where: c.snippet_id == ^snippet_id and c.user_id == ^user_id
    )
    |> Repo.delete_all()
  end

  def user_can_edit?(snippet, user_id) do
    snippet.user_id == user_id ||
      Repo.exists?(
        from(c in Collaborator,
          where: c.snippet_id == ^snippet.id and c.user_id == ^user_id and c.role == :editor
        )
      )
  end

  def user_can_view?(snippet, user_id) do
    snippet.visibility == :public ||
      snippet.user_id == user_id ||
      Repo.exists?(
        from(c in Collaborator,
          where: c.snippet_id == ^snippet.id and c.user_id == ^user_id
        )
      )
  end

  # ── Tags ──

  def list_popular_tags(limit \\ 20) do
    from(t in Tag,
      join: st in "snippet_tags",
      on: st.tag_id == t.id,
      group_by: t.id,
      order_by: [desc: count(st.snippet_id)],
      limit: ^limit,
      select: %{id: t.id, name: t.name, count: count(st.snippet_id)}
    )
    |> Repo.all()
  end

  # ── Dashboard Stats ──

  def dashboard_stats(user_id) do
    snippets = from(s in Snippet, where: s.user_id == ^user_id, select: count(s.id)) |> Repo.one()

    public =
      from(s in Snippet,
        where: s.user_id == ^user_id and s.visibility == :public,
        select: count(s.id)
      )
      |> Repo.one()

    collections =
      from(c in Collection, where: c.user_id == ^user_id, select: count(c.id)) |> Repo.one()

    total_views =
      from(s in Snippet, where: s.user_id == ^user_id, select: coalesce(sum(s.view_count), 0))
      |> Repo.one()

    languages =
      from(s in Snippet,
        where: s.user_id == ^user_id,
        group_by: s.language,
        order_by: [desc: count(s.id)],
        limit: 10,
        select: %{language: s.language, count: count(s.id)}
      )
      |> Repo.all()

    recent =
      from(s in Snippet,
        where: s.user_id == ^user_id,
        order_by: [desc: s.updated_at],
        limit: 5,
        preload: [:tags]
      )
      |> Repo.all()

    %{
      total_snippets: snippets,
      public_snippets: public,
      total_collections: collections,
      total_views: total_views,
      languages: languages,
      recent_snippets: recent
    }
  end

  # ── Private Helpers ──

  defp set_snippet_tags(snippet, tag_names) when is_list(tag_names) do
    tags =
      tag_names
      |> Enum.map(&String.downcase(String.trim(&1)))
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq()
      |> Enum.map(fn name ->
        case Repo.get_by(Tag, name: name) do
          nil ->
            %Tag{}
            |> Tag.changeset(%{name: name})
            |> Repo.insert!()

          tag ->
            tag
        end
      end)

    snippet
    |> Repo.preload(:tags)
    |> Ecto.Changeset.change()
    |> Ecto.Changeset.put_assoc(:tags, tags)
    |> Repo.update()

    {:ok, tags}
  end

  defp set_snippet_tags(_snippet, _), do: {:ok, []}

  defp maybe_update_tags(multi, nil), do: multi

  defp maybe_update_tags(multi, tag_names) do
    Ecto.Multi.run(multi, :tags, fn _repo, %{snippet: snippet} ->
      set_snippet_tags(snippet, tag_names)
    end)
  end

  defp maybe_create_version(multi, snippet, change_message) do
    Ecto.Multi.run(multi, :version, fn _repo, %{snippet: updated} ->
      if updated.code != snippet.code || updated.language != snippet.language do
        current_max =
          from(v in SnippetVersion,
            where: v.snippet_id == ^snippet.id,
            select: max(v.version_number)
          )
          |> Repo.one() || 0

        %SnippetVersion{}
        |> SnippetVersion.changeset(%{
          snippet_id: snippet.id,
          code: updated.code,
          language: updated.language,
          version_number: current_max + 1,
          change_message: change_message
        })
        |> Repo.insert()
      else
        {:ok, nil}
      end
    end)
  end

  defp maybe_filter_language(query, nil), do: query
  defp maybe_filter_language(query, lang), do: where(query, [s], s.language == ^lang)

  defp maybe_filter_visibility(query, nil), do: query
  defp maybe_filter_visibility(query, vis), do: where(query, [s], s.visibility == ^vis)

  defp maybe_filter_collection(query, nil), do: query
  defp maybe_filter_collection(query, cid), do: where(query, [s], s.collection_id == ^cid)

  defp maybe_search(query, nil), do: query
  defp maybe_search(query, ""), do: query

  defp maybe_search(query, term) do
    search = "%#{term}%"
    where(query, [s], ilike(s.title, ^search) or ilike(s.code, ^search))
  end
end
