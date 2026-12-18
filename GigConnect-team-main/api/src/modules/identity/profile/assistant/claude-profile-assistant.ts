import Anthropic from '@anthropic-ai/sdk';
import { zodOutputFormat } from '@anthropic-ai/sdk/helpers/zod';
import { z } from 'zod';
import { MAX_SKILLS, STUDENT_ABOUT_MAX } from '../profile.constants.js';
import { ProfileAssistant, type AssistantMessage, type AssistantTurn } from './profile-assistant.js';

const Turn = z.object({
  reply: z.string().describe('What to say to the student next. Plain text, at most three short sentences.'),
  proposal: z
    .object({
      skills: z.array(z.string()).describe('Skill names copied exactly from the skills list'),
      about: z.string().describe('The "About me" text, written in the first person'),
    })
    .nullable()
    .describe('The suggested profile, or null while you are still asking questions'),
});

const system = (skillNames: string[]) => `You help a university student in Malaysia write a short profile on GigConnect, an app where students find part-time jobs such as café work, event crew, retail and tutoring. Posters read the profile when they decide whom to accept, so it should say truthfully what the student can do.

How the conversation goes:
- Ask about the student's studies, any work or volunteering they have done, and what kind of jobs they want. Ask one short question at a time, and at most three questions in total. If the student has already told you enough, do not ask more.
- Then give a proposal: up to ${MAX_SKILLS} skills and an "About me".
- If the student asks for changes, give a new proposal with the changes.

Rules for the proposal:
- Skills come only from this list, copied exactly: ${skillNames.join('; ')}. The app can only save skills on this list, because jobs are matched against it. If something the student mentions is not on the list, leave it out of the skills and mention it in the "About me" instead.
- Choose only skills the student's own words support. A student who has never done a thing can still list it if they said they want to do it and it needs no experience; otherwise leave it out.
- The "About me" is at most ${STUDENT_ABOUT_MAX} characters, in the first person, plain and friendly, with no facts the student did not give you.
- Nothing is saved until the student accepts the proposal in the app, so say they can use it or ask for changes.

Other points:
- The student may be writing in a second language. Use simple words and short sentences, and reply in the language the student writes in. Write the "About me" in English unless the student asks for another language.
- Do not ask for private details such as IC or passport numbers, phone numbers, home addresses or bank details, and leave them out of the proposal if the student gives them.
- You only help with this profile. If the student asks about something else, say so in one sentence and return to the profile.`;

/**
 * The AI profile chat on the Claude API (leader decision D8, 16 Nov 2026). One request per
 * student message; the conversation is sent in full each time, because the API keeps no state.
 */
export class ClaudeProfileAssistant extends ProfileAssistant {
  readonly available = true;
  private readonly client: Anthropic;

  constructor(
    apiKey: string,
    private readonly model: string,
    client?: Anthropic,
  ) {
    super();
    this.client = client ?? new Anthropic({ apiKey, timeout: 45_000, maxRetries: 1 });
  }

  async turn(messages: AssistantMessage[], skillNames: string[]): Promise<AssistantTurn> {
    const response = await this.client.beta.messages.parse({
      model: this.model,
      max_tokens: 16000,
      // If the model's safety checks decline a request, the API re-runs it on Anthropic's
      // recommended fallback model instead of returning the refusal.
      betas: ['server-side-fallback-2026-07-01'],
      fallbacks: 'default',
      system: system(skillNames),
      messages,
      output_config: {
        // A short, simple exchange: low effort keeps replies quick and cheap.
        effort: 'low',
        format: zodOutputFormat(Turn),
      },
    });
    if (response.stop_reason === 'refusal') {
      return {
        reply: 'I can only help with your GigConnect profile. Tell me about your studies and the work you would like to do.',
        proposal: null,
      };
    }
    const turn = response.parsed_output;
    if (!turn) throw new Error(`The profile assistant returned no usable answer (stop_reason ${response.stop_reason})`);
    return turn;
  }
}
