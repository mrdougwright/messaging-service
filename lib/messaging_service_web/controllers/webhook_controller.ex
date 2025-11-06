defmodule MessagingServiceWeb.WebhookController do
  use MessagingServiceWeb, :controller

  require Logger
  alias MessagingService.Conversations

  @doc """
  Handles incoming SMS and MMS webhooks from providers.
  POST /api/webhooks/sms
  """
  def receive_sms(conn, params) do
    # Convert webhook payload to our internal message format
    message_attrs = %{
      from: params["from"],
      to: params["to"],
      message_type: String.to_atom(params["type"] || "sms"),
      body: params["body"],
      provider_message_id: params["messaging_provider_id"],
      attachments: params["attachments"] || [],
      timestamp: parse_timestamp(params["timestamp"])
    }

    case Conversations.create_message(message_attrs) do
      {:ok, message} ->
        Logger.info("Received inbound SMS/MMS webhook", %{
          message_id: message.id,
          provider_id: params["messaging_provider_id"],
          from: params["from"],
          to: params["to"],
          type: params["type"]
        })

        conn
        |> put_status(:ok)
        |> json(%{
          success: true,
          message_id: message.id,
          conversation_id: message.conversation_id
        })

      {:error, changeset} ->
        Logger.error("Failed to process inbound SMS/MMS webhook", %{
          provider_id: params["messaging_provider_id"],
          errors: changeset.errors,
          params: params
        })

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          success: false,
          error: "Failed to process webhook",
          details: format_changeset_errors(changeset)
        })
    end
  end

  @doc """
  Handles incoming email webhooks from providers.
  POST /api/webhooks/email
  """
  def receive_email(conn, params) do
    # Convert webhook payload to our internal message format
    # Note: Email webhooks use "xillio_id" instead of "messaging_provider_id"
    message_attrs = %{
      from: params["from"],
      to: params["to"],
      message_type: :email,
      body: params["body"],
      provider_message_id: params["xillio_id"],
      attachments: params["attachments"] || [],
      timestamp: parse_timestamp(params["timestamp"])
    }

    case Conversations.create_message(message_attrs) do
      {:ok, message} ->
        Logger.info("Received inbound email webhook", %{
          message_id: message.id,
          provider_id: params["xillio_id"],
          from: params["from"],
          to: params["to"]
        })

        conn
        |> put_status(:ok)
        |> json(%{
          success: true,
          message_id: message.id,
          conversation_id: message.conversation_id
        })

      {:error, changeset} ->
        Logger.error("Failed to process inbound email webhook", %{
          provider_id: params["xillio_id"],
          errors: changeset.errors,
          params: params
        })

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          success: false,
          error: "Failed to process webhook",
          details: format_changeset_errors(changeset)
        })
    end
  end

  # Private helper functions

  defp parse_timestamp(nil), do: DateTime.utc_now()

  defp parse_timestamp(timestamp_string) when is_binary(timestamp_string) do
    case DateTime.from_iso8601(timestamp_string) do
      {:ok, datetime, _offset} -> datetime
      {:error, _} -> DateTime.utc_now()
    end
  end

  defp parse_timestamp(_), do: DateTime.utc_now()

  defp format_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
