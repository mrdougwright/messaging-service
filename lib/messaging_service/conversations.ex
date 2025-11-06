defmodule MessagingService.Conversations do
  @moduledoc """
  The Conversations context - handles all business logic for conversations and messages.
  """

  import Ecto.Query, warn: false

  alias MessagingService.Repo
  alias MessagingService.Conversations.Conversation
  alias MessagingService.Conversations.Message

  @doc """
  Gets a single conversation with all its messages.
  """
  def get_conversation!(id) do
    Conversation
    |> Repo.get!(id)
    |> Repo.preload(messages: from(m in Message, order_by: [asc: m.timestamp]))
  end

  @doc """
  Gets all conversations with their latest message.
  """
  def list_conversations do
    Conversation
    |> Repo.all()
    |> Repo.preload(:messages)
  end

  @doc """
  Gets all messages for a conversation, ordered by timestamp.
  """
  def list_messages_for_conversation(conversation_id) do
    Message
    |> where([m], m.conversation_id == ^conversation_id)
    |> order_by([m], asc: m.timestamp)
    |> Repo.all()
  end

  @doc """
  Creates a message and automatically associates it with the correct conversation.
  Finds or creates a conversation based on participants.
  """
  def create_message(attrs) do
    participant_type = determine_participant_type(attrs["message_type"] || attrs[:message_type])

    conversation =
      find_or_create_conversation(
        attrs["from"] || attrs[:from],
        attrs["to"] || attrs[:to],
        participant_type
      )

    attrs = Map.put(attrs, :conversation_id, conversation.id)

    %Message{}
    |> Message.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Finds an existing conversation or creates a new one for the given participants.
  """
  def find_or_create_conversation(from, to, participant_type) do
    # Normalize participants (alphabetically sort them)
    [participant_one, participant_two] = Enum.sort([from, to])

    case Repo.get_by(Conversation,
           participant_one: participant_one,
           participant_two: participant_two,
           participant_type: participant_type
         ) do
      nil ->
        {:ok, conversation} =
          %Conversation{}
          |> Conversation.changeset(%{
            participant_one: participant_one,
            participant_two: participant_two,
            participant_type: participant_type
          })
          |> Repo.insert()

        conversation

      conversation ->
        conversation
    end
  end

  defp determine_participant_type("sms"), do: :phone
  defp determine_participant_type(:sms), do: :phone
  defp determine_participant_type("mms"), do: :phone
  defp determine_participant_type(:mms), do: :phone
  defp determine_participant_type("email"), do: :email
  defp determine_participant_type(:email), do: :email
end
