defmodule MessagingServiceWeb.ConversationController do
  use MessagingServiceWeb, :controller

  require Logger
  alias MessagingService.Conversations
  alias MessagingService.Formatter

  @doc """
  Lists all conversations.
  GET /api/conversations
  """
  def index(conn, _params) do
    conversations = Conversations.list_conversations()
    count = length(conversations)
    formatted_conversations = Enum.map(conversations, &Formatter.format_conversation(&1))

    Logger.info("Retrieved #{count} conversations")

    conn
    |> json(%{
      success: true,
      conversations: formatted_conversations,
      count: count
    })
  end

  @doc """
  Gets all messages for a specific conversation.
  GET /api/conversations/:id/messages
  """
  def show_messages(conn, %{"id" => conversation_id}) do
    {id, ""} = Integer.parse(conversation_id)

    try do
      conversation = Conversations.get_conversation!(id)
      messages = Enum.map(conversation.messages, &Formatter.format_message/1)

      Logger.info("Retrieved #{length(messages)} messages for conversation #{id}")

      conn
      |> json(%{
        success: true,
        conversation: %{
          id: conversation.id,
          participant_one: conversation.participant_one,
          participant_two: conversation.participant_two,
          participant_type: conversation.participant_type
        },
        messages: messages,
        message_count: length(messages)
      })
    rescue
      Ecto.NoResultsError ->
        Logger.warning("Conversation not found", %{conversation_id: id})

        conn
        |> put_status(:not_found)
        |> json(%{
          success: false,
          error: "Conversation not found"
        })
    end
  end
end
