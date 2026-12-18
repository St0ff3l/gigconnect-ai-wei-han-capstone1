import type Anthropic from '@anthropic-ai/sdk';
import { ClaudeProfileAssistant } from './claude-profile-assistant.js';

/** Stands in for the SDK client: records the request and answers with `response`. */
function fakeClient(response: Record<string, unknown>) {
  const parse = vi.fn().mockResolvedValue(response);
  return { client: { beta: { messages: { parse } } } as unknown as Anthropic, parse };
}

const skills = ['Barista', 'Customer service', 'Canva'];
const messages = [{ role: 'user' as const, content: 'I study design and worked in a café.' }];

describe('ClaudeProfileAssistant', () => {
  it('sends the conversation with the skills list, low effort and the default fallback', async () => {
    const proposal = { skills: ['Barista', 'Canva'], about: 'Design student with café experience.' };
    const { client, parse } = fakeClient({ stop_reason: 'end_turn', parsed_output: { reply: 'Here you go.', proposal } });

    const turn = await new ClaudeProfileAssistant('unused', 'claude-opus-5-5', client).turn(messages, skills);

    expect(turn).toEqual({ reply: 'Here you go.', proposal });
    const request = parse.mock.calls[0][0];
    expect(request).toMatchObject({
      model: 'claude-opus-5-5',
      messages,
      fallbacks: 'default',
      betas: ['server-side-fallback-2026-07-01'],
      output_config: { effort: 'low' },
    });
    expect(request.system).toContain('Barista; Customer service; Canva');
    // Only the student's words and the skills list go to the model: no account data.
    expect(JSON.stringify(request)).not.toMatch(/@|\+60/);
  });

  it('answers politely when the model declines', async () => {
    const { client } = fakeClient({ stop_reason: 'refusal', parsed_output: null });
    const turn = await new ClaudeProfileAssistant('unused', 'claude-opus-5-5', client).turn(messages, skills);
    expect(turn.proposal).toBeNull();
    expect(turn.reply).toContain('GigConnect profile');
  });

  it('fails when the answer cannot be read, so the caller can report it', async () => {
    const { client } = fakeClient({ stop_reason: 'max_tokens', parsed_output: null });
    await expect(new ClaudeProfileAssistant('unused', 'claude-opus-5-5', client).turn(messages, skills)).rejects.toThrow(
      /no usable answer/,
    );
  });
});
