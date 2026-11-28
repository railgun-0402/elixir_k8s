defmodule TaskLab.Repo.Migrations.CreateTaskHistories do
  use Ecto.Migration

  def change do
    create table(:task_histories) do
      add :task_id, references(:tasks, on_delete: :restrict),
        null: false

      add :event, :string, null: false
      add :inserted_at, :utc_datetime, null: false
    end
    create index(:task_histories, [:task_id])
  end
end
