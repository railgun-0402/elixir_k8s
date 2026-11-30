defmodule TaskLab.Tasks do
  import Ecto.Query

  alias TaskLab.Repo
  alias TaskLab.Tasks.Task
  alias Ecto.Multi
  alias TaskLab.Tasks.TaskHistory

  # 全タスクの取得
  def list_tasks do
    Repo.all(Task)
  end

  # IDによる取得
  def get_task(id) do
    Repo.get(Task, id)
  end

  # タスク新規作成
  def create_task(attrs) do
    %Task{}
    |> Task.changeset(attrs)
    |> Repo.insert()
  end

  # タスクを完了
  # 「未完了なら完了にする」を1本のUPDATE文で行うことで、
  # 同時リクエストでも成功するのは1つだけになる
  def complete_task(id) do
    Multi.new()
    # 条件付きUPDATE
    |> Multi.run(:task, fn repo, _changes ->
      query =
        from t in Task,
          where: t.id == ^id and t.completed == false,
          select: t

      case repo.update_all(query, set: [completed: true]) do
        {1, [task]} ->
          {:ok, task}

        {0, []} ->
          # 更新できなかった理由を判定する
          case repo.get(Task, id) do
            nil -> {:error, :not_found}
            %Task{} -> {:error, :already_completed}
          end
      end
    end)
    # 上記が成功した時のみ、履歴をINSERTする
    |> Multi.insert(:history, fn %{task: task} ->
      TaskHistory.changeset(
        %TaskHistory{},
        %{task_id: task.id, event: "completed"}
      )
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{task: task}} -> {:ok, task}
      {:error, :task, reason, _} -> {:error, reason}
      {:error, :history, changeset, _} -> {:error, changeset}
      end
  end
end
