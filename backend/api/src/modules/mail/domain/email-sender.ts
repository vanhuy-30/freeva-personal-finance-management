/** Provider-neutral port. Delivery acceptance is not an inbox-delivery guarantee. */
export interface EmailMessage {
  /** Stable outbox ID; reused on retry, changed when a challenge is replaced. */
  deliveryId: string;
  to: string;
  subject: string;
  text: string;
  /** Sent next to `text`, which stays the fallback for clients that show no HTML. */
  html?: string;
  /** Files the HTML refers to as `cid:…`. */
  inlineImages?: readonly InlineImage[];
}

export interface InlineImage {
  cid: string;
  filename: string;
  contentType: string;
  content: Buffer;
}

export const EMAIL_SENDER = Symbol('EMAIL_SENDER');

export interface EmailSender {
  /** Resolve only after the provider accepts the recipient. Throw without PII. */
  send(message: EmailMessage): Promise<void>;
}
