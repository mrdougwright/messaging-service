defmodule MessagingServiceWeb.MessageController do
  use MessagingServiceWeb, :controller

  require Logger
  alias MessagingService.Conversations
  alias MessagingService.Providers.{SmsProvider, EmailProvider}

  @doc """
  Handles sending SMS and MMS messages.
  POST /api/messages/sms
  """
  def send_sms(conn, params) do
    # Convert string keys to atom keys and add message_type
    message_params = %{
      from: params["from"],
      to: params["to"],
      type: params["type"],
      body: params["body"],
      attachments: params["attachments"] || [],
      timestamp: parse_timestamp(params["timestamp"]),
      message_type: String.to_atom(params["type"] || "sms")
    }

    case SmsProvider.send_message(message_params) do
      {:ok, provider_id} ->
        # Store the message in our database
        message_attrs = Map.put(message_params, :provider_message_id, provider_id)

        case Conversations.create_message(message_attrs) do
          {:ok, message} ->
            Logger.info("SMS/MMS sent successfully", %{
              message_id: message.id,
              provider_id: provider_id,
              type: params["type"]
            })

            conn
            |> put_status(:ok)
            |> json(%{
              success: true,
              message_id: message.id,
              provider_id: provider_id,
              conversation_id: message.conversation_id
            })

          {:error, changeset} ->
            Logger.error("Failed to store SMS/MMS message", %{
              provider_id: provider_id,
              errors: changeset.errors
            })

            conn
            |> put_status(:unprocessable_entity)
            |> json(%{
              success: false,
              error: "Failed to store message",
              details: format_changeset_errors(changeset)
            })
        end

      {:error, :rate_limit} ->
        conn
        |> put_status(:too_many_requests)
        |> json(%{
          success: false,
          error: "Rate limit exceeded",
          retry_after: 60
        })

      {:error, :server_error} ->
        conn
        |> put_status(:bad_gateway)
        |> json(%{
          success: false,
          error: "Provider server error"
        })

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{
          success: false,
          error: "Failed to send message",
          reason: reason
        })
    end
  end

  @doc """
  Handles sending email messages.
  POST /api/messages/email
  """
  def send_email(conn, params) do
    # Convert string keys to atom keys and add message_type
    message_params = %{
      from: params["from"],
      to: params["to"],
      body: params["body"],
      attachments: params["attachments"] || [],
      timestamp: parse_timestamp(params["timestamp"]),
      message_type: :email
    }

    case EmailProvider.send_message(message_params) do
      {:ok, provider_id} ->
        # Store the message in our database
        message_attrs = Map.put(message_params, :provider_message_id, provider_id)

        case Conversations.create_message(message_attrs) do
          {:ok, message} ->
            Logger.info("Email sent successfully", %{
              message_id: message.id,
              provider_id: provider_id
            })

            conn
            |> put_status(:ok)
            |> json(%{
              success: true,
              message_id: message.id,
              provider_id: provider_id,
              conversation_id: message.conversation_id
            })

          {:error, changeset} ->
            Logger.error("Failed to store email message", %{
              provider_id: provider_id,
              errors: changeset.errors
            })

            conn
            |> put_status(:unprocessable_entity)
            |> json(%{
              success: false,
              error: "Failed to store message",
              details: format_changeset_errors(changeset)
            })
        end

      {:error, :rate_limit} ->
        conn
        |> put_status(:too_many_requests)
        |> json(%{
          success: false,
          error: "Rate limit exceeded",
          retry_after: 300
        })

      {:error, :server_error} ->
        conn
        |> put_status(:bad_gateway)
        |> json(%{
          success: false,
          error: "Provider server error"
        })

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{
          success: false,
          error: "Failed to send email",
          reason: reason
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
