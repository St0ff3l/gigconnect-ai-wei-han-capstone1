export interface AssistantMessage {
  role: 'user' | 'assistant';
  content: string;
}

export interface AssistantTurn {
  reply: string;
  /** Skill names as the assistant wrote them; the caller keeps only names on the fixed list. */
  proposal: { skills: string[]; about: string } | null;
}

/**
 * Port for the AI profile chat (FR-06; leader decisions D7 to D9, 16 Nov 2026; NFR-10). It
 * receives only what the student typed and the names on the skills list: no name, email or
 * other account data.
 */
export abstract class ProfileAssistant {
  /** False when no assistant is configured; the app then offers the edit form only. */
  abstract readonly available: boolean;
  abstract turn(messages: AssistantMessage[], skillNames: string[]): Promise<AssistantTurn>;
}

/** PROFILE_ASSISTANT="off", or "claude" without an API key. */
export class NoProfileAssistant extends ProfileAssistant {
  readonly available = false;
  turn(): Promise<AssistantTurn> {
    return Promise.reject(new Error('The profile assistant is not configured'));
  }
}
