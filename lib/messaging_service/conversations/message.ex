defmodule MessagingService.Conversations.Message do
  use Ecto.Schema
  import Ecto.Changeset

  schema "messages" do
    field :from, :string
    field :to, :string
    field :message_type, Ecto.Enum, values: [:sms, :mms, :email]
    field :body, :string
    field :provider_message_id, :string
    field :attachments, {:array, :string}, default: []
    field :timestamp, :utc_datetime

    belongs_to :conversation, MessagingService.Conversations.Conversation

    timestamps()
  end

  @required [:from, :to, :body, :message_type, :timestamp]
  @optional [:conversation_id, :body, :provider_message_id, :attachments]

  @doc false
  def changeset(message \\ %__MODULE__{}, attrs) do
    message
    |> cast(attrs, @required ++ @optional)
    |> validate_required(@required)
    |> foreign_key_constraint(:conversation_id)
    |> unique_constraint(:provider_message_id, name: :messages_provider_id_index)
  end
end
