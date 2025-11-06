defmodule MessagingService.Repo.Migrations.CreateMessages do
  use Ecto.Migration

  def change do
    create table(:messages) do
      add :conversation_id, references(:conversations, on_delete: :delete_all), null: false
      add :from, :string, null: false, comment: "Sender phone number or email address"
      add :to, :string, null: false, comment: "Recipient phone number or email address"
      add :message_type, :string, null: false, comment: "Type of message: sms, mms, or email"
      add :body, :text, comment: "Message content (plain text or HTML for email)"

      add :provider_message_id, :string,
        comment: "External provider's unique message ID (messaging_provider_id or xillio_id)"

      add :attachments, {:array, :string}, default: [], comment: "Array of attachment URLs"

      add :timestamp, :utc_datetime,
        null: false,
        comment: "When the message was sent/received (from provider)"

      timestamps(type: :utc_datetime)
    end

    # Index for finding messages by conversation
    create index(:messages, [:conversation_id])

    # Index for finding messages by timestamp
    create index(:messages, [:timestamp])

    # Index for provider message ID lookups (prevent duplicates)
    create unique_index(:messages, [:provider_message_id],
             where: "provider_message_id IS NOT NULL",
             name: :messages_provider_id_index
           )
  end
end
