defmodule MessagingService.Formatter do
  alias MessagingService.Conversations.Conversation
  alias MessagingService.Conversations.Message

  def format_conversation(%Conversation{} = conversation) do
    latest_message = List.last(conversation.messages)

    %{
      id: conversation.id,
      participant_one: conversation.participant_one,
      participant_two: conversation.participant_two,
      participant_type: conversation.participant_type,
      message_count: length(conversation.messages),
      latest_message: format_message(latest_message),
      created_at: conversation.inserted_at,
      updated_at: conversation.updated_at
    }
  end

  def format_message(%Message{} = message) do
    %{
      id: message.id,
      from: message.from,
      to: message.to,
      message_type: message.message_type,
      body: message.body,
      provider_message_id: message.provider_message_id,
      attachments: message.attachments,
      timestamp: message.timestamp,
      created_at: message.inserted_at
    }
  end

  def format_message(_), do: nil
end
