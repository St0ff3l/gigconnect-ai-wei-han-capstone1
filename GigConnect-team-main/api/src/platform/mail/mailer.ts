export interface MailMessage {
  to: string;
  subject: string;
  text: string;
}

/** Email port (NFR-10). Swap the adapter to change provider; callers do not change. */
export abstract class Mailer {
  abstract send(message: MailMessage): Promise<void>;
}
