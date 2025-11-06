defmodule MessagingService.Repo.Migrations.CreateConversations do
  use Ecto.Migration

  def change do
    create table(:conversations) do
      add :participant_one, :string, null: false, description: "Phone number or email address"
      add :participant_two, :string, null: false, description: "Phone number or email address"

      add :participant_type, :string,
        null: false,
        description: "Type of participant (phone or email)"

      timestamps(type: :utc_datetime)
    end

    # Ensure we can quickly find conversations by participants
    create unique_index(:conversations, [:participant_one, :participant_two, :participant_type],
             name: :conversations_participants_index
           )
  end
end
