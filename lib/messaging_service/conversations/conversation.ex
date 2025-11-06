defmodule MessagingService.Conversations.Conversation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "conversations" do
    field :participant_one, :string
    field :participant_two, :string
    field :participant_type, Ecto.Enum, values: [:phone, :email]

    has_many :messages, MessagingService.Conversations.Message

    timestamps()
  end

  @required [:participant_one, :participant_two, :participant_type]

  @doc false
  def changeset(conversation \\ %__MODULE__{}, attrs) do
    conversation
    |> cast(attrs, @required)
    |> validate_required(@required)
    |> normalize_participants()
    |> unique_constraint(@required, name: :conversations_participants_index)
  end

  # Ensure participant_one is always "less than" participant_two for consistent grouping
  defp normalize_participants(changeset) do
    p1 = get_change(changeset, :participant_one)
    p2 = get_change(changeset, :participant_two)

    if p1 && p2 && p1 > p2 do
      changeset
      |> put_change(:participant_one, p2)
      |> put_change(:participant_two, p1)
    else
      changeset
    end
  end
end
