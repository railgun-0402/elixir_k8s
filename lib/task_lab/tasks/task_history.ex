defmodule TaskLab.Tasks.TaskHistory do
  use Ecto.Schema
  import Ecto.Changeset

  alias TaskLab.Tasks.Task

  schema "task_histories" do
    field :event, :string
    belongs_to :task, Task
    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(history, attrs) do
    history
    |> cast(attrs, [:task_id, :event])
    |> validate_required([:task_id, :event])
  end
end
